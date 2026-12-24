* FACTURE.PRG - facture d'un client : lignes, taxes et total (exemple)
SET TALK OFF
SET PROCEDURE TO OUTILS
PARAMETERS pCode
SELECT 1
USE CLIENTS INDEX CLICODE
SELECT 2
USE PRODUITS INDEX PRODCODE
SELECT 3
USE FACTURES INDEX FACCLI
SET RELATION TO PRODUIT INTO PRODUITS
SELECT 1
IF TYPE("pCode") = "C"
   mCode = pCode
ELSE
   mCode = "C00001"
   CLEAR
   @ 3, 5 SAY "Code du client :" GET mCode PICTURE "!!!!!!"
   READ
ENDIF
SEEK mCode
IF .NOT. FOUND()
   ? "Client inconnu : " + mCode
   RETURN
ENDIF
CLEAR
? "Facture de " + TRIM(PRENOM) + " " + TRIM(NOM)
? TRIM(ADRESSE) + ", " + TRIM(VILLE) + " (" + PROVINCE + ") " + CODEPOST
DO Ligne WITH "=", 70
STORE 0 TO mSous, mTps, mTvq, mTotal, nLignes
SELECT 3
SEEK mCode
DO WHILE CLIENT = mCode .AND. .NOT. EOF()
   mMontant = QUANTITE * PRIX
   ? STR(NUMERO, 6), DTOC(DATE), PRODUITS->DESCRIPT, STR(QUANTITE, 4), STR(mMontant, 10, 2)
   mSous = mSous + mMontant
   nLignes = nLignes + 1
   SKIP
ENDDO
DO Ligne WITH "-", 70
DO Taxes WITH mSous, mTps, mTvq, mTotal
? SPACE(40) + "Sous-total  " + STR(mSous, 10, 2)
? SPACE(40) + "TPS (5 %)   " + STR(mTps, 10, 2)
? SPACE(40) + "TVQ         " + STR(mTvq, 10, 2)
? SPACE(40) + "Total       " + STR(mTotal, 10, 2)
?
? LTRIM(STR(nLignes)) + " ligne(s)."
IF TYPE("pCode") <> "C"
   WAIT
ENDIF
CLOSE DATABASES
SET TALK ON
RETURN
