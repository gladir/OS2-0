{ Unite Graph : lignes, cercles, rectangles, couleurs et texte

  Exemple 44 de Pascal Developer (C:\PASCAL).

  Uses Graph (comme Turbo Pascal) ouvre une fenetre graphique de 640 x
  480 points en 16 couleurs : InitGraph l'ouvre (Gd := Detect),
  GraphResult signale une erreur, CloseGraph la ferme. L'origine (0, 0)
  est en haut a gauche ; GetMaxX et GetMaxY donnent les bornes. Traces :
  PutPixel, Line, Rectangle, Circle, Ellipse, Arc ; remplissages : Bar,
  FillEllipse, PieSlice, FloodFill (SetFillStyle choisit motif et
  couleur) ; texte : OutTextXY. ReadKey (Crt) attend une touche dans la
  fenetre graphique. }

Program DemoGraph;

Uses Graph, Crt;

Var
  Gd, Gm, I, X, Y : Integer;
  C : Char;

Begin
  Gd := Detect;
  InitGraph(Gd, Gm, '');
  If GraphResult <> grOk Then
  Begin
    WriteLn('Erreur graphique : ', GraphResult);
    Halt(1);
  End;
  SetColor(White);
  Rectangle(0, 0, GetMaxX, GetMaxY);
  OutTextXY(20, 12, 'Unite Graph : 640 x 480, 16 couleurs. Une touche pour terminer.');

  { les 16 couleurs }
  For I := 0 To 15 Do
  Begin
    SetFillStyle(SolidFill, I);
    Bar(20 + I * 37, 36, 50 + I * 37, 66);
  End;
  SetColor(LightGray);
  Rectangle(19, 35, 51 + 15 * 37, 67);

  { un eventail de lignes }
  For I := 0 To 20 Do
  Begin
    SetColor(1 + I Mod 15);
    Line(20, 460, 20 + I * 12, 220);
  End;

  { cercles concentriques et ellipses }
  For I := 1 To 8 Do
  Begin
    SetColor(8 + I Mod 8);
    Circle(420, 170, I * 10);
  End;
  SetColor(Yellow);
  Ellipse(420, 170, 0, 360, 120, 40);
  SetColor(LightGreen);
  Arc(420, 170, 0, 180, 95);

  { formes pleines }
  SetFillStyle(SolidFill, Blue);
  FillEllipse(380, 330, 70, 35);
  SetFillStyle(SolidFill, Red);
  SetColor(White);
  PieSlice(540, 330, 30, 300, 60);
  SetColor(LightMagenta);
  Rectangle(300, 390, 460, 460);
  SetFillStyle(SolidFill, Brown);
  FloodFill(380, 420, LightMagenta);
  SetColor(White);
  OutTextXY(330, 420, 'FloodFill');

  { une pluie de points }
  RandSeed := 1;
  For I := 1 To 400 Do
  Begin
    X := 480 + Random(140);
    Y := 400 + Random(60);
    PutPixel(X, Y, 1 + Random(15));
  End;

  SetColor(White);
  OutTextXY(170, 230, 'Line');
  OutTextXY(400, 100, 'Circle');
  C := ReadKey;
  CloseGraph;
  WriteLn('Fen'#136'tre graphique ferm'#130'e (touche ', Ord(C), ').');
End.
