{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2022
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2, Turbo Pascal 7, Free Pascal 3.2)
  @description: ACALC - calculatrice arithmetique en ligne de commande.
  Porte du depot corail (https://www.gladir.com/corail) pour OS2-Zero :
  compile par OS2PC comme les autres commandes de CMD.EXE.
}

{ ACALC [/T:format] expression
  ACALC [/T:format]              (mode interactif)

  Calcule une expression et affiche le resultat. Les parametres de la
  ligne de commande sont mis bout a bout (ACALC 2 + 3 * 4 = ACALC 2+3*4).

  Nombres (demande 365 : reels, pas seulement entiers) :
    12  3.75  .5  1.5E-3  2e10        decimaux, avec exposant
    0x1F  0b1011  0o17                prefixes hexadecimal, binaire, octal
    1FH  0FFH  1011B  17O  17Q        suffixes a la facon de l'assembleur
                                      (un nombre hexadecimal commence par
                                      un chiffre : 0FFH)
  Operateurs, du moins prioritaire au plus prioritaire (ceux de corail) :
    +  -            addition, soustraction
    *  /  %         multiplication, division reelle, reste (reel : 7.5%2
                    donne 1.5, comme fmod)
    &  :  ^         ET, OU, OU exclusif binaires (sur la partie entiere)
    accolade ouvrante, accolade fermante : decalage a gauche, a droite
                    (partie entiere ; 1 suivi de l'accolade ouvrante et
                    de 4 donne 16)
    -x  +x          signe (nouveau)
    **              puissance (nouveau, associatif a droite : 2**3**2 =
                    2**9 = 512 ; -2**2 = -4)
    ( )             parentheses
  Constantes : PI, E, ANS (dernier resultat du mode interactif).
  Fonctions (arguments separes par ; ou ,) :
    ABS SQRT SQR SIN COS TAN ASIN ACOS ATAN ATAN2(y;x) SINH COSH TANH
    EXP LN LOG (base 10) LOG2 LOGN(base;x) POW(x;y) ROOT(n;x)
    INT TRUNC FRAC ROUND(x[;decimales]) CEIL FLOOR SIGN
    MIN(a;b;...) MAX(a;b;...) AVG(a;b;...) SUM(a;b;...)
    DEG(radians) RAD(degres) FACT(n) MOD(a;b) HYPOT(a;b)
  Les angles sont en radians (DEG et RAD convertissent).

  /T:D (defaut)  resultat decimal, jusqu'a 15 chiffres significatifs
                 (notation scientifique au-dela de 1E15 ou sous 1E-6)
  /T:B /T:O /T:X binaire, octal, hexadecimal : partie entiere et, pour
                 un reel, partie fractionnaire dans la meme base
                 (0.5 /T:B = 0.1B ; 255.75 /T:X = FF.CH)
  /T:A           les quatre bases, une ligne chacune (D, B, O, H)
  (/T:X, /TX et /T X sont acceptes ; H est un synonyme de X.)

  Sans expression, ACALC lit une expression par ligne (invite ACALC>)
  jusqu'a une ligne vide, QUIT, EXIT ou la fin de l'entree : on peut
  donc aussi lui envoyer un fichier (ACALC < CALCULS.TXT). ANS y
  designe le resultat precedent.

  Attention : & est le separateur de commandes de CMD.EXE ; une
  expression qui contient & s'ecrit entre guillemets (ACALC "12&10").

  Code de sortie : 0, ou 1 en cas d'erreur (expression invalide,
  division par zero, fonction inconnue, parentheses non equilibrees,
  argument hors du domaine, depassement de capacite).

  Changements par rapport a la version de corail : nombres reels
  (decimales et exposant) en entree et en sortie, la version d'origine
  n'affichant que la partie entiere (Value:0:0) ; les prefixes b, o, x
  qu'elle cherchait ne pouvaient jamais etre lus (le premier caractere
  d'un nombre est un chiffre), d'ou 0x, 0b, 0o et les suffixes H, B, O ;
  /T:B, /T:O et /T:X affichaient le nombre en decimal suivi de la
  lettre, ils convertissent maintenant ; les fonctions acceptent une
  expression comme argument (et non un seul nombre), MIN et MAX
  plusieurs arguments, PI sans parentheses ; & : ^ % et les decalages entre
  parentheses ou en fin d'expression (la version d'origine ne les
  traitait qu'au fil de la lecture) ; signe moins ; analyse recursive
  au lieu des deux piles de 100 elements. Les priorites des operateurs
  sont celles de corail. Les erreurs de virgule flottante (le runtime
  d'OS2PC demasque les exceptions du x87) sont evitees par des
  verifications avant chaque calcul. }

Program ACALC;

{$R-,S-,I-}

Const
 MaxReal = 1.0E307; { marge : la somme de deux resultats reste sous 1,8E308 }
 MaxArgs = 32;

 ERR_SYNTAX = 1;
 ERR_DIVZERO = 2;
 ERR_FUNC = 3;
 ERR_PAREN = 4;
 ERR_DOMAIN = 5;
 ERR_OVERFLOW = 6;
 ERR_ARGS = 7;

