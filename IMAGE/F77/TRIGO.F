C     TRIGO.F - fonctions intrinseques : table trigonometrique de 0 a
C     90 degres (SIN, COS, TAN), fonctions DOUBLE PRECISION (DSIN...)
C     et quelques autres intrinseques (ATAN, EXP, LOG, SQRT, NINT).
C
      PROGRAM TRIGO
      INTEGER I
      REAL PI, DEG, RAD
      DOUBLE PRECISION DPI
      PI = 4.0 * ATAN(1.0)
      DPI = 4.0D0 * DATAN(1.0D0)
      WRITE (*, 100)
  100 FORMAT (1X, 'Degres', 6X, 'SIN', 9X, 'COS', 9X, 'TAN', /,
     &        1X, 42('='))
      DO 10 I = 0, 90, 15
         DEG = REAL(I)
         RAD = DEG * PI / 180.0
         IF (I .LT. 90) THEN
            WRITE (*, 110) I, SIN(RAD), COS(RAD), TAN(RAD)
         ELSE
            WRITE (*, 120) I, SIN(RAD), COS(RAD)
         END IF
  110    FORMAT (1X, I5, 3F12.6)
  120    FORMAT (1X, I5, 2F12.6, '      infini')
   10 CONTINUE
      WRITE (*, 200) PI, DPI
  200 FORMAT (/, 1X, 'PI simple precision : ', F12.8,
     &        /, 1X, 'PI double precision : ', F20.16)
      PRINT *, 'DSIN(PI/6)  =', DSIN(DPI / 6.0D0)
      PRINT *, 'EXP(1)      =', EXP(1.0)
      PRINT *, 'LOG(10)     =', LOG(10.0)
      PRINT *, 'LOG10(2)    =', LOG10(2.0)
      PRINT *, 'SQRT(2)     =', SQRT(2.0)
      PRINT *, 'NINT(2.5)   =', NINT(2.5)
      PRINT *, 'ANINT(-1.5) =', ANINT(-1.5)
      PRINT *, 'ASIN(1)*2   =', ASIN(1.0) * 2.0
      END
