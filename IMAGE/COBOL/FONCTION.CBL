      *****************************************************************
      * FONCTION.CBL - fonctions intrinseques et dates :
      * date et heure courantes (ACCEPT FROM DATE / TIME, FUNCTION
      * CURRENT-DATE), calculs sur les dates (INTEGER-OF-DATE,
      * DATE-OF-INTEGER, jour de la semaine), fonctions numeriques
      * (SQRT, MOD, REM, FACTORIAL, PI, SUM, MEAN, MEDIAN...),
      * conversion de texte (NUMVAL, NUMVAL-C, ORD, CHAR) et
      * arithmetique decimale exacte sur 18 chiffres et plus.
      *****************************************************************
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FONCTION.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  AUJOURDHUI      PIC 9(8).
       01  AUJ-R REDEFINES AUJOURDHUI.
           05  AUJ-AAAA    PIC 9(4).
           05  AUJ-MM      PIC 99.
           05  AUJ-JJ      PIC 99.
       01  HEURE           PIC 9(8).
       01  JOUR-SEM        PIC 9.
       01  NOMS-JOURS      PIC X(56) VALUE
           "Lundi   Mardi   MercrediJeudi   VendrediSamedi  Dimanche".
       01  DATE-ACTUELLE   PIC X(21).
       01  N-JOURS         PIC S9(9).
       01  DATE-FUTURE     PIC 9(8).
       01  E-DATE          PIC 9999/99/99.
       01  E-NUM           PIC -(6)9.9(6).
       01  E-ENT           PIC -(18)9.
       01  GRAND           PIC S9(18).
       01  PRECIS          PIC S9(3)V9(15).
       01  TEXTE-MONTANT   PIC X(14) VALUE " $1,234.56 CR ".
       01  TEXTE-NOMBRE    PIC X(10) VALUE "  -42.5   ".

       PROCEDURE DIVISION.
       DEBUT.
           DISPLAY "--- dates ---"
           ACCEPT AUJOURDHUI FROM DATE YYYYMMDD
           ACCEPT HEURE FROM TIME
           ACCEPT JOUR-SEM FROM DAY-OF-WEEK
           MOVE AUJOURDHUI TO E-DATE
           DISPLAY "Aujourd'hui : " E-DATE " ("
                   NOMS-JOURS ((JOUR-SEM - 1) * 8 + 1 : 8) ")"
           DISPLAY "Heure       : " HEURE (1:2) ":" HEURE (3:2) ":"
                   HEURE (5:2)
           MOVE FUNCTION CURRENT-DATE TO DATE-ACTUELLE
           DISPLAY "CURRENT-DATE: " DATE-ACTUELLE
           COMPUTE N-JOURS = FUNCTION INTEGER-OF-DATE(AUJOURDHUI)
           COMPUTE DATE-FUTURE =
               FUNCTION DATE-OF-INTEGER(N-JOURS + 100)
           MOVE DATE-FUTURE TO E-DATE
           DISPLAY "Dans 100 jours : " E-DATE
           COMPUTE N-JOURS = FUNCTION INTEGER-OF-DATE(20261225)
                           - FUNCTION INTEGER-OF-DATE(19940101)
           DISPLAY "Jours du 1994/01/01 au 2026/12/25 : " N-JOURS
           DISPLAY "Annee bissextile 2024 ? jour 366 = "
                   FUNCTION DAY-OF-INTEGER(
                       FUNCTION INTEGER-OF-DATE(20241231))

           DISPLAY "--- fonctions numeriques ---"
           MOVE FUNCTION SQRT(2) TO E-NUM
           DISPLAY "SQRT(2)       = " E-NUM
           MOVE FUNCTION PI TO E-NUM
           DISPLAY "PI            = " E-NUM
           MOVE FUNCTION E TO E-NUM
           DISPLAY "E             = " E-NUM
           MOVE FUNCTION LOG(10) TO E-NUM
           DISPLAY "LOG(10)       = " E-NUM
           MOVE FUNCTION SIN(FUNCTION PI / 6) TO E-NUM
           DISPLAY "SIN(PI/6)     = " E-NUM
           DISPLAY "MOD(-7, 3)    = " FUNCTION MOD(-7, 3)
           DISPLAY "REM(-7, 3)    = " FUNCTION REM(-7, 3)
           DISPLAY "FACTORIAL(20) = " FUNCTION FACTORIAL(20)
           DISPLAY "SUM(1 2 3 4)  = " FUNCTION SUM(1 2 3 4)
           DISPLAY "MEAN(2 4 9)   = " FUNCTION MEAN(2 4 9)
           DISPLAY "MEDIAN(5 1 9 3) = " FUNCTION MEDIAN(5 1 9 3)
           DISPLAY "INTEGER(-2.5) = " FUNCTION INTEGER(-2.5)
           DISPLAY "INTEGER-PART(-2.5) = " FUNCTION INTEGER-PART(-2.5)
           DISPLAY "ABS(-12.75)   = " FUNCTION ABS(-12.75)

           DISPLAY "--- conversions ---"
           DISPLAY "NUMVAL   : " FUNCTION NUMVAL(TEXTE-NOMBRE)
           DISPLAY "NUMVAL-C : " FUNCTION NUMVAL-C(TEXTE-MONTANT)
           DISPLAY "ORD('A') = " FUNCTION ORD("A")
           DISPLAY "CHAR(98) = " FUNCTION CHAR(98)
           DISPLAY "ORD-MAX(3 9 4) = " FUNCTION ORD-MAX(3 9 4)

           DISPLAY "--- arithmetique decimale exacte ---"
           COMPUTE GRAND = 999999999 * 999999999
           MOVE GRAND TO E-ENT
           DISPLAY "999999999 * 999999999 = " E-ENT
           COMPUTE GRAND = 2 ** 59
           MOVE GRAND TO E-ENT
           DISPLAY "2 ** 59 = " E-ENT
           COMPUTE PRECIS = 1 / 3
           DISPLAY "1 / 3 = " PRECIS
           COMPUTE PRECIS ROUNDED = 2 / 3
           DISPLAY "2 / 3 = " PRECIS " (ROUNDED)"
           COMPUTE PRECIS = 0.1 + 0.2
           DISPLAY "0,1 + 0,2 = " PRECIS
           STOP RUN.
