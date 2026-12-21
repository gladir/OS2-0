(* HANOI.MOD : les tours de Hanoi ; le nombre de disques est lu au
   clavier (ReadCard). Montre la recursion et la lecture avec InOut. *)

MODULE Hanoi;

FROM InOut IMPORT WriteString, WriteLn, WriteCard, Write, ReadCard, Done;

VAR
  n, coups : CARDINAL;

PROCEDURE Deplacer(n : CARDINAL; de, vers, par : CHAR);
BEGIN
  IF n > 0 THEN
    Deplacer(n - 1, de, par, vers);
    INC(coups);
    IF coups <= 15 THEN
      WriteString("Disque"); WriteCard(n, 3);
      WriteString(" : "); Write(de); WriteString(" -> "); Write(vers);
      WriteLn
    END;
    Deplacer(n - 1, par, vers, de)
  END
END Deplacer;

BEGIN
  WriteString("Nombre de disques (1 a 20) ? ");
  ReadCard(n);
  IF NOT Done OR (n < 1) OR (n > 20) THEN n := 4 END;
  coups := 0;
  Deplacer(n, "A", "C", "B");
  IF coups > 15 THEN WriteString("...") ; WriteLn END;
  WriteString("Total :"); WriteCard(coups, 8); WriteString(" deplacements"); WriteLn
END Hanoi.
