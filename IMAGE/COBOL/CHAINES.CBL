      *****************************************************************
      * CHAINES.CBL - traitement des chaines de caracteres :
      * STRING (DELIMITED BY, WITH POINTER), UNSTRING (DELIMITED BY,
      * COUNT IN, TALLYING IN), INSPECT (TALLYING, REPLACING,
      * CONVERTING), reference partielle (debut:longueur) et
      * fonctions UPPER-CASE, LOWER-CASE, REVERSE, TRIM.
      *****************************************************************
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHAINES.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PRENOM          PIC X(10) VALUE "Sylvain".
       01  NOM             PIC X(10) VALUE "Maltais".
       01  VILLE           PIC X(15) VALUE "Montreal".
       01  RESULTAT        PIC X(50).
       01  PTR             PIC 99.
       01  CSV             PIC X(40)
                           VALUE "2026;OS2-Zero;COBOLC;compilateur".
       01  CHAMPS.
           05  CHAMP       PIC X(12) OCCURS 4 TIMES.
       01  LONGUEURS.
           05  LONG        PIC 99 OCCURS 4 TIMES.
       01  NB-CHAMPS       PIC 99 VALUE 0.
       01  I               PIC 9.
       01  PHRASE          PIC X(44)
                   VALUE "le cobol est un langage ancien mais vivant".
       01  NB-E            PIC 99 VALUE 0.
       01  NB-ESP          PIC 99 VALUE 0.
       01  NB-AV-M         PIC 99 VALUE 0.
       01  MONTANT         PIC X(10) VALUE "  0012,50 ".

       PROCEDURE DIVISION.
       DEBUT.
           DISPLAY "--- STRING ---"
           MOVE SPACES TO RESULTAT
           MOVE 1 TO PTR
           STRING PRENOM DELIMITED BY SPACE
                  " "    DELIMITED BY SIZE
                  NOM    DELIMITED BY SPACE
                  ", "   DELIMITED BY SIZE
                  VILLE  DELIMITED BY "  "
               INTO RESULTAT WITH POINTER PTR
               ON OVERFLOW DISPLAY "debordement !"
           END-STRING
           DISPLAY "[" RESULTAT "]"
           DISPLAY "Pointeur apres STRING : " PTR

           DISPLAY "--- UNSTRING ---"
           UNSTRING CSV DELIMITED BY ";"
               INTO CHAMP (1) COUNT IN LONG (1)
                    CHAMP (2) COUNT IN LONG (2)
                    CHAMP (3) COUNT IN LONG (3)
                    CHAMP (4) COUNT IN LONG (4)
               TALLYING IN NB-CHAMPS
           END-UNSTRING
           DISPLAY "Champs trouves : " NB-CHAMPS
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 4
               DISPLAY "  " I " : [" CHAMP (I) "] longueur " LONG (I)
           END-PERFORM

           DISPLAY "--- INSPECT ---"
           INSPECT PHRASE TALLYING NB-E FOR ALL "e"
                                   NB-ESP FOR ALL SPACES
           INSPECT PHRASE TALLYING NB-AV-M FOR CHARACTERS
                   BEFORE INITIAL "m"
           DISPLAY "Lettres e : " NB-E "  espaces : " NB-ESP
           DISPLAY "Caracteres avant le premier m : " NB-AV-M
           INSPECT PHRASE REPLACING ALL "ancien" BY "ANCIEN"
                                    FIRST "le" BY "LE"
           DISPLAY PHRASE
           INSPECT PHRASE CONVERTING "aeiou" TO "AEIOU"
           DISPLAY PHRASE
           INSPECT MONTANT REPLACING LEADING SPACES BY ZERO
           INSPECT MONTANT REPLACING LEADING ZEROS BY "*"
           DISPLAY "Montant protege : " MONTANT

           DISPLAY "--- reference partielle et fonctions ---"
           DISPLAY "3 premieres lettres du nom : " NOM (1:3)
           DISPLAY "Initiales : " PRENOM (1:1) "." NOM (1:1) "."
           DISPLAY "Majuscules : " FUNCTION UPPER-CASE(PRENOM)
           DISPLAY "Minuscules : " FUNCTION LOWER-CASE(NOM)
           DISPLAY "A l'envers : "
                   FUNCTION REVERSE(FUNCTION TRIM(PRENOM))
           DISPLAY "Longueur utile : "
                   FUNCTION LENGTH(FUNCTION TRIM(VILLE))
           STOP RUN.
