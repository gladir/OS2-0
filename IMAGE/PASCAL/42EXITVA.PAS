{ Exit(Valeur) : sortir d'une fonction en donnant son resultat

  Exemple 42 de Pascal Developer (C:\PASCAL).

  Exit quitte le sous-programme en cours. Dans une fonction, Exit(V)
  (comme en Free Pascal et en Delphi) donne le resultat V et sort : c'est
  l'equivalent de "Nom := V; Exit". Pratique pour une recherche qui
  s'arrete des qu'elle trouve, ou pour verifier les cas particuliers
  au debut d'une fonction. Halt(Code) termine le programme entier. }

Program SortieExit;

Const
  Villes : Array[1..6] Of String[12] =
    ('Montreal', 'Quebec', 'Paris', 'Lyon', 'Bruxelles', 'Geneve');

Function Position(V : String) : Integer;
Var I : Integer;
Begin
  For I := 1 To 6 Do
    If Villes[I] = V Then Exit(I);
  Position := 0;
End;

Function EstPremier(N : LongInt) : Boolean;
Var D : LongInt;
Begin
  If N < 2 Then Exit(False);
  If N < 4 Then Exit(True);
  If N Mod 2 = 0 Then Exit(False);
  D := 3;
  While D * D <= N Do
  Begin
    If N Mod D = 0 Then Exit(False);
    Inc(D, 2);
  End;
  EstPremier := True;
End;

Function Signe(X : Real) : String;
Begin
  If X > 0 Then Exit('positif');
  If X < 0 Then Exit('n'#130'gatif');
  Signe := 'nul';
End;

Function Racine(X : Real) : Real;
Begin
  If X < 0 Then Exit(-1);
  Racine := Sqrt(X);
End;

Procedure Afficher(N : Integer);
Begin
  If N <= 0 Then
  Begin
    WriteLn('  (rien a afficher)');
    Exit;
  End;
  WriteLn('  ', N, ' : ', Villes[N]);
End;

Var
  N : LongInt;

Begin
  WriteLn('Position(''Paris'')  = ', Position('Paris'));
  WriteLn('Position(''Berlin'') = ', Position('Berlin'));
  Afficher(Position('Geneve'));
  Afficher(Position('Rome'));
  Write('Premiers < 60 : ');
  For N := 1 To 60 Do
    If EstPremier(N) Then Write(N, ' ');
  WriteLn;
  WriteLn('Signe(-3.5) = ', Signe(-3.5), ', Signe(0) = ', Signe(0), ', Signe(7) = ', Signe(7));
  WriteLn('Racine(16) = ', Racine(16):0:2, ', Racine(-4) = ', Racine(-4):0:2);
End.
