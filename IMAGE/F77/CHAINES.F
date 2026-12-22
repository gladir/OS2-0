C     CHAINES.F - type CHARACTER : sous-chaines, concatenation //,
C     LEN, INDEX, ICHAR, CHAR, comparaisons lexicales et fonction de
C     type CHARACTER*(*).
C
      PROGRAM CHAINE
      CHARACTER*30 PHRASE, MOT
      CHARACTER*30 MAJUSC
      CHARACTER*1 C
      INTEGER I, N, NBVOY
      PHRASE = 'Fortran est toujours vivant'
      PRINT *, 'Phrase       : ', PHRASE
      PRINT *, 'Longueur     : ', LEN(PHRASE)
      PRINT *, 'Mot 1        : ', PHRASE(1:7)
      PRINT *, 'Position de "toujours" : ', INDEX(PHRASE, 'toujours')
C     sous-chaine a gauche d'une affectation
      MOT = PHRASE
      MOT(1:7) = 'FORTRAN'
      PRINT *, 'Modifiee     : ', MOT
      PRINT *, 'Majuscules   : ', MAJUSC(PHRASE)
C     compter les voyelles
      NBVOY = 0
      DO 10 I = 1, LEN(PHRASE)
         C = PHRASE(I:I)
         IF (INDEX('aeiouyAEIOUY', C) .GT. 0) NBVOY = NBVOY + 1
   10 CONTINUE
      PRINT *, 'Voyelles     : ', NBVOY
C     concatenation et codes des caracteres
      N = ICHAR('A')
      PRINT *, 'Code de A    : ', N, ', suivant : ', CHAR(N + 1)
      PRINT *, 'Concatene    : ', 'OS2' // '-' // 'Zero'
      PRINT *, 'LLT(ABC,ABD) : ', LLT('ABC', 'ABD')
      END

C     conversion en majuscules (resultat de longueur variable)
      CHARACTER*(*) FUNCTION MAJUSC(S)
      CHARACTER*(*) S
      INTEGER I, K
      MAJUSC = S
      DO 10 I = 1, MIN(LEN(S), LEN(MAJUSC))
         K = ICHAR(S(I:I))
         IF (K .GE. ICHAR('a') .AND. K .LE. ICHAR('z'))
     &      MAJUSC(I:I) = CHAR(K - 32)
   10 CONTINUE
      END
