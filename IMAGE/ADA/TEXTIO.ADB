--  TEXTIO.ADB : Ada.Text_IO : fichiers (Create, Open, Append, Delete),
--  Get_Line, Get, Skip_Line, End_Of_File, Integer_IO, Float_IO,
--  Enumeration_IO, Modular_IO, Decimal_IO, Set_Col.
with Ada.Text_IO; use Ada.Text_IO;
with Ada.Integer_Text_IO; use Ada.Integer_Text_IO;
with Ada.Float_Text_IO; use Ada.Float_Text_IO;
procedure TextIO is
   F : File_Type;
   Line : String (1 .. 80);
   Last : Natural;
   N : Integer;
   X : Float;
   type Day is (Mon, Tue, Wed);
   package Day_IO is new Enumeration_IO (Day);
   type Byte is mod 256;
   package Byte_IO is new Modular_IO (Byte);
   type Money is delta 0.01 digits 8;
   package Money_IO is new Decimal_IO (Money);
begin
   Create (F, Out_File, "TEXTIO.TXT");
   Put_Line (F, "premiere ligne");
   Put (F, 123, Width => 5); New_Line (F);
   Put (F, 2.5, Fore => 2, Aft => 3, Exp => 0); New_Line (F);
   Close (F);
   Open (F, In_File, "TEXTIO.TXT");
   Get_Line (F, Line, Last);
   Put_Line ("[" & Line (1 .. Last) & "]");
   Get (F, N); Skip_Line (F);
   Put_Line ("N =" & Integer'Image (N));
   Get (F, X);
   Put (X, 3, 2, 0); New_Line;
   Put_Line (Boolean'Image (End_Of_File (F)));
   Close (F);
   Open (F, Append_File, "TEXTIO.TXT");
   Put_Line (F, "ajout");
   Close (F);
   Open (F, In_File, "TEXTIO.TXT");
   N := 0;
   while not End_Of_File (F) loop
      Get_Line (F, Line, Last);
      N := N + 1;
   end loop;
   Close (F);
   Put_Line ("lignes :" & Integer'Image (N));
   Delete_File: declare
   begin
      Open (F, In_File, "TEXTIO.TXT");
      Delete (F);
   end Delete_File;
   Put (42, Width => 8, Base => 16); New_Line;
   Put (-7, Width => 4); New_Line;
   Put (1234.5678, Fore => 5, Aft => 2, Exp => 0); New_Line;
   Put (0.000123, Fore => 1, Aft => 3, Exp => 2); New_Line;
   Day_IO.Put (Tue, Width => 6); Put ("|"); Day_IO.Put (Wed, Set => Lower_Case); New_Line;
   Byte_IO.Put (Byte (200), Width => 5, Base => 2); New_Line;
   Money_IO.Put (Money (12.5), Fore => 4, Aft => 2); New_Line;
   Set_Col (10); Put ("col10"); New_Line;
   Put_Line (Integer'Image (Integer (Col)));
end TextIO;
