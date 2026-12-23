{ Pointeurs : New, Dispose, ^, @, Nil, GetMem et FreeMem

  Exemple 18 de Pascal Developer (C:\PASCAL).

  Un pointeur contient l'adresse d'une variable. ^Integer est le type
  "pointeur vers un Integer" ; P^ designe la variable pointee. New
  reserve une variable dans le tas et Dispose la rend. @X donne
  l'adresse d'une variable existante. Nil est le pointeur qui ne
  designe rien. GetMem et FreeMem reservent un bloc d'octets. }

Program Pointeurs;

Type
  PEntier = ^LongInt;
  PPoint = ^TPoint;
  TPoint = Record
    X, Y : LongInt;
  End;
  TTampon = Array[0..999] Of LongInt;
  PTampon = ^TTampon;

Var
  P, Q : PEntier;
  X : LongInt;
  Pt : PPoint;
  T : PTampon;
  I, Somme : LongInt;

Begin
  New(P);
  P^ := 42;
  WriteLn('P^ = ', P^);
  Q := P;
  Q^ := Q^ + 8;
  WriteLn('Apr'#138's Q^ := Q^ + 8 : P^ = ', P^, ' (P et Q d'#130'signent la m'#136'me variable)');
  Dispose(P);
  P := Nil;
  WriteLn('P = Nil : ', P = Nil);

  X := 7;
  P := @X;
  P^ := P^ * 6;
  WriteLn('X modifi'#130' par son adresse : X = ', X);

  New(Pt);
  Pt^.X := 3; Pt^.Y := 4;
  WriteLn('Point (', Pt^.X, ', ', Pt^.Y, '), distance '#133' l''origine = ',
          Sqrt(Sqr(Pt^.X) + Sqr(Pt^.Y)):0:1);
  Dispose(Pt);

  GetMem(T, SizeOf(TTampon));
  For I := 0 To 999 Do T^[I] := I;
  Somme := 0;
  For I := 0 To 999 Do Somme := Somme + T^[I];
  WriteLn('Bloc de ', SizeOf(TTampon), ' octets (GetMem) : somme 0..999 = ', Somme);
  FreeMem(T, SizeOf(TTampon));
End.
