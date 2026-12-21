--  GENERIQ.ADB : generiques (paquetage pile generique, fonction Max_Of
--  avec operateur formel, procedure sur un type discret quelconque).
with Ada.Text_IO; use Ada.Text_IO;
procedure Generiq is
   generic
      type Item is private;
      Max : Positive;
   package Stacks is
      type Stack is private;
      procedure Push (S : in out Stack; X : Item);
      function Pop (S : in out Stack) return Item;
      function Size (S : Stack) return Natural;
      Overflow, Underflow : exception;
   private
      type Arr is array (1 .. Max) of Item;
      type Stack is record
         Data : Arr;
         Top : Natural := 0;
      end record;
   end Stacks;
   package body Stacks is
      procedure Push (S : in out Stack; X : Item) is
      begin
         if S.Top = Max then raise Overflow; end if;
         S.Top := S.Top + 1;
         S.Data (S.Top) := X;
      end Push;
      function Pop (S : in out Stack) return Item is
      begin
         if S.Top = 0 then raise Underflow; end if;
         S.Top := S.Top - 1;
         return S.Data (S.Top + 1);
      end Pop;
      function Size (S : Stack) return Natural is (S.Top);
   end Stacks;
   generic
      type T is private;
      with function "<" (A, B : T) return Boolean is <>;
   function Max_Of (A, B : T) return T;
   function Max_Of (A, B : T) return T is
   begin
      if A < B then return B; else return A; end if;
   end Max_Of;
   generic
      type Elem is (<>);
   procedure Show_All;
   procedure Show_All is
   begin
      for E in Elem loop Put (Elem'Image (E) & " "); end loop;
      New_Line;
   end Show_All;
   type Fruit is (Pomme, Poire, Kiwi);
   procedure Fruits is new Show_All (Fruit);
   function IMax is new Max_Of (Integer);
   function SMax is new Max_Of (Character);
   package IS5 is new Stacks (Integer, 5);
   package FS is new Stacks (Float, 2);
   St : IS5.Stack;
   F : FS.Stack;
begin
   for I in 1 .. 5 loop IS5.Push (St, I * I); end loop;
   begin
      IS5.Push (St, 99);
   exception
      when IS5.Overflow => Put_Line ("debordement");
   end;
   while IS5.Size (St) > 0 loop Put (Integer'Image (IS5.Pop (St))); end loop;
   New_Line;
   FS.Push (F, 1.5);
   Put_Line (Float'Image (FS.Pop (F)));
   begin
      Put_Line (Float'Image (FS.Pop (F)));
   exception
      when FS.Underflow => Put_Line ("vide");
   end;
   Put_Line (Integer'Image (IMax (3, 7)) & " " & SMax ('a', 'z'));
   Fruits;
end Generiq;
