{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2 ; Free Pascal 3.2 (-Mtp) pour les essais)
  @description: ASPNET - Zero ASP.NET : gestionnaire CGI des pages ASP.NET
                Web Forms (.aspx, .ashx, .asmx, .axd). Il trouve la racine
                du site, le compile au besoin avec Zero C# (CSC.EXE
                /target:aspnet) puis lance le programme du site, qui sert
                la page demandee.
}

Program AspNet;

{$R-,S-,I-}

{ Compilation : OS2PC ASPNET.PAS ASPNET.EXE (compile automatiquement par
  KERNEL/BUILD.sh, comme tout programme de la racine).
  Essais sous Linux : fpc -Mtp -O1 -oaspnet ASPNET.PAS (la compilation
  du site se fait alors avec le CSC de Linux : variable ZEROASPNET_CSC).

  Demande 326. Le serveur Web associe les extensions .aspx, .ashx, .asmx
  et .axd a ce programme (gestionnaire CGI). Il le lance pour chaque
  requete avec les variables CGI habituelles (REQUEST_METHOD,
  QUERY_STRING, CONTENT_TYPE, CONTENT_LENGTH, SCRIPT_NAME, PATH_INFO,
  PATH_TRANSLATED, HTTP_COOKIE, HTTP_*, REMOTE_ADDR...), le corps de la
  requete sur l'entree standard ; la reponse CGI (en-tetes Status,
  Content-Type, Location, Set-Cookie, ligne vide, corps) sort sur la
  sortie standard.

  Utilisation :

    ASPNET                    gestionnaire CGI (PATH_TRANSLATED donne la
                              page ; a defaut SCRIPT_FILENAME) ;
    ASPNET page.aspx          la meme chose pour une page donnee (essais a
                              l'invite : SET des variables CGI, corps par
                              <, reponse par > puis TYPE) ;
    ASPNET /BUILD dossier     compile seulement le site du dossier (ou de
                              la page) et affiche les messages de Zero C# ;
    ASPNET /?                 aide.

  Etapes :

  1. Racine du site : le dossier de la page, puis ses parents, jusqu'au
     premier qui contient Web.config (APPL_PHYSICAL_PATH, s'il est donne
     par le serveur et contient la page, l'emporte). Sans Web.config : le
     dossier de la page.

  2. Sources du site (comme FolderScan/FsSkip de l'environnement de
     developpement, APPS/DEVENV.PAS) : App_Code\**\*.cs, les pages .aspx,
     controles .ascx, pages maitres .master, Global.asax, gestionnaires
     .ashx et le fichier de code de chaque page (attribut CodeFile,
     CodeBehind ou Src de sa directive). Les dossiers bin, obj, App_Data,
     .git, .svn, .vs et tout sous-dossier qui a son propre Web.config
     (une autre application) sont exclus.

  3. Le programme du site et ses fichiers vont dans <racine>\obj\ZeroAspNet\
     (SITE.EXE, CSC.RSP, CSC.MSG, SOURCES.LST, Sessions\) ; si la racine
     est en lecture seule (CD-ROM) : %TEMP%\ZeroAspNet\<code de la racine>\
     (C:\TEMP a defaut de TEMP).

  4. Le site n'est compile que si SITE.EXE manque, si un source ou
     Web.config est plus recent que lui, si la liste des sources a change
     (page ajoutee ou supprimee) ou si CSC.EXE est plus recent (nouvelle
     version de la bibliotheque). La compilation est protegee par un
     verrou (BUILD.LCK cree de facon exclusive) : deux requetes en meme
     temps ne compilent pas deux fois ; la seconde attend puis reprend le
     programme deja compile.

     Ligne de compilation (fichier de reponse CSC.RSP) :
       /msgfile:CSC.MSG /nologo /target:aspnet /approot:<racine>
       /codepage:1252 /fullpaths /out:SITE.EXE <sources...>
     (/codepage:1252 : les sources ecrits sous Windows sans BOM ; ceux en
     UTF-8 sont reconnus tels quels).

  5. Erreur de compilation : page d'erreur d'ASP.NET (Erreur du serveur
     dans l'application, Erreur de compilation, message du compilateur,
     lignes du source autour de l'erreur, fichier et ligne, sortie
     complete du compilateur), code 500.

  6. Sinon SITE.EXE /zasproot:<racine> /zaspses:<dossier des sessions>
     est lance : il herite des variables CGI, de l'entree et de la sortie
     standard ; son code de sortie est rendu. S'il s'est arrete en
     erreur, le verrou de la session de la requete (cookie
     ASP.NET_SessionId) est efface.

  La page, la session (fichiers <id>.ses), l'etat d'affichage, les
  publications et la page d'erreur d'execution sont l'affaire du
  programme du site (bibliotheque System.Web de Zero C#, hote
  System.Web.Hosting.__CgiHost). }

Uses Dos;

