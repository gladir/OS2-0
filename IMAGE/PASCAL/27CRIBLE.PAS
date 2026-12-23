{ Nombres premiers : le crible d'Eratosthene et la decomposition

  Exemple 27 de Pascal Developer (C:\PASCAL).

  Le crible part de tous les nombres de 2 a N ; pour chaque nombre
  premier P, il barre ses multiples a partir de P*P. Ce qui reste est
  premier. Un tableau de Boolean suffit. Le programme compte aussi les
  premiers jusqu'a 100000 et decompose quelques nombres en facteurs
  premiers. }

Program Crible;

Const
  Max = 100000;

Var
  Premier : Array[2..Max] Of Boolean;
  I, J, N, Compte : LongInt;

Procedure Decomposer(N : LongInt);
Var D : LongInt; Premier : Boolean;
Begin
  Write(N, ' = ');
  D := 2; Premier := True;
  While N > 1 Do
  Begin
    While N Mod D = 0 Do
    Begin
      If Not Premier Then Write(' x ');
      Write(D);
      Premier := False;
      N := N Div D;
    End;
    Inc(D);
    If D * D > N Then D := N;
  End;
  WriteLn;
End;

Begin
  For I := 2 To Max Do Premier[I] := True;
  I := 2;
  While I * I <= Max Do
  Begin
    If Premier[I] Then
    Begin
      J := I * I;
      While J <= Max Do
      Begin
        Premier[J] := False;
        J := J + I;
      End;
    End;
    Inc(I);
  End;
  WriteLn('Nombres premiers jusqu''a 200 :');
  N := 0;
  For I := 2 To 200 Do
    If Premier[I] Then
    Begin
      Write(I:5);
      Inc(N);
      If N Mod 12 = 0 Then WriteLn;
    End;
  WriteLn;
  N := 10;
  Compte := 0;
  For I := 2 To Max Do
  Begin
    If Premier[I] Then Inc(Compte);
    If I = N Then
    Begin
      WriteLn('Premiers jusqu''a ', N:6, ' : ', Compte);
      N := N * 10;
    End;
  End;
  WriteLn;
  Decomposer(360);
  Decomposer(2026);
  Decomposer(65537);
  Decomposer(999999);
End.
