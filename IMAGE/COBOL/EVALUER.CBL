      *****************************************************************
      * EVALUER.CBL - l'instruction EVALUATE sous ses formes :
      * sur une donnee (WHEN valeur, THRU, OTHER), EVALUATE TRUE avec
      * conditions et noms-conditions (niveau 88), et ALSO (table de
      * decision a deux sujets).
      *****************************************************************
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVALUER.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NOTE            PIC 999.
       01  MOIS            PIC 99.
           88  HIVER       VALUES 12 1 2.
           88  PRINTEMPS   VALUES 3 THRU 5.
           88  ETE         VALUES 6 THRU 8.
           88  AUTOMNE     VALUES 9 THRU 11.
       01  AGE             PIC 99.
       01  MEMBRE          PIC X.
       01  I               PIC 9.
       01  NOTES-T.
           05  FILLER      PIC X(15) VALUE "095072058081100".
       01  NOTES-R REDEFINES NOTES-T.
           05  UNE-NOTE    PIC 999 OCCURS 5 TIMES.

       PROCEDURE DIVISION.
       DEBUT.
           DISPLAY "--- EVALUATE sur une donnee ---"
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 5
               MOVE UNE-NOTE (I) TO NOTE
               EVALUATE NOTE
                   WHEN 100       DISPLAY NOTE " : parfait"
                   WHEN 90 THRU 99 DISPLAY NOTE " : excellent"
                   WHEN 75 THRU 89 DISPLAY NOTE " : bien"
                   WHEN 60 THRU 74 DISPLAY NOTE " : passable"
                   WHEN OTHER     DISPLAY NOTE " : echec"
               END-EVALUATE
           END-PERFORM

           DISPLAY "--- EVALUATE TRUE et niveaux 88 ---"
           PERFORM VARYING MOIS FROM 1 BY 3 UNTIL MOIS > 12
               EVALUATE TRUE
                   WHEN HIVER     DISPLAY "Mois " MOIS " : hiver"
                   WHEN PRINTEMPS DISPLAY "Mois " MOIS " : printemps"
                   WHEN ETE       DISPLAY "Mois " MOIS " : ete"
                   WHEN AUTOMNE   DISPLAY "Mois " MOIS " : automne"
               END-EVALUATE
           END-PERFORM

           DISPLAY "--- EVALUATE ... ALSO (tarifs) ---"
           MOVE 10 TO AGE  MOVE "O" TO MEMBRE  PERFORM TARIF
           MOVE 35 TO AGE  MOVE "N" TO MEMBRE  PERFORM TARIF
           MOVE 35 TO AGE  MOVE "O" TO MEMBRE  PERFORM TARIF
           MOVE 70 TO AGE  MOVE "N" TO MEMBRE  PERFORM TARIF
           STOP RUN.

       TARIF.
           EVALUATE AGE ALSO MEMBRE
               WHEN 0 THRU 12  ALSO ANY
                   DISPLAY "Age " AGE " membre " MEMBRE " : gratuit"
               WHEN 65 THRU 99 ALSO ANY
                   DISPLAY "Age " AGE " membre " MEMBRE " : 5 $"
               WHEN ANY        ALSO "O"
                   DISPLAY "Age " AGE " membre " MEMBRE " : 8 $"
               WHEN OTHER
                   DISPLAY "Age " AGE " membre " MEMBRE " : 12 $"
           END-EVALUATE.
