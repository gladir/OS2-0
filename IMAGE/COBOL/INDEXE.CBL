      *****************************************************************
      * INDEXE.CBL - fichier INDEXED (acces par cle) :
      *  1. creation du fichier PRODUITS.DAT (WRITE, cle en double
      *     refusee : INVALID KEY) ;
      *  2. lecture directe par la cle (READ ... KEY, INVALID KEY) ;
      *  3. mise a jour (REWRITE) et suppression (DELETE) ;
      *  4. parcours dans l'ordre des cles (START puis READ NEXT) ;
      *  5. parcours par la cle secondaire (ALTERNATE KEY).
      * La cle principale est le code du produit, la cle secondaire
      * la categorie (WITH DUPLICATES).
      *****************************************************************
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INDEXE.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRODUITS ASSIGN TO "PRODUITS.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS P-CODE
               ALTERNATE RECORD KEY IS P-CATEG WITH DUPLICATES
               FILE STATUS IS FS.

       DATA DIVISION.
       FILE SECTION.
       FD  PRODUITS.
       01  PRODUIT.
           05  P-CODE       PIC X(4).
           05  P-NOM        PIC X(20).
           05  P-CATEG      PIC X(8).
           05  P-PRIX       PIC 9(4)V99.

       WORKING-STORAGE SECTION.
       01  FS               PIC XX.
       01  E-PRIX           PIC Z,ZZ9.99.
       01  DONNEES.
           05  FILLER PIC X(38) VALUE
               "P300Imprimante laser    BUREAU  029900".
           05  FILLER PIC X(38) VALUE
               "P100Clavier             SAISIE  004500".
           05  FILLER PIC X(38) VALUE
               "P200Souris              SAISIE  001250".
           05  FILLER PIC X(38) VALUE
               "P400Modem 56K           RESEAU  008999".
           05  FILLER PIC X(38) VALUE
               "P150Tapis de souris     SAISIE  000599".
           05  FILLER PIC X(38) VALUE
               "P100Doublon             DIVERS  000100".
       01  TDONNEES REDEFINES DONNEES.
           05  DONNEE PIC X(38) OCCURS 6 TIMES.
       01  I                PIC 9.
       01  FINI             PIC X.

       PROCEDURE DIVISION.
       DEBUT.
           DISPLAY "1. Creation du fichier"
           OPEN OUTPUT PRODUITS
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 6
               MOVE DONNEE (I) TO PRODUIT
               WRITE PRODUIT
                   INVALID KEY
                       DISPLAY "   cle en double refusee : " P-CODE
                               " (statut " FS ")"
                   NOT INVALID KEY
                       DISPLAY "   ecrit : " P-CODE " " P-NOM
               END-WRITE
           END-PERFORM
           CLOSE PRODUITS

           DISPLAY "2. Lecture directe par la cle"
           OPEN I-O PRODUITS
           MOVE "P200" TO P-CODE
           READ PRODUITS KEY IS P-CODE
               INVALID KEY DISPLAY "   P200 introuvable"
               NOT INVALID KEY
                   MOVE P-PRIX TO E-PRIX
                   DISPLAY "   P200 = " P-NOM " " E-PRIX
           END-READ
           MOVE "P999" TO P-CODE
           READ PRODUITS
               INVALID KEY DISPLAY "   P999 introuvable (statut "
                                   FS ")"
           END-READ

           DISPLAY "3. Mise a jour et suppression"
           MOVE "P100" TO P-CODE
           READ PRODUITS
           COMPUTE P-PRIX = P-PRIX * 0.9
           REWRITE PRODUIT
           DISPLAY "   P100 : prix reduit de 10 %, statut " FS
           MOVE "P400" TO P-CODE
           DELETE PRODUITS
               INVALID KEY DISPLAY "   suppression impossible"
           END-DELETE
           DISPLAY "   P400 supprime, statut " FS

           DISPLAY "4. Parcours dans l'ordre des codes"
           MOVE LOW-VALUES TO P-CODE
           START PRODUITS KEY IS NOT LESS THAN P-CODE
           MOVE "N" TO FINI
           PERFORM UNTIL FINI = "O"
               READ PRODUITS NEXT RECORD
                   AT END MOVE "O" TO FINI
                   NOT AT END
                       MOVE P-PRIX TO E-PRIX
                       DISPLAY "   " P-CODE " " P-NOM " " P-CATEG
                               " " E-PRIX
               END-READ
           END-PERFORM

           DISPLAY "5. Categorie SAISIE (cle secondaire)"
           MOVE "SAISIE" TO P-CATEG
           START PRODUITS KEY IS EQUAL TO P-CATEG
               INVALID KEY DISPLAY "   aucune"
           END-START
           MOVE "N" TO FINI
           PERFORM UNTIL FINI = "O"
               READ PRODUITS NEXT
                   AT END MOVE "O" TO FINI
               END-READ
               IF FINI = "N"
                   IF P-CATEG NOT = "SAISIE"
                       MOVE "O" TO FINI
                   ELSE
                       DISPLAY "   " P-CODE " " P-NOM
                   END-IF
               END-IF
           END-PERFORM
           CLOSE PRODUITS
           STOP RUN.
