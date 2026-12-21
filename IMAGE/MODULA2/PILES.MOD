(* PILES.MOD : module d'implementation de Piles (liste chainee).
   Il est compile automatiquement avec le programme qui l'importe. *)

IMPLEMENTATION MODULE Piles;

FROM Storage IMPORT ALLOCATE, DEALLOCATE;

TYPE
  Lien = POINTER TO Element;
  Element = RECORD
    valeur  : INTEGER;
    suivant : Lien
  END;
  Pile = POINTER TO Tete;                 (* realisation du type opaque *)
  Tete = RECORD
    haut   : Lien;
    taille : CARDINAL
  END;

PROCEDURE Creer() : Pile;
VAR p : Pile;
BEGIN
  NEW(p);
  p^.haut := NIL;
  p^.taille := 0;
  RETURN p
END Creer;

PROCEDURE Detruire(VAR p : Pile);
VAR e : Lien;
BEGIN
  WHILE p^.haut # NIL DO
    e := p^.haut;
    p^.haut := e^.suivant;
    DISPOSE(e)
  END;
  DISPOSE(p)
END Detruire;

PROCEDURE Empiler(p : Pile; x : INTEGER);
VAR e : Lien;
BEGIN
  NEW(e);
  e^.valeur := x;
  e^.suivant := p^.haut;
  p^.haut := e;
  INC(p^.taille);
  Erreur := FALSE
END Empiler;

PROCEDURE Depiler(p : Pile) : INTEGER;
VAR e : Lien; x : INTEGER;
BEGIN
  IF p^.haut = NIL THEN Erreur := TRUE; RETURN 0 END;
  e := p^.haut;
  x := e^.valeur;
  p^.haut := e^.suivant;
  DISPOSE(e);
  DEC(p^.taille);
  Erreur := FALSE;
  RETURN x
END Depiler;

PROCEDURE Sommet(p : Pile) : INTEGER;
BEGIN
  IF p^.haut = NIL THEN Erreur := TRUE; RETURN 0 END;
  Erreur := FALSE;
  RETURN p^.haut^.valeur
END Sommet;

PROCEDURE Vide(p : Pile) : BOOLEAN;
BEGIN
  RETURN p^.haut = NIL
END Vide;

PROCEDURE Hauteur(p : Pile) : CARDINAL;
BEGIN
  RETURN p^.taille
END Hauteur;

BEGIN
  Erreur := FALSE
END Piles.
