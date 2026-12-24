{ TRI.PAS - tri d'un tableau par insertion. Bon programme pour essayer
  le debogueur : F9 sur une ligne de la boucle, F5, puis F10 (pas a pas)
  et F8 (tracer) ; Debogage -> Espionner une valeur : Nombre[1], Echanges. }
Program Tri;

Const
  Max = 10;

Var
  Nombre : Array[1..Max] Of Integer;
  Echanges : Integer;

Procedure Remplir;
Var I : Integer;
Begin
  Randomize;
  For I := 1 To Max Do Nombre[I] := Random(1000);
End;

Procedure Afficher(Titre : String);
Var I : Integer;
Begin
  Write(Titre);
  For I := 1 To Max Do Write(Nombre[I]:5);
  WriteLn;
End;

Procedure Trier;
Var I, J, V : Integer;
Begin
  For I := 2 To Max Do
  Begin
    V := Nombre[I];
    J := I - 1;
    While (J >= 1) And (Nombre[J] > V) Do
    Begin
      Nombre[J + 1] := Nombre[J];
      Dec(J);
      Inc(Echanges);
    End;
    Nombre[J + 1] := V;
  End;
End;

Begin
  Echanges := 0;
  Remplir;
  Afficher('Avant : ');
  Trier;
  Afficher('Apres : ');
  WriteLn(Echanges, ' deplacements.');
End.
