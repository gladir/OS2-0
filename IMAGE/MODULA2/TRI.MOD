(* TRI.MOD : tri rapide (quicksort) et tri par insertion sur des
   tableaux ouverts (ARRAY OF INTEGER), avec un generateur pseudo-aleatoire. *)

MODULE Tri;

FROM InOut IMPORT WriteString, WriteLn, WriteInt;

CONST
  N = 16;

VAR
  t, u : ARRAY [1..N] OF INTEGER;
  i : CARDINAL;
  graine : CARDINAL;

PROCEDURE Hasard(max : CARDINAL) : INTEGER;
BEGIN
  graine := (graine * 25173 + 13849) MOD 65536;
  RETURN INTEGER(graine MOD max)
END Hasard;

PROCEDURE Afficher(titre : ARRAY OF CHAR; VAR a : ARRAY OF INTEGER);
VAR k : CARDINAL;
BEGIN
  WriteString(titre);
  FOR k := 0 TO HIGH(a) DO WriteInt(a[k], 4) END;
  WriteLn
END Afficher;

PROCEDURE TriRapide(VAR a : ARRAY OF INTEGER; g, d : INTEGER);
VAR i, j, pivot, x : INTEGER;
BEGIN
  i := g; j := d;
  pivot := a[(g + d) DIV 2];
  REPEAT
    WHILE a[i] < pivot DO INC(i) END;
    WHILE a[j] > pivot DO DEC(j) END;
    IF i <= j THEN
      x := a[i]; a[i] := a[j]; a[j] := x;
      INC(i); DEC(j)
    END
  UNTIL i > j;
  IF g < j THEN TriRapide(a, g, j) END;
  IF i < d THEN TriRapide(a, i, d) END
END TriRapide;

PROCEDURE TriInsertion(VAR a : ARRAY OF INTEGER);
VAR k, j : CARDINAL; x : INTEGER;
BEGIN
  FOR k := 1 TO HIGH(a) DO
    x := a[k];
    j := k;
    WHILE (j > 0) AND (a[j - 1] > x) DO a[j] := a[j - 1]; DEC(j) END;
    a[j] := x
  END
END TriInsertion;

BEGIN
  graine := 2026;
  FOR i := 1 TO N DO t[i] := Hasard(1000); u[i] := t[i] END;
  Afficher("Avant     :", t);
  TriRapide(t, 0, N - 1);
  Afficher("Rapide    :", t);
  TriInsertion(u);
  Afficher("Insertion :", u)
END Tri.
