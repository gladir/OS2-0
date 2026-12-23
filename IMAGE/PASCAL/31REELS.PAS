{ Calcul en nombres reels : Sqrt, Sin, Cos, ArcTan, Ln, Exp, Round...

  Exemple 31 de Pascal Developer (C:\PASCAL).

  Les fonctions mathematiques de base : Sqrt (racine carree), Sqr
  (carre), Sin et Cos (angles en radians), ArcTan, Ln (logarithme
  naturel), Exp, Abs, Pi. Round arrondit, Trunc tronque, Int garde la
  partie entiere et Frac la partie decimale. La puissance X^Y s'ecrit
  Exp(Y * Ln(X)). Le programme trace aussi une table de sinus et
  calcule Pi par une serie. }

Program Reels;

Function Puissance(X, Y : Real) : Real;
Begin
  Puissance := Exp(Y * Ln(X));
End;

Function Degres(A : Real) : Real;
Begin
  Degres := A * Pi / 180;
End;

Var
  I, K : LongInt;
  X, S : Real;

Begin
  WriteLn('Pi          = ', Pi:0:10);
  WriteLn('Sqrt(2)     = ', Sqrt(2):0:10);
  WriteLn('Sqr(1.5)    = ', Sqr(1.5):0:4);
  WriteLn('Exp(1)      = ', Exp(1):0:10);
  WriteLn('Ln(10)      = ', Ln(10):0:10);
  WriteLn('2^0.5       = ', Puissance(2, 0.5):0:10);
  WriteLn('10^3        = ', Puissance(10, 3):0:4);
  WriteLn('ArcTan(1)*4 = ', ArcTan(1) * 4:0:10);
  WriteLn;
  X := -7.65;
  WriteLn('X = ', X:0:2, ' : Round = ', Round(X), ', Trunc = ', Trunc(X), ', Int = ', Int(X):0:1,
          ', Frac = ', Frac(X):0:2, ', Abs = ', Abs(X):0:2);
  WriteLn('Notation scientifique : ', 6.02214076E23, '   ', 1.6E-19:12);
  WriteLn;
  WriteLn('Angle   Sin      Cos      Tan');
  For I := 0 To 6 Do
  Begin
    X := Degres(I * 15);
    Write(I * 15:4, Sin(X):9:4, Cos(X):9:4);
    If Cos(X) > 0.0001 Then WriteLn(Sin(X) / Cos(X):9:4) Else WriteLn('    infini');
  End;
  WriteLn;
  { Pi par la serie de Leibniz : 4 (1 - 1/3 + 1/5 - 1/7 ...) }
  S := 0;
  K := 1;
  For I := 0 To 99999 Do
  Begin
    S := S + K / (2 * I + 1);
    K := -K;
  End;
  WriteLn('Leibniz (100000 termes) : ', 4 * S:0:8, '   erreur ', Abs(4 * S - Pi):0:8);
End.
