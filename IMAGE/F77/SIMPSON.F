C     SIMPSON.F - calcul numerique en DOUBLE PRECISION :
C     integrale par la methode de Simpson (fonction passee en argument,
C     EXTERNAL) et racine d'une equation par la methode de Newton.
C
      PROGRAM SIMPSN
      DOUBLE PRECISION SIMPS, F1, F2, X, NEWTON
      EXTERNAL F1, F2
      INTEGER N
      DOUBLE PRECISION PI
      PI = 4.0D0 * DATAN(1.0D0)
      PRINT *, 'Integrale de 0 a 1 de x**2 (exact 1/3) :'
      DO 10 N = 2, 32, 10
         WRITE (*, 100) N, SIMPS(F1, 0.0D0, 1.0D0, N)
   10 CONTINUE
  100 FORMAT (1X, '  N =', I3, F22.16)
      PRINT *, 'Integrale de 0 a pi de sin(x) (exact 2) :'
      WRITE (*, 100) 20, SIMPS(F2, 0.0D0, PI, 20)
C     racine de x**3 - 2x - 5 = 0 (exemple classique de Newton)
      X = NEWTON(2.0D0)
      WRITE (*, 200) X, X**3 - 2*X - 5
  200 FORMAT (/, 1X, 'Newton : x = ', F18.15, '   f(x) = ', E10.3)
      END

C     methode de Simpson sur N intervalles (N pair)
      DOUBLE PRECISION FUNCTION SIMPS(F, A, B, N)
      DOUBLE PRECISION F, A, B, H, S
      INTEGER N, I
      H = (B - A) / N
      S = F(A) + F(B)
      DO 10 I = 1, N - 1
         IF (MOD(I, 2) .EQ. 1) THEN
            S = S + 4.0D0 * F(A + I * H)
         ELSE
            S = S + 2.0D0 * F(A + I * H)
         END IF
   10 CONTINUE
      SIMPS = S * H / 3.0D0
      END

      DOUBLE PRECISION FUNCTION F1(X)
      DOUBLE PRECISION X
      F1 = X * X
      END

      DOUBLE PRECISION FUNCTION F2(X)
      DOUBLE PRECISION X
      F2 = DSIN(X)
      END

C     methode de Newton, avec fonction d'instruction pour f et f'
      DOUBLE PRECISION FUNCTION NEWTON(X0)
      DOUBLE PRECISION X0, X, F, FP, T
      INTEGER K
      F(T) = T**3 - 2.0D0 * T - 5.0D0
      FP(T) = 3.0D0 * T**2 - 2.0D0
      X = X0
      DO 10 K = 1, 50
         X = X - F(X) / FP(X)
         IF (DABS(F(X)) .LT. 1.0D-14) GOTO 20
   10 CONTINUE
   20 NEWTON = X
      END
