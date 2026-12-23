{ Unite Graph : tracer des courbes y = f(x) avec axes et graduations

  Exemple 45 de Pascal Developer (C:\PASCAL).

  Pour tracer une fonction, on convertit les coordonnees du calcul (x
  entre -2 Pi et 2 Pi, y entre -2 et 2) en points de l'ecran : X = X0 +
  x * Echelle, et Y = Y0 - y * Echelle car l'axe des Y de l'ecran est
  dirige vers le bas. MoveTo place le crayon et LineTo trace jusqu'au
  point suivant. Le programme dessine sin, cos et une courbe amortie. }

Program Courbes;

Uses Graph, Crt;

Const
  X0 = 320; Y0 = 240;
  EchX = 45.0; EchY = 90.0;

Type
  TFonction = Function(X : Real) : Real;

Function FSin(X : Real) : Real;
Begin
  FSin := Sin(X);
End;

Function FCos(X : Real) : Real;
Begin
  FCos := Cos(X);
End;

Function FAmortie(X : Real) : Real;
Begin
  FAmortie := 1.8 * Exp(-Abs(X) / 3) * Sin(3 * X);
End;

Procedure Tracer(F : TFonction; Couleur : Integer);
Var Px, Py : Integer; X : Real;
Begin
  SetColor(Couleur);
  For Px := 10 To 630 Do
  Begin
    X := (Px - X0) / EchX;
    Py := Y0 - Round(F(X) * EchY);
    If Px = 10 Then MoveTo(Px, Py) Else LineTo(Px, Py);
  End;
End;

Var
  Gd, Gm, I, Px : Integer;
  S : String;
  C : Char;

Begin
  Gd := Detect;
  InitGraph(Gd, Gm, '');
  If GraphResult <> grOk Then Halt(1);
  { axes }
  SetColor(DarkGray);
  For I := -2 To 2 Do Line(10, Y0 - Round(I * EchY / 1), 630, Y0 - Round(I * EchY / 1));
  SetColor(White);
  Line(10, Y0, 630, Y0);
  Line(X0, 40, X0, 440);
  { graduations : multiples de Pi / 2 }
  For I := -4 To 4 Do
  Begin
    Px := X0 + Round(I * Pi / 2 * EchX);
    Line(Px, Y0 - 4, Px, Y0 + 4);
  End;
  OutTextXY(X0 + Round(Pi * EchX) - 8, Y0 + 10, 'Pi');
  OutTextXY(X0 - Round(Pi * EchX) - 12, Y0 + 10, '-Pi');
  For I := -2 To 2 Do
    If I <> 0 Then
    Begin
      Str(I, S);
      OutTextXY(X0 + 8, Y0 - Round(I * EchY) - 4, S);
    End;
  Tracer(FSin, LightRed);
  Tracer(FCos, LightGreen);
  Tracer(FAmortie, Yellow);
  SetColor(LightRed);   OutTextXY(20, 14, 'y = sin(x)');
  SetColor(LightGreen); OutTextXY(160, 14, 'y = cos(x)');
  SetColor(Yellow);     OutTextXY(300, 14, 'y = 1.8 exp(-|x|/3) sin(3x)');
  SetColor(LightGray);  OutTextXY(20, 448, 'Une touche pour terminer.');
  C := ReadKey;
  CloseGraph;
End.
