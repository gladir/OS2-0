-- BOSODEMO.SQL - donnees de demonstration du site ASP.NET boso (demande 326)
--
-- A executer par SQLCMD apres le script Script\boso.sql du depot boso
-- (qui cree les 8 tables et y met les langues, les roles et les types
-- d'action) : BOSODB.CMD le fait. Ces donnees appartiennent a OS2-Zero,
-- pas au depot boso :
--   - le compteur ObjectId de bosoconfig (bosomaindata.getCurrId) part
--     de 100, au-dessus des identifiants de boso.sql (sinon le premier
--     objet cree recevrait 1, deja pris par le role ADMIN) ;
--   - un client (CIN 001) et son administrateur, l'utilisateur "demo"
--     (mot de passe "demo", range comme boso le fait : MD5 ecrit par
--     BitConverter.ToString, octets en hexadecimal separes par -) ;
--   - un contenu d'accueil pour ce client.
-- L'administrateur du systeme (sysadmin) n'est pas dans la base : boso
-- le lit dans Web.config (SysAdminLogin, SysAdminPassword).

DECLARE @n int

SELECT @n = COUNT(*) FROM bosoconfig WHERE VariableName = 'ObjectId'
IF @n = 0
  INSERT INTO bosoconfig (VariableName, VariableValue) VALUES ('ObjectId', '100')

SELECT @n = COUNT(*) FROM bosocin WHERE CIN = '001'
IF @n = 0
  INSERT INTO bosocin (CIN, Name, LanguageId, Status, CreateDate, CreateUserId, LastDate, LastUserId)
  VALUES ('001', 'Client de demonstration', 33, 'A', GETDATE(), -1, GETDATE(), -1)

SELECT @n = COUNT(*) FROM bosouser WHERE UserId = 90
IF @n = 0
  INSERT INTO bosouser (UserId, CIN, RoleId, MID, FirstName, LastName, Email, Password, ConfirmSign, Status, LoginCount, CreateDate, CreateUserId, LastDate, LastUserId)
  VALUES (90, '001', 1, 'demo', 'Utilisateur', 'Demo', 'demo@example.com', 'FE-01-CE-2A-7F-BA-C8-FA-FA-ED-7C-98-2A-04-E2-29', '', 'A', 0, GETDATE(), -1, GETDATE(), -1)

SELECT @n = COUNT(*) FROM bosocontent WHERE ContentId = 91
IF @n = 0
  INSERT INTO bosocontent (ContentId, CIN, MID, Name, Description, Status, CreateDate, CreateUserId, LastDate, LastUserId)
  VALUES (91, '001', 'ACCUEIL', 'Accueil', 'Page d''accueil du client de demonstration', 'A', GETDATE(), -1, GETDATE(), -1)
GO

SELECT 'bosolanguage' AS TableName, COUNT(*) AS Lignes FROM bosolanguage
UNION ALL SELECT 'bosorole', COUNT(*) FROM bosorole
UNION ALL SELECT 'bosotypeaction', COUNT(*) FROM bosotypeaction
UNION ALL SELECT 'bosoconfig', COUNT(*) FROM bosoconfig
SELECT 'bosocin' AS TableName, COUNT(*) AS Lignes FROM bosocin
UNION ALL SELECT 'bosouser', COUNT(*) FROM bosouser
UNION ALL SELECT 'bosocontent', COUNT(*) FROM bosocontent
UNION ALL SELECT 'bosolog', COUNT(*) FROM bosolog
GO
