* BONJOUR.PRG - premier programme : variables, boucle, dates
SET TALK OFF
CLEAR
? "Bonjour ! Nous sommes le " + CDOW(DATE()) + " " + DTOC(DATE())
?
i = 1
DO WHILE i <= 5
   ? STR(i, 2) + "  " + REPLICATE("*", i * 2)
   i = i + 1
ENDDO
?
USE CLIENTS
COUNT FOR ACTIF TO nActifs
SUM SOLDE TO nTotal
? "Clients actifs :", nActifs
? "Total des soldes :", nTotal
USE
SET TALK ON
RETURN
