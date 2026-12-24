* OUTILS.PRG - procedures communes (SET PROCEDURE TO OUTILS)
PROCEDURE Taxes
PARAMETERS pSous, pTps, pTvq, pTotal
pTps = ROUND(pSous * 0.05, 2)
pTvq = ROUND(pSous * 0.09975, 2)
pTotal = pSous + pTps + pTvq
RETURN

PROCEDURE Ligne
PARAMETERS pCar, pLong
? REPLICATE(pCar, pLong)
RETURN
