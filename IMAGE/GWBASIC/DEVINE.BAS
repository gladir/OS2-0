10 REM DEVINE.BAS - Devinez le nombre (OS2-Zero GW-BASIC)
20 RANDOMIZE TIMER
30 N = INT(RND * 100) + 1: E = 0
40 CLS: COLOR 14: PRINT "Devinez le nombre entre 1 et 100": COLOR 7
50 INPUT "Votre essai"; P
60 E = E + 1
70 IF P < N THEN PRINT "C'est plus !": GOTO 50
80 IF P > N THEN PRINT "C'est moins !": GOTO 50
90 COLOR 10: PRINT "Bravo ! Trouv‚ en"; E; "essais.": COLOR 7
100 BEEP
110 INPUT "Rejouer (O/N)"; R$
120 IF R$ = "O" OR R$ = "o" THEN 30
130 END
