C     BONJOUR.F - premier programme Fortran 77 pour F77C (OS2-Zero)
C
C     Compiler :  F77C BONJOUR.F            (executable OS/2, LX)
C                 F77C /T:WIN BONJOUR.F     (executable Windows, PE)
C                 F77C /T:DOS BONJOUR.F     (executable MS-DOS, MZ)
C
C     Forme fixe : etiquettes en colonnes 1 a 5, suite en colonne 6,
C     instructions en colonnes 7 a 72, C ou * en colonne 1 : commentaire.
C
      PROGRAM BONJOR
      CHARACTER*20 NOM
      INTEGER N
      PRINT *, 'Bonjour de Fortran 77 !'
      WRITE (*, 100)
  100 FORMAT (1X, 'Votre nom ? ')
      READ (*, '(A)', END=900) NOM
      N = LEN(NOM)
C     longueur utile : sans les blancs de fin
   10 IF (N .GT. 1 .AND. NOM(N:N) .EQ. ' ') THEN
         N = N - 1
         GOTO 10
      END IF
      WRITE (*, 200) NOM(1:N), N
  200 FORMAT (1X, 'Bonjour, ', A, ' (', I2, ' lettres)')
  900 CONTINUE
      END
