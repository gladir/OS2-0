{ RECURS.PAS - recursivite : factorielle et tours de Hanoi.
  Debogage -> Appels... montre la pile des appels pendant le pas a pas. }
Program Recurs;

Var
  Deplacements : LongInt;

Function Factorielle(N : Integer) : LongInt;
Begin
  If N <= 1 Then Factorielle := 1
  Else Factorielle := N * Factorielle(N - 1);
End;

Procedure Hanoi(N : Integer; De, Vers, Par : Char);
Begin
  If N = 0 Then Exit;
  Hanoi(N - 1, De, Par, Vers);
  Inc(Deplacements);
  If N >= 3 Then WriteLn('  disque ', N, ' : ', De, ' -> ', Vers);
  Hanoi(N - 1, Par, Vers, De);
End;

Var
  I : Integer;

Begin
  For I := 1 To 12 Do WriteLn(I:2, '! = ', Factorielle(I));
  WriteLn;
  WriteLn('Tours de Hanoi, 5 disques (gros disques seulement) :');
  Deplacements := 0;
  Hanoi(5, 'A', 'C', 'B');
  WriteLn(Deplacements, ' deplacements.');
End.
