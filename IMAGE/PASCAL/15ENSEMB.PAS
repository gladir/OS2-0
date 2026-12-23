{ Ensembles (Set Of) : appartenance, union, intersection, difference

  Exemple 15 de Pascal Developer (C:\PASCAL).

  Un ensemble contient au plus 256 valeurs d'un type ordinal (Char,
  Byte, enumeration). In teste l'appartenance ; + est l'union, *
  l'intersection, - la difference ; Include et Exclude ajoutent ou
  retirent un element. [] est l'ensemble vide. }

Program Ensembles;

Type
  TChiffres = Set Of 0..31;

Var
  Voyelles, Lettres, Vues : Set Of Char;
  Pairs, Multiples3, E : TChiffres;
  Phrase : String;
  I : Integer;
  C : Char;

Procedure Montrer(Titre : String; S : TChiffres);
Var I : Integer;
Begin
  Write(Titre, ' : [');
  For I := 0 To 31 Do
    If I In S Then Write(' ', I);
  WriteLn(' ]');
End;

Begin
  Voyelles := ['A', 'E', 'I', 'O', 'U', 'Y'];
  Lettres := ['A'..'Z'];
  Phrase := 'LE PASCAL A ETE CREE PAR NIKLAUS WIRTH EN 1970';
  Vues := [];
  For I := 1 To Length(Phrase) Do
    If Phrase[I] In Lettres Then Vues := Vues + [Phrase[I]];
  WriteLn(Phrase);
  Write('Lettres utilis'#130'es : ');
  For C := 'A' To 'Z' Do If C In Vues Then Write(C);
  WriteLn;
  Write('Voyelles absentes  : ');
  For C := 'A' To 'Z' Do If C In Voyelles - Vues Then Write(C);
  WriteLn;
  Write('Consonnes absentes : ');
  For C := 'A' To 'Z' Do If C In Lettres - Voyelles - Vues Then Write(C);
  WriteLn;
  WriteLn;
  Pairs := []; Multiples3 := [];
  For I := 0 To 31 Do
  Begin
    If I Mod 2 = 0 Then Include(Pairs, I);
    If I Mod 3 = 0 Then Multiples3 := Multiples3 + [I];
  End;
  Montrer('Pairs          ', Pairs);
  Montrer('Multiples de 3 ', Multiples3);
  Montrer('Union      +   ', Pairs + Multiples3);
  Montrer('Intersection * ', Pairs * Multiples3);
  E := Pairs - Multiples3;
  Exclude(E, 2);
  Montrer('Diff'#130'rence - sans 2', E);
  WriteLn('[1, 2] <= [1, 2, 3] : ', [1, 2] <= [1, 2, 3]);
End.
