--  EXCEPT.ADB : exceptions : controles a l'execution (intervalle,
--  indice, division, acces nul), raise ... with "message", re-levee,
--  Ada.Exceptions (Exception_Name, Exception_Message), pragma Assert.
with Ada.Text_IO; use Ada.Text_IO;
with Ada.Exceptions; use Ada.Exceptions;
procedure Except is
   Mon_Erreur : exception;
   type Small is range 1 .. 10;
   S : Small := 10;
   A : array (1 .. 5) of Integer := (others => 0);
   N : Integer := 6;
   Z : Integer := 0;
   procedure Lance (K : Integer) is
   begin
      if K = 1 then raise Mon_Erreur with "message un";
      elsif K = 2 then raise Program_Error;
      end if;
   end Lance;
   function Div (A, B : Integer) return Integer is
   begin
      return A / B;
   end Div;
begin
   begin
      S := S + 1;
      Put_Line ("pas d'erreur ?");
   exception
      when Constraint_Error => Put_Line ("Constraint_Error (intervalle)");
   end;
   begin
      A (N) := 1;
   exception
      when E : Constraint_Error => Put_Line ("index : " & Exception_Name (E));
   end;
   begin
      Put_Line (Integer'Image (Div (1, Z)));
   exception
      when Constraint_Error => Put_Line ("division par zero");
   end;
   for K in 1 .. 3 loop
      begin
         Lance (K);
         Put_Line ("K=" & Integer'Image (K) & " sans exception");
      exception
         when E : Mon_Erreur =>
            Put_Line (Exception_Name (E) & " : " & Exception_Message (E));
         when E : others =>
            Put_Line ("autre : " & Exception_Name (E));
      end;
   end loop;
   begin
      begin
         raise Mon_Erreur;
      exception
         when Mon_Erreur =>
            Put_Line ("re-lance");
            raise;
      end;
   exception
      when Mon_Erreur => Put_Line ("attrapee dehors");
   end;
   declare
      P : access Integer := null;
   begin
      P.all := 3;
   exception
      when Constraint_Error => Put_Line ("acces nul");
   end;
   begin
      pragma Assert (N = 5, "N vaut 6");
      Put_Line ("assert ignore");
   exception
      when E : others => Put_Line ("assertion : " & Exception_Message (E));
   end;
end Except;
