--  PILES.ADS : pile d'entiers (specification)
--  Le programme PILETEST.ADB l'utilise : ADAC le trouve tout seul
--  (with Piles; -> PILES.ADS et PILES.ADB dans le meme repertoire).
package Piles is

   Capacite : constant := 100;

   type Pile is private;

   Pile_Vide : exception;
   Pile_Pleine : exception;

   procedure Empiler (P : in out Pile; X : Integer);
   procedure Depiler (P : in out Pile; X : out Integer);
   function Taille (P : Pile) return Natural;
   function Est_Vide (P : Pile) return Boolean;

private

   type Tableau is array (1 .. Capacite) of Integer;

   type Pile is record
      Elements : Tableau;
      Sommet   : Natural := 0;
   end record;

end Piles;
