; 68KHELLO.X68 - Bonjour, monde ! sur Motorola 68000 (assembleur ASM68)
;
; Assembler : ASM68 68KHELLO.X68  -> 68KHELLO.S68 (S-Record, charge en $1000)
;
; Convention d'E/S du simulateur d'Assembler Developer (TRAP #15, Easy68K) :
;   D0=0 : afficher D1.W caracteres en A1 puis CR LF ; D0=9 : fin.

        ORG     $1000

start:  LEA     msg(PC),A1      ; A1 -> message
        MOVE.W  #LONGMSG,D1     ; D1 = longueur
        MOVEQ   #0,D0           ; afficher, avec CR LF
        TRAP    #15
        MOVEQ   #9,D0           ; fin du programme
        TRAP    #15

msg:    DC.B    'Bonjour, monde ! (Motorola 68000)'
finmsg:
LONGMSG EQU     finmsg-msg

        END     start
