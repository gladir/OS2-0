--  DIVERS.ADB : surcharge d'operateurs, types modulaires,
--  Unchecked_Conversion, Interfaces, attributs, parametres in out et par
--  defaut, sous-programmes emboites, boucles nommees, case, expressions
--  quantifiees (Ada 2012), renommage.
with Ada.Text_IO; use Ada.Text_IO;
with Ada.Unchecked_Conversion;
with Interfaces; use Interfaces;
procedure Divers is
   type Vec is record X, Y : Integer; end record;
   function "+" (A, B : Vec) return Vec is (A.X + B.X, A.Y + B.Y);
   function "*" (K : Integer; V : Vec) return Vec is (K * V.X, K * V.Y);
   function Img (V : Vec) return String is
     ("(" & Integer'Image (V.X) & "," & Integer'Image (V.Y) & ")");
   type Byte is mod 256;
   B : Byte := 250;
   function To_U32 is new Ada.Unchecked_Conversion (Float, Unsigned_32);
   U : Unsigned_32;
   type Color is (Rouge, Orange, Vert);
   C : Color := Color'First;
   procedure Swap (A, B : in out Integer) is
      T : constant Integer := A;
   begin
      A := B; B := T;
   end Swap;
   function Fact (N : Natural) return Natural is
     (if N <= 1 then 1 else N * Fact (N - 1));
   function Sum (A, B : Integer := 1; C : Integer := 10) return Integer is (A + B + C);
   X : Integer := 1;
   Y : Integer := 2;
   S : String := "Bonjour";
   R : String renames S (1 .. 3);
   Total : Integer := 0;
   function Outer (N : Integer) return Integer is
      Acc : Integer := 0;
      procedure Inner (K : Integer) is
      begin
         Acc := Acc + K;
      end Inner;
   begin
      for I in 1 .. N loop Inner (I); end loop;
      return Acc;
   end Outer;
begin
   Put_Line (Img ((1, 2) + 3 * (4, 5)));
   B := B + 10;
   Put_Line (Byte'Image (B) & Byte'Image (B xor 16#FF#) & Byte'Image (not B));
   U := To_U32 (1.0);
   Put_Line (Unsigned_32'Image (U) & Unsigned_32'Image (Shift_Right (U, 23)));
   Put_Line (Color'Image (Color'Succ (C)) & Integer'Image (Color'Pos (Vert)) & " " & Color'Image (Color'Val (1)));
   Put_Line (Color'Image (Color'Last) & Integer'Image (Color'Image (Orange)'Length));
   Swap (X, Y);
   Put_Line (Integer'Image (X) & Integer'Image (Y));
   Put_Line (Natural'Image (Fact (10)));
   Put_Line (Integer'Image (Sum) & Integer'Image (Sum (C => 0)) & Integer'Image (Sum (5, C => 1)));
   R (1) := 'b';
   Put_Line (S & " " & R);
   Put_Line (Integer'Image (Outer (10)));
   Outer_Loop :
   for I in 1 .. 10 loop
      for J in 1 .. 10 loop
         Total := Total + 1;
         exit Outer_Loop when I * J = 12;
      end loop;
   end loop Outer_Loop;
   Put_Line ("total" & Integer'Image (Total));
   for I in reverse 1 .. 3 loop Put (Integer'Image (I)); end loop; New_Line;
   case X is
      when 1 | 3 => Put_Line ("impair");
      when 2 .. 2 => Put_Line ("deux");
      when others => Put_Line ("autre");
   end case;
   declare
      type Arr is array (Color) of Natural;
      A : Arr := (Rouge => 1, others => 7);
   begin
      for K in A'Range loop Put (Natural'Image (A (K))); end loop; New_Line;
      Put_Line (Boolean'Image (for all E of A => E > 0) & " " & Boolean'Image (for some E of A => E = 1));
   end;
   Put_Line (Integer'Image (Integer'Max (3, 9)) & Integer'Image (abs (-5)) & Integer'Image (7 mod (-3)) & Integer'Image (7 rem (-3)) & Integer'Image (2 ** 10));
   Put_Line (Float'Image (Float'Floor (2.7)) & Float'Image (Float'Rounding (2.5)) & Integer'Image (Integer (2.5)) & Integer'Image (Integer (-2.5)));
   Put_Line (Long_Long_Integer'Image (Long_Long_Integer'Last) & Long_Long_Integer'Image (2 ** 40 / 3));
   Put_Line (Integer'Image (Integer'Value (" 123")) & Float'Image (Float'Value ("1.5E2")) & " " & Color'Image (Color'Value ("vert")));
end Divers;
