{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2, Free Pascal 3.2 (essais sous Linux))
  @description: ZPSHELL - Zero PowerSheller, interpreteur de commandes a
      objets (langage et applets de commande a la PowerShell) pour
      OS2-Zero : session plein ecran, fenetre OS/2 (PMVIOP.DLL) et
      console serie COM1.
}

(* ============================================================
  ZPSHELL.PAS - Zero PowerSheller pour OS2-Zero

  Zero PowerSheller est un interpreteur de commandes a objets ecrit
  entierement en Pascal, dans ce seul fichier. Son langage et ses
  applets de commande (cmdlets) sont ceux qu'attend un utilisateur
  habitue aux interpreteurs a objets de Windows : variables $x, tubes
  d'objets, Get-ChildItem, Where-Object, Invoke-WebRequest... Le nom
  du produit est volontairement different : Zero PowerSheller n'est
  pas un produit de Microsoft, c'est une realisation propre a
  OS2-Zero.

  Origine : les idees viennent de deux programmes de l'auteur :
   - PS.PAS du depot CORAIL (2021, Turbo Pascal) : premier clone, avec
     sa liste de commandes (Get-ChildItem, Set-Location, Push-Location,
     Pop-Location, Copy-Item, Remove-Item, Rename-Item, New-Item,
     Get-Content, Write-Output, Clear-Host...) et son historique ;
   - l'interpreteur integre au terminal de DEVENV.PAS du depot
     DEV-COOLS ("PowerShell dev") : variables, chaines ici, Format-Hex,
     ConvertTo-Json/Csv/Html, ConvertFrom-StringData, Compare-Object,
     Compress-Archive (Deflate a codes de Huffman fixes, CRC-32) et
     Expand-Archive.
  Le moteur (analyseur, evaluateur, tubes d'objets, mise en forme) est
  nouveau ; il suit les conventions de NODE.PAS et BASH.PAS de ce
  depot (couche systeme isolee, double cible OS2PC / Free Pascal).

  ------------------------------------------------------------
  1. Lancement
  ------------------------------------------------------------
    ZPSHELL                       interactif (invite PS C:\>)
    ZPSHELL script.ps1 [args]     execute un script puis quitte
    ZPSHELL -File script.ps1      idem
    ZPSHELL -Command "texte"      execute le texte puis quitte
    ZPSHELL -NoExit ...           reste interactif apres le script
    ZPSHELL -NoLogo -NoProfile    sans banniere, sans profil
    ZPSHELL /TEST [fichier]       essais automatiques : execute
                                  C:\ZPSHELL\TESTS.PS1 (ou le fichier)
                                  et ecrit tout sur la console et COM1
  En session plein ecran comme dans une fenetre de PM (PMVIOP.DLL),
  l'ecran prend les couleurs habituelles de ce genre de console : fond
  bleu fonce, texte gris clair, erreurs en rouge, avertissements en
  jaune. Le profil C:\ZPROFILE.PS1 (puis ZPROFILE.PS1 de HOME) est lu
  au demarrage interactif. L'historique est garde dans ZPSHIST.TXT
  (repertoire HOME, sinon C:\).

  ------------------------------------------------------------
  2. Chaine de traitement
  ------------------------------------------------------------
  texte -> analyseur a descente recursive (mode commande et mode
  expression, comme le vrai langage : "dir -Recurse" n'est pas lu
  comme "$a -eq 1") -> arbre (TNode) -> evaluation directe de
  l'arbre. Le resultat de chaque instruction est une liste d'objets
  (TList) : un tube passe la liste produite par une commande a la
  suivante. Au niveau superieur, la liste va a Out-Default, qui la met
  en forme (tableau, liste, texte) selon le type des objets.

  ------------------------------------------------------------
  3. Valeurs
  ------------------------------------------------------------
  TVal = genre + entier + reel + chaine (AnsiString) + objet. Genres :
  $null, booleen, entier 32 bits (Int32), reel (Double), chaine,
  tableau, table de hachage, objet (PSCustomObject et objets du
  systeme : FileInfo, Process, reponse HTTP...), bloc de script, date,
  duree (TimeSpan), type ([int]). Les tableaux, tables, objets et blocs
  sont dans le tas (TObj) et liberes par un ramasse-miettes (marquage
  et balayage) quand l'interpreteur revient a l'invite ou entre deux
  instructions du niveau superieur d'un script : les racines sont les
  portees de variables. Les chaines sont des AnsiString (compteur de
  references du compilateur).

  ------------------------------------------------------------
  4. Couche systeme d'OS2-Zero
  ------------------------------------------------------------
  - Ecran : WriteFile sur la sortie standard ; les couleurs sont des
    sequences ANSI (ESC [ ... m), que le noyau interprete a l'ecran
    (session plein ecran ou fenetre PMVIOP) et transmet telles quelles
    au terminal serie. Si la sortie est redirigee vers un fichier, les
    sequences ne sont pas ecrites.
  - Clavier : Crt.ReadKey (#0 puis code de balayage pour les fleches) ;
    Ctrl+C interrompt la commande en cours (verifie entre les
    instructions et pendant les attentes du reseau).
  - Programmes externes (.EXE, .COM, .CMD, .BAT) : CreateProcessA puis
    WaitForSingleObject et GetExitCodeProcess ($LASTEXITCODE), comme
    CMD.EXE et BASH.EXE ; la sortie d'un programme capturee (affectation,
    tube vers une applet) passe par un fichier temporaire donne par
    SetStdHandle(-11) ; l'entree venant d'un tube aussi
    (SetStdHandle(-10)). Les .CMD et .BAT passent par COMSPEC /C.
  - Processus : KrnTaskCtl 35 (liste), 5 (arret), 34 (memoire).
  - Presse-papiers : KrnTaskCtl 140 et 141 (celui du noyau, partage avec
    PM et les sessions texte).
  - Reseau : TCPIP32.DLL (sock_init, socket, connect, send, recv,
    gethostbyname, sendto/recvfrom ICMP, TCPIPINFO) et TLS32.DLL pour
    HTTPS (TLSOPEN, TLSSEND, TLSRECV, TLSCLOSE), comme GITCLI.
  - Fichiers : unite Dos (FindFirst...) et fichiers Pascal.

  ------------------------------------------------------------
  5. Langage pris en charge
  ------------------------------------------------------------
  Variables ($x, ${nom}, $env:VAR, $global:, $script:, $local:),
  portees dynamiques ; nombres (entiers, reels, 0x1F, 10kb, 1e3),
  chaines '...' et "..." (developpement de $x, $($expr), `n `t...),
  chaines ici @" "@ et @' '@ ; $true $false $null ; tableaux @(...) et
  a,b,c ; tables @{...} et [ordered]@{...} ; [pscustomobject]@{...} ;
  conversions [int] [long] [double] [string] [char] [bool] [array]
  [datetime] [timespan] [regex] [hashtable] [xml non] ; operateurs
  + - * / % = += -= *= /= %= ++ -- .. -f -eq -ne -gt -ge -lt -le
  -like -notlike -match -notmatch -replace -split -join -contains
  -notcontains -in -notin -is -isnot -as -and -or -xor -not ! -band
  -bor -bxor -bnot -shl -shr (variantes c et i : -ceq, -imatch...),
  ?? et ? : ; if/elseif/else, switch (-regex -wildcard -exact
  -casesensitive, tableaux, $_, break/continue), for, foreach, while,
  do/while, do/until, etiquettes :boucle, break, continue, function et
  filter (param(), [Parameter()], [switch], valeurs par defaut,
  begin/process/end, $input, $args), return, try/catch/finally (types),
  throw, trap non, exit ; scripts .ps1 (. pour les charger dans la
  portee courante, & pour les executer) ; $_ $PSItem $args $input
  $Matches $LASTEXITCODE $? $Error $PSVersionTable $HOME $PWD $PID
  $PROFILE $PSScriptRoot $Host $OFS ; proprietes et methodes des
  chaines, tableaux, tables, dates et objets ; membres statiques
  ([math]::Sqrt, [string]::Join, [System.IO.File]::ReadAllText,
  [DateTime]::Now, [Convert]::ToBase64String, [regex]::Matches...).

  Les applets (plus de 180, avec leurs alias) sont decrites par
  Get-Help (en francais) et Get-Command.

  ------------------------------------------------------------
  6. Limites
  ------------------------------------------------------------
  Pas de classes (class/enum), ni de modules, ni de taches en
  arriere-plan (Start-Job), ni de communication a distance ; les
  elements d'un tube s'executent l'un apres l'autre (chaque applet
  recoit la liste complete des objets de la precedente) ; nombres
  entiers de 32 bits (au-dela : reel) ; la sortie d'erreur d'un
  programme externe va toujours a l'ecran (le noyau ne redirige que
  l'entree et la sortie standard) ; une ligne de commande de programme
  externe fait au plus 250 caracteres.

  Compilation :
    OS2-Zero : os2pc -Q ZPSHELL.PAS ZPSHELL.EXE
    Linux    : fpc -Mobjfpc ZPSHELL.PAS -ozpshell   (essais du langage)
  ============================================================ *)

Program ZPSHELL;

{$MODE OBJFPC}
{$H+}
{$R-}
{$S-}
{$I-}
{$Q-}
{$M 16777216}
{$IFNDEF OS2PC}
{$WARN 5024 OFF}
{$WARN 5025 OFF}
{$MINFPCONSTPREC 64}
{$WARN 5027 OFF}
{$WARN 4055 OFF}
{$WARN 4079 OFF}
{$WARN 4081 OFF}
{$WARN 5057 OFF}
{$WARN 5058 OFF}
{$WARN 5036 OFF}
{$WARN 5060 OFF}
{$WARN 5089 OFF}
{$WARN 5092 OFF}
{$WARN 5093 OFF}
{$WARN 6058 OFF}
{$ENDIF}

{$IFDEF OS2PC}
Uses Crt, Dos;
{$ELSE}
Uses Dos, BaseUnix, Unix, Sockets;
Function CSetEnv(N, V : PChar; O : LongInt) : LongInt; cdecl; External 'c' Name 'setenv';
Function CUnSetEnv(N : PChar) : LongInt; cdecl; External 'c' Name 'unsetenv';
Function CGetEnv(N : PChar) : PChar; cdecl; External 'c' Name 'getenv';
{$LINKLIB c}
{$ENDIF}

{ ==================================================================== }
{ Partie 1 - Plate-forme                                               }
{ ==================================================================== }

{$IFDEF OS2PC}
Function KCreateFile(PName, Access, Share, Sec, Disp, Flags, Templ : LongInt) : LongInt; External 'DOSCALLS' Name 'CreateFileA';
Function KReadFile(H, Buf, N, PRead, Ovl : LongInt) : LongInt; External 'DOSCALLS' Name 'ReadFile';
Function KWriteFile(H, Buf, N, PWritten, Ovl : LongInt) : LongInt; External 'DOSCALLS' Name 'WriteFile';
Function KCloseHandle(H : LongInt) : LongInt; External 'DOSCALLS' Name 'CloseHandle';
Function KGetStdHandle(N : LongInt) : LongInt; External 'DOSCALLS' Name 'GetStdHandle';
Function KSetStdHandle(N, H : LongInt) : LongInt; External 'DOSCALLS' Name 'SetStdHandle';
Function KGetLastError : LongInt; External 'DOSCALLS' Name 'GetLastError';
Function KCreateProcess(App, Cmd, PAttr, TAttr, Inherit, Flags, Env, Dir, SInfo, PInfo : LongInt) : LongInt; External 'DOSCALLS' Name 'CreateProcessA';
Function KWaitForSingleObject(H, Ms : LongInt) : LongInt; External 'DOSCALLS' Name 'WaitForSingleObject';
Function KGetExitCodeProcess(H, PCode : LongInt) : LongInt; External 'DOSCALLS' Name 'GetExitCodeProcess';
Function KGetCurrentProcessId : LongInt; External 'DOSCALLS' Name 'GetCurrentProcessId';
Function KGetEnvironmentStrings : LongInt; External 'DOSCALLS' Name 'GetEnvironmentStringsA';
Function KSetEnvironmentVariable(N, V : LongInt) : LongInt; External 'DOSCALLS' Name 'SetEnvironmentVariableA';
Function KGetEnvironmentVariable(N, B, Sz : LongInt) : LongInt; External 'DOSCALLS' Name 'GetEnvironmentVariableA';
Function KTaskCtl(Op, P1, P2, P3 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnTaskCtl';
Function KTicks : LongInt; External 'DOSCALLS' Name 'GetTickCount';
Function KMoveFile(PSrc, PDst : LongInt) : LongInt; External 'DOSCALLS' Name 'MoveFileA';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryHType(H, PType, PAttr : LongInt) : LongInt; External 'DOSCALLS';
Function VioGetMode(P, H : LongInt) : LongInt; External 'VIOCALLS';
Function VioSetMode(P, H : LongInt) : LongInt; External 'VIOCALLS';
{ reseau : TCPIP32.DLL et TLS32.DLL }
Function NsockInit : LongInt; External 'TCPIP32' Name 'sock_init';
Function Nsocket(Af, Typ, Pr : LongInt) : LongInt; External 'TCPIP32' Name 'socket';
Function Nconnect(S, A, L : LongInt) : LongInt; External 'TCPIP32' Name 'connect';
Function Nsend(S, B, N, F : LongInt) : LongInt; External 'TCPIP32' Name 'send';
Function Nrecv(S, B, N, F : LongInt) : LongInt; External 'TCPIP32' Name 'recv';
Function Nsendto(S, B, L, F, A, AL : LongInt) : LongInt; External 'TCPIP32' Name 'sendto';
Function Nrecvfrom(S, B, L, F, A, PAL : LongInt) : LongInt; External 'TCPIP32' Name 'recvfrom';
Function Nsoclose(S : LongInt) : LongInt; External 'TCPIP32' Name 'soclose';
Function Nshutdown(S, How : LongInt) : LongInt; External 'TCPIP32' Name 'shutdown';
Function Ngethostbyname(N : LongInt) : LongInt; External 'TCPIP32' Name 'gethostbyname';
Function Ninet_addr(N : LongInt) : LongInt; External 'TCPIP32' Name 'inet_addr';
Function NTcpipInfo(P : LongInt) : LongInt; External 'TCPIP32' Name 'TCPIPINFO';
Function TlsOpen(S, PHost : LongInt) : LongInt; External 'TLS32' Name 'TLSOPEN';
Function TlsSend(H, B, L : LongInt) : LongInt; External 'TLS32' Name 'TLSSEND';
Function TlsRecv(H, B, L : LongInt) : LongInt; External 'TLS32' Name 'TLSRECV';
Function TlsClose(H : LongInt) : LongInt; External 'TLS32' Name 'TLSCLOSE';
Function TlsError(B, Cb : LongInt) : LongInt; External 'TLS32' Name 'TLSERROR';
{$ENDIF}

Type
  PByteArr = ^TByteArr;
  TByteArr = Array[0..$7FFFFFF] Of Byte;
  PLongArr = ^TLongArr;
  TLongArr = Array[0..$1FFFFFF] Of LongInt;
  TStrArr = Array Of AnsiString;

Var
  KStdIn, KStdOut, KStdErr : LongInt;
  OutCon : Boolean;               { sortie standard = ecran }
  ErrCon : Boolean;
  InCon : Boolean;                { entree standard = clavier }
  TestCom : Boolean;              { /TEST : copie de la sortie sur COM1 }
  LinuxClip : AnsiString;
  ZBuf : Array[0..1023] Of Char;  { chaine ASCIIZ pour les API }

Procedure SetZ(Const S : AnsiString);
Var K, N : LongInt;
Begin
  N := Length(S);
  If N > 1000 Then N := 1000;
  For K := 1 To N Do ZBuf[K - 1] := S[K];
  ZBuf[N] := #0;
End;

{$IFDEF OS2PC}
{ octet sur le port serie COM1 (journal des essais /TEST) }
Procedure ComByte(C : LongInt);
Begin
  asm
    mov dx,3FDh
    mov ecx,200000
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

Procedure ComWrite(Const S : AnsiString);
{$IFDEF OS2PC}
Var K : LongInt;
{$ENDIF}
Begin
{$IFDEF OS2PC}
  For K := 1 To Length(S) Do
    If S[K] = #10 Then
    Begin
      ComByte(13); ComByte(10);
    End
    Else If S[K] <> #13 Then ComByte(Ord(S[K]));
{$ENDIF}
End;

{ ecriture brute sur un handle du noyau (ou un descripteur Linux) }
Procedure RawWrite(H : LongInt; P : Pointer; N : LongInt);
{$IFDEF OS2PC}
Var A, R, Essais : LongInt;
{$ENDIF}
Begin
  If N <= 0 Then Exit;
{$IFDEF OS2PC}
  Essais := 0;
  While N > 0 Do
  Begin
    A := 0;
    R := KWriteFile(H, LongInt(P), N, LongInt(@A), 0);
    If (A > 0) And (A <= N) Then
    Begin
      P := Pointer(LongInt(P) + A);
      Dec(N, A);
      Essais := 0;
    End
    Else
    Begin
      Inc(Essais);
      If (R = 0) Or (Essais > 50) Then Exit;
      DosSleep(1);
    End;
  End;
{$ELSE}
  fpWrite(H, P^, N);
{$ENDIF}
End;

{ texte sur la sortie standard (CR LF a la place de LF) }
Procedure StdOutS(Const S : AnsiString);
Var T : AnsiString; K, N : LongInt;
Begin
  If S = '' Then Exit;
  { /TEST : la sortie va seulement sur COM1 (la console serie du noyau
    recopie deja l'ecran de sa session : pas de double copie) }
  If TestCom Then
  Begin
    ComWrite(S);
    Exit;
  End;
{$IFDEF OS2PC}
  N := 0;
  For K := 1 To Length(S) Do If S[K] = #10 Then Inc(N);
  If N > 0 Then
  Begin
    SetLength(T, Length(S) + N);
    N := 0;
    For K := 1 To Length(S) Do
    Begin
      If (S[K] = #10) And ((K = 1) Or (S[K - 1] <> #13)) Then
      Begin
        Inc(N); T[N] := #13;
      End;
      Inc(N); T[N] := S[K];
    End;
    SetLength(T, N);
    RawWrite(KStdOut, @T[1], N);
  End
  Else RawWrite(KStdOut, @S[1], Length(S));
{$ELSE}
  RawWrite(1, @S[1], Length(S));
{$ENDIF}
End;

Procedure StdErrS(Const S : AnsiString);
Begin
  If S = '' Then Exit;
{$IFDEF OS2PC}
  StdOutS(S);
{$ELSE}
  RawWrite(2, @S[1], Length(S));
{$ENDIF}
End;

Function PlatIsConsole(H : LongInt) : Boolean;
{$IFDEF OS2PC}
Var T, A : LongInt;
{$ELSE}
Var Tio : Array[0..63] Of Byte;
{$ENDIF}
Begin
{$IFDEF OS2PC}
  T := 0; A := 0;
  If DosQueryHType(H, LongInt(@T), LongInt(@A)) <> 0 Then PlatIsConsole := True
  Else PlatIsConsole := (T And 255) = 1;
{$ELSE}
  PlatIsConsole := fpIoctl(H, $5401, @Tio) = 0;
{$ENDIF}
End;

Procedure PlatMaskFpu;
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

Procedure PlatInit;
Begin
{$IFDEF OS2PC}
  KStdIn := KGetStdHandle(-10);
  KStdOut := KGetStdHandle(-11);
  KStdErr := KGetStdHandle(-12);
  OutCon := PlatIsConsole(1);
  ErrCon := OutCon;
  InCon := PlatIsConsole(0);
{$ELSE}
  KStdIn := 0; KStdOut := 1; KStdErr := 2;
  OutCon := PlatIsConsole(1);
  ErrCon := PlatIsConsole(2);
  InCon := PlatIsConsole(0);
{$ENDIF}
  PlatMaskFpu;
End;

Function PlatTicks : LongInt;
{$IFNDEF OS2PC}
Var TV : TTimeVal;
{$ENDIF}
Begin
{$IFDEF OS2PC}
  PlatTicks := KTicks;
{$ELSE}
  fpGetTimeOfDay(@TV, Nil);
  PlatTicks := LongInt((TV.tv_sec Mod 1000000) * 1000 + TV.tv_usec Div 1000);
{$ENDIF}
End;

Procedure PlatSleep(Ms : LongInt);
{$IFNDEF OS2PC}
Var T, R : TimeSpec;
{$ENDIF}
Begin
  If Ms <= 0 Then Exit;
{$IFDEF OS2PC}
  DosSleep(Ms);
{$ELSE}
  T.tv_sec := Ms Div 1000;
  T.tv_nsec := (Ms Mod 1000) * 1000000;
  fpNanoSleep(@T, @R);
{$ENDIF}
End;

{ clavier : touche en attente ? }
Function PlatKeyPressed : Boolean;
{$IFNDEF OS2PC}
Var FDS : TFDSet; TV : TTimeVal;
{$ENDIF}
Begin
{$IFDEF OS2PC}
  PlatKeyPressed := KeyPressed;
{$ELSE}
  If Not InCon Then Begin PlatKeyPressed := False; Exit; End;
  fpFD_ZERO(FDS);
  fpFD_SET(0, FDS);
  TV.tv_sec := 0; TV.tv_usec := 0;
  PlatKeyPressed := fpSelect(1, @FDS, Nil, Nil, @TV) > 0;
{$ENDIF}
End;

{ touche : caractere (0..255), 256 + code de balayage, -1 : fin }
Function PlatReadKey : LongInt;
Var C : Char;
{$IFNDEF OS2PC}
    N : LongInt;
{$ENDIF}
Begin
{$IFDEF OS2PC}
  C := ReadKey;
  If C = #0 Then PlatReadKey := 256 + Ord(ReadKey)
  Else PlatReadKey := Ord(C);
{$ELSE}
  N := fpRead(0, C, 1);
  If N <= 0 Then PlatReadKey := -1 Else PlatReadKey := Ord(C);
{$ENDIF}
End;

{ ligne de l'entree standard redirigee ; False a la fin }
Function PlatReadLine(Var S : AnsiString) : Boolean;
Var C : Char; Any : Boolean; N : LongInt;
Begin
  S := '';
  Any := False;
  While True Do
  Begin
{$IFDEF OS2PC}
    N := 0;
    If KReadFile(KStdIn, LongInt(@C), 1, LongInt(@N), 0) = 0 Then N := 0;
{$ELSE}
    N := fpRead(0, C, 1);
{$ENDIF}
    If N <= 0 Then Break;
    Any := True;
    If C = #10 Then Break;
    If C = #26 Then Break;
    If C <> #13 Then S := S + C;
  End;
  PlatReadLine := Any;
End;

{ nombre de colonnes de l'ecran }
Function ScreenCols : LongInt;
{$IFDEF OS2PC}
Var M : Array[0..39] Of Byte; I, C : LongInt;
{$ENDIF}
Begin
{$IFDEF OS2PC}
  For I := 0 To 39 Do M[I] := 0;
  M[0] := 12;
  C := 0;
  If VioGetMode(LongInt(@M), 0) = 0 Then C := M[4] + M[5] * 256;
  If (C < 20) Or (C > 250) Then C := 80;
  ScreenCols := C;
{$ELSE}
  ScreenCols := 80;
{$ENDIF}
End;

{ retour au mode texte 80 x 25 apres un programme graphique }
Procedure TextModeBack;
{$IFDEF OS2PC}
Var M : Array[0..39] Of Byte; I : LongInt;
{$ENDIF}
Begin
{$IFDEF OS2PC}
  For I := 0 To 39 Do M[I] := 0;
  M[0] := 12;
  If VioGetMode(LongInt(@M), 0) = 0 Then
    If (M[2] And 2) <> 0 Then
    Begin
      For I := 0 To 39 Do M[I] := 0;
      M[0] := 8; M[2] := 1; M[3] := 4; M[4] := 80; M[6] := 25;
      VioSetMode(LongInt(@M), 0);
    End;
{$ENDIF}
End;

Function PlatGetEnv(Const N : AnsiString) : AnsiString;
{$IFDEF OS2PC}
Var Zn : Array[0..259] Of Char; Zv : Array[0..2047] Of Char; K, R : LongInt; S : AnsiString;
{$ELSE}
Var P : PChar;
{$ENDIF}
Begin
{$IFDEF OS2PC}
  For K := 1 To Length(N) Do If K < 250 Then Zn[K - 1] := UpCase(N[K]);
  If Length(N) < 250 Then Zn[Length(N)] := #0 Else Zn[249] := #0;
  R := KGetEnvironmentVariable(LongInt(@Zn), LongInt(@Zv), 2048);
  S := '';
  If (R > 0) And (R < 2048) Then
  Begin
    K := 0;
    While (K < R) And (Zv[K] <> #0) Do
    Begin
      S := S + Zv[K];
      Inc(K);
    End;
  End;
  PlatGetEnv := S;
{$ELSE}
  P := CGetEnv(PChar(N));
  If P = Nil Then PlatGetEnv := '' Else PlatGetEnv := AnsiString(P);
{$ENDIF}
End;

Procedure PlatSetEnv(Const N, V : AnsiString);
{$IFDEF OS2PC}
Var Zn : Array[0..259] Of Char; Zv : Array[0..1023] Of Char; K : LongInt;
{$ENDIF}
Begin
{$IFDEF OS2PC}
  For K := 1 To Length(N) Do If K < 250 Then Zn[K - 1] := UpCase(N[K]);
  If Length(N) < 250 Then Zn[Length(N)] := #0 Else Zn[249] := #0;
  For K := 1 To Length(V) Do If K < 1000 Then Zv[K - 1] := V[K];
  If Length(V) < 1000 Then Zv[Length(V)] := #0 Else Zv[999] := #0;
  If V = '' Then K := KSetEnvironmentVariable(LongInt(@Zn), 0)
  Else K := KSetEnvironmentVariable(LongInt(@Zn), LongInt(@Zv));
{$ELSE}
  If V = '' Then CUnSetEnv(PChar(N))
  Else CSetEnv(PChar(N), PChar(V), 1);
{$ENDIF}
End;

{ toutes les variables d'environnement "NOM=valeur" }
Procedure PlatEnvAll(Var L : TStrArr);
Var
{$IFDEF OS2PC}
  P : LongInt; S : AnsiString; B : PByteArr;
{$ENDIF}
  K : LongInt;
Begin
  SetLength(L, 0);
{$IFDEF OS2PC}
  P := KGetEnvironmentStrings;
  If P = 0 Then Exit;
  B := PByteArr(P);
  K := 0;
  While B^[K] <> 0 Do
  Begin
    S := '';
    While B^[K] <> 0 Do
    Begin
      S := S + Chr(B^[K]);
      Inc(K);
    End;
    Inc(K);
    SetLength(L, Length(L) + 1);
    L[High(L)] := S;
  End;
{$ELSE}
  For K := 1 To EnvCount Do
  Begin
    SetLength(L, Length(L) + 1);
    L[High(L)] := EnvStr(K);
  End;
{$ENDIF}
End;

Function PlatPid : LongInt;
Begin
{$IFDEF OS2PC}
  PlatPid := KGetCurrentProcessId;
{$ELSE}
  PlatPid := fpGetPid;
{$ENDIF}
End;

{ presse-papiers du noyau (texte) }
Function PlatClipGet : AnsiString;
{$IFDEF OS2PC}
Var N : LongInt; B : PByteArr; S : AnsiString;
{$ENDIF}
Begin
{$IFDEF OS2PC}
  N := KTaskCtl(141, 0, 0, 0);
  If N <= 0 Then Begin PlatClipGet := ''; Exit; End;
  GetMem(B, N + 16);
  KTaskCtl(141, LongInt(B), N + 8, 0);
  SetLength(S, N);
  Move(B^[0], S[1], N);
  FreeMem(B, N + 16);
  PlatClipGet := S;
{$ELSE}
  PlatClipGet := LinuxClip;
{$ENDIF}
End;

Procedure PlatClipSet(Const S : AnsiString);
Begin
{$IFDEF OS2PC}
  If S = '' Then KTaskCtl(140, 0, 0, 0)
  Else KTaskCtl(140, LongInt(@S[1]), Length(S), 0);
{$ELSE}
  LinuxClip := S;
{$ENDIF}
End;

{ unites presentes : bit 0 = A: ... }
Function PlatDrives : LongInt;
Begin
{$IFDEF OS2PC}
  PlatDrives := KTaskCtl(32, 0, 0, 0);
{$ELSE}
  PlatDrives := 4;
{$ENDIF}
End;

{ ---------- programmes externes ---------- }

{ lance la ligne de commande Cmd ; InF / OutF : fichiers pour l'entree et
  la sortie standard ('' : console) ; Code : code de retour ; False si le
  programme n'a pas pu etre lance (Err : code d'erreur du systeme) }
Function PlatRun(Const Cmd, InF, OutF : AnsiString; Var Code, Err : LongInt) : Boolean;
{$IFDEF OS2PC}
Var PInfo : Array[0..3] Of LongInt; Ok, C, R, Hi, Ho : LongInt;
    Zc : Array[0..299] Of Char; K : LongInt;
{$ELSE}
Var L : AnsiString;
{$ENDIF}
Begin
  PlatRun := False;
  Code := 0; Err := 0;
{$IFDEF OS2PC}
  Hi := -1; Ho := -1;
  If OutF <> '' Then
  Begin
    SetZ(OutF);
    Ho := KCreateFile(LongInt(@ZBuf), $40000000, 3, 0, 2, $80, 0);
    If Ho = -1 Then Begin Err := KGetLastError; Exit; End;
  End;
  If InF <> '' Then
  Begin
    SetZ(InF);
    Hi := KCreateFile(LongInt(@ZBuf), LongInt($80000000), 3, 0, 3, $80, 0);
    If Hi = -1 Then
    Begin
      Err := KGetLastError;
      If Ho <> -1 Then KCloseHandle(Ho);
      Exit;
    End;
  End;
  For K := 1 To Length(Cmd) Do If K < 299 Then Zc[K - 1] := Cmd[K];
  If Length(Cmd) < 299 Then Zc[Length(Cmd)] := #0 Else Zc[298] := #0;
  If Ho <> -1 Then R := KSetStdHandle(-11, Ho);
  If Hi <> -1 Then R := KSetStdHandle(-10, Hi);
  PInfo[0] := 0; PInfo[1] := 0; PInfo[2] := 0; PInfo[3] := 0;
  Ok := KCreateProcess(0, LongInt(@Zc[0]), 0, 0, 0, 0, 0, 0, 0, LongInt(@PInfo[0]));
  Err := KGetLastError;
  If Ho <> -1 Then R := KSetStdHandle(-11, KStdOut);
  If Hi <> -1 Then R := KSetStdHandle(-10, KStdIn);
  If Ok = 0 Then
  Begin
    If Err = 0 Then Err := 2;
    If Ho <> -1 Then KCloseHandle(Ho);
    If Hi <> -1 Then KCloseHandle(Hi);
    Exit;
  End;
  R := KWaitForSingleObject(PInfo[0], -1);
  C := 0;
  R := KGetExitCodeProcess(PInfo[0], LongInt(@C));
  R := KCloseHandle(PInfo[0]);
  If Ho <> -1 Then KCloseHandle(Ho);
  If Hi <> -1 Then KCloseHandle(Hi);
  TextModeBack;
  Code := C And 255;
  PlatRun := True;
{$ELSE}
  L := Cmd;
  If InF <> '' Then L := L + ' < ' + InF;
  If OutF <> '' Then L := L + ' > ' + OutF;
  Code := fpSystem(L);
  If Code <> -1 Then Code := (Code Shr 8) And 255;
  If Code = 127 Then Begin Err := 2; Exit; End;
  PlatRun := True;
{$ENDIF}
End;

{ processus : numero, fils, memoire (octets), session, temps processeur
  (tops de 10 ms), nom }
Function PlatProcInfo(Slot : LongInt; Var Pid, Thr, Mem, Ses, Cpu : LongInt; Var Name : AnsiString) : Boolean;
{$IFDEF OS2PC}
Var PB : Array[0..63] Of LongInt; K : LongInt; B : PByteArr;
{$ENDIF}
Begin
  PlatProcInfo := False;
  Name := '';
{$IFDEF OS2PC}
  For K := 0 To 63 Do PB[K] := 0;
  If KTaskCtl(35, Slot, LongInt(@PB), 0) <> 1 Then Exit;
  Pid := PB[0]; Thr := PB[2]; Cpu := PB[3]; Mem := PB[4]; Ses := PB[5];
  B := PByteArr(@PB[8]);
  K := 0;
  While (K < 120) And (B^[K] <> 0) Do
  Begin
    Name := Name + Chr(B^[K]);
    Inc(K);
  End;
  PlatProcInfo := True;
{$ELSE}
  If Slot <> 0 Then Exit;
  Pid := fpGetPid; Thr := 1; Cpu := 0; Mem := 0; Ses := 0;
  Name := 'zpshell';
  PlatProcInfo := True;
{$ENDIF}
End;

Function PlatKill(Pid : LongInt) : Boolean;
Begin
{$IFDEF OS2PC}
  PlatKill := KTaskCtl(5, Pid, 1, 0) >= 0;
{$ELSE}
  PlatKill := fpKill(Pid, 15) = 0;
{$ENDIF}
End;

{ memoire : totale, libre (Ko) }
Procedure PlatMem(Var TotKb, FreeKb : LongInt);
{$IFDEF OS2PC}
Var SI : Array[0..15] Of LongInt; K : LongInt;
{$ENDIF}
Begin
{$IFDEF OS2PC}
  For K := 0 To 15 Do SI[K] := 0;
  KTaskCtl(34, LongInt(@SI), 0, 0);
  TotKb := SI[3];
  FreeKb := SI[4];
{$ELSE}
  TotKb := 262144; FreeKb := 131072;
{$ENDIF}
End;

{ secondes depuis le demarrage }
Function PlatUptime : LongInt;
{$IFDEF OS2PC}
Var SI : Array[0..15] Of LongInt; K : LongInt;
{$ENDIF}
Begin
{$IFDEF OS2PC}
  For K := 0 To 15 Do SI[K] := 0;
  KTaskCtl(34, LongInt(@SI), 0, 0);
  PlatUptime := SI[0] Div 100;
{$ELSE}
  PlatUptime := 0;
{$ENDIF}
End;

{ ---------- reseau ---------- }

Var
  NetReady : Boolean;
  NetSock : LongInt;
  NetTls : Boolean;
  NetErr : AnsiString;

Function IpToStr(V : LongInt) : AnsiString; Forward;

{ adresse IPv4 d'un nom (ordre du reseau : octet 0 = premier nombre) ;
  0 si introuvable }
Function NetResolve(Const Host : AnsiString) : LongInt;
{$IFDEF OS2PC}
Var IP, H : LongInt; P : PLongArr; Q : PLongArr;
{$ELSE}
Var A, B, C, D, K, E, V, N : LongInt; S : AnsiString;
{$ENDIF}
Begin
  NetResolve := 0;
{$IFDEF OS2PC}
  If Not NetReady Then
  Begin
    NsockInit;
    NetReady := True;
  End;
  SetZ(Host);
  IP := Ninet_addr(LongInt(@ZBuf));
  If (IP = -1) Or (IP = 0) Then
  Begin
    H := Ngethostbyname(LongInt(@ZBuf));
    If H = 0 Then Exit;
    P := PLongArr(H + 16);
    Q := PLongArr(P^[0]);
    Q := PLongArr(Q^[0]);
    IP := Q^[0];
  End;
  NetResolve := IP;
{$ELSE}
  S := Host;
  If (S = 'localhost') Then S := '127.0.0.1';
  A := 0; B := 0; C := 0; D := 0; N := 0; V := 0;
  For K := 1 To Length(S) + 1 Do
  Begin
    If (K > Length(S)) Or (S[K] = '.') Then
    Begin
      Case N Of 0 : A := V; 1 : B := V; 2 : C := V; 3 : D := V; End;
      Inc(N); V := 0;
    End
    Else If (S[K] >= '0') And (S[K] <= '9') Then V := V * 10 + Ord(S[K]) - 48
    Else Exit;
  End;
  If N <> 4 Then Exit;
  E := A Or (B Shl 8) Or (C Shl 16) Or (D Shl 24);
  NetResolve := E;
{$ENDIF}
End;

{ connexion TCP ; True si reussie (NetSock) }
Function NetConnect(IP, Port : LongInt) : Boolean;
{$IFDEF OS2PC}
Var A : Array[0..15] Of Byte; S, I, R : LongInt;
{$ELSE}
Var SA : TInetSockAddr; S : LongInt;
{$ENDIF}
Begin
  NetConnect := False;
  NetTls := False;
{$IFDEF OS2PC}
  If Not NetReady Then
  Begin
    NsockInit;
    NetReady := True;
  End;
  S := Nsocket(2, 1, 6);
  If S = -1 Then Begin NetErr := 'impossible de cr'#130'er un socket'; Exit; End;
  For I := 0 To 15 Do A[I] := 0;
  A[0] := 16; A[1] := 2; A[2] := (Port Shr 8) And 255; A[3] := Port And 255;
  A[4] := IP And 255; A[5] := (IP Shr 8) And 255;
  A[6] := (IP Shr 16) And 255; A[7] := (IP Shr 24) And 255;
  R := Nconnect(S, LongInt(@A[0]), 16);
  If R <> 0 Then
  Begin
    Nsoclose(S);
    NetErr := 'connexion refus'#130'e';
    Exit;
  End;
  NetSock := S;
{$ELSE}
  S := fpSocket(AF_INET, SOCK_STREAM, 0);
  If S < 0 Then Begin NetErr := 'socket'; Exit; End;
  SA.sin_family := AF_INET;
  SA.sin_port := htons(Port);
  SA.sin_addr.s_addr := LongWord(IP);
  If fpConnect(S, @SA, SizeOf(SA)) <> 0 Then
  Begin
    CloseSocket(S);
    NetErr := 'connexion refus'#130'e';
    Exit;
  End;
  NetSock := S;
{$ENDIF}
  NetConnect := True;
End;

{ poignee de main TLS sur NetSock }
Function NetStartTls(Const Host : AnsiString) : Boolean;
{$IFDEF OS2PC}
Var K : LongInt; Eb : Array[0..255] Of Char; S : AnsiString;
{$ENDIF}
Begin
  NetStartTls := False;
{$IFDEF OS2PC}
  SetZ(Host);
  K := TlsOpen(NetSock, LongInt(@ZBuf));
  If K <> 1 Then
  Begin
    Eb[0] := #0;
    TlsError(LongInt(@Eb), 250);
    S := '';
    K := 0;
    While (K < 250) And (Eb[K] <> #0) Do
    Begin
      S := S + Eb[K];
      Inc(K);
    End;
    NetErr := 'TLS : ' + S;
    Exit;
  End;
  NetTls := True;
  NetStartTls := True;
{$ELSE}
  NetErr := 'HTTPS non disponible sous Linux (essais)';
{$ENDIF}
End;

Function NetSend(P : Pointer; N : LongInt) : Boolean;
Var R, K, M : LongInt;
Begin
  NetSend := False;
  K := 0;
  While K < N Do
  Begin
    M := N - K;
    If M > 16384 Then M := 16384;
{$IFDEF OS2PC}
    If NetTls Then R := TlsSend(1, LongInt(P) + K, M)
    Else R := Nsend(NetSock, LongInt(P) + K, M, 0);
{$ELSE}
    R := fpSend(NetSock, Pointer(PtrUInt(P) + PtrUInt(K)), M, 0);
{$ENDIF}
    If R <= 0 Then Exit;
    K := K + R;
  End;
  NetSend := True;
End;

Function NetSendStr(Const S : AnsiString) : Boolean;
Begin
  If S = '' Then Begin NetSendStr := True; Exit; End;
  NetSendStr := NetSend(@S[1], Length(S));
End;

{ recoit au plus N octets ; 0 : fin, -1 : erreur }
Function NetRecv(P : Pointer; N : LongInt) : LongInt;
Begin
{$IFDEF OS2PC}
  If NetTls Then NetRecv := TlsRecv(1, LongInt(P), N)
  Else NetRecv := Nrecv(NetSock, LongInt(P), N, 0);
{$ELSE}
  NetRecv := fpRecv(NetSock, P, N, 0);
{$ENDIF}
End;

Procedure NetClose;
Begin
  If NetSock <= 0 Then Exit;
{$IFDEF OS2PC}
  If NetTls Then TlsClose(1);
  Nshutdown(NetSock, 2);
  Nsoclose(NetSock);
{$ELSE}
  fpShutdown(NetSock, 2);
  CloseSocket(NetSock);
{$ENDIF}
  NetSock := 0;
  NetTls := False;
End;

{ echo ICMP : temps aller-retour en ms, -1 sans reponse ; Ttl rendu }
Function NetPing(IP, Seq, TimeoutMs : LongInt; Var Ttl : LongInt) : LongInt;
{$IFDEF OS2PC}
Var Pkt, Rep : Array[0..1599] Of Byte; Addr, From : Array[0..15] Of Byte;
    S, K, N, T0, Ihl, Id, AL, V, I : LongInt;
{$ENDIF}
Begin
  NetPing := -1;
  Ttl := 0;
{$IFDEF OS2PC}
  If Not NetReady Then
  Begin
    NsockInit;
    NetReady := True;
  End;
  For K := 0 To 15 Do Addr[K] := 0;
  Addr[0] := 16; Addr[1] := 2;
  Addr[4] := IP And 255; Addr[5] := (IP Shr 8) And 255;
  Addr[6] := (IP Shr 16) And 255; Addr[7] := (IP Shr 24) And 255;
  S := Nsocket(2, 3, 1);
  If S < 0 Then Exit;
  Id := (PlatTicks + PlatPid) And $FFFF;
  For K := 0 To 63 Do Pkt[K] := K And 255;
  Pkt[0] := 8; Pkt[1] := 0; Pkt[2] := 0; Pkt[3] := 0;
  Pkt[4] := Id Shr 8; Pkt[5] := Id And 255; Pkt[6] := (Seq Shr 8) And 255; Pkt[7] := Seq And 255;
  V := 0;
  I := 0;
  While I + 1 < 64 Do
  Begin
    V := V + (Pkt[I] Shl 8) + Pkt[I + 1];
    I := I + 2;
  End;
  While (V Shr 16) <> 0 Do V := (V And $FFFF) + (V Shr 16);
  V := (Not V) And $FFFF;
  Pkt[2] := V Shr 8; Pkt[3] := V And 255;
  T0 := PlatTicks;
  If Nsendto(S, LongInt(@Pkt), 64, 0, LongInt(@Addr), 16) <> 64 Then
  Begin
    Nsoclose(S);
    Exit;
  End;
  Repeat
    AL := 16;
    N := Nrecvfrom(S, LongInt(@Rep), 1600, 0, LongInt(@From), LongInt(@AL));
    If N > 28 Then
    Begin
      Ihl := (Rep[0] And 15) * 4;
      If (Rep[Ihl] = 0) And (((Rep[Ihl + 4] Shl 8) Or Rep[Ihl + 5]) = Id) And
         (((Rep[Ihl + 6] Shl 8) Or Rep[Ihl + 7]) = (Seq And $FFFF)) Then
      Begin
        NetPing := PlatTicks - T0;
        Ttl := Rep[8];
        N := -2;
      End;
    End;
  Until (N = -1) Or (N = -2) Or (PlatTicks - T0 > TimeoutMs);
  Nsoclose(S);
{$ENDIF}
End;

{ configuration IP : Info[1] adresse, [2] masque, [3] passerelle,
  [4] DNS, [5] DHCP, [6] lien ; Desc : carte ; rend 0 sans carte }
Function PlatIpInfo(Var Info : Array Of LongInt; Var Desc : AnsiString) : LongInt;
{$IFDEF OS2PC}
Var Txt : Array[0..255] Of Byte; K, St : LongInt;
{$ELSE}
Var K : LongInt;
{$ENDIF}
Begin
  Desc := '';
{$IFDEF OS2PC}
  For K := 0 To 15 Do Info[K] := 0;
  For K := 0 To 255 Do Txt[K] := 0;
  Info[10] := LongInt(@Txt); Info[11] := 255;
  St := NTcpipInfo(LongInt(@Info[0]));
  K := 0;
  While (K < 255) And (Txt[K] <> 0) Do
  Begin
    Desc := Desc + Chr(Txt[K]);
    Inc(K);
  End;
  PlatIpInfo := St;
{$ELSE}
  For K := 0 To 15 Do Info[K] := 0;
  Info[1] := $0A00020F; Info[2] := LongInt($FFFFFF00); Info[3] := $0A000202; Info[4] := $0A000203; Info[5] := 1; Info[6] := 1;
  Desc := 'Linux (essais), MAC 52:54:00:12:34:56';
  PlatIpInfo := 2;
{$ENDIF}
End;

{ ==================================================================== }
{ Partie 2 - Chaines, nombres et dates                                 }
{ ==================================================================== }

Var
  UpTab, LoTab : Array[0..255] Of Char;

Procedure InitCase;
Const
  { paires minuscule / majuscule de la page de code 850 }
  LoC : Array[0..24] Of Byte = (135, 129, 130, 131, 132, 133, 134, 136, 137, 138, 139, 140, 141, 145, 147, 148, 149,
                                150, 151, 160, 161, 162, 163, 164, 155);
  UpC : Array[0..24] Of Byte = (128, 154, 144, 182, 142, 183, 143, 210, 211, 212, 216, 215, 222, 146, 226, 153, 227,
                                234, 235, 181, 214, 224, 233, 165, 157);
Var K : LongInt;
Begin
  For K := 0 To 255 Do
  Begin
    UpTab[K] := Chr(K);
    LoTab[K] := Chr(K);
  End;
  For K := Ord('a') To Ord('z') Do
  Begin
    UpTab[K] := Chr(K - 32);
    LoTab[K - 32] := Chr(K);
  End;
  For K := 0 To 24 Do
  Begin
    UpTab[LoC[K]] := Chr(UpC[K]);
    LoTab[UpC[K]] := Chr(LoC[K]);
  End;
End;

Function UpStr(Const S : AnsiString) : AnsiString;
Var R : AnsiString; K : LongInt;
Begin
  R := '';
  SetLength(R, Length(S));
  For K := 1 To Length(S) Do R[K] := UpTab[Ord(S[K])];
  UpStr := R;
End;

Function LowStr(Const S : AnsiString) : AnsiString;
Var R : AnsiString; K : LongInt;
Begin
  R := '';
  SetLength(R, Length(S));
  For K := 1 To Length(S) Do R[K] := LoTab[Ord(S[K])];
  LowStr := R;
End;

Function SameText(Const A, B : AnsiString) : Boolean;
Var K : LongInt;
Begin
  SameText := False;
  If Length(A) <> Length(B) Then Exit;
  For K := 1 To Length(A) Do
    If UpTab[Ord(A[K])] <> UpTab[Ord(B[K])] Then Exit;
  SameText := True;
End;

{ comparaison sans egard a la casse : -1, 0, 1 }
Function CompareText(Const A, B : AnsiString) : LongInt;
Var K, N, X, Y : LongInt;
Begin
  N := Length(A);
  If Length(B) < N Then N := Length(B);
  For K := 1 To N Do
  Begin
    X := Ord(UpTab[Ord(A[K])]);
    Y := Ord(UpTab[Ord(B[K])]);
    If X <> Y Then
    Begin
      If X < Y Then CompareText := -1 Else CompareText := 1;
      Exit;
    End;
  End;
  If Length(A) < Length(B) Then CompareText := -1
  Else If Length(A) > Length(B) Then CompareText := 1
  Else CompareText := 0;
End;

Function CompareStrC(Const A, B : AnsiString) : LongInt;
Begin
  If A < B Then CompareStrC := -1
  Else If A > B Then CompareStrC := 1
  Else CompareStrC := 0;
End;

Function IStr(V : LongInt) : AnsiString;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

Function PosI(Const Sub, S : AnsiString) : LongInt;
Begin
  PosI := Pos(UpStr(Sub), UpStr(S));
End;

{ Pos a partir de la position From }
Function PosFrom(Const Sub, S : AnsiString; From : LongInt) : LongInt;
Var K, L, M : LongInt; Ok : Boolean;
Begin
  PosFrom := 0;
  L := Length(Sub);
  If L = 0 Then Begin PosFrom := From; Exit; End;
  If From < 1 Then From := 1;
  For K := From To Length(S) - L + 1 Do
    If S[K] = Sub[1] Then
    Begin
      Ok := True;
      For M := 2 To L Do
        If S[K + M - 1] <> Sub[M] Then Begin Ok := False; Break; End;
      If Ok Then Begin PosFrom := K; Exit; End;
    End;
End;

Function StartsI(Const S, P : AnsiString) : Boolean;
Begin
  StartsI := SameText(Copy(S, 1, Length(P)), P);
End;

Function EndsI(Const S, P : AnsiString) : Boolean;
Begin
  EndsI := (Length(S) >= Length(P)) And SameText(Copy(S, Length(S) - Length(P) + 1, Length(P)), P);
End;

Function IsWs(C : Char) : Boolean;
Begin
  IsWs := (C = ' ') Or (C = #9) Or (C = #10) Or (C = #13) Or (C = #11) Or (C = #12) Or (C = #255);
End;

Function TrimS(Const S : AnsiString) : AnsiString;
Var A, B : LongInt;
Begin
  A := 1; B := Length(S);
  While (A <= B) And IsWs(S[A]) Do Inc(A);
  While (B >= A) And IsWs(S[B]) Do Dec(B);
  TrimS := Copy(S, A, B - A + 1);
End;

Function TrimL(Const S : AnsiString) : AnsiString;
Var A : LongInt;
Begin
  A := 1;
  While (A <= Length(S)) And IsWs(S[A]) Do Inc(A);
  TrimL := Copy(S, A, Length(S));
End;

Function TrimR(Const S : AnsiString) : AnsiString;
Var B : LongInt;
Begin
  B := Length(S);
  While (B >= 1) And IsWs(S[B]) Do Dec(B);
  TrimR := Copy(S, 1, B);
End;

{ chaine d'un octet : Chr(0) converti en chaine donne une chaine vide
  avec OS2PC ; les donnees binaires (ZIP, UTF-16, octets) passent par ici }
Function ChrS(B : LongInt) : AnsiString;
Var R : AnsiString;
Begin
  SetLength(R, 1);
  R[1] := Chr(B And 255);
  ChrS := R;
End;

Function RepStr(Const S : AnsiString; N : LongInt) : AnsiString;
Var R : AnsiString; K : LongInt;
Begin
  R := '';
  For K := 1 To N Do R := R + S;
  RepStr := R;
End;

Function Spaces(N : LongInt) : AnsiString;
Var R : AnsiString; K : LongInt;
Begin
  If N <= 0 Then Begin Spaces := ''; Exit; End;
  SetLength(R, N);
  For K := 1 To N Do R[K] := ' ';
  Spaces := R;
End;

Function PadR(Const S : AnsiString; N : LongInt) : AnsiString;
Begin
  If Length(S) >= N Then PadR := S Else PadR := S + Spaces(N - Length(S));
End;

Function PadL(Const S : AnsiString; N : LongInt) : AnsiString;
Begin
  If Length(S) >= N Then PadL := S Else PadL := Spaces(N - Length(S)) + S;
End;

{ remplace toutes les occurrences (CaseI : sans egard a la casse) }
Function ReplaceAll(Const S, A, B : AnsiString; CaseI : Boolean) : AnsiString;
Var R, U, UA : AnsiString; K, L : LongInt;
Begin
  If A = '' Then Begin ReplaceAll := S; Exit; End;
  R := '';
  L := Length(A);
  If CaseI Then
  Begin
    U := UpStr(S); UA := UpStr(A);
  End
  Else
  Begin
    U := S; UA := A;
  End;
  K := 1;
  While K <= Length(S) Do
  Begin
    If (U[K] = UA[1]) And (Copy(U, K, L) = UA) Then
    Begin
      R := R + B;
      K := K + L;
    End
    Else
    Begin
      R := R + S[K];
      Inc(K);
    End;
  End;
  ReplaceAll := R;
End;

Const
  HexD : Array[0..15] Of Char = ('0', '1', '2', '3', '4', '5', '6', '7', '8', '9', 'A', 'B', 'C', 'D', 'E', 'F');

Function HexStr(V : LongInt; Digits : LongInt) : AnsiString;
Var R : AnsiString; K : LongInt; U : LongWord;
Begin
  R := '';
  U := LongWord(V);
  Repeat
    R := HexD[U And 15] + R;
    U := U Shr 4;
  Until U = 0;
  While Length(R) < Digits Do R := '0' + R;
  HexStr := R;
End;

Function HexVal(C : Char) : LongInt;
Begin
  If (C >= '0') And (C <= '9') Then HexVal := Ord(C) - 48
  Else If (C >= 'a') And (C <= 'f') Then HexVal := Ord(C) - 87
  Else If (C >= 'A') And (C <= 'F') Then HexVal := Ord(C) - 55
  Else HexVal := -1;
End;

Function IpToStr(V : LongInt) : AnsiString;
Begin
  IpToStr := IStr(V And 255) + '.' + IStr((V Shr 8) And 255) + '.' + IStr((V Shr 16) And 255) + '.' +
             IStr((V Shr 24) And 255);
End;

{ adresse en ordre de l'hote (premier nombre dans l'octet de poids fort) }
Function HostIpStr(V : LongInt) : AnsiString;
Begin
  HostIpStr := IStr((V Shr 24) And 255) + '.' + IStr((V Shr 16) And 255) + '.' + IStr((V Shr 8) And 255) + '.' +
               IStr(V And 255);
End;

Function IsDigit(C : Char) : Boolean;
Begin
  IsDigit := (C >= '0') And (C <= '9');
End;

Function IsAlpha(C : Char) : Boolean;
Begin
  IsAlpha := ((C >= 'a') And (C <= 'z')) Or ((C >= 'A') And (C <= 'Z')) Or (C = '_') Or (Ord(C) >= 128);
End;

Function IsAlnum(C : Char) : Boolean;
Begin
  IsAlnum := IsAlpha(C) Or IsDigit(C);
End;

{ decoupe S selon le caractere Sep }
Procedure SplitChar(Const S : AnsiString; Sep : Char; Var L : TStrArr);
Var K, A : LongInt;
Begin
  SetLength(L, 0);
  A := 1;
  For K := 1 To Length(S) + 1 Do
    If (K > Length(S)) Or (S[K] = Sep) Then
    Begin
      SetLength(L, Length(L) + 1);
      L[High(L)] := Copy(S, A, K - A);
      A := K + 1;
    End;
End;

{ lignes d'un texte (CR LF, LF ou CR) ; la derniere ligne vide n'est pas
  rendue }
Procedure SplitLines(Const S : AnsiString; Var L : TStrArr);
Var K, A, N : LongInt;
Begin
  SetLength(L, 0);
  N := 0;
  A := 1;
  K := 1;
  While K <= Length(S) Do
  Begin
    If (S[K] = #10) Or (S[K] = #13) Then
    Begin
      If N >= Length(L) Then SetLength(L, N * 2 + 16);
      L[N] := Copy(S, A, K - A);
      Inc(N);
      If (S[K] = #13) And (K < Length(S)) And (S[K + 1] = #10) Then Inc(K);
      A := K + 1;
    End;
    Inc(K);
  End;
  If A <= Length(S) Then
  Begin
    If N >= Length(L) Then SetLength(L, N + 1);
    L[N] := Copy(S, A, Length(S));
    Inc(N);
  End;
  SetLength(L, N);
End;

{ ---------- nombres ---------- }

Var
  P10 : Array[0..22] Of Double;

Procedure InitPow10;
Var K : LongInt;
Begin
  P10[0] := 1.0;
  For K := 1 To 22 Do P10[K] := P10[K - 1] * 10.0;
End;

Function Pow10(E : LongInt) : Double;
Var R : Double;
Begin
  If (E >= 0) And (E <= 22) Then Begin Pow10 := P10[E]; Exit; End;
  If (E < 0) And (E >= -22) Then Begin Pow10 := 1.0 / P10[-E]; Exit; End;
  R := 1.0;
  If E > 0 Then
    While E > 0 Do
    Begin
      If E >= 22 Then Begin R := R * P10[22]; Dec(E, 22); End
      Else Begin R := R * P10[E]; E := 0; End;
      If R > 1.0E300 Then Break;
    End
  Else
    While E < 0 Do
    Begin
      If E <= -22 Then Begin R := R / P10[22]; Inc(E, 22); End
      Else Begin R := R / P10[-E]; E := 0; End;
      If R < 1.0E-300 Then Break;
    End;
  Pow10 := R;
End;

Function IsNaN(D : Double) : Boolean;
Begin
  IsNaN := Not (D = D);
End;

Function IsInf(D : Double) : Boolean;
Begin
  IsInf := (D > 1.7976931348623157E308) Or (D < -1.7976931348623157E308);
End;

{ partie entiere d'un reel quelconque (sans debordement) }
Function FloorD(D : Double) : Double;
Var R : Double;
Begin
  R := Int(D);
  If (R > D) Then R := R - 1.0;
  FloorD := R;
End;

{ arrondi au plus proche, a egalite vers le pair (comme .NET) }
Function RoundEven(D : Double) : Double;
Var F, R : Double;
Begin
  F := FloorD(D);
  R := D - F;
  If R > 0.5 Then F := F + 1.0
  Else If R = 0.5 Then
  Begin
    If Frac(F / 2.0) <> 0 Then F := F + 1.0;
  End;
  RoundEven := F;
End;

{ arrondi .NET "AwayFromZero" }
Function RoundAway(D : Double) : Double;
Begin
  If D >= 0 Then RoundAway := FloorD(D + 0.5)
  Else RoundAway := -FloorD(-D + 0.5);
End;

{ chiffres significatifs : Nd chiffres de D (> 0) ; E = exposant decimal
  du premier chiffre }
Procedure DigitsOf(D : Double; Nd : LongInt; Var Dig : AnsiString; Var E : LongInt);
Var Sc, R, Lim, Hi, Lo : Double; K : LongInt; A, B : AnsiString;
Begin
  E := Trunc(FloorD(Ln(D) / Ln(10.0)));
  Lim := Pow10(Nd);
  If Nd - 1 - E >= 0 Then Sc := D * Pow10(Nd - 1 - E) Else Sc := D / Pow10(E - Nd + 1);
  { correction de l'estimation de l'exposant }
  If Sc >= Lim Then
  Begin
    Inc(E);
    If Nd - 1 - E >= 0 Then Sc := D * Pow10(Nd - 1 - E) Else Sc := D / Pow10(E - Nd + 1);
  End
  Else If Sc < Lim / 10.0 Then
  Begin
    Dec(E);
    If Nd - 1 - E >= 0 Then Sc := D * Pow10(Nd - 1 - E) Else Sc := D / Pow10(E - Nd + 1);
  End;
  R := RoundEven(Sc);
  If R >= Lim Then
  Begin
    R := RoundEven(R / 10.0);
    Inc(E);
  End;
  Hi := Int(R / 1.0E8);
  Lo := R - Hi * 1.0E8;
  If Hi > 0 Then
  Begin
    A := IStr(Trunc(Hi));
    B := IStr(Trunc(Lo + 0.5));
    While Length(B) < 8 Do B := '0' + B;
    Dig := A + B;
  End
  Else Dig := IStr(Trunc(Lo + 0.5));
  While Length(Dig) < Nd Do Dig := Dig + '0';
  K := Length(Dig);
  If K > Nd Then Dig := Copy(Dig, 1, Nd);
End;

{ reel -> texte, comme l'affichage de PowerShell (15 chiffres) }
Function NumStrP(D : Double; Prec : LongInt) : AnsiString;
Var Dig, R : AnsiString; E, K : LongInt; Neg : Boolean;
Begin
  If IsNaN(D) Then Begin NumStrP := 'NaN'; Exit; End;
  If D > 1.7976931348623157E308 Then Begin NumStrP := 'Infinity'; Exit; End;
  If D < -1.7976931348623157E308 Then Begin NumStrP := '-Infinity'; Exit; End;
  If D = 0 Then Begin NumStrP := '0'; Exit; End;
  Neg := D < 0;
  If Neg Then D := -D;
  DigitsOf(D, Prec, Dig, E);
  K := Length(Dig);
  While (K > 1) And (Dig[K] = '0') Do Dec(K);
  Dig := Copy(Dig, 1, K);
  If (E >= Prec) Or (E < -5) Then
  Begin
    R := Dig[1];
    If Length(Dig) > 1 Then R := R + '.' + Copy(Dig, 2, Length(Dig));
    If E < 0 Then R := R + 'E-' Else R := R + 'E+';
    If Abs(E) < 10 Then R := R + '0';
    R := R + IStr(Abs(E));
  End
  Else If E < 0 Then
    R := '0.' + RepStr('0', -E - 1) + Dig
  Else
  Begin
    If Length(Dig) <= E + 1 Then R := Dig + RepStr('0', E + 1 - Length(Dig))
    Else R := Copy(Dig, 1, E + 1) + '.' + Copy(Dig, E + 2, Length(Dig));
  End;
  If Neg Then R := '-' + R;
  NumStrP := R;
End;

Function NumStr(D : Double) : AnsiString;
Begin
  NumStr := NumStrP(D, 15);
End;

{ reel avec N decimales fixes (format F, N) ; Group : separateur de milliers }
Function FixStr(D : Double; N : LongInt; Group : Boolean) : AnsiString;
Var Neg : Boolean; Sc, Ip, Fp : Double; IS_, FS, R : AnsiString; K, C : LongInt;
Begin
  If IsNaN(D) Then Begin FixStr := 'NaN'; Exit; End;
  If IsInf(D) Then Begin FixStr := NumStr(D); Exit; End;
  If N < 0 Then N := 0;
  If N > 15 Then N := 15;
  Neg := D < 0;
  If Neg Then D := -D;
  Sc := RoundAway(D * Pow10(N));
  Ip := Int(Sc / Pow10(N));
  Fp := Sc - Ip * Pow10(N);
  If Fp < 0 Then Fp := 0;
  { partie entiere : chiffres par tranches de 9 }
  If Ip < 1.0E9 Then IS_ := IStr(Trunc(Ip))
  Else
  Begin
    IS_ := '';
    While Ip >= 1.0 Do
    Begin
      Sc := Ip - Int(Ip / 10.0) * 10.0;
      IS_ := Chr(48 + Trunc(Sc + 0.5) Mod 10) + IS_;
      Ip := Int(Ip / 10.0);
    End;
    If IS_ = '' Then IS_ := '0';
  End;
  If N > 0 Then
  Begin
    If Fp < 1.0E9 Then FS := IStr(Trunc(Fp + 0.5))
    Else
    Begin
      FS := '';
      For K := 1 To N Do
      Begin
        Sc := Fp - Int(Fp / 10.0) * 10.0;
        FS := Chr(48 + Trunc(Sc + 0.5) Mod 10) + FS;
        Fp := Int(Fp / 10.0);
      End;
    End;
    While Length(FS) < N Do FS := '0' + FS;
  End
  Else FS := '';
  If Group Then
  Begin
    R := '';
    C := 0;
    For K := Length(IS_) DownTo 1 Do
    Begin
      If (C > 0) And (C Mod 3 = 0) Then R := ',' + R;
      R := IS_[K] + R;
      Inc(C);
    End;
    IS_ := R;
  End;
  R := IS_;
  If N > 0 Then R := R + '.' + FS;
  If Neg And (Pos('1', R + FS) + Pos('2', R) + Pos('3', R) + Pos('4', R) + Pos('5', R) + Pos('6', R) + Pos('7', R) +
     Pos('8', R) + Pos('9', R) > 0) Then R := '-' + R;
  FixStr := R;
End;

{ texte -> nombre (entier si possible) ; accepte espaces, signe, 0x,
  decimales, exposant, suffixes kb mb gb tb pb, l et d }
Function ParseNum(Const S0 : AnsiString; Var IsInt : Boolean; Var IV : LongInt; Var DV : Double) : Boolean;
Var S : AnsiString; K, L, Dec_, Ex, ExS, Nd : LongInt; Neg, AnyD, IsReal : Boolean; M, Mul : Double;
    Suf : AnsiString;
Begin
  ParseNum := False;
  IsInt := False; IV := 0; DV := 0;
  S := TrimS(S0);
  L := Length(S);
  If L = 0 Then Exit;
  K := 1;
  Neg := False;
  If (S[K] = '-') Or (S[K] = '+') Then
  Begin
    Neg := S[K] = '-';
    Inc(K);
  End;
  If K > L Then Exit;
  Mul := 1.0;
  { suffixe multiplicateur }
  Suf := LowStr(Copy(S, L - 1, 2));
  If (L - K >= 2) And ((Suf = 'kb') Or (Suf = 'mb') Or (Suf = 'gb') Or (Suf = 'tb') Or (Suf = 'pb')) Then
  Begin
    If Suf = 'kb' Then Mul := 1024.0
    Else If Suf = 'mb' Then Mul := 1048576.0
    Else If Suf = 'gb' Then Mul := 1073741824.0
    Else If Suf = 'tb' Then Mul := 1099511627776.0
    Else Mul := 1125899906842624.0;
    L := L - 2;
  End;
  IsReal := False;
  If (L > K) And ((S[L] = 'l') Or (S[L] = 'L')) Then Dec(L)
  Else If (L > K) And ((S[L] = 'd') Or (S[L] = 'D')) And Not ((K + 1 <= L) And (S[K] = '0') And
          ((S[K + 1] = 'x') Or (S[K + 1] = 'X'))) Then
  Begin
    Dec(L);
    IsReal := True;
  End;
  M := 0;
  { hexadecimal }
  If (K + 1 <= L) And (S[K] = '0') And ((S[K + 1] = 'x') Or (S[K + 1] = 'X')) Then
  Begin
    K := K + 2;
    If K > L Then Exit;
    While K <= L Do
    Begin
      If HexVal(S[K]) < 0 Then Exit;
      M := M * 16.0 + HexVal(S[K]);
      Inc(K);
    End;
    { 0xFFFFFFFF : -1 comme un Int32 }
    If (M >= 2147483648.0) And (M <= 4294967295.0) Then M := M - 4294967296.0;
    If Neg Then M := -M;
    M := M * Mul;
    If (M >= -2147483648.0) And (M <= 2147483647.0) And (Frac(M) = 0) Then
    Begin
      IsInt := True;
      IV := Trunc(M);
    End;
    DV := M;
    ParseNum := True;
    Exit;
  End;
  Dec_ := 0; AnyD := False; Nd := 0;
  While (K <= L) And IsDigit(S[K]) Do
  Begin
    If Nd < 18 Then M := M * 10.0 + (Ord(S[K]) - 48) Else Inc(Dec_, -1);
    If (Nd > 0) Or (S[K] <> '0') Then Inc(Nd);
    AnyD := True;
    Inc(K);
  End;
  If (K <= L) And (S[K] = '.') Then
  Begin
    IsReal := True;
    Inc(K);
    While (K <= L) And IsDigit(S[K]) Do
    Begin
      If Nd < 18 Then
      Begin
        M := M * 10.0 + (Ord(S[K]) - 48);
        Inc(Dec_);
      End;
      If (Nd > 0) Or (S[K] <> '0') Then Inc(Nd);
      AnyD := True;
      Inc(K);
    End;
  End;
  If Not AnyD Then Exit;
  Ex := 0;
  If (K <= L) And ((S[K] = 'e') Or (S[K] = 'E')) Then
  Begin
    IsReal := True;
    Inc(K);
    ExS := 1;
    If (K <= L) And ((S[K] = '-') Or (S[K] = '+')) Then
    Begin
      If S[K] = '-' Then ExS := -1;
      Inc(K);
    End;
    If (K > L) Or Not IsDigit(S[K]) Then Exit;
    While (K <= L) And IsDigit(S[K]) Do
    Begin
      If Ex < 10000 Then Ex := Ex * 10 + Ord(S[K]) - 48;
      Inc(K);
    End;
    Ex := Ex * ExS;
  End;
  If K <= L Then Exit;
  Ex := Ex - Dec_;
  If Ex > 0 Then M := M * Pow10(Ex)
  Else If Ex < 0 Then M := M / Pow10(-Ex);
  If Neg Then M := -M;
  M := M * Mul;
  DV := M;
  If (Not IsReal) And (M >= -2147483648.0) And (M <= 2147483647.0) Then
  Begin
    IsInt := True;
    IV := Trunc(M);
  End;
  ParseNum := True;
End;

{ ---------- dates (jours depuis le 1er janvier de l'an 1) ---------- }

Const
  JourFr : Array[0..6] Of String[10] = ('dimanche', 'lundi', 'mardi', 'mercredi', 'jeudi', 'vendredi', 'samedi');
  JourEn : Array[0..6] Of String[10] = ('Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday');
  MoisFr : Array[1..12] Of String[10] = ('janvier', 'f'#130'vrier', 'mars', 'avril', 'mai', 'juin', 'juillet',
    'ao'#150't', 'septembre', 'octobre', 'novembre', 'd'#130'cembre');
  MoisAbr : Array[1..12] Of String[6] = ('janv.', 'f'#130'vr.', 'mars', 'avr.', 'mai', 'juin', 'juil.', 'ao'#150't',
    'sept.', 'oct.', 'nov.', 'd'#130'c.');
  MoisEn : Array[1..12] Of String[10] = ('January', 'February', 'March', 'April', 'May', 'June', 'July', 'August',
    'September', 'October', 'November', 'December');

Function IsLeap(Y : LongInt) : Boolean;
Begin
  IsLeap := ((Y Mod 4 = 0) And (Y Mod 100 <> 0)) Or (Y Mod 400 = 0);
End;

Function DaysInMonth(Y, M : LongInt) : LongInt;
Const DM : Array[1..12] Of Byte = (31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31);
Begin
  If (M < 1) Or (M > 12) Then Begin DaysInMonth := 30; Exit; End;
  If (M = 2) And IsLeap(Y) Then DaysInMonth := 29 Else DaysInMonth := DM[M];
End;

{ nombre de jours entre le 1er janvier de l'an 1 et la date }
Function DayNum(Y, M, D : LongInt) : LongInt;
Var Era, Yoe, Doy, Doe, Mp : LongInt;
Begin
  If M <= 2 Then Dec(Y);
  If Y >= 0 Then Era := Y Div 400 Else Era := (Y - 399) Div 400;
  Yoe := Y - Era * 400;
  If M > 2 Then Mp := M - 3 Else Mp := M + 9;
  Doy := (153 * Mp + 2) Div 5 + D - 1;
  Doe := Yoe * 365 + Yoe Div 4 - Yoe Div 100 + Doy;
  { jours depuis le 1er mars de l'an 0, ramenes au 1er janvier de l'an 1 }
  DayNum := Era * 146097 + Doe - 306;
End;

Procedure CivilOf(Z : LongInt; Var Y, M, D : LongInt);
Var Era, Doe, Yoe, Doy, Mp : LongInt;
Begin
  Z := Z + 306;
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

Function DateMake(Y, Mo, D, H, Mi, S, Ms : LongInt) : Double;
Begin
  DateMake := DayNum(Y, Mo, D) + (H * 3600000.0 + Mi * 60000.0 + S * 1000.0 + Ms) / 86400000.0;
End;

Procedure DateSplit(T : Double; Var Y, Mo, D, H, Mi, S, Ms : LongInt);
Var Dn : LongInt; F : Double; Tot : LongInt;
Begin
  Dn := Trunc(FloorD(T));
  F := T - Dn;
  Tot := Trunc(F * 86400000.0 + 0.5);
  If Tot >= 86400000 Then
  Begin
    Inc(Dn);
    Tot := Tot - 86400000;
  End;
  CivilOf(Dn, Y, Mo, D);
  H := Tot Div 3600000;
  Mi := (Tot Div 60000) Mod 60;
  S := (Tot Div 1000) Mod 60;
  Ms := Tot Mod 1000;
End;

{ jour de la semaine : 0 dimanche ... 6 samedi }
Function DateDow(T : Double) : LongInt;
Begin
  DateDow := (Trunc(FloorD(T)) + 1) Mod 7;
End;

Function DateNow : Double;
Var Y, Mo, D, Dw, H, Mi, S, Cs : Word;
Begin
  GetDate(Y, Mo, D, Dw);
  GetTime(H, Mi, S, Cs);
  DateNow := DateMake(Y, Mo, D, H, Mi, S, Cs * 10);
End;

Function Pad2(V : LongInt) : AnsiString;
Begin
  If V < 10 Then Pad2 := '0' + IStr(V) Else Pad2 := IStr(V);
End;

Function PadN(V, N : LongInt) : AnsiString;
Var S : AnsiString;
Begin
  S := IStr(V);
  While Length(S) < N Do S := '0' + S;
  PadN := S;
End;

{ format personnalise de date (.NET : yyyy MM dd HH mm ss fff tt...) }
Function DateFmt(T : Double; Const F0 : AnsiString) : AnsiString;
Var Y, Mo, D, H, Mi, S, Ms, K, N : LongInt; R, F : AnsiString; C : Char;
Begin
  DateSplit(T, Y, Mo, D, H, Mi, S, Ms);
  F := F0;
  { formats standard }
  If Length(F) = 1 Then
    Case F[1] Of
      'd' : F := 'dd/MM/yyyy';
      'D' : F := 'dddd d MMMM yyyy';
      't' : F := 'HH:mm';
      'T' : F := 'HH:mm:ss';
      'g' : F := 'dd/MM/yyyy HH:mm';
      'G' : F := 'dd/MM/yyyy HH:mm:ss';
      'f' : F := 'dddd d MMMM yyyy HH:mm';
      'F' : F := 'dddd d MMMM yyyy HH:mm:ss';
      's' : F := 'yyyy''-''MM''-''dd''T''HH'':''mm'':''ss';
      'u' : F := 'yyyy''-''MM''-''dd HH'':''mm'':''ss''Z''';
      'o', 'O' : F := 'yyyy''-''MM''-''dd''T''HH'':''mm'':''ss''.''fffffff';
      'M', 'm' : F := 'd MMMM';
      'Y', 'y' : F := 'MMMM yyyy';
      'r', 'R' : F := 'ddd, dd MMM yyyy HH'':''mm'':''ss ''GMT''';
    End;
  R := '';
  K := 1;
  While K <= Length(F) Do
  Begin
    C := F[K];
    N := 1;
    While (K + N <= Length(F)) And (F[K + N] = C) Do Inc(N);
    Case C Of
      'y' :
        If N <= 2 Then R := R + Pad2(Y Mod 100) Else R := R + PadN(Y, N);
      'M' :
        If N = 1 Then R := R + IStr(Mo)
        Else If N = 2 Then R := R + Pad2(Mo)
        Else If N = 3 Then R := R + MoisAbr[Mo]
        Else R := R + MoisFr[Mo];
      'd' :
        If N = 1 Then R := R + IStr(D)
        Else If N = 2 Then R := R + Pad2(D)
        Else If N = 3 Then R := R + Copy(JourFr[DateDow(T)], 1, 3) + '.'
        Else R := R + JourFr[DateDow(T)];
      'H' : If N = 1 Then R := R + IStr(H) Else R := R + Pad2(H);
      'h' :
        Begin
          If N = 1 Then
          Begin
            If H Mod 12 = 0 Then R := R + '12' Else R := R + IStr(H Mod 12);
          End
          Else
          Begin
            If H Mod 12 = 0 Then R := R + '12' Else R := R + Pad2(H Mod 12);
          End;
        End;
      'm' : If N = 1 Then R := R + IStr(Mi) Else R := R + Pad2(Mi);
      's' : If N = 1 Then R := R + IStr(S) Else R := R + Pad2(S);
      'f', 'F' :
        Begin
          If N = 1 Then R := R + IStr(Ms Div 100)
          Else If N = 2 Then R := R + Pad2(Ms Div 10)
          Else R := R + PadN(Ms, 3) + RepStr('0', N - 3);
        End;
      't' :
        Begin
          If H < 12 Then R := R + Copy('AM', 1, N) Else R := R + Copy('PM', 1, N);
        End;
      'z' :
        Begin
          If N = 1 Then R := R + '+0' Else If N = 2 Then R := R + '+00' Else R := R + '+00:00';
        End;
      'K' : ;
      '''', '"' :
        Begin
          N := 1;
          Inc(K);
          While (K <= Length(F)) And (F[K] <> C) Do
          Begin
            R := R + F[K];
            Inc(K);
          End;
        End;
      '\' :
        Begin
          If K < Length(F) Then R := R + F[K + 1];
          N := 2;
        End;
    Else
      R := R + RepStr(C, N);
    End;
    K := K + N;
  End;
  DateFmt := R;
End;

{ date pour l'affichage (comme Get-Date en francais) }
Function DateLong(T : Double) : AnsiString;
Begin
  DateLong := DateFmt(T, 'dddd d MMMM yyyy HH:mm:ss');
End;

{ date dans une chaine : format invariant MM/dd/yyyy HH:mm:ss }
Function DateInv(T : Double) : AnsiString;
Begin
  DateInv := DateFmt(T, 'MM/dd/yyyy HH:mm:ss');
End;

{ texte -> date ; formats ISO (2026-12-20, 2026-12-20T10:30:00), a/b/c
  (jour/mois/annee si le premier nombre depasse 12, sinon mois/jour/annee
  comme le format invariant), heure seule, noms de mois anglais et
  francais (20 decembre 2026, December 20 2026) }
Function ParseDate(Const S0 : AnsiString; Var T : Double) : Boolean;
Var S, W : AnsiString; Num : Array[0..7] Of LongInt; Sep : Array[0..7] Of Char; NN, K, V, Y, Mo, D, H, Mi, Sec,
    Ms, MName, J, Base : LongInt; Pm, Am, IsoT : Boolean;
Begin
  ParseDate := False;
  S := LowStr(TrimS(S0));
  If S = '' Then Exit;
  NN := 0; MName := 0; Pm := False; Am := False; Ms := 0; IsoT := False;
  K := 1;
  While K <= Length(S) Do
  Begin
    If IsDigit(S[K]) Then
    Begin
      V := 0;
      J := 0;
      While (K <= Length(S)) And IsDigit(S[K]) Do
      Begin
        If J < 9 Then V := V * 10 + Ord(S[K]) - 48;
        Inc(J);
        Inc(K);
      End;
      If (NN > 0) And (Sep[NN - 1] = '.') And (NN >= 6) Then
      Begin
        { fraction de seconde }
        While J > 3 Do Begin V := V Div 10; Dec(J); End;
        While J < 3 Do Begin V := V * 10; Inc(J); End;
        Ms := V;
        Continue;
      End;
      If NN < 8 Then
      Begin
        Num[NN] := V;
        If K <= Length(S) Then Sep[NN] := S[K] Else Sep[NN] := ' ';
        Inc(NN);
      End;
    End
    Else If IsAlpha(S[K]) Then
    Begin
      W := '';
      While (K <= Length(S)) And IsAlpha(S[K]) Do
      Begin
        W := W + S[K];
        Inc(K);
      End;
      If (W = 'pm') Then Pm := True
      Else If W = 'am' Then Am := True
      Else If W = 't' Then IsoT := True
      Else If W = 'z' Then
      Else
      Begin
        For J := 1 To 12 Do
          If (Length(W) >= 3) And ((Copy(LowStr(MoisFr[J]), 1, Length(W)) = W) Or (Copy(LowStr(MoisEn[J]), 1, Length(W)) = W) Or
             (Copy(LowStr(MoisFr[J]), 1, 3) = Copy(W, 1, 3)) And (Length(W) <= Length(MoisFr[J]))) Then
          Begin
            MName := J;
            Break;
          End;
        If MName = 0 Then
        Begin
          { jour de la semaine : ignore }
          V := 0;
          For J := 0 To 6 Do
            If (Copy(LowStr(JourFr[J]), 1, 3) = Copy(W, 1, 3)) Or (Copy(LowStr(JourEn[J]), 1, 3) = Copy(W, 1, 3)) Then V := 1;
          If V = 0 Then Exit;
        End;
      End;
    End
    Else Inc(K);
  End;
  Y := 0; Mo := 0; D := 0; H := 0; Mi := 0; Sec := 0;
  Base := 0;
  If MName > 0 Then
  Begin
    Mo := MName;
    If NN < 2 Then Exit;
    If Num[0] > 31 Then Begin Y := Num[0]; D := Num[1]; End
    Else Begin D := Num[0]; Y := Num[1]; End;
    Base := 2;
  End
  Else If (NN >= 3) And (Sep[0] = '-') And (Num[0] > 31) Then
  Begin
    Y := Num[0]; Mo := Num[1]; D := Num[2]; Base := 3;
  End
  Else If (NN >= 3) And ((Sep[0] = '/') Or (Sep[0] = '-') Or (Sep[0] = '.')) Then
  Begin
    If Num[0] > 31 Then Begin Y := Num[0]; Mo := Num[1]; D := Num[2]; End
    Else If (Num[0] > 12) Or (Sep[0] = '.') Then Begin D := Num[0]; Mo := Num[1]; Y := Num[2]; End
    Else Begin Mo := Num[0]; D := Num[1]; Y := Num[2]; End;
    Base := 3;
  End
  Else If (NN >= 2) And (Sep[0] = ':') Then
  Begin
    T := DateNow;
    DateSplit(T, Y, Mo, D, H, Mi, Sec, J);
    Base := 0;
  End
  Else Exit;
  If (Y < 100) And (Base > 0) Then
  Begin
    If Y < 50 Then Y := Y + 2000 Else Y := Y + 1900;
  End;
  H := 0; Mi := 0; Sec := 0;
  If NN > Base Then H := Num[Base];
  If NN > Base + 1 Then Mi := Num[Base + 1];
  If NN > Base + 2 Then Sec := Num[Base + 2];
  If Pm And (H < 12) Then H := H + 12;
  If Am And (H = 12) Then H := 0;
  If (Mo < 1) Or (Mo > 12) Or (D < 1) Or (D > DaysInMonth(Y, Mo)) Or (H > 23) Or (Mi > 59) Or (Sec > 59) Then Exit;
  T := DateMake(Y, Mo, D, H, Mi, Sec, Ms);
  ParseDate := True;
End;

{ duree en ms -> texte [-][d.]hh:mm:ss[.fffffff] }
Function SpanStr(Ms : Double) : AnsiString;
Var Neg : Boolean; D, H, Mi, S, F : LongInt; T : Double; R : AnsiString;
Begin
  Neg := Ms < 0;
  If Neg Then Ms := -Ms;
  T := FloorD(Ms / 86400000.0);
  D := Trunc(T);
  Ms := Ms - T * 86400000.0;
  F := Trunc(Ms);
  H := F Div 3600000;
  Mi := (F Div 60000) Mod 60;
  S := (F Div 1000) Mod 60;
  F := F Mod 1000;
  R := '';
  If Neg Then R := '-';
  If D > 0 Then R := R + IStr(D) + '.';
  R := R + Pad2(H) + ':' + Pad2(Mi) + ':' + Pad2(S);
  If F > 0 Then R := R + '.' + PadN(F, 3) + '0000';
  SpanStr := R;
End;

{ texte -> duree : [d.]hh:mm[:ss[.fff]] ou nombre de jours }
Function ParseSpan(Const S0 : AnsiString; Var Ms : Double) : Boolean;
Var S : AnsiString; Num : Array[0..5] Of LongInt; NN, K, V, D : LongInt; Neg, HasDay : Boolean;
Begin
  ParseSpan := False;
  S := TrimS(S0);
  If S = '' Then Exit;
  Neg := False;
  If S[1] = '-' Then Begin Neg := True; Delete(S, 1, 1); End;
  NN := 0; HasDay := False; D := 0;
  K := 1;
  While K <= Length(S) Do
  Begin
    If Not IsDigit(S[K]) Then Exit;
    V := 0;
    While (K <= Length(S)) And IsDigit(S[K]) Do
    Begin
      V := V * 10 + Ord(S[K]) - 48;
      Inc(K);
    End;
    If (K <= Length(S)) And (S[K] = '.') And (NN = 0) Then
    Begin
      HasDay := True;
      D := V;
      Inc(K);
      Continue;
    End;
    If NN < 6 Then Begin Num[NN] := V; Inc(NN); End;
    If K <= Length(S) Then
    Begin
      If (S[K] <> ':') And (S[K] <> '.') Then Exit;
      Inc(K);
    End;
  End;
  If NN = 1 Then
  Begin
    Ms := (D + Num[0]) * 86400000.0;
    If HasDay Then Ms := D * 86400000.0 + Num[0] * 3600000.0;
  End
  Else
  Begin
    Ms := D * 86400000.0 + Num[0] * 3600000.0 + Num[1] * 60000.0;
    If NN > 2 Then Ms := Ms + Num[2] * 1000.0;
    If NN > 3 Then
    Begin
      V := Num[3];
      While V >= 1000 Do V := V Div 10;
      Ms := Ms + V;
    End;
  End;
  If Neg Then Ms := -Ms;
  ParseSpan := True;
End;

{ ---------- UTF-8 <-> page de code 850 ---------- }

Const
  Cp850Uni : Array[0..127] Of Word = (
    $00C7, $00FC, $00E9, $00E2, $00E4, $00E0, $00E5, $00E7, $00EA, $00EB, $00E8, $00EF, $00EE,
    $00EC, $00C4, $00C5, $00C9, $00E6, $00C6, $00F4, $00F6, $00F2, $00FB, $00F9, $00FF, $00D6,
    $00DC, $00F8, $00A3, $00D8, $00D7, $0192, $00E1, $00ED, $00F3, $00FA, $00F1, $00D1, $00AA,
    $00BA, $00BF, $00AE, $00AC, $00BD, $00BC, $00A1, $00AB, $00BB, $2591, $2592, $2593, $2502,
    $2524, $00C1, $00C2, $00C0, $00A9, $2563, $2551, $2557, $255D, $00A2, $00A5, $2510, $2514,
    $2534, $252C, $251C, $2500, $253C, $00E3, $00C3, $255A, $2554, $2569, $2566, $2560, $2550,
    $256C, $00A4, $00F0, $00D0, $00CA, $00CB, $00C8, $0131, $00CD, $00CE, $00CF, $2518, $250C,
    $2588, $2584, $00A6, $00CC, $2580, $00D3, $00DF, $00D4, $00D2, $00F5, $00D5, $00B5, $00FE,
    $00DE, $00DA, $00DB, $00D9, $00FD, $00DD, $00AF, $00B4, $00AD, $00B1, $2017, $00BE, $00B6,
    $00A7, $00F7, $00B8, $00B0, $00A8, $00B7, $00B9, $00B3, $00B2, $25A0, $00A0);

Function IsUtf8(Const S : AnsiString) : Boolean;
Var I, L, N, K : LongInt; B : Byte; Hi : Boolean;
Begin
  IsUtf8 := False;
  Hi := False;
  L := Length(S);
  I := 1;
  While I <= L Do
  Begin
    B := Ord(S[I]);
    If B < $80 Then N := 0
    Else If (B And $E0) = $C0 Then N := 1
    Else If (B And $F0) = $E0 Then N := 2
    Else If (B And $F8) = $F0 Then N := 3
    Else Exit;
    If N > 0 Then Hi := True;
    If I + N > L Then Exit;
    For K := 1 To N Do
      If (Ord(S[I + K]) And $C0) <> $80 Then Exit;
    Inc(I, N + 1);
  End;
  IsUtf8 := Hi;
End;

Function Cp850ToUtf8(Const S : AnsiString) : AnsiString;
Var R : AnsiString; I, C : LongInt;
Begin
  R := '';
  For I := 1 To Length(S) Do
  Begin
    C := Ord(S[I]);
    If C < $80 Then R := R + S[I]
    Else
    Begin
      C := Cp850Uni[C - 128];
      If C < $800 Then R := R + Chr($C0 Or (C Shr 6)) + Chr($80 Or (C And $3F))
      Else R := R + Chr($E0 Or (C Shr 12)) + Chr($80 Or ((C Shr 6) And $3F)) + Chr($80 Or (C And $3F));
    End;
  End;
  Cp850ToUtf8 := R;
End;

Function UniToCp850(C : LongInt) : Char;
Var K : LongInt;
Begin
  If C < $80 Then Begin UniToCp850 := Chr(C); Exit; End;
  For K := 0 To 127 Do
    If Cp850Uni[K] = C Then Begin UniToCp850 := Chr(K + 128); Exit; End;
  Case C Of
    $2000..$200A, $202F, $205F, $3000 : UniToCp850 := ' ';
    $2010..$2015, $2212 : UniToCp850 := '-';
    $2018, $2019, $201A, $2032 : UniToCp850 := '''';
    $201C, $201D, $201E, $2033 : UniToCp850 := '"';
    $2026 : UniToCp850 := '.';
    $20AC : UniToCp850 := 'E';
    $2022 : UniToCp850 := #7;
  Else
    UniToCp850 := '?';
  End;
End;

Function Utf8ToCp850(Const S : AnsiString) : AnsiString;
Var R : AnsiString; I, L, N, K, C, RL : LongInt; B : Byte; Ok : Boolean;
Begin
  L := Length(S);
  SetLength(R, L);
  RL := 0;
  I := 1;
  While I <= L Do
  Begin
    B := Ord(S[I]);
    If B < $80 Then Begin Inc(RL); R[RL] := S[I]; Inc(I); Continue; End;
    If (B And $E0) = $C0 Then Begin N := 1; C := B And $1F; End
    Else If (B And $F0) = $E0 Then Begin N := 2; C := B And $0F; End
    Else If (B And $F8) = $F0 Then Begin N := 3; C := B And $07; End
    Else Begin Inc(RL); R[RL] := S[I]; Inc(I); Continue; End;
    Ok := I + N <= L;
    K := 1;
    While Ok And (K <= N) Do
    Begin
      If (Ord(S[I + K]) And $C0) <> $80 Then Ok := False
      Else C := (C Shl 6) Or (Ord(S[I + K]) And $3F);
      Inc(K);
    End;
    If Not Ok Then Begin Inc(RL); R[RL] := S[I]; Inc(I); Continue; End;
    If C <> $FEFF Then
    Begin
      Inc(RL);
      R[RL] := UniToCp850(C);
    End;
    Inc(I, N + 1);
  End;
  SetLength(R, RL);
  Utf8ToCp850 := R;
End;

{ texte lu d'un fichier ou du reseau : UTF-8 (avec ou sans BOM) -> 850 }
Function TextIn(Const S : AnsiString) : AnsiString;
Begin
  If (Length(S) >= 3) And (S[1] = #$EF) And (S[2] = #$BB) And (S[3] = #$BF) Then
    TextIn := Utf8ToCp850(Copy(S, 4, Length(S)))
  Else If IsUtf8(S) Then TextIn := Utf8ToCp850(S)
  Else TextIn := S;
End;

{ ---------- fichiers ---------- }

Var
  FileErr : LongInt;

Function ReadFileStr(Const Name : AnsiString; Var Ok : Boolean) : AnsiString;
Var F : File; N, Got : LongInt; S : AnsiString;
Begin
  S := '';
  Ok := False;
  Assign(F, Name);
  FileMode := 0;
  Reset(F, 1);
  FileErr := IOResult;
  If FileErr <> 0 Then Begin ReadFileStr := ''; Exit; End;
  N := FileSize(F);
  SetLength(S, N);
  Got := 0;
  If N > 0 Then BlockRead(F, S[1], N, Got);
  Close(F);
  If Got < N Then SetLength(S, Got);
  Ok := True;
  ReadFileStr := S;
End;

Function WriteFileStr(Const Name, S : AnsiString; Append_ : Boolean) : Boolean;
Var F : File; W : LongInt;
Begin
  WriteFileStr := False;
  Assign(F, Name);
  FileMode := 2;
  If Append_ Then
  Begin
    Reset(F, 1);
    If IOResult <> 0 Then
    Begin
      Rewrite(F, 1);
      FileErr := IOResult;
      If FileErr <> 0 Then Exit;
    End
    Else Seek(F, FileSize(F));
  End
  Else
  Begin
    Rewrite(F, 1);
    FileErr := IOResult;
    If FileErr <> 0 Then Exit;
  End;
  W := 0;
  If S <> '' Then BlockWrite(F, S[1], Length(S), W);
  Close(F);
  FileErr := IOResult;
  WriteFileStr := W = Length(S);
End;

Function FileExistsP(Const Name : AnsiString) : Boolean;
Var F : File; A : Word;
Begin
  Assign(F, Name);
  GetFAttr(F, A);
  FileExistsP := (DosError = 0) And ((A And Directory) = 0);
End;

Function DirExistsP(Const Name : AnsiString) : Boolean;
Var F : File; A : Word; N : AnsiString;
Begin
  N := Name;
  If (Length(N) = 2) And (N[2] = ':') Then N := N + '\';
{$IFDEF OS2PC}
  If (Length(N) = 3) And (N[2] = ':') Then
  Begin
    DirExistsP := (PlatDrives And (1 Shl (Ord(UpCase(N[1])) - 65))) <> 0;
    Exit;
  End;
{$ELSE}
  If N = '/' Then Begin DirExistsP := True; Exit; End;
{$ENDIF}
  While (Length(N) > 3) And ((N[Length(N)] = '\') Or (N[Length(N)] = '/')) Do Delete(N, Length(N), 1);
  Assign(F, N);
  GetFAttr(F, A);
  DirExistsP := (DosError = 0) And ((A And Directory) <> 0);
End;

Function CopyFileP(Const Src, Dst : AnsiString) : Boolean;
Var S : AnsiString; Ok : Boolean; Fs, Fd : File; T : LongInt;
Begin
  CopyFileP := False;
  S := ReadFileStr(Src, Ok);
  If Not Ok Then Exit;
  If Not WriteFileStr(Dst, S, False) Then Exit;
  { date de modification conservee }
  Assign(Fs, Src);
  FileMode := 0;
  Reset(Fs, 1);
  If IOResult = 0 Then
  Begin
    GetFTime(Fs, T);
    Close(Fs);
    Assign(Fd, Dst);
    FileMode := 2;
    Reset(Fd, 1);
    If IOResult = 0 Then
    Begin
      SetFTime(Fd, T);
      Close(Fd);
    End;
  End;
  T := IOResult;
  CopyFileP := True;
End;

Function SysErrText(E : LongInt) : AnsiString;
Begin
  Case E Of
    2 : SysErrText := 'fichier introuvable';
    3 : SysErrText := 'chemin introuvable';
    4 : SysErrText := 'trop de fichiers ouverts';
    5 : SysErrText := 'acc'#138's refus'#130;
    8 : SysErrText := 'm'#130'moire insuffisante';
    15 : SysErrText := 'unit'#130' invalide';
    16 : SysErrText := 'le r'#130'pertoire est le r'#130'pertoire courant';
    19 : SysErrText := 'disque prot'#130'g'#130' en '#130'criture';
    21 : SysErrText := 'unit'#130' pas pr'#136'te';
    32 : SysErrText := 'fichier utilis'#130' par un autre programme';
    80, 183 : SysErrText := 'le fichier existe d'#130'j'#133;
    145 : SysErrText := 'le r'#130'pertoire n''est pas vide';
    193 : SysErrText := 'programme invalide';
  Else
    SysErrText := 'erreur ' + IStr(E);
  End;
End;

{ ==================================================================== }
{ Partie 3 - Valeurs, objets, ramasse-miettes, erreurs                 }
{ ==================================================================== }

Const
  vkNull = 0; vkBool = 1; vkInt = 2; vkNum = 3; vkStr = 4; vkArr = 5; vkHash = 6; vkObj = 7; vkSB = 8;
  vkDate = 9; vkSpan = 10; vkType = 11;
  { drapeaux des objets }
  ofOrdered = 1;      { table [ordered] }
  ofList = 2;         { ArrayList / List[T] : taille variable }
  ofGeneric = 4;      { List[T] : Add ne rend rien }
  ofPSObj = 8;        { PSCustomObject }
  ofAsString = 32;    { affiche par son texte (MatchInfo...) }

Type
  PObj = ^TObj;
  PNode = ^TNode;
  TVal = Record
    K : LongInt;       { genre (vk...) }
    I : LongInt;       { entier, booleen ; chaine : 1 = caractere }
    D : Double;        { reel, date (jours), duree (ms) }
    S : AnsiString;    { chaine ; nom du type pour vkType }
    O : PObj;          { tableau, table, objet, bloc de script }
  End;
  TValArr = Array Of TVal;
  TObj = Record
    Kind : LongInt;
    Mark : LongInt;
    N : LongInt;
    Flags : LongInt;
    Next : PObj;
    Items : TValArr;
    Keys : TStrArr;
    KeyU : TStrArr;
    Hix : Array Of LongInt;
    TypeName : AnsiString;
    Data : AnsiString;
    Node : PNode;
    Num : Double;
  End;
  TNode = Record
    T : LongInt;        { genre du noeud (n...) }
    Op : LongInt;
    Flags : LongInt;
    Line : LongInt;
    S : AnsiString;
    S2 : AnsiString;
    V : TVal;
    A, B, C, D : PNode;
    Next : PNode;
  End;
  TList = Record
    N : LongInt;
    Sink : LongInt;     { 1 : console ; 2 : etage suivant d'un tube (Tgt, Stage) }
    A : TValArr;
    Tgt : Pointer;
    Stage : LongInt;
  End;
  PList = ^TList;
  PScope = ^TScope;
  TScope = Record
    Parent : PScope;
    N : LongInt;
    Names : TStrArr;     { majuscules }
    Orig : TStrArr;
    Vals : TValArr;
    Opt : Array Of LongInt;   { 1 : lecture seule, 2 : constante }
    IsScript : Boolean;
  End;

{$IFNDEF OS2PC}
Type
  EZps = Class(TObject) End;
{$ENDIF}

Var
  NullV : TVal;
  AllObjs : PObj;
  ObjCount, ObjSinceGC : LongInt;
  ScopeStk : Array Of PScope;
  NScopes : LongInt;
  GlobalScope, CurScope, ScriptScope : PScope;
  { exception en cours }
  ExcMsg, ExcType, ExcId, ExcCat, ExcCmd, ExcFile, ExcLineText : AnsiString;
  ExcLine : LongInt;
  ExcTarget : TVal;
  ExcRec : TVal;
  ExcHasRec : Boolean;
  ExcStop : Boolean;          { Ctrl+C : ne se rattrape pas par catch }
  ExcIsParse : Boolean;
  ExcIncomplete : Boolean;    { analyse : texte incomplet (ligne suivante) }
  { contexte d'execution (messages d'erreur) }
  CurCmd : AnsiString;
  CurLine : LongInt;
  CurFile : AnsiString;
  CurSrc : AnsiString;

Procedure RaiseNow;
{$IFDEF OS2PC}
Var X : PLongArr;
{$ENDIF}
Begin
{$IFDEF OS2PC}
  GetMem(X, 16);
  Raise Pointer(X);
{$ELSE}
  Raise EZps.Create;
{$ENDIF}
End;

{ ligne du source (pour les messages) }
Function SrcLineText(Const Src : AnsiString; Line : LongInt) : AnsiString;
Var K, L, A : LongInt;
Begin
  SrcLineText := '';
  L := 1; A := 1;
  For K := 1 To Length(Src) Do
  Begin
    If L = Line Then Break;
    If Src[K] = #10 Then
    Begin
      Inc(L);
      A := K + 1;
    End;
  End;
  If L <> Line Then Exit;
  K := A;
  While (K <= Length(Src)) And (Src[K] <> #10) And (Src[K] <> #13) Do Inc(K);
  SrcLineText := Copy(Src, A, K - A);
End;

{ erreur bloquante : Typ = nom court du type d'exception .NET }
Procedure ThrowFull(Const Msg, Typ, Id, Cat : AnsiString);
Begin
  ExcMsg := Msg;
  If Typ = '' Then ExcType := 'RuntimeException' Else ExcType := Typ;
  ExcId := Id;
  ExcCat := Cat;
  ExcCmd := CurCmd;
  ExcLine := CurLine;
  ExcFile := CurFile;
  ExcLineText := SrcLineText(CurSrc, CurLine);
  ExcTarget := NullV;
  ExcHasRec := False;
  ExcStop := False;
  ExcIsParse := False;
  ExcIncomplete := False;
  RaiseNow;
End;

Procedure Throw(Const Msg : AnsiString);
Begin
  ThrowFull(Msg, 'RuntimeException', 'RuntimeException', 'NotSpecified');
End;

Procedure ThrowT(Const Msg, Typ : AnsiString);
Begin
  ThrowFull(Msg, Typ, Typ, 'NotSpecified');
End;

{ ---------- constructeurs de valeurs ---------- }

Function VBool(B : Boolean) : TVal;
Begin
  Result := NullV;
  Result.K := vkBool;
  If B Then Result.I := 1 Else Result.I := 0;
End;

Function VInt(I : LongInt) : TVal;
Begin
  Result := NullV;
  Result.K := vkInt;
  Result.I := I;
End;

Function VNum(D : Double) : TVal;
Begin
  Result := NullV;
  Result.K := vkNum;
  Result.D := D;
End;

{ entier si la valeur tient dans un Int32, sinon reel }
Function VNumI(D : Double) : TVal;
Begin
  If (D >= -2147483648.0) And (D <= 2147483647.0) And (Frac(D) = 0) Then Result := VInt(Trunc(D))
  Else Result := VNum(D);
End;

Function VStr(Const S : AnsiString) : TVal;
Begin
  Result := NullV;
  Result.K := vkStr;
  Result.S := S;
End;

Function VChar(C : Char) : TVal;
Begin
  Result := NullV;
  Result.K := vkStr;
  Result.S := C;
  Result.I := 1;
End;

Function VDate(D : Double) : TVal;
Begin
  Result := NullV;
  Result.K := vkDate;
  Result.D := D;
End;

Function VSpan(Ms : Double) : TVal;
Begin
  Result := NullV;
  Result.K := vkSpan;
  Result.D := Ms;
End;

Function VType(Const Name : AnsiString) : TVal;
Begin
  Result := NullV;
  Result.K := vkType;
  Result.S := Name;
End;

Function NewObj(Kind : LongInt) : PObj;
Var O : PObj;
Begin
  New(O);
  FillChar(O^, SizeOf(TObj), 0);
  O^.Kind := Kind;
  O^.Next := AllObjs;
  AllObjs := O;
  Inc(ObjCount);
  Inc(ObjSinceGC);
  NewObj := O;
End;

Function VObjOf(O : PObj) : TVal;
Begin
  Result := NullV;
  Result.K := O^.Kind;
  Result.O := O;
End;

Function VArrNew : TVal;
Begin
  Result := VObjOf(NewObj(vkArr));
End;

Function VHashNew : TVal;
Begin
  Result := VObjOf(NewObj(vkHash));
End;

Function VObjNew(Const TypeName : AnsiString) : TVal;
Var O : PObj;
Begin
  O := NewObj(vkObj);
  O^.TypeName := TypeName;
  Result := VObjOf(O);
End;

Function VSB(N : PNode; Const Src : AnsiString) : TVal;
Var O : PObj;
Begin
  O := NewObj(vkSB);
  O^.Node := N;
  O^.Data := Src;
  Result := VObjOf(O);
End;

{ ---------- tableaux ---------- }

Procedure ArrAdd(O : PObj; Const V : TVal);
Begin
  If O^.N >= Length(O^.Items) Then
  Begin
    If O^.N < 8 Then SetLength(O^.Items, 8) Else SetLength(O^.Items, O^.N * 2);
  End;
  O^.Items[O^.N] := V;
  Inc(O^.N);
End;

Procedure ArrDel(O : PObj; Idx : LongInt);
Var K : LongInt;
Begin
  If (Idx < 0) Or (Idx >= O^.N) Then Exit;
  For K := Idx To O^.N - 2 Do O^.Items[K] := O^.Items[K + 1];
  Dec(O^.N);
  O^.Items[O^.N] := NullV;
End;

Procedure ArrIns(O : PObj; Idx : LongInt; Const V : TVal);
Var K : LongInt;
Begin
  If Idx < 0 Then Idx := 0;
  If Idx > O^.N Then Idx := O^.N;
  ArrAdd(O, NullV);
  For K := O^.N - 1 DownTo Idx + 1 Do O^.Items[K] := O^.Items[K - 1];
  O^.Items[Idx] := V;
End;

{ ---------- listes (sortie des commandes) ---------- }

Procedure ListInit(Var L : TList);
Begin
  FillChar(L, SizeOf(L), 0);
End;

Procedure SinkEmit(Var L : TList; Const V : TVal); Forward;

Procedure ListAdd(Var L : TList; Const V : TVal);
Begin
  If L.Sink <> 0 Then
  Begin
    SinkEmit(L, V);
    Exit;
  End;
  If L.N >= Length(L.A) Then
  Begin
    If L.N < 8 Then SetLength(L.A, 8) Else SetLength(L.A, L.N * 2);
  End;
  L.A[L.N] := V;
  Inc(L.N);
End;

Procedure ListClear(Var L : TList);
Begin
  SetLength(L.A, 0);
  L.N := 0;
End;

{ ajoute V a la liste en deroulant un tableau (ecriture dans un tube) }
Procedure ListAddEnum(Var L : TList; Const V : TVal);
Var K : LongInt;
Begin
  If V.K = vkArr Then
  Begin
    For K := 0 To V.O^.N - 1 Do ListAdd(L, V.O^.Items[K]);
  End
  Else If (V.K = vkNull) And (V.I = -1) Then
  Else ListAdd(L, V);
End;

{ valeur d'une liste de sortie : $null, l'objet seul ou un tableau }
Function ListToVal(Var L : TList) : TVal;
Var O : PObj; K : LongInt;
Begin
  If L.N = 0 Then Result := NullV
  Else If L.N = 1 Then Result := L.A[0]
  Else
  Begin
    O := NewObj(vkArr);
    SetLength(O^.Items, L.N);
    For K := 0 To L.N - 1 Do O^.Items[K] := L.A[K];
    O^.N := L.N;
    Result := VObjOf(O);
  End;
End;

{ tableau (toujours) d'une liste }
Function ListToArr(Var L : TList) : TVal;
Var O : PObj; K : LongInt;
Begin
  O := NewObj(vkArr);
  SetLength(O^.Items, L.N + 1);
  For K := 0 To L.N - 1 Do O^.Items[K] := L.A[K];
  O^.N := L.N;
  Result := VObjOf(O);
End;

{ ---------- tables de hachage et proprietes ---------- }

Function HashKey(Const U : AnsiString) : LongInt;
Var H : LongWord; K : LongInt;
Begin
  H := 2166136261;
  For K := 1 To Length(U) Do
    H := (H Xor Ord(U[K])) * 16777619;
  HashKey := LongInt(H And $7FFFFFFF);
End;

Procedure HRebuild(O : PObj);
Var Sz, K, H : LongInt;
Begin
  If O^.N < 12 Then
  Begin
    SetLength(O^.Hix, 0);
    Exit;
  End;
  Sz := 32;
  While Sz < O^.N * 2 Do Sz := Sz * 2;
  SetLength(O^.Hix, 0);
  SetLength(O^.Hix, Sz);
  For K := 0 To Sz - 1 Do O^.Hix[K] := 0;
  For K := 0 To O^.N - 1 Do
  Begin
    H := HashKey(O^.KeyU[K]) And (Sz - 1);
    While O^.Hix[H] <> 0 Do H := (H + 1) And (Sz - 1);
    O^.Hix[H] := K + 1;
  End;
End;

Function HFind(O : PObj; Const Key : AnsiString) : LongInt;
Var U : AnsiString; K, H, Sz : LongInt;
Begin
  HFind := -1;
  If O = Nil Then Exit;
  U := UpStr(Key);
  Sz := Length(O^.Hix);
  If Sz > 0 Then
  Begin
    H := HashKey(U) And (Sz - 1);
    While O^.Hix[H] <> 0 Do
    Begin
      If O^.KeyU[O^.Hix[H] - 1] = U Then
      Begin
        HFind := O^.Hix[H] - 1;
        Exit;
      End;
      H := (H + 1) And (Sz - 1);
    End;
    Exit;
  End;
  For K := 0 To O^.N - 1 Do
    If O^.KeyU[K] = U Then
    Begin
      HFind := K;
      Exit;
    End;
End;

Procedure HSet(O : PObj; Const Key : AnsiString; Const V : TVal);
Var K, Sz, H : LongInt;
Begin
  K := HFind(O, Key);
  If K >= 0 Then
  Begin
    O^.Items[K] := V;
    Exit;
  End;
  If O^.N >= Length(O^.Items) Then
  Begin
    If O^.N < 8 Then K := 8 Else K := O^.N * 2;
    SetLength(O^.Items, K);
    SetLength(O^.Keys, K);
    SetLength(O^.KeyU, K);
  End;
  O^.Items[O^.N] := V;
  O^.Keys[O^.N] := Key;
  O^.KeyU[O^.N] := UpStr(Key);
  Inc(O^.N);
  Sz := Length(O^.Hix);
  If (O^.N >= 12) And ((Sz = 0) Or (O^.N * 2 > Sz)) Then HRebuild(O)
  Else If Sz > 0 Then
  Begin
    H := HashKey(O^.KeyU[O^.N - 1]) And (Sz - 1);
    While O^.Hix[H] <> 0 Do H := (H + 1) And (Sz - 1);
    O^.Hix[H] := O^.N;
  End;
End;

Function HGet(O : PObj; Const Key : AnsiString; Var V : TVal) : Boolean;
Var K : LongInt;
Begin
  K := HFind(O, Key);
  If K < 0 Then
  Begin
    V := NullV;
    HGet := False;
  End
  Else
  Begin
    V := O^.Items[K];
    HGet := True;
  End;
End;

Function HGetV(O : PObj; Const Key : AnsiString) : TVal;
Begin
  HGet(O, Key, Result);
End;

Procedure HDel(O : PObj; Const Key : AnsiString);
Var K, J : LongInt;
Begin
  K := HFind(O, Key);
  If K < 0 Then Exit;
  For J := K To O^.N - 2 Do
  Begin
    O^.Items[J] := O^.Items[J + 1];
    O^.Keys[J] := O^.Keys[J + 1];
    O^.KeyU[J] := O^.KeyU[J + 1];
  End;
  Dec(O^.N);
  O^.Items[O^.N] := NullV;
  O^.Keys[O^.N] := '';
  O^.KeyU[O^.N] := '';
  HRebuild(O);
End;

Procedure HClear(O : PObj);
Begin
  SetLength(O^.Items, 0);
  SetLength(O^.Keys, 0);
  SetLength(O^.KeyU, 0);
  SetLength(O^.Hix, 0);
  O^.N := 0;
End;

{ propriete d'objet : raccourcis }
Procedure PSet(Const V : TVal; Const Name : AnsiString; Const X : TVal);
Begin
  HSet(V.O, Name, X);
End;

Procedure PSetS(Const V : TVal; Const Name, X : AnsiString);
Begin
  HSet(V.O, Name, VStr(X));
End;

Procedure PSetI(Const V : TVal; Const Name : AnsiString; X : LongInt);
Begin
  HSet(V.O, Name, VInt(X));
End;

Function PGet(Const V : TVal; Const Name : AnsiString) : TVal;
Begin
  If (V.K = vkObj) Or (V.K = vkHash) Then HGet(V.O, Name, Result)
  Else Result := NullV;
End;

{ ---------- ramasse-miettes ---------- }

Var
  GcRoots : TValArr;
  NGcRoots : LongInt;
  GcStack : Array Of PObj;

Procedure GcPushRoot(Const V : TVal);
Begin
  If NGcRoots >= Length(GcRoots) Then SetLength(GcRoots, NGcRoots * 2 + 16);
  GcRoots[NGcRoots] := V;
  Inc(NGcRoots);
End;

Procedure GcPopRoot;
Begin
  If NGcRoots > 0 Then
  Begin
    Dec(NGcRoots);
    GcRoots[NGcRoots] := NullV;
  End;
End;

Procedure GcMarkObj(O0 : PObj);
Var Sp, K : LongInt; O : PObj;
Begin
  If (O0 = Nil) Or (O0^.Mark <> 0) Then Exit;
  O0^.Mark := 1;
  Sp := 0;
  If Length(GcStack) < 64 Then SetLength(GcStack, 64);
  GcStack[0] := O0;
  Sp := 1;
  While Sp > 0 Do
  Begin
    Dec(Sp);
    O := GcStack[Sp];
    For K := 0 To O^.N - 1 Do
      If (O^.Items[K].O <> Nil) And (O^.Items[K].O^.Mark = 0) Then
      Begin
        O^.Items[K].O^.Mark := 1;
        If Sp >= Length(GcStack) Then SetLength(GcStack, Sp * 2);
        GcStack[Sp] := O^.Items[K].O;
        Inc(Sp);
      End;
  End;
End;

Procedure GcMarkV(Const V : TVal);
Begin
  If V.O <> Nil Then GcMarkObj(V.O);
End;

Procedure GcMarkScope(S : PScope);
Var K : LongInt;
Begin
  If S = Nil Then Exit;
  For K := 0 To S^.N - 1 Do GcMarkV(S^.Vals[K]);
End;

Procedure GcMarkExtra; Forward;

Procedure GcRun;
Var O, P, Nx : PObj; K : LongInt;
Begin
  For K := 0 To NScopes - 1 Do GcMarkScope(ScopeStk[K]);
  GcMarkScope(GlobalScope);
  For K := 0 To NGcRoots - 1 Do GcMarkV(GcRoots[K]);
  GcMarkV(ExcTarget);
  GcMarkV(ExcRec);
  GcMarkExtra;
  P := Nil;
  O := AllObjs;
  While O <> Nil Do
  Begin
    Nx := O^.Next;
    If O^.Mark = 0 Then
    Begin
      If P = Nil Then AllObjs := Nx Else P^.Next := Nx;
      SetLength(O^.Items, 0);
      SetLength(O^.Keys, 0);
      SetLength(O^.KeyU, 0);
      SetLength(O^.Hix, 0);
      O^.TypeName := '';
      O^.Data := '';
      Dispose(O);
      Dec(ObjCount);
    End
    Else
    Begin
      O^.Mark := 0;
      P := O;
    End;
    O := Nx;
  End;
  ObjSinceGC := 0;
End;

{ ---------- noms des types ---------- }

Function TypeNameOf(Const V : TVal) : AnsiString;
Begin
  Case V.K Of
    vkNull : TypeNameOf := '';
    vkBool : TypeNameOf := 'System.Boolean';
    vkInt : TypeNameOf := 'System.Int32';
    vkNum : TypeNameOf := 'System.Double';
    vkStr : If V.I = 1 Then TypeNameOf := 'System.Char' Else TypeNameOf := 'System.String';
    vkArr :
      If (V.O^.Flags And ofGeneric) <> 0 Then TypeNameOf := 'System.Collections.Generic.List`1[[System.Object]]'
      Else If (V.O^.Flags And ofList) <> 0 Then TypeNameOf := 'System.Collections.ArrayList'
      Else TypeNameOf := 'System.Object[]';
    vkHash :
      If (V.O^.Flags And ofOrdered) <> 0 Then TypeNameOf := 'System.Collections.Specialized.OrderedDictionary'
      Else TypeNameOf := 'System.Collections.Hashtable';
    vkObj : TypeNameOf := V.O^.TypeName;
    vkSB : TypeNameOf := 'System.Management.Automation.ScriptBlock';
    vkDate : TypeNameOf := 'System.DateTime';
    vkSpan : TypeNameOf := 'System.TimeSpan';
    vkType : TypeNameOf := 'System.RuntimeType';
  Else
    TypeNameOf := 'System.Object';
  End;
End;

Function ShortType(Const T : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  K := Length(T);
  While (K > 0) And (T[K] <> '.') Do Dec(K);
  ShortType := Copy(T, K + 1, Length(T));
End;

{ ---------- conversions ---------- }

Function GetOFS : AnsiString; Forward;
Function ObjToString(Const V : TVal) : AnsiString; Forward;

Function ToStr(Const V : TVal) : AnsiString;
Var K : LongInt; R, Sep : AnsiString;
Begin
  Case V.K Of
    vkNull : ToStr := '';
    vkBool : If V.I <> 0 Then ToStr := 'True' Else ToStr := 'False';
    vkInt : ToStr := IStr(V.I);
    vkNum : ToStr := NumStr(V.D);
    vkStr : ToStr := V.S;
    vkArr :
      Begin
        Sep := GetOFS;
        R := '';
        For K := 0 To V.O^.N - 1 Do
        Begin
          If K > 0 Then R := R + Sep;
          R := R + ToStr(V.O^.Items[K]);
        End;
        ToStr := R;
      End;
    vkHash : ToStr := TypeNameOf(V);
    vkObj : ToStr := ObjToString(V);
    vkSB : ToStr := V.O^.Data;
    vkDate : ToStr := DateInv(V.D);
    vkSpan : ToStr := SpanStr(V.D);
    vkType : ToStr := V.S;
  Else
    ToStr := '';
  End;
End;

{ nombre d'une valeur ; False si impossible }
Function ToNumber(Const V : TVal; Var D : Double; Var IsInt : Boolean) : Boolean;
Var IV : LongInt;
Begin
  ToNumber := True;
  IsInt := False;
  Case V.K Of
    vkNull : Begin D := 0; IsInt := True; End;
    vkBool : Begin D := V.I; IsInt := True; End;
    vkInt : Begin D := V.I; IsInt := True; End;
    vkNum : D := V.D;
    vkStr :
      Begin
        If V.I = 1 Then
        Begin
          D := Ord(V.S[1]);
          IsInt := True;
        End
        Else If TrimS(V.S) = '' Then
        Begin
          D := 0;
          IsInt := True;
        End
        Else If ParseNum(V.S, IsInt, IV, D) Then
        Begin
          If IsInt Then D := IV;
        End
        Else ToNumber := False;
      End;
    vkArr :
      If V.O^.N = 1 Then ToNumber := ToNumber(V.O^.Items[0], D, IsInt)
      Else If V.O^.N = 0 Then Begin D := 0; IsInt := True; End
      Else ToNumber := False;
    vkDate : D := V.D * 864000000000.0;
    vkSpan : D := V.D * 10000.0;
  Else
    ToNumber := False;
  End;
End;

Function TypeShortOf(Const V : TVal) : AnsiString;
Begin
  TypeShortOf := TypeNameOf(V);
End;

Procedure ThrowConv(Const V : TVal; Const T : AnsiString);
Var S : AnsiString;
Begin
  S := ToStr(V);
  If Length(S) > 60 Then S := Copy(S, 1, 57) + '...';
  ThrowFull('Impossible de convertir la valeur ' + #174 + ' ' + S + ' ' + #175 + ' du type ' + #174 + ' ' +
    TypeNameOf(V) + ' ' + #175 + ' en type ' + #174 + ' ' + T + ' ' + #175 + '.', 'PSInvalidCastException',
    'InvalidCastFromStringToInteger', 'InvalidArgument');
End;

Function ToDbl(Const V : TVal) : Double;
Var D : Double; IsI : Boolean;
Begin
  If Not ToNumber(V, D, IsI) Then ThrowConv(V, 'System.Double');
  ToDbl := D;
End;

Function ToInt(Const V : TVal) : LongInt;
Var D : Double; IsI : Boolean;
Begin
  If Not ToNumber(V, D, IsI) Then ThrowConv(V, 'System.Int32');
  D := RoundEven(D);
  If (D < -2147483648.0) Or (D > 2147483647.0) Then ThrowConv(V, 'System.Int32');
  ToInt := Trunc(D);
End;

{ entier sans erreur (defaut si impossible) }
Function ToIntDef(Const V : TVal; Def : LongInt) : LongInt;
Var D : Double; IsI : Boolean;
Begin
  If Not ToNumber(V, D, IsI) Then Begin ToIntDef := Def; Exit; End;
  D := RoundEven(D);
  If (D < -2147483648.0) Or (D > 2147483647.0) Then ToIntDef := Def Else ToIntDef := Trunc(D);
End;

Function ToBool(Const V : TVal) : Boolean;
Begin
  Case V.K Of
    vkNull : ToBool := False;
    vkBool, vkInt : ToBool := V.I <> 0;
    vkNum : ToBool := V.D <> 0;
    vkStr : ToBool := V.S <> '';
    vkArr :
      If V.O^.N = 0 Then ToBool := False
      Else If V.O^.N = 1 Then ToBool := ToBool(V.O^.Items[0])
      Else ToBool := True;
    vkSpan : ToBool := V.D <> 0;
  Else
    ToBool := True;
  End;
End;

Function IsNumV(Const V : TVal) : Boolean;
Begin
  IsNumV := (V.K = vkInt) Or (V.K = vkNum);
End;

{ egalite (operateur -eq) : le type de gauche decide de la conversion }
Function EqVals(Const A, B : TVal; CaseS : Boolean) : Boolean;
Var D1, D2 : Double; I1, I2 : Boolean; S : AnsiString; T : Double;
Begin
  EqVals := False;
  Case A.K Of
    vkNull : EqVals := (B.K = vkNull);
    vkBool : EqVals := (A.I <> 0) = ToBool(B);
    vkInt, vkNum :
      Begin
        If B.K = vkNull Then Exit;
        If (B.K = vkStr) And (TrimS(B.S) = '') And (B.I = 0) Then Exit;
        If Not ToNumber(B, D2, I2) Then Exit;
        If A.K = vkInt Then D1 := A.I Else D1 := A.D;
        EqVals := D1 = D2;
      End;
    vkStr :
      Begin
        If B.K = vkNull Then Exit;
        S := ToStr(B);
        If CaseS Then EqVals := A.S = S Else EqVals := SameText(A.S, S);
      End;
    vkDate :
      If B.K = vkDate Then EqVals := Abs(A.D - B.D) < 1.0E-9
      Else If (B.K = vkStr) And ParseDate(B.S, T) Then EqVals := Abs(A.D - T) < 1.0E-9;
    vkSpan : If B.K = vkSpan Then EqVals := A.D = B.D;
    vkType : EqVals := (B.K = vkType) And SameText(A.S, B.S);
  Else
    EqVals := (A.K = B.K) And (A.O = B.O);
  End;
  If I1 Or (D1 = 0) Then ;
End;

{ comparaison pour -lt -gt et le tri : -1, 0, 1 }
Function CmpVals(Const A, B : TVal; CaseS : Boolean) : LongInt;
Var D1, D2, T : Double; I1, I2 : Boolean; S : AnsiString;
Begin
  CmpVals := 0;
  If (A.K = vkNull) And (B.K = vkNull) Then Exit;
  If A.K = vkNull Then Begin CmpVals := -1; Exit; End;
  If B.K = vkNull Then Begin CmpVals := 1; Exit; End;
  Case A.K Of
    vkInt, vkNum, vkBool :
      Begin
        If ToNumber(A, D1, I1) And ToNumber(B, D2, I2) Then
        Begin
          If D1 < D2 Then CmpVals := -1 Else If D1 > D2 Then CmpVals := 1;
        End
        Else
        Begin
          { nombre contre texte : le texte vient apres }
          S := ToStr(B);
          CmpVals := CompareText(ToStr(A), S);
          If (B.K = vkStr) Then CmpVals := -1;
        End;
      End;
    vkDate :
      Begin
        If B.K = vkDate Then T := B.D
        Else If Not ParseDate(ToStr(B), T) Then T := 0;
        If A.D < T Then CmpVals := -1 Else If A.D > T Then CmpVals := 1;
      End;
    vkSpan :
      Begin
        If B.K = vkSpan Then T := B.D Else T := ToDbl(B);
        If A.D < T Then CmpVals := -1 Else If A.D > T Then CmpVals := 1;
      End;
  Else
    If CaseS Then CmpVals := CompareStrC(ToStr(A), ToStr(B))
    Else
    Begin
      CmpVals := CompareText(ToStr(A), ToStr(B));
      { a egalite sans la casse : minuscules avant majuscules (culture) }
      If (CmpVals = 0) Then CmpVals := -CompareStrC(ToStr(A), ToStr(B));
    End;
  End;
End;

{ ---------- portees de variables ---------- }

Function NewScope(Parent : PScope) : PScope;
Var S : PScope;
Begin
  New(S);
  FillChar(S^, SizeOf(TScope), 0);
  S^.Parent := Parent;
  If NScopes >= Length(ScopeStk) Then SetLength(ScopeStk, NScopes * 2 + 16);
  ScopeStk[NScopes] := S;
  Inc(NScopes);
  NewScope := S;
End;

Procedure FreeScope(S : PScope);
Var K : LongInt;
Begin
  For K := NScopes - 1 DownTo 0 Do
    If ScopeStk[K] = S Then
    Begin
      ScopeStk[K] := ScopeStk[NScopes - 1];
      Dec(NScopes);
      Break;
    End;
  SetLength(S^.Names, 0);
  SetLength(S^.Orig, 0);
  SetLength(S^.Vals, 0);
  SetLength(S^.Opt, 0);
  Dispose(S);
End;

Function ScFind(S : PScope; Const U : AnsiString) : LongInt;
Var K : LongInt;
Begin
  For K := 0 To S^.N - 1 Do
    If S^.Names[K] = U Then
    Begin
      ScFind := K;
      Exit;
    End;
  ScFind := -1;
End;

Procedure ScSet(S : PScope; Const Name : AnsiString; Const V : TVal);
Var U : AnsiString; K : LongInt;
Begin
  U := UpStr(Name);
  K := ScFind(S, U);
  If K >= 0 Then
  Begin
    If S^.Opt[K] <> 0 Then
      ThrowFull('Impossible de remplacer la variable ' + Name + ', car elle est constante ou en lecture seule.',
        'SessionStateUnauthorizedAccessException', 'VariableNotWritable', 'WriteError');
    S^.Vals[K] := V;
    Exit;
  End;
  If S^.N >= Length(S^.Vals) Then
  Begin
    K := S^.N * 2 + 8;
    SetLength(S^.Vals, K);
    SetLength(S^.Names, K);
    SetLength(S^.Orig, K);
    SetLength(S^.Opt, K);
  End;
  S^.Names[S^.N] := U;
  S^.Orig[S^.N] := Name;
  S^.Vals[S^.N] := V;
  S^.Opt[S^.N] := 0;
  Inc(S^.N);
End;

Procedure ScDel(S : PScope; Const Name : AnsiString);
Var K, J : LongInt;
Begin
  K := ScFind(S, UpStr(Name));
  If K < 0 Then Exit;
  For J := K To S^.N - 2 Do
  Begin
    S^.Names[J] := S^.Names[J + 1];
    S^.Orig[J] := S^.Orig[J + 1];
    S^.Vals[J] := S^.Vals[J + 1];
    S^.Opt[J] := S^.Opt[J + 1];
  End;
  Dec(S^.N);
  S^.Names[S^.N] := '';
  S^.Orig[S^.N] := '';
  S^.Vals[S^.N] := NullV;
End;

{ cherche la variable dans la portee courante puis ses parentes }
Function VarFind(Const Name : AnsiString; Var V : TVal) : Boolean;
Var S : PScope; U : AnsiString; K : LongInt;
Begin
  U := UpStr(Name);
  S := CurScope;
  While S <> Nil Do
  Begin
    K := ScFind(S, U);
    If K >= 0 Then
    Begin
      V := S^.Vals[K];
      VarFind := True;
      Exit;
    End;
    S := S^.Parent;
  End;
  V := NullV;
  VarFind := False;
End;

Function VarGet(Const Name : AnsiString) : TVal;
Begin
  VarFind(Name, Result);
End;

Procedure VarSetLocal(Const Name : AnsiString; Const V : TVal);
Begin
  ScSet(CurScope, Name, V);
End;

Procedure VarSetConst(Const Name : AnsiString; Const V : TVal; Opt : LongInt);
Var K : LongInt;
Begin
  ScSet(GlobalScope, Name, V);
  K := ScFind(GlobalScope, UpStr(Name));
  If K >= 0 Then GlobalScope^.Opt[K] := Opt;
End;

Function GetOFS : AnsiString;
Var V : TVal;
Begin
  If VarFind('OFS', V) And (V.K <> vkNull) Then GetOFS := ToStr(V) Else GetOFS := ' ';
End;

{ ==================================================================== }
{ Partie 4 - Expressions regulieres (syntaxe de .NET)                  }
{ ==================================================================== }
{ Le motif est analyse en arbre (TRxNode) puis traduit en programme
  pour une machine a retour arriere (pile explicite, pas de recursion
  Pascal pendant la recherche) : Char, Any, Class, Split, Jmp, Save
  (captures, annulees au retour arriere), assertions (^ $ \b \B \A \z
  \Z), references arriere, anticipations et retrospections. Les
  repetitions {n,m} recopient le code de l'atome. Un compteur de pas
  borne les motifs pathologiques. }

Const
  roChar = 1; roAny = 2; roClass = 3; roSplit = 4; roJmp = 5; roSave = 6; roMatch = 7;
  roBol = 8; roEol = 9; roWordB = 10; roNWordB = 11; roStrBeg = 12; roStrEnd = 13; roStrEndNl = 14;
  roBackref = 15; roLook = 16; roLookEnd = 17; roMark = 18; roCheck = 19; roAnyNl = 20;
  { noeuds de l'arbre }
  rnChar = 1; rnAny = 2; rnClass = 3; rnCat = 4; rnAlt = 5; rnGroup = 6; rnRep = 7; rnAssert = 8;
  rnBackref = 9; rnLook = 10; rnEmpty = 11;
  RxMaxSteps = 3000000;

Type
  TRxSet = Array[0..31] Of Byte;
  PRxNode = ^TRxNode;
  TRxNode = Record
    T, C, Min, Max, Grp, Neg : LongInt;
    Lazy, Behind : Boolean;
    A, B, Next : PRxNode;    { A : premier enfant ; Next : frere }
  End;
  TRxIns = Record
    Op, X, Y : LongInt;
  End;
  PRegex = ^TRegex;
  TRegex = Record
    Pat : AnsiString;
    Opts : LongInt;
    Prog : Array Of TRxIns;
    NP : LongInt;
    Sets : Array Of TRxSet;
    NSets : LongInt;
    NGroups : LongInt;
    GNames : TStrArr;
    NMarks : LongInt;
    ICase, Multi, Single : Boolean;
    Err : AnsiString;
  End;

Const
  rxIgnoreCase = 1; rxMultiline = 2; rxSingleline = 4;

Var
  RxCaps : Array Of LongInt;          { debut / fin de chaque groupe (1..), -1 : absent }
  RxCache : Array[0..31] Of PRegex;
  RxCacheNext : LongInt;
  { analyse }
  RxP : AnsiString;
  RxPos : LongInt;
  RxCur : PRegex;
  RxNodes : Array Of PRxNode;
  RxNNodes : LongInt;

Function RxNew(T : LongInt) : PRxNode;
Var N : PRxNode;
Begin
  New(N);
  FillChar(N^, SizeOf(TRxNode), 0);
  N^.T := T;
  If RxNNodes >= Length(RxNodes) Then SetLength(RxNodes, RxNNodes * 2 + 64);
  RxNodes[RxNNodes] := N;
  Inc(RxNNodes);
  RxNew := N;
End;

Procedure RxFreeNodes;
Var K : LongInt;
Begin
  For K := 0 To RxNNodes - 1 Do Dispose(RxNodes[K]);
  RxNNodes := 0;
End;

Procedure RxFail(Const M : AnsiString);
Begin
  If RxCur^.Err = '' Then RxCur^.Err := M;
End;

Function IsWordCh(C : Char) : Boolean;
Begin
  IsWordCh := IsAlnum(C) And ((Ord(C) < 128) Or (Ord(C) <= 165) Or (Ord(C) In [181..183, 198, 199, 208..216, 222, 224..237]));
End;

Procedure SetAdd(Var St : TRxSet; C : LongInt);
Begin
  St[C Shr 3] := St[C Shr 3] Or (1 Shl (C And 7));
End;

Function SetHas(Const St : TRxSet; C : LongInt) : Boolean;
Begin
  SetHas := (St[C Shr 3] And (1 Shl (C And 7))) <> 0;
End;

Procedure SetAddClass(Var St : TRxSet; Cl : Char);
Var C : LongInt;
Begin
  For C := 0 To 255 Do
    Case Cl Of
      'd' : If IsDigit(Chr(C)) Then SetAdd(St, C);
      'D' : If Not IsDigit(Chr(C)) Then SetAdd(St, C);
      'w' : If IsWordCh(Chr(C)) Then SetAdd(St, C);
      'W' : If Not IsWordCh(Chr(C)) Then SetAdd(St, C);
      's' : If (C = 32) Or ((C >= 9) And (C <= 13)) Or (C = 255) Then SetAdd(St, C);
      'S' : If Not ((C = 32) Or ((C >= 9) And (C <= 13)) Or (C = 255)) Then SetAdd(St, C);
    End;
End;

Function RxNewSet(Const St : TRxSet) : LongInt;
Begin
  If RxCur^.NSets >= Length(RxCur^.Sets) Then SetLength(RxCur^.Sets, RxCur^.NSets * 2 + 8);
  RxCur^.Sets[RxCur^.NSets] := St;
  RxNewSet := RxCur^.NSets;
  Inc(RxCur^.NSets);
End;

Function RxPeek : Char;
Begin
  If RxPos <= Length(RxP) Then RxPeek := RxP[RxPos] Else RxPeek := #0;
End;

Function RxEof : Boolean;
Begin
  RxEof := RxPos > Length(RxP);
End;

{ caractere d'echappement simple (\n, \t, \x41...) ; -1 : classe }
Function RxEscChar(C : Char) : LongInt;
Var V, K : LongInt;
Begin
  Case C Of
    'n' : RxEscChar := 10;
    't' : RxEscChar := 9;
    'r' : RxEscChar := 13;
    'f' : RxEscChar := 12;
    'v' : RxEscChar := 11;
    'a' : RxEscChar := 7;
    'e' : RxEscChar := 27;
    '0' : RxEscChar := 0;
    'x' :
      Begin
        V := 0;
        For K := 1 To 2 Do
          If (RxPos <= Length(RxP)) And (HexVal(RxP[RxPos]) >= 0) Then
          Begin
            V := V * 16 + HexVal(RxP[RxPos]);
            Inc(RxPos);
          End;
        RxEscChar := V;
      End;
    'u' :
      Begin
        V := 0;
        For K := 1 To 4 Do
          If (RxPos <= Length(RxP)) And (HexVal(RxP[RxPos]) >= 0) Then
          Begin
            V := V * 16 + HexVal(RxP[RxPos]);
            Inc(RxPos);
          End;
        RxEscChar := Ord(UniToCp850(V));
      End;
  Else
    RxEscChar := Ord(C);
  End;
End;

Function RxParseAlt : PRxNode; Forward;

Function RxParseClass : PRxNode;
Var St : TRxSet; Neg : Boolean; C, Lo, Hi, K : LongInt; Ch : Char; First : Boolean; N : PRxNode;
Begin
  FillChar(St, SizeOf(St), 0);
  Neg := False;
  If RxPeek = '^' Then
  Begin
    Neg := True;
    Inc(RxPos);
  End;
  First := True;
  While Not RxEof And ((RxPeek <> ']') Or First) Do
  Begin
    First := False;
    Ch := RxP[RxPos];
    Inc(RxPos);
    Lo := -1;
    If Ch = '\' Then
    Begin
      If RxEof Then Break;
      Ch := RxP[RxPos];
      Inc(RxPos);
      If Ch In ['d', 'D', 'w', 'W', 's', 'S'] Then
      Begin
        SetAddClass(St, Ch);
        Continue;
      End;
      If Ch = 'b' Then Lo := 8 Else Lo := RxEscChar(Ch);
    End
    Else If (Ch = '[') And (RxPeek = ':') Then
    Begin
      { [:alpha:] : rare, lu comme texte }
      Lo := Ord(Ch);
    End
    Else Lo := Ord(Ch);
    Hi := Lo;
    If (RxPeek = '-') And (RxPos + 1 <= Length(RxP)) And (RxP[RxPos + 1] <> ']') Then
    Begin
      Inc(RxPos);
      Ch := RxP[RxPos];
      Inc(RxPos);
      If Ch = '\' Then
      Begin
        Ch := RxP[RxPos];
        Inc(RxPos);
        Hi := RxEscChar(Ch);
      End
      Else Hi := Ord(Ch);
    End;
    For C := Lo To Hi Do
    Begin
      SetAdd(St, C);
      If RxCur^.ICase Then
      Begin
        SetAdd(St, Ord(UpTab[C]));
        SetAdd(St, Ord(LoTab[C]));
      End;
    End;
  End;
  If RxPeek = ']' Then Inc(RxPos) Else RxFail('[ sans ]');
  If Neg Then
    For K := 0 To 31 Do St[K] := Not St[K];
  N := RxNew(rnClass);
  N^.C := RxNewSet(St);
  RxParseClass := N;
End;

Function RxParseAtom : PRxNode;
Var N : PRxNode; Ch : Char; St : TRxSet; Name : AnsiString; K, V : LongInt;
Begin
  RxParseAtom := Nil;
  Ch := RxP[RxPos];
  Inc(RxPos);
  Case Ch Of
    '.' :
      Begin
        N := RxNew(rnAny);
        RxParseAtom := N;
      End;
    '^' :
      Begin
        N := RxNew(rnAssert);
        N^.C := roBol;
        RxParseAtom := N;
      End;
    '$' :
      Begin
        N := RxNew(rnAssert);
        N^.C := roEol;
        RxParseAtom := N;
      End;
    '[' : RxParseAtom := RxParseClass;
    '(' :
      Begin
        N := Nil;
        If RxPeek = '?' Then
        Begin
          Inc(RxPos);
          Ch := RxPeek;
          If Ch = ':' Then
          Begin
            Inc(RxPos);
            N := RxNew(rnGroup);
            N^.Grp := -1;
            N^.A := RxParseAlt;
          End
          Else If (Ch = '=') Or (Ch = '!') Then
          Begin
            Inc(RxPos);
            N := RxNew(rnLook);
            If Ch = '!' Then N^.Neg := 1;
            N^.A := RxParseAlt;
          End
          Else If (Ch = '<') And (RxPos + 1 <= Length(RxP)) And ((RxP[RxPos + 1] = '=') Or (RxP[RxPos + 1] = '!')) Then
          Begin
            Inc(RxPos);
            N := RxNew(rnLook);
            N^.Behind := True;
            If RxPeek = '!' Then N^.Neg := 1;
            Inc(RxPos);
            N^.A := RxParseAlt;
          End
          Else If (Ch = '<') Or (Ch = '''') Or (Ch = 'P') Then
          Begin
            If Ch = 'P' Then Inc(RxPos);
            Inc(RxPos);
            Name := '';
            While Not RxEof And (RxPeek <> '>') And (RxPeek <> '''') Do
            Begin
              Name := Name + RxPeek;
              Inc(RxPos);
            End;
            Inc(RxPos);
            Inc(RxCur^.NGroups);
            N := RxNew(rnGroup);
            N^.Grp := RxCur^.NGroups;
            If Length(RxCur^.GNames) <= RxCur^.NGroups Then SetLength(RxCur^.GNames, RxCur^.NGroups + 8);
            RxCur^.GNames[RxCur^.NGroups] := Name;
            N^.A := RxParseAlt;
          End
          Else
          Begin
            { options en ligne (?imsx-imsx) ou (?i:...) }
            V := 1;
            While Not RxEof And (RxPeek <> ')') And (RxPeek <> ':') Do
            Begin
              Case RxPeek Of
                '-' : V := 0;
                'i' : RxCur^.ICase := V = 1;
                'm' : RxCur^.Multi := V = 1;
                's' : RxCur^.Single := V = 1;
              End;
              Inc(RxPos);
            End;
            If RxPeek = ':' Then
            Begin
              Inc(RxPos);
              N := RxNew(rnGroup);
              N^.Grp := -1;
              N^.A := RxParseAlt;
            End
            Else
            Begin
              Inc(RxPos);
              RxParseAtom := RxNew(rnEmpty);
              Exit;
            End;
          End;
        End
        Else
        Begin
          Inc(RxCur^.NGroups);
          N := RxNew(rnGroup);
          N^.Grp := RxCur^.NGroups;
          If Length(RxCur^.GNames) <= RxCur^.NGroups Then SetLength(RxCur^.GNames, RxCur^.NGroups + 8);
          RxCur^.GNames[RxCur^.NGroups] := '';
          N^.A := RxParseAlt;
        End;
        If RxPeek = ')' Then Inc(RxPos) Else RxFail('( sans )');
        RxParseAtom := N;
      End;
    '\' :
      Begin
        If RxEof Then
        Begin
          RxFail('\ en fin de motif');
          Exit;
        End;
        Ch := RxP[RxPos];
        Inc(RxPos);
        Case Ch Of
          'd', 'D', 'w', 'W', 's', 'S' :
            Begin
              FillChar(St, SizeOf(St), 0);
              SetAddClass(St, Ch);
              N := RxNew(rnClass);
              N^.C := RxNewSet(St);
            End;
          'b' : Begin N := RxNew(rnAssert); N^.C := roWordB; End;
          'B' : Begin N := RxNew(rnAssert); N^.C := roNWordB; End;
          'A', 'G' : Begin N := RxNew(rnAssert); N^.C := roStrBeg; End;
          'z' : Begin N := RxNew(rnAssert); N^.C := roStrEnd; End;
          'Z' : Begin N := RxNew(rnAssert); N^.C := roStrEndNl; End;
          '1'..'9' :
            Begin
              V := Ord(Ch) - 48;
              While IsDigit(RxPeek) And (V * 10 + Ord(RxPeek) - 48 <= RxCur^.NGroups) Do
              Begin
                V := V * 10 + Ord(RxPeek) - 48;
                Inc(RxPos);
              End;
              N := RxNew(rnBackref);
              N^.C := V;
            End;
          'k' :
            Begin
              Name := '';
              If (RxPeek = '<') Or (RxPeek = '''') Then
              Begin
                Inc(RxPos);
                While Not RxEof And (RxPeek <> '>') And (RxPeek <> '''') Do
                Begin
                  Name := Name + RxPeek;
                  Inc(RxPos);
                End;
                Inc(RxPos);
              End;
              N := RxNew(rnBackref);
              N^.C := 0;
              For K := 1 To RxCur^.NGroups Do
                If SameText(RxCur^.GNames[K], Name) Then N^.C := K;
            End;
        Else
          N := RxNew(rnChar);
          N^.C := RxEscChar(Ch);
        End;
        RxParseAtom := N;
      End;
  Else
    N := RxNew(rnChar);
    N^.C := Ord(Ch);
    RxParseAtom := N;
  End;
End;

{ atome suivi de ses quantificateurs }
Function RxParseRep : PRxNode;
Var N, R : PRxNode; Mn, Mx, Sv : LongInt; Ok : Boolean;
Begin
  N := RxParseAtom;
  While (N <> Nil) And Not RxEof Do
  Begin
    Mn := -1; Mx := -1;
    Case RxPeek Of
      '*' : Begin Mn := 0; Mx := -1; Inc(RxPos); End;
      '+' : Begin Mn := 1; Mx := -1; Inc(RxPos); End;
      '?' : Begin Mn := 0; Mx := 1; Inc(RxPos); End;
      '{' :
        Begin
          Sv := RxPos;
          Inc(RxPos);
          Ok := IsDigit(RxPeek);
          Mn := 0;
          While IsDigit(RxPeek) Do
          Begin
            Mn := Mn * 10 + Ord(RxPeek) - 48;
            Inc(RxPos);
          End;
          Mx := Mn;
          If RxPeek = ',' Then
          Begin
            Inc(RxPos);
            If IsDigit(RxPeek) Then
            Begin
              Mx := 0;
              While IsDigit(RxPeek) Do
              Begin
                Mx := Mx * 10 + Ord(RxPeek) - 48;
                Inc(RxPos);
              End;
            End
            Else Mx := -1;
          End;
          If Ok And (RxPeek = '}') Then Inc(RxPos)
          Else
          Begin
            RxPos := Sv;
            Break;
          End;
          If Mn > 1000 Then Mn := 1000;
          If Mx > 1000 Then Mx := 1000;
        End;
    Else
      Break;
    End;
    If Mn < 0 Then Break;
    R := RxNew(rnRep);
    R^.A := N;
    R^.Min := Mn;
    R^.Max := Mx;
    If RxPeek = '?' Then
    Begin
      R^.Lazy := True;
      Inc(RxPos);
    End
    Else If RxPeek = '+' Then Inc(RxPos);
    N := R;
  End;
  RxParseRep := N;
End;

Function RxParseCat : PRxNode;
Var N, Last, X : PRxNode;
Begin
  N := RxNew(rnCat);
  Last := Nil;
  While Not RxEof And (RxPeek <> '|') And (RxPeek <> ')') Do
  Begin
    X := RxParseRep;
    If X = Nil Then Break;
    If Last = Nil Then N^.A := X Else Last^.Next := X;
    Last := X;
  End;
  RxParseCat := N;
End;

Function RxParseAlt : PRxNode;
Var N, X, Last : PRxNode;
Begin
  X := RxParseCat;
  If RxPeek <> '|' Then
  Begin
    RxParseAlt := X;
    Exit;
  End;
  N := RxNew(rnAlt);
  N^.A := X;
  Last := X;
  While RxPeek = '|' Do
  Begin
    Inc(RxPos);
    X := RxParseCat;
    Last^.Next := X;
    Last := X;
  End;
  RxParseAlt := N;
End;

{ ---------- generation du programme ---------- }

Function RxEmit(Op, X, Y : LongInt) : LongInt;
Begin
  With RxCur^ Do
  Begin
    If NP >= Length(Prog) Then SetLength(Prog, NP * 2 + 64);
    Prog[NP].Op := Op;
    Prog[NP].X := X;
    Prog[NP].Y := Y;
    RxEmit := NP;
    Inc(NP);
  End;
End;

Procedure RxGen(N : PRxNode);
Var X : PRxNode; K, L1, L2, Sp, Mk : LongInt; Jumps : Array Of LongInt; NJ : LongInt;
Begin
  If N = Nil Then Exit;
  If RxCur^.NP > 200000 Then
  Begin
    RxFail('motif trop grand');
    Exit;
  End;
  Case N^.T Of
    rnEmpty : ;
    rnChar :
      If RxCur^.ICase Then
      Begin
        If UpTab[N^.C] <> LoTab[N^.C] Then RxEmit(roChar, Ord(UpTab[N^.C]), Ord(LoTab[N^.C]))
        Else RxEmit(roChar, N^.C, N^.C);
      End
      Else RxEmit(roChar, N^.C, N^.C);
    rnAny : If RxCur^.Single Then RxEmit(roAnyNl, 0, 0) Else RxEmit(roAny, 0, 0);
    rnClass : RxEmit(roClass, N^.C, 0);
    rnAssert :
      Begin
        If (N^.C = roBol) Or (N^.C = roEol) Then
        Begin
          If RxCur^.Multi Then RxEmit(N^.C, 1, 0) Else RxEmit(N^.C, 0, 0);
        End
        Else RxEmit(N^.C, 0, 0);
      End;
    rnBackref : RxEmit(roBackref, N^.C, 0);
    rnCat :
      Begin
        X := N^.A;
        While X <> Nil Do
        Begin
          RxGen(X);
          X := X^.Next;
        End;
      End;
    rnAlt :
      Begin
        SetLength(Jumps, 0);
        NJ := 0;
        X := N^.A;
        While X <> Nil Do
        Begin
          If X^.Next <> Nil Then
          Begin
            Sp := RxEmit(roSplit, RxCur^.NP + 1, 0);
            RxGen(X);
            SetLength(Jumps, NJ + 1);
            Jumps[NJ] := RxEmit(roJmp, 0, 0);
            Inc(NJ);
            RxCur^.Prog[Sp].Y := RxCur^.NP;
          End
          Else RxGen(X);
          X := X^.Next;
        End;
        For K := 0 To NJ - 1 Do RxCur^.Prog[Jumps[K]].X := RxCur^.NP;
      End;
    rnGroup :
      Begin
        If N^.Grp > 0 Then RxEmit(roSave, N^.Grp * 2, 0);
        RxGen(N^.A);
        If N^.Grp > 0 Then RxEmit(roSave, N^.Grp * 2 + 1, 0);
      End;
    rnLook :
      Begin
        L1 := RxEmit(roLook, 0, N^.Neg);
        If N^.Behind Then RxCur^.Prog[L1].Y := N^.Neg + 2;
        RxGen(N^.A);
        RxEmit(roLookEnd, 0, 0);
        RxCur^.Prog[L1].X := RxCur^.NP;
      End;
    rnRep :
      Begin
        For K := 1 To N^.Min Do RxGen(N^.A);
        If N^.Max = -1 Then
        Begin
          { boucle : L1: split L2, L3 ; L2: mark ; atome ; check ; jmp L1 ; L3: }
          Mk := RxCur^.NMarks;
          Inc(RxCur^.NMarks);
          L1 := RxEmit(roSplit, 0, 0);
          RxEmit(roMark, Mk, 0);
          RxGen(N^.A);
          RxEmit(roCheck, Mk, 0);
          RxEmit(roJmp, L1, 0);
          L2 := RxCur^.NP;
          If N^.Lazy Then
          Begin
            RxCur^.Prog[L1].X := L2;
            RxCur^.Prog[L1].Y := L1 + 1;
          End
          Else
          Begin
            RxCur^.Prog[L1].X := L1 + 1;
            RxCur^.Prog[L1].Y := L2;
          End;
        End
        Else
        Begin
          SetLength(Jumps, 0);
          NJ := 0;
          For K := N^.Min + 1 To N^.Max Do
          Begin
            Sp := RxEmit(roSplit, 0, 0);
            SetLength(Jumps, NJ + 1);
            Jumps[NJ] := Sp;
            Inc(NJ);
            RxGen(N^.A);
          End;
          For K := 0 To NJ - 1 Do
            If N^.Lazy Then
            Begin
              RxCur^.Prog[Jumps[K]].X := RxCur^.NP;
              RxCur^.Prog[Jumps[K]].Y := Jumps[K] + 1;
            End
            Else
            Begin
              RxCur^.Prog[Jumps[K]].X := Jumps[K] + 1;
              RxCur^.Prog[Jumps[K]].Y := RxCur^.NP;
            End;
        End;
      End;
  End;
End;

Function RxCompile(Const Pat : AnsiString; Opts : LongInt) : PRegex;
Var R : PRegex; K : LongInt; Root : PRxNode;
Begin
  For K := 0 To 31 Do
    If (RxCache[K] <> Nil) And (RxCache[K]^.Opts = Opts) And (RxCache[K]^.Pat = Pat) Then
    Begin
      RxCompile := RxCache[K];
      Exit;
    End;
  New(R);
  FillChar(R^, SizeOf(TRegex), 0);
  R^.Pat := Pat;
  R^.Opts := Opts;
  R^.ICase := (Opts And rxIgnoreCase) <> 0;
  R^.Multi := (Opts And rxMultiline) <> 0;
  R^.Single := (Opts And rxSingleline) <> 0;
  SetLength(R^.GNames, 8);
  RxCur := R;
  RxP := Pat;
  RxPos := 1;
  Root := RxParseAlt;
  If Not RxEof Then
  Begin
    If RxPeek = ')' Then RxFail('trop de )') Else RxFail('motif non valable');
  End;
  If R^.Err = '' Then
  Begin
    RxEmit(roSave, 0, 0);
    RxGen(Root);
    RxEmit(roSave, 1, 0);
    RxEmit(roMatch, 0, 0);
  End;
  RxFreeNodes;
  If R^.Err <> '' Then
  Begin
    ThrowFull('Le motif d''expression r'#130'guli'#138're ' + #174 + ' ' + Pat + ' ' + #175 + ' n''est pas valable : ' +
      R^.Err + '.', 'ArgumentException', 'InvalidRegularExpression', 'InvalidArgument');
  End;
  { cache circulaire (l'ancien programme est libere) }
  K := RxCacheNext;
  RxCacheNext := (RxCacheNext + 1) And 31;
  If RxCache[K] <> Nil Then
  Begin
    SetLength(RxCache[K]^.Prog, 0);
    SetLength(RxCache[K]^.Sets, 0);
    SetLength(RxCache[K]^.GNames, 0);
    RxCache[K]^.Pat := '';
    Dispose(RxCache[K]);
  End;
  RxCache[K] := R;
  RxCompile := R;
End;

{ ---------- execution ---------- }

Var
  RxStk : Array Of LongInt;      { triplets : genre, a, b }
  RxMarks : Array Of LongInt;
  RxSteps : LongInt;

{ essaie le programme a partir de l'instruction Pc0 et de la position
  Sp0 ; rend la position de fin, -1 si echec. Captures dans RxCaps. }
Function RxRun(R : PRegex; Const S : AnsiString; Pc0, Sp0, LookEnd, StkBase : LongInt) : LongInt;
Var Pc, Sp, Top, L, K, N, A, B, Res : LongInt; Ok : Boolean; C : Char; Ins : TRxIns;

  Procedure Push(Kind, X, Y : LongInt);
  Begin
    If Top + 3 > Length(RxStk) Then SetLength(RxStk, Length(RxStk) * 2 + 3000);
    RxStk[Top] := Kind;
    RxStk[Top + 1] := X;
    RxStk[Top + 2] := Y;
    Top := Top + 3;
  End;

Begin
  RxRun := -1;
  L := Length(S);
  Top := StkBase;
  Pc := Pc0;
  Sp := Sp0;
  While True Do
  Begin
    Ok := True;
    Inc(RxSteps);
    If RxSteps > RxMaxSteps Then Exit;
    Ins := R^.Prog[Pc];
    Case Ins.Op Of
      roChar :
        If (Sp <= L) And ((Ord(S[Sp]) = Ins.X) Or (Ord(S[Sp]) = Ins.Y)) Then
        Begin
          Inc(Sp); Inc(Pc);
        End
        Else Ok := False;
      roAny :
        If (Sp <= L) And (S[Sp] <> #10) Then
        Begin
          Inc(Sp); Inc(Pc);
        End
        Else Ok := False;
      roAnyNl :
        If Sp <= L Then
        Begin
          Inc(Sp); Inc(Pc);
        End
        Else Ok := False;
      roClass :
        If (Sp <= L) And SetHas(R^.Sets[Ins.X], Ord(S[Sp])) Then
        Begin
          Inc(Sp); Inc(Pc);
        End
        Else Ok := False;
      roSplit :
        Begin
          Push(1, Ins.Y, Sp);
          Pc := Ins.X;
        End;
      roJmp : Pc := Ins.X;
      roSave :
        Begin
          Push(2, Ins.X, RxCaps[Ins.X]);
          RxCaps[Ins.X] := Sp;
          Inc(Pc);
        End;
      roMark :
        Begin
          Push(3, Ins.X, RxMarks[Ins.X]);
          RxMarks[Ins.X] := Sp;
          Inc(Pc);
        End;
      roCheck :
        If RxMarks[Ins.X] = Sp Then Ok := False Else Inc(Pc);
      roBol :
        If (Sp = 1) Or ((Ins.X = 1) And (S[Sp - 1] = #10)) Then Inc(Pc) Else Ok := False;
      roEol :
        If (Sp > L) Or ((Ins.X = 1) And ((S[Sp] = #10) Or ((S[Sp] = #13) And (Sp < L) And (S[Sp + 1] = #10)))) Or
           ((Ins.X = 0) And (Sp = L) And (S[Sp] = #10)) Then Inc(Pc)
        Else Ok := False;
      roStrBeg : If Sp = 1 Then Inc(Pc) Else Ok := False;
      roStrEnd : If Sp > L Then Inc(Pc) Else Ok := False;
      roStrEndNl : If (Sp > L) Or ((Sp = L) And (S[Sp] = #10)) Then Inc(Pc) Else Ok := False;
      roWordB, roNWordB :
        Begin
          A := 0; B := 0;
          If (Sp > 1) And IsWordCh(S[Sp - 1]) Then A := 1;
          If (Sp <= L) And IsWordCh(S[Sp]) Then B := 1;
          If ((A <> B) = (Ins.Op = roWordB)) Then Inc(Pc) Else Ok := False;
        End;
      roBackref :
        Begin
          A := RxCaps[Ins.X * 2];
          B := RxCaps[Ins.X * 2 + 1];
          If (A < 0) Or (B < 0) Then Ok := False
          Else
          Begin
            N := B - A;
            If Sp + N - 1 > L Then Ok := False
            Else
            Begin
              For K := 0 To N - 1 Do
              Begin
                C := S[Sp + K];
                If R^.ICase Then
                Begin
                  If UpTab[Ord(C)] <> UpTab[Ord(S[A + K])] Then Begin Ok := False; Break; End;
                End
                Else If C <> S[A + K] Then Begin Ok := False; Break; End;
              End;
              If Ok Then
              Begin
                Sp := Sp + N;
                Inc(Pc);
              End;
            End;
          End;
        End;
      roLook :
        Begin
          { sous-programme Pc+1 .. roLookEnd, sur la meme chaine, avec la
            pile au-dessus de celle-ci }
          If Ins.Y >= 2 Then
          Begin
            Res := -1;
            For K := Sp DownTo 1 Do
            Begin
              N := RxRun(R, S, Pc + 1, K, Sp, Top);
              If N = Sp Then Begin Res := N; Break; End;
            End;
            If (Res >= 0) = (Ins.Y = 2) Then Pc := Ins.X Else Ok := False;
          End
          Else
          Begin
            N := RxRun(R, S, Pc + 1, Sp, 0, Top);
            If (N >= 0) = (Ins.Y = 0) Then Pc := Ins.X Else Ok := False;
          End;
        End;
      roLookEnd :
        Begin
          If (LookEnd > 0) And (Sp <> LookEnd) Then Ok := False
          Else
          Begin
            RxRun := Sp;
            Exit;
          End;
        End;
      roMatch :
        Begin
          RxRun := Sp;
          Exit;
        End;
    End;
    If Not Ok Then
    Begin
      { retour arriere : annule les captures jusqu'au dernier choix }
      While True Do
      Begin
        If Top <= StkBase Then Exit;
        Top := Top - 3;
        Case RxStk[Top] Of
          1 :
            Begin
              Pc := RxStk[Top + 1];
              Sp := RxStk[Top + 2];
              Break;
            End;
          2 : RxCaps[RxStk[Top + 1]] := RxStk[Top + 2];
          3 : RxMarks[RxStk[Top + 1]] := RxStk[Top + 2];
        End;
      End;
    End;
  End;
End;

{ cherche la premiere correspondance a partir de Start ; RxCaps[0..1] :
  debut et fin (exclue) }
Function RxSearch(R : PRegex; Const S : AnsiString; Start : LongInt) : Boolean;
Var Sp, K, N : LongInt;
Begin
  RxSearch := False;
  N := (R^.NGroups + 1) * 2;
  If Length(RxCaps) < N Then SetLength(RxCaps, N + 16);
  If Length(RxMarks) < R^.NMarks + 1 Then SetLength(RxMarks, R^.NMarks + 16);
  RxSteps := 0;
  If Length(RxStk) < 3000 Then SetLength(RxStk, 3000);
  For Sp := Start To Length(S) + 1 Do
  Begin
    For K := 0 To N - 1 Do RxCaps[K] := -1;
    For K := 0 To R^.NMarks Do RxMarks[K] := -1;
    If RxRun(R, S, 0, Sp, 0, 0) >= 0 Then
    Begin
      RxSearch := True;
      Break;
    End;
    If RxSteps > RxMaxSteps Then Break;
    { motif ancre au debut : inutile de continuer }
    If (R^.Prog[1].Op = roStrBeg) Or ((R^.Prog[1].Op = roBol) And (R^.Prog[1].X = 0)) Then Break;
  End;
End;

{ ---------- outils ---------- }

{ echappe les caracteres speciaux ([regex]::Escape) }
Function RxEscape(Const S : AnsiString) : AnsiString;
Var R : AnsiString; K : LongInt;
Begin
  R := '';
  For K := 1 To Length(S) Do
    Case S[K] Of
      '\', '*', '+', '?', '|', '{', '[', '(', ')', '^', '$', '.', '#', ' ' : R := R + '\' + S[K];
      #9 : R := R + '\t';
      #10 : R := R + '\n';
      #13 : R := R + '\r';
    Else
      R := R + S[K];
    End;
  RxEscape := R;
End;

{ joker (-like) -> correspondance : * ? [abc] [a-z] ; ` echappe }
Function WildMatch(Const Pat, S : AnsiString; CaseS : Boolean) : Boolean;
Var P, I, StarP, StarI, K : LongInt; Ok, Neg, Found : Boolean; C, Lo, Hi : Char;

  Function Eq(A, B : Char) : Boolean;
  Begin
    If CaseS Then Eq := A = B Else Eq := UpTab[Ord(A)] = UpTab[Ord(B)];
  End;

Begin
  P := 1; I := 1; StarP := 0; StarI := 0;
  While I <= Length(S) Do
  Begin
    Ok := False;
    If P <= Length(Pat) Then
    Begin
      C := Pat[P];
      If C = '*' Then
      Begin
        StarP := P;
        StarI := I;
        Inc(P);
        Continue;
      End
      Else If C = '?' Then
      Begin
        Ok := True;
        Inc(P);
      End
      Else If C = '[' Then
      Begin
        K := P + 1;
        Neg := False;
        If (K <= Length(Pat)) And ((Pat[K] = '!') Or (Pat[K] = '^')) Then
        Begin
          Neg := True;
          Inc(K);
        End;
        Found := False;
        While (K <= Length(Pat)) And (Pat[K] <> ']') Do
        Begin
          Lo := Pat[K];
          Hi := Lo;
          If (K + 2 <= Length(Pat)) And (Pat[K + 1] = '-') And (Pat[K + 2] <> ']') Then
          Begin
            Hi := Pat[K + 2];
            K := K + 2;
          End;
          If CaseS Then
          Begin
            If (S[I] >= Lo) And (S[I] <= Hi) Then Found := True;
          End
          Else If ((UpTab[Ord(S[I])] >= UpTab[Ord(Lo)]) And (UpTab[Ord(S[I])] <= UpTab[Ord(Hi)])) Or
                  ((LoTab[Ord(S[I])] >= LoTab[Ord(Lo)]) And (LoTab[Ord(S[I])] <= LoTab[Ord(Hi)])) Then Found := True;
          Inc(K);
        End;
        If Found <> Neg Then
        Begin
          Ok := True;
          P := K + 1;
        End;
      End
      Else
      Begin
        If (C = '`') And (P < Length(Pat)) Then
        Begin
          Inc(P);
          C := Pat[P];
        End;
        If Eq(C, S[I]) Then
        Begin
          Ok := True;
          Inc(P);
        End;
      End;
    End;
    If Ok Then Inc(I)
    Else If StarP > 0 Then
    Begin
      P := StarP + 1;
      Inc(StarI);
      I := StarI;
    End
    Else
    Begin
      WildMatch := False;
      Exit;
    End;
  End;
  While (P <= Length(Pat)) And (Pat[P] = '*') Do Inc(P);
  WildMatch := P > Length(Pat);
End;

Function HasWild(Const S : AnsiString) : Boolean;
Begin
  HasWild := (Pos('*', S) > 0) Or (Pos('?', S) > 0) Or (Pos('[', S) > 0);
End;

{ ==================================================================== }
{ Partie 5 - Analyseur (mode commande et mode expression)              }
{ ==================================================================== }

Const
  { instructions }
  nStmts = 1; nPipe = 2; nChain = 3; nCmd = 4; nArg = 5; nRedir = 6; nAssign = 7; nIf = 8; nClause = 9;
  nWhile = 10; nDo = 11; nFor = 12; nForeach = 13; nSwitch = 14; nFunc = 15; nTry = 16; nCatch = 17;
  nThrow = 18; nReturn = 19; nBreak = 20; nContinue = 21; nExit = 22; nSBDef = 23; nParam = 24; nTrap = 25;
  nEmpty = 26;
  { expressions }
  nConst = 40; nExpStr = 41; nVar = 42; nArrLit = 43; nArrExpr = 44; nSubExpr = 45; nParen = 46; nHash = 47;
  nPair = 48; nSB = 49; nBin = 50; nUn = 51; nPostInc = 52; nPreInc = 53; nCast = 54; nTypeLit = 55;
  nMember = 56; nInvoke = 57; nIndex = 58; nSplat = 59; nTernary = 60;
  { operateurs binaires }
  opAdd = 1; opSub = 2; opMul = 3; opDiv = 4; opMod = 5; opRange = 6; opFormat = 7;
  opEq = 10; opNe = 11; opGt = 12; opGe = 13; opLt = 14; opLe = 15; opLike = 16; opNotLike = 17;
  opMatch = 18; opNotMatch = 19; opReplace = 20; opSplit = 21; opJoin = 22; opContains = 23;
  opNotContains = 24; opIn = 25; opNotIn = 26; opIs = 27; opIsNot = 28; opAs = 29;
  opAnd = 40; opOr = 41; opXor = 42; opBand = 43; opBor = 44; opBxor = 45; opShl = 46; opShr = 47;
  opCoalesce = 48;
  { operateurs unaires }
  uNot = 1; uNeg = 2; uPlus = 3; uBnot = 4; uSplit = 5; uJoin = 6; uComma = 7;
  { portees des variables }
  vsNone = 0; vsGlobal = 1; vsScript = 2; vsLocal = 3; vsEnv = 4; vsPrivate = 5; vsVariable = 6;
  vsFunction = 7; vsUsing = 8;
  { drapeaux des parametres }
  pfMandatory = 1; pfSwitch = 2; pfPipe = 4; pfPipeProp = 8; pfRemaining = 16;

Var
  PSrc : AnsiString;
  PPos, PLen, PLine : LongInt;

Function NewNode(T : LongInt) : PNode;
Var N : PNode;
Begin
  New(N);
  FillChar(N^, SizeOf(TNode), 0);
  N^.T := T;
  N^.Line := PLine;
  NewNode := N;
End;

Procedure ParseErr(Const Msg : AnsiString);
Begin
  CurLine := PLine;
  ExcMsg := Msg;
  ExcType := 'ParseException';
  ExcId := 'ParseError';
  ExcCat := 'ParserError';
  ExcCmd := '';
  ExcLine := PLine;
  ExcFile := CurFile;
  ExcLineText := SrcLineText(PSrc, PLine);
  ExcTarget := NullV;
  ExcHasRec := False;
  ExcStop := False;
  ExcIsParse := True;
  ExcIncomplete := False;
  RaiseNow;
End;

{ fin du texte au milieu d'une construction : en interactif, la ligne
  suivante est demandee (invite >>) }
Procedure ParseIncomplete(Const Msg : AnsiString);
Begin
  ExcMsg := Msg;
  ExcType := 'ParseException';
  ExcId := 'IncompleteParseException';
  ExcCat := 'ParserError';
  ExcCmd := '';
  ExcLine := PLine;
  ExcFile := CurFile;
  ExcLineText := SrcLineText(PSrc, PLine);
  ExcTarget := NullV;
  ExcHasRec := False;
  ExcStop := False;
  ExcIsParse := True;
  ExcIncomplete := True;
  RaiseNow;
End;

Function PC : Char;
Begin
  If PPos <= PLen Then PC := PSrc[PPos] Else PC := #0;
End;

Function PCAt(K : LongInt) : Char;
Begin
  If (PPos + K <= PLen) And (PPos + K >= 1) Then PCAt := PSrc[PPos + K] Else PCAt := #0;
End;

Procedure PAdv;
Begin
  If PPos <= PLen Then
  Begin
    If PSrc[PPos] = #10 Then Inc(PLine);
    Inc(PPos);
  End;
End;

Function PEof : Boolean;
Begin
  PEof := PPos > PLen;
End;

{ espaces, commentaires et continuations de ligne (pas les fins de ligne) }
Procedure SkipSp;
Begin
  While PPos <= PLen Do
  Begin
    Case PSrc[PPos] Of
      ' ', #9, #12, #11, #255 : Inc(PPos);
      #13 : If PCAt(1) = #10 Then Inc(PPos) Else Exit;
      '`' :
        If (PCAt(1) = #10) Or ((PCAt(1) = #13) And (PCAt(2) = #10)) Then
        Begin
          Inc(PPos);
          If PC = #13 Then Inc(PPos);
          PAdv;
        End
        Else Exit;
      '#' :
        While (PPos <= PLen) And (PSrc[PPos] <> #10) Do Inc(PPos);
      '<' :
        If PCAt(1) = '#' Then
        Begin
          PPos := PPos + 2;
          While (PPos <= PLen) And Not ((PSrc[PPos] = '#') And (PCAt(1) = '>')) Do PAdv;
          If PPos > PLen Then ParseIncomplete('Le commentaire <# n''est pas ferm'#130' par #>.');
          PPos := PPos + 2;
        End
        Else Exit;
    Else
      Exit;
    End;
  End;
End;

Procedure SkipSpNl;
Begin
  While True Do
  Begin
    SkipSp;
    If (PC = #10) Or (PC = #13) Then PAdv Else Break;
  End;
End;

{ espaces, fins de ligne et points-virgules }
Procedure SkipSep;
Begin
  While True Do
  Begin
    SkipSp;
    If (PC = #10) Or (PC = #13) Or (PC = ';') Then PAdv Else Break;
  End;
End;

Function IsNameCh(C : Char) : Boolean;
Begin
  IsNameCh := IsAlnum(C) Or (C = '_');
End;

{ mot (lettres, chiffres, _ et -) a la position courante, sans avancer }
Function PeekWord : AnsiString;
Var K : LongInt;
Begin
  K := PPos;
  While (K <= PLen) And (IsNameCh(PSrc[K]) Or (PSrc[K] = '-')) Do Inc(K);
  PeekWord := Copy(PSrc, PPos, K - PPos);
End;

{ mot-cle K suivi d'un caractere qui n'est pas d'un nom }
Function AtKw(Const K : AnsiString) : Boolean;
Var L : LongInt;
Begin
  L := Length(K);
  AtKw := SameText(Copy(PSrc, PPos, L), K) And Not (IsNameCh(PCAt(L)) Or (PCAt(L) = '-'));
End;

Procedure Expect(C : Char; Const What : AnsiString);
Begin
  SkipSp;
  If PC <> C Then
  Begin
    If PEof Then ParseIncomplete('Il manque ' + #174 + ' ' + C + ' ' + #175 + ' ' + What + '.')
    Else ParseErr('Il manque ' + #174 + ' ' + C + ' ' + #175 + ' ' + What + ' (jeton ' + #174 + ' ' + PC + ' ' + #175 + ').');
  End;
  PAdv;
End;

Procedure ExpectNl(C : Char; Const What : AnsiString);
Begin
  SkipSpNl;
  Expect(C, What);
End;

Function ParseStatement : PNode; Forward;
Function ParseStmtList(Term : Char) : PNode; Forward;
Function ParseExpr : PNode; Forward;
Function ParsePipeStmt : PNode; Forward;
Function ParsePostfix(N : PNode; ArgMode : Boolean) : PNode; Forward;
Function ParsePrimary : PNode; Forward;
Function ParseSBBody(Term : Char) : PNode; Forward;
Function ParseArgElem : PNode; Forward;
Function ParseCast : PNode; Forward;

Function ConstNode(Const V : TVal) : PNode;
Var N : PNode;
Begin
  N := NewNode(nConst);
  N^.V := V;
  ConstNode := N;
End;

Function StrNode(Const S : AnsiString) : PNode;
Begin
  StrNode := ConstNode(VStr(S));
End;

{ ---------- nombres ---------- }

Function NumStart : Boolean;
Begin
  NumStart := IsDigit(PC) Or ((PC = '.') And IsDigit(PCAt(1)));
End;

{ lit un nombre (le signe moins eventuel est deja passe) }
Function ParseNumber(Neg : Boolean) : PNode;
Var A, K : LongInt; S : AnsiString; IsI : Boolean; IV : LongInt; D : Double;
Begin
  A := PPos;
  If (PC = '0') And ((PCAt(1) = 'x') Or (PCAt(1) = 'X')) Then
  Begin
    PPos := PPos + 2;
    While (PPos <= PLen) And (HexVal(PSrc[PPos]) >= 0) Do Inc(PPos);
  End
  Else
  Begin
    While IsDigit(PC) Do Inc(PPos);
    If (PC = '.') And IsDigit(PCAt(1)) Then
    Begin
      Inc(PPos);
      While IsDigit(PC) Do Inc(PPos);
    End;
    If ((PC = 'e') Or (PC = 'E')) And (IsDigit(PCAt(1)) Or (((PCAt(1) = '-') Or (PCAt(1) = '+')) And IsDigit(PCAt(2)))) Then
    Begin
      PPos := PPos + 2;
      While IsDigit(PC) Do Inc(PPos);
    End;
  End;
  { suffixes }
  K := PPos;
  While (K <= PLen) And IsAlpha(PSrc[K]) Do Inc(K);
  S := LowStr(Copy(PSrc, PPos, K - PPos));
  If (S = 'kb') Or (S = 'mb') Or (S = 'gb') Or (S = 'tb') Or (S = 'pb') Or (S = 'l') Or (S = 'd') Or (S = 'lkb') Or
     (S = 'lmb') Or (S = 'lgb') Or (S = 'u') Or (S = 'ul') Or (S = 'y') Or (S = 's') Or (S = 'n') Then PPos := K;
  S := Copy(PSrc, A, PPos - A);
  If Neg Then S := '-' + S;
  If Not ParseNum(S, IsI, IV, D) Then ParseErr('Nombre non valable : ' + S);
  If IsI And (LowStr(Copy(S, Length(S), 1)) <> 'd') Then ParseNumber := ConstNode(VInt(IV))
  Else ParseNumber := ConstNode(VNum(D));
End;

{ ---------- variables ---------- }

Function ScopeOf(Const P : AnsiString) : LongInt;
Var U : AnsiString;
Begin
  U := UpStr(P);
  If U = 'GLOBAL' Then ScopeOf := vsGlobal
  Else If U = 'SCRIPT' Then ScopeOf := vsScript
  Else If U = 'LOCAL' Then ScopeOf := vsLocal
  Else If U = 'ENV' Then ScopeOf := vsEnv
  Else If U = 'PRIVATE' Then ScopeOf := vsPrivate
  Else If U = 'VARIABLE' Then ScopeOf := vsVariable
  Else If U = 'FUNCTION' Then ScopeOf := vsFunction
  Else If U = 'USING' Then ScopeOf := vsUsing
  Else ScopeOf := -1;
End;

Function MakeVar(Const Full : AnsiString) : PNode;
Var N : PNode; K, Sc : LongInt;
Begin
  N := NewNode(nVar);
  K := Pos(':', Full);
  N^.Op := vsNone;
  N^.S := Full;
  If (K > 1) And (K < Length(Full)) Then
  Begin
    Sc := ScopeOf(Copy(Full, 1, K - 1));
    If Sc >= 0 Then
    Begin
      N^.Op := Sc;
      N^.S := Copy(Full, K + 1, Length(Full));
    End;
  End;
  N^.S2 := UpStr(N^.S);
  MakeVar := N;
End;

{ nom de variable apres $ (PPos sur le premier caractere du nom) }
Function ReadVarName : AnsiString;
Var A : LongInt; S : AnsiString;
Begin
  If PC = '{' Then
  Begin
    Inc(PPos);
    S := '';
    While (PPos <= PLen) And (PC <> '}') Do
    Begin
      If (PC = '`') And (PPos < PLen) Then Inc(PPos);
      S := S + PC;
      PAdv;
    End;
    If PEof Then ParseIncomplete('Il manque } dans le nom de variable.');
    Inc(PPos);
    ReadVarName := S;
    Exit;
  End;
  If (PC = '$') Or (PC = '?') Or (PC = '^') Then
  Begin
    ReadVarName := PC;
    Inc(PPos);
    Exit;
  End;
  A := PPos;
  While IsNameCh(PC) Do Inc(PPos);
  { qualificatif : env:, global:... (un seul) }
  If (PC = ':') And (PPos > A) And IsNameCh(PCAt(1)) And (ScopeOf(Copy(PSrc, A, PPos - A)) >= 0) Then
  Begin
    Inc(PPos);
    While IsNameCh(PC) Or ((PC = '-') And False) Do Inc(PPos);
  End;
  ReadVarName := Copy(PSrc, A, PPos - A);
End;

{ ---------- chaines ---------- }

{ caractere d'echappement apres ` }
Function BacktickChar(C : Char) : AnsiString;
Begin
  Case C Of
    '0' : BacktickChar := #0;
    'a' : BacktickChar := #7;
    'b' : BacktickChar := #8;
    'e' : BacktickChar := #27;
    'f' : BacktickChar := #12;
    'n' : BacktickChar := #10;
    'r' : BacktickChar := #13;
    't' : BacktickChar := #9;
    'v' : BacktickChar := #11;
  Else
    BacktickChar := C;
  End;
End;

Procedure AddPart(Var First, Last : PNode; N : PNode);
Begin
  If First = Nil Then First := N Else Last^.Next := N;
  Last := N;
End;

{ contenu d'une chaine developpable ; Term : caractere de fin ('"', #0 :
  jusqu'a la fin du texte, #1 : chaine ici terminee par "@ en debut de
  ligne, #2 : mot nu (s'arrete aux separateurs) }
Function ParseExpandBody(Term : Char) : PNode;
Var First, Last, N, X : PNode; Lit : AnsiString; Name : AnsiString; Done : Boolean; C : Char; V, K : LongInt;

  Procedure FlushLit;
  Begin
    If Lit <> '' Then
    Begin
      AddPart(First, Last, StrNode(Lit));
      Lit := '';
    End;
  End;

Begin
  First := Nil; Last := Nil; Lit := '';
  Done := False;
  While Not Done Do
  Begin
    If PEof Then
    Begin
      If (Term = #0) Or (Term = #2) Then Break;
      If Term = #1 Then ParseIncomplete('La cha'#140'ne ici n''est pas termin'#130'e ("@).')
      Else ParseIncomplete('La cha'#140'ne n''est pas termin'#130'e (il manque ").');
    End;
    C := PC;
    If (Term = '"') And (C = '"') Then
    Begin
      If PCAt(1) = '"' Then
      Begin
        Lit := Lit + '"';
        PPos := PPos + 2;
        Continue;
      End;
      Inc(PPos);
      Break;
    End;
    If (Term = #1) And (C = #10) And (PCAt(1) = '"') And (PCAt(2) = '@') Then
    Begin
      PAdv;
      PPos := PPos + 2;
      Break;
    End;
    If (Term = #1) And (C = #13) And (PCAt(1) = #10) And (PCAt(2) = '"') And (PCAt(3) = '@') Then
    Begin
      Inc(PPos);
      PAdv;
      PPos := PPos + 2;
      Break;
    End;
    If (Term = #2) And (IsWs(C) Or (C In ['|', ';', '(', ')', '{', '}', ',', '>', '<', '&'])) Then
    Begin
      If (C = '&') And (PCAt(1) <> '&') Then
      Else Break;
    End;
    If C = '`' Then
    Begin
      Inc(PPos);
      If PEof Then Break;
      If (PC = 'u') And (PCAt(1) = '{') Then
      Begin
        PPos := PPos + 2;
        V := 0;
        While (PPos <= PLen) And (PC <> '}') Do
        Begin
          If HexVal(PC) >= 0 Then V := V * 16 + HexVal(PC);
          Inc(PPos);
        End;
        Inc(PPos);
        Lit := Lit + UniToCp850(V);
      End
      Else If (PC = #10) And (Term = #2) Then
      Begin
        PAdv;
        Break;
      End
      Else
      Begin
        Lit := Lit + BacktickChar(PC);
        PAdv;
      End;
      Continue;
    End;
    If C = '$' Then
    Begin
      If PCAt(1) = '(' Then
      Begin
        FlushLit;
        PPos := PPos + 2;
        N := NewNode(nSubExpr);
        N^.A := ParseStmtList(')');
        ExpectNl(')', 'pour fermer $(');
        AddPart(First, Last, N);
        Continue;
      End;
      If IsNameCh(PCAt(1)) Or (PCAt(1) = '{') Or ((PCAt(1) = '$') Or (PCAt(1) = '?') Or (PCAt(1) = '^')) Then
      Begin
        FlushLit;
        Inc(PPos);
        Name := ReadVarName;
        X := MakeVar(Name);
        AddPart(First, Last, X);
        Continue;
      End;
    End;
    Lit := Lit + C;
    PAdv;
  End;
  FlushLit;
  If First = Nil Then
  Begin
    ParseExpandBody := StrNode('');
    Exit;
  End;
  If (First^.Next = Nil) And (First^.T = nConst) Then
  Begin
    ParseExpandBody := First;
    Exit;
  End;
  N := NewNode(nExpStr);
  N^.A := First;
  K := 0;
  If K = 1 Then ;
  ParseExpandBody := N;
End;

Function ParseLiteralStr : PNode;
Var S : AnsiString;
Begin
  { PPos apres l'apostrophe }
  S := '';
  While True Do
  Begin
    If PEof Then ParseIncomplete('La cha'#140'ne n''est pas termin'#130'e (il manque '').');
    If PC = '''' Then
    Begin
      If PCAt(1) = '''' Then
      Begin
        S := S + '''';
        PPos := PPos + 2;
        Continue;
      End;
      Inc(PPos);
      Break;
    End;
    S := S + PC;
    PAdv;
  End;
  ParseLiteralStr := StrNode(S);
End;

{ chaine ici @' ... '@ ou @" ... "@ (PPos sur @) }
Function ParseHereStr : PNode;
Var Q : Char; S : AnsiString;
Begin
  Q := PCAt(1);
  PPos := PPos + 2;
  { reste de la ligne ignore (espaces), puis fin de ligne }
  While (PC = ' ') Or (PC = #9) Do Inc(PPos);
  If PC = #13 Then Inc(PPos);
  If PC <> #10 Then
  Begin
    If PEof Then ParseIncomplete('La cha'#140'ne ici n''est pas termin'#130'e.');
    ParseErr('Une cha'#140'ne ici doit commencer par une fin de ligne apr'#138's @' + Q + '.');
  End;
  PAdv;
  If Q = '"' Then
  Begin
    { cas de la chaine vide : "@ tout de suite }
    If (PC = '"') And (PCAt(1) = '@') Then
    Begin
      PPos := PPos + 2;
      ParseHereStr := StrNode('');
      Exit;
    End;
    ParseHereStr := ParseExpandBody(#1);
    Exit;
  End;
  S := '';
  If (PC = '''') And (PCAt(1) = '@') Then
  Begin
    PPos := PPos + 2;
    ParseHereStr := StrNode('');
    Exit;
  End;
  While True Do
  Begin
    If PEof Then ParseIncomplete('La cha'#140'ne ici n''est pas termin'#130'e (''@).');
    If (PC = #10) And (PCAt(1) = '''') And (PCAt(2) = '@') Then
    Begin
      PAdv;
      PPos := PPos + 2;
      Break;
    End;
    If (PC = #13) And (PCAt(1) = #10) And (PCAt(2) = '''') And (PCAt(3) = '@') Then
    Begin
      Inc(PPos);
      PAdv;
      PPos := PPos + 2;
      Break;
    End;
    S := S + PC;
    PAdv;
  End;
  ParseHereStr := StrNode(S);
End;

{ ---------- types [nom] ---------- }

{ PPos sur [ ; lit jusqu'au ] correspondant ; rend le nom }
Function ReadTypeName : AnsiString;
Var D : LongInt; S : AnsiString;
Begin
  Inc(PPos);
  D := 1;
  S := '';
  While Not PEof Do
  Begin
    If PC = '[' Then Inc(D)
    Else If PC = ']' Then
    Begin
      Dec(D);
      If D = 0 Then Break;
    End;
    If Not IsWs(PC) Then S := S + PC;
    PAdv;
  End;
  If PEof Then ParseIncomplete('Il manque ] apr'#138's le nom du type.');
  Inc(PPos);
  ReadTypeName := S;
End;

{ ---------- blocs de script ---------- }

Function ParseScriptBlockLit : PNode;
Var N : PNode; A : LongInt;
Begin
  { PPos sur l accolade ouvrante }
  Inc(PPos);
  A := PPos;
  N := NewNode(nSB);
  N^.A := ParseSBBody('}');
  SkipSpNl;
  If PC <> '}' Then
  Begin
    If PEof Then ParseIncomplete('Il manque } pour fermer le bloc de script.');
    ParseErr('Jeton inattendu ' + #174 + ' ' + PC + ' ' + #175 + ' dans le bloc de script.');
  End;
  N^.S := Copy(PSrc, A, PPos - A);
  Inc(PPos);
  ParseScriptBlockLit := N;
End;

{ table @( cle = valeur ; ... ) (PPos apres le debut) }
Function ParseHashLit : PNode;
Var N, P, Last : PNode; K : AnsiString;
Begin
  N := NewNode(nHash);
  Last := Nil;
  While True Do
  Begin
    SkipSep;
    If PC = '}' Then
    Begin
      Inc(PPos);
      Break;
    End;
    If PEof Then ParseIncomplete('Il manque } pour fermer la table @{.');
    P := NewNode(nPair);
    { cle : mot nu, chaine, nombre ou expression }
    If IsAlpha(PC) Then
    Begin
      K := '';
      While IsNameCh(PC) Or (PC = '-') Or (PC = '.') Do
      Begin
        K := K + PC;
        Inc(PPos);
      End;
      P^.A := StrNode(K);
    End
    Else P^.A := ParseCast;
    SkipSp;
    If PC <> '=' Then ParseErr('Il manque = apr'#138's la cl'#130' de la table.');
    Inc(PPos);
    SkipSpNl;
    P^.B := ParseStatement;
    If Last = Nil Then N^.A := P Else Last^.Next := P;
    Last := P;
    SkipSp;
    If (PC = ';') Or (PC = #10) Or (PC = #13) Then Continue;
    If PC = '}' Then Continue;
    If PEof Then ParseIncomplete('Il manque } pour fermer la table @{.');
    ParseErr('Jeton inattendu ' + #174 + ' ' + PC + ' ' + #175 + ' dans la table.');
  End;
  ParseHashLit := N;
End;

{ ---------- expressions ---------- }

Function ParsePrimary : PNode;
Var N : PNode; Name : AnsiString;
Begin
  SkipSp;
  N := Nil;
  Case PC Of
    '$' :
      Begin
        If PCAt(1) = '(' Then
        Begin
          PPos := PPos + 2;
          N := NewNode(nSubExpr);
          N^.A := ParseStmtList(')');
          ExpectNl(')', 'pour fermer $(');
        End
        Else
        Begin
          Inc(PPos);
          If Not (IsNameCh(PC) Or (PC = '{') Or (PC = '$') Or (PC = '?') Or (PC = '^')) Then
            ParseErr('Nom de variable attendu apr'#138's $.');
          Name := ReadVarName;
          N := MakeVar(Name);
        End;
      End;
    '@' :
      Begin
        If PCAt(1) = '(' Then
        Begin
          PPos := PPos + 2;
          N := NewNode(nArrExpr);
          N^.A := ParseStmtList(')');
          ExpectNl(')', 'pour fermer @(');
        End
        Else If PCAt(1) = '{' Then
        Begin
          PPos := PPos + 2;
          N := ParseHashLit;
        End
        Else If (PCAt(1) = '"') Or (PCAt(1) = '''') Then N := ParseHereStr
        Else If IsNameCh(PCAt(1)) Then
        Begin
          Inc(PPos);
          N := NewNode(nSplat);
          N^.S := ReadVarName;
        End
        Else ParseErr('Jeton inattendu ' + #174 + ' @ ' + #175 + '.');
      End;
    '(' :
      Begin
        Inc(PPos);
        SkipSpNl;
        N := NewNode(nParen);
        If PC = ')' Then N^.A := Nil Else N^.A := ParseStatement;
        ExpectNl(')', 'pour fermer (');
      End;
    '"' :
      Begin
        Inc(PPos);
        N := ParseExpandBody('"');
      End;
    '''' :
      Begin
        Inc(PPos);
        N := ParseLiteralStr;
      End;
    '{' : N := ParseScriptBlockLit;
    '0'..'9', '.' :
      If NumStart Then N := ParseNumber(False)
      Else ParseErr('Jeton inattendu ' + #174 + ' . ' + #175 + '.');
    '-' :
      If IsDigit(PCAt(1)) Or ((PCAt(1) = '.') And IsDigit(PCAt(2))) Then
      Begin
        Inc(PPos);
        N := ParseNumber(True);
      End
      Else ParseErr('Expression attendue apr'#138's ' + #174 + ' - ' + #175 + '.');
    '[' :
      Begin
        Name := ReadTypeName;
        N := NewNode(nTypeLit);
        N^.S := Name;
      End;
    #0 : ParseIncomplete('Expression attendue.');
  Else
    If IsAlpha(PC) Then
    Begin
      Name := PeekWord;
      ParseErr('Jeton inattendu ' + #174 + ' ' + Name + ' ' + #175 + ' dans l''expression ou l''instruction.');
    End
    Else ParseErr('Jeton inattendu ' + #174 + ' ' + PC + ' ' + #175 + ' dans l''expression ou l''instruction.');
  End;
  ParsePrimary := N;
End;

{ arguments d'un appel de methode : ( a, b, c ) (PPos apres la parenthese) }
Function ParseCallArgs : PNode;
Var First, Last, X : PNode;
Begin
  First := Nil; Last := Nil;
  SkipSpNl;
  If PC = ')' Then
  Begin
    Inc(PPos);
    ParseCallArgs := Nil;
    Exit;
  End;
  While True Do
  Begin
    SkipSpNl;
    { un argument ne prend pas la virgule : niveau sous la virgule }
    X := ParseExpr;
    If X^.T = nArrLit Then
    Begin
      { a, b analyse comme tableau : on deroule }
      If First = Nil Then First := X^.A Else Last^.Next := X^.A;
      Last := X^.A;
      While Last^.Next <> Nil Do Last := Last^.Next;
    End
    Else
    Begin
      If First = Nil Then First := X Else Last^.Next := X;
      Last := X;
    End;
    SkipSpNl;
    If PC = ',' Then
    Begin
      Inc(PPos);
      Continue;
    End;
    If PC = ')' Then
    Begin
      Inc(PPos);
      Break;
    End;
    If PEof Then ParseIncomplete('Il manque ) dans l''appel de m'#130'thode.');
    ParseErr('Il manque ) dans l''appel de m'#130'thode.');
  End;
  ParseCallArgs := First;
End;

{ suites .membre ::membre [index] (args) ++ -- }
Function ParsePostfix(N : PNode; ArgMode : Boolean) : PNode;
Var M : PNode; Name : AnsiString; Static, NullCond : Boolean;
Begin
  While True Do
  Begin
    Static := False;
    NullCond := False;
    If (PC = ':') And (PCAt(1) = ':') Then
    Begin
      Static := True;
      PPos := PPos + 2;
    End
    Else If (PC = '?') And (PCAt(1) = '.') And Not ArgMode Then
    Begin
      NullCond := True;
      PPos := PPos + 2;
    End
    Else If (PC = '.') And (PCAt(1) <> '.') And Not IsDigit(PCAt(1)) Then
      Inc(PPos)
    Else If (PC = '.') And IsDigit(PCAt(1)) And (N^.T <> nConst) Then
      Inc(PPos)
    Else If PC = '[' Then
    Begin
      Inc(PPos);
      SkipSpNl;
      M := NewNode(nIndex);
      M^.A := N;
      M^.B := ParseStatement;
      ExpectNl(']', 'pour fermer l''index');
      N := M;
      Continue;
    End
    Else If ((PC = '+') And (PCAt(1) = '+')) Or ((PC = '-') And (PCAt(1) = '-')) Then
    Begin
      If ArgMode Then Break;
      If Not ((N^.T = nVar) Or (N^.T = nMember) Or (N^.T = nIndex)) Then Break;
      M := NewNode(nPostInc);
      If PC = '+' Then M^.Op := 1 Else M^.Op := 2;
      PPos := PPos + 2;
      M^.A := N;
      N := M;
      Continue;
    End
    Else Break;
    { nom du membre }
    If IsNameCh(PC) Then
    Begin
      Name := '';
      While IsNameCh(PC) Do
      Begin
        Name := Name + PC;
        Inc(PPos);
      End;
      M := NewNode(nMember);
      M^.S := Name;
    End
    Else If (PC = '''') Or (PC = '"') Or (PC = '$') Or (PC = '(') Then
    Begin
      M := NewNode(nMember);
      M^.B := ParsePrimary;
    End
    Else
    Begin
      ParseErr('Nom de membre attendu.');
      M := Nil;
    End;
    M^.A := N;
    If Static Then M^.Flags := M^.Flags Or 1;
    If NullCond Then M^.Flags := M^.Flags Or 2;
    If PC = '(' Then
    Begin
      Inc(PPos);
      M^.T := nInvoke;
      M^.C := ParseCallArgs;
    End;
    N := M;
  End;
  ParsePostfix := N;
End;

{ l'expression qui suit un [type] commence-t-elle ici ? }
Function OperandFollows : Boolean;
Begin
  OperandFollows := (PC In ['$', '(', '"', '''', '[', '@', '{']) Or IsDigit(PC) Or
    ((PC = '-') And (IsDigit(PCAt(1)) Or (PCAt(1) = '$'))) Or ((PC = '.') And IsDigit(PCAt(1)));
End;

Function ParseCast : PNode;
Var Save, SaveL : LongInt; Name : AnsiString; N : PNode;
Begin
  SkipSp;
  If PC = '[' Then
  Begin
    Save := PPos; SaveL := PLine;
    Name := ReadTypeName;
    { attribut ou type suivi d'une operande : conversion }
    If (PC = ':') And (PCAt(1) = ':') Then
    Begin
      N := NewNode(nTypeLit);
      N^.S := Name;
      ParseCast := ParsePostfix(N, False);
      Exit;
    End;
    If PC = '.' Then
    Begin
      N := NewNode(nTypeLit);
      N^.S := Name;
      ParseCast := ParsePostfix(N, False);
      Exit;
    End;
    SkipSp;
    If OperandFollows Then
    Begin
      N := NewNode(nCast);
      N^.S := Name;
      N^.A := ParseCast();
      ParseCast := N;
      Exit;
    End;
    N := NewNode(nTypeLit);
    N^.S := Name;
    ParseCast := N;
    If Save = SaveL Then ;
    Exit;
  End;
  N := ParsePrimary;
  ParseCast := ParsePostfix(N, False);
End;

{ operateur a tiret : -eq, -ceq, -imatch... ; rend son code ou 0 ;
  Cs : variante sensible a la casse ; L : longueur du jeton }
Function DashOp(Var Cs : Boolean; Var L : LongInt) : LongInt;
Var W, B : AnsiString; K : LongInt;
Begin
  DashOp := 0;
  Cs := False;
  If PC <> '-' Then Exit;
  K := PPos + 1;
  While (K <= PLen) And IsAlpha(PSrc[K]) Do Inc(K);
  If (K <= PLen) And (IsDigit(PSrc[K]) Or (PSrc[K] = '_')) Then Exit;
  W := LowStr(Copy(PSrc, PPos + 1, K - PPos - 1));
  L := K - PPos;
  B := W;
  If (Length(W) > 2) And ((W[1] = 'c') Or (W[1] = 'i')) Then
  Begin
    B := Copy(W, 2, Length(W));
    If (B = 'eq') Or (B = 'ne') Or (B = 'gt') Or (B = 'ge') Or (B = 'lt') Or (B = 'le') Or (B = 'like') Or
       (B = 'notlike') Or (B = 'match') Or (B = 'notmatch') Or (B = 'replace') Or (B = 'split') Or
       (B = 'contains') Or (B = 'notcontains') Or (B = 'in') Or (B = 'notin') Then
      Cs := W[1] = 'c'
    Else B := W;
  End;
  If B = 'eq' Then DashOp := opEq
  Else If B = 'ne' Then DashOp := opNe
  Else If B = 'gt' Then DashOp := opGt
  Else If B = 'ge' Then DashOp := opGe
  Else If B = 'lt' Then DashOp := opLt
  Else If B = 'le' Then DashOp := opLe
  Else If B = 'like' Then DashOp := opLike
  Else If B = 'notlike' Then DashOp := opNotLike
  Else If B = 'match' Then DashOp := opMatch
  Else If B = 'notmatch' Then DashOp := opNotMatch
  Else If B = 'replace' Then DashOp := opReplace
  Else If B = 'split' Then DashOp := opSplit
  Else If B = 'join' Then DashOp := opJoin
  Else If B = 'contains' Then DashOp := opContains
  Else If B = 'notcontains' Then DashOp := opNotContains
  Else If B = 'in' Then DashOp := opIn
  Else If B = 'notin' Then DashOp := opNotIn
  Else If B = 'is' Then DashOp := opIs
  Else If B = 'isnot' Then DashOp := opIsNot
  Else If B = 'as' Then DashOp := opAs
  Else If B = 'and' Then DashOp := opAnd
  Else If B = 'or' Then DashOp := opOr
  Else If B = 'xor' Then DashOp := opXor
  Else If B = 'band' Then DashOp := opBand
  Else If B = 'bor' Then DashOp := opBor
  Else If B = 'bxor' Then DashOp := opBxor
  Else If B = 'shl' Then DashOp := opShl
  Else If B = 'shr' Then DashOp := opShr
  Else If B = 'f' Then DashOp := opFormat;
End;

Function Bin(Op : LongInt; A, B : PNode; Cs : Boolean) : PNode;
Var N : PNode;
Begin
  N := NewNode(nBin);
  N^.Op := Op;
  N^.A := A;
  N^.B := B;
  If Cs Then N^.Flags := 1;
  Bin := N;
End;

Function ParseUnarySJ : PNode;
Var Cs : Boolean; L, Op : LongInt; N : PNode;
Begin
  SkipSp;
  Op := DashOp(Cs, L);
  If (Op = opSplit) Or (Op = opJoin) Then
  Begin
    PPos := PPos + L;
    SkipSpNl;
    N := NewNode(nUn);
    If Op = opSplit Then N^.Op := uSplit Else N^.Op := uJoin;
    N^.A := ParseUnarySJ();
    ParseUnarySJ := N;
    Exit;
  End;
  ParseUnarySJ := ParseCast;
End;

Function ParseComma : PNode;
Var N, First, Last, X : PNode;
Begin
  SkipSp;
  If PC = ',' Then
  Begin
    Inc(PPos);
    SkipSpNl;
    N := NewNode(nUn);
    N^.Op := uComma;
    N^.A := ParseComma();
    ParseComma := N;
    Exit;
  End;
  X := ParseUnarySJ;
  SkipSp;
  If PC <> ',' Then
  Begin
    ParseComma := X;
    Exit;
  End;
  N := NewNode(nArrLit);
  First := X; Last := X;
  While PC = ',' Do
  Begin
    Inc(PPos);
    SkipSpNl;
    X := ParseUnarySJ;
    Last^.Next := X;
    Last := X;
    SkipSp;
  End;
  N^.A := First;
  ParseComma := N;
End;

Function ParseNotExpr : PNode;
Var Cs : Boolean; L : LongInt; N : PNode; W : AnsiString;
Begin
  SkipSp;
  If PC = '!' Then
  Begin
    Inc(PPos);
    SkipSpNl;
    N := NewNode(nUn);
    N^.Op := uNot;
    N^.A := ParseNotExpr();
    ParseNotExpr := N;
    Exit;
  End;
  If PC = '-' Then
  Begin
    W := LowStr(PeekWord);
    If (W = '-not') Or (W = '-bnot') Then
    Begin
      PPos := PPos + Length(W);
      SkipSpNl;
      N := NewNode(nUn);
      If W = '-not' Then N^.Op := uNot Else N^.Op := uBnot;
      N^.A := ParseNotExpr();
      ParseNotExpr := N;
      Exit;
    End;
  End;
  If ((PC = '+') And (PCAt(1) = '+')) Or ((PC = '-') And (PCAt(1) = '-')) Then
  Begin
    N := NewNode(nPreInc);
    If PC = '+' Then N^.Op := 1 Else N^.Op := 2;
    PPos := PPos + 2;
    N^.A := ParseNotExpr();
    ParseNotExpr := N;
    Exit;
  End;
  If Cs Or (L = 0) Then ;
  ParseNotExpr := ParseComma;
End;

Function ParseRange : PNode;
Var L, N : PNode;
Begin
  L := ParseNotExpr;
  SkipSp;
  If (PC = '.') And (PCAt(1) = '.') Then
  Begin
    PPos := PPos + 2;
    SkipSpNl;
    N := Bin(opRange, L, ParseNotExpr, False);
    ParseRange := N;
    Exit;
  End;
  ParseRange := L;
End;

Function ParseFormat : PNode;
Var L : PNode; Cs : Boolean; Ln, Op : LongInt;
Begin
  L := ParseRange;
  While True Do
  Begin
    SkipSp;
    Op := DashOp(Cs, Ln);
    If Op <> opFormat Then Break;
    PPos := PPos + Ln;
    SkipSpNl;
    L := Bin(opFormat, L, ParseRange, False);
  End;
  ParseFormat := L;
End;

Function ParseNeg : PNode;
Var N : PNode;
Begin
  SkipSp;
  If (PC = '-') And Not IsAlpha(PCAt(1)) And Not IsDigit(PCAt(1)) And Not ((PCAt(1) = '.') And IsDigit(PCAt(2))) And
     (PCAt(1) <> '-') Then
  Begin
    Inc(PPos);
    SkipSpNl;
    N := NewNode(nUn);
    N^.Op := uNeg;
    N^.A := ParseNeg();
    ParseNeg := N;
    Exit;
  End;
  If (PC = '+') And Not IsDigit(PCAt(1)) And (PCAt(1) <> '+') Then
  Begin
    Inc(PPos);
    SkipSpNl;
    N := NewNode(nUn);
    N^.Op := uPlus;
    N^.A := ParseNeg();
    ParseNeg := N;
    Exit;
  End;
  ParseNeg := ParseFormat;
End;

Function ParseMul : PNode;
Var L : PNode; Op : LongInt;
Begin
  L := ParseNeg;
  While True Do
  Begin
    SkipSp;
    Case PC Of
      '*' : If PCAt(1) = '=' Then Break Else Op := opMul;
      '/' : If PCAt(1) = '=' Then Break Else Op := opDiv;
      '%' : If PCAt(1) = '=' Then Break Else Op := opMod;
    Else
      Break;
    End;
    Inc(PPos);
    SkipSpNl;
    L := Bin(Op, L, ParseNeg, False);
  End;
  ParseMul := L;
End;

Function ParseAdd : PNode;
Var L : PNode; Op : LongInt;
Begin
  L := ParseMul;
  While True Do
  Begin
    SkipSp;
    If (PC = '+') And (PCAt(1) <> '=') And (PCAt(1) <> '+') Then Op := opAdd
    Else If (PC = '-') And (PCAt(1) <> '=') And (PCAt(1) <> '-') And Not IsAlpha(PCAt(1)) Then Op := opSub
    Else Break;
    Inc(PPos);
    SkipSpNl;
    L := Bin(Op, L, ParseMul, False);
  End;
  ParseAdd := L;
End;

Function ParseBitwise : PNode;
Var L : PNode; Op, Ln : LongInt; Cs : Boolean;
Begin
  L := ParseAdd;
  While True Do
  Begin
    SkipSp;
    Op := DashOp(Cs, Ln);
    If Not (Op In [opBand, opBor, opBxor, opShl, opShr]) Then Break;
    PPos := PPos + Ln;
    SkipSpNl;
    L := Bin(Op, L, ParseAdd, False);
  End;
  ParseBitwise := L;
End;

Function ParseCompare : PNode;
Var L : PNode; Op, Ln : LongInt; Cs : Boolean;
Begin
  L := ParseBitwise;
  While True Do
  Begin
    SkipSp;
    Op := DashOp(Cs, Ln);
    If (Op < opEq) Or (Op > opAs) Then Break;
    PPos := PPos + Ln;
    SkipSpNl;
    L := Bin(Op, L, ParseBitwise, Cs);
  End;
  ParseCompare := L;
End;

Function ParseLogical : PNode;
Var L : PNode; Op, Ln : LongInt; Cs : Boolean;
Begin
  L := ParseCompare;
  While True Do
  Begin
    SkipSp;
    Op := DashOp(Cs, Ln);
    If Not (Op In [opAnd, opOr, opXor]) Then Break;
    PPos := PPos + Ln;
    SkipSpNl;
    L := Bin(Op, L, ParseCompare, False);
  End;
  ParseLogical := L;
End;

Function ParseExpr : PNode;
Var L, N : PNode;
Begin
  L := ParseLogical;
  SkipSp;
  If (PC = '?') And (PCAt(1) = '?') And (PCAt(2) <> '=') Then
  Begin
    PPos := PPos + 2;
    SkipSpNl;
    L := Bin(opCoalesce, L, ParseExpr(), False);
    ParseExpr := L;
    Exit;
  End;
  If (PC = '?') And IsWs(PCAt(1)) Then
  Begin
    Inc(PPos);
    SkipSpNl;
    N := NewNode(nTernary);
    N^.A := L;
    N^.B := ParseExpr();
    SkipSpNl;
    If PC <> ':' Then ParseErr('Il manque : dans l''expression ? :.');
    Inc(PPos);
    SkipSpNl;
    N^.C := ParseExpr();
    ParseExpr := N;
    Exit;
  End;
  ParseExpr := L;
End;

{ ---------- commandes (mode argument) ---------- }

Function AtCmdEnd : Boolean;
Var C : Char;
Begin
  C := PC;
  AtCmdEnd := (C = #0) Or (C = #10) Or (C = #13) Or (C = ';') Or (C = ')') Or (C = '}') Or
    ((C = '|') And (PCAt(1) <> '|')) Or ((C = '|') And (PCAt(1) = '|')) Or ((C = '&') And (PCAt(1) = '&'));
End;

{ mot nu (nom de commande ou argument) ; developpe $x a l'interieur }
Function ParseBareword : PNode;
Var N : PNode; IsI : Boolean; IV : LongInt; D : Double;
Begin
  N := ParseExpandBody(#2);
  { un mot nu qui est un nombre devient un nombre }
  If (N^.T = nConst) And (N^.V.K = vkStr) And (N^.V.S <> '') And (IsDigit(N^.V.S[1]) Or
     ((N^.V.S[1] In ['-', '.']) And (Length(N^.V.S) > 1) And (IsDigit(N^.V.S[2]) Or (N^.V.S[2] = '.')))) And
     ParseNum(N^.V.S, IsI, IV, D) Then
  Begin
    If IsI Then N^.V := VInt(IV) Else N^.V := VNum(D);
  End;
  ParseBareword := N;
End;

{ un element d'argument : chaine, variable, (expr), nombre, mot nu ;
  plusieurs elements colles forment une chaine }
Function ParseArgElem : PNode;
Var First, Last, X, N : PNode; Count : LongInt;
Begin
  First := Nil; Last := Nil; Count := 0;
  While True Do
  Begin
    X := Nil;
    Case PC Of
      '"' :
        Begin
          Inc(PPos);
          X := ParseExpandBody('"');
        End;
      '''' :
        Begin
          Inc(PPos);
          X := ParseLiteralStr;
        End;
      '$' :
        If PCAt(1) = '(' Then
        Begin
          X := ParsePrimary;
          X := ParsePostfix(X, True);
        End
        Else If IsNameCh(PCAt(1)) Or (PCAt(1) In ['{', '$', '?', '^']) Then
        Begin
          X := ParsePrimary;
          X := ParsePostfix(X, True);
        End
        Else X := ParseBareword;
      '(' :
        Begin
          X := ParsePrimary;
          X := ParsePostfix(X, True);
        End;
      '@' :
        If (PCAt(1) = '(') Or (PCAt(1) = '{') Or (PCAt(1) = '"') Or (PCAt(1) = '''') Then
        Begin
          X := ParsePrimary;
          X := ParsePostfix(X, True);
        End
        Else X := ParseBareword;
      '{' : X := ParseScriptBlockLit;
    Else
      X := ParseBareword;
    End;
    Inc(Count);
    AddPart(First, Last, X);
    { suite collee ? }
    If AtCmdEnd Or IsWs(PC) Or (PC = ',') Or (PC = '>') Or (PC = '<') Or (PC = #0) Or (PC = '&') Then Break;
    If (PC = '{') Or (PC = '}') Then Break;
  End;
  If Count = 1 Then
  Begin
    ParseArgElem := First;
    Exit;
  End;
  N := NewNode(nExpStr);
  N^.A := First;
  ParseArgElem := N;
End;

{ valeur d'argument : un element ou une liste a, b, c }
Function ParseArgValue : PNode;
Var X, N, Last : PNode;
Begin
  X := ParseArgElem;
  SkipSp;
  If PC <> ',' Then
  Begin
    ParseArgValue := X;
    Exit;
  End;
  N := NewNode(nArrLit);
  N^.A := X;
  Last := X;
  While PC = ',' Do
  Begin
    Inc(PPos);
    SkipSpNl;
    X := ParseArgElem;
    Last^.Next := X;
    Last := X;
    SkipSp;
  End;
  ParseArgValue := N;
End;

{ redirection : > >> 2> 2>> 2>&1 *> 1> ... (rend Nil si ce n'en est pas une) }
Function TryRedir : PNode;
Var N : PNode; St : LongInt;
Begin
  TryRedir := Nil;
  St := 1;
  If (PC In ['1'..'6', '*']) And (PCAt(1) = '>') Then
  Begin
    If PC = '*' Then St := 9 Else St := Ord(PC) - 48;
    Inc(PPos);
  End
  Else If PC <> '>' Then Exit;
  N := NewNode(nRedir);
  N^.Op := St;
  Inc(PPos);
  If PC = '>' Then
  Begin
    N^.Flags := 1;
    Inc(PPos);
  End;
  If (PC = '&') And (PCAt(1) In ['1', '2']) Then
  Begin
    N^.Flags := N^.Flags Or 2;
    N^.S := PCAt(1);
    PPos := PPos + 2;
    TryRedir := N;
    Exit;
  End;
  SkipSp;
  If AtCmdEnd Then ParseErr('Il manque le nom du fichier apr'#138's la redirection.');
  N^.A := ParseArgElem;
  TryRedir := N;
End;

Function ParseCommand : PNode;
Var N, A, LastA, LastR, R, X : PNode; Name : AnsiString; StopParse : Boolean; K : LongInt;

  Procedure AddArg(X : PNode);
  Begin
    If LastA = Nil Then N^.B := X Else LastA^.Next := X;
    LastA := X;
  End;

Begin
  SkipSp;
  N := NewNode(nCmd);
  LastA := Nil; LastR := Nil;
  If PC = '&' Then
  Begin
    N^.Op := 1;
    Inc(PPos);
    SkipSp;
  End
  Else If (PC = '.') And (IsWs(PCAt(1))) Then
  Begin
    N^.Op := 2;
    Inc(PPos);
    SkipSp;
  End;
  { nom de la commande }
  If (N^.Op <> 0) And (PC In ['$', '(', '{', '"', '''', '@']) Then
  Begin
    If PC = '{' Then N^.A := ParseScriptBlockLit
    Else
    Begin
      N^.A := ParsePrimary;
      N^.A := ParsePostfix(N^.A, True);
    End;
  End
  Else
  Begin
    If AtCmdEnd Then ParseErr('Nom de commande attendu.');
    X := ParseArgElem;
    If (X^.T = nConst) Then N^.S := ToStr(X^.V)
    Else N^.A := X;
  End;
  { arguments }
  StopParse := False;
  While True Do
  Begin
    SkipSp;
    If AtCmdEnd Then Break;
    If (PC = '&') And (PCAt(1) <> '&') Then
    Begin
      Inc(PPos);
      Continue;
    End;
    R := TryRedir;
    If R <> Nil Then
    Begin
      If LastR = Nil Then N^.C := R Else LastR^.Next := R;
      LastR := R;
      Continue;
    End;
    If StopParse Then
    Begin
      A := NewNode(nArg);
      A^.A := ParseArgValue;
      AddArg(A);
      Continue;
    End;
    If (PC = '-') And (PCAt(1) = '-') And (PCAt(2) = '%') Then
    Begin
      { --% : le reste de la ligne tel quel }
      PPos := PPos + 3;
      SkipSp;
      K := PPos;
      While (PPos <= PLen) And Not (PC In [#10, #13, '|']) Do Inc(PPos);
      Name := TrimS(Copy(PSrc, K, PPos - K));
      A := NewNode(nArg);
      A^.Op := 4;
      A^.A := StrNode(Name);
      AddArg(A);
      Continue;
    End;
    If (PC = '-') And (PCAt(1) = '-') And (IsWs(PCAt(2)) Or (PCAt(2) = #0)) Then
    Begin
      PPos := PPos + 2;
      StopParse := True;
      A := NewNode(nArg);
      A^.Op := 3;
      AddArg(A);
      Continue;
    End;
    If (PC = '-') And (IsAlpha(PCAt(1)) Or (PCAt(1) = '?')) Then
    Begin
      { parametre -Nom ou -Nom:valeur }
      Inc(PPos);
      Name := '';
      While IsNameCh(PC) Or (PC = '-') Or (PC = '?') Do
      Begin
        Name := Name + PC;
        Inc(PPos);
      End;
      A := NewNode(nArg);
      A^.Op := 1;
      A^.S := Name;
      If PC = ':' Then
      Begin
        Inc(PPos);
        SkipSp;
        A^.A := ParseArgValue;
      End
      Else If Not (AtCmdEnd Or IsWs(PC) Or (PC = #0)) Then
      Begin
        { -Nom suivi d'un texte colle : mot nu complet }
        Name := '-' + Name;
        X := ParseArgElem;
        A^.Op := 0;
        A^.S := '';
        If X^.T = nConst Then A^.A := StrNode(Name + ToStr(X^.V))
        Else
        Begin
          A^.A := NewNode(nExpStr);
          A^.A^.A := StrNode(Name);
          A^.A^.A^.Next := X;
        End;
      End;
      AddArg(A);
      Continue;
    End;
    If (PC = '@') And IsNameCh(PCAt(1)) Then
    Begin
      Inc(PPos);
      A := NewNode(nArg);
      A^.Op := 2;
      A^.S := ReadVarName;
      AddArg(A);
      Continue;
    End;
    A := NewNode(nArg);
    A^.A := ParseArgValue;
    AddArg(A);
  End;
  ParseCommand := N;
End;

{ ---------- instructions ---------- }

Function IsExprStart : Boolean;
Var W : AnsiString;
Begin
  IsExprStart := True;
  Case PC Of
    '$', '(', '@', '''', '"', '[', '!', ',', '{' : Exit;
    '0'..'9' : Exit;
    '.' : If IsDigit(PCAt(1)) Then Exit;
    '+' : If IsDigit(PCAt(1)) Or (PCAt(1) = '+') Then Exit;
    '-' :
      Begin
        If IsDigit(PCAt(1)) Or ((PCAt(1) = '.') And IsDigit(PCAt(2))) Or (PCAt(1) = '-') Then Exit;
        W := LowStr(PeekWord);
        If (W = '-not') Or (W = '-bnot') Or (W = '-split') Or (W = '-join') Then Exit;
      End;
  End;
  IsExprStart := False;
End;

Function IsLValue(N : PNode) : Boolean;
Begin
  IsLValue := (N^.T = nVar) Or (N^.T = nMember) Or (N^.T = nIndex) Or ((N^.T = nCast) And (N^.A^.T = nVar)) Or
    (N^.T = nArrLit);
End;

Function ParsePipeStmt : PNode;
Var E, P, Last, X, R, LastR, Ch : PNode; Op : LongInt;
Begin
  SkipSp;
  If IsExprStart Then
  Begin
    E := ParseExpr;
    SkipSp;
    { affectation }
    Op := -1;
    If (PC = '=') And (PCAt(1) <> '=') Then Op := 0
    Else If (PCAt(1) = '=') And (PC In ['+', '-', '*', '/', '%']) Then
    Begin
      Case PC Of
        '+' : Op := 1;
        '-' : Op := 2;
        '*' : Op := 3;
        '/' : Op := 4;
        '%' : Op := 5;
      End;
    End
    Else If (PC = '?') And (PCAt(1) = '?') And (PCAt(2) = '=') Then Op := 6;
    If Op >= 0 Then
    Begin
      If Not IsLValue(E) Then ParseErr('La partie gauche d''une affectation doit '#136'tre une variable ou une propri'#130't'#130'.');
      If Op = 0 Then Inc(PPos) Else If Op = 6 Then PPos := PPos + 3 Else PPos := PPos + 2;
      SkipSpNl;
      P := NewNode(nAssign);
      P^.Op := Op;
      P^.A := E;
      P^.B := ParseStatement;
      ParsePipeStmt := P;
      Exit;
    End;
    X := E;
  End
  Else X := ParseCommand;
  P := NewNode(nPipe);
  P^.A := X;
  Last := X;
  { redirections apres une expression }
  If X^.T <> nCmd Then
  Begin
    LastR := Nil;
    While True Do
    Begin
      SkipSp;
      R := TryRedir;
      If R = Nil Then Break;
      If LastR = Nil Then P^.C := R Else LastR^.Next := R;
      LastR := R;
    End;
  End;
  While True Do
  Begin
    SkipSp;
    If (PC = '|') And (PCAt(1) <> '|') Then
    Begin
      Inc(PPos);
      SkipSpNl;
      If IsExprStart And (PC <> '{') Then
        ParseErr('Les expressions ne sont autoris'#130'es que comme premier '#130'l'#130'ment d''un pipeline.');
      If PEof Then ParseIncomplete('Commande attendue apr'#138's |.');
      X := ParseCommand;
      Last^.Next := X;
      Last := X;
    End
    Else Break;
  End;
  { && et || }
  SkipSp;
  If ((PC = '&') And (PCAt(1) = '&')) Or ((PC = '|') And (PCAt(1) = '|')) Then
  Begin
    Ch := NewNode(nChain);
    If PC = '&' Then Ch^.Op := 1 Else Ch^.Op := 2;
    PPos := PPos + 2;
    SkipSpNl;
    Ch^.A := P;
    Ch^.B := ParsePipeStmt();
    ParsePipeStmt := Ch;
    Exit;
  End;
  ParsePipeStmt := P;
End;

Function ParseBlock : PNode;
Var N : PNode;
Begin
  SkipSpNl;
  If PC <> '{' Then
  Begin
    If PEof Then ParseIncomplete('Il manque { pour ouvrir le bloc d''instructions.');
    ParseErr('Il manque { pour ouvrir le bloc d''instructions.');
  End;
  Inc(PPos);
  N := ParseStmtList('}');
  SkipSpNl;
  If PC <> '}' Then
  Begin
    If PEof Then ParseIncomplete('Il manque } pour fermer le bloc d''instructions.');
    ParseErr('Jeton inattendu ' + #174 + ' ' + PC + ' ' + #175 + ' dans le bloc d''instructions.');
  End;
  Inc(PPos);
  ParseBlock := N;
End;

{ ( pipeline ) d'une condition }
Function ParseCond : PNode;
Var N : PNode;
Begin
  ExpectNl('(', 'apr'#138's le mot-cl'#130);
  SkipSpNl;
  N := ParseStatement;
  ExpectNl(')', 'pour fermer la condition');
  ParseCond := N;
End;

Function ParseIf : PNode;
Var N, C, Last : PNode; Sv, SvL : LongInt;
Begin
  N := NewNode(nIf);
  PPos := PPos + 2;
  C := NewNode(nClause);
  C^.A := ParseCond;
  C^.B := ParseBlock;
  N^.A := C;
  Last := C;
  While True Do
  Begin
    Sv := PPos; SvL := PLine;
    SkipSpNl;
    If AtKw('elseif') Then
    Begin
      PPos := PPos + 6;
      C := NewNode(nClause);
      C^.A := ParseCond;
      C^.B := ParseBlock;
      Last^.Next := C;
      Last := C;
    End
    Else If AtKw('else') Then
    Begin
      PPos := PPos + 4;
      SkipSpNl;
      If AtKw('if') Then
      Begin
        PPos := PPos + 2;
        C := NewNode(nClause);
        C^.A := ParseCond;
        C^.B := ParseBlock;
        Last^.Next := C;
        Last := C;
        Continue;
      End;
      N^.B := ParseBlock;
      Break;
    End
    Else
    Begin
      PPos := Sv; PLine := SvL;
      Break;
    End;
  End;
  ParseIf := N;
End;

{ partie optionnelle d'un for ( ; ; ) }
Function ParseForPart(Term : Char) : PNode;
Begin
  SkipSpNl;
  If (PC = Term) Or (PC = ';') Then ParseForPart := Nil
  Else ParseForPart := ParseStatement;
  SkipSpNl;
End;

{ attributs et type d'un parametre ; P : noeud nParam }
Procedure ParseParamAttrs(P : PNode);
Var T, U, Al : AnsiString; K : LongInt;
Begin
  While True Do
  Begin
    SkipSpNl;
    If PC <> '[' Then Break;
    T := ReadTypeName;
    U := UpStr(T);
    K := Pos('(', U);
    If K > 0 Then
    Begin
      { attribut }
      If Copy(U, 1, 9) = 'PARAMETER' Then
      Begin
        If (Pos('MANDATORY', U) > 0) And (Pos('MANDATORY=$FALSE', U) = 0) Then P^.Flags := P^.Flags Or pfMandatory;
        If (Pos('VALUEFROMPIPELINE', U) > 0) And (Pos('VALUEFROMPIPELINE=$FALSE', U) = 0) Then
        Begin
          If Pos('VALUEFROMPIPELINEBYPROPERTYNAME', U) > 0 Then P^.Flags := P^.Flags Or pfPipeProp;
          If (Pos('VALUEFROMPIPELINE,', U + ',') > 0) Or (Pos('VALUEFROMPIPELINE=', U) > 0) Or
             (Pos('VALUEFROMPIPELINE)', U) > 0) Then P^.Flags := P^.Flags Or pfPipe;
        End;
        If Pos('VALUEFROMREMAININGARGUMENTS', U) > 0 Then P^.Flags := P^.Flags Or pfRemaining;
        K := Pos('POSITION=', U);
        If K > 0 Then
        Begin
          K := K + 9;
          P^.Op := 0;
          While (K <= Length(U)) And IsDigit(U[K]) Do
          Begin
            P^.Op := P^.Op * 10 + Ord(U[K]) - 48;
            Inc(K);
          End;
          P^.Op := P^.Op + 1;
        End;
      End
      Else If Copy(U, 1, 5) = 'ALIAS' Then
      Begin
        Al := Copy(T, 7, Length(T) - 7);
        Al := ReplaceAll(ReplaceAll(Al, '''', '', False), '"', '', False);
        P^.V := VStr(Al);
      End;
    End
    Else
    Begin
      P^.S2 := T;
      If (U = 'SWITCH') Or (U = 'SYSTEM.MANAGEMENT.AUTOMATION.SWITCHPARAMETER') Then P^.Flags := P^.Flags Or pfSwitch;
    End;
  End;
End;

{ fin de la valeur par defaut d'un parametre : la virgule ou la parenthese
  fermante de meme niveau (la virgule y separe les parametres, pas les
  elements d'un tableau) ; 0 si le texte s'arrete avant }
Function DefaultEnd : LongInt;
Var K, D : LongInt; C, Q : Char;
Begin
  DefaultEnd := 0;
  K := PPos;
  D := 0;
  While K <= PLen Do
  Begin
    C := PSrc[K];
    If (C = '''') Or (C = '"') Then
    Begin
      Q := C;
      Inc(K);
      While K <= PLen Do
      Begin
        If (Q = '"') And (PSrc[K] = '`') Then Inc(K)
        Else If PSrc[K] = Q Then
        Begin
          If (K < PLen) And (PSrc[K + 1] = Q) Then Inc(K) Else Break;
        End;
        Inc(K);
      End;
    End
    Else If C In ['(', '[', '{'] Then Inc(D)
    Else If C In [')', ']', '}'] Then
    Begin
      If D = 0 Then
      Begin
        DefaultEnd := K;
        Exit;
      End;
      Dec(D);
    End
    Else If (C = ',') And (D = 0) Then
    Begin
      DefaultEnd := K;
      Exit;
    End;
    Inc(K);
  End;
End;

{ liste de parametres ( [type]$a = 1, $b ) (PPos apres la parenthese) }
Function ParseParamList : PNode;
Var First, Last, P : PNode; E, SvLen : LongInt;
Begin
  First := Nil; Last := Nil;
  While True Do
  Begin
    SkipSpNl;
    If PC = ')' Then
    Begin
      Inc(PPos);
      Break;
    End;
    If PEof Then ParseIncomplete('Il manque ) dans la liste des param'#138'tres.');
    P := NewNode(nParam);
    ParseParamAttrs(P);
    SkipSpNl;
    If PC <> '$' Then ParseErr('Nom de param'#138'tre ($nom) attendu.');
    Inc(PPos);
    P^.S := ReadVarName;
    SkipSpNl;
    If PC = '=' Then
    Begin
      Inc(PPos);
      SkipSpNl;
      E := DefaultEnd;
      If E > 0 Then
      Begin
        SvLen := PLen;
        PLen := E - 1;
        Try
          P^.A := ParseExpr;
          SkipSpNl;
          If Not PEof Then ParseErr('Jeton inattendu ' + #174 + ' ' + PC + ' ' + #175 + ' dans la valeur par d'#130'faut.');
        Finally
          PLen := SvLen;
        End;
      End
      Else P^.A := ParseExpr;
    End;
    If First = Nil Then First := P Else Last^.Next := P;
    Last := P;
    SkipSpNl;
    If PC = ',' Then Inc(PPos);
  End;
  ParseParamList := First;
End;

{ corps d'un bloc de script : [CmdletBinding()] param(...) puis begin /
  process / end ou instructions }
Function ParseSBBody(Term : Char) : PNode;
Var N : PNode; Sv, SvL : LongInt; T, W : AnsiString; Named : Boolean;
Begin
  N := NewNode(nSBDef);
  SkipSep;
  { attributs du bloc }
  While PC = '[' Do
  Begin
    Sv := PPos; SvL := PLine;
    T := UpStr(ReadTypeName);
    If (Copy(T, 1, 14) = 'CMDLETBINDING(') Or (Copy(T, 1, 11) = 'OUTPUTTYPE(') Or
       (Copy(T, 1, 24) = 'DIAGNOSTICS.CODEANALYSIS') Then
    Begin
      N^.Flags := N^.Flags Or 1;
      SkipSep;
    End
    Else
    Begin
      PPos := Sv; PLine := SvL;
      Break;
    End;
  End;
  If AtKw('param') Then
  Begin
    Sv := PPos; SvL := PLine;
    PPos := PPos + 5;
    SkipSpNl;
    If PC = '(' Then
    Begin
      Inc(PPos);
      N^.A := ParseParamList;
    End
    Else
    Begin
      PPos := Sv; PLine := SvL;
    End;
  End;
  SkipSep;
  { blocs nommes ? }
  Named := False;
  While True Do
  Begin
    SkipSep;
    W := LowStr(PeekWord);
    If (W = 'begin') Or (W = 'process') Or (W = 'end') Or (W = 'dynamicparam') Then
    Begin
      Sv := PPos; SvL := PLine;
      PPos := PPos + Length(W);
      SkipSpNl;
      If PC = '{' Then
      Begin
        Named := True;
        If W = 'begin' Then N^.B := ParseBlock
        Else If W = 'process' Then N^.C := ParseBlock
        Else If W = 'end' Then N^.D := ParseBlock
        Else ParseBlock;
        Continue;
      End;
      PPos := Sv; PLine := SvL;
    End;
    Break;
  End;
  If Not Named Then N^.D := ParseStmtList(Term);
  ParseSBBody := N;
End;

Function ParseFunction(IsFilter : Boolean) : PNode;
Var N, D : PNode; Name : AnsiString; Params : PNode; A : LongInt;
Begin
  N := NewNode(nFunc);
  If IsFilter Then N^.Op := 1;
  SkipSp;
  Name := '';
  While Not PEof And Not IsWs(PC) And Not (PC In ['(', '{', #10, #13]) Do
  Begin
    Name := Name + PC;
    Inc(PPos);
  End;
  If Name = '' Then ParseErr('Nom de fonction attendu.');
  If Pos(':', Name) > 0 Then
    If ScopeOf(Copy(Name, 1, Pos(':', Name) - 1)) >= 0 Then Name := Copy(Name, Pos(':', Name) + 1, Length(Name));
  N^.S := Name;
  SkipSpNl;
  Params := Nil;
  If PC = '(' Then
  Begin
    Inc(PPos);
    Params := ParseParamList;
    SkipSpNl;
  End;
  If PC <> '{' Then
  Begin
    If PEof Then ParseIncomplete('Il manque { pour le corps de la fonction.');
    ParseErr('Il manque { pour le corps de la fonction.');
  End;
  Inc(PPos);
  A := PPos;
  D := ParseSBBody('}');
  SkipSpNl;
  If PC <> '}' Then
  Begin
    If PEof Then ParseIncomplete('Il manque } pour fermer la fonction.');
    ParseErr('Jeton inattendu ' + #174 + ' ' + PC + ' ' + #175 + ' dans la fonction.');
  End;
  N^.S2 := Copy(PSrc, A, PPos - A);
  Inc(PPos);
  If (Params <> Nil) And (D^.A = Nil) Then D^.A := Params;
  If IsFilter And (D^.C = Nil) Then
  Begin
    D^.C := D^.D;
    D^.D := Nil;
  End;
  N^.A := D;
  ParseFunction := N;
End;

Function ParseTry : PNode;
Var N, C, Last : PNode; Types : AnsiString; Sv, SvL : LongInt;
Begin
  N := NewNode(nTry);
  PPos := PPos + 3;
  N^.A := ParseBlock;
  Last := Nil;
  While True Do
  Begin
    Sv := PPos; SvL := PLine;
    SkipSpNl;
    If AtKw('catch') Then
    Begin
      PPos := PPos + 5;
      Types := '';
      While True Do
      Begin
        SkipSpNl;
        If PC = '[' Then
        Begin
          Types := Types + UpStr(ReadTypeName) + ',';
          SkipSpNl;
          If PC = ',' Then
          Begin
            Inc(PPos);
            Continue;
          End;
        End;
        Break;
      End;
      C := NewNode(nCatch);
      C^.S := Types;
      C^.A := ParseBlock;
      If Last = Nil Then N^.B := C Else Last^.Next := C;
      Last := C;
    End
    Else If AtKw('finally') Then
    Begin
      PPos := PPos + 7;
      N^.C := ParseBlock;
      Break;
    End
    Else
    Begin
      PPos := Sv; PLine := SvL;
      Break;
    End;
  End;
  If (N^.B = Nil) And (N^.C = Nil) Then ParseErr('Il manque catch ou finally apr'#138's le bloc try.');
  ParseTry := N;
End;

Function ParseSwitch : PNode;
Var N, C, Last : PNode; W : AnsiString;
Begin
  N := NewNode(nSwitch);
  PPos := PPos + 6;
  While True Do
  Begin
    SkipSpNl;
    If PC = '-' Then
    Begin
      W := LowStr(PeekWord);
      If (W = '-regex') Or (W = '-r') Then N^.Op := N^.Op Or 1
      Else If (W = '-wildcard') Or (W = '-w') Then N^.Op := N^.Op Or 2
      Else If (W = '-exact') Or (W = '-e') Then N^.Op := N^.Op Or 4
      Else If (W = '-casesensitive') Or (W = '-c') Then N^.Op := N^.Op Or 8
      Else If (W = '-file') Or (W = '-f') Then N^.Op := N^.Op Or 16
      Else If W = '-parallel' Then
      Else ParseErr('Option de switch inconnue : ' + W);
      PPos := PPos + Length(W);
      If (N^.Op And 16) <> 0 Then
      Begin
        SkipSp;
        If PC <> '(' Then
        Begin
          N^.A := ParseArgElem;
          Continue;
        End;
      End;
      Continue;
    End;
    Break;
  End;
  If N^.A = Nil Then
  Begin
    ExpectNl('(', 'apr'#138's switch');
    SkipSpNl;
    N^.A := ParseStatement;
    ExpectNl(')', 'pour fermer la valeur du switch');
  End;
  SkipSpNl;
  If PC <> '{' Then
  Begin
    If PEof Then ParseIncomplete('Il manque { apr'#138's switch.');
    ParseErr('Il manque { apr'#138's switch.');
  End;
  Inc(PPos);
  Last := Nil;
  While True Do
  Begin
    SkipSep;
    If PC = '}' Then
    Begin
      Inc(PPos);
      Break;
    End;
    If PEof Then ParseIncomplete('Il manque } pour fermer le switch.');
    C := NewNode(nClause);
    If AtKw('default') Then
    Begin
      PPos := PPos + 7;
      C^.A := Nil;
      C^.Flags := 1;
    End
    Else C^.A := ParseArgElem;
    C^.B := ParseBlock;
    If Last = Nil Then N^.B := C Else Last^.Next := C;
    Last := C;
  End;
  ParseSwitch := N;
End;

Function ParseLoopBody(N : PNode) : PNode;
Begin
  ParseLoopBody := ParseBlock;
  If N = Nil Then ;
End;

Function ParseStatement : PNode;
Var N : PNode; W, Lbl : AnsiString; Sv, SvL : LongInt;
Begin
  SkipSp;
  Lbl := '';
  If (PC = ':') And IsAlpha(PCAt(1)) Then
  Begin
    Inc(PPos);
    While IsNameCh(PC) Do
    Begin
      Lbl := Lbl + PC;
      Inc(PPos);
    End;
    SkipSpNl;
  End;
  W := LowStr(PeekWord);
  N := Nil;
  If (W = 'if') And AtKw('if') Then N := ParseIf
  Else If (W = 'while') And AtKw('while') Then
  Begin
    N := NewNode(nWhile);
    PPos := PPos + 5;
    N^.A := ParseCond;
    N^.B := ParseBlock;
  End
  Else If (W = 'for') And AtKw('for') Then
  Begin
    N := NewNode(nFor);
    PPos := PPos + 3;
    ExpectNl('(', 'apr'#138's for');
    N^.A := ParseForPart(')');
    If PC = ';' Then Inc(PPos);
    N^.B := ParseForPart(')');
    If PC = ';' Then Inc(PPos);
    N^.C := ParseForPart(')');
    ExpectNl(')', 'pour fermer for');
    N^.D := ParseBlock;
  End
  Else If (W = 'foreach') And AtKw('foreach') Then
  Begin
    Sv := PPos; SvL := PLine;
    PPos := PPos + 7;
    SkipSpNl;
    If PC = '(' Then
    Begin
      Inc(PPos);
      SkipSpNl;
      N := NewNode(nForeach);
      If PC <> '$' Then ParseErr('Variable attendue dans foreach.');
      Inc(PPos);
      N^.S2 := ReadVarName;
      SkipSpNl;
      If Not AtKw('in') Then ParseErr('Il manque le mot-cl'#130' in dans foreach.');
      PPos := PPos + 2;
      SkipSpNl;
      N^.A := ParseStatement();
      ExpectNl(')', 'pour fermer foreach');
      N^.B := ParseBlock;
    End
    Else
    Begin
      PPos := Sv; PLine := SvL;
      N := ParsePipeStmt;
    End;
  End
  Else If (W = 'do') And AtKw('do') Then
  Begin
    N := NewNode(nDo);
    PPos := PPos + 2;
    N^.A := ParseBlock;
    SkipSpNl;
    If AtKw('while') Then
    Begin
      PPos := PPos + 5;
      N^.Op := 0;
    End
    Else If AtKw('until') Then
    Begin
      PPos := PPos + 5;
      N^.Op := 1;
    End
    Else
    Begin
      If PEof Then ParseIncomplete('Il manque while ou until apr'#138's do.');
      ParseErr('Il manque while ou until apr'#138's le bloc do.');
    End;
    N^.B := ParseCond;
  End
  Else If (W = 'switch') And AtKw('switch') Then N := ParseSwitch
  Else If ((W = 'function') And AtKw('function')) Or ((W = 'filter') And AtKw('filter')) Then
  Begin
    PPos := PPos + Length(W);
    N := ParseFunction(W = 'filter');
  End
  Else If (W = 'try') And AtKw('try') Then N := ParseTry
  Else If (W = 'trap') And AtKw('trap') Then
  Begin
    PPos := PPos + 4;
    SkipSp;
    If PC = '[' Then ReadTypeName;
    N := NewNode(nTrap);
    N^.A := ParseBlock;
  End
  Else If ((W = 'return') And AtKw('return')) Or ((W = 'throw') And AtKw('throw')) Or
          ((W = 'exit') And AtKw('exit')) Then
  Begin
    PPos := PPos + Length(W);
    If W = 'return' Then N := NewNode(nReturn)
    Else If W = 'throw' Then N := NewNode(nThrow)
    Else N := NewNode(nExit);
    SkipSp;
    If Not (AtCmdEnd Or PEof) Then N^.A := ParsePipeStmt;
  End
  Else If ((W = 'break') And AtKw('break')) Or ((W = 'continue') And AtKw('continue')) Then
  Begin
    PPos := PPos + Length(W);
    If W = 'break' Then N := NewNode(nBreak) Else N := NewNode(nContinue);
    SkipSp;
    If (PC = ':') Then Inc(PPos);
    While IsNameCh(PC) Do
    Begin
      N^.S := N^.S + PC;
      Inc(PPos);
    End;
  End
  Else If ((W = 'class') Or (W = 'enum')) And AtKw(W) Then
    ParseErr('Les mots-cl'#130's class et enum ne sont pas pris en charge par Zero PowerSheller.')
  Else If (W = 'param') And AtKw('param') Then
  Begin
    { param() hors du debut d'un script : ignore comme une instruction vide }
    PPos := PPos + 5;
    SkipSpNl;
    If PC = '(' Then
    Begin
      Inc(PPos);
      ParseParamList;
    End;
    N := NewNode(nEmpty);
  End
  Else N := ParsePipeStmt;
  If (Lbl <> '') And (N <> Nil) Then N^.S := Lbl;
  ParseStatement := N;
End;

{ liste d'instructions jusqu'a Term (#0 : fin du texte) }
Function ParseStmtList(Term : Char) : PNode;
Var L, First, Last, X : PNode;
Begin
  L := NewNode(nStmts);
  First := Nil; Last := Nil;
  While True Do
  Begin
    SkipSep;
    If PEof Then
    Begin
      If Term <> #0 Then ParseIncomplete('Il manque ' + #174 + ' ' + Term + ' ' + #175 + '.');
      Break;
    End;
    If PC = Term Then Break;
    If (PC = '}') Or (PC = ')') Then
      ParseErr('Jeton inattendu ' + #174 + ' ' + PC + ' ' + #175 + ' dans l''expression ou l''instruction.');
    X := ParseStatement;
    If First = Nil Then First := X Else Last^.Next := X;
    Last := X;
    SkipSp;
    If Not ((PC = #10) Or (PC = #13) Or (PC = ';') Or (PC = Term) Or PEof Or (PC = '}') Or (PC = ')')) Then
      ParseErr('Jeton inattendu ' + #174 + ' ' + PeekWord + PC + ' ' + #175 + ' dans l''expression ou l''instruction.');
  End;
  L^.A := First;
  ParseStmtList := L;
End;

{ analyse un texte complet (script ou ligne de commande) ; rend le bloc
  de script (nSBDef : param, begin, process, end) }
Function ParseScript(Const Src : AnsiString) : PNode;
Var SvSrc : AnsiString; SvPos, SvLen, SvLine : LongInt; R : PNode;
Begin
  SvSrc := PSrc; SvPos := PPos; SvLen := PLen; SvLine := PLine;
  PSrc := Src;
  PPos := 1;
  PLen := Length(Src);
  PLine := 1;
  Try
    R := ParseSBBody(#0);
    SkipSep;
    If Not PEof Then ParseErr('Jeton inattendu ' + #174 + ' ' + PC + ' ' + #175 + '.');
  Finally
    PSrc := SvSrc; PPos := SvPos; PLen := SvLen; PLine := SvLine;
  End;
  ParseScript := R;
End;

{ analyse une chaine developpable (ExpandString, -f...) }
Function ParseExpandText(Const Src : AnsiString) : PNode;
Var SvSrc : AnsiString; SvPos, SvLen, SvLine : LongInt; R : PNode;
Begin
  SvSrc := PSrc; SvPos := PPos; SvLen := PLen; SvLine := PLine;
  PSrc := Src;
  PPos := 1;
  PLen := Length(Src);
  PLine := 1;
  Try
    R := ParseExpandBody(#0);
  Finally
    PSrc := SvSrc; PPos := SvPos; PLen := SvLen; PLine := SvLine;
  End;
  ParseExpandText := R;
End;

{ ==================================================================== }
{ Partie 6 - Operateurs, conversions de types, mise en forme -f        }
{ ==================================================================== }

Function SBInvokeItem(Const SB, Item : TVal; HasItem : Boolean) : TVal; Forward;
Function GetMember(Const V : TVal; Const Name : AnsiString) : TVal; Forward;
Function MakeRegexObj(Const Pat : AnsiString; Opts : LongInt) : TVal; Forward;
Function MakeUriObj(Const S : AnsiString) : TVal; Forward;
Function MakeVersionObj(Const S : AnsiString) : TVal; Forward;

{ ---------- noms de types ---------- }

{ nom de type normalise : minuscules, sans System. ; accelerateurs }
Function NormType(Const T0 : AnsiString) : AnsiString;
Var T : AnsiString;
Begin
  T := LowStr(TrimS(T0));
  If Copy(T, 1, 7) = 'system.' Then T := Copy(T, 8, Length(T));
  If (T = 'int32') Or (T = 'integer') Then T := 'int'
  Else If (T = 'int64') Then T := 'long'
  Else If (T = 'single') Or (T = 'float') Then T := 'double'
  Else If T = 'boolean' Then T := 'bool'
  Else If (T = 'management.automation.pscustomobject') Or (T = 'management.automation.psobject') Or (T = 'psobject') Then
    T := 'pscustomobject'
  Else If T = 'collections.hashtable' Then T := 'hashtable'
  Else If T = 'collections.specialized.ordereddictionary' Then T := 'ordered'
  Else If (T = 'object[]') Or (T = 'collections.arraylist') Then T := 'array'
  Else If T = 'text.regularexpressions.regex' Then T := 'regex'
  Else If T = 'management.automation.scriptblock' Then T := 'scriptblock'
  Else If T = 'management.automation.switchparameter' Then T := 'switch';
  NormType := T;
End;

{ nom complet .NET d'un nom de type }
Function FullTypeName(Const T0 : AnsiString) : AnsiString;
Var T : AnsiString;
Begin
  T := NormType(T0);
  If T = 'int' Then FullTypeName := 'System.Int32'
  Else If T = 'long' Then FullTypeName := 'System.Int64'
  Else If T = 'double' Then FullTypeName := 'System.Double'
  Else If T = 'decimal' Then FullTypeName := 'System.Decimal'
  Else If T = 'string' Then FullTypeName := 'System.String'
  Else If T = 'char' Then FullTypeName := 'System.Char'
  Else If T = 'bool' Then FullTypeName := 'System.Boolean'
  Else If T = 'byte' Then FullTypeName := 'System.Byte'
  Else If T = 'array' Then FullTypeName := 'System.Array'
  Else If T = 'hashtable' Then FullTypeName := 'System.Collections.Hashtable'
  Else If T = 'datetime' Then FullTypeName := 'System.DateTime'
  Else If T = 'timespan' Then FullTypeName := 'System.TimeSpan'
  Else If T = 'regex' Then FullTypeName := 'System.Text.RegularExpressions.Regex'
  Else If T = 'pscustomobject' Then FullTypeName := 'System.Management.Automation.PSCustomObject'
  Else If T = 'scriptblock' Then FullTypeName := 'System.Management.Automation.ScriptBlock'
  Else If T = 'math' Then FullTypeName := 'System.Math'
  Else If T = 'object' Then FullTypeName := 'System.Object'
  Else If Pos('.', T0) > 0 Then FullTypeName := T0
  Else FullTypeName := 'System.' + UpCase(T0[1]) + Copy(T0, 2, Length(T0));
End;

{ la valeur est-elle du type T ? (-is) }
Function IsOfType(Const V : TVal; Const T0 : AnsiString) : Boolean;
Var T, TN : AnsiString;
Begin
  T := NormType(T0);
  IsOfType := False;
  If Copy(T, Length(T) - 1, 2) = '[]' Then
  Begin
    IsOfType := V.K = vkArr;
    Exit;
  End;
  Case V.K Of
    vkNull : Exit;
    vkBool : IsOfType := (T = 'bool') Or (T = 'valuetype');
    vkInt : IsOfType := (T = 'int') Or (T = 'valuetype');
    vkNum : IsOfType := (T = 'double') Or (T = 'valuetype');
    vkStr : If V.I = 1 Then IsOfType := (T = 'char') Or (T = 'valuetype') Else IsOfType := (T = 'string');
    vkArr : IsOfType := (T = 'array') Or (T = 'collections.ienumerable') Or (T = 'collections.ilist') Or
              (((V.O^.Flags And ofList) <> 0) And (Pos('list', T) > 0));
    vkHash : IsOfType := (T = 'hashtable') Or (T = 'collections.idictionary') Or (T = 'ordered') And
              ((V.O^.Flags And ofOrdered) <> 0) Or ((T = 'collections.specialized.ordereddictionary') And
              ((V.O^.Flags And ofOrdered) <> 0));
    vkSB : IsOfType := T = 'scriptblock';
    vkDate : IsOfType := (T = 'datetime') Or (T = 'valuetype');
    vkSpan : IsOfType := (T = 'timespan') Or (T = 'valuetype');
    vkType : IsOfType := (T = 'type') Or (T = 'runtimetype');
    vkObj :
      Begin
        TN := LowStr(V.O^.TypeName);
        If Copy(TN, 1, 7) = 'system.' Then TN := Copy(TN, 8, Length(TN));
        IsOfType := (TN = T) Or (LowStr(ShortType(V.O^.TypeName)) = LowStr(ShortType(T0))) Or
          ((T = 'pscustomobject') And ((V.O^.Flags And ofPSObj) <> 0)) Or
          ((T = 'io.filesysteminfo') And ((TN = 'io.fileinfo') Or (TN = 'io.directoryinfo'))) Or
          ((T = 'exception') And (Pos('exception', TN) > 0));
      End;
  End;
  If (T = 'object') Or (T = 'psobject') Then IsOfType := True;
End;

{ ---------- conversions [type] ---------- }

Function ConvertTo(Const V : TVal; Const T0 : AnsiString) : TVal; Forward;

Function ConvertArray(Const V : TVal; Const Elem : AnsiString) : TVal;
Var R : TVal; K : LongInt;
Begin
  R := VArrNew;
  If V.K = vkArr Then
  Begin
    For K := 0 To V.O^.N - 1 Do
      If Elem = '' Then ArrAdd(R.O, V.O^.Items[K]) Else ArrAdd(R.O, ConvertTo(V.O^.Items[K], Elem));
  End
  Else If V.K <> vkNull Then
  Begin
    If Elem = '' Then ArrAdd(R.O, V) Else ArrAdd(R.O, ConvertTo(V, Elem));
  End;
  ConvertArray := R;
End;

Function HashToObject(Const V : TVal) : TVal;
Var R : TVal; K : LongInt;
Begin
  R := VObjNew('System.Management.Automation.PSCustomObject');
  R.O^.Flags := ofPSObj;
  For K := 0 To V.O^.N - 1 Do HSet(R.O, V.O^.Keys[K], V.O^.Items[K]);
  HashToObject := R;
End;

Function ConvertTo(Const V : TVal; Const T0 : AnsiString) : TVal;
Var T, S : AnsiString; D : Double; IsI : Boolean; R : TVal; K : LongInt;
Begin
  T := NormType(T0);
  R := V;
  If Copy(T, Length(T) - 1, 2) = '[]' Then
  Begin
    ConvertTo := ConvertArray(V, Copy(T, 1, Length(T) - 2));
    If (T = 'object[]') Or (T = 'psobject[]') Then ConvertTo := ConvertArray(V, '');
    Exit;
  End;
  If (T = 'int') Or (T = 'long') Or (T = 'int16') Or (T = 'uint16') Or (T = 'uint32') Or (T = 'uint64') Or
     (T = 'byte') Or (T = 'sbyte') Or (T = 'short') Or (T = 'ulong') Or (T = 'uint') Then
  Begin
    If V.K = vkNull Then Begin ConvertTo := VInt(0); Exit; End;
    If (V.K = vkStr) And (V.I = 1) Then
    Begin
      ConvertTo := VInt(Ord(V.S[1]));
      Exit;
    End;
    If V.K = vkArr Then ThrowConv(V, FullTypeName(T0));
    If Not ToNumber(V, D, IsI) Then ThrowConv(V, FullTypeName(T0));
    D := RoundEven(D);
    If (T = 'byte') And ((D < 0) Or (D > 255)) Then ThrowConv(V, 'System.Byte');
    If (D < -2147483648.0) Or (D > 2147483647.0) Then
    Begin
      If T = 'int' Then ThrowConv(V, 'System.Int32');
      ConvertTo := VNum(D);
    End
    Else ConvertTo := VInt(Trunc(D));
    Exit;
  End;
  If (T = 'double') Or (T = 'decimal') Then
  Begin
    If V.K = vkNull Then Begin ConvertTo := VNum(0); Exit; End;
    If V.K = vkArr Then ThrowConv(V, FullTypeName(T0));
    If Not ToNumber(V, D, IsI) Then ThrowConv(V, FullTypeName(T0));
    ConvertTo := VNum(D);
    Exit;
  End;
  If T = 'string' Then
  Begin
    If V.K = vkNull Then ConvertTo := VStr('')
    Else ConvertTo := VStr(ToStr(V));
    Exit;
  End;
  If T = 'char' Then
  Begin
    If (V.K = vkStr) And (Length(V.S) = 1) Then ConvertTo := VChar(V.S[1])
    Else If (V.K = vkInt) And (V.I >= 0) And (V.I <= 255) Then ConvertTo := VChar(Chr(V.I))
    Else If (V.K = vkInt) And (V.I > 255) Then ConvertTo := VChar(UniToCp850(V.I))
    Else ThrowConv(V, 'System.Char');
    Exit;
  End;
  If (T = 'bool') Or (T = 'switch') Then
  Begin
    ConvertTo := VBool(ToBool(V));
    Exit;
  End;
  If (T = 'array') Or (T = 'object') And False Then
  Begin
    ConvertTo := ConvertArray(V, '');
    Exit;
  End;
  If (T = 'object') Or (T = 'psobject') Then
  Begin
    ConvertTo := V;
    Exit;
  End;
  If (T = 'hashtable') Or (T = 'collections.idictionary') Then
  Begin
    If V.K = vkHash Then
    Begin
      R := VHashNew;
      For K := 0 To V.O^.N - 1 Do HSet(R.O, V.O^.Keys[K], V.O^.Items[K]);
      ConvertTo := R;
    End
    Else If V.K = vkObj Then
    Begin
      R := VHashNew;
      For K := 0 To V.O^.N - 1 Do HSet(R.O, V.O^.Keys[K], V.O^.Items[K]);
      ConvertTo := R;
    End
    Else ThrowConv(V, 'System.Collections.Hashtable');
    Exit;
  End;
  If T = 'ordered' Then
  Begin
    If V.K <> vkHash Then ThrowConv(V, 'System.Collections.Specialized.OrderedDictionary');
    V.O^.Flags := V.O^.Flags Or ofOrdered;
    ConvertTo := V;
    Exit;
  End;
  If T = 'pscustomobject' Then
  Begin
    If V.K = vkHash Then ConvertTo := HashToObject(V)
    Else ConvertTo := V;
    Exit;
  End;
  If T = 'datetime' Then
  Begin
    If V.K = vkDate Then ConvertTo := V
    Else If V.K = vkStr Then
    Begin
      If Not ParseDate(V.S, D) Then
        ThrowFull('Impossible de convertir la valeur ' + #174 + ' ' + V.S + ' ' + #175 + ' en type ' + #174 +
          ' System.DateTime ' + #175 + '. Erreur : ' + #171 + ' La cha'#140'ne n''a pas '#130't'#130' reconnue en tant que DateTime valide. ' + #187,
          'PSInvalidCastException', 'InvalidCastParseTargetInvocation', 'InvalidArgument');
      ConvertTo := VDate(D);
    End
    Else If IsNumV(V) Then ConvertTo := VDate(ToDbl(V) / 864000000000.0)
    Else ThrowConv(V, 'System.DateTime');
    Exit;
  End;
  If T = 'timespan' Then
  Begin
    If V.K = vkSpan Then ConvertTo := V
    Else If V.K = vkStr Then
    Begin
      If Not ParseSpan(V.S, D) Then ThrowConv(V, 'System.TimeSpan');
      ConvertTo := VSpan(D);
    End
    Else If IsNumV(V) Then ConvertTo := VSpan(ToDbl(V) / 10000.0)
    Else ThrowConv(V, 'System.TimeSpan');
    Exit;
  End;
  If T = 'regex' Then
  Begin
    ConvertTo := MakeRegexObj(ToStr(V), rxIgnoreCase * 0);
    Exit;
  End;
  If T = 'void' Then
  Begin
    ConvertTo := NullV;
    Exit;
  End;
  If (T = 'type') Then
  Begin
    ConvertTo := VType(FullTypeName(ToStr(V)));
    Exit;
  End;
  If T = 'uri' Then
  Begin
    ConvertTo := MakeUriObj(ToStr(V));
    Exit;
  End;
  If T = 'version' Then
  Begin
    ConvertTo := MakeVersionObj(ToStr(V));
    Exit;
  End;
  If (T = 'scriptblock') Then
  Begin
    If V.K = vkSB Then ConvertTo := V Else ThrowConv(V, 'System.Management.Automation.ScriptBlock');
    Exit;
  End;
  If (T = 'guid') Or (T = 'net.ipaddress') Or (T = 'ipaddress') Or (T = 'mailaddress') Or (T = 'io.fileinfo') Or
     (T = 'io.directoryinfo') Then
  Begin
    S := ToStr(V);
    ConvertTo := VStr(S);
    Exit;
  End;
  If (T = 'xml') Then
    ThrowFull('Le type [xml] n''est pas pris en charge par Zero PowerSheller.', 'NotSupportedException',
      'NotSupported', 'NotImplemented');
  { type inconnu : la valeur est rendue telle quelle si elle a ce type }
  If IsOfType(V, T0) Then
  Begin
    ConvertTo := V;
    Exit;
  End;
  ThrowFull('Type introuvable : [' + T0 + '].', 'RuntimeException', 'TypeNotFound', 'InvalidOperation');
  ConvertTo := R;
End;

{ ---------- mise en forme des nombres (.NET) ---------- }

{ exposant .NET : E+003 }
Function SciStr(D : Double; P : LongInt; Ech : Char) : AnsiString;
Var Dig, R : AnsiString; E : LongInt; Neg : Boolean;
Begin
  If D = 0 Then
  Begin
    R := '0';
    If P > 0 Then R := R + '.' + RepStr('0', P);
    SciStr := R + Ech + '+000';
    Exit;
  End;
  Neg := D < 0;
  If Neg Then D := -D;
  DigitsOf(D, P + 1, Dig, E);
  R := Dig[1];
  If P > 0 Then R := R + '.' + Copy(Dig, 2, P);
  R := R + Ech;
  If E < 0 Then R := R + '-' Else R := R + '+';
  R := R + PadN(Abs(E), 3);
  If Neg Then R := '-' + R;
  SciStr := R;
End;

{ format personnalise : 0 # . , % et texte }
Function CustomNumFmt(D : Double; Const F0 : AnsiString) : AnsiString;
Var F, Pre, Suf, Spec, IntS, FrS, R : AnsiString; K, A, B, MinI, MinD, MaxD, Dp : LongInt; Group, Pct, Neg : Boolean;
    Secs : TStrArr;
Begin
  F := F0;
  { sections positif;negatif;zero }
  If Pos(';', F) > 0 Then
  Begin
    SplitChar(F, ';', Secs);
    If (D < 0) And (Length(Secs) > 1) And (Secs[1] <> '') Then
    Begin
      F := Secs[1];
      D := -D;
    End
    Else If (D = 0) And (Length(Secs) > 2) And (Secs[2] <> '') Then F := Secs[2]
    Else F := Secs[0];
  End;
  A := 0; B := 0;
  For K := 1 To Length(F) Do
    If F[K] In ['0', '#', '.', ','] Then
    Begin
      If A = 0 Then A := K;
      B := K;
    End;
  If A = 0 Then
  Begin
    CustomNumFmt := ReplaceAll(ReplaceAll(F, '''', '', False), '"', '', False);
    Exit;
  End;
  Pre := Copy(F, 1, A - 1);
  Suf := Copy(F, B + 1, Length(F));
  Spec := Copy(F, A, B - A + 1);
  Pct := (Pos('%', Pre) > 0) Or (Pos('%', Suf) > 0);
  If Pct Then D := D * 100.0;
  Dp := Pos('.', Spec);
  If Dp > 0 Then
  Begin
    IntS := Copy(Spec, 1, Dp - 1);
    FrS := Copy(Spec, Dp + 1, Length(Spec));
  End
  Else
  Begin
    IntS := Spec;
    FrS := '';
  End;
  Group := Pos(',', IntS) > 0;
  MinI := 0;
  For K := 1 To Length(IntS) Do If IntS[K] = '0' Then Inc(MinI);
  MinD := 0; MaxD := 0;
  For K := 1 To Length(FrS) Do
  Begin
    If FrS[K] = '0' Then Begin Inc(MinD); Inc(MaxD); End
    Else If FrS[K] = '#' Then Inc(MaxD);
  End;
  Neg := D < 0;
  If Neg Then D := -D;
  R := FixStr(D, MaxD, Group);
  { decimales facultatives (#) : zeros de droite retires jusqu'a MinD }
  If MaxD > MinD Then
  Begin
    K := Length(R);
    While (K > 0) And (R[K] = '0') And (Length(R) - Pos('.', R) > MinD) Do
    Begin
      Delete(R, K, 1);
      Dec(K);
    End;
    If (Length(R) > 0) And (R[Length(R)] = '.') Then Delete(R, Length(R), 1);
  End;
  { chiffres entiers minimum }
  Dp := Pos('.', R);
  If Dp = 0 Then Dp := Length(R) + 1;
  If Not Group Then
    While Dp - 1 < MinI Do
    Begin
      R := '0' + R;
      Inc(Dp);
    End;
  If (MinI = 0) And (Copy(R, 1, 2) = '0.') Then Delete(R, 1, 1);
  If (MinI = 0) And (R = '0') Then R := '';
  If Neg Then R := '-' + R;
  Pre := ReplaceAll(ReplaceAll(Pre, '''', '', False), '"', '', False);
  Suf := ReplaceAll(ReplaceAll(Suf, '''', '', False), '"', '', False);
  CustomNumFmt := Pre + R + Suf;
End;

Function NumFormat(D : Double; IsInt : Boolean; Const F : AnsiString) : AnsiString;
Var C : Char; P, E, K : LongInt; R : AnsiString; HasP : Boolean; V : LongInt;
Begin
  If F = '' Then
  Begin
    If IsInt Then NumFormat := FixStr(D, 0, False) Else NumFormat := NumStr(D);
    Exit;
  End;
  C := UpCase(F[1]);
  HasP := False;
  P := 0;
  If (Length(F) <= 3) And (C In ['C', 'D', 'E', 'F', 'G', 'N', 'P', 'R', 'X']) Then
  Begin
    K := 2;
    While (K <= Length(F)) And IsDigit(F[K]) Do
    Begin
      P := P * 10 + Ord(F[K]) - 48;
      HasP := True;
      Inc(K);
    End;
    If K > Length(F) Then
    Begin
      Case C Of
        'C' :
          Begin
            If Not HasP Then P := 2;
            If D < 0 Then NumFormat := '-' + FixStr(-D, P, True) + ' $' Else NumFormat := FixStr(D, P, True) + ' $';
          End;
        'D' :
          Begin
            R := FixStr(Abs(RoundEven(D)), 0, False);
            While Length(R) < P Do R := '0' + R;
            If D < 0 Then R := '-' + R;
            NumFormat := R;
          End;
        'E' :
          Begin
            If Not HasP Then P := 6;
            NumFormat := SciStr(D, P, F[1]);
          End;
        'F' :
          Begin
            If Not HasP Then P := 2;
            NumFormat := FixStr(D, P, False);
          End;
        'N' :
          Begin
            If Not HasP Then P := 2;
            NumFormat := FixStr(D, P, True);
          End;
        'G' :
          Begin
            If HasP And (P > 0) Then NumFormat := NumStrP(D, P)
            Else If IsInt Then NumFormat := FixStr(D, 0, False)
            Else NumFormat := NumStr(D);
          End;
        'P' :
          Begin
            If Not HasP Then P := 2;
            NumFormat := FixStr(D * 100.0, P, True) + ' %';
          End;
        'R' :
          Begin
            R := NumStrP(D, 15);
            NumFormat := R;
          End;
        'X' :
          Begin
            If (D >= -2147483648.0) And (D <= 4294967295.0) Then
            Begin
              If D > 2147483647.0 Then V := Trunc(D - 4294967296.0) Else V := Trunc(D);
              R := HexStr(V, P);
              If F[1] = 'x' Then R := LowStr(R);
              NumFormat := R;
            End
            Else NumFormat := NumStr(D);
          End;
      End;
      E := 0;
      If E = 1 Then ;
      Exit;
    End;
  End;
  NumFormat := CustomNumFmt(D, F);
End;

Function SpanFormat(Ms : Double; Const F : AnsiString) : AnsiString;
Var Neg : Boolean; D, H, Mi, S, Fr, K, N : LongInt; T : Double; R : AnsiString; C : Char;
Begin
  If (F = '') Or (F = 'c') Or (F = 'g') Or (F = 'G') Then
  Begin
    SpanFormat := SpanStr(Ms);
    Exit;
  End;
  Neg := Ms < 0;
  If Neg Then Ms := -Ms;
  T := FloorD(Ms / 86400000.0);
  D := Trunc(T);
  Ms := Ms - T * 86400000.0;
  Fr := Trunc(Ms);
  H := Fr Div 3600000;
  Mi := (Fr Div 60000) Mod 60;
  S := (Fr Div 1000) Mod 60;
  Fr := Fr Mod 1000;
  R := '';
  K := 1;
  While K <= Length(F) Do
  Begin
    C := F[K];
    N := 1;
    While (K + N <= Length(F)) And (F[K + N] = C) Do Inc(N);
    Case C Of
      'd' : R := R + PadN(D, N);
      'h' : R := R + PadN(H, N);
      'm' : R := R + PadN(Mi, N);
      's' : R := R + PadN(S, N);
      'f', 'F' : R := R + Copy(PadN(Fr, 3) + '0000', 1, N);
      '\' :
        Begin
          If K < Length(F) Then R := R + F[K + 1];
          N := 2;
        End;
      '''' :
        Begin
          N := 1;
          Inc(K);
          While (K <= Length(F)) And (F[K] <> '''') Do
          Begin
            R := R + F[K];
            Inc(K);
          End;
        End;
    Else
      R := R + RepStr(C, N);
    End;
    K := K + N;
  End;
  SpanFormat := R;
End;

{ valeur mise en forme par un specificateur (ToString(fmt), -f) }
Function FormatValue(Const V : TVal; Const F : AnsiString) : AnsiString;
Var D : Double; IsI : Boolean;
Begin
  Case V.K Of
    vkInt, vkNum :
      Begin
        If V.K = vkInt Then
        Begin
          D := V.I;
          IsI := True;
        End
        Else
        Begin
          D := V.D;
          IsI := False;
        End;
        FormatValue := NumFormat(D, IsI, F);
      End;
    vkDate :
      If F = '' Then FormatValue := DateFmt(V.D, 'G') Else FormatValue := DateFmt(V.D, F);
    vkSpan : FormatValue := SpanFormat(V.D, F);
    vkStr :
      If (F <> '') And ToNumber(V, D, IsI) And (V.I = 0) And False Then FormatValue := NumFormat(D, IsI, F)
      Else FormatValue := V.S;
  Else
    FormatValue := ToStr(V);
  End;
End;

{ mise en forme composite : [0] [1,-10] [2:N2], accolades doublees }
Function FormatComposite(Const Fmt : AnsiString; Const Args : TValArr; NArgs : LongInt) : AnsiString;
Var R, Spec, IdxS, AlS, FS, Txt : AnsiString; K, J, Idx, Al, E : LongInt; Neg : Boolean;
Begin
  R := '';
  K := 1;
  While K <= Length(Fmt) Do
  Begin
    If Fmt[K] = '{' Then
    Begin
      If (K < Length(Fmt)) And (Fmt[K + 1] = '{') Then
      Begin
        R := R + '{';
        K := K + 2;
        Continue;
      End;
      J := K + 1;
      While (J <= Length(Fmt)) And (Fmt[J] <> '}') Do Inc(J);
      If J > Length(Fmt) Then
        ThrowFull('Erreur de mise en forme de la cha'#140'ne : ' + Fmt, 'FormatException', 'FormatError',
          'InvalidOperation');
      Spec := Copy(Fmt, K + 1, J - K - 1);
      FS := '';
      E := Pos(':', Spec);
      If E > 0 Then
      Begin
        FS := Copy(Spec, E + 1, Length(Spec));
        Spec := Copy(Spec, 1, E - 1);
      End;
      AlS := '';
      E := Pos(',', Spec);
      If E > 0 Then
      Begin
        AlS := TrimS(Copy(Spec, E + 1, Length(Spec)));
        Spec := Copy(Spec, 1, E - 1);
      End;
      IdxS := TrimS(Spec);
      Val(IdxS, Idx, E);
      If (E <> 0) Or (Idx < 0) Then
        ThrowFull('Erreur de mise en forme de la cha'#140'ne : ' + Fmt, 'FormatException', 'FormatError',
          'InvalidOperation');
      If Idx >= NArgs Then
        ThrowFull('Erreur de mise en forme de la cha'#140'ne : l''index (de base z'#130'ro) doit '#136'tre sup'#130'rieur ou '#130'gal '#133' z'#130'ro et inf'#130'rieur '#133' la taille de la liste d''arguments.',
          'FormatException', 'FormatError', 'InvalidOperation');
      Txt := FormatValue(Args[Idx], FS);
      If AlS <> '' Then
      Begin
        Neg := AlS[1] = '-';
        If Neg Then Delete(AlS, 1, 1);
        Val(AlS, Al, E);
        If E = 0 Then
        Begin
          If Neg Then Txt := PadR(Txt, Al) Else Txt := PadL(Txt, Al);
        End;
      End;
      R := R + Txt;
      K := J + 1;
      Continue;
    End;
    If (Fmt[K] = '}') And (K < Length(Fmt)) And (Fmt[K + 1] = '}') Then
    Begin
      R := R + '}';
      K := K + 2;
      Continue;
    End;
    R := R + Fmt[K];
    Inc(K);
  End;
  FormatComposite := R;
End;

{ ---------- arithmetique ---------- }

Procedure ThrowOp(Const Op : AnsiString; Const A, B : TVal);
Begin
  ThrowFull('L''appel de la m'#130'thode a '#130'chou'#130' parce que [' + TypeNameOf(A) + '] ne contient pas de m'#130'thode nomm'#130'e ' +
    #174 + ' ' + Op + ' ' + #175 + '.', 'RuntimeException', 'MethodNotFound', 'InvalidOperation');
  If B.K = 0 Then ;
End;

Procedure ThrowDivZero;
Begin
  ThrowFull('Tentative de division par z'#130'ro.', 'DivideByZeroException', 'RuntimeException', 'NotSpecified');
End;

{ nombre de la partie droite d'une operation arithmetique }
Function NumOperand(Const V : TVal; Var D : Double; Var IsI : Boolean; Const Target : AnsiString) : Boolean;
Begin
  If Not ToNumber(V, D, IsI) Then ThrowConv(V, Target);
  NumOperand := True;
End;

Function ArithNum(Op : LongInt; Const A, B : TVal) : TVal;
Var D1, D2, R : Double; I1, I2 : Boolean; Tgt : AnsiString;
Begin
  If A.K = vkInt Then Tgt := 'System.Int32' Else Tgt := 'System.Double';
  NumOperand(A, D1, I1, 'System.Double');
  NumOperand(B, D2, I2, Tgt);
  If (A.K = vkNum) Or (B.K = vkNum) Then
  Begin
    I1 := False;
    I2 := False;
  End;
  Case Op Of
    opAdd : R := D1 + D2;
    opSub : R := D1 - D2;
    opMul : R := D1 * D2;
    opDiv :
      Begin
        If D2 = 0 Then ThrowDivZero;
        R := D1 / D2;
        If I1 And I2 And (Frac(R) <> 0) Then I1 := False;
      End;
    opMod :
      Begin
        If D2 = 0 Then ThrowDivZero;
        If I1 And I2 Then R := D1 - Int(D1 / D2) * D2
        Else R := D1 - Int(D1 / D2) * D2;
      End;
  Else
    R := 0;
  End;
  If I1 And I2 Then ArithNum := VNumI(R) Else ArithNum := VNum(R);
End;

Function CopyArr(Const A : TVal) : TVal;
Var R : TVal; K : LongInt;
Begin
  R := VArrNew;
  For K := 0 To A.O^.N - 1 Do ArrAdd(R.O, A.O^.Items[K]);
  CopyArr := R;
End;

Function OpAddV(Const A, B : TVal) : TVal;
Var R : TVal; K : LongInt;
Begin
  Case A.K Of
    vkNull :
      If B.K = vkArr Then OpAddV := CopyArr(B) Else OpAddV := B;
    vkArr :
      Begin
        R := CopyArr(A);
        If B.K = vkArr Then
          For K := 0 To B.O^.N - 1 Do ArrAdd(R.O, B.O^.Items[K])
        Else ArrAdd(R.O, B);
        OpAddV := R;
      End;
    vkHash :
      Begin
        If B.K <> vkHash Then
          ThrowFull('Une table de hachage ne peut '#136'tre ajout'#130'e qu''a une autre table de hachage.',
            'RuntimeException', 'AddHashTableToNonHashTable', 'InvalidOperation');
        R := VHashNew;
        R.O^.Flags := A.O^.Flags;
        For K := 0 To A.O^.N - 1 Do HSet(R.O, A.O^.Keys[K], A.O^.Items[K]);
        For K := 0 To B.O^.N - 1 Do
        Begin
          If HFind(R.O, B.O^.Keys[K]) >= 0 Then
            ThrowFull('L''''l'#130'ment a d'#130'j'#133' '#130't'#130' ajout'#130'. Cl'#130' dans le dictionnaire : ' + #174 + ' ' +
              B.O^.Keys[K] + ' ' + #175 + '.', 'ArgumentException', 'DuplicateKey', 'InvalidOperation');
          HSet(R.O, B.O^.Keys[K], B.O^.Items[K]);
        End;
        OpAddV := R;
      End;
    vkStr :
      If A.I = 1 Then
      Begin
        If IsNumV(B) Then OpAddV := VInt(Ord(A.S[1]) + ToInt(B))
        Else OpAddV := VStr(A.S + ToStr(B));
      End
      Else OpAddV := VStr(A.S + ToStr(B));
    vkDate :
      If B.K = vkSpan Then OpAddV := VDate(A.D + B.D / 86400000.0)
      Else OpAddV := VDate(A.D + ToDbl(B) / 864000000000.0);
    vkSpan :
      If B.K = vkSpan Then OpAddV := VSpan(A.D + B.D)
      Else If B.K = vkDate Then OpAddV := VDate(B.D + A.D / 86400000.0)
      Else OpAddV := VSpan(A.D + ToDbl(B) / 10000.0);
    vkInt, vkNum, vkBool : OpAddV := ArithNum(opAdd, A, B);
  Else
    ThrowOp('op_Addition', A, B);
  End;
End;

Function OpSubV(Const A, B : TVal) : TVal;
Begin
  If A.K = vkDate Then
  Begin
    If B.K = vkDate Then OpSubV := VSpan(RoundAway((A.D - B.D) * 86400000.0))
    Else If B.K = vkSpan Then OpSubV := VDate(A.D - B.D / 86400000.0)
    Else OpSubV := VDate(A.D - ToDbl(B) / 864000000000.0);
    Exit;
  End;
  If A.K = vkSpan Then
  Begin
    If B.K = vkSpan Then OpSubV := VSpan(A.D - B.D) Else OpSubV := VSpan(A.D - ToDbl(B) / 10000.0);
    Exit;
  End;
  If (A.K = vkArr) Or (A.K = vkHash) Or (A.K = vkObj) Or (A.K = vkSB) Then ThrowOp('op_Subtraction', A, B);
  OpSubV := ArithNum(opSub, A, B);
End;

Function OpMulV(Const A, B : TVal) : TVal;
Var N, K, J : LongInt; R : TVal; S : AnsiString;
Begin
  If (A.K = vkStr) And (A.I = 0) Then
  Begin
    N := ToInt(B);
    If N < 0 Then N := 0;
    S := '';
    For K := 1 To N Do S := S + A.S;
    OpMulV := VStr(S);
    Exit;
  End;
  If A.K = vkArr Then
  Begin
    N := ToInt(B);
    R := VArrNew;
    For K := 1 To N Do
      For J := 0 To A.O^.N - 1 Do ArrAdd(R.O, A.O^.Items[J]);
    OpMulV := R;
    Exit;
  End;
  If A.K = vkSpan Then
  Begin
    OpMulV := VSpan(A.D * ToDbl(B));
    Exit;
  End;
  If (A.K = vkHash) Or (A.K = vkObj) Or (A.K = vkSB) Or (A.K = vkDate) Then ThrowOp('op_Multiply', A, B);
  OpMulV := ArithNum(opMul, A, B);
End;

Function OpDivV(Const A, B : TVal) : TVal;
Begin
  If A.K = vkSpan Then
  Begin
    If B.K = vkSpan Then
    Begin
      If B.D = 0 Then ThrowDivZero;
      OpDivV := VNum(A.D / B.D);
    End
    Else OpDivV := VSpan(A.D / ToDbl(B));
    Exit;
  End;
  If (A.K = vkArr) Or (A.K = vkHash) Or (A.K = vkObj) Or (A.K = vkSB) Or (A.K = vkDate) Then ThrowOp('op_Division', A, B);
  OpDivV := ArithNum(opDiv, A, B);
End;

Function OpModV(Const A, B : TVal) : TVal;
Begin
  If (A.K = vkArr) Or (A.K = vkHash) Or (A.K = vkObj) Or (A.K = vkSB) Or (A.K = vkDate) Then ThrowOp('op_Modulus', A, B);
  OpModV := ArithNum(opMod, A, B);
End;

Function OpRangeV(Const A, B : TVal) : TVal;
Var X, Y, K : LongInt; R : TVal;
Begin
  If (A.K = vkStr) And (B.K = vkStr) And (Length(A.S) = 1) And (Length(B.S) = 1) And
     Not (IsDigit(A.S[1]) And IsDigit(B.S[1])) Then
  Begin
    R := VArrNew;
    X := Ord(A.S[1]); Y := Ord(B.S[1]);
    If X <= Y Then For K := X To Y Do ArrAdd(R.O, VChar(Chr(K)))
    Else For K := X DownTo Y Do ArrAdd(R.O, VChar(Chr(K)));
    OpRangeV := R;
    Exit;
  End;
  X := ToInt(A);
  Y := ToInt(B);
  If Abs(Y - X) > 50000000 Then
    ThrowFull('La plage de valeurs est trop grande (plus de 50 000 000 '#130'l'#130'ments).', 'RuntimeException',
      'RangeTooBig', 'InvalidOperation');
  R := VArrNew;
  SetLength(R.O^.Items, Abs(Y - X) + 1);
  If X <= Y Then For K := X To Y Do ArrAdd(R.O, VInt(K))
  Else For K := X DownTo Y Do ArrAdd(R.O, VInt(K));
  OpRangeV := R;
End;

{ $Matches apres une correspondance (groupes numerotes et nommes) }
Procedure SetMatches(R : PRegex; Const S : AnsiString);
Var H : TVal; K : LongInt;
Begin
  H := VHashNew;
  For K := R^.NGroups DownTo 0 Do
    If (RxCaps[K * 2] >= 0) And (RxCaps[K * 2 + 1] >= 0) Then
    Begin
      If (K > 0) And (K < Length(R^.GNames)) And (R^.GNames[K] <> '') Then
        HSet(H.O, R^.GNames[K], VStr(Copy(S, RxCaps[K * 2], RxCaps[K * 2 + 1] - RxCaps[K * 2])))
      Else
      Begin
        HSet(H.O, IStr(K), VStr(Copy(S, RxCaps[K * 2], RxCaps[K * 2 + 1] - RxCaps[K * 2])));
      End;
    End;
  { cles numeriques : comme PowerShell, des entiers }
  ScSet(CurScope, 'Matches', H);
End;

Function RxOptsFor(CaseS : Boolean) : LongInt;
Begin
  If CaseS Then RxOptsFor := 0 Else RxOptsFor := rxIgnoreCase;
End;

{ texte de remplacement : $1, $(nom) entre accolades, $0, $&, $$, $` et $' }
Function RxSubst(R : PRegex; Const S, Rep : AnsiString) : AnsiString;
Var Res, Name : AnsiString; K, G, J : LongInt;
Begin
  Res := '';
  K := 1;
  While K <= Length(Rep) Do
  Begin
    If (Rep[K] = '$') And (K < Length(Rep)) Then
    Begin
      If Rep[K + 1] = '$' Then
      Begin
        Res := Res + '$';
        K := K + 2;
        Continue;
      End;
      If Rep[K + 1] = '&' Then
      Begin
        Res := Res + Copy(S, RxCaps[0], RxCaps[1] - RxCaps[0]);
        K := K + 2;
        Continue;
      End;
      If Rep[K + 1] = '`' Then
      Begin
        Res := Res + Copy(S, 1, RxCaps[0] - 1);
        K := K + 2;
        Continue;
      End;
      If Rep[K + 1] = '''' Then
      Begin
        Res := Res + Copy(S, RxCaps[1], Length(S));
        K := K + 2;
        Continue;
      End;
      If IsDigit(Rep[K + 1]) Then
      Begin
        G := Ord(Rep[K + 1]) - 48;
        J := K + 2;
        If (J <= Length(Rep)) And IsDigit(Rep[J]) And ((G * 10 + Ord(Rep[J]) - 48) <= R^.NGroups) Then
        Begin
          G := G * 10 + Ord(Rep[J]) - 48;
          Inc(J);
        End;
        If G <= R^.NGroups Then
        Begin
          If (RxCaps[G * 2] >= 0) And (RxCaps[G * 2 + 1] >= 0) Then
            Res := Res + Copy(S, RxCaps[G * 2], RxCaps[G * 2 + 1] - RxCaps[G * 2]);
          K := J;
          Continue;
        End;
      End;
      If Rep[K + 1] = '{' Then
      Begin
        J := K + 2;
        Name := '';
        While (J <= Length(Rep)) And (Rep[J] <> '}') Do
        Begin
          Name := Name + Rep[J];
          Inc(J);
        End;
        G := -1;
        If (Name <> '') And IsDigit(Name[1]) Then Val(Name, G, J)
        Else
          For J := 1 To R^.NGroups Do
            If SameText(R^.GNames[J], Name) Then G := J;
        If (G >= 0) And (G <= R^.NGroups) Then
        Begin
          If (RxCaps[G * 2] >= 0) And (RxCaps[G * 2 + 1] >= 0) Then
            Res := Res + Copy(S, RxCaps[G * 2], RxCaps[G * 2 + 1] - RxCaps[G * 2]);
          K := K + 3 + Length(Name);
          Continue;
        End;
      End;
    End;
    Res := Res + Rep[K];
    Inc(K);
  End;
  RxSubst := Res;
End;

Function MatchObjOf(R : PRegex; Const S : AnsiString) : TVal; Forward;

{ remplace toutes les correspondances ; RepSB : bloc de script (PS 7) }
Function RxReplaceAll(R : PRegex; Const S, Rep : AnsiString; Const RepSB : TVal; MaxN : LongInt) : AnsiString;
Var Res : AnsiString; P, Cnt, A, B : LongInt; M : TVal;
Begin
  Res := '';
  P := 1;
  Cnt := 0;
  While (P <= Length(S) + 1) And ((MaxN < 0) Or (Cnt < MaxN)) Do
  Begin
    If Not RxSearch(R, S, P) Then Break;
    A := RxCaps[0]; B := RxCaps[1];
    Res := Res + Copy(S, P, A - P);
    If RepSB.K = vkSB Then
    Begin
      M := MatchObjOf(R, S);
      Res := Res + ToStr(SBInvokeItem(RepSB, M, True));
    End
    Else Res := Res + RxSubst(R, S, Rep);
    Inc(Cnt);
    If B = A Then
    Begin
      If A <= Length(S) Then Res := Res + S[A];
      P := A + 1;
    End
    Else P := B;
  End;
  If P <= Length(S) Then Res := Res + Copy(S, P, Length(S));
  RxReplaceAll := Res;
End;

{ -split : morceaux de S selon le motif ; MaxN > 0 : au plus MaxN morceaux }
Procedure RxSplitStr(R : PRegex; Const S : AnsiString; MaxN : LongInt; Var Out_ : TList);
Var P, A, B, G : LongInt;
Begin
  P := 1;
  While True Do
  Begin
    If (MaxN > 0) And (Out_.N >= MaxN - 1) Then Break;
    If P > Length(S) + 1 Then Break;
    If Not RxSearch(R, S, P) Then Break;
    A := RxCaps[0]; B := RxCaps[1];
    If B = A Then
    Begin
      { correspondance vide : coupe entre les caracteres }
      If A > Length(S) Then Break;
      If A = P Then
      Begin
        If A = 1 Then
        Begin
          ListAdd(Out_, VStr(''));
          P := 1;
          If Length(S) >= 1 Then
          Begin
            ListAdd(Out_, VStr(S[1]));
            P := 2;
          End;
          Continue;
        End;
        ListAdd(Out_, VStr(S[A]));
        P := A + 1;
        Continue;
      End;
    End;
    ListAdd(Out_, VStr(Copy(S, P, A - P)));
    { groupes captures : ajoutes au resultat }
    For G := 1 To R^.NGroups Do
      If (RxCaps[G * 2] >= 0) And (RxCaps[G * 2 + 1] >= 0) Then
        ListAdd(Out_, VStr(Copy(S, RxCaps[G * 2], RxCaps[G * 2 + 1] - RxCaps[G * 2])));
    If B = A Then P := A + 1 Else P := B;
  End;
  ListAdd(Out_, VStr(Copy(S, P, Length(S))));
End;

Function OpSplitV(Const A, B : TVal; CaseS : Boolean) : TVal;
Var Pat : AnsiString; MaxN, K, Opt : LongInt; L : TList; R : PRegex; Simple : Boolean; OptS : AnsiString;
Begin
  ListInit(L);
  MaxN := 0;
  Simple := False;
  If B.K = vkArr Then
  Begin
    If B.O^.N > 0 Then Pat := ToStr(B.O^.Items[0]) Else Pat := ' ';
    If B.O^.N > 1 Then MaxN := ToInt(B.O^.Items[1]);
    If B.O^.N > 2 Then
    Begin
      OptS := UpStr(ToStr(B.O^.Items[2]));
      If Pos('SIMPLEMATCH', OptS) > 0 Then Simple := True;
    End;
  End
  Else Pat := ToStr(B);
  If Simple Then Pat := RxEscape(Pat);
  Opt := RxOptsFor(CaseS);
  R := RxCompile(Pat, Opt);
  If A.K = vkArr Then
  Begin
    For K := 0 To A.O^.N - 1 Do RxSplitStr(R, ToStr(A.O^.Items[K]), MaxN, L);
  End
  Else RxSplitStr(R, ToStr(A), MaxN, L);
  OpSplitV := ListToArr(L);
End;

Function OpReplaceV(Const A, B : TVal; CaseS : Boolean) : TVal;
Var Pat, Rep : AnsiString; R : PRegex; K : LongInt; Res, RepSB : TVal;
Begin
  RepSB := NullV;
  If B.K = vkArr Then
  Begin
    If B.O^.N > 0 Then Pat := ToStr(B.O^.Items[0]) Else Pat := '';
    If B.O^.N > 1 Then
    Begin
      If B.O^.Items[1].K = vkSB Then RepSB := B.O^.Items[1]
      Else Rep := ToStr(B.O^.Items[1]);
    End
    Else Rep := '';
  End
  Else
  Begin
    Pat := ToStr(B);
    Rep := '';
  End;
  R := RxCompile(Pat, RxOptsFor(CaseS));
  If A.K = vkArr Then
  Begin
    Res := VArrNew;
    For K := 0 To A.O^.N - 1 Do ArrAdd(Res.O, VStr(RxReplaceAll(R, ToStr(A.O^.Items[K]), Rep, RepSB, -1)));
    OpReplaceV := Res;
  End
  Else OpReplaceV := VStr(RxReplaceAll(R, ToStr(A), Rep, RepSB, -1));
End;

Function ContainsV(Const Coll, X : TVal; CaseS : Boolean) : Boolean;
Var K : LongInt;
Begin
  ContainsV := False;
  If Coll.K = vkArr Then
  Begin
    For K := 0 To Coll.O^.N - 1 Do
      If EqVals(Coll.O^.Items[K], X, CaseS) Then
      Begin
        ContainsV := True;
        Exit;
      End;
  End
  Else ContainsV := EqVals(Coll, X, CaseS);
End;

{ comparaison scalaire (sans tableau a gauche) }
Function CmpScalar(Op : LongInt; Const A, B : TVal; CaseS : Boolean) : Boolean;
Var R : PRegex; C : LongInt;
Begin
  CmpScalar := False;
  Case Op Of
    opEq : CmpScalar := EqVals(A, B, CaseS);
    opNe : CmpScalar := Not EqVals(A, B, CaseS);
    opGt, opGe, opLt, opLe :
      Begin
        If (A.K = vkNull) Or (B.K = vkNull) Then
        Begin
          { $null est plus petit que tout }
          If (A.K = vkNull) And (B.K = vkNull) Then C := 0
          Else If A.K = vkNull Then C := -1
          Else C := 1;
        End
        Else C := CmpVals(A, B, CaseS);
        Case Op Of
          opGt : CmpScalar := C > 0;
          opGe : CmpScalar := C >= 0;
          opLt : CmpScalar := C < 0;
          opLe : CmpScalar := C <= 0;
        End;
      End;
    opLike : CmpScalar := WildMatch(ToStr(B), ToStr(A), CaseS);
    opNotLike : CmpScalar := Not WildMatch(ToStr(B), ToStr(A), CaseS);
    opMatch, opNotMatch :
      Begin
        R := RxCompile(ToStr(B), RxOptsFor(CaseS));
        If RxSearch(R, ToStr(A), 1) Then
        Begin
          CmpScalar := Op = opMatch;
          SetMatches(R, ToStr(A));
        End
        Else CmpScalar := Op = opNotMatch;
      End;
  End;
End;

Function OpCompareV(Op : LongInt; Const A, B : TVal; CaseS : Boolean) : TVal;
Var R, X : TVal; K : LongInt; Rx : PRegex;
Begin
  If A.K = vkArr Then
  Begin
    { tableau a gauche : filtre }
    R := VArrNew;
    If (Op = opMatch) Or (Op = opNotMatch) Then Rx := RxCompile(ToStr(B), RxOptsFor(CaseS)) Else Rx := Nil;
    For K := 0 To A.O^.N - 1 Do
    Begin
      X := A.O^.Items[K];
      If Rx <> Nil Then
      Begin
        If RxSearch(Rx, ToStr(X), 1) = (Op = opMatch) Then ArrAdd(R.O, X);
      End
      Else If CmpScalar(Op, X, B, CaseS) Then ArrAdd(R.O, X);
    End;
    OpCompareV := R;
    Exit;
  End;
  OpCompareV := VBool(CmpScalar(Op, A, B, CaseS));
End;

Function OpJoinV(Const A, B : TVal) : TVal;
Var R, Sep : AnsiString; K : LongInt;
Begin
  Sep := ToStr(B);
  If A.K = vkArr Then
  Begin
    R := '';
    For K := 0 To A.O^.N - 1 Do
    Begin
      If K > 0 Then R := R + Sep;
      R := R + ToStr(A.O^.Items[K]);
    End;
    OpJoinV := VStr(R);
  End
  Else OpJoinV := VStr(ToStr(A));
End;

Function OpFormatV(Const A, B : TVal) : TVal;
Var Args : TValArr; N, K : LongInt;
Begin
  If B.K = vkArr Then
  Begin
    N := B.O^.N;
    SetLength(Args, N + 1);
    For K := 0 To N - 1 Do Args[K] := B.O^.Items[K];
  End
  Else
  Begin
    N := 1;
    SetLength(Args, 1);
    Args[0] := B;
  End;
  OpFormatV := VStr(FormatComposite(ToStr(A), Args, N));
End;

Function TypeArgName(Const B : TVal) : AnsiString;
Begin
  If B.K = vkType Then TypeArgName := B.S Else TypeArgName := ToStr(B);
End;

Function BitInt(Const V : TVal) : LongInt;
Var D : Double; IsI : Boolean;
Begin
  If Not ToNumber(V, D, IsI) Then ThrowConv(V, 'System.Int32');
  If D > 2147483647.0 Then D := D - 4294967296.0;
  If (D < -2147483648.0) Or (D > 2147483647.0) Then ThrowConv(V, 'System.Int32');
  BitInt := Trunc(D);
End;

{ operateur binaire (hors -and -or ?? evalues a part) }
Function BinOp(Op : LongInt; Const A, B : TVal; CaseS : Boolean) : TVal;
Var X : LongInt;
Begin
  Case Op Of
    opAdd : BinOp := OpAddV(A, B);
    opSub : BinOp := OpSubV(A, B);
    opMul : BinOp := OpMulV(A, B);
    opDiv : BinOp := OpDivV(A, B);
    opMod : BinOp := OpModV(A, B);
    opRange : BinOp := OpRangeV(A, B);
    opFormat : BinOp := OpFormatV(A, B);
    opEq, opNe, opGt, opGe, opLt, opLe, opLike, opNotLike, opMatch, opNotMatch :
      BinOp := OpCompareV(Op, A, B, CaseS);
    opReplace : BinOp := OpReplaceV(A, B, CaseS);
    opSplit : BinOp := OpSplitV(A, B, CaseS);
    opJoin : BinOp := OpJoinV(A, B);
    opContains : BinOp := VBool(ContainsV(A, B, CaseS));
    opNotContains : BinOp := VBool(Not ContainsV(A, B, CaseS));
    opIn : BinOp := VBool(ContainsV(B, A, CaseS));
    opNotIn : BinOp := VBool(Not ContainsV(B, A, CaseS));
    opIs : BinOp := VBool(IsOfType(A, TypeArgName(B)));
    opIsNot : BinOp := VBool(Not IsOfType(A, TypeArgName(B)));
    opAs :
      Begin
        Try
          BinOp := ConvertTo(A, TypeArgName(B));
        Except
          BinOp := NullV;
        End;
      End;
    opXor : BinOp := VBool(ToBool(A) Xor ToBool(B));
    opBand : BinOp := VInt(BitInt(A) And BitInt(B));
    opBor : BinOp := VInt(BitInt(A) Or BitInt(B));
    opBxor : BinOp := VInt(BitInt(A) Xor BitInt(B));
    opShl :
      Begin
        X := BitInt(B) And 31;
        BinOp := VInt(BitInt(A) Shl X);
      End;
    opShr :
      Begin
        X := BitInt(B) And 31;
        If BitInt(A) >= 0 Then BinOp := VInt(BitInt(A) Shr X)
        Else BinOp := VInt(Not ((Not BitInt(A)) Shr X));
      End;
  Else
    BinOp := NullV;
  End;
End;

Function UnOp(Op : LongInt; Const A : TVal) : TVal;
Var D : Double; IsI : Boolean; R : TVal; L : TList; K : LongInt; S : AnsiString;
Begin
  Case Op Of
    uNot : UnOp := VBool(Not ToBool(A));
    uNeg :
      Begin
        If A.K = vkSpan Then
        Begin
          UnOp := VSpan(-A.D);
          Exit;
        End;
        If Not ToNumber(A, D, IsI) Then ThrowConv(A, 'System.Int32');
        If (A.K = vkNum) Then IsI := False;
        If IsI Then UnOp := VNumI(-D) Else UnOp := VNum(-D);
      End;
    uPlus :
      Begin
        If Not ToNumber(A, D, IsI) Then ThrowConv(A, 'System.Int32');
        If (A.K = vkNum) Then IsI := False;
        If IsI Then UnOp := VNumI(D) Else UnOp := VNum(D);
      End;
    uBnot : UnOp := VInt(Not BitInt(A));
    uSplit :
      Begin
        ListInit(L);
        If A.K = vkArr Then
        Begin
          For K := 0 To A.O^.N - 1 Do
            RxSplitStr(RxCompile('\s+', 0), TrimS(ToStr(A.O^.Items[K])), 0, L);
        End
        Else RxSplitStr(RxCompile('\s+', 0), TrimS(ToStr(A)), 0, L);
        UnOp := ListToArr(L);
      End;
    uJoin :
      Begin
        If A.K = vkArr Then
        Begin
          S := '';
          For K := 0 To A.O^.N - 1 Do S := S + ToStr(A.O^.Items[K]);
          UnOp := VStr(S);
        End
        Else UnOp := VStr(ToStr(A));
      End;
    uComma :
      Begin
        R := VArrNew;
        ArrAdd(R.O, A);
        UnOp := R;
      End;
  Else
    UnOp := NullV;
  End;
End;

{ ==================================================================== }
{ Partie 7 - Console, chemins, objets .NET simules, membres, methodes  }
{ ==================================================================== }

Function InvokeSBArgs(Const SB : TVal; Const Args : TValArr; NA : LongInt) : TVal; Forward;
Procedure OutDefaultFlush; Forward;
Function HttpSimple(Const Method, Url, Body, CType : AnsiString; Var Resp : AnsiString; Var Status : LongInt) : Boolean; Forward;
Function FileItemOf(Const Path : AnsiString) : TVal; Forward;
Function DeletePath(Const Path : AnsiString; Recurse : Boolean) : Boolean; Forward;
Procedure ListDir(Const Dir, Pat : AnsiString; WantFiles, WantDirs : Boolean; Var L : TStrArr; Var N : LongInt); Forward;
Function CreateDirs(Const Path : AnsiString) : Boolean; Forward;

{ ---------- console ---------- }

Const
  ccBlack = 0; ccDarkBlue = 1; ccDarkGreen = 2; ccDarkCyan = 3; ccDarkRed = 4; ccDarkMagenta = 5;
  ccDarkYellow = 6; ccGray = 7; ccDarkGray = 8; ccBlue = 9; ccGreen = 10; ccCyan = 11; ccRed = 12;
  ccMagenta = 13; ccYellow = 14; ccWhite = 15;
  ColorNames : Array[0..15] Of String[12] = ('Black', 'DarkBlue', 'DarkGreen', 'DarkCyan', 'DarkRed',
    'DarkMagenta', 'DarkYellow', 'Gray', 'DarkGray', 'Blue', 'Green', 'Cyan', 'Red', 'Magenta', 'Yellow', 'White');
  AnsiFg : Array[0..15] Of Byte = (30, 34, 32, 36, 31, 35, 33, 37, 90, 94, 92, 96, 91, 95, 93, 97);

Var
  UseColor : Boolean;
  HostFg, HostBg : LongInt;      { couleurs de la console (ConsoleColor) }
  ConCol : LongInt;              { colonne courante (pour Write-Host -NoNewline) }

Function ColorOf(Const S : AnsiString) : LongInt;
Var K : LongInt;
Begin
  ColorOf := -1;
  For K := 0 To 15 Do
    If SameText(S, ColorNames[K]) Then
    Begin
      ColorOf := K;
      Exit;
    End;
  If (S <> '') And IsDigit(S[1]) Then
  Begin
    K := ToIntDef(VStr(S), -1);
    If (K >= 0) And (K <= 15) Then ColorOf := K;
  End;
End;

Function ColorSeq(Fg, Bg : LongInt) : AnsiString;
Begin
  If Fg < 0 Then Fg := HostFg;
  If Bg < 0 Then Bg := HostBg;
  ColorSeq := #27'[0;' + IStr(AnsiFg[Fg And 15]) + ';' + IStr(AnsiFg[Bg And 15] + 10) + 'm';
End;

{ texte brut a l'ecran (page 850 ; UTF-8 sous Linux) }
Procedure ConOut(Const S : AnsiString);
Var K : LongInt;
Begin
  If S = '' Then Exit;
{$IFDEF OS2PC}
  StdOutS(S);
{$ELSE}
  StdOutS(Cp850ToUtf8(S));
{$ENDIF}
  For K := Length(S) DownTo 1 Do
    If S[K] = #10 Then
    Begin
      ConCol := Length(S) - K;
      Exit;
    End;
  ConCol := ConCol + Length(S);
End;

{ texte en couleur (Fg/Bg = -1 : couleurs de la console) }
Function LastNl(Const S : AnsiString) : LongInt;
Var K : LongInt;
Begin
  LastNl := 0;
  For K := Length(S) DownTo 1 Do
    If S[K] = #10 Then
    Begin
      LastNl := K;
      Exit;
    End;
End;

Procedure HostWrite(Const S : AnsiString; Fg, Bg : LongInt; NewLine : Boolean);
Var C0 : LongInt;
Begin
  OutDefaultFlush;
  If UseColor And ((Fg >= 0) Or (Bg >= 0)) Then
  Begin
    C0 := ConCol;
    ConOut(ColorSeq(Fg, Bg));
    ConOut(S);
    ConOut(ColorSeq(-1, -1));
    If Pos(#10, S) = 0 Then ConCol := C0 + Length(S)
    Else ConCol := Length(S) - LastNl(S);
  End
  Else ConOut(S);
  If NewLine Then ConOut(#10);
End;

Procedure HostLine(Const S : AnsiString);
Begin
  HostWrite(S, -1, -1, True);
End;

Procedure HostClear;
Begin
  OutDefaultFlush;
  If UseColor Or OutCon Then ConOut(ColorSeq(-1, -1) + #27'[2J'#27'[H');
  ConCol := 0;
End;

{ ---------- chemins ---------- }

Const
{$IFDEF OS2PC}
  DirSep = '\';
{$ELSE}
  DirSep = '/';
{$ENDIF}

Function NormSep(Const P : AnsiString) : AnsiString;
Var R : AnsiString; K : LongInt;
Begin
  R := P;
  For K := 1 To Length(R) Do
    If (R[K] = '/') Or (R[K] = '\') Then R[K] := DirSep;
  NormSep := R;
End;

Function CurDirP : AnsiString;
Var S : AnsiString;
Begin
  GetDir(0, S);
  CurDirP := S;
End;

Function IsRooted(Const P : AnsiString) : Boolean;
Begin
{$IFDEF OS2PC}
  IsRooted := ((Length(P) >= 2) And (P[2] = ':')) Or ((P <> '') And (P[1] In ['\', '/']));
{$ELSE}
  IsRooted := (P <> '') And (P[1] In ['/', '\']);
{$ENDIF}
End;

{ chemin complet, . et .. resolus }
Function FullPathOf(Const P0 : AnsiString) : AnsiString;
Var P, Base, R, Seg : AnsiString; Parts : TStrArr; K, N : LongInt; Stack : TStrArr; Drive : AnsiString;
Begin
  P := NormSep(P0);
  If P = '' Then P := '.';
  If (P = '~') Or (Copy(P, 1, 2) = '~' + DirSep) Then
  Begin
{$IFDEF OS2PC}
    Base := 'C:\';
{$ELSE}
    Base := PlatGetEnv('HOME');
{$ENDIF}
    P := Base + DirSep + Copy(P, 3, Length(P));
  End;
  Drive := '';
{$IFDEF OS2PC}
  If (Length(P) >= 2) And (P[2] = ':') Then
  Begin
    Drive := UpCase(P[1]) + ':';
    P := Copy(P, 3, Length(P));
    If (P = '') Or (P[1] <> '\') Then
    Begin
      { lecteur sans racine : repertoire courant de ce lecteur }
      Base := CurDirP;
      If UpCase(Base[1]) <> Drive[1] Then Base := Drive + '\';
      P := Copy(Base, 3, Length(Base)) + '\' + P;
    End;
  End
  Else If (P <> '') And (P[1] = '\') Then Drive := Copy(CurDirP, 1, 2)
  Else
  Begin
    Base := CurDirP;
    Drive := Copy(Base, 1, 2);
    P := Copy(Base, 3, Length(Base)) + '\' + P;
  End;
{$ELSE}
  If (P = '') Or (P[1] <> '/') Then P := CurDirP + '/' + P;
{$ENDIF}
  SplitChar(P, DirSep, Parts);
  SetLength(Stack, Length(Parts) + 1);
  N := 0;
  For K := 0 To Length(Parts) - 1 Do
  Begin
    Seg := Parts[K];
    If (Seg = '') Or (Seg = '.') Then Continue;
    If Seg = '..' Then
    Begin
      If N > 0 Then Dec(N);
      Continue;
    End;
    Stack[N] := Seg;
    Inc(N);
  End;
  R := Drive;
  For K := 0 To N - 1 Do R := R + DirSep + Stack[K];
  If N = 0 Then R := R + DirSep;
  FullPathOf := R;
End;

Function JoinPath(Const A, B : AnsiString) : AnsiString;
Var X, Y : AnsiString;
Begin
  X := NormSep(A);
  Y := NormSep(B);
  If X = '' Then Begin JoinPath := Y; Exit; End;
  If Y = '' Then Begin JoinPath := X; Exit; End;
  While (Y <> '') And (Y[1] = DirSep) Do Delete(Y, 1, 1);
  If X[Length(X)] = DirSep Then JoinPath := X + Y Else JoinPath := X + DirSep + Y;
End;

Function LeafOf(Const P0 : AnsiString) : AnsiString;
Var P : AnsiString; K : LongInt;
Begin
  P := NormSep(P0);
  While (Length(P) > 1) And (P[Length(P)] = DirSep) Do Delete(P, Length(P), 1);
  K := Length(P);
  While (K > 0) And (P[K] <> DirSep) And (P[K] <> ':') Do Dec(K);
  LeafOf := Copy(P, K + 1, Length(P));
End;

Function ParentOf(Const P0 : AnsiString) : AnsiString;
Var P : AnsiString; K : LongInt;
Begin
  P := NormSep(P0);
  While (Length(P) > 1) And (P[Length(P)] = DirSep) Do Delete(P, Length(P), 1);
  K := Length(P);
  While (K > 0) And (P[K] <> DirSep) Do Dec(K);
  If K = 0 Then ParentOf := ''
  Else If (K = 1) Then ParentOf := DirSep
  Else If (K = 3) And (P[2] = ':') Then ParentOf := Copy(P, 1, 3)
  Else ParentOf := Copy(P, 1, K - 1);
End;

Function ExtOf(Const P : AnsiString) : AnsiString;
Var L : AnsiString; K : LongInt;
Begin
  L := LeafOf(P);
  K := Length(L);
  While (K > 0) And (L[K] <> '.') Do Dec(K);
  If K <= 1 Then ExtOf := '' Else ExtOf := Copy(L, K, Length(L));
End;

Function BaseNameOf(Const P : AnsiString) : AnsiString;
Var L, E : AnsiString;
Begin
  L := LeafOf(P);
  E := ExtOf(L);
  BaseNameOf := Copy(L, 1, Length(L) - Length(E));
End;

{ ---------- arguments des methodes ---------- }

Function ArgV(Const A : TValArr; NA, K : LongInt) : TVal;
Begin
  If K < NA Then ArgV := A[K] Else ArgV := NullV;
End;

Function ArgS(Const A : TValArr; NA, K : LongInt) : AnsiString;
Begin
  If K < NA Then ArgS := ToStr(A[K]) Else ArgS := '';
End;

Function ArgI(Const A : TValArr; NA, K, Def : LongInt) : LongInt;
Begin
  If K < NA Then ArgI := ToInt(A[K]) Else ArgI := Def;
End;

Function ArgD(Const A : TValArr; NA, K : LongInt; Def : Double) : Double;
Begin
  If K < NA Then ArgD := ToDbl(A[K]) Else ArgD := Def;
End;

Procedure NeedArgs(NA, Min : LongInt; Const Name : AnsiString);
Begin
  If NA < Min Then
    ThrowFull('Impossible de trouver une surcharge pour ' + #174 + ' ' + Name + ' ' + #175 + ' et le nombre d''arguments ' +
      #174 + ' ' + IStr(NA) + ' ' + #175 + '.', 'MethodException', 'MethodCountCouldNotFindBest', 'NotSpecified');
End;

Procedure ThrowNoMethod(Const V : TVal; Const Name : AnsiString);
Begin
  ThrowFull('L''appel de la m'#130'thode a '#130'chou'#130' parce que [' + TypeNameOf(V) + '] ne contient pas de m'#130'thode nomm'#130'e ' +
    #174 + ' ' + Name + ' ' + #175 + '.', 'RuntimeException', 'MethodNotFound', 'InvalidOperation');
End;

Procedure ThrowNullMethod(Const Name : AnsiString);
Begin
  ThrowFull('Impossible d''appeler une m'#130'thode dans une expression Null.', 'RuntimeException',
    'InvokeMethodOnNull', 'InvalidOperation');
  If Name = '' Then ;
End;

{ ---------- objets simules ---------- }

Function IsType(Const V : TVal; Const T : AnsiString) : Boolean;
Begin
  IsType := (V.K = vkObj) And (V.O^.TypeName = T);
End;

Const
  tnRegex = 'System.Text.RegularExpressions.Regex';
  tnMatch = 'System.Text.RegularExpressions.Match';
  tnGroup = 'System.Text.RegularExpressions.Group';
  tnSB = 'System.Text.StringBuilder';
  tnRandom = 'System.Random';
  tnWatch = 'System.Diagnostics.Stopwatch';
  tnWeb = 'System.Net.WebClient';
  tnUri = 'System.Uri';
  tnVersion = 'System.Version';
  tnGuid = 'System.Guid';
  tnFile = 'System.IO.FileInfo';
  tnDir = 'System.IO.DirectoryInfo';
  tnErr = 'System.Management.Automation.ErrorRecord';
  tnEnc = 'System.Text.Encoding';
  tnKV = 'System.Collections.DictionaryEntry';
  tnProc = 'System.Diagnostics.Process';
  tnPSO = 'System.Management.Automation.PSCustomObject';

Function NewPSObj : TVal;
Var R : TVal;
Begin
  R := VObjNew(tnPSO);
  R.O^.Flags := ofPSObj;
  NewPSObj := R;
End;

Function MakeRegexObj(Const Pat : AnsiString; Opts : LongInt) : TVal;
Var R : TVal;
Begin
  RxCompile(Pat, Opts);
  R := VObjNew(tnRegex);
  R.O^.Data := Pat;
  R.O^.Num := Opts;
  MakeRegexObj := R;
End;

Function GroupObj(Const S : AnsiString; G : LongInt; Const Name : AnsiString) : TVal;
Var R : TVal; A, B : LongInt;
Begin
  R := VObjNew(tnGroup);
  A := RxCaps[G * 2]; B := RxCaps[G * 2 + 1];
  If (A >= 0) And (B >= 0) Then
  Begin
    HSet(R.O, 'Success', VBool(True));
    HSet(R.O, 'Name', VStr(Name));
    HSet(R.O, 'Index', VInt(A - 1));
    HSet(R.O, 'Length', VInt(B - A));
    HSet(R.O, 'Value', VStr(Copy(S, A, B - A)));
  End
  Else
  Begin
    HSet(R.O, 'Success', VBool(False));
    HSet(R.O, 'Name', VStr(Name));
    HSet(R.O, 'Index', VInt(0));
    HSet(R.O, 'Length', VInt(0));
    HSet(R.O, 'Value', VStr(''));
  End;
  GroupObj := R;
End;

{ objet Match de la derniere correspondance (RxCaps) }
Function MatchObjOf(R : PRegex; Const S : AnsiString) : TVal;
Var M, Gs : TVal; G : LongInt; Nm : AnsiString;
Begin
  M := VObjNew(tnMatch);
  Gs := VHashNew;
  Gs.O^.Flags := ofOrdered;
  For G := 0 To R^.NGroups Do
  Begin
    Nm := IStr(G);
    If (G > 0) And (G < Length(R^.GNames)) And (R^.GNames[G] <> '') Then Nm := R^.GNames[G];
    HSet(Gs.O, Nm, GroupObj(S, G, Nm));
    If Nm <> IStr(G) Then HSet(Gs.O, IStr(G), GroupObj(S, G, Nm));
  End;
  HSet(M.O, 'Groups', Gs);
  HSet(M.O, 'Success', VBool(True));
  HSet(M.O, 'Name', VStr('0'));
  HSet(M.O, 'Index', VInt(RxCaps[0] - 1));
  HSet(M.O, 'Length', VInt(RxCaps[1] - RxCaps[0]));
  HSet(M.O, 'Value', VStr(Copy(S, RxCaps[0], RxCaps[1] - RxCaps[0])));
  MatchObjOf := M;
End;

Function FailedMatch : TVal;
Var M : TVal;
Begin
  M := VObjNew(tnMatch);
  HSet(M.O, 'Groups', VHashNew);
  HSet(M.O, 'Success', VBool(False));
  HSet(M.O, 'Index', VInt(0));
  HSet(M.O, 'Length', VInt(0));
  HSet(M.O, 'Value', VStr(''));
  FailedMatch := M;
End;

{ toutes les correspondances de R dans S }
Function AllMatches(R : PRegex; Const S : AnsiString) : TVal;
Var L : TList; P : LongInt;
Begin
  ListInit(L);
  P := 1;
  While P <= Length(S) + 1 Do
  Begin
    If Not RxSearch(R, S, P) Then Break;
    ListAdd(L, MatchObjOf(R, S));
    If RxCaps[1] = RxCaps[0] Then P := RxCaps[0] + 1 Else P := RxCaps[1];
  End;
  AllMatches := ListToArr(L);
End;

Function MakeUriObj(Const S : AnsiString) : TVal;
Var R : TVal; Sch, Rest, Host, PathQ, Port, Q, Frag : AnsiString; K, P : LongInt;
Begin
  R := VObjNew(tnUri);
  K := Pos('://', S);
  If K = 0 Then
    ThrowFull('URI non valide : le format de l''URI ne peut pas '#136'tre d'#130'termin'#130'.', 'UriFormatException',
      'UriFormat', 'InvalidArgument');
  Sch := LowStr(Copy(S, 1, K - 1));
  Rest := Copy(S, K + 3, Length(S));
  P := 0;
  For K := 1 To Length(Rest) Do
    If (Rest[K] In ['/', '?', '#']) And (P = 0) Then P := K;
  If P = 0 Then
  Begin
    Host := Rest;
    PathQ := '/';
  End
  Else
  Begin
    Host := Copy(Rest, 1, P - 1);
    PathQ := Copy(Rest, P, Length(Rest));
    If PathQ[1] <> '/' Then PathQ := '/' + PathQ;
  End;
  K := Pos('@', Host);
  If K > 0 Then Host := Copy(Host, K + 1, Length(Host));
  Port := '';
  K := Pos(':', Host);
  If K > 0 Then
  Begin
    Port := Copy(Host, K + 1, Length(Host));
    Host := Copy(Host, 1, K - 1);
  End;
  If Port = '' Then
  Begin
    If Sch = 'https' Then Port := '443'
    Else If Sch = 'ftp' Then Port := '21'
    Else Port := '80';
  End;
  Frag := '';
  K := Pos('#', PathQ);
  If K > 0 Then
  Begin
    Frag := Copy(PathQ, K, Length(PathQ));
    PathQ := Copy(PathQ, 1, K - 1);
  End;
  Q := '';
  K := Pos('?', PathQ);
  If K > 0 Then Q := Copy(PathQ, K, Length(PathQ));
  HSet(R.O, 'AbsolutePath', VStr(Copy(PathQ, 1, Length(PathQ) - Length(Q))));
  HSet(R.O, 'AbsoluteUri', VStr(S));
  HSet(R.O, 'Authority', VStr(Host));
  HSet(R.O, 'Host', VStr(Host));
  HSet(R.O, 'Port', VInt(ToIntDef(VStr(Port), 80)));
  HSet(R.O, 'Scheme', VStr(Sch));
  HSet(R.O, 'PathAndQuery', VStr(PathQ));
  HSet(R.O, 'Query', VStr(Q));
  HSet(R.O, 'Fragment', VStr(Frag));
  HSet(R.O, 'IsAbsoluteUri', VBool(True));
  HSet(R.O, 'OriginalString', VStr(S));
  MakeUriObj := R;
End;

Function MakeVersionObj(Const S : AnsiString) : TVal;
Var R : TVal; P : TStrArr; K, V : LongInt;
Const Nm : Array[0..3] Of String[10] = ('Major', 'Minor', 'Build', 'Revision');
Begin
  R := VObjNew(tnVersion);
  SplitChar(TrimS(S), '.', P);
  If (Length(P) < 2) Or (Length(P) > 4) Then ThrowConv(VStr(S), 'System.Version');
  For K := 0 To 3 Do
  Begin
    If K < Length(P) Then
    Begin
      V := ToIntDef(VStr(P[K]), -2);
      If V < 0 Then ThrowConv(VStr(S), 'System.Version');
    End
    Else V := -1;
    HSet(R.O, Nm[K], VInt(V));
  End;
  R.O^.Data := TrimS(S);
  MakeVersionObj := R;
End;

Function CmpVersion(Const A, B : TVal) : LongInt;
Var K, X, Y : LongInt;
Const Nm : Array[0..3] Of String[10] = ('Major', 'Minor', 'Build', 'Revision');
Begin
  CmpVersion := 0;
  For K := 0 To 3 Do
  Begin
    X := ToInt(HGetV(A.O, Nm[K]));
    Y := ToInt(HGetV(B.O, Nm[K]));
    If X < Y Then Begin CmpVersion := -1; Exit; End;
    If X > Y Then Begin CmpVersion := 1; Exit; End;
  End;
End;

Var
  RandSeed2 : LongWord;

Function RandNext : Double;
Begin
  { generateur lineaire 32 bits (Numerical Recipes) }
  RandSeed2 := RandSeed2 * 1664525 + 1013904223;
  RandNext := (RandSeed2 Shr 8) / 16777216.0;
End;

Function MakeGuid : TVal;
Var R : TVal; S : AnsiString; K : LongInt;
Begin
  S := '';
  For K := 1 To 32 Do
  Begin
    If K = 13 Then S := S + '4'
    Else If K = 17 Then S := S + LowStr(HexStr(8 + Trunc(RandNext * 4), 1))
    Else S := S + LowStr(HexStr(Trunc(RandNext * 16), 1));
    If (K = 8) Or (K = 12) Or (K = 16) Or (K = 20) Then S := S + '-';
  End;
  R := VObjNew(tnGuid);
  R.O^.Data := S;
  HSet(R.O, 'Guid', VStr(S));
  MakeGuid := R;
End;

Function MakeKV(Const K : AnsiString; Const V : TVal) : TVal;
Var R : TVal;
Begin
  R := VObjNew(tnKV);
  HSet(R.O, 'Name', VStr(K));
  HSet(R.O, 'Key', VStr(K));
  HSet(R.O, 'Value', V);
  HSet(R.O, '_Table', VStr('Name;Value'));
  MakeKV := R;
End;

Function MakeEncoding(Const Name : AnsiString) : TVal;
Var R : TVal;
Begin
  R := VObjNew(tnEnc);
  R.O^.Data := UpStr(Name);
  HSet(R.O, 'EncodingName', VStr(Name));
  HSet(R.O, 'WebName', VStr(LowStr(Name)));
  MakeEncoding := R;
End;

Function WatchMs(Const V : TVal) : Double;
Var Ms : Double;
Begin
  Ms := V.O^.Num;
  If ToBool(HGetV(V.O, 'IsRunning')) Then Ms := Ms + (PlatTicks - ToInt(HGetV(V.O, '_Start')));
  WatchMs := Ms;
End;

{ octets (tableau d'entiers) <-> chaine }
Function BytesOf(Const S : AnsiString) : TVal;
Var R : TVal; K : LongInt;
Begin
  R := VArrNew;
  SetLength(R.O^.Items, Length(S) + 1);
  For K := 1 To Length(S) Do ArrAdd(R.O, VInt(Ord(S[K])));
  BytesOf := R;
End;

Function StrOfBytes(Const V : TVal) : AnsiString;
Var S : AnsiString; K : LongInt;
Begin
  If V.K <> vkArr Then
  Begin
    StrOfBytes := ToStr(V);
    Exit;
  End;
  SetLength(S, V.O^.N);
  For K := 0 To V.O^.N - 1 Do S[K + 1] := Chr(ToInt(V.O^.Items[K]) And 255);
  StrOfBytes := S;
End;

Const
  B64 = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';

Function Base64Enc(Const S : AnsiString) : AnsiString;
Var R : AnsiString; K, N, V : LongInt;
Begin
  R := '';
  K := 1;
  N := Length(S);
  While K <= N Do
  Begin
    V := Ord(S[K]) Shl 16;
    If K + 1 <= N Then V := V Or (Ord(S[K + 1]) Shl 8);
    If K + 2 <= N Then V := V Or Ord(S[K + 2]);
    R := R + B64[(V Shr 18) And 63 + 1] + B64[(V Shr 12) And 63 + 1];
    If K + 1 <= N Then R := R + B64[(V Shr 6) And 63 + 1] Else R := R + '=';
    If K + 2 <= N Then R := R + B64[V And 63 + 1] Else R := R + '=';
    K := K + 3;
  End;
  Base64Enc := R;
End;

Function Base64Dec(Const S : AnsiString) : AnsiString;
Var R : AnsiString; K, V, Bits, C : LongInt;
Begin
  R := '';
  V := 0; Bits := 0;
  For K := 1 To Length(S) Do
  Begin
    C := Pos(S[K], B64) - 1;
    If C < 0 Then
    Begin
      If (S[K] = '=') Or IsWs(S[K]) Then Continue;
      ThrowFull('L''entr'#130'e n''est pas une cha'#140'ne Base 64 valide.', 'FormatException', 'FormatException', 'InvalidData');
    End;
    V := ((V Shl 6) Or C) And $FFFFFF;
    Bits := Bits + 6;
    If Bits >= 8 Then
    Begin
      Bits := Bits - 8;
      R := R + ChrS((V Shr Bits) And 255);
    End;
  End;
  Base64Dec := R;
End;

{ ---------- conversion en texte des objets ---------- }

Function ObjToString(Const V : TVal) : AnsiString;
Var O : PObj; TN, R : AnsiString; K : LongInt;
Begin
  O := V.O;
  TN := O^.TypeName;
  If (O^.Flags And ofPSObj) <> 0 Then
  Begin
    R := '@{';
    For K := 0 To O^.N - 1 Do
    Begin
      If K > 0 Then R := R + '; ';
      R := R + O^.Keys[K] + '=' + ToStr(O^.Items[K]);
    End;
    ObjToString := R + '}';
    Exit;
  End;
  If (TN = tnMatch) Or (TN = tnGroup) Then ObjToString := ToStr(HGetV(O, 'Value'))
  Else If (TN = tnFile) Or (TN = tnDir) Then ObjToString := ToStr(HGetV(O, 'FullName'))
  Else If TN = tnUri Then ObjToString := ToStr(HGetV(O, 'AbsoluteUri'))
  Else If (TN = tnVersion) Or (TN = tnGuid) Or (TN = tnSB) Or (TN = tnRegex) Then ObjToString := O^.Data
  Else If TN = tnErr Then ObjToString := ToStr(HGetV(HGetV(O, 'Exception').O, 'Message'))
  Else If Pos('Exception', TN) > 0 Then ObjToString := ToStr(HGetV(O, 'Message'))
  Else If TN = tnProc Then ObjToString := 'System.Diagnostics.Process (' + ToStr(HGetV(O, 'ProcessName')) + ')'
  Else If TN = tnWatch Then ObjToString := SpanStr(WatchMs(V))
  Else If O^.Data <> '' Then ObjToString := O^.Data
  Else ObjToString := TN;
End;

{ ---------- creation d'objets (New-Object, [type]::new) ---------- }

Function NewObjectOf(Const T0 : AnsiString; Const A : TValArr; NA : LongInt) : TVal;
Var T : AnsiString; R : TVal; K : LongInt; Ms : Double;
Begin
  T := NormType(T0);
  If (T = 'collections.arraylist') Or (Copy(T, 1, 24) = 'collections.generic.list') Or (T = 'array') Or
     (Copy(T, 1, 26) = 'collections.generic.queue') Or (Copy(T, 1, 26) = 'collections.generic.stack') Or
     (Copy(T, 1, 30) = 'collections.generic.hashset') Or (T = 'collections.queue') Or (T = 'collections.stack') Then
  Begin
    R := VArrNew;
    R.O^.Flags := ofList;
    If Copy(T, 1, 19) = 'collections.generic' Then R.O^.Flags := ofList Or ofGeneric;
    If (NA > 0) And (A[0].K = vkArr) Then
      For K := 0 To A[0].O^.N - 1 Do ArrAdd(R.O, A[0].O^.Items[K]);
    NewObjectOf := R;
    Exit;
  End;
  If (T = 'hashtable') Or (Copy(T, 1, 30) = 'collections.generic.dictionary') Or (T = 'ordered') Or
     (Copy(T, 1, 37) = 'collections.generic.sorteddictionary') Then
  Begin
    R := VHashNew;
    If T = 'ordered' Then R.O^.Flags := ofOrdered;
    NewObjectOf := R;
    Exit;
  End;
  If (T = 'pscustomobject') Or (T = 'object') Then
  Begin
    NewObjectOf := NewPSObj;
    Exit;
  End;
  If (T = 'text.stringbuilder') Then
  Begin
    R := VObjNew(tnSB);
    If NA > 0 Then
      If A[0].K = vkStr Then R.O^.Data := A[0].S;
    NewObjectOf := R;
    Exit;
  End;
  If T = 'random' Then
  Begin
    R := VObjNew(tnRandom);
    If NA > 0 Then RandSeed2 := LongWord(ToInt(A[0]));
    NewObjectOf := R;
    Exit;
  End;
  If T = 'diagnostics.stopwatch' Then
  Begin
    R := VObjNew(tnWatch);
    HSet(R.O, 'IsRunning', VBool(False));
    HSet(R.O, '_Start', VInt(0));
    NewObjectOf := R;
    Exit;
  End;
  If (T = 'net.webclient') Then
  Begin
    R := VObjNew(tnWeb);
    HSet(R.O, 'Headers', VHashNew);
    HSet(R.O, 'Encoding', MakeEncoding('UTF8'));
    NewObjectOf := R;
    Exit;
  End;
  If T = 'datetime' Then
  Begin
    If NA >= 3 Then
      NewObjectOf := VDate(DateMake(ToInt(A[0]), ToInt(A[1]), ToInt(A[2]), ArgI(A, NA, 3, 0), ArgI(A, NA, 4, 0),
        ArgI(A, NA, 5, 0), ArgI(A, NA, 6, 0)))
    Else If NA = 1 Then NewObjectOf := VDate(ToDbl(A[0]) / 864000000000.0)
    Else NewObjectOf := VDate(DayNum(1, 1, 1));
    Exit;
  End;
  If T = 'timespan' Then
  Begin
    If NA = 1 Then Ms := ToDbl(A[0]) / 10000.0
    Else If NA = 3 Then Ms := (ToDbl(A[0]) * 3600.0 + ToDbl(A[1]) * 60.0 + ToDbl(A[2])) * 1000.0
    Else If NA = 4 Then Ms := (ToDbl(A[0]) * 86400.0 + ToDbl(A[1]) * 3600.0 + ToDbl(A[2]) * 60.0 + ToDbl(A[3])) * 1000.0
    Else If NA >= 5 Then Ms := (ToDbl(A[0]) * 86400.0 + ToDbl(A[1]) * 3600.0 + ToDbl(A[2]) * 60.0 + ToDbl(A[3])) * 1000.0 + ToDbl(A[4])
    Else Ms := 0;
    NewObjectOf := VSpan(Ms);
    Exit;
  End;
  If T = 'regex' Then
  Begin
    K := 0;
    If NA > 1 Then
    Begin
      If PosI('IgnoreCase', ToStr(A[1])) > 0 Then K := K Or rxIgnoreCase;
      If PosI('Multiline', ToStr(A[1])) > 0 Then K := K Or rxMultiline;
      If PosI('Singleline', ToStr(A[1])) > 0 Then K := K Or rxSingleline;
      If IsNumV(A[1]) Then K := ToInt(A[1]) And 7;
    End;
    NewObjectOf := MakeRegexObj(ArgS(A, NA, 0), K);
    Exit;
  End;
  If T = 'uri' Then
  Begin
    NewObjectOf := MakeUriObj(ArgS(A, NA, 0));
    Exit;
  End;
  If T = 'version' Then
  Begin
    If NA = 1 Then NewObjectOf := MakeVersionObj(ArgS(A, NA, 0))
    Else If NA >= 2 Then
    Begin
      T := ArgS(A, NA, 0);
      For K := 1 To NA - 1 Do T := T + '.' + ArgS(A, NA, K);
      NewObjectOf := MakeVersionObj(T);
    End
    Else NewObjectOf := MakeVersionObj('0.0');
    Exit;
  End;
  If T = 'guid' Then
  Begin
    R := VObjNew(tnGuid);
    If NA > 0 Then R.O^.Data := LowStr(ArgS(A, NA, 0)) Else R.O^.Data := '00000000-0000-0000-0000-000000000000';
    HSet(R.O, 'Guid', VStr(R.O^.Data));
    NewObjectOf := R;
    Exit;
  End;
  If (T = 'io.fileinfo') Or (T = 'io.directoryinfo') Then
  Begin
    NewObjectOf := FileItemOf(FullPathOf(ArgS(A, NA, 0)));
    Exit;
  End;
  If (T = 'exception') Or (Pos('exception', T) > 0) Then
  Begin
    R := VObjNew(FullTypeName(T0));
    HSet(R.O, 'Message', VStr(ArgS(A, NA, 0)));
    HSet(R.O, 'InnerException', ArgV(A, NA, 1));
    NewObjectOf := R;
    Exit;
  End;
  If (T = 'text.utf8encoding') Then
  Begin
    NewObjectOf := MakeEncoding('UTF8');
    Exit;
  End;
  If (T = 'string') Then
  Begin
    If (NA >= 2) And (A[0].K = vkStr) Then NewObjectOf := VStr(RepStr(A[0].S, ToInt(A[1])))
    Else NewObjectOf := VStr(ArgS(A, NA, 0));
    Exit;
  End;
  If (T = 'collections.specialized.ordereddictionary') Then
  Begin
    R := VHashNew;
    R.O^.Flags := ofOrdered;
    NewObjectOf := R;
    Exit;
  End;
  ThrowFull('Impossible de trouver le type [' + T0 + '] : v'#130'rifiez que l''assembly qui contient ce type est charg'#130'.',
    'PSArgumentException', 'TypeNotFound', 'InvalidType');
  NewObjectOf := NullV;
End;

{ ---------- proprietes ---------- }

Function DateMember(T : Double; Const U : AnsiString; Var R : TVal) : Boolean;
Var Y, Mo, D, H, Mi, S, Ms : LongInt;
Begin
  DateMember := True;
  DateSplit(T, Y, Mo, D, H, Mi, S, Ms);
  If U = 'YEAR' Then R := VInt(Y)
  Else If U = 'MONTH' Then R := VInt(Mo)
  Else If U = 'DAY' Then R := VInt(D)
  Else If U = 'HOUR' Then R := VInt(H)
  Else If U = 'MINUTE' Then R := VInt(Mi)
  Else If U = 'SECOND' Then R := VInt(S)
  Else If U = 'MILLISECOND' Then R := VInt(Ms)
  Else If U = 'DAYOFWEEK' Then R := VStr(JourEn[DateDow(T)])
  Else If U = 'DAYOFYEAR' Then R := VInt(DayNum(Y, Mo, D) - DayNum(Y, 1, 1) + 1)
  Else If U = 'DATE' Then R := VDate(FloorD(T))
  Else If U = 'TIMEOFDAY' Then R := VSpan(RoundAway((T - FloorD(T)) * 86400000.0))
  Else If U = 'TICKS' Then R := VNum(T * 864000000000.0)
  Else If U = 'KIND' Then R := VStr('Local')
  Else If U = 'DATETIME' Then R := VStr(DateLong(T))
  Else DateMember := False;
End;

Function SpanMember(Ms : Double; Const U : AnsiString; Var R : TVal) : Boolean;
Var A : Double; Sg : LongInt;
Begin
  SpanMember := True;
  If Ms < 0 Then Sg := -1 Else Sg := 1;
  A := Abs(Ms);
  If U = 'DAYS' Then R := VInt(Sg * Trunc(A / 86400000.0))
  Else If U = 'HOURS' Then R := VInt(Sg * (Trunc(A / 3600000.0) Mod 24))
  Else If U = 'MINUTES' Then R := VInt(Sg * (Trunc(A / 60000.0) Mod 60))
  Else If U = 'SECONDS' Then R := VInt(Sg * (Trunc(A / 1000.0) Mod 60))
  Else If U = 'MILLISECONDS' Then R := VInt(Sg * (Trunc(A) Mod 1000))
  Else If U = 'TOTALDAYS' Then R := VNum(Ms / 86400000.0)
  Else If U = 'TOTALHOURS' Then R := VNum(Ms / 3600000.0)
  Else If U = 'TOTALMINUTES' Then R := VNum(Ms / 60000.0)
  Else If U = 'TOTALSECONDS' Then R := VNum(Ms / 1000.0)
  Else If U = 'TOTALMILLISECONDS' Then R := VNum(Ms)
  Else If U = 'TICKS' Then R := VNum(Ms * 10000.0)
  Else SpanMember := False;
End;

Function PropsInfo(Const V : TVal) : TVal;
Var R, P, Arr : TVal; K : LongInt;
Begin
  R := VObjNew('System.Management.Automation.PSObject');
  Arr := VArrNew;
  If (V.K = vkObj) Or (V.K = vkHash) Then
    For K := 0 To V.O^.N - 1 Do
    Begin
      If (V.K = vkObj) And (Copy(V.O^.Keys[K], 1, 1) = '_') Then Continue;
      P := VObjNew('System.Management.Automation.PSNoteProperty');
      HSet(P.O, 'Name', VStr(V.O^.Keys[K]));
      HSet(P.O, 'Value', V.O^.Items[K]);
      HSet(P.O, 'MemberType', VStr('NoteProperty'));
      HSet(P.O, 'TypeNameOfValue', VStr(TypeNameOf(V.O^.Items[K])));
      HSet(P.O, 'IsSettable', VBool(True));
      ArrAdd(Arr.O, P);
    End;
  HSet(R.O, 'Properties', Arr);
  HSet(R.O, 'TypeNames', VStr(TypeNameOf(V)));
  HSet(R.O, 'BaseObject', V);
  PropsInfo := R;
End;

Function GetMember1(Const V : TVal; Const Name, U : AnsiString; Var R : TVal) : Boolean;
Var K : LongInt; TN : AnsiString; L : TList; X : TVal; EmptyArgs : TValArr;
Begin
  GetMember1 := True;
  R := NullV;
  Case V.K Of
    vkNull : GetMember1 := False;
    vkStr :
      If U = 'LENGTH' Then R := VInt(Length(V.S))
      Else GetMember1 := False;
    vkArr :
      If (U = 'COUNT') Or (U = 'LENGTH') Or (U = 'LONGLENGTH') Then R := VInt(V.O^.N)
      Else If U = 'RANK' Then R := VInt(1)
      Else If U = 'ISFIXEDSIZE' Then R := VBool((V.O^.Flags And ofList) = 0)
      Else If U = 'ISREADONLY' Then R := VBool(False)
      Else If U = 'SYNCROOT' Then R := V
      Else
      Begin
        { enumeration des membres }
        ListInit(L);
        For K := 0 To V.O^.N - 1 Do
        Begin
          If V.O^.Items[K].K = vkNull Then Continue;
          If GetMember1(V.O^.Items[K], Name, U, X) Then ListAddEnum(L, X);
        End;
        R := ListToVal(L);
        GetMember1 := L.N > 0;
      End;
    vkHash :
      Begin
        K := HFind(V.O, Name);
        If K >= 0 Then R := V.O^.Items[K]
        Else If U = 'COUNT' Then R := VInt(V.O^.N)
        Else If U = 'KEYS' Then
        Begin
          R := VArrNew;
          For K := 0 To V.O^.N - 1 Do ArrAdd(R.O, VStr(V.O^.Keys[K]));
        End
        Else If U = 'VALUES' Then
        Begin
          R := VArrNew;
          For K := 0 To V.O^.N - 1 Do ArrAdd(R.O, V.O^.Items[K]);
        End
        Else If (U = 'ISREADONLY') Or (U = 'ISFIXEDSIZE') Then R := VBool(False)
        Else If U = 'PSOBJECT' Then R := PropsInfo(V)
        Else GetMember1 := False;
      End;
    vkObj :
      Begin
        TN := V.O^.TypeName;
        K := HFind(V.O, Name);
        If K >= 0 Then
        Begin
          R := V.O^.Items[K];
          If (R.K = vkSB) And (R.O^.Flags = 17) Then
          Begin
            ScSet(CurScope, 'this', V);
            R := InvokeSBArgs(R, EmptyArgs, 0);
          End;
          Exit;
        End;
        If U = 'PSOBJECT' Then R := PropsInfo(V)
        Else If (TN = tnSB) And (U = 'LENGTH') Then R := VInt(Length(V.O^.Data))
        Else If (TN = tnWatch) And (U = 'ELAPSED') Then R := VSpan(WatchMs(V))
        Else If (TN = tnWatch) And (U = 'ELAPSEDMILLISECONDS') Then R := VNumI(FloorD(WatchMs(V)))
        Else If (TN = tnWatch) And (U = 'ELAPSEDTICKS') Then R := VNum(WatchMs(V) * 10000.0)
        Else If (TN = tnRegex) And (U = 'OPTIONS') Then
        Begin
          If (Trunc(V.O^.Num) And rxIgnoreCase) <> 0 Then R := VStr('IgnoreCase') Else R := VStr('None');
        End
        Else If (TN = tnErr) And (U = 'MESSAGE') Then R := HGetV(HGetV(V.O, 'Exception').O, 'Message')
        Else If (Pos('Exception', TN) > 0) And (U = 'GETTYPE') Then R := VType(TN)
        Else GetMember1 := False;
      End;
    vkDate : GetMember1 := DateMember(V.D, U, R);
    vkSpan : GetMember1 := SpanMember(V.D, U, R);
    vkType :
      If U = 'NAME' Then R := VStr(ShortType(V.S))
      Else If U = 'FULLNAME' Then R := VStr(FullTypeName(V.S))
      Else If U = 'BASETYPE' Then R := VType('System.Object')
      Else GetMember1 := False;
    vkSB :
      If (U = 'AST') Or (U = 'SOURCE') Then R := VStr(V.O^.Data)
      Else GetMember1 := False;
    vkBool, vkInt, vkNum :
      GetMember1 := False;
  End;
End;

Function GetMember(Const V : TVal; Const Name : AnsiString) : TVal;
Var R : TVal;
Begin
  If Not GetMember1(V, Name, UpStr(Name), R) Then R := NullV;
  GetMember := R;
End;

Procedure SetMember(Const V : TVal; Const Name : AnsiString; Const X : TVal);
Var K : LongInt;
Begin
  Case V.K Of
    vkNull :
      ThrowFull('La propri'#130't'#130' ' + #174 + ' ' + Name + ' ' + #175 + ' est introuvable sur cet objet. V'#130'rifiez qu''elle existe et qu''elle peut '#136'tre d'#130'finie.',
        'RuntimeException', 'PropertyAssignmentException', 'InvalidOperation');
    vkHash : HSet(V.O, Name, X);
    vkObj :
      Begin
        If (V.O^.TypeName = tnSB) And SameText(Name, 'Length') Then
        Begin
          SetLength(V.O^.Data, ToInt(X));
          Exit;
        End;
        K := HFind(V.O, Name);
        If (K < 0) And ((V.O^.Flags And ofPSObj) = 0) And (V.O^.N > 0) And False Then
          ThrowFull('La propri'#130't'#130' ' + #174 + ' ' + Name + ' ' + #175 + ' est introuvable sur cet objet.',
            'RuntimeException', 'PropertyNotFound', 'InvalidOperation');
        HSet(V.O, Name, X);
      End;
    vkArr :
      Begin
        For K := 0 To V.O^.N - 1 Do
          If (V.O^.Items[K].K = vkObj) Or (V.O^.Items[K].K = vkHash) Then SetMember(V.O^.Items[K], Name, X);
      End;
  Else
    ThrowFull('La propri'#130't'#130' ' + #174 + ' ' + Name + ' ' + #175 + ' est introuvable sur cet objet de type ' +
      TypeNameOf(V) + '.', 'RuntimeException', 'PropertyNotFound', 'InvalidOperation');
  End;
End;

{ ---------- methodes des chaines ---------- }

Function CharInSet(C : Char; Const Set_ : AnsiString) : Boolean;
Begin
  If Set_ = '' Then CharInSet := IsWs(C) Else CharInSet := Pos(C, Set_) > 0;
End;

Function TrimChars(Const S, Cs : AnsiString; L, R : Boolean) : AnsiString;
Var A, B : LongInt;
Begin
  A := 1; B := Length(S);
  If L Then While (A <= B) And CharInSet(S[A], Cs) Do Inc(A);
  If R Then While (B >= A) And CharInSet(S[B], Cs) Do Dec(B);
  TrimChars := Copy(S, A, B - A + 1);
End;

Function ArgChars(Const A : TValArr; NA : LongInt) : AnsiString;
Var R : AnsiString; K, J : LongInt;
Begin
  R := '';
  For K := 0 To NA - 1 Do
    If A[K].K = vkArr Then
    Begin
      For J := 0 To A[K].O^.N - 1 Do R := R + ToStr(A[K].O^.Items[J]);
    End
    Else R := R + ToStr(A[K]);
  ArgChars := R;
End;

{ Split .NET : separateurs (caracteres ou chaines), nombre maximum, options }
Function StrSplit(Const S : AnsiString; Const A : TValArr; NA : LongInt) : TVal;
Var Seps : TStrArr; NS, K, P, Best, BestL, Mx, J : LongInt; R : TVal; RemEmpty : Boolean; Piece, Rest : AnsiString;
  Procedure AddSep(Const X : AnsiString);
  Begin
    If NS >= Length(Seps) Then SetLength(Seps, NS + 8);
    Seps[NS] := X;
    Inc(NS);
  End;
Begin
  NS := 0;
  Mx := -1;
  RemEmpty := False;
  For K := 0 To NA - 1 Do
  Begin
    If A[K].K = vkArr Then
    Begin
      For J := 0 To A[K].O^.N - 1 Do AddSep(ToStr(A[K].O^.Items[J]));
    End
    Else If (A[K].K = vkInt) Or (A[K].K = vkNum) Then Mx := ToInt(A[K])
    Else If (K > 0) And ((PosI('RemoveEmptyEntries', ToStr(A[K])) > 0) Or (PosI('TrimEntries', ToStr(A[K])) > 0)) Then
      RemEmpty := PosI('RemoveEmptyEntries', ToStr(A[K])) > 0
    Else AddSep(ToStr(A[K]));
  End;
  If NS = 0 Then
  Begin
    AddSep(' '); AddSep(#9); AddSep(#10); AddSep(#13);
  End;
  R := VArrNew;
  Rest := S;
  While True Do
  Begin
    If (Mx > 0) And (R.O^.N >= Mx - 1) Then Break;
    Best := 0; BestL := 0;
    For K := 0 To NS - 1 Do
    Begin
      If Seps[K] = '' Then Continue;
      P := Pos(Seps[K], Rest);
      If (P > 0) And ((Best = 0) Or (P < Best)) Then
      Begin
        Best := P;
        BestL := Length(Seps[K]);
      End;
    End;
    If Best = 0 Then Break;
    Piece := Copy(Rest, 1, Best - 1);
    If Not (RemEmpty And (Piece = '')) Then ArrAdd(R.O, VStr(Piece));
    Rest := Copy(Rest, Best + BestL, Length(Rest));
  End;
  If Not (RemEmpty And (Rest = '')) Then ArrAdd(R.O, VStr(Rest));
  StrSplit := R;
End;

Function StrIndexOf(Const S : AnsiString; Const A : TValArr; NA : LongInt; Last, Any : Boolean) : LongInt;
Var Sub : AnsiString; St, K, R : LongInt; CaseI : Boolean;
Begin
  Sub := ArgS(A, NA, 0);
  CaseI := False;
  St := 0;
  If (NA > 1) And IsNumV(A[1]) Then St := ToInt(A[1])
  Else If (NA > 1) And (PosI('IgnoreCase', ToStr(A[1])) > 0) Then CaseI := True;
  If (NA > 2) And (PosI('IgnoreCase', ToStr(A[2])) > 0) Then CaseI := True;
  R := -1;
  If Any Then
  Begin
    Sub := ArgChars(A, 1);
    If Last Then
    Begin
      For K := Length(S) DownTo 1 Do
        If Pos(S[K], Sub) > 0 Then Begin R := K - 1; Break; End;
    End
    Else
      For K := St + 1 To Length(S) Do
        If Pos(S[K], Sub) > 0 Then Begin R := K - 1; Break; End;
    StrIndexOf := R;
    Exit;
  End;
  If Last Then
  Begin
    If NA <= 1 Then St := Length(S) - 1;
    For K := St - Length(Sub) + 2 DownTo 1 Do
      If (CaseI And SameText(Copy(S, K, Length(Sub)), Sub)) Or (Copy(S, K, Length(Sub)) = Sub) Then
      Begin
        R := K - 1;
        Break;
      End;
  End
  Else
  Begin
    If CaseI Then K := PosFrom(UpStr(Sub), UpStr(S), St + 1) Else K := PosFrom(Sub, S, St + 1);
    If Sub = '' Then K := St + 1;
    R := K - 1;
  End;
  StrIndexOf := R;
End;

Procedure ThrowArgRange(Const Name : AnsiString);
Begin
  ThrowFull('L''index et la longueur doivent faire r'#130'f'#130'rence '#133' un emplacement situ'#130' dans la cha'#140'ne. (Param'#138'tre : ' + Name + ')',
    'ArgumentOutOfRangeException', 'ArgumentOutOfRangeException', 'NotSpecified');
End;

Function StrMethod(Const V : TVal; Const U : AnsiString; Const A : TValArr; NA : LongInt; Var R : TVal) : Boolean;
Var S, T, X : AnsiString; K, I, N : LongInt;
Begin
  StrMethod := True;
  S := V.S;
  If U = 'TOUPPER' Then R := VStr(UpStr(S))
  Else If U = 'TOLOWER' Then R := VStr(LowStr(S))
  Else If U = 'TOUPPERINVARIANT' Then R := VStr(UpStr(S))
  Else If U = 'TOLOWERINVARIANT' Then R := VStr(LowStr(S))
  Else If U = 'TRIM' Then R := VStr(TrimChars(S, ArgChars(A, NA), True, True))
  Else If U = 'TRIMSTART' Then R := VStr(TrimChars(S, ArgChars(A, NA), True, False))
  Else If U = 'TRIMEND' Then R := VStr(TrimChars(S, ArgChars(A, NA), False, True))
  Else If U = 'SUBSTRING' Then
  Begin
    NeedArgs(NA, 1, 'Substring');
    I := ToInt(A[0]);
    If (I < 0) Or (I > Length(S)) Then ThrowArgRange('startIndex');
    If NA > 1 Then
    Begin
      N := ToInt(A[1]);
      If (N < 0) Or (I + N > Length(S)) Then ThrowArgRange('length');
      R := VStr(Copy(S, I + 1, N));
    End
    Else R := VStr(Copy(S, I + 1, Length(S)));
  End
  Else If U = 'INDEXOF' Then R := VInt(StrIndexOf(S, A, NA, False, False))
  Else If U = 'LASTINDEXOF' Then R := VInt(StrIndexOf(S, A, NA, True, False))
  Else If U = 'INDEXOFANY' Then R := VInt(StrIndexOf(S, A, NA, False, True))
  Else If U = 'LASTINDEXOFANY' Then R := VInt(StrIndexOf(S, A, NA, True, True))
  Else If U = 'CONTAINS' Then
  Begin
    If (NA > 1) And (PosI('IgnoreCase', ToStr(A[1])) > 0) Then R := VBool(PosI(ArgS(A, NA, 0), S) > 0)
    Else R := VBool(Pos(ArgS(A, NA, 0), S) > 0);
  End
  Else If U = 'STARTSWITH' Then
  Begin
    T := ArgS(A, NA, 0);
    If (NA > 1) And ((PosI('IgnoreCase', ToStr(A[1])) > 0) Or (A[1].K = vkBool) And (A[1].I <> 0)) Then
      R := VBool(StartsI(S, T))
    Else R := VBool(Copy(S, 1, Length(T)) = T);
  End
  Else If U = 'ENDSWITH' Then
  Begin
    T := ArgS(A, NA, 0);
    If (NA > 1) And ((PosI('IgnoreCase', ToStr(A[1])) > 0) Or (A[1].K = vkBool) And (A[1].I <> 0)) Then
      R := VBool(EndsI(S, T))
    Else R := VBool((Length(T) <= Length(S)) And (Copy(S, Length(S) - Length(T) + 1, Length(T)) = T));
  End
  Else If U = 'REPLACE' Then
  Begin
    NeedArgs(NA, 2, 'Replace');
    T := ToStr(A[0]);
    If T = '' Then
      ThrowFull('La cha'#140'ne ne peut pas '#136'tre de longueur nulle. (Param'#138'tre : oldValue)', 'ArgumentException',
        'ArgumentException', 'NotSpecified');
    R := VStr(ReplaceAll(S, T, ToStr(A[1]), (NA > 2) And (PosI('IgnoreCase', ToStr(A[2])) > 0)));
  End
  Else If U = 'SPLIT' Then R := StrSplit(S, A, NA)
  Else If U = 'PADLEFT' Then
  Begin
    N := ArgI(A, NA, 0, 0);
    X := ArgS(A, NA, 1);
    If X = '' Then X := ' ';
    T := S;
    While Length(T) < N Do T := X[1] + T;
    R := VStr(T);
  End
  Else If U = 'PADRIGHT' Then
  Begin
    N := ArgI(A, NA, 0, 0);
    X := ArgS(A, NA, 1);
    If X = '' Then X := ' ';
    T := S;
    While Length(T) < N Do T := T + X[1];
    R := VStr(T);
  End
  Else If U = 'INSERT' Then
  Begin
    I := ArgI(A, NA, 0, 0);
    If (I < 0) Or (I > Length(S)) Then ThrowArgRange('startIndex');
    R := VStr(Copy(S, 1, I) + ArgS(A, NA, 1) + Copy(S, I + 1, Length(S)));
  End
  Else If U = 'REMOVE' Then
  Begin
    I := ArgI(A, NA, 0, 0);
    If (I < 0) Or (I > Length(S)) Then ThrowArgRange('startIndex');
    If NA > 1 Then N := ToInt(A[1]) Else N := Length(S) - I;
    R := VStr(Copy(S, 1, I) + Copy(S, I + N + 1, Length(S)));
  End
  Else If U = 'TOCHARARRAY' Then
  Begin
    R := VArrNew;
    For K := 1 To Length(S) Do ArrAdd(R.O, VChar(S[K]));
  End
  Else If (U = 'CHARS') Or (U = 'GET_CHARS') Then
  Begin
    I := ArgI(A, NA, 0, 0);
    If (I < 0) Or (I >= Length(S)) Then ThrowArgRange('index');
    R := VChar(S[I + 1]);
  End
  Else If U = 'COMPARETO' Then R := VInt(CompareText(S, ArgS(A, NA, 0)))
  Else If U = 'EQUALS' Then
  Begin
    If (NA > 1) And (PosI('IgnoreCase', ToStr(A[1])) > 0) Then R := VBool(SameText(S, ArgS(A, NA, 0)))
    Else R := VBool(S = ArgS(A, NA, 0));
  End
  Else If U = 'NORMALIZE' Then R := VStr(S)
  Else If U = 'ISNORMALIZED' Then R := VBool(True)
  Else If U = 'GETENUMERATOR' Then
  Begin
    R := VArrNew;
    For K := 1 To Length(S) Do ArrAdd(R.O, VChar(S[K]));
  End
  Else If U = 'CLONE' Then R := V
  Else StrMethod := False;
End;

{ ---------- methodes des tableaux et listes ---------- }

Procedure ThrowFixed;
Begin
  ThrowFull('L''appel de la m'#130'thode a '#130'chou'#130' : la collection est de taille fixe (tableau). Utilisez [System.Collections.ArrayList] ou +=.',
    'MethodInvocationException', 'NotSupportedException', 'NotSpecified');
End;

Function ArrMethod(Const V : TVal; Const U : AnsiString; Const A : TValArr; NA : LongInt; Var R : TVal) : Boolean;
Var O : PObj; K, J, I, Mode, Lim : LongInt; X, Y : TVal; IsList : Boolean; L : TList; Ms : AnsiString;
Begin
  ArrMethod := True;
  O := V.O;
  IsList := (O^.Flags And ofList) <> 0;
  R := NullV;
  If U = 'CONTAINS' Then R := VBool(ContainsV(V, ArgV(A, NA, 0), True))
  Else If U = 'INDEXOF' Then
  Begin
    R := VInt(-1);
    For K := 0 To O^.N - 1 Do
      If EqVals(O^.Items[K], ArgV(A, NA, 0), True) Then
      Begin
        R := VInt(K);
        Break;
      End;
  End
  Else If U = 'LASTINDEXOF' Then
  Begin
    R := VInt(-1);
    For K := O^.N - 1 DownTo 0 Do
      If EqVals(O^.Items[K], ArgV(A, NA, 0), True) Then
      Begin
        R := VInt(K);
        Break;
      End;
  End
  Else If (U = 'ADD') Or (U = 'ENQUEUE') Or (U = 'PUSH') Then
  Begin
    If Not IsList Then ThrowFixed;
    ArrAdd(O, ArgV(A, NA, 0));
    If ((O^.Flags And ofGeneric) = 0) And (U = 'ADD') Then R := VInt(O^.N - 1);
  End
  Else If U = 'ADDRANGE' Then
  Begin
    If Not IsList Then ThrowFixed;
    X := ArgV(A, NA, 0);
    If X.K = vkArr Then
    Begin
      For K := 0 To X.O^.N - 1 Do ArrAdd(O, X.O^.Items[K]);
    End
    Else ArrAdd(O, X);
  End
  Else If U = 'REMOVE' Then
  Begin
    If Not IsList Then ThrowFixed;
    R := VBool(False);
    For K := 0 To O^.N - 1 Do
      If EqVals(O^.Items[K], ArgV(A, NA, 0), True) Then
      Begin
        ArrDel(O, K);
        If (O^.Flags And ofGeneric) <> 0 Then R := VBool(True);
        Break;
      End;
  End
  Else If U = 'REMOVEAT' Then
  Begin
    If Not IsList Then ThrowFixed;
    I := ArgI(A, NA, 0, 0);
    If (I < 0) Or (I >= O^.N) Then ThrowArgRange('index');
    ArrDel(O, I);
  End
  Else If U = 'REMOVERANGE' Then
  Begin
    If Not IsList Then ThrowFixed;
    I := ArgI(A, NA, 0, 0);
    For K := 1 To ArgI(A, NA, 1, 0) Do If I < O^.N Then ArrDel(O, I);
  End
  Else If U = 'REMOVEALL' Then
  Begin
    If Not IsList Then ThrowFixed;
    J := 0;
    K := 0;
    While K < O^.N Do
      If ToBool(SBInvokeItem(ArgV(A, NA, 0), O^.Items[K], True)) Then
      Begin
        ArrDel(O, K);
        Inc(J);
      End
      Else Inc(K);
    R := VInt(J);
  End
  Else If U = 'INSERT' Then
  Begin
    If Not IsList Then ThrowFixed;
    I := ArgI(A, NA, 0, 0);
    If (I < 0) Or (I > O^.N) Then ThrowArgRange('index');
    ArrIns(O, I, ArgV(A, NA, 1));
  End
  Else If U = 'CLEAR' Then
  Begin
    If IsList Then
    Begin
      O^.N := 0;
      SetLength(O^.Items, 0);
    End
    Else
      For K := 0 To O^.N - 1 Do O^.Items[K] := NullV;
  End
  Else If (U = 'DEQUEUE') Then
  Begin
    If O^.N = 0 Then ThrowFull('La file d''attente est vide.', 'InvalidOperationException', 'EmptyQueue', 'InvalidOperation');
    R := O^.Items[0];
    ArrDel(O, 0);
  End
  Else If (U = 'POP') Then
  Begin
    If O^.N = 0 Then ThrowFull('La pile est vide.', 'InvalidOperationException', 'EmptyStack', 'InvalidOperation');
    R := O^.Items[O^.N - 1];
    ArrDel(O, O^.N - 1);
  End
  Else If (U = 'PEEK') Then
  Begin
    If O^.N > 0 Then R := O^.Items[O^.N - 1];
  End
  Else If U = 'REVERSE' Then
  Begin
    For K := 0 To O^.N Div 2 - 1 Do
    Begin
      X := O^.Items[K];
      O^.Items[K] := O^.Items[O^.N - 1 - K];
      O^.Items[O^.N - 1 - K] := X;
    End;
  End
  Else If U = 'SORT' Then
  Begin
    { tri par insertion (listes) }
    For K := 1 To O^.N - 1 Do
    Begin
      X := O^.Items[K];
      J := K - 1;
      While (J >= 0) And (CmpVals(O^.Items[J], X, False) > 0) Do
      Begin
        O^.Items[J + 1] := O^.Items[J];
        Dec(J);
      End;
      O^.Items[J + 1] := X;
    End;
  End
  Else If (U = 'TOARRAY') Or (U = 'CLONE') Then
  Begin
    R := VArrNew;
    For K := 0 To O^.N - 1 Do ArrAdd(R.O, O^.Items[K]);
  End
  Else If U = 'GETVALUE' Then
  Begin
    I := ArgI(A, NA, 0, 0);
    If (I >= 0) And (I < O^.N) Then R := O^.Items[I];
  End
  Else If U = 'SETVALUE' Then
  Begin
    I := ArgI(A, NA, 1, 0);
    If (I >= 0) And (I < O^.N) Then O^.Items[I] := ArgV(A, NA, 0);
  End
  Else If U = 'GETRANGE' Then
  Begin
    R := VArrNew;
    I := ArgI(A, NA, 0, 0);
    For K := I To I + ArgI(A, NA, 1, 0) - 1 Do If (K >= 0) And (K < O^.N) Then ArrAdd(R.O, O^.Items[K]);
  End
  Else If U = 'FOREACH' Then
  Begin
    ListInit(L);
    X := ArgV(A, NA, 0);
    For K := 0 To O^.N - 1 Do
    Begin
      If X.K = vkSB Then ListAddEnum(L, SBInvokeItem(X, O^.Items[K], True))
      Else ListAddEnum(L, GetMember(O^.Items[K], ToStr(X)));
    End;
    R := ListToArr(L);
  End
  Else If U = 'WHERE' Then
  Begin
    ListInit(L);
    X := ArgV(A, NA, 0);
    Ms := UpStr(ArgS(A, NA, 1));
    Lim := ArgI(A, NA, 2, 0);
    Mode := 0;
    If Ms = 'FIRST' Then Mode := 1
    Else If Ms = 'LAST' Then Mode := 2
    Else If Ms = 'SKIPUNTIL' Then Mode := 3
    Else If Ms = 'UNTIL' Then Mode := 4
    Else If Ms = 'SPLIT' Then Mode := 5;
    If (Mode = 1) And (Lim = 0) Then Lim := 1;
    If Mode = 2 Then
    Begin
      If Lim = 0 Then Lim := 1;
      For K := 0 To O^.N - 1 Do
        If ToBool(SBInvokeItem(X, O^.Items[K], True)) Then ListAdd(L, O^.Items[K]);
      While L.N > Lim Do
      Begin
        For J := 0 To L.N - 2 Do L.A[J] := L.A[J + 1];
        Dec(L.N);
      End;
    End
    Else
    Begin
      J := 0;
      For K := 0 To O^.N - 1 Do
      Begin
        Y := SBInvokeItem(X, O^.Items[K], True);
        Case Mode Of
          3 : If (J > 0) Or ToBool(Y) Then Begin ListAdd(L, O^.Items[K]); J := 1; End;
          4 : If ToBool(Y) Then Break Else ListAdd(L, O^.Items[K]);
        Else
          If ToBool(Y) Then
          Begin
            ListAdd(L, O^.Items[K]);
            If (Lim > 0) And (L.N >= Lim) Then Break;
          End;
        End;
      End;
    End;
    R := ListToArr(L);
  End
  Else If U = 'GETENUMERATOR' Then R := V
  Else If U = 'COPYTO' Then
  Begin
    X := ArgV(A, NA, 0);
    I := ArgI(A, NA, 1, 0);
    If X.K = vkArr Then
      For K := 0 To O^.N - 1 Do
        If I + K < X.O^.N Then X.O^.Items[I + K] := O^.Items[K];
  End
  Else If (U = 'EQUALS') Then R := VBool((ArgV(A, NA, 0).K = vkArr) And (ArgV(A, NA, 0).O = O))
  Else ArrMethod := False;
End;

{ ---------- methodes des tables de hachage ---------- }

Function HashMethod(Const V : TVal; Const U : AnsiString; Const A : TValArr; NA : LongInt; Var R : TVal) : Boolean;
Var O : PObj; K : LongInt; Key : AnsiString;
Begin
  HashMethod := True;
  O := V.O;
  R := NullV;
  If U = 'ADD' Then
  Begin
    NeedArgs(NA, 2, 'Add');
    Key := ToStr(A[0]);
    If HFind(O, Key) >= 0 Then
      ThrowFull('L''appel de ' + #174 + ' Add ' + #175 + ' avec ' + #174 + ' 2 ' + #175 + ' argument(s) : l'''#130'l'#130'ment a d'#130'j'#133' '#130't'#130' ajout'#130'. Cl'#130' dans le dictionnaire : ' +
        #174 + ' ' + Key + ' ' + #175 + '.', 'MethodInvocationException', 'ArgumentException', 'NotSpecified');
    HSet(O, Key, A[1]);
  End
  Else If U = 'REMOVE' Then HDel(O, ArgS(A, NA, 0))
  Else If (U = 'CONTAINSKEY') Or (U = 'CONTAINS') Then R := VBool(HFind(O, ArgS(A, NA, 0)) >= 0)
  Else If U = 'CONTAINSVALUE' Then
  Begin
    R := VBool(False);
    For K := 0 To O^.N - 1 Do
      If EqVals(O^.Items[K], ArgV(A, NA, 0), True) Then R := VBool(True);
  End
  Else If U = 'CLEAR' Then HClear(O)
  Else If U = 'CLONE' Then
  Begin
    R := VHashNew;
    R.O^.Flags := O^.Flags;
    For K := 0 To O^.N - 1 Do HSet(R.O, O^.Keys[K], O^.Items[K]);
  End
  Else If U = 'GETENUMERATOR' Then
  Begin
    R := VArrNew;
    For K := 0 To O^.N - 1 Do ArrAdd(R.O, MakeKV(O^.Keys[K], O^.Items[K]));
  End
  Else If (U = 'ITEM') Or (U = 'GET_ITEM') Then R := HGetV(O, ArgS(A, NA, 0))
  Else If U = 'TRYGETVALUE' Then R := VBool(HFind(O, ArgS(A, NA, 0)) >= 0)
  Else If U = 'INSERT' Then HSet(O, ArgS(A, NA, 1), ArgV(A, NA, 2))
  Else HashMethod := False;
End;

{ ---------- methodes des dates et durees ---------- }

Function AddMonths(T : Double; N : LongInt) : Double;
Var Y, Mo, D, H, Mi, S, Ms, M0 : LongInt;
Begin
  DateSplit(T, Y, Mo, D, H, Mi, S, Ms);
  M0 := (Y * 12 + Mo - 1) + N;
  Y := M0 Div 12;
  Mo := M0 Mod 12 + 1;
  If D > DaysInMonth(Y, Mo) Then D := DaysInMonth(Y, Mo);
  AddMonths := DateMake(Y, Mo, D, H, Mi, S, Ms);
End;

Function DateMethod(Const V : TVal; Const U : AnsiString; Const A : TValArr; NA : LongInt; Var R : TVal) : Boolean;
Var T : Double; X : TVal;
Begin
  DateMethod := True;
  T := V.D;
  If U = 'ADDDAYS' Then R := VDate(T + ArgD(A, NA, 0, 0))
  Else If U = 'ADDHOURS' Then R := VDate(T + ArgD(A, NA, 0, 0) / 24.0)
  Else If U = 'ADDMINUTES' Then R := VDate(T + ArgD(A, NA, 0, 0) / 1440.0)
  Else If U = 'ADDSECONDS' Then R := VDate(T + ArgD(A, NA, 0, 0) / 86400.0)
  Else If U = 'ADDMILLISECONDS' Then R := VDate(T + ArgD(A, NA, 0, 0) / 86400000.0)
  Else If U = 'ADDTICKS' Then R := VDate(T + ArgD(A, NA, 0, 0) / 864000000000.0)
  Else If U = 'ADDMONTHS' Then R := VDate(AddMonths(T, ArgI(A, NA, 0, 0)))
  Else If U = 'ADDYEARS' Then R := VDate(AddMonths(T, ArgI(A, NA, 0, 0) * 12))
  Else If U = 'ADD' Then R := OpAddV(V, ArgV(A, NA, 0))
  Else If U = 'SUBTRACT' Then R := OpSubV(V, ArgV(A, NA, 0))
  Else If U = 'TOSHORTDATESTRING' Then R := VStr(DateFmt(T, 'd'))
  Else If U = 'TOLONGDATESTRING' Then R := VStr(DateFmt(T, 'D'))
  Else If U = 'TOSHORTTIMESTRING' Then R := VStr(DateFmt(T, 't'))
  Else If U = 'TOLONGTIMESTRING' Then R := VStr(DateFmt(T, 'T'))
  Else If (U = 'TOUNIVERSALTIME') Or (U = 'TOLOCALTIME') Then R := V
  Else If U = 'ISDAYLIGHTSAVINGTIME' Then R := VBool(False)
  Else If U = 'TOFILETIME' Then R := VNum((T - DayNum(1601, 1, 1)) * 864000000000.0)
  Else If U = 'TOOADATE' Then R := VNum(T - DayNum(1899, 12, 30))
  Else If U = 'COMPARETO' Then
  Begin
    X := ArgV(A, NA, 0);
    R := VInt(CmpVals(V, X, False));
  End
  Else If U = 'EQUALS' Then R := VBool(EqVals(V, ArgV(A, NA, 0), False))
  Else DateMethod := False;
End;

{ ---------- methodes des objets ---------- }

Function ObjMethod(Const V : TVal; Const U : AnsiString; Const A : TValArr; NA : LongInt; Var R : TVal) : Boolean;
Var O : PObj; TN, S, Body : AnsiString; Rx : PRegex; K, St, P : LongInt; X : TVal; L : TList; Ok : Boolean;
    Seps0 : TStrArr; Sh : TValArr;
Begin
  ObjMethod := True;
  O := V.O;
  TN := O^.TypeName;
  R := NullV;
  If TN = tnSB Then
  Begin
    If U = 'APPEND' Then
    Begin
      O^.Data := O^.Data + ArgS(A, NA, 0);
      R := V;
    End
    Else If U = 'APPENDLINE' Then
    Begin
      O^.Data := O^.Data + ArgS(A, NA, 0) + #13#10;
      R := V;
    End
    Else If U = 'APPENDFORMAT' Then
    Begin
      SetLength(Sh, NA + 1);
      For K := 1 To NA - 1 Do Sh[K - 1] := A[K];
      O^.Data := O^.Data + FormatComposite(ArgS(A, NA, 0), Sh, NA - 1);
      R := V;
    End
    Else If U = 'INSERT' Then
    Begin
      K := ArgI(A, NA, 0, 0);
      O^.Data := Copy(O^.Data, 1, K) + ArgS(A, NA, 1) + Copy(O^.Data, K + 1, Length(O^.Data));
      R := V;
    End
    Else If U = 'REMOVE' Then
    Begin
      K := ArgI(A, NA, 0, 0);
      Delete(O^.Data, K + 1, ArgI(A, NA, 1, 0));
      R := V;
    End
    Else If U = 'REPLACE' Then
    Begin
      O^.Data := ReplaceAll(O^.Data, ArgS(A, NA, 0), ArgS(A, NA, 1), False);
      R := V;
    End
    Else If U = 'CLEAR' Then
    Begin
      O^.Data := '';
      R := V;
    End
    Else If U = 'TOSTRING' Then
    Begin
      If NA >= 2 Then R := VStr(Copy(O^.Data, ArgI(A, NA, 0, 0) + 1, ArgI(A, NA, 1, 0)))
      Else R := VStr(O^.Data);
    End
    Else ObjMethod := False;
    Exit;
  End;
  If TN = tnRegex Then
  Begin
    Rx := RxCompile(O^.Data, Trunc(O^.Num));
    S := ArgS(A, NA, 0);
    St := ArgI(A, NA, 1, 0) + 1;
    If U = 'ISMATCH' Then R := VBool(RxSearch(Rx, S, St))
    Else If U = 'MATCH' Then
    Begin
      If RxSearch(Rx, S, St) Then R := MatchObjOf(Rx, S) Else R := FailedMatch;
    End
    Else If U = 'MATCHES' Then R := AllMatches(Rx, S)
    Else If U = 'REPLACE' Then
    Begin
      X := ArgV(A, NA, 1);
      If X.K = vkSB Then R := VStr(RxReplaceAll(Rx, S, '', X, -1))
      Else R := VStr(RxReplaceAll(Rx, S, ToStr(X), NullV, ArgI(A, NA, 2, -1)));
    End
    Else If U = 'SPLIT' Then
    Begin
      ListInit(L);
      RxSplitStr(Rx, S, ArgI(A, NA, 1, 0), L);
      R := ListToArr(L);
    End
    Else If U = 'GETGROUPNAMES' Then
    Begin
      R := VArrNew;
      For K := 0 To Rx^.NGroups Do
        If (K < Length(Rx^.GNames)) And (K > 0) And (Rx^.GNames[K] <> '') Then ArrAdd(R.O, VStr(Rx^.GNames[K]))
        Else ArrAdd(R.O, VStr(IStr(K)));
    End
    Else ObjMethod := False;
    Exit;
  End;
  If TN = tnMatch Then
  Begin
    If U = 'NEXTMATCH' Then R := FailedMatch
    Else If U = 'RESULT' Then R := VStr(ArgS(A, NA, 0))
    Else ObjMethod := False;
    Exit;
  End;
  If TN = tnRandom Then
  Begin
    If U = 'NEXT' Then
    Begin
      If NA = 0 Then R := VInt(Trunc(RandNext * 2147483647.0))
      Else If NA = 1 Then R := VInt(Trunc(RandNext * ToInt(A[0])))
      Else R := VInt(ToInt(A[0]) + Trunc(RandNext * (ToInt(A[1]) - ToInt(A[0]))));
    End
    Else If U = 'NEXTDOUBLE' Then R := VNum(RandNext)
    Else ObjMethod := False;
    Exit;
  End;
  If TN = tnWatch Then
  Begin
    If U = 'START' Then
    Begin
      If Not ToBool(HGetV(O, 'IsRunning')) Then
      Begin
        HSet(O, '_Start', VInt(PlatTicks));
        HSet(O, 'IsRunning', VBool(True));
      End;
    End
    Else If U = 'STOP' Then
    Begin
      O^.Num := WatchMs(V);
      HSet(O, 'IsRunning', VBool(False));
    End
    Else If U = 'RESET' Then
    Begin
      O^.Num := 0;
      HSet(O, 'IsRunning', VBool(False));
    End
    Else If U = 'RESTART' Then
    Begin
      O^.Num := 0;
      HSet(O, '_Start', VInt(PlatTicks));
      HSet(O, 'IsRunning', VBool(True));
    End
    Else ObjMethod := False;
    Exit;
  End;
  If TN = tnWeb Then
  Begin
    S := ArgS(A, NA, 0);
    If (U = 'DOWNLOADSTRING') Or (U = 'DOWNLOADFILE') Or (U = 'DOWNLOADDATA') Then
    Begin
      Ok := HttpSimple('GET', S, '', '', Body, K);
      If Not Ok Or (K >= 400) Then
        ThrowFull('Exception lors de l''appel de ' + #174 + ' ' + U + ' ' + #175 + ' : ' + #174 + ' Le serveur distant a retourn'#130' une erreur : (' + IStr(K) + '). ' + #175,
          'WebException', 'WebException', 'NotSpecified');
      If U = 'DOWNLOADFILE' Then
      Begin
        If Not WriteFileStr(FullPathOf(ArgS(A, NA, 1)), Body, False) Then
          ThrowFull('Impossible d'''#130'crire le fichier ' + ArgS(A, NA, 1) + '.', 'IOException', 'IOException', 'WriteError');
      End
      Else If U = 'DOWNLOADDATA' Then R := BytesOf(Body)
      Else R := VStr(TextIn(Body));
    End
    Else If U = 'UPLOADSTRING' Then
    Begin
      If NA >= 3 Then Ok := HttpSimple(UpStr(ArgS(A, NA, 1)), S, ArgS(A, NA, 2), 'application/x-www-form-urlencoded', Body, K)
      Else Ok := HttpSimple('POST', S, ArgS(A, NA, 1), 'application/x-www-form-urlencoded', Body, K);
      If Not Ok Or (K >= 400) Then
        ThrowFull('Le serveur distant a retourn'#130' une erreur : (' + IStr(K) + ').', 'WebException', 'WebException', 'NotSpecified');
      R := VStr(TextIn(Body));
    End
    Else If U = 'DISPOSE' Then
    Else ObjMethod := False;
    Exit;
  End;
  If TN = tnEnc Then
  Begin
    If U = 'GETBYTES' Then
    Begin
      S := ArgS(A, NA, 0);
      If ArgV(A, NA, 0).K = vkArr Then S := StrOfBytes(ArgV(A, NA, 0));
      If (O^.Data = 'UTF8') Or (O^.Data = 'UTF-8') Then S := Cp850ToUtf8(S)
      Else If (O^.Data = 'UNICODE') Then
      Begin
        Body := Cp850ToUtf8(S);
        S := '';
        For K := 1 To Length(Body) Do S := S + Body[K] + #0;
      End;
      R := BytesOf(S);
    End
    Else If U = 'GETSTRING' Then
    Begin
      S := StrOfBytes(ArgV(A, NA, 0));
      If (O^.Data = 'UTF8') Or (O^.Data = 'UTF-8') Then S := Utf8ToCp850(S)
      Else If O^.Data = 'UNICODE' Then
      Begin
        Body := '';
        P := 1;
        While P < Length(S) Do
        Begin
          Body := Body + S[P];
          P := P + 2;
        End;
        S := Body;
      End;
      R := VStr(S);
    End
    Else If U = 'GETBYTECOUNT' Then R := VInt(Length(Cp850ToUtf8(ArgS(A, NA, 0))))
    Else ObjMethod := False;
    Exit;
  End;
  If (TN = tnVersion) And (U = 'COMPARETO') Then
  Begin
    X := ArgV(A, NA, 0);
    If Not IsType(X, tnVersion) Then X := MakeVersionObj(ToStr(X));
    R := VInt(CmpVersion(V, X));
    Exit;
  End;
  If (TN = tnFile) Or (TN = tnDir) Then
  Begin
    S := ToStr(HGetV(O, 'FullName'));
    If U = 'DELETE' Then
    Begin
      If Not DeletePath(S, (NA > 0) And ToBool(A[0])) Then
        ThrowFull('Impossible de supprimer ' + S + '.', 'IOException', 'IOException', 'WriteError');
    End
    Else If U = 'COPYTO' Then
    Begin
      If Not CopyFileP(S, FullPathOf(ArgS(A, NA, 0))) Then
        ThrowFull('Impossible de copier ' + S + '.', 'IOException', 'IOException', 'WriteError');
      R := FileItemOf(FullPathOf(ArgS(A, NA, 0)));
    End
    Else If U = 'MOVETO' Then
    Begin
{$IFDEF OS2PC}
      SetZ(S);
      Body := FullPathOf(ArgS(A, NA, 0)) + #0;
      If KMoveFile(LongInt(@ZBuf), LongInt(@Body[1])) = 0 Then
        ThrowFull('Impossible de d'#130'placer ' + S + '.', 'IOException', 'IOException', 'WriteError');
{$ELSE}
      If fpRename(S, FullPathOf(ArgS(A, NA, 0))) <> 0 Then
        ThrowFull('Impossible de d'#130'placer ' + S + '.', 'IOException', 'IOException', 'WriteError');
{$ENDIF}
    End
    Else If (U = 'GETFILES') Or (U = 'GETDIRECTORIES') Or (U = 'ENUMERATEFILES') Or (U = 'GETFILESYSTEMINFOS') Then
    Begin
      Body := ArgS(A, NA, 0);
      If Body = '' Then Body := '*';
      R := VArrNew;
      Begin
        St := 0;
        SetLength(Seps0, 0);
        ListDir(S, Body, (U <> 'GETDIRECTORIES'), (U = 'GETDIRECTORIES') Or (U = 'GETFILESYSTEMINFOS'), Seps0, St);
        For K := 0 To St - 1 Do ArrAdd(R.O, FileItemOf(JoinPath(S, Seps0[K])));
      End;
    End
    Else If U = 'CREATE' Then
    Begin
      If Not CreateDirs(S) Then
        ThrowFull('Impossible de cr'#130'er ' + S + '.', 'IOException', 'IOException', 'WriteError');
    End
    Else If U = 'REFRESH' Then
    Else ObjMethod := False;
    Exit;
  End;
  If (TN = tnProc) And ((U = 'KILL') Or (U = 'CLOSEMAINWINDOW')) Then
  Begin
    R := VBool(PlatKill(ToInt(HGetV(O, 'Id'))));
    Exit;
  End;
  If (TN = tnProc) And (U = 'WAITFOREXIT') Then Exit;
  ObjMethod := False;
End;

{ ---------- appel de methode (toutes valeurs) ---------- }

Function GetHashOf(Const V : TVal) : LongInt;
Var S : AnsiString;
Begin
  If V.O <> Nil Then GetHashOf := LongInt(V.O) And $7FFFFFFF
  Else
  Begin
    S := ToStr(V);
    GetHashOf := HashKey(S) And $7FFFFFFF;
  End;
End;

Function CallMethod(Const V : TVal; Const Name : AnsiString; Const A : TValArr; NA : LongInt) : TVal;
Var U : AnsiString; R, X : TVal; K : LongInt; L : TList; Ok : Boolean;
Begin
  U := UpStr(Name);
  R := NullV;
  If V.K = vkNull Then ThrowNullMethod(Name);
  { methode de script ajoutee par Add-Member }
  If (V.K = vkObj) Or (V.K = vkHash) Then
  Begin
    K := HFind(V.O, Name);
    If (K >= 0) And (V.O^.Items[K].K = vkSB) And ((V.K = vkObj) Or (V.O^.Items[K].O^.Flags = 16)) Then
    Begin
      ScSet(CurScope, 'this', V);
      CallMethod := InvokeSBArgs(V.O^.Items[K], A, NA);
      Exit;
    End;
  End;
  If U = 'GETTYPE' Then
  Begin
    CallMethod := VType(TypeNameOf(V));
    Exit;
  End;
  If U = 'TOSTRING' Then
  Begin
    Case V.K Of
      vkArr, vkHash : CallMethod := VStr(TypeNameOf(V));
      vkInt, vkNum, vkDate, vkSpan :
        If NA > 0 Then CallMethod := VStr(FormatValue(V, ToStr(A[0]))) Else CallMethod := VStr(ToStr(V));
      vkObj :
        If (V.O^.TypeName = tnSB) And (NA >= 2) Then CallMethod := VStr(Copy(V.O^.Data, ToInt(A[0]) + 1, ToInt(A[1])))
        Else CallMethod := VStr(ToStr(V));
    Else
      CallMethod := VStr(ToStr(V));
    End;
    Exit;
  End;
  If U = 'GETHASHCODE' Then
  Begin
    CallMethod := VInt(GetHashOf(V));
    Exit;
  End;
  Ok := False;
  Case V.K Of
    vkStr : Ok := StrMethod(V, U, A, NA, R);
    vkArr :
      Begin
        Ok := ArrMethod(V, U, A, NA, R);
        If Not Ok Then
        Begin
          { enumeration de la methode sur les elements }
          ListInit(L);
          For K := 0 To V.O^.N - 1 Do
            If V.O^.Items[K].K <> vkNull Then ListAddEnum(L, CallMethod(V.O^.Items[K], Name, A, NA));
          R := ListToVal(L);
          Ok := True;
        End;
      End;
    vkHash : Ok := HashMethod(V, U, A, NA, R);
    vkDate :
      Begin
        Ok := DateMethod(V, U, A, NA, R);
        If (Not Ok) And (U = 'TOUNIXTIMESECONDS') Then
        Begin
          R := VNumI(FloorD((V.D - DayNum(1970, 1, 1)) * 86400.0 + 0.0000001));
          Ok := True;
        End;
        If (Not Ok) And (U = 'TOUNIXTIMEMILLISECONDS') Then
        Begin
          R := VNum(FloorD((V.D - DayNum(1970, 1, 1)) * 86400000.0 + 0.5));
          Ok := True;
        End;
      End;
    vkSpan :
      Begin
        Ok := True;
        If U = 'ADD' Then R := OpAddV(V, ArgV(A, NA, 0))
        Else If U = 'SUBTRACT' Then R := OpSubV(V, ArgV(A, NA, 0))
        Else If U = 'NEGATE' Then R := VSpan(-V.D)
        Else If U = 'DURATION' Then R := VSpan(Abs(V.D))
        Else If U = 'COMPARETO' Then R := VInt(CmpVals(V, ArgV(A, NA, 0), False))
        Else If U = 'EQUALS' Then R := VBool(EqVals(V, ArgV(A, NA, 0), False))
        Else Ok := False;
      End;
    vkInt, vkNum, vkBool :
      Begin
        Ok := True;
        If U = 'COMPARETO' Then R := VInt(CmpVals(V, ArgV(A, NA, 0), False))
        Else If U = 'EQUALS' Then R := VBool(EqVals(V, ArgV(A, NA, 0), False) And (V.K = ArgV(A, NA, 0).K))
        Else Ok := False;
      End;
    vkSB :
      Begin
        Ok := True;
        If (U = 'INVOKE') Or (U = 'INVOKERETURNASIS') Then R := InvokeSBArgs(V, A, NA)
        Else If U = 'GETNEWCLOSURE' Then R := V
        Else Ok := False;
      End;
    vkObj : Ok := ObjMethod(V, U, A, NA, R);
    vkType :
      Begin
        Ok := True;
        If U = 'ISASSIGNABLEFROM' Then R := VBool(True)
        Else Ok := False;
      End;
  End;
  If Not Ok Then
  Begin
    X := V;
    ThrowNoMethod(X, Name);
  End;
  CallMethod := R;
End;

{ ---------- membres statiques [type]::Nom ---------- }

Function SafeDiv0 : Double;
Var Z : Double;
Begin
  Z := 0;
  SafeDiv0 := Z;
End;

Function NaNVal : Double;
Var Z : Double;
Begin
  Z := 0;
  NaNVal := Z / Z;
End;

Function InfVal : Double;
Var Z : Double;
Begin
  Z := 0;
  InfVal := 1 / Z;
End;

Function MathPow(X, Y : Double) : Double;
Var N : LongInt; R : Double; Neg : Boolean;
Begin
  If (Y = Int(Y)) And (Abs(Y) < 1.0E9) Then
  Begin
    N := Trunc(Abs(Y));
    R := 1;
    Neg := Y < 0;
    While N > 0 Do
    Begin
      If (N And 1) <> 0 Then R := R * X;
      X := X * X;
      N := N Shr 1;
      If Abs(R) > 1.0E300 Then Break;
    End;
    If Neg Then
    Begin
      If R = 0 Then R := 1.0E308 Else R := 1 / R;
    End;
    MathPow := R;
    Exit;
  End;
  If X < 0 Then MathPow := NaNVal
  Else If X = 0 Then MathPow := 0
  Else MathPow := Exp(Y * Ln(X));
End;

Function ArcSinD(X : Double) : Double;
Begin
  If X >= 1 Then ArcSinD := Pi / 2
  Else If X <= -1 Then ArcSinD := -Pi / 2
  Else ArcSinD := ArcTan(X / Sqrt(1 - X * X));
End;

Function ArcTan2D(Y, X : Double) : Double;
Begin
  If X > 0 Then ArcTan2D := ArcTan(Y / X)
  Else If (X < 0) And (Y >= 0) Then ArcTan2D := ArcTan(Y / X) + Pi
  Else If (X < 0) Then ArcTan2D := ArcTan(Y / X) - Pi
  Else If Y > 0 Then ArcTan2D := Pi / 2
  Else If Y < 0 Then ArcTan2D := -Pi / 2
  Else ArcTan2D := 0;
End;

Function MathCall(Const U : AnsiString; Const A : TValArr; NA : LongInt; Var R : TVal) : Boolean;
Var X, Y, P : Double; D : LongInt; BothInt : Boolean;
Begin
  MathCall := True;
  X := ArgD(A, NA, 0, 0);
  Y := ArgD(A, NA, 1, 0);
  BothInt := (NA >= 1) And (ArgV(A, NA, 0).K = vkInt) And ((NA < 2) Or (ArgV(A, NA, 1).K = vkInt));
  If U = 'PI' Then R := VNum(Pi)
  Else If U = 'E' Then R := VNum(Exp(1))
  Else If U = 'TAU' Then R := VNum(2 * Pi)
  Else If U = 'ABS' Then
  Begin
    If BothInt Then R := VNumI(Abs(X)) Else R := VNum(Abs(X));
  End
  Else If U = 'CEILING' Then R := VNum(-FloorD(-X))
  Else If U = 'FLOOR' Then R := VNum(FloorD(X))
  Else If U = 'TRUNCATE' Then R := VNum(Int(X))
  Else If U = 'ROUND' Then
  Begin
    D := 0;
    If (NA > 1) And IsNumV(A[1]) Then D := ToInt(A[1]);
    P := Pow10(D);
    If (NA > 1) And (PosI('AwayFromZero', ArgS(A, NA, NA - 1)) > 0) Then R := VNum(RoundAway(X * P) / P)
    Else R := VNum(RoundEven(X * P) / P);
  End
  Else If U = 'SQRT' Then
  Begin
    If X < 0 Then R := VNum(NaNVal) Else R := VNum(Sqrt(X));
  End
  Else If U = 'POW' Then R := VNum(MathPow(X, Y))
  Else If U = 'EXP' Then R := VNum(Exp(X))
  Else If U = 'LOG' Then
  Begin
    If X <= 0 Then R := VNum(-InfVal)
    Else If NA > 1 Then R := VNum(Ln(X) / Ln(Y))
    Else R := VNum(Ln(X));
  End
  Else If U = 'LOG10' Then
  Begin
    If X <= 0 Then R := VNum(-InfVal) Else R := VNum(Ln(X) / Ln(10));
  End
  Else If U = 'LOG2' Then
  Begin
    If X <= 0 Then R := VNum(-InfVal) Else R := VNum(Ln(X) / Ln(2));
  End
  Else If U = 'SIN' Then R := VNum(Sin(X))
  Else If U = 'COS' Then R := VNum(Cos(X))
  Else If U = 'TAN' Then R := VNum(Sin(X) / Cos(X))
  Else If U = 'ASIN' Then R := VNum(ArcSinD(X))
  Else If U = 'ACOS' Then R := VNum(Pi / 2 - ArcSinD(X))
  Else If U = 'ATAN' Then R := VNum(ArcTan(X))
  Else If U = 'ATAN2' Then R := VNum(ArcTan2D(X, Y))
  Else If U = 'SINH' Then R := VNum((Exp(X) - Exp(-X)) / 2)
  Else If U = 'COSH' Then R := VNum((Exp(X) + Exp(-X)) / 2)
  Else If U = 'TANH' Then R := VNum((Exp(X) - Exp(-X)) / (Exp(X) + Exp(-X)))
  Else If U = 'MAX' Then
  Begin
    If X >= Y Then P := X Else P := Y;
    If BothInt Then R := VNumI(P) Else R := VNum(P);
  End
  Else If U = 'MIN' Then
  Begin
    If X <= Y Then P := X Else P := Y;
    If BothInt Then R := VNumI(P) Else R := VNum(P);
  End
  Else If U = 'SIGN' Then
  Begin
    If X > 0 Then R := VInt(1) Else If X < 0 Then R := VInt(-1) Else R := VInt(0);
  End
  Else If U = 'CLAMP' Then
  Begin
    P := X;
    If P < Y Then P := Y;
    If P > ArgD(A, NA, 2, 0) Then P := ArgD(A, NA, 2, 0);
    If BothInt Then R := VNumI(P) Else R := VNum(P);
  End
  Else If U = 'BIGMUL' Then R := VNum(X * Y)
  Else If U = 'DIVREM' Then R := VNumI(Int(X / Y))
  Else If U = 'IEEEREMAINDER' Then R := VNum(X - RoundEven(X / Y) * Y)
  Else MathCall := False;
End;

{ date selon un format exact (ParseExact) }
Function ParseExactDate(Const S, F : AnsiString; Var T : Double) : Boolean;
Var Y, Mo, D, H, Mi, Sc, Ms, K, P, N, V : LongInt; C : Char; Pm, HasPm : Boolean;

  Function Num(MinD, MaxD : LongInt) : Boolean;
  Var Cnt : LongInt;
  Begin
    V := 0; Cnt := 0;
    While (P <= Length(S)) And IsDigit(S[P]) And (Cnt < MaxD) Do
    Begin
      V := V * 10 + Ord(S[P]) - 48;
      Inc(P);
      Inc(Cnt);
    End;
    Num := Cnt >= MinD;
  End;

Begin
  ParseExactDate := False;
  Y := 1; Mo := 1; D := 1; H := 0; Mi := 0; Sc := 0; Ms := 0;
  Pm := False; HasPm := False;
  K := 1; P := 1;
  While K <= Length(F) Do
  Begin
    C := F[K];
    N := 1;
    While (K + N <= Length(F)) And (F[K + N] = C) Do Inc(N);
    Case C Of
      'y' : Begin If Not Num(N, 4) Then Exit; Y := V; If N <= 2 Then Y := 2000 + Y; End;
      'M' :
        If N <= 2 Then
        Begin
          If Not Num(1, 2) Then Exit;
          Mo := V;
        End
        Else
        Begin
          For V := 1 To 12 Do
            If StartsI(Copy(S, P, 20), MoisEn[V]) Or StartsI(Copy(S, P, 20), MoisFr[V]) Then
            Begin
              Mo := V;
              If StartsI(Copy(S, P, 20), MoisEn[V]) Then P := P + Length(MoisEn[V]) Else P := P + Length(MoisFr[V]);
              Break;
            End;
        End;
      'd' : Begin If N > 2 Then Begin While (P <= Length(S)) And IsAlpha(S[P]) Do Inc(P); End Else Begin If Not Num(1, 2) Then Exit; D := V; End; End;
      'H', 'h' : Begin If Not Num(1, 2) Then Exit; H := V; End;
      'm' : Begin If Not Num(1, 2) Then Exit; Mi := V; End;
      's' : Begin If Not Num(1, 2) Then Exit; Sc := V; End;
      'f', 'F' :
        Begin
          If Not Num(1, N) Then Exit;
          While N < 3 Do Begin V := V * 10; Inc(N); End;
          While N > 3 Do Begin V := V Div 10; Dec(N); End;
          Ms := V;
        End;
      't' :
        Begin
          HasPm := True;
          Pm := (P <= Length(S)) And (UpCase(S[P]) = 'P');
          While (P <= Length(S)) And IsAlpha(S[P]) Do Inc(P);
        End;
      '''', '"' :
        Begin
          N := 1;
          Inc(K);
          While (K <= Length(F)) And (F[K] <> C) Do
          Begin
            Inc(P);
            Inc(K);
          End;
        End;
      '\' :
        Begin
          N := 2;
          Inc(P);
        End;
    Else
      If (P > Length(S)) Or (S[P] <> C) Then
        If Not ((C = ' ') And (P > Length(S))) Then Exit;
      P := P + N;
    End;
    K := K + N;
  End;
  If P <= Length(S) Then Exit;
  If HasPm Then
  Begin
    If Pm And (H < 12) Then H := H + 12;
    If (Not Pm) And (H = 12) Then H := 0;
  End;
  If (Mo < 1) Or (Mo > 12) Or (D < 1) Or (D > DaysInMonth(Y, Mo)) Or (H > 23) Or (Mi > 59) Or (Sc > 59) Then Exit;
  T := DateMake(Y, Mo, D, H, Mi, Sc, Ms);
  ParseExactDate := True;
End;

Procedure ThrowNoStatic(Const T, Name : AnsiString);
Begin
  ThrowFull('M'#130'thode ou propri'#130't'#130' statique introuvable : [' + T + ']::' + Name + '.', 'RuntimeException',
    'MethodNotFound', 'InvalidOperation');
End;

Function PathCall(Const U : AnsiString; Const A : TValArr; NA : LongInt; Var R : TVal) : Boolean;
Var S, X : AnsiString; K : LongInt;
Begin
  PathCall := True;
  S := ArgS(A, NA, 0);
  If U = 'COMBINE' Then
  Begin
    X := '';
    For K := 0 To NA - 1 Do
      If A[K].K = vkArr Then X := JoinPath(X, ToStr(A[K].O^.Items[0]))
      Else If IsRooted(ToStr(A[K])) Then X := NormSep(ToStr(A[K]))
      Else X := JoinPath(X, ToStr(A[K]));
    R := VStr(X);
  End
  Else If U = 'GETFILENAME' Then R := VStr(LeafOf(S))
  Else If U = 'GETEXTENSION' Then R := VStr(ExtOf(S))
  Else If U = 'GETFILENAMEWITHOUTEXTENSION' Then R := VStr(BaseNameOf(S))
  Else If U = 'GETDIRECTORYNAME' Then R := VStr(ParentOf(S))
  Else If U = 'GETFULLPATH' Then R := VStr(FullPathOf(S))
  Else If U = 'GETTEMPPATH' Then
  Begin
    X := PlatGetEnv('TEMP');
    If X = '' Then X := PlatGetEnv('TMP');
{$IFDEF OS2PC}
    If X = '' Then X := 'C:\';
{$ELSE}
    If X = '' Then X := '/tmp';
{$ENDIF}
    If X[Length(X)] <> DirSep Then X := X + DirSep;
    R := VStr(X);
  End
  Else If U = 'GETTEMPFILENAME' Then
  Begin
    X := PlatGetEnv('TEMP');
{$IFDEF OS2PC}
    If X = '' Then X := 'C:\';
{$ELSE}
    If X = '' Then X := '/tmp';
{$ENDIF}
    X := JoinPath(X, 'TMP' + HexStr(Trunc(RandNext * 65535), 4) + '.TMP');
    WriteFileStr(X, '', False);
    R := VStr(X);
  End
  Else If U = 'GETRANDOMFILENAME' Then
  Begin
    X := '';
    For K := 1 To 8 Do X := X + Chr(Ord('a') + Trunc(RandNext * 26));
    X := X + '.';
    For K := 1 To 3 Do X := X + Chr(Ord('a') + Trunc(RandNext * 26));
    R := VStr(X);
  End
  Else If U = 'CHANGEEXTENSION' Then
  Begin
    X := ArgS(A, NA, 1);
    If (X <> '') And (X[1] <> '.') Then X := '.' + X;
    R := VStr(Copy(S, 1, Length(S) - Length(ExtOf(S))) + X);
  End
  Else If U = 'ISPATHROOTED' Then R := VBool(IsRooted(S))
  Else If U = 'HASEXTENSION' Then R := VBool(ExtOf(S) <> '')
  Else If U = 'GETPATHROOT' Then
  Begin
    If (Length(S) >= 2) And (S[2] = ':') Then R := VStr(Copy(S, 1, 2) + DirSep)
    Else If (S <> '') And (S[1] In ['\', '/']) Then R := VStr(DirSep)
    Else R := VStr('');
  End
  Else If U = 'DIRECTORYSEPARATORCHAR' Then R := VChar(DirSep)
  Else If U = 'ALTDIRECTORYSEPARATORCHAR' Then R := VChar('/')
  Else If U = 'PATHSEPARATOR' Then R := VChar(';')
  Else If U = 'VOLUMESEPARATORCHAR' Then R := VChar(':')
  Else If U = 'GETINVALIDFILENAMECHARS' Then
  Begin
    R := VArrNew;
    X := '"<>|:*?\/';
    For K := 1 To Length(X) Do ArrAdd(R.O, VChar(X[K]));
  End
  Else PathCall := False;
End;

Function FileCall(Const U : AnsiString; Const A : TValArr; NA : LongInt; Var R : TVal) : Boolean;
Var S, X : AnsiString; K : LongInt; Ok : Boolean; Lines : TStrArr; V : TVal; T : Double;
  Procedure IoFail(Const What : AnsiString);
  Begin
    If Not FileExistsP(S) And (What = 'lire') Then
      ThrowFull('Exception lors de l''appel de ' + #174 + ' ' + U + ' ' + #175 + ' : ' + #174 + ' Impossible de trouver le fichier ' + #174 + ' ' + S + ' ' + #175 + '. ' + #175,
        'FileNotFoundException', 'FileNotFoundException', 'ObjectNotFound');
    ThrowFull('Exception lors de l''appel de ' + #174 + ' ' + U + ' ' + #175 + ' : impossible de ' + What + ' ' + S + ' (' + SysErrText(FileErr) + ').',
      'IOException', 'IOException', 'WriteError');
  End;
Begin
  FileCall := True;
  S := FullPathOf(ArgS(A, NA, 0));
  If U = 'EXISTS' Then R := VBool(FileExistsP(S))
  Else If (U = 'READALLTEXT') Or (U = 'READALLLINES') Or (U = 'READALLBYTES') Or (U = 'READLINES') Then
  Begin
    X := ReadFileStr(S, Ok);
    If Not Ok Then IoFail('lire');
    If U = 'READALLBYTES' Then R := BytesOf(X)
    Else
    Begin
      X := TextIn(X);
      If U = 'READALLTEXT' Then R := VStr(X)
      Else
      Begin
        SplitLines(X, Lines);
        R := VArrNew;
        For K := 0 To Length(Lines) - 1 Do ArrAdd(R.O, VStr(Lines[K]));
      End;
    End;
  End
  Else If (U = 'WRITEALLTEXT') Or (U = 'APPENDALLTEXT') Then
  Begin
    If Not WriteFileStr(S, Cp850ToUtf8(ArgS(A, NA, 1)), U = 'APPENDALLTEXT') Then IoFail(#130'crire');
  End
  Else If (U = 'WRITEALLLINES') Or (U = 'APPENDALLLINES') Then
  Begin
    V := ArgV(A, NA, 1);
    X := '';
    If V.K = vkArr Then
    Begin
      For K := 0 To V.O^.N - 1 Do X := X + ToStr(V.O^.Items[K]) + #13#10;
    End
    Else X := ToStr(V) + #13#10;
    If Not WriteFileStr(S, Cp850ToUtf8(X), U = 'APPENDALLLINES') Then IoFail(#130'crire');
  End
  Else If U = 'WRITEALLBYTES' Then
  Begin
    If Not WriteFileStr(S, StrOfBytes(ArgV(A, NA, 1)), False) Then IoFail(#130'crire');
  End
  Else If U = 'COPY' Then
  Begin
    X := FullPathOf(ArgS(A, NA, 1));
    If FileExistsP(X) And Not ((NA > 2) And ToBool(A[2])) Then
      ThrowFull('Le fichier ' + #174 + ' ' + X + ' ' + #175 + ' existe d'#130'j'#133'.', 'IOException', 'IOException', 'WriteError');
    If Not CopyFileP(S, X) Then IoFail('copier');
  End
  Else If U = 'MOVE' Then
  Begin
    X := FullPathOf(ArgS(A, NA, 1));
{$IFDEF OS2PC}
    SetZ(S);
    X := X + #0;
    If KMoveFile(LongInt(@ZBuf), LongInt(@X[1])) = 0 Then IoFail('d'#130'placer');
{$ELSE}
    If fpRename(S, X) <> 0 Then IoFail('d'#130'placer');
{$ENDIF}
  End
  Else If U = 'DELETE' Then
  Begin
    If FileExistsP(S) Then
      If Not DeletePath(S, False) Then IoFail('supprimer');
  End
  Else If (U = 'GETLASTWRITETIME') Or (U = 'GETCREATIONTIME') Or (U = 'GETLASTACCESSTIME') Then
  Begin
    V := FileItemOf(S);
    If V.K = vkObj Then R := HGetV(V.O, 'LastWriteTime')
    Else
    Begin
      T := DayNum(1601, 1, 1);
      R := VDate(T);
    End;
  End
  Else If U = 'GETATTRIBUTES' Then
  Begin
    V := FileItemOf(S);
    If V.K = vkObj Then R := HGetV(V.O, 'Attributes');
  End
  Else FileCall := False;
End;

Function DirCall(Const U : AnsiString; Const A : TValArr; NA : LongInt; Var R : TVal) : Boolean;
Var S, Pat : AnsiString; K, N : LongInt; Names : TStrArr;
Begin
  DirCall := True;
  S := FullPathOf(ArgS(A, NA, 0));
  If U = 'EXISTS' Then R := VBool(DirExistsP(S))
  Else If (U = 'GETFILES') Or (U = 'GETDIRECTORIES') Or (U = 'ENUMERATEFILES') Or (U = 'ENUMERATEDIRECTORIES') Or
          (U = 'GETFILESYSTEMENTRIES') Or (U = 'ENUMERATEFILESYSTEMENTRIES') Then
  Begin
    Pat := ArgS(A, NA, 1);
    If Pat = '' Then Pat := '*';
    N := 0;
    ListDir(S, Pat, (U = 'GETFILES') Or (U = 'ENUMERATEFILES') Or (Pos('SYSTEM', U) > 0),
      (Pos('DIRECTORIES', U) > 0) Or (Pos('SYSTEM', U) > 0), Names, N);
    R := VArrNew;
    For K := 0 To N - 1 Do ArrAdd(R.O, VStr(JoinPath(S, Names[K])));
  End
  Else If U = 'CREATEDIRECTORY' Then
  Begin
    If Not CreateDirs(S) Then
      ThrowFull('Impossible de cr'#130'er le r'#130'pertoire ' + S + '.', 'IOException', 'IOException', 'WriteError');
    R := FileItemOf(S);
  End
  Else If U = 'DELETE' Then
  Begin
    If Not DeletePath(S, (NA > 1) And ToBool(A[1])) Then
      ThrowFull('Impossible de supprimer le r'#130'pertoire ' + S + '.', 'IOException', 'IOException', 'WriteError');
  End
  Else If U = 'GETCURRENTDIRECTORY' Then R := VStr(CurDirP)
  Else If U = 'SETCURRENTDIRECTORY' Then
  Begin
    ChDir(S);
    If IOResult <> 0 Then
      ThrowFull('R'#130'pertoire introuvable : ' + S + '.', 'DirectoryNotFoundException', 'DirectoryNotFound', 'ObjectNotFound');
  End
  Else If U = 'GETPARENT' Then R := FileItemOf(ParentOf(S))
  Else If U = 'MOVE' Then
  Begin
    Pat := FullPathOf(ArgS(A, NA, 1));
{$IFDEF OS2PC}
    SetZ(S);
    Pat := Pat + #0;
    If KMoveFile(LongInt(@ZBuf), LongInt(@Pat[1])) = 0 Then
{$ELSE}
    If fpRename(S, Pat) <> 0 Then
{$ENDIF}
      ThrowFull('Impossible de d'#130'placer ' + S + '.', 'IOException', 'IOException', 'WriteError');
  End
  Else DirCall := False;
End;

Function MachineName : AnsiString;
Var S : AnsiString;
Begin
  S := PlatGetEnv('HOSTNAME');
  If S = '' Then S := PlatGetEnv('COMPUTERNAME');
  If S = '' Then S := 'OS2-ZERO';
  MachineName := UpStr(S);
End;

Function UserName : AnsiString;
Var S : AnsiString;
Begin
  S := PlatGetEnv('USER');
  If S = '' Then S := PlatGetEnv('USERNAME');
  If S = '' Then S := 'Utilisateur';
  UserName := S;
End;

Function OSVersionStr : AnsiString;
Begin
  OSVersionStr := 'OS2-Zero 4.0 (compatible OS/2 Warp)';
End;

Function NewLineStr : AnsiString;
Begin
{$IFDEF OS2PC}
  NewLineStr := #13#10;
{$ELSE}
  NewLineStr := #10;
{$ENDIF}
End;

Function UrlEncode(Const S0 : AnsiString; Plus : Boolean) : AnsiString;
Var S, R : AnsiString; K : LongInt; C : Char;
Begin
  S := Cp850ToUtf8(S0);
  R := '';
  For K := 1 To Length(S) Do
  Begin
    C := S[K];
    If IsAlnum(C) And (Ord(C) < 128) Or (C In ['-', '_', '.', '~']) Then R := R + C
    Else If (C = ' ') And Plus Then R := R + '+'
    Else R := R + '%' + HexStr(Ord(C), 2);
  End;
  UrlEncode := R;
End;

Function UrlDecode(Const S : AnsiString) : AnsiString;
Var R : AnsiString; K : LongInt;
Begin
  R := '';
  K := 1;
  While K <= Length(S) Do
  Begin
    If (S[K] = '%') And (K + 2 <= Length(S)) And (HexVal(S[K + 1]) >= 0) And (HexVal(S[K + 2]) >= 0) Then
    Begin
      R := R + ChrS(HexVal(S[K + 1]) * 16 + HexVal(S[K + 2]));
      K := K + 3;
    End
    Else
    Begin
      If S[K] = '+' Then R := R + ' ' Else R := R + S[K];
      Inc(K);
    End;
  End;
  UrlDecode := Utf8ToCp850(R);
End;

Function HtmlEncode(Const S : AnsiString) : AnsiString;
Var R : AnsiString; K : LongInt;
Begin
  R := '';
  For K := 1 To Length(S) Do
    Case S[K] Of
      '<' : R := R + '&lt;';
      '>' : R := R + '&gt;';
      '&' : R := R + '&amp;';
      '"' : R := R + '&quot;';
      '''' : R := R + '&#39;';
    Else
      R := R + S[K];
    End;
  HtmlEncode := R;
End;

Function HtmlDecode(Const S : AnsiString) : AnsiString;
Var R : AnsiString;
Begin
  R := ReplaceAll(S, '&lt;', '<', False);
  R := ReplaceAll(R, '&gt;', '>', False);
  R := ReplaceAll(R, '&quot;', '"', False);
  R := ReplaceAll(R, '&#39;', '''', False);
  R := ReplaceAll(R, '&nbsp;', ' ', False);
  R := ReplaceAll(R, '&amp;', '&', False);
  HtmlDecode := R;
End;

Function IntToBase(V : LongInt; B : LongInt) : AnsiString;
Var R : AnsiString; U : LongWord;
Begin
  If B = 10 Then Begin IntToBase := IStr(V); Exit; End;
  U := LongWord(V);
  R := '';
  Repeat
    R := Copy('0123456789abcdef', U Mod LongWord(B) + 1, 1) + R;
    U := U Div LongWord(B);
  Until U = 0;
  IntToBase := R;
End;

Function BaseToInt(Const S0 : AnsiString; B : LongInt) : LongInt;
Var S : AnsiString; K, D : LongInt; V : LongWord;
Begin
  S := LowStr(TrimS(S0));
  If (B = 16) And (Copy(S, 1, 2) = '0x') Then S := Copy(S, 3, Length(S));
  V := 0;
  If S = '' Then ThrowConv(VStr(S0), 'System.Int32');
  For K := 1 To Length(S) Do
  Begin
    D := HexVal(S[K]);
    If (D < 0) Or (D >= B) Then ThrowConv(VStr(S0), 'System.Int32');
    V := V * LongWord(B) + LongWord(D);
  End;
  BaseToInt := LongInt(V);
End;

Function ScriptBlockCreate(Const Src : AnsiString) : TVal; Forward;
Function HostReadLine(Const Prompt : AnsiString; Mask : Boolean) : AnsiString; Forward;
Function ResolveAddr(Const Host : AnsiString; Var Ok : Boolean) : AnsiString; Forward;

Function CallStatic(Const T0, Name : AnsiString; Const A : TValArr; NA : LongInt; IsProp : Boolean) : TVal;
Var T, U, S, X : AnsiString; R, V : TVal; K : LongInt; D : Double; Ok : Boolean; Rx : PRegex; L : TList; Opts : LongInt;
    FArgs : TValArr; Names_ : TStrArr;
Begin
  T := NormType(T0);
  U := UpStr(Name);
  R := NullV;
  CallStatic := NullV;
  If (U = 'NEW') And Not IsProp Then
  Begin
    CallStatic := NewObjectOf(T0, A, NA);
    Exit;
  End;
  If T = 'math' Then
  Begin
    If Not MathCall(U, A, NA, R) Then ThrowNoStatic(T0, Name);
    CallStatic := R;
    Exit;
  End;
  If T = 'string' Then
  Begin
    If U = 'JOIN' Then
    Begin
      S := '';
      X := ArgS(A, NA, 0);
      If (NA = 2) And (A[1].K = vkArr) Then
      Begin
        For K := 0 To A[1].O^.N - 1 Do
        Begin
          If K > 0 Then S := S + X;
          S := S + ToStr(A[1].O^.Items[K]);
        End;
      End
      Else
        For K := 1 To NA - 1 Do
        Begin
          If K > 1 Then S := S + X;
          S := S + ToStr(A[K]);
        End;
      R := VStr(S);
    End
    Else If U = 'ISNULLOREMPTY' Then R := VBool(ToStr(ArgV(A, NA, 0)) = '')
    Else If U = 'ISNULLORWHITESPACE' Then R := VBool(TrimS(ToStr(ArgV(A, NA, 0))) = '')
    Else If U = 'EMPTY' Then R := VStr('')
    Else If U = 'FORMAT' Then
    Begin
      If (NA = 2) And (A[1].K = vkArr) Then R := OpFormatV(A[0], A[1])
      Else
      Begin
        SetLength(FArgs, NA + 1);
        For K := 1 To NA - 1 Do FArgs[K - 1] := A[K];
        R := VStr(FormatComposite(ArgS(A, NA, 0), FArgs, NA - 1));
      End;
    End
    Else If U = 'CONCAT' Then
    Begin
      S := '';
      For K := 0 To NA - 1 Do S := S + ToStr(A[K]);
      R := VStr(S);
    End
    Else If U = 'COMPARE' Then
    Begin
      If (NA > 2) And ToBool(A[2]) Then R := VInt(CompareText(ArgS(A, NA, 0), ArgS(A, NA, 1)))
      Else R := VInt(CmpVals(VStr(ArgS(A, NA, 0)), VStr(ArgS(A, NA, 1)), False));
    End
    Else If U = 'EQUALS' Then R := VBool(ArgS(A, NA, 0) = ArgS(A, NA, 1))
    Else ThrowNoStatic(T0, Name);
    CallStatic := R;
    Exit;
  End;
  If T = 'char' Then
  Begin
    S := ArgS(A, NA, 0);
    If S = '' Then S := #0;
    If U = 'ISDIGIT' Then R := VBool(IsDigit(S[1]))
    Else If U = 'ISLETTER' Then R := VBool(IsAlpha(S[1]) And (S[1] <> '_'))
    Else If U = 'ISLETTERORDIGIT' Then R := VBool(IsAlnum(S[1]) And (S[1] <> '_'))
    Else If U = 'ISUPPER' Then R := VBool((UpStr(S[1]) = S[1]) And (LowStr(S[1]) <> S[1]))
    Else If U = 'ISLOWER' Then R := VBool((LowStr(S[1]) = S[1]) And (UpStr(S[1]) <> S[1]))
    Else If U = 'ISWHITESPACE' Then R := VBool(IsWs(S[1]))
    Else If U = 'ISPUNCTUATION' Then R := VBool(S[1] In ['!', '"', '#', '%', '&', '''', '(', ')', '*', ',', '-', '.', '/', ':', ';', '?', '@', '[', '\', ']', '_', '{', '}'])
    Else If U = 'ISCONTROL' Then R := VBool(Ord(S[1]) < 32)
    Else If U = 'ISSYMBOL' Then R := VBool(S[1] In ['$', '+', '<', '=', '>', '^', '`', '|', '~'])
    Else If U = 'TOUPPER' Then R := VChar(UpStr(S[1])[1])
    Else If U = 'TOLOWER' Then R := VChar(LowStr(S[1])[1])
    Else If U = 'CONVERTFROMUTF32' Then R := VStr(UniToCp850(ArgI(A, NA, 0, 32)))
    Else If U = 'GETNUMERICVALUE' Then
    Begin
      If IsDigit(S[1]) Then R := VNum(Ord(S[1]) - 48) Else R := VNum(-1);
    End
    Else If U = 'MAXVALUE' Then R := VChar(#255)
    Else If U = 'MINVALUE' Then R := VChar(#0)
    Else ThrowNoStatic(T0, Name);
    CallStatic := R;
    Exit;
  End;
  If (T = 'int') Or (T = 'long') Or (T = 'double') Or (T = 'byte') Or (T = 'int16') Or (T = 'decimal') Or
     (T = 'uint32') Or (T = 'uint64') Or (T = 'single') Or (T = 'bool') Or (T = 'sbyte') Or (T = 'uint16') Then
  Begin
    If U = 'MAXVALUE' Then
    Begin
      If T = 'int' Then R := VInt(2147483647)
      Else If T = 'long' Then R := VNum(9223372036854775807.0)
      Else If T = 'byte' Then R := VInt(255)
      Else If T = 'int16' Then R := VInt(32767)
      Else If T = 'uint16' Then R := VInt(65535)
      Else If T = 'uint32' Then R := VNum(4294967295.0)
      Else If T = 'sbyte' Then R := VInt(127)
      Else R := VNum(1.7976931348623157E308);
    End
    Else If U = 'MINVALUE' Then
    Begin
      If T = 'int' Then R := VNumI(-2147483648.0)
      Else If T = 'long' Then R := VNum(-9223372036854775808.0)
      Else If (T = 'byte') Or (T = 'uint16') Or (T = 'uint32') Or (T = 'uint64') Then R := VInt(0)
      Else If T = 'int16' Then R := VInt(-32768)
      Else If T = 'sbyte' Then R := VInt(-128)
      Else R := VNum(-1.7976931348623157E308);
    End
    Else If U = 'PARSE' Then
    Begin
      If T = 'bool' Then
      Begin
        S := UpStr(TrimS(ArgS(A, NA, 0)));
        If S = 'TRUE' Then R := VBool(True)
        Else If S = 'FALSE' Then R := VBool(False)
        Else ThrowConv(VStr(ArgS(A, NA, 0)), 'System.Boolean');
      End
      Else R := ConvertTo(VStr(TrimS(ArgS(A, NA, 0))), T);
    End
    Else If U = 'TRYPARSE' Then
    Begin
      Try
        ConvertTo(VStr(TrimS(ArgS(A, NA, 0))), T);
        R := VBool(True);
      Except
        R := VBool(False);
      End;
    End
    Else If U = 'NAN' Then R := VNum(NaNVal)
    Else If U = 'POSITIVEINFINITY' Then R := VNum(InfVal)
    Else If U = 'NEGATIVEINFINITY' Then R := VNum(-InfVal)
    Else If U = 'EPSILON' Then R := VNum(4.94065645841247E-324)
    Else If U = 'ISNAN' Then R := VBool(IsNaN(ArgD(A, NA, 0, 0)))
    Else If U = 'ISINFINITY' Then R := VBool(IsInf(ArgD(A, NA, 0, 0)))
    Else If U = 'TRUESTRING' Then R := VStr('True')
    Else If U = 'FALSESTRING' Then R := VStr('False')
    Else ThrowNoStatic(T0, Name);
    CallStatic := R;
    Exit;
  End;
  If (T = 'datetime') Or (T = 'datetimeoffset') Then
  Begin
    If (U = 'NOW') Or (U = 'UTCNOW') Then R := VDate(DateNow)
    Else If U = 'TODAY' Then R := VDate(FloorD(DateNow))
    Else If U = 'PARSE' Then R := ConvertTo(VStr(ArgS(A, NA, 0)), 'datetime')
    Else If (U = 'PARSEEXACT') Or (U = 'TRYPARSEEXACT') Then
    Begin
      V := ArgV(A, NA, 1);
      Ok := False;
      If V.K = vkArr Then
      Begin
        For K := 0 To V.O^.N - 1 Do
          If ParseExactDate(ArgS(A, NA, 0), ToStr(V.O^.Items[K]), D) Then
          Begin
            Ok := True;
            Break;
          End;
      End
      Else Ok := ParseExactDate(ArgS(A, NA, 0), ToStr(V), D);
      If U = 'TRYPARSEEXACT' Then R := VBool(Ok)
      Else If Not Ok Then
        ThrowFull('Exception lors de l''appel de ' + #174 + ' ParseExact ' + #175 + ' : ' + #174 + ' La cha'#140'ne n''a pas '#130't'#130' reconnue en tant que DateTime valide. ' + #175,
          'MethodInvocationException', 'FormatException', 'NotSpecified')
      Else R := VDate(D);
    End
    Else If U = 'TRYPARSE' Then R := VBool(ParseDate(ArgS(A, NA, 0), D))
    Else If U = 'DAYSINMONTH' Then R := VInt(DaysInMonth(ArgI(A, NA, 0, 1), ArgI(A, NA, 1, 1)))
    Else If U = 'ISLEAPYEAR' Then R := VBool(IsLeap(ArgI(A, NA, 0, 1)))
    Else If U = 'MINVALUE' Then R := VDate(DayNum(1, 1, 1))
    Else If U = 'MAXVALUE' Then R := VDate(DateMake(9999, 12, 31, 23, 59, 59, 999))
    Else If U = 'UNIXEPOCH' Then R := VDate(DayNum(1970, 1, 1))
    Else If U = 'FROMUNIXTIMESECONDS' Then R := VDate(DayNum(1970, 1, 1) + ArgD(A, NA, 0, 0) / 86400.0)
    Else If U = 'FROMUNIXTIMEMILLISECONDS' Then R := VDate(DayNum(1970, 1, 1) + ArgD(A, NA, 0, 0) / 86400000.0)
    Else If U = 'FROMFILETIME' Then R := VDate(DayNum(1601, 1, 1) + ArgD(A, NA, 0, 0) / 864000000000.0)
    Else If U = 'FROMOADATE' Then R := VDate(DayNum(1899, 12, 30) + ArgD(A, NA, 0, 0))
    Else If U = 'SPECIFYKIND' Then R := ArgV(A, NA, 0)
    Else ThrowNoStatic(T0, Name);
    CallStatic := R;
    Exit;
  End;
  If T = 'timespan' Then
  Begin
    D := ArgD(A, NA, 0, 0);
    If U = 'FROMDAYS' Then R := VSpan(D * 86400000.0)
    Else If U = 'FROMHOURS' Then R := VSpan(D * 3600000.0)
    Else If U = 'FROMMINUTES' Then R := VSpan(D * 60000.0)
    Else If U = 'FROMSECONDS' Then R := VSpan(D * 1000.0)
    Else If U = 'FROMMILLISECONDS' Then R := VSpan(D)
    Else If U = 'FROMTICKS' Then R := VSpan(D / 10000.0)
    Else If U = 'ZERO' Then R := VSpan(0)
    Else If U = 'MAXVALUE' Then R := VSpan(922337203685477.0)
    Else If U = 'MINVALUE' Then R := VSpan(-922337203685477.0)
    Else If U = 'PARSE' Then R := ConvertTo(VStr(ArgS(A, NA, 0)), 'timespan')
    Else ThrowNoStatic(T0, Name);
    CallStatic := R;
    Exit;
  End;
  If (T = 'io.path') Then
  Begin
    If Not PathCall(U, A, NA, R) Then ThrowNoStatic(T0, Name);
    CallStatic := R;
    Exit;
  End;
  If (T = 'io.file') Then
  Begin
    If Not FileCall(U, A, NA, R) Then ThrowNoStatic(T0, Name);
    CallStatic := R;
    Exit;
  End;
  If (T = 'io.directory') Then
  Begin
    If Not DirCall(U, A, NA, R) Then ThrowNoStatic(T0, Name);
    CallStatic := R;
    Exit;
  End;
  If T = 'environment' Then
  Begin
    If U = 'MACHINENAME' Then R := VStr(MachineName)
    Else If (U = 'USERNAME') Then R := VStr(UserName)
    Else If U = 'USERDOMAINNAME' Then R := VStr(MachineName)
    Else If U = 'OSVERSION' Then
    Begin
      R := VObjNew('System.OperatingSystem');
      HSet(R.O, 'Platform', VStr('OS2'));
      HSet(R.O, 'ServicePack', VStr(''));
      HSet(R.O, 'Version', MakeVersionObj('4.0.0'));
      HSet(R.O, 'VersionString', VStr(OSVersionStr));
      R.O^.Data := OSVersionStr;
    End
    Else If U = 'NEWLINE' Then R := VStr(NewLineStr)
    Else If U = 'CURRENTDIRECTORY' Then R := VStr(CurDirP)
    Else If U = 'PROCESSORCOUNT' Then R := VInt(1)
    Else If (U = 'TICKCOUNT') Or (U = 'TICKCOUNT64') Then R := VInt(PlatTicks)
    Else If (U = 'IS64BITOPERATINGSYSTEM') Or (U = 'IS64BITPROCESS') Then R := VBool(False)
    Else If U = 'VERSION' Then R := MakeVersionObj('4.0.0')
    Else If U = 'SYSTEMDIRECTORY' Then
    Begin
{$IFDEF OS2PC}
      R := VStr('C:\');
{$ELSE}
      R := VStr('/');
{$ENDIF}
    End
    Else If U = 'GETENVIRONMENTVARIABLE' Then
    Begin
      S := PlatGetEnv(ArgS(A, NA, 0));
      If S = '' Then R := NullV Else R := VStr(S);
    End
    Else If U = 'SETENVIRONMENTVARIABLE' Then PlatSetEnv(ArgS(A, NA, 0), ArgS(A, NA, 1))
    Else If U = 'GETENVIRONMENTVARIABLES' Then
    Begin
      R := VHashNew;
      PlatEnvAll(Names_);
      For K := 0 To Length(Names_) - 1 Do
        If Pos('=', Names_[K]) > 1 Then
          HSet(R.O, Copy(Names_[K], 1, Pos('=', Names_[K]) - 1), VStr(Copy(Names_[K], Pos('=', Names_[K]) + 1, Length(Names_[K]))));
    End
    Else If U = 'EXIT' Then
    Begin
      OutDefaultFlush;
      Halt(ArgI(A, NA, 0, 0));
    End
    Else If U = 'GETFOLDERPATH' Then
    Begin
{$IFDEF OS2PC}
      R := VStr('C:\');
{$ELSE}
      R := VStr(PlatGetEnv('HOME'));
{$ENDIF}
    End
    Else If U = 'GETCOMMANDLINEARGS' Then
    Begin
      R := VArrNew;
      For K := 0 To ParamCount Do ArrAdd(R.O, VStr(ParamStr(K)));
    End
    Else If U = 'COMMANDLINE' Then
    Begin
      S := ParamStr(0);
      For K := 1 To ParamCount Do S := S + ' ' + ParamStr(K);
      R := VStr(S);
    End
    Else If U = 'PROCESSID' Then R := VInt(PlatPid)
    Else If U = 'HASSHUTDOWNSTARTED' Then R := VBool(False)
    Else ThrowNoStatic(T0, Name);
    CallStatic := R;
    Exit;
  End;
  If T = 'convert' Then
  Begin
    If U = 'TOBASE64STRING' Then R := VStr(Base64Enc(StrOfBytes(ArgV(A, NA, 0))))
    Else If U = 'FROMBASE64STRING' Then R := BytesOf(Base64Dec(ArgS(A, NA, 0)))
    Else If (U = 'TOINT32') Or (U = 'TOINT64') Or (U = 'TOINT16') Or (U = 'TOUINT32') Or (U = 'TOBYTE') Then
    Begin
      If NA > 1 Then R := VInt(BaseToInt(ArgS(A, NA, 0), ArgI(A, NA, 1, 10)))
      Else R := ConvertTo(ArgV(A, NA, 0), 'int');
    End
    Else If U = 'TOSTRING' Then
    Begin
      If NA > 1 Then R := VStr(IntToBase(ArgI(A, NA, 0, 0), ArgI(A, NA, 1, 10)))
      Else R := VStr(ArgS(A, NA, 0));
    End
    Else If U = 'TODOUBLE' Then R := ConvertTo(ArgV(A, NA, 0), 'double')
    Else If U = 'TODECIMAL' Then R := ConvertTo(ArgV(A, NA, 0), 'double')
    Else If U = 'TOBOOLEAN' Then
    Begin
      V := ArgV(A, NA, 0);
      If V.K = vkStr Then R := CallStatic('bool', 'Parse', A, NA, False) Else R := VBool(ToBool(V));
    End
    Else If U = 'TOCHAR' Then R := ConvertTo(ArgV(A, NA, 0), 'char')
    Else If U = 'TODATETIME' Then R := ConvertTo(ArgV(A, NA, 0), 'datetime')
    Else If U = 'TOHEXSTRING' Then
    Begin
      S := StrOfBytes(ArgV(A, NA, 0));
      X := '';
      For K := 1 To Length(S) Do X := X + HexStr(Ord(S[K]), 2);
      R := VStr(X);
    End
    Else If U = 'FROMHEXSTRING' Then
    Begin
      S := ArgS(A, NA, 0);
      X := '';
      K := 1;
      While K < Length(S) Do
      Begin
        X := X + ChrS(HexVal(S[K]) * 16 + HexVal(S[K + 1]));
        K := K + 2;
      End;
      R := BytesOf(X);
    End
    Else ThrowNoStatic(T0, Name);
    CallStatic := R;
    Exit;
  End;
  If (T = 'text.encoding') Then
  Begin
    If (U = 'UTF8') Or (U = 'ASCII') Or (U = 'UNICODE') Or (U = 'DEFAULT') Or (U = 'UTF32') Or (U = 'BIGENDIANUNICODE') Then
      R := MakeEncoding(U)
    Else If U = 'GETENCODING' Then R := MakeEncoding(ArgS(A, NA, 0))
    Else ThrowNoStatic(T0, Name);
    CallStatic := R;
    Exit;
  End;
  If T = 'regex' Then
  Begin
    Opts := 0;
    If (NA > 2) And ((U = 'MATCH') Or (U = 'MATCHES') Or (U = 'ISMATCH') Or (U = 'SPLIT')) Then
      If PosI('IgnoreCase', ToStr(A[2])) > 0 Then Opts := rxIgnoreCase;
    If (NA > 3) And (U = 'REPLACE') Then
      If PosI('IgnoreCase', ToStr(A[3])) > 0 Then Opts := rxIgnoreCase;
    If U = 'ESCAPE' Then R := VStr(RxEscape(ArgS(A, NA, 0)))
    Else If U = 'UNESCAPE' Then
    Begin
      S := ArgS(A, NA, 0);
      X := '';
      K := 1;
      While K <= Length(S) Do
      Begin
        If (S[K] = '\') And (K < Length(S)) Then
        Begin
          Inc(K);
          Case S[K] Of
            'n' : X := X + #10;
            't' : X := X + #9;
            'r' : X := X + #13;
          Else
            X := X + S[K];
          End;
        End
        Else X := X + S[K];
        Inc(K);
      End;
      R := VStr(X);
    End
    Else
    Begin
      S := ArgS(A, NA, 0);
      Rx := RxCompile(ArgS(A, NA, 1), Opts);
      If U = 'ISMATCH' Then R := VBool(RxSearch(Rx, S, 1))
      Else If U = 'MATCH' Then
      Begin
        If RxSearch(Rx, S, 1) Then R := MatchObjOf(Rx, S) Else R := FailedMatch;
      End
      Else If U = 'MATCHES' Then R := AllMatches(Rx, S)
      Else If U = 'REPLACE' Then
      Begin
        V := ArgV(A, NA, 2);
        If V.K = vkSB Then R := VStr(RxReplaceAll(Rx, S, '', V, -1))
        Else R := VStr(RxReplaceAll(Rx, S, ToStr(V), NullV, -1));
      End
      Else If U = 'SPLIT' Then
      Begin
        ListInit(L);
        RxSplitStr(Rx, S, 0, L);
        R := ListToArr(L);
      End
      Else ThrowNoStatic(T0, Name);
    End;
    CallStatic := R;
    Exit;
  End;
  If T = 'guid' Then
  Begin
    If U = 'NEWGUID' Then R := MakeGuid
    Else If U = 'EMPTY' Then R := NewObjectOf('guid', A, 0)
    Else If U = 'PARSE' Then R := NewObjectOf('guid', A, NA)
    Else ThrowNoStatic(T0, Name);
    CallStatic := R;
    Exit;
  End;
  If T = 'console' Then
  Begin
    If U = 'WRITELINE' Then HostWrite(ArgS(A, NA, 0), -1, -1, True)
    Else If U = 'WRITE' Then HostWrite(ArgS(A, NA, 0), -1, -1, False)
    Else If U = 'READLINE' Then R := VStr(HostReadLine('', False))
    Else If U = 'CLEAR' Then HostClear
    Else If U = 'BEEP' Then ConOut(#7)
    Else If U = 'RESETCOLOR' Then
    Else If U = 'FOREGROUNDCOLOR' Then R := VStr(ColorNames[HostFg])
    Else If U = 'BACKGROUNDCOLOR' Then R := VStr(ColorNames[HostBg])
    Else If (U = 'WINDOWWIDTH') Or (U = 'BUFFERWIDTH') Or (U = 'LARGESTWINDOWWIDTH') Then R := VInt(ScreenCols)
    Else If (U = 'WINDOWHEIGHT') Or (U = 'LARGESTWINDOWHEIGHT') Then R := VInt(25)
    Else If U = 'BUFFERHEIGHT' Then R := VInt(300)
    Else If U = 'CURSORLEFT' Then R := VInt(ConCol)
    Else If U = 'KEYAVAILABLE' Then R := VBool(PlatKeyPressed)
    Else If U = 'TITLE' Then R := VStr('Zero PowerSheller')
    Else If U = 'OUTPUTENCODING' Then R := MakeEncoding('IBM850')
    Else If U = 'READKEY' Then
    Begin
      K := PlatReadKey;
      R := VObjNew('System.ConsoleKeyInfo');
      If K < 256 Then HSet(R.O, 'KeyChar', VChar(Chr(K And 255))) Else HSet(R.O, 'KeyChar', VChar(#0));
      HSet(R.O, 'Key', VInt(K));
      HSet(R.O, 'Modifiers', VInt(0));
    End
    Else ThrowNoStatic(T0, Name);
    CallStatic := R;
    Exit;
  End;
  If (T = 'net.dns') Then
  Begin
    If U = 'GETHOSTNAME' Then R := VStr(MachineName)
    Else If (U = 'GETHOSTADDRESSES') Or (U = 'GETHOSTENTRY') Or (U = 'RESOLVE') Then
    Begin
      S := ResolveAddr(ArgS(A, NA, 0), Ok);
      If Not Ok Then
        ThrowFull('Exception lors de l''appel de ' + #174 + ' ' + Name + ' ' + #175 + ' : ' + #174 + ' H'#147'te inconnu ' + #175,
          'MethodInvocationException', 'SocketException', 'NotSpecified');
      V := VObjNew('System.Net.IPAddress');
      HSet(V.O, 'AddressFamily', VStr('InterNetwork'));
      HSet(V.O, 'IPAddressToString', VStr(S));
      V.O^.Data := S;
      If U = 'GETHOSTENTRY' Then
      Begin
        R := VObjNew('System.Net.IPHostEntry');
        HSet(R.O, 'HostName', VStr(ArgS(A, NA, 0)));
        HSet(R.O, 'Aliases', VArrNew);
        L.N := 0;
        X := '';
        HSet(R.O, 'AddressList', V);
      End
      Else
      Begin
        R := VArrNew;
        ArrAdd(R.O, V);
      End;
    End
    Else ThrowNoStatic(T0, Name);
    CallStatic := R;
    Exit;
  End;
  If (T = 'threading.thread') Then
  Begin
    If U = 'SLEEP' Then PlatSleep(ArgI(A, NA, 0, 0))
    Else ThrowNoStatic(T0, Name);
    CallStatic := R;
    Exit;
  End;
  If T = 'diagnostics.stopwatch' Then
  Begin
    If U = 'STARTNEW' Then
    Begin
      R := NewObjectOf(T0, A, 0);
      CallMethod(R, 'Start', A, 0);
    End
    Else If U = 'GETTIMESTAMP' Then R := VInt(PlatTicks)
    Else If U = 'FREQUENCY' Then R := VInt(1000)
    Else ThrowNoStatic(T0, Name);
    CallStatic := R;
    Exit;
  End;
  If T = 'bitconverter' Then
  Begin
    If U = 'TOSTRING' Then
    Begin
      S := StrOfBytes(ArgV(A, NA, 0));
      X := '';
      For K := 1 To Length(S) Do
      Begin
        If K > 1 Then X := X + '-';
        X := X + HexStr(Ord(S[K]), 2);
      End;
      R := VStr(X);
    End
    Else If U = 'GETBYTES' Then
    Begin
      K := ArgI(A, NA, 0, 0);
      R := VArrNew;
      ArrAdd(R.O, VInt(K And 255));
      ArrAdd(R.O, VInt((K Shr 8) And 255));
      ArrAdd(R.O, VInt((K Shr 16) And 255));
      ArrAdd(R.O, VInt((K Shr 24) And 255));
    End
    Else If U = 'TOINT32' Then
    Begin
      S := StrOfBytes(ArgV(A, NA, 0));
      K := ArgI(A, NA, 1, 0) + 1;
      If K + 3 <= Length(S) Then
        R := VInt(Ord(S[K]) Or (Ord(S[K + 1]) Shl 8) Or (Ord(S[K + 2]) Shl 16) Or (Ord(S[K + 3]) Shl 24));
    End
    Else If U = 'ISLITTLEENDIAN' Then R := VBool(True)
    Else ThrowNoStatic(T0, Name);
    CallStatic := R;
    Exit;
  End;
  If (T = 'web.httputility') Or (T = 'net.webutility') Or (T = 'uri') Then
  Begin
    If (U = 'URLENCODE') Then R := VStr(UrlEncode(ArgS(A, NA, 0), True))
    Else If (U = 'ESCAPEDATASTRING') Or (U = 'ESCAPEURISTRING') Then R := VStr(UrlEncode(ArgS(A, NA, 0), False))
    Else If (U = 'URLDECODE') Or (U = 'UNESCAPEDATASTRING') Then R := VStr(UrlDecode(ArgS(A, NA, 0)))
    Else If U = 'HTMLENCODE' Then R := VStr(HtmlEncode(ArgS(A, NA, 0)))
    Else If U = 'HTMLDECODE' Then R := VStr(HtmlDecode(ArgS(A, NA, 0)))
    Else If U = 'ISWELLFORMEDURISTRING' Then R := VBool(Pos('://', ArgS(A, NA, 0)) > 1)
    Else ThrowNoStatic(T0, Name);
    CallStatic := R;
    Exit;
  End;
  If T = 'scriptblock' Then
  Begin
    If U = 'CREATE' Then R := ScriptBlockCreate(ArgS(A, NA, 0))
    Else ThrowNoStatic(T0, Name);
    CallStatic := R;
    Exit;
  End;
  If (T = 'enum') Then
  Begin
    S := LowStr(ArgS(A, NA, 0));
    If (U = 'GETNAMES') Or (U = 'GETVALUES') Then
    Begin
      R := VArrNew;
      If Pos('consolecolor', S) > 0 Then
        For K := 0 To 15 Do ArrAdd(R.O, VStr(ColorNames[K]))
      Else If Pos('dayofweek', S) > 0 Then
        For K := 0 To 6 Do ArrAdd(R.O, VStr(JourEn[K]));
    End
    Else ThrowNoStatic(T0, Name);
    CallStatic := R;
    Exit;
  End;
  If (T = 'consolecolor') Then
  Begin
    K := ColorOf(Name);
    If K < 0 Then ThrowNoStatic(T0, Name);
    CallStatic := VStr(ColorNames[K]);
    Exit;
  End;
  If (T = 'dayofweek') Then
  Begin
    CallStatic := VStr(Name);
    Exit;
  End;
  If (T = 'version') And (U = 'PARSE') Then
  Begin
    CallStatic := MakeVersionObj(ArgS(A, NA, 0));
    Exit;
  End;
  If (T = 'net.ipaddress') And (U = 'PARSE') Then
  Begin
    CallStatic := VStr(ArgS(A, NA, 0));
    Exit;
  End;
  If (T = 'management.automation.language.parser') Or (T = 'management.automation.psparser') Then
  Begin
    ThrowNoStatic(T0, Name);
  End;
  ThrowNoStatic(T0, Name);
End;

{ ==================================================================== }
{ Partie 8 - Execution : expressions, instructions, tubes, commandes   }
{ ==================================================================== }

Const
  fNone = 0; fBreak = 1; fContinue = 2; fReturn = 3; fExit = 4;
  { genres d'etages d'un tube }
  skExpr = 0; skCmdlet = 1; skFunc = 2; skForEach = 3; skWhere = 4; skSelect = 5; skExt = 6; skOutDef = 7;
  skNull = 8;
  StopPipeId = '$StopPipe$';

Type
  TArgItem = Record
    Name : AnsiString;     { '' : positionnel }
    V : TVal;
    HasV : Boolean;
    Raw : Boolean;
  End;
  TArgList = Record
    N : LongInt;
    A : Array Of TArgItem;
  End;
  TPSpec = Record
    Canon : AnsiString;
    Names : TStrArr;
    NN : LongInt;
    Pos : LongInt;
    Sw : Boolean;
    Rem : Boolean;
    Node : PNode;
  End;
  TSpecSet = Record
    N : LongInt;
    P : Array Of TPSpec;
    Adv : Boolean;
  End;
  TFuncDef = Record
    Name : AnsiString;
    UName : AnsiString;
    Def : PNode;
    Src : AnsiString;
    IsFilter : Boolean;
  End;
  PPipe = ^TPipe;
  TStage = Record
    Kind : LongInt;
    Node : PNode;
    Name : AnsiString;
    CmdId : LongInt;
    Bound : TVal;
    Args : TArgList;
    Fn : PNode;
    FnScope : PScope;
    IsScript : Boolean;
    DotSrc : Boolean;
    ScriptPath : AnsiString;
    ScriptSrc : AnsiString;
    SvScript : PScope;
    Inp : TList;
    HasInput : Boolean;
    SBProc, SBBegin, SBEnd : TVal;
    Member : AnsiString;
    Count, Limit, Skip : LongInt;
    ExtCmd : AnsiString;
    Ended : Boolean;
    EA : AnsiString;
    SvU, SvItem : TVal;
    SvUHad : Boolean;
  End;
  TPipe = Record
    N : LongInt;
    St : Array Of TStage;
    Out : PList;
    Id : LongInt;
  End;
  TExcSave = Record
    Msg, Typ, Id, Cat, Cmd, Fil, LineText : AnsiString;
    Line : LongInt;
    Target, Rec : TVal;
    HasRec, Stop, IsParse, Incomplete, ScriptTerm : Boolean;
  End;

Var
  Flow : LongInt;
  FlowLabel : AnsiString;
  ExitCodeV : LongInt;
  LastOk : Boolean;
  PipeErr : Boolean;
  TryDepth : LongInt;
  ExcScriptTerm : Boolean;
  Funcs : Array Of TFuncDef;
  NFuncs : LongInt;
  AliasN, AliasT : TStrArr;
  NAlias : LongInt;
  PipeSeq : LongInt;
  StopPipeNum, StopStageNum : LongInt;
  CurEA : AnsiString;           { -ErrorAction de l'applet en cours }
  ErrMode : LongInt;            { 0 ecran, 1 liste (fichier), 2 sortie, 3 rien }
  ErrList : PList;
  WarnMode, InfoMode : LongInt; { 0 ecran, 3 rien, 2 sortie }
  CurPipeOut : PList;
  BreakCnt : LongInt;
  TypeAhead : AnsiString;
  CallDepth : LongInt;
  VoidV : TVal;

Procedure CmdletExec(Id : LongInt; Const B : TVal; Var Inp : TList; HasInput : Boolean; Var Out : TList); Forward;
Function CmdletFind(Const UName : AnsiString) : LongInt; Forward;
Function CmdletSpecOf(Id : LongInt) : AnsiString; Forward;
Function CmdletNameOf(Id : LongInt) : AnsiString; Forward;
Procedure OutDefaultPush(Const V0 : TVal); Forward;
Function OutStringOf(Var L : TList; Width : LongInt) : AnsiString; Forward;
Function SelectProject(Const B : TVal; Const Item : TVal) : TVal; Forward;
Function ExecStmtsV(N : PNode) : TVal; Forward;
Procedure ExecStmts(N : PNode; Var Out : TList); Forward;
Procedure ExecStmt(N : PNode; Var Out : TList); Forward;
Function EvalExpr(N : PNode) : TVal; Forward;
Function EvalStmtValue(N : PNode) : TVal; Forward;
Procedure RunPipe(N : PNode; Var Out : TList); Forward;
Procedure PipePush(P : PPipe; K : LongInt; Const V : TVal); Forward;

{ ---------- etat des exceptions ---------- }

Procedure SaveExc(Var E : TExcSave);
Begin
  E.Msg := ExcMsg; E.Typ := ExcType; E.Id := ExcId; E.Cat := ExcCat; E.Cmd := ExcCmd; E.Fil := ExcFile;
  E.LineText := ExcLineText; E.Line := ExcLine; E.Target := ExcTarget; E.Rec := ExcRec; E.HasRec := ExcHasRec;
  E.Stop := ExcStop; E.IsParse := ExcIsParse; E.Incomplete := ExcIncomplete; E.ScriptTerm := ExcScriptTerm;
End;

Procedure RestoreExc(Const E : TExcSave);
Begin
  ExcMsg := E.Msg; ExcType := E.Typ; ExcId := E.Id; ExcCat := E.Cat; ExcCmd := E.Cmd; ExcFile := E.Fil;
  ExcLineText := E.LineText; ExcLine := E.Line; ExcTarget := E.Target; ExcRec := E.Rec; ExcHasRec := E.HasRec;
  ExcStop := E.Stop; ExcIsParse := E.IsParse; ExcIncomplete := E.Incomplete; ExcScriptTerm := E.ScriptTerm;
End;

Function IsInternalExc : Boolean;
Begin
  IsInternalExc := ExcStop Or (ExcId = StopPipeId);
End;

{ Ctrl+C : verifie le clavier de temps en temps }
Procedure CheckBreak;
Var K : LongInt;
Begin
  Inc(BreakCnt);
  If (BreakCnt And 1023) <> 0 Then Exit;
  If Not InCon Then Exit;
  While PlatKeyPressed Do
  Begin
    K := PlatReadKey;
    If K = 3 Then
    Begin
      TypeAhead := '';
      ExcMsg := 'Op'#130'ration interrompue par Ctrl+C.';
      ExcType := 'PipelineStoppedException';
      ExcId := 'PipelineStopped';
      ExcCat := 'OperationStopped';
      ExcCmd := '';
      ExcTarget := NullV;
      ExcHasRec := False;
      ExcStop := True;
      ExcIsParse := False;
      ExcScriptTerm := True;
      RaiseNow;
    End;
    If (K >= 0) And (K < 256) Then TypeAhead := TypeAhead + ChrS(K)
    Else If K >= 256 Then TypeAhead := TypeAhead + ChrS(0) + ChrS(K - 256);
  End;
End;

{ ---------- noms d'exceptions et enregistrements d'erreur ---------- }

Function FullExcName(Const T : AnsiString) : AnsiString;
Begin
  If Pos('.', T) > 0 Then FullExcName := T
  Else If (T = 'IOException') Or (T = 'FileNotFoundException') Or (T = 'DirectoryNotFoundException') Then
    FullExcName := 'System.IO.' + T
  Else If (T = 'RuntimeException') Or (T = 'ItemNotFoundException') Or (T = 'CommandNotFoundException') Or
          (T = 'ParameterBindingException') Or (T = 'MethodInvocationException') Or (T = 'PSInvalidCastException') Or
          (T = 'ParseException') Or (T = 'PipelineStoppedException') Or (T = 'ActionPreferenceStopException') Or
          (T = 'SessionStateUnauthorizedAccessException') Or (T = 'MethodException') Or (T = 'PSArgumentException') Or
          (T = 'ValidationMetadataException') Or (T = 'IncompleteParseException') Or (T = 'PSNotSupportedException') Then
    FullExcName := 'System.Management.Automation.' + T
  Else If (T = 'WebException') Or (T = 'SocketException') Then FullExcName := 'System.Net.' + T
  Else If T = 'HttpRequestException' Then FullExcName := 'System.Net.Http.' + T
  Else If T = 'UriFormatException' Then FullExcName := 'System.' + T
  Else FullExcName := 'System.' + T;
End;

Function CmdClassName(Const Cmd : AnsiString) : AnsiString;
Begin
  If Cmd = '' Then CmdClassName := ''
  Else CmdClassName := 'ZeroPowerSheller.Commands.' + ReplaceAll(Cmd, '-', '', False) + 'Command';
End;

{ enregistrement d'erreur (ErrorRecord) de l'exception courante }
Function MakeErrRec : TVal;
Var R, E, C, Ii : TVal; Fq, Tg : AnsiString;
Begin
  If ExcHasRec And (ExcRec.K = vkObj) Then
  Begin
    MakeErrRec := ExcRec;
    Exit;
  End;
  R := VObjNew(tnErr);
  E := VObjNew(FullExcName(ExcType));
  HSet(E.O, 'Message', VStr(ExcMsg));
  HSet(E.O, 'InnerException', NullV);
  HSet(E.O, 'Source', VStr('Zero PowerSheller'));
  HSet(E.O, 'HResult', VInt(-2146233087));
  HSet(R.O, 'Exception', E);
  HSet(R.O, 'TargetObject', ExcTarget);
  Fq := ExcId;
  If ExcCmd <> '' Then Fq := Fq + ',' + CmdClassName(ExcCmd);
  HSet(R.O, 'FullyQualifiedErrorId', VStr(Fq));
  C := VObjNew('System.Management.Automation.ErrorCategoryInfo');
  Tg := ToStr(ExcTarget);
  HSet(C.O, 'Category', VStr(ExcCat));
  HSet(C.O, 'Activity', VStr(ExcCmd));
  HSet(C.O, 'Reason', VStr(ExcType));
  HSet(C.O, 'TargetName', VStr(Tg));
  HSet(C.O, 'TargetType', VStr(ShortType(TypeNameOf(ExcTarget))));
  C.O^.Data := ExcCat + ': (' + Tg + ':' + ShortType(TypeNameOf(ExcTarget)) + ') [' + ExcCmd + '], ' + ExcType;
  HSet(R.O, 'CategoryInfo', C);
  Ii := VObjNew('System.Management.Automation.InvocationInfo');
  HSet(Ii.O, 'MyCommand', VStr(ExcCmd));
  HSet(Ii.O, 'ScriptName', VStr(ExcFile));
  HSet(Ii.O, 'ScriptLineNumber', VInt(ExcLine));
  HSet(Ii.O, 'Line', VStr(ExcLineText));
  HSet(Ii.O, 'PositionMessage', VStr(ExcFile + ':' + IStr(ExcLine) + ' : ' + TrimS(ExcLineText)));
  HSet(Ii.O, 'InvocationName', VStr(ExcCmd));
  HSet(R.O, 'InvocationInfo', Ii);
  HSet(R.O, 'ScriptStackTrace', VStr('at <ScriptBlock>, ' + ExcFile + ': ligne ' + IStr(ExcLine)));
  HSet(R.O, 'ErrorDetails', NullV);
  MakeErrRec := R;
End;

{ ajoute l'erreur au debut de $Error }
Procedure AddToErrorVar(Const Rec : TVal);
Var E : TVal;
Begin
  If Not VarFind('Error', E) Or (E.K <> vkArr) Then Exit;
  ArrIns(E.O, 0, Rec);
  While E.O^.N > 256 Do ArrDel(E.O, E.O^.N - 1);
End;

{ affiche une erreur en rouge }
Procedure ShowErrorRec(Const Rec : TVal);
Var Msg, Cmd, Fil, Ln, Lbl, T, LnS : AnsiString; Line : LongInt; Ii, Ex : TVal;
Begin
  Ex := HGetV(Rec.O, 'Exception');
  If Ex.K = vkObj Then Msg := ToStr(HGetV(Ex.O, 'Message')) Else Msg := ToStr(Rec);
  Ii := HGetV(Rec.O, 'InvocationInfo');
  Cmd := ''; Fil := ''; Ln := ''; Line := 0;
  If Ii.K = vkObj Then
  Begin
    Cmd := ToStr(HGetV(Ii.O, 'MyCommand'));
    Fil := ToStr(HGetV(Ii.O, 'ScriptName'));
    Ln := ToStr(HGetV(Ii.O, 'Line'));
    Line := ToIntDef(HGetV(Ii.O, 'ScriptLineNumber'), 0);
  End;
  T := ShortType(TypeNameOf(Ex));
  If Cmd <> '' Then Lbl := Cmd
  Else If T = 'RuntimeException' Then Lbl := 'Exception'
  Else Lbl := ToStr(HGetV(HGetV(Rec.O, 'CategoryInfo').O, 'Category'));
  If Lbl = '' Then Lbl := 'Exception';
  If Lbl = 'NotSpecified' Then Lbl := 'RuntimeException';
  OutDefaultFlush;
  If ConCol > 0 Then ConOut(#10);
  If Fil <> '' Then
  Begin
    HostWrite(Lbl + ': ' + Fil + ':' + IStr(Line), ccRed, -1, True);
    LnS := IStr(Line);
    While Length(LnS) < 4 Do LnS := ' ' + LnS;
    HostWrite('Ligne |', ccRed, -1, True);
    HostWrite(LnS + ' |  ' + TrimR(Ln), ccRed, -1, True);
    HostWrite('     | ' + Msg, ccRed, -1, True);
  End
  Else HostWrite(Lbl + ': ' + Msg, ccRed, -1, True);
End;

{ erreur non bloquante d'une applet (Write-Error, chemin introuvable...) }
Procedure WriteErr(Const Msg, Typ, Id, Cat : AnsiString; Const Target : TVal);
Var Rec : TVal; Pref : AnsiString; V : TVal;
Begin
  ExcMsg := Msg; ExcType := Typ; ExcId := Id; ExcCat := Cat; ExcCmd := CurCmd;
  ExcTarget := Target; ExcHasRec := False; ExcStop := False; ExcIsParse := False;
  ExcLine := CurLine; ExcFile := CurFile; ExcLineText := SrcLineText(CurSrc, CurLine);
  ExcScriptTerm := False;
  Pref := CurEA;
  If Pref = '' Then
    If VarFind('ErrorActionPreference', V) Then Pref := ToStr(V);
  Pref := UpStr(Pref);
  PipeErr := True;
  LastOk := False;
  If Pref = 'STOP' Then
  Begin
    ExcScriptTerm := True;
    RaiseNow;
  End;
  If Pref = 'IGNORE' Then Exit;
  Rec := MakeErrRec;
  AddToErrorVar(Rec);
  If Pref = 'SILENTLYCONTINUE' Then Exit;
  Case ErrMode Of
    1 : If ErrList <> Nil Then ListAdd(ErrList^, Rec);
    2 : If CurPipeOut <> Nil Then ListAdd(CurPipeOut^, Rec);
    3 : ;
  Else
    ShowErrorRec(Rec);
  End;
End;

Procedure WriteErrS(Const Msg : AnsiString);
Begin
  WriteErr(Msg, 'WriteErrorException', 'ZeroPowerSheller.Commands.WriteErrorException', 'NotSpecified', NullV);
End;

{ ---------- fonctions et alias ---------- }

Function FuncFind(Const Name : AnsiString) : LongInt;
Var U : AnsiString; K : LongInt;
Begin
  U := UpStr(Name);
  For K := 0 To NFuncs - 1 Do
    If Funcs[K].UName = U Then
    Begin
      FuncFind := K;
      Exit;
    End;
  FuncFind := -1;
End;

Procedure FuncDefine(Const Name : AnsiString; Def : PNode; Const Src : AnsiString; IsFilter : Boolean);
Var K : LongInt;
Begin
  K := FuncFind(Name);
  If K < 0 Then
  Begin
    If NFuncs >= Length(Funcs) Then SetLength(Funcs, NFuncs * 2 + 16);
    K := NFuncs;
    Inc(NFuncs);
  End;
  Funcs[K].Name := Name;
  Funcs[K].UName := UpStr(Name);
  Funcs[K].Def := Def;
  Funcs[K].Src := Src;
  Funcs[K].IsFilter := IsFilter;
End;

Procedure FuncRemove(Const Name : AnsiString);
Var K : LongInt;
Begin
  K := FuncFind(Name);
  If K < 0 Then Exit;
  Funcs[K] := Funcs[NFuncs - 1];
  Dec(NFuncs);
End;

Function AliasFind(Const Name : AnsiString) : LongInt;
Var U : AnsiString; K : LongInt;
Begin
  U := UpStr(Name);
  For K := 0 To NAlias - 1 Do
    If UpStr(AliasN[K]) = U Then
    Begin
      AliasFind := K;
      Exit;
    End;
  AliasFind := -1;
End;

Procedure AliasSet(Const Name, Target : AnsiString);
Var K : LongInt;
Begin
  K := AliasFind(Name);
  If K < 0 Then
  Begin
    If NAlias >= Length(AliasN) Then
    Begin
      SetLength(AliasN, NAlias * 2 + 64);
      SetLength(AliasT, NAlias * 2 + 64);
    End;
    K := NAlias;
    Inc(NAlias);
  End;
  AliasN[K] := Name;
  AliasT[K] := Target;
End;

Procedure AliasRemove(Const Name : AnsiString);
Var K : LongInt;
Begin
  K := AliasFind(Name);
  If K < 0 Then Exit;
  AliasN[K] := AliasN[NAlias - 1];
  AliasT[K] := AliasT[NAlias - 1];
  Dec(NAlias);
End;

{ ---------- variables ---------- }

Function ScopeFor(Op : LongInt) : PScope;
Begin
  Case Op Of
    vsGlobal : ScopeFor := GlobalScope;
    vsScript : If ScriptScope <> Nil Then ScopeFor := ScriptScope Else ScopeFor := GlobalScope;
  Else
    ScopeFor := CurScope;
  End;
End;

Function PathInfoOf(Const P : AnsiString) : TVal;
Var R : TVal;
Begin
  R := VObjNew('System.Management.Automation.PathInfo');
  HSet(R.O, 'Drive', VStr(Copy(P, 1, 1)));
  HSet(R.O, 'Provider', VStr('FileSystem'));
  HSet(R.O, 'ProviderPath', VStr(P));
  HSet(R.O, 'Path', VStr(P));
  R.O^.Data := P;
  PathInfoOf := R;
End;

Function VarValue(N : PNode) : TVal;
Var U, S : AnsiString; R : TVal; K : LongInt; Sc : PScope;
Begin
  U := N^.S2;
  If U = 'TRUE' Then Begin VarValue := VBool(True); Exit; End;
  If U = 'FALSE' Then Begin VarValue := VBool(False); Exit; End;
  If U = 'NULL' Then Begin VarValue := NullV; Exit; End;
  Case N^.Op Of
    vsEnv :
      Begin
        S := PlatGetEnv(N^.S);
        If S = '' Then VarValue := NullV Else VarValue := VStr(S);
        Exit;
      End;
    vsFunction :
      Begin
        K := FuncFind(N^.S);
        If K >= 0 Then VarValue := VSB(Funcs[K].Def, Funcs[K].Src) Else VarValue := NullV;
        Exit;
      End;
    vsGlobal, vsScript :
      Begin
        Sc := ScopeFor(N^.Op);
        K := ScFind(Sc, U);
        If K >= 0 Then VarValue := Sc^.Vals[K] Else VarValue := NullV;
        Exit;
      End;
    vsLocal :
      Begin
        K := ScFind(CurScope, U);
        If K >= 0 Then VarValue := CurScope^.Vals[K] Else VarValue := NullV;
        Exit;
      End;
  End;
  If U = '?' Then Begin VarValue := VBool(LastOk); Exit; End;
  If VarFind(N^.S, R) Then
  Begin
    VarValue := R;
    Exit;
  End;
  If U = 'PWD' Then VarValue := PathInfoOf(CurDirP)
  Else If U = 'PID' Then VarValue := VInt(PlatPid)
  Else VarValue := NullV;
End;

Procedure SetVarNode(N : PNode; Const V : TVal);
Begin
  If N^.S2 = 'NULL' Then Exit;
  Case N^.Op Of
    vsEnv :
      Begin
        If V.K = vkNull Then PlatSetEnv(N^.S, '') Else PlatSetEnv(N^.S, ToStr(V));
      End;
    vsFunction :
      If V.K = vkSB Then FuncDefine(N^.S, V.O^.Node, V.O^.Data, False);
  Else
    ScSet(ScopeFor(N^.Op), N^.S, V);
  End;
End;

{ ---------- valeurs d'index ---------- }

Function IndexValue(Const Obj, Idx : TVal) : TVal;
Var R : TVal; K, I : LongInt;
Begin
  If (Idx.K = vkArr) And (Obj.K <> vkNull) Then
  Begin
    R := VArrNew;
    For K := 0 To Idx.O^.N - 1 Do ArrAdd(R.O, IndexValue(Obj, Idx.O^.Items[K]));
    IndexValue := R;
    Exit;
  End;
  Case Obj.K Of
    vkNull :
      ThrowFull('Impossible d''indexer dans un tableau Null.', 'RuntimeException', 'NullArray', 'InvalidOperation');
    vkArr :
      Begin
        I := ToInt(Idx);
        If I < 0 Then I := I + Obj.O^.N;
        If (I >= 0) And (I < Obj.O^.N) Then IndexValue := Obj.O^.Items[I] Else IndexValue := NullV;
      End;
    vkStr :
      Begin
        I := ToInt(Idx);
        If I < 0 Then I := I + Length(Obj.S);
        If (I >= 0) And (I < Length(Obj.S)) Then IndexValue := VChar(Obj.S[I + 1]) Else IndexValue := NullV;
      End;
    vkHash : IndexValue := HGetV(Obj.O, ToStr(Idx));
    vkObj : IndexValue := GetMember(Obj, ToStr(Idx));
  Else
    I := ToIntDef(Idx, 1);
    If (I = 0) Or (I = -1) Then IndexValue := Obj Else IndexValue := NullV;
  End;
End;

Procedure SetIndex(Const Obj, Idx, V : TVal);
Var I : LongInt;
Begin
  Case Obj.K Of
    vkNull :
      ThrowFull('Impossible d''indexer dans un tableau Null.', 'RuntimeException', 'NullArray', 'InvalidOperation');
    vkArr :
      Begin
        I := ToInt(Idx);
        If I < 0 Then I := I + Obj.O^.N;
        If (I < 0) Or (I >= Obj.O^.N) Then
          ThrowFull('L''index '#130'tait en dehors des limites du tableau.', 'IndexOutOfRangeException', 'IndexOutOfRange',
            'InvalidOperation');
        Obj.O^.Items[I] := V;
      End;
    vkHash : HSet(Obj.O, ToStr(Idx), V);
    vkObj : SetMember(Obj, ToStr(Idx), V);
  Else
    ThrowFull('Impossible d''indexer dans un objet de type ' + TypeNameOf(Obj) + '.', 'RuntimeException', 'CannotIndex',
      'InvalidOperation');
  End;
End;

{ ---------- $_ ---------- }

Procedure SetDollarU(Const V : TVal; Var Sv : TVal; Var Had : Boolean);
Var K : LongInt;
Begin
  K := ScFind(CurScope, '_');
  Had := K >= 0;
  If Had Then Sv := CurScope^.Vals[K] Else Sv := NullV;
  ScSet(CurScope, '_', V);
  ScSet(CurScope, 'PSItem', V);
End;

Procedure RestoreDollarU(Const Sv : TVal; Had : Boolean);
Begin
  If Had Then
  Begin
    ScSet(CurScope, '_', Sv);
    ScSet(CurScope, 'PSItem', Sv);
  End
  Else
  Begin
    ScDel(CurScope, '_');
    ScDel(CurScope, 'PSItem');
  End;
End;

{ ---------- expressions ---------- }

Function NameOfMember(N : PNode) : AnsiString;
Begin
  If N^.B <> Nil Then NameOfMember := ToStr(EvalExpr(N^.B)) Else NameOfMember := N^.S;
End;

Procedure EvalCallArgs(N : PNode; Var A : TValArr; Var NA : LongInt);
Var X : PNode;
Begin
  NA := 0;
  X := N;
  While X <> Nil Do
  Begin
    Inc(NA);
    X := X^.Next;
  End;
  SetLength(A, NA + 1);
  NA := 0;
  X := N;
  While X <> Nil Do
  Begin
    A[NA] := EvalExpr(X);
    Inc(NA);
    X := X^.Next;
  End;
End;

Procedure AssignTo(N : PNode; Const V : TVal); Forward;

Function ExpandStr(N : PNode) : AnsiString;
Var X : PNode; R : AnsiString; V : TVal;
Begin
  R := '';
  X := N^.A;
  While X <> Nil Do
  Begin
    Case X^.T Of
      nConst : R := R + ToStr(X^.V);
      nVar : R := R + ToStr(VarValue(X));
      nSubExpr :
        Begin
          V := ExecStmtsV(X^.A);
          R := R + ToStr(V);
        End;
    Else
      R := R + ToStr(EvalExpr(X));
    End;
    X := X^.Next;
  End;
  ExpandStr := R;
End;

Function IncDec(N : PNode; Pre : Boolean) : TVal;
Var Cur, Nv : TVal;
Begin
  Cur := EvalExpr(N^.A);
  If Cur.K = vkNull Then Cur := VInt(0);
  If N^.Op = 1 Then Nv := OpAddV(Cur, VInt(1)) Else Nv := OpSubV(Cur, VInt(1));
  AssignTo(N^.A, Nv);
  If Pre Then IncDec := Nv Else IncDec := Cur;
End;

{ valeur d'une suite d'instructions dans $( ) }
Function ExecStmtsV(N : PNode) : TVal;
Var L : TList;
Begin
  ListInit(L);
  ExecStmts(N, L);
  ExecStmtsV := ListToVal(L);
End;

Function EvalExpr(N : PNode) : TVal;
Var A, B, R, Obj : TVal; X : PNode; L : TList; Args : TValArr; NA : LongInt; Nm : AnsiString;
Begin
  If N = Nil Then
  Begin
    EvalExpr := NullV;
    Exit;
  End;
  Case N^.T Of
    nConst : EvalExpr := N^.V;
    nVar : EvalExpr := VarValue(N);
    nExpStr : EvalExpr := VStr(ExpandStr(N));
    nArrLit :
      Begin
        R := VArrNew;
        X := N^.A;
        While X <> Nil Do
        Begin
          ArrAdd(R.O, EvalExpr(X));
          X := X^.Next;
        End;
        EvalExpr := R;
      End;
    nArrExpr :
      Begin
        ListInit(L);
        ExecStmts(N^.A, L);
        EvalExpr := ListToArr(L);
      End;
    nSubExpr : EvalExpr := ExecStmtsV(N^.A);
    nParen :
      If N^.A = Nil Then EvalExpr := NullV
      Else If N^.A^.T = nAssign Then
      Begin
        ListInit(L);
        ExecStmt(N^.A, L);
        EvalExpr := EvalExpr(N^.A^.A);
      End
      Else EvalExpr := EvalStmtValue(N^.A);
    nHash :
      Begin
        R := VHashNew;
        X := N^.A;
        While X <> Nil Do
        Begin
          HSet(R.O, ToStr(EvalExpr(X^.A)), EvalStmtValue(X^.B));
          X := X^.Next;
        End;
        EvalExpr := R;
      End;
    nSB : EvalExpr := VSB(N^.A, N^.S);
    nBin :
      Case N^.Op Of
        opAnd :
          Begin
            A := EvalExpr(N^.A);
            If Not ToBool(A) Then EvalExpr := VBool(False)
            Else EvalExpr := VBool(ToBool(EvalExpr(N^.B)));
          End;
        opOr :
          Begin
            A := EvalExpr(N^.A);
            If ToBool(A) Then EvalExpr := VBool(True)
            Else EvalExpr := VBool(ToBool(EvalExpr(N^.B)));
          End;
        opCoalesce :
          Begin
            A := EvalExpr(N^.A);
            If A.K <> vkNull Then EvalExpr := A Else EvalExpr := EvalExpr(N^.B);
          End;
      Else
        A := EvalExpr(N^.A);
        B := EvalExpr(N^.B);
        EvalExpr := BinOp(N^.Op, A, B, (N^.Flags And 1) <> 0);
      End;
    nUn : EvalExpr := UnOp(N^.Op, EvalExpr(N^.A));
    nPostInc : EvalExpr := IncDec(N, False);
    nPreInc : EvalExpr := IncDec(N, True);
    nCast :
      Begin
        A := EvalExpr(N^.A);
        If SameText(N^.S, 'void') Then
        Begin
          R := NullV;
          R.I := -1;
          EvalExpr := R;
        End
        Else EvalExpr := ConvertTo(A, N^.S);
      End;
    nTypeLit : EvalExpr := VType(N^.S);
    nMember :
      Begin
        If ((N^.Flags And 1) <> 0) And (N^.A^.T = nTypeLit) Then
        Begin
          EvalExpr := CallStatic(N^.A^.S, NameOfMember(N), Args, 0, True);
          Exit;
        End;
        Obj := EvalExpr(N^.A);
        If (Obj.K = vkNull) Then
        Begin
          EvalExpr := NullV;
          Exit;
        End;
        If (Obj.K = vkType) And ((N^.Flags And 1) <> 0) Then
        Begin
          EvalExpr := CallStatic(Obj.S, NameOfMember(N), Args, 0, True);
          Exit;
        End;
        EvalExpr := GetMember(Obj, NameOfMember(N));
      End;
    nInvoke :
      Begin
        Nm := NameOfMember(N);
        If ((N^.Flags And 1) <> 0) And (N^.A^.T = nTypeLit) Then
        Begin
          EvalCallArgs(N^.C, Args, NA);
          R := CallStatic(N^.A^.S, Nm, Args, NA, False);
        End
        Else
        Begin
          Obj := EvalExpr(N^.A);
          If (Obj.K = vkNull) And ((N^.Flags And 2) <> 0) Then
          Begin
            EvalExpr := NullV;
            Exit;
          End;
          EvalCallArgs(N^.C, Args, NA);
          If (Obj.K = vkType) And ((N^.Flags And 1) <> 0) Then R := CallStatic(Obj.S, Nm, Args, NA, False)
          Else R := CallMethod(Obj, Nm, Args, NA);
        End;
        If R.K = vkNull Then R.I := -1;
        EvalExpr := R;
      End;
    nIndex :
      Begin
        Obj := EvalExpr(N^.A);
        EvalExpr := IndexValue(Obj, EvalStmtValue(N^.B));
      End;
    nTernary :
      If ToBool(EvalExpr(N^.A)) Then EvalExpr := EvalExpr(N^.B) Else EvalExpr := EvalExpr(N^.C);
    nSplat : EvalExpr := VarGet(N^.S);
    nPipe, nAssign, nChain, nIf, nSwitch, nForeach, nFor, nWhile, nDo, nTry :
      EvalExpr := EvalStmtValue(N);
  Else
    ThrowFull('Expression non prise en charge (noeud ' + IStr(N^.T) + ').', 'RuntimeException', 'Internal', 'NotImplemented');
    EvalExpr := NullV;
  End;
End;

{ valeur d'une instruction : une expression seule garde ses tableaux,
  une commande rend $null, un objet ou un tableau }
Function EvalStmtValue(N : PNode) : TVal;
Var L : TList;
Begin
  If N = Nil Then
  Begin
    EvalStmtValue := NullV;
    Exit;
  End;
  If (N^.T = nPipe) And (N^.A^.Next = Nil) And (N^.A^.T <> nCmd) And (N^.C = Nil) Then
  Begin
    EvalStmtValue := EvalExpr(N^.A);
    Exit;
  End;
  If N^.T >= nConst Then
  Begin
    EvalStmtValue := EvalExpr(N);
    Exit;
  End;
  ListInit(L);
  ExecStmt(N, L);
  EvalStmtValue := ListToVal(L);
End;

{ ---------- affectation ---------- }

Procedure AssignTo(N : PNode; Const V : TVal);
Var Obj, Idx, Rest : TVal; X : PNode; K, Cnt, I : LongInt; Nm : AnsiString;
Begin
  Case N^.T Of
    nVar : SetVarNode(N, V);
    nCast :
      If N^.A^.T = nVar Then SetVarNode(N^.A, ConvertTo(V, N^.S))
      Else AssignTo(N^.A, ConvertTo(V, N^.S));
    nMember :
      Begin
        Nm := NameOfMember(N);
        If ((N^.Flags And 1) <> 0) Then
        Begin
          { [Console]::ForegroundColor = ... }
          If N^.A^.T = nTypeLit Then
            If (NormType(N^.A^.S) = 'console') Then
            Begin
              If SameText(Nm, 'ForegroundColor') And (ColorOf(ToStr(V)) >= 0) Then HostFg := ColorOf(ToStr(V));
              If SameText(Nm, 'BackgroundColor') And (ColorOf(ToStr(V)) >= 0) Then HostBg := ColorOf(ToStr(V));
            End;
          Exit;
        End;
        Obj := EvalExpr(N^.A);
        If IsType(Obj, 'System.Management.Automation.Host.PSHostRawUserInterface') Then
        Begin
          If SameText(Nm, 'ForegroundColor') And (ColorOf(ToStr(V)) >= 0) Then HostFg := ColorOf(ToStr(V));
          If SameText(Nm, 'BackgroundColor') And (ColorOf(ToStr(V)) >= 0) Then HostBg := ColorOf(ToStr(V));
          If UseColor Then ConOut(ColorSeq(-1, -1));
        End;
        SetMember(Obj, Nm, V);
      End;
    nIndex :
      Begin
        Obj := EvalExpr(N^.A);
        Idx := EvalStmtValue(N^.B);
        SetIndex(Obj, Idx, V);
      End;
    nArrLit :
      Begin
        Cnt := 0;
        X := N^.A;
        While X <> Nil Do
        Begin
          Inc(Cnt);
          X := X^.Next;
        End;
        X := N^.A;
        I := 0;
        K := 0;
        While X <> Nil Do
        Begin
          If V.K <> vkArr Then
          Begin
            If K = 0 Then AssignTo(X, V) Else AssignTo(X, NullV);
          End
          Else If (X^.Next = Nil) And (V.O^.N - I > 1) Then
          Begin
            Rest := VArrNew;
            While I < V.O^.N Do
            Begin
              ArrAdd(Rest.O, V.O^.Items[I]);
              Inc(I);
            End;
            AssignTo(X, Rest);
          End
          Else
          Begin
            If I < V.O^.N Then AssignTo(X, V.O^.Items[I]) Else AssignTo(X, NullV);
            Inc(I);
          End;
          Inc(K);
          X := X^.Next;
        End;
      End;
  Else
    ThrowFull('La partie gauche d''une affectation doit '#136'tre une variable.', 'RuntimeException', 'InvalidLeftHandSide',
      'InvalidOperation');
  End;
End;

Procedure DoAssign(N : PNode);
Var V, Cur : TVal;
Begin
  V := EvalStmtValue(N^.B);
  If (V.K = vkNull) Then V.I := 0;
  If N^.Op <> 0 Then
  Begin
    Cur := EvalExpr(N^.A);
    Case N^.Op Of
      1 : V := OpAddV(Cur, V);
      2 : V := OpSubV(Cur, V);
      3 : V := OpMulV(Cur, V);
      4 : V := OpDivV(Cur, V);
      5 : V := OpModV(Cur, V);
      6 : If Cur.K <> vkNull Then Exit;
    End;
  End;
  AssignTo(N^.A, V);
End;

{ ---------- instructions ---------- }

Function LoopFlow(N : PNode; Var Brk : Boolean) : Boolean;
{ apres le corps d'une boucle : True si la boucle continue }
Begin
  Brk := False;
  LoopFlow := True;
  Case Flow Of
    fNone : ;
    fBreak :
      Begin
        If (FlowLabel = '') Or SameText(FlowLabel, N^.S) Then Flow := fNone;
        Brk := True;
        LoopFlow := False;
      End;
    fContinue :
      Begin
        If (FlowLabel = '') Or SameText(FlowLabel, N^.S) Then Flow := fNone
        Else
        Begin
          Brk := True;
          LoopFlow := False;
        End;
      End;
  Else
    Brk := True;
    LoopFlow := False;
  End;
End;

Function CondTrue(N : PNode) : Boolean;
Begin
  CondTrue := ToBool(EvalStmtValue(N));
End;

Procedure ExecForeach(N : PNode; Var Out : TList);
Var Coll, Item : TVal; K, A, B, St : LongInt; Brk : Boolean; E : PNode;
Begin
  E := N^.A;
  { 1..n sans creer le tableau }
  If (E <> Nil) And (E^.T = nPipe) And (E^.A^.Next = Nil) And (E^.A^.T = nBin) And (E^.A^.Op = opRange) And (E^.C = Nil) Then
  Begin
    Coll := EvalExpr(E^.A^.A);
    Item := EvalExpr(E^.A^.B);
    If IsNumV(Coll) And IsNumV(Item) Then
    Begin
      A := ToInt(Coll);
      B := ToInt(Item);
      If A <= B Then St := 1 Else St := -1;
      K := A;
      While True Do
      Begin
        CheckBreak;
        ScSet(CurScope, N^.S2, VInt(K));
        ExecStmts(N^.B, Out);
        If Not LoopFlow(N, Brk) Then Break;
        If K = B Then Break;
        K := K + St;
      End;
      Exit;
    End;
  End;
  Coll := EvalStmtValue(E);
  If Coll.K = vkNull Then Exit;
  If Coll.K <> vkArr Then
  Begin
    ScSet(CurScope, N^.S2, Coll);
    ExecStmts(N^.B, Out);
    LoopFlow(N, Brk);
    Exit;
  End;
  GcPushRoot(Coll);
  Try
    K := 0;
    While K < Coll.O^.N Do
    Begin
      CheckBreak;
      ScSet(CurScope, N^.S2, Coll.O^.Items[K]);
      ExecStmts(N^.B, Out);
      If Not LoopFlow(N, Brk) Then Break;
      Inc(K);
    End;
  Finally
    GcPopRoot;
  End;
End;

Function SwitchMatch(N, C : PNode; Const Item : TVal) : Boolean;
Var P : TVal; CaseS : Boolean; Rx : PRegex; Sv : TVal; Had : Boolean;
Begin
  CaseS := (N^.Op And 8) <> 0;
  If C^.A^.T = nSB Then
  Begin
    SetDollarU(Item, Sv, Had);
    Try
      SwitchMatch := ToBool(ExecStmtsV(C^.A^.A^.D));
    Finally
      RestoreDollarU(Sv, Had);
    End;
    Exit;
  End;
  P := EvalExpr(C^.A);
  If (N^.Op And 1) <> 0 Then
  Begin
    Rx := RxCompile(ToStr(P), RxOptsFor(CaseS));
    SwitchMatch := RxSearch(Rx, ToStr(Item), 1);
    If RxSearch(Rx, ToStr(Item), 1) Then SetMatches(Rx, ToStr(Item));
  End
  Else If (N^.Op And 2) <> 0 Then SwitchMatch := WildMatch(ToStr(P), ToStr(Item), CaseS)
  Else If (Item.K = vkStr) Or (P.K = vkStr) Then
  Begin
    If CaseS Then SwitchMatch := ToStr(Item) = ToStr(P) Else SwitchMatch := SameText(ToStr(Item), ToStr(P));
  End
  Else SwitchMatch := EqVals(Item, P, CaseS);
End;

Procedure ExecSwitch(N : PNode; Var Out : TList);
Var V, Item, Sv : TVal; Items : TValArr; NI, K : LongInt; C, Def : PNode; Matched, Had, Stop : Boolean;
    Txt : AnsiString; Ok : Boolean; Lines : TStrArr;
Begin
  If (N^.Op And 16) <> 0 Then
  Begin
    Txt := ReadFileStr(FullPathOf(ToStr(EvalExpr(N^.A))), Ok);
    If Not Ok Then
      ThrowFull('Impossible de trouver le fichier ' + ToStr(EvalExpr(N^.A)) + '.', 'ItemNotFoundException', 'PathNotFound', 'ObjectNotFound');
    SplitLines(TextIn(Txt), Lines);
    V := VArrNew;
    For K := 0 To Length(Lines) - 1 Do ArrAdd(V.O, VStr(Lines[K]));
  End
  Else V := EvalStmtValue(N^.A);
  If V.K = vkArr Then
  Begin
    NI := V.O^.N;
    SetLength(Items, NI + 1);
    For K := 0 To NI - 1 Do Items[K] := V.O^.Items[K];
  End
  Else
  Begin
    NI := 1;
    SetLength(Items, 1);
    Items[0] := V;
  End;
  Def := Nil;
  C := N^.B;
  While C <> Nil Do
  Begin
    If C^.Flags = 1 Then Def := C;
    C := C^.Next;
  End;
  SetDollarU(NullV, Sv, Had);
  Try
    Stop := False;
    For K := 0 To NI - 1 Do
    Begin
      Item := Items[K];
      ScSet(CurScope, '_', Item);
      ScSet(CurScope, 'PSItem', Item);
      Matched := False;
      C := N^.B;
      While C <> Nil Do
      Begin
        If (C^.Flags <> 1) And SwitchMatch(N, C, Item) Then
        Begin
          Matched := True;
          ExecStmts(C^.B, Out);
          If Flow = fBreak Then
          Begin
            If (FlowLabel = '') Or SameText(FlowLabel, N^.S) Then Flow := fNone;
            Stop := True;
            Break;
          End;
          If Flow = fContinue Then
          Begin
            If (FlowLabel = '') Or SameText(FlowLabel, N^.S) Then Flow := fNone Else Stop := True;
            Break;
          End;
          If Flow <> fNone Then
          Begin
            Stop := True;
            Break;
          End;
        End;
        C := C^.Next;
      End;
      If Stop Then Break;
      If (Not Matched) And (Def <> Nil) Then
      Begin
        ExecStmts(Def^.B, Out);
        If Flow = fBreak Then
        Begin
          If (FlowLabel = '') Or SameText(FlowLabel, N^.S) Then Flow := fNone;
          Break;
        End;
        If Flow = fContinue Then
        Begin
          If (FlowLabel = '') Or SameText(FlowLabel, N^.S) Then Flow := fNone Else Break;
        End;
        If Flow <> fNone Then Break;
      End;
    End;
  Finally
    RestoreDollarU(Sv, Had);
  End;
End;

{ le type d'exception T correspond-il au type attrape C (majuscules) ? }
Function ExcMatches(Const C0, T0 : AnsiString) : Boolean;
Var C, T : AnsiString; K : LongInt;
Const
  Pairs : Array[0..23] Of String[40] = (
    'ITEMNOTFOUNDEXCEPTION', 'SESSIONSTATEEXCEPTION',
    'SESSIONSTATEEXCEPTION', 'RUNTIMEEXCEPTION',
    'FILENOTFOUNDEXCEPTION', 'IOEXCEPTION',
    'DIRECTORYNOTFOUNDEXCEPTION', 'IOEXCEPTION',
    'IOEXCEPTION', 'SYSTEMEXCEPTION',
    'DIVIDEBYZEROEXCEPTION', 'ARITHMETICEXCEPTION',
    'ARITHMETICEXCEPTION', 'SYSTEMEXCEPTION',
    'PSINVALIDCASTEXCEPTION', 'INVALIDCASTEXCEPTION',
    'ARGUMENTOUTOFRANGEEXCEPTION', 'ARGUMENTEXCEPTION',
    'ARGUMENTEXCEPTION', 'SYSTEMEXCEPTION',
    'WEBEXCEPTION', 'INVALIDOPERATIONEXCEPTION',
    'HTTPRESPONSEEXCEPTION', 'HTTPREQUESTEXCEPTION');
Begin
  C := UpStr(C0);
  K := Length(C);
  While (K > 0) And (C[K] <> '.') Do Dec(K);
  C := Copy(C, K + 1, Length(C));
  T := UpStr(T0);
  K := Length(T);
  While (K > 0) And (T[K] <> '.') Do Dec(K);
  T := Copy(T, K + 1, Length(T));
  ExcMatches := True;
  If (C = 'EXCEPTION') Or (C = 'SYSTEMEXCEPTION') Or (C = 'RUNTIMEEXCEPTION') Or (C = T) Then Exit;
  K := 0;
  While K < 24 Do
  Begin
    If Pairs[K] = T Then
    Begin
      T := Pairs[K + 1];
      If T = C Then Exit;
      K := 0;
      Continue;
    End;
    K := K + 2;
  End;
  ExcMatches := False;
End;

Function CatchMatches(C : PNode; Const T : AnsiString) : Boolean;
Var L : TStrArr; K : LongInt;
Begin
  If C^.S = '' Then
  Begin
    CatchMatches := True;
    Exit;
  End;
  SplitChar(C^.S, ',', L);
  For K := 0 To Length(L) - 1 Do
    If (L[K] <> '') And ExcMatches(L[K], T) Then
    Begin
      CatchMatches := True;
      Exit;
    End;
  CatchMatches := False;
End;

Procedure ExecTry(N : PNode; Var Out : TList);
Var C : PNode; Rec, Sv : TVal; Had : Boolean; ES : TExcSave; SvFlow : LongInt; SvLabel : AnsiString;
Begin
  Try
    Inc(TryDepth);
    Try
      ExecStmts(N^.A, Out);
      Dec(TryDepth);
    Except
      Dec(TryDepth);
      If IsInternalExc Then RaiseNow;
      Rec := MakeErrRec;
      C := N^.B;
      While C <> Nil Do
      Begin
        If CatchMatches(C, ShortType(TypeNameOf(HGetV(Rec.O, 'Exception')))) Then Break;
        C := C^.Next;
      End;
      If C = Nil Then RaiseNow;
      AddToErrorVar(Rec);
      SetDollarU(Rec, Sv, Had);
      Try
        ExecStmts(C^.A, Out);
      Finally
        RestoreDollarU(Sv, Had);
      End;
    End;
  Finally
    If N^.C <> Nil Then
    Begin
      SaveExc(ES);
      SvFlow := Flow;
      SvLabel := FlowLabel;
      Flow := fNone;
      ExecStmts(N^.C, Out);
      If Flow = fNone Then
      Begin
        Flow := SvFlow;
        FlowLabel := SvLabel;
      End;
      RestoreExc(ES);
    End;
  End;
End;

Procedure ExecThrow(N : PNode);
Var V, Ex : TVal;
Begin
  If N^.A = Nil Then
  Begin
    V := VarGet('_');
    If IsType(V, tnErr) Then
    Begin
      ExcRec := V;
      ExcHasRec := True;
      ExcStop := False;
      ExcIsParse := False;
      Ex := HGetV(V.O, 'Exception');
      ExcMsg := ToStr(HGetV(Ex.O, 'Message'));
      ExcType := ShortType(TypeNameOf(Ex));
      ExcId := 'Rethrow';
      ExcScriptTerm := True;
      RaiseNow;
    End;
    ThrowFull('ScriptHalted', 'RuntimeException', 'ScriptHalted', 'OperationStopped');
  End;
  V := EvalStmtValue(N^.A);
  ExcScriptTerm := True;
  If IsType(V, tnErr) Then
  Begin
    Ex := HGetV(V.O, 'Exception');
    ExcMsg := ToStr(HGetV(Ex.O, 'Message'));
    ExcType := ShortType(TypeNameOf(Ex));
    ExcId := ToStr(HGetV(V.O, 'FullyQualifiedErrorId'));
    ExcCat := 'OperationStopped';
    ExcRec := V;
    ExcHasRec := True;
    ExcStop := False;
    ExcIsParse := False;
    RaiseNow;
  End;
  If (V.K = vkObj) And (Pos('Exception', V.O^.TypeName) > 0) Then
  Begin
    CurLine := N^.Line;
    ExcScriptTerm := True;
    ThrowFull(ToStr(HGetV(V.O, 'Message')), ShortType(V.O^.TypeName), ToStr(HGetV(V.O, 'Message')), 'OperationStopped');
  End;
  CurLine := N^.Line;
  ExcTarget := V;
  ThrowFull(ToStr(V), 'RuntimeException', ToStr(V), 'OperationStopped');
End;

Procedure ExecStmt0(N : PNode; Var Out : TList);
Var Brk : Boolean; V : TVal; X : PNode; Done : Boolean;
Begin
  If N = Nil Then Exit;
  CurLine := N^.Line;
  Case N^.T Of
    nPipe : RunPipe(N, Out);
    nAssign : DoAssign(N);
    nStmts : ExecStmts(N, Out);
    nChain :
      Begin
        ExecStmt(N^.A, Out);
        If Flow <> fNone Then Exit;
        If (N^.Op = 1) = LastOk Then ExecStmt(N^.B, Out);
      End;
    nIf :
      Begin
        Done := False;
        X := N^.A;
        While X <> Nil Do
        Begin
          If CondTrue(X^.A) Then
          Begin
            ExecStmts(X^.B, Out);
            Done := True;
            Break;
          End;
          X := X^.Next;
        End;
        If (Not Done) And (N^.B <> Nil) Then ExecStmts(N^.B, Out);
      End;
    nWhile :
      While True Do
      Begin
        CheckBreak;
        If Not CondTrue(N^.A) Then Break;
        ExecStmts(N^.B, Out);
        If Not LoopFlow(N, Brk) Then Break;
      End;
    nDo :
      While True Do
      Begin
        CheckBreak;
        ExecStmts(N^.A, Out);
        If Not LoopFlow(N, Brk) Then Break;
        If N^.Op = 0 Then
        Begin
          If Not CondTrue(N^.B) Then Break;
        End
        Else If CondTrue(N^.B) Then Break;
      End;
    nFor :
      Begin
        If N^.A <> Nil Then ExecStmt(N^.A, Out);
        While True Do
        Begin
          CheckBreak;
          If N^.B <> Nil Then
            If Not CondTrue(N^.B) Then Break;
          ExecStmts(N^.D, Out);
          If Not LoopFlow(N, Brk) Then Break;
          If N^.C <> Nil Then
          Begin
            If (N^.C^.T = nPipe) And (N^.C^.A^.Next = Nil) And (N^.C^.A^.T <> nCmd) Then EvalExpr(N^.C^.A)
            Else EvalStmtValue(N^.C);
          End;
        End;
      End;
    nForeach : ExecForeach(N, Out);
    nSwitch : ExecSwitch(N, Out);
    nFunc : FuncDefine(N^.S, N^.A, N^.S2, N^.Op = 1);
    nTry : ExecTry(N, Out);
    nThrow : ExecThrow(N);
    nReturn :
      Begin
        If N^.A <> Nil Then ExecStmt(N^.A, Out);
        Flow := fReturn;
      End;
    nExit :
      Begin
        ExitCodeV := 0;
        If N^.A <> Nil Then
        Begin
          V := EvalStmtValue(N^.A);
          ExitCodeV := ToIntDef(V, 0);
        End;
        Flow := fExit;
      End;
    nBreak :
      Begin
        Flow := fBreak;
        FlowLabel := N^.S;
      End;
    nContinue :
      Begin
        Flow := fContinue;
        FlowLabel := N^.S;
      End;
    nTrap, nEmpty : ;
  Else
    V := EvalExpr(N);
    ListAddEnum(Out, V);
  End;
End;

{ instruction : le nom de l'applet en cours ne doit pas rester celui
  d'une commande precedente (messages d'erreur) }
Procedure ExecStmt(N : PNode; Var Out : TList);
Var SvC : AnsiString;
Begin
  SvC := CurCmd;
  CurCmd := '';
  ExecStmt0(N, Out);
  CurCmd := SvC;
End;

{ erreur qui arrete l'instruction : affichee, l'execution continue }
Procedure HandleStmtError;
Var Rec : TVal;
Begin
  Rec := MakeErrRec;
  AddToErrorVar(Rec);
  LastOk := False;
  PipeErr := True;
  Case ErrMode Of
    1 : If ErrList <> Nil Then ListAdd(ErrList^, Rec);
    2 : If CurPipeOut <> Nil Then ListAdd(CurPipeOut^, Rec);
    3 : ;
  Else
    ShowErrorRec(Rec);
  End;
End;

Procedure ExecStmts(N : PNode; Var Out : TList);
Var X, Trap : PNode; Rec, Sv : TVal; Had : Boolean; ES : TExcSave;
Begin
  If N = Nil Then Exit;
  If N^.T <> nStmts Then
  Begin
    ExecStmt(N, Out);
    Exit;
  End;
  Trap := Nil;
  X := N^.A;
  While X <> Nil Do
  Begin
    If X^.T = nTrap Then Trap := X;
    X := X^.Next;
  End;
  X := N^.A;
  While X <> Nil Do
  Begin
    If (TryDepth = 0) Or (Trap <> Nil) Then
    Begin
      Try
        ExecStmt(X, Out);
      Except
        If IsInternalExc Or ExcIsParse And ExcIncomplete Then RaiseNow;
        If Trap <> Nil Then
        Begin
          SaveExc(ES);
          Rec := MakeErrRec;
          SetDollarU(Rec, Sv, Had);
          Try
            Flow := fNone;
            ExecStmts(Trap^.A, Out);
          Finally
            RestoreDollarU(Sv, Had);
          End;
          If Flow = fBreak Then
          Begin
            Flow := fNone;
            RestoreExc(ES);
            RaiseNow;
          End;
          If Flow = fContinue Then Flow := fNone
          Else
          Begin
            RestoreExc(ES);
            HandleStmtError;
          End;
        End
        Else
        Begin
          If ExcScriptTerm Then RaiseNow;
          HandleStmtError;
        End;
      End;
    End
    Else ExecStmt(X, Out);
    If Flow <> fNone Then Exit;
    X := X^.Next;
  End;
End;

{ ---------- liaison des parametres ---------- }

Var
  SpecCache : Array Of TSpecSet;
  SpecDone : Array Of Boolean;

Procedure SpecAdd(Var SS : TSpecSet; Const CanonP, AliasesP : AnsiString; PosP : LongInt; SwP, RemP : Boolean; NodeP : PNode);
Var L : TStrArr; K, I : LongInt;
Begin
  If SS.N >= Length(SS.P) Then SetLength(SS.P, SS.N * 2 + 16);
  I := SS.N;
  SS.P[I].Canon := CanonP;
  SetLength(SS.P[I].Names, 1);
  SS.P[I].Names[0] := UpStr(CanonP);
  SS.P[I].NN := 1;
  If AliasesP <> '' Then
  Begin
    SplitChar(AliasesP, ',', L);
    For K := 0 To Length(L) - 1 Do
      If TrimS(L[K]) <> '' Then
      Begin
        SetLength(SS.P[I].Names, SS.P[I].NN + 1);
        SS.P[I].Names[SS.P[I].NN] := UpStr(TrimS(L[K]));
        Inc(SS.P[I].NN);
      End;
  End;
  SS.P[I].Pos := PosP;
  SS.P[I].Sw := SwP;
  SS.P[I].Rem := RemP;
  SS.P[I].Node := NodeP;
  Inc(SS.N);
End;

Const
  CommonSpec = 'ErrorAction,EA;WarningAction,WA;InformationAction,InfA;ErrorVariable,EV;WarningVariable,WV;' +
    'InformationVariable,IV;OutVariable,OV;OutBuffer,OB;PipelineVariable,PV;Verbose,VB!;Debug,DB!;WhatIf,WI!;' +
    'Confirm,CF!;ProgressAction,PROGA';

{ texte de specification : Nom,Alias=pos!* ; ... }
Procedure ParseSpec(Const Spec : AnsiString; Var SS : TSpecSet);
Var Items : TStrArr; K, P, Ps : LongInt; It, Nm, Al : AnsiString; Sw, Rem : Boolean;
Begin
  SplitChar(Spec, ';', Items);
  For K := 0 To Length(Items) - 1 Do
  Begin
    It := TrimS(Items[K]);
    If It = '' Then Continue;
    Sw := False; Rem := False; Ps := -1;
    While (It <> '') And (It[Length(It)] In ['!', '*']) Do
    Begin
      If It[Length(It)] = '!' Then Sw := True Else Rem := True;
      Delete(It, Length(It), 1);
    End;
    P := Pos('=', It);
    If P > 0 Then
    Begin
      Ps := ToIntDef(VStr(Copy(It, P + 1, Length(It))), -1);
      It := Copy(It, 1, P - 1);
    End;
    P := Pos(',', It);
    If P > 0 Then
    Begin
      Nm := Copy(It, 1, P - 1);
      Al := Copy(It, P + 1, Length(It));
    End
    Else
    Begin
      Nm := It;
      Al := '';
    End;
    SpecAdd(SS, Nm, Al, Ps, Sw, Rem, Nil);
  End;
End;

Procedure CmdletSpecSet(Id : LongInt; Var SS : TSpecSet);
Begin
  If Id >= Length(SpecCache) Then
  Begin
    SetLength(SpecCache, Id + 64);
    SetLength(SpecDone, Id + 64);
  End;
  If Not SpecDone[Id] Then
  Begin
    FillChar(SpecCache[Id], SizeOf(TSpecSet), 0);
    ParseSpec(CmdletSpecOf(Id), SpecCache[Id]);
    ParseSpec(CommonSpec, SpecCache[Id]);
    SpecCache[Id].Adv := True;
    SpecDone[Id] := True;
  End;
  SS := SpecCache[Id];
End;

{ specification d'une fonction (param()) }
Procedure FuncSpecSet(Def : PNode; Var SS : TSpecSet);
Var P : PNode; Explicit : Boolean; Pos_ : LongInt; Al : AnsiString;
Begin
  FillChar(SS, SizeOf(TSpecSet), 0);
  SS.Adv := (Def^.Flags And 1) <> 0;
  Explicit := False;
  P := Def^.A;
  While P <> Nil Do
  Begin
    If P^.Op > 0 Then Explicit := True;
    If (P^.Flags And (pfMandatory Or pfPipe Or pfPipeProp Or pfRemaining)) <> 0 Then SS.Adv := True;
    P := P^.Next;
  End;
  Pos_ := 0;
  P := Def^.A;
  While P <> Nil Do
  Begin
    If P^.V.K = vkStr Then Al := P^.V.S Else Al := '';
    If Explicit Then
      SpecAdd(SS, P^.S, Al, P^.Op - 1, (P^.Flags And pfSwitch) <> 0, (P^.Flags And pfRemaining) <> 0, P)
    Else If ((P^.Flags And pfSwitch) <> 0) Then
      SpecAdd(SS, P^.S, Al, -1, True, False, P)
    Else
    Begin
      SpecAdd(SS, P^.S, Al, Pos_, False, (P^.Flags And pfRemaining) <> 0, P);
      Inc(Pos_);
    End;
    P := P^.Next;
  End;
  If SS.Adv Then ParseSpec(CommonSpec, SS);
End;

Function FindParam(Const SS : TSpecSet; Const Name : AnsiString; Var Ambig : Boolean) : LongInt;
Var U : AnsiString; K, J, Found : LongInt;
Begin
  U := UpStr(Name);
  Ambig := False;
  For K := 0 To SS.N - 1 Do
    For J := 0 To SS.P[K].NN - 1 Do
      If SS.P[K].Names[J] = U Then
      Begin
        FindParam := K;
        Exit;
      End;
  Found := -1;
  For K := 0 To SS.N - 1 Do
    For J := 0 To SS.P[K].NN - 1 Do
      If Copy(SS.P[K].Names[J], 1, Length(U)) = U Then
      Begin
        If (Found >= 0) And (Found <> K) Then Ambig := True;
        Found := K;
      End;
  If Ambig Then Found := -1;
  FindParam := Found;
End;

Procedure ThrowBind(Const Msg, Id : AnsiString);
Begin
  ExcScriptTerm := False;
  ThrowFull(Msg, 'ParameterBindingException', Id, 'InvalidArgument');
End;

{ lie les arguments : B (table des parametres lies), Extra (positionnels
  et parametres inconnus pour $args si la fonction n'est pas avancee) }
Procedure BindArgs(Const SS : TSpecSet; Var AL : TArgList; Const B : TVal; Var Extra : TList; Const CmdName : AnsiString);
Var K, P, J, NP : LongInt; Ambig : Boolean; It : TArgItem; Pos_ : TValArr; Used : Array Of Boolean; V, Arr : TVal;
    RemIdx : LongInt;
Begin
  SetLength(Pos_, AL.N + 1);
  NP := 0;
  K := 0;
  While K < AL.N Do
  Begin
    It := AL.A[K];
    If It.Name <> '' Then
    Begin
      P := FindParam(SS, It.Name, Ambig);
      If P < 0 Then
      Begin
        If Ambig Then
          ThrowBind('Impossible de traiter le param'#138'tre, car le nom de param'#138'tre ' + #174 + ' ' + It.Name + ' ' + #175 + ' est ambigu.', 'AmbiguousParameter');
        If Not SS.Adv Then
        Begin
          ListAdd(Extra, VStr('-' + It.Name));
          If It.HasV Then ListAdd(Extra, It.V);
          Inc(K);
          Continue;
        End;
        ThrowBind('Impossible de trouver un param'#138'tre correspondant au nom ' + #174 + ' ' + It.Name + ' ' + #175 + '.', 'NamedParameterNotFound');
      End;
      If SS.P[P].Sw Then
      Begin
        If It.HasV Then V := VBool(ToBool(It.V)) Else V := VBool(True);
      End
      Else If It.HasV Then V := It.V
      Else If (K + 1 < AL.N) And (AL.A[K + 1].Name = '') Then
      Begin
        Inc(K);
        V := AL.A[K].V;
      End
      Else
        ThrowBind('Argument manquant pour le param'#138'tre ' + #174 + ' ' + SS.P[P].Canon + ' ' + #175 + '. Sp'#130'cifiez un argument et r'#130'essayez.', 'MissingArgument');
      HSet(B.O, SS.P[P].Canon, V);
    End
    Else
    Begin
      Pos_[NP] := It.V;
      Inc(NP);
    End;
    Inc(K);
  End;
  { positionnels }
  SetLength(Used, SS.N + 1);
  For K := 0 To SS.N - 1 Do Used[K] := HFind(B.O, SS.P[K].Canon) >= 0;
  RemIdx := -1;
  For K := 0 To SS.N - 1 Do
    If SS.P[K].Rem And Not Used[K] Then RemIdx := K;
  J := 0;
  While J < NP Do
  Begin
    P := -1;
    For K := 0 To SS.N - 1 Do
      If (Not Used[K]) And (SS.P[K].Pos >= 0) And Not SS.P[K].Sw Then
        If (P < 0) Or (SS.P[K].Pos < SS.P[P].Pos) Then P := K;
    If (P >= 0) And (P = RemIdx) Then P := -1;
    If P < 0 Then Break;
    HSet(B.O, SS.P[P].Canon, Pos_[J]);
    Used[P] := True;
    Inc(J);
  End;
  If J < NP Then
  Begin
    If RemIdx >= 0 Then
    Begin
      If NP - J = 1 Then HSet(B.O, SS.P[RemIdx].Canon, Pos_[J])
      Else
      Begin
        Arr := VArrNew;
        While J < NP Do
        Begin
          ArrAdd(Arr.O, Pos_[J]);
          Inc(J);
        End;
        HSet(B.O, SS.P[RemIdx].Canon, Arr);
      End;
    End
    Else If Not SS.Adv Then
    Begin
      While J < NP Do
      Begin
        ListAdd(Extra, Pos_[J]);
        Inc(J);
      End;
    End
    Else
      ThrowBind('Impossible de trouver un param'#138'tre positionnel acceptant l''argument ' + #174 + ' ' + ToStr(Pos_[J]) + ' ' + #175 + '.',
        'PositionalParameterNotFound');
  End;
  If CmdName = '' Then ;
End;

{ ---------- arguments d'une commande ---------- }

Procedure ArgAdd(Var AL : TArgList; Const Name : AnsiString; Const V : TVal; HasV, Raw : Boolean);
Begin
  If AL.N >= Length(AL.A) Then SetLength(AL.A, AL.N * 2 + 8);
  AL.A[AL.N].Name := Name;
  AL.A[AL.N].V := V;
  AL.A[AL.N].HasV := HasV;
  AL.A[AL.N].Raw := Raw;
  Inc(AL.N);
End;

Function EvalArgValue(N : PNode) : TVal;
Var R : TVal; X : PNode;
Begin
  If N^.T = nArrLit Then
  Begin
    R := VArrNew;
    X := N^.A;
    While X <> Nil Do
    Begin
      ArrAdd(R.O, EvalArgValue(X));
      X := X^.Next;
    End;
    EvalArgValue := R;
    Exit;
  End;
  EvalArgValue := EvalExpr(N);
End;

Procedure EvalArgs(Cmd : PNode; Var AL : TArgList);
Var X : PNode; V : TVal; K : LongInt;
Begin
  AL.N := 0;
  X := Cmd^.B;
  While X <> Nil Do
  Begin
    Case X^.Op Of
      0 : ArgAdd(AL, '', EvalArgValue(X^.A), True, False);
      1 :
        If X^.A <> Nil Then ArgAdd(AL, X^.S, EvalArgValue(X^.A), True, False)
        Else ArgAdd(AL, X^.S, NullV, False, False);
      2 :
        Begin
          V := VarGet(X^.S);
          If V.K = vkHash Then
          Begin
            For K := 0 To V.O^.N - 1 Do ArgAdd(AL, V.O^.Keys[K], V.O^.Items[K], True, False);
          End
          Else If V.K = vkArr Then
          Begin
            For K := 0 To V.O^.N - 1 Do ArgAdd(AL, '', V.O^.Items[K], True, False);
          End
          Else If V.K <> vkNull Then ArgAdd(AL, '', V, True, False);
        End;
      3 : ;
      4 : ArgAdd(AL, '', X^.A^.V, True, True);
    End;
    X := X^.Next;
  End;
End;

{ ---------- resolution des commandes ---------- }

Function PathSepChar : Char;
Begin
{$IFDEF OS2PC}
  PathSepChar := ';';
{$ELSE}
  PathSepChar := ':';
{$ENDIF}
End;

Function HasPathChars(Const S : AnsiString) : Boolean;
Begin
  HasPathChars := (Pos('\', S) > 0) Or (Pos('/', S) > 0) Or (Pos(':', S) > 0);
End;

{ cherche un programme ou un script ; rend le chemin complet ou '' }
Function FindExternal(Const Name : AnsiString) : AnsiString;
Const Exts : Array[0..4] Of String[4] = ('.PS1', '.EXE', '.COM', '.CMD', '.BAT');
Var Dirs : TStrArr; K, J : LongInt; P, Base : AnsiString;
  Function TryP(Const F : AnsiString) : Boolean;
  Begin
    TryP := FileExistsP(F);
  End;
Begin
  FindExternal := '';
  If HasPathChars(Name) Then
  Begin
    Base := FullPathOf(Name);
    If (ExtOf(Base) <> '') And TryP(Base) Then
    Begin
      FindExternal := Base;
      Exit;
    End;
    For J := 0 To 4 Do
      If TryP(Base + Exts[J]) Then
      Begin
        FindExternal := Base + Exts[J];
        Exit;
      End;
{$IFNDEF OS2PC}
    If TryP(Base) Then FindExternal := Base;
{$ENDIF}
    Exit;
  End;
  SplitChar(PlatGetEnv('PATH'), PathSepChar, Dirs);
  For K := 0 To Length(Dirs) - 1 Do
  Begin
    If TrimS(Dirs[K]) = '' Then Continue;
    P := JoinPath(TrimS(Dirs[K]), Name);
    If (ExtOf(Name) <> '') And TryP(P) Then
    Begin
      FindExternal := P;
      Exit;
    End;
    For J := 0 To 4 Do
      If TryP(P + Exts[J]) Then
      Begin
        FindExternal := P + Exts[J];
        Exit;
      End;
{$IFNDEF OS2PC}
    If TryP(P) Then
    Begin
      FindExternal := P;
      Exit;
    End;
{$ENDIF}
  End;
End;

Procedure ThrowNotFound(Const Name : AnsiString);
Begin
  ExcScriptTerm := False;
  ExcTarget := VStr(Name);
  ThrowFull('Le terme ' + #174 + ' ' + Name + ' ' + #175 + ' n''est pas reconnu comme nom d''applet de commande, fonction, fichier de script ou programme ex'#130'cutable. ' +
    'V'#130'rifiez l''orthographe du nom, ou si un chemin d''acc'#138's existe, v'#130'rifiez que le chemin d''acc'#138's est correct et r'#130'essayez.',
    'CommandNotFoundException', 'CommandNotFoundException', 'ObjectNotFound');
End;

Function QuoteArg(Const S : AnsiString) : AnsiString;
Begin
  If (S = '') Or (Pos(' ', S) > 0) Or (Pos(#9, S) > 0) Then QuoteArg := '"' + S + '"' Else QuoteArg := S;
End;

{ ligne de commande d'un programme externe }
Function ExtCmdLine(Const Path : AnsiString; Var AL : TArgList) : AnsiString;
Var R, X : AnsiString; K, J : LongInt; V : TVal;
Begin
  R := '';
  For K := 0 To AL.N - 1 Do
  Begin
    V := AL.A[K].V;
    If AL.A[K].Raw Then
    Begin
      R := R + ' ' + ToStr(V);
      Continue;
    End;
    If AL.A[K].Name <> '' Then
    Begin
      X := '-' + AL.A[K].Name;
      If AL.A[K].HasV Then X := X + ':' + ToStr(V);
      R := R + ' ' + QuoteArg(X);
      Continue;
    End;
    If V.K = vkArr Then
    Begin
      For J := 0 To V.O^.N - 1 Do R := R + ' ' + QuoteArg(ToStr(V.O^.Items[J]));
    End
    Else R := R + ' ' + QuoteArg(ToStr(V));
  End;
  X := UpStr(ExtOf(Path));
  If (X = '.CMD') Or (X = '.BAT') Then
  Begin
    X := PlatGetEnv('COMSPEC');
    If X = '' Then X := 'CMD.EXE';
    ExtCmdLine := X + ' /C ' + QuoteArg(Path) + R;
  End
  Else ExtCmdLine := QuoteArg(Path) + R;
End;

Function ScriptBlockCreate(Const Src : AnsiString) : TVal;
Var D : PNode;
Begin
  D := ParseScript(Src);
  ScriptBlockCreate := VSB(D, Src);
End;

Function ParseScriptFile(Const Src, Path : AnsiString) : PNode;
Var SvF, SvS : AnsiString; R : PNode;
Begin
  SvF := CurFile; SvS := CurSrc;
  CurFile := Path; CurSrc := Src;
  Try
    R := ParseScript(Src);
  Finally
    CurFile := SvF; CurSrc := SvS;
  End;
  ParseScriptFile := R;
End;

{ prepare un etage : commande nommee, bloc de script ou script }
Procedure SetupStage(Var St : TStage; Cmd : PNode);
Var Name, U, Path : AnsiString; V : TVal; K, Id, Depth : LongInt; Ok : Boolean; Src : AnsiString;
Begin
  St.Node := Cmd;
  St.DotSrc := Cmd^.Op = 2;
  St.CmdId := -1;
  St.Bound := NullV;
  EvalArgs(Cmd, St.Args);
  If Cmd^.A <> Nil Then
  Begin
    V := EvalExpr(Cmd^.A);
    If V.K = vkSB Then
    Begin
      St.Kind := skFunc;
      St.Fn := V.O^.Node;
      St.Name := '';
      Exit;
    End;
    If (V.K = vkObj) And (V.O^.TypeName = 'System.Management.Automation.CommandInfo') Then Name := ToStr(HGetV(V.O, 'Name'))
    Else Name := ToStr(V);
  End
  Else Name := Cmd^.S;
  St.Name := Name;
  { alias }
  Depth := 0;
  While Depth < 8 Do
  Begin
    K := AliasFind(Name);
    If K < 0 Then Break;
    Name := AliasT[K];
    Inc(Depth);
  End;
  { fonction }
  K := FuncFind(Name);
  If K >= 0 Then
  Begin
    St.Kind := skFunc;
    St.Fn := Funcs[K].Def;
    St.Name := Funcs[K].Name;
    Exit;
  End;
  { applet }
  U := UpStr(Name);
  If Copy(U, 1, 29) = 'MICROSOFT.POWERSHELL.UTILITY\' Then U := Copy(U, 30, Length(U));
  If Copy(U, 1, 32) = 'MICROSOFT.POWERSHELL.MANAGEMENT\' Then U := Copy(U, 33, Length(U));
  Id := CmdletFind(U);
  If Id >= 0 Then
  Begin
    St.CmdId := Id;
    St.Name := CmdletNameOf(Id);
    St.Kind := skCmdlet;
    U := UpStr(St.Name);
    If U = 'FOREACH-OBJECT' Then St.Kind := skForEach
    Else If U = 'WHERE-OBJECT' Then St.Kind := skWhere
    Else If U = 'SELECT-OBJECT' Then St.Kind := skSelect
    Else If U = 'OUT-NULL' Then St.Kind := skNull
    Else If (U = 'OUT-DEFAULT') Or (U = 'OUT-HOST') Then
    Begin
      If St.Args.N = 0 Then St.Kind := skOutDef;
    End;
    Exit;
  End;
  { script ou programme }
  Path := FindExternal(Name);
  If Path = '' Then ThrowNotFound(Name);
  If UpStr(ExtOf(Path)) = '.PS1' Then
  Begin
    Src := ReadFileStr(Path, Ok);
    If Not Ok Then ThrowNotFound(Name);
    Src := TextIn(Src);
    St.Kind := skFunc;
    St.IsScript := True;
    St.ScriptPath := Path;
    St.ScriptSrc := Src;
    St.Fn := ParseScriptFile(Src, Path);
    Exit;
  End;
  St.Kind := skExt;
  St.ExtCmd := ExtCmdLine(Path, St.Args);
  St.Name := Path;
End;

{ ---------- etages des tubes ---------- }

Function ScopeStillLive(S : PScope) : Boolean;
Var K : LongInt;
Begin
  ScopeStillLive := False;
  For K := 0 To NScopes - 1 Do
    If ScopeStk[K] = S Then
    Begin
      ScopeStillLive := True;
      Exit;
    End;
End;

Procedure FwdInit(Var L : TList; P : PPipe; K : LongInt);
Begin
  ListInit(L);
  L.Sink := 2;
  L.Tgt := P;
  L.Stage := K + 1;
End;

Procedure SinkEmit(Var L : TList; Const V : TVal);
Begin
  If L.Sink = 1 Then OutDefaultPush(V)
  Else If L.Sink = 2 Then PipePush(PPipe(L.Tgt), L.Stage, V);
End;

Procedure StopPipe(P : PPipe; K : LongInt);
Begin
  StopPipeNum := P^.Id;
  StopStageNum := K;
  ExcMsg := 'Arr'#136't du tube';
  ExcType := 'StopUpstreamCommandsException';
  ExcId := StopPipeId;
  ExcCat := 'OperationStopped';
  ExcStop := False;
  ExcIsParse := False;
  ExcHasRec := False;
  ExcScriptTerm := True;
  RaiseNow;
End;

{ execute le corps d'un bloc de script dans la portee courante }
Procedure RunSBDefInline(Def : PNode; Var Out : TList);
Begin
  If Def = Nil Then Exit;
  If Def^.B <> Nil Then ExecStmts(Def^.B, Out);
  If Flow <> fNone Then Exit;
  If Def^.C <> Nil Then ExecStmts(Def^.C, Out);
  If Flow <> fNone Then Exit;
  If Def^.D <> Nil Then ExecStmts(Def^.D, Out);
End;

Function SBInvokeItem(Const SB, Item : TVal; HasItem : Boolean) : TVal;
Var L : TList; Sv : TVal; Had : Boolean; Def : PNode;
Begin
  If SB.K <> vkSB Then
  Begin
    SBInvokeItem := SB;
    Exit;
  End;
  Def := SB.O^.Node;
  ListInit(L);
  If HasItem Then SetDollarU(Item, Sv, Had);
  Try
    If Def^.C <> Nil Then ExecStmts(Def^.C, L) Else ExecStmts(Def^.D, L);
    If (Flow = fReturn) Or (Flow = fContinue) Then Flow := fNone;
  Finally
    If HasItem Then RestoreDollarU(Sv, Had);
  End;
  SBInvokeItem := ListToVal(L);
End;

{ valeur par defaut d'un parametre type }
Function TypeDefault(Const T : AnsiString) : TVal;
Var N : AnsiString;
Begin
  N := NormType(T);
  If (N = 'int') Or (N = 'long') Or (N = 'byte') Or (N = 'int16') Or (N = 'uint32') Then TypeDefault := VInt(0)
  Else If (N = 'double') Or (N = 'decimal') Then TypeDefault := VNum(0)
  Else If N = 'string' Then TypeDefault := VStr('')
  Else If (N = 'bool') Or (N = 'switch') Then TypeDefault := VBool(False)
  Else TypeDefault := NullV;
End;


{ liaison des parametres d'une fonction dans la portee courante }
Procedure BindFunction(Var St : TStage);
Var SS : TSpecSet; B, V, Mi : TVal; Extra : TList; K : LongInt; Nd : PNode; Def : PNode; T : AnsiString;
Begin
  Def := St.Fn;
  FuncSpecSet(Def, SS);
  B := VHashNew;
  ListInit(Extra);
  BindArgs(SS, St.Args, B, Extra, St.Name);
  For K := 0 To SS.N - 1 Do
  Begin
    Nd := SS.P[K].Node;
    If Nd = Nil Then
    Begin
      If HFind(B.O, SS.P[K].Canon) >= 0 Then
        If SameText(SS.P[K].Canon, 'ErrorAction') Then St.EA := ToStr(HGetV(B.O, 'ErrorAction'));
      Continue;
    End;
    T := Nd^.S2;
    If HGet(B.O, SS.P[K].Canon, V) Then
    Begin
      If SS.P[K].Sw Then V := VBool(ToBool(V))
      Else If T <> '' Then V := ConvertTo(V, T);
      HSet(B.O, SS.P[K].Canon, V);
    End
    Else
    Begin
      If SS.P[K].Sw Then V := VBool(False)
      Else If Nd^.A <> Nil Then V := EvalExpr(Nd^.A)
      Else If T <> '' Then V := TypeDefault(T)
      Else V := NullV;
      If ((Nd^.Flags And pfMandatory) <> 0) And ((Nd^.Flags And (pfPipe Or pfPipeProp)) = 0) Then
      Begin
        If InCon And OutCon Then
        Begin
          HostLine('Applet de commande ' + St.Name + ' a la position 1 du pipeline de la commande');
          HostLine('Fournissez des valeurs pour les param'#138'tres suivants :');
          V := VStr(HostReadLine(Nd^.S + ': ', False));
          If T <> '' Then V := ConvertTo(V, T);
          HSet(B.O, SS.P[K].Canon, V);
        End
        Else
          ThrowBind('Impossible de lier l''argument au param'#138'tre ' + #174 + ' ' + Nd^.S + ' ' + #175 + ', car il s''agit d''un param'#138'tre obligatoire.',
            'ParameterArgumentValidationErrorNullNotAllowed');
      End;
    End;
    ScSet(CurScope, Nd^.S, V);
  End;
  ScSet(CurScope, 'args', ListToArr(Extra));
  ScSet(CurScope, 'PSBoundParameters', B);
  Mi := VObjNew('System.Management.Automation.InvocationInfo');
  HSet(Mi.O, 'MyCommand', VStr(St.Name));
  HSet(Mi.O, 'InvocationName', VStr(St.Name));
  HSet(Mi.O, 'BoundParameters', B);
  HSet(Mi.O, 'UnboundArguments', ListToArr(Extra));
  HSet(Mi.O, 'ScriptName', VStr(St.ScriptPath));
  HSet(Mi.O, 'PSCommandPath', VStr(St.ScriptPath));
  If St.IsScript Then
  Begin
    HSet(Mi.O, 'MyCommand', VStr(LeafOf(St.ScriptPath)));
    ScSet(CurScope, 'PSScriptRoot', VStr(ParentOf(St.ScriptPath)));
    ScSet(CurScope, 'PSCommandPath', VStr(St.ScriptPath));
  End;
  ScSet(CurScope, 'MyInvocation', Mi);
End;

{ entre / sort de la portee d'une fonction }
Procedure EnterFn(Var St : TStage; Var SvScope, SvScript : PScope; Var SvFile, SvSrc : AnsiString);
Begin
  SvScope := CurScope;
  SvScript := ScriptScope;
  SvFile := CurFile;
  SvSrc := CurSrc;
  CurScope := St.FnScope;
  If St.IsScript Then
  Begin
    If Not St.DotSrc Then ScriptScope := St.FnScope;
    CurFile := St.ScriptPath;
    CurSrc := St.ScriptSrc;
  End;
End;

Procedure LeaveFn(SvScope, SvScript : PScope; Const SvFile, SvSrc : AnsiString);
Begin
  CurScope := SvScope;
  ScriptScope := SvScript;
  CurFile := SvFile;
  CurSrc := SvSrc;
End;

Procedure FnFlowAfter(Var St : TStage);
Begin
  Case Flow Of
    fReturn, fBreak, fContinue : Flow := fNone;
    fExit :
      If St.IsScript Then
      Begin
        Flow := fNone;
        ScSet(GlobalScope, 'LASTEXITCODE', VInt(ExitCodeV));
        St.Ended := True;
      End;
  End;
End;

Procedure FuncBegin(P : PPipe; K : LongInt);
Var SvScope, SvScript : PScope; SvFile, SvSrc : AnsiString; Fwd : TList;
Begin
  Inc(CallDepth);
  If CallDepth > 400 Then
  Begin
    Dec(CallDepth);
    ThrowFull('Le niveau d''appels de la fonction a d'#130'pass'#130' la profondeur maximale (400).', 'ScriptCallDepthException',
      'CallDepthOverflow', 'InvalidOperation');
  End;
  If P^.St[K].DotSrc Then P^.St[K].FnScope := CurScope Else P^.St[K].FnScope := NewScope(CurScope);
  If P^.St[K].IsScript And Not P^.St[K].DotSrc Then P^.St[K].FnScope^.IsScript := True;
  EnterFn(P^.St[K], SvScope, SvScript, SvFile, SvSrc);
  Try
    BindFunction(P^.St[K]);
    FwdInit(Fwd, P, K);
    If P^.St[K].Fn^.B <> Nil Then
    Begin
      ExecStmts(P^.St[K].Fn^.B, Fwd);
      FnFlowAfter(P^.St[K]);
    End;
  Finally
    LeaveFn(SvScope, SvScript, SvFile, SvSrc);
  End;
End;

Procedure FuncProcess(P : PPipe; K : LongInt; Const Item : TVal; HasItem : Boolean);
Var SvScope, SvScript : PScope; SvFile, SvSrc : AnsiString; Fwd : TList; Def, Nd : PNode; V : TVal; Al : AnsiString;
Begin
  Def := P^.St[K].Fn;
  If P^.St[K].Ended Then Exit;
  If Def^.C = Nil Then
  Begin
    If HasItem Then ListAdd(P^.St[K].Inp, Item);
    Exit;
  End;
  EnterFn(P^.St[K], SvScope, SvScript, SvFile, SvSrc);
  Try
    If HasItem Then
    Begin
      ScSet(CurScope, '_', Item);
      ScSet(CurScope, 'PSItem', Item);
      Nd := Def^.A;
      While Nd <> Nil Do
      Begin
        If (Nd^.Flags And pfPipe) <> 0 Then
        Begin
          V := Item;
          If (Nd^.S2 <> '') And ((Nd^.Flags And pfSwitch) = 0) Then V := ConvertTo(V, Nd^.S2);
          ScSet(CurScope, Nd^.S, V);
        End
        Else If (Nd^.Flags And pfPipeProp) <> 0 Then
        Begin
          If GetMember1(Item, Nd^.S, UpStr(Nd^.S), V) Then ScSet(CurScope, Nd^.S, V)
          Else If Nd^.V.K = vkStr Then
          Begin
            Al := Nd^.V.S;
            If Pos(',', Al) > 0 Then Al := Copy(Al, 1, Pos(',', Al) - 1);
            If GetMember1(Item, Al, UpStr(Al), V) Then ScSet(CurScope, Nd^.S, V);
          End;
        End;
        Nd := Nd^.Next;
      End;
    End;
    FwdInit(Fwd, P, K);
    ExecStmts(Def^.C, Fwd);
    FnFlowAfter(P^.St[K]);
  Finally
    LeaveFn(SvScope, SvScript, SvFile, SvSrc);
  End;
End;

Procedure FuncEnd(P : PPipe; K : LongInt);
Var SvScope, SvScript : PScope; SvFile, SvSrc : AnsiString; Fwd : TList; Def, Nd : PNode; V : TVal;
Begin
  Def := P^.St[K].Fn;
  EnterFn(P^.St[K], SvScope, SvScript, SvFile, SvSrc);
  Try
    If Not P^.St[K].Ended Then
    Begin
      If Def^.C = Nil Then
      Begin
        V := ListToArr(P^.St[K].Inp);
        ScSet(CurScope, 'input', V);
        If P^.St[K].Inp.N > 0 Then
        Begin
          Nd := Def^.A;
          While Nd <> Nil Do
          Begin
            If (Nd^.Flags And pfPipe) <> 0 Then
            Begin
              V := P^.St[K].Inp.A[P^.St[K].Inp.N - 1];
              If (Nd^.S2 <> '') Then V := ConvertTo(V, Nd^.S2);
              ScSet(CurScope, Nd^.S, V);
            End;
            Nd := Nd^.Next;
          End;
        End;
      End
      Else ScSet(CurScope, 'input', VArrNew);
      FwdInit(Fwd, P, K);
      If Def^.D <> Nil Then
      Begin
        ExecStmts(Def^.D, Fwd);
        FnFlowAfter(P^.St[K]);
      End;
    End;
  Finally
    LeaveFn(SvScope, SvScript, SvFile, SvSrc);
    P^.St[K].Ended := True;
    If Not P^.St[K].DotSrc Then
    Begin
      FreeScope(P^.St[K].FnScope);
      P^.St[K].FnScope := Nil;
    End;
    Dec(CallDepth);
  End;
End;

{ ---------- ForEach-Object, Where-Object, Select-Object ---------- }

Procedure BindCmdlet(Var St : TStage);
Var SS : TSpecSet; Extra : TList;
Begin
  CmdletSpecSet(St.CmdId, SS);
  St.Bound := VHashNew;
  ListInit(Extra);
  CurCmd := St.Name;
  BindArgs(SS, St.Args, St.Bound, Extra, St.Name);
  If HFind(St.Bound.O, 'ErrorAction') >= 0 Then St.EA := ToStr(HGetV(St.Bound.O, 'ErrorAction')) Else St.EA := '';
End;

Procedure ForEachBegin(P : PPipe; K : LongInt);
Var V : TVal; Fwd : TList; N : LongInt;
Begin
  BindCmdlet(P^.St[K]);
  V := HGetV(P^.St[K].Bound.O, 'Process');
  P^.St[K].SBBegin := HGetV(P^.St[K].Bound.O, 'Begin');
  P^.St[K].SBEnd := HGetV(P^.St[K].Bound.O, 'End');
  P^.St[K].SBProc := NullV;
  P^.St[K].Member := ToStr(HGetV(P^.St[K].Bound.O, 'MemberName'));
  If V.K = vkArr Then
  Begin
    N := V.O^.N;
    If N = 1 Then P^.St[K].SBProc := V.O^.Items[0]
    Else If N = 2 Then
    Begin
      P^.St[K].SBBegin := V.O^.Items[0];
      P^.St[K].SBProc := V.O^.Items[1];
    End
    Else If N >= 3 Then
    Begin
      P^.St[K].SBBegin := V.O^.Items[0];
      P^.St[K].SBProc := V.O^.Items[1];
      P^.St[K].SBEnd := V.O^.Items[N - 1];
    End;
  End
  Else P^.St[K].SBProc := V;
  If (P^.St[K].SBProc.K <> vkSB) And (P^.St[K].SBProc.K <> vkNull) Then
  Begin
    P^.St[K].Member := ToStr(P^.St[K].SBProc);
    P^.St[K].SBProc := NullV;
  End;
  SetDollarU(NullV, P^.St[K].SvU, P^.St[K].SvUHad);
  If P^.St[K].SBBegin.K = vkSB Then
  Begin
    FwdInit(Fwd, P, K);
    RunSBDefInline(P^.St[K].SBBegin.O^.Node, Fwd);
    If (Flow = fReturn) Or (Flow = fContinue) Then Flow := fNone;
  End;
End;

Procedure ForEachProcess(P : PPipe; K : LongInt; Const Item : TVal);
Var Fwd : TList; Def : PNode; A : TValArr; NA, J : LongInt; Al, R : TVal;
Begin
  FwdInit(Fwd, P, K);
  If P^.St[K].SBProc.K = vkSB Then
  Begin
    ScSet(CurScope, '_', Item);
    ScSet(CurScope, 'PSItem', Item);
    Def := P^.St[K].SBProc.O^.Node;
    If Def^.C <> Nil Then ExecStmts(Def^.C, Fwd) Else ExecStmts(Def^.D, Fwd);
    If (Flow = fReturn) Or (Flow = fContinue) Then Flow := fNone
    Else If Flow = fBreak Then
    Begin
      Flow := fNone;
      StopPipe(P, K);
    End;
  End
  Else If P^.St[K].Member <> '' Then
  Begin
    If Item.K = vkNull Then Exit;
    If GetMember1(Item, P^.St[K].Member, UpStr(P^.St[K].Member), R) Then ListAddEnum(Fwd, R)
    Else
    Begin
      Al := HGetV(P^.St[K].Bound.O, 'ArgumentList');
      NA := 0;
      If Al.K = vkArr Then
      Begin
        SetLength(A, Al.O^.N + 1);
        For J := 0 To Al.O^.N - 1 Do A[J] := Al.O^.Items[J];
        NA := Al.O^.N;
      End
      Else If Al.K <> vkNull Then
      Begin
        SetLength(A, 1);
        A[0] := Al;
        NA := 1;
      End;
      R := CallMethod(Item, P^.St[K].Member, A, NA);
      ListAddEnum(Fwd, R);
    End;
  End;
End;

Procedure ForEachEnd(P : PPipe; K : LongInt);
Var Fwd : TList;
Begin
  Try
    If P^.St[K].SBEnd.K = vkSB Then
    Begin
      FwdInit(Fwd, P, K);
      RunSBDefInline(P^.St[K].SBEnd.O^.Node, Fwd);
      If (Flow = fReturn) Or (Flow = fContinue) Then Flow := fNone;
    End;
  Finally
    RestoreDollarU(P^.St[K].SvU, P^.St[K].SvUHad);
    P^.St[K].Ended := True;
  End;
End;

Function WhereTest(P : PPipe; K : LongInt; Const Item : TVal) : Boolean;
Var B, F, L, V : TVal; Op, J : LongInt; Cs, Neg : Boolean; Def : PNode; Out_ : TList; Ops : AnsiString;
Const
  Names : Array[0..19] Of String[12] = ('EQ', 'NE', 'GT', 'GE', 'LT', 'LE', 'LIKE', 'NOTLIKE', 'MATCH', 'NOTMATCH',
    'CONTAINS', 'NOTCONTAINS', 'IN', 'NOTIN', 'IS', 'ISNOT', 'CEQ', 'CNE', 'CLIKE', 'CMATCH');
  Codes : Array[0..19] Of Byte = (opEq, opNe, opGt, opGe, opLt, opLe, opLike, opNotLike, opMatch, opNotMatch,
    opContains, opNotContains, opIn, opNotIn, opIs, opIsNot, opEq, opNe, opLike, opMatch);
Begin
  B := P^.St[K].Bound;
  F := HGetV(B.O, 'FilterScript');
  If F.K = vkSB Then
  Begin
    ScSet(CurScope, '_', Item);
    ScSet(CurScope, 'PSItem', Item);
    Def := F.O^.Node;
    ListInit(Out_);
    If Def^.C <> Nil Then ExecStmts(Def^.C, Out_) Else ExecStmts(Def^.D, Out_);
    If (Flow = fReturn) Or (Flow = fContinue) Then Flow := fNone;
    WhereTest := ToBool(ListToVal(Out_));
    Exit;
  End;
  { forme -Property Nom -Operateur Valeur }
  If Item.K = vkNull Then
  Begin
    WhereTest := False;
    Exit;
  End;
  L := GetMember(Item, ToStr(F));
  V := HGetV(B.O, 'Value');
  Op := -1; Cs := False;
  Neg := HFind(B.O, 'Not') >= 0;
  For J := 0 To 19 Do
    If HFind(B.O, Names[J]) >= 0 Then
    Begin
      Op := Codes[J];
      Cs := J >= 16;
    End;
  Ops := '';
  If Op < 0 Then
  Begin
    If Neg Then WhereTest := Not ToBool(L) Else WhereTest := ToBool(L);
    Exit;
  End;
  If (Op = opIs) Or (Op = opIsNot) Then
  Begin
    If V.K = vkType Then Ops := V.S Else Ops := ToStr(V);
    WhereTest := IsOfType(L, Ops) = (Op = opIs);
    Exit;
  End;
  WhereTest := ToBool(BinOp(Op, L, V, Cs));
End;

Procedure SelectBegin(P : PPipe; K : LongInt);
Var B : TVal;
Begin
  BindCmdlet(P^.St[K]);
  B := P^.St[K].Bound;
  If (HFind(B.O, 'Last') >= 0) Or (HFind(B.O, 'Unique') >= 0) Or (HFind(B.O, 'SkipLast') >= 0) Or
     (HFind(B.O, 'Index') >= 0) Then
  Begin
    P^.St[K].Kind := skCmdlet;
    ListInit(P^.St[K].Inp);
    Exit;
  End;
  P^.St[K].Count := 0;
  P^.St[K].Limit := -1;
  If HFind(B.O, 'First') >= 0 Then P^.St[K].Limit := ToInt(HGetV(B.O, 'First'));
  P^.St[K].Skip := 0;
  If HFind(B.O, 'Skip') >= 0 Then P^.St[K].Skip := ToInt(HGetV(B.O, 'Skip'));
  If P^.St[K].Limit = 0 Then P^.St[K].Ended := True;
End;

Procedure SelectProcess(P : PPipe; K : LongInt; Const Item : TVal);
Var Fwd : TList;
Begin
  If P^.St[K].Ended Then Exit;
  Inc(P^.St[K].Count);
  If P^.St[K].Count <= P^.St[K].Skip Then Exit;
  FwdInit(Fwd, P, K);
  CurCmd := 'Select-Object';
  ListAddEnum(Fwd, SelectProject(P^.St[K].Bound, Item));
  If (P^.St[K].Limit > 0) And (P^.St[K].Count - P^.St[K].Skip >= P^.St[K].Limit) Then
  Begin
    P^.St[K].Ended := True;
    StopPipe(P, K);
  End;
End;

{ ---------- programmes externes ---------- }

Var
  TmpSeq : LongInt;

Function TempName : AnsiString;
Var D : AnsiString;
Begin
  D := PlatGetEnv('TEMP');
  If D = '' Then D := PlatGetEnv('TMP');
{$IFDEF OS2PC}
  If D = '' Then D := 'C:\';
{$ELSE}
  If D = '' Then D := '/tmp';
{$ENDIF}
  Inc(TmpSeq);
  TempName := JoinPath(D, 'ZPS' + HexStr((PlatPid * 64 + TmpSeq) And $FFFFF, 5) + '.TMP');
End;

Procedure EraseFile(Const Name : AnsiString);
Var F : File;
Begin
  Assign(F, Name);
  Erase(F);
  If IOResult <> 0 Then ;
End;

{ texte d'une liste d'objets (entree d'un programme externe) }
Function ItemsText(Var L : TList) : AnsiString;
Var R : AnsiString; K : LongInt; Simple : Boolean;
Begin
  Simple := True;
  For K := 0 To L.N - 1 Do
    If Not (L.A[K].K In [vkNull, vkBool, vkInt, vkNum, vkStr]) Then Simple := False;
  If Not Simple Then
  Begin
    ItemsText := OutStringOf(L, 120);
    Exit;
  End;
  R := '';
  For K := 0 To L.N - 1 Do R := R + ToStr(L.A[K]) + #13#10;
  ItemsText := R;
End;

Procedure ExtEnd(P : PPipe; K : LongInt);
Var InF, OutF, Txt, Nm : AnsiString; Code, Err, J : LongInt; Capture, Ok : Boolean; Fwd : TList; Lines : TStrArr;
Begin
  InF := '';
  OutF := '';
  CurCmd := '';
  If P^.St[K].HasInput Then
  Begin
    InF := TempName;
    WriteFileStr(InF, ItemsText(P^.St[K].Inp), False);
  End;
  Capture := (K < P^.N - 1) Or (P^.Out^.Sink <> 1);
  If Capture Then OutF := TempName;
  OutDefaultFlush;
  Ok := PlatRun(P^.St[K].ExtCmd, InF, OutF, Code, Err);
  If InF <> '' Then EraseFile(InF);
  Nm := P^.St[K].Name;
  If Not Ok Then
  Begin
    If OutF <> '' Then EraseFile(OutF);
    ExcScriptTerm := False;
    ThrowFull('Impossible d''ex'#130'cuter le programme ' + #174 + ' ' + Nm + ' ' + #175 + ' : ' + SysErrText(Err) + '.',
      'ApplicationFailedException', 'NativeCommandFailed', 'ResourceUnavailable');
  End;
  ScSet(GlobalScope, 'LASTEXITCODE', VInt(Code));
  If Code <> 0 Then PipeErr := True;
  If Capture Then
  Begin
    Txt := ReadFileStr(OutF, Ok);
    EraseFile(OutF);
    Txt := TextIn(Txt);
    If Txt <> '' Then
    Begin
      SplitLines(Txt, Lines);
      J := Length(Lines);
      If (J > 0) And (Lines[J - 1] = '') Then Dec(J);
      FwdInit(Fwd, P, K);
      For Err := 0 To J - 1 Do ListAdd(Fwd, VStr(Lines[Err]));
    End;
  End;
  P^.St[K].Ended := True;
End;

{ ---------- moteur des tubes ---------- }

Procedure StageBegin(P : PPipe; K : LongInt);
Begin
  CurLine := P^.St[K].Node^.Line;
  Case P^.St[K].Kind Of
    skFunc : FuncBegin(P, K);
    skForEach : ForEachBegin(P, K);
    skWhere : BindCmdlet(P^.St[K]);
    skSelect : SelectBegin(P, K);
    skCmdlet : BindCmdlet(P^.St[K]);
  End;
End;

Procedure StageProcess(P : PPipe; K : LongInt; Const V : TVal);
Var Fwd : TList;
Begin
  P^.St[K].HasInput := True;
  Case P^.St[K].Kind Of
    skFunc : FuncProcess(P, K, V, True);
    skForEach : ForEachProcess(P, K, V);
    skWhere :
      If WhereTest(P, K, V) Then
      Begin
        FwdInit(Fwd, P, K);
        ListAdd(Fwd, V);
      End;
    skSelect : SelectProcess(P, K, V);
    skCmdlet, skExt : ListAdd(P^.St[K].Inp, V);
    skOutDef : OutDefaultPush(V);
    skNull : ;
  End;
End;

Procedure StageEnd(P : PPipe; K : LongInt);
Var SvCmd, SvEA : AnsiString; Fwd : TList; V : TVal;
Begin
  If P^.St[K].Ended And (P^.St[K].Kind <> skFunc) Then Exit;
  If Flow = fExit Then Exit;
  Case P^.St[K].Kind Of
    skFunc :
      If P^.St[K].FnScope <> Nil Then FuncEnd(P, K)
      Else If P^.St[K].DotSrc And Not P^.St[K].Ended Then FuncEnd(P, K);
    skForEach : ForEachEnd(P, K);
    skCmdlet :
      Begin
        SvCmd := CurCmd;
        SvEA := CurEA;
        CurCmd := P^.St[K].Name;
        CurEA := P^.St[K].EA;
        CurLine := P^.St[K].Node^.Line;
        Try
          FwdInit(Fwd, P, K);
          If (Not P^.St[K].HasInput) And (HFind(P^.St[K].Bound.O, 'InputObject') >= 0) Then
          Begin
            V := HGetV(P^.St[K].Bound.O, 'InputObject');
            ListAdd(P^.St[K].Inp, V);
            CmdletExec(P^.St[K].CmdId, P^.St[K].Bound, P^.St[K].Inp, True, Fwd);
          End
          Else CmdletExec(P^.St[K].CmdId, P^.St[K].Bound, P^.St[K].Inp, P^.St[K].HasInput, Fwd);
        Finally
          CurCmd := SvCmd;
          CurEA := SvEA;
          P^.St[K].Ended := True;
        End;
      End;
    skExt : ExtEnd(P, K);
  End;
  P^.St[K].Ended := True;
End;

Procedure PipePush(P : PPipe; K : LongInt; Const V : TVal);
Begin
  If Flow = fExit Then Exit;
  CheckBreak;
  If K >= P^.N Then ListAdd(P^.Out^, V)
  Else StageProcess(P, K, V);
End;

{ premier etage sans entree (commande en tete du tube) }
Procedure StageNoInput(P : PPipe; K : LongInt);
Var V : TVal;
Begin
  Case P^.St[K].Kind Of
    skFunc : FuncProcess(P, K, NullV, False);
    skForEach :
      Begin
        V := HGetV(P^.St[K].Bound.O, 'InputObject');
        If HFind(P^.St[K].Bound.O, 'InputObject') >= 0 Then ForEachProcess(P, K, V);
      End;
    skWhere :
      If HFind(P^.St[K].Bound.O, 'InputObject') >= 0 Then
      Begin
        V := HGetV(P^.St[K].Bound.O, 'InputObject');
        If WhereTest(P, K, V) Then PipePush(P, K + 1, V);
      End;
    skSelect :
      If HFind(P^.St[K].Bound.O, 'InputObject') >= 0 Then SelectProcess(P, K, HGetV(P^.St[K].Bound.O, 'InputObject'));
  End;
End;

{ ecrit la sortie redirigee dans un fichier }
Function EncodeOut(Const S, Enc : AnsiString) : AnsiString; Forward;

Procedure WriteRedirFile(Const Name : AnsiString; Append_ : Boolean; Var L : TList);
Var Txt : AnsiString;
Begin
  Txt := ItemsText(L);
  If Not WriteFileStr(FullPathOf(Name), EncodeOut(Txt, ''), Append_) Then
    WriteErr('Impossible d'''#130'crire dans le fichier ' + #174 + ' ' + Name + ' ' + #175 + ' : ' + SysErrText(FileErr) + '.',
      'IOException', 'FileOpenFailure', 'OpenError', VStr(Name));
End;

Function RedirTarget(R : PNode; Var IsNull : Boolean) : AnsiString;
Begin
  IsNull := (R^.A <> Nil) And (R^.A^.T = nVar) And (R^.A^.S2 = 'NULL');
  If IsNull Or (R^.A = Nil) Then RedirTarget := '' Else RedirTarget := ToStr(EvalExpr(R^.A));
End;

Procedure RunPipe(N : PNode; Var Out : TList);
Var Pipe : TPipe; P : PPipe; Cnt, K, A, B, St : LongInt; X, R, E : PNode; V, Lo, Hi : TVal;
    OutF, ErrF : AnsiString; OutApp, ErrApp, OutNull, IsNull : Boolean;
    LocOut, LocErr : TList; SvErrMode, SvWarn, SvInfo : LongInt; SvErrList, SvPipeOut : PList;
    SvPipeErr : Boolean; ES : TExcSave; Redirs : Boolean;
Begin
  SvPipeErr := PipeErr;
  PipeErr := False;
  E := N^.A;
  { expression seule }
  If (E^.Next = Nil) And (E^.T <> nCmd) And (N^.C = Nil) Then
  Begin
    Try
      If (E^.T = nPostInc) Or (E^.T = nPreInc) Then EvalExpr(E)
      Else
      Begin
        V := EvalExpr(E);
        ListAddEnum(Out, V);
      End;
    Finally
      LastOk := Not PipeErr;
      PipeErr := PipeErr Or SvPipeErr;
    End;
    Exit;
  End;
  Cnt := 0;
  X := E;
  Redirs := N^.C <> Nil;
  While X <> Nil Do
  Begin
    Inc(Cnt);
    If (X^.T = nCmd) And (X^.C <> Nil) Then Redirs := True;
    X := X^.Next;
  End;
  FillChar(Pipe, SizeOf(Pipe), 0);
  P := @Pipe;
  Inc(PipeSeq);
  Pipe.Id := PipeSeq;
  Pipe.N := Cnt;
  SetLength(Pipe.St, Cnt);
  { redirections }
  OutF := ''; ErrF := ''; OutApp := False; ErrApp := False; OutNull := False;
  SvErrMode := ErrMode; SvWarn := WarnMode; SvInfo := InfoMode; SvErrList := ErrList; SvPipeOut := CurPipeOut;
  ListInit(LocOut);
  ListInit(LocErr);
  If Redirs Then
  Begin
    X := E;
    While X <> Nil Do
    Begin
      If X^.T = nCmd Then R := X^.C Else R := N^.C;
      While R <> Nil Do
      Begin
        If (R^.Flags And 2) <> 0 Then
        Begin
          { n>&1 }
          If R^.Op = 2 Then ErrMode := 2
          Else If R^.Op = 3 Then WarnMode := 2
          Else If R^.Op = 6 Then InfoMode := 2
          Else If R^.Op = 9 Then
          Begin
            ErrMode := 2; WarnMode := 2; InfoMode := 2;
          End;
        End
        Else
        Begin
          V := NullV;
          If R^.Op In [1, 9] Then
          Begin
            OutF := RedirTarget(R, IsNull);
            OutNull := IsNull;
            OutApp := (R^.Flags And 1) <> 0;
            If R^.Op = 9 Then
            Begin
              ErrMode := 2; WarnMode := 2; InfoMode := 2;
              If IsNull Then
              Begin
                ErrMode := 3; WarnMode := 3; InfoMode := 3;
              End;
            End;
          End
          Else If R^.Op = 2 Then
          Begin
            ErrF := RedirTarget(R, IsNull);
            ErrApp := (R^.Flags And 1) <> 0;
            If IsNull Then ErrMode := 3
            Else
            Begin
              ErrMode := 1;
              ErrList := @LocErr;
            End;
          End
          Else If R^.Op = 3 Then
          Begin
            RedirTarget(R, IsNull);
            WarnMode := 3;
          End
          Else If R^.Op = 6 Then
          Begin
            RedirTarget(R, IsNull);
            InfoMode := 3;
          End
          Else RedirTarget(R, IsNull);
        End;
        R := R^.Next;
      End;
      X := X^.Next;
    End;
  End;
  If (OutF <> '') Or OutNull Then Pipe.Out := @LocOut Else Pipe.Out := @Out;
  CurPipeOut := Pipe.Out;
  Try
    Try
      { preparation des etages }
      X := E;
      K := 0;
      While X <> Nil Do
      Begin
        If X^.T = nCmd Then SetupStage(Pipe.St[K], X)
        Else
        Begin
          Pipe.St[K].Kind := skExpr;
          Pipe.St[K].Node := X;
        End;
        ListInit(Pipe.St[K].Inp);
        Inc(K);
        X := X^.Next;
      End;
      For K := 0 To Cnt - 1 Do
      Begin
        StageBegin(P, K);
        If Flow = fExit Then Break;
      End;
      If (Flow <> fExit) Then
      Begin
        If Pipe.St[0].Kind = skExpr Then
        Begin
          X := Pipe.St[0].Node;
          If (X^.T = nBin) And (X^.Op = opRange) Then
          Begin
            Lo := EvalExpr(X^.A);
            Hi := EvalExpr(X^.B);
            If IsNumV(Lo) And IsNumV(Hi) Then
            Begin
              A := ToInt(Lo);
              B := ToInt(Hi);
              If A <= B Then St := 1 Else St := -1;
              K := A;
              While True Do
              Begin
                PipePush(P, 1, VInt(K));
                If (K = B) Or (Flow = fExit) Then Break;
                K := K + St;
              End;
            End
            Else
            Begin
              V := OpRangeV(Lo, Hi);
              For K := 0 To V.O^.N - 1 Do PipePush(P, 1, V.O^.Items[K]);
            End;
          End
          Else
          Begin
            V := EvalExpr(X);
            If V.K = vkArr Then
            Begin
              GcPushRoot(V);
              Try
                For K := 0 To V.O^.N - 1 Do
                Begin
                  PipePush(P, 1, V.O^.Items[K]);
                  If Flow = fExit Then Break;
                End;
              Finally
                GcPopRoot;
              End;
            End
            Else If Not ((V.K = vkNull) And (V.I = -1)) Then PipePush(P, 1, V);
          End;
          Pipe.St[0].Ended := True;
        End
        Else StageNoInput(P, 0);
        For K := 0 To Cnt - 1 Do
        Begin
          If Flow = fExit Then Break;
          StageEnd(P, K);
        End;
      End;
    Except
      If (ExcId = StopPipeId) And (StopPipeNum = Pipe.Id) Then
      Begin
        For K := StopStageNum + 1 To Cnt - 1 Do StageEnd(P, K);
      End
      Else RaiseNow;
    End;
  Finally
    SaveExc(ES);
    { nettoyage : portees des fonctions interrompues }
    For K := 0 To Cnt - 1 Do
    Begin
      If (Pipe.St[K].Kind = skFunc) And (Pipe.St[K].FnScope <> Nil) And Not Pipe.St[K].DotSrc And
         (Pipe.St[K].FnScope <> CurScope) Then
      Begin
        If ScopeStillLive(Pipe.St[K].FnScope) Then
        Begin
          FreeScope(Pipe.St[K].FnScope);
          Dec(CallDepth);
        End;
        Pipe.St[K].FnScope := Nil;
      End;
      If (Pipe.St[K].Kind = skForEach) And Not Pipe.St[K].Ended Then
        RestoreDollarU(Pipe.St[K].SvU, Pipe.St[K].SvUHad);
    End;
    ErrMode := SvErrMode; WarnMode := SvWarn; InfoMode := SvInfo; ErrList := SvErrList; CurPipeOut := SvPipeOut;
    RestoreExc(ES);
  End;
  If (OutF <> '') And Not OutNull Then WriteRedirFile(OutF, OutApp, LocOut);
  If (ErrF <> '') And (LocErr.N > 0) Then WriteRedirFile(ErrF, ErrApp, LocErr)
  Else If (ErrF <> '') And Not ErrApp Then WriteFileStr(FullPathOf(ErrF), '', False);
  SetLength(Pipe.St, 0);
  LastOk := Not PipeErr;
  PipeErr := PipeErr Or SvPipeErr;
End;

{ ---------- appels de blocs de script ---------- }

Procedure CallDef(Def : PNode; Var AL : TArgList; Var Inp : TList; HasInput, DotSrc : Boolean; Var Out : TList;
  Const Name : AnsiString);
Var Pipe : TPipe; K : LongInt;
Begin
  FillChar(Pipe, SizeOf(Pipe), 0);
  Inc(PipeSeq);
  Pipe.Id := PipeSeq;
  Pipe.N := 1;
  SetLength(Pipe.St, 1);
  Pipe.Out := @Out;
  Pipe.St[0].Kind := skFunc;
  Pipe.St[0].Fn := Def;
  Pipe.St[0].Name := Name;
  Pipe.St[0].DotSrc := DotSrc;
  Pipe.St[0].Args := AL;
  Pipe.St[0].Node := Def;
  ListInit(Pipe.St[0].Inp);
  Try
    FuncBegin(@Pipe, 0);
    If HasInput Then
    Begin
      For K := 0 To Inp.N - 1 Do FuncProcess(@Pipe, 0, Inp.A[K], True);
    End
    Else FuncProcess(@Pipe, 0, NullV, False);
    FuncEnd(@Pipe, 0);
  Finally
    If (Pipe.St[0].FnScope <> Nil) And Not DotSrc Then
    Begin
      If ScopeStillLive(Pipe.St[0].FnScope) Then
      Begin
        FreeScope(Pipe.St[0].FnScope);
        Dec(CallDepth);
      End;
    End;
    SetLength(Pipe.St, 0);
  End;
End;

Function InvokeSBArgs(Const SB : TVal; Const Args : TValArr; NA : LongInt) : TVal;
Var AL : TArgList; K : LongInt; Inp, Out : TList;
Begin
  If SB.K <> vkSB Then
  Begin
    InvokeSBArgs := NullV;
    Exit;
  End;
  AL.N := 0;
  For K := 0 To NA - 1 Do ArgAdd(AL, '', Args[K], True, False);
  ListInit(Inp);
  ListInit(Out);
  CallDef(SB.O^.Node, AL, Inp, False, False, Out, '');
  InvokeSBArgs := ListToVal(Out);
End;

{ Invoke-Expression : texte execute dans la portee courante }
Procedure InvokeText(Const Src : AnsiString; Var Out : TList);
Var D : PNode;
Begin
  D := ParseScript(Src);
  RunSBDefInline(D, Out);
End;

{ ==================================================================== }
{ Partie 9 - Mise en forme : Out-Default, tableaux, listes             }
{ ==================================================================== }

Var
  Pending : TList;            { objets en attente d'affichage (meme forme) }
  PendKey : AnsiString;
  EnumLimit : LongInt;

Procedure GcMarkExtra;
Var K : LongInt;
Begin
  For K := 0 To Pending.N - 1 Do GcMarkV(Pending.A[K]);
End;

{ texte d'une valeur dans une cellule }
Function CellText(Const V : TVal) : AnsiString;
Var R : AnsiString; K, Lim : LongInt;
Begin
  Case V.K Of
    vkNull : CellText := '';
    vkDate : CellText := DateFmt(V.D, 'G');
    vkArr :
      Begin
        R := '{';
        Lim := EnumLimit;
        For K := 0 To V.O^.N - 1 Do
        Begin
          If K >= Lim Then
          Begin
            R := R + '...';
            Break;
          End;
          If K > 0 Then R := R + ', ';
          R := R + CellText(V.O^.Items[K]);
        End;
        CellText := R + '}';
      End;
    vkHash :
      Begin
        R := '{';
        For K := 0 To V.O^.N - 1 Do
        Begin
          If K >= EnumLimit Then
          Begin
            R := R + '...';
            Break;
          End;
          If K > 0 Then R := R + ', ';
          R := R + '[' + V.O^.Keys[K] + ', ' + CellText(V.O^.Items[K]) + ']';
        End;
        CellText := R + '}';
      End;
    vkSB : CellText := TrimS(V.O^.Data);
    vkStr :
      Begin
        R := V.S;
        For K := 1 To Length(R) Do If R[K] In [#10, #13, #9] Then R[K] := ' ';
        CellText := R;
      End;
  Else
    CellText := ToStr(V);
  End;
End;

Function IsNumCell(Const V : TVal) : Boolean;
Begin
  IsNumCell := (V.K = vkInt) Or (V.K = vkNum);
End;

{ proprietes visibles d'un objet }
Procedure PropNames(Const V : TVal; Var L : TStrArr; Var N : LongInt);
Var K : LongInt;
Begin
  N := 0;
  SetLength(L, 0);
  If (V.K <> vkObj) Then Exit;
  SetLength(L, V.O^.N + 1);
  For K := 0 To V.O^.N - 1 Do
    If Copy(V.O^.Keys[K], 1, 1) <> '_' Then
    Begin
      L[N] := V.O^.Keys[K];
      Inc(N);
    End;
End;

{ forme d'un objet (pour regrouper les lignes d'un tableau) }
Function ShapeKey(Const V : TVal) : AnsiString;
Var R : AnsiString; K : LongInt;
Begin
  Case V.K Of
    vkHash : ShapeKey := '#hash';
    vkObj :
      Begin
        R := V.O^.TypeName;
        If (V.O^.Flags And ofPSObj) <> 0 Then
          For K := 0 To V.O^.N - 1 Do R := R + '|' + V.O^.Keys[K];
        If (R = tnFile) Or (R = tnDir) Then R := '#fs';
        If HFind(V.O, '_Group') >= 0 Then R := R + '|' + ToStr(HGetV(V.O, '_Group'));
        ShapeKey := R;
      End;
  Else
    ShapeKey := '#' + IStr(V.K);
  End;
End;

Type
  TCol = Record
    Lbl : AnsiString;
    Prop : AnsiString;
    Expr : TVal;
    Fmt : AnsiString;
    W : LongInt;
    Right : Boolean;
    Fixed : Boolean;
  End;
  TColArr = Array Of TCol;

Function ColValue(Const C : TCol; Const Item : TVal) : TVal;
Begin
  If C.Expr.K = vkSB Then ColValue := SBInvokeItem(C.Expr, Item, True)
  Else If C.Prop = '' Then ColValue := Item
  Else ColValue := GetMember(Item, C.Prop);
End;

Function ColText(Const C : TCol; Const Item : TVal) : AnsiString;
Var V : TVal;
Begin
  V := ColValue(C, Item);
  If C.Fmt <> '' Then ColText := FormatValue(V, C.Fmt) Else ColText := CellText(V);
End;

{ colonnes d'apres -Property (noms, jokers, table Name=..;Expression=..) }
Procedure ColsFromProps(Const Props : TVal; Const First : TVal; Var Cols : TColArr; Var NC : LongInt);
Var Items : TValArr; NI, K, J : LongInt; P, X : TVal; Names : TStrArr; NN : LongInt; S : AnsiString;

  Procedure AddCol(Const Lbl, Prop : AnsiString; Const E : TVal; Const Fmt : AnsiString; W : LongInt; Right : Boolean);
  Begin
    If NC >= Length(Cols) Then SetLength(Cols, NC * 2 + 8);
    Cols[NC].Lbl := Lbl;
    Cols[NC].Prop := Prop;
    Cols[NC].Expr := E;
    Cols[NC].Fmt := Fmt;
    Cols[NC].W := W;
    Cols[NC].Right := Right;
    Cols[NC].Fixed := W > 0;
    Inc(NC);
  End;

Begin
  NC := 0;
  If Props.K = vkArr Then
  Begin
    NI := Props.O^.N;
    SetLength(Items, NI + 1);
    For K := 0 To NI - 1 Do Items[K] := Props.O^.Items[K];
  End
  Else
  Begin
    NI := 1;
    SetLength(Items, 1);
    Items[0] := Props;
  End;
  For K := 0 To NI - 1 Do
  Begin
    P := Items[K];
    If P.K = vkHash Then
    Begin
      X := HGetV(P.O, 'Expression');
      If X.K = vkNull Then X := HGetV(P.O, 'E');
      S := ToStr(HGetV(P.O, 'Name'));
      If S = '' Then S := ToStr(HGetV(P.O, 'Label'));
      If S = '' Then S := ToStr(HGetV(P.O, 'N'));
      If S = '' Then S := ToStr(HGetV(P.O, 'L'));
      If (S = '') And (X.K = vkSB) Then S := TrimS(X.O^.Data);
      If X.K = vkSB Then
        AddCol(S, '', X, ToStr(HGetV(P.O, 'FormatString')), ToIntDef(HGetV(P.O, 'Width'), 0),
          SameText(ToStr(HGetV(P.O, 'Alignment')), 'Right'))
      Else AddCol(S, ToStr(X), NullV, ToStr(HGetV(P.O, 'FormatString')), ToIntDef(HGetV(P.O, 'Width'), 0),
          SameText(ToStr(HGetV(P.O, 'Alignment')), 'Right'));
    End
    Else If P.K = vkSB Then AddCol(TrimS(P.O^.Data), '', P, '', 0, False)
    Else
    Begin
      S := ToStr(P);
      If HasWild(S) Then
      Begin
        If First.K = vkHash Then
        Begin
          For J := 0 To First.O^.N - 1 Do
            If WildMatch(S, First.O^.Keys[J], False) Then AddCol(First.O^.Keys[J], First.O^.Keys[J], NullV, '', 0, False);
        End
        Else
        Begin
          PropNames(First, Names, NN);
          For J := 0 To NN - 1 Do
            If WildMatch(S, Names[J], False) Then AddCol(Names[J], Names[J], NullV, '', 0, False);
        End;
      End
      Else AddCol(S, S, NullV, '', 0, False);
    End;
  End;
End;

{ colonnes par defaut d'un objet }
Procedure DefaultCols(Const First : TVal; Var Cols : TColArr; Var NC : LongInt);
Var Names : TStrArr; NN, K, P : LongInt; V : TVal; Spec : TStrArr; S : AnsiString;
Begin
  NC := 0;
  If (First.K = vkObj) And (HFind(First.O, '_Table') >= 0) Then
  Begin
    SplitChar(ToStr(HGetV(First.O, '_Table')), ';', Spec);
    SetLength(Cols, Length(Spec) + 1);
    For K := 0 To Length(Spec) - 1 Do
    Begin
      S := Spec[K];
      P := Pos('=', S);
      FillChar(Cols[NC], SizeOf(TCol), 0);
      If P > 0 Then
      Begin
        Cols[NC].Lbl := Copy(S, 1, P - 1);
        Cols[NC].Prop := Copy(S, P + 1, Length(S));
      End
      Else
      Begin
        Cols[NC].Lbl := S;
        Cols[NC].Prop := S;
      End;
      Cols[NC].Expr := NullV;
      Inc(NC);
    End;
    Exit;
  End;
  PropNames(First, Names, NN);
  SetLength(Cols, NN + 1);
  For K := 0 To NN - 1 Do
  Begin
    FillChar(Cols[K], SizeOf(TCol), 0);
    Cols[K].Lbl := Names[K];
    Cols[K].Prop := Names[K];
    Cols[K].Expr := NullV;
  End;
  NC := NN;
  If V.K = 0 Then ;
End;

{ tableau : rend le texte (lignes separees par LF) }
Function TableText(Var L : TList; Var Cols : TColArr; NC : LongInt; Width : LongInt; NoHead : Boolean) : AnsiString;
Var Cells : Array Of TStrArr; R, K, J, Tot, Avail : LongInt; S, Line, Res : AnsiString; Num : Array Of Boolean;
    V : TVal;
Begin
  SetLength(Cells, L.N + 1);
  SetLength(Num, NC + 1);
  For J := 0 To NC - 1 Do
  Begin
    Num[J] := True;
    If Not Cols[J].Fixed Then Cols[J].W := Length(Cols[J].Lbl);
  End;
  For R := 0 To L.N - 1 Do
  Begin
    SetLength(Cells[R], NC + 1);
    For J := 0 To NC - 1 Do
    Begin
      V := ColValue(Cols[J], L.A[R]);
      If Cols[J].Fmt <> '' Then S := FormatValue(V, Cols[J].Fmt) Else S := CellText(V);
      If (V.K <> vkNull) And Not IsNumCell(V) Then Num[J] := False;
      Cells[R][J] := S;
      If (Not Cols[J].Fixed) And (Length(S) > Cols[J].W) Then Cols[J].W := Length(S);
    End;
  End;
  { largeur de l'ecran }
  Tot := 0;
  For J := 0 To NC - 1 Do Tot := Tot + Cols[J].W + 1;
  While (Tot > Width) And (NC > 1) Do
  Begin
    Avail := Width - (Tot - Cols[NC - 1].W - 1) - 1;
    If Avail >= 6 Then
    Begin
      Cols[NC - 1].W := Avail;
      Break;
    End;
    Tot := Tot - Cols[NC - 1].W - 1;
    Dec(NC);
  End;
  If (NC = 1) And (Cols[0].W > Width - 1) Then Cols[0].W := Width - 1;
  Res := '';
  If Not NoHead Then
  Begin
    Line := '';
    For J := 0 To NC - 1 Do
    Begin
      S := Cols[J].Lbl;
      If Length(S) > Cols[J].W Then S := Copy(S, 1, Cols[J].W);
      If (Num[J] Or Cols[J].Right) And (J < NC - 1) Then S := PadL(S, Cols[J].W)
      Else If (Num[J] Or Cols[J].Right) Then S := PadL(S, Cols[J].W)
      Else If J < NC - 1 Then S := PadR(S, Cols[J].W);
      If J > 0 Then Line := Line + ' ';
      Line := Line + S;
    End;
    Res := Res + TrimR(Line) + #10;
    Line := '';
    For J := 0 To NC - 1 Do
    Begin
      K := Length(Cols[J].Lbl);
      If K > Cols[J].W Then K := Cols[J].W;
      S := RepStr('-', K);
      If (Num[J] Or Cols[J].Right) Then S := PadL(S, Cols[J].W)
      Else If J < NC - 1 Then S := PadR(S, Cols[J].W);
      If J > 0 Then Line := Line + ' ';
      Line := Line + S;
    End;
    Res := Res + TrimR(Line) + #10;
  End;
  For R := 0 To L.N - 1 Do
  Begin
    Line := '';
    For J := 0 To NC - 1 Do
    Begin
      S := Cells[R][J];
      If Length(S) > Cols[J].W Then
      Begin
        If Cols[J].W > 3 Then S := Copy(S, 1, Cols[J].W - 3) + '...' Else S := Copy(S, 1, Cols[J].W);
      End;
      If Num[J] Or Cols[J].Right Then S := PadL(S, Cols[J].W)
      Else If J < NC - 1 Then S := PadR(S, Cols[J].W);
      If J > 0 Then Line := Line + ' ';
      Line := Line + S;
    End;
    Res := Res + TrimR(Line) + #10;
  End;
  TableText := Res;
End;

{ vue en liste : Nom : valeur }
Function ListText(Var L : TList; Const Props : TVal; HasProps : Boolean; Width : LongInt) : AnsiString;
Var Cols : TColArr; NC, R, J, W : LongInt; Res, S, Pad : AnsiString; Item : TVal; Cols0 : TStrArr;
Begin
  Res := '';
  For R := 0 To L.N - 1 Do
  Begin
    Item := L.A[R];
    If HasProps Then ColsFromProps(Props, Item, Cols, NC)
    Else If Item.K = vkHash Then
    Begin
      NC := Item.O^.N;
      SetLength(Cols, NC + 1);
      For J := 0 To NC - 1 Do
      Begin
        FillChar(Cols[J], SizeOf(TCol), 0);
        Cols[J].Lbl := Item.O^.Keys[J];
        Cols[J].Prop := Item.O^.Keys[J];
        Cols[J].Expr := NullV;
      End;
    End
    Else
    Begin
      If (Item.K = vkObj) And (HFind(Item.O, '_Table') >= 0) And (HFind(Item.O, '_ListAll') < 0) Then
      Begin
        PropNames(Item, Cols0, NC);
        SetLength(Cols, NC + 1);
        For J := 0 To NC - 1 Do
        Begin
          FillChar(Cols[J], SizeOf(TCol), 0);
          Cols[J].Lbl := Cols0[J];
          Cols[J].Prop := Cols0[J];
          Cols[J].Expr := NullV;
        End;
      End
      Else DefaultCols(Item, Cols, NC);
      If (NC = 0) And (Item.K <> vkObj) Then
      Begin
        Res := Res + #10 + ToStr(Item) + #10;
        Continue;
      End;
    End;
    W := 0;
    For J := 0 To NC - 1 Do If Length(Cols[J].Lbl) > W Then W := Length(Cols[J].Lbl);
    Res := Res + #10;
    For J := 0 To NC - 1 Do
    Begin
      S := ColText(Cols[J], Item);
      Pad := PadR(Cols[J].Lbl, W) + ' : ';
      If Length(Pad) + Length(S) > Width Then
      Begin
        { coupe la valeur sur plusieurs lignes }
        While Length(Pad) + Length(S) > Width Do
        Begin
          Res := Res + Pad + Copy(S, 1, Width - Length(Pad)) + #10;
          S := Copy(S, Width - Length(Pad) + 1, Length(S));
          Pad := Spaces(W + 3);
        End;
      End;
      Res := Res + Pad + S + #10;
    End;
  End;
  ListText := Res + #10;
End;

{ liste d'un repertoire (Get-ChildItem) }
Function DirText(Var L : TList; Width : LongInt) : AnsiString;
Var R, K : LongInt; Res, Dir, Cur, Ln, LenS : AnsiString; It, T : TVal;
Begin
  Res := '';
  Cur := #0;
  For R := 0 To L.N - 1 Do
  Begin
    It := L.A[R];
    Dir := ToStr(HGetV(It.O, 'PSParentPath'));
    If Dir <> Cur Then
    Begin
      Cur := Dir;
      Res := Res + #10'    R'#130'pertoire : ' + Dir + #10#10;
      Res := Res + 'Mode                 LastWriteTime         Length Name' + #10;
      Res := Res + '----                 -------------         ------ ----' + #10;
    End;
    T := HGetV(It.O, 'LastWriteTime');
    If It.O^.TypeName = tnDir Then LenS := '' Else LenS := ToStr(HGetV(It.O, 'Length'));
    Ln := PadR(ToStr(HGetV(It.O, 'Mode')), 13);
    If T.K = vkDate Then Ln := Ln + PadL(DateFmt(T.D, 'dd/MM/yyyy'), 10) + PadL(DateFmt(T.D, 'HH:mm'), 11)
    Else Ln := Ln + Spaces(21);
    Ln := Ln + PadL(LenS, 15) + ' ' + ToStr(HGetV(It.O, 'Name'));
    If Length(Ln) > Width Then Ln := Copy(Ln, 1, Width);
    Res := Res + Ln + #10;
    K := 0;
    If K = 1 Then ;
  End;
  DirText := Res + #10;
End;

{ choisit la vue d'un groupe d'objets de meme forme }
Function GroupText0(Var L : TList; Width : LongInt) : AnsiString; Forward;

Function GroupText(Var L : TList; Width : LongInt) : AnsiString;
Var First : TVal;
Begin
  First := L.A[0];
  If (First.K = vkObj) And (HFind(First.O, '_Group') >= 0) Then
    GroupText := #10'   ' + ToStr(HGetV(First.O, '_Group')) + #10 + GroupText0(L, Width)
  Else GroupText := GroupText0(L, Width);
End;

Function GroupText0(Var L : TList; Width : LongInt) : AnsiString;
Var First : TVal; Cols : TColArr; NC : LongInt; Names : TStrArr; NN : LongInt; HL : TList; K, J : LongInt; H : TVal;
Begin
  First := L.A[0];
  If (First.K = vkObj) And ((First.O^.TypeName = tnFile) Or (First.O^.TypeName = tnDir)) Then
  Begin
    GroupText0 := DirText(L, Width);
    Exit;
  End;
  If First.K = vkHash Then
  Begin
    { Name / Value }
    ListInit(HL);
    For K := 0 To L.N - 1 Do
    Begin
      H := L.A[K];
      For J := 0 To H.O^.N - 1 Do ListAdd(HL, MakeKV(H.O^.Keys[J], H.O^.Items[J]));
    End;
    SetLength(Cols, 2);
    FillChar(Cols[0], SizeOf(TCol) * 2, 0);
    Cols[0].Lbl := 'Name'; Cols[0].Prop := 'Name'; Cols[0].Expr := NullV;
    Cols[1].Lbl := 'Value'; Cols[1].Prop := 'Value'; Cols[1].Expr := NullV;
    If HL.N = 0 Then GroupText0 := ''
    Else GroupText0 := #10 + TableText(HL, Cols, 2, Width, False) + #10;
    Exit;
  End;
  If (First.K = vkObj) And (HFind(First.O, '_Table') >= 0) Then
  Begin
    DefaultCols(First, Cols, NC);
    GroupText0 := #10 + TableText(L, Cols, NC, Width, False) + #10;
    Exit;
  End;
  If (First.K = vkObj) And (HFind(First.O, '_List') >= 0) Then
  Begin
    GroupText0 := ListText(L, NullV, False, Width);
    Exit;
  End;
  PropNames(First, Names, NN);
  If NN = 0 Then
  Begin
    GroupText0 := '';
    For K := 0 To L.N - 1 Do GroupText0 := GroupText0 + ToStr(L.A[K]) + #10;
    Exit;
  End;
  If NN <= 4 Then
  Begin
    DefaultCols(First, Cols, NC);
    GroupText0 := #10 + TableText(L, Cols, NC, Width, False) + #10;
  End
  Else GroupText0 := ListText(L, NullV, False, Width);
End;

Function ScalarText(Const V : TVal) : AnsiString;
Begin
  Case V.K Of
    vkDate : ScalarText := DateLong(V.D);
    vkSB : ScalarText := V.O^.Data;
  Else
    ScalarText := ToStr(V);
  End;
End;

Function IsScalar(Const V : TVal) : Boolean;
Begin
  IsScalar := (V.K In [vkNull, vkBool, vkInt, vkNum, vkStr, vkDate, vkSB]) Or
    ((V.K = vkObj) And ((V.O^.Flags And ofAsString) <> 0));
End;

Function SpanObj(Const V : TVal) : TVal;
Var R : TVal; Ms : Double; X : TVal;
Const Nm : Array[0..10] Of String[20] = ('Days', 'Hours', 'Minutes', 'Seconds', 'Milliseconds', 'Ticks', 'TotalDays',
  'TotalHours', 'TotalMinutes', 'TotalSeconds', 'TotalMilliseconds');
Var K : LongInt;
Begin
  R := VObjNew('System.TimeSpan');
  Ms := V.D;
  For K := 0 To 10 Do
  Begin
    SpanMember(Ms, UpStr(Nm[K]), X);
    HSet(R.O, Nm[K], X);
  End;
  SpanObj := R;
End;

Function TypeObj(Const V : TVal) : TVal;
Var R : TVal;
Begin
  R := VObjNew('System.RuntimeType');
  HSet(R.O, 'IsPublic', VBool(True));
  HSet(R.O, 'IsSerial', VBool(True));
  HSet(R.O, 'Name', VStr(ShortType(FullTypeName(V.S))));
  HSet(R.O, 'BaseType', VStr('System.Object'));
  TypeObj := R;
End;

{ texte complet d'une liste d'objets (Out-String, fichiers) }
Function OutStringOf(Var L : TList; Width : LongInt) : AnsiString;
Var Res, Key, K2 : AnsiString; K, J : LongInt; G : TList; V : TVal;
Begin
  Res := '';
  ListInit(G);
  Key := '';
  For K := 0 To L.N - 1 Do
  Begin
    V := L.A[K];
    If V.K = vkSpan Then V := SpanObj(V);
    If V.K = vkType Then V := TypeObj(V);
    If V.K = vkArr Then
    Begin
      For J := 0 To V.O^.N - 1 Do
        If IsScalar(V.O^.Items[J]) Then Res := Res + ScalarText(V.O^.Items[J]) + #10;
      Continue;
    End;
    If IsScalar(V) Then
    Begin
      If G.N > 0 Then
      Begin
        Res := Res + GroupText(G, Width);
        ListClear(G);
      End;
      If V.K <> vkNull Then Res := Res + ScalarText(V) + #10;
      Continue;
    End;
    If IsType(V, tnErr) Then
    Begin
      If G.N > 0 Then
      Begin
        Res := Res + GroupText(G, Width);
        ListClear(G);
      End;
      Res := Res + ToStr(V) + #10;
      Continue;
    End;
    K2 := ShapeKey(V);
    If (G.N > 0) And (K2 <> Key) Then
    Begin
      Res := Res + GroupText(G, Width);
      ListClear(G);
    End;
    Key := K2;
    ListAdd(G, V);
  End;
  If G.N > 0 Then Res := Res + GroupText(G, Width);
  OutStringOf := Res;
End;

{ ---------- Out-Default ---------- }

Procedure OutDefaultFlush;
Var T : AnsiString; Sv : TList;
Begin
  If Pending.N = 0 Then Exit;
  Sv := Pending;
  SetLength(Pending.A, 0);
  Pending.N := 0;
  PendKey := '';
  T := GroupText(Sv, ScreenCols - 1);
  ConOut(T);
End;

Procedure OutDefaultPush(Const V0 : TVal);
Var K : LongInt; Key : AnsiString; V : TVal;
Begin
  V := V0;
  If V.K = vkSpan Then V := SpanObj(V);
  If V.K = vkType Then V := TypeObj(V);
  If V.K = vkArr Then
  Begin
    For K := 0 To V.O^.N - 1 Do OutDefaultPush(V.O^.Items[K]);
    Exit;
  End;
  If IsScalar(V) Then
  Begin
    OutDefaultFlush;
    If V.K = vkNull Then Exit;
    If ConCol > 0 Then ConOut(#10);
    ConOut(ScalarText(V) + #10);
    Exit;
  End;
  If IsType(V, tnErr) Then
  Begin
    OutDefaultFlush;
    ShowErrorRec(V);
    Exit;
  End;
  Key := ShapeKey(V);
  If (Pending.N > 0) And (Key <> PendKey) Then OutDefaultFlush;
  If ConCol > 0 Then ConOut(#10);
  PendKey := Key;
  ListAdd(Pending, V);
  { liste trop longue : affichage partiel (memoire) }
  If (Pending.N >= 500) And (Key <> '#fs') Then OutDefaultFlush;
End;

{ ==================================================================== }
{ Partie 10 - Table des applets, sortie, objets                        }
{ ==================================================================== }

Const
  { codes des applets }
  cmWriteOutput = 1; cmWriteHost = 2; cmWriteError = 3; cmWriteWarning = 4; cmWriteVerbose = 5;
  cmWriteDebug = 6; cmWriteInformation = 7; cmWriteProgress = 8; cmReadHost = 9; cmClearHost = 10;
  cmOutHost = 11; cmOutNull = 12; cmOutString = 13; cmOutFile = 14; cmFormatTable = 15; cmFormatList = 16;
  cmFormatWide = 17; cmFormatHex = 18; cmForEach = 19; cmWhere = 20; cmSelect = 21; cmSort = 22;
  cmGroup = 23; cmMeasure = 24; cmCompare = 25; cmTee = 26; cmGetMember = 27; cmAddMember = 28;
  cmNewObject = 29; cmGetUnique = 30; cmSelectString = 31; cmGetRandom = 32; cmMeasureCommand = 33;
  cmInvokeCommand = 34; cmInvokeExpression = 35; cmStartSleep = 36; cmGetDate = 37; cmNewTimeSpan = 38;
  cmGetVariable = 39; cmSetVariable = 40; cmNewVariable = 41; cmRemoveVariable = 42; cmClearVariable = 43;
  cmGetAlias = 44; cmSetAlias = 45; cmGetCommand = 46; cmGetHelp = 47; cmGetHistory = 48; cmClearHistory = 49;
  cmGetHost = 50; cmGetCulture = 51; cmGetLocation = 52; cmSetLocation = 53; cmPushLocation = 54;
  cmPopLocation = 55; cmGetChildItem = 56; cmGetItem = 57; cmNewItem = 58; cmMkdir = 59; cmRemoveItem = 60;
  cmCopyItem = 61; cmMoveItem = 62; cmRenameItem = 63; cmTestPath = 64; cmResolvePath = 65; cmSplitPath = 66;
  cmJoinPath = 67; cmGetContent = 68; cmSetContent = 69; cmAddContent = 70; cmClearContent = 71;
  cmGetFileHash = 72; cmCompressArchive = 73; cmExpandArchive = 74; cmGetClipboard = 75; cmSetClipboard = 76;
  cmToJson = 77; cmFromJson = 78; cmToCsv = 79; cmFromCsv = 80; cmExportCsv = 81; cmImportCsv = 82;
  cmToHtml = 83; cmFromStringData = 84; cmGetProcess = 85; cmStopProcess = 86; cmStartProcess = 87;
  cmGetComputerInfo = 88; cmGetWmiObject = 89; cmGetPSDrive = 90; cmGetVolume = 91; cmGetDisk = 92;
  cmTestConnection = 93; cmTestNetConnection = 94; cmResolveDns = 95; cmGetNetIPAddress = 96;
  cmGetNetIPConfig = 97; cmInvokeWebRequest = 98; cmInvokeRestMethod = 99; cmSetStrictMode = 100;
  cmGetExecPolicy = 101; cmSetExecPolicy = 102; cmImportModule = 103; cmGetModule = 104; cmJoinString = 105;
  cmTestJson = 106; cmNewGuid = 107; cmGetUptime = 108; cmGetTimeZone = 109; cmGetItemProperty = 110;
  cmConvertPath = 111; cmInvokeItem = 112; cmGetPSProvider = 113; cmGetNetAdapter = 114; cmGetError = 115;
  cmUpdateHelp = 116; cmGetVerb = 117; cmOutGridView = 118; cmGetCim = 119; cmStartTranscript = 120;
  cmStopTranscript = 121; cmWaitProcess = 122; cmInvokeHistory = 123; cmNewAlias = 124; cmRemoveAlias = 125;
  cmMore = 126; cmSetDate = 127; cmGetService = 128; cmTestJsonX = 129; cmConvertToXml = 130;
  cmGetEventLog = 131; cmRestartComputer = 132; cmStopComputer = 133; cmSetItem = 134; cmGetPSCallStack = 135;
  cmExit = 136; cmGetFileContentHex = 137; cmSetLocationUp = 138; cmSetLocationRoot = 139; cmOutPrinter = 140;

Var
  CmdN : LongInt;
  CmdNames, CmdUNames, CmdSpecs, CmdDescs : TStrArr;
  CmdCodes : Array Of LongInt;
  LocStack : TStrArr;
  NLoc : LongInt;
  HistArr : TStrArr;
  NHist : LongInt;
  TranscriptFile : AnsiString;

Procedure RegCmd(Code : LongInt; Const Name, Spec, Desc : AnsiString);
Begin
  If CmdN >= Length(CmdNames) Then
  Begin
    SetLength(CmdNames, CmdN * 2 + 64);
    SetLength(CmdUNames, CmdN * 2 + 64);
    SetLength(CmdSpecs, CmdN * 2 + 64);
    SetLength(CmdDescs, CmdN * 2 + 64);
    SetLength(CmdCodes, CmdN * 2 + 64);
  End;
  CmdNames[CmdN] := Name;
  CmdUNames[CmdN] := UpStr(Name);
  CmdSpecs[CmdN] := Spec;
  CmdDescs[CmdN] := Desc;
  CmdCodes[CmdN] := Code;
  Inc(CmdN);
End;

Function CmdletFind(Const UName : AnsiString) : LongInt;
Var K : LongInt;
Begin
  For K := 0 To CmdN - 1 Do
    If CmdUNames[K] = UName Then
    Begin
      CmdletFind := K;
      Exit;
    End;
  CmdletFind := -1;
End;

Function CmdletSpecOf(Id : LongInt) : AnsiString;
Begin
  If (Id >= 0) And (Id < CmdN) Then CmdletSpecOf := CmdSpecs[Id] Else CmdletSpecOf := '';
End;

Function CmdletNameOf(Id : LongInt) : AnsiString;
Begin
  If (Id >= 0) And (Id < CmdN) Then CmdletNameOf := CmdNames[Id] Else CmdletNameOf := '';
End;

{ ---------- acces aux parametres lies ---------- }

Function BHas(Const B : TVal; Const N : AnsiString) : Boolean;
Begin
  BHas := HFind(B.O, N) >= 0;
End;

Function BGet(Const B : TVal; Const N : AnsiString) : TVal;
Begin
  BGet := HGetV(B.O, N);
End;

Function BSw(Const B : TVal; Const N : AnsiString) : Boolean;
Var V : TVal;
Begin
  If HGet(B.O, N, V) Then BSw := ToBool(V) Else BSw := False;
End;

Function BStr(Const B : TVal; Const N : AnsiString) : AnsiString;
Var V : TVal;
Begin
  If HGet(B.O, N, V) Then BStr := ToStr(V) Else BStr := '';
End;

Function BInt(Const B : TVal; Const N : AnsiString; Def : LongInt) : LongInt;
Var V : TVal;
Begin
  If HGet(B.O, N, V) And (V.K <> vkNull) Then BInt := ToInt(V) Else BInt := Def;
End;

{ valeur -> liste de chaines (tableaux enumeres) }
Function ValStrs(Const V : TVal; Var L : TStrArr) : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  SetLength(L, 0);
  If V.K = vkNull Then
  Begin
    ValStrs := 0;
    Exit;
  End;
  If V.K = vkArr Then
  Begin
    SetLength(L, V.O^.N + 1);
    For K := 0 To V.O^.N - 1 Do
    Begin
      L[N] := ToStr(V.O^.Items[K]);
      Inc(N);
    End;
  End
  Else
  Begin
    SetLength(L, 1);
    L[0] := ToStr(V);
    N := 1;
  End;
  ValStrs := N;
End;

Function BStrs(Const B : TVal; Const N : AnsiString; Var L : TStrArr) : LongInt;
Begin
  BStrs := ValStrs(BGet(B, N), L);
End;

{ entree enumeree (tableaux deplies) }
Procedure InpFlat(Var Inp : TList; Var L : TList);
Var K : LongInt;
Begin
  ListInit(L);
  For K := 0 To Inp.N - 1 Do ListAddEnum(L, Inp.A[K]);
End;

Function NewNamed(Const TypeName : AnsiString) : TVal;
Var R : TVal;
Begin
  R := VObjNew(TypeName);
  NewNamed := R;
End;

Procedure OutLines(Const Txt : AnsiString; Var Out : TList);
Var L : TStrArr; K, N : LongInt;
Begin
  SplitLines(Txt, L);
  N := Length(L);
  { la derniere ligne vide d'un texte termine par LF n'est pas une ligne }
  If (N > 0) And (L[N - 1] = '') And (Txt <> '') And (Txt[Length(Txt)] = #10) Then Dec(N);
  For K := 0 To N - 1 Do ListAdd(Out, VStr(L[K]));
End;

Function PrefOf(Const Name : AnsiString) : AnsiString;
Var V : TVal;
Begin
  If VarFind(Name, V) Then PrefOf := UpStr(ToStr(V)) Else PrefOf := '';
End;

{ -Verbose passe a la fonction avancee en cours }
Function BoundSwitchUp(Const Name : AnsiString) : Boolean;
Var V : TVal;
Begin
  BoundSwitchUp := False;
  If VarFind('PSBoundParameters', V) And (V.K = vkHash) Then
    If HFind(V.O, Name) >= 0 Then BoundSwitchUp := ToBool(HGetV(V.O, Name));
End;

Procedure ShowStream(Const Prefix, Msg : AnsiString; Fg : LongInt);
Begin
  OutDefaultFlush;
  If ConCol > 0 Then ConOut(#10);
  HostWrite(Prefix + Msg, Fg, -1, True);
End;

Procedure WriteWarningMsg(Const Msg : AnsiString; Const B : TVal);
Var P : AnsiString;
Begin
  P := '';
  If BHas(B, 'WarningAction') Then P := UpStr(BStr(B, 'WarningAction'))
  Else P := PrefOf('WarningPreference');
  If (P = 'SILENTLYCONTINUE') Or (P = 'IGNORE') Or (WarnMode = 3) Then Exit;
  If P = 'STOP' Then
    ThrowFull('L''ex'#130'cution de la commande s''est arr'#136't'#130'e, car la variable de pr'#130'f'#130'rence ' +
      #174' WarningPreference '#175' ou le param'#138'tre commun a la valeur Stop : ' + Msg, 'ActionPreferenceStopException',
      'ActionPreferenceStop', 'OperationStopped');
  If (WarnMode = 2) And (CurPipeOut <> Nil) Then
  Begin
    ListAdd(CurPipeOut^, VStr('AVERTISSEMENT : ' + Msg));
    Exit;
  End;
  ShowStream('AVERTISSEMENT : ', Msg, ccYellow);
End;

{ ---------- vues de mise en forme (Format-*) ---------- }

{ colonnes d'un tableau pour un groupe d'objets de meme forme }
Procedure GroupCols(Const First : TVal; Var Cols : TColArr; Var NC : LongInt);
Begin
  If First.K = vkHash Then
  Begin
    SetLength(Cols, 2);
    FillChar(Cols[0], SizeOf(TCol) * 2, 0);
    Cols[0].Lbl := 'Name'; Cols[0].Prop := 'Key'; Cols[0].Expr := NullV;
    Cols[1].Lbl := 'Value'; Cols[1].Prop := 'Value'; Cols[1].Expr := NullV;
    NC := 2;
  End
  Else If (First.K = vkObj) And ((First.O^.TypeName = tnFile) Or (First.O^.TypeName = tnDir)) Then
  Begin
    SetLength(Cols, 4);
    FillChar(Cols[0], SizeOf(TCol) * 4, 0);
    Cols[0].Lbl := 'Mode'; Cols[0].Prop := 'Mode'; Cols[0].Expr := NullV;
    Cols[1].Lbl := 'LastWriteTime'; Cols[1].Prop := 'LastWriteTime'; Cols[1].Expr := NullV;
    Cols[2].Lbl := 'Length'; Cols[2].Prop := 'Length'; Cols[2].Expr := NullV;
    Cols[3].Lbl := 'Name'; Cols[3].Prop := 'Name'; Cols[3].Expr := NullV;
    NC := 4;
  End
  Else DefaultCols(First, Cols, NC);
End;

{ Format-Table : texte }
Function FormatTableText(Var L : TList; Const Props : TVal; HasProps, NoHead : Boolean; Const GroupBy : TVal;
  Width : LongInt) : AnsiString;
Var Res, Key, K2, GKey, GK2 : AnsiString; K, NC : LongInt; G, HL : TList; V : TVal; Cols : TColArr;

  Procedure Flush;
  Var J, Q : LongInt; H : TVal;
  Begin
    If G.N = 0 Then Exit;
    If GroupBy.K <> vkNull Then Res := Res + #10'   ' + ToStr(GroupBy) + ': ' + GKey + #10;
    If HasProps Then ColsFromProps(Props, G.A[0], Cols, NC)
    Else GroupCols(G.A[0], Cols, NC);
    If (G.A[0].K = vkHash) And Not HasProps Then
    Begin
      ListInit(HL);
      For J := 0 To G.N - 1 Do
      Begin
        H := G.A[J];
        For Q := 0 To H.O^.N - 1 Do ListAdd(HL, MakeKV(H.O^.Keys[Q], H.O^.Items[Q]));
      End;
      Res := Res + #10 + TableText(HL, Cols, NC, Width, NoHead) + #10;
    End
    Else If NC = 0 Then
    Begin
      For J := 0 To G.N - 1 Do Res := Res + ToStr(G.A[J]) + #10;
    End
    Else Res := Res + #10 + TableText(G, Cols, NC, Width, NoHead) + #10;
    ListClear(G);
  End;

Begin
  Res := '';
  ListInit(G);
  Key := #0;
  GKey := #0;
  For K := 0 To L.N - 1 Do
  Begin
    V := L.A[K];
    If V.K = vkSpan Then V := SpanObj(V);
    If V.K = vkType Then V := TypeObj(V);
    If IsScalar(V) And Not HasProps Then
    Begin
      Flush;
      If V.K <> vkNull Then Res := Res + ScalarText(V) + #10;
      Continue;
    End;
    If HasProps Then K2 := '#props' Else K2 := ShapeKey(V);
    If GroupBy.K <> vkNull Then
    Begin
      If GroupBy.K = vkSB Then GK2 := ToStr(SBInvokeItem(GroupBy, V, True))
      Else GK2 := ToStr(GetMember(V, ToStr(GroupBy)));
      If GK2 <> GKey Then
      Begin
        Flush;
        GKey := GK2;
      End;
    End;
    If (G.N > 0) And (K2 <> Key) Then Flush;
    Key := K2;
    ListAdd(G, V);
  End;
  Flush;
  FormatTableText := Res;
End;

Function FormatListText(Var L : TList; Const Props : TVal; HasProps : Boolean; Width : LongInt) : AnsiString;
Var Res : AnsiString; K : LongInt; G : TList; V : TVal;
Begin
  Res := '';
  ListInit(G);
  For K := 0 To L.N - 1 Do
  Begin
    V := L.A[K];
    If V.K = vkSpan Then V := SpanObj(V);
    If V.K = vkType Then V := TypeObj(V);
    If V.K = vkDate Then
    Begin
      If G.N > 0 Then Begin Res := Res + ListText(G, Props, HasProps, Width); ListClear(G); End;
      V := VObjNew('System.DateTime');
      HSet(V.O, 'DateTime', VStr(DateLong(L.A[K].D)));
      HSet(V.O, 'Date', VDate(FloorD(L.A[K].D)));
      HSet(V.O, 'Day', GetMember(L.A[K], 'Day'));
      HSet(V.O, 'DayOfWeek', GetMember(L.A[K], 'DayOfWeek'));
      HSet(V.O, 'DayOfYear', GetMember(L.A[K], 'DayOfYear'));
      HSet(V.O, 'Hour', GetMember(L.A[K], 'Hour'));
      HSet(V.O, 'Minute', GetMember(L.A[K], 'Minute'));
      HSet(V.O, 'Month', GetMember(L.A[K], 'Month'));
      HSet(V.O, 'Second', GetMember(L.A[K], 'Second'));
      HSet(V.O, 'Millisecond', GetMember(L.A[K], 'Millisecond'));
      HSet(V.O, 'Year', GetMember(L.A[K], 'Year'));
      HSet(V.O, 'Ticks', GetMember(L.A[K], 'Ticks'));
    End;
    If IsScalar(V) And Not HasProps Then
    Begin
      If G.N > 0 Then Begin Res := Res + ListText(G, Props, HasProps, Width); ListClear(G); End;
      If V.K <> vkNull Then Res := Res + ScalarText(V) + #10;
      Continue;
    End;
    If V.K = vkHash Then
    Begin
      If G.N > 0 Then Begin Res := Res + ListText(G, Props, HasProps, Width); ListClear(G); End;
      ListAdd(G, V);
      Res := Res + ListText(G, Props, HasProps, Width);
      ListClear(G);
      Continue;
    End;
    ListAdd(G, V);
  End;
  If G.N > 0 Then Res := Res + ListText(G, Props, HasProps, Width);
  If Res <> '' Then Res := Res + #10;
  FormatListText := Res;
End;

Function FormatWideText(Var L : TList; Const Prop : AnsiString; Cols, Width : LongInt; Auto : Boolean) : AnsiString;
Var Res, Line, S : AnsiString; K, J, W, Mx : LongInt; Cells : TStrArr; V : TVal;
Begin
  SetLength(Cells, L.N + 1);
  Mx := 1;
  For K := 0 To L.N - 1 Do
  Begin
    V := L.A[K];
    If Prop <> '' Then S := CellText(GetMember(V, Prop))
    Else If (V.K = vkObj) And (HFind(V.O, 'Name') >= 0) Then
    Begin
      S := ToStr(HGetV(V.O, 'Name'));
      If (V.O^.TypeName = tnDir) Then S := '[' + S + ']';
    End
    Else S := CellText(V);
    Cells[K] := S;
    If Length(S) > Mx Then Mx := Length(S);
  End;
  If Auto Or (Cols <= 0) Then
  Begin
    Cols := Width Div (Mx + 2);
    If Cols < 1 Then Cols := 1;
    If (Not Auto) And (Cols > 2) Then Cols := 2;
  End;
  W := Width Div Cols;
  Res := #10;
  Line := '';
  J := 0;
  For K := 0 To L.N - 1 Do
  Begin
    S := Cells[K];
    If Length(S) > W - 1 Then S := Copy(S, 1, W - 4) + '...';
    Inc(J);
    If J < Cols Then Line := Line + PadR(S, W) Else Line := Line + S;
    If J = Cols Then
    Begin
      Res := Res + TrimR(Line) + #10;
      Line := '';
      J := 0;
    End;
  End;
  If Line <> '' Then Res := Res + TrimR(Line) + #10;
  FormatWideText := Res + #10;
End;

{ ---------- Select-Object ---------- }

Function SelectProject(Const B : TVal; Const Item : TVal) : TVal;
Var Props, R, X : TVal; Cols : TColArr; NC, K, J, NE : LongInt; Ex : TStrArr; Skip : Boolean; Exp : AnsiString;
Begin
  Exp := BStr(B, 'ExpandProperty');
  Props := BGet(B, 'Property');
  If Props.K = vkNull Then
  Begin
    If Exp <> '' Then
    Begin
      X := GetMember(Item, Exp);
      If (X.K = vkNull) And Not ((Item.K = vkObj) And (HFind(Item.O, Exp) >= 0)) And
         Not ((Item.K = vkHash) And (HFind(Item.O, Exp) >= 0)) Then
        WriteErr('La propri'#130't'#130' ' + #174 + ' ' + Exp + ' ' + #175 + ' est introuvable.', 'PSArgumentException',
          'ExpandPropertyNotFound', 'InvalidArgument', Item);
      SelectProject := X;
    End
    Else SelectProject := Item;
    Exit;
  End;
  ColsFromProps(Props, Item, Cols, NC);
  NE := BStrs(B, 'ExcludeProperty', Ex);
  R := NewPSObj;
  For K := 0 To NC - 1 Do
  Begin
    If (Cols[K].Prop = '*') And (Cols[K].Expr.K = vkNull) Then
    Begin
      { tout copier }
      If Item.K = vkObj Then
        For J := 0 To Item.O^.N - 1 Do
        Begin
          If Copy(Item.O^.Keys[J], 1, 1) = '_' Then Continue;
          HSet(R.O, Item.O^.Keys[J], Item.O^.Items[J]);
        End;
      Continue;
    End;
    Skip := False;
    For J := 0 To NE - 1 Do If WildMatch(Ex[J], Cols[K].Lbl, False) Then Skip := True;
    If Skip Then Continue;
    HSet(R.O, Cols[K].Lbl, ColValue(Cols[K], Item));
  End;
  For J := 0 To NE - 1 Do
    For K := R.O^.N - 1 DownTo 0 Do
      If WildMatch(Ex[J], R.O^.Keys[K], False) Then HDel(R.O, R.O^.Keys[K]);
  If Exp <> '' Then
  Begin
    X := GetMember(Item, Exp);
    If X.K = vkObj Then
    Begin
      For K := 0 To R.O^.N - 1 Do HSet(X.O, R.O^.Keys[K], R.O^.Items[K]);
      SelectProject := X;
    End
    Else SelectProject := X;
    Exit;
  End;
  SelectProject := R;
End;

Procedure DoSelect(Const B : TVal; Var Inp : TList; Var Out : TList);
Var L, U : TList; K, J, First, Last, Skip, SkipLast, A, Z, NI : LongInt; Idx : TVal; Dup : Boolean; Ix : Array Of Boolean;
Begin
  InpFlat(Inp, L);
  First := BInt(B, 'First', -1);
  Last := BInt(B, 'Last', -1);
  Skip := BInt(B, 'Skip', 0);
  SkipLast := BInt(B, 'SkipLast', 0);
  A := Skip;
  Z := L.N - 1 - SkipLast;
  If First >= 0 Then
  Begin
    If A + First - 1 < Z Then Z := A + First - 1;
  End;
  If Last >= 0 Then
  Begin
    If Z - Last + 1 > A Then A := Z - Last + 1;
  End;
  If BHas(B, 'Index') Then
  Begin
    SetLength(Ix, L.N + 1);
    For K := 0 To L.N - 1 Do Ix[K] := False;
    Idx := BGet(B, 'Index');
    If Idx.K = vkArr Then
    Begin
      For K := 0 To Idx.O^.N - 1 Do
      Begin
        NI := ToInt(Idx.O^.Items[K]);
        If NI < 0 Then NI := L.N + NI;
        If (NI >= 0) And (NI < L.N) Then Ix[NI] := True;
      End;
    End
    Else
    Begin
      NI := ToInt(Idx);
      If NI < 0 Then NI := L.N + NI;
      If (NI >= 0) And (NI < L.N) Then Ix[NI] := True;
    End;
    For K := 0 To L.N - 1 Do If Ix[K] Then ListAddEnum(Out, SelectProject(B, L.A[K]));
    Exit;
  End;
  ListInit(U);
  For K := A To Z Do
  Begin
    If BSw(B, 'Unique') Then
    Begin
      Dup := False;
      For J := 0 To U.N - 1 Do
        If EqVals(U.A[J], L.A[K], True) Then
        Begin
          Dup := True;
          Break;
        End;
      If Dup Then Continue;
      ListAdd(U, L.A[K]);
    End;
    ListAddEnum(Out, SelectProject(B, L.A[K]));
  End;
End;

{ ---------- Sort-Object ---------- }

Type
  TSortKey = Record
    Expr : TVal;
    Prop : AnsiString;
    Desc : Boolean;
  End;

Var
  SortKeys : Array Of TSortKey;
  NSortKeys : LongInt;
  SortVals : Array Of TValArr;
  SortCase : Boolean;
  SortDescAll : Boolean;

Function SortCmp(A, B : LongInt) : LongInt;
Var K, C : LongInt;
Begin
  For K := 0 To NSortKeys - 1 Do
  Begin
    C := CmpVals(SortVals[A][K], SortVals[B][K], SortCase);
    If SortKeys[K].Desc Then C := -C;
    If C <> 0 Then
    Begin
      SortCmp := C;
      Exit;
    End;
  End;
  SortCmp := 0;
End;

Procedure MergeSortIdx(Var Ix : Array Of LongInt; Var Tmp : Array Of LongInt; Lo, Hi : LongInt);
Var Mid, I, J, K : LongInt;
Begin
  If Hi - Lo < 1 Then Exit;
  Mid := (Lo + Hi) Div 2;
  MergeSortIdx(Ix, Tmp, Lo, Mid);
  MergeSortIdx(Ix, Tmp, Mid + 1, Hi);
  I := Lo; J := Mid + 1; K := Lo;
  While (I <= Mid) And (J <= Hi) Do
  Begin
    If SortCmp(Ix[J], Ix[I]) < 0 Then
    Begin
      Tmp[K] := Ix[J];
      Inc(J);
    End
    Else
    Begin
      Tmp[K] := Ix[I];
      Inc(I);
    End;
    Inc(K);
  End;
  While I <= Mid Do Begin Tmp[K] := Ix[I]; Inc(I); Inc(K); End;
  While J <= Hi Do Begin Tmp[K] := Ix[J]; Inc(J); Inc(K); End;
  For K := Lo To Hi Do Ix[K] := Tmp[K];
End;

Procedure SetupSortKeys(Const Props : TVal; Desc : Boolean);
Var Items : TValArr; NI, K : LongInt; P, X : TVal;
Begin
  NSortKeys := 0;
  If Props.K = vkNull Then
  Begin
    SetLength(SortKeys, 1);
    SortKeys[0].Expr := NullV;
    SortKeys[0].Prop := '';
    SortKeys[0].Desc := Desc;
    NSortKeys := 1;
    Exit;
  End;
  If Props.K = vkArr Then
  Begin
    NI := Props.O^.N;
    SetLength(Items, NI + 1);
    For K := 0 To NI - 1 Do Items[K] := Props.O^.Items[K];
  End
  Else
  Begin
    NI := 1;
    SetLength(Items, 1);
    Items[0] := Props;
  End;
  SetLength(SortKeys, NI + 1);
  For K := 0 To NI - 1 Do
  Begin
    P := Items[K];
    SortKeys[K].Expr := NullV;
    SortKeys[K].Prop := '';
    SortKeys[K].Desc := Desc;
    If P.K = vkHash Then
    Begin
      X := HGetV(P.O, 'Expression');
      If X.K = vkNull Then X := HGetV(P.O, 'E');
      If X.K = vkSB Then SortKeys[K].Expr := X Else SortKeys[K].Prop := ToStr(X);
      If HFind(P.O, 'Descending') >= 0 Then SortKeys[K].Desc := ToBool(HGetV(P.O, 'Descending'));
      If HFind(P.O, 'Ascending') >= 0 Then SortKeys[K].Desc := Not ToBool(HGetV(P.O, 'Ascending'));
    End
    Else If P.K = vkSB Then SortKeys[K].Expr := P
    Else SortKeys[K].Prop := ToStr(P);
  End;
  NSortKeys := NI;
End;

Function SortKeyVal(K : LongInt; Const Item : TVal) : TVal;
Begin
  If SortKeys[K].Expr.K = vkSB Then SortKeyVal := SBInvokeItem(SortKeys[K].Expr, Item, True)
  Else If SortKeys[K].Prop = '' Then SortKeyVal := Item
  Else SortKeyVal := GetMember(Item, SortKeys[K].Prop);
End;

{ trie la liste L (indices dans Ix) }
Procedure SortList(Var L : TList; Const Props : TVal; Desc, CaseS : Boolean; Var Ix : Array Of LongInt);
Var Tmp : Array Of LongInt; K, J : LongInt;
Begin
  SetupSortKeys(Props, Desc);
  SortCase := CaseS;
  SetLength(SortVals, L.N + 1);
  For K := 0 To L.N - 1 Do
  Begin
    SetLength(SortVals[K], NSortKeys + 1);
    For J := 0 To NSortKeys - 1 Do SortVals[K][J] := SortKeyVal(J, L.A[K]);
  End;
  For K := 0 To L.N - 1 Do Ix[K] := K;
  SetLength(Tmp, L.N + 1);
  If L.N > 1 Then MergeSortIdx(Ix, Tmp, 0, L.N - 1);
End;

Procedure DoSort(Const B : TVal; Var Inp : TList; Var Out : TList);
Var L : TList; Ix : Array Of LongInt; K, A, Z, Top, Bottom : LongInt; Uniq : Boolean; Last : LongInt;
Begin
  InpFlat(Inp, L);
  SetLength(Ix, L.N + 1);
  SortList(L, BGet(B, 'Property'), BSw(B, 'Descending'), BSw(B, 'CaseSensitive'), Ix);
  Uniq := BSw(B, 'Unique');
  A := 0; Z := L.N - 1;
  Top := BInt(B, 'Top', -1);
  Bottom := BInt(B, 'Bottom', -1);
  If (Top >= 0) And (Top - 1 < Z) Then Z := Top - 1;
  If (Bottom >= 0) And (L.N - Bottom > A) Then A := L.N - Bottom;
  Last := -1;
  For K := A To Z Do
  Begin
    If Uniq And (Last >= 0) And (SortCmp(Ix[Last], Ix[K]) = 0) Then Continue;
    ListAdd(Out, L.A[Ix[K]]);
    Last := K;
  End;
  SetLength(SortVals, 0);
End;

{ ---------- Group-Object ---------- }

Procedure DoGroup(Const B : TVal; Var Inp : TList; Var Out : TList);
Var L : TList; Keys : TStrArr; Groups : TValArr; KeyVals : TValArr; NG, K, J, G : LongInt; S : AnsiString;
    Props : TVal; KV, Gr, H, Vals : TVal; CaseS : Boolean; Parts : AnsiString; NoEl : Boolean;
Begin
  InpFlat(Inp, L);
  Props := BGet(B, 'Property');
  SetupSortKeys(Props, False);
  CaseS := BSw(B, 'CaseSensitive');
  NoEl := BSw(B, 'NoElement');
  NG := 0;
  SetLength(Keys, L.N + 1);
  SetLength(Groups, L.N + 1);
  SetLength(KeyVals, L.N + 1);
  For K := 0 To L.N - 1 Do
  Begin
    Parts := '';
    Vals := VArrNew;
    For J := 0 To NSortKeys - 1 Do
    Begin
      KV := SortKeyVal(J, L.A[K]);
      ArrAdd(Vals.O, KV);
      If J > 0 Then Parts := Parts + ', ';
      Parts := Parts + ToStr(KV);
    End;
    G := -1;
    For J := 0 To NG - 1 Do
      If (CaseS And (Keys[J] = Parts)) Or ((Not CaseS) And SameText(Keys[J], Parts)) Then
      Begin
        G := J;
        Break;
      End;
    If G < 0 Then
    Begin
      G := NG;
      Keys[G] := Parts;
      Groups[G] := VArrNew;
      KeyVals[G] := Vals;
      Inc(NG);
    End;
    ArrAdd(Groups[G].O, L.A[K]);
  End;
  If BSw(B, 'AsHashTable') Then
  Begin
    H := VHashNew;
    For G := 0 To NG - 1 Do
    Begin
      If (KeyVals[G].O^.N = 1) And Not BSw(B, 'AsString') Then S := ToStr(KeyVals[G].O^.Items[0]) Else S := Keys[G];
      HSet(H.O, S, Groups[G]);
    End;
    ListAdd(Out, H);
    Exit;
  End;
  For G := 0 To NG - 1 Do
  Begin
    Gr := VObjNew('ZeroPowerSheller.Commands.GroupInfo');
    HSet(Gr.O, 'Count', VInt(Groups[G].O^.N));
    HSet(Gr.O, 'Name', VStr(Keys[G]));
    If Not NoEl Then HSet(Gr.O, 'Group', Groups[G]);
    HSet(Gr.O, 'Values', KeyVals[G]);
    If NoEl Then HSet(Gr.O, '_Table', VStr('Count;Name')) Else HSet(Gr.O, '_Table', VStr('Count;Name;Group'));
    ListAdd(Out, Gr);
  End;
  If S = '' Then ;
End;

{ ---------- Measure-Object ---------- }

Procedure DoMeasure(Const B : TVal; Var Inp : TList; Var Out : TList);
Var L : TList; K, J, N, NP : LongInt; Props : TStrArr; V : TVal; R : TVal; Sum, SumSq, Mx, Mn, D : Double;
    Any, All, TextM : Boolean; Lines, Words, Chars : LongInt; S : AnsiString; InW : Boolean; MxV, MnV : TVal;
    PropName : AnsiString; HasNum : Boolean;
Begin
  InpFlat(Inp, L);
  NP := BStrs(B, 'Property', Props);
  If NP = 0 Then
  Begin
    NP := 1;
    SetLength(Props, 1);
    Props[0] := '';
  End;
  TextM := BSw(B, 'Line') Or BSw(B, 'Word') Or BSw(B, 'Character');
  All := BSw(B, 'AllStats');
  For J := 0 To NP - 1 Do
  Begin
    PropName := Props[J];
    If TextM Then
    Begin
      Lines := 0; Words := 0; Chars := 0;
      For K := 0 To L.N - 1 Do
      Begin
        If PropName <> '' Then S := ToStr(GetMember(L.A[K], PropName)) Else S := ToStr(L.A[K]);
        Inc(Lines);
        Chars := Chars + Length(S);
        InW := False;
        For N := 1 To Length(S) Do
          If IsWs(S[N]) Then InW := False
          Else If Not InW Then
          Begin
            InW := True;
            Inc(Words);
          End;
      End;
      R := VObjNew('ZeroPowerSheller.Commands.TextMeasureInfo');
      If BSw(B, 'Line') Then HSet(R.O, 'Lines', VInt(Lines)) Else HSet(R.O, 'Lines', NullV);
      If BSw(B, 'Word') Then HSet(R.O, 'Words', VInt(Words)) Else HSet(R.O, 'Words', NullV);
      If BSw(B, 'Character') Then HSet(R.O, 'Characters', VInt(Chars)) Else HSet(R.O, 'Characters', NullV);
      HSet(R.O, 'Property', VStr(PropName));
      HSet(R.O, '_Table', VStr('Lines;Words;Characters;Property'));
      ListAdd(Out, R);
      Continue;
    End;
    N := 0; Sum := 0; SumSq := 0; Mx := 0; Mn := 0; Any := False; HasNum := True;
    MxV := NullV; MnV := NullV;
    For K := 0 To L.N - 1 Do
    Begin
      If PropName <> '' Then V := GetMember(L.A[K], PropName) Else V := L.A[K];
      If (PropName <> '') And (V.K = vkNull) Then Continue;
      Inc(N);
      If IsNumV(V) Or (V.K = vkBool) Or ((V.K = vkStr) And IsNumV(VStr(TrimS(V.S)))) Then
      Begin
        D := ToDbl(V);
        Sum := Sum + D;
        SumSq := SumSq + D * D;
        If (Not Any) Or (D > Mx) Then Mx := D;
        If (Not Any) Or (D < Mn) Then Mn := D;
        Any := True;
      End
      Else
      Begin
        HasNum := False;
        If (MxV.K = vkNull) Or (CmpVals(V, MxV, False) > 0) Then MxV := V;
        If (MnV.K = vkNull) Or (CmpVals(V, MnV, False) < 0) Then MnV := V;
      End;
    End;
    R := VObjNew('ZeroPowerSheller.Commands.GenericMeasureInfo');
    HSet(R.O, 'Count', VInt(N));
    If (BSw(B, 'Average') Or All) And Any Then HSet(R.O, 'Average', VNumI(Sum / N)) Else HSet(R.O, 'Average', NullV);
    If (BSw(B, 'Sum') Or All) And Any Then HSet(R.O, 'Sum', VNumI(Sum)) Else HSet(R.O, 'Sum', NullV);
    If (BSw(B, 'Maximum') Or All) Then
    Begin
      If HasNum And Any Then HSet(R.O, 'Maximum', VNumI(Mx)) Else HSet(R.O, 'Maximum', MxV);
    End
    Else HSet(R.O, 'Maximum', NullV);
    If (BSw(B, 'Minimum') Or All) Then
    Begin
      If HasNum And Any Then HSet(R.O, 'Minimum', VNumI(Mn)) Else HSet(R.O, 'Minimum', MnV);
    End
    Else HSet(R.O, 'Minimum', NullV);
    If (BSw(B, 'StandardDeviation') Or All) And Any And (N > 1) Then
    Begin
      D := (SumSq - Sum * Sum / N) / (N - 1);
      If D < 0 Then D := 0;
      HSet(R.O, 'StandardDeviation', VNum(Sqrt(D)));
    End
    Else If BSw(B, 'StandardDeviation') Or All Then HSet(R.O, 'StandardDeviation', NullV);
    HSet(R.O, 'Property', VStr(PropName));
    HSet(R.O, '_List', VBool(True));
    ListAdd(Out, R);
  End;
End;

{ ---------- Compare-Object ---------- }

Procedure DoCompare(Const B : TVal; Var Out : TList);
Var RefL, DifL : TList; UsedR, UsedD : Array Of Boolean; K, J, NP : LongInt; Props : TStrArr; CaseS, Pass : Boolean;

  Function KeyOf(Const V : TVal) : AnsiString;
  Var Q : LongInt; S : AnsiString;
  Begin
    If NP = 0 Then KeyOf := ToStr(V)
    Else
    Begin
      S := '';
      For Q := 0 To NP - 1 Do S := S + #1 + ToStr(GetMember(V, Props[Q]));
      KeyOf := S;
    End;
  End;

  Function Same(Const A, C : TVal) : Boolean;
  Begin
    If CaseS Then Same := KeyOf(A) = KeyOf(C) Else Same := SameText(KeyOf(A), KeyOf(C));
  End;

  Procedure Emit(Const V : TVal; Const Side : AnsiString);
  Var R : TVal; Q : LongInt;
  Begin
    If Pass Then
    Begin
      If V.K = vkObj Then
      Begin
        R := V;
        HSet(R.O, 'SideIndicator', VStr(Side));
      End
      Else R := V;
      ListAdd(Out, R);
      Exit;
    End;
    R := NewPSObj;
    If NP = 0 Then HSet(R.O, 'InputObject', V)
    Else For Q := 0 To NP - 1 Do HSet(R.O, Props[Q], GetMember(V, Props[Q]));
    HSet(R.O, 'SideIndicator', VStr(Side));
    ListAdd(Out, R);
  End;

Begin
  ListInit(RefL);
  ListInit(DifL);
  ListAddEnum(RefL, BGet(B, 'ReferenceObject'));
  ListAddEnum(DifL, BGet(B, 'DifferenceObject'));
  NP := BStrs(B, 'Property', Props);
  CaseS := BSw(B, 'CaseSensitive');
  Pass := BSw(B, 'PassThru');
  SetLength(UsedR, RefL.N + 1);
  SetLength(UsedD, DifL.N + 1);
  For K := 0 To RefL.N - 1 Do UsedR[K] := False;
  For K := 0 To DifL.N - 1 Do UsedD[K] := False;
  For K := 0 To RefL.N - 1 Do
    For J := 0 To DifL.N - 1 Do
      If (Not UsedD[J]) And Same(RefL.A[K], DifL.A[J]) Then
      Begin
        UsedR[K] := True;
        UsedD[J] := True;
        If BSw(B, 'IncludeEqual') Then Emit(RefL.A[K], '==');
        Break;
      End;
  If Not BSw(B, 'ExcludeDifferent') Then
  Begin
    For J := 0 To DifL.N - 1 Do If Not UsedD[J] Then Emit(DifL.A[J], '=>');
    For K := 0 To RefL.N - 1 Do If Not UsedR[K] Then Emit(RefL.A[K], '<=');
  End;
End;

{ ---------- Get-Member ---------- }

Const
  StrMembers = 'P:Length:int Length {get;}|M:Clone:System.Object Clone()|M:CompareTo:int CompareTo(string strB)|' +
    'M:Contains:bool Contains(string value)|M:EndsWith:bool EndsWith(string value)|M:Equals:bool Equals(System.Object obj)|' +
    'M:GetHashCode:int GetHashCode()|M:GetType:type GetType()|M:IndexOf:int IndexOf(string value)|' +
    'M:IndexOfAny:int IndexOfAny(char[] anyOf)|M:Insert:string Insert(int startIndex, string value)|' +
    'M:LastIndexOf:int LastIndexOf(string value)|M:PadLeft:string PadLeft(int totalWidth)|' +
    'M:PadRight:string PadRight(int totalWidth)|M:Remove:string Remove(int startIndex, int count)|';
  StrMembers2 = 'M:Replace:string Replace(string oldValue, string newValue)|M:Split:string[] Split(char[] separator)|' +
    'M:StartsWith:bool StartsWith(string value)|M:Substring:string Substring(int startIndex, int length)|' +
    'M:ToCharArray:char[] ToCharArray()|M:ToLower:string ToLower()|M:ToString:string ToString()|' +
    'M:ToUpper:string ToUpper()|M:Trim:string Trim()|M:TrimEnd:string TrimEnd()|M:TrimStart:string TrimStart()';
  NumMembers = 'M:CompareTo:int CompareTo(System.Object value)|M:Equals:bool Equals(System.Object obj)|' +
    'M:GetHashCode:int GetHashCode()|M:GetType:type GetType()|M:ToString:string ToString(string format)';
  ArrMembers = 'P:Count:int Count {get;}|P:Length:int Length {get;}|M:Clone:System.Object Clone()|' +
    'M:Contains:bool Contains(System.Object value)|M:ForEach:System.Object ForEach(scriptblock expression)|' +
    'M:IndexOf:int IndexOf(System.Object value)|M:Where:System.Object Where(scriptblock expression)|' +
    'M:GetType:type GetType()|M:ToString:string ToString()';
  HashMembers = 'P:Count:int Count {get;}|P:Keys:System.Collections.ICollection Keys {get;}|' +
    'P:Values:System.Collections.ICollection Values {get;}|M:Add:void Add(System.Object key, System.Object value)|' +
    'M:Clear:void Clear()|M:Clone:System.Object Clone()|M:Contains:bool Contains(System.Object key)|' +
    'M:ContainsKey:bool ContainsKey(System.Object key)|M:ContainsValue:bool ContainsValue(System.Object value)|' +
    'M:GetEnumerator:System.Collections.IDictionaryEnumerator GetEnumerator()|M:Remove:void Remove(System.Object key)';
  DateMembers = 'P:Date:datetime Date {get;}|P:Day:int Day {get;}|P:DayOfWeek:System.DayOfWeek DayOfWeek {get;}|' +
    'P:DayOfYear:int DayOfYear {get;}|P:Hour:int Hour {get;}|P:Millisecond:int Millisecond {get;}|' +
    'P:Minute:int Minute {get;}|P:Month:int Month {get;}|P:Second:int Second {get;}|P:Ticks:long Ticks {get;}|' +
    'P:Year:int Year {get;}|M:AddDays:datetime AddDays(double value)|M:AddHours:datetime AddHours(double value)|' +
    'M:AddMinutes:datetime AddMinutes(double value)|M:AddMonths:datetime AddMonths(int months)|';
  DateMembers2 = 'M:AddSeconds:datetime AddSeconds(double value)|M:AddYears:datetime AddYears(int value)|' +
    'M:Subtract:timespan Subtract(datetime value)|M:ToLongDateString:string ToLongDateString()|' +
    'M:ToShortDateString:string ToShortDateString()|M:ToString:string ToString(string format)|' +
    'M:ToUniversalTime:datetime ToUniversalTime()';
  ObjMembers = 'M:Equals:bool Equals(System.Object obj)|M:GetHashCode:int GetHashCode()|M:GetType:type GetType()|' +
    'M:ToString:string ToString()';
  SBMembers = 'M:Invoke:System.Collections.ObjectModel.Collection[psobject] Invoke(Params System.Object[] args)|' +
    'M:GetNewClosure:scriptblock GetNewClosure()|P:Ast:System.Management.Automation.Language.Ast Ast {get;}';

Procedure AddMembersFrom(Const Tbl, TName, NameF, TypeF : AnsiString; Var Out : TList; Static : Boolean);
Var L : TStrArr; K, P1, P2 : LongInt; Kind, Nm, Def : AnsiString; R : TVal; Mt : AnsiString;
Begin
  SplitChar(Tbl, '|', L);
  For K := 0 To Length(L) - 1 Do
  Begin
    If L[K] = '' Then Continue;
    P1 := Pos(':', L[K]);
    Kind := Copy(L[K], 1, P1 - 1);
    Nm := Copy(L[K], P1 + 1, Length(L[K]));
    P2 := Pos(':', Nm);
    Def := Copy(Nm, P2 + 1, Length(Nm));
    Nm := Copy(Nm, 1, P2 - 1);
    If (NameF <> '') And Not WildMatch(NameF, Nm, False) Then Continue;
    If Kind = 'P' Then Mt := 'Property' Else If Kind = 'N' Then Mt := 'NoteProperty' Else Mt := 'Method';
    If (TypeF <> '') And Not WildMatch(TypeF, Mt, False) And
       Not (SameText(TypeF, 'Properties') And (Kind <> 'M')) And Not (SameText(TypeF, 'Methods') And (Kind = 'M')) Then Continue;
    R := VObjNew('ZeroPowerSheller.Commands.MemberDefinition');
    HSet(R.O, 'TypeName', VStr(TName));
    HSet(R.O, 'Name', VStr(Nm));
    HSet(R.O, 'MemberType', VStr(Mt));
    HSet(R.O, 'Definition', VStr(Def));
    HSet(R.O, '_Table', VStr('Name;MemberType;Definition'));
    HSet(R.O, '_Group', VStr('TypeName : ' + TName));
    ListAdd(Out, R);
  End;
  If Static Then ;
End;

Function ShortTypeKw(Const V : TVal) : AnsiString;
Begin
  Case V.K Of
    vkNull : ShortTypeKw := 'object';
    vkBool : ShortTypeKw := 'bool';
    vkInt : ShortTypeKw := 'int';
    vkNum : ShortTypeKw := 'double';
    vkStr : If V.I = 1 Then ShortTypeKw := 'char' Else ShortTypeKw := 'string';
    vkDate : ShortTypeKw := 'datetime';
    vkSpan : ShortTypeKw := 'timespan';
    vkArr : ShortTypeKw := 'Object[]';
    vkHash : ShortTypeKw := 'hashtable';
    vkSB : ShortTypeKw := 'scriptblock';
  Else
    ShortTypeKw := TypeNameOf(V);
  End;
End;

Procedure MembersOf(Const V : TVal; Const NameF, TypeF : AnsiString; Var Out : TList);
Var T, Tb, Nm, Def : AnsiString; K : LongInt; X : TVal;
Begin
  T := TypeNameOf(V);
  Case V.K Of
    vkStr : AddMembersFrom(StrMembers + StrMembers2, T, NameF, TypeF, Out, False);
    vkInt, vkNum, vkBool : AddMembersFrom(NumMembers, T, NameF, TypeF, Out, False);
    vkArr : AddMembersFrom(ArrMembers, T, NameF, TypeF, Out, False);
    vkHash : AddMembersFrom(HashMembers, T, NameF, TypeF, Out, False);
    vkDate : AddMembersFrom(DateMembers + DateMembers2, T, NameF, TypeF, Out, False);
    vkSB : AddMembersFrom(SBMembers, T, NameF, TypeF, Out, False);
    vkSpan : AddMembersFrom('P:Days:int Days {get;}|P:Hours:int Hours {get;}|P:Minutes:int Minutes {get;}|' +
      'P:Seconds:int Seconds {get;}|P:Milliseconds:int Milliseconds {get;}|P:TotalDays:double TotalDays {get;}|' +
      'P:TotalHours:double TotalHours {get;}|P:TotalMinutes:double TotalMinutes {get;}|' +
      'P:TotalSeconds:double TotalSeconds {get;}|P:TotalMilliseconds:double TotalMilliseconds {get;}|' + NumMembers,
      T, NameF, TypeF, Out, False);
    vkObj :
      Begin
        Tb := ObjMembers;
        For K := 0 To V.O^.N - 1 Do
        Begin
          Nm := V.O^.Keys[K];
          If Copy(Nm, 1, 1) = '_' Then Continue;
          X := V.O^.Items[K];
          If X.K = vkSB Then
          Begin
            If X.O^.Flags = 17 Then Def := 'System.Object ' + Nm + ' {get=' + TrimS(X.O^.Data) + ';}'
            Else Def := 'System.Object ' + Nm + '();';
            If X.O^.Flags = 17 Then Tb := Tb + '|P:' + Nm + ':' + Def
            Else Tb := Tb + '|M:' + Nm + ':' + Def;
            Continue;
          End;
          Def := ShortTypeKw(X) + ' ' + Nm + '=' + CellText(X);
          If (V.O^.Flags And ofPSObj) <> 0 Then Tb := Tb + '|N:' + Nm + ':' + ReplaceAll(Def, '|', '/', False)
          Else Tb := Tb + '|P:' + Nm + ':' + ShortTypeKw(X) + ' ' + Nm + ' {get;}';
        End;
        AddMembersFrom(Tb, T, NameF, TypeF, Out, False);
      End;
  Else
    AddMembersFrom(ObjMembers, T, NameF, TypeF, Out, False);
  End;
End;

Procedure DoGetMember(Const B : TVal; Var Inp : TList; Var Out : TList);
Var L : TList; K, J : LongInt; Seen : TStrArr; NS : LongInt; T : AnsiString; Dup : Boolean;
Begin
  InpFlat(Inp, L);
  If L.N = 0 Then
  Begin
    WriteErr('Vous devez sp'#130'cifier un objet pour l''applet de commande Get-Member.', 'InvalidOperationException',
      'NoObjectInGetMember', 'CloseError', NullV);
    Exit;
  End;
  NS := 0;
  SetLength(Seen, L.N + 1);
  For K := 0 To L.N - 1 Do
  Begin
    T := TypeNameOf(L.A[K]);
    If (L.A[K].K = vkObj) And ((L.A[K].O^.Flags And ofPSObj) <> 0) Then T := T + '#' + ShapeKey(L.A[K]);
    Dup := False;
    For J := 0 To NS - 1 Do If Seen[J] = T Then Dup := True;
    If Dup Then Continue;
    Seen[NS] := T;
    Inc(NS);
    MembersOf(L.A[K], BStr(B, 'Name'), BStr(B, 'MemberType'), Out);
  End;
End;

{ ---------- Add-Member ---------- }

Procedure DoAddMember(Const B : TVal; Var Inp : TList; Var Out : TList);
Var K, J : LongInt; Obj, H, V, SB : TVal; Mt, Nm : AnsiString;

  Procedure AddOne(Const Name : AnsiString; Const Val : TVal; Const Kind : AnsiString);
  Var X : TVal;
  Begin
    X := Val;
    If SameText(Kind, 'ScriptProperty') And (X.K = vkSB) Then
    Begin
      X := VSB(X.O^.Node, X.O^.Data);
      X.O^.Flags := 17;
    End
    Else If SameText(Kind, 'AliasProperty') Then
    Begin
      X := ScriptBlockCreate('$this.' + ToStr(Val));
      X.O^.Flags := 17;
    End;
    If (Obj.K = vkObj) Or (Obj.K = vkHash) Then
    Begin
      If (HFind(Obj.O, Name) >= 0) And Not BSw(B, 'Force') And (Obj.K = vkObj) Then
      Begin
        WriteErr('Impossible d''ajouter un membre portant le nom ' + #174 + ' ' + Name + ' ' + #175 +
          ', car un membre portant ce nom existe d'#130'j'#133'. Pour le remplacer, ajoutez le param'#138'tre Force.',
          'InvalidOperationException', 'MemberAlreadyExists', 'InvalidOperation', Obj);
        Exit;
      End;
      HSet(Obj.O, Name, X);
    End;
  End;

Begin
  For K := 0 To Inp.N - 1 Do
  Begin
    Obj := Inp.A[K];
    If (Obj.K <> vkObj) And (Obj.K <> vkHash) Then
    Begin
      If (Obj.K <> vkNull) Then
      Begin
        V := NewPSObj;
        HSet(V.O, 'Value', Obj);
        Obj := V;
      End
      Else Continue;
    End;
    If BHas(B, 'NotePropertyMembers') Then
    Begin
      H := BGet(B, 'NotePropertyMembers');
      If H.K = vkHash Then
        For J := 0 To H.O^.N - 1 Do AddOne(H.O^.Keys[J], H.O^.Items[J], 'NoteProperty');
    End;
    If BHas(B, 'NotePropertyName') Then AddOne(BStr(B, 'NotePropertyName'), BGet(B, 'NotePropertyValue'), 'NoteProperty');
    If BHas(B, 'Name') Then
    Begin
      Mt := BStr(B, 'MemberType');
      Nm := BStr(B, 'Name');
      SB := BGet(B, 'Value');
      If SameText(Mt, 'ScriptMethod') Or SameText(Mt, 'ScriptProperty') Or SameText(Mt, 'AliasProperty') Or
         SameText(Mt, 'NoteProperty') Or (Mt = '') Then AddOne(Nm, SB, Mt)
      Else AddOne(Nm, SB, 'NoteProperty');
    End;
    If BSw(B, 'PassThru') Then ListAdd(Out, Obj);
  End;
End;

{ ---------- New-Object ---------- }

Procedure DoNewObject(Const B : TVal; Var Out : TList);
Var T : AnsiString; A : TValArr; NA, K : LongInt; ArgL, R, P : TVal;
Begin
  T := BStr(B, 'TypeName');
  If BHas(B, 'ComObject') Then
  Begin
    WriteErr('Les objets COM ne sont pas pris en charge par OS2-Zero.', 'NotSupportedException', 'NoCOMClassIdentified',
      'ResourceUnavailable', NullV);
    Exit;
  End;
  ArgL := BGet(B, 'ArgumentList');
  NA := 0;
  If ArgL.K = vkArr Then
  Begin
    SetLength(A, ArgL.O^.N + 1);
    For K := 0 To ArgL.O^.N - 1 Do A[K] := ArgL.O^.Items[K];
    NA := ArgL.O^.N;
  End
  Else If BHas(B, 'ArgumentList') Then
  Begin
    SetLength(A, 1);
    A[0] := ArgL;
    NA := 1;
  End;
  P := BGet(B, 'Property');
  If (NormType(T) = 'psobject') Or (NormType(T) = 'pscustomobject') Or (T = '') Then
  Begin
    If P.K = vkHash Then R := HashToObject(P) Else R := NewPSObj;
    ListAdd(Out, R);
    Exit;
  End;
  R := NewObjectOf(T, A, NA);
  If P.K = vkHash Then
    For K := 0 To P.O^.N - 1 Do SetMember(R, P.O^.Keys[K], P.O^.Items[K]);
  ListAdd(Out, R);
End;

{ ---------- Get-Random ---------- }

Procedure DoGetRandom(Const B : TVal; Var Inp : TList; HasInput : Boolean; Var Out : TList);
Var L : TList; K, J, Cnt, Tmp : LongInt; Mx, Mn : TVal; D, Lo, Hi : Double; IsI : Boolean; Ix : Array Of LongInt;
Begin
  If BHas(B, 'SetSeed') Then RandSeed2 := LongWord(BInt(B, 'SetSeed', 0));
  Cnt := BInt(B, 'Count', 1);
  InpFlat(Inp, L);
  If HasInput Or BHas(B, 'InputObject') Or BSw(B, 'Shuffle') Then
  Begin
    If L.N = 0 Then Exit;
    SetLength(Ix, L.N + 1);
    For K := 0 To L.N - 1 Do Ix[K] := K;
    For K := L.N - 1 DownTo 1 Do
    Begin
      J := Trunc(RandNext * (K + 1));
      If J > K Then J := K;
      Tmp := Ix[K]; Ix[K] := Ix[J]; Ix[J] := Tmp;
    End;
    If BSw(B, 'Shuffle') Then Cnt := L.N;
    If Cnt > L.N Then Cnt := L.N;
    For K := 0 To Cnt - 1 Do ListAdd(Out, L.A[Ix[K]]);
    Exit;
  End;
  Mx := BGet(B, 'Maximum');
  Mn := BGet(B, 'Minimum');
  IsI := ((Mx.K = vkNull) Or (Mx.K = vkInt)) And ((Mn.K = vkNull) Or (Mn.K = vkInt));
  If (Mx.K = vkStr) Then IsI := IsI Or (Pos('.', Mx.S) = 0);
  If Mn.K <> vkNull Then Lo := ToDbl(Mn) Else Lo := 0;
  If Mx.K <> vkNull Then Hi := ToDbl(Mx) Else Hi := 2147483647.0;
  If Hi <= Lo Then
  Begin
    WriteErr('La valeur Minimum (' + NumStr(Lo) + ') ne peut pas '#136'tre sup'#130'rieure ou '#130'gale '#133' la valeur Maximum (' +
      NumStr(Hi) + ').', 'ArgumentOutOfRangeException', 'MinGreaterThanOrEqualMax', 'InvalidArgument', NullV);
    Exit;
  End;
  For K := 1 To Cnt Do
  Begin
    D := Lo + RandNext * (Hi - Lo);
    If IsI Then
    Begin
      D := FloorD(D);
      If D >= Hi Then D := Hi - 1;
      ListAdd(Out, VNumI(D));
    End
    Else ListAdd(Out, VNum(D));
  End;
End;

{ ---------- Get-Date ---------- }

Function UFormatDate(T : Double; Const F : AnsiString) : AnsiString;
Var R : AnsiString; K, Y, Mo, D, H, Mi, S, Ms : LongInt; C : Char;
Begin
  DateSplit(T, Y, Mo, D, H, Mi, S, Ms);
  R := '';
  K := 1;
  While K <= Length(F) Do
  Begin
    If (F[K] = '%') And (K < Length(F)) Then
    Begin
      Inc(K);
      C := F[K];
      Case C Of
        'Y' : R := R + PadN(Y, 4);
        'y' : R := R + Pad2(Y Mod 100);
        'm' : R := R + Pad2(Mo);
        'd' : R := R + Pad2(D);
        'e' : R := R + PadL(IStr(D), 2);
        'H' : R := R + Pad2(H);
        'I' : If H Mod 12 = 0 Then R := R + '12' Else R := R + Pad2(H Mod 12);
        'M' : R := R + Pad2(Mi);
        'S' : R := R + Pad2(S);
        'p' : If H < 12 Then R := R + 'AM' Else R := R + 'PM';
        'j' : R := R + PadN(DayNum(Y, Mo, D) - DayNum(Y, 1, 1) + 1, 3);
        'A' : R := R + DateFmt(T, 'dddd');
        'a' : R := R + DateFmt(T, 'ddd');
        'B' : R := R + DateFmt(T, 'MMMM');
        'b', 'h' : R := R + DateFmt(T, 'MMM');
        'u' : If DateDow(T) = 0 Then R := R + '7' Else R := R + IStr(DateDow(T));
        'w' : R := R + IStr(DateDow(T));
        's' : R := R + NumStr(FloorD((T - DayNum(1970, 1, 1)) * 86400.0 + 0.0005));
        'D' : R := R + Pad2(Mo) + '/' + Pad2(D) + '/' + Pad2(Y Mod 100);
        'F' : R := R + PadN(Y, 4) + '-' + Pad2(Mo) + '-' + Pad2(D);
        'T' : R := R + Pad2(H) + ':' + Pad2(Mi) + ':' + Pad2(S);
        'R' : R := R + Pad2(H) + ':' + Pad2(Mi);
        'c' : R := R + DateFmt(T, 'ddd MMM') + ' ' + PadL(IStr(D), 2) + ' ' + Pad2(H) + ':' + Pad2(Mi) + ':' + Pad2(S) + ' ' + IStr(Y);
        'x' : R := R + Pad2(Mo) + '/' + Pad2(D) + '/' + Pad2(Y Mod 100);
        'X' : R := R + Pad2(H) + ':' + Pad2(Mi) + ':' + Pad2(S);
        'n' : R := R + #10;
        't' : R := R + #9;
        'Z' : R := R + '-05';
        'V' : R := R + Pad2((DayNum(Y, Mo, D) - DayNum(Y, 1, 1) + 7) Div 7);
        'C' : R := R + Pad2(Y Div 100);
        'G', 'g' : R := R + IStr(Y);
        '%' : R := R + '%';
      Else
        R := R + '%' + C;
      End;
    End
    Else R := R + F[K];
    Inc(K);
  End;
  UFormatDate := R;
End;

Procedure DoGetDate(Const B : TVal; Var Out : TList);
Var T : Double; V : TVal; Y, Mo, D, H, Mi, S, Ms : LongInt; Fmt : AnsiString; Ok : Boolean;
Begin
  T := DateNow;
  If BHas(B, 'Date') Then
  Begin
    V := BGet(B, 'Date');
    If V.K = vkDate Then T := V.D
    Else If IsNumV(V) Then T := DayNum(1, 1, 1) + ToDbl(V) / 864000000000.0
    Else
    Begin
      Ok := ParseDate(ToStr(V), T);
      If Not Ok Then
      Begin
        WriteErr('Impossible de lier le param'#138'tre ' + #174 + ' Date ' + #175 + '. Impossible de convertir la valeur ' +
          #174 + ToStr(V) + #175 + ' en type ' + #174 + 'System.DateTime' + #175 + '.', 'ParameterBindingException',
          'CannotConvertArgumentNoMessage', 'InvalidArgument', V);
        Exit;
      End;
    End;
  End;
  DateSplit(T, Y, Mo, D, H, Mi, S, Ms);
  If BHas(B, 'Year') Then Y := BInt(B, 'Year', Y);
  If BHas(B, 'Month') Then Mo := BInt(B, 'Month', Mo);
  If BHas(B, 'Day') Then D := BInt(B, 'Day', D);
  If BHas(B, 'Hour') Then H := BInt(B, 'Hour', H);
  If BHas(B, 'Minute') Then Mi := BInt(B, 'Minute', Mi);
  If BHas(B, 'Second') Then S := BInt(B, 'Second', S);
  If BHas(B, 'Millisecond') Then Ms := BInt(B, 'Millisecond', Ms);
  T := DateMake(Y, Mo, D, H, Mi, S, Ms);
  If SameText(BStr(B, 'DisplayHint'), 'Date') Then T := FloorD(T);
  If BHas(B, 'UFormat') Then
  Begin
    ListAdd(Out, VStr(UFormatDate(T, BStr(B, 'UFormat'))));
    Exit;
  End;
  If BHas(B, 'Format') Then
  Begin
    Fmt := BStr(B, 'Format');
    If SameText(Fmt, 'FileDate') Then Fmt := 'yyyyMMdd'
    Else If SameText(Fmt, 'FileDateTime') Then Fmt := 'yyyyMMddTHHmmssffff'
    Else If SameText(Fmt, 'FileDateUniversal') Then Fmt := 'yyyyMMddZ'
    Else If SameText(Fmt, 'FileDateTimeUniversal') Then Fmt := 'yyyyMMddTHHmmssffffZ';
    ListAdd(Out, VStr(DateFmt(T, Fmt)));
    Exit;
  End;
  ListAdd(Out, VDate(T));
End;

Procedure DoNewTimeSpan(Const B : TVal; Var Out : TList);
Var Ms, T1, T2 : Double; V : TVal;
Begin
  If BHas(B, 'Start') Or BHas(B, 'End') Then
  Begin
    T1 := DateNow; T2 := DateNow;
    If BHas(B, 'Start') Then
    Begin
      V := ConvertTo(BGet(B, 'Start'), 'datetime');
      T1 := V.D;
    End;
    If BHas(B, 'End') Then
    Begin
      V := ConvertTo(BGet(B, 'End'), 'datetime');
      T2 := V.D;
    End;
    ListAdd(Out, VSpan(RoundAway((T2 - T1) * 86400000.0)));
    Exit;
  End;
  Ms := 0;
  If BHas(B, 'Days') Then Ms := Ms + ToDbl(BGet(B, 'Days')) * 86400000.0;
  If BHas(B, 'Hours') Then Ms := Ms + ToDbl(BGet(B, 'Hours')) * 3600000.0;
  If BHas(B, 'Minutes') Then Ms := Ms + ToDbl(BGet(B, 'Minutes')) * 60000.0;
  If BHas(B, 'Seconds') Then Ms := Ms + ToDbl(BGet(B, 'Seconds')) * 1000.0;
  If BHas(B, 'Milliseconds') Then Ms := Ms + ToDbl(BGet(B, 'Milliseconds'));
  ListAdd(Out, VSpan(Ms));
End;

{ ---------- variables ---------- }

Function ScopeNamed(Const S : AnsiString) : PScope;
Var N, K : LongInt; P : PScope;
Begin
  If (S = '') Or SameText(S, 'Local') Then ScopeNamed := CurScope
  Else If SameText(S, 'Global') Then ScopeNamed := GlobalScope
  Else If SameText(S, 'Script') Then
  Begin
    If ScriptScope <> Nil Then ScopeNamed := ScriptScope Else ScopeNamed := GlobalScope;
  End
  Else
  Begin
    N := ToIntDef(VStr(S), 0);
    P := CurScope;
    For K := 1 To N Do If P^.Parent <> Nil Then P := P^.Parent;
    ScopeNamed := P;
  End;
End;

Function VarObj(Const Name : AnsiString; Const V : TVal; Opt : LongInt) : TVal;
Var R : TVal;
Begin
  R := VObjNew('System.Management.Automation.PSVariable');
  HSet(R.O, 'Name', VStr(Name));
  HSet(R.O, 'Value', V);
  If Opt = 2 Then HSet(R.O, 'Options', VStr('Constant'))
  Else If Opt = 1 Then HSet(R.O, 'Options', VStr('ReadOnly'))
  Else HSet(R.O, 'Options', VStr('None'));
  HSet(R.O, 'Description', VStr(''));
  HSet(R.O, '_Table', VStr('Name;Value'));
  VarObj := R;
End;

Procedure DoGetVariable(Const B : TVal; Var Out : TList);
Var Pats : TStrArr; NPat, K, J, Q : LongInt; P : PScope; Seen : TStrArr; NSeen : LongInt; Dup, Hit : Boolean;
    L : TList; Ix : Array Of LongInt; Found : Boolean;
Begin
  NPat := BStrs(B, 'Name', Pats);
  ListInit(L);
  NSeen := 0;
  SetLength(Seen, 0);
  If BHas(B, 'Scope') Then P := ScopeNamed(BStr(B, 'Scope')) Else P := CurScope;
  While P <> Nil Do
  Begin
    For K := 0 To P^.N - 1 Do
    Begin
      If P^.Names[K] = '' Then Continue;
      Hit := NPat = 0;
      For J := 0 To NPat - 1 Do If WildMatch(Pats[J], P^.Orig[K], False) Then Hit := True;
      If Not Hit Then Continue;
      Dup := False;
      For Q := 0 To NSeen - 1 Do If Seen[Q] = P^.Names[K] Then Begin Dup := True; Break; End;
      If Dup Then Continue;
      SetLength(Seen, NSeen + 1);
      Seen[NSeen] := P^.Names[K];
      Inc(NSeen);
      If BSw(B, 'ValueOnly') Then ListAdd(L, P^.Vals[K])
      Else ListAdd(L, VarObj(P^.Orig[K], P^.Vals[K], P^.Opt[K]));
    End;
    If BHas(B, 'Scope') Then Break;
    P := P^.Parent;
  End;
  { erreur si un nom exact est introuvable }
  For J := 0 To NPat - 1 Do
    If Not HasWild(Pats[J]) Then
    Begin
      Found := False;
      For Q := 0 To NSeen - 1 Do If SameText(Seen[Q], Pats[J]) Then Found := True;
      If Not Found Then
        WriteErr('Impossible de trouver une variable nomm'#130'e ' + #174 + ' ' + Pats[J] + ' ' + #175 + '.',
          'ItemNotFoundException', 'VariableNotFound', 'ObjectNotFound', VStr(Pats[J]));
    End;
  If BSw(B, 'ValueOnly') Then
  Begin
    For K := 0 To L.N - 1 Do ListAdd(Out, L.A[K]);
    Exit;
  End;
  SetLength(Ix, L.N + 1);
  SortList(L, VStr('Name'), False, False, Ix);
  For K := 0 To L.N - 1 Do ListAdd(Out, L.A[Ix[K]]);
End;

Procedure DoSetVariable(Const B : TVal; IsNew : Boolean; Var Inp : TList; HasInput : Boolean; Var Out : TList);
Var Names : TStrArr; NN, K, Opt, Ix : LongInt; P : PScope; V : TVal; O : AnsiString;
Begin
  NN := BStrs(B, 'Name', Names);
  P := ScopeNamed(BStr(B, 'Scope'));
  If HasInput And Not BHas(B, 'Value') Then V := ListToVal(Inp) Else V := BGet(B, 'Value');
  O := UpStr(BStr(B, 'Option'));
  Opt := 0;
  If Pos('READONLY', O) > 0 Then Opt := 1;
  If Pos('CONSTANT', O) > 0 Then Opt := 2;
  For K := 0 To NN - 1 Do
  Begin
    Ix := ScFind(P, UpStr(Names[K]));
    If IsNew And (Ix >= 0) And Not BSw(B, 'Force') Then
    Begin
      WriteErr('Une variable nomm'#130'e ' + #174 + ' ' + Names[K] + ' ' + #175 + ' existe d'#130'j'#133'.',
        'SessionStateException', 'VariableAlreadyExists', 'ResourceExists', VStr(Names[K]));
      Continue;
    End;
    If (Ix >= 0) And (P^.Opt[Ix] <> 0) And Not (BSw(B, 'Force') And (P^.Opt[Ix] = 1)) Then
    Begin
      WriteErr('Impossible de remplacer la variable ' + Names[K] + ', car elle est en lecture seule ou constante.',
        'SessionStateUnauthorizedAccessException', 'VariableNotWritable', 'WriteError', VStr(Names[K]));
      Continue;
    End;
    If Ix >= 0 Then P^.Opt[Ix] := 0;
    ScSet(P, Names[K], V);
    Ix := ScFind(P, UpStr(Names[K]));
    If Ix >= 0 Then P^.Opt[Ix] := Opt;
    If BSw(B, 'PassThru') Then ListAdd(Out, VarObj(Names[K], V, Opt));
  End;
End;

Procedure DoRemoveVariable(Const B : TVal; Clear : Boolean);
Var Names : TStrArr; NN, K, J : LongInt; P : PScope; Done : Boolean;
Begin
  NN := BStrs(B, 'Name', Names);
  For K := 0 To NN - 1 Do
  Begin
    If BHas(B, 'Scope') Then P := ScopeNamed(BStr(B, 'Scope')) Else P := CurScope;
    Done := False;
    While (P <> Nil) And Not Done Do
    Begin
      For J := P^.N - 1 DownTo 0 Do
        If (P^.Names[J] <> '') And WildMatch(Names[K], P^.Orig[J], False) Then
        Begin
          If (P^.Opt[J] = 2) Or ((P^.Opt[J] = 1) And Not BSw(B, 'Force')) Then
          Begin
            WriteErr('Impossible de supprimer la variable ' + P^.Orig[J] + ', car elle est constante ou en lecture seule.',
              'SessionStateUnauthorizedAccessException', 'VariableNotRemovable', 'WriteError', VStr(P^.Orig[J]));
            Done := True;
            Continue;
          End;
          If Clear Then P^.Vals[J] := NullV Else ScDel(P, P^.Orig[J]);
          Done := True;
        End;
      If BHas(B, 'Scope') Then Break;
      P := P^.Parent;
    End;
    If (Not Done) And Not HasWild(Names[K]) Then
      WriteErr('Impossible de trouver une variable nomm'#130'e ' + #174 + ' ' + Names[K] + ' ' + #175 + '.',
        'ItemNotFoundException', 'VariableNotFound', 'ObjectNotFound', VStr(Names[K]));
  End;
End;

{ ---------- alias et commandes ---------- }

Function CmdInfoObj(Const CType, Name, Def, Source : AnsiString) : TVal;
Var R : TVal;
Begin
  R := VObjNew('System.Management.Automation.CommandInfo');
  HSet(R.O, 'CommandType', VStr(CType));
  HSet(R.O, 'Name', VStr(Name));
  If CType = 'Alias' Then HSet(R.O, 'DisplayName', VStr(Name + ' -> ' + Def))
  Else HSet(R.O, 'DisplayName', VStr(Name));
  HSet(R.O, 'Definition', VStr(Def));
  HSet(R.O, 'Version', VStr(''));
  HSet(R.O, 'Source', VStr(Source));
  If CType = 'Alias' Then HSet(R.O, 'ReferencedCommand', VStr(Def));
  HSet(R.O, '_Table', VStr('CommandType;Name=DisplayName;Version;Source'));
  CmdInfoObj := R;
End;

Procedure DoGetAlias(Const B : TVal; Var Out : TList);
Var Pats : TStrArr; NP, K, J : LongInt; Hit : Boolean; L : TList; Ix : Array Of LongInt; Defs : TStrArr; ND : LongInt;
Begin
  NP := BStrs(B, 'Name', Pats);
  ND := BStrs(B, 'Definition', Defs);
  ListInit(L);
  For K := 0 To NAlias - 1 Do
  Begin
    If AliasN[K] = '' Then Continue;
    Hit := NP = 0;
    For J := 0 To NP - 1 Do If WildMatch(Pats[J], AliasN[K], False) Then Hit := True;
    If ND > 0 Then
    Begin
      Hit := False;
      For J := 0 To ND - 1 Do If WildMatch(Defs[J], AliasT[K], False) Then Hit := True;
    End;
    If Hit Then ListAdd(L, CmdInfoObj('Alias', AliasN[K], AliasT[K], ''));
  End;
  If (L.N = 0) And (NP > 0) And Not HasWild(Pats[0]) Then
  Begin
    WriteErr('Impossible de trouver l''alias, car il n''existe aucun alias nomm'#130' ' + #174 + ' ' + Pats[0] + ' ' + #175 + '.',
      'ItemNotFoundException', 'ItemNotFoundException', 'ObjectNotFound', VStr(Pats[0]));
    Exit;
  End;
  SetLength(Ix, L.N + 1);
  SortList(L, VStr('Name'), False, False, Ix);
  For K := 0 To L.N - 1 Do ListAdd(Out, L.A[Ix[K]]);
End;

Function CmdTypeOf(Id : LongInt) : AnsiString;
Begin
  If (CmdNames[Id] <> '') And (CmdNames[Id][1] In ['a'..'z']) Then CmdTypeOf := 'Function' Else CmdTypeOf := 'Cmdlet';
End;

Function SyntaxOf(Id : LongInt) : AnsiString;
Var SS : TSpecSet; K : LongInt; R, P : AnsiString; Common : TSpecSet;
Begin
  FillChar(SS, SizeOf(SS), 0);
  ParseSpec(CmdSpecs[Id], SS);
  R := CmdNames[Id];
  For K := 0 To SS.N - 1 Do
  Begin
    If SS.P[K].Sw Then P := '[-' + SS.P[K].Canon + ']'
    Else If SS.P[K].Pos >= 0 Then P := '[[-' + SS.P[K].Canon + '] <Object>]'
    Else P := '[-' + SS.P[K].Canon + ' <Object>]';
    R := R + ' ' + P;
  End;
  FillChar(Common, SizeOf(Common), 0);
  SyntaxOf := R + ' [<CommonParameters>]';
End;

{ -Verb et -Noun de Get-Command : le nom Verbe-Nom de la commande
  (sans tiret, il n'a ni verbe ni nom) doit suivre les motifs donnes }
Function VerbNounOk(Const Nm, Vb, Nn : AnsiString) : Boolean;
Var D : LongInt;
Begin
  VerbNounOk := True;
  If (Vb = '') And (Nn = '') Then Exit;
  D := Pos('-', Nm);
  If D = 0 Then
  Begin
    VerbNounOk := False;
    Exit;
  End;
  If (Vb <> '') And Not WildMatch(Vb, Copy(Nm, 1, D - 1), False) Then VerbNounOk := False;
  If (Nn <> '') And Not WildMatch(Nn, Copy(Nm, D + 1, Length(Nm) - D), False) Then VerbNounOk := False;
End;

Procedure DoGetCommand(Const B : TVal; Var Out : TList);
Var Pats : TStrArr; NP, K, J : LongInt; Hit : Boolean; L : TList; Ix : Array Of LongInt; CT, Path, Vb, Nn : AnsiString;
Begin
  NP := BStrs(B, 'Name', Pats);
  CT := UpStr(BStr(B, 'CommandType'));
  Vb := BStr(B, 'Verb');
  Nn := BStr(B, 'Noun');
  ListInit(L);
  If (CT = '') Or (Pos('CMDLET', CT) > 0) Or (Pos('FUNCTION', CT) > 0) Or (CT = 'ALL') Then
    For K := 0 To CmdN - 1 Do
    Begin
      Hit := NP = 0;
      For J := 0 To NP - 1 Do If WildMatch(Pats[J], CmdNames[K], False) Then Hit := True;
      If Not Hit Or Not VerbNounOk(CmdNames[K], Vb, Nn) Then Continue;
      If (CT <> '') And (CT <> 'ALL') And (Pos(UpStr(CmdTypeOf(K)), CT) = 0) Then Continue;
      If BSw(B, 'Syntax') Then ListAdd(L, VStr(SyntaxOf(K)))
      Else ListAdd(L, CmdInfoObj(CmdTypeOf(K), CmdNames[K], CmdDescs[K], 'ZeroPowerSheller'));
    End;
  If (CT = '') Or (Pos('FUNCTION', CT) > 0) Or (CT = 'ALL') Then
    For K := 0 To NFuncs - 1 Do
    Begin
      If Funcs[K].Name = '' Then Continue;
      Hit := NP = 0;
      For J := 0 To NP - 1 Do If WildMatch(Pats[J], Funcs[K].Name, False) Then Hit := True;
      If Hit And VerbNounOk(Funcs[K].Name, Vb, Nn) Then
      Begin
        If BSw(B, 'Syntax') Then ListAdd(L, VStr(Funcs[K].Name))
        Else ListAdd(L, CmdInfoObj('Function', Funcs[K].Name, Funcs[K].Src, ''));
      End;
    End;
  If (CT = '') Or (Pos('ALIAS', CT) > 0) Or (CT = 'ALL') Then
    For K := 0 To NAlias - 1 Do
    Begin
      If AliasN[K] = '' Then Continue;
      Hit := NP = 0;
      For J := 0 To NP - 1 Do If WildMatch(Pats[J], AliasN[K], False) Then Hit := True;
      If Hit And (NP > 0) And (Vb = '') And (Nn = '') Then
      Begin
        If BSw(B, 'Syntax') Then ListAdd(L, VStr(AliasN[K] + ' -> ' + AliasT[K]))
        Else ListAdd(L, CmdInfoObj('Alias', AliasN[K], AliasT[K], ''));
      End;
    End;
  If (L.N = 0) And (NP > 0) Then
  Begin
    For J := 0 To NP - 1 Do
    Begin
      Path := '';
      If Not HasWild(Pats[J]) Then Path := FindExternal(Pats[J]);
      If Path <> '' Then
      Begin
        If UpStr(ExtOf(Path)) = '.PS1' Then ListAdd(L, CmdInfoObj('ExternalScript', LeafOf(Path), Path, Path))
        Else ListAdd(L, CmdInfoObj('Application', LeafOf(Path), Path, Path));
        HSet(L.A[L.N - 1].O, 'Path', VStr(Path));
      End
      Else If Not HasWild(Pats[J]) Then
        WriteErr('Le terme ' + #174 + ' ' + Pats[J] + ' ' + #175 + ' n''est pas reconnu comme nom d''applet de commande, ' +
          'fonction, fichier de script ou programme ex'#130'cutable.', 'CommandNotFoundException', 'CommandNotFoundException',
          'ObjectNotFound', VStr(Pats[J]));
    End;
  End;
  If BSw(B, 'Syntax') Then
  Begin
    For K := 0 To L.N - 1 Do ListAdd(Out, L.A[K]);
    Exit;
  End;
  SetLength(Ix, L.N + 1);
  SortList(L, VStr('Name'), False, False, Ix);
  For K := 0 To L.N - 1 Do ListAdd(Out, L.A[Ix[K]]);
End;

{ ==================================================================== }
{ Partie 11 - Fichiers et repertoires                                  }
{ ==================================================================== }

Const
{$IFDEF OS2PC}
  FileNL = #13#10;
{$ELSE}
  FileNL = #10;
{$ENDIF}

Var
  ListHidden : Boolean;
  LastLoc : AnsiString;

{ ---------- codages ---------- }

Function Utf8Decode1(Const S : AnsiString; Var I : LongInt) : LongInt;
Var B, C, N : LongInt;
Begin
  B := Ord(S[I]);
  Inc(I);
  If B < $80 Then Begin Utf8Decode1 := B; Exit; End;
  If B >= $F0 Then Begin C := B And 7; N := 3; End
  Else If B >= $E0 Then Begin C := B And 15; N := 2; End
  Else If B >= $C0 Then Begin C := B And 31; N := 1; End
  Else Begin Utf8Decode1 := B; Exit; End;
  While (N > 0) And (I <= Length(S)) Do
  Begin
    C := (C Shl 6) Or (Ord(S[I]) And $3F);
    Inc(I);
    Dec(N);
  End;
  Utf8Decode1 := C;
End;

Function UniOfCp850(C : Char) : LongInt;
Begin
  If Ord(C) < 128 Then UniOfCp850 := Ord(C) Else UniOfCp850 := Cp850Uni[Ord(C) - 128];
End;

{ texte interne (page 850) -> octets du fichier }
Function EncodeOut(Const S, Enc : AnsiString) : AnsiString;
Var E, R, T : AnsiString; K, C : LongInt;
Begin
  E := UpStr(Enc);
  { fin de ligne du systeme }
  T := '';
  If FileNL = #13#10 Then
  Begin
    For K := 1 To Length(S) Do
      If (S[K] = #10) And ((K = 1) Or (S[K - 1] <> #13)) Then T := T + #13#10 Else T := T + S[K];
  End
  Else T := S;
{$IFNDEF OS2PC}
  If (E = '') Or (E = 'DEFAULT') Then E := 'UTF8';
{$ENDIF}
  If (E = '') Or (E = 'DEFAULT') Or (E = 'OEM') Or (E = 'IBM850') Or (E = 'CP850') Then EncodeOut := T
  Else If (E = 'UTF8') Or (E = 'UTF8NOBOM') Or (E = 'UTF-8') Then EncodeOut := Cp850ToUtf8(T)
  Else If E = 'UTF8BOM' Then EncodeOut := #$EF#$BB#$BF + Cp850ToUtf8(T)
  Else If E = 'ASCII' Then
  Begin
    R := T;
    For K := 1 To Length(R) Do If Ord(R[K]) > 127 Then R[K] := '?';
    EncodeOut := R;
  End
  Else If (E = 'LATIN1') Or (E = 'ISO-8859-1') Or (E = 'WINDOWS-1252') Or (E = 'ANSI') Then
  Begin
    R := '';
    SetLength(R, Length(T));
    For K := 1 To Length(T) Do
    Begin
      C := UniOfCp850(T[K]);
      If C < 256 Then R[K] := Chr(C) Else R[K] := '?';
    End;
    EncodeOut := R;
  End
  Else If (E = 'UNICODE') Or (E = 'UTF16') Or (E = 'UTF-16') Or (E = 'UTF-16LE') Then
  Begin
    R := #$FF#$FE;
    For K := 1 To Length(T) Do
    Begin
      C := UniOfCp850(T[K]);
      R := R + ChrS(C And 255) + ChrS(C Shr 8);
    End;
    EncodeOut := R;
  End
  Else If E = 'BIGENDIANUNICODE' Then
  Begin
    R := #$FE#$FF;
    For K := 1 To Length(T) Do
    Begin
      C := UniOfCp850(T[K]);
      R := R + ChrS(C Shr 8) + ChrS(C And 255);
    End;
    EncodeOut := R;
  End
  Else If E = 'UTF32' Then
  Begin
    R := ChrS($FF) + ChrS($FE) + ChrS(0) + ChrS(0);
    For K := 1 To Length(T) Do
    Begin
      C := UniOfCp850(T[K]);
      R := R + ChrS(C And 255) + ChrS(C Shr 8) + ChrS(0) + ChrS(0);
    End;
    EncodeOut := R;
  End
  Else EncodeOut := T;
End;

{ octets d'un fichier -> texte interne }
Function DecodeIn(Const S, Enc : AnsiString) : AnsiString;
Var R : AnsiString; K, C : LongInt; E : AnsiString;
Begin
  E := UpStr(Enc);
  If (Length(S) >= 2) And (((S[1] = #$FF) And (S[2] = #$FE)) Or ((S[1] = #$FE) And (S[2] = #$FF))) Then
  Begin
    R := '';
    K := 3;
    While K + 1 <= Length(S) Do
    Begin
      If S[1] = #$FF Then C := Ord(S[K]) Or (Ord(S[K + 1]) Shl 8) Else C := (Ord(S[K]) Shl 8) Or Ord(S[K + 1]);
      R := R + UniToCp850(C);
      Inc(K, 2);
    End;
    DecodeIn := R;
    Exit;
  End;
  If (E = 'OEM') Or (E = 'IBM850') Or (E = 'BYTE') Then DecodeIn := S
  Else If (E = 'LATIN1') Or (E = 'ANSI') Or (E = 'WINDOWS-1252') Then
  Begin
    R := '';
    For K := 1 To Length(S) Do R := R + UniToCp850(Ord(S[K]));
    DecodeIn := R;
  End
  Else DecodeIn := TextIn(S);
End;

{ ---------- objets fichier ---------- }

Function DosTimeToDate(T : LongInt) : Double;
Var D, Tm : LongInt;
Begin
  D := (T Shr 16) And $FFFF;
  Tm := T And $FFFF;
  If D = 0 Then
  Begin
    DosTimeToDate := DateMake(1980, 1, 1, 0, 0, 0, 0);
    Exit;
  End;
  DosTimeToDate := DateMake(1980 + (D Shr 9), (D Shr 5) And 15, D And 31, Tm Shr 11, (Tm Shr 5) And 63, (Tm And 31) * 2, 0);
End;

Function ModeOf(Attr : LongInt; IsDir : Boolean) : AnsiString;
Var R : AnsiString;
Begin
  If IsDir Then R := 'd' Else R := '-';
  If (Attr And Archive) <> 0 Then R := R + 'a' Else R := R + '-';
  If (Attr And ReadOnly) <> 0 Then R := R + 'r' Else R := R + '-';
  If (Attr And Hidden) <> 0 Then R := R + 'h' Else R := R + '-';
  If (Attr And SysFile) <> 0 Then R := R + 's' Else R := R + '-';
  ModeOf := R + '-';
End;

Function AttrText(Attr : LongInt; IsDir : Boolean) : AnsiString;
Var R : AnsiString;
Begin
  R := '';
  If (Attr And ReadOnly) <> 0 Then R := R + ', ReadOnly';
  If (Attr And Hidden) <> 0 Then R := R + ', Hidden';
  If (Attr And SysFile) <> 0 Then R := R + ', System';
  If IsDir Then R := R + ', Directory';
  If (Attr And Archive) <> 0 Then R := R + ', Archive';
  If R = '' Then AttrText := 'Normal' Else AttrText := Copy(R, 3, Length(R));
End;

Function MakeFileItem(Const Full : AnsiString; IsDir : Boolean; Attr, Size : LongInt; T : Double) : TVal;
Var R : TVal; Nm, Par : AnsiString;
Begin
  If IsDir Then R := VObjNew(tnDir) Else R := VObjNew(tnFile);
  Nm := LeafOf(Full);
  If Nm = '' Then Nm := Full;
  Par := ParentOf(Full);
  HSet(R.O, 'Mode', VStr(ModeOf(Attr, IsDir)));
  HSet(R.O, 'Name', VStr(Nm));
  HSet(R.O, 'FullName', VStr(Full));
  If IsDir Then
  Begin
    HSet(R.O, 'Parent', VStr(Par));
    HSet(R.O, 'Root', VStr(Copy(Full, 1, 3)));
    HSet(R.O, 'Extension', VStr(''));
    HSet(R.O, 'BaseName', VStr(Nm));
  End
  Else
  Begin
    HSet(R.O, 'Length', VNumI(Size));
    HSet(R.O, 'DirectoryName', VStr(Par));
    HSet(R.O, 'Directory', VStr(Par));
    HSet(R.O, 'Extension', VStr(ExtOf(Nm)));
    HSet(R.O, 'BaseName', VStr(BaseNameOf(Nm)));
    HSet(R.O, 'IsReadOnly', VBool((Attr And ReadOnly) <> 0));
  End;
  HSet(R.O, 'CreationTime', VDate(T));
  HSet(R.O, 'LastWriteTime', VDate(T));
  HSet(R.O, 'LastAccessTime', VDate(T));
  HSet(R.O, 'Attributes', VStr(AttrText(Attr, IsDir)));
  HSet(R.O, 'Exists', VBool(True));
  HSet(R.O, 'PSPath', VStr(Full));
  HSet(R.O, 'PSParentPath', VStr(Par));
  HSet(R.O, 'PSChildName', VStr(Nm));
  HSet(R.O, 'PSDrive', VStr(Copy(Full, 1, 1)));
  HSet(R.O, 'PSProvider', VStr('FileSystem'));
  HSet(R.O, 'PSIsContainer', VBool(IsDir));
  MakeFileItem := R;
End;

Function IsRootPath(Const P : AnsiString) : Boolean;
Begin
{$IFDEF OS2PC}
  IsRootPath := (Length(P) <= 3) And (Length(P) >= 2) And (P[2] = ':');
{$ELSE}
  IsRootPath := P = '/';
{$ENDIF}
End;

{ element du systeme de fichiers (Null s'il n'existe pas) }
Function FileItemOf(Const Path : AnsiString) : TVal;
Var SR : SearchRec; Full : AnsiString; T : Double;
Begin
  Full := FullPathOf(Path);
  FileItemOf := NullV;
  If IsRootPath(Full) Then
  Begin
    If DirExistsP(Full) Then FileItemOf := MakeFileItem(Full, True, Directory, 0, DateNow);
    Exit;
  End;
  FindFirst(Full, AnyFile, SR);
  If DosError = 0 Then
  Begin
    T := DosTimeToDate(SR.Time);
    FileItemOf := MakeFileItem(Full, (SR.Attr And Directory) <> 0, SR.Attr, SR.Size, T);
  End
  Else If DirExistsP(Full) Then FileItemOf := MakeFileItem(Full, True, Directory, 0, DateNow);
  FindClose(SR);
End;

{ noms d'un repertoire (repertoires d'abord, ordre alphabetique) }
Procedure ListDir(Const Dir, Pat : AnsiString; WantFiles, WantDirs : Boolean; Var L : TStrArr; Var N : LongInt);
Var SR : SearchRec; Ds, Fs : TStrArr; ND, NF, K, J : LongInt; Nm, Tmp : AnsiString; IsD : Boolean;

  Procedure SortS(Var A : TStrArr; Cnt : LongInt);
  Var I, Q : LongInt;
  Begin
    For I := 1 To Cnt - 1 Do
    Begin
      Tmp := A[I];
      Q := I - 1;
      While (Q >= 0) And (CompareText(A[Q], Tmp) > 0) Do
      Begin
        A[Q + 1] := A[Q];
        Dec(Q);
      End;
      A[Q + 1] := Tmp;
    End;
  End;

Begin
  N := 0;
  ND := 0; NF := 0;
  SetLength(Ds, 16);
  SetLength(Fs, 16);
  FindFirst(JoinPath(Dir, '*'), AnyFile, SR);
  While DosError = 0 Do
  Begin
    Nm := SR.Name;
    If (Nm <> '.') And (Nm <> '..') And (Nm <> '') Then
    Begin
      IsD := (SR.Attr And Directory) <> 0;
{$IFNDEF OS2PC}
      If (Nm[1] = '.') And Not ListHidden Then IsD := IsD And False Else
{$ENDIF}
      If ((SR.Attr And (Hidden Or SysFile)) <> 0) And Not ListHidden Then
      Else If (Pat = '') Or (Pat = '*') Or (Pat = '*.*') Or WildMatch(Pat, Nm, False) Then
      Begin
        If IsD And WantDirs Then
        Begin
          If ND >= Length(Ds) Then SetLength(Ds, ND * 2);
          Ds[ND] := Nm;
          Inc(ND);
        End
        Else If (Not IsD) And WantFiles Then
        Begin
          If NF >= Length(Fs) Then SetLength(Fs, NF * 2);
          Fs[NF] := Nm;
          Inc(NF);
        End;
      End;
    End;
    FindNext(SR);
  End;
  FindClose(SR);
  SortS(Ds, ND);
  SortS(Fs, NF);
  SetLength(L, ND + NF + 1);
  For K := 0 To ND - 1 Do L[K] := Ds[K];
  For J := 0 To NF - 1 Do L[ND + J] := Fs[J];
  N := ND + NF;
End;

Function RemoveDirP(Const P : AnsiString) : Boolean;
Begin
  RmDir(P);
  RemoveDirP := IOResult = 0;
End;

Function DeletePath(Const Path : AnsiString; Recurse : Boolean) : Boolean;
Var F : File; L : TStrArr; N, K : LongInt; Ok : Boolean; Sv : Boolean;
Begin
  If DirExistsP(Path) Then
  Begin
    If Recurse Then
    Begin
      Sv := ListHidden;
      ListHidden := True;
      ListDir(Path, '*', True, True, L, N);
      ListHidden := Sv;
      Ok := True;
      For K := 0 To N - 1 Do
        If Not DeletePath(JoinPath(Path, L[K]), True) Then Ok := False;
      If Not Ok Then
      Begin
        DeletePath := False;
        Exit;
      End;
    End;
    DeletePath := RemoveDirP(Path);
    Exit;
  End;
  Assign(F, Path);
  SetFAttr(F, 0);
  If DosError <> 0 Then ;
  Erase(F);
  FileErr := IOResult;
  DeletePath := FileErr = 0;
End;

Function CreateDirs(Const Path : AnsiString) : Boolean;
Var Full, Par : AnsiString;
Begin
  Full := FullPathOf(Path);
  If DirExistsP(Full) Then
  Begin
    CreateDirs := True;
    Exit;
  End;
  Par := ParentOf(Full);
  If (Par <> '') And (Par <> Full) And Not DirExistsP(Par) Then
    If Not CreateDirs(Par) Then
    Begin
      CreateDirs := False;
      Exit;
    End;
  MkDir(Full);
  FileErr := IOResult;
  CreateDirs := FileErr = 0;
End;

Function MovePath(Const Src, Dst : AnsiString) : Boolean;
{$IFDEF OS2PC}
Var Z1, Z2 : AnsiString;
{$ENDIF}
Begin
{$IFDEF OS2PC}
  Z1 := Src + #0;
  Z2 := Dst + #0;
  MovePath := KMoveFile(LongInt(@Z1[1]), LongInt(@Z2[1])) <> 0;
{$ELSE}
  MovePath := fpRename(Src, Dst) = 0;
{$ENDIF}
End;

{ ---------- resolution des chemins (jokers) ---------- }

Function IsProviderPath(Const P : AnsiString; Var Prov, Rest : AnsiString) : Boolean;
Var K : LongInt; U : AnsiString;
Begin
  IsProviderPath := False;
  K := Pos(':', P);
  If K < 3 Then Exit;
  U := UpStr(Copy(P, 1, K - 1));
  If (U = 'ENV') Or (U = 'VARIABLE') Or (U = 'ALIAS') Or (U = 'FUNCTION') Then
  Begin
    Prov := U;
    Rest := Copy(P, K + 1, Length(P));
    While (Rest <> '') And (Rest[1] In ['\', '/']) Do Delete(Rest, 1, 1);
    IsProviderPath := True;
  End;
End;

{ chemins correspondant a un motif (le chemin lui-meme s'il n'a pas de joker) }
Procedure ResolvePaths(Const P0 : AnsiString; Var L : TStrArr; Var N : LongInt; Literal : Boolean);
Var Full, Dir, Pat : AnsiString; Names : TStrArr; NN, K : LongInt; Sv : Boolean;
Begin
  N := 0;
  SetLength(L, 0);
  Full := FullPathOf(P0);
  If Literal Or Not HasWild(Full) Then
  Begin
    SetLength(L, 1);
    L[0] := Full;
    N := 1;
    Exit;
  End;
  Dir := ParentOf(Full);
  Pat := LeafOf(Full);
  If HasWild(Dir) Then
  Begin
    { joker dans un repertoire : un niveau }
    ResolvePaths(Dir, Names, NN, False);
    For K := 0 To NN - 1 Do
    Begin
      ResolvePaths(JoinPath(Names[K], Pat), L, N, False);
    End;
    Exit;
  End;
  Sv := ListHidden;
  ListDir(Dir, Pat, True, True, Names, NN);
  ListHidden := Sv;
  SetLength(L, NN + 1);
  For K := 0 To NN - 1 Do L[K] := JoinPath(Dir, Names[K]);
  N := NN;
End;

Procedure PathNotFound(Const P : AnsiString);
Begin
  WriteErr('Impossible de trouver le chemin d''acc'#138's ' + #174 + ' ' + P + ' ' + #175 + ', car il n''existe pas.',
    'ItemNotFoundException', 'PathNotFound', 'ObjectNotFound', VStr(P));
End;

Function PathExists(Const P : AnsiString) : Boolean;
Begin
  PathExists := FileExistsP(P) Or DirExistsP(P);
End;

{ ---------- fournisseurs Env:, Variable:, Alias:, Function: ---------- }

Procedure ProviderItems(Const Prov, Pat : AnsiString; Var Out : TList);
Var Env : TStrArr; K, P : LongInt; Nm, Vl : AnsiString; L : TList; Ix : Array Of LongInt; Sc : PScope;
Begin
  ListInit(L);
  If Prov = 'ENV' Then
  Begin
    PlatEnvAll(Env);
    For K := 0 To Length(Env) - 1 Do
    Begin
      P := Pos('=', Env[K]);
      If P <= 1 Then Continue;
      Nm := Copy(Env[K], 1, P - 1);
      Vl := Copy(Env[K], P + 1, Length(Env[K]));
      If (Pat = '') Or WildMatch(Pat, Nm, False) Then ListAdd(L, MakeKV(Nm, VStr(Vl)));
    End;
  End
  Else If Prov = 'VARIABLE' Then
  Begin
    Sc := CurScope;
    While Sc <> Nil Do
    Begin
      For K := 0 To Sc^.N - 1 Do
        If (Sc^.Names[K] <> '') And ((Pat = '') Or WildMatch(Pat, Sc^.Orig[K], False)) Then
          ListAdd(L, VarObj(Sc^.Orig[K], Sc^.Vals[K], Sc^.Opt[K]));
      Sc := Sc^.Parent;
    End;
  End
  Else If Prov = 'ALIAS' Then
  Begin
    For K := 0 To NAlias - 1 Do
      If (AliasN[K] <> '') And ((Pat = '') Or WildMatch(Pat, AliasN[K], False)) Then
        ListAdd(L, CmdInfoObj('Alias', AliasN[K], AliasT[K], ''));
  End
  Else If Prov = 'FUNCTION' Then
  Begin
    For K := 0 To NFuncs - 1 Do
      If (Funcs[K].Name <> '') And ((Pat = '') Or WildMatch(Pat, Funcs[K].Name, False)) Then
        ListAdd(L, CmdInfoObj('Function', Funcs[K].Name, Funcs[K].Src, ''));
  End;
  SetLength(Ix, L.N + 1);
  SortList(L, VStr('Name'), False, False, Ix);
  For K := 0 To L.N - 1 Do ListAdd(Out, L.A[Ix[K]]);
End;

{ ---------- Get-ChildItem ---------- }

Type
  TGciOpt = Record
    Filter : AnsiString;
    IncP, ExcP : TStrArr;
    NInc, NExc : LongInt;
    Recurse : Boolean;
    Depth : LongInt;
    NameOnly : Boolean;
    DirOnly, FileOnly : Boolean;
    Base : AnsiString;
  End;

Function GciKeep(Const O : TGciOpt; Const Nm : AnsiString; IsDir : Boolean) : Boolean;
Var K : LongInt; Hit : Boolean;
Begin
  GciKeep := False;
  If O.DirOnly And Not IsDir Then Exit;
  If O.FileOnly And IsDir Then Exit;
  If (O.Filter <> '') And Not WildMatch(O.Filter, Nm, False) Then Exit;
  If O.NInc > 0 Then
  Begin
    Hit := False;
    For K := 0 To O.NInc - 1 Do If WildMatch(O.IncP[K], Nm, False) Then Hit := True;
    If Not Hit Then Exit;
  End;
  For K := 0 To O.NExc - 1 Do If WildMatch(O.ExcP[K], Nm, False) Then Exit;
  GciKeep := True;
End;

Function RelName(Const Base, Full : AnsiString) : AnsiString;
Begin
  If (Base <> '') And StartsI(Full, Base) Then
  Begin
    RelName := Copy(Full, Length(Base) + 1, Length(Full));
    If (RelName <> '') And (RelName[1] = DirSep) Then RelName := Copy(RelName, 2, Length(RelName) - 1);
  End
  Else RelName := Full;
End;

Procedure GciDir(Const Dir : AnsiString; Const O : TGciOpt; Level : LongInt; Var Out : TList);
Var L : TStrArr; N, K : LongInt; Full : AnsiString; IsD : Boolean; Subs : TStrArr; NS : LongInt;
Begin
  CheckBreak;
  ListDir(Dir, '*', True, True, L, N);
  SetLength(Subs, N + 1);
  NS := 0;
  For K := 0 To N - 1 Do
  Begin
    Full := JoinPath(Dir, L[K]);
    IsD := DirExistsP(Full);
    If IsD Then
    Begin
      Subs[NS] := Full;
      Inc(NS);
    End;
    If Not GciKeep(O, L[K], IsD) Then Continue;
    If O.NameOnly Then ListAdd(Out, VStr(RelName(O.Base, Full)))
    Else ListAdd(Out, FileItemOf(Full));
  End;
  If O.Recurse And ((O.Depth < 0) Or (Level < O.Depth)) Then
    For K := 0 To NS - 1 Do GciDir(Subs[K], O, Level + 1, Out);
End;

Procedure DoGetChildItem(Const B : TVal; Var Out : TList);
Var Paths, L : TStrArr; NP, N, K, J : LongInt; O : TGciOpt; Prov, Rest, P, Full : AnsiString; Sv : Boolean;
    Lit : Boolean; Item : TVal;
Begin
  FillChar(O, SizeOf(O), 0);
  O.Filter := BStr(B, 'Filter');
  O.NInc := BStrs(B, 'Include', O.IncP);
  O.NExc := BStrs(B, 'Exclude', O.ExcP);
  O.Recurse := BSw(B, 'Recurse') Or BHas(B, 'Depth');
  O.Depth := BInt(B, 'Depth', -1);
  O.NameOnly := BSw(B, 'Name');
  O.DirOnly := BSw(B, 'Directory');
  O.FileOnly := BSw(B, 'File');
  Sv := ListHidden;
  ListHidden := BSw(B, 'Force') Or BSw(B, 'Hidden');
  Lit := BHas(B, 'LiteralPath');
  If Lit Then NP := BStrs(B, 'LiteralPath', Paths) Else NP := BStrs(B, 'Path', Paths);
  If NP = 0 Then
  Begin
    NP := 1;
    SetLength(Paths, 1);
    Paths[0] := '.';
  End;
  Try
    For K := 0 To NP - 1 Do
    Begin
      P := Paths[K];
      If IsProviderPath(P, Prov, Rest) Then
      Begin
        If Rest = '' Then Rest := O.Filter;
        ProviderItems(Prov, Rest, Out);
        Continue;
      End;
      Full := FullPathOf(P);
      O.Base := Full;
      If (Not Lit) And HasWild(LeafOf(Full)) Then
      Begin
        O.Base := ParentOf(Full);
        ResolvePaths(Full, L, N, False);
        If (N = 0) And Not O.Recurse Then Continue;
        For J := 0 To N - 1 Do
        Begin
          If O.Recurse And DirExistsP(L[J]) Then Continue;
          If Not GciKeep(O, LeafOf(L[J]), DirExistsP(L[J])) Then Continue;
          If O.NameOnly Then ListAdd(Out, VStr(LeafOf(L[J]))) Else ListAdd(Out, FileItemOf(L[J]));
        End;
        If O.Recurse Then
        Begin
          { -Recurse avec un motif : le motif filtre les noms }
          If O.Filter = '' Then O.Filter := LeafOf(Full);
          ListDir(ParentOf(Full), '*', False, True, L, N);
          For J := 0 To N - 1 Do GciDir(JoinPath(ParentOf(Full), L[J]), O, 1, Out);
        End;
        Continue;
      End;
      If DirExistsP(Full) Then GciDir(Full, O, 0, Out)
      Else If FileExistsP(Full) Then
      Begin
        Item := FileItemOf(Full);
        If O.NameOnly Then ListAdd(Out, VStr(LeafOf(Full))) Else ListAdd(Out, Item);
      End
      Else PathNotFound(Full);
    End;
  Finally
    ListHidden := Sv;
  End;
End;

Procedure DoGetItem(Const B : TVal; Var Out : TList);
Var Paths, L : TStrArr; NP, N, K, J : LongInt; Prov, Rest : AnsiString; Sv : Boolean;
Begin
  NP := BStrs(B, 'Path', Paths);
  Sv := ListHidden;
  ListHidden := BSw(B, 'Force');
  For K := 0 To NP - 1 Do
  Begin
    If IsProviderPath(Paths[K], Prov, Rest) Then
    Begin
      ProviderItems(Prov, Rest, Out);
      Continue;
    End;
    ResolvePaths(Paths[K], L, N, BHas(B, 'LiteralPath'));
    If (N = 0) Or ((N = 1) And Not PathExists(L[0])) Then
    Begin
      PathNotFound(FullPathOf(Paths[K]));
      Continue;
    End;
    For J := 0 To N - 1 Do ListAdd(Out, FileItemOf(L[J]));
  End;
  ListHidden := Sv;
End;

Procedure DoGetItemProperty(Const B : TVal; Var Out : TList);
Var Paths : TStrArr; NP, K : LongInt; It, R : TVal; Nm : AnsiString;
Begin
  NP := BStrs(B, 'Path', Paths);
  Nm := BStr(B, 'Name');
  For K := 0 To NP - 1 Do
  Begin
    It := FileItemOf(Paths[K]);
    If It.K = vkNull Then
    Begin
      PathNotFound(FullPathOf(Paths[K]));
      Continue;
    End;
    If Nm <> '' Then
    Begin
      R := NewPSObj;
      HSet(R.O, Nm, GetMember(It, Nm));
      ListAdd(Out, R);
    End
    Else ListAdd(Out, It);
  End;
End;

{ ---------- New-Item, Remove-Item, Copy-Item, Move-Item, Rename-Item ---------- }

Procedure DoNewItem(Const B : TVal; ForceDir : Boolean; Var Out : TList);
Var Paths : TStrArr; NP, K : LongInt; P, T, Nm, Prov, Rest : AnsiString; IsDir : Boolean; V : TVal;
Begin
  NP := BStrs(B, 'Path', Paths);
  Nm := BStr(B, 'Name');
  If NP = 0 Then
  Begin
    NP := 1;
    SetLength(Paths, 1);
    Paths[0] := '.';
  End;
  T := UpStr(BStr(B, 'ItemType'));
  IsDir := ForceDir Or (T = 'DIRECTORY') Or (T = 'D') Or (T = 'DIR') Or (T = 'CONTAINER');
  For K := 0 To NP - 1 Do
  Begin
    P := Paths[K];
    If Nm <> '' Then P := JoinPath(P, Nm);
    If IsProviderPath(P, Prov, Rest) Then
    Begin
      If Prov = 'ENV' Then PlatSetEnv(Rest, BStr(B, 'Value'))
      Else If Prov = 'VARIABLE' Then ScSet(CurScope, Rest, BGet(B, 'Value'))
      Else If Prov = 'ALIAS' Then AliasSet(Rest, BStr(B, 'Value'));
      Continue;
    End;
    P := FullPathOf(P);
    If IsDir Then
    Begin
      If DirExistsP(P) And Not (BSw(B, 'Force')) Then
      Begin
        WriteErr('Un '#130'l'#130'ment avec le nom sp'#130'cifi'#130' ' + P + ' existe d'#130'j'#133'.', 'IOException',
          'DirectoryExist', 'ResourceExists', VStr(P));
        Continue;
      End;
      If Not CreateDirs(P) Then
      Begin
        WriteErr('Impossible de cr'#130'er le r'#130'pertoire ' + #174 + ' ' + P + ' ' + #175 + ' : ' + SysErrText(FileErr) + '.',
          'IOException', 'CreateDirectoryIOError', 'WriteError', VStr(P));
        Continue;
      End;
    End
    Else
    Begin
      If FileExistsP(P) And Not BSw(B, 'Force') Then
      Begin
        WriteErr('Le fichier ' + #174 + ' ' + P + ' ' + #175 + ' existe d'#130'j'#133'.', 'IOException',
          'NewItemIOError', 'WriteError', VStr(P));
        Continue;
      End;
      If BSw(B, 'Force') And Not DirExistsP(ParentOf(P)) Then CreateDirs(ParentOf(P));
      V := BGet(B, 'Value');
      If V.K = vkNull Then Nm := '' Else Nm := ToStr(V);
      If Not WriteFileStr(P, EncodeOut(Nm, ''), False) Then
      Begin
        WriteErr('Impossible de cr'#130'er le fichier ' + #174 + ' ' + P + ' ' + #175 + ' : ' + SysErrText(FileErr) + '.',
          'IOException', 'NewItemIOError', 'WriteError', VStr(P));
        Continue;
      End;
      Nm := BStr(B, 'Name');
    End;
    ListAdd(Out, FileItemOf(P));
  End;
End;

Procedure DoRemoveItem(Const B : TVal);
Var Paths, L : TStrArr; NP, N, K, J : LongInt; Prov, Rest, P : AnsiString; Rec, Sv : Boolean;
    Sub : TStrArr; NS : LongInt; O : TGciOpt;
Begin
  FillChar(O, SizeOf(O), 0);
  O.Filter := BStr(B, 'Filter');
  O.NInc := BStrs(B, 'Include', O.IncP);
  O.NExc := BStrs(B, 'Exclude', O.ExcP);
  If BHas(B, 'LiteralPath') Then NP := BStrs(B, 'LiteralPath', Paths) Else NP := BStrs(B, 'Path', Paths);
  Rec := BSw(B, 'Recurse');
  Sv := ListHidden;
  ListHidden := True;
  For K := 0 To NP - 1 Do
  Begin
    If IsProviderPath(Paths[K], Prov, Rest) Then
    Begin
      If Prov = 'ENV' Then PlatSetEnv(Rest, '')
      Else If Prov = 'VARIABLE' Then ScDel(CurScope, Rest)
      Else If Prov = 'ALIAS' Then AliasRemove(Rest)
      Else If Prov = 'FUNCTION' Then FuncRemove(Rest);
      Continue;
    End;
    ResolvePaths(Paths[K], L, N, BHas(B, 'LiteralPath'));
    If (N = 0) Or ((N = 1) And Not PathExists(L[0])) Then
    Begin
      If (N = 0) And HasWild(Paths[K]) Then Continue;
      PathNotFound(FullPathOf(Paths[K]));
      Continue;
    End;
    For J := 0 To N - 1 Do
    Begin
      P := L[J];
      If (BHas(B, 'Include') Or BHas(B, 'Exclude') Or BHas(B, 'Filter')) Then
        If Not GciKeep(O, LeafOf(P), DirExistsP(P)) Then Continue;
      If DirExistsP(P) And Not Rec Then
      Begin
        ListDir(P, '*', True, True, Sub, NS);
        If NS > 0 Then
        Begin
          WriteErr('L'''#130'l'#130'ment situ'#130' '#133' ' + P + ' a des enfants et le param'#138'tre Recurse n''a pas '#130't'#130' sp'#130'cifi'#130'. ' +
            'Utilisez -Recurse pour le supprimer avec son contenu.', 'IOException', 'RemoveItemIOError', 'WriteError', VStr(P));
          Continue;
        End;
      End;
      If Not DeletePath(P, Rec) Then
        WriteErr('Impossible de supprimer l'''#130'l'#130'ment ' + P + ' : ' + SysErrText(FileErr) + '.', 'IOException',
          'RemoveFileSystemItemIOError', 'WriteError', VStr(P));
    End;
  End;
  ListHidden := Sv;
End;

Function CopyTree(Const Src, Dst : AnsiString) : Boolean;
Var L : TStrArr; N, K : LongInt; Ok : Boolean;
Begin
  If Not CreateDirs(Dst) Then
  Begin
    CopyTree := False;
    Exit;
  End;
  ListDir(Src, '*', True, True, L, N);
  Ok := True;
  For K := 0 To N - 1 Do
  Begin
    If DirExistsP(JoinPath(Src, L[K])) Then
    Begin
      If Not CopyTree(JoinPath(Src, L[K]), JoinPath(Dst, L[K])) Then Ok := False;
    End
    Else If Not CopyFileP(JoinPath(Src, L[K]), JoinPath(Dst, L[K])) Then Ok := False;
  End;
  CopyTree := Ok;
End;

Procedure DoCopyMove(Const B : TVal; IsMove : Boolean; Var Out : TList);
Var Paths, L : TStrArr; NP, N, K, J : LongInt; Dst, Src, Target : AnsiString; Ok : Boolean;
Begin
  If BHas(B, 'LiteralPath') Then NP := BStrs(B, 'LiteralPath', Paths) Else NP := BStrs(B, 'Path', Paths);
  Dst := FullPathOf(BStr(B, 'Destination'));
  If BStr(B, 'Destination') = '' Then Dst := CurDirP;
  For K := 0 To NP - 1 Do
  Begin
    ResolvePaths(Paths[K], L, N, BHas(B, 'LiteralPath'));
    If (N = 0) Or ((N = 1) And Not PathExists(L[0])) Then
    Begin
      PathNotFound(FullPathOf(Paths[K]));
      Continue;
    End;
    For J := 0 To N - 1 Do
    Begin
      Src := L[J];
      If DirExistsP(Dst) Then Target := JoinPath(Dst, LeafOf(Src)) Else Target := Dst;
      If IsMove Then
      Begin
        If FileExistsP(Target) And BSw(B, 'Force') Then DeletePath(Target, False);
        Ok := MovePath(Src, Target);
        If (Not Ok) And FileExistsP(Src) Then
        Begin
          Ok := CopyFileP(Src, Target);
          If Ok Then DeletePath(Src, False);
        End;
      End
      Else If DirExistsP(Src) Then
      Begin
        If BSw(B, 'Recurse') Then Ok := CopyTree(Src, Target) Else Ok := CreateDirs(Target);
      End
      Else Ok := CopyFileP(Src, Target);
      If Not Ok Then
      Begin
        If IsMove Then
          WriteErr('Impossible de d'#130'placer ' + Src + ' vers ' + Target + ' : ' + SysErrText(FileErr) + '.', 'IOException',
            'MoveFileInfoItemIOError', 'WriteError', VStr(Src))
        Else
          WriteErr('Impossible de copier ' + Src + ' vers ' + Target + ' : ' + SysErrText(FileErr) + '.', 'IOException',
            'CopyFileInfoItemIOError', 'WriteError', VStr(Src));
        Continue;
      End;
      If BSw(B, 'PassThru') Then ListAdd(Out, FileItemOf(Target));
    End;
  End;
End;

Procedure DoRenameItem(Const B : TVal; Var Out : TList);
Var Src, Nn, Dst : AnsiString;
Begin
  Src := FullPathOf(BStr(B, 'Path'));
  Nn := BStr(B, 'NewName');
  If Not PathExists(Src) Then
  Begin
    PathNotFound(Src);
    Exit;
  End;
  If IsRooted(Nn) Then Dst := FullPathOf(Nn) Else Dst := JoinPath(ParentOf(Src), Nn);
  If PathExists(Dst) And Not SameText(Dst, Src) Then
  Begin
    WriteErr('Impossible de cr'#130'er un fichier lorsque ce fichier existe d'#130'j'#133' : ' + Dst + '.', 'IOException',
      'RenameItemIOError', 'WriteError', VStr(Src));
    Exit;
  End;
  If Not MovePath(Src, Dst) Then
  Begin
    WriteErr('Impossible de renommer ' + Src + ' : ' + SysErrText(FileErr) + '.', 'IOException', 'RenameItemIOError',
      'WriteError', VStr(Src));
    Exit;
  End;
  If BSw(B, 'PassThru') Then ListAdd(Out, FileItemOf(Dst));
End;

{ ---------- chemins ---------- }

Function EnvExists(Const N : AnsiString) : Boolean;
Var L : TStrArr; K : LongInt;
Begin
  EnvExists := False;
  PlatEnvAll(L);
  For K := 0 To Length(L) - 1 Do
    If StartsI(L[K], N + '=') Then EnvExists := True;
End;

Procedure DoTestPath(Const B : TVal; Var Out : TList);
Var Paths, L : TStrArr; NP, N, K, J : LongInt; Pt, Prov, Rest, P : AnsiString; Ok, Any : Boolean; V : TVal;
Begin
  If BHas(B, 'LiteralPath') Then NP := BStrs(B, 'LiteralPath', Paths) Else NP := BStrs(B, 'Path', Paths);
  Pt := UpStr(BStr(B, 'PathType'));
  If NP = 0 Then
  Begin
    ThrowFull('Impossible de lier l''argument au param'#138'tre ' + #174 + ' Path ' + #175 + ', car il s''agit d''une cha'#140'ne vide.',
      'ParameterBindingException', 'ParameterArgumentValidationErrorEmptyStringNotAllowed', 'InvalidData');
  End;
  For K := 0 To NP - 1 Do
  Begin
    P := Paths[K];
    If BSw(B, 'IsValid') Then
    Begin
      ListAdd(Out, VBool((Pos('"', P) = 0) And (Pos('|', P) = 0) And (Pos('<', P) = 0) And (Pos('>', P) = 0)));
      Continue;
    End;
    If IsProviderPath(P, Prov, Rest) Then
    Begin
      If Prov = 'ENV' Then Ok := (Rest = '') Or EnvExists(Rest)
      Else If Prov = 'VARIABLE' Then Ok := (Rest = '') Or VarFind(Rest, V)
      Else If Prov = 'ALIAS' Then Ok := (Rest = '') Or (AliasFind(Rest) >= 0)
      Else Ok := (Rest = '') Or (FuncFind(Rest) >= 0);
      ListAdd(Out, VBool(Ok));
      Continue;
    End;
    ResolvePaths(P, L, N, BHas(B, 'LiteralPath'));
    Any := False;
    For J := 0 To N - 1 Do
    Begin
      If Pt = 'LEAF' Then Ok := FileExistsP(L[J])
      Else If Pt = 'CONTAINER' Then Ok := DirExistsP(L[J])
      Else Ok := PathExists(L[J]);
      If Ok Then Any := True;
    End;
    ListAdd(Out, VBool(Any));
  End;
End;

Function PathInfoObj(Const P : AnsiString) : TVal;
Var R : TVal;
Begin
  R := VObjNew('System.Management.Automation.PathInfo');
  HSet(R.O, 'Path', VStr(P));
  HSet(R.O, 'Drive', VStr(Copy(P, 1, 1)));
  HSet(R.O, 'Provider', VStr('FileSystem'));
  HSet(R.O, 'ProviderPath', VStr(P));
  HSet(R.O, '_Table', VStr('Path'));
  PathInfoObj := R;
End;

Procedure DoResolvePath(Const B : TVal; AsString : Boolean; Var Out : TList);
Var Paths, L : TStrArr; NP, N, K, J : LongInt; Base, R : AnsiString;
Begin
  If BHas(B, 'LiteralPath') Then NP := BStrs(B, 'LiteralPath', Paths) Else NP := BStrs(B, 'Path', Paths);
  Base := CurDirP;
  For K := 0 To NP - 1 Do
  Begin
    ResolvePaths(Paths[K], L, N, BHas(B, 'LiteralPath'));
    If (N = 0) Or ((N = 1) And Not PathExists(L[0])) Then
    Begin
      PathNotFound(FullPathOf(Paths[K]));
      Continue;
    End;
    For J := 0 To N - 1 Do
    Begin
      If BSw(B, 'Relative') Then
      Begin
        R := RelName(Base, L[J]);
        If R = L[J] Then ListAdd(Out, VStr(R)) Else ListAdd(Out, VStr('.' + DirSep + R));
      End
      Else If AsString Then ListAdd(Out, VStr(L[J]))
      Else ListAdd(Out, PathInfoObj(L[J]));
    End;
  End;
End;

Procedure DoSplitPath(Const B : TVal; Var Out : TList);
Var Paths : TStrArr; NP, K : LongInt; P, R : AnsiString;
Begin
  NP := BStrs(B, 'Path', Paths);
  For K := 0 To NP - 1 Do
  Begin
    P := Paths[K];
    If BSw(B, 'Leaf') Then R := LeafOf(P)
    Else If BSw(B, 'LeafBase') Then R := BaseNameOf(LeafOf(P))
    Else If BSw(B, 'Extension') Then R := ExtOf(LeafOf(P))
    Else If BSw(B, 'Qualifier') Then
    Begin
      If (Length(P) >= 2) And (P[2] = ':') Then R := Copy(P, 1, 2)
      Else
      Begin
        WriteErr('Impossible d''ex'#130'cuter l''op'#130'ration, car le chemin ' + #174 + ' ' + P + ' ' + #175 + ' n''a pas de qualificateur.',
          'PSArgumentException', 'ParsePathQualifier', 'InvalidArgument', VStr(P));
        Continue;
      End;
    End
    Else If BSw(B, 'NoQualifier') Then
    Begin
      If (Length(P) >= 2) And (P[2] = ':') Then R := Copy(P, 3, Length(P)) Else R := P;
    End
    Else If BSw(B, 'IsAbsolute') Then
    Begin
      ListAdd(Out, VBool(IsRooted(P)));
      Continue;
    End
    Else R := ParentOf(P);
    ListAdd(Out, VStr(R));
  End;
End;

Function JoinPathS(Const A, C : AnsiString) : AnsiString;
Var X, Y : AnsiString;
Begin
  X := NormSep(A);
  Y := NormSep(C);
  While (Y <> '') And (Y[1] = DirSep) Do Delete(Y, 1, 1);
  If X = '' Then JoinPathS := Y
  Else If Y = '' Then JoinPathS := X
  Else If X[Length(X)] = DirSep Then JoinPathS := X + Y
  Else JoinPathS := X + DirSep + Y;
End;

Procedure DoJoinPath(Const B : TVal; Var Out : TList);
Var Paths, Ch, Add : TStrArr; NP, NC, NA, K, J : LongInt; R : AnsiString;
Begin
  NP := BStrs(B, 'Path', Paths);
  NC := BStrs(B, 'ChildPath', Ch);
  NA := BStrs(B, 'AdditionalChildPath', Add);
  For K := 0 To NP - 1 Do
  Begin
    R := Paths[K];
    For J := 0 To NC - 1 Do R := JoinPathS(R, Ch[J]);
    For J := 0 To NA - 1 Do R := JoinPathS(R, Add[J]);
    If BSw(B, 'Resolve') Then R := FullPathOf(R);
    ListAdd(Out, VStr(R));
  End;
End;

{ ---------- emplacement ---------- }

Procedure SetLoc(Const P0 : AnsiString);
Var P, Prov, Rest : AnsiString;
Begin
  P := P0;
  If P = '-' Then
  Begin
    If LastLoc = '' Then Exit;
    P := LastLoc;
  End;
  If IsProviderPath(P, Prov, Rest) Then
    ThrowFull('Le fournisseur ' + Prov + ': ne peut pas servir d''emplacement courant dans Zero PowerSheller.',
      'PSNotSupportedException', 'SetLocationProvider', 'InvalidOperation');
  P := FullPathOf(P);
  If Not DirExistsP(P) Then
    ThrowFull('Impossible de trouver le chemin d''acc'#138's ' + #174 + ' ' + P + ' ' + #175 + ', car il n''existe pas.',
      'ItemNotFoundException', 'PathNotFound', 'ObjectNotFound');
  LastLoc := CurDirP;
  ChDir(P);
  If IOResult <> 0 Then
    ThrowFull('Impossible de se placer dans ' + #174 + ' ' + P + ' ' + #175 + '.', 'IOException', 'SetLocation', 'InvalidOperation');
End;

Procedure DoSetLocation(Const B : TVal; Var Out : TList);
Var P : AnsiString;
Begin
  If BHas(B, 'LiteralPath') Then P := BStr(B, 'LiteralPath') Else P := BStr(B, 'Path');
  If P = '' Then
  Begin
{$IFDEF OS2PC}
    P := 'C:\';
{$ELSE}
    P := PlatGetEnv('HOME');
{$ENDIF}
  End;
  SetLoc(P);
  If BSw(B, 'PassThru') Then ListAdd(Out, PathInfoObj(CurDirP));
End;

Procedure DoPushLocation(Const B : TVal);
Var Cur : AnsiString;
Begin
  Cur := CurDirP;
  If BStr(B, 'Path') <> '' Then SetLoc(BStr(B, 'Path'));
  If NLoc >= Length(LocStack) Then SetLength(LocStack, NLoc * 2 + 8);
  LocStack[NLoc] := Cur;
  Inc(NLoc);
End;

Procedure DoPopLocation(Const B : TVal; Var Out : TList);
Begin
  If NLoc = 0 Then Exit;
  Dec(NLoc);
  SetLoc(LocStack[NLoc]);
  If BSw(B, 'PassThru') Then ListAdd(Out, PathInfoObj(CurDirP));
End;

{ ---------- contenu des fichiers ---------- }

Function ReadTextFile(Const P, Enc : AnsiString; Var Ok : Boolean) : AnsiString;
Var S : AnsiString;
Begin
  S := ReadFileStr(P, Ok);
  If Ok Then ReadTextFile := DecodeIn(S, Enc) Else ReadTextFile := '';
End;

Procedure ReadErr(Const P : AnsiString);
Begin
  If DirExistsP(P) Then
    WriteErr('Impossible de lire le contenu du chemin ' + #174 + ' ' + P + ' ' + #175 + ', car il s''agit d''un r'#130'pertoire.',
      'UnauthorizedAccessException', 'GetContentReaderUnauthorizedAccessError', 'PermissionDenied', VStr(P))
  Else PathNotFound(P);
End;

Procedure DoGetContent(Const B : TVal; Var Out : TList);
Var Paths, L, Lines : TStrArr; NP, N, K, J, First, Tail, A, Z, NL : LongInt; S, Enc, Prov, Rest, Dl : AnsiString; Ok : Boolean;
    V, Arr : TVal; Raw, Bytes : Boolean; Rc : LongInt;
Begin
  If BHas(B, 'LiteralPath') Then NP := BStrs(B, 'LiteralPath', Paths) Else NP := BStrs(B, 'Path', Paths);
  First := BInt(B, 'TotalCount', -1);
  Tail := BInt(B, 'Tail', -1);
  Raw := BSw(B, 'Raw');
  Enc := BStr(B, 'Encoding');
  Bytes := BSw(B, 'AsByteStream') Or SameText(Enc, 'Byte');
  Dl := BStr(B, 'Delimiter');
  Rc := BInt(B, 'ReadCount', 1);
  For K := 0 To NP - 1 Do
  Begin
    If IsProviderPath(Paths[K], Prov, Rest) Then
    Begin
      If Prov = 'ENV' Then
      Begin
        If EnvExists(Rest) Then ListAdd(Out, VStr(PlatGetEnv(Rest))) Else PathNotFound(Paths[K]);
      End
      Else If Prov = 'VARIABLE' Then
      Begin
        If VarFind(Rest, V) Then ListAdd(Out, V) Else PathNotFound(Paths[K]);
      End
      Else If Prov = 'FUNCTION' Then
      Begin
        J := FuncFind(Rest);
        If J >= 0 Then ListAdd(Out, ScriptBlockCreate(Funcs[J].Src)) Else PathNotFound(Paths[K]);
      End
      Else If Prov = 'ALIAS' Then
      Begin
        J := AliasFind(Rest);
        If J >= 0 Then ListAdd(Out, VStr(AliasT[J])) Else PathNotFound(Paths[K]);
      End;
      Continue;
    End;
    ResolvePaths(Paths[K], L, N, BHas(B, 'LiteralPath'));
    If (N = 0) Or ((N = 1) And Not FileExistsP(L[0])) Then
    Begin
      If N = 1 Then ReadErr(L[0]) Else PathNotFound(FullPathOf(Paths[K]));
      Continue;
    End;
    For J := 0 To N - 1 Do
    Begin
      If Bytes Then
      Begin
        S := ReadFileStr(L[J], Ok);
        If Not Ok Then Begin ReadErr(L[J]); Continue; End;
        If Raw Then
        Begin
          Arr := VArrNew;
          For A := 1 To Length(S) Do ArrAdd(Arr.O, VInt(Ord(S[A])));
          ListAdd(Out, Arr);
        End
        Else
        Begin
          Z := Length(S);
          If (First >= 0) And (First < Z) Then Z := First;
          For A := 1 To Z Do ListAdd(Out, VInt(Ord(S[A])));
        End;
        Continue;
      End;
      S := ReadTextFile(L[J], Enc, Ok);
      If Not Ok Then
      Begin
        ReadErr(L[J]);
        Continue;
      End;
      If Raw Then
      Begin
        ListAdd(Out, VStr(S));
        Continue;
      End;
      If Dl <> '' Then
      Begin
        SetLength(Lines, 0);
        NL := 0;
        A := 1;
        While A <= Length(S) Do
        Begin
          Z := PosFrom(Dl, S, A);
          SetLength(Lines, NL + 1);
          If Z = 0 Then
          Begin
            Lines[NL] := Copy(S, A, Length(S));
            A := Length(S) + 1;
          End
          Else
          Begin
            Lines[NL] := Copy(S, A, Z + Length(Dl) - A);
            A := Z + Length(Dl);
          End;
          Inc(NL);
        End;
      End
      Else
      Begin
        SplitLines(S, Lines);
        NL := Length(Lines);
        If (NL > 0) And (Lines[NL - 1] = '') And (S <> '') And (S[Length(S)] = #10) Then Dec(NL);
        If (NL = 1) And (S = '') Then NL := 0;
      End;
      A := 0;
      Z := NL - 1;
      If (First >= 0) And (First - 1 < Z) Then Z := First - 1;
      If (Tail >= 0) And (NL - Tail > A) Then A := NL - Tail;
      If Rc <= 1 Then
      Begin
        For A := A To Z Do ListAdd(Out, VStr(Lines[A]));
      End
      Else
      Begin
        Arr := VArrNew;
        While A <= Z Do
        Begin
          ArrAdd(Arr.O, VStr(Lines[A]));
          If Arr.O^.N >= Rc Then
          Begin
            ListAdd(Out, Arr);
            Arr := VArrNew;
          End;
          Inc(A);
        End;
        If Arr.O^.N > 0 Then ListAdd(Out, Arr);
      End;
    End;
  End;
End;

Procedure DoSetContent(Const B : TVal; Append_ : Boolean; Var Inp : TList; HasInput : Boolean; Var Out : TList);
Var Paths, L : TStrArr; NP, N, K, J : LongInt; Vals : TList; S, Enc, Prov, Rest, Sep : AnsiString; V : TVal;
    Prev : AnsiString; Ok : Boolean;
Begin
  NP := BStrs(B, 'Path', Paths);
  ListInit(Vals);
  If BHas(B, 'Value') Then ListAddEnum(Vals, BGet(B, 'Value'))
  Else For K := 0 To Inp.N - 1 Do ListAddEnum(Vals, Inp.A[K]);
  Enc := BStr(B, 'Encoding');
  If BSw(B, 'NoNewline') Then Sep := '' Else Sep := #10;
  S := '';
  For K := 0 To Vals.N - 1 Do
  Begin
    V := Vals.A[K];
    If (V.K = vkObj) And ((V.O^.Flags And ofAsString) = 0) Then S := S + ObjToString(V) + Sep
    Else S := S + ToStr(V) + Sep;
  End;
  For K := 0 To NP - 1 Do
  Begin
    If IsProviderPath(Paths[K], Prov, Rest) Then
    Begin
      If Prov = 'ENV' Then
      Begin
        If Append_ Then PlatSetEnv(Rest, PlatGetEnv(Rest) + TrimR(S)) Else PlatSetEnv(Rest, TrimR(S));
      End
      Else If Prov = 'VARIABLE' Then ScSet(CurScope, Rest, ListToVal(Vals));
      Continue;
    End;
    ResolvePaths(Paths[K], L, N, False);
    If N = 0 Then Continue;
    For J := 0 To N - 1 Do
    Begin
      If DirExistsP(L[J]) Then
      Begin
        ReadErr(L[J]);
        Continue;
      End;
      If Append_ And FileExistsP(L[J]) And (Sep <> '') Then
      Begin
        { ajoute une fin de ligne si le fichier n'en a pas }
        Prev := ReadFileStr(L[J], Ok);
        If Ok And (Prev <> '') And (Prev[Length(Prev)] <> #10) Then WriteFileStr(L[J], FileNL, True);
      End;
      If Not WriteFileStr(L[J], EncodeOut(S, Enc), Append_) Then
      Begin
        WriteErr('Impossible d'''#130'crire dans le fichier ' + #174 + ' ' + L[J] + ' ' + #175 + ' : ' + SysErrText(FileErr) + '.',
          'IOException', 'SetContentWriterIOError', 'WriteError', VStr(L[J]));
        Continue;
      End;
      If BSw(B, 'PassThru') Then For N := 0 To Vals.N - 1 Do ListAdd(Out, Vals.A[N]);
    End;
  End;
End;

Procedure DoClearContent(Const B : TVal);
Var Paths, L : TStrArr; NP, N, K, J : LongInt;
Begin
  NP := BStrs(B, 'Path', Paths);
  For K := 0 To NP - 1 Do
  Begin
    ResolvePaths(Paths[K], L, N, False);
    For J := 0 To N - 1 Do
      If FileExistsP(L[J]) Then WriteFileStr(L[J], '', False) Else PathNotFound(L[J]);
  End;
End;

Procedure DoOutFile(Const B : TVal; Var Inp : TList);
Var P, Txt : AnsiString; W : LongInt; L : TList; K : LongInt;
Begin
  P := FullPathOf(BStr(B, 'FilePath'));
  If BSw(B, 'NoClobber') And FileExistsP(P) Then
  Begin
    WriteErr('Le fichier ' + #174 + ' ' + P + ' ' + #175 + ' existe d'#130'j'#133'.', 'IOException', 'NoClobber',
      'ResourceExists', VStr(P));
    Exit;
  End;
  W := BInt(B, 'Width', 120);
  InpFlat(Inp, L);
  If BSw(B, 'NoNewline') Then
  Begin
    Txt := '';
    For K := 0 To L.N - 1 Do Txt := Txt + ToStr(L.A[K]);
  End
  Else Txt := OutStringOf(L, W);
  If Not WriteFileStr(P, EncodeOut(Txt, BStr(B, 'Encoding')), BSw(B, 'Append')) Then
    WriteErr('Impossible d'''#130'crire dans le fichier ' + #174 + ' ' + P + ' ' + #175 + ' : ' + SysErrText(FileErr) + '.',
      'IOException', 'FileOpenFailure', 'OpenError', VStr(P));
End;

{ ---------- lecteurs ---------- }

Function SizeHuman(D : Double) : AnsiString;
Begin
  If D >= 1073741824.0 Then SizeHuman := FixStr(D / 1073741824.0, 2, False) + ' GB'
  Else If D >= 1048576.0 Then SizeHuman := FixStr(D / 1048576.0, 2, False) + ' MB'
  Else If D >= 1024.0 Then SizeHuman := FixStr(D / 1024.0, 2, False) + ' KB'
  Else SizeHuman := NumStr(D) + ' B';
End;

Function DriveSize(Drv : LongInt; Var Free_ : Double) : Double;
Var F, S : Double;
Begin
  F := DiskFree(Drv);
  S := DiskSize(Drv);
  If F < 0 Then F := 0;
  If S < 0 Then S := 0;
  Free_ := F;
  DriveSize := S;
End;

Procedure DoGetPSDrive(Const B : TVal; Var Out : TList);
Var M, K : LongInt; R : TVal; Fr, Sz : Double; Nm, PrvF : AnsiString; Pats : TStrArr; NP, J : LongInt; Hit : Boolean;

  Procedure Prov(Const N, P, Root : AnsiString);
  Var X : TVal; Q : LongInt; H : Boolean;
  Begin
    If (PrvF <> '') And Not WildMatch(PrvF, P, False) Then Exit;
    H := NP = 0;
    For Q := 0 To NP - 1 Do If WildMatch(Pats[Q], N, False) Then H := True;
    If Not H Then Exit;
    X := VObjNew('System.Management.Automation.PSDriveInfo');
    HSet(X.O, 'Name', VStr(N));
    HSet(X.O, 'UsedGB', NullV);
    HSet(X.O, 'FreeGB', NullV);
    HSet(X.O, 'Provider', VStr(P));
    HSet(X.O, 'Root', VStr(Root));
    HSet(X.O, 'CurrentLocation', VStr(''));
    HSet(X.O, '_Table', VStr('Name;Used (GB)=UsedGB;Free (GB)=FreeGB;Provider;Root;CurrentLocation'));
    ListAdd(Out, X);
  End;

Begin
  NP := BStrs(B, 'Name', Pats);
  PrvF := BStr(B, 'PSProvider');
  If (PrvF <> '') And Not WildMatch(PrvF, 'FileSystem', False) Then NP := -1;
{$IFDEF OS2PC}
  M := PlatDrives;
  If NP < 0 Then M := 0;
  For K := 2 To 25 Do
    If (M And (1 Shl K)) <> 0 Then
    Begin
      Nm := Chr(65 + K);
      Hit := NP = 0;
      For J := 0 To NP - 1 Do If WildMatch(Pats[J], Nm, False) Then Hit := True;
      If Not Hit Then Continue;
      Sz := DriveSize(K + 1, Fr);
      R := VObjNew('System.Management.Automation.PSDriveInfo');
      HSet(R.O, 'Name', VStr(Nm));
      HSet(R.O, 'UsedGB', VNum(RoundAway((Sz - Fr) / 1073741824.0 * 100) / 100));
      HSet(R.O, 'FreeGB', VNum(RoundAway(Fr / 1073741824.0 * 100) / 100));
      HSet(R.O, 'Used', VNumI(Sz - Fr));
      HSet(R.O, 'Free', VNumI(Fr));
      HSet(R.O, 'Provider', VStr('FileSystem'));
      HSet(R.O, 'Root', VStr(Nm + ':\'));
      If UpCase(CurDirP[1]) = Nm[1] Then HSet(R.O, 'CurrentLocation', VStr(Copy(CurDirP, 4, Length(CurDirP))))
      Else HSet(R.O, 'CurrentLocation', VStr(''));
      HSet(R.O, '_Table', VStr('Name;Used (GB)=UsedGB;Free (GB)=FreeGB;Provider;Root;CurrentLocation'));
      ListAdd(Out, R);
    End;
{$ELSE}
  M := 0;
  Sz := DriveSize(0, Fr);
  Hit := NP = 0;
  If NP < 0 Then
  Begin
    Hit := False;
    NP := 0;
  End;
  For J := 0 To NP - 1 Do If WildMatch(Pats[J], '/', False) Then Hit := True;
  If Hit Then
  Begin
    R := VObjNew('System.Management.Automation.PSDriveInfo');
    HSet(R.O, 'Name', VStr('/'));
    HSet(R.O, 'UsedGB', VNum(RoundAway((Sz - Fr) / 1073741824.0 * 100) / 100));
    HSet(R.O, 'FreeGB', VNum(RoundAway(Fr / 1073741824.0 * 100) / 100));
    HSet(R.O, 'Provider', VStr('FileSystem'));
    HSet(R.O, 'Root', VStr('/'));
    HSet(R.O, 'CurrentLocation', VStr(CurDirP));
    HSet(R.O, '_Table', VStr('Name;Used (GB)=UsedGB;Free (GB)=FreeGB;Provider;Root;CurrentLocation'));
    ListAdd(Out, R);
  End;
  If M = 0 Then ;
{$ENDIF}
  Prov('Alias', 'Alias', '');
  Prov('Env', 'Environment', '');
  Prov('Function', 'Function', '');
  Prov('Variable', 'Variable', '');
End;

Function DriveTypeOf(K : LongInt) : AnsiString;
Begin
  If K < 2 Then DriveTypeOf := 'Removable'
  Else DriveTypeOf := 'Fixed';
End;

Function VolLabel(K : LongInt) : AnsiString;
Var SR : SearchRec; R : AnsiString;
Begin
  R := '';
  FindFirst(Chr(65 + K) + ':\*.*', VolumeID, SR);
  If (DosError = 0) And ((SR.Attr And VolumeID) <> 0) Then R := ReplaceAll(SR.Name, '.', '', False);
  FindClose(SR);
  VolLabel := R;
End;

Procedure DoGetVolume(Const B : TVal; Var Out : TList);
Var M, K : LongInt; R : TVal; Fr, Sz : Double; Want : AnsiString;
Begin
  Want := UpStr(BStr(B, 'DriveLetter'));
{$IFDEF OS2PC}
  M := PlatDrives;
{$ELSE}
  M := 4;
{$ENDIF}
  For K := 2 To 25 Do
    If (M And (1 Shl K)) <> 0 Then
    Begin
      If (Want <> '') And (Want[1] <> Chr(65 + K)) Then Continue;
{$IFDEF OS2PC}
      Sz := DriveSize(K + 1, Fr);
{$ELSE}
      Sz := DriveSize(0, Fr);
{$ENDIF}
      If Sz <= 0 Then Continue;
      R := VObjNew('Microsoft.Management.Infrastructure.CimInstance#MSFT_Volume');
      HSet(R.O, 'DriveLetter', VStr(Chr(65 + K)));
{$IFDEF OS2PC}
      HSet(R.O, 'FriendlyName', VStr(VolLabel(K)));
{$ELSE}
      HSet(R.O, 'FriendlyName', VStr(''));
{$ENDIF}
      HSet(R.O, 'FileSystemType', VStr(''));
      HSet(R.O, 'DriveType', VStr(DriveTypeOf(K)));
      HSet(R.O, 'HealthStatus', VStr('Healthy'));
      HSet(R.O, 'OperationalStatus', VStr('OK'));
      HSet(R.O, 'SizeRemainingH', VStr(SizeHuman(Fr)));
      HSet(R.O, 'SizeH', VStr(SizeHuman(Sz)));
      HSet(R.O, 'SizeRemaining', VNumI(Fr));
      HSet(R.O, 'Size', VNumI(Sz));
      HSet(R.O, '_Table', VStr('DriveLetter;FriendlyName;DriveType;HealthStatus;OperationalStatus;SizeRemaining=SizeRemainingH;Size=SizeH'));
      ListAdd(Out, R);
    End;
End;

Procedure DoGetDisk(Const B : TVal; Var Out : TList);
Var M, K : LongInt; R : TVal; Fr, Sz, Tot : Double; Parts : LongInt;
Begin
{$IFDEF OS2PC}
  M := PlatDrives;
{$ELSE}
  M := 4;
{$ENDIF}
  Tot := 0;
  Parts := 0;
  For K := 2 To 25 Do
    If (M And (1 Shl K)) <> 0 Then
    Begin
{$IFDEF OS2PC}
      Sz := DriveSize(K + 1, Fr);
{$ELSE}
      Sz := DriveSize(0, Fr);
{$ENDIF}
      If Sz > 0 Then
      Begin
        Tot := Tot + Sz;
        Inc(Parts);
      End;
    End;
  If BHas(B, 'Number') And (BInt(B, 'Number', 0) <> 0) Then Exit;
  R := VObjNew('Microsoft.Management.Infrastructure.CimInstance#MSFT_Disk');
  HSet(R.O, 'Number', VInt(0));
  HSet(R.O, 'FriendlyName', VStr('Disque OS2-Zero'));
  HSet(R.O, 'SerialNumber', VStr(''));
  HSet(R.O, 'HealthStatus', VStr('Healthy'));
  HSet(R.O, 'OperationalStatus', VStr('Online'));
  HSet(R.O, 'TotalSizeH', VStr(SizeHuman(Tot)));
  HSet(R.O, 'Size', VNumI(Tot));
  HSet(R.O, 'NumberOfPartitions', VInt(Parts));
  HSet(R.O, 'PartitionStyle', VStr('MBR'));
  HSet(R.O, '_Table', VStr('Number;Friendly Name=FriendlyName;Serial Number=SerialNumber;HealthStatus;OperationalStatus;Total Size=TotalSizeH;Partition Style=PartitionStyle'));
  ListAdd(Out, R);
  If Fr = 0 Then ;
End;

{ ==================================================================== }
{ Partie 12 - Conversions : JSON, CSV, HTML, Select-String, Format-Hex }
{ ==================================================================== }

{ ---------- JSON : ecriture ---------- }

Function JsonStr(Const S : AnsiString) : AnsiString;
Var R : AnsiString; K : LongInt; C : Char;
Begin
  R := '"';
  For K := 1 To Length(S) Do
  Begin
    C := S[K];
    Case C Of
      '"' : R := R + '\"';
      '\' : R := R + '\\';
      #8 : R := R + '\b';
      #9 : R := R + '\t';
      #10 : R := R + '\n';
      #12 : R := R + '\f';
      #13 : R := R + '\r';
    Else
      If Ord(C) < 32 Then R := R + '\u' + LowStr(HexStr(Ord(C), 4))
      Else R := R + C;
    End;
  End;
  JsonStr := R + '"';
End;

Function JsonNum(Const V : TVal) : AnsiString;
Begin
  If V.K = vkInt Then JsonNum := IStr(V.I)
  Else If IsNaN(V.D) Or IsInf(V.D) Then JsonNum := '"' + NumStr(V.D) + '"'
  Else JsonNum := NumStr(V.D);
End;

Function JsonOf(Const V : TVal; Depth, MaxDepth, Ind : LongInt; Compress : Boolean) : AnsiString;
Var R, Pad, Pad2, Sep, Nl : AnsiString; K, Cnt : LongInt; X : TVal;
Begin
  If Compress Then
  Begin
    Pad := ''; Pad2 := ''; Nl := ''; Sep := ':';
  End
  Else
  Begin
    Pad := Spaces(Ind * 2); Pad2 := Spaces(Ind * 2 + 2); Nl := #10; Sep := ': ';
  End;
  Case V.K Of
    vkNull : JsonOf := 'null';
    vkBool : If V.I <> 0 Then JsonOf := 'true' Else JsonOf := 'false';
    vkInt, vkNum : JsonOf := JsonNum(V);
    vkStr : JsonOf := JsonStr(V.S);
    vkDate : JsonOf := '"' + DateFmt(V.D, 'yyyy''-''MM''-''dd''T''HH'':''mm'':''ss') + '"';
    vkSpan : JsonOf := JsonOf(SpanObj(V), Depth, MaxDepth, Ind, Compress);
    vkSB : JsonOf := JsonStr(V.O^.Data);
    vkType : JsonOf := JsonStr(FullTypeName(V.S));
    vkArr :
      Begin
        If Depth > MaxDepth Then
        Begin
          JsonOf := JsonStr(ToStr(V));
          Exit;
        End;
        If V.O^.N = 0 Then
        Begin
          JsonOf := '[]';
          Exit;
        End;
        R := '[' + Nl;
        For K := 0 To V.O^.N - 1 Do
        Begin
          R := R + Pad2 + JsonOf(V.O^.Items[K], Depth + 1, MaxDepth, Ind + 1, Compress);
          If K < V.O^.N - 1 Then R := R + ',';
          R := R + Nl;
        End;
        JsonOf := R + Pad + ']';
      End;
    vkHash, vkObj :
      Begin
        If (V.K = vkObj) And (((V.O^.Flags And ofAsString) <> 0) Or (V.O^.TypeName = tnFile) And False) Then
        Begin
          JsonOf := JsonStr(ToStr(V));
          Exit;
        End;
        If Depth > MaxDepth Then
        Begin
          If V.K = vkHash Then JsonOf := JsonStr('System.Collections.Hashtable')
          Else JsonOf := JsonStr(ToStr(V));
          Exit;
        End;
        Cnt := 0;
        R := '{' + Nl;
        For K := 0 To V.O^.N - 1 Do
        Begin
          If (V.K = vkObj) And (Copy(V.O^.Keys[K], 1, 1) = '_') Then Continue;
          X := V.O^.Items[K];
          If Cnt > 0 Then R := R + ',' + Nl;
          R := R + Pad2 + JsonStr(V.O^.Keys[K]) + Sep + JsonOf(X, Depth + 1, MaxDepth, Ind + 1, Compress);
          Inc(Cnt);
        End;
        If Cnt = 0 Then JsonOf := '{}'
        Else JsonOf := R + Nl + Pad + '}';
      End;
  Else
    JsonOf := JsonStr(ToStr(V));
  End;
End;

Procedure DoToJson(Const B : TVal; Var Inp : TList; Var Out : TList);
Var D : LongInt; V : TVal; L : TList; K : LongInt; Cmp : Boolean;
Begin
  D := BInt(B, 'Depth', 2);
  Cmp := BSw(B, 'Compress');
  If BSw(B, 'AsArray') Or (Inp.N > 1) Then
  Begin
    V := VArrNew;
    For K := 0 To Inp.N - 1 Do ArrAdd(V.O, Inp.A[K]);
    If (Inp.N = 1) And (Inp.A[0].K = vkArr) Then V := Inp.A[0];
  End
  Else If Inp.N = 1 Then V := Inp.A[0]
  Else Exit;
  ListInit(L);
  ListAdd(Out, VStr(JsonOf(V, 0, D, 0, Cmp)));
End;

{ ---------- JSON : lecture ---------- }

Var
  JS : AnsiString;
  JP : LongInt;
  JHash : Boolean;

Procedure JsonErr(Const Msg : AnsiString);
Begin
  ThrowFull('Impossible de convertir le texte JSON : ' + Msg + ' (position ' + IStr(JP) + ').', 'ArgumentException',
    'System.ArgumentException,ZeroPowerSheller.Commands.ConvertFromJsonCommand', 'NotSpecified');
End;

Procedure JSkip;
Begin
  While (JP <= Length(JS)) And (JS[JP] In [' ', #9, #10, #13]) Do Inc(JP);
  { commentaires // et /* */ }
  If (JP < Length(JS)) And (JS[JP] = '/') And (JS[JP + 1] = '/') Then
  Begin
    While (JP <= Length(JS)) And (JS[JP] <> #10) Do Inc(JP);
    JSkip;
  End
  Else If (JP < Length(JS)) And (JS[JP] = '/') And (JS[JP + 1] = '*') Then
  Begin
    Inc(JP, 2);
    While (JP < Length(JS)) And Not ((JS[JP] = '*') And (JS[JP + 1] = '/')) Do Inc(JP);
    Inc(JP, 2);
    JSkip;
  End;
End;

Function JParseStr : AnsiString;
Var R : AnsiString; C : Char; U, K : LongInt;
Begin
  Inc(JP);
  R := '';
  While True Do
  Begin
    If JP > Length(JS) Then JsonErr('cha'#140'ne non termin'#130'e');
    C := JS[JP];
    If C = '"' Then Break;
    If C = '\' Then
    Begin
      Inc(JP);
      If JP > Length(JS) Then JsonErr('cha'#140'ne non termin'#130'e');
      C := JS[JP];
      Case C Of
        'n' : R := R + #10;
        'r' : R := R + #13;
        't' : R := R + #9;
        'b' : R := R + #8;
        'f' : R := R + #12;
        'u' :
          Begin
            U := 0;
            For K := 1 To 4 Do
            Begin
              Inc(JP);
              If JP <= Length(JS) Then U := U * 16 + HexVal(JS[JP]);
            End;
            R := R + UniToCp850(U);
          End;
      Else
        R := R + C;
      End;
    End
    Else R := R + C;
    Inc(JP);
  End;
  Inc(JP);
  JParseStr := R;
End;

Function JLooksDate(Const S : AnsiString) : Boolean;
Begin
  JLooksDate := (Length(S) >= 19) And IsDigit(S[1]) And IsDigit(S[4]) And (S[5] = '-') And (S[8] = '-') And
    (S[11] = 'T') And (S[14] = ':') And (S[17] = ':');
End;

Function JParseValue : TVal;
Var R, X : TVal; S, Key : AnsiString; A, IV : LongInt; D : Double; IsI : Boolean; T : Double;
Begin
  JSkip;
  If JP > Length(JS) Then JsonErr('fin de texte inattendue');
  Case JS[JP] Of
    '{' :
      Begin
        Inc(JP);
        If JHash Then
        Begin
          R := VHashNew;
          R.O^.Flags := ofOrdered;
        End
        Else R := NewPSObj;
        JSkip;
        If (JP <= Length(JS)) And (JS[JP] = '}') Then
        Begin
          Inc(JP);
          JParseValue := R;
          Exit;
        End;
        While True Do
        Begin
          JSkip;
          If (JP > Length(JS)) Or (JS[JP] <> '"') Then JsonErr('nom de propri'#130't'#130' attendu');
          Key := JParseStr;
          JSkip;
          If (JP > Length(JS)) Or (JS[JP] <> ':') Then JsonErr('":" attendu');
          Inc(JP);
          X := JParseValue();
          HSet(R.O, Key, X);
          JSkip;
          If (JP <= Length(JS)) And (JS[JP] = ',') Then
          Begin
            Inc(JP);
            Continue;
          End;
          If (JP <= Length(JS)) And (JS[JP] = '}') Then
          Begin
            Inc(JP);
            Break;
          End;
          JsonErr('"," ou "}" attendu');
        End;
        JParseValue := R;
      End;
    '[' :
      Begin
        Inc(JP);
        R := VArrNew;
        JSkip;
        If (JP <= Length(JS)) And (JS[JP] = ']') Then
        Begin
          Inc(JP);
          JParseValue := R;
          Exit;
        End;
        While True Do
        Begin
          ArrAdd(R.O, JParseValue());
          JSkip;
          If (JP <= Length(JS)) And (JS[JP] = ',') Then
          Begin
            Inc(JP);
            Continue;
          End;
          If (JP <= Length(JS)) And (JS[JP] = ']') Then
          Begin
            Inc(JP);
            Break;
          End;
          JsonErr('"," ou "]" attendu');
        End;
        JParseValue := R;
      End;
    '"' :
      Begin
        S := JParseStr;
        If JLooksDate(S) And ParseDate(Copy(S, 1, 19), T) Then JParseValue := VDate(T)
        Else JParseValue := VStr(S);
      End;
  Else
    A := JP;
    While (JP <= Length(JS)) And (JS[JP] In ['0'..'9', 'a'..'z', 'A'..'Z', '.', '-', '+']) Do Inc(JP);
    S := Copy(JS, A, JP - A);
    If S = 'true' Then JParseValue := VBool(True)
    Else If S = 'false' Then JParseValue := VBool(False)
    Else If S = 'null' Then JParseValue := NullV
    Else If (S <> '') And ParseNum(S, IsI, IV, D) Then
    Begin
      If IsI Then JParseValue := VInt(IV)
      Else JParseValue := VNum(D);
    End
    Else
    Begin
      If S = '' Then S := JS[JP];
      JsonErr('caract'#138're inattendu ' + #174 + ' ' + S + ' ' + #175);
    End;
  End;
End;

Function JsonParse(Const S : AnsiString; AsHash : Boolean) : TVal;
Var R : TVal;
Begin
  JS := S;
  JP := 1;
  JHash := AsHash;
  R := JParseValue;
  JSkip;
  If JP <= Length(JS) Then JsonErr('texte en trop apr'#138's la valeur');
  JsonParse := R;
End;

Procedure DoFromJson(Const B : TVal; Var Inp : TList; Var Out : TList);
Var S : AnsiString; K : LongInt; V : TVal; L : TList;
Begin
  InpFlat(Inp, L);
  S := '';
  For K := 0 To L.N - 1 Do
  Begin
    If K > 0 Then S := S + #10;
    S := S + ToStr(L.A[K]);
  End;
  If TrimS(S) = '' Then Exit;
  V := JsonParse(S, BSw(B, 'AsHashtable'));
  If (V.K = vkArr) And Not BSw(B, 'NoEnumerate') Then
  Begin
    For K := 0 To V.O^.N - 1 Do ListAdd(Out, V.O^.Items[K]);
  End
  Else ListAdd(Out, V);
End;

Procedure DoTestJson(Const B : TVal; Var Inp : TList; Var Out : TList);
Var S : AnsiString; Ok : Boolean; ES : TExcSave; K : LongInt;
Begin
  If BHas(B, 'Json') Then S := BStr(B, 'Json')
  Else
  Begin
    S := '';
    For K := 0 To Inp.N - 1 Do S := S + ToStr(Inp.A[K]) + #10;
  End;
  Ok := True;
  SaveExc(ES);
  Try
    JsonParse(S, True);
  Except
    Ok := False;
    If ExcStop Then RaiseNow;
  End;
  RestoreExc(ES);
  If Not Ok Then
    WriteErr('Impossible d''analyser le texte JSON d''entr'#130'e.', 'ArgumentException', 'InvalidJson', 'InvalidArgument', VStr(S));
  ListAdd(Out, VBool(Ok));
End;

{ ---------- CSV ---------- }

Function CsvQuote(Const S, Mode : AnsiString; Delim : Char) : AnsiString;
Var Need : Boolean;
Begin
  If SameText(Mode, 'Never') Then CsvQuote := S
  Else If SameText(Mode, 'AsNeeded') Then
  Begin
    Need := (Pos(Delim, S) > 0) Or (Pos('"', S) > 0) Or (Pos(#10, S) > 0) Or (Pos(#13, S) > 0);
    If Need Then CsvQuote := '"' + ReplaceAll(S, '"', '""', False) + '"' Else CsvQuote := S;
  End
  Else CsvQuote := '"' + ReplaceAll(S, '"', '""', False) + '"';
End;

Function CsvDelim(Const B : TVal) : Char;
Var S : AnsiString;
Begin
  S := BStr(B, 'Delimiter');
  If BSw(B, 'UseCulture') Then CsvDelim := ';'
  Else If S <> '' Then CsvDelim := S[1]
  Else CsvDelim := ',';
End;

Function CsvCellText(Const V : TVal) : AnsiString;
Begin
  Case V.K Of
    vkNull : CsvCellText := '';
    vkArr : CsvCellText := 'System.Object[]';
    vkHash : CsvCellText := 'System.Collections.Hashtable';
    vkDate : CsvCellText := DateFmt(V.D, 'G');
  Else
    CsvCellText := ToStr(V);
  End;
End;

Procedure CsvLines(Const B : TVal; Var L : TList; Var Lines : TList; WithHeader : Boolean);
Var Names : TStrArr; NN, K, J : LongInt; D : Char; S, Mode : AnsiString; V : TVal;
Begin
  If L.N = 0 Then Exit;
  D := CsvDelim(B);
  Mode := BStr(B, 'UseQuotes');
  V := L.A[0];
  If V.K = vkHash Then
  Begin
    NN := V.O^.N;
    SetLength(Names, NN + 1);
    For K := 0 To NN - 1 Do Names[K] := V.O^.Keys[K];
  End
  Else If V.K = vkObj Then PropNames(V, Names, NN)
  Else If V.K = vkStr Then
  Begin
    NN := 1;
    SetLength(Names, 1);
    Names[0] := 'Length';
  End
  Else NN := 0;
  If BSw(B, 'IncludeTypeInformation') Then ListAdd(Lines, VStr('#TYPE ' + TypeNameOf(V)));
  If WithHeader And Not BSw(B, 'NoHeader') Then
  Begin
    S := '';
    For K := 0 To NN - 1 Do
    Begin
      If K > 0 Then S := S + D;
      S := S + CsvQuote(Names[K], Mode, D);
    End;
    ListAdd(Lines, VStr(S));
  End;
  For J := 0 To L.N - 1 Do
  Begin
    S := '';
    For K := 0 To NN - 1 Do
    Begin
      If K > 0 Then S := S + D;
      S := S + CsvQuote(CsvCellText(GetMember(L.A[J], Names[K])), Mode, D);
    End;
    ListAdd(Lines, VStr(S));
  End;
End;

Procedure DoToCsv(Const B : TVal; Var Inp : TList; Var Out : TList);
Var L : TList;
Begin
  InpFlat(Inp, L);
  CsvLines(B, L, Out, True);
End;

Procedure DoExportCsv(Const B : TVal; Var Inp : TList);
Var L, Lines : TList; S, P : AnsiString; K : LongInt; App : Boolean;
Begin
  InpFlat(Inp, L);
  ListInit(Lines);
  P := FullPathOf(BStr(B, 'Path'));
  App := BSw(B, 'Append') And FileExistsP(P);
  CsvLines(B, L, Lines, Not App);
  S := '';
  For K := 0 To Lines.N - 1 Do S := S + ToStr(Lines.A[K]) + #10;
  If Not WriteFileStr(P, EncodeOut(S, BStr(B, 'Encoding')), App) Then
    WriteErr('Impossible d'''#130'crire dans le fichier ' + #174 + ' ' + P + ' ' + #175 + ' : ' + SysErrText(FileErr) + '.',
      'IOException', 'FileOpenFailure', 'OpenError', VStr(P));
End;

{ decoupe une ligne CSV (guillemets) }
Procedure CsvSplit(Const S : AnsiString; D : Char; Var F : TStrArr; Var N : LongInt);
Var K : LongInt; Cur : AnsiString; InQ : Boolean;
Begin
  N := 0;
  SetLength(F, 8);
  Cur := '';
  InQ := False;
  K := 1;
  While K <= Length(S) Do
  Begin
    If InQ Then
    Begin
      If S[K] = '"' Then
      Begin
        If (K < Length(S)) And (S[K + 1] = '"') Then
        Begin
          Cur := Cur + '"';
          Inc(K);
        End
        Else InQ := False;
      End
      Else Cur := Cur + S[K];
    End
    Else If S[K] = '"' Then InQ := True
    Else If S[K] = D Then
    Begin
      If N >= Length(F) Then SetLength(F, N * 2);
      F[N] := Cur;
      Inc(N);
      Cur := '';
    End
    Else Cur := Cur + S[K];
    Inc(K);
  End;
  If N >= Length(F) Then SetLength(F, N * 2 + 1);
  F[N] := Cur;
  Inc(N);
End;

Procedure CsvParse(Const B : TVal; Var Lines : TStrArr; NL : LongInt; Var Out : TList);
Var D : Char; Hdr, F : TStrArr; NH, NF, K, J, Start : LongInt; R : TVal; Line : AnsiString;
Begin
  D := CsvDelim(B);
  Start := 0;
  NH := BStrs(B, 'Header', Hdr);
  K := 0;
  While K < NL Do
  Begin
    Line := Lines[K];
    Inc(K);
    { ligne entre guillemets sur plusieurs lignes }
    While (K < NL) And Odd(Length(Line) - Length(ReplaceAll(Line, '"', '', False))) Do
    Begin
      Line := Line + #10 + Lines[K];
      Inc(K);
    End;
    If TrimS(Line) = '' Then Continue;
    If Copy(Line, 1, 5) = '#TYPE' Then Continue;
    If NH = 0 Then
    Begin
      CsvSplit(Line, D, Hdr, NH);
      For J := 0 To NH - 1 Do If Hdr[J] = '' Then Hdr[J] := 'H' + IStr(J + 1);
      Continue;
    End;
    CsvSplit(Line, D, F, NF);
    R := NewPSObj;
    For J := 0 To NH - 1 Do
      If J < NF Then HSet(R.O, Hdr[J], VStr(F[J])) Else HSet(R.O, Hdr[J], NullV);
    ListAdd(Out, R);
  End;
  If Start = 0 Then ;
End;

Procedure DoFromCsv(Const B : TVal; Var Inp : TList; Var Out : TList);
Var L : TList; Lines, Sub : TStrArr; NL, K, J : LongInt;
Begin
  InpFlat(Inp, L);
  SetLength(Lines, 0);
  NL := 0;
  For K := 0 To L.N - 1 Do
  Begin
    SplitLines(ToStr(L.A[K]), Sub);
    For J := 0 To Length(Sub) - 1 Do
    Begin
      SetLength(Lines, NL + 1);
      Lines[NL] := Sub[J];
      Inc(NL);
    End;
  End;
  CsvParse(B, Lines, NL, Out);
End;

Procedure DoImportCsv(Const B : TVal; Var Out : TList);
Var Paths, Lines : TStrArr; NP, K : LongInt; S : AnsiString; Ok : Boolean;
Begin
  If BHas(B, 'LiteralPath') Then NP := BStrs(B, 'LiteralPath', Paths) Else NP := BStrs(B, 'Path', Paths);
  For K := 0 To NP - 1 Do
  Begin
    S := ReadTextFile(FullPathOf(Paths[K]), BStr(B, 'Encoding'), Ok);
    If Not Ok Then
    Begin
      PathNotFound(FullPathOf(Paths[K]));
      Continue;
    End;
    SplitLines(S, Lines);
    CsvParse(B, Lines, Length(Lines), Out);
  End;
End;

{ ---------- HTML ---------- }

Procedure DoToHtml(Const B : TVal; Var Inp : TList; Var Out : TList);
Var L : TList; Cols : TColArr; NC, K, J : LongInt; S, Title : AnsiString; Props, V : TVal; AsList, Frag : Boolean;
    Css : TStrArr; NCss : LongInt;

  Procedure Add(Const T : AnsiString);
  Begin
    ListAdd(Out, VStr(T));
  End;

  Function Cell(Const X : TVal) : AnsiString;
  Begin
    Cell := HtmlEncode(CellText(X));
  End;

  Procedure AddStrs(Const Name : AnsiString);
  Var Q, NQ : LongInt; Ls : TStrArr;
  Begin
    NQ := BStrs(B, Name, Ls);
    For Q := 0 To NQ - 1 Do Add(Ls[Q]);
  End;

Begin
  InpFlat(Inp, L);
  Props := BGet(B, 'Property');
  AsList := SameText(BStr(B, 'As'), 'List');
  Frag := BSw(B, 'Fragment');
  Title := BStr(B, 'Title');
  If Title = '' Then Title := 'HTML TABLE';
  If Not Frag Then
  Begin
    Add('<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Strict//EN"  "http://www.w3.org/TR/xhtml1/DTD/xhtml1-strict.dtd">');
    Add('<html xmlns="http://www.w3.org/1999/xhtml">');
    Add('<head>');
    If BHas(B, 'Head') Then AddStrs('Head')
    Else
    Begin
      Add('<title>' + HtmlEncode(Title) + '</title>');
      NCss := BStrs(B, 'CssUri', Css);
      For K := 0 To NCss - 1 Do Add('<link rel="stylesheet" type="text/css" href="' + Css[K] + '" />');
    End;
    Add('</head><body>');
    AddStrs('Body');
  End;
  AddStrs('PreContent');
  If L.N > 0 Then
  Begin
    V := L.A[0];
    If Props.K <> vkNull Then ColsFromProps(Props, V, Cols, NC)
    Else If IsScalar(V) Then
    Begin
      SetLength(Cols, 1);
      FillChar(Cols[0], SizeOf(TCol), 0);
      Cols[0].Lbl := '*'; Cols[0].Prop := ''; Cols[0].Expr := NullV;
      NC := 1;
    End
    Else DefaultCols(V, Cols, NC);
    If AsList Then
    Begin
      For J := 0 To L.N - 1 Do
      Begin
        Add('<table>');
        For K := 0 To NC - 1 Do
          Add('<tr><td>' + HtmlEncode(Cols[K].Lbl) + ':</td><td>' + Cell(ColValue(Cols[K], L.A[J])) + '</td></tr>');
        Add('</table>');
      End;
    End
    Else
    Begin
      Add('<table>');
      S := '<colgroup>';
      For K := 0 To NC - 1 Do S := S + '<col/>';
      Add(S + '</colgroup>');
      S := '<tr>';
      For K := 0 To NC - 1 Do S := S + '<th>' + HtmlEncode(Cols[K].Lbl) + '</th>';
      Add(S + '</tr>');
      For J := 0 To L.N - 1 Do
      Begin
        S := '<tr>';
        For K := 0 To NC - 1 Do S := S + '<td>' + Cell(ColValue(Cols[K], L.A[J])) + '</td>';
        Add(S + '</tr>');
      End;
      Add('</table>');
    End;
  End;
  AddStrs('PostContent');
  If Not Frag Then Add('</body></html>');
End;

Procedure DoFromStringData(Const B : TVal; Var Inp : TList; Var Out : TList);
Var S, Ln, K0 : AnsiString; Lines : TStrArr; K, P : LongInt; H : TVal;
Begin
  If BHas(B, 'StringData') Then S := BStr(B, 'StringData')
  Else
  Begin
    S := '';
    For K := 0 To Inp.N - 1 Do S := S + ToStr(Inp.A[K]) + #10;
  End;
  H := VHashNew;
  SplitLines(S, Lines);
  For K := 0 To Length(Lines) - 1 Do
  Begin
    Ln := TrimS(Lines[K]);
    If (Ln = '') Or (Ln[1] = '#') Then Continue;
    P := Pos('=', Ln);
    If P = 0 Then
    Begin
      WriteErr('La ligne ' + #174 + ' ' + Ln + ' ' + #175 + ' n''est pas au format nom=valeur.', 'PSInvalidOperationException',
        'InvalidOperation', 'InvalidOperation', VStr(Ln));
      Continue;
    End;
    K0 := TrimS(Copy(Ln, 1, P - 1));
    HSet(H.O, K0, VStr(ReplaceAll(ReplaceAll(TrimS(Copy(Ln, P + 1, Length(Ln))), '\n', #10, False), '\t', #9, False)));
  End;
  ListAdd(Out, H);
End;

{ ---------- Select-String ---------- }

Procedure DoSelectString(Const B : TVal; Var Inp : TList; HasInput : Boolean; Var Out : TList);
Var Pats : TStrArr; NPat, K, J, Q, NP, N, Pre, Post, Lo, Hi, Z : LongInt; Paths, L : TStrArr;
    Rx : Array Of PRegex; CaseS, Simple, NotM, AllM, Quiet, ListOne, Raw, Found, AnyFound : Boolean;
    Ctx : TVal; Lines : TStrArr; S, Disp, Rel, Src : AnsiString; Ok : Boolean; Inc_ : TStrArr; NI : LongInt;
    Items : TList;

  Function LineMatches(Const Ln : AnsiString; Var M : TVal; Var Pat : AnsiString) : Boolean;
  Var P, St, F : LongInt; X : TVal;
  Begin
    LineMatches := False;
    M := VArrNew;
    For P := 0 To NPat - 1 Do
    Begin
      If Simple Then
      Begin
        If CaseS Then F := Pos(Pats[P], Ln) Else F := PosI(Pats[P], Ln);
        If F > 0 Then
        Begin
          X := VObjNew(tnMatch);
          HSet(X.O, 'Groups', VHashNew);
          HSet(X.O, 'Success', VBool(True));
          HSet(X.O, 'Index', VInt(F - 1));
          HSet(X.O, 'Length', VInt(Length(Pats[P])));
          HSet(X.O, 'Value', VStr(Copy(Ln, F, Length(Pats[P]))));
          ArrAdd(M.O, X);
          Pat := Pats[P];
          LineMatches := True;
          Exit;
        End;
      End
      Else
      Begin
        St := 1;
        While (St <= Length(Ln) + 1) And RxSearch(Rx[P], Ln, St) Do
        Begin
          ArrAdd(M.O, MatchObjOf(Rx[P], Ln));
          Pat := Pats[P];
          LineMatches := True;
          If Not AllM Then Exit;
          If RxCaps[1] > RxCaps[0] Then St := RxCaps[1] Else St := RxCaps[1] + 1;
        End;
        If LineMatches Then Exit;
      End;
    End;
  End;

  Procedure Emit(Const Ln : AnsiString; LineNo : LongInt; Const Path, RelP : AnsiString; Const M : TVal; Const Pat : AnsiString;
    Var All : TStrArr; NAll, Idx : LongInt);
  Var R, PreA, PostA, C : TVal; T, Pfx : AnsiString; Q2 : LongInt;
  Begin
    If Quiet Then Exit;
    If Raw Then
    Begin
      ListAdd(Out, VStr(Ln));
      Exit;
    End;
    R := VObjNew('ZeroPowerSheller.Commands.MatchInfo');
    R.O^.Flags := ofAsString;
    HSet(R.O, 'IgnoreCase', VBool(Not CaseS));
    HSet(R.O, 'LineNumber', VInt(LineNo));
    HSet(R.O, 'Line', VStr(Ln));
    HSet(R.O, 'Filename', VStr(LeafOf(Path)));
    HSet(R.O, 'Path', VStr(Path));
    HSet(R.O, 'Pattern', VStr(Pat));
    HSet(R.O, 'Matches', M);
    PreA := VArrNew;
    PostA := VArrNew;
    If (Pre > 0) Or (Post > 0) Then
    Begin
      For Q2 := Idx - Pre To Idx - 1 Do If (Q2 >= 0) Then ArrAdd(PreA.O, VStr(All[Q2]));
      For Q2 := Idx + 1 To Idx + Post Do If Q2 < NAll Then ArrAdd(PostA.O, VStr(All[Q2]));
    End;
    C := VObjNew('ZeroPowerSheller.Commands.MatchInfoContext');
    HSet(C.O, 'PreContext', PreA);
    HSet(C.O, 'PostContext', PostA);
    HSet(R.O, 'Context', C);
    If Path = 'InputStream' Then Pfx := '' Else Pfx := RelP + ':';
    T := '';
    If (Pre > 0) Or (Post > 0) Then
    Begin
      For Q2 := 0 To PreA.O^.N - 1 Do
      Begin
        If Pfx = '' Then T := T + '  ' + ToStr(PreA.O^.Items[Q2]) + #10
        Else T := T + '  ' + Pfx + IStr(LineNo - PreA.O^.N + Q2) + ':' + ToStr(PreA.O^.Items[Q2]) + #10;
      End;
      If Pfx = '' Then T := T + '> ' + Ln Else T := T + '> ' + Pfx + IStr(LineNo) + ':' + Ln;
      For Q2 := 0 To PostA.O^.N - 1 Do
      Begin
        If Pfx = '' Then T := T + #10'  ' + ToStr(PostA.O^.Items[Q2])
        Else T := T + #10'  ' + Pfx + IStr(LineNo + 1 + Q2) + ':' + ToStr(PostA.O^.Items[Q2]);
      End;
    End
    Else If Pfx = '' Then T := Ln
    Else T := Pfx + IStr(LineNo) + ':' + Ln;
    R.O^.Data := T;
    ListAdd(Out, R);
  End;

  Procedure ScanLines(Var Ls : TStrArr; NL : LongInt; Const Path, RelP : AnsiString);
  Var I : LongInt; M : TVal; Pat : AnsiString; Hit : Boolean;
  Begin
    For I := 0 To NL - 1 Do
    Begin
      Hit := LineMatches(Ls[I], M, Pat);
      If NotM Then
      Begin
        Hit := Not Hit;
        M := VArrNew;
        Pat := '';
      End;
      If Hit Then
      Begin
        AnyFound := True;
        Emit(Ls[I], I + 1, Path, RelP, M, Pat, Ls, NL, I);
        If ListOne Then Exit;
      End;
    End;
  End;

Begin
  NPat := BStrs(B, 'Pattern', Pats);
  CaseS := BSw(B, 'CaseSensitive');
  Simple := BSw(B, 'SimpleMatch');
  NotM := BSw(B, 'NotMatch');
  AllM := BSw(B, 'AllMatches');
  Quiet := BSw(B, 'Quiet');
  ListOne := BSw(B, 'List');
  Raw := BSw(B, 'Raw');
  Pre := 0; Post := 0;
  If BHas(B, 'Context') Then
  Begin
    Ctx := BGet(B, 'Context');
    If Ctx.K = vkArr Then
    Begin
      If Ctx.O^.N > 0 Then Pre := ToInt(Ctx.O^.Items[0]);
      If Ctx.O^.N > 1 Then Post := ToInt(Ctx.O^.Items[1]) Else Post := Pre;
    End
    Else
    Begin
      Pre := ToInt(Ctx);
      Post := Pre;
    End;
  End;
  SetLength(Rx, NPat + 1);
  If Not Simple Then
    For K := 0 To NPat - 1 Do Rx[K] := RxCompile(Pats[K], RxOptsFor(CaseS));
  AnyFound := False;
  NI := BStrs(B, 'Include', Inc_);
  NP := BStrs(B, 'Path', Paths);
  If BHas(B, 'LiteralPath') Then NP := BStrs(B, 'LiteralPath', Paths);
  If NP > 0 Then
  Begin
    For K := 0 To NP - 1 Do
    Begin
      ResolvePaths(Paths[K], L, N, BHas(B, 'LiteralPath'));
      If (N = 0) Or ((N = 1) And Not PathExists(L[0])) Then
      Begin
        PathNotFound(FullPathOf(Paths[K]));
        Continue;
      End;
      For J := 0 To N - 1 Do
      Begin
        If DirExistsP(L[J]) Then Continue;
        If NI > 0 Then
        Begin
          Found := False;
          For Q := 0 To NI - 1 Do If WildMatch(Inc_[Q], LeafOf(L[J]), False) Then Found := True;
          If Not Found Then Continue;
        End;
        S := ReadTextFile(L[J], BStr(B, 'Encoding'), Ok);
        If Not Ok Then
        Begin
          ReadErr(L[J]);
          Continue;
        End;
        SplitLines(S, Lines);
        Z := Length(Lines);
        If (Z > 0) And (Lines[Z - 1] = '') Then Dec(Z);
        Rel := RelName(CurDirP, L[J]);
        ScanLines(Lines, Z, L[J], Rel);
        CheckBreak;
      End;
    End;
  End
  Else
  Begin
    InpFlat(Inp, Items);
    For K := 0 To Items.N - 1 Do
    Begin
      If (Items.A[K].K = vkObj) And ((Items.A[K].O^.TypeName = tnFile)) Then
      Begin
        Src := ToStr(HGetV(Items.A[K].O, 'FullName'));
        S := ReadTextFile(Src, BStr(B, 'Encoding'), Ok);
        If Not Ok Then Continue;
        SplitLines(S, Lines);
        Z := Length(Lines);
        If (Z > 0) And (Lines[Z - 1] = '') Then Dec(Z);
        ScanLines(Lines, Z, Src, RelName(CurDirP, Src));
        Continue;
      End;
      SetLength(Lines, 1);
      If (Items.A[K].K = vkObj) And ((Items.A[K].O^.Flags And ofAsString) = 0) Then Lines[0] := ObjToString(Items.A[K])
      Else Lines[0] := ToStr(Items.A[K]);
      ScanLines(Lines, 1, 'InputStream', '');
    End;
  End;
  If Quiet Then ListAdd(Out, VBool(AnyFound));
  If (Lo = 0) And (Hi = 0) Then ;
  If Disp = '' Then ;
End;

{ ---------- Format-Hex ---------- }

Procedure HexDump(Const Data : AnsiString; Base : LongInt; Var Out : TList);
Var K, J, N : LongInt; Ln, Asc : AnsiString; C : Byte;
Begin
  ListAdd(Out, VStr(''));
  ListAdd(Out, VStr('           00 01 02 03 04 05 06 07 08 09 0A 0B 0C 0D 0E 0F'));
  ListAdd(Out, VStr(''));
  N := Length(Data);
  K := 0;
  While K < N Do
  Begin
    Ln := HexStr(Base + K, 8) + '   ';
    Asc := '';
    For J := 0 To 15 Do
    Begin
      If K + J < N Then
      Begin
        C := Ord(Data[K + J + 1]);
        Ln := Ln + HexStr(C, 2) + ' ';
        If (C >= 32) And (C < 127) Then Asc := Asc + Chr(C) Else Asc := Asc + '.';
      End
      Else Ln := Ln + '   ';
    End;
    ListAdd(Out, VStr(Ln + ' ' + Asc));
    Inc(K, 16);
    If (K And $FFF) = 0 Then CheckBreak;
  End;
  ListAdd(Out, VStr(''));
End;

Function ValBytes(Const V : TVal; Const Enc : AnsiString) : AnsiString;
Var R : AnsiString; K, X : LongInt;
Begin
  Case V.K Of
    vkInt :
      Begin
        X := V.I;
        ValBytes := ChrS(X And 255) + ChrS((X Shr 8) And 255) + ChrS((X Shr 16) And 255) + ChrS((X Shr 24) And 255);
      End;
    vkArr :
      Begin
        R := '';
        For K := 0 To V.O^.N - 1 Do
          If V.O^.Items[K].K = vkInt Then R := R + ChrS(V.O^.Items[K].I And 255)
          Else R := R + ValBytes(V.O^.Items[K], Enc);
        ValBytes := R;
      End;
  Else
    If Enc = '' Then ValBytes := ToStr(V) Else ValBytes := EncodeOut(ToStr(V), Enc);
  End;
End;

Procedure DoFormatHex(Const B : TVal; Var Inp : TList; Var Out : TList);
Var Paths, L : TStrArr; NP, N, K, J, Cnt, Off : LongInt; S : AnsiString; Ok : Boolean;
Begin
  Cnt := BInt(B, 'Count', -1);
  Off := BInt(B, 'Offset', 0);
  If BHas(B, 'LiteralPath') Then NP := BStrs(B, 'LiteralPath', Paths) Else NP := BStrs(B, 'Path', Paths);
  If NP > 0 Then
  Begin
    For K := 0 To NP - 1 Do
    Begin
      ResolvePaths(Paths[K], L, N, False);
      For J := 0 To N - 1 Do
      Begin
        S := ReadFileStr(L[J], Ok);
        If Not Ok Then
        Begin
          ReadErr(L[J]);
          Continue;
        End;
        S := Copy(S, Off + 1, Length(S));
        If (Cnt >= 0) And (Cnt < Length(S)) Then S := Copy(S, 1, Cnt);
        ListAdd(Out, VStr('   Chemin : ' + L[J]));
        HexDump(S, Off, Out);
      End;
    End;
    Exit;
  End;
  S := '';
  For K := 0 To Inp.N - 1 Do S := S + ValBytes(Inp.A[K], BStr(B, 'Encoding'));
  S := Copy(S, Off + 1, Length(S));
  If (Cnt >= 0) And (Cnt < Length(S)) Then S := Copy(S, 1, Cnt);
  HexDump(S, Off, Out);
End;

{ ---------- Join-String ---------- }

Procedure DoJoinString(Const B : TVal; Var Inp : TList; Var Out : TList);
Var L : TList; K : LongInt; R, S, Sep, Fmt : AnsiString; P, V : TVal;
Begin
  InpFlat(Inp, L);
  Sep := BStr(B, 'Separator');
  Fmt := BStr(B, 'FormatString');
  P := BGet(B, 'Property');
  R := '';
  For K := 0 To L.N - 1 Do
  Begin
    If P.K = vkSB Then V := SBInvokeItem(P, L.A[K], True)
    Else If P.K <> vkNull Then V := GetMember(L.A[K], ToStr(P))
    Else V := L.A[K];
    If Fmt <> '' Then
    Begin
      S := FormatValue(V, '');
      S := OpFormatV(VStr(Fmt), V).S;
    End
    Else S := ToStr(V);
    If BSw(B, 'SingleQuote') Then S := '''' + S + ''''
    Else If BSw(B, 'DoubleQuote') Then S := '"' + S + '"';
    If K > 0 Then R := R + Sep;
    R := R + S;
  End;
  ListAdd(Out, VStr(BStr(B, 'OutputPrefix') + R + BStr(B, 'OutputSuffix')));
End;

{ ==================================================================== }
{ Partie 13 - Hachages (MD5, SHA1, SHA256), archives ZIP (deflate)     }
{ ==================================================================== }

Type
  TLwArr = Array Of LongWord;

Function Rol(X : LongWord; N : LongInt) : LongWord;
Begin
  Rol := (X Shl N) Or (X Shr (32 - N));
End;

Function Ror(X : LongWord; N : LongInt) : LongWord;
Begin
  Ror := (X Shr N) Or (X Shl (32 - N));
End;

Function DblToLw(X : Double) : LongWord;
Begin
  If X >= 2147483648.0 Then DblToLw := LongWord(Trunc(X - 2147483648.0)) + LongWord($80000000)
  Else DblToLw := LongWord(Trunc(X));
End;

Function HexLw(X : LongWord) : AnsiString;
Const Hx : Array[0..15] Of Char = '0123456789ABCDEF';
Var R : AnsiString; K : LongInt;
Begin
  R := '';
  For K := 7 DownTo 0 Do R := R + Hx[(X Shr (K * 4)) And 15];
  HexLw := R;
End;

{ octets d'un mot (petit-boutiste) en hexadecimal }
Function HexLwLE(X : LongWord) : AnsiString;
Begin
  HexLwLE := Copy(HexLw(X), 7, 2) + Copy(HexLw(X), 5, 2) + Copy(HexLw(X), 3, 2) + Copy(HexLw(X), 1, 2);
End;

{ remplissage : message + 80h + zeros + longueur (64 bits) }
Function HashPad(Const S : AnsiString; BigEndian : Boolean) : AnsiString;
Var R : AnsiString; Bits : Double; K, N : LongInt; Hi, Lo : LongWord;
Begin
  R := S + #$80;
  While (Length(R) Mod 64) <> 56 Do R := R + #0;
  Bits := Length(S) * 8.0;
  Hi := DblToLw(FloorD(Bits / 4294967296.0));
  Lo := DblToLw(Bits - Hi * 4294967296.0);
  N := Length(R);
  SetLength(R, N + 8);
  For K := 0 To 3 Do
  Begin
    If BigEndian Then
    Begin
      R[N + 1 + K] := Chr((Hi Shr (24 - K * 8)) And 255);
      R[N + 5 + K] := Chr((Lo Shr (24 - K * 8)) And 255);
    End
    Else
    Begin
      R[N + 1 + K] := Chr((Lo Shr (K * 8)) And 255);
      R[N + 5 + K] := Chr((Hi Shr (K * 8)) And 255);
    End;
  End;
  HashPad := R;
End;

Function Md5Of(Const S : AnsiString) : AnsiString;
Const
  Sh : Array[0..63] Of Byte = (7, 12, 17, 22, 7, 12, 17, 22, 7, 12, 17, 22, 7, 12, 17, 22,
    5, 9, 14, 20, 5, 9, 14, 20, 5, 9, 14, 20, 5, 9, 14, 20,
    4, 11, 16, 23, 4, 11, 16, 23, 4, 11, 16, 23, 4, 11, 16, 23,
    6, 10, 15, 21, 6, 10, 15, 21, 6, 10, 15, 21, 6, 10, 15, 21);
Var M : AnsiString; T : Array[0..63] Of LongWord; W : Array[0..15] Of LongWord; A0, B0, C0, D0, A, B, C, D, F, Tmp : LongWord;
    I, J, G, Blk : LongInt; X : Double;
Begin
  For I := 0 To 63 Do
  Begin
    X := Abs(Sin(I + 1)) * 4294967296.0;
    T[I] := DblToLw(FloorD(X));
  End;
  A0 := $67452301; B0 := $EFCDAB89; C0 := $98BADCFE; D0 := $10325476;
  M := HashPad(S, False);
  Blk := 0;
  While Blk < Length(M) Do
  Begin
    For J := 0 To 15 Do
      W[J] := LongWord(Ord(M[Blk + J * 4 + 1])) Or (LongWord(Ord(M[Blk + J * 4 + 2])) Shl 8) Or
        (LongWord(Ord(M[Blk + J * 4 + 3])) Shl 16) Or (LongWord(Ord(M[Blk + J * 4 + 4])) Shl 24);
    A := A0; B := B0; C := C0; D := D0;
    For I := 0 To 63 Do
    Begin
      If I < 16 Then
      Begin
        F := (B And C) Or ((Not B) And D);
        G := I;
      End
      Else If I < 32 Then
      Begin
        F := (D And B) Or ((Not D) And C);
        G := (5 * I + 1) And 15;
      End
      Else If I < 48 Then
      Begin
        F := B Xor C Xor D;
        G := (3 * I + 5) And 15;
      End
      Else
      Begin
        F := C Xor (B Or (Not D));
        G := (7 * I) And 15;
      End;
      Tmp := D;
      D := C;
      C := B;
      B := B + Rol(A + F + T[I] + W[G], Sh[I]);
      A := Tmp;
    End;
    A0 := A0 + A; B0 := B0 + B; C0 := C0 + C; D0 := D0 + D;
    Inc(Blk, 64);
  End;
  Md5Of := HexLwLE(A0) + HexLwLE(B0) + HexLwLE(C0) + HexLwLE(D0);
End;

Function Sha1Of(Const S : AnsiString) : AnsiString;
Var M : AnsiString; W : Array[0..79] Of LongWord; H0, H1, H2, H3, H4, A, B, C, D, E, F, K, Tmp : LongWord;
    I, J, Blk : LongInt;
Begin
  H0 := $67452301; H1 := $EFCDAB89; H2 := $98BADCFE; H3 := $10325476; H4 := $C3D2E1F0;
  M := HashPad(S, True);
  Blk := 0;
  While Blk < Length(M) Do
  Begin
    For J := 0 To 15 Do
      W[J] := (LongWord(Ord(M[Blk + J * 4 + 1])) Shl 24) Or (LongWord(Ord(M[Blk + J * 4 + 2])) Shl 16) Or
        (LongWord(Ord(M[Blk + J * 4 + 3])) Shl 8) Or LongWord(Ord(M[Blk + J * 4 + 4]));
    For J := 16 To 79 Do W[J] := Rol(W[J - 3] Xor W[J - 8] Xor W[J - 14] Xor W[J - 16], 1);
    A := H0; B := H1; C := H2; D := H3; E := H4;
    For I := 0 To 79 Do
    Begin
      If I < 20 Then
      Begin
        F := (B And C) Or ((Not B) And D);
        K := $5A827999;
      End
      Else If I < 40 Then
      Begin
        F := B Xor C Xor D;
        K := $6ED9EBA1;
      End
      Else If I < 60 Then
      Begin
        F := (B And C) Or (B And D) Or (C And D);
        K := $8F1BBCDC;
      End
      Else
      Begin
        F := B Xor C Xor D;
        K := $CA62C1D6;
      End;
      Tmp := Rol(A, 5) + F + E + K + W[I];
      E := D;
      D := C;
      C := Rol(B, 30);
      B := A;
      A := Tmp;
    End;
    H0 := H0 + A; H1 := H1 + B; H2 := H2 + C; H3 := H3 + D; H4 := H4 + E;
    Inc(Blk, 64);
  End;
  Sha1Of := HexLw(H0) + HexLw(H1) + HexLw(H2) + HexLw(H3) + HexLw(H4);
End;

Const
  Sha256K : Array[0..63] Of LongWord = (
    $428a2f98, $71374491, $b5c0fbcf, $e9b5dba5, $3956c25b, $59f111f1, $923f82a4, $ab1c5ed5,
    $d807aa98, $12835b01, $243185be, $550c7dc3, $72be5d74, $80deb1fe, $9bdc06a7, $c19bf174,
    $e49b69c1, $efbe4786, $0fc19dc6, $240ca1cc, $2de92c6f, $4a7484aa, $5cb0a9dc, $76f988da,
    $983e5152, $a831c66d, $b00327c8, $bf597fc7, $c6e00bf3, $d5a79147, $06ca6351, $14292967,
    $27b70a85, $2e1b2138, $4d2c6dfc, $53380d13, $650a7354, $766a0abb, $81c2c92e, $92722c85,
    $a2bfe8a1, $a81a664b, $c24b8b70, $c76c51a3, $d192e819, $d6990624, $f40e3585, $106aa070,
    $19a4c116, $1e376c08, $2748774c, $34b0bcb5, $391c0cb3, $4ed8aa4a, $5b9cca4f, $682e6ff3,
    $748f82ee, $78a5636f, $84c87814, $8cc70208, $90befffa, $a4506ceb, $bef9a3f7, $c67178f2);

Function Sha256Of(Const S : AnsiString) : AnsiString;
Var M : AnsiString; W : Array[0..63] Of LongWord; H : Array[0..7] Of LongWord;
    A, B, C, D, E, F, G, Hh, S0, S1, Ch, Mj, T1, T2 : LongWord; I, J, Blk : LongInt; R : AnsiString;
Begin
  H[0] := $6a09e667; H[1] := $bb67ae85; H[2] := $3c6ef372; H[3] := $a54ff53a;
  H[4] := $510e527f; H[5] := $9b05688c; H[6] := $1f83d9ab; H[7] := $5be0cd19;
  M := HashPad(S, True);
  Blk := 0;
  While Blk < Length(M) Do
  Begin
    For J := 0 To 15 Do
      W[J] := (LongWord(Ord(M[Blk + J * 4 + 1])) Shl 24) Or (LongWord(Ord(M[Blk + J * 4 + 2])) Shl 16) Or
        (LongWord(Ord(M[Blk + J * 4 + 3])) Shl 8) Or LongWord(Ord(M[Blk + J * 4 + 4]));
    For J := 16 To 63 Do
    Begin
      S0 := Ror(W[J - 15], 7) Xor Ror(W[J - 15], 18) Xor (W[J - 15] Shr 3);
      S1 := Ror(W[J - 2], 17) Xor Ror(W[J - 2], 19) Xor (W[J - 2] Shr 10);
      W[J] := W[J - 16] + S0 + W[J - 7] + S1;
    End;
    A := H[0]; B := H[1]; C := H[2]; D := H[3]; E := H[4]; F := H[5]; G := H[6]; Hh := H[7];
    For I := 0 To 63 Do
    Begin
      S1 := Ror(E, 6) Xor Ror(E, 11) Xor Ror(E, 25);
      Ch := (E And F) Xor ((Not E) And G);
      T1 := Hh + S1 + Ch + Sha256K[I] + W[I];
      S0 := Ror(A, 2) Xor Ror(A, 13) Xor Ror(A, 22);
      Mj := (A And B) Xor (A And C) Xor (B And C);
      T2 := S0 + Mj;
      Hh := G; G := F; F := E; E := D + T1; D := C; C := B; B := A; A := T1 + T2;
    End;
    H[0] := H[0] + A; H[1] := H[1] + B; H[2] := H[2] + C; H[3] := H[3] + D;
    H[4] := H[4] + E; H[5] := H[5] + F; H[6] := H[6] + G; H[7] := H[7] + Hh;
    Inc(Blk, 64);
  End;
  R := '';
  For I := 0 To 7 Do R := R + HexLw(H[I]);
  Sha256Of := R;
End;

Function HashOf(Const Alg, S : AnsiString; Var Ok : Boolean) : AnsiString;
Var U : AnsiString;
Begin
  U := UpStr(Alg);
  Ok := True;
  If (U = 'SHA256') Or (U = '') Then HashOf := Sha256Of(S)
  Else If U = 'SHA1' Then HashOf := Sha1Of(S)
  Else If U = 'MD5' Then HashOf := Md5Of(S)
  Else
  Begin
    Ok := False;
    HashOf := '';
  End;
End;

Procedure DoGetFileHash(Const B : TVal; Var Inp : TList; Var Out : TList);
Var Paths, L : TStrArr; NP, N, K, J : LongInt; S, Alg, H : AnsiString; Ok : Boolean; R : TVal;
Begin
  Alg := UpStr(BStr(B, 'Algorithm'));
  If Alg = '' Then Alg := 'SHA256';
  If BHas(B, 'LiteralPath') Then NP := BStrs(B, 'LiteralPath', Paths) Else NP := BStrs(B, 'Path', Paths);
  If (NP = 0) And (Inp.N > 0) Then
    For K := 0 To Inp.N - 1 Do
      If (Inp.A[K].K = vkObj) And (HFind(Inp.A[K].O, 'FullName') >= 0) Then
      Begin
        SetLength(Paths, NP + 1);
        Paths[NP] := ToStr(HGetV(Inp.A[K].O, 'FullName'));
        Inc(NP);
      End;
  If BHas(B, 'InputStream') Then
  Begin
    S := ValBytes(BGet(B, 'InputStream'), '');
    H := HashOf(Alg, S, Ok);
    R := VObjNew('ZeroPowerSheller.Commands.FileHashInfo');
    HSet(R.O, 'Algorithm', VStr(Alg));
    HSet(R.O, 'Hash', VStr(H));
    HSet(R.O, 'Path', VStr(''));
    HSet(R.O, '_Table', VStr('Algorithm;Hash;Path'));
    ListAdd(Out, R);
    Exit;
  End;
  For K := 0 To NP - 1 Do
  Begin
    ResolvePaths(Paths[K], L, N, BHas(B, 'LiteralPath'));
    For J := 0 To N - 1 Do
    Begin
      If DirExistsP(L[J]) Then Continue;
      S := ReadFileStr(L[J], Ok);
      If Not Ok Then
      Begin
        ReadErr(L[J]);
        Continue;
      End;
      H := HashOf(Alg, S, Ok);
      If Not Ok Then
      Begin
        WriteErr('L''algorithme ' + #174 + ' ' + Alg + ' ' + #175 + ' n''est pas pris en charge (SHA256, SHA1, MD5).',
          'NotSupportedException', 'UnsupportedHashAlgorithm', 'InvalidArgument', VStr(Alg));
        Exit;
      End;
      R := VObjNew('ZeroPowerSheller.Commands.FileHashInfo');
      HSet(R.O, 'Algorithm', VStr(Alg));
      HSet(R.O, 'Hash', VStr(H));
      HSet(R.O, 'Path', VStr(L[J]));
      HSet(R.O, '_Table', VStr('Algorithm;Hash;Path'));
      ListAdd(Out, R);
    End;
  End;
End;

{ ---------- CRC32 ---------- }

Var
  CrcTab : Array[0..255] Of LongWord;
  CrcReady : Boolean;

Function Crc32Of(Const S : AnsiString) : LongWord;
Var C : LongWord; K, J : LongInt;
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
  Crc32Of := C Xor $FFFFFFFF;
End;

{ ---------- deflate (compression : Huffman fixe + LZ77) ---------- }

Const
  LenBase : Array[0..28] Of Word = (3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 15, 17, 19, 23, 27, 31, 35, 43, 51, 59, 67, 83,
    99, 115, 131, 163, 195, 227, 258);
  LenExtra : Array[0..28] Of Byte = (0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5, 0);
  DistBase : Array[0..29] Of Word = (1, 2, 3, 4, 5, 7, 9, 13, 17, 25, 33, 49, 65, 97, 129, 193, 257, 385, 513, 769,
    1025, 1537, 2049, 3073, 4097, 6145, 8193, 12289, 16385, 24577);
  DistExtra : Array[0..29] Of Byte = (0, 0, 0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7, 8, 8, 9, 9, 10, 10, 11, 11,
    12, 12, 13, 13);

Var
  DfOut : AnsiString;
  DfLen : LongInt;
  DfBits : LongWord;
  DfNBits : LongInt;

Procedure DfByte(B : LongInt);
Begin
  If DfLen >= Length(DfOut) Then SetLength(DfOut, DfLen * 2 + 1024);
  Inc(DfLen);
  DfOut[DfLen] := Chr(B And 255);
End;

Procedure DfPut(V : LongWord; N : LongInt);
Begin
  DfBits := DfBits Or (V Shl DfNBits);
  DfNBits := DfNBits + N;
  While DfNBits >= 8 Do
  Begin
    DfByte(DfBits And 255);
    DfBits := DfBits Shr 8;
    DfNBits := DfNBits - 8;
  End;
End;

{ code de Huffman (bits de poids fort d'abord) }
Procedure DfCode(Code, Len : LongInt);
Var R, K : LongInt;
Begin
  R := 0;
  For K := 1 To Len Do
  Begin
    R := (R Shl 1) Or (Code And 1);
    Code := Code Shr 1;
  End;
  DfPut(R, Len);
End;

Procedure DfLit(C : LongInt);
Begin
  If C < 144 Then DfCode($30 + C, 8)
  Else If C < 256 Then DfCode($190 + C - 144, 9)
  Else If C < 280 Then DfCode(C - 256, 7)
  Else DfCode($C0 + C - 280, 8);
End;

Procedure DfMatch(Len, Dist : LongInt);
Var K : LongInt;
Begin
  K := 28;
  While LenBase[K] > Len Do Dec(K);
  DfLit(257 + K);
  If LenExtra[K] > 0 Then DfPut(Len - LenBase[K], LenExtra[K]);
  K := 29;
  While DistBase[K] > Dist Do Dec(K);
  DfCode(K, 5);
  If DistExtra[K] > 0 Then DfPut(Dist - DistBase[K], DistExtra[K]);
End;

Function DeflateStr(Const S : AnsiString) : AnsiString;
Const HSize = 16384;
Var Head : Array Of LongInt; Prev : Array Of LongInt; N, I, H, Cand, Best, BestD, L, Chain, Lim : LongInt;

  Function HashAt(P : LongInt) : LongInt;
  Begin
    HashAt := ((Ord(S[P]) Shl 10) Xor (Ord(S[P + 1]) Shl 5) Xor Ord(S[P + 2])) And (HSize - 1);
  End;

  Procedure Insert(P : LongInt);
  Var Hh : LongInt;
  Begin
    If P + 2 > N Then Exit;
    Hh := HashAt(P);
    Prev[P] := Head[Hh];
    Head[Hh] := P;
  End;

Begin
  N := Length(S);
  DfOut := '';
  SetLength(DfOut, N Div 2 + 1024);
  DfLen := 0;
  DfBits := 0;
  DfNBits := 0;
  SetLength(Head, HSize);
  For I := 0 To HSize - 1 Do Head[I] := 0;
  SetLength(Prev, N + 2);
  DfPut(1, 1);
  DfPut(1, 2);
  I := 1;
  While I <= N Do
  Begin
    Best := 0; BestD := 0;
    If I + 2 <= N Then
    Begin
      H := HashAt(I);
      Cand := Head[H];
      Chain := 0;
      While (Cand > 0) And (I - Cand <= 32768) And (Chain < 48) Do
      Begin
        L := 0;
        Lim := N - I + 1;
        If Lim > 258 Then Lim := 258;
        While (L < Lim) And (S[Cand + L] = S[I + L]) Do Inc(L);
        If L > Best Then
        Begin
          Best := L;
          BestD := I - Cand;
          If L >= Lim Then Break;
        End;
        Cand := Prev[Cand];
        Inc(Chain);
      End;
    End;
    If Best >= 3 Then
    Begin
      DfMatch(Best, BestD);
      For L := 0 To Best - 1 Do Insert(I + L);
      I := I + Best;
    End
    Else
    Begin
      DfLit(Ord(S[I]));
      Insert(I);
      Inc(I);
    End;
  End;
  DfLit(256);
  If DfNBits > 0 Then DfPut(0, 8 - DfNBits);
  SetLength(DfOut, DfLen);
  DeflateStr := DfOut;
End;

{ ---------- inflate (decompression, d'apres l'algorithme de "puff") ---------- }

Type
  THuff = Record
    Count : Array[0..15] Of Word;
    Sym : Array[0..319] Of Word;
  End;

Var
  IfIn : AnsiString;
  IfPos : LongInt;
  IfBitBuf, IfBitCnt : LongInt;
  IfOut : AnsiString;
  IfLen : LongInt;
  IfErr : Boolean;

Function IfBits(Need : LongInt) : LongInt;
Var V : LongInt;
Begin
  V := IfBitBuf;
  While IfBitCnt < Need Do
  Begin
    If IfPos > Length(IfIn) Then
    Begin
      IfErr := True;
      IfBits := 0;
      Exit;
    End;
    V := V Or (Ord(IfIn[IfPos]) Shl IfBitCnt);
    Inc(IfPos);
    IfBitCnt := IfBitCnt + 8;
  End;
  IfBitBuf := V Shr Need;
  IfBitCnt := IfBitCnt - Need;
  IfBits := V And ((1 Shl Need) - 1);
End;

Procedure IfPutByte(C : Char);
Begin
  If IfLen >= Length(IfOut) Then SetLength(IfOut, IfLen * 2 + 4096);
  Inc(IfLen);
  IfOut[IfLen] := C;
End;

Function IfDecode(Var H : THuff) : LongInt;
Var Code, First, Count, Index, Len : LongInt;
Begin
  Code := 0; First := 0; Index := 0;
  For Len := 1 To 15 Do
  Begin
    Code := Code Or IfBits(1);
    If IfErr Then Begin IfDecode := -1; Exit; End;
    Count := H.Count[Len];
    If Code - Count < First Then
    Begin
      IfDecode := H.Sym[Index + (Code - First)];
      Exit;
    End;
    Index := Index + Count;
    First := (First + Count) Shl 1;
    Code := Code Shl 1;
  End;
  IfErr := True;
  IfDecode := -1;
End;

Procedure IfBuild(Var H : THuff; Const Lens : Array Of Word; N : LongInt);
Var Offs : Array[0..15] Of Word; K, Len : LongInt;
Begin
  For K := 0 To 15 Do H.Count[K] := 0;
  For K := 0 To N - 1 Do Inc(H.Count[Lens[K]]);
  Offs[1] := 0;
  For Len := 1 To 14 Do Offs[Len + 1] := Offs[Len] + H.Count[Len];
  For K := 0 To N - 1 Do
    If Lens[K] <> 0 Then
    Begin
      H.Sym[Offs[Lens[K]]] := K;
      Inc(Offs[Lens[K]]);
    End;
End;

Procedure IfCodes(Var LenC, DistC : THuff);
Var Sym, Len, Dist, K : LongInt;
Begin
  Repeat
    Sym := IfDecode(LenC);
    If IfErr Or (Sym < 0) Then Exit;
    If Sym < 256 Then IfPutByte(Chr(Sym))
    Else If Sym > 256 Then
    Begin
      Sym := Sym - 257;
      If Sym >= 29 Then Begin IfErr := True; Exit; End;
      Len := LenBase[Sym] + IfBits(LenExtra[Sym]);
      Sym := IfDecode(DistC);
      If IfErr Or (Sym < 0) Or (Sym >= 30) Then Begin IfErr := True; Exit; End;
      Dist := DistBase[Sym] + IfBits(DistExtra[Sym]);
      If Dist > IfLen Then Begin IfErr := True; Exit; End;
      For K := 1 To Len Do IfPutByte(IfOut[IfLen - Dist + 1]);
    End;
  Until Sym = 256;
End;

Function InflateStr(Const S : AnsiString; SizeHint : LongInt) : AnsiString;
Const Order : Array[0..18] Of Byte = (16, 17, 18, 0, 8, 7, 9, 6, 10, 5, 11, 4, 12, 3, 13, 2, 14, 1, 15);
Var Last, Typ, K, N, NLen, NDist, NCode, Sym, Len : LongInt; Lens : Array[0..319] Of Word; LenC, DistC, CodeC : THuff;
Begin
  IfIn := S;
  IfPos := 1;
  IfBitBuf := 0;
  IfBitCnt := 0;
  IfOut := '';
  If SizeHint < 1024 Then SizeHint := 1024;
  SetLength(IfOut, SizeHint);
  IfLen := 0;
  IfErr := False;
  Repeat
    Last := IfBits(1);
    Typ := IfBits(2);
    If IfErr Then Break;
    If Typ = 0 Then
    Begin
      IfBitBuf := 0;
      IfBitCnt := 0;
      If IfPos + 3 > Length(IfIn) Then Begin IfErr := True; Break; End;
      N := Ord(IfIn[IfPos]) Or (Ord(IfIn[IfPos + 1]) Shl 8);
      Inc(IfPos, 4);
      For K := 1 To N Do
      Begin
        If IfPos > Length(IfIn) Then Begin IfErr := True; Break; End;
        IfPutByte(IfIn[IfPos]);
        Inc(IfPos);
      End;
    End
    Else If Typ = 1 Then
    Begin
      For K := 0 To 143 Do Lens[K] := 8;
      For K := 144 To 255 Do Lens[K] := 9;
      For K := 256 To 279 Do Lens[K] := 7;
      For K := 280 To 287 Do Lens[K] := 8;
      IfBuild(LenC, Lens, 288);
      For K := 0 To 29 Do Lens[K] := 5;
      IfBuild(DistC, Lens, 30);
      IfCodes(LenC, DistC);
    End
    Else If Typ = 2 Then
    Begin
      NLen := IfBits(5) + 257;
      NDist := IfBits(5) + 1;
      NCode := IfBits(4) + 4;
      For K := 0 To 18 Do Lens[K] := 0;
      For K := 0 To NCode - 1 Do Lens[Order[K]] := IfBits(3);
      IfBuild(CodeC, Lens, 19);
      K := 0;
      While (K < NLen + NDist) And Not IfErr Do
      Begin
        Sym := IfDecode(CodeC);
        If Sym < 0 Then Break;
        If Sym < 16 Then
        Begin
          Lens[K] := Sym;
          Inc(K);
        End
        Else
        Begin
          Len := 0;
          If Sym = 16 Then
          Begin
            If K = 0 Then Begin IfErr := True; Break; End;
            Len := Lens[K - 1];
            Sym := 3 + IfBits(2);
          End
          Else If Sym = 17 Then Sym := 3 + IfBits(3)
          Else Sym := 11 + IfBits(7);
          While (Sym > 0) And (K < NLen + NDist) Do
          Begin
            Lens[K] := Len;
            Inc(K);
            Dec(Sym);
          End;
        End;
      End;
      If IfErr Then Break;
      IfBuild(LenC, Lens, NLen);
      For K := 0 To NDist - 1 Do Lens[K] := Lens[NLen + K];
      IfBuild(DistC, Lens, NDist);
      IfCodes(LenC, DistC);
    End
    Else IfErr := True;
  Until (Last = 1) Or IfErr;
  SetLength(IfOut, IfLen);
  InflateStr := IfOut;
End;

{ ---------- archives ZIP ---------- }

Function Le16(V : LongInt) : AnsiString;
Begin
  Le16 := ChrS(V And 255) + ChrS((V Shr 8) And 255);
End;

Function Le32(V : LongWord) : AnsiString;
Begin
  Le32 := ChrS(V And 255) + ChrS((V Shr 8) And 255) + ChrS((V Shr 16) And 255) + ChrS((V Shr 24) And 255);
End;

Function Rd16(Const S : AnsiString; P : LongInt) : LongInt;
Begin
  If P + 1 > Length(S) Then Rd16 := 0
  Else Rd16 := Ord(S[P]) Or (Ord(S[P + 1]) Shl 8);
End;

Function Rd32(Const S : AnsiString; P : LongInt) : LongInt;
Begin
  If P + 3 > Length(S) Then Rd32 := 0
  Else Rd32 := Ord(S[P]) Or (Ord(S[P + 1]) Shl 8) Or (Ord(S[P + 2]) Shl 16) Or (Ord(S[P + 3]) Shl 24);
End;

Type
  TZipEnt = Record
    Name : AnsiString;
    Src : AnsiString;
    IsDir : Boolean;
  End;

Procedure DoCompressArchive(Const B : TVal);
Var Paths, L : TStrArr; NP, N, K, J, NE, Lvl : LongInt; Ents : Array Of TZipEnt; Dest, Zip, Cd, Data, Comp, Nm : AnsiString;
    Ok : Boolean; Crc : LongWord; Meth, Off, DT : LongInt; SR : SearchRec; Upd : Boolean;

  Procedure AddEnt(Const Name, Src : AnsiString; IsDir : Boolean);
  Begin
    If NE >= Length(Ents) Then SetLength(Ents, NE * 2 + 16);
    Ents[NE].Name := Name;
    Ents[NE].Src := Src;
    Ents[NE].IsDir := IsDir;
    Inc(NE);
  End;

  Procedure AddTree(Const Dir, Prefix : AnsiString);
  Var Ls : TStrArr; Nn, Q : LongInt; F : AnsiString;
  Begin
    ListDir(Dir, '*', True, True, Ls, Nn);
    If Nn = 0 Then AddEnt(Prefix + '/', Dir, True);
    For Q := 0 To Nn - 1 Do
    Begin
      F := JoinPath(Dir, Ls[Q]);
      If DirExistsP(F) Then AddTree(F, Prefix + '/' + Ls[Q])
      Else AddEnt(Prefix + '/' + Ls[Q], F, False);
    End;
  End;

Begin
  NE := 0;
  If BHas(B, 'LiteralPath') Then NP := BStrs(B, 'LiteralPath', Paths) Else NP := BStrs(B, 'Path', Paths);
  Dest := FullPathOf(BStr(B, 'DestinationPath'));
  If UpStr(ExtOf(Dest)) <> '.ZIP' Then Dest := Dest + '.zip';
  Upd := BSw(B, 'Update');
  If FileExistsP(Dest) And Not BSw(B, 'Force') And Not Upd Then
  Begin
    WriteErr('L''archive ' + Dest + ' existe d'#130'j'#133'. Utilisez -Force pour la remplacer ou -Update pour la mettre '#133' jour.',
      'IOException', 'ArchiveFileExists', 'InvalidArgument', VStr(Dest));
    Exit;
  End;
  For K := 0 To NP - 1 Do
  Begin
    ResolvePaths(Paths[K], L, N, BHas(B, 'LiteralPath'));
    If (N = 0) Or ((N = 1) And Not PathExists(L[0])) Then
    Begin
      PathNotFound(FullPathOf(Paths[K]));
      Continue;
    End;
    For J := 0 To N - 1 Do
      If DirExistsP(L[J]) Then AddTree(L[J], LeafOf(L[J]))
      Else AddEnt(LeafOf(L[J]), L[J], False);
  End;
  If NE = 0 Then Exit;
  Lvl := 1;
  If SameText(BStr(B, 'CompressionLevel'), 'NoCompression') Then Lvl := 0;
  Zip := '';
  Cd := '';
  For K := 0 To NE - 1 Do
  Begin
    CheckBreak;
    Nm := Ents[K].Name;
    If Ents[K].IsDir Then Data := '' Else
    Begin
      Data := ReadFileStr(Ents[K].Src, Ok);
      If Not Ok Then
      Begin
        ReadErr(Ents[K].Src);
        Continue;
      End;
    End;
    DT := 0;
    FindFirst(Ents[K].Src, AnyFile, SR);
    If DosError = 0 Then DT := SR.Time;
    FindClose(SR);
    Crc := Crc32Of(Data);
    Meth := 0;
    Comp := Data;
    If (Lvl > 0) And (Length(Data) > 0) Then
    Begin
      Comp := DeflateStr(Data);
      Meth := 8;
      If Length(Comp) >= Length(Data) Then
      Begin
        Comp := Data;
        Meth := 0;
      End;
    End;
    Off := Length(Zip);
    Zip := Zip + Le32($04034B50) + Le16(20) + Le16(0) + Le16(Meth) + Le16(DT And $FFFF) + Le16((DT Shr 16) And $FFFF) +
      Le32(Crc) + Le32(Length(Comp)) + Le32(Length(Data)) + Le16(Length(Nm)) + Le16(0) + Nm + Comp;
    Cd := Cd + Le32($02014B50) + Le16(20) + Le16(20) + Le16(0) + Le16(Meth) + Le16(DT And $FFFF) +
      Le16((DT Shr 16) And $FFFF) + Le32(Crc) + Le32(Length(Comp)) + Le32(Length(Data)) + Le16(Length(Nm)) + Le16(0) +
      Le16(0) + Le16(0) + Le16(0);
    If Ents[K].IsDir Then Cd := Cd + Le32($10) Else Cd := Cd + Le32($20);
    Cd := Cd + Le32(Off) + Nm;
  End;
  Zip := Zip + Cd + Le32($06054B50) + Le16(0) + Le16(0) + Le16(NE) + Le16(NE) + Le32(Length(Cd)) +
    Le32(Length(Zip)) + Le16(0);
  If Not WriteFileStr(Dest, Zip, False) Then
    WriteErr('Impossible d'''#130'crire l''archive ' + Dest + ' : ' + SysErrText(FileErr) + '.', 'IOException',
      'ArchiveWriteError', 'WriteError', VStr(Dest));
End;

Procedure DoExpandArchive(Const B : TVal; Var Out : TList);
Var P, Dest, Z, Nm, Data, Comp, Full : AnsiString; Ok : Boolean; E, Cnt, K, Pos_, Meth, CSize, USize, Loc, NL, XL, CL,
    Q : LongInt; Crc : LongWord;
Begin
  If BHas(B, 'LiteralPath') Then P := FullPathOf(BStr(B, 'LiteralPath')) Else P := FullPathOf(BStr(B, 'Path'));
  Dest := BStr(B, 'DestinationPath');
  If Dest = '' Then Dest := JoinPath(CurDirP, BaseNameOf(LeafOf(P)));
  Dest := FullPathOf(Dest);
  Z := ReadFileStr(P, Ok);
  If Not Ok Then
  Begin
    PathNotFound(P);
    Exit;
  End;
  E := Length(Z) - 21;
  While (E > 0) And (Rd32(Z, E) <> $06054B50) Do Dec(E);
  If E <= 0 Then
  Begin
    WriteErr('Le fichier ' + P + ' n''est pas une archive ZIP valide.', 'InvalidDataException', 'InvalidArchive',
      'InvalidData', VStr(P));
    Exit;
  End;
  Cnt := Rd16(Z, E + 10);
  Pos_ := Rd32(Z, E + 16) + 1;
  If Not CreateDirs(Dest) Then
  Begin
    WriteErr('Impossible de cr'#130'er ' + Dest + '.', 'IOException', 'CreateDirectory', 'WriteError', VStr(Dest));
    Exit;
  End;
  For K := 1 To Cnt Do
  Begin
    CheckBreak;
    If Rd32(Z, Pos_) <> $02014B50 Then Break;
    Meth := Rd16(Z, Pos_ + 10);
    Crc := LongWord(Rd32(Z, Pos_ + 16));
    CSize := Rd32(Z, Pos_ + 20);
    USize := Rd32(Z, Pos_ + 24);
    NL := Rd16(Z, Pos_ + 28);
    XL := Rd16(Z, Pos_ + 30);
    CL := Rd16(Z, Pos_ + 32);
    Loc := Rd32(Z, Pos_ + 42) + 1;
    Nm := Copy(Z, Pos_ + 46, NL);
    Pos_ := Pos_ + 46 + NL + XL + CL;
    For Q := 1 To Length(Nm) Do If (Nm[Q] = '/') Or (Nm[Q] = '\') Then Nm[Q] := DirSep;
    If (Pos('..', Nm) > 0) Then Continue;
    Full := JoinPath(Dest, Nm);
    If (Nm <> '') And (Nm[Length(Nm)] = DirSep) Then
    Begin
      CreateDirs(Full);
      Continue;
    End;
    If FileExistsP(Full) And Not BSw(B, 'Force') Then
    Begin
      WriteErr('Le fichier ' + Full + ' existe d'#130'j'#133'. Utilisez -Force pour le remplacer.', 'IOException',
        'ExpandArchiveFileExists', 'ResourceExists', VStr(Full));
      Continue;
    End;
    Comp := Copy(Z, Loc + 30 + Rd16(Z, Loc + 26) + Rd16(Z, Loc + 28), CSize);
    If Meth = 0 Then Data := Comp
    Else If Meth = 8 Then
    Begin
      Data := InflateStr(Comp, USize + 16);
      If IfErr Then
      Begin
        WriteErr('Donn'#130'es compress'#130'es invalides : ' + Nm + '.', 'InvalidDataException', 'InvalidArchive',
          'InvalidData', VStr(Nm));
        Continue;
      End;
    End
    Else
    Begin
      WriteErr('M'#130'thode de compression ' + IStr(Meth) + ' non prise en charge : ' + Nm + '.', 'NotSupportedException',
        'UnsupportedCompression', 'InvalidData', VStr(Nm));
      Continue;
    End;
    If Crc32Of(Data) <> Crc Then
      WriteErr('Somme de contr'#147'le (CRC32) incorrecte : ' + Nm + '.', 'InvalidDataException', 'BadCrc', 'InvalidData', VStr(Nm));
    CreateDirs(ParentOf(Full));
    If Not WriteFileStr(Full, Data, False) Then
      WriteErr('Impossible d'''#130'crire ' + Full + ' : ' + SysErrText(FileErr) + '.', 'IOException', 'ExpandWrite',
        'WriteError', VStr(Full))
    Else If BSw(B, 'PassThru') Then ListAdd(Out, FileItemOf(Full));
  End;
End;

{ ==================================================================== }
{ Partie 14 - Reseau (HTTP, HTTPS, ping, DNS) et systeme               }
{ ==================================================================== }

Const
  ZpsUserAgent = 'Mozilla/5.0 (OS2-Zero) ZeroPowerSheller/1.0';

Type
  THttpResp = Record
    Status : LongInt;
    Desc : AnsiString;
    Headers : TVal;
    HeadText : AnsiString;
    Body : AnsiString;
    CType : AnsiString;
    FinalUrl : AnsiString;
  End;

Var
  HttpErr : AnsiString;

Function UrlParts(Const Url : AnsiString; Var Scheme, Host, Path : AnsiString; Var Port : LongInt) : Boolean;
Var R : AnsiString; K : LongInt;
Begin
  UrlParts := False;
  R := Url;
  K := Pos('://', R);
  If K = 0 Then
  Begin
    Scheme := 'http';
    R := Url;
  End
  Else
  Begin
    Scheme := LowStr(Copy(R, 1, K - 1));
    R := Copy(R, K + 3, Length(R));
  End;
  If (Scheme <> 'http') And (Scheme <> 'https') Then Exit;
  K := Pos('/', R);
  If K = 0 Then
  Begin
    Host := R;
    Path := '/';
  End
  Else
  Begin
    Host := Copy(R, 1, K - 1);
    Path := Copy(R, K, Length(R));
  End;
  K := Pos('?', Host);
  If K > 0 Then
  Begin
    Path := '/' + Copy(Host, K, Length(Host)) ;
    Host := Copy(Host, 1, K - 1);
  End;
  K := Pos('@', Host);
  If K > 0 Then Host := Copy(Host, K + 1, Length(Host));
  If Scheme = 'https' Then Port := 443 Else Port := 80;
  K := Pos(':', Host);
  If K > 0 Then
  Begin
    Port := ToIntDef(VStr(Copy(Host, K + 1, Length(Host))), Port);
    Host := Copy(Host, 1, K - 1);
  End;
  UrlParts := Host <> '';
End;

Function HttpStatusText(C : LongInt) : AnsiString;
Begin
  Case C Of
    200 : HttpStatusText := 'OK';
    201 : HttpStatusText := 'Created';
    204 : HttpStatusText := 'No Content';
    301 : HttpStatusText := 'Moved Permanently';
    302 : HttpStatusText := 'Found';
    304 : HttpStatusText := 'Not Modified';
    400 : HttpStatusText := 'Bad Request';
    401 : HttpStatusText := 'Unauthorized';
    403 : HttpStatusText := 'Forbidden';
    404 : HttpStatusText := 'Not Found';
    405 : HttpStatusText := 'Method Not Allowed';
    500 : HttpStatusText := 'Internal Server Error';
    502 : HttpStatusText := 'Bad Gateway';
    503 : HttpStatusText := 'Service Unavailable';
  Else
    HttpStatusText := '';
  End;
End;

{ corps en morceaux (Transfer-Encoding: chunked) }
Function Unchunk(Const S : AnsiString) : AnsiString;
Var R, Ln : AnsiString; P, E, N, K : LongInt;
Begin
  R := '';
  P := 1;
  While P <= Length(S) Do
  Begin
    E := PosFrom(#13#10, S, P);
    If E = 0 Then Break;
    Ln := Copy(S, P, E - P);
    K := Pos(';', Ln);
    If K > 0 Then Ln := Copy(Ln, 1, K - 1);
    N := 0;
    For K := 1 To Length(Ln) Do
      If HexVal(Ln[K]) >= 0 Then N := N * 16 + HexVal(Ln[K]);
    If N = 0 Then Break;
    R := R + Copy(S, E + 2, N);
    P := E + 2 + N + 2;
  End;
  Unchunk := R;
End;

{ une requete HTTP/HTTPS (redirections suivies) }
Function HttpDo(Const Method, Url0 : AnsiString; Const Hdrs : TVal; Const Body, CType : AnsiString; MaxRedir : LongInt;
  Var R : THttpResp) : Boolean;
Var Url, Scheme, Host, Path, Req, Raw, Head, Ln, Loc, Nm, Vl, Meth : AnsiString; Port, IP, K, N, E, CLen, Redir, P : LongInt;
    Buf : Array[0..16383] Of Char; Lines : TStrArr; Chunked : Boolean; Bd : AnsiString;
Begin
  HttpDo := False;
  Url := Url0;
  Meth := UpStr(Method);
  Bd := Body;
  Redir := 0;
  While True Do
  Begin
    If Not UrlParts(Url, Scheme, Host, Path, Port) Then
    Begin
      HttpErr := 'adresse invalide : ' + Url;
      Exit;
    End;
    IP := NetResolve(Host);
    If IP = 0 Then
    Begin
      HttpErr := 'Ce nom d''h'#147'te est inconnu (' + Host + ').';
      Exit;
    End;
    If Not NetConnect(IP, Port) Then
    Begin
      HttpErr := 'Impossible de se connecter au serveur distant (' + Host + ':' + IStr(Port) + ', ' + NetErr + ').';
      Exit;
    End;
    If Scheme = 'https' Then
      If Not NetStartTls(Host) Then
      Begin
        HttpErr := 'Impossible '#130'tablir la connexion s'#130'curis'#130'e avec ' + Host + ' (' + NetErr + ').';
        NetClose;
        Exit;
      End;
    Req := Meth + ' ' + Path + ' HTTP/1.1'#13#10'Host: ' + Host;
    If ((Scheme = 'http') And (Port <> 80)) Or ((Scheme = 'https') And (Port <> 443)) Then Req := Req + ':' + IStr(Port);
    Req := Req + #13#10;
    If (Hdrs.K <> vkHash) Or (HFind(Hdrs.O, 'User-Agent') < 0) Then Req := Req + 'User-Agent: ' + ZpsUserAgent + #13#10;
    If (Hdrs.K <> vkHash) Or (HFind(Hdrs.O, 'Accept') < 0) Then Req := Req + 'Accept: */*'#13#10;
    If Hdrs.K = vkHash Then
      For K := 0 To Hdrs.O^.N - 1 Do Req := Req + Hdrs.O^.Keys[K] + ': ' + ToStr(Hdrs.O^.Items[K]) + #13#10;
    If (Bd <> '') Or (Meth = 'POST') Or (Meth = 'PUT') Or (Meth = 'PATCH') Then
    Begin
      If (CType <> '') And ((Hdrs.K <> vkHash) Or (HFind(Hdrs.O, 'Content-Type') < 0)) Then
        Req := Req + 'Content-Type: ' + CType + #13#10;
      Req := Req + 'Content-Length: ' + IStr(Length(Bd)) + #13#10;
    End;
    Req := Req + 'Connection: close'#13#10#13#10 + Bd;
    If Not NetSendStr(Req) Then
    Begin
      HttpErr := 'erreur d'''#130'criture sur la connexion';
      NetClose;
      Exit;
    End;
    Raw := '';
    CLen := -1;
    E := 0;
    Chunked := False;
    While True Do
    Begin
      CheckBreak;
      N := NetRecv(@Buf[0], SizeOf(Buf));
      If N <= 0 Then Break;
      K := Length(Raw);
      SetLength(Raw, K + N);
      Move(Buf[0], Raw[K + 1], N);
      If E = 0 Then
      Begin
        E := Pos(#13#10#13#10, Raw);
        If E > 0 Then
        Begin
          Head := LowStr(Copy(Raw, 1, E));
          K := Pos('content-length:', Head);
          If K > 0 Then
          Begin
            P := K + 15;
            Ln := '';
            While (P <= Length(Head)) And (Head[P] <> #13) Do Begin Ln := Ln + Head[P]; Inc(P); End;
            CLen := ToIntDef(VStr(TrimS(Ln)), -1);
          End;
          Chunked := Pos('transfer-encoding: chunked', Head) > 0;
        End;
      End;
      If (E > 0) And (CLen >= 0) And (Length(Raw) >= E + 3 + CLen) Then Break;
      If (E > 0) And Chunked And (Length(Raw) >= 5) And (Copy(Raw, Length(Raw) - 4, 5) = '0'#13#10#13#10) Then Break;
      If (E > 0) And ((Meth = 'HEAD')) Then Break;
    End;
    NetClose;
    E := Pos(#13#10#13#10, Raw);
    If E = 0 Then
    Begin
      If Raw = '' Then HttpErr := 'le serveur a ferm'#130' la connexion sans r'#130'pondre'
      Else HttpErr := 'r'#130'ponse HTTP invalide';
      Exit;
    End;
    R.HeadText := Copy(Raw, 1, E - 1);
    R.Body := Copy(Raw, E + 4, Length(Raw));
    If Chunked Then R.Body := Unchunk(R.Body);
    If (CLen >= 0) And (Length(R.Body) > CLen) Then R.Body := Copy(R.Body, 1, CLen);
    SplitLines(R.HeadText, Lines);
    R.Status := 0;
    R.Desc := '';
    If Length(Lines) > 0 Then
    Begin
      Ln := Lines[0];
      K := Pos(' ', Ln);
      R.Status := ToIntDef(VStr(Copy(Ln, K + 1, 3)), 0);
      R.Desc := Copy(Ln, K + 5, Length(Ln));
    End;
    R.Headers := VHashNew;
    R.Headers.O^.Flags := ofOrdered;
    R.CType := '';
    Loc := '';
    For K := 1 To Length(Lines) - 1 Do
    Begin
      P := Pos(':', Lines[K]);
      If P = 0 Then Continue;
      Nm := TrimS(Copy(Lines[K], 1, P - 1));
      Vl := TrimS(Copy(Lines[K], P + 1, Length(Lines[K])));
      If HFind(R.Headers.O, Nm) >= 0 Then HSet(R.Headers.O, Nm, VStr(ToStr(HGetV(R.Headers.O, Nm)) + ', ' + Vl))
      Else HSet(R.Headers.O, Nm, VStr(Vl));
      If SameText(Nm, 'Content-Type') Then R.CType := Vl;
      If SameText(Nm, 'Location') Then Loc := Vl;
    End;
    R.FinalUrl := Url;
    If (R.Status In [301, 302, 303, 307, 308]) And (Loc <> '') And (Redir < MaxRedir) Then
    Begin
      Inc(Redir);
      If Pos('://', Loc) = 0 Then
      Begin
        If (Loc <> '') And (Loc[1] = '/') Then Loc := Scheme + '://' + Host + ':' + IStr(Port) + Loc
        Else Loc := Scheme + '://' + Host + ':' + IStr(Port) + '/' + Loc;
      End;
      Url := Loc;
      If R.Status = 303 Then
      Begin
        Meth := 'GET';
        Bd := '';
      End;
      Continue;
    End;
    Break;
  End;
  HttpDo := True;
End;

{ corps de la reponse en texte interne }
Function RespText(Const R : THttpResp) : AnsiString;
Var C : AnsiString;
Begin
  C := LowStr(R.CType);
  If (Pos('charset=iso-8859-1', C) > 0) Or (Pos('charset=windows-1252', C) > 0) Then RespText := DecodeIn(R.Body, 'LATIN1')
  Else RespText := TextIn(R.Body);
End;

Function HttpSimple(Const Method, Url, Body, CType : AnsiString; Var Resp : AnsiString; Var Status : LongInt) : Boolean;
Var R : THttpResp;
Begin
  FillChar(R, SizeOf(R), 0);
  HttpSimple := HttpDo(Method, Url, NullV, Body, CType, 5, R);
  Status := R.Status;
  Resp := RespText(R);
End;

Function QueryOf(Const H : TVal) : AnsiString;
Var R : AnsiString; K : LongInt;
Begin
  R := '';
  For K := 0 To H.O^.N - 1 Do
  Begin
    If K > 0 Then R := R + '&';
    R := R + UrlEncode(H.O^.Keys[K], True) + '=' + UrlEncode(ToStr(H.O^.Items[K]), True);
  End;
  QueryOf := R;
End;

{ liens d'une page HTML }
Function HtmlLinks(Const S : AnsiString; Const Tag, Attr : AnsiString) : TVal;
Var R, X : TVal; P, E, A, Q : LongInt; Low, T, V, Inner : AnsiString; QC : Char;
Begin
  R := VArrNew;
  Low := LowStr(S);
  P := 1;
  While True Do
  Begin
    P := PosFrom('<' + Tag, Low, P);
    If P = 0 Then Break;
    If (P + Length(Tag) + 1 <= Length(Low)) And Not (Low[P + Length(Tag) + 1] In [' ', #9, #10, #13, '>']) Then
    Begin
      Inc(P);
      Continue;
    End;
    E := PosFrom('>', Low, P);
    If E = 0 Then Break;
    T := Copy(S, P, E - P + 1);
    V := '';
    A := Pos(Attr + '=', LowStr(T));
    If A > 0 Then
    Begin
      Q := A + Length(Attr) + 1;
      If (Q <= Length(T)) And (T[Q] In ['"', '''']) Then
      Begin
        QC := T[Q];
        Inc(Q);
        While (Q <= Length(T)) And (T[Q] <> QC) Do Begin V := V + T[Q]; Inc(Q); End;
      End
      Else
        While (Q <= Length(T)) And Not (T[Q] In [' ', '>']) Do Begin V := V + T[Q]; Inc(Q); End;
    End;
    X := NewPSObj;
    HSet(X.O, Attr, VStr(HtmlDecode(V)));
    If Tag = 'a' Then
    Begin
      A := PosFrom('</a', Low, E);
      If A > 0 Then
      Begin
        Inner := Copy(S, E + 1, A - E - 1);
        HSet(X.O, 'outerHTML', VStr(Copy(S, P, A + 4 - P)));
        HSet(X.O, 'innerText', VStr(HtmlDecode(TrimS(Inner))));
      End
      Else HSet(X.O, 'outerHTML', VStr(T));
    End
    Else HSet(X.O, 'outerHTML', VStr(T));
    ArrAdd(R.O, X);
    P := E;
  End;
  HtmlLinks := R;
End;

Procedure DoWebRequest(Const B : TVal; Rest : Boolean; Var Out : TList);
Var Url, Meth, Body, CType, OutF, S : AnsiString; Hdrs, BodyV, V, R, Fm : TVal; Resp : THttpResp; Ok : Boolean;
    MaxR, K : LongInt;
Begin
  Url := BStr(B, 'Uri');
  If (Url <> '') And (Pos('://', Url) = 0) Then Url := 'http://' + Url;
  Meth := BStr(B, 'Method');
  If Meth = '' Then Meth := 'GET';
  Hdrs := BGet(B, 'Headers');
  If BHas(B, 'UserAgent') Then
  Begin
    If Hdrs.K <> vkHash Then Hdrs := VHashNew;
    HSet(Hdrs.O, 'User-Agent', BGet(B, 'UserAgent'));
  End;
  CType := BStr(B, 'ContentType');
  BodyV := BGet(B, 'Body');
  Fm := BGet(B, 'Form');
  If Fm.K = vkHash Then BodyV := Fm;
  Body := '';
  If BodyV.K = vkHash Then
  Begin
    If SameText(Meth, 'GET') Then
    Begin
      If Pos('?', Url) > 0 Then Url := Url + '&' + QueryOf(BodyV) Else Url := Url + '?' + QueryOf(BodyV);
    End
    Else
    Begin
      Body := QueryOf(BodyV);
      If CType = '' Then CType := 'application/x-www-form-urlencoded';
    End;
  End
  Else If BodyV.K <> vkNull Then
  Begin
    If (BodyV.K = vkArr) And (BodyV.O^.N > 0) And (BodyV.O^.Items[0].K = vkInt) Then Body := ValBytes(BodyV, '')
    Else Body := Cp850ToUtf8(ToStr(BodyV));
    If (CType = '') And Not SameText(Meth, 'GET') Then CType := 'application/x-www-form-urlencoded';
  End;
  If BHas(B, 'InFile') Then
  Begin
    Body := ReadFileStr(FullPathOf(BStr(B, 'InFile')), Ok);
    If Not Ok Then
    Begin
      PathNotFound(FullPathOf(BStr(B, 'InFile')));
      Exit;
    End;
  End;
  MaxR := BInt(B, 'MaximumRedirection', 5);
  FillChar(Resp, SizeOf(Resp), 0);
  If Not HttpDo(Meth, Url, Hdrs, Body, CType, MaxR, Resp) Then
  Begin
    WriteErr(HttpErr, 'HttpRequestException', 'WebCmdletWebResponseException', 'InvalidOperation', VStr(Url));
    Exit;
  End;
  If ((Resp.Status >= 400) Or (Resp.Status < 200)) And Not BSw(B, 'SkipHttpErrorCheck') Then
  Begin
    S := Resp.Desc;
    If S = '' Then S := HttpStatusText(Resp.Status);
    WriteErr('Le code d'''#130'tat de la r'#130'ponse n''indique pas la r'#130'ussite : ' + IStr(Resp.Status) + ' (' + S + ').',
      'HttpResponseException', 'WebCmdletWebResponseException', 'InvalidOperation', VStr(Url));
    Exit;
  End;
  OutF := BStr(B, 'OutFile');
  If OutF <> '' Then
  Begin
    If Not WriteFileStr(FullPathOf(OutF), Resp.Body, False) Then
      WriteErr('Impossible d'''#130'crire dans le fichier ' + #174 + ' ' + OutF + ' ' + #175 + ' : ' + SysErrText(FileErr) + '.',
        'IOException', 'FileOpenFailure', 'OpenError', VStr(OutF));
    If Not BSw(B, 'PassThru') Then Exit;
  End;
  S := RespText(Resp);
  If Rest Then
  Begin
    If (Pos('json', LowStr(Resp.CType)) > 0) Or ((TrimS(S) <> '') And (TrimS(S)[1] In ['{', '['])) Then
    Begin
      V := JsonParse(S, False);
      If V.K = vkArr Then
      Begin
        For K := 0 To V.O^.N - 1 Do ListAdd(Out, V.O^.Items[K]);
      End
      Else ListAdd(Out, V);
    End
    Else ListAdd(Out, VStr(S));
    If BHas(B, 'StatusCodeVariable') Then ScSet(CurScope, BStr(B, 'StatusCodeVariable'), VInt(Resp.Status));
    If BHas(B, 'ResponseHeadersVariable') Then ScSet(CurScope, BStr(B, 'ResponseHeadersVariable'), Resp.Headers);
    Exit;
  End;
  R := VObjNew('ZeroPowerSheller.Commands.BasicHtmlWebResponseObject');
  HSet(R.O, 'StatusCode', VInt(Resp.Status));
  HSet(R.O, 'StatusDescription', VStr(Resp.Desc));
  HSet(R.O, 'Content', VStr(S));
  HSet(R.O, 'RawContent', VStr(TextIn(Resp.HeadText) + #13#10#13#10 + S));
  HSet(R.O, 'Headers', Resp.Headers);
  HSet(R.O, 'Images', HtmlLinks(S, 'img', 'src'));
  HSet(R.O, 'InputFields', HtmlLinks(S, 'input', 'name'));
  HSet(R.O, 'Links', HtmlLinks(S, 'a', 'href'));
  HSet(R.O, 'RawContentLength', VInt(Length(Resp.Body)));
  HSet(R.O, 'BaseResponse', VStr(Resp.FinalUrl));
  HSet(R.O, '_List', VBool(True));
  R.O^.Data := S;
  ListAdd(Out, R);
End;

{ ---------- ping, DNS, interfaces ---------- }

Function ResolveAddr(Const Host : AnsiString; Var Ok : Boolean) : AnsiString;
Var IP : LongInt;
Begin
  IP := NetResolve(Host);
  Ok := IP <> 0;
  If Ok Then ResolveAddr := IpToStr(IP) Else ResolveAddr := '';
End;

Procedure DoTestConnection(Const B : TVal; Var Out : TList);
Var Names : TStrArr; NN, K, Cnt, J, IP, Ms, Ttl, Tmo, Okc : LongInt; R : TVal; Quiet : Boolean;
Begin
  NN := BStrs(B, 'TargetName', Names);
  Cnt := BInt(B, 'Count', 4);
  Quiet := BSw(B, 'Quiet');
  Tmo := BInt(B, 'TimeoutSeconds', 5) * 1000;
  For K := 0 To NN - 1 Do
  Begin
    IP := NetResolve(Names[K]);
    If IP = 0 Then
    Begin
      If Quiet Then ListAdd(Out, VBool(False))
      Else WriteErr('Test-Connection : impossible de r'#130'soudre le nom ' + #174 + ' ' + Names[K] + ' ' + #175 + '.',
        'PingException', 'TestConnectionException', 'ResourceUnavailable', VStr(Names[K]));
      Continue;
    End;
    Okc := 0;
    For J := 1 To Cnt Do
    Begin
      CheckBreak;
      Ms := NetPing(IP, J, Tmo, Ttl);
      If Ms >= 0 Then Inc(Okc);
      If Not Quiet Then
      Begin
        R := VObjNew('ZeroPowerSheller.Commands.PingStatus');
        HSet(R.O, 'Ping', VInt(J));
        HSet(R.O, 'Source', VStr(MachineName));
        HSet(R.O, 'Destination', VStr(Names[K]));
        HSet(R.O, 'Address', VStr(IpToStr(IP)));
        If Ms >= 0 Then HSet(R.O, 'Latency', VInt(Ms)) Else HSet(R.O, 'Latency', VInt(0));
        HSet(R.O, 'BufferSize', VInt(32));
        If Ms >= 0 Then HSet(R.O, 'Status', VStr('Success')) Else HSet(R.O, 'Status', VStr('TimedOut'));
        HSet(R.O, 'Reply', VInt(Ttl));
        HSet(R.O, '_Table', VStr('Ping;Source;Address;Latency(ms)=Latency;BufferSize(B)=BufferSize;Status'));
        ListAdd(Out, R);
      End;
      If (J < Cnt) Then PlatSleep(BInt(B, 'Delay', 1) * 1000 Div 2);
    End;
    If Quiet Then ListAdd(Out, VBool(Okc > 0));
  End;
End;

Procedure DoTestNetConnection(Const B : TVal; Var Out : TList);
Var Host, Cp : AnsiString; Port, IP, Ms, Ttl : LongInt; R : TVal; Info : Array[0..15] Of LongInt; Desc : AnsiString;
    TcpOk, PingOk : Boolean;
Begin
  Host := BStr(B, 'ComputerName');
  If Host = '' Then Host := 'internetbeacon.msedge.net';
  Port := BInt(B, 'Port', 0);
  Cp := UpStr(BStr(B, 'CommonTCPPort'));
  If Cp = 'HTTP' Then Port := 80
  Else If Cp = 'SMB' Then Port := 445
  Else If Cp = 'RDP' Then Port := 3389
  Else If Cp = 'WINRM' Then Port := 5985;
  IP := NetResolve(Host);
  PlatIpInfo(Info, Desc);
  If IP = 0 Then
  Begin
    WriteWarningMsg('La r'#130'solution du nom ' + Host + ' a '#130'chou'#130'.', B);
    If SameText(BStr(B, 'InformationLevel'), 'Quiet') Then ListAdd(Out, VBool(False));
    Exit;
  End;
  TcpOk := False;
  PingOk := False;
  If Port > 0 Then
  Begin
    TcpOk := NetConnect(IP, Port);
    If TcpOk Then NetClose;
  End
  Else
  Begin
    Ms := NetPing(IP, 1, 3000, Ttl);
    PingOk := Ms >= 0;
  End;
  If SameText(BStr(B, 'InformationLevel'), 'Quiet') Then
  Begin
    If Port > 0 Then ListAdd(Out, VBool(TcpOk)) Else ListAdd(Out, VBool(PingOk));
    Exit;
  End;
  If (Port > 0) And Not TcpOk Then
    WriteWarningMsg('La connexion TCP '#133' (' + IpToStr(IP) + ' : ' + IStr(Port) + ') a '#130'chou'#130'.', B);
  R := VObjNew('TestNetConnectionResult');
  HSet(R.O, 'ComputerName', VStr(Host));
  HSet(R.O, 'RemoteAddress', VStr(IpToStr(IP)));
  If Port > 0 Then HSet(R.O, 'RemotePort', VInt(Port));
  HSet(R.O, 'InterfaceAlias', VStr('Ethernet'));
  HSet(R.O, 'SourceAddress', VStr(HostIpStr(Info[1])));
  If Port > 0 Then HSet(R.O, 'TcpTestSucceeded', VBool(TcpOk))
  Else
  Begin
    HSet(R.O, 'PingSucceeded', VBool(PingOk));
    If PingOk Then HSet(R.O, 'PingReplyDetails (RTT)', VStr(IStr(Ms) + ' ms'));
  End;
  HSet(R.O, '_List', VBool(True));
  ListAdd(Out, R);
End;

Procedure DoResolveDns(Const B : TVal; Var Out : TList);
Var Names : TStrArr; NN, K, IP : LongInt; R : TVal;
Begin
  NN := BStrs(B, 'Name', Names);
  For K := 0 To NN - 1 Do
  Begin
    IP := NetResolve(Names[K]);
    If IP = 0 Then
    Begin
      WriteErr(Names[K] + ' : Ce nom DNS n''existe pas.', 'Win32Exception', 'DNS_ERROR_RCODE_NAME_ERROR,ZeroPowerSheller.Commands.ResolveDnsName',
        'ResourceUnavailable', VStr(Names[K]));
      Continue;
    End;
    R := VObjNew('ZeroPowerSheller.DnsRecord_A');
    HSet(R.O, 'Name', VStr(Names[K]));
    HSet(R.O, 'Type', VStr('A'));
    HSet(R.O, 'TTL', VInt(300));
    HSet(R.O, 'Section', VStr('Answer'));
    HSet(R.O, 'IPAddress', VStr(IpToStr(IP)));
    HSet(R.O, 'IP4Address', VStr(IpToStr(IP)));
    HSet(R.O, '_Table', VStr('Name;Type;TTL;Section;IPAddress'));
    ListAdd(Out, R);
  End;
End;

Function MaskBits(M : LongInt) : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To 31 Do If (M And (1 Shl K)) <> 0 Then Inc(N);
  MaskBits := N;
End;

Function MacOf(Const Desc : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  K := Pos('MAC ', Desc);
  If K > 0 Then MacOf := ReplaceAll(Copy(Desc, K + 4, 17), ':', '-', False) Else MacOf := '';
End;

Procedure DoGetNetIPAddress(Const B : TVal; Var Out : TList);
Var Info : Array[0..15] Of LongInt; Desc : AnsiString; St : LongInt; R : TVal;

  Procedure AddOne(Const Ip, Alias : AnsiString; Idx, Pfx : LongInt; Const Orig : AnsiString);
  Begin
    If BHas(B, 'IPAddress') And Not WildMatch(BStr(B, 'IPAddress'), Ip, False) Then Exit;
    If BHas(B, 'AddressFamily') And Not SameText(BStr(B, 'AddressFamily'), 'IPv4') Then Exit;
    R := VObjNew('Microsoft.Management.Infrastructure.CimInstance#MSFT_NetIPAddress');
    HSet(R.O, 'IPAddress', VStr(Ip));
    HSet(R.O, 'InterfaceIndex', VInt(Idx));
    HSet(R.O, 'InterfaceAlias', VStr(Alias));
    HSet(R.O, 'AddressFamily', VStr('IPv4'));
    HSet(R.O, 'Type', VStr('Unicast'));
    HSet(R.O, 'PrefixLength', VInt(Pfx));
    HSet(R.O, 'PrefixOrigin', VStr(Orig));
    HSet(R.O, 'SuffixOrigin', VStr(Orig));
    HSet(R.O, 'AddressState', VStr('Preferred'));
    HSet(R.O, 'ValidLifetime', VStr('Infinite ([TimeSpan]::MaxValue)'));
    HSet(R.O, 'SkipAsSource', VBool(False));
    HSet(R.O, 'PolicyStore', VStr('ActiveStore'));
    HSet(R.O, '_List', VBool(True));
    ListAdd(Out, R);
  End;

Begin
  St := PlatIpInfo(Info, Desc);
  If (St >= 1) And (Info[1] <> 0) Then
  Begin
    If Info[5] <> 0 Then AddOne(HostIpStr(Info[1]), 'Ethernet', 2, MaskBits(Info[2]), 'Dhcp')
    Else AddOne(HostIpStr(Info[1]), 'Ethernet', 2, MaskBits(Info[2]), 'Manual');
  End;
  AddOne('127.0.0.1', 'Loopback Pseudo-Interface 1', 1, 8, 'WellKnown');
End;

Procedure DoGetNetIPConfig(Const B : TVal; Var Out : TList);
Var Info : Array[0..15] Of LongInt; Desc : AnsiString; St : LongInt; R : TVal;
Begin
  St := PlatIpInfo(Info, Desc);
  R := VObjNew('NetIPConfiguration');
  HSet(R.O, 'InterfaceAlias', VStr('Ethernet'));
  HSet(R.O, 'InterfaceIndex', VInt(2));
  HSet(R.O, 'InterfaceDescription', VStr(Desc));
  If St >= 1 Then
  Begin
    HSet(R.O, 'IPv4Address', VStr(HostIpStr(Info[1])));
    HSet(R.O, 'IPv4DefaultGateway', VStr(HostIpStr(Info[3])));
    If Info[13] <> 0 Then HSet(R.O, 'DNSServer', VStr(HostIpStr(Info[4]) + ', ' + HostIpStr(Info[13])))
    Else HSet(R.O, 'DNSServer', VStr(HostIpStr(Info[4])));
  End
  Else
  Begin
    HSet(R.O, 'IPv4Address', VStr(''));
    HSet(R.O, 'IPv4DefaultGateway', VStr(''));
    HSet(R.O, 'DNSServer', VStr(''));
  End;
  If BSw(B, 'Detailed') Then
  Begin
    HSet(R.O, 'NetAdapter.LinkLayerAddress', VStr(MacOf(Desc)));
    If St = 2 Then HSet(R.O, 'NetAdapter.Status', VStr('Up')) Else HSet(R.O, 'NetAdapter.Status', VStr('Disconnected'));
    HSet(R.O, 'NetIPv4Interface.DHCP', VStr(Copy('DisabledEnabled', 1 + 8 * Ord(Info[5] <> 0), 8 - Ord(Info[5] <> 0))));
  End;
  HSet(R.O, '_List', VBool(True));
  ListAdd(Out, R);
End;

Procedure DoGetNetAdapter(Const B : TVal; Var Out : TList);
Var Info : Array[0..15] Of LongInt; Desc : AnsiString; St : LongInt; R : TVal;
Begin
  St := PlatIpInfo(Info, Desc);
  If St = 0 Then Exit;
  R := VObjNew('Microsoft.Management.Infrastructure.CimInstance#MSFT_NetAdapter');
  HSet(R.O, 'Name', VStr('Ethernet'));
  HSet(R.O, 'InterfaceDescription', VStr(Copy(Desc, 1, Pos(', MAC', Desc + ', MAC') - 1)));
  HSet(R.O, 'ifIndex', VInt(2));
  If St = 2 Then HSet(R.O, 'Status', VStr('Up')) Else HSet(R.O, 'Status', VStr('Disconnected'));
  HSet(R.O, 'MacAddress', VStr(MacOf(Desc)));
  HSet(R.O, 'LinkSpeed', VStr('1 Gbps'));
  HSet(R.O, '_Table', VStr('Name;InterfaceDescription;ifIndex;Status;MacAddress;LinkSpeed'));
  ListAdd(Out, R);
End;

{ ---------- processus ---------- }

Function ProcObj(Pid, Thr, Mem, Ses, Cpu : LongInt; Const Name : AnsiString) : TVal;
Var R : TVal; Nm : AnsiString;
Begin
  R := VObjNew(tnProc);
  Nm := LeafOf(Name);
  If UpStr(ExtOf(Nm)) = '.EXE' Then Nm := BaseNameOf(Nm);
  HSet(R.O, 'Id', VInt(Pid));
  HSet(R.O, 'ProcessName', VStr(Nm));
  HSet(R.O, 'Name', VStr(Nm));
  HSet(R.O, 'Path', VStr(Name));
  HSet(R.O, 'WorkingSet', VNumI(Mem));
  HSet(R.O, 'WS', VNumI(Mem));
  HSet(R.O, 'WSM', VNum(RoundAway(Mem / 1048576.0 * 100) / 100));
  HSet(R.O, 'Threads', VInt(Thr));
  HSet(R.O, 'SessionId', VInt(Ses));
  HSet(R.O, 'SI', VInt(Ses));
  HSet(R.O, 'CPU', VNum(RoundAway(Cpu / 100.0 * 100) / 100));
  HSet(R.O, '_Table', VStr('WS(M)=WSM;CPU(s)=CPU;Id;SI;ProcessName'));
  ProcObj := R;
End;

Procedure ProcList(Var L : TList);
Var S, Pid, Thr, Mem, Ses, Cpu : LongInt; Nm : AnsiString;
Begin
  ListInit(L);
  For S := 0 To 63 Do
    If PlatProcInfo(S, Pid, Thr, Mem, Ses, Cpu, Nm) Then
      If Pid > 0 Then ListAdd(L, ProcObj(Pid, Thr, Mem, Ses, Cpu, Nm));
End;

Procedure DoGetProcess(Const B : TVal; Var Out : TList);
Var L, R : TList; Names : TStrArr; NN, K, J, Id : LongInt; Hit : Boolean; Ix : Array Of LongInt; Ids : TStrArr; NI : LongInt;
Begin
  ProcList(L);
  NN := BStrs(B, 'Name', Names);
  NI := BStrs(B, 'Id', Ids);
  ListInit(R);
  For K := 0 To L.N - 1 Do
  Begin
    Hit := (NN = 0) And (NI = 0);
    For J := 0 To NN - 1 Do If WildMatch(Names[J], ToStr(HGetV(L.A[K].O, 'ProcessName')), False) Then Hit := True;
    Id := ToInt(HGetV(L.A[K].O, 'Id'));
    For J := 0 To NI - 1 Do If ToIntDef(VStr(Ids[J]), -1) = Id Then Hit := True;
    If Hit Then ListAdd(R, L.A[K]);
  End;
  For J := 0 To NN - 1 Do
    If Not HasWild(Names[J]) Then
    Begin
      Hit := False;
      For K := 0 To R.N - 1 Do If SameText(Names[J], ToStr(HGetV(R.A[K].O, 'ProcessName'))) Then Hit := True;
      If Not Hit Then
        WriteErr('Impossible de trouver un processus nomm'#130' ' + #174 + ' ' + Names[J] + ' ' + #175 + '.',
          'ProcessCommandException', 'NoProcessFoundForGivenName', 'ObjectNotFound', VStr(Names[J]));
    End;
  For J := 0 To NI - 1 Do
  Begin
    Hit := False;
    For K := 0 To R.N - 1 Do If ToInt(HGetV(R.A[K].O, 'Id')) = ToIntDef(VStr(Ids[J]), -1) Then Hit := True;
    If Not Hit Then
      WriteErr('Impossible de trouver un processus ayant l''identificateur ' + Ids[J] + '.', 'ProcessCommandException',
        'NoProcessFoundForGivenId', 'ObjectNotFound', VStr(Ids[J]));
  End;
  SetLength(Ix, R.N + 1);
  SortList(R, VStr('ProcessName'), False, False, Ix);
  For K := 0 To R.N - 1 Do ListAdd(Out, R.A[Ix[K]]);
End;

Procedure DoStopProcess(Const B : TVal; Var Inp : TList; Var Out : TList);
Var L : TList; Ids, Names : TStrArr; NI, NN, K, J, Id : LongInt; Targets : TList; Hit : Boolean;
Begin
  ListInit(Targets);
  ProcList(L);
  NI := BStrs(B, 'Id', Ids);
  NN := BStrs(B, 'Name', Names);
  For K := 0 To Inp.N - 1 Do
    If IsType(Inp.A[K], tnProc) Then ListAdd(Targets, Inp.A[K])
    Else If IsNumV(Inp.A[K]) Then
    Begin
      SetLength(Ids, NI + 1);
      Ids[NI] := ToStr(Inp.A[K]);
      Inc(NI);
    End;
  For J := 0 To NI - 1 Do
  Begin
    Hit := False;
    For K := 0 To L.N - 1 Do
      If ToInt(HGetV(L.A[K].O, 'Id')) = ToIntDef(VStr(Ids[J]), -1) Then
      Begin
        ListAdd(Targets, L.A[K]);
        Hit := True;
      End;
    If Not Hit Then
      WriteErr('Impossible de trouver un processus ayant l''identificateur ' + Ids[J] + '.', 'ProcessCommandException',
        'NoProcessFoundForGivenId', 'ObjectNotFound', VStr(Ids[J]));
  End;
  For J := 0 To NN - 1 Do
  Begin
    Hit := False;
    For K := 0 To L.N - 1 Do
      If WildMatch(Names[J], ToStr(HGetV(L.A[K].O, 'ProcessName')), False) Then
      Begin
        ListAdd(Targets, L.A[K]);
        Hit := True;
      End;
    If Not Hit Then
      WriteErr('Impossible de trouver un processus nomm'#130' ' + #174 + ' ' + Names[J] + ' ' + #175 + '.',
        'ProcessCommandException', 'NoProcessFoundForGivenName', 'ObjectNotFound', VStr(Names[J]));
  End;
  For K := 0 To Targets.N - 1 Do
  Begin
    Id := ToInt(HGetV(Targets.A[K].O, 'Id'));
    If Id = PlatPid Then
    Begin
      WriteErr('Zero PowerSheller ne peut pas arr'#136'ter son propre processus.', 'InvalidOperationException',
        'CouldNotStopProcess', 'CloseError', Targets.A[K]);
      Continue;
    End;
    If Not PlatKill(Id) Then
      WriteErr('Impossible d''arr'#136'ter le processus ' + IStr(Id) + '.', 'ProcessCommandException', 'CouldNotStopProcess',
        'CloseError', Targets.A[K])
    Else If BSw(B, 'PassThru') Then ListAdd(Out, Targets.A[K]);
  End;
End;

Function FullPathOfOpt(Const P : AnsiString) : AnsiString;
Begin
  If P = '' Then FullPathOfOpt := '' Else FullPathOfOpt := FullPathOf(P);
End;

{ lance un programme sans attendre }
Function PlatStart(Const Cmd : AnsiString; Var Pid : LongInt) : Boolean;
{$IFDEF OS2PC}
Var PInfo : Array[0..3] Of LongInt; Zc : AnsiString; Ok, R : LongInt;
{$ENDIF}
Begin
  Pid := 0;
{$IFDEF OS2PC}
  Zc := Cmd + #0;
  PInfo[0] := 0; PInfo[1] := 0; PInfo[2] := 0; PInfo[3] := 0;
  Ok := KCreateProcess(0, LongInt(@Zc[1]), 0, 0, 0, 0, 0, 0, 0, LongInt(@PInfo[0]));
  If Ok = 0 Then
  Begin
    PlatStart := False;
    Exit;
  End;
  Pid := PInfo[2];
  R := KCloseHandle(PInfo[0]);
  PlatStart := True;
{$ELSE}
  PlatStart := fpSystem(Cmd + ' &') <> -1;
{$ENDIF}
End;

Procedure DoStartProcess(Const B : TVal; Var Out : TList);
Var Path, Cmd, Sv : AnsiString; ArgL2 : TStrArr; NA, K, Code, Err, Pid : LongInt; Ok : Boolean; AL : TArgList;
Begin
  Path := BStr(B, 'FilePath');
  If Not HasPathChars(Path) Or Not FileExistsP(FullPathOf(Path)) Then
  Begin
    Cmd := FindExternal(Path);
    If Cmd = '' Then
    Begin
      If FileExistsP(FullPathOf(Path)) Then Cmd := FullPathOf(Path)
      Else
      Begin
        WriteErr('Impossible d''ex'#130'cuter cette commande en raison de l''erreur : Le fichier sp'#130'cifi'#130' est introuvable (' +
          Path + ').', 'InvalidOperationException', 'InvalidOperationException', 'InvalidOperation', VStr(Path));
        Exit;
      End;
    End;
    Path := Cmd;
  End
  Else Path := FullPathOf(Path);
  NA := BStrs(B, 'ArgumentList', ArgL2);
  AL.N := 0;
  For K := 0 To NA - 1 Do ArgAdd(AL, '', VStr(ArgL2[K]), True, False);
  Cmd := ExtCmdLine(Path, AL);
  Sv := '';
  If BHas(B, 'WorkingDirectory') Then
  Begin
    Sv := CurDirP;
    SetLoc(BStr(B, 'WorkingDirectory'));
  End;
  Try
    If BSw(B, 'Wait') Or BHas(B, 'RedirectStandardOutput') Or BHas(B, 'RedirectStandardInput') Then
    Begin
      Ok := PlatRun(Cmd, FullPathOfOpt(BStr(B, 'RedirectStandardInput')), FullPathOfOpt(BStr(B, 'RedirectStandardOutput')),
        Code, Err);
      Pid := 0;
      If Ok Then ExitCodeV := Code;
    End
    Else Ok := PlatStart(Cmd, Pid);
  Finally
    If Sv <> '' Then SetLoc(Sv);
  End;
  If Not Ok Then
  Begin
    WriteErr('Impossible de lancer ' + #174 + ' ' + Path + ' ' + #175 + '.', 'InvalidOperationException',
      'InvalidOperationException', 'InvalidOperation', VStr(Path));
    Exit;
  End;
  If BSw(B, 'PassThru') Then ListAdd(Out, ProcObj(Pid, 1, 0, 0, 0, Path));
End;

Procedure DoWaitProcess(Const B : TVal; Var Inp : TList);
Var Ids : TStrArr; NI, K, J, Pid, Thr, Mem, Ses, Cpu, S, Tmo, T0 : LongInt; Nm : AnsiString; Alive : Boolean;
Begin
  NI := BStrs(B, 'Id', Ids);
  For K := 0 To Inp.N - 1 Do
    If IsType(Inp.A[K], tnProc) Then
    Begin
      SetLength(Ids, NI + 1);
      Ids[NI] := ToStr(HGetV(Inp.A[K].O, 'Id'));
      Inc(NI);
    End;
  Tmo := BInt(B, 'Timeout', -1);
  T0 := PlatTicks;
  For J := 0 To NI - 1 Do
    Repeat
      Alive := False;
      For S := 0 To 63 Do
        If PlatProcInfo(S, Pid, Thr, Mem, Ses, Cpu, Nm) And (Pid = ToIntDef(VStr(Ids[J]), -1)) Then Alive := True;
      If Alive Then
      Begin
        CheckBreak;
        PlatSleep(200);
      End;
      If (Tmo >= 0) And (PlatTicks - T0 > Tmo * 1000) Then Exit;
    Until Not Alive;
End;

{ ---------- informations sur le systeme ---------- }

Function TzName : AnsiString;
Begin
  TzName := PlatGetEnv('TZ');
  If TzName = '' Then TzName := 'UTC';
End;

Function CompInfoObj : TVal;
Var R : TVal; Tot, Fr : LongInt; Up : LongInt;
Begin
  PlatMem(Tot, Fr);
  Up := PlatUptime;
  R := VObjNew('ZeroPowerSheller.Commands.ComputerInfo');
  HSet(R.O, 'OsName', VStr('OS2-Zero'));
  HSet(R.O, 'OsType', VStr('OS/2 (compatible Warp 3 et 4)'));
  HSet(R.O, 'OsVersion', VStr('4.0'));
  HSet(R.O, 'OsBuildNumber', VStr('2026'));
  HSet(R.O, 'OsArchitecture', VStr('32 bits'));
  HSet(R.O, 'OsLanguage', VStr('fr-CA'));
  HSet(R.O, 'OsLocalDateTime', VDate(DateNow));
  HSet(R.O, 'OsLastBootUpTime', VDate(DateNow - Up / 86400.0));
  HSet(R.O, 'OsUptime', VSpan(Up * 1000.0));
  HSet(R.O, 'OsTotalVisibleMemorySize', VInt(Tot));
  HSet(R.O, 'OsFreePhysicalMemory', VInt(Fr));
  HSet(R.O, 'OsSystemDrive', VStr('C:'));
  HSet(R.O, 'OsSystemDirectory', VStr('C:\'));
  HSet(R.O, 'OsBootDevice', VStr(''));
  HSet(R.O, 'CsName', VStr(MachineName));
  HSet(R.O, 'CsUserName', VStr(UserName));
  HSet(R.O, 'CsManufacturer', VStr('Inconnu'));
  HSet(R.O, 'CsModel', VStr('PC compatible IBM'));
  HSet(R.O, 'CsSystemType', VStr('x86-based PC'));
  HSet(R.O, 'CsProcessors', VStr('Processeur x86 32 bits'));
  HSet(R.O, 'CsNumberOfProcessors', VInt(1));
  HSet(R.O, 'CsNumberOfLogicalProcessors', VInt(1));
  HSet(R.O, 'CsTotalPhysicalMemory', VNumI(Tot * 1024.0));
  HSet(R.O, 'CsDomain', VStr('WORKGROUP'));
  HSet(R.O, 'TimeZone', VStr(TzName));
  HSet(R.O, 'KeyboardLayout', VStr('fr-CA'));
  HSet(R.O, 'BiosManufacturer', VStr('Inconnu'));
  HSet(R.O, 'ShellName', VStr('Zero PowerSheller 1.0'));
  CompInfoObj := R;
End;

Procedure DoGetComputerInfo(Const B : TVal; Var Out : TList);
Var R, F : TVal; Pats : TStrArr; NP, K, J : LongInt;
Begin
  R := CompInfoObj;
  NP := BStrs(B, 'Property', Pats);
  If NP = 0 Then
  Begin
    HSet(R.O, '_List', VBool(True));
    ListAdd(Out, R);
    Exit;
  End;
  F := NewPSObj;
  For K := 0 To R.O^.N - 1 Do
    For J := 0 To NP - 1 Do
      If WildMatch(Pats[J], R.O^.Keys[K], False) Then
      Begin
        HSet(F.O, R.O^.Keys[K], R.O^.Items[K]);
        Break;
      End;
  ListAdd(Out, F);
End;

Procedure DoGetWmi(Const B : TVal; Var Out : TList);
Var C : AnsiString; R : TVal; Tot, Fr, K, M : LongInt; Sz, Fs : Double; L : TList; Info : Array[0..15] Of LongInt;
    Desc, Cn : AnsiString; Props : TStrArr; NP, J : LongInt;

  Procedure Emit(Const X : TVal);
  Var F : TVal; Q, P : LongInt;
  Begin
    If NP = 0 Then
    Begin
      ListAdd(Out, X);
      Exit;
    End;
    F := NewPSObj;
    For Q := 0 To X.O^.N - 1 Do
      For P := 0 To NP - 1 Do
        If WildMatch(Props[P], X.O^.Keys[Q], False) Then HSet(F.O, X.O^.Keys[Q], X.O^.Items[Q]);
    ListAdd(Out, F);
  End;

Begin
  { Get-WmiObject range la classe sous Class, Get-CimInstance sous
    ClassName (premier nom de leurs parametres) : lire les deux }
  Cn := BStr(B, 'Class');
  If Cn = '' Then Cn := BStr(B, 'ClassName');
  C := UpStr(Cn);
  NP := BStrs(B, 'Property', Props);
  PlatMem(Tot, Fr);
  If (C = 'WIN32_OPERATINGSYSTEM') Or (C = 'CIM_OPERATINGSYSTEM') Then
  Begin
    R := VObjNew('System.Management.ManagementObject#root\cimv2\Win32_OperatingSystem');
    HSet(R.O, 'SystemDirectory', VStr('C:\'));
    HSet(R.O, 'Organization', VStr(''));
    HSet(R.O, 'BuildNumber', VStr('2026'));
    HSet(R.O, 'RegisteredUser', VStr(UserName));
    HSet(R.O, 'SerialNumber', VStr(''));
    HSet(R.O, 'Version', VStr('4.0'));
    HSet(R.O, 'Caption', VStr('OS2-Zero'));
    HSet(R.O, 'CSName', VStr(MachineName));
    HSet(R.O, 'OSArchitecture', VStr('32 bits'));
    HSet(R.O, 'TotalVisibleMemorySize', VInt(Tot));
    HSet(R.O, 'FreePhysicalMemory', VInt(Fr));
    HSet(R.O, 'LastBootUpTime', VDate(DateNow - PlatUptime / 86400.0));
    HSet(R.O, 'LocalDateTime', VDate(DateNow));
    HSet(R.O, '_Table', VStr('SystemDirectory;Organization;BuildNumber;RegisteredUser;SerialNumber;Version'));
    Emit(R);
  End
  Else If C = 'WIN32_COMPUTERSYSTEM' Then
  Begin
    R := VObjNew('System.Management.ManagementObject#root\cimv2\Win32_ComputerSystem');
    HSet(R.O, 'Name', VStr(MachineName));
    HSet(R.O, 'PrimaryOwnerName', VStr(UserName));
    HSet(R.O, 'Domain', VStr('WORKGROUP'));
    HSet(R.O, 'TotalPhysicalMemory', VNumI(Tot * 1024.0));
    HSet(R.O, 'Model', VStr('PC compatible IBM'));
    HSet(R.O, 'Manufacturer', VStr('Inconnu'));
    HSet(R.O, 'NumberOfProcessors', VInt(1));
    HSet(R.O, 'UserName', VStr(UserName));
    HSet(R.O, '_Table', VStr('Name;PrimaryOwnerName;Domain;TotalPhysicalMemory;Model;Manufacturer'));
    Emit(R);
  End
  Else If C = 'WIN32_PROCESSOR' Then
  Begin
    R := VObjNew('System.Management.ManagementObject#root\cimv2\Win32_Processor');
    HSet(R.O, 'DeviceID', VStr('CPU0'));
    HSet(R.O, 'Name', VStr('Processeur x86 32 bits'));
    HSet(R.O, 'Manufacturer', VStr('Inconnu'));
    HSet(R.O, 'NumberOfCores', VInt(1));
    HSet(R.O, 'NumberOfLogicalProcessors', VInt(1));
    HSet(R.O, 'AddressWidth', VInt(32));
    HSet(R.O, '_Table', VStr('DeviceID;Name;Manufacturer;NumberOfCores;AddressWidth'));
    Emit(R);
  End
  Else If (C = 'WIN32_LOGICALDISK') Or (C = 'CIM_LOGICALDISK') Then
  Begin
{$IFDEF OS2PC}
    M := PlatDrives;
{$ELSE}
    M := 4;
{$ENDIF}
    For K := 0 To 25 Do
      If (M And (1 Shl K)) <> 0 Then
      Begin
        R := VObjNew('System.Management.ManagementObject#root\cimv2\Win32_LogicalDisk');
        HSet(R.O, 'DeviceID', VStr(Chr(65 + K) + ':'));
        If K < 2 Then HSet(R.O, 'DriveType', VInt(2)) Else HSet(R.O, 'DriveType', VInt(3));
{$IFDEF OS2PC}
        If K >= 2 Then Sz := DriveSize(K + 1, Fs) Else Begin Sz := 0; Fs := 0; End;
        If K >= 2 Then HSet(R.O, 'VolumeName', VStr(VolLabel(K))) Else HSet(R.O, 'VolumeName', VStr(''));
{$ELSE}
        Sz := DriveSize(0, Fs);
        HSet(R.O, 'VolumeName', VStr(''));
{$ENDIF}
        HSet(R.O, 'ProviderName', VStr(''));
        HSet(R.O, 'FreeSpace', VNumI(Fs));
        HSet(R.O, 'Size', VNumI(Sz));
        HSet(R.O, '_Table', VStr('DeviceID;DriveType;ProviderName;VolumeName;Size;FreeSpace'));
        Emit(R);
      End;
  End
  Else If C = 'WIN32_PROCESS' Then
  Begin
    ProcList(L);
    For K := 0 To L.N - 1 Do
    Begin
      R := VObjNew('System.Management.ManagementObject#root\cimv2\Win32_Process');
      HSet(R.O, 'ProcessName', HGetV(L.A[K].O, 'Path'));
      HSet(R.O, 'Name', HGetV(L.A[K].O, 'Path'));
      HSet(R.O, 'ProcessId', HGetV(L.A[K].O, 'Id'));
      HSet(R.O, 'ThreadCount', HGetV(L.A[K].O, 'Threads'));
      HSet(R.O, 'WorkingSetSize', HGetV(L.A[K].O, 'WorkingSet'));
      HSet(R.O, 'SessionId', HGetV(L.A[K].O, 'SessionId'));
      HSet(R.O, '_Table', VStr('ProcessId;Name;ThreadCount;WorkingSetSize'));
      Emit(R);
    End;
  End
  Else If C = 'WIN32_BIOS' Then
  Begin
    R := VObjNew('System.Management.ManagementObject#root\cimv2\Win32_BIOS');
    HSet(R.O, 'SMBIOSBIOSVersion', VStr(''));
    HSet(R.O, 'Manufacturer', VStr('Inconnu'));
    HSet(R.O, 'Name', VStr('BIOS du PC'));
    HSet(R.O, 'SerialNumber', VStr(''));
    HSet(R.O, 'Version', VStr(''));
    HSet(R.O, '_Table', VStr('SMBIOSBIOSVersion;Manufacturer;Name;SerialNumber;Version'));
    Emit(R);
  End
  Else If (C = 'WIN32_NETWORKADAPTERCONFIGURATION') Then
  Begin
    PlatIpInfo(Info, Desc);
    R := VObjNew('System.Management.ManagementObject#root\cimv2\Win32_NetworkAdapterConfiguration');
    HSet(R.O, 'Description', VStr(Desc));
    HSet(R.O, 'IPAddress', VStr(HostIpStr(Info[1])));
    HSet(R.O, 'IPSubnet', VStr(HostIpStr(Info[2])));
    HSet(R.O, 'DefaultIPGateway', VStr(HostIpStr(Info[3])));
    HSet(R.O, 'DNSServerSearchOrder', VStr(HostIpStr(Info[4])));
    HSet(R.O, 'DHCPEnabled', VBool(Info[5] <> 0));
    HSet(R.O, 'MACAddress', VStr(ReplaceAll(MacOf(Desc), '-', ':', False)));
    HSet(R.O, 'IPEnabled', VBool(True));
    HSet(R.O, '_List', VBool(True));
    Emit(R);
  End
  Else
    WriteErr('Classe non valide ' + #174 + ' ' + Cn + ' ' + #175 + ' (classes connues : Win32_OperatingSystem, ' +
      'Win32_ComputerSystem, Win32_Processor, Win32_LogicalDisk, Win32_Process, Win32_BIOS, Win32_NetworkAdapterConfiguration).',
      'ManagementException', 'GetWMIManagementException', 'InvalidType', VStr(C));
  If J = 0 Then ;
End;

Procedure DoGetUptime(Const B : TVal; Var Out : TList);
Var Up : LongInt;
Begin
  Up := PlatUptime;
  If BSw(B, 'Since') Then ListAdd(Out, VDate(DateNow - Up / 86400.0))
  Else ListAdd(Out, VSpan(Up * 1000.0));
End;

Procedure DoGetTimeZone(Const B : TVal; Var Out : TList);
Var R : TVal;
Begin
  R := VObjNew('System.TimeZoneInfo');
  HSet(R.O, 'Id', VStr(TzName));
  HSet(R.O, 'DisplayName', VStr('(UTC) ' + TzName));
  HSet(R.O, 'StandardName', VStr(TzName));
  HSet(R.O, 'DaylightName', VStr(TzName));
  HSet(R.O, 'BaseUtcOffset', VSpan(0));
  HSet(R.O, 'SupportsDaylightSavingTime', VBool(False));
  HSet(R.O, '_List', VBool(True));
  ListAdd(Out, R);
End;

Procedure DoGetCulture(Var Out : TList);
Var R : TVal;
Begin
  R := VObjNew('System.Globalization.CultureInfo');
  HSet(R.O, 'LCID', VInt(3084));
  HSet(R.O, 'Name', VStr('fr-CA'));
  HSet(R.O, 'DisplayName', VStr('Fran'#135'ais (Canada)'));
  HSet(R.O, 'TwoLetterISOLanguageName', VStr('fr'));
  HSet(R.O, '_Table', VStr('LCID;Name;DisplayName'));
  ListAdd(Out, R);
End;

{ ---------- presse-papiers ---------- }

Procedure DoGetClipboard(Const B : TVal; Var Out : TList);
Var S : AnsiString; L : TStrArr; K, N : LongInt;
Begin
  S := TextIn(PlatClipGet);
  If BSw(B, 'Raw') Then
  Begin
    ListAdd(Out, VStr(S));
    Exit;
  End;
  If S = '' Then Exit;
  SplitLines(S, L);
  N := Length(L);
  If (N > 0) And (L[N - 1] = '') Then Dec(N);
  For K := 0 To N - 1 Do ListAdd(Out, VStr(L[K]));
End;

Procedure DoSetClipboard(Const B : TVal; Var Inp : TList; Var Out : TList);
Var L : TList; S : AnsiString; K : LongInt;
Begin
  ListInit(L);
  If BHas(B, 'Value') Then ListAddEnum(L, BGet(B, 'Value'))
  Else For K := 0 To Inp.N - 1 Do ListAddEnum(L, Inp.A[K]);
  S := '';
  For K := 0 To L.N - 1 Do
  Begin
    If K > 0 Then S := S + #13#10;
    S := S + ToStr(L.A[K]);
  End;
  If BSw(B, 'Append') Then S := PlatClipGet + #13#10 + S;
  PlatClipSet(S);
  If BSw(B, 'PassThru') Then For K := 0 To L.N - 1 Do ListAdd(Out, L.A[K]);
End;

{ ==================================================================== }
{ Partie 15 - Aide, applets diverses, table des applets, repartition   }
{ ==================================================================== }

Procedure SleepMs(Ms : LongInt);
Var T0, D : LongInt;
Begin
  T0 := PlatTicks;
  While True Do
  Begin
    D := Ms - (PlatTicks - T0);
    If D <= 0 Then Break;
    If D > 50 Then D := 50;
    PlatSleep(D);
    BreakCnt := 1023;
    CheckBreak;
  End;
End;

{ ---------- aide ---------- }

Function ExamplesOf(Const U : AnsiString) : AnsiString;
Begin
  If U = 'GET-CHILDITEM' Then
    ExamplesOf := 'Get-ChildItem C:\ -Filter *.EXE' + #10 + 'dir -Recurse -Include *.PS1 | Select-Object FullName, Length' + #10 +
      'Get-ChildItem | Where-Object Length -gt 100000 | Sort-Object Length -Descending | Format-Table Name, Length'
  Else If U = 'WHERE-OBJECT' Then
    ExamplesOf := 'Get-Process | Where-Object { $_.WS -gt 1MB }' + #10 + '1..20 | ? { $_ % 3 -eq 0 }' + #10 +
      'Get-ChildItem | Where-Object Extension -eq ''.TXT'''
  Else If U = 'FOREACH-OBJECT' Then
    ExamplesOf := '1..5 | ForEach-Object { $_ * $_ }' + #10 + 'Get-ChildItem | % Name' + #10 +
      'Get-Content LISTE.TXT | ForEach-Object -Begin { $n = 0 } -Process { $n++ } -End { $n }'
  Else If U = 'SELECT-OBJECT' Then
    ExamplesOf := 'Get-Process | Select-Object -First 5 Id, ProcessName' + #10 +
      'Get-ChildItem | Select-Object Name, @{Name=''Ko''; Expression={ [math]::Round($_.Length / 1KB, 1) }}'
  Else If U = 'SORT-OBJECT' Then
    ExamplesOf := 'Get-ChildItem | Sort-Object Length -Descending' + #10 + '5, 3, 9, 1 | Sort-Object -Unique'
  Else If U = 'INVOKE-WEBREQUEST' Then
    ExamplesOf := '$r = Invoke-WebRequest http://10.0.2.2:8000/' + #10 + '$r.StatusCode; $r.Content' + #10 +
      'Invoke-WebRequest https://example.com -OutFile C:\PAGE.HTM'
  Else If U = 'INVOKE-RESTMETHOD' Then
    ExamplesOf := '$d = Invoke-RestMethod http://10.0.2.2:8000/donnees.json' + #10 + '$d.nom' + #10 +
      'Invoke-RestMethod -Uri http://serveur/api -Method Post -Body (@{a=1} | ConvertTo-Json) -ContentType application/json'
  Else If U = 'GET-CONTENT' Then
    ExamplesOf := 'Get-Content C:\CONFIG.SYS' + #10 + 'Get-Content C:\CONFIG.SYS -TotalCount 5' + #10 + 'gc journal.txt -Tail 10'
  Else If U = 'SELECT-STRING' Then
    ExamplesOf := 'Select-String -Path C:\*.TXT -Pattern ''erreur''' + #10 + 'Get-Content C:\CONFIG.SYS | sls ''^DEVICE'''
  Else If U = 'GET-FILEHASH' Then
    ExamplesOf := 'Get-FileHash C:\ZPSHELL.EXE' + #10 + 'Get-FileHash C:\CONFIG.SYS -Algorithm MD5'
  Else If U = 'COMPRESS-ARCHIVE' Then
    ExamplesOf := 'Compress-Archive -Path C:\DOCS -DestinationPath C:\DOCS.ZIP' + #10 + 'Expand-Archive C:\DOCS.ZIP -DestinationPath C:\COPIE'
  Else If U = 'TEST-CONNECTION' Then
    ExamplesOf := 'Test-Connection 10.0.2.2 -Count 2' + #10 + 'Test-Connection 10.0.2.2 -Quiet'
  Else If U = 'CONVERTTO-JSON' Then
    ExamplesOf := '@{ nom = ''OS2-Zero''; version = 4 } | ConvertTo-Json' + #10 + 'Get-Process | Select Id, ProcessName | ConvertTo-Json -Compress'
  Else If U = 'FORMAT-TABLE' Then
    ExamplesOf := 'Get-Process | Format-Table Id, ProcessName, WS -AutoSize' + #10 + 'Get-ChildItem | ft Name, Length'
  Else If U = 'MEASURE-OBJECT' Then
    ExamplesOf := '1..10 | Measure-Object -Sum -Average -Maximum -Minimum' + #10 + 'Get-Content LIVRE.TXT | Measure-Object -Line -Word -Character'
  Else ExamplesOf := '';
End;

Procedure HelpOverview(Var Out : TList);
Begin
  OutLines(
    #10'RUBRIQUE' + #10 +
    '    Zero PowerSheller - aide' + #10#10 +
    'DESCRIPTION COURTE' + #10 +
    '    Zero PowerSheller est l''interpr'#130'teur de commandes '#133' objets d''OS2-Zero : les commandes' + #10 +
    '    (applets) produisent des objets, que le tube (|) passe '#133' la commande suivante.' + #10#10 +
    'DESCRIPTION LONGUE' + #10 +
    '    Get-Help <nom>            aide d''une applet (ex. Get-Help Get-ChildItem)' + #10 +
    '    Get-Help <nom> -Examples  exemples' + #10 +
    '    Get-Command               liste des applets, fonctions et alias' + #10 +
    '    Get-Command *Item*        applets dont le nom contient Item' + #10 +
    '    Get-Alias                 alias (dir, ls, cd, cat, %, ?...)' + #10 +
    '    Get-Member                propri'#130't'#130's et m'#130'thodes d''un objet ($x | Get-Member)' + #10 +
    '    Get-Help about_Langage    le langage (variables, op'#130'rateurs, boucles, fonctions)' + #10 +
    '    Get-Help about_Tubes      le tube d''objets et la mise en forme' + #10 +
    '    Get-Help about_Touches    '#130'dition de la ligne de commande' + #10#10 +
    'EXEMPLES' + #10 +
    '    Get-ChildItem C:\ | Where-Object Length -gt 100KB | Sort-Object Length | Format-Table Name, Length' + #10 +
    '    Get-Process | Select-Object -First 5' + #10 +
    '    (Invoke-WebRequest http://10.0.2.2:8000/).Content' + #10 +
    '    1..10 | ForEach-Object { $_ * 2 } | Measure-Object -Sum' + #10 +
    '    .\SCRIPT.PS1   ex'#130'cute un script ; CMD.EXE /C DIR   ex'#130'cute un programme' + #10, Out);
End;

Procedure HelpTopic(Const U : AnsiString; Var Out : TList);
Begin
  If (U = 'ABOUT_LANGAGE') Or (U = 'ABOUT_LANGUAGE') Or (U = 'ABOUT_OPERATORS') Or (U = 'ABOUT_VARIABLES') Then
    OutLines(
      #10'RUBRIQUE' + #10'    about_Langage' + #10#10 +
      'VARIABLES' + #10 +
      '    $x = 5 ; $nom = "OS2-Zero" ; $t = @(1, 2, 3) ; $h = @{ a = 1; b = 2 } ; [int]$n = "42"' + #10 +
      '    $env:PATH, $null, $true, $false, $_ ou $PSItem, $args, $LASTEXITCODE, $?, $Error, $PWD, $HOME' + #10 +
      '    Cha'#140'nes : ''litt'#130'rale'' et "d'#130'velopp'#130'e $x $($x + 1)" ; cha'#140'nes ici @" ... "@' + #10#10 +
      'OP'#144'RATEURS' + #10 +
      '    + - * / % ++ -- += -= *= /= %= ..   -eq -ne -gt -ge -lt -le -like -notlike -match -notmatch' + #10 +
      '    -replace -split -join -contains -notcontains -in -notin -is -isnot -as -f -and -or -xor -not !' + #10 +
      '    -band -bor -bxor -bnot -shl -shr  ; op'#130'rateurs c (-ceq...) et i (-ieq...) ; ?: ?? ??=' + #10#10 +
      'INSTRUCTIONS' + #10 +
      '    if (...) { } elseif (...) { } else { }    switch [-regex|-wildcard|-exact] (...) { ... }' + #10 +
      '    for (...;...;...) { }   foreach ($x in $liste) { }   while (...) { }   do { } while/until (...)' + #10 +
      '    break, continue, return, exit, throw, try { } catch [type] { } finally { }, trap { }' + #10 +
      '    function Nom { param([int]$a = 1, [switch]$b) ... }   filter Nom { ... }   & { bloc } , . .\script.ps1' + #10, Out)
  Else If (U = 'ABOUT_TUBES') Or (U = 'ABOUT_PIPELINES') Then
    OutLines(
      #10'RUBRIQUE' + #10'    about_Tubes' + #10#10 +
      '    Chaque applet re'#135'oit les objets de la pr'#130'c'#130'dente : Get-ChildItem | Where-Object Length -gt 1KB' + #10 +
      '    Le dernier objet du tube est affich'#130' en tableau (4 propri'#130't'#130's au plus) ou en liste.' + #10 +
      '    Format-Table, Format-List et Format-Wide choisissent la vue ; Out-File, Out-String, > et >>' + #10 +
      '    envoient le texte dans un fichier ou une cha'#140'ne. Un programme externe re'#135'oit du texte.' + #10, Out)
  Else If (U = 'ABOUT_TOUCHES') Or (U = 'ABOUT_KEYS') Then
    OutLines(
      #10'RUBRIQUE' + #10'    about_Touches' + #10#10 +
      '    Fl'#138'ches haut/bas : historique ; gauche/droite, D'#130'but, Fin : d'#130'placement ; Suppr, Retour arri'#138're' + #10 +
      '    Tab : compl'#138'te le nom d''une applet, d''un param'#138'tre, d''une variable ou d''un fichier' + #10 +
      '    '#144'chap : efface la ligne ; Ctrl+C : interrompt la commande en cours' + #10, Out)
  Else
    WriteErr('Get-Help n''a trouv'#130' aucune aide pour ' + #174 + ' ' + U + ' ' + #175 + '.', 'HelpNotFoundException',
      'HelpNotFound', 'ResourceUnavailable', VStr(U));
End;

{ texte coupe aux espaces, chaque ligne en retrait de Ind colonnes }
Function WrapText(Const S : AnsiString; Ind, Width : LongInt) : AnsiString;
Var R, Line, W : AnsiString; K, A : LongInt;
Begin
  If Width < Ind + 20 Then Width := Ind + 20;
  R := '';
  Line := '';
  K := 1;
  While K <= Length(S) Do
  Begin
    While (K <= Length(S)) And (S[K] = ' ') Do Inc(K);
    A := K;
    While (K <= Length(S)) And (S[K] <> ' ') Do Inc(K);
    W := Copy(S, A, K - A);
    If W = '' Then Break;
    If (Line <> '') And (Ind + Length(Line) + 1 + Length(W) > Width) Then
    Begin
      R := R + Spaces(Ind) + Line + #10;
      Line := W;
    End
    Else If Line = '' Then Line := W
    Else Line := Line + ' ' + W;
  End;
  If Line <> '' Then R := R + Spaces(Ind) + Line;
  WrapText := R;
End;

Procedure DoGetHelp(Const B : TVal; Var Out : TList);
Var Nm, U, S, Al, Ex : AnsiString; Id, K, Fi : LongInt; Lines : TStrArr;
Begin
  Nm := BStr(B, 'Name');
  If Nm = '' Then
  Begin
    HelpOverview(Out);
    Exit;
  End;
  K := AliasFind(Nm);
  If K >= 0 Then Nm := AliasT[K];
  U := UpStr(Nm);
  If Copy(U, 1, 6) = 'ABOUT_' Then
  Begin
    HelpTopic(U, Out);
    Exit;
  End;
  If HasWild(Nm) Then
  Begin
    For Id := 0 To CmdN - 1 Do
      If WildMatch(Nm, CmdNames[Id], False) Then ListAdd(Out, VStr(PadR(CmdNames[Id], 26) + CmdDescs[Id]));
    Exit;
  End;
  Id := CmdletFind(U);
  If Id < 0 Then
  Begin
    Fi := FuncFind(Nm);
    If Fi >= 0 Then
    Begin
      OutLines(#10'NOM'#10'    ' + Funcs[Fi].Name + #10#10'SYNTAXE'#10'    ' + Funcs[Fi].Name + ' (fonction d'#130'finie par l''utilisateur)' +
        #10#10'D'#144'FINITION'#10, Out);
      SplitLines(Funcs[Fi].Src, Lines);
      For K := 0 To Length(Lines) - 1 Do ListAdd(Out, VStr('    ' + Lines[K]));
      Exit;
    End;
    WriteErr('Get-Help n''a trouv'#130' aucune aide pour ' + #174 + ' ' + Nm + ' ' + #175 + '. Utilisez Get-Command pour la liste des commandes.',
      'HelpNotFoundException', 'HelpNotFound', 'ResourceUnavailable', VStr(Nm));
    Exit;
  End;
  Al := '';
  For K := 0 To NAlias - 1 Do
    If SameText(AliasT[K], CmdNames[Id]) And (AliasN[K] <> '') Then
    Begin
      If Al <> '' Then Al := Al + ', ';
      Al := Al + AliasN[K];
    End;
  Ex := ExamplesOf(UpStr(CmdNames[Id]));
  If BSw(B, 'Examples') Then
  Begin
    S := #10'NOM'#10'    ' + CmdNames[Id] + #10#10'EXEMPLES'#10;
    If Ex = '' Then S := S + '    (aucun exemple pour cette applet)'#10
    Else S := S + '    PS C:\> ' + ReplaceAll(Ex, #10, #10'    PS C:\> ', False) + #10;
    OutLines(S, Out);
    Exit;
  End;
  S := #10'NOM'#10'    ' + CmdNames[Id] + #10#10'R'#144'SUM'#144#10 + WrapText(CmdDescs[Id], 4, ScreenCols - 1) +
    #10#10'SYNTAXE'#10 + WrapText(SyntaxOf(Id), 4, ScreenCols - 1) + #10#10'ALIAS'#10;
  If Al = '' Then S := S + '    Aucun' + #10 Else S := S + '    ' + Al + #10;
  If (Ex <> '') And (BSw(B, 'Full') Or BSw(B, 'Detailed')) Then
    S := S + #10'EXEMPLES'#10'    PS C:\> ' + ReplaceAll(Ex, #10, #10'    PS C:\> ', False) + #10;
  S := S + #10'REMARQUES'#10'    Pour les exemples, tapez : Get-Help ' + CmdNames[Id] + ' -Examples' + #10;
  OutLines(S, Out);
End;

{ ---------- applets diverses ---------- }

Procedure DoWriteHost(Const B : TVal; Var Inp : TList; HasInput : Boolean);
Var L : TList; S, Sep : AnsiString; K, Fg, Bg : LongInt; V : TVal;

  Function HostText(Const X : TVal) : AnsiString;
  Var Q : LongInt; R : AnsiString;
  Begin
    If X.K = vkArr Then
    Begin
      R := '';
      For Q := 0 To X.O^.N - 1 Do
      Begin
        If Q > 0 Then R := R + Sep;
        R := R + HostText(X.O^.Items[Q]);
      End;
      HostText := R;
    End
    Else If X.K = vkHash Then HostText := 'System.Collections.Hashtable'
    Else HostText := ToStr(X);
  End;

Begin
  If BHas(B, 'Separator') Then Sep := BStr(B, 'Separator') Else Sep := ' ';
  ListInit(L);
  If BHas(B, 'Object') Then
  Begin
    V := BGet(B, 'Object');
    S := HostText(V);
  End
  Else
  Begin
    S := '';
    For K := 0 To Inp.N - 1 Do
    Begin
      If K > 0 Then S := S + Sep;
      S := S + HostText(Inp.A[K]);
    End;
  End;
  Fg := -1; Bg := -1;
  If BHas(B, 'ForegroundColor') Then Fg := ColorOf(BStr(B, 'ForegroundColor'));
  If BHas(B, 'BackgroundColor') Then Bg := ColorOf(BStr(B, 'BackgroundColor'));
  If PrefOf('InformationPreference') = 'IGNORE' Then Exit;
  HostWrite(S, Fg, Bg, Not BSw(B, 'NoNewline'));
  If HasInput Then ;
End;

Procedure DoWriteError(Const B : TVal);
Var Msg, Cat, Id : AnsiString; E, Rec : TVal;
Begin
  If BHas(B, 'ErrorRecord') Then
  Begin
    Rec := BGet(B, 'ErrorRecord');
    If IsType(Rec, tnErr) Then
    Begin
      Msg := ToStr(Rec);
      WriteErr(Msg, 'WriteErrorException', ToStr(GetMember(Rec, 'FullyQualifiedErrorId')), 'NotSpecified', NullV);
      Exit;
    End;
  End;
  Msg := BStr(B, 'Message');
  If BHas(B, 'Exception') Then
  Begin
    E := BGet(B, 'Exception');
    If Msg = '' Then Msg := ToStr(E);
  End;
  Cat := BStr(B, 'Category');
  If Cat = '' Then Cat := 'NotSpecified';
  Id := BStr(B, 'ErrorId');
  If Id = '' Then Id := 'ZeroPowerSheller.Commands.WriteErrorException';
  WriteErr(Msg, 'WriteErrorException', Id, Cat, BGet(B, 'TargetObject'));
End;

Procedure DoReadHost(Const B : TVal; Var Out : TList);
Var P, S : AnsiString; L : TStrArr; K, N : LongInt;
Begin
  N := BStrs(B, 'Prompt', L);
  P := '';
  For K := 0 To N - 1 Do
  Begin
    If K > 0 Then P := P + ' ';
    P := P + L[K];
  End;
  If P <> '' Then P := P + ': ';
  OutDefaultFlush;
  S := HostReadLine(P, BSw(B, 'AsSecureString') Or BSw(B, 'MaskInput'));
  ListAdd(Out, VStr(S));
End;

Procedure DoTee(Const B : TVal; Var Inp : TList; Var Out : TList);
Var K : LongInt; P, Txt : AnsiString; L : TList;
Begin
  InpFlat(Inp, L);
  If BHas(B, 'FilePath') Or BHas(B, 'LiteralPath') Then
  Begin
    P := BStr(B, 'FilePath');
    If P = '' Then P := BStr(B, 'LiteralPath');
    Txt := OutStringOf(L, 120);
    If Not WriteFileStr(FullPathOf(P), EncodeOut(Txt, BStr(B, 'Encoding')), BSw(B, 'Append')) Then
      WriteErr('Impossible d'''#130'crire dans le fichier ' + #174 + ' ' + P + ' ' + #175 + '.', 'IOException',
        'FileOpenFailure', 'OpenError', VStr(P));
  End;
  If BHas(B, 'Variable') Then ScSet(CurScope, BStr(B, 'Variable'), ListToVal(L));
  For K := 0 To L.N - 1 Do ListAdd(Out, L.A[K]);
End;

Procedure DoHistory(Const B : TVal; Var Out : TList);
Var K, A, Cnt : LongInt; R : TVal; Ids : TStrArr; NI, J : LongInt;
Begin
  NI := BStrs(B, 'Id', Ids);
  If NI > 0 Then
  Begin
    For J := 0 To NI - 1 Do
    Begin
      K := ToIntDef(VStr(Ids[J]), 0) - 1;
      If (K < 0) Or (K >= NHist) Then Continue;
      R := VObjNew('ZeroPowerSheller.Commands.HistoryInfo');
      HSet(R.O, 'Id', VInt(K + 1));
      HSet(R.O, 'CommandLine', VStr(HistArr[K]));
      HSet(R.O, '_Table', VStr('Id;CommandLine'));
      R.O^.Data := HistArr[K];
      ListAdd(Out, R);
    End;
    Exit;
  End;
  Cnt := BInt(B, 'Count', 32);
  A := NHist - Cnt;
  If A < 0 Then A := 0;
  For K := A To NHist - 1 Do
  Begin
    R := VObjNew('ZeroPowerSheller.Commands.HistoryInfo');
    HSet(R.O, 'Id', VInt(K + 1));
    HSet(R.O, 'CommandLine', VStr(HistArr[K]));
    HSet(R.O, '_Table', VStr('Id;CommandLine'));
    R.O^.Data := HistArr[K];
    ListAdd(Out, R);
  End;
End;

Procedure NotSupported(Const Cmd : AnsiString);
Begin
  WriteErr('L''applet de commande ' + Cmd + ' n''est pas prise en charge par Zero PowerSheller sur OS2-Zero.',
    'PSNotSupportedException', 'NotSupported', 'NotImplemented', NullV);
End;

Procedure DoGetVerb(Var Out : TList);
Const
  Verbs : Array[0..23] Of String[12] = ('Add', 'Clear', 'Copy', 'Enter', 'Exit', 'Find', 'Format', 'Get', 'Join', 'Move',
    'New', 'Pop', 'Push', 'Remove', 'Rename', 'Select', 'Set', 'Split', 'Compress', 'Expand', 'Invoke', 'Measure', 'Test', 'Wait');
  Groups : Array[0..23] Of String[16] = ('Common', 'Common', 'Common', 'Common', 'Common', 'Common', 'Common', 'Common',
    'Common', 'Common', 'Common', 'Common', 'Common', 'Common', 'Common', 'Common', 'Common', 'Common', 'Data', 'Data',
    'Lifecycle', 'Diagnostic', 'Diagnostic', 'Lifecycle');
Var K : LongInt; R : TVal;
Begin
  For K := 0 To 23 Do
  Begin
    R := VObjNew('System.Management.Automation.VerbInfo');
    HSet(R.O, 'Verb', VStr(Verbs[K]));
    HSet(R.O, 'Group', VStr(Groups[K]));
    HSet(R.O, '_Table', VStr('Verb;Group'));
    ListAdd(Out, R);
  End;
End;

Procedure DoGetPSProvider(Var Out : TList);
Const
  Nm : Array[0..4] Of String[12] = ('Alias', 'Environment', 'FileSystem', 'Function', 'Variable');
  Dr : Array[0..4] Of String[12] = ('{Alias}', '{Env}', '{C, D, ...}', '{Function}', '{Variable}');
Var K : LongInt; R : TVal;
Begin
  For K := 0 To 4 Do
  Begin
    R := VObjNew('System.Management.Automation.ProviderInfo');
    HSet(R.O, 'Name', VStr(Nm[K]));
    HSet(R.O, 'Capabilities', VStr('ShouldProcess'));
    HSet(R.O, 'Drives', VStr(Dr[K]));
    HSet(R.O, '_Table', VStr('Name;Capabilities;Drives'));
    ListAdd(Out, R);
  End;
End;

Procedure DoGetError(Const B : TVal; Var Out : TList);
Var E, X, R : TVal; N, K : LongInt;
Begin
  If Not VarFind('Error', E) Or (E.K <> vkArr) Or (E.O^.N = 0) Then Exit;
  N := BInt(B, 'Newest', 1);
  If N > E.O^.N Then N := E.O^.N;
  For K := 0 To N - 1 Do
  Begin
    X := E.O^.Items[K];
    R := NewPSObj;
    HSet(R.O, 'Exception', GetMember(X, 'Exception'));
    HSet(R.O, 'Message', VStr(ToStr(X)));
    HSet(R.O, 'CategoryInfo', GetMember(X, 'CategoryInfo'));
    HSet(R.O, 'FullyQualifiedErrorId', GetMember(X, 'FullyQualifiedErrorId'));
    HSet(R.O, 'InvocationInfo', GetMember(X, 'InvocationInfo'));
    HSet(R.O, 'ScriptStackTrace', GetMember(X, 'ScriptStackTrace'));
    HSet(R.O, '_List', VBool(True));
    ListAdd(Out, R);
  End;
End;

{ ---------- table des applets ---------- }

Const
  SpWild = 'Path,PSPath=0;LiteralPath,LP';

Procedure InitCmdlets;
Begin
  CmdN := 0;
  RegCmd(cmWriteOutput, 'Write-Output', 'InputObject=0*;NoEnumerate!', 'Envoie les objets au tube (ou '#133' l'''#130'cran).');
  RegCmd(cmWriteHost, 'Write-Host', 'Object=0*;NoNewline!;Separator;ForegroundColor,FG;BackgroundColor,BG',
    #144'crit du texte '#133' l'''#130'cran, en couleur.');
  RegCmd(cmWriteError, 'Write-Error', 'Message,Msg=0*;Category;ErrorId;TargetObject;Exception;ErrorRecord;RecommendedAction',
    #144'crit une erreur (non terminale).');
  RegCmd(cmWriteWarning, 'Write-Warning', 'Message,Msg=0*', #144'crit un avertissement (en jaune).');
  RegCmd(cmWriteVerbose, 'Write-Verbose', 'Message,Msg=0*', #144'crit un message d'#130'taill'#130' (-Verbose).');
  RegCmd(cmWriteDebug, 'Write-Debug', 'Message,Msg=0*', #144'crit un message de d'#130'bogage.');
  RegCmd(cmWriteInformation, 'Write-Information', 'MessageData,Msg,Message=0*;Tags', #144'crit un message d''information.');
  RegCmd(cmWriteProgress, 'Write-Progress', 'Activity=0;Status=1;Id=2;PercentComplete;SecondsRemaining;CurrentOperation;ParentId;Completed!',
    'Affiche une barre de progression (sans effet).');
  RegCmd(cmReadHost, 'Read-Host', 'Prompt=0*;AsSecureString!;MaskInput!', 'Lit une ligne au clavier.');
  RegCmd(cmClearHost, 'Clear-Host', '', 'Efface l'''#130'cran.');
  RegCmd(cmOutHost, 'Out-Host', 'InputObject;Paging!', 'Affiche les objets '#133' l'''#130'cran.');
  RegCmd(cmOutHost, 'Out-Default', 'InputObject;Transcript!', 'Affiche les objets '#133' l'''#130'cran (sortie par d'#130'faut).');
  RegCmd(cmOutNull, 'Out-Null', 'InputObject', 'Ignore les objets re'#135'us.');
  RegCmd(cmOutString, 'Out-String', 'InputObject;Width;Stream!;NoNewline!', 'Convertit les objets en texte.');
  RegCmd(cmOutFile, 'Out-File', 'FilePath,Path=0;Encoding=1;Append!;Force!;NoClobber!;Width;NoNewline!;InputObject;LiteralPath',
    'Envoie la sortie mise en forme dans un fichier.');
  RegCmd(cmOutGridView, 'Out-GridView', 'InputObject;Title;PassThru!;Wait!;OutputMode', 'Affiche les objets en tableau.');
  RegCmd(cmOutPrinter, 'Out-Printer', 'Name=0;InputObject', 'Imprime (non pris en charge).');
  RegCmd(cmFormatTable, 'Format-Table', 'Property=0*;AutoSize!;HideTableHeaders!;Wrap!;GroupBy;View;InputObject;Force!',
    'Met en forme les objets en tableau.');
  RegCmd(cmFormatList, 'Format-List', 'Property=0*;GroupBy;View;InputObject;Force!', 'Met en forme les objets en liste.');
  RegCmd(cmFormatWide, 'Format-Wide', 'Property=0;Column;AutoSize!;GroupBy;InputObject;Force!', 'Met en forme les objets sur plusieurs colonnes.');
  RegCmd(cmFormatHex, 'Format-Hex', 'Path=0;LiteralPath;InputObject;Encoding;Count;Offset;Raw!', 'Affiche des octets en hexad'#130'cimal.');
  RegCmd(cmForEach, 'ForEach-Object', 'Process=0*;Begin;End;MemberName;ArgumentList,Args;InputObject;RemainingScripts;Parallel;ThrottleLimit',
    'Ex'#130'cute un bloc pour chaque objet du tube.');
  RegCmd(cmWhere, 'Where-Object', 'FilterScript,Property=0;Value=1;EQ!;NE!;GT!;GE!;LT!;LE!;Like!;NotLike!;Match!;NotMatch!;' +
    'Contains!;NotContains!;In!;NotIn!;Is!;IsNot!;CEQ!;CNE!;CLike!;CMatch!;Not!;InputObject', 'Filtre les objets du tube.');
  RegCmd(cmSelect, 'Select-Object', 'Property=0*;ExcludeProperty;ExpandProperty;First;Last;Skip;SkipLast;Unique!;Index;InputObject;Wait!',
    'Choisit des objets ou des propri'#130't'#130's.');
  RegCmd(cmSort, 'Sort-Object', 'Property=0*;Descending!;Unique!;CaseSensitive!;Top;Bottom;Stable!;InputObject;Culture',
    'Trie les objets.');
  RegCmd(cmGroup, 'Group-Object', 'Property=0*;NoElement!;AsHashTable!;AsString!;CaseSensitive!;InputObject;Culture',
    'Regroupe les objets selon une propri'#130't'#130'.');
  RegCmd(cmMeasure, 'Measure-Object', 'Property=0*;Sum!;Average!;Maximum!;Minimum!;Line!;Word!;Character!;AllStats!;' +
    'StandardDeviation!;IgnoreWhiteSpace!;InputObject', 'Calcule des statistiques (nombre, somme, moyenne...).');
  RegCmd(cmCompare, 'Compare-Object', 'ReferenceObject=0;DifferenceObject=1;Property;IncludeEqual!;ExcludeDifferent!;PassThru!;' +
    'SyncWindow;CaseSensitive!;Culture', 'Compare deux ensembles d''objets.');
  RegCmd(cmTee, 'Tee-Object', 'FilePath=0;LiteralPath;Variable;Append!;Encoding;InputObject', 'Enregistre la sortie et la passe au tube.');
  RegCmd(cmGetMember, 'Get-Member', 'Name=0*;MemberType,Type;Static!;Force!;View;InputObject', 'Affiche les propri'#130't'#130's et m'#130'thodes des objets.');
  RegCmd(cmAddMember, 'Add-Member', 'MemberType,Type=0;Name=1;Value=2;SecondValue=3;NotePropertyName;NotePropertyValue;' +
    'NotePropertyMembers;TypeName;PassThru!;Force!;InputObject', 'Ajoute une propri'#130't'#130' ou une m'#130'thode '#133' un objet.');
  RegCmd(cmNewObject, 'New-Object', 'TypeName=0;ArgumentList,Args=1*;Property;ComObject;Strict!', 'Cr'#130'e un objet.');
  RegCmd(cmGetUnique, 'Get-Unique', 'AsString!;OnType!;CaseInsensitive!;InputObject', 'Supprime les doublons d''une liste tri'#130'e.');
  RegCmd(cmSelectString, 'Select-String', 'Pattern=0;Path=1;LiteralPath;InputObject;SimpleMatch!;CaseSensitive!;NotMatch!;' +
    'AllMatches!;Context;Quiet!;List!;Raw!;Include;Exclude;Encoding;NoEmphasis!', 'Cherche du texte (expressions r'#130'guli'#138'res) dans des cha'#140'nes ou des fichiers.');
  RegCmd(cmGetRandom, 'Get-Random', 'Maximum,Max=0;Minimum,Min;Count;InputObject;SetSeed;Shuffle!', 'Rend un nombre ou un objet au hasard.');
  RegCmd(cmMeasureCommand, 'Measure-Command', 'Expression=0;InputObject', 'Mesure le temps d''ex'#130'cution d''un bloc.');
  RegCmd(cmInvokeCommand, 'Invoke-Command', 'ScriptBlock=0;ArgumentList,Args=1*;InputObject;NoNewScope!;ComputerName,cn',
    'Ex'#130'cute un bloc de script.');
  RegCmd(cmInvokeExpression, 'Invoke-Expression', 'Command=0', 'Ex'#130'cute le texte d''une commande.');
  RegCmd(cmStartSleep, 'Start-Sleep', 'Seconds,s=0;Milliseconds,ms;Duration', 'Attend un certain temps.');
  RegCmd(cmGetDate, 'Get-Date', 'Date=0;Format;UFormat;Year;Month;Day;Hour;Minute;Second;Millisecond;DisplayHint;AsUTC!',
    'Rend la date et l''heure.');
  RegCmd(cmSetDate, 'Set-Date', 'Date=0;Adjust;DisplayHint', 'Change la date (non pris en charge).');
  RegCmd(cmNewTimeSpan, 'New-TimeSpan', 'Start=0;End=1;Days;Hours;Minutes;Seconds;Milliseconds', 'Cr'#130'e une dur'#130'e (TimeSpan).');
  RegCmd(cmGetVariable, 'Get-Variable', 'Name=0*;ValueOnly!;Scope;Include;Exclude', 'Affiche les variables.');
  RegCmd(cmSetVariable, 'Set-Variable', 'Name=0;Value=1;Scope;Option;PassThru!;Force!;Visibility;Description', 'Donne une valeur '#133' une variable.');
  RegCmd(cmNewVariable, 'New-Variable', 'Name=0;Value=1;Scope;Option;PassThru!;Force!;Visibility;Description', 'Cr'#130'e une variable.');
  RegCmd(cmRemoveVariable, 'Remove-Variable', 'Name=0*;Scope;Force!;Include;Exclude', 'Supprime une variable.');
  RegCmd(cmClearVariable, 'Clear-Variable', 'Name=0*;Scope;Force!;PassThru!', 'Vide une variable.');
  RegCmd(cmGetAlias, 'Get-Alias', 'Name=0*;Definition;Scope;Exclude', 'Affiche les alias.');
  RegCmd(cmSetAlias, 'Set-Alias', 'Name=0;Value=1;Scope;Option;Force!;PassThru!;Description', 'Cr'#130'e ou change un alias.');
  RegCmd(cmNewAlias, 'New-Alias', 'Name=0;Value=1;Scope;Option;Force!;PassThru!;Description', 'Cr'#130'e un alias.');
  RegCmd(cmRemoveAlias, 'Remove-Alias', 'Name=0*;Scope;Force!', 'Supprime un alias.');
  RegCmd(cmGetCommand, 'Get-Command', 'Name=0*;CommandType,Type;Module;Syntax!;ListImported!;Verb;Noun;All!', 'Liste les commandes.');
  RegCmd(cmGetHelp, 'Get-Help', 'Name=0;Full!;Detailed!;Examples!;Parameter;Online!;ShowWindow!;Category', 'Affiche l''aide (en fran'#135'ais).');
  RegCmd(cmGetHistory, 'Get-History', 'Id=0;Count=1', 'Affiche l''historique des commandes.');
  RegCmd(cmClearHistory, 'Clear-History', 'Id=0;Count', 'Efface l''historique.');
  RegCmd(cmInvokeHistory, 'Invoke-History', 'Id=0', 'R'#130'ex'#130'cute une commande de l''historique.');
  RegCmd(cmGetHost, 'Get-Host', '', 'Rend l''objet $Host.');
  RegCmd(cmGetCulture, 'Get-Culture', 'Name=0;ListAvailable!', 'Rend la culture (fr-CA).');
  RegCmd(cmGetCulture, 'Get-UICulture', '', 'Rend la culture de l''interface (fr-CA).');
  RegCmd(cmGetLocation, 'Get-Location', 'PSProvider;PSDrive;Stack!', 'Rend le r'#130'pertoire courant.');
  RegCmd(cmSetLocation, 'Set-Location', 'Path=0;LiteralPath;PassThru!;StackName', 'Change de r'#130'pertoire courant.');
  RegCmd(cmPushLocation, 'Push-Location', 'Path=0;LiteralPath;PassThru!;StackName', 'Empile le r'#130'pertoire courant et change de r'#130'pertoire.');
  RegCmd(cmPopLocation, 'Pop-Location', 'PassThru!;StackName', 'Revient au r'#130'pertoire empil'#130'.');
  RegCmd(cmGetChildItem, 'Get-ChildItem', 'Path,PSPath=0;Filter=1;LiteralPath,LP;Include;Exclude;Recurse,s!;Depth;Force!;Name!;' +
    'Directory,ad,d!;File,af!;Hidden,h!;Attributes;FollowSymlink!;ReadOnly!;System!', 'Liste le contenu d''un r'#130'pertoire.');
  RegCmd(cmGetItem, 'Get-Item', 'Path,PSPath=0*;LiteralPath,LP;Force!;Filter;Include;Exclude;Stream', 'Rend un fichier ou un r'#130'pertoire.');
  RegCmd(cmGetItemProperty, 'Get-ItemProperty', 'Path,PSPath=0;Name=1;LiteralPath', 'Rend les propri'#130't'#130's d''un '#130'l'#130'ment.');
  RegCmd(cmNewItem, 'New-Item', 'Path=0*;Name;ItemType,Type;Value;Force!', 'Cr'#130'e un fichier ou un r'#130'pertoire.');
  RegCmd(cmMkdir, 'mkdir', 'Path=0*;Name;Force!;Value', 'Cr'#130'e un r'#130'pertoire.');
  RegCmd(cmRemoveItem, 'Remove-Item', 'Path=0*;LiteralPath,LP;Recurse,r!;Force!;Include;Exclude;Filter', 'Supprime des fichiers ou des r'#130'pertoires.');
  RegCmd(cmCopyItem, 'Copy-Item', 'Path=0;Destination=1;LiteralPath,LP;Recurse!;Force!;PassThru!;Filter;Include;Exclude;Container!',
    'Copie des fichiers ou des r'#130'pertoires.');
  RegCmd(cmMoveItem, 'Move-Item', 'Path=0;Destination=1;LiteralPath,LP;Force!;PassThru!;Filter;Include;Exclude', 'D'#130'place des fichiers ou des r'#130'pertoires.');
  RegCmd(cmRenameItem, 'Rename-Item', 'Path=0;NewName=1;LiteralPath;Force!;PassThru!', 'Renomme un fichier ou un r'#130'pertoire.');
  RegCmd(cmTestPath, 'Test-Path', 'Path=0*;LiteralPath,LP;PathType,Type;IsValid!;Filter;Include;Exclude;OlderThan;NewerThan',
    'Indique si un chemin existe.');
  RegCmd(cmResolvePath, 'Resolve-Path', 'Path=0*;LiteralPath;Relative!', 'Rend le chemin complet (jokers r'#130'solus).');
  RegCmd(cmConvertPath, 'Convert-Path', 'Path=0*;LiteralPath', 'Rend le chemin complet en texte.');
  RegCmd(cmSplitPath, 'Split-Path', 'Path=0*;Leaf!;Parent!;Qualifier!;NoQualifier!;IsAbsolute!;Extension!;LeafBase!;Resolve!',
    'D'#130'coupe un chemin.');
  RegCmd(cmJoinPath, 'Join-Path', 'Path=0;ChildPath=1;AdditionalChildPath=2*;Resolve!', 'Assemble des chemins.');
  RegCmd(cmGetContent, 'Get-Content', 'Path,PSPath=0*;LiteralPath,LP;TotalCount,First,Head;Tail,Last;Raw!;Encoding;Delimiter;' +
    'ReadCount;Wait!;AsByteStream!;Filter;Include;Exclude', 'Lit le contenu d''un fichier.');
  RegCmd(cmSetContent, 'Set-Content', 'Path=0;Value=1;LiteralPath;Encoding;NoNewline!;Force!;PassThru!', #144'crit le contenu d''un fichier.');
  RegCmd(cmAddContent, 'Add-Content', 'Path=0;Value=1;LiteralPath;Encoding;NoNewline!;Force!;PassThru!', 'Ajoute '#133' la fin d''un fichier.');
  RegCmd(cmClearContent, 'Clear-Content', 'Path=0*;LiteralPath;Force!', 'Vide un fichier.');
  RegCmd(cmGetFileHash, 'Get-FileHash', 'Path=0;LiteralPath;Algorithm=1;InputStream', 'Calcule l''empreinte d''un fichier (SHA256, SHA1, MD5).');
  RegCmd(cmCompressArchive, 'Compress-Archive', 'Path=0;DestinationPath=1;LiteralPath;CompressionLevel;Update!;Force!;PassThru!',
    'Cr'#130'e une archive ZIP.');
  RegCmd(cmExpandArchive, 'Expand-Archive', 'Path=0;DestinationPath=1;LiteralPath;Force!;PassThru!', 'Extrait une archive ZIP.');
  RegCmd(cmGetClipboard, 'Get-Clipboard', 'Raw!;Format;TextFormatType', 'Lit le presse-papiers.');
  RegCmd(cmSetClipboard, 'Set-Clipboard', 'Value=0*;Append!;PassThru!;AsHtml!', #144'crit dans le presse-papiers.');
  RegCmd(cmToJson, 'ConvertTo-Json', 'InputObject=0;Depth;Compress!;AsArray!;EnumsAsStrings!;EscapeHandling', 'Convertit en JSON.');
  RegCmd(cmFromJson, 'ConvertFrom-Json', 'InputObject=0;AsHashtable!;Depth;NoEnumerate!', 'Convertit du JSON en objets.');
  RegCmd(cmTestJson, 'Test-Json', 'Json=0;Schema;SchemaFile', 'V'#130'rifie un texte JSON.');
  RegCmd(cmToCsv, 'ConvertTo-Csv', 'InputObject=0;Delimiter=1;NoTypeInformation,NTI!;IncludeTypeInformation,ITI!;UseCulture!;UseQuotes;NoHeader!',
    'Convertit en CSV.');
  RegCmd(cmFromCsv, 'ConvertFrom-Csv', 'InputObject=0;Delimiter=1;Header;UseCulture!', 'Convertit du CSV en objets.');
  RegCmd(cmExportCsv, 'Export-Csv', 'Path=0;Delimiter=1;LiteralPath;NoTypeInformation,NTI!;IncludeTypeInformation,ITI!;Append!;' +
    'Encoding;Force!;NoClobber!;UseCulture!;UseQuotes;NoHeader!;InputObject', #144'crit un fichier CSV.');
  RegCmd(cmImportCsv, 'Import-Csv', 'Path=0;Delimiter=1;LiteralPath;Header;Encoding;UseCulture!', 'Lit un fichier CSV.');
  RegCmd(cmToHtml, 'ConvertTo-Html', 'Property=0*;Title;Head;Body;PreContent;PostContent;Fragment!;As;CssUri;InputObject;Charset;Meta',
    'Convertit en page HTML.');
  RegCmd(cmFromStringData, 'ConvertFrom-StringData', 'StringData=0;Delimiter', 'Convertit des lignes nom=valeur en table.');
  RegCmd(cmConvertToXml, 'ConvertTo-Xml', 'InputObject=0;Depth;As;NoTypeInformation!', 'Convertit en XML (non pris en charge).');
  RegCmd(cmJoinString, 'Join-String', 'Property=0;Separator=1;OutputPrefix;OutputSuffix;SingleQuote!;DoubleQuote!;FormatString;InputObject',
    'Assemble les objets en une cha'#140'ne.');
  RegCmd(cmNewGuid, 'New-Guid', '', 'Cr'#130'e un identificateur unique (GUID).');
  RegCmd(cmGetProcess, 'Get-Process', 'Name,ProcessName=0*;Id;IncludeUserName!;Module!', 'Liste les processus.');
  RegCmd(cmStopProcess, 'Stop-Process', 'Id=0*;Name,ProcessName;Force!;PassThru!;InputObject', 'Arr'#136'te des processus.');
  RegCmd(cmStartProcess, 'Start-Process', 'FilePath=0;ArgumentList,Args=1*;Wait!;PassThru!;WorkingDirectory;NoNewWindow!;' +
    'RedirectStandardOutput;RedirectStandardInput;RedirectStandardError;WindowStyle;Verb;UseNewEnvironment!', 'Lance un programme.');
  RegCmd(cmWaitProcess, 'Wait-Process', 'Name=0*;Id;Timeout;InputObject', 'Attend la fin d''un processus.');
  RegCmd(cmInvokeItem, 'Invoke-Item', 'Path=0*;LiteralPath', 'Ouvre un fichier avec son programme.');
  RegCmd(cmGetComputerInfo, 'Get-ComputerInfo', 'Property=0*', 'Informations sur l''ordinateur et le syst'#138'me.');
  RegCmd(cmGetWmiObject, 'Get-WmiObject', 'Class,ClassName=0;Property=1;Filter;ComputerName,cn;Namespace;Query', 'Objets de gestion (classes Win32_* principales).');
  RegCmd(cmGetCim, 'Get-CimInstance', 'ClassName,Class=0;Property;Filter;ComputerName,cn;Namespace;Query', 'Objets de gestion (classes Win32_* principales).');
  RegCmd(cmGetPSDrive, 'Get-PSDrive', 'Name=0*;PSProvider;Scope', 'Liste les lecteurs.');
  RegCmd(cmGetVolume, 'Get-Volume', 'DriveLetter=0', 'Liste les volumes et leur espace libre.');
  RegCmd(cmGetDisk, 'Get-Disk', 'Number=0;FriendlyName', 'D'#130'crit le disque (partiel).');
  RegCmd(cmGetUptime, 'Get-Uptime', 'Since!', 'Temps '#130'coul'#130' depuis le d'#130'marrage.');
  RegCmd(cmGetTimeZone, 'Get-TimeZone', 'Name=0;Id;ListAvailable!', 'Fuseau horaire.');
  RegCmd(cmGetService, 'Get-Service', 'Name=0*;DisplayName;Exclude', 'Services (aucun sur OS2-Zero).');
  RegCmd(cmGetEventLog, 'Get-EventLog', 'LogName=0;Newest;EntryType', 'Journaux d'''#130'v'#130'nements (non pris en charge).');
  RegCmd(cmRestartComputer, 'Restart-Computer', 'Force!;ComputerName', 'Red'#130'marre l''ordinateur (non pris en charge).');
  RegCmd(cmStopComputer, 'Stop-Computer', 'Force!;ComputerName', 'Arr'#136'te l''ordinateur (non pris en charge).');
  RegCmd(cmTestConnection, 'Test-Connection', 'TargetName,ComputerName,cn=0*;Count;Quiet!;TimeoutSeconds;Delay;BufferSize;Ping!;IPv4!;Source',
    'Envoie des '#130'chos ICMP (ping).');
  RegCmd(cmTestNetConnection, 'Test-NetConnection', 'ComputerName,RemoteAddress,cn=0;Port;CommonTCPPort=1;InformationLevel;TraceRoute!',
    'Teste une connexion (ping ou port TCP).');
  RegCmd(cmResolveDns, 'Resolve-DnsName', 'Name=0;Type=1;Server;DnsOnly!', 'R'#130'sout un nom DNS.');
  RegCmd(cmGetNetIPAddress, 'Get-NetIPAddress', 'IPAddress=0;AddressFamily;InterfaceAlias;InterfaceIndex', 'Adresses IP de l''ordinateur.');
  RegCmd(cmGetNetIPConfig, 'Get-NetIPConfiguration', 'InterfaceAlias=0;Detailed!;All!', 'Configuration IP.');
  RegCmd(cmGetNetAdapter, 'Get-NetAdapter', 'Name=0;Physical!', 'Cartes r'#130'seau.');
  RegCmd(cmInvokeWebRequest, 'Invoke-WebRequest', 'Uri,Url=0;Method;Body;ContentType;Headers;OutFile;UseBasicParsing!;UserAgent;' +
    'TimeoutSec;SkipCertificateCheck!;PassThru!;MaximumRedirection;InFile;Form;SkipHttpErrorCheck!;SessionVariable;WebSession;Credential',
    'T'#130'l'#130'charge une page Web (HTTP, HTTPS).');
  RegCmd(cmInvokeRestMethod, 'Invoke-RestMethod', 'Uri,Url=0;Method;Body;ContentType;Headers;OutFile;UseBasicParsing!;UserAgent;' +
    'TimeoutSec;SkipCertificateCheck!;PassThru!;MaximumRedirection;InFile;Form;SkipHttpErrorCheck!;StatusCodeVariable;' +
    'ResponseHeadersVariable;SessionVariable;WebSession;Credential', 'Appelle un service Web (JSON converti en objets).');
  RegCmd(cmSetStrictMode, 'Set-StrictMode', 'Version=0;Off!', 'Mode strict (accept'#130', sans effet).');
  RegCmd(cmGetExecPolicy, 'Get-ExecutionPolicy', 'Scope;List!', 'Strat'#130'gie d''ex'#130'cution (Unrestricted).');
  RegCmd(cmSetExecPolicy, 'Set-ExecutionPolicy', 'ExecutionPolicy=0;Scope;Force!', 'Strat'#130'gie d''ex'#130'cution (sans effet).');
  RegCmd(cmImportModule, 'Import-Module', 'Name=0*;Force!;PassThru!;Global!', 'Modules (les applets sont int'#130'gr'#130'es).');
  RegCmd(cmGetModule, 'Get-Module', 'Name=0*;ListAvailable!;All!', 'Modules charg'#130's.');
  RegCmd(cmUpdateHelp, 'Update-Help', 'Module=0;Force!', 'L''aide est int'#130'gr'#130'e (sans effet).');
  RegCmd(cmGetVerb, 'Get-Verb', 'Verb=0*;Group', 'Verbes approuv'#130's.');
  RegCmd(cmGetPSProvider, 'Get-PSProvider', 'PSProvider=0*', 'Fournisseurs.');
  RegCmd(cmGetError, 'Get-Error', 'Newest=0;InputObject', 'D'#130'tail de la derni'#138're erreur.');
  RegCmd(cmStartTranscript, 'Start-Transcript', 'Path=0;Append!;Force!', 'Transcription (non prise en charge).');
  RegCmd(cmStopTranscript, 'Stop-Transcript', '', 'Transcription (non prise en charge).');
  RegCmd(cmMore, 'more', 'InputObject=0*', 'Affiche page par page.');
  RegCmd(cmGetPSCallStack, 'Get-PSCallStack', '', 'Pile des appels (partielle).');
End;

Procedure InitAliases;
Const
  A1 : Array[0..59] Of String[8] = ('%', '?', 'ac', 'cat', 'cd', 'chdir', 'clc', 'clear', 'cls', 'clv', 'compare', 'copy',
    'cp', 'cpi', 'curl', 'cvpa', 'del', 'diff', 'dir', 'echo', 'epcsv', 'erase', 'fhx', 'fl', 'foreach', 'ft', 'fw', 'gal',
    'gc', 'gcb', 'gci', 'gcm', 'gdr', 'ghy', 'gi', 'gl', 'gm', 'gp', 'gps', 'group', 'gu', 'gv', 'gwmi', 'gcim', 'h',
    'history', 'iex', 'icm', 'ipcsv', 'irm', 'iwr', 'kill', 'ls', 'man', 'md', 'measure', 'mi', 'move', 'mv', 'nal');
  T1 : Array[0..59] Of String[24] = ('ForEach-Object', 'Where-Object', 'Add-Content', 'Get-Content', 'Set-Location',
    'Set-Location', 'Clear-Content', 'Clear-Host', 'Clear-Host', 'Clear-Variable', 'Compare-Object', 'Copy-Item', 'Copy-Item',
    'Copy-Item', 'Invoke-WebRequest', 'Convert-Path', 'Remove-Item', 'Compare-Object', 'Get-ChildItem', 'Write-Output',
    'Export-Csv', 'Remove-Item', 'Format-Hex', 'Format-List', 'ForEach-Object', 'Format-Table', 'Format-Wide', 'Get-Alias',
    'Get-Content', 'Get-Clipboard', 'Get-ChildItem', 'Get-Command', 'Get-PSDrive', 'Get-History', 'Get-Item', 'Get-Location',
    'Get-Member', 'Get-ItemProperty', 'Get-Process', 'Group-Object', 'Get-Unique', 'Get-Variable', 'Get-WmiObject',
    'Get-CimInstance', 'Get-History', 'Get-History', 'Invoke-Expression', 'Invoke-Command', 'Import-Csv', 'Invoke-RestMethod',
    'Invoke-WebRequest', 'Stop-Process', 'Get-ChildItem', 'Get-Help', 'mkdir', 'Measure-Object', 'Move-Item', 'Move-Item',
    'Move-Item', 'New-Alias');
  A2 : Array[0..36] Of String[6] = ('ni', 'nv', 'oh', 'popd', 'ps', 'pushd', 'pwd', 'r', 'rd', 'ren', 'ri', 'rm', 'rmdir',
    'rni', 'rv', 'rvpa', 'sal', 'saps', 'sc', 'scb', 'select', 'set', 'sl', 'sleep', 'sls', 'sort', 'spps', 'start', 'sv',
    'tee', 'type', 'where', 'wget', 'write', 'tnc', 'gip', 'help');
  T2 : Array[0..36] Of String[24] = ('New-Item', 'New-Variable', 'Out-Host', 'Pop-Location', 'Get-Process', 'Push-Location',
    'Get-Location', 'Invoke-History', 'Remove-Item', 'Rename-Item', 'Remove-Item', 'Remove-Item', 'Remove-Item', 'Rename-Item',
    'Remove-Variable', 'Resolve-Path', 'Set-Alias', 'Start-Process', 'Set-Content', 'Set-Clipboard', 'Select-Object',
    'Set-Variable', 'Set-Location', 'Start-Sleep', 'Select-String', 'Sort-Object', 'Stop-Process', 'Start-Process',
    'Set-Variable', 'Tee-Object', 'Get-Content', 'Where-Object', 'Invoke-WebRequest', 'Write-Output', 'Test-NetConnection',
    'Get-NetIPConfiguration', 'Get-Help');
  A3 : Array[0..9] Of String[6] = ('ii', 'gin', 'gtz', 'ipmo', 'gmo', 'clhy', 'ihy', 'ogv', 'rnp', 'gerr');
  T3 : Array[0..9] Of String[24] = ('Invoke-Item', 'Get-ComputerInfo', 'Get-TimeZone', 'Import-Module', 'Get-Module',
    'Clear-History', 'Invoke-History', 'Out-GridView', 'Rename-Item', 'Get-Error');
Var K : LongInt;
Begin
  For K := 0 To 59 Do AliasSet(A1[K], T1[K]);
  For K := 0 To 36 Do AliasSet(A2[K], T2[K]);
  For K := 0 To 9 Do AliasSet(A3[K], T3[K]);
End;

{ ---------- chemins recus par le tube (ValueFromPipelineByPropertyName) ---------- }

Function PathPipeCmd(Code : LongInt) : Boolean;
Begin
  Case Code Of
    cmTestPath, cmSplitPath, cmGetItem, cmGetContent, cmRemoveItem, cmResolvePath, cmConvertPath, cmCopyItem,
    cmMoveItem, cmRenameItem, cmGetChildItem, cmGetItemProperty, cmClearContent, cmExpandArchive, cmInvokeItem,
    cmSetLocation, cmImportCsv : PathPipeCmd := True;
  Else
    PathPipeCmd := False;
  End;
End;

Function ValStrsJoin(Const V : TVal) : AnsiString;
Var K : LongInt; R : AnsiString;
Begin
  If V.K = vkArr Then
  Begin
    R := '';
    For K := 0 To V.O^.N - 1 Do
    Begin
      If K > 0 Then R := R + ', ';
      R := R + ToStr(V.O^.Items[K]);
    End;
    ValStrsJoin := R;
  End
  Else ValStrsJoin := ToStr(V);
End;

Function PathOfItem(Const X : TVal) : AnsiString;
Begin
  If X.K = vkObj Then
  Begin
    If HFind(X.O, 'FullName') >= 0 Then PathOfItem := ToStr(HGetV(X.O, 'FullName'))
    Else If HFind(X.O, 'Path') >= 0 Then PathOfItem := ToStr(HGetV(X.O, 'Path'))
    Else If HFind(X.O, 'PSPath') >= 0 Then PathOfItem := ToStr(HGetV(X.O, 'PSPath'))
    Else PathOfItem := ToStr(X);
  End
  Else PathOfItem := ToStr(X);
End;

Function WhatIfCmd(Code : LongInt) : Boolean;
Begin
  Case Code Of
    cmRemoveItem, cmCopyItem, cmMoveItem, cmRenameItem, cmNewItem, cmMkdir, cmSetContent, cmAddContent, cmClearContent,
    cmStopProcess, cmRemoveVariable, cmClearVariable, cmCompressArchive, cmExpandArchive, cmOutFile, cmExportCsv,
    cmStartProcess, cmSetClipboard, cmSetVariable, cmNewVariable, cmSetAlias, cmNewAlias, cmRemoveAlias : WhatIfCmd := True;
  Else
    WhatIfCmd := False;
  End;
End;

{ ---------- repartition ---------- }

Procedure CmdletExec(Id : LongInt; Const B : TVal; Var Inp : TList; HasInput : Boolean; Var Out : TList);
Var L, PInp : TList; K, Cols, W, T0 : LongInt; S : AnsiString; V, X : TVal; Props : TVal; A : TValArr; NA : LongInt;
  EmptyAL : TArgList;
Begin
  EmptyAL.N := 0;
  NA := 0;
  If (Id < 0) Or (Id >= CmdN) Then Exit;
  If HasInput And (Inp.N > 0) And PathPipeCmd(CmdCodes[Id]) And Not BHas(B, 'Path') And Not BHas(B, 'LiteralPath') Then
  Begin
    InpFlat(Inp, L);
    For K := 0 To L.N - 1 Do
    Begin
      V := VHashNew;
      For W := 0 To B.O^.N - 1 Do HSet(V.O, B.O^.Keys[W], B.O^.Items[W]);
      HSet(V.O, 'Path', VStr(PathOfItem(L.A[K])));
      ListInit(PInp);
      CmdletExec(Id, V, PInp, False, Out);
    End;
    Exit;
  End;
  If WhatIfCmd(CmdCodes[Id]) And (BSw(B, 'WhatIf') Or ToBool(VarGet('WhatIfPreference'))) Then
  Begin
    S := '';
    If BHas(B, 'Path') Then S := ValStrsJoin(BGet(B, 'Path'))
    Else If BHas(B, 'LiteralPath') Then S := ValStrsJoin(BGet(B, 'LiteralPath'))
    Else If BHas(B, 'Name') Then S := ValStrsJoin(BGet(B, 'Name'))
    Else If BHas(B, 'Id') Then S := ValStrsJoin(BGet(B, 'Id'))
    Else If BHas(B, 'FilePath') Then S := ValStrsJoin(BGet(B, 'FilePath'))
    Else If Inp.N > 0 Then S := PathOfItem(Inp.A[0]);
    HostLine('WhatIf : Op'#130'ration ' + #174 + ' ' + CmdNames[Id] + ' ' + #175 + ' sur la cible ' + #174 + ' ' + S + ' ' + #175 + '.');
    Exit;
  End;
  Case CmdCodes[Id] Of
    cmWriteOutput :
      For K := 0 To Inp.N - 1 Do
        If BSw(B, 'NoEnumerate') Then ListAdd(Out, Inp.A[K]) Else ListAddEnum(Out, Inp.A[K]);
    cmWriteHost : DoWriteHost(B, Inp, HasInput);
    cmWriteError : DoWriteError(B);
    cmWriteWarning :
      Begin
        S := BStr(B, 'Message');
        If (S = '') And (Inp.N > 0) Then S := ToStr(Inp.A[0]);
        WriteWarningMsg(S, B);
      End;
    cmWriteVerbose :
      If BSw(B, 'Verbose') Or (PrefOf('VerbosePreference') = 'CONTINUE') Or BoundSwitchUp('Verbose') Then
        ShowStream('COMMENTAIRES : ', BStr(B, 'Message'), ccYellow);
    cmWriteDebug :
      If BSw(B, 'Debug') Or (PrefOf('DebugPreference') = 'CONTINUE') Or BoundSwitchUp('Debug') Then
        ShowStream('D'#144'BOGUER : ', BStr(B, 'Message'), ccYellow);
    cmWriteInformation :
      If (UpStr(BStr(B, 'InformationAction')) = 'CONTINUE') Or (PrefOf('InformationPreference') = 'CONTINUE') Then
        HostLine(BStr(B, 'MessageData'));
    cmWriteProgress : ;
    cmReadHost : DoReadHost(B, Out);
    cmClearHost : HostClear;
    cmOutHost, cmOutGridView :
      Begin
        For K := 0 To Inp.N - 1 Do OutDefaultPush(Inp.A[K]);
        OutDefaultFlush;
        If BSw(B, 'PassThru') Then For K := 0 To Inp.N - 1 Do ListAdd(Out, Inp.A[K]);
      End;
    cmOutNull : ;
    cmOutString :
      Begin
        InpFlat(Inp, L);
        W := BInt(B, 'Width', 120);
        If BSw(B, 'Stream') Then OutLines(OutStringOf(L, W), Out)
        Else
        Begin
          S := OutStringOf(L, W);
          If BSw(B, 'NoNewline') Then S := ReplaceAll(S, #10, '', False);
          ListAdd(Out, VStr(S));
        End;
      End;
    cmOutFile : DoOutFile(B, Inp);
    cmOutPrinter : NotSupported('Out-Printer');
    cmFormatTable :
      Begin
        InpFlat(Inp, L);
        Props := BGet(B, 'Property');
        OutLines(FormatTableText(L, Props, Props.K <> vkNull, BSw(B, 'HideTableHeaders'), BGet(B, 'GroupBy'), ScreenCols - 1), Out);
      End;
    cmFormatList :
      Begin
        InpFlat(Inp, L);
        Props := BGet(B, 'Property');
        OutLines(FormatListText(L, Props, Props.K <> vkNull, ScreenCols - 1), Out);
      End;
    cmFormatWide :
      Begin
        InpFlat(Inp, L);
        Cols := BInt(B, 'Column', 0);
        OutLines(FormatWideText(L, BStr(B, 'Property'), Cols, ScreenCols - 1, BSw(B, 'AutoSize')), Out);
      End;
    cmFormatHex : DoFormatHex(B, Inp, Out);
    cmSelect : DoSelect(B, Inp, Out);
    cmSort : DoSort(B, Inp, Out);
    cmGroup : DoGroup(B, Inp, Out);
    cmMeasure : DoMeasure(B, Inp, Out);
    cmCompare : DoCompare(B, Out);
    cmTee : DoTee(B, Inp, Out);
    cmGetMember : DoGetMember(B, Inp, Out);
    cmAddMember : DoAddMember(B, Inp, Out);
    cmNewObject : DoNewObject(B, Out);
    cmGetUnique :
      Begin
        InpFlat(Inp, L);
        For K := 0 To L.N - 1 Do
          If (K = 0) Or Not EqVals(L.A[K], L.A[K - 1], Not BSw(B, 'CaseInsensitive')) Then ListAdd(Out, L.A[K]);
      End;
    cmSelectString : DoSelectString(B, Inp, HasInput, Out);
    cmGetRandom : DoGetRandom(B, Inp, HasInput, Out);
    cmMeasureCommand :
      Begin
        V := BGet(B, 'Expression');
        T0 := PlatTicks;
        If V.K = vkSB Then
        Begin
          If Inp.N > 0 Then
          Begin
            InpFlat(Inp, L);
            For K := 0 To L.N - 1 Do X := SBInvokeItem(V, L.A[K], True);
          End
          Else X := InvokeSBArgs(V, A, 0);
        End;
        ListAdd(Out, VSpan(PlatTicks - T0));
      End;
    cmInvokeCommand :
      Begin
        V := BGet(B, 'ScriptBlock');
        X := BGet(B, 'ArgumentList');
        NA := 0;
        If X.K = vkArr Then
        Begin
          SetLength(A, X.O^.N + 1);
          For K := 0 To X.O^.N - 1 Do A[K] := X.O^.Items[K];
          NA := X.O^.N;
        End
        Else If BHas(B, 'ArgumentList') Then
        Begin
          SetLength(A, 1);
          A[0] := X;
          NA := 1;
        End;
        If HasInput And (Inp.N > 0) Then
        Begin
          InpFlat(Inp, L);
          ScSet(CurScope, 'input', ListToArr(L));
        End;
        ListAddEnum(Out, InvokeSBArgs(V, A, NA));
      End;
    cmInvokeExpression : InvokeText(BStr(B, 'Command'), Out);
    cmStartSleep :
      Begin
        If BHas(B, 'Milliseconds') Then SleepMs(BInt(B, 'Milliseconds', 0))
        Else If BHas(B, 'Duration') Then SleepMs(Trunc(ConvertTo(BGet(B, 'Duration'), 'timespan').D))
        Else SleepMs(Trunc(ToDbl(BGet(B, 'Seconds')) * 1000));
      End;
    cmGetDate : DoGetDate(B, Out);
    cmSetDate : NotSupported('Set-Date');
    cmNewTimeSpan : DoNewTimeSpan(B, Out);
    cmGetVariable : DoGetVariable(B, Out);
    cmSetVariable : DoSetVariable(B, False, Inp, HasInput, Out);
    cmNewVariable : DoSetVariable(B, True, Inp, HasInput, Out);
    cmRemoveVariable : DoRemoveVariable(B, False);
    cmClearVariable : DoRemoveVariable(B, True);
    cmGetAlias : DoGetAlias(B, Out);
    cmSetAlias, cmNewAlias :
      Begin
        If (CmdCodes[Id] = cmNewAlias) And (AliasFind(BStr(B, 'Name')) >= 0) And Not BSw(B, 'Force') Then
          WriteErr('L''alias ' + BStr(B, 'Name') + ' existe d'#130'j'#133'.', 'SessionStateException', 'AliasAlreadyExists',
            'ResourceExists', BGet(B, 'Name'))
        Else
        Begin
          AliasSet(BStr(B, 'Name'), BStr(B, 'Value'));
          If BSw(B, 'PassThru') Then ListAdd(Out, CmdInfoObj('Alias', BStr(B, 'Name'), BStr(B, 'Value'), ''));
        End;
      End;
    cmRemoveAlias :
      Begin
        S := BStr(B, 'Name');
        If AliasFind(S) < 0 Then
          WriteErr('Impossible de trouver l''alias ' + #174 + ' ' + S + ' ' + #175 + '.', 'ItemNotFoundException',
            'ItemNotFoundException', 'ObjectNotFound', VStr(S))
        Else AliasRemove(S);
      End;
    cmGetCommand : DoGetCommand(B, Out);
    cmGetHelp : DoGetHelp(B, Out);
    cmGetHistory : DoHistory(B, Out);
    cmClearHistory : NHist := 0;
    cmInvokeHistory :
      Begin
        K := BInt(B, 'Id', NHist) - 1;
        If (K >= 0) And (K < NHist) Then
        Begin
          S := HistArr[K];
          HostLine(S);
          InvokeText(S, Out);
        End;
      End;
    cmGetHost : ListAdd(Out, VarGet('Host'));
    cmGetCulture : DoGetCulture(Out);
    cmGetLocation : ListAdd(Out, PathInfoObj(CurDirP));
    cmSetLocation : DoSetLocation(B, Out);
    cmPushLocation : DoPushLocation(B);
    cmPopLocation : DoPopLocation(B, Out);
    cmGetChildItem : DoGetChildItem(B, Out);
    cmGetItem : DoGetItem(B, Out);
    cmGetItemProperty : DoGetItemProperty(B, Out);
    cmNewItem : DoNewItem(B, False, Out);
    cmMkdir : DoNewItem(B, True, Out);
    cmRemoveItem : DoRemoveItem(B);
    cmCopyItem : DoCopyMove(B, False, Out);
    cmMoveItem : DoCopyMove(B, True, Out);
    cmRenameItem : DoRenameItem(B, Out);
    cmTestPath : DoTestPath(B, Out);
    cmResolvePath : DoResolvePath(B, False, Out);
    cmConvertPath : DoResolvePath(B, True, Out);
    cmSplitPath : DoSplitPath(B, Out);
    cmJoinPath : DoJoinPath(B, Out);
    cmGetContent : DoGetContent(B, Out);
    cmSetContent : DoSetContent(B, False, Inp, HasInput, Out);
    cmAddContent : DoSetContent(B, True, Inp, HasInput, Out);
    cmClearContent : DoClearContent(B);
    cmGetFileHash : DoGetFileHash(B, Inp, Out);
    cmCompressArchive : DoCompressArchive(B);
    cmExpandArchive : DoExpandArchive(B, Out);
    cmGetClipboard : DoGetClipboard(B, Out);
    cmSetClipboard : DoSetClipboard(B, Inp, Out);
    cmToJson : DoToJson(B, Inp, Out);
    cmFromJson : DoFromJson(B, Inp, Out);
    cmTestJson : DoTestJson(B, Inp, Out);
    cmToCsv : DoToCsv(B, Inp, Out);
    cmFromCsv : DoFromCsv(B, Inp, Out);
    cmExportCsv : DoExportCsv(B, Inp);
    cmImportCsv : DoImportCsv(B, Out);
    cmToHtml : DoToHtml(B, Inp, Out);
    cmFromStringData : DoFromStringData(B, Inp, Out);
    cmConvertToXml : NotSupported('ConvertTo-Xml');
    cmJoinString : DoJoinString(B, Inp, Out);
    cmNewGuid : ListAdd(Out, MakeGuid);
    cmGetProcess : DoGetProcess(B, Out);
    cmStopProcess : DoStopProcess(B, Inp, Out);
    cmStartProcess : DoStartProcess(B, Out);
    cmWaitProcess : DoWaitProcess(B, Inp);
    cmInvokeItem :
      Begin
        S := FullPathOf(BStr(B, 'Path'));
        If DirExistsP(S) Then SetLoc(S)
        Else If Not PlatStart(ExtCmdLine(S, EmptyAL), K) Then
          WriteErr('Impossible d''ouvrir ' + S + '.', 'InvalidOperationException', 'InvokeItem', 'InvalidOperation', VStr(S));
      End;
    cmGetComputerInfo : DoGetComputerInfo(B, Out);
    cmGetWmiObject, cmGetCim : DoGetWmi(B, Out);
    cmGetPSDrive : DoGetPSDrive(B, Out);
    cmGetVolume : DoGetVolume(B, Out);
    cmGetDisk : DoGetDisk(B, Out);
    cmGetUptime : DoGetUptime(B, Out);
    cmGetTimeZone : DoGetTimeZone(B, Out);
    cmGetService : WriteWarningMsg('OS2-Zero n''a pas de services comme Windows ; voir Get-Process.', B);
    cmGetEventLog : NotSupported('Get-EventLog');
    cmRestartComputer : NotSupported('Restart-Computer');
    cmStopComputer : NotSupported('Stop-Computer');
    cmTestConnection : DoTestConnection(B, Out);
    cmTestNetConnection : DoTestNetConnection(B, Out);
    cmResolveDns : DoResolveDns(B, Out);
    cmGetNetIPAddress : DoGetNetIPAddress(B, Out);
    cmGetNetIPConfig : DoGetNetIPConfig(B, Out);
    cmGetNetAdapter : DoGetNetAdapter(B, Out);
    cmInvokeWebRequest : DoWebRequest(B, False, Out);
    cmInvokeRestMethod : DoWebRequest(B, True, Out);
    cmSetStrictMode, cmSetExecPolicy, cmUpdateHelp : ;
    cmGetExecPolicy : ListAdd(Out, VStr('Unrestricted'));
    cmImportModule :
      Begin
        S := BStr(B, 'Name');
        If (S <> '') And FileExistsP(FullPathOf(S)) Then InvokeText('. ''' + FullPathOf(S) + '''', Out);
      End;
    cmGetModule : ;
    cmGetVerb : DoGetVerb(Out);
    cmGetPSProvider : DoGetPSProvider(Out);
    cmGetError : DoGetError(B, Out);
    cmStartTranscript, cmStopTranscript : NotSupported(CmdNames[Id]);
    cmMore :
      Begin
        InpFlat(Inp, L);
        For K := 0 To L.N - 1 Do ListAdd(Out, L.A[K]);
      End;
    cmGetPSCallStack : ListAdd(Out, VStr('<ScriptBlock>'));
  End;
  If NA = 0 Then ;
End;

{ ==================================================================== }
{ Partie 16 - Edition de la ligne, boucle principale, options          }
{ ==================================================================== }

Var
  EdW, EdPL, EdRow : LongInt;    { largeur de l'ecran, invite visible, ligne du curseur }
  EdCancel : Boolean;            { Ctrl+C pendant la saisie }
  EofIn : Boolean;               { fin de l'entree standard redirigee }
  CompList : TStrArr;            { completion (Tab) en cours }
  CompN, CompIdx, CompWS : LongInt;
  CompAfter : AnsiString;
  CompActive : Boolean;
  HistFile : AnsiString;
  OptNoLogo, OptNoProfile, OptNoExit, OptTest : Boolean;

{ longueur affichee (derniere ligne, sans les sequences ESC) }
Function VisLen(Const P : AnsiString) : LongInt;
Var K, N : LongInt; InEsc : Boolean;
Begin
  N := 0;
  InEsc := False;
  For K := 1 To Length(P) Do
  Begin
    If InEsc Then
    Begin
      If P[K] In ['A'..'Z', 'a'..'z'] Then InEsc := False;
    End
    Else If P[K] = #27 Then InEsc := True
    Else If (P[K] = #10) Or (P[K] = #13) Then N := 0
    Else If P[K] >= ' ' Then Inc(N);
  End;
  VisLen := N;
End;

{ curseur a la position T (invite + texte), depuis la ligne Row }
Function EdMoveTo(Row, T : LongInt) : AnsiString;
Var S : AnsiString; R, C : LongInt;
Begin
  S := '';
  R := T Div EdW;
  C := T Mod EdW;
  If Row > R Then S := S + #27'[' + IStr(Row - R) + 'A'
  Else If Row < R Then S := S + #27'[' + IStr(R - Row) + 'B';
  S := S + #13;
  If C > 0 Then S := S + #27'[' + IStr(C) + 'C';
  EdRow := R;
  EdMoveTo := S;
End;

Function EdShown(Const Buf : AnsiString; Mask : Boolean) : AnsiString;
Begin
  If Mask Then EdShown := RepStr('*', Length(Buf)) Else EdShown := Buf;
End;

{ reecrit l'invite (derniere ligne) et le texte ; curseur en Cur }
Procedure EdRedraw(Const PLast, Buf : AnsiString; Cur : LongInt; Mask : Boolean);
Var S : AnsiString; E : LongInt;
Begin
  S := '';
  If EdRow > 0 Then S := #27'[' + IStr(EdRow) + 'A';
  S := S + #13 + PLast + EdShown(Buf, Mask);
  E := EdPL + Length(Buf);
  If (E > 0) And (E Mod EdW = 0) Then S := S + ' '#13;
  S := S + #27'[J';
  EdRow := E Div EdW;
  S := S + EdMoveTo(E Div EdW, EdPL + Cur);
  ConOut(S);
End;

Function EdKey : LongInt;
Var R : LongInt;
Begin
  If TypeAhead <> '' Then
  Begin
    If (TypeAhead[1] = #0) And (Length(TypeAhead) >= 2) Then
    Begin
      R := 256 + Ord(TypeAhead[2]);
      Delete(TypeAhead, 1, 2);
    End
    Else
    Begin
      R := Ord(TypeAhead[1]);
      Delete(TypeAhead, 1, 1);
    End;
    EdKey := R;
  End
  Else EdKey := PlatReadKey;
End;

{ ---------- completion (Tab) ---------- }

Procedure CompAdd(Const S : AnsiString);
Var K : LongInt;
Begin
  For K := 0 To CompN - 1 Do
    If SameText(CompList[K], S) Then Exit;
  If CompN >= Length(CompList) Then SetLength(CompList, CompN * 2 + 32);
  CompList[CompN] := S;
  Inc(CompN);
End;

Function PrefixI(Const P, S : AnsiString) : Boolean;
Begin
  PrefixI := (Length(S) >= Length(P)) And SameText(Copy(S, 1, Length(P)), P);
End;

Function QuoteIfSpace(Const S : AnsiString) : AnsiString;
Begin
  If Pos(' ', S) > 0 Then QuoteIfSpace := '''' + S + '''' Else QuoteIfSpace := S;
End;

Procedure CompFiles(Const W : AnsiString; First : Boolean);
Var K, N, ND : LongInt; Dir, Base, Lead : AnsiString; L : TStrArr;
Begin
  K := Length(W);
  While (K > 0) And Not (W[K] In ['/', '\', ':']) Do Dec(K);
  Dir := Copy(W, 1, K);
  Base := Copy(W, K + 1, Length(W));
  Lead := Dir;
  If (Dir = '') And First Then Lead := '.' + DirSep;
  If Dir = '' Then Dir := CurDirP;
  ListDir(FullPathOf(Dir), Base + '*', False, True, L, N);
  ND := N;
  For K := 0 To ND - 1 Do CompAdd(QuoteIfSpace(Lead + L[K] + DirSep));
  ListDir(FullPathOf(Dir), Base + '*', True, False, L, N);
  For K := 0 To N - 1 Do CompAdd(QuoteIfSpace(Lead + L[K]));
End;

Procedure CompVars(Const W : AnsiString);
Var S : PScope; K : LongInt; Base : AnsiString; Env : TStrArr;
Begin
  Base := Copy(W, 2, Length(W));
  If PrefixI('env:', Base) Then
  Begin
    PlatEnvAll(Env);
    For K := 0 To Length(Env) - 1 Do
      If Pos('=', Env[K]) > 1 Then
        If PrefixI(Copy(Base, 5, Length(Base)), Copy(Env[K], 1, Pos('=', Env[K]) - 1)) Then
          CompAdd('$env:' + Copy(Env[K], 1, Pos('=', Env[K]) - 1));
    Exit;
  End;
  S := CurScope;
  While S <> Nil Do
  Begin
    For K := 0 To S^.N - 1 Do
      If PrefixI(Base, S^.Orig[K]) Then CompAdd('$' + S^.Orig[K]);
    S := S^.Parent;
  End;
  If PrefixI(Base, 'true') Then CompAdd('$true');
  If PrefixI(Base, 'false') Then CompAdd('$false');
  If PrefixI(Base, 'null') Then CompAdd('$null');
  If PrefixI(Base, 'env:') Then CompAdd('$env:');
End;

{ nom de la commande du segment de tube qui contient la position P }
Function SegCommand(Const Buf : AnsiString; P : LongInt; Var IsFirst : Boolean) : AnsiString;
Var K, A : LongInt; Seg : AnsiString;
Begin
  K := P - 1;
  While (K > 0) And Not (Buf[K] In ['|', ';', '{', '(']) Do Dec(K);
  Seg := Copy(Buf, K + 1, P - 1 - K);
  IsFirst := TrimS(Seg) = '';
  A := 1;
  While (A <= Length(Seg)) And (Seg[A] = ' ') Do Inc(A);
  K := A;
  While (K <= Length(Seg)) And (Seg[K] <> ' ') Do Inc(K);
  SegCommand := Copy(Seg, A, K - A);
End;

Procedure CompParams(Const W, Cmd : AnsiString);
Var Nm, Sp, It : AnsiString; Id, K, P : LongInt; Parts : TStrArr;
Begin
  Nm := Cmd;
  K := AliasFind(Nm);
  If K >= 0 Then Nm := AliasT[K];
  Id := CmdletFind(UpStr(Nm));
  If Id < 0 Then Exit;
  Sp := CmdletSpecOf(Id) + ';Verbose!;Debug!;ErrorAction,ea;WarningAction,wa;ErrorVariable,ev;OutVariable,ov;WhatIf!;Confirm!';
  SplitChar(Sp, ';', Parts);
  For K := 0 To Length(Parts) - 1 Do
  Begin
    It := Parts[K];
    P := 1;
    While (P <= Length(It)) And Not (It[P] In [',', '=', '!', '*']) Do Inc(P);
    It := Copy(It, 1, P - 1);
    If (It <> '') And PrefixI(Copy(W, 2, Length(W)), It) Then CompAdd('-' + It);
  End;
End;

Procedure CompCommands(Const W : AnsiString);
Var K : LongInt;
Begin
  For K := 0 To CmdN - 1 Do
    If PrefixI(W, CmdNames[K]) Then CompAdd(CmdNames[K]);
  For K := 0 To NFuncs - 1 Do
    If PrefixI(W, Funcs[K].Name) Then CompAdd(Funcs[K].Name);
  For K := 0 To NAlias - 1 Do
    If (AliasN[K] <> '') And PrefixI(W, AliasN[K]) And (Length(W) > 0) Then CompAdd(AliasN[K]);
End;

Procedure CompSort;
Var I, Q : LongInt; T : AnsiString;
Begin
  For I := 1 To CompN - 1 Do
  Begin
    T := CompList[I];
    Q := I - 1;
    While (Q >= 0) And (CompareText(CompList[Q], T) > 0) Do
    Begin
      CompList[Q + 1] := CompList[Q];
      Dec(Q);
    End;
    CompList[Q + 1] := T;
  End;
End;

Procedure Complete(Var Buf : AnsiString; Var Cur : LongInt; Back : Boolean);
Var WS : LongInt; W, Cmd : AnsiString; IsFirst, InQ : Boolean; K : LongInt;
Begin
  If Not CompActive Then
  Begin
    CompN := 0;
    CompIdx := -1;
    { debut du mot : espace ou separateur hors guillemets }
    InQ := False;
    WS := 1;
    For K := 1 To Cur Do
    Begin
      If Buf[K] = '''' Then
      Begin
        If Not InQ Then WS := K;
        InQ := Not InQ;
      End
      Else If Not InQ And (Buf[K] In [' ', '|', ';', '(', '{', '=', ',', '"']) Then WS := K + 1;
    End;
    If WS > Cur + 1 Then WS := Cur + 1;
    W := Copy(Buf, WS, Cur - WS + 1);
    If (W <> '') And (W[1] = '''') Then W := Copy(W, 2, Length(W));
    If (W <> '') And (W[Length(W)] = '''') Then W := Copy(W, 1, Length(W) - 1);
    CompAfter := Copy(Buf, Cur + 1, Length(Buf));
    CompWS := WS;
    Cmd := SegCommand(Buf, WS, IsFirst);
    If (W <> '') And (W[1] = '$') Then CompVars(W)
    Else If (W <> '') And (W[1] = '-') And Not IsFirst Then CompParams(W, Cmd)
    Else
    Begin
      If IsFirst And (Pos('\', W) = 0) And (Pos('/', W) = 0) And (Pos(':', W) = 0) And (W <> '') Then
      Begin
        CompCommands(W);
        CompSort;
      End;
      CompFiles(W, IsFirst);
    End;
    If CompN = 0 Then Exit;
    CompActive := True;
  End;
  If Back Then
  Begin
    Dec(CompIdx);
    If CompIdx < 0 Then CompIdx := CompN - 1;
  End
  Else
  Begin
    Inc(CompIdx);
    If CompIdx >= CompN Then CompIdx := 0;
  End;
  Buf := Copy(Buf, 1, CompWS - 1) + CompList[CompIdx] + CompAfter;
  Cur := CompWS - 1 + Length(CompList[CompIdx]);
End;

{ ---------- historique ---------- }

Procedure HistAdd(Const S : AnsiString);
Begin
  If TrimS(S) = '' Then Exit;
  If (NHist > 0) And (HistArr[NHist - 1] = S) Then Exit;
  If NHist >= Length(HistArr) Then SetLength(HistArr, NHist * 2 + 64);
  HistArr[NHist] := S;
  Inc(NHist);
  If HistFile <> '' Then
    If Pos(#10, S) = 0 Then WriteFileStr(HistFile, S + NewLineStr, True);
End;

Procedure HistLoad;
Var Txt : AnsiString; Ok : Boolean; L : TStrArr; K, A : LongInt;
Begin
  If HistFile = '' Then Exit;
  Txt := ReadFileStr(HistFile, Ok);
  If Not Ok Then Exit;
  SplitLines(Txt, L);
  A := Length(L) - 200;
  If A < 0 Then A := 0;
  For K := A To Length(L) - 1 Do
    If TrimS(L[K]) <> '' Then
    Begin
      If NHist >= Length(HistArr) Then SetLength(HistArr, NHist * 2 + 64);
      HistArr[NHist] := L[K];
      Inc(NHist);
    End;
  { garde le fichier court }
  If Length(L) > 400 Then
  Begin
    Txt := '';
    For K := 0 To NHist - 1 Do Txt := Txt + HistArr[K] + NewLineStr;
    WriteFileStr(HistFile, Txt, False);
  End;
End;

{ ---------- lecture d'une ligne ---------- }

Function HostReadLine(Const Prompt : AnsiString; Mask : Boolean) : AnsiString;
Var Buf, PLast, Saved, S : AnsiString; Cur, K, Hi, J : LongInt; Ins : Boolean;
Begin
  EdCancel := False;
  OutDefaultFlush;
{$IFDEF OS2PC}
  If Not InCon Then
{$ENDIF}
  Begin
    If InCon Or OutCon Then ConOut(Prompt);
    If Not PlatReadLine(S) Then EofIn := True;
    ConCol := 0;
    HostReadLine := S;
    Exit;
  End;
{$IFDEF OS2PC}
  EdW := ScreenCols;
  ConOut(Prompt);
  K := LastNl(Prompt);
  PLast := Copy(Prompt, K + 1, Length(Prompt));
  EdPL := VisLen(PLast);
  EdRow := EdPL Div EdW;
  Buf := '';
  Cur := 0;
  Hi := NHist;
  Saved := '';
  Ins := True;
  CompActive := False;
  While True Do
  Begin
    K := EdKey;
    If (K <> 9) And (K <> 256 + 15) Then CompActive := False;
    Case K Of
      -1 :
        Begin
          EofIn := True;
          Break;
        End;
      13, 10 :
        Begin
          EdRedraw(PLast, Buf, Length(Buf), Mask);
          ConOut(#13#10);
          Break;
        End;
      3 :
        Begin
          EdRedraw(PLast, Buf, Length(Buf), Mask);
          HostWrite('^C', -1, -1, True);
          Buf := '';
          EdCancel := True;
          Break;
        End;
      27 :
        Begin
          Buf := '';
          Cur := 0;
          Hi := NHist;
        End;
      8 :
        If Cur > 0 Then
        Begin
          Delete(Buf, Cur, 1);
          Dec(Cur);
        End;
      127 :
        Begin
          { Ctrl+Retour arriere : mot precedent }
          J := Cur;
          While (J > 0) And (Buf[J] = ' ') Do Dec(J);
          While (J > 0) And (Buf[J] <> ' ') Do Dec(J);
          Delete(Buf, J + 1, Cur - J);
          Cur := J;
        End;
      9 : If Not Mask Then Complete(Buf, Cur, False);
      256 + 15 : If Not Mask Then Complete(Buf, Cur, True);
      12 :
        Begin
          HostClear;
          ConOut(Prompt);
          EdRow := EdPL Div EdW;
        End;
      256 + 75 : If Cur > 0 Then Dec(Cur);
      256 + 77 : If Cur < Length(Buf) Then Inc(Cur);
      256 + 71 : Cur := 0;
      256 + 79 : Cur := Length(Buf);
      256 + 83 : If Cur < Length(Buf) Then Delete(Buf, Cur + 1, 1);
      256 + 82 : Ins := Not Ins;
      256 + 115 :
        Begin
          While (Cur > 0) And (Buf[Cur] = ' ') Do Dec(Cur);
          While (Cur > 0) And (Buf[Cur] <> ' ') Do Dec(Cur);
        End;
      256 + 116 :
        Begin
          While (Cur < Length(Buf)) And (Buf[Cur + 1] <> ' ') Do Inc(Cur);
          While (Cur < Length(Buf)) And (Buf[Cur + 1] = ' ') Do Inc(Cur);
        End;
      256 + 117 : Buf := Copy(Buf, 1, Cur);
      256 + 119 :
        Begin
          Delete(Buf, 1, Cur);
          Cur := 0;
        End;
      256 + 72, 256 + 73 :
        If (NHist > 0) And Not Mask Then
        Begin
          If Hi = NHist Then Saved := Buf;
          If K = 256 + 73 Then Hi := 0
          Else If Hi > 0 Then Dec(Hi);
          Buf := HistArr[Hi];
          Cur := Length(Buf);
        End;
      256 + 80, 256 + 81 :
        If Not Mask Then
        Begin
          If K = 256 + 81 Then Hi := NHist
          Else If Hi < NHist Then Inc(Hi);
          If Hi >= NHist Then
          Begin
            Hi := NHist;
            Buf := Saved;
          End
          Else Buf := HistArr[Hi];
          Cur := Length(Buf);
        End;
      256 + 66 :
        If Not Mask Then
        Begin
          { F8 : ligne de l'historique qui commence par le texte tape }
          S := Copy(Buf, 1, Cur);
          J := Hi - 1;
          While J >= 0 Do
          Begin
            If PrefixI(S, HistArr[J]) And (HistArr[J] <> Buf) Then Break;
            Dec(J);
          End;
          If J >= 0 Then
          Begin
            Hi := J;
            Buf := HistArr[J];
          End;
        End;
    Else
      If (K >= 32) And (K < 256) Then
      Begin
        If Ins Or (Cur >= Length(Buf)) Then Buf := Copy(Buf, 1, Cur) + ChrS(K) + Copy(Buf, Cur + 1, Length(Buf))
        Else Buf[Cur + 1] := Chr(K);
        Inc(Cur);
      End;
    End;
    EdRedraw(PLast, Buf, Cur, Mask);
  End;
  ConCol := 0;
  HostReadLine := Buf;
{$ENDIF}
End;

{ ---------- variables automatiques ---------- }

Procedure InitGlobals;
Var T, H, Ui, Raw, V : TVal; S : AnsiString;
Begin
  GlobalScope := NewScope(Nil);
  CurScope := GlobalScope;
  ScriptScope := GlobalScope;
  VoidV.K := vkNull;
  VoidV.I := -1;
  EnumLimit := 4;
  ListInit(Pending);
  T := VHashNew;
  T.O^.Flags := T.O^.Flags Or ofOrdered;
  HSet(T.O, 'PSVersion', MakeVersionObj('1.0.0'));
  HSet(T.O, 'PSEdition', VStr('OS2-Zero'));
  HSet(T.O, 'ProductName', VStr('Zero PowerSheller'));
  HSet(T.O, 'GitCommitId', VStr('1.0.0'));
  HSet(T.O, 'OS', VStr(OSVersionStr));
{$IFDEF OS2PC}
  HSet(T.O, 'Platform', VStr('OS2'));
{$ELSE}
  HSet(T.O, 'Platform', VStr('Unix'));
{$ENDIF}
  V := VArrNew;
  ArrAdd(V.O, MakeVersionObj('1.0'));
  HSet(T.O, 'PSCompatibleVersions', V);
  HSet(T.O, 'PSRemotingProtocolVersion', MakeVersionObj('0.0'));
  HSet(T.O, 'SerializationVersion', MakeVersionObj('1.1.0.1'));
  VarSetConst('PSVersionTable', T, 1);
  Raw := VObjNew('System.Management.Automation.Host.PSHostRawUserInterface');
  HSet(Raw.O, 'ForegroundColor', VStr('Gray'));
  HSet(Raw.O, 'BackgroundColor', VStr('DarkBlue'));
  HSet(Raw.O, 'WindowTitle', VStr('Zero PowerSheller'));
  HSet(Raw.O, 'BufferWidth', VInt(ScreenCols));
  HSet(Raw.O, 'WindowWidth', VInt(ScreenCols));
  HSet(Raw.O, '_List', VBool(True));
  Ui := VObjNew('System.Management.Automation.Internal.Host.InternalHostUserInterface');
  HSet(Ui.O, 'RawUI', Raw);
  HSet(Ui.O, 'SupportsVirtualTerminal', VBool(True));
  H := VObjNew('System.Management.Automation.Internal.Host.InternalHost');
  HSet(H.O, 'Name', VStr('ZeroPowerShellerHost'));
  HSet(H.O, 'Version', MakeVersionObj('1.0.0'));
  HSet(H.O, 'InstanceId', MakeGuid);
  HSet(H.O, 'UI', Ui);
  HSet(H.O, 'CurrentCulture', VStr('fr-CA'));
  HSet(H.O, 'CurrentUICulture', VStr('fr-CA'));
  HSet(H.O, 'DebuggerEnabled', VBool(False));
  HSet(H.O, 'IsRunspacePushed', VBool(False));
  HSet(H.O, '_List', VBool(True));
  VarSetConst('Host', H, 1);
  V := VArrNew;
  V.O^.Flags := V.O^.Flags Or ofList;
  VarSetConst('Error', V, 2);
  VarSetConst('ErrorActionPreference', VStr('Continue'), 0);
  VarSetConst('WarningPreference', VStr('Continue'), 0);
  VarSetConst('VerbosePreference', VStr('SilentlyContinue'), 0);
  VarSetConst('DebugPreference', VStr('SilentlyContinue'), 0);
  VarSetConst('InformationPreference', VStr('SilentlyContinue'), 0);
  VarSetConst('ProgressPreference', VStr('Continue'), 0);
  VarSetConst('ConfirmPreference', VStr('High'), 0);
  VarSetConst('WhatIfPreference', VBool(False), 0);
  VarSetConst('FormatEnumerationLimit', VInt(4), 0);
  VarSetConst('MaximumHistoryCount', VInt(4096), 0);
  VarSetConst('OutputEncoding', MakeEncoding('oem'), 0);
  VarSetConst('PSCulture', VStr('fr-CA'), 1);
  VarSetConst('PSUICulture', VStr('fr-CA'), 1);
  VarSetConst('ShellId', VStr('ZeroPowerSheller'), 1);
  VarSetConst('NestedPromptLevel', VInt(0), 0);
  VarSetConst('LASTEXITCODE', VInt(0), 0);
{$IFDEF OS2PC}
  VarSetConst('IsOS2', VBool(True), 2);
  VarSetConst('IsLinux', VBool(False), 2);
  S := PlatGetEnv('HOME');
  If S = '' Then S := 'C:\';
  VarSetConst('HOME', VStr(S), 1);
  VarSetConst('PSHOME', VStr('C:\'), 1);
  VarSetConst('PROFILE', VStr('C:\ZPROFILE.PS1'), 0);
{$ELSE}
  VarSetConst('IsOS2', VBool(False), 2);
  VarSetConst('IsLinux', VBool(True), 2);
  S := PlatGetEnv('HOME');
  If S = '' Then S := '/';
  VarSetConst('HOME', VStr(S), 1);
  VarSetConst('PSHOME', VStr(S), 1);
  VarSetConst('PROFILE', VStr(JoinPath(S, 'zprofile.ps1')), 0);
{$ENDIF}
  VarSetConst('IsWindows', VBool(False), 2);
  VarSetConst('IsMacOS', VBool(False), 2);
  VarSetConst('IsCoreCLR', VBool(False), 2);
End;

{ ---------- execution d'une saisie ---------- }

{ 0 : execute ; 1 : texte incomplet ; 2 : exit demande }
Function RunTop(Const Src : AnsiString; ForceComplete : Boolean) : LongInt;
Var D : PNode; Out : TList; Rec : TVal;
Begin
  RunTop := 0;
  Flow := fNone;
  CurScope := GlobalScope;
  ScriptScope := GlobalScope;
  CallDepth := 0;
  TryDepth := 0;
  CurFile := '';
  CurSrc := Src;
  ListInit(Out);
  Out.Sink := 1;
  Try
    D := ParseScript(Src);
  Except
    If ExcIsParse And ExcIncomplete And Not ForceComplete Then
    Begin
      RunTop := 1;
      Exit;
    End;
    Rec := MakeErrRec;
    AddToErrorVar(Rec);
    ShowErrorRec(Rec);
    LastOk := False;
    Exit;
  End;
  Try
    RunSBDefInline(D, Out);
  Except
    OutDefaultFlush;
    If ExcStop Then
    Begin
      If ConCol > 0 Then ConOut(#10);
      HostWrite('Op'#130'ration interrompue (Ctrl+C).', ccRed, -1, True);
    End
    Else If ExcId <> StopPipeId Then
    Begin
      Rec := MakeErrRec;
      AddToErrorVar(Rec);
      ShowErrorRec(Rec);
    End;
    LastOk := False;
  End;
  OutDefaultFlush;
  CurScope := GlobalScope;
  ScriptScope := GlobalScope;
  If Flow = fExit Then RunTop := 2;
  Flow := fNone;
  If ObjSinceGC > 20000 Then GcRun;
End;

Function PromptText : AnsiString;
Var L : TList; K : LongInt; S : AnsiString;
Begin
  If FuncFind('prompt') >= 0 Then
  Begin
    ListInit(L);
    S := '';
    Try
      InvokeText('prompt', L);
      For K := 0 To L.N - 1 Do S := S + ToStr(L.A[K]);
    Except
      S := 'PS>';
    End;
    Flow := fNone;
    CurScope := GlobalScope;
    If S = '' Then S := 'PS>';
    PromptText := S + ' ';
  End
  Else PromptText := 'PS ' + CurDirP + '> ';
End;

{ apostrophes pour un nom de fichier dans une commande }
Function SQ(Const S : AnsiString) : AnsiString;
Begin
  SQ := '''' + ReplaceAll(S, '''', '''''', False) + '''';
End;

Procedure Repl;
Var Line, Acc, P : AnsiString; R : LongInt;
Begin
  Acc := '';
  While True Do
  Begin
    OutDefaultFlush;
    If Acc = '' Then P := PromptText Else P := '>> ';
    If Not InCon Then P := '';
    Line := HostReadLine(P, False);
    If EdCancel Then
    Begin
      Acc := '';
      Continue;
    End;
    If EofIn And (Line = '') And (Acc = '') Then Break;
    If Acc = '' Then
    Begin
      If TrimS(Line) = '' Then
      Begin
        If EofIn Then Break;
        Continue;
      End;
      Acc := Line;
    End
    Else Acc := Acc + #10 + Line;
    R := RunTop(Acc, (Acc <> Line) And (TrimS(Line) = '') Or EofIn);
    If R = 1 Then Continue;
    HistAdd(Acc);
    Acc := '';
    If R = 2 Then Break;
    If EofIn Then Break;
  End;
End;

Procedure Banner;
Begin
  HostWrite('Zero PowerSheller pour OS2-Zero - version 1.0', ccWhite, -1, True);
  HostLine('(c) 2026 Sylvain Maltais.');
  HostLine('Tapez Get-Help pour l''aide, Get-Command pour les commandes.');
  HostLine('');
End;

{ ShowUsage : aide de ZPSHELL /? (demande 338 : la description du
  programme et de chaque option manquait, seule la syntaxe etait
  donnee) }
Procedure ShowUsage;
Begin
  HostLine('Zero PowerSheller pour OS2-Zero - version 1.0');
  HostLine('Interpr'#130'teur de commandes '#133' objets : langage et applets de commande');
  HostLine('(cmdlets) fa'#135'on PowerShell, variables $x, tubes d''objets, scripts .PS1,');
  HostLine('en session plein '#130'cran, en fen'#136'tre OS/2 et sur la console s'#130'rie COM1.');
  HostLine('');
  HostLine('Syntaxe :');
  HostLine('  ZPSHELL [-NoLogo] [-NoProfile] [-NoExit] [-Command texte]');
  HostLine('  ZPSHELL [-NoLogo] [-NoProfile] [-NoExit] [-File script.ps1 [arguments]]');
  HostLine('  ZPSHELL script.ps1 [arguments]');
  HostLine('  ZPSHELL /TEST [script.ps1]');
  HostLine('');
  HostLine('  -NoLogo             n''affiche pas la banni'#138're de d'#130'marrage');
  HostLine('  -NoProfile, -NoP    ne lit pas le profil C:\ZPROFILE.PS1');
  HostLine('  -NoExit             reste dans l''interpr'#130'teur apr'#138's -Command ou -File');
  HostLine('  -Command, -C texte  ex'#130'cute le texte (le reste de la ligne) puis quitte');
  HostLine('  -File, -F script    ex'#130'cute un script ; les arguments vont dans $args');
  HostLine('  -NonInteractive, -ExecutionPolicy x');
  HostLine('                      accept'#130's pour la compatibilit'#130', sans effet');
  HostLine('  /TEST [script.ps1]  essais automatiques : ex'#130'cute C:\ZPSHELL\TESTS.PS1');
  HostLine('                      (ou le script), sortie copi'#130'e sur COM1');
  HostLine('  /?, -?, -Help       affiche cette aide');
  HostLine('');
  HostLine('Sans param'#138'tre, ZPSHELL ouvre une session interactive : Get-Help pour');
  HostLine('l''aide, Get-Command pour la liste des commandes, exit pour quitter.');
  HostLine('Historique : ZPSHIST.TXT (r'#130'pertoire HOME, sinon C:\).');
End;

Var
  MainK, MainR : LongInt;
  MainA, MainU, MainCmd, MainFile, MainArgs : AnsiString;
  MainHasCmd, MainHasFile : Boolean;
  MainOk : Boolean;

Begin
  PlatInit;
  InitCase;
  InitPow10;
  InitGlobals;
  InitCmdlets;
  InitAliases;
  UseColor := OutCon;
  HostFg := 7;
  HostBg := 1;
  ConCol := 0;
  LastOk := True;
  OptNoLogo := False; OptNoProfile := False; OptNoExit := False; OptTest := False;
  MainHasCmd := False; MainHasFile := False;
  MainCmd := ''; MainFile := ''; MainArgs := '';
  MainK := 1;
  While MainK <= ParamCount Do
  Begin
    MainA := ParamStr(MainK);
    MainU := UpStr(MainA);
    If (MainU = '-NOLOGO') Or (MainU = '/NOLOGO') Then OptNoLogo := True
    Else If (MainU = '-NOPROFILE') Or (MainU = '/NOPROFILE') Or (MainU = '-NOP') Then OptNoProfile := True
    Else If (MainU = '-NOEXIT') Or (MainU = '/NOEXIT') Then OptNoExit := True
    Else If (MainU = '-NONINTERACTIVE') Or (MainU = '-NOLOGO') Then
    Else If ((MainU = '-EXECUTIONPOLICY') Or (MainU = '-EP')) And (MainK < ParamCount) Then Inc(MainK)
    Else If (MainU = '/TEST') Or (MainU = '-TEST') Then
    Begin
      OptTest := True;
      OptNoProfile := True;
      OptNoLogo := True;
    End
    Else If (MainU = '-?') Or (MainU = '/?') Or (MainU = '-HELP') Then
    Begin
      ShowUsage;
      Halt(0);
    End
    Else If (MainU = '-COMMAND') Or (MainU = '-C') Or (MainU = '/C') Then
    Begin
      MainHasCmd := True;
      Inc(MainK);
      While MainK <= ParamCount Do
      Begin
        If MainCmd <> '' Then MainCmd := MainCmd + ' ';
        MainCmd := MainCmd + ParamStr(MainK);
        Inc(MainK);
      End;
    End
    Else If ((MainU = '-FILE') Or (MainU = '-F')) Or (Not MainHasFile And (Copy(MainA, 1, 1) <> '-') And (Copy(MainA, 1, 1) <> '/')) Then
    Begin
      If (MainU = '-FILE') Or (MainU = '-F') Then Inc(MainK);
      If MainK <= ParamCount Then
      Begin
        MainHasFile := True;
        MainFile := ParamStr(MainK);
        Inc(MainK);
        While MainK <= ParamCount Do
        Begin
          MainArgs := MainArgs + ' ' + SQ(ParamStr(MainK));
          Inc(MainK);
        End;
      End;
    End;
    Inc(MainK);
  End;
{$IFDEF OS2PC}
  HistFile := 'C:\ZPSHIST.TXT';
{$ELSE}
  HistFile := '';
{$ENDIF}
  If OptTest Then
  Begin
    UseColor := False;
    HistFile := '';
    If Not MainHasFile Then
    Begin
{$IFDEF OS2PC}
      MainFile := 'C:\ZPSHELL\TESTS.PS1';
{$ELSE}
      MainFile := 'tests.ps1';
{$ENDIF}
      MainHasFile := True;
    End;
  End;
  If UseColor And InCon And Not MainHasCmd And Not (MainHasFile And Not OptNoExit) Then
    ConOut(ColorSeq(-1, -1) + #27'[2J'#27'[H')
  Else If UseColor Then ConOut(ColorSeq(-1, -1));
  HistLoad;
  If Not OptNoLogo And Not MainHasCmd And Not MainHasFile And InCon Then Banner;
  If Not OptNoProfile Then
  Begin
{$IFDEF OS2PC}
    If FileExistsP('C:\ZPROFILE.PS1') Then RunTop('. ''C:\ZPROFILE.PS1''', True);
{$ELSE}
    If FileExistsP(ToStr(VarGet('PROFILE'))) Then RunTop('. ' + SQ(ToStr(VarGet('PROFILE'))), True);
{$ENDIF}
  End;
  MainR := 0;
  If MainHasFile Then
  Begin
    If OptTest Then
    Begin
      HostLine('Zero PowerSheller : essais de ' + MainFile + ' (r'#130'sultats sur COM1)...');
      TestCom := True;
      ComWrite('=== Zero PowerSheller : essais ' + MainFile + ' ==='#10);
    End;
    If Not FileExistsP(FullPathOf(MainFile)) Then
    Begin
      HostWrite('Le fichier ' + MainFile + ' est introuvable.', ccRed, -1, True);
      ExitCodeV := 1;
      MainR := 2;
    End
    Else MainR := RunTop('& ' + SQ(FullPathOf(MainFile)) + MainArgs, True);
    If OptTest Then
    Begin
      ComWrite(#10'=== FIN DES ESSAIS (' + IStr(ExitCodeV) + ') ==='#10);
      TestCom := False;
      HostLine('Essais termin'#130's : ' + IStr(ExitCodeV) + ' '#130'chec(s).');
    End;
  End
  Else If MainHasCmd Then MainR := RunTop(MainCmd, True);
  If ((Not MainHasFile And Not MainHasCmd) Or OptNoExit) And (MainR <> 2) Then Repl;
  OutDefaultFlush;
  If UseColor And InCon Then ConOut(#27'[0m');
  MainOk := LastOk;
  If (ExitCodeV = 0) And Not MainOk And (MainHasCmd Or MainHasFile) And Not OptNoExit Then ExitCodeV := 1;
  Halt(ExitCodeV);
End.
