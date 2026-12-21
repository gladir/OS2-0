(* NPI.MOD : calculatrice en notation polonaise inverse.
   Importe le module Piles (PILES.DEF et PILES.MOD, dans le meme
   repertoire) : MODULA2C les trouve et les compile tout seul.
   Exemple : 3 4 + 5 *  ->  35 *)

MODULE NPI;

FROM InOut IMPORT WriteString, WriteLn, WriteInt;
IMPORT Piles;

PROCEDURE Evaluer(expr : ARRAY OF CHAR);
VAR
  p : Piles.Pile;
  i : CARDINAL;
  n, a, b : INTEGER;
  c : CHAR;
  nombre, erreur : BOOLEAN;
BEGIN
  p := Piles.Creer();
  WriteString(expr); WriteString("  ->  ");
  n := 0; nombre := FALSE; erreur := FALSE;
  FOR i := 0 TO HIGH(expr) DO
    c := expr[i];
    IF (c >= "0") AND (c <= "9") THEN
      n := n * 10 + INTEGER(ORD(c) - ORD("0"));
      nombre := TRUE
    ELSE
      IF nombre THEN Piles.Empiler(p, n); n := 0; nombre := FALSE END;
      IF (c = "+") OR (c = "-") OR (c = "*") OR (c = "/") THEN
        b := Piles.Depiler(p);
        a := Piles.Depiler(p);
        IF Piles.Erreur THEN erreur := TRUE END;
        CASE c OF
          "+" : Piles.Empiler(p, a + b)
        | "-" : Piles.Empiler(p, a - b)
        | "*" : Piles.Empiler(p, a * b)
        | "/" : IF b = 0 THEN Piles.Empiler(p, 0) ELSE Piles.Empiler(p, a DIV b) END
        END
      END
    END
  END;
  IF nombre THEN Piles.Empiler(p, n) END;
  IF erreur OR (Piles.Hauteur(p) # 1) THEN
    WriteString("expression incorrecte")
  ELSE
    WriteInt(Piles.Sommet(p), 0)
  END;
  WriteLn;
  Piles.Detruire(p)
END Evaluer;

BEGIN
  Evaluer("3 4 + 5 *");
  Evaluer("100 7 /");
  Evaluer("2 3 4 * + 10 -");
  Evaluer("1 +")
END NPI.
