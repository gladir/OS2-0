{ COULEURS.PAS - unite Crt : couleurs, GotoXY, ReadKey. }
Program Couleurs;

Uses Crt;

Var
  C : Integer;
  K : Char;

Begin
  TextBackground(Black);
  ClrScr;
  GotoXY(25, 2);
  TextColor(White);
  Write('Les 16 couleurs du texte');
  For C := 0 To 15 Do
  Begin
    GotoXY(10 + (C Div 8) * 32, 5 + (C Mod 8) * 2);
    TextColor(C);
    If C = 0 Then TextBackground(LightGray) Else TextBackground(Black);
    Write(' Couleur ', C:2, ' ');
  End;
  TextBackground(Black);
  TextColor(LightGray);
  GotoXY(20, 23);
  Write('Appuyez sur une touche pour terminer...');
  K := ReadKey;
  If K = #0 Then K := ReadKey;
  ClrScr;
End.