Var
 Expression : String;
 Position : Integer;
 ErrorCode : Integer;
 ErrorInfo : String;
 OutputFormat : Char;
 Ans : Double;
 CurrParam : String;
 I : Integer;
 R : Double;
 WantFmt : Boolean;
 Line : String;
 Done : Boolean;

{ ------------------------------------------------------------------
  Outils
  ------------------------------------------------------------------ }

Function StrToUpper(S : String) : String;
Var
 I : Integer;
Begin
 For I := 1 To Length(S) Do
  If S[I] In ['a'..'z'] Then S[I] := Chr(Ord(S[I]) - 32);
 StrToUpper := S;
End;

Function IsDigit(C : Char) : Boolean;
Begin
 IsDigit := C In ['0'..'9'];
End;

Function IsLetter(C : Char) : Boolean;
Begin
 IsLetter := C In ['A'..'Z', 'a'..'z', '_'];
End;

Function HexVal(C : Char) : Integer;
Begin
 Case UpCase(C) Of
  '0'..'9' : HexVal := Ord(C) - Ord('0');
  'A'..'F' : HexVal := Ord(UpCase(C)) - Ord('A') + 10;
  Else HexVal := 99;
 End;
End;

Procedure SetError(Code : Integer; Const Info : String);
Begin
 If ErrorCode = 0 Then Begin
  ErrorCode := Code;
  ErrorInfo := Info;
 End;
End;

