{ Constantes, constantes typees et tableaux constants

  Exemple 03 de Pascal Developer (C:\PASCAL).

  Const declare des valeurs fixes : leur type est deduit de la valeur.
  Une constante typee (Nom : Type = valeur) est une variable initialisee :
  elle garde sa valeur d'un appel a l'autre et peut changer. Un tableau
  constant donne ses elements entre parentheses. }

Program Constantes;

Const
  TauxTPS = 0.05;
  TauxTVQ = 0.09975;
  Titre = 'Facture';
  NbArticles = 4;
  Articles : Array[1..NbArticles] Of String[12] =
    ('Crayons', 'Cahier', 'Calculatrice', 'Sac');
  Prix : Array[1..NbArticles] Of Real = (2.49, 3.75, 14.99, 29.00);
  NumeroFacture : LongInt = 1000;

Var
  I : Integer;
  Total, Taxes : Real;

Procedure NouvelleFacture;
Begin
  Inc(NumeroFacture);
  WriteLn(Titre, ' no ', NumeroFacture);
End;

Begin
  NouvelleFacture;
  Total := 0;
  For I := 1 To NbArticles Do
  Begin
    WriteLn('  ', Articles[I], '' : 12 - Length(Articles[I]), Prix[I]:10:2);
    Total := Total + Prix[I];
  End;
  Taxes := Total * (TauxTPS + TauxTVQ);
  WriteLn('  Sous-total  ', Total:10:2);
  WriteLn('  Taxes       ', Taxes:10:2);
  WriteLn('  Total       ', Total + Taxes:10:2);
  WriteLn;
  NouvelleFacture;
  WriteLn('  (la constante typee NumeroFacture a garde sa valeur)');
End.
