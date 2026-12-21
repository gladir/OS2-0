package Geom is
   type Point is record
      X, Y : Float;
   end record;
   function Dist (A, B : Point) return Float;
   procedure Show (P : Point);
end Geom;
