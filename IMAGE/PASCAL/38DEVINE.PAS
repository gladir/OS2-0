{ Jeu de devinettes : trouver un nombre secret (Random, ReadLn, Crt)

  Exemple 38 de Pascal Developer (C:\PASCAL).

  Randomize initialise le generateur au hasard (a partir de l'heure) et
  Random(100) + 1 tire un nombre de 1 a 100. Le joueur propose des
  nombres ; le programme repond plus grand ou plus petit, en couleurs.
  Val verifie que la reponse est bien un nombre. A la fin, on peut
  rejouer. }

Program Devinette;

Uses Crt;

Var
  Secret, Prop, Essais, Code : Integer;
  Reponse : String;
  Encore : Char;

Begin
  Randomize;
  Repeat
    ClrScr;
    TextColor(Yellow);
    WriteLn('=== Devinez le nombre secret entre 1 et 100 ===');
    WriteLn;
    Secret := Random(100) + 1;
    Essais := 0;
    Repeat
      TextColor(White);
      Write('Votre proposition : ');
      ReadLn(Reponse);
      Val(Reponse, Prop, Code);
      If (Code <> 0) Or (Prop < 1) Or (Prop > 100) Then
      Begin
        TextColor(LightRed);
        WriteLn('  Entrez un nombre de 1 '#133' 100.');
        Prop := 0;
      End
      Else
      Begin
        Inc(Essais);
        If Prop < Secret Then
        Begin
          TextColor(LightCyan);
          WriteLn('  Plus grand !');
        End
        Else If Prop > Secret Then
        Begin
          TextColor(LightMagenta);
          WriteLn('  Plus petit !');
        End;
      End;
    Until Prop = Secret;
    TextColor(LightGreen);
    WriteLn;
    WriteLn('Bravo ! Trouv'#130' en ', Essais, ' essais.');
    If Essais <= 7 Then WriteLn('Excellent : la dichotomie y arrive en 7 essais au plus.');
    TextColor(White);
    Write('Rejouer (O/N) ? ');
    Encore := UpCase(ReadKey);
    WriteLn(Encore);
  Until Encore <> 'O';
End.
