{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2021
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: MODE - regler les peripheriques : ports serie (COMn),
  imprimantes (LPTn), clavier et ecran (CON), pages de codes.
}

{ D'apres MODE.PAS de MSDOS-0 (CON RATE= DELAY=, modes d'affichage),
  refait pour OS2-Zero avec toutes les formes de la commande d'OS/2 :

  MODE [peripherique] [/STATUS]
      etat de CON, COM1 a COM4, LPT1 a LPT3 (ou d'un seul).
  MODE peripherique CODEPAGE PREPARE=((page[,page]) [fichier])
  MODE peripherique CODEPAGE SELECT=page
  MODE peripherique CODEPAGE REFRESH
  MODE peripherique CODEPAGE /STATUS
      peripherique : CON ou LPTn ; abreviations CP, PREP, SEL, REF, /STA.
      Pages admises : 437 850 852 860 863 865 (deux au plus). La police
      de l'ecran est celle du noyau (850) : la page choisie est celle que
      rend l'INT 21h 6601h aux sessions DOS (6602h la change) ; le fichier
      .DCP n'est pas lu.
  MODE COMm[:] b[,p[,d[,s[,r]]]]
  MODE COMm[:] BAUD=b PARITY=p DATA=d STOP=s RETRY=r
      b : 110 150 300 600 1200 2400 4800 9600 19200 (abreviations 11 15
      30 60 12 24 48 96 19), et 38400 57600 115200 ; p : N E O M S ;
      d : 5 a 8 ; s : 1, 1.5 (ou 1,5) ou 2 ; r : B E P R N. Un champ omis
      garde sa valeur. L'UART est programme par le noyau (KrnTaskCtl 105) ;
      COM1 est aussi la console serie d'OS2-Zero (115200 bauds au depart).
      Les autres mots d'OS/2 (TO= XON= IDSR= ODSR= OCTS= DTR= RTS=
      BUFFER=) sont acceptes sans effet.
  MODE CON RATE=r DELAY=d
      cadence de repetition 1 (2 car./s) a 32 (30 car./s), delai 1 a 4
      (250 ms a 1 s) : commande F3h du clavier (KrnKbdCtl 9).
  MODE LPTn[:] [c][,[l][,r]]
  MODE LPTn[:] COLS=c LINES=l RETRY=r
      c : 80 ou 132 colonnes, l : 6 ou 8 lignes par pouce, r : B E P R N.
      MODE envoie a l'imprimante les codes Epson/IBM (SI 132 colonnes,
      DC2 80 colonnes, ESC 0 8 lignes/pouce, ESC 2 6 lignes/pouce) ; RETRY
      est garde par le noyau (B E P : attente plus longue, R : une
      imprimante occupee est consideree comme prete).
  MODE LPTn[:]=COMm[:]
      les sorties vers LPTn vont au port serie COMm (MODE LPTn annule).
  MODE adaptateur[,decalage[,T]]
  MODE [adaptateur][,n]
  MODE CON COLS=c LINES=n
      adaptateur : 40 80 BW40 BW80 CO40 CO80 MONO ; n : 25, 43 ou 50.
      L'ecran texte d'OS2-Zero est de 80 x 25 : 80, BW80, CO80, MONO et
      25 lignes sont acceptes (l'ecran est efface, VioSetMode) ; 40
      colonnes, 43 et 50 lignes sont refuses. Le decalage R/L ne sert
      qu'aux ecrans CGA (sans effet en VGA) ; T affiche une mire. }

Program Mode;

{$R-,S-,I-}

Function KTaskCtl(Op, P1, P2, P3 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnTaskCtl';
Function KKbdCtl(Op, V : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnKbdCtl';
Function VioSetMode(PMode, Hvio : LongInt) : LongInt; External 'VIOCALLS';

Var
  Cfg, Cfg2 : Array[0..7] Of LongInt;
  Cp : Array[0..1] Of LongInt;
  VMode : Array[0..5] Of Word;
  Args, U, Dev, R : String;
  I, N : LongInt;

Function StrToUpper(S : String) : String;
Var J : Integer;
Begin
  For J := 1 To Length(S) Do S[J] := UpCase(S[J]);
  StrToUpper := S;
End;

Function IntStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IntStr := S;
End;

Function Trim(S : String) : String;
Begin
  While (Length(S) > 0) And (S[1] = ' ') Do Delete(S, 1, 1);
  While (Length(S) > 0) And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
  Trim := S;
End;

Function Hex(V : LongInt; D : Integer) : String;
Const H : Array[0..15] Of Char = '0123456789ABCDEF';
Var S : String; J : Integer;
Begin
  S := '';
  For J := 1 To D Do
  Begin
    S := H[V And 15] + S;
    V := V Shr 4;
  End;
  Hex := S;
End;

Function Val2(S : String; Var V : LongInt) : Boolean;
Var J : Integer;
Begin
  V := 0;
  Val2 := False;
  If S = '' Then Exit;
  For J := 1 To Length(S) Do
    If S[J] In ['0'..'9'] Then V := V * 10 + Ord(S[J]) - 48 Else Exit;
  Val2 := True;
End;

Procedure Fail(S : String);
Begin
  WriteLn('SYS1003: La syntaxe de la commande est incorrecte : ', S);
  Halt(1);
End;

Procedure Help;
Begin
  WriteLn('MODE : Cette commande permet de r'#130'gler les p'#130'riph'#130'riques.');
  WriteLn;
  WriteLn('  MODE [p'#130'riph'#130'rique] [/STATUS]');
  WriteLn('  MODE p'#130'riph'#130'rique CODEPAGE PREPARE=((page[,page]) [fichier])');
  WriteLn('  MODE p'#130'riph'#130'rique CODEPAGE SELECT=page | REFRESH | /STATUS');
  WriteLn('  MODE COMm[:] b[,p[,d[,s[,r]]]]');
  WriteLn('  MODE COMm[:] BAUD=b PARITY=p DATA=d STOP=s RETRY=r');
  WriteLn('  MODE CON RATE=r DELAY=d');
  WriteLn('  MODE LPTn[:] [c][,[l][,r]]   ou   MODE LPTn COLS=c LINES=l RETRY=r');
  WriteLn('  MODE LPTn[:]=COMm[:]');
  WriteLn('  MODE adaptateur[,d'#130'calage[,T]]   ou   MODE [adaptateur][,n]');
  WriteLn('  MODE CON COLS=c LINES=n');
  WriteLn;
  WriteLn('  b : 110 150 300 600 1200 2400 4800 9600 19200 (11 15 30 60 12 24 48 96 19)');
  WriteLn('  p : N E O M S   d : 5 '#133' 8   s : 1, 1.5 ou 2   r : B E P R N');
  WriteLn('  RATE : 1 '#133' 32 (2 '#133' 30 car./s)   DELAY : 1 '#133' 4 (250 ms '#133' 1 s)');
  WriteLn('  c : 80 ou 132 colonnes   l : 6 ou 8 lignes par pouce');
  WriteLn('  adaptateur : 40 80 BW40 BW80 CO40 CO80 MONO   n : 25 43 50');
  WriteLn('  pages de codes : 437 850 852 860 863 865');
End;

{ ------------------------------------------------------------------ }
{ Etat des peripheriques                                             }
{ ------------------------------------------------------------------ }

Function CpList : String;
Var S : String;
Begin
  N := KTaskCtl(108, -1, LongInt(@Cp), 0);
  S := '';
  If Cp[0] <> 0 Then S := IntStr(Cp[0]);
  If Cp[1] <> 0 Then S := S + ', ' + IntStr(Cp[1]);
  If S = '' Then S := '(aucune)';
  CpList := S;
End;

Procedure StatusCp(D : String);
Begin
  WriteLn('  Page de codes active   = ', KTaskCtl(107, -1, 0, 0));
  WriteLn('  Pages de codes pr'#130'par'#130'es = ', CpList);
End;

Procedure StatusCon;
Var T, C, V10 : LongInt;
Begin
  T := KKbdCtl(9, -1);
  C := T And 31;
  V10 := 2400 Div ((8 + (C And 7)) Shl ((C Shr 3) And 3));
  WriteLn(#144'tat de CON :');
  WriteLn('  COLS  = 80   LINES = 25');
  WriteLn('  RATE  = ', 32 - C, ' (', V10 Div 10, ',', V10 Mod 10, ' car./s)   DELAY = ',
          ((T Shr 8) And 3) + 1, ' (', (((T Shr 8) And 3) + 1) * 250, ' ms)');
  StatusCp('CON');
End;

Function StopStr(S : LongInt) : String;
Begin
  If S = 15 Then StopStr := '1.5'
  Else If S = 20 Then StopStr := '2'
  Else StopStr := '1';
End;

Procedure StatusCom(K : LongInt);
Begin
  FillChar(Cfg, SizeOf(Cfg), 0);
  KTaskCtl(105, K, 0, LongInt(@Cfg));
  Write(#144'tat de COM', K + 1, ' :');
  If Cfg[5] = 0 Then
  Begin
    WriteLn(' (port absent)');
    Exit;
  End;
  WriteLn(' (port ', Hex(Cfg[5], 3), 'h)');
  WriteLn('  BAUD = ', Cfg[0], '   PARITY = ', Chr(Cfg[3]), '   DATA = ', Cfg[1],
          '   STOP = ', StopStr(Cfg[2]), '   RETRY = ', Chr(Cfg[4]));
  If K = 0 Then WriteLn('  (console s'#130'rie et journal d''OS2-Zero)');
End;

Procedure StatusLpt(K : LongInt);
Begin
  FillChar(Cfg, SizeOf(Cfg), 0);
  KTaskCtl(106, K, 0, LongInt(@Cfg));
  Write(#144'tat de LPT', K + 1, ' :');
  If Cfg[4] = 0 Then Write(' (port absent)') Else Write(' (port ', Hex(Cfg[4], 3), 'h)');
  WriteLn;
  If (Cfg[4] <> 0) Or (Cfg[2] > 0) Then
    WriteLn('  COLS = ', Cfg[0], '   LINES = ', Cfg[1], '   RETRY = ', Chr(Cfg[3]));
  If Cfg[2] > 0 Then WriteLn('  Sorties redirig'#130'es vers COM', Cfg[2]);
End;

Procedure StatusAll;
Var K : LongInt;
Begin
  StatusCon;
  WriteLn;
  For K := 0 To 3 Do StatusCom(K);
  WriteLn;
  For K := 0 To 2 Do StatusLpt(K);
End;

{ ------------------------------------------------------------------ }
{ CODEPAGE                                                           }
{ ------------------------------------------------------------------ }

Function CpOk(V : LongInt) : Boolean;
Begin
  CpOk := (V = 437) Or (V = 850) Or (V = 852) Or (V = 860) Or (V = 863) Or (V = 865);
End;

Procedure DoCodepage(D, S : String);
Var P, Q, V, K : LongInt; W, F : String; L : Array[0..1] Of LongInt;
Begin
  S := Trim(S);
  If (Copy(S, 1, 8) = 'CODEPAGE') Then Delete(S, 1, 8)
  Else If Copy(S, 1, 2) = 'CP' Then Delete(S, 1, 2)
  Else Fail(S);
  S := Trim(S);
  If (S = '') Or (Copy(S, 1, 4) = '/STA') Then
  Begin
    WriteLn(#144'tat de ', D, ' :');
    StatusCp(D);
    Exit;
  End;
  If Copy(S, 1, 4) = 'PREP' Then
  Begin
    P := Pos('(', S);
    If P = 0 Then Fail(S);
    While (P <= Length(S)) And (S[P] = '(') Do Inc(P);
    Q := P;
    While (Q <= Length(S)) And (S[Q] <> ')') Do Inc(Q);
    W := Copy(S, P, Q - P) + ',';
    F := Trim(Copy(S, Q + 1, 255));
    While (F <> '') And (F[Length(F)] = ')') Do Delete(F, Length(F), 1);
    F := Trim(F);
    K := 0;
    While W <> '' Do
    Begin
      P := Pos(',', W);
      If Trim(Copy(W, 1, P - 1)) <> '' Then
      Begin
        If Not Val2(Trim(Copy(W, 1, P - 1)), V) Then Fail(W);
        If Not CpOk(V) Then
        Begin
          WriteLn('MODE : La page de codes ', V, ' n''est pas prise en charge (437 850 852 860 863 865).');
          Halt(1);
        End;
        If K >= 2 Then
        Begin
          WriteLn('MODE : Deux pages de codes au plus peuvent '#136'tre pr'#130'par'#130'es.');
          Halt(1);
        End;
        L[K] := V; Inc(K);
      End;
      Delete(W, 1, P);
    End;
    If K = 0 Then Fail(S);
    KTaskCtl(108, K, LongInt(@L), 0);
    Write('Pages de codes pr'#130'par'#130'es pour ', D, ' : ', L[0]);
    If K = 2 Then Write(', ', L[1]);
    WriteLn;
    If F <> '' Then
      WriteLn('(', F, ' : non lu, les polices de l'''#130'cran sont dans le noyau)');
  End
  Else If Copy(S, 1, 3) = 'SEL' Then
  Begin
    P := Pos('=', S);
    If P = 0 Then Fail(S);
    If Not Val2(Trim(Copy(S, P + 1, 255)), V) Then Fail(S);
    If KTaskCtl(107, V, 0, 0) < 0 Then
    Begin
      WriteLn('MODE : La page de codes ', V, ' n''est pas pr'#130'par'#130'e (MODE ', D,
              ' CODEPAGE PREPARE=...) : pages pr'#130'par'#130'es ', CpList, '.');
      Halt(1);
    End;
    WriteLn('Page de codes active pour ', D, ' : ', V);
  End
  Else If Copy(S, 1, 3) = 'REF' Then
    WriteLn('Page de codes ', KTaskCtl(107, -1, 0, 0), ' recharg'#130'e pour ', D, '.')
  Else Fail(S);
End;

{ ------------------------------------------------------------------ }
{ COMn                                                               }
{ ------------------------------------------------------------------ }

Function BaudOf(S : String) : LongInt;
Var V : LongInt;
Begin
  BaudOf := -1;
  If Not Val2(S, V) Then Exit;
  Case V Of
    11 : V := 110;
    15 : V := 150;
    30 : V := 300;
    60 : V := 600;
    12 : V := 1200;
    24 : V := 2400;
    48 : V := 4800;
    96 : V := 9600;
    19 : V := 19200;
  End;
  If (V = 110) Or (V = 150) Or (V = 300) Or (V = 600) Or (V = 1200) Or (V = 2400) Or
     (V = 4800) Or (V = 9600) Or (V = 19200) Or (V = 38400) Or (V = 57600) Or (V = 115200) Then
    BaudOf := V;
End;

Function StopOf(S : String) : LongInt;
Begin
  If S = '1' Then StopOf := 10
  Else If (S = '1.5') Or (S = '1,5') Then StopOf := 15
  Else If S = '2' Then StopOf := 20
  Else StopOf := -1;
End;

Procedure SetComField(Idx : LongInt; V : String);
Var X : LongInt;
Begin
  V := Trim(V);
  If V = '' Then Exit;
  Case Idx Of
    0 : Begin X := BaudOf(V); If X < 0 Then Fail('BAUD=' + V); Cfg[0] := X; End;
    1 : If (Length(V) = 1) And (V[1] In ['N', 'E', 'O', 'M', 'S']) Then Cfg[3] := Ord(V[1])
        Else Fail('PARITY=' + V);
    2 : If Val2(V, X) And (X >= 5) And (X <= 8) Then Cfg[1] := X Else Fail('DATA=' + V);
    3 : Begin X := StopOf(V); If X < 0 Then Fail('STOP=' + V); Cfg[2] := X; End;
    4 : If (Length(V) = 1) And (V[1] In ['B', 'E', 'P', 'R', 'N']) Then Cfg[4] := Ord(V[1])
        Else Fail('RETRY=' + V);
  End;
End;

Procedure DoCom(K : LongInt; S : String);
Var P, F : LongInt; W, Key, V : String;
Begin
  S := Trim(S);
  If (S = '') Or (Copy(S, 1, 4) = '/STA') Then
  Begin
    StatusCom(K);
    Exit;
  End;
  FillChar(Cfg, SizeOf(Cfg), 0);
  If KTaskCtl(105, K, 0, LongInt(@Cfg)) = 0 Then
  Begin
    WriteLn('MODE : Le port COM', K + 1, ' n''existe pas.');
    Halt(1);
  End;
  If Pos('=', S) > 0 Then
  Begin
    { BAUD= PARITY= DATA= STOP= RETRY= }
    S := S + ' ';
    While Trim(S) <> '' Do
    Begin
      S := Trim(S) + ' ';
      P := Pos(' ', S);
      W := Copy(S, 1, P - 1);
      Delete(S, 1, P);
      P := Pos('=', W);
      If P = 0 Then Fail(W);
      Key := Copy(W, 1, P - 1);
      V := Copy(W, P + 1, 255);
      If Key = 'BAUD' Then SetComField(0, V)
      Else If Key = 'PARITY' Then SetComField(1, V)
      Else If Key = 'DATA' Then SetComField(2, V)
      Else If Key = 'STOP' Then SetComField(3, V)
      Else If Key = 'RETRY' Then SetComField(4, V)
      Else If (Key = 'TO') Or (Key = 'XON') Or (Key = 'IDSR') Or (Key = 'ODSR') Or
              (Key = 'OCTS') Or (Key = 'DTR') Or (Key = 'RTS') Or (Key = 'BUFFER') Then
        WriteLn('(', Key, '= accept'#130' sans effet)')
      Else Fail(W);
    End;
  End
  Else
  Begin
    { b,p,d,s,r : 1.5 ou 1,5 pour STOP }
    F := 0;
    S := S + ',';
    While (S <> '') And (F <= 4) Do
    Begin
      P := Pos(',', S);
      W := Copy(S, 1, P - 1);
      Delete(S, 1, P);
      { STOP=1,5 ecrit avec une virgule }
      If (F = 3) And (W = '1') And (Copy(S, 1, 2) = '5,') Then
      Begin
        W := '1.5';
        Delete(S, 1, 2);
      End;
      SetComField(F, W);
      Inc(F);
    End;
    If Trim(S) <> '' Then Fail(S);
  End;
  If KTaskCtl(105, K, 1, LongInt(@Cfg)) <= 0 Then
  Begin
    WriteLn('SYS0087: Param'#138'tre non valable pour COM', K + 1, '.');
    Halt(1);
  End;
  StatusCom(K);
End;

{ ------------------------------------------------------------------ }
{ LPTn                                                               }
{ ------------------------------------------------------------------ }

Procedure PrnCodes(K : LongInt);
Var F : File; B : Array[0..3] Of Byte; N, W : LongInt;
Begin
  If Cfg[0] = 132 Then B[0] := 15 Else B[0] := 18;    { SI / DC2 }
  B[1] := 27;
  If Cfg[1] = 8 Then B[2] := Ord('0') Else B[2] := Ord('2');
  N := 3;
  Assign(F, 'LPT' + IntStr(K + 1));
  Rewrite(F, 1);
  If IOResult <> 0 Then
  Begin
    WriteLn('(imprimante LPT', K + 1, ' non ouverte : codes non envoy'#130's)');
    Exit;
  End;
  W := 0;
  BlockWrite(F, B, N, W);
  Close(F);
  If (IOResult <> 0) Or (W <> N) Then
    WriteLn('(imprimante LPT', K + 1, ' absente ou pas pr'#136'te : codes non envoy'#130's)');
End;

Procedure DoLpt(K : LongInt; S : String);
Var P, F, X : LongInt; W, Key, V : String;
Begin
  S := Trim(S);
  FillChar(Cfg, SizeOf(Cfg), 0);
  KTaskCtl(106, K, 0, LongInt(@Cfg));
  If Copy(S, 1, 4) = '/STA' Then
  Begin
    StatusLpt(K);
    Exit;
  End;
  If (Copy(S, 1, 8) = 'CODEPAGE') Or (Copy(S, 1, 2) = 'CP') Then
  Begin
    DoCodepage('LPT' + IntStr(K + 1), S);
    Exit;
  End;
  If Copy(S, 1, 1) = '=' Then
  Begin
    { LPTn=COMm }
    W := Trim(Copy(S, 2, 255));
    If (W <> '') And (W[Length(W)] = ':') Then Delete(W, Length(W), 1);
    If (Length(W) <> 4) Or (Copy(W, 1, 3) <> 'COM') Or Not (W[4] In ['1'..'4']) Then Fail(S);
    { le port serie doit exister (op 105 rend sa base, 0 s'il est absent) }
    FillChar(Cfg2, SizeOf(Cfg2), 0);
    If KTaskCtl(105, Ord(W[4]) - 49, 0, LongInt(@Cfg2)) <= 0 Then
    Begin
      WriteLn('MODE : Le port ', W, ' n''existe pas.');
      Halt(1);
    End;
    Cfg[2] := Ord(W[4]) - 48;
    If KTaskCtl(106, K, 1, LongInt(@Cfg)) < 0 Then Fail(S);
    WriteLn('LPT', K + 1, ': redirig'#130' vers ', W, ':');
    Exit;
  End;
  If S = '' Then
  Begin
    { MODE LPTn : annule la redirection }
    If Cfg[2] > 0 Then
    Begin
      Cfg[2] := 0;
      KTaskCtl(106, K, 1, LongInt(@Cfg));
      WriteLn('Redirection de LPT', K + 1, ': annul'#130'e.');
    End
    Else StatusLpt(K);
    Exit;
  End;
  If Pos('=', S) > 0 Then
  Begin
    S := S + ' ';
    While Trim(S) <> '' Do
    Begin
      S := Trim(S) + ' ';
      P := Pos(' ', S);
      W := Copy(S, 1, P - 1);
      Delete(S, 1, P);
      P := Pos('=', W);
      If P = 0 Then Fail(W);
      Key := Copy(W, 1, P - 1);
      V := Copy(W, P + 1, 255);
      If Key = 'COLS' Then
      Begin
        If Val2(V, X) And ((X = 80) Or (X = 132)) Then Cfg[0] := X Else Fail(W);
      End
      Else If Key = 'LINES' Then
      Begin
        If Val2(V, X) And ((X = 6) Or (X = 8)) Then Cfg[1] := X Else Fail(W);
      End
      Else If Key = 'RETRY' Then
      Begin
        If (Length(V) = 1) And (V[1] In ['B', 'E', 'P', 'R', 'N']) Then Cfg[3] := Ord(V[1]) Else Fail(W);
      End
      Else Fail(W);
    End;
  End
  Else
  Begin
    S := S + ',';
    F := 0;
    While (S <> '') And (F <= 2) Do
    Begin
      P := Pos(',', S);
      W := Trim(Copy(S, 1, P - 1));
      Delete(S, 1, P);
      If W <> '' Then
        Case F Of
          0 : If Val2(W, X) And ((X = 80) Or (X = 132)) Then Cfg[0] := X Else Fail(W);
          1 : If Val2(W, X) And ((X = 6) Or (X = 8)) Then Cfg[1] := X Else Fail(W);
          2 : If (Length(W) = 1) And (W[1] In ['B', 'E', 'P', 'R', 'N']) Then Cfg[3] := Ord(W[1]) Else Fail(W);
        End;
      Inc(F);
    End;
    If Trim(S) <> '' Then Fail(S);
  End;
  If KTaskCtl(106, K, 1, LongInt(@Cfg)) < 0 Then Fail(S);
  If Cfg[4] <> 0 Then PrnCodes(K);
  StatusLpt(K);
End;

{ ------------------------------------------------------------------ }
{ CON et affichage                                                   }
{ ------------------------------------------------------------------ }

Procedure SetText(Fb, Cols, Rows : LongInt);
Var Rc : LongInt;
Begin
  If Cols <> 80 Then
  Begin
    WriteLn('MODE : Mode d''affichage non pris en charge : l'''#130'cran texte d''OS2-Zero');
    WriteLn('       a 80 colonnes (les modes de 40 colonnes ne sont pas offerts).');
    Halt(1);
  End;
  If Rows <> 25 Then
  Begin
    WriteLn('MODE : ', Rows, ' lignes non prises en charge : l'''#130'cran texte d''OS2-Zero');
    WriteLn('       a 25 lignes.');
    Halt(1);
  End;
  VMode[0] := 12; VMode[1] := Fb Or (4 Shl 8);
  VMode[2] := 80; VMode[3] := 25; VMode[4] := 720; VMode[5] := 400;
  Rc := VioSetMode(LongInt(@VMode), 0);
  If Rc <> 0 Then
  Begin
    WriteLn('MODE : VioSetMode a rendu ', Rc, '.');
    Halt(1);
  End;
End;

Procedure TestPattern;
Var J : LongInt; S : String;
Begin
  S := '';
  For J := 0 To 79 Do S := S + Chr(48 + J Mod 10);
  Write(S);
  WriteLn('La mire va de 0 (colonne 1) '#133' 9 (colonne 80) : sur un '#130'cran VGA, le');
  WriteLn('d'#130'calage (R/L) n''est pas n'#130'cessaire.');
End;

{ adaptateur[,decalage[,T]] ou [adaptateur][,n] }
Procedure DoDisplay(S : String);
Var A, W2, W3 : String; P, Fb, Cols, Rows : LongInt;
Begin
  S := S + ',,';
  P := Pos(',', S); A := Trim(Copy(S, 1, P - 1)); Delete(S, 1, P);
  P := Pos(',', S); W2 := Trim(Copy(S, 1, P - 1)); Delete(S, 1, P);
  P := Pos(',', S); W3 := Trim(Copy(S, 1, P - 1)); Delete(S, 1, P);
  If Trim(S) <> '' Then Fail(S);
  Fb := 1; Cols := 80; Rows := 25;
  If A = '' Then
  Else If A = '40' Then Cols := 40
  Else If A = '80' Then Cols := 80
  Else If A = 'BW40' Then Begin Cols := 40; Fb := 5; End
  Else If A = 'BW80' Then Fb := 5
  Else If A = 'CO40' Then Cols := 40
  Else If A = 'CO80' Then Fb := 1
  Else If A = 'MONO' Then Fb := 0
  Else Fail(A);
  If (W2 = 'R') Or (W2 = 'L') Then
  Begin
    SetText(Fb, Cols, Rows);
    WriteLn('(d'#130'calage ', W2, ' : sans effet sur un '#130'cran VGA)');
    If W3 = 'T' Then TestPattern
    Else If W3 <> '' Then Fail(W3);
    Exit;
  End;
  If W3 <> '' Then Fail(W3);
  If W2 <> '' Then
    If Not Val2(W2, Rows) Or Not ((Rows = 25) Or (Rows = 43) Or (Rows = 50)) Then Fail(W2);
  SetText(Fb, Cols, Rows);
End;

Procedure DoCon(S : String);
Var P, X, Rate, Delay, Cols, Rows, T : LongInt; W, Key, V : String;
Begin
  S := Trim(S);
  If (S = '') Or (Copy(S, 1, 4) = '/STA') Then
  Begin
    StatusCon;
    Exit;
  End;
  If (Copy(S, 1, 8) = 'CODEPAGE') Or (Copy(S, 1, 2) = 'CP') Then
  Begin
    DoCodepage('CON', S);
    Exit;
  End;
  T := KKbdCtl(9, -1);
  Rate := 32 - (T And 31); Delay := ((T Shr 8) And 3) + 1;
  Cols := 0; Rows := 0;
  S := S + ' ';
  While Trim(S) <> '' Do
  Begin
    S := Trim(S) + ' ';
    P := Pos(' ', S);
    W := Copy(S, 1, P - 1);
    Delete(S, 1, P);
    P := Pos('=', W);
    If P = 0 Then Fail(W);
    Key := Copy(W, 1, P - 1);
    V := Copy(W, P + 1, 255);
    If Key = 'RATE' Then
    Begin
      If Val2(V, X) And (X >= 1) And (X <= 32) Then Rate := X Else Fail(W);
      Cols := Cols Or $10000;
    End
    Else If Key = 'DELAY' Then
    Begin
      If Val2(V, X) And (X >= 1) And (X <= 4) Then Delay := X Else Fail(W);
      Cols := Cols Or $10000;
    End
    Else If Key = 'COLS' Then
    Begin
      If Val2(V, X) And ((X = 40) Or (X = 80)) Then Cols := (Cols And $10000) Or X Else Fail(W);
    End
    Else If (Key = 'LINES') Or (Key = 'ROWS') Then
    Begin
      If Val2(V, X) And ((X = 25) Or (X = 43) Or (X = 50)) Then Rows := X Else Fail(W);
    End
    Else Fail(W);
  End;
  If (Cols And $10000) <> 0 Then
  Begin
    T := KKbdCtl(9, ((Delay - 1) Shl 8) Or (32 - Rate));
    WriteLn('Clavier : RATE = ', Rate, '   DELAY = ', Delay, ' (', Delay * 250, ' ms)');
  End;
  Cols := Cols And $FFFF;
  If (Cols <> 0) Or (Rows <> 0) Then
  Begin
    If Cols = 0 Then Cols := 80;
    If Rows = 0 Then Rows := 25;
    SetText(1, Cols, Rows);
  End;
End;

Begin
  Args := '';
  For I := 1 To ParamCount Do Args := Args + ParamStr(I) + ' ';
  U := Trim(StrToUpper(Args));
  If (U = '/?') Or (U = '-?') Or (U = '/H') Or (U = '/HELP') Then
  Begin
    Help;
    Halt(0);
  End;
  If (U = '') Or (Copy(U, 1, 4) = '/STA') Then
  Begin
    StatusAll;
    Halt(0);
  End;
  { peripherique et reste de la ligne }
  I := 1;
  While (I <= Length(U)) And Not (U[I] In [' ', ':', '=', ',']) Do Inc(I);
  Dev := Copy(U, 1, I - 1);
  R := Copy(U, I, 255);
  If Copy(R, 1, 1) = ':' Then Delete(R, 1, 1);
  R := Trim(R);
  If (Length(Dev) = 4) And (Copy(Dev, 1, 3) = 'COM') And (Dev[4] In ['1'..'4']) Then
    DoCom(Ord(Dev[4]) - 49, R)
  Else If (Length(Dev) = 4) And (Copy(Dev, 1, 3) = 'LPT') And (Dev[4] In ['1'..'3']) Then
    DoLpt(Ord(Dev[4]) - 49, R)
  Else If Dev = 'PRN' Then DoLpt(0, R)
  Else If Dev = 'CON' Then DoCon(R)
  Else If (Dev = 'CODEPAGE') Or (Dev = 'CP') Then DoCodepage('CON', U)
  Else If (Dev = '') Or (Dev = '40') Or (Dev = '80') Or (Dev = 'BW40') Or (Dev = 'BW80') Or
          (Dev = 'CO40') Or (Dev = 'CO80') Or (Dev = 'MONO') Then DoDisplay(U)
  Else
  Begin
    WriteLn('MODE : P'#130'riph'#130'rique inconnu : ', Dev);
    Halt(1);
  End;
End.
