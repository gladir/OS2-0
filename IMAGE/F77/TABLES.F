C     TABLES.F - instruction FORMAT : table de multiplication et
C     tableau des puissances (descripteurs I, F, E, A, X, /, repetitions,
C     groupes entre parentheses, liste avec DO implicite).
C
      PROGRAM TABLES
      INTEGER I, J
      REAL X
C     en-tete : 2X puis les nombres 1 a 9 sur 4 positions
      WRITE (*, 100) (J, J = 1, 9)
  100 FORMAT (/, 1X, 'Table de multiplication', //, 5X, 9I4)
      WRITE (*, 110)
  110 FORMAT (5X, 36('-'))
      DO 20 I = 1, 9
         WRITE (*, 120) I, (I * J, J = 1, 9)
  120    FORMAT (1X, I2, ' |', 9I4)
   20 CONTINUE
C     puissances : virgule fixe, exposant et format G
      WRITE (*, 200)
  200 FORMAT (/, 1X, '  N', 6X, 'RACINE', 10X, 'CARRE', 8X, 'INVERSE')
      DO 30 I = 1, 10
         X = REAL(I)
         WRITE (*, 210) I, SQRT(X), X * X, 1.0 / X
  210    FORMAT (1X, I3, F12.6, 2X, E13.6, 2X, G13.6)
   30 CONTINUE
      END
