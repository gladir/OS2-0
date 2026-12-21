--  PILES.ADB : pile d'entiers (corps)
package body Piles is

   procedure Empiler (P : in out Pile; X : Integer) is
   begin
      if P.Sommet = Capacite then
         raise Pile_Pleine;
      end if;
      P.Sommet := P.Sommet + 1;
      P.Elements (P.Sommet) := X;
   end Empiler;

   procedure Depiler (P : in out Pile; X : out Integer) is
   begin
      if P.Sommet = 0 then
         raise Pile_Vide;
      end if;
      X := P.Elements (P.Sommet);
      P.Sommet := P.Sommet - 1;
   end Depiler;

   function Taille (P : Pile) return Natural is (P.Sommet);

   function Est_Vide (P : Pile) return Boolean is (P.Sommet = 0);

end Piles;
