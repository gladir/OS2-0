{ Conversion de bases : binaire, octal, hexadecimal et base quelconque

  Exemple 30 de Pascal Developer (C:\PASCAL).

  Pour ecrire N en base B, on divise N par B : le reste donne le
  chiffre de droite, on recommence avec le quotient. Pour relire, on
  multiplie par B et on ajoute chaque chiffre. En Pascal, $FF est une
  constante hexadecimale ; Hi et Lo donnent les octets d'un Word. }

Program Bases;

Const
  Chiffres = '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ';

Function VersBase(N : LongInt; B : Integer) : String;
Var S : String;
Begin
  If N = 0 Then
  Begin
    VersBase := '0';
    Exit;
  End;
  S := '';
  While N > 0 Do
  Begin
    S := Chiffres[N Mod B + 1] + S;
    N := N Div B;
  End;
  VersBase := S;
End;

Function DepuisBase(S : String; B : Integer) : LongInt;
Var I : Integer; N : LongInt;
Begin
  N := 0;
  For I := 1 To Length(S) Do
    N := N * B + Pos(UpCase(S[I]), Chiffres) - 1;
  DepuisBase := N;
End;

{ binaire sur 8 bits, avec les zeros de tete }
Function Octet(B : Byte) : String;
Var S : String; I : Integer;
Begin
  S := '';
  For I := 7 DownTo 0 Do
    If (B Shr I) And 1 = 1 Then S := S + '1' Else S := S + '0';
  Octet := S;
End;

Const
  Valeurs : Array[1..6] Of LongInt = (0, 10, 255, 1000, 2026, 65535);

Var
  I : Integer;
  W : Word;

Begin
  WriteLn('D'#130'cimal       Binaire        Octal    Hexa  Base 36');
  For I := 1 To 6 Do
    WriteLn(Valeurs[I]:7, VersBase(Valeurs[I], 2):20, VersBase(Valeurs[I], 8):9,
            VersBase(Valeurs[I], 16):6, VersBase(Valeurs[I], 36):9);
  WriteLn;
  WriteLn('''11111101010'' (base 2)  = ', DepuisBase('11111101010', 2));
  WriteLn('''7EA'' (base 16)         = ', DepuisBase('7EA', 16));
  WriteLn('''PASCAL'' (base 36)      = ', DepuisBase('PASCAL', 36));
  WriteLn('$FF + $10 = ', $FF + $10);
  W := $1234;
  WriteLn('W = $1234 : Hi(W) = ', Hi(W), ' ($', VersBase(Hi(W), 16), '), Lo(W) = ', Lo(W),
          ' ($', VersBase(Lo(W), 16), ')');
  WriteLn('Octet 200 = ', Octet(200), ', Not = ', Octet(Not Byte(200)));
End.
