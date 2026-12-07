10 REM TABLE.BAS - Tables de multiplication (OS2-Zero GW-BASIC)
20 CLS
30 INPUT "Quelle table (1 Ö 12)"; T
40 IF T < 1 OR T > 12 THEN PRINT "Entre 1 et 12, s'il vous plaåt.": GOTO 30
50 PRINT
60 FOR I = 1 TO 12
70   PRINT USING "## x ## = ###"; I; T; I * T
80 NEXT I
90 PRINT
100 INPUT "Une autre table (O/N)"; R$
110 IF R$ = "O" OR R$ = "o" THEN 20
120 END
