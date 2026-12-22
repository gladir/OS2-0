      *****************************************************************
      * FACTURE.CBL - calcul d'une facture : quantites, prix, rabais,
      * taxes (COMPUTE ROUNDED) et montants edites (PICTURE avec
      * suppression des zeros, virgule, point decimal, signe et $).
      *****************************************************************
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FACTURE.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
      * Articles de la facture (valeurs initiales par REDEFINES)
       01  ARTICLES-INIT.
           05  FILLER  PIC X(30) VALUE "Clavier 105 touches   00304500".
           05  FILLER  PIC X(30) VALUE "Souris optique        01001250".
           05  FILLER  PIC X(30) VALUE "Ecran VGA 14 pouces   00118999".
           05  FILLER  PIC X(30) VALUE "Disquettes (boite)    02000799".
       01  ARTICLES REDEFINES ARTICLES-INIT.
           05  ARTICLE OCCURS 4 TIMES INDEXED BY IX.
               10  ART-NOM      PIC X(22).
               10  ART-QTE      PIC 9(3).
               10  ART-PRIX     PIC 9(3)V99.
       01  WS-LIGNE           PIC 9(7)V99 COMP-3.
       01  WS-SOUS-TOTAL      PIC S9(7)V99 VALUE ZERO.
       01  WS-RABAIS          PIC S9(7)V99.
       01  WS-TPS             PIC S9(7)V99.
       01  WS-TVQ             PIC S9(7)V99.
       01  WS-TOTAL           PIC S9(7)V99.
       01  TAUX-TPS           PIC V999   VALUE .050.
       01  TAUX-TVQ           PIC V99999 VALUE .09975.
      * Zones d'edition
       01  E-QTE              PIC ZZ9.
       01  E-PRIX             PIC $$$,$$9.99.
       01  E-MONTANT          PIC $$$,$$$,$$9.99.
       01  E-SIGNE            PIC +ZZZ,ZZ9.99.
       01  E-CR               PIC ZZZ,ZZ9.99CR.
       01  E-ETOILES          PIC ***,**9.99.

       PROCEDURE DIVISION.
       DEBUT.
           DISPLAY "Article                Qte       Prix"
                   "        Montant"
           DISPLAY "---------------------- --- ----------"
                   " --------------"
           PERFORM VARYING IX FROM 1 BY 1 UNTIL IX > 4
               COMPUTE WS-LIGNE = ART-QTE (IX) * ART-PRIX (IX)
               ADD WS-LIGNE TO WS-SOUS-TOTAL
               MOVE ART-QTE (IX) TO E-QTE
               MOVE ART-PRIX (IX) TO E-PRIX
               MOVE WS-LIGNE TO E-MONTANT
               DISPLAY ART-NOM (IX) " " E-QTE " " E-PRIX " " E-MONTANT
           END-PERFORM
      * Rabais de 7,5 % arrondi, puis taxes arrondies
           COMPUTE WS-RABAIS ROUNDED = WS-SOUS-TOTAL * 0.075 * -1
           COMPUTE WS-TPS ROUNDED = (WS-SOUS-TOTAL + WS-RABAIS)
                                  * TAUX-TPS
           COMPUTE WS-TVQ ROUNDED = (WS-SOUS-TOTAL + WS-RABAIS)
                                  * TAUX-TVQ
           COMPUTE WS-TOTAL = WS-SOUS-TOTAL + WS-RABAIS
                            + WS-TPS + WS-TVQ
           MOVE WS-SOUS-TOTAL TO E-MONTANT
           DISPLAY "Sous-total                            " E-MONTANT
           MOVE WS-RABAIS TO E-SIGNE
           DISPLAY "Rabais 7,5 %                            " E-SIGNE
           MOVE WS-RABAIS TO E-CR
           DISPLAY "Rabais (notation CR)                    " E-CR
           MOVE WS-TPS TO E-MONTANT
           DISPLAY "TPS 5 %                               " E-MONTANT
           MOVE WS-TVQ TO E-MONTANT
           DISPLAY "TVQ 9,975 %                           " E-MONTANT
           MOVE WS-TOTAL TO E-MONTANT
           DISPLAY "TOTAL                                 " E-MONTANT
           MOVE WS-TOTAL TO E-ETOILES
           DISPLAY "Montant du cheque                       " E-ETOILES
           STOP RUN.
