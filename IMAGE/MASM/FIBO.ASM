; FIBO.ASM - les 20 premiers nombres de Fibonacci (boucle LOOP)
; MASM /EXE FIBO   puis   FIBO
; (exemple d'apres fibo.asm du depot DEV-COOLS)

        .MODEL  SMALL
        .STACK  256

        .DATA
titre   DB      'Suite de Fibonacci :', 0Dh, 0Ah, '$'
espace  DB      ' $'
crlf    DB      0Dh, 0Ah, '$'

        .CODE
; ECRNUM : afficher AX en decimal (sans saut de ligne)
ecrnum  PROC    NEAR
        PUSH    AX
        PUSH    BX
        PUSH    CX
        PUSH    DX
        MOV     BX, 10
        XOR     CX, CX
en_div: XOR     DX, DX
        DIV     BX
        PUSH    DX
        INC     CX
        OR      AX, AX
        JNZ     en_div
en_aff: POP     DX
        ADD     DL, '0'
        MOV     AH, 02h
        INT     21h
        LOOP    en_aff
        POP     DX
        POP     CX
        POP     BX
        POP     AX
        RET
ecrnum  ENDP

main    PROC
        MOV     AX, @DATA
        MOV     DS, AX
        MOV     AH, 09h
        LEA     DX, titre
        INT     21h

        XOR     SI, SI          ; fib(n-2) = 0
        MOV     DI, 1           ; fib(n-1) = 1
        MOV     CX, 20          ; 20 nombres
fb_bcl: MOV     AX, SI
        CALL    ecrnum
        MOV     AH, 09h
        LEA     DX, espace
        INT     21h
        MOV     AX, SI          ; fib(n) = fib(n-1) + fib(n-2)
        ADD     AX, DI
        MOV     SI, DI
        MOV     DI, AX
        LOOP    fb_bcl

        MOV     AH, 09h
        LEA     DX, crlf
        INT     21h
        MOV     AX, 4C00h
        INT     21h
main    ENDP

        END     main
