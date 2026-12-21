--  ERREURS.ADB : programme qui contient volontairement des erreurs,
--  pour essayer la liste des messages d'Ada Developer (F4 / Maj+F4).
with Ada.Text_IO; use Ada.Text_IO;

procedure Erreurs is
   X : Integer := 16#FF#;
   C : Character := "A";            --  erreur : chaine pour un caractere
   F : Float := 1.5E-3;
begin
   if X > 0 then
      Put_Line ("Valeur :" & Integer'Image (X));
   end if;
   X := X + F;                      --  erreur : Integer + Float
   Y := 2;                          --  erreur : Y non declare
end Erreurs;
