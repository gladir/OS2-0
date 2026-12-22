C     FICHSEQ.F - fichier sequentiel formate : OPEN, WRITE, REWIND,
C     READ avec END=, INQUIRE et CLOSE. Le fichier NOTES.DAT est cree
C     dans le repertoire courant puis supprime.
C
      PROGRAM FICSEQ
      CHARACTER*12 NOM
      INTEGER NOTE, I, N, TOTAL, IOS
      LOGICAL EXISTE
      CHARACTER*12 NOMS(5)
      INTEGER NOTES(5)
      DATA NOMS /'Alice', 'Bruno', 'Chloe', 'David', 'Emma'/
      DATA NOTES /15, 12, 18, 9, 14/
C     ecriture
      OPEN (UNIT=10, FILE='NOTES.DAT', STATUS='UNKNOWN', IOSTAT=IOS)
      IF (IOS .NE. 0) THEN
         PRINT *, 'Ouverture impossible, IOSTAT =', IOS
         STOP 1
      END IF
      DO 10 I = 1, 5
         WRITE (10, '(A12, I4)') NOMS(I), NOTES(I)
   10 CONTINUE
C     relecture depuis le debut
      REWIND 10
      N = 0
      TOTAL = 0
   20 READ (10, '(A12, I4)', END=30) NOM, NOTE
      N = N + 1
      TOTAL = TOTAL + NOTE
      WRITE (*, '(1X, I2, 2X, A, I4)') N, NOM, NOTE
      GOTO 20
   30 WRITE (*, '(1X, A, I3, A, F6.2)') 'Eleves :', N,
     &   '   moyenne :', REAL(TOTAL) / N
      CLOSE (10)
      INQUIRE (FILE='NOTES.DAT', EXIST=EXISTE)
      PRINT *, 'NOTES.DAT existe :', EXISTE
C     suppression du fichier
      OPEN (10, FILE='NOTES.DAT', STATUS='OLD')
      CLOSE (10, STATUS='DELETE')
      INQUIRE (FILE='NOTES.DAT', EXIST=EXISTE)
      PRINT *, 'Apres CLOSE (STATUS=DELETE) :', EXISTE
      END
