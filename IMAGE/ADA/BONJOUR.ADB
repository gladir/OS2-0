--  BONJOUR.ADB : premier programme Ada pour OS2-Zero
--  Compiler : ADAC BONJOUR.ADB            (OS/2, executable LX)
--             ADAC /T:WIN BONJOUR.ADB     (Windows, executable PE)
--             ADAC /T:DOS BONJOUR.ADB     (MS-DOS, executable MZ)
with Ada.Text_IO; use Ada.Text_IO;

procedure Bonjour is
   Compteur : Integer := 0;
   Nom      : constant String := "OS2-Zero";
begin
   for I in 1 .. 3 loop
      Compteur := Compteur + I;
   end loop;
   Put_Line ("Bonjour, " & Nom & " !");
   Put_Line ("Total :" & Integer'Image (Compteur));
end Bonjour;
