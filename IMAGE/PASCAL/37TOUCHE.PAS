{ Unite Crt : lire le clavier touche par touche (ReadKey, KeyPressed)

  Exemple 37 de Pascal Developer (C:\PASCAL).

  ReadKey attend une touche et la rend sans l'afficher ni attendre
  Entree. Une touche speciale (fleches, F1...) rend d'abord #0, puis
  un second code (72 haut, 80 bas, 75 gauche, 77 droite, 59 F1...).
  KeyPressed dit si une touche attend, sans bloquer. Le programme
  deplace une etoile avec les fleches ; Echap termine. }

Program Touches;

Uses Crt;

Var
  C : Char;
  X, Y, N : Integer;

Procedure Etoile(Visible : Boolean);
Begin
  GotoXY(X, Y);
  If Visible Then
  Begin
    TextColor(Yellow);
    Write('*');
  End
  Else Write(' ');
  GotoXY(X, Y);
End;

Begin
  ClrScr;
  TextColor(White);
  WriteLn('Fl'#138'ches : d'#130'placer l'''#130'toile ; autre touche : son code ; Echap : fin.');
  X := 40; Y := 12; N := 0;
  Etoile(True);
  Repeat
    C := ReadKey;
    Inc(N);
    GotoXY(1, 3);
    TextColor(LightGray);
    ClrEol;
    If C = #0 Then
    Begin
      C := ReadKey;
      Etoile(False);
      Case Ord(C) Of
        72 : If Y > 5 Then Dec(Y);
        80 : If Y < 22 Then Inc(Y);
        75 : If X > 1 Then Dec(X);
        77 : If X < 79 Then Inc(X);
      End;
      GotoXY(1, 3);
      Write('Touche sp'#130'ciale : #0 puis ', Ord(C), '   position ', X, ',', Y);
      Etoile(True);
      C := #0;
    End
    Else If C <> #27 Then
    Begin
      Write('Touche : ''', C, ''' code ', Ord(C));
      Etoile(True);
    End;
  Until C = #27;
  GotoXY(1, 23);
  TextColor(LightGray);
  WriteLn(N, ' touches lues.');
End.
