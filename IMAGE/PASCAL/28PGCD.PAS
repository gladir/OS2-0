{ PGCD et PPCM par l'algorithme d'Euclide ; fractions simplifiees

  Exemple 28 de Pascal Developer (C:\PASCAL).

  Euclide : PGCD(A, B) = PGCD(B, A Mod B) et PGCD(A, 0) = A. On l'ecrit
  avec une boucle While ou par recursivite. PPCM(A, B) = A Div PGCD x B.
  Le PGCD sert a simplifier une fraction ; le programme additionne et
  multiplie des fractions (un Record numerateur / denominateur). }

Program Euclide;

Type
  TFraction = Record
    Num, Den : LongInt;
  End;

Function PGCD(A, B : LongInt) : LongInt;
Var R : LongInt;
Begin
  A := Abs(A); B := Abs(B);
  While B <> 0 Do
  Begin
    R := A Mod B;
    A := B;
    B := R;
  End;
  PGCD := A;
End;

Function PGCDRec(A, B : LongInt) : LongInt;
Begin
  If B = 0 Then PGCDRec := A Else PGCDRec := PGCDRec(B, A Mod B);
End;

Function PPCM(A, B : LongInt) : LongInt;
Begin
  PPCM := A Div PGCD(A, B) * B;
End;

Procedure Simplifier(Var F : TFraction);
Var D : LongInt;
Begin
  D := PGCD(F.Num, F.Den);
  If D > 1 Then
  Begin
    F.Num := F.Num Div D;
    F.Den := F.Den Div D;
  End;
  If F.Den < 0 Then
  Begin
    F.Num := -F.Num;
    F.Den := -F.Den;
  End;
End;

Function Frac(N, D : LongInt) : TFraction;
Var F : TFraction;
Begin
  F.Num := N; F.Den := D;
  Simplifier(F);
  Frac := F;
End;

Function Somme(A, B : TFraction) : TFraction;
Begin
  Somme := Frac(A.Num * B.Den + B.Num * A.Den, A.Den * B.Den);
End;

Function Produit(A, B : TFraction) : TFraction;
Begin
  Produit := Frac(A.Num * B.Num, A.Den * B.Den);
End;

Function Texte(F : TFraction) : String;
Var A, B : String;
Begin
  Str(F.Num, A); Str(F.Den, B);
  If F.Den = 1 Then Texte := A Else Texte := A + '/' + B;
End;

Var
  X, Y, Z : TFraction;

Begin
  WriteLn('PGCD(48, 36)       = ', PGCD(48, 36));
  WriteLn('PGCD(1071, 462)    = ', PGCD(1071, 462), ' (r'#130'cursif : ', PGCDRec(1071, 462), ')');
  WriteLn('PGCD(17, 5)        = ', PGCD(17, 5), ' (premiers entre eux)');
  WriteLn('PPCM(4, 6)         = ', PPCM(4, 6));
  WriteLn('PPCM(1..10)        = ', PPCM(PPCM(PPCM(PPCM(PPCM(PPCM(PPCM(PPCM(PPCM(1, 2), 3), 4), 5), 6), 7), 8), 9), 10));
  WriteLn;
  X := Frac(12, 18);
  Y := Frac(3, 4);
  WriteLn('12/18 simplifi'#130' = ', Texte(X));
  Z := Somme(X, Y);
  WriteLn(Texte(X), ' + ', Texte(Y), ' = ', Texte(Z));
  Z := Produit(X, Y);
  WriteLn(Texte(X), ' x ', Texte(Y), ' = ', Texte(Z));
  Z := Somme(Frac(1, 2), Frac(1, 2));
  WriteLn('1/2 + 1/2 = ', Texte(Z));
  Z := Somme(Frac(1, 6), Frac(-1, 3));
  WriteLn('1/6 - 1/3 = ', Texte(Z));
End.
