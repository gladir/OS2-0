{ Equation du second degre aX^2 + bX + c = 0 et methode de Newton

  Exemple 32 de Pascal Developer (C:\PASCAL).

  Le discriminant D = b^2 - 4ac donne le nombre de solutions : deux
  si D > 0, une si D = 0, deux complexes si D < 0. Le programme resout
  une liste d'equations, puis cherche la racine cubique de 2 par la
  methode de Newton : X <- X - f(X) / f'(X). }

Program Equations;

Procedure Resoudre(A, B, C : Real);
Var D, X1, X2 : Real;
Begin
  Write(A:0:1, 'x'#253' + ', B:0:1, 'x + ', C:0:1, ' = 0  :  ');
  If A = 0 Then
  Begin
    If B <> 0 Then WriteLn('premier degr'#130', x = ', -C / B:0:4)
    Else WriteLn('pas une '#130'quation');
    Exit;
  End;
  D := B * B - 4 * A * C;
  If D > 0 Then
  Begin
    X1 := (-B - Sqrt(D)) / (2 * A);
    X2 := (-B + Sqrt(D)) / (2 * A);
    WriteLn('x1 = ', X1:0:4, ', x2 = ', X2:0:4);
  End
  Else If D = 0 Then
    WriteLn('racine double x = ', -B / (2 * A):0:4)
  Else
    WriteLn('x = ', -B / (2 * A):0:4, ' +/- ', Sqrt(-D) / (2 * A):0:4, ' i');
End;

Var
  X : Real;
  I : Integer;

Begin
  Resoudre(1, -3, 2);
  Resoudre(2, 4, 2);
  Resoudre(1, 2, 5);
  Resoudre(1, 0, -2);
  Resoudre(0, 2, -8);
  WriteLn;
  WriteLn('Newton : racine cubique de 2 (f(x) = x^3 - 2)');
  X := 1;
  For I := 1 To 6 Do
  Begin
    X := X - (X * X * X - 2) / (3 * X * X);
    WriteLn('  it'#130'ration ', I, ' : x = ', X:0:12);
  End;
  WriteLn('  v'#130'rification : x^3 = ', X * X * X:0:12);
End.
