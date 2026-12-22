{ BONJOUR.PAS - exemple Pascal du projet de Vitrine Studio Code
  Ctrl+F5 : compiler avec OS2PC puis executer dans une session OS/2 }

Program Bonjour;

Var
  I : Integer;
  Nom : String;

Function Carre(N : Integer) : Integer;
Begin
  Carre := N * N;
End;

Begin
  Nom := 'OS2-Zero';
  WriteLn('Bonjour de Vitrine Studio Code !');
  WriteLn('Compile par OS2PC pour ', Nom, '.');
  For I := 1 To 5 Do
    WriteLn('Le carre de ', I, ' est ', Carre(I));
End.
