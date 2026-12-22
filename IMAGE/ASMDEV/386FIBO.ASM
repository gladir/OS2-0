; 386FIBO.ASM - Suite de Fibonacci en assembleur 80386 (ML, PE32 Win32)
;
; Affiche les 40 premiers termes (0 1 1 2 ... 63245986) : conversion
; decimale par DIV, boucle LOOP, appels Win32 par INVOKE.
; Assembler et lier : ML 386FIBO.ASM   -> 386FIBO.EXE (PE32 console)
; Executer          : 386FIBO          (directement dans OS2-Zero)

.386
.MODEL FLAT

EXTERN GetStdHandle:PROC
EXTERN WriteFile:PROC
EXTERN ExitProcess:PROC

.DATA
hsortie DD 0                    ; poignee de la sortie standard
ecrit   DD 0
tampon  DB 12 DUP (0)           ; chiffres d'un nombre
espace  DB ' '
crlf    DB 13, 10

.CODE

; AffNombre : affiche valeur en decimal (sans signe), registres preserves
AffNombre PROC USES EAX EBX ECX EDX EDI valeur:DWORD
        MOV EAX, valeur
        MOV EDI, OFFSET tampon
        ADD EDI, 12             ; on remplit le tampon par la fin
        MOV EBX, 10
        XOR ECX, ECX            ; nombre de chiffres
chiffre:
        XOR EDX, EDX
        DIV EBX                 ; EAX = quotient, EDX = reste
        ADD DL, '0'
        DEC EDI
        MOV [EDI], DL
        INC ECX
        TEST EAX, EAX
        JNZ chiffre
        INVOKE WriteFile, hsortie, EDI, ECX, OFFSET ecrit, 0
AffNombre ENDP

start:
        INVOKE GetStdHandle, -11
        MOV hsortie, EAX
        XOR ESI, ESI            ; a = 0
        MOV EBP, 1              ; b = 1
        MOV ECX, 40             ; 40 termes
boucle:
        PUSH ECX
        INVOKE AffNombre, ESI
        INVOKE WriteFile, hsortie, OFFSET espace, 1, OFFSET ecrit, 0
        POP ECX
        MOV EAX, ESI
        ADD EAX, EBP            ; a + b
        MOV ESI, EBP            ; a = b
        MOV EBP, EAX            ; b = a + b
        LOOP boucle
        INVOKE WriteFile, hsortie, OFFSET crlf, 2, OFFSET ecrit, 0
        INVOKE ExitProcess, 0

END start