{$IFDEF OS2PC}
Function DosOpen(PName, PHf, PAction, Size, Attr, Flags, Mode, Eaop : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
{$ENDIF}

Const
  MAXF = 400;          { sources retenus au plus (CSC : 250 fichiers) }
  {$IFDEF OS2PC}
  SEP = '\';
  {$ELSE}
  {$IFDEF UNIX}
  SEP = '/';
  {$ELSE}
  SEP = '\';
  {$ENDIF}
  {$ENDIF}
  {$IFDEF UNIX}
  ALLF = '*';
  {$ELSE}
  ALLF = '*.*';
  {$ENDIF}
  CP850_HI : Array[128..255] Of Word = (
    $00C7,$00FC,$00E9,$00E2,$00E4,$00E0,$00E5,$00E7,$00EA,$00EB,$00E8,$00EF,$00EE,$00EC,$00C4,$00C5,
    $00C9,$00E6,$00C6,$00F4,$00F6,$00F2,$00FB,$00F9,$00FF,$00D6,$00DC,$00F8,$00A3,$00D8,$00D7,$0192,
    $00E1,$00ED,$00F3,$00FA,$00F1,$00D1,$00AA,$00BA,$00BF,$00AE,$00AC,$00BD,$00BC,$00A1,$00AB,$00BB,
    $2591,$2592,$2593,$2502,$2524,$00C1,$00C2,$00C0,$00A9,$2563,$2551,$2557,$255D,$00A2,$00A5,$2510,
    $2514,$2534,$252C,$251C,$2500,$253C,$00E3,$00C3,$255A,$2554,$2569,$2566,$2560,$2550,$256C,$00A4,
    $00F0,$00D0,$00CA,$00CB,$00C8,$0131,$00CD,$00CE,$00CF,$2518,$250C,$2588,$2584,$00A6,$00CC,$2580,
    $00D3,$00DF,$00D4,$00D2,$00F5,$00D5,$00B5,$00FE,$00DE,$00DA,$00DB,$00D9,$00FD,$00DD,$00AF,$00B4,
    $00AD,$00B1,$2017,$00BE,$00B6,$00A7,$00F7,$00B8,$00B0,$00A8,$00B7,$00B9,$00B3,$00B2,$25A0,$00A0);
  { Windows-1252 : 80h a 9Fh (le reste = Latin-1) }
  CP1252_80 : Array[$80..$9F] Of Word = (
    $20AC,$0081,$201A,$0192,$201E,$2026,$2020,$2021,$02C6,$2030,$0160,$2039,$0152,$008D,$017D,$008F,
    $0090,$2018,$2019,$201C,$201D,$2022,$2013,$2014,$02DC,$2122,$0161,$203A,$0153,$009D,$017E,$0178);

Var
  Files : Array[1..MAXF] Of String;
  NFiles : LongInt;
  Newest : LongInt;           { date DOS du source le plus recent }
  Root, OutDir, SesDir, SiteExe, CscExe, PagePath : String;
  BuildOnly : Boolean;
  LockName : String;
  HaveLock : Boolean;

{ ---------------- chaines ---------------- }

Function UpS(S : String) : String;
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do S[I] := UpCase(S[I]);
  UpS := S;
End;

Function LoS(S : String) : String;
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do
    If (S[I] >= 'A') And (S[I] <= 'Z') Then S[I] := Chr(Ord(S[I]) + 32);
  LoS := S;
End;

Function IStr(N : LongInt) : String;
Var S : String;
Begin
  Str(N, S);
  IStr := S;
End;

Function Hex8(N : LongInt) : String;
Const H : String[16] = '0123456789ABCDEF';
Var S : String; I : LongInt;
Begin
  S := '';
  For I := 7 DownTo 0 Do S := S + H[((N Shr (I * 4)) And 15) + 1];
  Hex8 := S;
End;

Function EndsWith(Const S, E : String) : Boolean;
Begin
  EndsWith := (Length(S) >= Length(E)) And (LoS(Copy(S, Length(S) - Length(E) + 1, Length(E))) = LoS(E));
End;

Function AddSep(Const D : String) : String;
Begin
  If (D <> '') And Not (D[Length(D)] In ['\', '/']) Then AddSep := D + SEP Else AddSep := D;
End;

Function DirOf(Const F : String) : String;
Var I : LongInt;
Begin
  I := Length(F);
  While (I > 0) And Not (F[I] In ['\', '/', ':']) Do Dec(I);
  DirOf := Copy(F, 1, I);
End;

Function NameOf(Const F : String) : String;
Begin
  NameOf := Copy(F, Length(DirOf(F)) + 1, 255);
End;

Function ExtOf(Const F : String) : String;
Var I : LongInt; N : String;
Begin
  N := NameOf(F);
  I := Length(N);
  While (I > 0) And (N[I] <> '.') Do Dec(I);
  If I = 0 Then ExtOf := '' Else ExtOf := UpS(Copy(N, I, 255));
End;

Function SlashFix(S : String) : String;
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do If S[I] In ['\', '/'] Then S[I] := SEP;
  SlashFix := S;
End;

{ ---------------- UTF-8 ---------------- }

Function Utf8Of(C : LongInt) : String;
Begin
  If C < $80 Then Utf8Of := Chr(C)
  Else If C < $800 Then Utf8Of := Chr($C0 Or (C Shr 6)) + Chr($80 Or (C And $3F))
  Else Utf8Of := Chr($E0 Or (C Shr 12)) + Chr($80 Or ((C Shr 6) And $3F)) + Chr($80 Or (C And $3F));
End;

{ texte du programme (page de code 850) -> UTF-8 }
Function U8(Const S : String) : String;
Var R : String; I : LongInt;
Begin
  R := '';
  For I := 1 To Length(S) Do
    If Ord(S[I]) < 128 Then R := R + S[I] Else R := R + Utf8Of(CP850_HI[Ord(S[I])]);
  U8 := R;
End;

{ ligne d'un source : UTF-8 valide telle quelle, sinon Windows-1252 }
Function SrcU8(Const S : String) : String;
Var R : String; I, C, N, K : LongInt; Ok : Boolean;
Begin
  Ok := True; I := 1;
  While Ok And (I <= Length(S)) Do
  Begin
    C := Ord(S[I]);
    If C < $80 Then N := 0
    Else If (C And $E0) = $C0 Then N := 1
    Else If (C And $F0) = $E0 Then N := 2
    Else If (C And $F8) = $F0 Then N := 3
    Else Begin Ok := False; N := 0; End;
    For K := 1 To N Do
      If (I + K > Length(S)) Or ((Ord(S[I + K]) And $C0) <> $80) Then Ok := False;
    I := I + N + 1;
  End;
  If Ok Then Begin SrcU8 := S; Exit; End;
  R := '';
  For I := 1 To Length(S) Do
  Begin
    C := Ord(S[I]);
    If C < $80 Then R := R + S[I]
    Else If C <= $9F Then R := R + Utf8Of(CP1252_80[C])
    Else R := R + Utf8Of(C);
  End;
  SrcU8 := R;
End;

Function Html(Const S : String) : String;
Var R : String; I : LongInt;
Begin
  R := '';
  For I := 1 To Length(S) Do
    Case S[I] Of
      '<' : R := R + '&lt;';
      '>' : R := R + '&gt;';
      '&' : R := R + '&amp;';
      '"' : R := R + '&quot;';
    Else R := R + S[I];
    End;
  Html := R;
End;

{ ---------------- fichiers ---------------- }

Function FileTime(Const F : String) : LongInt;
Var R : SearchRec;
Begin
  FileTime := 0;
  FindFirst(F, AnyFile, R);
  If DosError = 0 Then FileTime := R.Time;
  {$IFNDEF OS2PC}
  FindClose(R);
  {$ENDIF}
End;

Function Exists(Const F : String) : Boolean;
Var R : SearchRec;
Begin
  FindFirst(F, AnyFile, R);
  Exists := (DosError = 0) And ((R.Attr And Directory) = 0);
  {$IFNDEF OS2PC}
  FindClose(R);
  {$ENDIF}
End;

Function DirExists(Const D : String) : Boolean;
Var R : SearchRec; X : String;
Begin
  X := D;
  If (X <> '') And (X[Length(X)] In ['\', '/']) Then Delete(X, Length(X), 1);
  FindFirst(X, Directory, R);
  DirExists := (DosError = 0) And ((R.Attr And Directory) <> 0);
  {$IFNDEF OS2PC}
  FindClose(R);
  {$ENDIF}
End;

{ cree un dossier et ses parents ; vrai s'il existe ensuite }
Function MakeDirs(D : String) : Boolean;
Begin
  If (D <> '') And (D[Length(D)] In ['\', '/']) Then Delete(D, Length(D), 1);
  If (D = '') Or DirExists(D) Then Begin MakeDirs := True; Exit; End;
  If (Length(D) = 2) And (D[2] = ':') Then Begin MakeDirs := True; Exit; End;
  If Not MakeDirs(DirOf(D)) Then Begin MakeDirs := False; Exit; End;
  MkDir(D);
  If IOResult <> 0 Then ;
  MakeDirs := DirExists(D);
End;

Procedure EraseFile(Const F : String);
Var T : File;
Begin
  Assign(T, F);
  Erase(T);
  If IOResult <> 0 Then ;
End;

{ le dossier accepte-t-il l'ecriture ? }
Function Writable(Const D : String) : Boolean;
Var T : Text; N : String;
Begin
  N := D + 'ZASPTEST.TMP';
  Assign(T, N);
  Rewrite(T);
  If IOResult <> 0 Then Begin Writable := False; Exit; End;
  WriteLn(T, 'Zero ASP.NET');
  Close(T);
  Writable := IOResult = 0;
  EraseFile(N);
End;

{ creation exclusive (verrou) : echoue si le fichier existe deja }
Function CreateNew(Const F : String) : Boolean;
{$IFDEF OS2PC}
Var Z : Array[0..259] Of Char; H, Act, I : LongInt;
Begin
  For I := 1 To Length(F) Do Z[I - 1] := F[I];
  Z[Length(F)] := #0;
  H := 0; Act := 0;
  { 10h : creer s'il n'existe pas, echouer s'il existe ; 11h : ecriture,
    aucun partage. Le code de DOSCALLS n'est pas preempte : l'essai et la
    creation ne peuvent pas etre coupes par une autre requete. }
  If DosOpen(LongInt(@Z), LongInt(@H), LongInt(@Act), 0, 0, $10, $11, 0) <> 0 Then
  Begin
    CreateNew := False;
    Exit;
  End;
  DosClose(H);
  CreateNew := True;
End;
{$ELSE}
Var T : Text;
Begin
  If Exists(F) Then Begin CreateNew := False; Exit; End;
  Assign(T, F);
  Rewrite(T);
  CreateNew := IOResult = 0;
  Close(T);
  If IOResult <> 0 Then ;
End;
{$ENDIF}

Procedure Pause(Ms : LongInt);
{$IFNDEF OS2PC}
Var T0, T1 : LongInt; H, M, S, C : Word;
{$ENDIF}
Begin
  {$IFDEF OS2PC}
  DosSleep(Ms);
  {$ELSE}
  GetTime(H, M, S, C);
  T0 := ((LongInt(H) * 60 + M) * 60 + S) * 100 + C;
  Repeat
    GetTime(H, M, S, C);
    T1 := ((LongInt(H) * 60 + M) * 60 + S) * 100 + C;
  Until (T1 - T0 >= Ms Div 10) Or (T1 < T0);
  {$ENDIF}
End;

{ ---------------- sortie CGI ---------------- }

Procedure Emit(Const S : String);
Begin
  Write(S);
End;

Procedure EmitLn(Const S : String);
Begin
  Write(S, #13#10);
End;

Procedure PageStart(Const Title : String);
Begin
  EmitLn('Status: 500 Internal Server Error');
  EmitLn('Content-Type: text/html; charset=utf-8');
  EmitLn('Cache-Control: private');
  EmitLn('X-AspNet-Version: Zero ASP.NET (OS2-Zero)');
  EmitLn('');
  EmitLn('<html>');
  EmitLn('<head>');
  EmitLn('<title>' + Html(U8(Title)) + '</title>');
  EmitLn('<style>');
  EmitLn(' body {font-family:"Verdana";font-weight:normal;font-size: .7em;color:black;}');
  EmitLn(' p {font-family:"Verdana";font-weight:normal;color:black;margin-top: -5px}');
  EmitLn(' b {font-family:"Verdana";font-weight:bold;color:black;margin-top: -5px}');
  EmitLn(' H1 { font-family:"Verdana";font-weight:normal;font-size:18pt;color:red }');
  EmitLn(' H2 { font-family:"Verdana";font-weight:normal;font-size:14pt;color:maroon }');
  EmitLn(' pre {font-family:"Lucida Console";font-size: .9em}');
  EmitLn('</style>');
  EmitLn('</head>');
  EmitLn('');
  EmitLn('<body bgcolor="white">');
  EmitLn('');
  EmitLn('<span><H1>Erreur du serveur dans l''application ''/''.<hr width=100% size=1 color=silver></H1>');
  EmitLn('');
  EmitLn('<h2> <i>' + Html(U8(Title)) + '</i> </h2></span>');
  EmitLn('');
  EmitLn('<font face="Arial, Helvetica, Geneva, SunSans-Regular, sans-serif ">');
  EmitLn('');
End;

Procedure PageEnd;
Begin
  EmitLn('<hr width=100% size=1 color=silver>');
  EmitLn('');
  EmitLn(U8('<b>Informations sur la version&nbsp;:</b>&nbsp;Zero ASP.NET (ASPNET.EXE) ; Zero C# (CSC.EXE) ; OS2-Zero'));
  EmitLn('');
  EmitLn('</font>');
  EmitLn('');
  EmitLn('</body>');
  EmitLn('</html>');
End;

{ erreur de configuration (pas de page, pas de compilateur...) }
Procedure FatalPage(Const Title, Msg : String);
Begin
  If BuildOnly Then
  Begin
    WriteLn(Title, ' : ', Msg);
    Halt(1);
  End;
  PageStart(Title);
  EmitLn(U8('<b> Description : </b>') + Html(U8(Msg)) + '<br><br>');
  PageEnd;
  Halt(1);
End;

{ ---------------- racine et sources du site ---------------- }

Function FindRoot(Const Page : String) : String;
Var D, A : String;
Begin
  A := GetEnv('APPL_PHYSICAL_PATH');
  If A <> '' Then
  Begin
    A := AddSep(SlashFix(A));
    If (Length(Page) > Length(A)) And (UpS(Copy(Page, 1, Length(A))) = UpS(A)) Then
    Begin
      FindRoot := A;
      Exit;
    End;
  End;
  D := DirOf(Page);
  While D <> '' Do
  Begin
    If Exists(D + 'Web.config') Then Begin FindRoot := D; Exit; End;
    { dossier parent }
    A := Copy(D, 1, Length(D) - 1);
    If (A = '') Or (A[Length(A)] = ':') Then Break;
    D := DirOf(A);
  End;
  FindRoot := DirOf(Page);
End;

Procedure AddFile(Const F : String);
Var I : LongInt; T : LongInt;
Begin
  For I := 1 To NFiles Do If UpS(Files[I]) = UpS(F) Then Exit;
  If NFiles >= MAXF Then Exit;
  Inc(NFiles);
  Files[NFiles] := F;
  T := FileTime(F);
  If T > Newest Then Newest := T;
End;

{ attribut d'une directive <%@ ... %> }
Function DirAttr(Const D, Name : String) : String;
Var U : String; K, I : LongInt; Q : Char; R : String;
Begin
  DirAttr := '';
  U := UpS(D);
  K := Pos(UpS(Name), U);
  While K > 0 Do
  Begin
    I := K + Length(Name);
    If (K > 1) And Not (U[K - 1] In [' ', #9, #13, #10]) Then
    Begin
      U[K] := '_';
      K := Pos(UpS(Name), U);
      Continue;
    End;
    While (I <= Length(D)) And (D[I] In [' ', #9]) Do Inc(I);
    If (I <= Length(D)) And (D[I] = '=') Then
    Begin
      Inc(I);
      While (I <= Length(D)) And (D[I] In [' ', #9]) Do Inc(I);
      If (I <= Length(D)) And (D[I] In ['"', '''']) Then
      Begin
        Q := D[I]; Inc(I); R := '';
        While (I <= Length(D)) And (D[I] <> Q) Do Begin R := R + D[I]; Inc(I); End;
        DirAttr := R;
        Exit;
      End;
    End;
    U[K] := '_';
    K := Pos(UpS(Name), U);
  End;
End;

{ fichier de code d'une page : CodeFile, CodeBehind ou Src de la
  premiere directive }
Function CodeFileOf(Const Page : String) : String;
Var T : File; Buf : Array[0..4095] Of Char; N, I, J : LongInt; D, C : String;
Begin
  CodeFileOf := '';
  Assign(T, Page);
  Reset(T, 1);
  If IOResult <> 0 Then Exit;
  N := 0;
  BlockRead(T, Buf, SizeOf(Buf), N);
  Close(T);
  If IOResult <> 0 Then ;
  I := 0;
  While (I + 2 < N) And Not ((Buf[I] = '<') And (Buf[I + 1] = '%') And (Buf[I + 2] = '@')) Do Inc(I);
  If I + 2 >= N Then Exit;
  D := ''; J := I + 3;
  While (J + 1 < N) And Not ((Buf[J] = '%') And (Buf[J + 1] = '>')) And (Length(D) < 250) Do
  Begin
    If Buf[J] In [#13, #10, #9] Then D := D + ' ' Else D := D + Buf[J];
    Inc(J);
  End;
  D := ' ' + D;
  C := DirAttr(D, 'CodeFile');
  If C = '' Then C := DirAttr(D, 'CodeBehind');
  If C = '' Then C := DirAttr(D, 'Src');
  If C = '' Then Exit;
  If (Copy(C, 1, 2) = '~/') Or (Copy(C, 1, 2) = '~\') Then C := Root + SlashFix(Copy(C, 3, 255))
  Else C := DirOf(Page) + SlashFix(C);
  If Exists(C) Then CodeFileOf := C;
End;

Function Excluded(Const Name : String) : Boolean;
Var U : String;
Begin
  U := UpS(Name);
  Excluded := (U = 'BIN') Or (U = 'OBJ') Or (U = 'APP_DATA') Or (U = '.GIT') Or (U = '.SVN') Or
    (U = '.VS') Or (U = 'APP_BROWSERS') Or (U = 'APP_THEMES') Or (U = '_VTI_CNF') Or (U = 'ASPNET_CLIENT');
End;

{ Entrees d'un dossier : lues en entier avant d'etre traitees (le
  FindFirst de l'unite Dos n'a qu'une recherche en cours a la fois :
  FileTime ou un sous-dossier l'interromprait). Pile commune aux appels
  recursifs : EntTop. }
Const
  MAXENT = 3000;
Var
  EntName : Array[1..MAXENT] Of String[120];
  EntDir : Array[1..MAXENT] Of Boolean;
  EntTop : LongInt;

Procedure ReadDir(Const D : String);
Var R : SearchRec;
Begin
  FindFirst(D + ALLF, AnyFile, R);
  While DosError = 0 Do
  Begin
    If (R.Name <> '.') And (R.Name <> '..') And (EntTop < MAXENT) Then
    Begin
      Inc(EntTop);
      EntName[EntTop] := R.Name;
      EntDir[EntTop] := (R.Attr And Directory) <> 0;
    End;
    FindNext(R);
  End;
  {$IFNDEF OS2PC}
  FindClose(R);
  {$ENDIF}
End;

Procedure ScanCs(Const D : String; Depth : LongInt);
Var Base, I : LongInt;
Begin
  If Depth > 12 Then Exit;
  Base := EntTop;
  ReadDir(D);
  For I := Base + 1 To EntTop Do
    If EntDir[I] Then
    Begin
      If Not Excluded(EntName[I]) Then ScanCs(D + EntName[I] + SEP, Depth + 1);
    End
    Else If ExtOf(EntName[I]) = '.CS' Then AddFile(D + EntName[I]);
  EntTop := Base;
End;

Procedure ScanPages(Const D : String; Depth : LongInt);
Var Base, Top, I : LongInt; E, C, N : String;
Begin
  If Depth > 12 Then Exit;
  Base := EntTop;
  ReadDir(D);
  Top := EntTop;
  For I := Base + 1 To Top Do
    If Not EntDir[I] Then
    Begin
      N := EntName[I];
      E := ExtOf(N);
      If (E = '.ASPX') Or (E = '.ASCX') Or (E = '.MASTER') Or (E = '.ASAX') Or (E = '.ASHX') Then
      Begin
        AddFile(D + N);
        If E <> '.ASHX' Then
        Begin
          C := CodeFileOf(D + N);
          If C <> '' Then AddFile(C);
        End;
      End;
    End;
  { un sous-dossier qui a son propre Web.config est une autre application }
  For I := Base + 1 To Top Do
    If EntDir[I] And Not Excluded(EntName[I]) And (UpS(EntName[I]) <> 'APP_CODE') Then
      If Not Exists(D + EntName[I] + SEP + 'Web.config') Then ScanPages(D + EntName[I] + SEP, Depth + 1);
  EntTop := Base;
End;

Procedure CollectSources;
Var T : LongInt;
Begin
  NFiles := 0; Newest := 0; EntTop := 0;
  If DirExists(Root + 'App_Code') Then ScanCs(Root + 'App_Code' + SEP, 0);
  ScanPages(Root, 0);
  T := FileTime(Root + 'Web.config');
  If T > Newest Then Newest := T;
End;

{ ---------------- dossier de travail ---------------- }

Procedure ChooseOutDir;
Var T, H, I : LongInt;
Begin
  OutDir := Root + 'obj' + SEP + 'ZeroAspNet' + SEP;
  If Not (MakeDirs(OutDir) And Writable(OutDir)) Then
  Begin
    { racine en lecture seule : dossier temporaire, nomme d'apres la racine }
    T := 0;
    For I := 1 To Length(Root) Do T := T * 31 + Ord(UpCase(Root[I]));
    H := T;
    OutDir := GetEnv('TEMP');
    If OutDir = '' Then OutDir := GetEnv('TMP');
    {$IFDEF UNIX}
    If OutDir = '' Then OutDir := '/tmp';
    {$ELSE}
    If OutDir = '' Then OutDir := 'C:\TEMP';
    {$ENDIF}
    OutDir := AddSep(OutDir) + 'ZeroAspNet' + SEP + Hex8(H) + SEP;
    If Not MakeDirs(OutDir) Then
      FatalPage('Erreur de configuration', 'Impossible de cr' + #130 + 'er le dossier de travail de Zero ASP.NET (' + OutDir + ').');
  End;
  SiteExe := OutDir + 'SITE.EXE';
  SesDir := OutDir + 'Sessions' + SEP;
  LockName := OutDir + 'BUILD.LCK';
End;

{ ---------------- compilateur ---------------- }

Function FindCsc : String;
Var S, D : String;
Begin
  S := GetEnv('ZEROASPNET_CSC');
  If S <> '' Then Begin FindCsc := S; Exit; End;
  D := DirOf(ParamStr(0));
  If (D <> '') And Exists(D + 'CSC.EXE') Then Begin FindCsc := D + 'CSC.EXE'; Exit; End;
  FindCsc := 'C:\CSC.EXE';
End;

{ liste des sources (pour voir une page ajoutee ou supprimee) }
Function SameList : Boolean;
Var T : Text; L : String; I : LongInt;
Begin
  SameList := False;
  Assign(T, OutDir + 'SOURCES.LST');
  Reset(T);
  If IOResult <> 0 Then Exit;
  I := 0;
  While Not Eof(T) Do
  Begin
    ReadLn(T, L);
    If IOResult <> 0 Then Break;
    Inc(I);
    If (I > NFiles) Or (UpS(L) <> UpS(Files[I])) Then Begin Close(T); Exit; End;
  End;
  Close(T);
  If IOResult <> 0 Then ;
  SameList := I = NFiles;
End;

Procedure SaveList;
Var T : Text; I : LongInt;
Begin
  Assign(T, OutDir + 'SOURCES.LST');
  Rewrite(T);
  If IOResult <> 0 Then Exit;
  For I := 1 To NFiles Do WriteLn(T, Files[I]);
  Close(T);
  If IOResult <> 0 Then ;
End;

Function NeedBuild : Boolean;
Var E, C : LongInt;
Begin
  E := FileTime(SiteExe);
  C := FileTime(CscExe);
  NeedBuild := (E = 0) Or (Newest > E) Or ((C <> 0) And (C > E)) Or Not SameList;
End;

Procedure LockBuild;
Var I : LongInt;
Begin
  For I := 1 To 600 Do
  Begin
    If CreateNew(LockName) Then Begin HaveLock := True; Exit; End;
    Pause(200);
  End;
  { verrou abandonne (compilation arretee) : on le reprend }
  EraseFile(LockName);
  HaveLock := CreateNew(LockName);
End;

Procedure UnlockBuild;
Begin
  If HaveLock Then EraseFile(LockName);
  HaveLock := False;
End;

Function Q(Const S : String) : String;
Begin
  If Pos(' ', S) > 0 Then Q := '"' + S + '"' Else Q := S;
End;

Procedure ErrorCompilePage(Const Msg : String); Forward;

Procedure Build;
Var T : Text; I, Code : LongInt; Rsp, MsgF, R : String;
Begin
  Rsp := OutDir + 'CSC.RSP';
  MsgF := OutDir + 'CSC.MSG';
  EraseFile(MsgF);
  Assign(T, Rsp);
  Rewrite(T);
  If IOResult <> 0 Then FatalPage('Erreur de configuration', 'Impossible d''' + #130 + 'crire ' + Rsp + '.');
  { /msgfile en premier : tout message de CSC.EXE va dans le fichier (la
    sortie standard est celle de la reponse CGI) }
  WriteLn(T, '/msgfile:' + Q(MsgF));
  WriteLn(T, '/nologo');
  WriteLn(T, '/target:aspnet');
  R := Root;
  If (Length(R) > 3) And (R[Length(R)] In ['\', '/']) Then Delete(R, Length(R), 1);
  WriteLn(T, '/approot:' + Q(R));
  WriteLn(T, '/codepage:1252');
  WriteLn(T, '/fullpaths');
  WriteLn(T, '/out:' + Q(SiteExe));
  For I := 1 To NFiles Do WriteLn(T, Q(Files[I]));
  Close(T);
  If IOResult <> 0 Then ;
  EraseFile(SiteExe);
  SwapVectors;
  Exec(CscExe, '@' + Rsp);
  SwapVectors;
  If DosError <> 0 Then
    FatalPage('Erreur de configuration', 'Impossible de lancer le compilateur Zero C# (' + CscExe + ', erreur ' + IStr(DosError) + ').');
  Code := DosExitCode;
  If (Code <> 0) Or Not Exists(SiteExe) Then
  Begin
    EraseFile(SiteExe);
    ErrorCompilePage(MsgF);
  End;
  SaveList;
End;

{ ---------------- page d'erreur de compilation ---------------- }

{ ligne N d'un fichier (sans fin de ligne) }
Function SourceLine(Const F : String; N : LongInt; Var Ok : Boolean) : String;
Var T : Text; L : String; I : LongInt;
Begin
  Ok := False; SourceLine := '';
  Assign(T, F);
  Reset(T);
  If IOResult <> 0 Then Exit;
  I := 0;
  While Not Eof(T) And (I < N) Do
  Begin
    ReadLn(T, L);
    If IOResult <> 0 Then Break;
    Inc(I);
  End;
  Close(T);
  If IOResult <> 0 Then ;
  If I = N Then
  Begin
    If (I = 1) And (Copy(L, 1, 3) = #$EF#$BB#$BF) Then Delete(L, 1, 3);
    Ok := True;
    SourceLine := L;
  End;
End;

Procedure ErrorCompilePage(Const Msg : String);
Var T : Text; L, F, M, Code : String; First : Boolean; P, K, Ln, I, LnN, Cl : LongInt;
    EFile, EMsg : String; ELine : LongInt; Ok : Boolean; S, Num : String;
Begin
  { premiere erreur : fichier(ligne,col): erreur CSnnnn: message }
  EFile := ''; EMsg := ''; ELine := 0; First := True;
  Assign(T, Msg);
  Reset(T);
  If IOResult = 0 Then
  Begin
    While Not Eof(T) And (EMsg = '') Do
    Begin
      ReadLn(T, L);
      If IOResult <> 0 Then Break;
      K := Pos(': erreur CS', L);
      If K = 0 Then Continue;
      EMsg := Copy(L, K + 9, 255);
      F := Copy(L, 1, K - 1);
      P := Length(F);
      While (P > 0) And (F[P] <> '(') Do Dec(P);
      If (P > 0) And (F[Length(F)] = ')') Then
      Begin
        Num := Copy(F, P + 1, Length(F) - P - 1);
        I := Pos(',', Num);
        If I > 0 Then Num := Copy(Num, 1, I - 1);
        Val(Num, LnN, I);
        If I = 0 Then ELine := LnN;
        EFile := Copy(F, 1, P - 1);
      End;
    End;
    Close(T);
    If IOResult <> 0 Then ;
  End;
  If BuildOnly Then Exit;
  PageStart('Erreur de compilation');
  Emit(U8('<b> Description : </b>Une erreur s''est produite lors de la compilation d''une ressource requise pour r' + #130 + 'pondre ' + #133 + ' cette demande. '));
  EmitLn(U8('Veuillez consulter ci-dessous les d' + #130 + 'tails relatifs ' + #133 + ' l''erreur en question, puis modifier votre code source de mani' + #138 + 're appropri' + #130 + 'e.'));
  EmitLn('<br><br>');
  EmitLn('');
  If EMsg = '' Then EMsg := 'Le compilateur Zero C# a ' + #130 + 'chou' + #130 + ' (voir la sortie compl' + #138 + 'te ci-dessous).';
  EmitLn(U8('<b> Message d''erreur du compilateur: </b>') + Html(U8(EMsg)) + '<br><br>');
  EmitLn('');
  If (EFile <> '') And (ELine > 0) Then
  Begin
    EmitLn('<b>Erreur source:</b><br><br>');
    EmitLn('<table width=100% bgcolor="#ffffcc"><tr><td><code><pre>');
    EmitLn('');
    For I := ELine - 3 To ELine + 3 Do
    Begin
      If I < 1 Then Continue;
      S := SourceLine(EFile, I, Ok);
      If Not Ok Then Break;
      Num := 'Ligne ' + IStr(I) + ':';
      While Length(Num) < 12 Do Num := Num + ' ';
      If I = ELine Then EmitLn('<font color=red>' + Num + Html(SrcU8(S)) + '</font>')
      Else EmitLn(Num + Html(SrcU8(S)));
    End;
    EmitLn('</pre></code></td></tr></table>');
    EmitLn('<br>');
    EmitLn(U8('<b>Fichier source&nbsp;: </b> ') + Html(U8(EFile)) + '<b> &nbsp;&nbsp; Ligne&nbsp;: </b> ' + IStr(ELine));
    EmitLn('<br><br>');
  End;
  EmitLn(U8('<b>Sortie compl' + #138 + 'te du compilateur&nbsp;:</b><br><br>'));
  EmitLn('<table width=100% bgcolor="#ffffcc"><tr><td><code><pre>');
  Assign(T, Msg);
  Reset(T);
  If IOResult = 0 Then
  Begin
    While Not Eof(T) Do
    Begin
      ReadLn(T, L);
      If IOResult <> 0 Then Break;
      EmitLn(Html(U8(L)));
    End;
    Close(T);
    If IOResult <> 0 Then ;
  End;
  EmitLn('</pre></code></td></tr></table><br>');
  PageEnd;
  UnlockBuild;
  Halt(1);
End;

{ ---------------- lancement du site ---------------- }

Function SessionCookie : String;
Var C, Nm : String; K, E : LongInt;
Begin
  SessionCookie := '';
  C := GetEnv('HTTP_COOKIE');
  Nm := 'ASP.NET_SessionId=';
  K := Pos(Nm, C);
  If K = 0 Then Exit;
  C := Copy(C, K + Length(Nm), 255);
  E := Pos(';', C);
  If E > 0 Then C := Copy(C, 1, E - 1);
  While (C <> '') And (C[Length(C)] = ' ') Do Delete(C, Length(C), 1);
  If Length(C) = 24 Then SessionCookie := C;
End;

Procedure RunSite;
Var Code : LongInt; R, S, Id : String;
Begin
  R := Root;
  If (Length(R) > 3) And (R[Length(R)] In ['\', '/']) Then Delete(R, Length(R), 1);
  S := SesDir;
  If (Length(S) > 3) And (S[Length(S)] In ['\', '/']) Then Delete(S, Length(S), 1);
  SwapVectors;
  Exec(SiteExe, Q('/zasproot:' + R) + ' ' + Q('/zaspses:' + S));
  SwapVectors;
  If DosError <> 0 Then
    FatalPage('Erreur de configuration', 'Impossible de lancer le programme du site (' + SiteExe + ', erreur ' + IStr(DosError) + ').');
  Code := DosExitCode;
  If Code <> 0 Then
  Begin
    { programme arrete en erreur : le verrou de sa session ne sera pas
      efface par lui }
    Id := SessionCookie;
    If Id <> '' Then EraseFile(SesDir + Id + '.lck');
  End;
  Halt(Code);
End;

{ ---------------- programme principal ---------------- }

Procedure Help;
Begin
  WriteLn('ASPNET - Zero ASP.NET : pages ASP.NET Web Forms par CGI (OS2-Zero)');
  WriteLn;
  WriteLn('  ASPNET                  gestionnaire CGI (variable PATH_TRANSLATED)');
  WriteLn('  ASPNET page.aspx        sert la page (variables CGI par SET)');
  WriteLn('  ASPNET /BUILD dossier   compile seulement le site et affiche les messages');
  WriteLn;
  WriteLn('Le site (dossier de Web.config) est compil' + #130 + ' par CSC.EXE /target:aspnet dans');
  WriteLn('<racine>\obj\ZeroAspNet\SITE.EXE quand un source a chang' + #130 + ', puis SITE.EXE');
  WriteLn('sert la page (sessions dans <racine>\obj\ZeroAspNet\Sessions).');
End;

Var
  A, P : String;
  I : LongInt;
  T : Text;
  L : String;

Begin
  BuildOnly := False; HaveLock := False;
  PagePath := '';
  I := 1;
  While I <= ParamCount Do
  Begin
    A := ParamStr(I);
    If (A = '/?') Or (UpS(A) = '/H') Or (UpS(A) = '/HELP') Or (A = '-?') Then Begin Help; Halt(0); End
    Else If UpS(A) = '/BUILD' Then BuildOnly := True
    Else PagePath := A;
    Inc(I);
  End;
  If PagePath = '' Then PagePath := GetEnv('PATH_TRANSLATED');
  If PagePath = '' Then PagePath := GetEnv('SCRIPT_FILENAME');
  If PagePath = '' Then
  Begin
    If BuildOnly Then Begin Help; Halt(1); End;
    FatalPage('Erreur de configuration', 'ASPNET.EXE est un gestionnaire CGI : la variable PATH_TRANSLATED (ou SCRIPT_FILENAME) doit donner la page demand' + #130 + 'e. ASPNET /? donne l''aide.');
  End;
  PagePath := SlashFix(PagePath);
  { PATH_TRANSLATED peut porter un PATH_INFO (page.aspx/suite) }
  P := LoS(PagePath);
  For I := 1 To Length(P) - 4 Do
    If ((Copy(P, I, 5) = '.aspx') Or (Copy(P, I, 5) = '.ashx') Or (Copy(P, I, 5) = '.asmx')) And
       ((I + 5 > Length(P)) Or (P[I + 5] = SEP)) Then
    Begin
      PagePath := Copy(PagePath, 1, I + 4);
      Break;
    End;
  If BuildOnly And DirExists(PagePath) Then Root := AddSep(PagePath)
  Else Root := FindRoot(PagePath);
  { une page qui n'existe pas : le programme du site rend la page 404
    d'ASP.NET (ressource introuvable) }
  ChooseOutDir;
  CscExe := FindCsc;
  CollectSources;
  If NFiles = 0 Then FatalPage('Erreur de configuration', 'Aucune page ASP.NET dans le site ' + Root + '.');
  If NFiles >= MAXF - 1 Then FatalPage('Erreur de configuration', 'Trop de fichiers sources dans le site ' + Root + ' (' + IStr(MAXF) + ' au plus).');
  If NeedBuild Then
  Begin
    LockBuild;
    { une autre requete a peut-etre compile pendant l'attente }
    If NeedBuild Then Build;
    UnlockBuild;
  End;
  If BuildOnly Then
  Begin
    WriteLn('Racine du site : ', Root);
    WriteLn('Sources        : ', NFiles);
    WriteLn('Programme      : ', SiteExe);
    Assign(T, OutDir + 'CSC.MSG');
    Reset(T);
    If IOResult = 0 Then
    Begin
      While Not Eof(T) Do Begin ReadLn(T, L); WriteLn(L); End;
      Close(T);
    End;
    If Exists(SiteExe) Then Halt(0) Else Halt(1);
  End;
  RunSite;
End.
