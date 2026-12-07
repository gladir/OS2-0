10 REM SPIRALE.BAS - Spirale en haute r‚solution (SCREEN 2, 640 x 200)
20 SCREEN 2: CLS
30 PI = 3.14159
40 X0 = 320: Y0 = 100
50 PSET (X0, Y0)
60 FOR A = 0 TO 30 * PI STEP .05
70   R = A * 2.2
80   LINE -(X0 + R * COS(A), Y0 + R * SIN(A) * .42)
90 NEXT A
100 LOCATE 24, 1: PRINT "Une touche pour finir";
110 A$ = INPUT$(1)
120 SCREEN 0: WIDTH 80
130 END
