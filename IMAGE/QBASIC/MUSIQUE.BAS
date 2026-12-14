' MUSIQUE.BAS - son avec SOUND et PLAY
' Exemple de Zero QBasic pour OS2-Zero
DECLARE SUB Gamme (Debut AS SINGLE)

CLS
PRINT "Gamme montante (SOUND)"
Gamme 261.63
PRINT "Petit air (PLAY)"
PLAY "T140 O3 L8 C E G > C < G E C4 P8"
PLAY "O3 L8 D F A > D < A F D4 P8"
PLAY "O3 L4 E G > C2"
PRINT "Sirene"
FOR I% = 1 TO 2
    FOR F% = 400 TO 900 STEP 50
        SOUND F%, 1
    NEXT F%
    FOR F% = 900 TO 400 STEP -50
        SOUND F%, 1
    NEXT F%
NEXT I%
PRINT "Termine."

SUB Gamme (Debut AS SINGLE)
    F! = Debut
    FOR I% = 0 TO 7
        SELECT CASE I%
            CASE 2, 6
                Pas! = 2 ^ (1 / 12)
            CASE ELSE
                Pas! = 2 ^ (2 / 12)
        END SELECT
        SOUND F!, 3
        F! = F! * Pas!
    NEXT I%
END SUB
