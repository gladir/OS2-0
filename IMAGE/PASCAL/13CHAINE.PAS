{ Chaines : Length, Copy, Pos, Insert, Delete, UpCase, Str et Val

  Exemple 13 de Pascal Developer (C:\PASCAL).

  Une String contient jusqu'a 255 caracteres ; S[I] est le caractere I
  et Length(S) la longueur. Copy extrait, Pos cherche, Insert et Delete
  modifient, + concatene. Str convertit un nombre en chaine, Val une
  chaine en nombre (Code <> 0 signale une erreur). }

Program Chaines;

Function Majuscules(S : String) : String;
Var I : Integer;
Begin
  For I := 1 To Length(S) Do S[I] := UpCase(S[I]);
  Majuscules := S;
End;

Function CompteMots(S : String) : Integer;
Var I, N : Integer; DansMot : Boolean;
Begin
  N := 0; DansMot := False;
  For I := 1 To Length(S) Do
    If S[I] = ' ' Then DansMot := False
    Else If Not DansMot Then
    Begin
      DansMot := True;
      Inc(N);
    End;
  CompteMots := N;
End;

Function Remplacer(S, Ancien, Nouveau : String) : String;
Var P : Integer;
Begin
  P := Pos(Ancien, S);
  While P > 0 Do
  Begin
    Delete(S, P, Length(Ancien));
    Insert(Nouveau, S, P);
    P := Pos(Ancien, S);
  End;
  Remplacer := S;
End;

Var
  S, T : String;
  N, Code : Integer;
  R : Real;

Begin
  S := 'Le Pascal est un langage clair';
  WriteLn('S              = "', S, '"');
  WriteLn('Length(S)      = ', Length(S));
  WriteLn('S[4]           = ', S[4]);
  WriteLn('Copy(S, 4, 6)  = "', Copy(S, 4, 6), '"');
  WriteLn('Pos(''langage'') = ', Pos('langage', S));
  WriteLn('Majuscules     = ', Majuscules(S));
  WriteLn('Mots           = ', CompteMots(S));
  T := S;
  Delete(T, 1, 3);
  WriteLn('Delete(1, 3)   = "', T, '"');
  Insert('beau ', T, 15);
  WriteLn('Insert         = "', T, '"');
  WriteLn('Remplacer      = ', Remplacer(S, 'clair', 'limpide'));
  WriteLn('Concat         = ', Concat('OS2', '-', 'Zero'));
  WriteLn;
  Str(1234, T);
  WriteLn('Str(1234)      = "', T, '" (', Length(T), ' caract'#138'res)');
  Str(3.14159:0:2, T);
  WriteLn('Str(Pi:0:2)    = "', T, '"');
  Val('2026', N, Code);
  WriteLn('Val(''2026'')    = ', N, ' (code ', Code, ')');
  Val('12x4', N, Code);
  WriteLn('Val(''12x4'')    : erreur au caract'#138're ', Code);
  Val('2.5E3', R, Code);
  WriteLn('Val(''2.5E3'')   = ', R:0:1);
  WriteLn('Comparaison    : ''abc'' < ''abd'' = ', 'abc' < 'abd');
End.
