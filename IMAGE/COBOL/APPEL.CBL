      *****************************************************************
      * APPEL.CBL - appel d'un sous-programme ecrit dans un autre
      * fichier source (CALCUL.CBL) : CALL ... USING BY REFERENCE /
      * BY CONTENT, RETURN-CODE, appel dynamique par le nom contenu
      * dans une donnee, ON EXCEPTION, et CANCEL qui remet le
      * sous-programme dans son etat initial.
      * Contient aussi un programme imbrique (AFFICHER), appele
      * avec un parametre BY CONTENT.
      *****************************************************************
       IDENTIFICATION DIVISION.
       PROGRAM-ID. APPEL.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OPERATION       PIC X.
       01  A               PIC S9(5)V99.
       01  B               PIC S9(5)V99.
       01  RESULTAT        PIC S9(9)V99.
       01  E-RES           PIC -(9)9.99.
       01  NOM-PROG        PIC X(8) VALUE "CALCUL".
       01  NOM-ABSENT      PIC X(8) VALUE "INCONNU".

       PROCEDURE DIVISION.
       DEBUT.
           MOVE 1250.50 TO A
           MOVE 3.5 TO B
           MOVE "+" TO OPERATION
           CALL "CALCUL" USING OPERATION A B RESULTAT
           PERFORM MONTRER
           MOVE "*" TO OPERATION
           CALL "CALCUL" USING BY REFERENCE OPERATION
                               BY CONTENT A B
                               BY REFERENCE RESULTAT
           PERFORM MONTRER
           MOVE "/" TO OPERATION
           CALL NOM-PROG USING OPERATION A B RESULTAT
           PERFORM MONTRER
           MOVE 0 TO B
           CALL NOM-PROG USING OPERATION A B RESULTAT
           PERFORM MONTRER
           CANCEL "CALCUL"
           MOVE "-" TO OPERATION
           CALL "CALCUL" USING OPERATION A B RESULTAT
           PERFORM MONTRER
           CALL NOM-ABSENT
               ON EXCEPTION DISPLAY "Programme " NOM-ABSENT
                                    " introuvable"
           END-CALL
           CALL "AFFICHER" USING BY CONTENT "Fin de la demonstration"
           STOP RUN.

       MONTRER.
           MOVE RESULTAT TO E-RES
           DISPLAY "Operation " OPERATION " : resultat " E-RES
                   "  code retour " RETURN-CODE.

      * Programme imbrique : visible seulement depuis APPEL
       IDENTIFICATION DIVISION.
       PROGRAM-ID. AFFICHER.
       DATA DIVISION.
       LINKAGE SECTION.
       01  MESSAGE-L       PIC X(23).
       PROCEDURE DIVISION USING MESSAGE-L.
           DISPLAY "*** " MESSAGE-L " ***"
           EXIT PROGRAM.
       END PROGRAM AFFICHER.
       END PROGRAM APPEL.
