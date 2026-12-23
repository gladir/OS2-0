{ Procedures et fonctions : decouper un programme en sous-programmes

  Exemple 08 de Pascal Developer (C:\PASCAL).

  Une procedure execute une suite d'instructions ; une fonction rend en
  plus une valeur, que l'on donne en affectant son nom (Carre := ...).
  Les variables declarees dans un sous-programme sont locales : elles
  n'existent que pendant son execution. Forward annonce un sous-
  programme defini plus loin. }

Program Procedures;

Procedure Ligne(N : Integer; C : Char);
Var I : Integer;
Begin
  For I := 1 To N Do Write(C);
  WriteLn;
End;

Procedure Titre(S : String);
Begin
  Ligne(Length(S) + 4, '*');
  WriteLn('* ', S, ' *');
  Ligne(Length(S) + 4, '*');
End;

Function Carre(X : LongInt) : LongInt;
Begin
  Carre := X * X;
End;

Function Maximum(A, B : LongInt) : LongInt;
Begin
  If A > B Then Maximum := A Else Maximum := B;
End;

Function EstPair(N : LongInt) : Boolean; Forward;

Function Parite(N : LongInt) : String;
Begin
  If EstPair(N) Then Parite := 'pair' Else Parite := 'impair';
End;

Function EstPair(N : LongInt) : Boolean;
Begin
  EstPair := N Mod 2 = 0;
End;

Function Moyenne(A, B, C : Real) : Real;
Begin
  Moyenne := (A + B + C) / 3;
End;

Var
  I : Integer;

Begin
  Titre('Procedures et fonctions');
  For I := 1 To 5 Do
    WriteLn(I, ' au carr'#130' = ', Carre(I):3, '   ', I, ' est ', Parite(I));
  WriteLn('Maximum(17, 42) = ', Maximum(17, 42));
  WriteLn('Moyenne(12, 15.5, 18) = ', Moyenne(12, 15.5, 18):0:2);
  Ligne(30, '-');
End.
