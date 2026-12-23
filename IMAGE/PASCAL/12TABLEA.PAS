{ Tableaux : a une dimension (statistiques) et a deux (matrice)

  Exemple 12 de Pascal Developer (C:\PASCAL).

  Array[1..N] Of Type reserve N elements numerotes ; T[I] designe
  l'element I. Les bornes peuvent etre quelconques (Array[-5..5]) ou des
  caracteres. Un tableau a deux dimensions s'ecrit Array[1..L, 1..C] et
  M[I, J] designe une case. Low et High donnent les bornes. }

Program Tableaux;

Const
  N = 10;
  Temperatures : Array[1..N] Of Integer = (12, 15, 9, -3, 7, 21, 18, 4, 0, 11);

Var
  T : Array[1..N] Of Integer;
  M : Array[1..5, 1..5] Of Integer;
  Compte : Array['A'..'Z'] Of Integer;
  I, J, Mini, Maxi, Somme : Integer;
  Phrase : String;
  C : Char;

Begin
  For I := 1 To N Do T[I] := Temperatures[I];
  Mini := T[1]; Maxi := T[1]; Somme := 0;
  For I := Low(T) To High(T) Do
  Begin
    If T[I] < Mini Then Mini := T[I];
    If T[I] > Maxi Then Maxi := T[I];
    Somme := Somme + T[I];
  End;
  Write('Temp'#130'ratures : ');
  For I := 1 To N Do Write(T[I], ' ');
  WriteLn;
  WriteLn('Minimum ', Mini, ', maximum ', Maxi, ', moyenne ', Somme / N:0:1);

  { matrice : case (I, J) = I * J, puis sa diagonale }
  WriteLn;
  For I := 1 To 5 Do
  Begin
    For J := 1 To 5 Do
    Begin
      M[I, J] := I * J;
      Write(M[I, J]:4);
    End;
    WriteLn;
  End;
  Somme := 0;
  For I := 1 To 5 Do Somme := Somme + M[I, I];
  WriteLn('Trace (somme de la diagonale) = ', Somme);

  { tableau indice par des caracteres : frequence des lettres }
  WriteLn;
  Phrase := 'PORTEZ CE VIEUX WHISKY AU JUGE BLOND QUI FUME';
  For C := 'A' To 'Z' Do Compte[C] := 0;
  For I := 1 To Length(Phrase) Do
    If Phrase[I] In ['A'..'Z'] Then Inc(Compte[Phrase[I]]);
  WriteLn(Phrase);
  For C := 'A' To 'Z' Do
    If Compte[C] > 1 Then Write(C, '=', Compte[C], ' ');
  WriteLn;
End.
