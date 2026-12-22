      *****************************************************************
      * FICHTEXT.CBL - fichier texte (ORGANIZATION LINE SEQUENTIAL) :
      * creation avec WRITE, ajout avec OPEN EXTEND, relecture avec
      * READ ... AT END, et FILE STATUS.
      * Le fichier CONTACTS.TXT est cree dans le repertoire courant ;
      * il peut etre lu avec TYPE CONTACTS.TXT.
      *****************************************************************
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FICHTEXT.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT CONTACTS ASSIGN TO "CONTACTS.TXT"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS FS-CONTACTS.

       DATA DIVISION.
       FILE SECTION.
       FD  CONTACTS.
       01  CONTACT-LIGNE.
           05  C-NOM        PIC X(15).
           05  C-PRENOM     PIC X(12).
           05  C-VILLE      PIC X(15).

       WORKING-STORAGE SECTION.
       01  FS-CONTACTS      PIC XX.
       01  FIN-FICHIER      PIC X VALUE "N".
           88  FIN          VALUE "O".
       01  NB-LUS           PIC 999 VALUE 0.

       PROCEDURE DIVISION.
       DEBUT.
           OPEN OUTPUT CONTACTS
           DISPLAY "OPEN OUTPUT : statut " FS-CONTACTS
           MOVE "Tremblay"  TO C-NOM
           MOVE "Jean"      TO C-PRENOM
           MOVE "Quebec"    TO C-VILLE
           WRITE CONTACT-LIGNE
           MOVE "Gagnon"    TO C-NOM
           MOVE "Marie"     TO C-PRENOM
           MOVE "Montreal"  TO C-VILLE
           WRITE CONTACT-LIGNE
           CLOSE CONTACTS

      * Ajout a la fin du fichier
           OPEN EXTEND CONTACTS
           MOVE "Roy"       TO C-NOM
           MOVE "Luc"       TO C-PRENOM
           MOVE "Sherbrooke" TO C-VILLE
           WRITE CONTACT-LIGNE
           CLOSE CONTACTS

      * Relecture
           OPEN INPUT CONTACTS
           PERFORM UNTIL FIN
               READ CONTACTS
                   AT END
                       SET FIN TO TRUE
                   NOT AT END
                       ADD 1 TO NB-LUS
                       DISPLAY NB-LUS " : " C-PRENOM " " C-NOM
                               " (" FUNCTION TRIM(C-VILLE) ")"
               END-READ
           END-PERFORM
           DISPLAY "Statut a la fin : " FS-CONTACTS
           CLOSE CONTACTS

           DISPLAY NB-LUS " contact(s) lu(s)."
           STOP RUN.
