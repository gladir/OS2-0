{ Arbre binaire de recherche : inserer, parcourir dans l'ordre, chercher

  Exemple 21 de Pascal Developer (C:\PASCAL).

  Chaque noeud a un fils gauche (valeurs plus petites) et un fils droit
  (valeurs plus grandes). L'insertion et la recherche descendent
  l'arbre recursivement ; le parcours "infixe" (gauche, noeud, droite)
  donne les mots dans l'ordre alphabetique. Le programme compte aussi
  la hauteur de l'arbre et affiche sa forme couchee. }

Program ArbreBinaire;

Type
  PNoeud = ^TNoeud;
  TNoeud = Record
    Mot : String[20];
    Nombre : Integer;
    Gauche, Droite : PNoeud;
  End;

Procedure Inserer(Var A : PNoeud; M : String);
Begin
  If A = Nil Then
  Begin
    New(A);
    A^.Mot := M; A^.Nombre := 1;
    A^.Gauche := Nil; A^.Droite := Nil;
  End
  Else If M < A^.Mot Then Inserer(A^.Gauche, M)
  Else If M > A^.Mot Then Inserer(A^.Droite, M)
  Else Inc(A^.Nombre);
End;

Procedure Infixe(A : PNoeud);
Begin
  If A = Nil Then Exit;
  Infixe(A^.Gauche);
  Write(A^.Mot);
  If A^.Nombre > 1 Then Write('(', A^.Nombre, ')');
  Write(' ');
  Infixe(A^.Droite);
End;

Function Hauteur(A : PNoeud) : Integer;
Var G, D : Integer;
Begin
  If A = Nil Then Hauteur := 0
  Else
  Begin
    G := Hauteur(A^.Gauche); D := Hauteur(A^.Droite);
    If G > D Then Hauteur := G + 1 Else Hauteur := D + 1;
  End;
End;

Function Chercher(A : PNoeud; M : String) : Boolean;
Begin
  While (A <> Nil) And (A^.Mot <> M) Do
    If M < A^.Mot Then A := A^.Gauche Else A := A^.Droite;
  Chercher := A <> Nil;
End;

{ l'arbre couche : la racine a gauche, le fils droit en haut }
Procedure Dessiner(A : PNoeud; Niveau : Integer);
Begin
  If A = Nil Then Exit;
  Dessiner(A^.Droite, Niveau + 1);
  WriteLn('':Niveau * 6, A^.Mot);
  Dessiner(A^.Gauche, Niveau + 1);
End;

Procedure Liberer(A : PNoeud);
Begin
  If A = Nil Then Exit;
  Liberer(A^.Gauche);
  Liberer(A^.Droite);
  Dispose(A);
End;

Var
  Racine : PNoeud;
  Phrase, M : String;
  I : Integer;

Begin
  Racine := Nil;
  Phrase := 'le chat de la voisine mange le poisson de la riviere ';
  M := '';
  For I := 1 To Length(Phrase) Do
    If Phrase[I] <> ' ' Then M := M + Phrase[I]
    Else
    Begin
      Inserer(Racine, M);
      M := '';
    End;
  Write('Dans l''ordre : ');
  Infixe(Racine);
  WriteLn;
  WriteLn('Hauteur : ', Hauteur(Racine));
  WriteLn('''chat'' pr'#130'sent : ', Chercher(Racine, 'chat'), '   ''chien'' : ', Chercher(Racine, 'chien'));
  WriteLn;
  Dessiner(Racine, 0);
  Liberer(Racine);
End.
