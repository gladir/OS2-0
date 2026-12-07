{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: MAKEINI - recreer les fichiers d'initialisation OS2.INI
  (utilisateur) et OS2SYS.INI (systeme) a partir d'un fichier .RC.
}

{ MAKEINI fichier.INI fichier.RC
  MAKEINI utilisateur.INI systeme.INI

  Les reglages du systeme (valeurs par defaut des applications, affichage,
  pays, bureau...) sont dans le fichier d'initialisation de l'utilisateur
  (C:\OS2.INI dans OS2-Zero, variable USER_INI), les imprimantes et les
  files d'attente dans celui du systeme (C:\OS2SYS.INI, variable
  SYSTEM_INI). Si un de ces fichiers est endommage, MAKEINI en refait un
  avec les valeurs par defaut :

    MAKEINI C:\OS2.INI INI.RC          fichier de l'utilisateur
    MAKEINI C:\OS2SYS.INI INISYS.RC    fichier du systeme
    MAKEINI C:\OS2.INI C:\OS2SYS.INI   les deux d'un coup (INI.RC et
                                       INISYS.RC sont cherches dans le
                                       repertoire de MAKEINI.EXE, puis
                                       C:\ et C:\OS2)

  Les noms peuvent etre changes (ex. MAKEINI C:\MONPROF.INI INI.RC) ; le
  Presentation Manager prend les noms des variables USER_INI et
  SYSTEM_INI (SET USER_INI=... dans CONFIG.SYS, comme PROTSHELL d'OS/2).

  Format du fichier .RC (celui d'OS/2) :

    CODEPAGE 850
    STRINGTABLE REPLACEMODE
    BEGIN
      "PM_National" "iCountry" "2"
      "PMSHELL" "LAUNCHPAD" "1"
    END

  Chaque ligne donne l'application, la cle et la valeur (chaines entre
  guillemets, avec \n \t \\ \" \0 \xHH). REPLACEMODE remplace les valeurs
  deja presentes ; KEEPDATA garde celles du fichier existant et n'ajoute
  que les cles absentes. Les commentaires /* ... */ et // sont permis.

  Le fichier .INI garde ce qu'il contenait (les cles absentes du .RC ne
  sont pas effacees). S'il est endommage (en-tete ou chaines hors du
  fichier), il est renomme en .BAK et un nouveau fichier est cree.

  Format binaire ecrit (celui que lit PMMERGE.DLL) : en-tete de 20 octets
  (-1, premiere application, taille du fichier, 0, 0) ; application de
  20 octets (suivante, premiere cle, 0, longueur du nom x 2, adresse du
  nom) ; cle de 24 octets (suivante, 0, longueur du nom x 2, adresse du
  nom, longueur des donnees x 2, adresse des donnees) ; les noms finissent
  par un zero, les valeurs de chaine aussi.

  PMMERGE.DLL garde les profils en memoire tant que le Presentation
  Manager tourne : apres MAKEINI sur C:\OS2.INI ou C:\OS2SYS.INI, il faut
  redemarrer OS2-Zero pour que le bureau relise les fichiers. }

Program MakeIni;

{$R-,S-,I-}

Const
  MaxRec  = 4096;
  PoolMax = 262143;

Var
  RApp, RKey : Array[0..MaxRec - 1] Of String[95];
  ROfs, RLen : Array[0..MaxRec - 1] Of LongInt;
  NRec : LongInt;
  Pool : Array[0..PoolMax] Of Byte;
  PoolLen : LongInt;
  Buf : Array[0..PoolMax] Of Byte;
  BufLen : LongInt;
  Added, Replaced, Kept : LongInt;
  A1, A2, Dir : String;

Function StrToUpper(S : String) : String;
Var J : Integer;
Begin
  For J := 1 To Length(S) Do S[J] := UpCase(S[J]);
  StrToUpper := S;
End;

Function RdL(P : LongInt) : LongInt;
Begin
  RdL := LongInt(Buf[P]) Or (LongInt(Buf[P + 1]) Shl 8) Or (LongInt(Buf[P + 2]) Shl 16) Or
         (LongInt(Buf[P + 3]) Shl 24);
