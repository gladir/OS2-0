{ Tri fusion : diviser pour regner, et comparaison des temps de tri

  Exemple 40 de Pascal Developer (C:\PASCAL).

  Le tri fusion coupe le tableau en deux moities, les trie
  recursivement, puis les fusionne en prenant a chaque fois le plus
  petit des deux premiers elements. Il fait toujours N log N
  comparaisons. Le programme mesure le temps (GetTime de l'unite Dos)
  du tri fusion et du tri par selection sur les memes 5000 nombres. }

Program TriFusion;

Uses Dos;

Const
  N = 5000;

Type
  TTableau = Array[1..N] Of LongInt;

Var
  T, Original, Tampon : TTableau;
  Comparaisons : LongInt;

Procedure Fusionner(G, M, D : LongInt);
Var I, J, K : LongInt;
Begin
  I := G; J := M + 1; K := G;
  While (I <= M) And (J <= D) Do
  Begin
    Inc(Comparaisons);
    If T[I] <= T[J] Then
    Begin
      Tampon[K] := T[I];
      Inc(I);
    End
    Else
    Begin
      Tampon[K] := T[J];
      Inc(J);
    End;
    Inc(K);
  End;
  While I <= M Do Begin Tampon[K] := T[I]; Inc(I); Inc(K); End;
  While J <= D Do Begin Tampon[K] := T[J]; Inc(J); Inc(K); End;
  For K := G To D Do T[K] := Tampon[K];
End;

Procedure Fusion(G, D : LongInt);
Var M : LongInt;
Begin
  If G >= D Then Exit;
  M := (G + D) Div 2;
  Fusion(G, M);
  Fusion(M + 1, D);
  Fusionner(G, M, D);
End;

Procedure Selection;
Var I, J, Min, X : LongInt;
Begin
  For I := 1 To N - 1 Do
  Begin
    Min := I;
    For J := I + 1 To N Do
    Begin
      Inc(Comparaisons);
      If T[J] < T[Min] Then Min := J;
    End;
    X := T[I]; T[I] := T[Min]; T[Min] := X;
  End;
End;

{ centiemes de seconde depuis minuit }
Function Centiemes : LongInt;
Var H, M, S, C : Word;
Begin
  GetTime(H, M, S, C);
  Centiemes := ((LongInt(H) * 60 + M) * 60 + S) * 100 + C;
End;

Function Trie : Boolean;
Var I : LongInt;
Begin
  Trie := True;
  For I := 1 To N - 1 Do
    If T[I] > T[I + 1] Then Trie := False;
End;

Var
  I, T0 : LongInt;
  Ok : Boolean;

Begin
  RandSeed := 7;
  For I := 1 To N Do Original[I] := Random(30000);
  T := Original;
  Comparaisons := 0;
  T0 := Centiemes;
  Fusion(1, N);
  Ok := Trie;
  WriteLn('Tri fusion    : ', Comparaisons:9, ' comparaisons, ', (Centiemes - T0) * 10:5, ' ms, tri'#130' : ', Ok);
  T := Original;
  Comparaisons := 0;
  T0 := Centiemes;
  Selection;
  Ok := Trie;
  WriteLn('Tri s'#130'lection : ', Comparaisons:9, ' comparaisons, ', (Centiemes - T0) * 10:5, ' ms, tri'#130' : ', Ok);
  Write('D'#130'but : ');
  For I := 1 To 12 Do Write(T[I], ' ');
  WriteLn;
End.
