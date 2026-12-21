(* BONJOUR.MOD : premier programme Modula-2 pour OS2-Zero
   Compiler : MODULA2C BONJOUR.MOD            (OS/2, executable LX)
              MODULA2C /T:WIN BONJOUR.MOD     (Windows, executable PE)
              MODULA2C /T:DOS BONJOUR.MOD     (MS-DOS, executable MZ) *)

MODULE Bonjour;

FROM InOut IMPORT WriteString, WriteLn, WriteInt;

CONST
  Nom = "OS2-Zero";

VAR
  i, total : INTEGER;

BEGIN
  total := 0;
  FOR i := 1 TO 10 DO total := total + i END;
  WriteString("Bonjour, "); WriteString(Nom); WriteString(" !"); WriteLn;
  WriteString("Somme de 1 a 10 :"); WriteInt(total, 4); WriteLn
END Bonjour.
