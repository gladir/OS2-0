(* REELS.MOD : nombres reels avec RealInOut et MathLib0 (PIM) et
   LongMath (ISO) : table de sinus, cosinus et racines, calcul de pi. *)

MODULE Reels;

FROM InOut IMPORT WriteString, WriteLn, WriteInt;
FROM RealInOut IMPORT WriteFixPt, WriteReal, WriteLongReal;
FROM MathLib0 IMPORT sin, cos, sqrt, real;
IMPORT LongMath;

VAR
  i : INTEGER;
  x : REAL;
  s, terme : LONGREAL;

BEGIN
  WriteString("   x     sin(x)    cos(x)   sqrt(x)"); WriteLn;
  FOR i := 0 TO 8 DO
    x := real(i) * 0.25;
    WriteFixPt(x, 5, 2);
    WriteFixPt(sin(x), 10, 5);
    WriteFixPt(cos(x), 10, 5);
    WriteFixPt(sqrt(x), 10, 5);
    WriteLn
  END;
  (* pi par la serie de Leibniz : 4 * somme (-1)^k / (2k + 1) *)
  s := 0.0; terme := 1.0;
  FOR i := 0 TO 99999 DO
    s := s + terme / LFLOAT(2 * i + 1);
    terme := -terme
  END;
  WriteString("Leibniz (100000 termes) : "); WriteLongReal(4.0 * s, 22); WriteLn;
  WriteString("LongMath.pi             : "); WriteLongReal(LongMath.pi, 22); WriteLn;
  WriteString("exp(1)                  : "); WriteLongReal(LongMath.exp(1.0), 22); WriteLn;
  WriteString("2 ^ 0.5                 : "); WriteReal(SHORT(LongMath.power(2.0, 0.5)), 14); WriteLn
END Reels.
