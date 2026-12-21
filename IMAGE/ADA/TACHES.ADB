--  TACHES.ADB : objets proteges (unique et type protege) et taches sans
--  entree. ADAC n'a qu'un fil d'execution : une tache s'execute en
--  entier a son activation (fin de la partie declarative).
with Ada.Text_IO; use Ada.Text_IO;
procedure Taches is
   protected Counter is
      procedure Increment (By : Integer := 1);
      function Value return Integer;
      entry Take;
   private
      Count : Integer := 0;
   end Counter;
   protected body Counter is
      procedure Increment (By : Integer := 1) is
      begin
         Count := Count + By;
      end Increment;
      function Value return Integer is (Count);
      entry Take when Count > 0 is
      begin
         Count := Count - 1;
      end Take;
   end Counter;
   protected type Box is
      procedure Set (V : Integer);
      function Get return Integer;
   private
      Val : Integer := -1;
   end Box;
   protected body Box is
      procedure Set (V : Integer) is begin Val := V; end Set;
      function Get return Integer is begin return Val; end Get;
   end Box;
   A, B : Box;
   task Hello;
   task body Hello is
   begin
      for I in 1 .. 3 loop
         Counter.Increment (I);
         delay 0.001;
      end loop;
      Put_Line ("tache Hello terminee");
   end Hello;
   task type Worker;
   task body Worker is
   begin
      Counter.Increment (100);
   end Worker;
   W1, W2 : Worker;
begin
   Put_Line ("compteur =" & Integer'Image (Counter.Value));
   Counter.Take;
   Put_Line ("apres Take =" & Integer'Image (Counter.Value));
   A.Set (5); B.Set (7);
   Put_Line (Integer'Image (A.Get) & Integer'Image (B.Get));
end Taches;
