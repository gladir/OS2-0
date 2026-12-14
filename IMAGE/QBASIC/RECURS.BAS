' RECURS.BAS - procedures SUB et FUNCTION, recursion
' Exemple de Zero QBasic pour OS2-Zero
DECLARE FUNCTION Fact# (N AS INTEGER)
DECLARE FUNCTION Fib& (N AS INTEGER)
DECLARE SUB Hanoi (N AS INTEGER, De AS STRING, Vers AS STRING, Par AS STRING)
DECLARE SUB Echange (A AS INTEGER, B AS INTEGER)

CONST MAXN = 12
DIM SHARED Coups AS LONG

CLS
PRINT "Factorielles (FUNCTION recursive)"
FOR I% = 1 TO MAXN
    PRINT USING "##"; I%;
    PRINT "! ="; Fact#(I%)
NEXT I%
PRINT
PRINT "Suite de Fibonacci :";
FOR I% = 1 TO 15
    PRINT Fib&(I%);
NEXT I%
PRINT
PRINT
PRINT "Tours de Hanoi avec 4 disques :"
Coups = 0
Hanoi 4, "A", "C", "B"
PRINT "Nombre de coups :"; Coups
PRINT
X% = 3: Y% = 8
PRINT "Avant l'echange : X ="; X%; " Y ="; Y%
CALL Echange(X%, Y%)
PRINT "Apres l'echange : X ="; X%; " Y ="; Y%
END

FUNCTION Fact# (N AS INTEGER)
    IF N <= 1 THEN
        Fact# = 1
    ELSE
        Fact# = N * Fact#(N - 1)
    END IF
END FUNCTION

FUNCTION Fib& (N AS INTEGER)
    IF N < 3 THEN Fib& = 1 ELSE Fib& = Fib&(N - 1) + Fib&(N - 2)
END FUNCTION

SUB Hanoi (N AS INTEGER, De AS STRING, Vers AS STRING, Par AS STRING)
    IF N = 0 THEN EXIT SUB
    Hanoi N - 1, De, Par, Vers
    Coups = Coups + 1
    IF N > 2 THEN PRINT "  disque"; N; "de "; De; " vers "; Vers
    Hanoi N - 1, Par, Vers, De
END SUB

SUB Echange (A AS INTEGER, B AS INTEGER)
    T% = A: A = B: B = T%
END SUB
