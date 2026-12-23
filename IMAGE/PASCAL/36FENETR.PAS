{ Unite Crt : GotoXY, WhereX, cadres, zones et barre de progression

  Exemple 36 de Pascal Developer (C:\PASCAL).

  GotoXY(X, Y) place le curseur (colonne X, ligne Y ; 1,1 en haut a
  gauche) ; WhereX et WhereY le relisent. Les cadres utilisent les
  caracteres graphiques de la page de code 850 (#201, #205, #187...).
  La procedure Zone remplit un rectangle de la couleur de fond
  courante (TextBackground) en ecrivant des espaces ligne par ligne :
  c'est ainsi qu'on dessine un panneau de couleur. Delay(Ms) attend.
  Remarque : sous OS2-Zero, Window(X1, Y1, X2, Y2) ne limite que
  GotoXY, WhereX et WhereY (ClrScr et WriteLn gardent tout l'ecran) ;
  l'exemple n'en a donc pas besoin. }

Program Fenetres;

Uses Crt;

Procedure Cadre(X1, Y1, X2, Y2 : Integer; Titre : String);
Var I : Integer;
Begin
  GotoXY(X1, Y1); Write(#201);
  For I := X1 + 1 To X2 - 1 Do Write(#205);
  Write(#187);
  For I := Y1 + 1 To Y2 - 1 Do
  Begin
    GotoXY(X1, I); Write(#186);
    GotoXY(X2, I); Write(#186);
  End;
  GotoXY(X1, Y2); Write(#200);
  For I := X1 + 1 To X2 - 1 Do Write(#205);
  Write(#188);
  If Titre <> '' Then
  Begin
    GotoXY(X1 + (X2 - X1 - Length(Titre)) Div 2, Y1);
    Write(' ', Titre, ' ');
  End;
End;

Procedure Zone(X1, Y1, X2, Y2 : Integer);
{ remplit le rectangle d'espaces dans la couleur de fond courante }
Var X, Y : Integer;
Begin
  For Y := Y1 To Y2 Do
  Begin
    GotoXY(X1, Y);
    For X := X1 To X2 Do Write(' ');
  End;
End;

Var
  I, X, Y : Integer;

Begin
  TextBackground(Black);
  ClrScr;
  TextColor(LightCyan);
  Cadre(1, 1, 79, 23, 'Unit'#130' Crt : GotoXY, WhereX et cadres');

  { premier panneau : bleu, du texte ligne par ligne }
  TextColor(Yellow);
  Cadre(4, 3, 40, 12, 'Panneau 1');
  TextBackground(Blue);
  TextColor(White);
  Zone(5, 4, 39, 11);
  For I := 1 To 8 Do
  Begin
    GotoXY(7, 3 + I);
    Write('Ligne ', I, ' : GotoXY(7, ', 3 + I, ')');
  End;
  X := WhereX; Y := WhereY;

  { deuxieme panneau : vert, positions libres }
  TextBackground(Black);
  TextColor(LightGreen);
  Cadre(44, 3, 76, 12, 'Panneau 2');
  TextBackground(Green);
  TextColor(Black);
  Zone(45, 4, 75, 11);
  GotoXY(47, 5); Write('GotoXY(47, 5)');
  GotoXY(55, 8); Write('GotoXY(55, 8)');
  GotoXY(47, 10); Write('Fin du panneau 1 : ', X, ',', Y);

  { barre de progression }
  TextBackground(Black);
  TextColor(White);
  Cadre(4, 15, 76, 19, 'Progression');
  For I := 1 To 70 Do
  Begin
    GotoXY(5 + I, 17);
    TextColor(LightRed);
    Write(#219);
    GotoXY(36, 18);
    TextColor(White);
    Write(I * 100 Div 70:3, ' %');
    Delay(20);
  End;
  GotoXY(4, 21);
  TextColor(LightGray);
  Write('Termin'#130'. Curseur : WhereX = ', WhereX, ', WhereY = ', WhereY);
  GotoXY(1, 24);
End.
