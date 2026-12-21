(* FIGURES.MOD : articles a variantes, WITH, variables de type
   procedure et fonction qui renvoie un article (extension ISO). *)

MODULE Figures;

FROM InOut IMPORT WriteString, WriteLn, WriteInt;
FROM RealInOut IMPORT WriteFixPt;

TYPE
  Genre = (cercle, rectangle, triangle);
  Point = RECORD x, y : INTEGER END;
  Figure = RECORD
    origine : Point;
    CASE genre : Genre OF
      cercle    : rayon : INTEGER
    | rectangle : largeur, hauteur : INTEGER
    | triangle  : base, haut : INTEGER
    END
  END;
  Mesure = PROCEDURE (Figure) : REAL;

VAR
  f : ARRAY [1..3] OF Figure;
  i : INTEGER;
  m : Mesure;

PROCEDURE Pt(x, y : INTEGER) : Point;
VAR p : Point;
BEGIN
  p.x := x; p.y := y;
  RETURN p
END Pt;

PROCEDURE Aire(f : Figure) : REAL;
BEGIN
  WITH f DO
    CASE genre OF
      cercle    : RETURN 3.14159 * FLOAT(rayon * rayon)
    | rectangle : RETURN FLOAT(largeur * hauteur)
    | triangle  : RETURN FLOAT(base * haut) / 2.0
    END
  END
END Aire;

PROCEDURE Perimetre(f : Figure) : REAL;
BEGIN
  WITH f DO
    CASE genre OF
      cercle    : RETURN 2.0 * 3.14159 * FLOAT(rayon)
    | rectangle : RETURN FLOAT(2 * (largeur + hauteur))
    ELSE RETURN 0.0
    END
  END
END Perimetre;

PROCEDURE Nom(g : Genre);
BEGIN
  CASE g OF
    cercle : WriteString("cercle   ")
  | rectangle : WriteString("rectangle")
  | triangle : WriteString("triangle ")
  END
END Nom;

PROCEDURE Table(titre : ARRAY OF CHAR; m : Mesure);
VAR k : INTEGER;
BEGIN
  WriteString(titre); WriteLn;
  FOR k := 1 TO 3 DO
    WriteString("  "); Nom(f[k].genre);
    WriteString(" en ("); WriteInt(f[k].origine.x, 0); WriteString(",");
    WriteInt(f[k].origine.y, 0); WriteString(") :");
    WriteFixPt(m(f[k]), 10, 2); WriteLn
  END
END Table;

BEGIN
  f[1].genre := cercle; f[1].rayon := 3; f[1].origine := Pt(0, 0);
  f[2].genre := rectangle; f[2].largeur := 4; f[2].hauteur := 5; f[2].origine := Pt(10, 2);
  WITH f[3] DO genre := triangle; base := 6; haut := 3; origine := Pt(-4, 7) END;
  Table("Aires :", Aire);
  m := Perimetre;
  Table("Perimetres :", m)
END Figures.
