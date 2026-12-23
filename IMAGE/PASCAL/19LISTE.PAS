{ Listes chainees : inserer, parcourir, chercher, inverser, liberer

  Exemple 19 de Pascal Developer (C:\PASCAL).

  Chaque maillon (TNoeud) contient une valeur et un pointeur vers le
  maillon suivant ; le dernier pointe vers Nil. La liste grandit sans
  limite fixee d'avance (New a chaque ajout) et chaque maillon est rendu
  par Dispose a la fin. La liste est gardee triee a l'insertion. }

Program ListeChainee;

Type
  PNoeud = ^TNoeud;
  TNoeud = Record
    Valeur : Integer;
    Suivant : PNoeud;
  End;

Var
  Tete : PNoeud;

{ insertion a sa place (liste triee) }
Procedure Inserer(Var L : PNoeud; V : Integer);
Var N : PNoeud;
Begin
  If (L = Nil) Or (V < L^.Valeur) Then
  Begin
    New(N);
    N^.Valeur := V;
    N^.Suivant := L;
    L := N;
  End
  Else Inserer(L^.Suivant, V);
End;

Procedure Afficher(L : PNoeud);
Begin
  Write('[');
  While L <> Nil Do
  Begin
    Write(' ', L^.Valeur);
    L := L^.Suivant;
  End;
  WriteLn(' ]');
End;

Function Longueur(L : PNoeud) : Integer;
Var N : Integer;
Begin
  N := 0;
  While L <> Nil Do
  Begin
    Inc(N);
    L := L^.Suivant;
  End;
  Longueur := N;
End;

Function Chercher(L : PNoeud; V : Integer) : Boolean;
Begin
  While (L <> Nil) And (L^.Valeur <> V) Do L := L^.Suivant;
  Chercher := L <> Nil;
End;

Procedure Supprimer(Var L : PNoeud; V : Integer);
Var N : PNoeud;
Begin
  If L = Nil Then Exit;
  If L^.Valeur = V Then
  Begin
    N := L;
    L := L^.Suivant;
    Dispose(N);
  End
  Else Supprimer(L^.Suivant, V);
End;

Procedure Inverser(Var L : PNoeud);
Var Prec, Cour, Suiv : PNoeud;
Begin
  Prec := Nil; Cour := L;
  While Cour <> Nil Do
  Begin
    Suiv := Cour^.Suivant;
    Cour^.Suivant := Prec;
    Prec := Cour;
    Cour := Suiv;
  End;
  L := Prec;
End;

Procedure Liberer(Var L : PNoeud);
Var N : PNoeud;
Begin
  While L <> Nil Do
  Begin
    N := L;
    L := L^.Suivant;
    Dispose(N);
  End;
End;

Const
  Valeurs : Array[1..10] Of Integer = (42, 7, 19, 3, 88, 25, 61, 14, 50, 33);

Var
  I : Integer;

Begin
  Tete := Nil;
  For I := 1 To 10 Do Inserer(Tete, Valeurs[I]);
  Write('Liste tri'#130'e   : '); Afficher(Tete);
  WriteLn('Longueur       : ', Longueur(Tete));
  WriteLn('Contient 25 ?  : ', Chercher(Tete, 25), '   contient 26 ? : ', Chercher(Tete, 26));
  Supprimer(Tete, 88); Supprimer(Tete, 3);
  Write('Sans 88 et 3   : '); Afficher(Tete);
  Inverser(Tete);
  Write('Invers'#130'e       : '); Afficher(Tete);
  Liberer(Tete);
  Write('Lib'#130'r'#130'e        : '); Afficher(Tete);
End.
