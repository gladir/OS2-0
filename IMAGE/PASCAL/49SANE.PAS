{ Unite SANE : fonctions numeriques d'Apple (Log2, Exp2, XpwrY, Tan...)

  Exemple 49 de Pascal Developer (C:\PASCAL).

  L'unite SANE (Standard Apple Numerics Environment, celle d'Apple
  Pascal et de Macintosh Pascal) ajoute des fonctions que Turbo Pascal
  n'a pas : Log2 et Exp2 (base 2), Log1 et Exp1 (ln(1+x), e^x - 1),
  Tan, XpwrY (x a la puissance y), XpwrI (puissance entiere), Compound
  et Annuity (calculs financiers : (1+r)^n et la valeur d'une rente).
  OS2PC les calcule avec le coprocesseur x87. }

Program FonctionsSane;

Uses SANE;

Var
  N : Integer;
  Taux, Capital, Paiement : Real;

Begin
  WriteLn('Log2(8)        = ', Log2(8):0:6);
  WriteLn('Log2(1000)     = ', Log2(1000):0:6, '   (bits pour '#130'crire 1000)');
  WriteLn('Exp2(10)       = ', Exp2(10):0:2);
  WriteLn('XpwrY(2, 0.5)  = ', XpwrY(2, 0.5):0:6);
  WriteLn('XpwrY(10, 3)   = ', XpwrY(10, 3):0:2);
  WriteLn('XpwrI(3, 4)    = ', XpwrI(3, 4):0:2);
  WriteLn('Tan(Pi/4)      = ', Tan(Pi / 4):0:6);
  WriteLn('Tan(0.5)       = ', Tan(0.5):0:6);
  WriteLn;
  { epargne : 1000 $ places a 5 % pendant N annees }
  Capital := 1000; Taux := 0.05;
  WriteLn('Placement de 1000 $ '#133' 5 % par an (Compound) :');
  For N := 1 To 5 Do
    WriteLn('  apr'#138's ', N * 5:2, ' ans : ', Capital * Compound(Taux, N * 5):10:2, ' $');
  { pret : 20000 $ a 6 % sur 5 ans, paiements annuels (Annuity) }
  Paiement := 20000 / Annuity(0.06, 5);
  WriteLn('Pr'#136't de 20000 $ '#133' 6 % sur 5 ans : ', Paiement:0:2, ' $ par an');
End.
