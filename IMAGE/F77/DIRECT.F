C     DIRECT.F - fichier a acces direct (ACCESS='DIRECT', RECL=) :
C     les enregistrements sont ecrits dans le desordre puis relus par
C     leur numero (REC=). Fichier non formate ARTICLES.DAT, supprime a
C     la fin.
C
      PROGRAM DIRECT
      INTEGER I, CODE, STOCK, IOS
      CHARACTER*16 NOM
      REAL PRIX
      CHARACTER*16 NOMS(4)
      DATA NOMS /'Disquette', 'Clavier', 'Souris', 'Ecran'/
C     un enregistrement : CODE (4) + NOM (16) + PRIX (4) + STOCK (4)
      OPEN (20, FILE='ARTICLES.DAT', ACCESS='DIRECT', RECL=28,
     &      FORM='UNFORMATTED', STATUS='REPLACE')
      DO 10 I = 4, 1, -1
         WRITE (20, REC=I) 100 + I, NOMS(I), 9.95 * I, 10 * I
   10 CONTINUE
      PRINT *, 'Lecture dans l''ordre 2, 4, 1, 3 :'
      DO 20 I = 2, 8, 2
         READ (20, REC=MOD(I, 5)) CODE, NOM, PRIX, STOCK
         WRITE (*, 100) MOD(I, 5), CODE, NOM, PRIX, STOCK
  100    FORMAT (1X, 'REC=', I1, 2X, I4, 2X, A, F8.2, I5)
   20 CONTINUE
C     lecture au-dela de la fin : IOSTAT non nul
      READ (20, REC=10, IOSTAT=IOS) CODE
      PRINT *, 'Enregistrement 10 absent, IOSTAT non nul :', IOS .NE. 0
      CLOSE (20, STATUS='DELETE')
      END
