      *****************************************************************
      * TRI.CBL - tri de fichiers avec SORT :
      *  1. SORT ... USING ... GIVING : tri d'un fichier texte par
      *     ville (croissant) puis salaire (decroissant) ;
      *  2. SORT avec INPUT PROCEDURE (RELEASE) et OUTPUT PROCEDURE
      *     (RETURN) : seuls les salaires >= 40000 sont retenus.
      *****************************************************************
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TRI.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EMPLOYES ASSIGN TO "EMPLOYES.TXT"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT TRIES    ASSIGN TO "TRIES.TXT"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT TRAVAIL  ASSIGN TO "TRAVAIL.TMP".

       DATA DIVISION.
       FILE SECTION.
       FD  EMPLOYES.
       01  EMP.
           05  EMP-NOM      PIC X(12).
           05  EMP-VILLE    PIC X(10).
           05  EMP-SALAIRE  PIC 9(6).
       FD  TRIES.
       01  TRIE             PIC X(28).
       SD  TRAVAIL.
       01  TRV.
           05  TRV-NOM      PIC X(12).
           05  TRV-VILLE    PIC X(10).
           05  TRV-SALAIRE  PIC 9(6).

       WORKING-STORAGE SECTION.
       01  DONNEES.
           05  FILLER PIC X(28) VALUE "Tremblay    Quebec    045000".
           05  FILLER PIC X(28) VALUE "Gagnon      Montreal  052000".
           05  FILLER PIC X(28) VALUE "Roy         Quebec    038500".
           05  FILLER PIC X(28) VALUE "Cote        Laval     041000".
           05  FILLER PIC X(28) VALUE "Bouchard    Montreal  036000".
           05  FILLER PIC X(28) VALUE "Gauthier    Quebec    061000".
       01  T-DONNEES REDEFINES DONNEES.
           05  DONNEE PIC X(28) OCCURS 6 TIMES.
       01  I                PIC 9.
       01  FINI             PIC X VALUE "N".
       01  E-SAL            PIC ZZZ,ZZ9.

       PROCEDURE DIVISION.
       PRINCIPAL.
           OPEN OUTPUT EMPLOYES
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 6
               WRITE EMP FROM DONNEE (I)
           END-PERFORM
           CLOSE EMPLOYES

           DISPLAY "1. Tri par ville puis salaire decroissant"
           SORT TRAVAIL
               ON ASCENDING KEY TRV-VILLE
               ON DESCENDING KEY TRV-SALAIRE
               USING EMPLOYES
               GIVING TRIES
           OPEN INPUT TRIES
           PERFORM UNTIL FINI = "O"
               READ TRIES
                   AT END MOVE "O" TO FINI
                   NOT AT END DISPLAY "   " TRIE
               END-READ
           END-PERFORM
           CLOSE TRIES

           DISPLAY "2. Salaires >= 40000, par nom"
           SORT TRAVAIL ON ASCENDING KEY TRV-NOM
               INPUT PROCEDURE IS SELECTION
               OUTPUT PROCEDURE IS AFFICHAGE
           STOP RUN.

       SELECTION SECTION.
       SEL-1.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 6
               MOVE DONNEE (I) TO TRV
               IF TRV-SALAIRE >= 40000
                   RELEASE TRV
               END-IF
           END-PERFORM.

       AFFICHAGE SECTION.
       AFF-1.
           MOVE "N" TO FINI
           PERFORM UNTIL FINI = "O"
               RETURN TRAVAIL
                   AT END MOVE "O" TO FINI
                   NOT AT END
                       MOVE TRV-SALAIRE TO E-SAL
                       DISPLAY "   " TRV-NOM " " E-SAL
               END-RETURN
           END-PERFORM.
