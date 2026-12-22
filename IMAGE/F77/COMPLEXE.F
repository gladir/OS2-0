C     COMPLEXE.F - nombres complexes : racines d'une equation du second
C     degre a coefficients reels, module, argument, conjugue, exponentielle.
C
      PROGRAM CMPLXE
      REAL A, B, C, DELTA
      COMPLEX Z1, Z2, Z, W
      A = 1.0
      B = 2.0
      C = 5.0
      DELTA = B * B - 4.0 * A * C
      PRINT *, 'Equation : x**2 + 2x + 5 = 0, discriminant', DELTA
      Z = CSQRT(CMPLX(DELTA, 0.0))
      Z1 = (-B + Z) / (2.0 * A)
      Z2 = (-B - Z) / (2.0 * A)
      WRITE (*, 100) 'Z1', REAL(Z1), AIMAG(Z1)
      WRITE (*, 100) 'Z2', REAL(Z2), AIMAG(Z2)
  100 FORMAT (1X, A, ' = ', F7.3, ' + ', F7.3, ' i')
C     verification : A*Z**2 + B*Z + C doit etre nul
      W = A * Z1 ** 2 + B * Z1 + C
      PRINT *, 'Verification (doit etre 0) :', W
      PRINT *, 'Module de Z1   :', CABS(Z1)
      PRINT *, 'Argument de Z1 :', ATAN2(AIMAG(Z1), REAL(Z1))
      PRINT *, 'Conjugue de Z1 :', CONJG(Z1)
      PRINT *, 'Z1 * Z2        :', Z1 * Z2
C     formule d'Euler : exp(i*pi) = -1
      PRINT *, 'exp(i pi)      :', CEXP((0.0, 3.1415927))
      END
