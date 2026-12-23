{ Variables et types simples (Integer, LongInt, Real, Char, Boolean...)

  Exemple 02 de Pascal Developer (C:\PASCAL).

  Toute variable se declare dans la section Var avec son type. Les
  types entiers d'OS2PC : ShortInt (1 octet), Byte (1), Integer (2),
  Word (2), LongInt (4), Cardinal (4), Int64 (8). Reels : Single (4),
  Real et Double (8), Extended (10). SizeOf donne la taille en octets.
  L'affectation s'ecrit := ; le format X:L ecrit X sur L colonnes et
  R:L:D un reel avec D decimales. }

Program Variables;

Var
  Age : Integer;
  Population : LongInt;
  Grand : Int64;
  Prix : Real;
  Initiale : Char;
  Majeur : Boolean;
  Nom : String;
  Code : Byte;

Begin
  Nom := 'Sylvie';
  Initiale := Nom[1];
  Age := 34;
  Majeur := Age >= 18;
  Population := 8945000;
  Grand := Population;
  Grand := Grand * 1000000;
  Prix := 19.95;
  Code := Ord(Initiale);

  WriteLn('Nom        : ', Nom);
  WriteLn('Initiale   : ', Initiale, ' (code ', Code, ')');
  WriteLn('Age        : ', Age);
  WriteLn('Majeur     : ', Majeur);
  WriteLn('Population : ', Population);
  WriteLn('Int64      : ', Grand);
  WriteLn('Prix       : ', Prix:0:2, ' $');
  WriteLn('Prix brut  : ', Prix);
  WriteLn;
  WriteLn('Tailles en octets :');
  WriteLn('  Byte=', SizeOf(Byte), ' Integer=', SizeOf(Integer), ' LongInt=', SizeOf(LongInt),
          ' Int64=', SizeOf(Int64));
  WriteLn('  Real=', SizeOf(Real), ' Extended=', SizeOf(Extended), ' Char=', SizeOf(Char),
          ' Boolean=', SizeOf(Boolean), ' String=', SizeOf(String));
  WriteLn('MaxInt = ', MaxInt, '   MaxLongInt = ', MaxLongInt);
End.
