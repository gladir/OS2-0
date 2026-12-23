{ Parametres par valeur, par adresse (Var) et constants (Const)

  Exemple 09 de Pascal Developer (C:\PASCAL).

  Un parametre par valeur est une copie : le modifier ne change pas la
  variable de l'appelant. Un parametre Var designe la variable elle-
  meme : la procedure peut la modifier (Echanger, ou rendre plusieurs
  resultats). Const evite la copie d'une grande valeur (chaine,
  tableau) et interdit de la modifier. }

Program ParametresVar;

Type
  TTableau = Array[1..8] Of Integer;

Procedure ParValeur(X : Integer);
Begin
  X := X * 10;
  WriteLn('  dans ParValeur : X = ', X);
End;

Procedure ParAdresse(Var X : Integer);
Begin
  X := X * 10;
  WriteLn('  dans ParAdresse : X = ', X);
End;

Procedure Echanger(Var A, B : Integer);
Var T : Integer;
Begin
  T := A; A := B; B := T;
End;

{ deux resultats : le quotient et le reste }
Procedure Diviser(A, B : Integer; Var Q, R : Integer);
Begin
  Q := A Div B;
  R := A Mod B;
End;

{ le tableau n'est pas copie et ne peut pas etre modifie }
Function Somme(Const T : TTableau) : Integer;
Var I, S : Integer;
Begin
  S := 0;
  For I := 1 To 8 Do S := S + T[I];
  Somme := S;
End;

Procedure Remplir(Var T : TTableau);
Var I : Integer;
Begin
  For I := 1 To 8 Do T[I] := I * I;
End;

Var
  N, A, B, Q, R : Integer;
  T : TTableau;

Begin
  N := 5;
  WriteLn('N = ', N);
  ParValeur(N);
  WriteLn('apr'#138's ParValeur : N = ', N, ' (inchang'#130')');
  ParAdresse(N);
  WriteLn('apr'#138's ParAdresse : N = ', N, ' (modifi'#130')');
  WriteLn;
  A := 3; B := 8;
  WriteLn('Avant : A = ', A, ', B = ', B);
  Echanger(A, B);
  WriteLn('Apr'#138's : A = ', A, ', B = ', B);
  Diviser(47, 6, Q, R);
  WriteLn('47 = 6 x ', Q, ' + ', R);
  Remplir(T);
  WriteLn('Somme des carr'#130's de 1 '#133' 8 = ', Somme(T));
End.
