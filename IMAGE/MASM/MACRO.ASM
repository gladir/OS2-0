; MACRO.ASM - macros MACRO/ENDM avec LOCAL, expansion multiple
; MASM /EXE MACRO   puis   MACRO
; (exemple d'apres macro.asm du depot DEV-COOLS)

        .MODEL  SMALL
        .STACK  256

; -- AFFICHE : afficher la chaine (terminee par $) dont l'adresse est en DX
AFFICHE MACRO
        MOV     AH, 09h
        INT     21h
        ENDM

; -- ABS_AX : valeur absolue de AX dans AX
ABS_AX  MACRO
        LOCAL   positif
        OR      AX, AX
        JNS     positif
        NEG     AX
positif:
        ENDM

; -- CHIFFRE : afficher AL (0 a 9) comme un chiffre
CHIFFRE MACRO
        MOV     DL, AL
        ADD     DL, '0'
        MOV     AH, 02h
        INT     21h
        ENDM

        .DATA
t_abs   DB      'ABS(-5) = $'
t_abs2  DB      0Dh, 0Ah, 'ABS(7)  = $'
t_xchg  DB      0Dh, 0Ah, 'XCHG    : AX = $'
t_fin   DB      0Dh, 0Ah, 'Macros developpees : AFFICHE, ABS_AX, CHIFFRE', 0Dh, 0Ah, '$'

        .CODE
main    PROC
        MOV     AX, @DATA
        MOV     DS, AX

        LEA     DX, t_abs
        AFFICHE
        MOV     AX, 0FFFBh      ; -5
        ABS_AX
        CHIFFRE

        LEA     DX, t_abs2
        AFFICHE
        MOV     AX, 7
        ABS_AX                  ; deuxieme expansion : etiquette LOCAL distincte
        CHIFFRE

        LEA     DX, t_xchg
        AFFICHE
        MOV     AX, 1
        MOV     BX, 9
        XCHG    AX, BX
        CHIFFRE

        LEA     DX, t_fin
        AFFICHE
        MOV     AX, 4C00h
        INT     21h
main    ENDP

        END     main
