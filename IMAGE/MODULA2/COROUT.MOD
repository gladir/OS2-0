(* COROUT.MOD : coroutines de Modula-2 (SYSTEM.NEWPROCESS et TRANSFER).
   Un producteur fabrique des nombres, un consommateur les additionne ;
   chacun passe la main a l'autre par TRANSFER. *)

MODULE Corout;

FROM SYSTEM IMPORT ADDRESS, ADR, NEWPROCESS, TRANSFER;
FROM InOut IMPORT WriteString, WriteLn, WriteInt;

CONST
  Taille = 8192;

VAR
  principal, prod, cons : ADDRESS;
  pileProd, pileCons : ARRAY [1..Taille] OF CHAR;
  valeur, somme, recus : INTEGER;
  fini : BOOLEAN;

PROCEDURE Producteur;
VAR i : INTEGER;
BEGIN
  FOR i := 1 TO 10 DO
    valeur := i * i;
    WriteString("produit"); WriteInt(valeur, 5);
    TRANSFER(prod, cons)
  END;
  fini := TRUE;
  TRANSFER(prod, cons)
END Producteur;

PROCEDURE Consommateur;
BEGIN
  LOOP
    IF fini THEN TRANSFER(cons, principal) END;
    somme := somme + valeur;
    INC(recus);
    WriteString("   recu, somme ="); WriteInt(somme, 5); WriteLn;
    TRANSFER(cons, prod)
  END
END Consommateur;

BEGIN
  somme := 0; recus := 0; fini := FALSE;
  NEWPROCESS(Producteur, ADR(pileProd), SIZE(pileProd), prod);
  NEWPROCESS(Consommateur, ADR(pileCons), SIZE(pileCons), cons);
  TRANSFER(principal, prod);
  WriteString("Valeurs recues :"); WriteInt(recus, 3);
  WriteString(", somme des carres :"); WriteInt(somme, 5); WriteLn
END Corout.
