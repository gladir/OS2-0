' GRAPHE.BAS - graphisme SCREEN 12 et SCREEN 13
' Exemple de Zero QBasic pour OS2-Zero
DECLARE SUB Rosace (Cx AS INTEGER, Cy AS INTEGER, R AS INTEGER)
CONST PI = 3.14159265#

SCREEN 12
CLS
LINE (0, 0)-(639, 479), 15, B
FOR I% = 1 TO 15
    CIRCLE (320, 240), I% * 14, I%
NEXT I%
Rosace 120, 120, 80
Rosace 520, 120, 80
Rosace 120, 360, 80
Rosace 520, 360, 80
LOCATE 2, 30: COLOR 14: PRINT "SCREEN 12 : 640 x 480"
LOCATE 29, 25: COLOR 7: PRINT "Appuyez sur une touche...";
SLEEP: K$ = INKEY$  ' SLEEP laisse la touche : INKEY$ la retire

SCREEN 13
FOR Y% = 0 TO 199
    LINE (0, Y%)-(319, Y%), 16 + (Y% MOD 16)
NEXT Y%
FOR I% = 0 TO 99
    X% = 160 + COS(I% * PI / 25) * I% * 0.8
    Y% = 100 + SIN(I% * PI / 25) * I% * 0.8
    CIRCLE (X%, Y%), 4, 32 + (I% MOD 72)
NEXT I%
LOCATE 2, 10: PRINT "SCREEN 13 : 256 couleurs"
SLEEP: K$ = INKEY$  ' SLEEP laisse la touche : INKEY$ la retire
SCREEN 0
PRINT "Fin de la demonstration graphique."

SUB Rosace (Cx AS INTEGER, Cy AS INTEGER, R AS INTEGER)
    FOR A% = 0 TO 23
        T# = A% * PI / 12
        LINE (Cx, Cy)-(Cx + R * COS(T#), Cy + R * SIN(T#)), 1 + A% MOD 15
    NEXT A%
END SUB
