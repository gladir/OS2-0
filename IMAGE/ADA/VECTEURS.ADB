--  VECTEURS.ADB : Ada.Containers.Vectors (Append, Prepend, Delete,
--  Find_Index, Generic_Sorting, for E of V), Ada.Calendar et
--  Ada.Numerics.Discrete_Random.
with Ada.Text_IO; use Ada.Text_IO;
with Ada.Containers.Vectors;
with Ada.Calendar; use Ada.Calendar;
with Ada.Numerics.Discrete_Random;

procedure Vecteurs is
   package Entiers is new Ada.Containers.Vectors (Positive, Integer);
   use Entiers;
   package Tri is new Entiers.Generic_Sorting;
   subtype De is Integer range 1 .. 6;
   package Des is new Ada.Numerics.Discrete_Random (De);
   V : Vector;
   G : Des.Generator;
   Total : Natural := 0;
   T : Time := Time_Of (2024, 2, 28);
begin
   V.Append (5); V.Append (3); V.Append (9); V.Prepend (1);
   Tri.Sort (V);
   for E of V loop Put (Integer'Image (E)); end loop;
   New_Line;
   Put_Line ("Longueur :" & Ada.Containers.Count_Type'Image (V.Length)
             & ", 9 present : " & Boolean'Image (V.Contains (9)));
   V.Delete (2);
   for I in V.First_Index .. V.Last_Index loop Put (Integer'Image (V.Element (I))); end loop;
   New_Line;
   Des.Reset (G, 2026);
   for I in 1 .. 1000 loop Total := Total + Des.Random (G); end loop;
   Put_Line ("Moyenne de 1000 lancers (x100) :" & Natural'Image (Total / 10));
   T := T + 86_400.0;
   Put_Line ("Lendemain du 28 fevrier 2024 :" & Day_Number'Image (Day (T)) & " /" & Month_Number'Image (Month (T)));
end Vecteurs;
