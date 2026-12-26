{ Unite Crt dans un programme pour Linux (-CLINUX32, -CLINUX64)

  Exemple 57 de Pascal Developer (C:\PASCAL).

  Pour les cibles Linux d'OS2PC (demande 238), l'unite Crt ecrit des
  sequences d'echappement ANSI (ESC [ ... m pour les couleurs, ESC [ l ; c H
  pour GotoXY, ESC [ 2J pour ClrScr), comprises par les terminaux de
  Linux et par la console d'OS2-Zero. ReadKey et KeyPressed passent le
  terminal en mode caractere (sans ICANON ni ECHO) le temps de la
  lecture ; les sequences des touches speciales deviennent les codes du
  PC : #0 puis 72 haut, 80 bas, 75 gauche, 77 droite, 59 F1... Le meme
  programme se compile aussi pour OS/2. Fleches : deplacer l'etoile ;
  Echap : fin. Compiler, Cible, Linux 64 bits, puis Ctrl+F9. }

Program LinuxCrt;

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
  NormVideo;
End;

Procedure Cadre;
Var I : Integer;
Begin
  TextColor(LightCyan);
  GotoXY(1, 4);
  Write(#218);
  For I := 2 To 78 Do Write(#196);
  Write(#191);
  For I := 5 To 21 Do
  Begin
    GotoXY(1, I); Write(#179);
    GotoXY(79, I); Write(#179);
  End;
  GotoXY(1, 22);
  Write(#192);
  For I := 2 To 78 Do Write(#196);
  Write(#217);
  NormVideo;
End;

Begin
  ClrScr;
  TextColor(White); TextBackground(Blue);
  {$IFDEF LINUX}
  Write(' Unit'#130' Crt sous Linux (s'#130'quences ANSI) ');
  {$ELSE}
  Write(' Unit'#130' Crt ');
  {$ENDIF}
  NormVideo;
  GotoXY(1, 2);
  Write('Fl'#138'ches : d'#130'placer l'''#130'toile ; Echap : fin.');
  Cadre;
  X := 40; Y := 12; N := 0;
  Etoile(True);
  Repeat
    C := ReadKey;
    Inc(N);
    If C = #0 Then
    Begin
      C := ReadKey;
      Etoile(False);
      Case Ord(C) Of
        72 : If Y > 5 Then Dec(Y);
        80 : If Y < 21 Then Inc(Y);
        75 : If X > 2 Then Dec(X);
        77 : If X < 78 Then Inc(X);
      End;
      Etoile(True);
      GotoXY(1, 23);
      ClrEol;
      Write('Touche sp'#130'ciale ', Ord(C), ' : position ', X, ',', Y);
      C := #0;
    End
    Else If C <> #27 Then
    Begin
      GotoXY(1, 23);
      ClrEol;
      Write('Touche ', Ord(C));
    End;
  Until C = #27;
  GotoXY(1, 24);
  WriteLn(N, ' touche(s).');
End.
