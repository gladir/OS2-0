{ DESSIN.PAS - unite MSGraph de QuickPascal (OS2PC --quickpascal) :
  rectangles, ellipses, lignes et texte. Sous OS2-Zero, le dessin se
  fait dans une fenetre du bureau ; fermez-la ou appuyez sur Entree. }
Program Dessin;

Uses MSGraph;

Var
  I : Integer;
  Titre : CString;

Begin
  If _SetVideoMode(_VRES16COLOR) = 0 Then
  Begin
    WriteLn('Mode graphique 640 x 480 refuse.');
    Halt(1);
  End;
  _ClearScreen(_GCLEARSCREEN);
  For I := 0 To 15 Do
  Begin
    _SetColor(I);
    _Rectangle(_GBORDER, 20 + I * 12, 20 + I * 8, 620 - I * 12, 300 - I * 8);
  End;
  _SetColor(14);
  _Ellipse(_GFILLINTERIOR, 220, 330, 420, 450);
  _SetColor(12);
  _Ellipse(_GBORDER, 200, 320, 440, 460);
  _SetColor(10);
  For I := 0 To 20 Do
  Begin
    _MoveTo(0, 479);
    _LineTo(I * 30, 310);
  End;
  Titre := 'Zero QuickPascal - MSGraph';
  _SetTextColor(15);
  _SetTextPosition(2, 28);
  _OutText(Titre);
  ReadLn;
  I := _SetVideoMode(_DEFAULTMODE);
End.
