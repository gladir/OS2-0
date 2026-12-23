{ Le jeu de la vie de Conway, anime dans la console avec l'unite Crt

  Exemple 53 de Pascal Developer (C:\PASCAL).

  Une grille de cellules vivantes ou mortes evolue par generations :
  une cellule vivante survit si elle a 2 ou 3 voisines vivantes, une
  cellule morte nait si elle en a exactement 3. Deux tableaux servent
  a calculer la generation suivante ; les bords se rejoignent (tore).
  GotoXY redessine la grille sur place, Delay regle la vitesse et
  KeyPressed permet d'arreter. }

Program JeuDeLaVie;

Uses Crt;

Const
  L = 20;   { lignes }
  C = 60;   { colonnes }

Type
  TGrille = Array[0..L - 1, 0..C - 1] Of Boolean;

Var
  G, Suiv : TGrille;
  Gen, I, J : Integer;
  Touche : Char;

Function Voisines(Y, X : Integer) : Integer;
Var Dy, Dx, N : Integer;
Begin
  N := 0;
  For Dy := -1 To 1 Do
    For Dx := -1 To 1 Do
      If ((Dy <> 0) Or (Dx <> 0)) And G[(Y + Dy + L) Mod L, (X + Dx + C) Mod C] Then Inc(N);
  Voisines := N;
End;

Procedure Afficher;
Var Y, X, Vivantes : Integer;
Begin
  Vivantes := 0;
  For Y := 0 To L - 1 Do
  Begin
    GotoXY(10, Y + 3);
    For X := 0 To C - 1 Do
      If G[Y, X] Then
      Begin
        Write(#254);
        Inc(Vivantes);
      End
      Else Write(' ');
  End;
  GotoXY(10, 24);
  TextColor(White);
  Write('G'#130'n'#130'ration ', Gen:4, '   cellules vivantes ', Vivantes:4, '   (une touche : fin)');
  TextColor(LightGreen);
End;

Procedure Planeur(Y, X : Integer);
Begin
  G[Y, X + 1] := True;
  G[Y + 1, X + 2] := True;
  G[Y + 2, X] := True; G[Y + 2, X + 1] := True; G[Y + 2, X + 2] := True;
End;

Begin
  ClrScr;
  TextColor(Yellow);
  GotoXY(10, 1);
  Write('Jeu de la vie de Conway');
  For I := 0 To L - 1 Do
    For J := 0 To C - 1 Do G[I, J] := False;
  { un planeur, un clignotant et un "R-pentomino" }
  Planeur(1, 1);
  Planeur(1, 12);
  G[10, 5] := True; G[10, 6] := True; G[10, 7] := True;
  G[9, 31] := True; G[9, 32] := True; G[10, 30] := True; G[10, 31] := True; G[11, 31] := True;
  TextColor(LightGreen);
  Gen := 0;
  Repeat
    Afficher;
    For I := 0 To L - 1 Do
      For J := 0 To C - 1 Do
        Case Voisines(I, J) Of
          2 : Suiv[I, J] := G[I, J];
          3 : Suiv[I, J] := True;
        Else
          Suiv[I, J] := False;
        End;
    G := Suiv;
    Inc(Gen);
    Delay(120);
  Until KeyPressed Or (Gen > 300);
  If KeyPressed Then Touche := ReadKey;
  GotoXY(1, 25);
  TextColor(LightGray);
End.
