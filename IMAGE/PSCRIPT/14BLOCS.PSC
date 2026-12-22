{ 14BLOCS.PSC - Begin a la fin de la ligne de controle (While ... Do Begin,
  For ... Do Begin, If ... Then Begin, Else Begin) et Write/WriteLn avec
  plusieurs expressions : apports du portage de PSCRIPT pour OS2-Zero. }

Program Essai;
Var
  I, J, S: Integer;
Begin
  S := 0;
  I := 1;
  While I <= 3 Do Begin
    J := 1;
    For J := 1 To 2 Do Begin
      S := S + I * J;
      Write('(', I, ',', J, ') ');
    End;
    WriteLn;
    I := I + 1;
  End;
  If S = 18 Then Begin
    WriteLn('Somme correcte : ', S);
    WriteLn('Deuxieme ligne du Then');
  End
  Else Begin
    WriteLn('Somme fausse : ', S);
  End;
  WriteLn('Fin');
End.
