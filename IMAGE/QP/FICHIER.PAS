{ FICHIER.PAS - ecrire puis relire un fichier texte (Assign, Rewrite,
  Reset, Eof, IOResult). Le fichier est cree dans le repertoire courant. }
Program Fichier;

Var
  F : Text;
  Ligne : String;
  I, N : Integer;

Begin
  Assign(F, 'ESSAI.TXT');
  {$I-} Rewrite(F); {$I+}
  If IOResult <> 0 Then
  Begin
    WriteLn('Impossible de creer ESSAI.TXT (disque en lecture seule ?)');
    Halt(1);
  End;
  For I := 1 To 5 Do WriteLn(F, 'Ligne numero ', I, ' : ', I * I);
  Close(F);
  WriteLn('ESSAI.TXT ecrit ; relecture :');
  Reset(F);
  N := 0;
  While Not Eof(F) Do
  Begin
    ReadLn(F, Ligne);
    Inc(N);
    WriteLn('  ', Ligne);
  End;
  Close(F);
  WriteLn(N, ' lignes lues.');
End.
