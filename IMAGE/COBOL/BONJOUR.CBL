      *****************************************************************
      * BONJOUR.CBL - premier programme COBOL pour OS2-Zero.
      * Compiler : COBOLC BONJOUR.CBL      puis lancer : BONJOUR
      * Montre les quatre divisions, une donnee avec VALUE, une boucle
      * PERFORM ... TIMES et l'affichage d'un nombre edite.
      *****************************************************************
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BONJOUR.
       AUTHOR. SYLVAIN MALTAIS.

       ENVIRONMENT DIVISION.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-NOM          PIC X(20) VALUE "OS2-Zero".
       01  WS-I            PIC 99    VALUE 0.
       01  WS-AFF          PIC Z9.

       PROCEDURE DIVISION.
       PRINCIPAL.
           DISPLAY "Bonjour, " FUNCTION TRIM(WS-NOM) " !"
           PERFORM 3 TIMES
               ADD 1 TO WS-I
               MOVE WS-I TO WS-AFF
               DISPLAY "Ligne numero " WS-AFF
           END-PERFORM
           DISPLAY "Fin du programme."
           STOP RUN.
