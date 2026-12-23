{ Matrices : addition, produit, transposee, determinant et systeme lineaire

  Exemple 52 de Pascal Developer (C:\PASCAL).

  Une matrice est un tableau a deux dimensions. Le produit C = A x B
  demande trois boucles imbriquees : C[I, J] = somme des A[I, K] x
  B[K, J]. Le determinant et la resolution d'un systeme d'equations
  utilisent l'elimination de Gauss (avec choix du pivot le plus grand
  pour limiter les erreurs d'arrondi). }

Program Matrices;

Const
  N = 3;

Type
  TMatrice = Array[1..N, 1..N] Of Real;
  TVecteur = Array[1..N] Of Real;

Const
  A : TMatrice = ((2, 1, -1), (-3, -1, 2), (-2, 1, 2));
  B : TMatrice = ((1, 0, 2), (0, 1, 0), (3, 0, 1));
  Second : TVecteur = (8, -11, -3);

Procedure Afficher(Titre : String; Const M : TMatrice);
Var I, J : Integer;
Begin
  WriteLn(Titre);
  For I := 1 To N Do
  Begin
    Write('  [');
    For J := 1 To N Do Write(M[I, J]:8:2);
    WriteLn(' ]');
  End;
End;

Procedure Produit(Const A, B : TMatrice; Var C : TMatrice);
Var I, J, K : Integer; S : Real;
Begin
  For I := 1 To N Do
    For J := 1 To N Do
    Begin
      S := 0;
      For K := 1 To N Do S := S + A[I, K] * B[K, J];
      C[I, J] := S;
    End;
End;

Procedure Transposee(Const A : TMatrice; Var T : TMatrice);
Var I, J : Integer;
Begin
  For I := 1 To N Do
    For J := 1 To N Do T[J, I] := A[I, J];
End;

{ elimination de Gauss : M est triangulee ; rend le determinant ; V suit
  les memes operations (second membre) }
Function Gauss(Var M : TMatrice; Var V : TVecteur) : Real;
Var I, J, K, P : Integer; D, F, X : Real;
Begin
  D := 1;
  For K := 1 To N Do
  Begin
    P := K;
    For I := K + 1 To N Do
      If Abs(M[I, K]) > Abs(M[P, K]) Then P := I;
    If P <> K Then
    Begin
      For J := 1 To N Do
      Begin
        X := M[K, J]; M[K, J] := M[P, J]; M[P, J] := X;
      End;
      X := V[K]; V[K] := V[P]; V[P] := X;
      D := -D;
    End;
    D := D * M[K, K];
    If Abs(M[K, K]) < 1E-12 Then
    Begin
      Gauss := 0;
      Exit;
    End;
    For I := K + 1 To N Do
    Begin
      F := M[I, K] / M[K, K];
      For J := K To N Do M[I, J] := M[I, J] - F * M[K, J];
      V[I] := V[I] - F * V[K];
    End;
  End;
  Gauss := D;
End;

Var
  C, M : TMatrice;
  V, X : TVecteur;
  I, J : Integer;
  Det, S : Real;

Begin
  Afficher('A =', A);
  Afficher('B =', B);
  Produit(A, B, C);
  Afficher('A x B =', C);
  Transposee(A, C);
  Afficher('Transpos'#130'e de A =', C);
  M := A; V := Second;
  Det := Gauss(M, V);
  WriteLn('D'#130'terminant de A = ', Det:0:4);
  { remontee : X[N], puis X[N-1]... }
  For I := N DownTo 1 Do
  Begin
    S := V[I];
    For J := I + 1 To N Do S := S - M[I, J] * X[J];
    X[I] := S / M[I, I];
  End;
  WriteLn('Syst'#138'me  2x + y - z = 8,  -3x - y + 2z = -11,  -2x + y + 2z = -3 :');
  WriteLn('  x = ', X[1]:0:4, ', y = ', X[2]:0:4, ', z = ', X[3]:0:4);
End.
