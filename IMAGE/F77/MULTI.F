C     MULTI.F - programme en plusieurs fichiers : MOYENNE et ECART
C     sont dans MOYENNE.F, que F77C trouve seul (nom de la fonction
C     + .F, dans le repertoire du source ou les repertoires /I:). On
C     peut aussi donner les deux fichiers : F77C MULTI.F MOYENNE.F
C
      PROGRAM MULTI
      INTEGER N
      PARAMETER (N = 8)
      REAL V(N), M, E, MOYENNE
      DATA V /12.0, 15.5, 9.0, 11.0, 17.5, 13.0, 10.5, 14.0/
      M = MOYENNE(V, N)
      CALL ECART(V, N, M, E)
      WRITE (*, 100) N, M, E
  100 FORMAT (1X, I2, ' valeurs, moyenne ', F6.2, ', ecart type ', F6.3)
      END
