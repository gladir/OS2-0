; 386FACT.ASM - Factorielles 1! a 12! en assembleur 80386 (ML, PE32 Win32)
;
; PROC avec parametres, LOCAL et USES ; MUL 32 bits ; macro texte.
; Le code de retour du programme est 12 (ECHO %ERRORLEVEL% dans CMD).
; Assembler et lier : ML 386FACT.ASM   -> 386FACT.EXE (PE32 console)
; Executer          : 386FACT          (directement dans OS2-Zero)

.386
.MODEL FLAT

EXTERN GetStdHandle:PROC
EXTERN WriteFile:PROC
EXTERN ExitProcess:PROC

NMAX    EQU 12

.DATA
hsortie DD 0
ecrit   DD 0
tampon  DB 12 DUP (0)
egal    DB '! = '
crlf    DB 13, 10

.CODE

; Ecrire : ecrit longueur octets a l'adresse adr sur la sortie standard
Ecrire PROC USES EAX ECX EDX adr:DWORD, longueur:DWORD
        INVOKE WriteFile, hsortie, adr, longueur, OFFSET ecrit, 0
Ecrire ENDP

; AffNombre : affiche valeur en decimal (sans signe)
AffNombre PROC USES EAX EBX ECX EDX EDI valeur:DWORD
        MOV EAX, valeur
        MOV EDI, OFFSET tampon
        ADD EDI, 12
        MOV EBX, 10
        XOR ECX, ECX
chiffre:
        XOR EDX, EDX
        DIV EBX
        ADD DL, '0'
        DEC EDI
        MOV [EDI], DL
        INC ECX
        TEST EAX, EAX
        JNZ chiffre
        INVOKE Ecrire, EDI, ECX
AffNombre ENDP

; Factorielle : EAX = n! (iteratif)
Factorielle PROC USES ECX EDX n:DWORD
        LOCAL i:DWORD
        MOV EAX, 1
        MOV i, 1
encore:
        MOV ECX, i
        CMP ECX, n
        JA  fini
        MUL ECX                 ; EDX:EAX = EAX * i
        INC i
        JMP encore
fini:
Factorielle ENDP

start:
        INVOKE GetStdHandle, -11
        MOV hsortie, EAX
        MOV ESI, 1              ; n
suivant:
        INVOKE AffNombre, ESI
        INVOKE Ecrire, OFFSET egal, 4
        INVOKE Factorielle, ESI
        INVOKE AffNombre, EAX
        INVOKE Ecrire, OFFSET crlf, 2
        INC ESI
        CMP ESI, NMAX
        JBE suivant
        INVOKE ExitProcess, NMAX

END start
