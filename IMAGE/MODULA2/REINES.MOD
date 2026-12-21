(* REINES.MOD : le probleme des huit reines (N. Wirth), par retour
   arriere recursif. Affiche la premiere solution et le nombre total. *)

MODULE Reines;

FROM InOut IMPORT WriteString, WriteLn, WriteCard, Write;

CONST
  N = 8;

VAR
  colonne : ARRAY [1..N] OF CARDINAL;
  ligneLibre : ARRAY [1..N] OF BOOLEAN;
  diagMontante : ARRAY [2..2 * N] OF BOOLEAN;
  diagDescendante : ARRAY [1 - N..N - 1] OF BOOLEAN;
  solutions : CARDINAL;
  i : INTEGER;

PROCEDURE Afficher;
VAR l, c : CARDINAL;
BEGIN
  FOR l := 1 TO N DO
    FOR c := 1 TO N DO
      IF colonne[c] = l THEN Write("D") ELSE Write(".") END;
      Write(" ")
    END;
    WriteLn
  END
END Afficher;

PROCEDURE Essayer(c : INTEGER);
VAR l : INTEGER;
BEGIN
  FOR l := 1 TO N DO
    IF ligneLibre[l] AND diagMontante[l + c] AND diagDescendante[l - c] THEN
      colonne[c] := l;
      ligneLibre[l] := FALSE; diagMontante[l + c] := FALSE; diagDescendante[l - c] := FALSE;
      IF c < N THEN
        Essayer(c + 1)
      ELSE
        INC(solutions);
        IF solutions = 1 THEN Afficher END
      END;
      ligneLibre[l] := TRUE; diagMontante[l + c] := TRUE; diagDescendante[l - c] := TRUE
    END
  END
END Essayer;

BEGIN
  FOR i := 1 TO N DO ligneLibre[i] := TRUE END;
  FOR i := 2 TO 2 * N DO diagMontante[i] := TRUE END;
  FOR i := 1 - N TO N - 1 DO diagDescendante[i] := TRUE END;
  solutions := 0;
  Essayer(1);
  WriteString("Nombre de solutions :"); WriteCard(solutions, 4); WriteLn
END Reines.
