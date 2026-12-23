{ Chaines longues : la directive $H+ et le type AnsiString

  Exemple 50 de Pascal Developer (C:\PASCAL).

  Une String de Turbo Pascal fait au plus 255 caracteres. Avec la
  directive $H+ (entre accolades, en tete du programme), comme en Free
  Pascal et en Delphi, String devient AnsiString : une chaine allouee
  dans le tas, de longueur quelconque, que Length, Copy, Pos, Insert,
  Delete et + manipulent comme avant. ShortString garde l'ancien type
  limite a 255 caracteres. }

Program ChainesLongues;

{$H+}

Var
  S, Ligne : String;
  Court : ShortString;
  I, N : LongInt;

Begin
  S := '';
  For I := 1 To 100 Do S := S + 'Pascal ';
  WriteLn('Length(S) = ', Length(S), ' caract'#138'res (plus de 255)');
  Court := Copy(S, 1, 20);
  WriteLn('ShortString (20 premiers) : "', Court, '"');
  N := 0;
  I := Pos('Pascal', S);
  While I > 0 Do
  Begin
    Inc(N);
    Delete(S, I, 6);
    Insert('OS2', S, I);
    I := Pos('Pascal', S);
  End;
  WriteLn(N, ' remplacements de Pascal par OS2 : ', Length(S), ' caract'#138'res');
  WriteLn('Fin de la cha'#140'ne : "', Copy(S, Length(S) - 19, 20), '"');
  WriteLn;
  Ligne := '';
  For I := 1 To 70 Do Ligne := Ligne + '=';
  WriteLn(Ligne);
  Ligne := '';
  For I := 1 To 26 Do Ligne := Ligne + Chr(64 + I) + Chr(96 + I);
  Ligne := Ligne + Ligne + Ligne + Ligne + Ligne + Ligne;
  WriteLn('Ligne de ', Length(Ligne), ' caract'#138'res, caract'#138're 300 : ', Ligne[300]);
  WriteLn(Copy(Ligne, 1, 70));
End.
