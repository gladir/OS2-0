      *****************************************************************
      * TABLE.CBL - tables COBOL : OCCURS avec ASCENDING KEY et
      * INDEXED BY, recherche SEARCH ALL sur la cle, recherche
      * sequentielle SEARCH ... VARYING, table a deux dimensions et
      * OCCURS DEPENDING ON.
      *****************************************************************
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TABLE.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
      * Codes de provinces tries par ordre croissant (pour SEARCH ALL)
       01  PROV-VALEURS.
           05  FILLER PIC X(22) VALUE "ABAlberta".
           05  FILLER PIC X(22) VALUE "BCColombie-Britannique".
           05  FILLER PIC X(22) VALUE "MBManitoba".
           05  FILLER PIC X(22) VALUE "NBNouveau-Brunswick".
           05  FILLER PIC X(22) VALUE "NSNouvelle-Ecosse".
           05  FILLER PIC X(22) VALUE "ONOntario".
           05  FILLER PIC X(22) VALUE "QCQuebec".
           05  FILLER PIC X(22) VALUE "SKSaskatchewan".
       01  PROV-TABLE REDEFINES PROV-VALEURS.
           05  PROV OCCURS 8 TIMES
                    ASCENDING KEY IS PROV-CODE
                    INDEXED BY PX.
               10  PROV-CODE  PIC XX.
               10  PROV-NOM   PIC X(20).
       01  CHERCHES.
           05  FILLER PIC X(8) VALUE "QCONBCYT".
       01  CHERCHE-T REDEFINES CHERCHES.
           05  CHERCHE PIC XX OCCURS 4 TIMES.
       01  I               PIC 9.
       01  J               PIC 9.
      * Table de multiplication 5 x 5
       01  MULT.
           05  RANGEE OCCURS 5 TIMES.
               10  CASE-M  PIC 99 OCCURS 5 TIMES.
       01  LIGNE           PIC X(30).
       01  POS             PIC 99.
       01  E-NB            PIC Z9.
      * Table de longueur variable
       01  NB-NOTES        PIC 9 VALUE 0.
       01  NOTES.
           05  NOTE PIC 999 OCCURS 1 TO 9 TIMES DEPENDING ON NB-NOTES.
       01  SOMME           PIC 9(4) VALUE 0.
       01  E-MOY           PIC ZZ9.99.

       PROCEDURE DIVISION.
       DEBUT.
           DISPLAY "--- SEARCH ALL (table triee par cle) ---"
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 4
               SEARCH ALL PROV
                   AT END
                       DISPLAY CHERCHE (I) " : code inconnu"
                   WHEN PROV-CODE (PX) = CHERCHE (I)
                       DISPLAY CHERCHE (I) " : " PROV-NOM (PX)
               END-SEARCH
           END-PERFORM

           DISPLAY "--- SEARCH sequentiel ---"
           SET PX TO 1
           SEARCH PROV
               AT END DISPLAY "Aucune province en N"
               WHEN PROV-NOM (PX) (1:1) = "N"
                   DISPLAY "Premiere province en N : " PROV-NOM (PX)
           END-SEARCH

           DISPLAY "--- table a deux dimensions ---"
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 5
               AFTER J FROM 1 BY 1 UNTIL J > 5
               COMPUTE CASE-M (I, J) = I * J
           END-PERFORM
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 5
               MOVE SPACES TO LIGNE
               MOVE 1 TO POS
               PERFORM VARYING J FROM 1 BY 1 UNTIL J > 5
                   MOVE CASE-M (I, J) TO E-NB
                   STRING E-NB "  " DELIMITED BY SIZE
                       INTO LIGNE WITH POINTER POS
               END-PERFORM
               DISPLAY LIGNE
           END-PERFORM

           DISPLAY "--- OCCURS DEPENDING ON ---"
           MOVE 4 TO NB-NOTES
           MOVE 078 TO NOTE (1)
           MOVE 092 TO NOTE (2)
           MOVE 065 TO NOTE (3)
           MOVE 088 TO NOTE (4)
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > NB-NOTES
               ADD NOTE (I) TO SOMME
           END-PERFORM
           COMPUTE E-MOY ROUNDED = SOMME / NB-NOTES
           DISPLAY "Nombre de notes : " NB-NOTES
           DISPLAY "Longueur de NOTES : " FUNCTION LENGTH(NOTES)
           DISPLAY "Moyenne : " E-MOY
           DISPLAY "Maximum : " FUNCTION MAX(NOTE(1) NOTE(2) NOTE(3)
                                             NOTE(4))
           STOP RUN.
