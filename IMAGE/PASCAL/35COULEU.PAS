{ Unite Crt : couleurs du texte et du fond (TextColor, TextBackground)

  Exemple 35 de Pascal Developer (C:\PASCAL).

  Uses Crt donne la console en couleurs : TextColor choisit la couleur
  des lettres (0 a 15 : Black, Blue, Green, Cyan, Red, Magenta, Brown,
  LightGray, DarkGray, LightBlue... White), TextBackground celle du fond
  (0 a 7), ClrScr efface l'ecran avec le fond courant et NormVideo
  revient aux couleurs d'origine. }

Program Couleurs;

Uses Crt;

Const
  Noms : Array[0..15] Of String[12] =
    ('Black', 'Blue', 'Green', 'Cyan', 'Red', 'Magenta', 'Brown', 'LightGray',
     'DarkGray', 'LightBlue', 'LightGreen', 'LightCyan', 'LightRed', 'LightMagenta',
     'Yellow', 'White');

Var
  C, F : Integer;

Begin
  TextBackground(Blue);
  TextColor(Yellow);
  ClrScr;
  WriteLn(' Les 16 couleurs du texte (TextColor) :');
  WriteLn;
  TextBackground(Black);
  For C := 0 To 15 Do
  Begin
    TextColor(C);
    If C = Black Then TextBackground(LightGray) Else TextBackground(Black);
    Write(' ', C:2, ' ', Noms[C], '':13 - Length(Noms[C]));
    If C Mod 4 = 3 Then WriteLn;
  End;
  WriteLn;
  TextColor(White);
  TextBackground(Blue);
  WriteLn(' Les fonds (TextBackground) avec chaque couleur de texte :');
  For F := 0 To 7 Do
  Begin
    For C := 0 To 15 Do
    Begin
      TextBackground(F);
      TextColor(C);
      Write(' Aa ');
    End;
    TextBackground(Blue);
    WriteLn;
  End;
  WriteLn;
  TextColor(LightGreen);
  Write(' HighVideo, LowVideo : ');
  HighVideo; Write('clair ');
  LowVideo; Write('fonc'#130);
  NormVideo;
  WriteLn;
End.
