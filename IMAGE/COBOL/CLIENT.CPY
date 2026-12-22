      *****************************************************************
      * CLIENT.CPY - description d'un enregistrement client, incluse
      * par COPY dans COPIE.CBL. Le prefixe :PFX: est remplace par
      * COPY ... REPLACING ==:PFX:== BY ==...==.
      *****************************************************************
       01  :PFX:-CLIENT.
           05  :PFX:-NUMERO     PIC 9(5).
           05  :PFX:-NOM        PIC X(20).
           05  :PFX:-SOLDE      PIC S9(7)V99 COMP-3.
           05  :PFX:-TYPE       PIC X.
               88  :PFX:-PARTICULIER  VALUE "P".
               88  :PFX:-ENTREPRISE   VALUE "E".
