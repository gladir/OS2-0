{ DEVINE.PAS - deviner un nombre entre 1 et 100 (Random, Repeat..Until). }
Program Devine;

Var
  Secret, Essai, Coups : Integer;

Begin
  Randomize;
  Secret := Random(100) + 1;
  Coups := 0;
  WriteLn('J''ai choisi un nombre entre 1 et 100. A vous de le trouver !');
  Repeat
    Write('Votre essai : ');
    ReadLn(Essai);
    Inc(Coups);
    If Essai < Secret Then WriteLn('  Trop petit.')
    Else If Essai > Secret Then WriteLn('  Trop grand.');
  Until Essai = Secret;
  WriteLn('Bravo ! Trouve en ', Coups, ' coups.');
End.
