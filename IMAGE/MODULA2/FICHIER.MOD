(* FICHIER.MOD : ecriture puis relecture d'un fichier texte avec le
   module FileSystem (Lookup, WriteChar, ReadChar, Close). *)

MODULE Fichier;

IMPORT InOut, FileSystem;
FROM InOut IMPORT WriteInt, Write;
FROM FileSystem IMPORT File, Response, Lookup, Close, Reset, ReadChar, WriteChar, Delete;

CONST
  Nom = "ESSAI.TXT";

VAR
  f : File;
  c : CHAR;
  lignes, car : INTEGER;
  i : INTEGER;

BEGIN
  Lookup(f, Nom, TRUE);
  IF f.res # done THEN
    InOut.WriteString("Impossible de creer le fichier"); InOut.WriteLn
  ELSE
    FOR i := 1 TO 5 DO
      FileSystem.WriteString(f, "Ligne numero ");
      WriteChar(f, CHR(ORD("0") + i));
      FileSystem.WriteLn(f)
    END;
    Reset(f);
    lignes := 0; car := 0;
    LOOP
      ReadChar(f, c);
      IF f.eof THEN EXIT END;
      IF c = 36C THEN INC(lignes); InOut.WriteLn
      ELSE INC(car); Write(c)
      END
    END;
    Close(f);
    InOut.WriteString("Lignes :"); WriteInt(lignes, 3);
    InOut.WriteString(", caracteres :"); WriteInt(car, 4); InOut.WriteLn;
    Delete(f)
  END
END Fichier.
