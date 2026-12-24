{ BONJOUR.PAS - premier programme pour Zero QuickPascal (OS2-Zero).
  F5 compile et execute ; F4 montre l'ecran de sortie. }
Program Bonjour;

Var
  Nom : String;

Begin
  WriteLn('Bonjour de Zero QuickPascal !');
  WriteLn;
  Write('Quel est votre nom ? ');
  ReadLn(Nom);
  If Nom = '' Then Nom := 'inconnu';
  WriteLn('Enchante, ', Nom, '. Votre nom a ', Length(Nom), ' lettres.');
End.
