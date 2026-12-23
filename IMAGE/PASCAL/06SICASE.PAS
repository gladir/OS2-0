{ Decisions : If ... Then ... Else et Case ... Of

  Exemple 06 de Pascal Developer (C:\PASCAL).

  If evalue une condition booleenne ; Else (sans point-virgule devant)
  donne l'autre branche. Plusieurs instructions se groupent entre
  Begin et End. Case choisit selon la valeur d'un entier, d'un
  caractere ou d'une enumeration : valeurs isolees, listes (1, 3, 5) et
  intervalles (10..19) ; Else attrape le reste. }

Program Decisions;

Const
  Notes : Array[1..6] Of Integer = (95, 82, 71, 64, 50, 100);

Var
  I, N : Integer;
  C : Char;

Function Mention(N : Integer) : String;
Begin
  Case N Of
    90..100 : Mention := 'Excellent';
    80..89 : Mention := 'Tr'#138's bien';
    70..79 : Mention := 'Bien';
    60..69 : Mention := 'Passable';
  Else
    Mention := 'Echec';
  End;
End;

Begin
  For I := 1 To 6 Do
  Begin
    N := Notes[I];
    Write('Note ', N:3, ' : ', Mention(N));
    If N >= 60 Then
      WriteLn(' (r'#130'ussi)')
    Else
    Begin
      WriteLn(' (repris)');
      WriteLn('      il manque ', 60 - N, ' points');
    End;
  End;
  WriteLn;
  For C := 'a' To 'h' Do
  Begin
    Write(C, ' : ');
    Case C Of
      'a', 'e', 'i', 'o', 'u', 'y' : WriteLn('voyelle');
    Else
      WriteLn('consonne');
    End;
  End;
  N := 7;
  If (N > 0) And (N Mod 2 = 1) Then WriteLn(N, ' est positif et impair');
End.
