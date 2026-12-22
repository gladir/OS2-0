C     MATRICES.F - tableaux a deux dimensions, COMMON et sous-programmes :
C     produit de deux matrices, transposee, tableaux ajustables (A(N,N)).
C
      PROGRAM MATRIC
      INTEGER N
      PARAMETER (N = 3)
      REAL A(N, N), B(N, N), C(N, N)
      INTEGER NOPS
C     bloc COMMON nomme : compteur partage avec les sous-programmes
      COMMON /STATS/ NOPS
      DATA A /1.0, 4.0, 7.0, 2.0, 5.0, 8.0, 3.0, 6.0, 9.0/
      NOPS = 0
      CALL TRANSP(A, B, N)
      CALL PRODUI(A, B, C, N)
      CALL AFFICH('A', A, N)
      CALL AFFICH('B = transposee de A', B, N)
      CALL AFFICH('C = A * B', C, N)
      PRINT *, 'Multiplications effectuees :', NOPS
      END

      SUBROUTINE TRANSP(A, B, N)
      INTEGER N, I, J
      REAL A(N, N), B(N, N)
      DO 10 I = 1, N
         DO 10 J = 1, N
            B(J, I) = A(I, J)
   10 CONTINUE
      END

      SUBROUTINE PRODUI(A, B, C, N)
      INTEGER N, I, J, K, NOPS
      REAL A(N, N), B(N, N), C(N, N), S
      COMMON /STATS/ NOPS
      DO 30 I = 1, N
         DO 20 J = 1, N
            S = 0.0
            DO 10 K = 1, N
               S = S + A(I, K) * B(K, J)
               NOPS = NOPS + 1
   10       CONTINUE
            C(I, J) = S
   20    CONTINUE
   30 CONTINUE
      END

      SUBROUTINE AFFICH(TITRE, M, N)
      CHARACTER*(*) TITRE
      INTEGER N, I, J
      REAL M(N, *)
      WRITE (*, '(/, 1X, A)') TITRE
      DO 10 I = 1, N
         WRITE (*, '(1X, 3F9.2)') (M(I, J), J = 1, N)
   10 CONTINUE
      END
