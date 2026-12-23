{ Types procedure : passer une fonction en parametre (integration, tri)

  Exemple 43 de Pascal Developer (C:\PASCAL).

  Un type procedure (TFonction = Function(X : Real) : Real) permet de
  ranger une fonction dans une variable ou de la passer en parametre :
  la meme routine Integrer calcule l'aire sous n'importe quelle courbe
  (methode de Simpson), Tabuler en dresse la table, et un tri recoit sa
  fonction de comparaison. On passe la fonction par son nom (ou @Nom). }

Program VariablesProcedure;

Type
  TFonction = Function(X : Real) : Real;
  TComparer = Function(A, B : Integer) : Boolean;
  TAction = Procedure(N : Integer);

Function Carre(X : Real) : Real;
Begin
  Carre := X * X;
End;

Function Sinus(X : Real) : Real;
Begin
  Sinus := Sin(X);
End;

Function Inverse(X : Real) : Real;
Begin
  Inverse := 1 / X;
End;

{ methode de Simpson sur N intervalles (N pair) }
Function Integrer(F : TFonction; A, B : Real; N : Integer) : Real;
Var H, S : Real; I : Integer;
Begin
  H := (B - A) / N;
  S := F(A) + F(B);
  For I := 1 To N - 1 Do
    If Odd(I) Then S := S + 4 * F(A + I * H) Else S := S + 2 * F(A + I * H);
  Integrer := S * H / 3;
End;

Procedure Tabuler(Nom : String; F : TFonction; A, B, Pas : Real);
Var X : Real;
Begin
  Write(Nom, ' : ');
  X := A;
  While X <= B + 1E-9 Do
  Begin
    Write(F(X):0:3, ' ');
    X := X + Pas;
  End;
  WriteLn;
End;

Function Croissant(A, B : Integer) : Boolean;
Begin
  Croissant := A > B;
End;

Function Decroissant(A, B : Integer) : Boolean;
Begin
  Decroissant := A < B;
End;

Var
  T : Array[1..8] Of Integer;

Procedure Trier(Avant : TComparer);
Var I, J, X : Integer;
Begin
  For I := 1 To 7 Do
    For J := 1 To 8 - I Do
      If Avant(T[J], T[J + 1]) Then
      Begin
        X := T[J]; T[J] := T[J + 1]; T[J + 1] := X;
      End;
End;

Procedure Montrer(N : Integer);
Begin
  Write(N, ' ');
End;

Procedure PourChaque(Action : TAction);
Var I : Integer;
Begin
  For I := 1 To 8 Do Action(T[I]);
  WriteLn;
End;

Var
  F : TFonction;
  I : Integer;

Begin
  WriteLn('Int'#130'grale de x'#253' sur [0, 3]   = ', Integrer(Carre, 0, 3, 100):0:6, '  (exact : 9)');
  WriteLn('Int'#130'grale de sin sur [0, Pi] = ', Integrer(Sinus, 0, Pi, 100):0:6, '  (exact : 2)');
  WriteLn('Int'#130'grale de 1/x sur [1, e]  = ', Integrer(Inverse, 1, Exp(1), 100):0:6, '  (exact : 1)');
  F := Carre;
  Tabuler('x'#253' ', F, 0, 2, 0.5);
  F := Sinus;
  Tabuler('sin', F, 0, 1.5, 0.25);
  WriteLn;
  For I := 1 To 8 Do T[I] := (I * 37) Mod 23;
  Write('Tableau     : '); PourChaque(Montrer);
  Trier(Croissant);
  Write('Croissant   : '); PourChaque(Montrer);
  Trier(Decroissant);
  Write('D'#130'croissant : '); PourChaque(Montrer);
End.
