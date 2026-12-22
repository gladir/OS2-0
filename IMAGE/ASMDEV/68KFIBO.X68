; 68KFIBO.X68 - Suite de Fibonacci sur Motorola 68000 (assembleur ASM68)
;
; Affiche les 30 premiers termes (0 1 1 2 ... 514229) ; boucle DBRA.
; Assembler : ASM68 68KFIBO.X68  -> 68KFIBO.S68 (S-Record, charge en $1000)
; TRAP #15 : D0=3 nombre D1.L, D0=6 caractere D1.B, D0=0 CR LF, D0=9 fin.

        ORG     $1000

start:  MOVEQ   #0,D2           ; a = 0
        MOVEQ   #1,D3           ; b = 1
        MOVEQ   #29,D4          ; 30 termes (DBRA compte jusqu'a -1)
boucle: MOVE.L  D2,D1
        MOVEQ   #3,D0           ; afficher a
        TRAP    #15
        MOVEQ   #32,D1          ; espace
        MOVEQ   #6,D0
        TRAP    #15
        MOVE.L  D2,D5
        ADD.L   D3,D5           ; a + b
        MOVE.L  D3,D2           ; a = b
        MOVE.L  D5,D3           ; b = a + b
        DBRA    D4,boucle
        MOVEQ   #0,D1           ; chaine vide + CR LF
        MOVEQ   #0,D0
        TRAP    #15
        MOVEQ   #9,D0           ; fin du programme
        TRAP    #15

        END     start
