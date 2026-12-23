{ Tours de Hanoi : un probleme resolu par la recursivite

  Exemple 11 de Pascal Developer (C:\PASCAL).

  Pour deplacer N disques de la tour 1 vers la tour 3 en s'aidant de la
  tour 2 : deplacer N-1 disques de 1 vers 2, puis le plus grand de 1
  vers 3, puis les N-1 disques de 2 vers 3. Il faut 2^N - 1
  deplacements. Le programme affiche la solution pour 3 disques avec
  l'etat des tours, puis compte les deplacements pour 1 a 20 disques. }

Program Hanoi;

Var
  Tours : Array[1..3, 1..10] Of Integer;   { disques de chaque tour }
  Hauteur : Array[1..3] Of Integer;
  NbCoups : LongInt;

Procedure Montrer;
Var T, I : Integer;
Begin
  For T := 1 To 3 Do
  Begin
    Write('   ', T, ': ');
    For I := 1 To Hauteur[T] Do Write(Tours[T, I]);
    Write('' : 4 - Hauteur[T]);
  End;
  WriteLn;
End;

Procedure Deplacer(De, Vers : Integer);
Begin
  Inc(NbCoups);
  Inc(Hauteur[Vers]);
  Tours[Vers, Hauteur[Vers]] := Tours[De, Hauteur[De]];
  Dec(Hauteur[De]);
  Write('Coup ', NbCoups:2, ' : ', De, ' -> ', Vers);
  Montrer;
End;

Procedure Hanoi(N, De, Vers, Aide : Integer);
Begin
  If N = 0 Then Exit;
  Hanoi(N - 1, De, Aide, Vers);
  Deplacer(De, Vers);
  Hanoi(N - 1, Aide, Vers, De);
End;

Var
  N, I : Integer;
  Grand : LongInt;

{ sans affichage : seulement le nombre de deplacements }
Procedure Compter(N : Integer);
Begin
  If N = 0 Then Exit;
  Compter(N - 1);
  Inc(Grand);
  Compter(N - 1);
End;

Begin
  WriteLn('Trois disques (3 est le plus grand) :');
  N := 3;
  Hauteur[1] := N; Hauteur[2] := 0; Hauteur[3] := 0;
  For I := 1 To N Do Tours[1, I] := N - I + 1;
  NbCoups := 0;
  Write('D'#130'part           ');
  Montrer;
  Hanoi(N, 1, 3, 2);
  WriteLn;
  For N := 1 To 20 Do
  Begin
    Grand := 0;
    Compter(N);
    WriteLn(N:2, ' disques : ', Grand:8, ' d'#130'placements (2^', N, ' - 1)');
  End;
End.
