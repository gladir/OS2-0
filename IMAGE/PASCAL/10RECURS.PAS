{ Recursivite : factorielle, puissance, chiffres et palindromes

  Exemple 10 de Pascal Developer (C:\PASCAL).

  Une fonction recursive s'appelle elle-meme sur un probleme plus petit
  et s'arrete sur un cas de base. Factorielle(N) = N x Factorielle(N-1),
  avec Factorielle(0) = 1. Chaque appel a ses propres variables locales
  (sur la pile). }

Program Recursivite;

Function Factorielle(N : Integer) : Int64;
Begin
  If N <= 1 Then Factorielle := 1
  Else Factorielle := N * Factorielle(N - 1);
End;

{ puissance rapide : X^N = (X^(N/2))^2 }
Function Puissance(X : Int64; N : Integer) : Int64;
Var P : Int64;
Begin
  If N = 0 Then Puissance := 1
  Else
  Begin
    P := Puissance(X, N Div 2);
    If Odd(N) Then Puissance := P * P * X Else Puissance := P * P;
  End;
End;

Function SommeChiffres(N : LongInt) : LongInt;
Begin
  If N < 10 Then SommeChiffres := N
  Else SommeChiffres := N Mod 10 + SommeChiffres(N Div 10);
End;

Function Inverse(S : String) : String;
Begin
  If Length(S) <= 1 Then Inverse := S
  Else Inverse := Inverse(Copy(S, 2, Length(S) - 1)) + S[1];
End;

Procedure Compte(N : Integer);
Begin
  If N = 0 Then
    WriteLn('Partez !')
  Else
  Begin
    Write(N, '... ');
    Compte(N - 1);
  End;
End;

Var
  I : Integer;
  Mot, Envers : String;
  Palindrome : Boolean;

Begin
  For I := 0 To 20 Do
    WriteLn(I:2, '! = ', Factorielle(I));
  WriteLn('2^40 = ', Puissance(2, 40), '   3^20 = ', Puissance(3, 20));
  WriteLn('Somme des chiffres de 987654321 = ', SommeChiffres(987654321));
  Mot := 'kayak';
  Envers := Inverse(Mot);
  Palindrome := Envers = Mot;
  WriteLn(Mot, ' '#133' l''envers : ', Envers, ' (palindrome : ', Palindrome, ')');
  Mot := 'Pascal';
  Envers := Inverse(Mot);
  Palindrome := Envers = Mot;
  WriteLn(Mot, ' '#133' l''envers : ', Envers, ' (palindrome : ', Palindrome, ')');
  Compte(5);
End.
