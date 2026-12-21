(* ENSEMBLE.MOD : les ensembles de Modula-2.
   - ensembles d'une enumeration (SET OF Jour), INCL, EXCL, IN ;
   - BITSET et operations + - * / ;
   - grand ensemble (SET OF [0..255]) : crible d'Eratosthene. *)

MODULE Ensemble;

FROM InOut IMPORT WriteString, WriteLn, WriteInt, WriteCard;

TYPE
  Jour = (lundi, mardi, mercredi, jeudi, vendredi, samedi, dimanche);
  Jours = SET OF Jour;
  Nombres = SET OF [0..255];

CONST
  Semaine = Jours{lundi .. vendredi};

VAR
  travail, conge : Jours;
  j : Jour;
  premiers : Nombres;
  i, k, n : CARDINAL;
  a, b : BITSET;

PROCEDURE NomJour(j : Jour);
BEGIN
  CASE j OF
    lundi : WriteString("lundi")
  | mardi : WriteString("mardi")
  | mercredi : WriteString("mercredi")
  | jeudi : WriteString("jeudi")
  | vendredi : WriteString("vendredi")
  | samedi : WriteString("samedi")
  | dimanche : WriteString("dimanche")
  END
END NomJour;

PROCEDURE Bits(s : BITSET);
VAR b : CARDINAL;
BEGIN
  WriteString("{");
  FOR b := 0 TO 31 DO IF b IN s THEN WriteCard(b, 3) END END;
  WriteString(" }"); WriteLn
END Bits;

BEGIN
  travail := Semaine;
  EXCL(travail, mercredi);
  INCL(travail, samedi);
  conge := Jours{lundi .. dimanche} - travail;
  WriteString("Jours de conge :");
  FOR j := lundi TO dimanche DO
    IF j IN conge THEN WriteString(" "); NomJour(j) END
  END;
  WriteLn;

  a := {1, 3, 5, 7}; b := {3 .. 6};
  WriteString("a + b = "); Bits(a + b);
  WriteString("a * b = "); Bits(a * b);
  WriteString("a - b = "); Bits(a - b);
  WriteString("a / b = "); Bits(a / b);

  premiers := Nombres{2 .. 255};
  FOR i := 2 TO 15 DO
    IF i IN premiers THEN
      k := i * i;
      WHILE k <= 255 DO EXCL(premiers, k); k := k + i END
    END
  END;
  WriteString("Nombres premiers < 256 :"); WriteLn;
  n := 0;
  FOR i := 0 TO 255 DO
    IF i IN premiers THEN
      WriteCard(i, 4); INC(n);
      IF n MOD 15 = 0 THEN WriteLn END
    END
  END;
  WriteLn;
  WriteString("Total :"); WriteCard(n, 4); WriteLn
END Ensemble.
