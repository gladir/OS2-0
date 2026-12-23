{ Parametres de la ligne de commande : ParamCount, ParamStr, Halt

  Exemple 54 de Pascal Developer (C:\PASCAL).

  ParamCount donne le nombre de parametres passes au programme et
  ParamStr(I) chacun d'eux ; ParamStr(0) est le chemin du programme.
  Dans Pascal Developer, les parametres se donnent par le menu
  Executer, Parametres (par exemple : 12 7 + 3.5 x). Le programme
  additionne les nombres recus et compte les autres mots. Halt(N)
  termine avec le code de retour N, affiche a la fin de la fenetre. }

Program Parametres;

Var
  I, Code, Mots : Integer;
  Somme, X : Real;
  S : String;

Begin
  WriteLn('Programme : ', ParamStr(0));
  WriteLn('Nombre de param'#138'tres : ', ParamCount);
  If ParamCount = 0 Then
  Begin
    WriteLn;
    WriteLn('Aucun param'#138'tre : choisissez Ex'#130'cuter, Param'#138'tres dans Pascal Developer');
    WriteLn('(par exemple : 12 7 + 3.5 x), puis Ctrl+F9.');
    Halt(1);
  End;
  Somme := 0; Mots := 0;
  For I := 1 To ParamCount Do
  Begin
    S := ParamStr(I);
    Val(S, X, Code);
    Write('  ParamStr(', I, ') = "', S, '"');
    If Code = 0 Then
    Begin
      WriteLn('  nombre');
      Somme := Somme + X;
    End
    Else
    Begin
      WriteLn('  mot');
      Inc(Mots);
    End;
  End;
  WriteLn('Somme des nombres : ', Somme:0:2, ', mots : ', Mots);
  Halt(0);
End.