End;

Function RdW(P : LongInt) : LongInt;
Begin
  RdW := LongInt(Buf[P]) Or (LongInt(Buf[P + 1]) Shl 8);
End;

Procedure WrL(P, V : LongInt);
Begin
  Buf[P] := V And $FF; Buf[P + 1] := (V Shr 8) And $FF;
  Buf[P + 2] := (V Shr 16) And $FF; Buf[P + 3] := (V Shr 24) And $FF;
End;

Procedure WrW(P, V : LongInt);
Begin
  Buf[P] := V And $FF; Buf[P + 1] := (V Shr 8) And $FF;
End;

Function FileExists(N : String) : Boolean;
Var F : File;
Begin
  Assign(F, N);
  Reset(F, 1);
  If IOResult = 0 Then
  Begin
    Close(F);
    FileExists := True;
  End
  Else FileExists := False;
End;

{ lire un fichier dans Buf ; False s'il manque ou s'il est trop gros }
Function LoadFile(N : String) : Boolean;
Var F : File; Sz, Got : LongInt;
Begin
  LoadFile := False;
  BufLen := 0;
  Assign(F, N);
  Reset(F, 1);
  If IOResult <> 0 Then Exit;
  Sz := FileSize(F);
  If Sz > PoolMax Then
  Begin
    Close(F);
    Exit;
  End;
  Got := 0;
  If Sz > 0 Then BlockRead(F, Buf, Sz, Got);
  Close(F);
  If IOResult <> 0 Then Exit;
  BufLen := Got;
  LoadFile := Got = Sz;
End;

Function FindRec(Const App, Key : String) : LongInt;
Var J : LongInt;
Begin
  FindRec := -1;
  For J := 0 To NRec - 1 Do
    If (RApp[J] = App) And (RKey[J] = Key) Then
    Begin
      FindRec := J;
      Exit;
    End;
End;

{ ajouter ou remplacer (App, Key) = N octets de Src ; Keep : ne pas
  remplacer une valeur deja presente }
