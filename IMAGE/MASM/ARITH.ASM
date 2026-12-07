; ARITH.ASM - operations arithmetiques ADD, SUB, MUL, DIV
; Les resultats sont affiches en decimal par la procedure ECRNUM.
; MASM /EXE ARITH   puis   ARITH
; (exemple d'apres arith.asm du depot DEV-COOLS)

        .MODEL  SMALL
        .STACK  256

        .DATA
val_a   DW      1234
val_b   DW      56
t_add   DB      '1234 + 56   = $'
t_sub   DB      '1234 - 56   = $'
t_mul   DB      '1234 * 56   = $'
t_div   DB      '1234 / 56   = $'
t_mod   DB      '1234 MOD 56 = $'
crlf    DB      0Dh, 0Ah, '$'

        .CODE
; ECRNUM : afficher AX (0 a 65535) en decimal
ecrnum  PROC    NEAR
        PUSH    AX
        PUSH    BX
        PUSH    CX
        PUSH    DX
        MOV     BX, 10
        XOR     CX, CX
en_div: XOR     DX, DX
        DIV     BX
        PUSH    DX              ; chiffre (de droite a gauche)
        INC     CX
        OR      AX, AX
        JNZ     en_div
en_aff: POP     DX
        ADD     DL, '0'
        MOV     AH, 02h
        INT     21h
        LOOP    en_aff
        MOV     AH, 09h
        LEA     DX, crlf
        INT     21h
        POP     DX
        POP     CX
        POP     BX
        POP     AX
        RET
ecrnum  ENDP

; TEXTE : afficher la chaine (terminee par $) pointee par DX
texte   PROC    NEAR
        MOV     AH, 09h
        INT     21h
        RET
texte   ENDP

main    PROC
        MOV     AX, @DATA
        MOV     DS, AX

        LEA     DX, t_add       ; ADD : 1290
        CALL    texte
        MOV     AX, val_a
        ADD     AX, val_b
        CALL    ecrnum

        LEA     DX, t_sub       ; SUB : 1178
        CALL    texte
        MOV     AX, val_a
        SUB     AX, val_b
        CALL    ecrnum

        LEA     DX, t_mul       ; MUL : DX:AX = 69104 (bas 16 bits : 3568)
        CALL    texte
        MOV     AX, val_a
        MUL     val_b
        CALL    ecrnum

        LEA     DX, t_div       ; DIV : quotient 22
        CALL    texte
        MOV     AX, val_a
        XOR     DX, DX
        DIV     val_b
        CALL    ecrnum

        LEA     DX, t_mod       ; reste : 2
        CALL    texte
        MOV     AX, val_a
        XOR     DX, DX
        DIV     val_b
        MOV     AX, DX
        CALL    ecrnum

        MOV     AX, 4C00h
        INT     21h
main    ENDP

        END     main
