      *****************************************************************
      * CALCUL.CBL - sous-programme appele par APPEL.CBL.
      * Il recoit une operation et deux nombres par la LINKAGE
      * SECTION, rend le resultat dans le troisieme parametre et un
      * code dans RETURN-CODE. Le compteur d'appels (WORKING-STORAGE)
      * garde sa valeur d'un appel a l'autre, jusqu'au CANCEL.
      * Compilation : COBOLC APPEL.CBL (CALCUL.CBL est trouve dans le
      * meme repertoire) ou COBOLC APPEL.CBL CALCUL.CBL.
      *****************************************************************
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALCUL.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NB-APPELS       PIC 9(3) VALUE 0.

       LINKAGE SECTION.
       01  L-OPERATION     PIC X.
       01  L-A             PIC S9(5)V99.
       01  L-B             PIC S9(5)V99.
       01  L-RESULTAT      PIC S9(9)V99.

       PROCEDURE DIVISION USING L-OPERATION L-A L-B L-RESULTAT.
       DEBUT.
           ADD 1 TO NB-APPELS
           MOVE 0 TO RETURN-CODE
           EVALUATE L-OPERATION
               WHEN "+" COMPUTE L-RESULTAT = L-A + L-B
               WHEN "-" COMPUTE L-RESULTAT = L-A - L-B
               WHEN "*" COMPUTE L-RESULTAT = L-A * L-B
               WHEN "/"
                   IF L-B = 0
                       MOVE 8 TO RETURN-CODE
                       MOVE 0 TO L-RESULTAT
                   ELSE
                       COMPUTE L-RESULTAT ROUNDED = L-A / L-B
                   END-IF
               WHEN OTHER
                   MOVE 4 TO RETURN-CODE
           END-EVALUATE
           DISPLAY "   (CALCUL : appel numero " NB-APPELS ")"
           GOBACK.
       END PROGRAM CALCUL.