{ resultat dans les limites d'un Double : sinon depassement }
Function Chk(X : Double) : Double;
Begin
 If (X > MaxReal) Or (X < -MaxReal) Then Begin
  SetError(ERR_OVERFLOW, '');
  Chk := 0;
 End
 Else Chk := X;
End;

Function SafeMul(A, B : Double) : Double;
Begin
 If (Abs(A) > 1.0) And (Abs(B) > MaxReal / Abs(A)) Then Begin
  SetError(ERR_OVERFLOW, '');
  SafeMul := 0;
 End
 Else SafeMul := A * B;
End;

Function SafeDiv(A, B : Double) : Double;
Begin
 If B = 0 Then Begin
  SetError(ERR_DIVZERO, '');
  SafeDiv := 0;
 End
 Else If (Abs(B) < 1.0) And (Abs(A) > MaxReal * Abs(B)) Then Begin
  SetError(ERR_OVERFLOW, '');
  SafeDiv := 0;
 End
 Else SafeDiv := A / B;
End;

Function SafeExp(X : Double) : Double;
Begin
 If X > 706.0 Then Begin
  SetError(ERR_OVERFLOW, '');
  SafeExp := 0;
 End
 Else If X < -745.0 Then SafeExp := 0
 Else SafeExp := Exp(X);
End;

Function SafeLn(X : Double) : Double;
Begin
 If X <= 0 Then Begin
  SetError(ERR_DOMAIN, 'logarithme d''un nombre n'#130'gatif ou nul');
  SafeLn := 0;
 End
 Else SafeLn := Ln(X);
End;

{ partie entiere en Int64 (operateurs binaires) }
Function ToInt(X : Double) : Int64;
Begin
 If (X >= 9.2E18) Or (X <= -9.2E18) Then Begin
  SetError(ERR_OVERFLOW, '');
  ToInt := 0;
 End
 Else ToInt := Trunc(X);
End;

{ partie entiere en reel, sans passer par Int64 pour les grands nombres }
Function RInt(X : Double) : Double;
Begin
 If Abs(X) >= 4.5E15 Then RInt := X { deja entier a cette taille }
 Else RInt := Int(X);
End;

Function RFloor(X : Double) : Double;
Var
 T : Double;
Begin
 T := RInt(X);
 If T > X Then T := T - 1;
 RFloor := T;
End;

Function RCeil(X : Double) : Double;
Var
 T : Double;
Begin
 T := RInt(X);
 If T < X Then T := T + 1;
 RCeil := T;
End;

{ reste reel du type fmod : A - B * Trunc(A / B) }
Function RMod(A, B : Double) : Double;
Var
 Q : Double;
Begin
 If B = 0 Then Begin
  SetError(ERR_DIVZERO, '');
  RMod := 0;
  Exit;
 End;
 Q := SafeDiv(A, B);
 If ErrorCode <> 0 Then Begin RMod := 0; Exit; End;
 RMod := A - B * RInt(Q);
End;

Function Pow10(N : Integer) : Double;
Var
 R : Double;
 I : Integer;
Begin
 R := 1;
 If N >= 0 Then
  For I := 1 To N Do R := R * 10
 Else
  For I := 1 To -N Do R := R / 10;
 Pow10 := R;
End;

Function RPower(X, Y : Double) : Double;
Var
 N : LongInt;
 R, B : Double;
 Neg : Boolean;
Begin
 RPower := 0;
 If (Y = RInt(Y)) And (Abs(Y) <= 1.0E9) Then Begin
  { exposant entier : multiplications successives (x negatif permis) }
  If (X = 0) And (Y < 0) Then Begin SetError(ERR_DIVZERO, ''); Exit; End;
  N := Trunc(Abs(Y));
  Neg := Y < 0;
  R := 1;
  B := X;
  While (N > 0) And (ErrorCode = 0) Do Begin
   If Odd(N) Then R := SafeMul(R, B);
   N := N Shr 1;
   If N > 0 Then B := SafeMul(B, B);
  End;
  If ErrorCode <> 0 Then Exit;
  If Neg Then R := SafeDiv(1, R);
  RPower := R;
  Exit;
 End;
 If X < 0 Then Begin
  SetError(ERR_DOMAIN, 'puissance non enti'#138're d''un nombre n'#130'gatif');
  Exit;
 End;
 If X = 0 Then Begin
  If Y > 0 Then RPower := 0 Else SetError(ERR_DIVZERO, '');
  Exit;
 End;
 R := SafeLn(X);
 If ErrorCode <> 0 Then Exit;
 If (Abs(R) > 1.0) And (Abs(Y) > 1000.0 / Abs(R)) Then Begin
  If R * Y > 0 Then SetError(ERR_OVERFLOW, '') Else RPower := 0;
  Exit;
 End;
 RPower := SafeExp(Y * R);
End;

Function ArcSinR(X : Double) : Double;
Begin
 ArcSinR := 0;
 If (X < -1) Or (X > 1) Then
  SetError(ERR_DOMAIN, 'ASIN : argument hors de [-1;1]')
 Else If X = 1 Then ArcSinR := Pi / 2
 Else If X = -1 Then ArcSinR := -Pi / 2
 Else ArcSinR := ArcTan(X / Sqrt(1 - X * X));
End;

Function ArcCosR(X : Double) : Double;
Begin
 ArcCosR := 0;
 If (X < -1) Or (X > 1) Then
  SetError(ERR_DOMAIN, 'ACOS : argument hors de [-1;1]')
 Else ArcCosR := Pi / 2 - ArcSinR(X);
End;

Function ArcTan2R(Y, X : Double) : Double;
Begin
 If X > 0 Then ArcTan2R := ArcTan(Y / X)
 Else If X < 0 Then Begin
  If Y >= 0 Then ArcTan2R := ArcTan(Y / X) + Pi
            Else ArcTan2R := ArcTan(Y / X) - Pi;
 End
 Else If Y > 0 Then ArcTan2R := Pi / 2
 Else If Y < 0 Then ArcTan2R := -Pi / 2
 Else ArcTan2R := 0;
End;

{ ------------------------------------------------------------------
  Affichage des nombres
  ------------------------------------------------------------------ }

Function TrimZeros(S : String) : String;
Begin
 If Pos('.', S) > 0 Then Begin
  While (Length(S) > 0) And (S[Length(S)] = '0') Do Delete(S, Length(S), 1);
  If (Length(S) > 0) And (S[Length(S)] = '.') Then Delete(S, Length(S), 1);
 End;
 If (S = '-0') Then S := '0';
 TrimZeros := S;
End;

{ nombre de chiffres avant la virgule (ordre de grandeur) }
Function Magnitude(X : Double) : Integer;
Var
 E : Integer;
 A : Double;
Begin
 A := Abs(X);
 E := 0;
 If A = 0 Then Begin Magnitude := 0; Exit; End;
 While A >= 10 Do Begin A := A / 10; Inc(E); End;
 While A < 1 Do Begin A := A * 10; Dec(E); End;
 Magnitude := E;
End;

Function FormatDec(X : Double) : String;
Var
 E, D : Integer;
 S, Ex : String;
 M : Double;
Begin
 If X = 0 Then Begin FormatDec := '0'; Exit; End;
 E := Magnitude(X);
 If (E >= 15) Or (E < -6) Then Begin
  { notation scientifique : mantisse de 15 chiffres significatifs }
  M := X / Pow10(E);
  If Abs(M) >= 9.999999999999995 Then Begin M := M / 10; Inc(E); End;
  Str(M:0:14, S);
  S := TrimZeros(S);
  Str(E, Ex);
  If E >= 0 Then Ex := '+' + Ex;
  FormatDec := S + 'E' + Ex;
  Exit;
 End;
 D := 14 - E;
 If D < 0 Then D := 0;
 If D > 20 Then D := 20;
 Str(X:0:D, S);
 FormatDec := TrimZeros(S);
End;

Const
 Digits : String[16] = '0123456789ABCDEF';

{ partie entiere et fractionnaire dans la base 2, 8 ou 16 }
Function FormatBase(X : Double; Base : Integer) : String;
Var
 Neg : Boolean;
 IP : Int64;
 F : Double;
 S, Fr : String;
 N, Dg : Integer;
Begin
 Neg := X < 0;
 X := Abs(X);
 If X >= 9.2E18 Then Begin
  FormatBase := '(trop grand pour cette base)';
  Exit;
 End;
 IP := Trunc(X);
 F := X - IP;
 S := '';
 If IP = 0 Then S := '0';
 While IP > 0 Do Begin
  S := Digits[(IP Mod Base) + 1] + S;
  IP := IP Div Base;
 End;
 Fr := '';
 N := 0;
 { chiffres de la partie fractionnaire, jusqu'a la precision d'un Double }
 While (F > 0) And (N < 52 Div (Ord(Base = 2) + 3 * Ord(Base = 8) + 4 * Ord(Base = 16))) Do Begin
  F := F * Base;
  Dg := Trunc(F);
  Fr := Fr + Digits[Dg + 1];
  F := F - Dg;
  Inc(N);
 End;
 While (Length(Fr) > 0) And (Fr[Length(Fr)] = '0') Do Delete(Fr, Length(Fr), 1);
 If Fr <> '' Then S := S + '.' + Fr;
 If Neg Then S := '-' + S;
 FormatBase := S;
End;

Procedure DisplayResult(Value : Double);
Begin
 Case UpCase(OutputFormat) Of
  'B' : WriteLn(FormatBase(Value, 2), 'B');
  'O' : WriteLn(FormatBase(Value, 8), 'O');
  'X', 'H' : WriteLn(FormatBase(Value, 16), 'H');
  'A' : Begin
   WriteLn(FormatDec(Value), 'D');
   WriteLn(FormatBase(Value, 2), 'B');
   WriteLn(FormatBase(Value, 8), 'O');
   WriteLn(FormatBase(Value, 16), 'H');
  End;
  Else WriteLn(FormatDec(Value));
 End;
End;

{ ------------------------------------------------------------------
  Analyse de l'expression (descente recursive)
  ------------------------------------------------------------------ }

Procedure SkipSpaces;
Begin
 While (Position <= Length(Expression)) And
       (Expression[Position] In [' ', #9]) Do Inc(Position);
End;

Function Peek : Char;
Begin
 SkipSpaces;
 If Position <= Length(Expression) Then Peek := Expression[Position]
                                   Else Peek := #0;
End;

{ un nombre : decimal (avec virgule et exposant), 0x 0b 0o, suffixes
  H B O Q }
Function GetNumber : Double;
Var
 Start, J, K, Base, Dg, Ex, ExSign : Integer;
 V, F, Scale : Double;
 OK : Boolean;
 C : Char;
Begin
 GetNumber := 0;
 Start := Position;
 { prefixes 0x, 0b, 0o }
 If (Expression[Position] = '0') And (Position < Length(Expression)) Then Begin
  C := UpCase(Expression[Position + 1]);
  Base := 0;
  If (C = 'X') And (Position + 2 <= Length(Expression)) And
     (HexVal(Expression[Position + 2]) < 16) Then Base := 16
  Else If (C = 'B') And (Position + 2 <= Length(Expression)) And
     (Expression[Position + 2] In ['0', '1']) Then Base := 2
  Else If (C = 'O') And (Position + 2 <= Length(Expression)) And
     (Expression[Position + 2] In ['0'..'7']) Then Base := 8;
  If Base <> 0 Then Begin
   Inc(Position, 2);
   V := 0;
   While (Position <= Length(Expression)) And
         (HexVal(Expression[Position]) < Base) Do Begin
    V := V * Base + HexVal(Expression[Position]);
    Inc(Position);
   End;
   GetNumber := Chk(V);
   Exit;
  End;
 End;
 { suffixe H : suite de chiffres hexadecimaux terminee par H }
 J := Position;
 While (J <= Length(Expression)) And (HexVal(Expression[J]) < 16) Do Inc(J);
 If (J <= Length(Expression)) And (UpCase(Expression[J]) = 'H') And
    ((J = Length(Expression)) Or Not (IsLetter(Expression[J + 1]) Or
     IsDigit(Expression[J + 1]))) Then Begin
  V := 0;
  For K := Position To J - 1 Do V := V * 16 + HexVal(Expression[K]);
  Position := J + 1;
  GetNumber := Chk(V);
  Exit;
 End;
 { suffixe B : chiffres 0 et 1 termines par B }
 If (J > Position + 1) And (UpCase(Expression[J - 1]) = 'B') Then Begin
  OK := True;
  For K := Position To J - 2 Do
   If Not (Expression[K] In ['0', '1']) Then OK := False;
  If OK And ((J > Length(Expression)) Or
     Not (IsLetter(Expression[J]) Or (Expression[J] = '.'))) Then Begin
   V := 0;
   For K := Position To J - 2 Do V := V * 2 + HexVal(Expression[K]);
   Position := J;
   GetNumber := V;
   Exit;
  End;
 End;
 { suffixe O ou Q : chiffres 0 a 7 }
 J := Position;
 While (J <= Length(Expression)) And IsDigit(Expression[J]) Do Inc(J);
 If (J <= Length(Expression)) And (UpCase(Expression[J]) In ['O', 'Q']) And
    ((J = Length(Expression)) Or Not (IsLetter(Expression[J + 1]) Or
     IsDigit(Expression[J + 1]))) Then Begin
  OK := True;
  For K := Position To J - 1 Do
   If Not (Expression[K] In ['0'..'7']) Then OK := False;
  If OK Then Begin
   V := 0;
   For K := Position To J - 1 Do V := V * 8 + HexVal(Expression[K]);
   Position := J + 1;
   GetNumber := Chk(V);
   Exit;
  End;
 End;
 { decimal : chiffres [. chiffres] [E [+-] chiffres] }
 V := 0;
 Dg := 0;
 While (Position <= Length(Expression)) And IsDigit(Expression[Position]) Do Begin
  If V < 1.0E300 Then V := V * 10 + (Ord(Expression[Position]) - Ord('0'))
                 Else SetError(ERR_OVERFLOW, '');
  Inc(Position);
  Inc(Dg);
 End;
 If (Position <= Length(Expression)) And (Expression[Position] = '.') Then Begin
  Inc(Position);
  Scale := 1;
  F := 0;
  While (Position <= Length(Expression)) And IsDigit(Expression[Position]) Do Begin
   If Scale > 1.0E-300 Then Begin
    Scale := Scale / 10;
    F := F + (Ord(Expression[Position]) - Ord('0')) * Scale;
   End;
   Inc(Position);
   Inc(Dg);
  End;
  V := V + F;
 End;
 If Dg = 0 Then Begin
  SetError(ERR_SYNTAX, 'nombre attendu');
  Position := Start + 1;
  Exit;
 End;
 If (Position <= Length(Expression)) And (UpCase(Expression[Position]) = 'E') Then Begin
  J := Position + 1;
  ExSign := 1;
  If (J <= Length(Expression)) And (Expression[J] In ['+', '-']) Then Begin
   If Expression[J] = '-' Then ExSign := -1;
   Inc(J);
  End;
  If (J <= Length(Expression)) And IsDigit(Expression[J]) Then Begin
   Ex := 0;
   While (J <= Length(Expression)) And IsDigit(Expression[J]) Do Begin
    If Ex < 10000 Then Ex := Ex * 10 + (Ord(Expression[J]) - Ord('0'));
    Inc(J);
   End;
   Position := J;
   If V <> 0 Then Begin
    Ex := Ex * ExSign;
    K := Magnitude(V);
    If K + Ex > 306 Then SetError(ERR_OVERFLOW, '')
    Else If K + Ex < -307 Then V := 0
    Else If Ex >= 0 Then V := V * Pow10(Ex)
    Else If Ex > -300 Then V := V / Pow10(-Ex)
    Else V := (V / Pow10(300)) / Pow10(-Ex - 300);
   End;
  End;
 End;
 GetNumber := Chk(V);
End;

Function GetIdent : String;
Var
 S : String;
Begin
 S := '';
 While (Position <= Length(Expression)) And
       (IsLetter(Expression[Position]) Or IsDigit(Expression[Position])) Do Begin
  S := S + UpCase(Expression[Position]);
  Inc(Position);
 End;
 GetIdent := S;
End;

Function ParseExpr : Double; Forward;
Function ParseUnary : Double; Forward;

Function CallFunction(Const Name : String; Var A : Array Of Double;
                      N : Integer) : Double;
Var
 R : Double;
 I : Integer;

 Function Need(Lo, Hi : Integer) : Boolean;
 Begin
  If (N < Lo) Or (N > Hi) Then Begin
   SetError(ERR_ARGS, Name);
   Need := False;
  End
  Else Need := True;
 End;

Begin
 R := 0;
 If Name = 'ABS' Then Begin If Need(1, 1) Then R := Abs(A[0]) End
 Else If Name = 'SQRT' Then Begin
  If Need(1, 1) Then
   If A[0] < 0 Then SetError(ERR_DOMAIN, 'racine carr'#130'e d''un nombre n'#130'gatif')
               Else R := Sqrt(A[0]);
 End
 Else If Name = 'SQR' Then Begin If Need(1, 1) Then R := SafeMul(A[0], A[0]) End
 Else If Name = 'SIN' Then Begin If Need(1, 1) Then R := Sin(A[0]) End
 Else If Name = 'COS' Then Begin If Need(1, 1) Then R := Cos(A[0]) End
 Else If Name = 'TAN' Then Begin
  If Need(1, 1) Then
   If Abs(Cos(A[0])) < 1.0E-300 Then SetError(ERR_DOMAIN, 'TAN : angle droit')
                                Else R := Chk(Sin(A[0]) / Cos(A[0]));
 End
 Else If Name = 'ASIN' Then Begin If Need(1, 1) Then R := ArcSinR(A[0]) End
 Else If Name = 'ACOS' Then Begin If Need(1, 1) Then R := ArcCosR(A[0]) End
 Else If (Name = 'ATAN') Or (Name = 'ATN') Then Begin
  If Need(1, 2) Then
   If N = 1 Then R := ArcTan(A[0]) Else R := ArcTan2R(A[0], A[1]);
 End
 Else If Name = 'ATAN2' Then Begin If Need(2, 2) Then R := ArcTan2R(A[0], A[1]) End
 Else If Name = 'SINH' Then Begin
  If Need(1, 1) Then R := (SafeExp(A[0]) - SafeExp(-A[0])) / 2;
 End
 Else If Name = 'COSH' Then Begin
  If Need(1, 1) Then R := (SafeExp(A[0]) + SafeExp(-A[0])) / 2;
 End
 Else If Name = 'TANH' Then Begin
  If Need(1, 1) Then
   If A[0] > 20 Then R := 1 Else If A[0] < -20 Then R := -1
   Else R := (Exp(2 * A[0]) - 1) / (Exp(2 * A[0]) + 1);
 End
 Else If Name = 'EXP' Then Begin If Need(1, 1) Then R := SafeExp(A[0]) End
 Else If Name = 'LN' Then Begin If Need(1, 1) Then R := SafeLn(A[0]) End
 Else If Name = 'LOG' Then Begin
  If Need(1, 2) Then
   If N = 1 Then R := SafeLn(A[0]) / Ln(10)
   Else Begin
    { LOG(x;base), comme dans les tableurs }
    If (A[1] <= 0) Or (A[1] = 1) Then SetError(ERR_DOMAIN, 'LOG : base invalide')
    Else R := SafeLn(A[0]) / Ln(A[1]);
   End;
 End
 Else If Name = 'LOG2' Then Begin If Need(1, 1) Then R := SafeLn(A[0]) / Ln(2) End
 Else If Name = 'LOGN' Then Begin
  If Need(2, 2) Then
   If (A[0] <= 0) Or (A[0] = 1) Then SetError(ERR_DOMAIN, 'LOGN : base invalide')
   Else R := SafeLn(A[1]) / Ln(A[0]);
 End
 Else If Name = 'POW' Then Begin If Need(2, 2) Then R := RPower(A[0], A[1]) End
 Else If Name = 'ROOT' Then Begin
  If Need(2, 2) Then Begin
   If A[0] = 0 Then SetError(ERR_DOMAIN, 'ROOT : racine d''ordre 0')
   Else If (A[1] < 0) And (A[0] = RInt(A[0])) And Odd(Trunc(Abs(A[0]))) Then
    R := -RPower(-A[1], 1 / A[0])
   Else R := RPower(A[1], 1 / A[0]);
  End;
 End
 Else If (Name = 'INT') Or (Name = 'TRUNC') Then Begin If Need(1, 1) Then R := RInt(A[0]) End
 Else If Name = 'FRAC' Then Begin If Need(1, 1) Then R := A[0] - RInt(A[0]) End
 Else If Name = 'FLOOR' Then Begin If Need(1, 1) Then R := RFloor(A[0]) End
 Else If Name = 'CEIL' Then Begin If Need(1, 1) Then R := RCeil(A[0]) End
 Else If Name = 'ROUND' Then Begin
  If Need(1, 2) Then Begin
   If N = 1 Then I := 0 Else I := Trunc(A[1]);
   If (I > 15) Or (I < -15) Then R := A[0]
   Else If A[0] >= 0 Then R := RFloor(A[0] * Pow10(I) + 0.5) / Pow10(I)
   Else R := -RFloor(-A[0] * Pow10(I) + 0.5) / Pow10(I);
  End;
 End
 Else If Name = 'SIGN' Then Begin
  If Need(1, 1) Then
   If A[0] > 0 Then R := 1 Else If A[0] < 0 Then R := -1 Else R := 0;
 End
 Else If (Name = 'MIN') Or (Name = 'MAX') Or (Name = 'SUM') Or (Name = 'AVG') Then Begin
  If Need(1, MaxArgs) Then Begin
   R := A[0];
   For I := 1 To N - 1 Do
    If Name = 'MIN' Then Begin If A[I] < R Then R := A[I] End
    Else If Name = 'MAX' Then Begin If A[I] > R Then R := A[I] End
    Else R := Chk(R + A[I]);
   If Name = 'AVG' Then R := R / N;
  End;
 End
 Else If Name = 'DEG' Then Begin If Need(1, 1) Then R := Chk(A[0] * 180 / Pi) End
 Else If Name = 'RAD' Then Begin If Need(1, 1) Then R := A[0] * Pi / 180 End
 Else If Name = 'FACT' Then Begin
  If Need(1, 1) Then Begin
   If (A[0] < 0) Or (A[0] <> RInt(A[0])) Then
    SetError(ERR_DOMAIN, 'FACT : entier positif attendu')
   Else If A[0] > 170 Then SetError(ERR_OVERFLOW, '')
   Else Begin
    R := 1;
    For I := 2 To Trunc(A[0]) Do R := R * I;
   End;
  End;
 End
 Else If Name = 'MOD' Then Begin If Need(2, 2) Then R := RMod(A[0], A[1]) End
 Else If Name = 'HYPOT' Then Begin
  If Need(2, 2) Then R := Chk(Sqrt(SafeMul(A[0], A[0]) + SafeMul(A[1], A[1])));
 End
 Else If (Name = 'PI') And (N = 0) Then R := Pi
 Else If (Name = 'E') And (N = 0) Then R := Exp(1)
 Else SetError(ERR_FUNC, Name);
 If ErrorCode <> 0 Then R := 0;
 CallFunction := R;
End;

Function ParsePrimary : Double;
Var
 C : Char;
 Name : String;
 Args : Array[0..MaxArgs - 1] Of Double;
 N : Integer;
 V : Double;
Begin
 ParsePrimary := 0;
 If ErrorCode <> 0 Then Exit;
 C := Peek;
 If IsDigit(C) Or ((C = '.') And (Position < Length(Expression)) And
    IsDigit(Expression[Position + 1])) Then
  ParsePrimary := GetNumber
 Else If C = '(' Then Begin
  Inc(Position);
  V := ParseExpr;
  If ErrorCode <> 0 Then Exit;
  If Peek <> ')' Then Begin SetError(ERR_PAREN, ''); Exit; End;
  Inc(Position);
  ParsePrimary := V;
 End
 Else If IsLetter(C) Then Begin
  Name := GetIdent;
  If Peek = '(' Then Begin
   Inc(Position);
   N := 0;
   If Peek = ')' Then Inc(Position)
   Else Begin
    Repeat
     V := ParseExpr;
     If ErrorCode <> 0 Then Exit;
     If N >= MaxArgs Then Begin SetError(ERR_ARGS, Name); Exit; End;
     Args[N] := V;
     Inc(N);
     C := Peek;
     If (C = ';') Or (C = ',') Then Inc(Position)
     Else If C = ')' Then Begin Inc(Position); Break; End
     Else Begin SetError(ERR_PAREN, ''); Exit; End;
    Until False;
   End;
   ParsePrimary := CallFunction(Name, Args, N);
  End
  Else If Name = 'PI' Then ParsePrimary := Pi
  Else If Name = 'E' Then ParsePrimary := Exp(1)
  Else If Name = 'ANS' Then ParsePrimary := Ans
  Else SetError(ERR_FUNC, Name);
 End
 Else If C = ')' Then SetError(ERR_PAREN, '')
 Else If C = #0 Then SetError(ERR_SYNTAX, 'expression incompl'#138'te')
 Else SetError(ERR_SYNTAX, 'caract'#138're inattendu : ' + C);
End;

{ puissance : primaire [** unaire] (associatif a droite) }
Function ParsePower : Double;
Var
 V, W : Double;
Begin
 V := ParsePrimary;
 If (ErrorCode = 0) And (Peek = '*') And (Position < Length(Expression)) And
    (Expression[Position + 1] = '*') Then Begin
  Inc(Position, 2);
  W := ParseUnary;
  If ErrorCode = 0 Then V := RPower(V, W);
 End;
 ParsePower := V;
End;

Function ParseUnary : Double;
Var
 C : Char;
Begin
 C := Peek;
 If C = '-' Then Begin Inc(Position); ParseUnary := -ParseUnary; End
 Else If C = '+' Then Begin Inc(Position); ParseUnary := ParseUnary; End
 Else ParseUnary := ParsePower;
End;

{ niveau 4 : decalages (accolades ouvrante et fermante) }
Function ParseShift : Double;
Var
 V, W : Double;
 C : Char;
 A : Int64;
 N : Int64;
Begin
 V := ParseUnary;
 While ErrorCode = 0 Do Begin
  C := Peek;
  If Not (C In ['{', '}']) Then Break;
  Inc(Position);
  W := ParseUnary;
  If ErrorCode <> 0 Then Break;
  A := ToInt(V);
  N := ToInt(W);
  If ErrorCode <> 0 Then Break;
  If (N < 0) Or (N > 63) Then Begin
   SetError(ERR_DOMAIN, 'd'#130'calage hors de 0..63');
   Break;
  End;
  If C = '{' Then V := A Shl N Else V := A Shr N;
 End;
 ParseShift := V;
End;

{ niveau 3 : & : ^ }
Function ParseBits : Double;
Var
 V, W : Double;
 C : Char;
 A, B : Int64;
Begin
 V := ParseShift;
 While ErrorCode = 0 Do Begin
  C := Peek;
  If Not (C In ['&', ':', '^']) Then Break;
  Inc(Position);
  W := ParseShift;
  If ErrorCode <> 0 Then Break;
  A := ToInt(V);
  B := ToInt(W);
  If ErrorCode <> 0 Then Break;
  Case C Of
   '&' : V := A And B;
   ':' : V := A Or B;
   '^' : V := A Xor B;
  End;
 End;
 ParseBits := V;
End;

{ niveau 2 : * / % }
Function ParseTerm : Double;
Var
 V, W : Double;
 C : Char;
Begin
 V := ParseBits;
 While ErrorCode = 0 Do Begin
  C := Peek;
  If Not (C In ['*', '/', '%']) Then Break;
  If (C = '*') And (Position < Length(Expression)) And
     (Expression[Position + 1] = '*') Then Break; { ** : puissance }
  Inc(Position);
  W := ParseBits;
  If ErrorCode <> 0 Then Break;
  Case C Of
   '*' : V := SafeMul(V, W);
   '/' : V := SafeDiv(V, W);
   '%' : V := RMod(V, W);
  End;
 End;
 ParseTerm := V;
End;

{ niveau 1 : + - }
Function ParseExpr : Double;
Var
 V, W : Double;
 C : Char;
Begin
 V := ParseTerm;
 While ErrorCode = 0 Do Begin
  C := Peek;
  If Not (C In ['+', '-']) Then Break;
  Inc(Position);
  W := ParseTerm;
  If ErrorCode <> 0 Then Break;
  If C = '+' Then V := Chk(V + W) Else V := Chk(V - W);
 End;
 ParseExpr := V;
End;

Function Evaluate(Const S : String) : Double;
Var
 V : Double;
Begin
 Expression := S;
 Position := 1;
 ErrorCode := 0;
 ErrorInfo := '';
 V := ParseExpr;
 If ErrorCode = 0 Then Begin
  If Peek = ')' Then SetError(ERR_PAREN, '')
  Else If Peek <> #0 Then
   SetError(ERR_SYNTAX, 'caract'#138're inattendu : ' + Peek);
 End;
 If ErrorCode <> 0 Then V := 0;
 Evaluate := V;
End;

Procedure ShowError;
Begin
 Case ErrorCode Of
  ERR_SYNTAX : Write('Erreur : expression invalide');
  ERR_DIVZERO : Write('Erreur : division par z'#130'ro');
  ERR_FUNC : Write('Erreur : fonction ou constante non reconnue');
  ERR_PAREN : Write('Erreur : parenth'#138'ses non '#130'quilibr'#130'es');
  ERR_DOMAIN : Write('Erreur : argument hors du domaine');
  ERR_OVERFLOW : Write('Erreur : d'#130'passement de capacit'#130);
  ERR_ARGS : Write('Erreur : mauvais nombre d''arguments');
  Else Write('Erreur inconnue');
 End;
 If ErrorInfo <> '' Then Write(' (', ErrorInfo, ')');
 WriteLn;
End;

Procedure ShowHelp;
Begin
 WriteLn('ACALC - Cette commande permet de lancer la calculatrice arithm'#130'tique');
 WriteLn;
 WriteLn('Syntaxe : ACALC [/T:format] expression');
 WriteLn('          ACALC [/T:format]          (une expression par ligne)');
 WriteLn;
 WriteLn('  /T:format    Format de sortie : D (d'#130'cimal), B, O, X (H), A (tous)');
 WriteLn('  expression   Expression math'#130'matique (nombres entiers ou r'#130'els)');
 WriteLn('  /?           Affiche cette aide');
 WriteLn;
 WriteLn('Nombres   : 12  3.75  .5  1.5E-3  0x1F  0b101  0o17  0FFH  101B  17O');
 WriteLn('Op'#130'rateurs : + - * / %(reste)  &(ET) :(OU) ^(OU excl.)  {(<<) }(>>)');
 WriteLn('            **(puissance)  -x  ( )');
 WriteLn('Constantes : PI  E  ANS');
 WriteLn('Fonctions : ABS SQRT SQR SIN COS TAN ASIN ACOS ATAN ATAN2 SINH COSH');
 WriteLn('            TANH EXP LN LOG LOG2 LOGN POW ROOT INT FRAC ROUND CEIL');
 WriteLn('            FLOOR SIGN MIN MAX SUM AVG DEG RAD FACT MOD HYPOT');
 WriteLn('            (arguments s'#130'par'#130's par ; ou ,  angles en radians)');
 WriteLn;
 WriteLn('Exemples : ACALC 2.5*4+1        ACALC SQRT(2)       ACALC /T:X 255.75');
 WriteLn('           ACALC "12&10"        (& entre guillemets dans CMD.EXE)');
End;

BEGIN
 If (ParamStr(1) = '/?') Or (ParamStr(1) = '--help') Or (ParamStr(1) = '-h') Or
    (ParamStr(1) = '/h') Or (ParamStr(1) = '/H') Then Begin
  ShowHelp;
  Halt;
 End;
 OutputFormat := 'D';
 Expression := '';
 Line := '';
 Ans := 0;
 WantFmt := False;
 { Analyse la ligne de commande }
 For I := 1 To ParamCount Do Begin
  CurrParam := ParamStr(I);
  If WantFmt Then Begin
   { /T X : le format dans le parametre suivant }
   If CurrParam <> '' Then OutputFormat := UpCase(CurrParam[1]);
   WantFmt := False;
  End
  Else If (Length(CurrParam) >= 2) And (CurrParam[1] = '/') And
     (UpCase(CurrParam[2]) = 'T') Then Begin
   If (Length(CurrParam) >= 4) And (CurrParam[3] = ':') Then
    OutputFormat := UpCase(CurrParam[4])
   Else If Length(CurrParam) >= 3 Then OutputFormat := UpCase(CurrParam[3])
   Else WantFmt := True;
  End
  Else Line := Line + CurrParam;
 End;
 If Not (OutputFormat In ['D', 'B', 'O', 'X', 'H', 'A']) Then Begin
  WriteLn('Erreur : format de sortie inconnu (D, B, O, X ou A)');
  Halt(1);
 End;
 If Line <> '' Then Begin
  R := Evaluate(Line);
  If ErrorCode <> 0 Then Begin
   ShowError;
   Halt(1);
  End;
  DisplayResult(R);
  Halt(0);
 End;
 { mode interactif : une expression par ligne }
 Done := False;
 Repeat
  Write('ACALC> ');
  If Eof(Input) Then Begin WriteLn; Break; End;
  ReadLn(Line);
  While (Line <> '') And (Line[Length(Line)] In [#13, ' ', #9]) Do
   Delete(Line, Length(Line), 1);
  While (Line <> '') And (Line[1] In [' ', #9]) Do Delete(Line, 1, 1);
  If (Line = '') Or (StrToUpper(Line) = 'QUIT') Or (StrToUpper(Line) = 'EXIT') Then
   Done := True
  Else Begin
   R := Evaluate(Line);
   If ErrorCode <> 0 Then ShowError
   Else Begin
    Ans := R;
    DisplayResult(R);
   End;
  End;
 Until Done;
END.
