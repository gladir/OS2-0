package body Geom.Polys is
   function Perimeter (P : Poly) return Float is
      S : Float := 0.0;
   begin
      for I in P'Range loop
         if I = P'Last then S := S + Dist (P (I), P (P'First));
         else S := S + Dist (P (I), P (I + 1)); end if;
      end loop;
      return S;
   end Perimeter;
end Geom.Polys;
