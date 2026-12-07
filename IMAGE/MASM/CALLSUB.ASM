; CALLSUB.ASM - PROC/ENDP, CALL/RET, passage des parametres par la pile
; (convention C : l'appelant depile) ; ADD_AB(10, 20) -> 30
; MASM /EXE CALLSUB   puis   CALLSUB
; (exemple d'apres callsub.asm du depot DEV-COOLS)

        .MODEL  SMALL
        .STACK  256

        .DATA
t_res   DB      'ADD_AB(10, 20) = $'
crlf    DB      0Dh, 0Ah, '$'

        .CODE
; ADD_AB NEAR : empile arg2 puis arg1, retourne AX = arg1 + arg2
add_ab  PROC    NEAR
        PUSH    BP
        MOV     BP, SP
        MOV     AX, [BP+4]      ; arg1
        ADD     AX, [BP+6]      ; arg2
        POP     BP
        RET
add_ab  ENDP

main    PROC
        MOV     AX, @DATA
        MOV     DS, AX

        MOV     AX, 20          ; 8086 : pas de PUSH immediat (80186+)
        PUSH    AX
        MOV     AX, 10
        PUSH    AX
        CALL    add_ab
        ADD     SP, 4
        MOV     BX, AX          ; 30

        MOV     AH, 09h
        LEA     DX, t_res
        INT     21h
        MOV     AX, BX          ; afficher les deux chiffres de BX
        MOV     CL, 10
        DIV     CL              ; AL = dizaines, AH = unites
        MOV     BH, AH
        MOV     DL, AL
        ADD     DL, '0'
        MOV     AH, 02h
        INT     21h
        MOV     DL, BH
        ADD     DL, '0'
        MOV     AH, 02h
        INT     21h
        MOV     AH, 09h
        LEA     DX, crlf
        INT     21h

        MOV     AX, 4C00h
        INT     21h
main    ENDP

        END     main
