C     MOYENNE.F - sous-programmes de MULTI.F : la fonction MOYENNE et
C     le sous-programme ECART. Les noms de plus de 6 caracteres sont une
C     extension de F77C (31 caracteres au plus).
C
      REAL FUNCTION MOYENNE(V, N)
      INTEGER N, I
      REAL V(N), S
      S = 0.0
      DO 10 I = 1, N
         S = S + V(I)
   10 CONTINUE
      MOYENNE = S / N
      END

      SUBROUTINE ECART(V, N, M, E)
      INTEGER N, I
      REAL V(N), M, E, S
      S = 0.0
      DO 10 I = 1, N
         S = S + (V(I) - M) ** 2
   10 CONTINUE
      E = SQRT(S / N)
      END
