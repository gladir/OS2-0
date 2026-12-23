{ Entrees et sorties : ReadLn, Write et formats d'affichage

  Exemple 04 de Pascal Developer (C:\PASCAL).

  ReadLn lit une ligne au clavier et la range dans une ou plusieurs
  variables (nombre, chaine). Write affiche sans passer a la ligne : la
  question et la reponse sont sur la meme ligne. Les formats :
    X:5      entier sur 5 colonnes, aligne a droite ;
    R:8:2    reel sur 8 colonnes avec 2 decimales ;
    R:0:3    reel avec 3 decimales, sans espaces devant. }

Program Entrees;

Var
  Nom : String;
  Annee, Age : Integer;
  Taille : Real;

Begin
  Write('Votre pr'#130'nom : ');
  ReadLn(Nom);
  Write('Votre ann'#130'e de naissance : ');
  ReadLn(Annee);
  Write('Votre taille en m'#138'tres (ex. 1.72) : ');
  ReadLn(Taille);
  Age := 2026 - Annee;
  WriteLn;
  WriteLn('Bonjour ', Nom, ' !');
  WriteLn('En 2026, vous avez ou aurez ', Age, ' ans.');
  WriteLn('Taille : ', Taille:0:2, ' m, soit ', Taille * 100:0:0, ' cm.');
  WriteLn;
  WriteLn('Colonnes :');
  WriteLn('[', Age:5, ']  [', Taille:8:3, ']  [', Nom:12, ']');
End.
