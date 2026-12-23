{ Operateurs : arithmetique, Div et Mod, logique, bits et comparaisons

  Exemple 05 de Pascal Developer (C:\PASCAL).

  + - * donnent un entier si les deux operandes sont entiers ; / donne
  toujours un reel. Div est la division entiere et Mod son reste.
  And, Or, Xor et Not travaillent sur les booleens ou sur les bits des
  entiers ; Shl et Shr decalent les bits. Fonctions utiles : Abs, Sqr,
  Odd, Inc et Dec. }

Program Operateurs;

Var
  A, B, X : LongInt;
  P, Q : Boolean;

Begin
  A := 17; B := 5;
  WriteLn('A = ', A, '   B = ', B);
  WriteLn('A + B   = ', A + B);
  WriteLn('A - B   = ', A - B);
  WriteLn('A * B   = ', A * B);
  WriteLn('A / B   = ', A / B:0:4);
  WriteLn('A Div B = ', A Div B);
  WriteLn('A Mod B = ', A Mod B);
  WriteLn('-A Div B = ', -A Div B, '   -A Mod B = ', -A Mod B);
  WriteLn;
  WriteLn('Abs(-42) = ', Abs(-42), '   Sqr(12) = ', Sqr(12), '   Odd(A) = ', Odd(A));
  X := 10; Inc(X); Inc(X, 5); Dec(X, 2);
  WriteLn('Inc et Dec : X = ', X);
  WriteLn;
  WriteLn('Bits : 12 And 10 = ', 12 And 10, '   12 Or 10 = ', 12 Or 10,
          '   12 Xor 10 = ', 12 Xor 10);
  WriteLn('       1 Shl 10 = ', 1 Shl 10, '   1024 Shr 3 = ', 1024 Shr 3);
  X := 0;
  WriteLn('       Not X (X = 0) = ', Not X, '   (tous les bits a 1 : -1)');
  WriteLn;
  P := A > B; Q := A = B;
  WriteLn('A > B : ', P, '   A = B : ', Q, '   A <> B : ', A <> B);
  WriteLn('P And Q = ', P And Q, '   P Or Q = ', P Or Q, '   Not Q = ', Not Q);
  WriteLn('Priorite : 2 + 3 * 4 = ', 2 + 3 * 4, '   (2 + 3) * 4 = ', (2 + 3) * 4);
End.
