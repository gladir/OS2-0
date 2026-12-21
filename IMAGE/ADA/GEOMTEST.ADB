--  GEOMTEST.ADB : unites de bibliotheque dans plusieurs fichiers :
--  paquetage Geom (GEOM.ADS, GEOM.ADB), sous-unite separee Geom.Show
--  (GEOM-SHO.ADB, nom 8.3 de geom-show.adb) et paquetage enfant
--  Geom.Polys (GEOM-POL.ADS, GEOM-POL.ADB, noms 8.3 de geom-polys.*).
with Ada.Text_IO; use Ada.Text_IO;
with Geom; use Geom;
with Geom.Polys;
procedure GeomTest is
   T : Geom.Polys.Poly := ((0.0, 0.0), (3.0, 0.0), (3.0, 4.0));
begin
   Show (T (3));
   Put_Line (Integer'Image (Integer (Geom.Polys.Perimeter (T))));
end GeomTest;
