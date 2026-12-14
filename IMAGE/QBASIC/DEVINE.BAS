' DEVINE.BAS - jeu : deviner un nombre
' Exemple de Zero QBasic pour OS2-Zero
RANDOMIZE TIMER
CLS
PRINT "Je pense a un nombre entre 1 et 100."
Secret% = INT(RND * 100) + 1
Essais% = 0
DO
    INPUT "Votre proposition"; N%
    Essais% = Essais% + 1
    SELECT CASE N%
        CASE IS < Secret%
            PRINT "  Trop petit."
        CASE IS > Secret%
            PRINT "  Trop grand."
        CASE ELSE
            PRINT "  Bravo ! Trouve en"; Essais%; "essais."
    END SELECT
LOOP UNTIL N% = Secret%
LINE INPUT "Votre nom : "; Nom$
IF Nom$ = "" THEN Nom$ = "joueur"
PRINT "Au revoir, "; Nom$; "."
END
