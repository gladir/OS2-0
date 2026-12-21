--  PILETEST.ADB : utilise le paquetage Piles (PILES.ADS, PILES.ADB)
with Ada.Text_IO; use Ada.Text_IO;
with Piles; use Piles;

procedure PileTest is
   P : Pile;
   X : Integer;
begin
   for I in 1 .. 5 loop
      Empiler (P, I * 10);
   end loop;
   Put_Line ("Taille :" & Natural'Image (Taille (P)));
   while not Est_Vide (P) loop
      Depiler (P, X);
      Put (Integer'Image (X));
   end loop;
   New_Line;
   Depiler (P, X);
exception
   when Pile_Vide =>
      Put_Line ("Exception Pile_Vide attrapee, comme prevu.");
end PileTest;
