{ Tri a bulles et tri par insertion, avec le nombre de comparaisons

  Exemple 24 de Pascal Developer (C:\PASCAL).

  Le tri a bulles compare les voisins et les echange s'ils sont dans le
  mauvais ordre ; apres chaque passe le plus grand est a sa place. Il
  s'arrete quand une passe ne fait aucun echange. Le tri par insertion
  range chaque element a sa place parmi ceux deja tries. Random(N) rend
  un entier de 0 a N-1 ; RandSeed fixe la suite pour la rejouer. }

Program TriBulles;

Const
  N = 15;

Type
  TTableau = Array[1..N] Of Integer;

Var
  T, Copie : TTableau;
  I : Integer;
  Comparaisons, Echanges : LongInt;

Procedure Afficher(Titre : String; Const T : TTableau);
Var I : Integer;
Begin
  Write(Titre);
  For I := 1 To N Do Write(T[I]:4);
  WriteLn;
End;

Procedure Bulles(Var T : TTableau);
Var I, Fin, X : Integer; Echange : Boolean;
Begin
  Fin := N;
  Repeat
    Echange := False;
    For I := 1 To Fin - 1 Do
    Begin
      Inc(Comparaisons);
      If T[I] > T[I + 1] Then
      Begin
        X := T[I]; T[I] := T[I + 1]; T[I + 1] := X;
        Echange := True;
        Inc(Echanges);
      End;
    End;
    Dec(Fin);
  Until Not Echange;
End;

Procedure Insertion(Var T : TTableau);
Var I, J, X : Integer;
Begin
  For I := 2 To N Do
  Begin
    X := T[I];
    J := I - 1;
    While (J >= 1) And (T[J] > X) Do
    Begin
      Inc(Comparaisons);
      T[J + 1] := T[J];
      Dec(J);
    End;
    T[J + 1] := X;
  End;
End;

Begin
  RandSeed := 2026;
  For I := 1 To N Do T[I] := Random(100);
  Copie := T;
  Afficher('Au hasard : ', T);
  Comparaisons := 0; Echanges := 0;
  Bulles(T);
  Afficher('Bulles    : ', T);
  WriteLn('            ', Comparaisons, ' comparaisons, ', Echanges, ' '#130'changes');
  T := Copie;
  Comparaisons := 0;
  Insertion(T);
  Afficher('Insertion : ', T);
  WriteLn('            ', Comparaisons, ' d'#130'calages');
End.
