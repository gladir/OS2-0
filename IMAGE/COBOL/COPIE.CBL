      *****************************************************************
      * COPIE.CBL - inclusion d'un fichier de description (.CPY) avec
      * COPY et COPY ... REPLACING, et remplacement de texte avec
      * REPLACE. Le fichier CLIENT.CPY est cherche dans le repertoire
      * du source puis dans ceux de l'option /I: de COBOLC.
      * Montre aussi le MOVE de groupe entre deux copies du meme
      * enregistrement et INITIALIZE.
      *****************************************************************
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COPIE.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
      * Deux copies du meme enregistrement, avec des prefixes differents
       COPY CLIENT REPLACING ==:PFX:== BY ==ANC==.
       COPY CLIENT REPLACING ==:PFX:== BY ==NOU==.
       01  E-SOLDE         PIC -Z,ZZZ,ZZ9.99.

       REPLACE ==TAUX-INTERET== BY ==0.035==.

       PROCEDURE DIVISION.
       DEBUT.
           MOVE 10234 TO ANC-NUMERO
           MOVE "Boulangerie Dupuis" TO ANC-NOM
           MOVE 15420.75 TO ANC-SOLDE
           SET ANC-ENTREPRISE TO TRUE
           PERFORM AFFICHER-ANC

           INITIALIZE NOU-CLIENT
           MOVE ANC-CLIENT TO NOU-CLIENT
           COMPUTE NOU-SOLDE ROUNDED = ANC-SOLDE * (1 + TAUX-INTERET)
           DISPLAY "Apres interets de 3,5 % :"
           MOVE NOU-SOLDE TO E-SOLDE
           DISPLAY "  Nouveau solde : " E-SOLDE
           IF NOU-ENTREPRISE
               DISPLAY "  (client entreprise)"
           END-IF
           STOP RUN.

       AFFICHER-ANC.
           MOVE ANC-SOLDE TO E-SOLDE
           DISPLAY "Client " ANC-NUMERO " : " ANC-NOM
           DISPLAY "  Solde : " E-SOLDE.
