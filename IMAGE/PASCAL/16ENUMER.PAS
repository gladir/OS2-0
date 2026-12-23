{ Types enumeres et intervalles : Ord, Succ, Pred, Low, High

  Exemple 16 de Pascal Developer (C:\PASCAL).

  Un type enumere donne la liste de ses valeurs : (Lundi, Mardi...). Ord
  rend le rang (Lundi = 0), Succ et Pred la valeur suivante et
  precedente. Un enumere peut servir d'indice de tableau, de compteur
  de boucle For et de selecteur de Case. Un intervalle (1..12,
  'a'..'z', Lundi..Vendredi) restreint un type ordinal. }

Program Enumerations;

Type
  TJour = (Lundi, Mardi, Mercredi, Jeudi, Vendredi, Samedi, Dimanche);
  TOuvrable = Lundi..Vendredi;
  TMois = 1..12;
  TFeu = (Vert, Jaune, Rouge);

Const
  NomJour : Array[TJour] Of String[8] =
    ('lundi', 'mardi', 'mercredi', 'jeudi', 'vendredi', 'samedi', 'dimanche');
  NomFeu : Array[TFeu] Of String[5] = ('vert', 'jaune', 'rouge');
  Heures : Array[TJour] Of Integer = (8, 8, 7, 8, 6, 0, 0);

Var
  J : TJour;
  O : TOuvrable;
  M : TMois;
  F : TFeu;
  Total : Integer;

Function Suivant(F : TFeu) : TFeu;
Begin
  If F = High(TFeu) Then Suivant := Low(TFeu) Else Suivant := Succ(F);
End;

Begin
  For J := Lundi To Dimanche Do
  Begin
    Write(Ord(J), ' ', NomJour[J], '':10 - Length(NomJour[J]));
    Case J Of
      Lundi..Vendredi : WriteLn('travail : ', Heures[J], ' h');
      Samedi, Dimanche : WriteLn('fin de semaine');
    End;
  End;
  Total := 0;
  For O := Lundi To Vendredi Do Total := Total + Heures[O];
  WriteLn('Heures de la semaine : ', Total);
  WriteLn('Succ(Mardi) = ', NomJour[Succ(Mardi)], ', Pred(Dimanche) = ', NomJour[Pred(Dimanche)]);
  WriteLn('Low(TJour) = ', NomJour[Low(TJour)], ', High(TJour) = ', NomJour[High(TJour)]);
  M := 12;
  WriteLn('Mois ', M, ' : Ord = ', Ord(M));
  Write('Feu : ');
  F := Vert;
  For Total := 1 To 7 Do
  Begin
    Write(NomFeu[F], ' ');
    F := Suivant(F);
  End;
  WriteLn;
End.
