--  FORMES.ADB : types etiquetes (tagged), classes, distribution
--  (dispatching), types abstraits et pointeurs sur T'Class.
with Ada.Text_IO; use Ada.Text_IO;
procedure Formes is
   package Shapes is
      type Shape is abstract tagged record
         Name : String (1 .. 8);
      end record;
      function Area (S : Shape) return Float is abstract;
      procedure Describe (S : Shape'Class);
      type Circle is new Shape with record
         R : Float;
      end record;
      overriding function Area (C : Circle) return Float;
      type Rect is new Shape with record
         W, H : Float;
      end record;
      overriding function Area (R : Rect) return Float;
      type Square is new Rect with null record;
      function Make_Square (Side : Float) return Square;
   end Shapes;
   package body Shapes is
      procedure Describe (S : Shape'Class) is
      begin
         Put_Line (S.Name & " aire =" & Integer'Image (Integer (Area (S))));
      end Describe;
      function Area (C : Circle) return Float is
      begin
         return 3.14159 * C.R * C.R;
      end Area;
      function Area (R : Rect) return Float is
      begin
         return R.W * R.H;
      end Area;
      function Make_Square (Side : Float) return Square is
      begin
         return (Name => "carre   ", W => Side, H => Side);
      end Make_Square;
   end Shapes;
   use Shapes;
   type Shape_Ptr is access all Shape'Class;
   type Arr is array (1 .. 3) of Shape_Ptr;
   C : aliased Circle := (Name => "cercle  ", R => 2.0);
   R : aliased Rect := (Name => "rect    ", W => 3.0, H => 4.0);
   S : aliased Square := Make_Square (5.0);
   A : Arr := (C'Access, R'Access, S'Access);
   Total : Float := 0.0;
begin
   for I in A'Range loop
      Describe (A (I).all);
      Total := Total + Area (A (I).all);
   end loop;
   Put_Line ("total =" & Integer'Image (Integer (Total)));
   if A (3).all in Rect'Class then Put_Line ("carre est un Rect"); end if;
   if A (1).all not in Rect'Class then Put_Line ("cercle n'est pas un Rect"); end if;
   Put_Line (Boolean'Image (S in Square));
end Formes;
