10 REM FONCTION.BAS - DEF FN, GOSUB, tableaux et chaŒnes
20 DEF FNC(X) = (X - 32) * 5 / 9
30 DIM M$(12)
40 FOR I = 1 TO 12: READ M$(I): NEXT I
50 PRINT "Fahrenheit -> Celsius"
60 FOR F = 0 TO 100 STEP 20
70   PRINT F; "F ="; INT(FNC(F) * 10) / 10; "C"
80 NEXT F
90 PRINT
100 GOSUB 200
110 END
200 REM Sous-programme : les mois en majuscules
210 FOR I = 1 TO 12
220   PRINT LEFT$(M$(I), 3); " ";
230 NEXT I
240 PRINT: PRINT "Le plus long :";
250 L = 0: FOR I = 1 TO 12: IF LEN(M$(I)) > L THEN L = LEN(M$(I)): K = I
260 NEXT I
270 PRINT " "; M$(K); " ("; L; "lettres)"
280 RETURN
300 DATA janvier,fevrier,mars,avril,mai,juin
310 DATA juillet,aout,septembre,octobre,novembre,decembre
