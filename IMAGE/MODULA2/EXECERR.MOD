(* EXECERR.MOD : erreurs detectees a l'execution. Le programme se compile
   sans erreur, mais l'indice 11 sort du tableau : le programme s'arrete
   avec le message, le nom du fichier source et la ligne. Compiler avec
   /NOCHECKS supprime ces controles. *)

MODULE ExecErr;

FROM InOut IMPORT WriteString, WriteLn, WriteInt;

VAR
  t : ARRAY [1..10] OF INTEGER;
  i : INTEGER;

BEGIN
  FOR i := 1 TO 11 DO
    WriteString("t["); WriteInt(i, 0); WriteString("] := "); WriteInt(i * i, 0); WriteLn;
    t[i] := i * i
  END
END ExecErr.
