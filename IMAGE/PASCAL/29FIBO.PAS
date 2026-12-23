{ Suite de Fibonacci : iterative, recursive, memorisee et nombre d'or

  Exemple 29 de Pascal Developer (C:\PASCAL).

  F(0) = 0, F(1) = 1, F(N) = F(N-1) + F(N-2). La version recursive
  directe recalcule sans cesse les memes valeurs (le programme compte
  ses appels) ; la version iterative n'a besoin que des deux dernieres
  valeurs ; la version memorisee range chaque resultat dans un tableau.
  F(N+1) / F(N) tend vers le nombre d'or (1 + racine de 5) / 2. }

Program Fibonacci;

Var
  Appels : LongInt;
  Memo : Array[0..90] Of Int64;

Function FiboRec(N : Integer) : LongInt;
Begin
  Inc(Appels);
  If N < 2 Then FiboRec := N
  Else FiboRec := FiboRec(N - 1) + FiboRec(N - 2);
End;

Function FiboIter(N : Integer) : Int64;
Var A, B, C : Int64; I : Integer;
Begin
  A := 0; B := 1;
  For I := 1 To N Do
  Begin
    C := A + B;
    A := B;
    B := C;
  End;
  FiboIter := A;
End;

Function FiboMemo(N : Integer) : Int64;
Begin
  If Memo[N] < 0 Then
  Begin
    If N < 2 Then Memo[N] := N
    Else Memo[N] := FiboMemo(N - 1) + FiboMemo(N - 2);
  End;
  FiboMemo := Memo[N];
End;

Var
  I : Integer;
  R : Real;

Begin
  Write('F(0..20) : ');
  For I := 0 To 20 Do Write(FiboIter(I), ' ');
  WriteLn;
  WriteLn;
  For I := 10 To 25 Do
    If I Mod 5 = 0 Then
    Begin
      Appels := 0;
      WriteLn('R'#130'cursif F(', I, ') = ', FiboRec(I):6, ' en ', Appels:7, ' appels');
    End;
  WriteLn;
  For I := 0 To 90 Do Memo[I] := -1;
  WriteLn('M'#130'moris'#130' F(90) = ', FiboMemo(90));
  WriteLn('It'#130'ratif  F(90) = ', FiboIter(90));
  WriteLn;
  For I := 5 To 30 Do
    If I Mod 5 = 0 Then
    Begin
      R := FiboIter(I + 1) / FiboIter(I);
      WriteLn('F(', I + 1, ') / F(', I, ') = ', R:0:12);
    End;
  WriteLn('Nombre d''or       = ', (1 + Sqrt(5)) / 2:0:12);
End.
