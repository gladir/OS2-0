{ TABLES.PAS - tables de multiplication (boucles For, Write avec largeur). }
Program Tables;

Var
  I, J : Integer;

Begin
  WriteLn('Tables de multiplication de 1 a 10');
  WriteLn;
  Write('    |');
  For J := 1 To 10 Do Write(J:5);
  WriteLn;
  Write('----+');
  For J := 1 To 10 Do Write('-----');
  WriteLn;
  For I := 1 To 10 Do
  Begin
    Write(I:3, ' |');
    For J := 1 To 10 Do Write(I * J:5);
    WriteLn;
  End;
End.