Procedure PutRec(Const App, Key : String; Src : LongInt; N : LongInt; Keep : Boolean);
Var J, K : LongInt;
Begin
  J := FindRec(App, Key);
  If (J >= 0) And Keep Then
  Begin
    Inc(Kept);
    Exit;
  End;
  If PoolLen + N > PoolMax Then
  Begin
    WriteLn('MAKEINI : trop de donn'#130'es (', PoolMax, ' octets au plus).');
    Halt(1);
  End;
  If J < 0 Then
  Begin
    If NRec >= MaxRec Then
    Begin
      WriteLn('MAKEINI : trop de cl'#130's (', MaxRec, ' au plus).');
      Halt(1);
    End;
    J := NRec;
    Inc(NRec);
    RApp[J] := App; RKey[J] := Key;
    Inc(Added);
  End
  Else Inc(Replaced);
  ROfs[J] := PoolLen; RLen[J] := N;
  For K := 0 To N - 1 Do Pool[PoolLen + K] := Mem[0:Src + K];
  PoolLen := PoolLen + N;
End;

{ chaine du fichier .INI a la position P (Len avec le zero final) }
Function IniStr(P, Len : LongInt) : String;
Var S : String; J : LongInt;
Begin
  S := '';
  For J := 0 To Len - 2 Do
    If (J < 95) And (Buf[P + J] <> 0) Then S := S + Chr(Buf[P + J]);
  IniStr := S;
End;

{ lire un .INI existant ; False s'il est endommage }
Function ReadIni : Boolean;
Var A, Kp, Na, Nk, Dk, Ok, Ga, Gk : LongInt; App, Key : String;
Begin
  ReadIni := False;
  If (BufLen < 20) Or (RdL(0) <> -1) Or (RdL(8) <> BufLen) Then Exit;
  A := RdL(4); Ga := 0;
  While A <> 0 Do
  Begin
    If (A < 20) Or (A + 20 > BufLen) Or (Ga > 4096) Then Exit;
    Na := RdW(A + 12); Ok := RdL(A + 16);
    If (Na < 1) Or (Ok < 20) Or (Ok + Na > BufLen) Then Exit;
    App := IniStr(Ok, Na);
    Kp := RdL(A + 4); Gk := 0;
    While Kp <> 0 Do
    Begin
      If (Kp < 20) Or (Kp + 24 > BufLen) Or (Gk > 16384) Then Exit;
      Nk := RdW(Kp + 8); Ok := RdL(Kp + 12);
      If (Nk < 1) Or (Ok < 20) Or (Ok + Nk > BufLen) Then Exit;
      Key := IniStr(Ok, Nk);
      Dk := RdW(Kp + 16); Ok := RdL(Kp + 20);
      If (Ok < 0) Or (Ok + Dk > BufLen) Then Exit;
      PutRec(App, Key, LongInt(@Buf) + Ok, Dk, False);
      Kp := RdL(Kp); Inc(Gk);
    End;
    A := RdL(A); Inc(Ga);
  End;
  ReadIni := True;
End;

{ ecrire le .INI : applications dans l'ordre de leur premiere cle }
Function WriteIni(N : String) : Boolean;
Var Done : Array[0..MaxRec - 1] Of Boolean;
    I, J, P, AppStart, KeyPos, Nx : LongInt; F : File; W : LongInt;
Begin
  WriteIni := False;
  For I := 0 To NRec - 1 Do Done[I] := False;
  FillChar(Buf, 20, 0);
  WrL(0, -1);
  If NRec > 0 Then WrL(4, 20);
  P := 20; AppStart := 0;
  For I := 0 To NRec - 1 Do
    If Not Done[I] Then
    Begin
      If P + 20 + Length(RApp[I]) + 1 > PoolMax Then Exit;
      If AppStart > 0 Then WrL(AppStart, P);
      AppStart := P;
      WrL(P, 0); WrL(P + 4, 0); WrL(P + 8, 0);
      WrW(P + 12, Length(RApp[I]) + 1); WrW(P + 14, Length(RApp[I]) + 1); WrL(P + 16, P + 20);
      For J := 1 To Length(RApp[I]) Do Buf[P + 19 + J] := Ord(RApp[I][J]);
      Buf[P + 20 + Length(RApp[I])] := 0;
      P := P + 20 + Length(RApp[I]) + 1;
      WrL(AppStart + 4, P);
      KeyPos := 0;
      For J := I To NRec - 1 Do
        If (Not Done[J]) And (RApp[J] = RApp[I]) Then
        Begin
          Nx := P + 24 + Length(RKey[J]) + 1 + RLen[J];
          If Nx > PoolMax Then Exit;
          WrL(P, Nx); WrL(P + 4, 0);
          WrW(P + 8, Length(RKey[J]) + 1); WrW(P + 10, Length(RKey[J]) + 1); WrL(P + 12, P + 24);
          For W := 1 To Length(RKey[J]) Do Buf[P + 23 + W] := Ord(RKey[J][W]);
          Buf[P + 24 + Length(RKey[J])] := 0;
          WrW(P + 16, RLen[J]); WrW(P + 18, RLen[J]); WrL(P + 20, P + 24 + Length(RKey[J]) + 1);
          If RLen[J] > 0 Then Move(Pool[ROfs[J]], Buf[P + 24 + Length(RKey[J]) + 1], RLen[J]);
          KeyPos := P;
          P := Nx;
          Done[J] := True;
        End;
      If KeyPos > 0 Then WrL(KeyPos, 0);
    End;
  WrL(8, P);
  Assign(F, N);
  Rewrite(F, 1);
  If IOResult <> 0 Then Exit;
  W := 0;
  BlockWrite(F, Buf, P, W);
  Close(F);
  WriteIni := (IOResult = 0) And (W = P);
End;

{ ------------------------------------------------------------------ }
{ Lecture du fichier .RC                                             }
{ ------------------------------------------------------------------ }

Var
  RcPos, RcLine : LongInt;
  Tok : String;
  TokStr : Boolean;          { le jeton est une chaine entre guillemets }
  TokBin : Array[0..1023] Of Byte;
  TokLen : LongInt;

Procedure RcError(S : String);
Begin
  WriteLn('MAKEINI : ligne ', RcLine, ' du fichier .RC : ', S);
  Halt(1);
End;

Function HexDig(C : Char) : LongInt;
Begin
  C := UpCase(C);
  If C In ['0'..'9'] Then HexDig := Ord(C) - 48
  Else If C In ['A'..'F'] Then HexDig := Ord(C) - 55
  Else HexDig := -1;
End;

{ jeton suivant : mot, nombre ou chaine ; '' a la fin }
Procedure NextTok;
Var C : Char; V, D : LongInt;
Begin
  Tok := ''; TokStr := False; TokLen := 0;
  { blancs et commentaires }
  While RcPos < BufLen Do
  Begin
    C := Chr(Buf[RcPos]);
    If C = #10 Then
    Begin
      Inc(RcLine); Inc(RcPos);
    End
    Else If C In [' ', #9, #13, #26] Then Inc(RcPos)
    Else If (C = '/') And (RcPos + 1 < BufLen) And (Buf[RcPos + 1] = Ord('*')) Then
    Begin
      RcPos := RcPos + 2;
      While (RcPos + 1 < BufLen) And Not ((Buf[RcPos] = Ord('*')) And (Buf[RcPos + 1] = Ord('/'))) Do
      Begin
        If Buf[RcPos] = 10 Then Inc(RcLine);
        Inc(RcPos);
      End;
      RcPos := RcPos + 2;
    End
    Else If (C = '/') And (RcPos + 1 < BufLen) And (Buf[RcPos + 1] = Ord('/')) Then
    Begin
      While (RcPos < BufLen) And (Buf[RcPos] <> 10) Do Inc(RcPos);
    End
    Else Break;
  End;
  If RcPos >= BufLen Then Exit;
  C := Chr(Buf[RcPos]);
  If C = '"' Then
  Begin
    TokStr := True;
    Inc(RcPos);
    While (RcPos < BufLen) And (Buf[RcPos] <> Ord('"')) Do
    Begin
      If Buf[RcPos] = 10 Then RcError('cha'#140'ne non termin'#130'e');
      C := Chr(Buf[RcPos]);
      Inc(RcPos);
      If (C = '\') And (RcPos < BufLen) Then
      Begin
        C := Chr(Buf[RcPos]);
        Inc(RcPos);
        Case C Of
          'n' : C := #10;
          'r' : C := #13;
          't' : C := #9;
          'x', 'X' :
            Begin
              V := 0; D := 0;
              While (D < 2) And (RcPos < BufLen) And (HexDig(Chr(Buf[RcPos])) >= 0) Do
              Begin
                V := V * 16 + HexDig(Chr(Buf[RcPos]));
                Inc(RcPos); Inc(D);
              End;
              C := Chr(V);
            End;
          '0'..'7' :
            Begin
              V := Ord(C) - 48; D := 1;
              While (D < 3) And (RcPos < BufLen) And (Buf[RcPos] In [48..55]) Do
              Begin
                V := V * 8 + Buf[RcPos] - 48;
                Inc(RcPos); Inc(D);
              End;
              C := Chr(V And 255);
            End;
        End;
      End;
      If TokLen < 1023 Then
      Begin
        TokBin[TokLen] := Ord(C);
        Inc(TokLen);
      End;
      If (Length(Tok) < 255) Then Tok := Tok + C;
    End;
    If RcPos >= BufLen Then RcError('cha'#140'ne non termin'#130'e');
    Inc(RcPos);
    { chaines collees : "abc" "def" ne sont pas reunies (trois champs) }
    Exit;
  End;
  While (RcPos < BufLen) And Not (Chr(Buf[RcPos]) In [' ', #9, #13, #10, '"', ',']) Do
  Begin
    Tok := Tok + Chr(Buf[RcPos]);
    Inc(RcPos);
  End;
  If (Tok = '') And (RcPos < BufLen) Then
  Begin
    Tok := Chr(Buf[RcPos]);   { virgule }
    Inc(RcPos);
  End;
End;

{ lire le .RC (deja dans Buf) dans la table }
Procedure ParseRc;
Var Keep : Boolean; App, Key : String; Cnt : LongInt;
Begin
  RcPos := 0; RcLine := 1; Cnt := 0;
  NextTok;
  While Tok <> '' Do
  Begin
    If TokStr Then RcError('cha'#140'ne hors d''un bloc STRINGTABLE');
    If StrToUpper(Tok) = 'CODEPAGE' Then
    Begin
      NextTok;      { la page de codes (850) : les octets sont copies tels quels }
      NextTok;
    End
    Else If StrToUpper(Tok) = 'STRINGTABLE' Then
    Begin
      Keep := False;
      NextTok;
      While (Tok <> '') And Not TokStr And (StrToUpper(Tok) <> 'BEGIN') And (Tok <> '{') Do
      Begin
        If StrToUpper(Tok) = 'KEEPDATA' Then Keep := True
        Else If StrToUpper(Tok) = 'REPLACEMODE' Then Keep := False;
        NextTok;
      End;
      If Tok = '' Then RcError('BEGIN attendu');
      NextTok;
      While (Tok <> '') And Not ((Not TokStr) And ((StrToUpper(Tok) = 'END') Or (Tok = '}'))) Do
      Begin
        While Tok = ',' Do NextTok;
        If Not TokStr Then RcError('cha'#140'ne attendue au lieu de ' + Tok);
        App := Tok;
        NextTok;
        If Tok = ',' Then NextTok;
        If Not TokStr Then RcError('nom de cl'#130' attendu');
        Key := Tok;
        NextTok;
        If Tok = ',' Then NextTok;
        If Not TokStr Then RcError('valeur attendue');
        TokBin[TokLen] := 0;
        If (Length(App) > 95) Or (Length(Key) > 95) Then RcError('nom trop long (95 caract'#138'res au plus)');
        PutRec(App, Key, LongInt(@TokBin), TokLen + 1, Keep);
        Inc(Cnt);
        NextTok;
      End;
      If Tok = '' Then RcError('END attendu');
      NextTok;
    End
    Else RcError('mot inconnu : ' + Tok);
  End;
  If Cnt = 0 Then
  Begin
    WriteLn('MAKEINI : le fichier .RC ne contient aucune valeur.');
    Halt(1);
  End;
End;

{ ------------------------------------------------------------------ }

Procedure Help;
Begin
  WriteLn('MAKEINI : Cette commande permet de recr'#130'er un fichier d''initialisation');
  WriteLn('          (OS2.INI ou OS2SYS.INI) avec les valeurs par d'#130'faut.');
  WriteLn;
  WriteLn('Syntaxe : MAKEINI fichier.INI fichier.RC');
  WriteLn('          MAKEINI utilisateur.INI syst'#138'me.INI');
  WriteLn;
  WriteLn('  MAKEINI C:\OS2.INI INI.RC          fichier de l''utilisateur');
  WriteLn('  MAKEINI C:\OS2SYS.INI INISYS.RC    fichier du syst'#138'me');
  WriteLn('  MAKEINI C:\OS2.INI C:\OS2SYS.INI   les deux (INI.RC et INISYS.RC)');
  WriteLn;
  WriteLn('Le fichier .INI endommag'#130' est renomm'#130' en .BAK. Red'#130'marrez ensuite');
  WriteLn('OS2-Zero pour que le Presentation Manager relise les fichiers.');
End;

Function BakName(N : String) : String;
Var P, J : LongInt;
Begin
  P := 0;
  For J := 1 To Length(N) Do
    If N[J] = '.' Then P := J
    Else If N[J] = '\' Then P := 0;
  If P > 0 Then BakName := Copy(N, 1, P - 1) + '.BAK' Else BakName := N + '.BAK';
End;

{ chercher un .RC : tel quel, puis dans le repertoire de MAKEINI, C:\, C:\OS2 }
Function FindRc(N : String) : String;
Begin
  FindRc := N;
  If FileExists(N) Then Exit;
  If (Pos('\', N) = 0) And (Pos(':', N) = 0) Then
  Begin
    If (Dir <> '') And FileExists(Dir + N) Then FindRc := Dir + N
    Else If FileExists('C:\' + N) Then FindRc := 'C:\' + N
    Else If FileExists('C:\OS2\' + N) Then FindRc := 'C:\OS2\' + N;
  End;
End;

Procedure Make(Ini, Rc : String);
Var F : File; Bak : String; Fresh : Boolean;
Begin
  NRec := 0; PoolLen := 0; Added := 0; Replaced := 0; Kept := 0;
  Rc := FindRc(Rc);
  Fresh := True;
  { fichier existant : garder son contenu s'il est valable }
  If LoadFile(Ini) Then
  Begin
    If ReadIni Then
    Begin
      Fresh := False;
      WriteLn(Ini, ' : ', NRec, ' cl'#130'(s) conserv'#130'e(s).');
    End
    Else
    Begin
      NRec := 0; PoolLen := 0;
      Bak := BakName(Ini);
      Assign(F, Bak);
      Erase(F);
      If IOResult <> 0 Then ;
      Assign(F, Ini);
      Rename(F, Bak);
      If IOResult <> 0 Then
      Begin
        WriteLn('MAKEINI : ', Ini, ' est endommag'#130' et ne peut pas '#136'tre renomm'#130' en ', Bak, '.');
        Halt(1);
      End;
      WriteLn(Ini, ' est endommag'#130' : renomm'#130' en ', Bak, '.');
    End;
  End;
  Added := 0; Replaced := 0;
  If Not LoadFile(Rc) Then
  Begin
    WriteLn('SYS0002: Le fichier ', Rc, ' est introuvable.');
    Halt(1);
  End;
  ParseRc;
  If Not WriteIni(Ini) Then
  Begin
    WriteLn('MAKEINI : impossible d'''#130'crire ', Ini, '.');
    Halt(1);
  End;
  If Fresh Then Write(Ini, ' cr'#130#130' ') Else Write(Ini, ' mis '#133' jour ');
  WriteLn('d''apr'#138's ', Rc, ' : ', Added, ' cl'#130'(s) ajout'#130'e(s), ', Replaced, ' remplac'#130'e(s), ',
          Kept, ' gard'#130'e(s).');
End;

Var
  K : LongInt;
  U1, U2, Exe : String;

Begin
  If ParamCount <> 2 Then
  Begin
    A1 := StrToUpper(ParamStr(1));
    If (ParamCount = 0) Or (A1 = '/?') Or (A1 = '-?') Or (A1 = '/H') Then
    Begin
      Help;
      Halt(0);
    End;
    WriteLn('SYS1003: La syntaxe de la commande est incorrecte.');
    WriteLn('         MAKEINI fichier.INI fichier.RC');
    Halt(1);
  End;
  A1 := ParamStr(1); A2 := ParamStr(2);
  U1 := StrToUpper(A1); U2 := StrToUpper(A2);
  { repertoire de MAKEINI.EXE }
  Exe := ParamStr(0); Dir := '';
  For K := Length(Exe) DownTo 1 Do
    If Exe[K] = '\' Then
    Begin
      Dir := Copy(Exe, 1, K);
      Break;
    End;
  If Copy(U2, Length(U2) - 2, 3) = '.RC' Then Make(A1, A2)
  Else
  Begin
    { MAKEINI utilisateur systeme }
    Make(A1, 'INI.RC');
    Make(A2, 'INISYS.RC');
  End;
  If (Pos('OS2.INI', U1) > 0) Or (Pos('OS2SYS.INI', U1) > 0) Or (Pos('OS2SYS.INI', U2) > 0) Then
    WriteLn('Red'#130'marrez OS2-Zero pour que le Presentation Manager relise les fichiers.');
End.
