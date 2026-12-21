--  CHAINES.ADB : Ada.Strings.Unbounded, Ada.Strings.Fixed,
--  Ada.Strings.Maps et Ada.Characters.Handling.
with Ada.Text_IO; use Ada.Text_IO;
with Ada.Strings; use Ada.Strings;
with Ada.Strings.Unbounded; use Ada.Strings.Unbounded;
with Ada.Strings.Fixed; use Ada.Strings.Fixed;
with Ada.Strings.Maps; use Ada.Strings.Maps;
with Ada.Characters.Handling; use Ada.Characters.Handling;

procedure Chaines is
   U : Unbounded_String := To_Unbounded_String ("Le chat");
   Phrase : constant String := "  Ada est un langage clair  ";
   Mots : Natural := 0;
   Dans_Mot : Boolean := False;
begin
   Append (U, " noir");
   Insert (U, 1, ">");
   Put_Line (To_String (U) & " (" & Natural'Image (Length (U)) & " caracteres)");
   Put_Line ("Position de ""chat"" :" & Natural'Image (Index (U, "chat")));
   Replace_Slice (U, 5, 8, "chien");
   Put_Line (To_String (U));
   Put_Line (To_Upper (To_String (U)));
   Put_Line ("[" & Trim (Phrase, Both) & "]");
   Put_Line (Translate ("abc", To_Mapping ("abc", "xyz")));
   Put_Line (Fixed.Insert ("abcdef", 3, "XY") & " " & Overwrite ("abcdef", 2, "ZZ") & " " & Delete ("abcdef", 2, 3));
   Put_Line ("Nombre de ""an"" dans banana :" & Natural'Image (Fixed.Count ("banana", "an")));
   Put_Line (3 * "ab" & " " & Head ("ab", 4, '.') & Tail ("ab", 4, '.'));
   for C of Phrase loop
      if Is_Letter (C) then
         if not Dans_Mot then Mots := Mots + 1; end if;
         Dans_Mot := True;
      else
         Dans_Mot := False;
      end if;
   end loop;
   Put_Line ("Mots :" & Natural'Image (Mots));
end Chaines;
