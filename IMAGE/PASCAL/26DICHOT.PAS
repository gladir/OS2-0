{ Recherche dichotomique (binaire) dans un tableau trie

  Exemple 26 de Pascal Developer (C:\PASCAL).

  Dans un tableau trie, on compare la valeur cherchee avec l'element du
  milieu : elle est dans la moitie gauche ou dans la moitie droite. On
  recommence sur cette moitie. Il faut au plus log2(N) + 1 etapes : 20
  pour un million d'elements, contre N pour la recherche lineaire. Le
  programme compare les deux methodes et devine un nombre par
  dichotomie. }

Program Dichotomie;

Const
  N = 1000;

Var
  T : Array[1..N] Of LongInt;
  I, Etapes : LongInt;

Function Lineaire(X : LongInt) : LongInt;
Var I : LongInt;
Begin
  Lineaire := 0;
  Etapes := 0;
  For I := 1 To N Do
  Begin
    Inc(Etapes);
    If T[I] = X Then
    Begin
      Lineaire := I;
      Exit;
    End;
  End;
End;

Function Binaire(X : LongInt) : LongInt;
Var G, D, M : LongInt;
Begin
  Binaire := 0;
  Etapes := 0;
  G := 1; D := N;
  While G <= D Do
  Begin
    Inc(Etapes);
    M := (G + D) Div 2;
    If T[M] = X Then
    Begin
      Binaire := M;
      Exit;
    End
    Else If T[M] < X Then G := M + 1
    Else D := M - 1;
  End;
End;

Procedure Essai(X : LongInt);
Var P, E1 : LongInt;
Begin
  P := Lineaire(X); E1 := Etapes;
  P := Binaire(X);
  If P > 0 Then Write(X:6, ' trouv'#130' en position ', P:4)
  Else Write(X:6, ' absent                ');
  WriteLn('   lin'#130'aire : ', E1:4, ' '#130'tapes, binaire : ', Etapes:2, ' '#130'tapes');
End;

Var
  Bas, Haut, Secret, Essais, Prop : LongInt;

Begin
  { les multiples de 3 : tableau trie }
  For I := 1 To N Do T[I] := 3 * I;
  Essai(3);
  Essai(1500);
  Essai(2997);
  Essai(3000);
  Essai(1501);
  WriteLn;
  { l'ordinateur devine un nombre entre 1 et 1000000 }
  Secret := 765432;
  Bas := 1; Haut := 1000000; Essais := 0;
  Repeat
    Inc(Essais);
    Prop := (Bas + Haut) Div 2;
    Write('Essai ', Essais:2, ' : ', Prop:7);
    If Prop < Secret Then
    Begin
      WriteLn(' trop petit');
      Bas := Prop + 1;
    End
    Else If Prop > Secret Then
    Begin
      WriteLn(' trop grand');
      Haut := Prop - 1;
    End;
  Until Prop = Secret;
  WriteLn(' trouv'#130' !');
End.
