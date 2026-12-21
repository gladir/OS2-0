(* ISOIO.MOD : bibliotheque ISO de Modula-2 (STextIO, SWholeIO,
   SRealIO, Strings, WholeStr, SysClock) et module local avec EXPORT. *)

MODULE IsoIO;

IMPORT STextIO, SWholeIO, SRealIO, Strings, WholeStr, SysClock;

VAR
  phrase, mot : ARRAY [0..79] OF CHAR;
  trouve : BOOLEAN;
  pos : CARDINAL;
  n : INTEGER;
  res : WholeStr.ConvResults;
  maintenant : SysClock.DateTime;

MODULE Compteur;                  (* module local : etat cache *)
  EXPORT Suivant;
  VAR n : CARDINAL;
  PROCEDURE Suivant() : CARDINAL;
  BEGIN
    INC(n);
    RETURN n
  END Suivant;
BEGIN
  n := 0
END Compteur;

PROCEDURE Titre(t : ARRAY OF CHAR);
BEGIN
  SWholeIO.WriteCard(Suivant(), 0);
  STextIO.WriteString(". "); STextIO.WriteString(t); STextIO.WriteLn
END Titre;

BEGIN
  Titre("Chaines");
  Strings.Assign("Modula-2 sur OS2-Zero", phrase);
  Strings.FindNext("OS2", phrase, 0, trouve, pos);
  IF trouve THEN
    STextIO.WriteString("   'OS2' trouve a la position "); SWholeIO.WriteCard(pos, 0); STextIO.WriteLn
  END;
  Strings.Extract(phrase, 0, 8, mot);
  Strings.Capitalize(mot);
  STextIO.WriteString("   Premier mot : "); STextIO.WriteString(mot);
  STextIO.WriteString(" (longueur "); SWholeIO.WriteCard(Strings.Length(mot), 0);
  STextIO.WriteString(")"); STextIO.WriteLn;
  Strings.Insert(" (ISO)", 8, phrase);
  STextIO.WriteString("   "); STextIO.WriteString(phrase); STextIO.WriteLn;

  Titre("Conversions");
  WholeStr.StrToInt("  -1234", n, res);
  IF res = WholeStr.strAllRight THEN
    STextIO.WriteString("   StrToInt : "); SWholeIO.WriteInt(n * 2, 0); STextIO.WriteLn
  END;
  STextIO.WriteString("   WriteFloat : "); SRealIO.WriteFloat(6.02214E23, 6, 0); STextIO.WriteLn;
  STextIO.WriteString("   WriteFixed : "); SRealIO.WriteFixed(3.14159, 3, 0); STextIO.WriteLn;
  STextIO.WriteString("   WriteEng   : "); SRealIO.WriteEng(12345.6, 4, 0); STextIO.WriteLn;

  Titre("Horloge");
  SysClock.GetClock(maintenant);
  WITH maintenant DO
    STextIO.WriteString("   ");
    SWholeIO.WriteCard(day, 0); STextIO.WriteChar("/");
    SWholeIO.WriteCard(month, 0); STextIO.WriteChar("/");
    SWholeIO.WriteCard(year, 0); STextIO.WriteString("  ");
    SWholeIO.WriteCard(hour, 0); STextIO.WriteChar(":");
    IF minute < 10 THEN STextIO.WriteChar("0") END;
    SWholeIO.WriteCard(minute, 0)
  END;
  STextIO.WriteLn
END IsoIO.
