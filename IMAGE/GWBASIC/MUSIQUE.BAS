10 REM MUSIQUE.BAS - PLAY et SOUND (carte son ou haut-parleur)
20 CLS: PRINT "Au clair de la lune..."
30 PLAY "T120 O3 L4 C C C D E2 D2 C E D D C2"
40 PRINT "Gamme avec SOUND"
50 FOR F = 262 TO 523 STEP 37
60   SOUND F, 3
70 NEXT F
80 PRINT "Fin."
90 END
