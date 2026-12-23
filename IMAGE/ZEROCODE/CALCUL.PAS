Program Calcul;
{ Exemple de ZeroCode : ce programme contient une erreur.
  Demandez "Compile CALCUL.PAS et corrige les erreurs." }

Function Carre(X : LongInt) : LongInt;
Begin
  Carre := X * X;
End;

Begin
  WriteLn('Le carre de 12 est ', Carree(12));
End.
