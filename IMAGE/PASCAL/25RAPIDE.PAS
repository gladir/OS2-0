{ Tri rapide (Quicksort) de 10000 nombres et verification

  Exemple 25 de Pascal Developer (C:\PASCAL).

  Le tri rapide choisit un pivot, place a gauche les elements plus
  petits et a droite les plus grands, puis trie les deux parties
  recursivement. Il fait en moyenne N log N comparaisons, bien moins
  que le tri a bulles (N^2). Le programme trie aussi des chaines
  (meme algorithme, autre type). }

Program TriRapide;

Const
  N = 10000;

Type
  TTableau = Array[1..N] Of LongInt;

Var
  T : TTableau;
  Mots : Array[1..8] Of String[12];
  I : LongInt;
  Ok : Boolean;
  Comparaisons : LongInt;

Procedure Rapide(G, D : LongInt);
Var I, J, Pivot, X : LongInt;
Begin
  I := G; J := D;
  Pivot := T[(G + D) Div 2];
  Repeat
    While T[I] < Pivot Do Begin Inc(I); Inc(Comparaisons); End;
    While T[J] > Pivot Do Begin Dec(J); Inc(Comparaisons); End;
    If I <= J Then
    Begin
      X := T[I]; T[I] := T[J]; T[J] := X;
      Inc(I); Dec(J);
    End;
  Until I > J;
  If G < J Then Rapide(G, J);
  If I < D Then Rapide(I, D);
End;

Procedure RapideMots(G, D : Integer);
Var I, J : Integer; Pivot, X : String[12];
Begin
  I := G; J := D;
  Pivot := Mots[(G + D) Div 2];
  Repeat
    While Mots[I] < Pivot Do Inc(I);
    While Mots[J] > Pivot Do Dec(J);
    If I <= J Then
    Begin
      X := Mots[I]; Mots[I] := Mots[J]; Mots[J] := X;
      Inc(I); Dec(J);
    End;
  Until I > J;
  If G < J Then RapideMots(G, J);
  If I < D Then RapideMots(I, D);
End;

Begin
  RandSeed := 12345;
  For I := 1 To N Do T[I] := Random(1000) * 1000 + Random(1000);   { Random(N) : 0 a N-1 }
  Comparaisons := 0;
  Rapide(1, N);
  Ok := True;
  For I := 1 To N - 1 Do
    If T[I] > T[I + 1] Then Ok := False;
  WriteLn(N, ' nombres tri'#130's, ', Comparaisons, ' comparaisons ; ordre v'#130'rifi'#130' : ', Ok);
  Write('Les 10 plus petits : ');
  For I := 1 To 10 Do Write(T[I], ' ');
  WriteLn;
  Write('Les 5 plus grands  : ');
  For I := N - 4 To N Do Write(T[I], ' ');
  WriteLn;
  WriteLn;
  Mots[1] := 'pomme'; Mots[2] := 'banane'; Mots[3] := 'kiwi'; Mots[4] := 'abricot';
  Mots[5] := 'orange'; Mots[6] := 'cerise'; Mots[7] := 'mangue'; Mots[8] := 'fraise';
  RapideMots(1, 8);
  Write('Fruits tri'#130's : ');
  For I := 1 To 8 Do Write(Mots[I], ' ');
  WriteLn;
End.
