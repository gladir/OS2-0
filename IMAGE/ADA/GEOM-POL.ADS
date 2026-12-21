package Geom.Polys is
   type Poly is array (Positive range <>) of Point;
   function Perimeter (P : Poly) return Float;
end Geom.Polys;
