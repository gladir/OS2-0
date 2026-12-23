{ Boucles : For, While, Repeat, Break et Continue

  Exemple 07 de Pascal Developer (C:\PASCAL).

  For I := A To B (ou DownTo) repete un nombre connu de fois. While
  teste la condition avant chaque tour (peut ne jamais s'executer) ;
  Repeat ... Until la teste apres (au moins un tour). Break sort de la
  boucle, Continue passe au tour suivant. }

Program Boucles;

Var
  I, J, N, Somme : LongInt;

Begin
  Write('For To     : ');
  For I := 1 To 10 Do Write(I, ' ');
  WriteLn;
  Write('For DownTo : ');
  For I := 10 DownTo 1 Do Write(I, ' ');
  WriteLn;

  { table de multiplication : deux boucles imbriquees }
  WriteLn;
  WriteLn('Table de multiplication :');
  For I := 1 To 9 Do
  Begin
    For J := 1 To 9 Do Write(I * J:4);
    WriteLn;
  End;

  { While : la suite de Syracuse (3N+1) depuis 27 }
  WriteLn;
  N := 27; I := 0;
  While N <> 1 Do
  Begin
    If Odd(N) Then N := 3 * N + 1 Else N := N Div 2;
    Inc(I);
  End;
  WriteLn('Syracuse : 27 atteint 1 en ', I, ' '#130'tapes (While).');

  { Repeat : somme 1 + 2 + 3 ... jusqu'a depasser 1000 }
  Somme := 0; I := 0;
  Repeat
    Inc(I);
    Somme := Somme + I;
  Until Somme > 1000;
  WriteLn('Repeat : 1 + 2 + ... + ', I, ' = ', Somme, ' (> 1000)');

  { Break et Continue }
  Write('Multiples de 7 sauf 21, arret a 50 : ');
  I := 0;
  While True Do
  Begin
    I := I + 7;
    If I > 50 Then Break;
    If I = 21 Then Continue;
    Write(I, ' ');
  End;
  WriteLn;
End.
