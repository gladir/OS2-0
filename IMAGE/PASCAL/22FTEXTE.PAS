{ Fichiers texte : Assign, Rewrite, Append, Reset, ReadLn et Eof

  Exemple 22 de Pascal Developer (C:\PASCAL).

  Un fichier texte (Text) se lit et s'ecrit ligne par ligne, comme
  l'ecran et le clavier. Assign relie la variable au nom du fichier,
  Rewrite le cree (vide), Append ecrit a la fin, Reset le relit depuis
  le debut, Close le ferme. Avec la directive $I- (entre accolades),
  une erreur ne termine pas le programme : IOResult rend son code (0 :
  pas d'erreur).

  Le fichier NOTES.TXT est ecrit a cote du programme compile (le
  CD-ROM est en lecture seule : Pascal Developer y place alors l'EXE
  dans un repertoire inscriptible). }

Program FichiersTexte;

Var
  F : Text;
  Nom, Ligne : String;
  N, Total, Valeur, Code, P : Integer;

{ repertoire du programme : ParamStr(0) est son chemin complet }
Function Dossier : String;
Var S : String; I : Integer;
Begin
  S := ParamStr(0);
  I := Length(S);
  While (I > 0) And (S[I] <> '\') Do Dec(I);
  Dossier := Copy(S, 1, I);
End;

Begin
  Nom := Dossier + 'NOTES.TXT';
  Assign(F, Nom);
  {$I-} Rewrite(F); {$I+}
  If IOResult <> 0 Then
  Begin
    WriteLn('Impossible de cr'#130'er ', Nom);
    Halt(1);
  End;
  WriteLn(F, 'Alice 85');
  WriteLn(F, 'Bruno 78');
  WriteLn(F, 'Chloe 91');
  Close(F);
  WriteLn('Fichier cr'#130#130' : ', Nom);

  { ajouter deux lignes a la fin }
  Append(F);
  WriteLn(F, 'David 69');
  WriteLn(F, 'Emma 88');
  Close(F);

  { relire : chaque ligne contient un nom et une note }
  Reset(F);
  N := 0; Total := 0;
  While Not Eof(F) Do
  Begin
    ReadLn(F, Ligne);
    Inc(N);
    P := Pos(' ', Ligne);
    Val(Copy(Ligne, P + 1, 3), Valeur, Code);
    Total := Total + Valeur;
    WriteLn(N:2, ' : ', Ligne);
  End;
  Close(F);
  WriteLn(N, ' lignes, moyenne des notes : ', Total / N:0:1);

  { un fichier absent : IOResult au lieu d'une erreur fatale }
  Assign(F, Dossier + 'ABSENT.TXT');
  {$I-} Reset(F); {$I+}
  WriteLn('Ouverture de ABSENT.TXT : IOResult = ', IOResult, ' (2 : fichier introuvable)');
End.
