(* ERREURS.MOD : programme qui contient volontairement des erreurs,
   pour voir les messages de MODULA2C (fichier(ligne,colonne): erreur: ...)
   et le saut a la ligne fautive dans Modula-2 Developer. *)

MODULE Erreurs;

FROM InOut IMPORT WriteString, WriteLn, WriteInt;

VAR
  i : INTEGER;
  c : CHAR;
  ok : BOOLEAN;

BEGIN
  i := "texte";                 (* chaine affectee a un entier *)
  c := i;                       (* INTEGER affecte a CHAR *)
  total := 0;                   (* identificateur inconnu *)
  IF i THEN ok := TRUE END;     (* condition qui n'est pas BOOLEAN *)
  WriteInt(i);                  (* il manque la largeur *)
  WriteString("fin"); WriteLn
END Erreurs.
