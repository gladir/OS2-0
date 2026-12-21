with Ada.Text_IO; use Ada.Text_IO;
with Ada.Numerics.Elementary_Functions; use Ada.Numerics.Elementary_Functions;
package body Geom is
   function Dist (A, B : Point) return Float is
   begin
      return Sqrt ((A.X - B.X) ** 2 + (A.Y - B.Y) ** 2);
   end Dist;
   procedure Show (P : Point) is separate;
end Geom;
