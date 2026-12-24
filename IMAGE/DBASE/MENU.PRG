* MENU.PRG - menu de l'application Clients et factures (exemple)
* Lancement : DO MENU
SET TALK OFF
SET PROCEDURE TO OUTILS
DO WHILE .T.
   CLEAR
   @ 1, 18 TO 3, 61 DOUBLE
   @ 2, 23 SAY "Zero dBASE - Clients et factures"
   @ 5, 24 SAY "1. Liste des clients"
   @ 6, 24 SAY "2. Ajouter un client"
   @ 7, 24 SAY "3. Fiche d'un client"
   @ 8, 24 SAY "4. Facture d'un client"
   @ 9, 24 SAY "5. Rapport des soldes"
   @ 10, 24 SAY "6. êtiquettes"
   @ 11, 24 SAY "0. Quitter"
   choix = " "
   @ 13, 24 SAY "Votre choix :" GET choix PICTURE "9"
   READ
   DO CASE
      CASE choix = "1"
         USE CLIENTS INDEX CLINOM
         CLEAR
         LIST OFF CODE, NOM, PRENOM, VILLE, SOLDE
         WAIT
      CASE choix = "2"
         USE CLIENTS INDEX CLINOM, CLICODE, CLIVILLE
         SET FORMAT TO CLIENTS
         APPEND
         CLOSE FORMAT
      CASE choix = "3"
         USE CLIENTS INDEX CLICODE, CLINOM, CLIVILLE
         mCode = SPACE(6)
         CLEAR
         @ 5, 10 SAY "Code du client :" GET mCode PICTURE "!!!!!!"
         READ
         SEEK mCode
         IF FOUND()
            SET FORMAT TO CLIENTS
            EDIT
            CLOSE FORMAT
         ELSE
            @ 7, 10 SAY "Client inconnu : " + mCode
            WAIT
         ENDIF
      CASE choix = "4"
         DO FACTURE
      CASE choix = "5"
         USE CLIENTS INDEX CLIVILLE
         CLEAR
         REPORT FORM CLIENTS
         WAIT
      CASE choix = "6"
         USE CLIENTS INDEX CLINOM
         CLEAR
         LABEL FORM CLIENTS FOR ACTIF
         WAIT
      CASE choix = "0"
         EXIT
   ENDCASE
ENDDO
CLOSE DATABASES
CLEAR
SET TALK ON
RETURN
