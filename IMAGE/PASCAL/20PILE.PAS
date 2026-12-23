{ Pile et file : verifier les parentheses et calculer en notation polonaise

  Exemple 20 de Pascal Developer (C:\PASCAL).

  Une pile (dernier entre, premier sorti) se fait ici avec un tableau
  et un sommet : Empiler et Depiler. Elle sert a verifier que les
  parentheses ( [ { d'une expression sont bien appariees, puis a
  evaluer une expression en notation polonaise inverse (3 4 + 2 *). Une
  file (premier entre, premier sorti) utilise un tableau circulaire. }

Program PileFile;

Const
  Max = 100;

Type
  TPile = Record
    Elem : Array[1..Max] Of Real;
    Sommet : Integer;
  End;

Procedure Empiler(Var P : TPile; V : Real);
Begin
  Inc(P.Sommet);
  P.Elem[P.Sommet] := V;
End;

Function Depiler(Var P : TPile) : Real;
Begin
  Depiler := P.Elem[P.Sommet];
  Dec(P.Sommet);
End;

Function BienParenthesee(S : String) : Boolean;
Var Pile : String; I : Integer; C : Char;
Begin
  BienParenthesee := False;
  Pile := '';
  For I := 1 To Length(S) Do
  Begin
    C := S[I];
    If C In ['(', '[', '{'] Then Pile := Pile + C
    Else If C In [')', ']', '}'] Then
    Begin
      If Pile = '' Then Exit;
      If ((C = ')') And (Pile[Length(Pile)] <> '(')) Or
         ((C = ']') And (Pile[Length(Pile)] <> '[')) Or
         ((C = '}') And (Pile[Length(Pile)] <> '{')) Then Exit;
      Delete(Pile, Length(Pile), 1);
    End;
  End;
  BienParenthesee := Pile = '';
End;

{ notation polonaise inverse : nombres et operateurs separes par des espaces }
Function Polonaise(S : String) : Real;
Var P : TPile; I, Code : Integer; Mot : String; A, B, V : Real;
Begin
  P.Sommet := 0;
  S := S + ' ';
  Mot := '';
  For I := 1 To Length(S) Do
    If S[I] <> ' ' Then Mot := Mot + S[I]
    Else If Mot <> '' Then
    Begin
      If (Length(Mot) = 1) And (Mot[1] In ['+', '-', '*', '/']) Then
      Begin
        B := Depiler(P); A := Depiler(P);
        Case Mot[1] Of
          '+' : Empiler(P, A + B);
          '-' : Empiler(P, A - B);
          '*' : Empiler(P, A * B);
          '/' : Empiler(P, A / B);
        End;
      End
      Else
      Begin
        Val(Mot, V, Code);
        Empiler(P, V);
      End;
      Mot := '';
    End;
  Polonaise := Depiler(P);
End;

Const
  Expr : Array[1..4] Of String[30] = ('(a + b) * [c - {d / e}]', '((x + y)', '[(z])', '{[()()]}');
  NbFile = 5;

Var
  I, Tete, Queue, Nb : Integer;
  F : Array[0..NbFile - 1] Of String[10];

Procedure Enfiler(S : String);
Begin
  F[Queue] := S;
  Queue := (Queue + 1) Mod NbFile;
  Inc(Nb);
End;

Function Defiler : String;
Begin
  Defiler := F[Tete];
  Tete := (Tete + 1) Mod NbFile;
  Dec(Nb);
End;

Begin
  For I := 1 To 4 Do
    WriteLn(Expr[I]:25, ' : ', BienParenthesee(Expr[I]));
  WriteLn;
  WriteLn('3 4 + 2 *          = ', Polonaise('3 4 + 2 *'):0:2);
  WriteLn('5 1 2 + 4 * + 3 -  = ', Polonaise('5 1 2 + 4 * + 3 -'):0:2);
  WriteLn('2 3 4 * 5 / +      = ', Polonaise('2 3 4 * 5 / +'):0:2);
  WriteLn;
  Tete := 0; Queue := 0; Nb := 0;
  Enfiler('Anne'); Enfiler('Paul'); Enfiler('Lucie');
  WriteLn('Servi : ', Defiler);
  Enfiler('Marc');
  While Nb > 0 Do WriteLn('Servi : ', Defiler);
End.
