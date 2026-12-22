; 68KFACT.X68 - Factorielles 1! a 12! sur Motorola 68000 (assembleur ASM68)
;
; MULU ne multiplie que 16 x 16 bits : le sous-programme MUL32 fait un
; produit 32 x 16 bits avec deux MULU (appel par BSR, retour par RTS).
; Assembler : ASM68 68KFACT.X68  -> 68KFACT.S68 (S-Record, charge en $1000)
; TRAP #15 : D0=3 nombre D1.L, D0=1 texte sans CR LF, D0=0 CR LF, D0=9 fin.

        ORG     $1000

start:  LEA     $8000,SP        ; pile
        MOVEQ   #1,D2           ; f = 1
        MOVEQ   #1,D3           ; n = 1
boucle: BSR     MUL32           ; f = f * n
        MOVE.L  D3,D1           ; afficher n
        MOVEQ   #3,D0
        TRAP    #15
        LEA     egal(PC),A1     ; "! = "
        MOVEQ   #4,D1
        MOVEQ   #1,D0
        TRAP    #15
        MOVE.L  D2,D1           ; afficher n!
        MOVEQ   #3,D0
        TRAP    #15
        MOVEQ   #0,D1           ; CR LF
        MOVEQ   #0,D0
        TRAP    #15
        ADDQ.L  #1,D3
        CMPI.L  #13,D3
        BNE     boucle
        MOVEQ   #9,D0           ; fin du programme
        TRAP    #15

; MUL32 : D2.L = D2.L * D3.W (D3 < 65536) ; detruit D6
MUL32:  MOVE.L  D2,D6
        SWAP    D6              ; D6.W = mot de poids fort
        MULU    D3,D6           ; poids fort * n
        SWAP    D6
        CLR.W   D6              ; decale de 16 bits
        MULU    D3,D2           ; poids faible * n
        ADD.L   D6,D2
        RTS

egal:   DC.B    '! = '

        END     start
