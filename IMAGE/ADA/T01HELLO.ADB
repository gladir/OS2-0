--  Exemple du depot DEV-COOLS (SAMPLES/ADA/T01_HELLO.ADB, meme auteur, licence MIT),
--  ecrit pour ADA86 / ADACW32 ; ADAC le compile tel quel.
-- T01_HELLO.ADB : Hello World minimal
WITH Ada.Text_IO;
USE Ada.Text_IO;

PROCEDURE T01_Hello IS
BEGIN
   Put_Line ("Hello, World!");
   Put_Line ("ADA86 fonctionne !");
END T01_Hello;
