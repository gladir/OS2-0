' NOMBRES.BAS - SELECT CASE, DO/LOOP, IF en bloc, TYPE
' Exemple de Zero QBasic pour OS2-Zero
TYPE Stat
    Pairs AS INTEGER
    Premiers AS INTEGER
    Somme AS LONG
END TYPE

DIM S AS Stat
DIM Nom$(1 TO 5)
Nom$(1) = "petit": Nom$(2) = "moyen": Nom$(3) = "grand"

CLS
PRINT "Classement des nombres de 1 a 20"
PRINT STRING$(40, "-")
N% = 0
DO
    N% = N% + 1
    SELECT CASE N%
        CASE 1 TO 5
            T$ = Nom$(1)
        CASE 6, 7, 8, 9, 10
            T$ = Nom$(2)
        CASE IS > 10
            T$ = Nom$(3)
    END SELECT
    IF N% MOD 2 = 0 THEN
        P$ = "pair"
        S.Pairs = S.Pairs + 1
    ELSEIF N% MOD 3 = 0 THEN
        P$ = "multiple de 3"
    ELSE
        P$ = "impair"
    END IF
    Premier% = -1
    IF N% < 2 THEN Premier% = 0
    D% = 2
    DO WHILE D% * D% <= N%
        IF N% MOD D% = 0 THEN Premier% = 0: EXIT DO
        D% = D% + 1
    LOOP
    IF Premier% THEN S.Premiers = S.Premiers + 1: P$ = P$ + ", premier"
    S.Somme = S.Somme + N%
    PRINT USING "##"; N%;
    PRINT " : "; T$; TAB(16); P$
LOOP UNTIL N% >= 20
PRINT STRING$(40, "-")
PRINT "Pairs :"; S.Pairs; " Premiers :"; S.Premiers; " Somme :"; S.Somme
