@ECHO OFF
REM BOSODB.CMD - base de demonstration du site ASP.NET boso (demande 326)
REM
REM   BOSODB [racine du depot boso] [/NOUVEAU]
REM
REM Racine par defaut : D:\SOURCE\boso, sinon C:\SOURCE\boso (le site est
REM dans Sources\).
REM 1. cree Sources\App_Data\boso.mdf par SQLCMD --createmdf, sauf s'il
REM    existe deja (/NOUVEAU le recree) ;
REM 2. y execute Script\boso.sql du depot boso (Windows-1252 : -f i:1252),
REM    puis C:\SQLDATA\BOSODEMO.SQL (client 001, utilisateur demo) ;
REM 3. ecrit l'alias mssql.gladir.com/boso dans SQLALIAS.INI (a la racine
REM    du lecteur de la base) : la chaine de connexion de Web.config,
REM    server=mssql.gladir.com;database=boso, ouvre alors ce fichier.
SET BOSO=%1
IF "%1"=="" GOTO DEFAUT
IF "%1"=="/NOUVEAU" GOTO DEFAUT
GOTO VERIFIER
:DEFAUT
SET BOSO=D:\SOURCE\boso
IF EXIST D:\SOURCE\boso\Script\boso.sql GOTO VERIFIER
IF EXIST C:\SOURCE\boso\Script\boso.sql SET BOSO=C:\SOURCE\boso
:VERIFIER
IF NOT EXIST %BOSO%\Script\boso.sql GOTO SANSSCRIPT
IF NOT EXIST %BOSO%\Sources\App_Data MD %BOSO%\Sources\App_Data
IF "%1"=="/NOUVEAU" GOTO NOUVEAU
IF "%2"=="/NOUVEAU" GOTO NOUVEAU
IF EXIST %BOSO%\Sources\App_Data\boso.mdf GOTO EXISTE
GOTO CREER
:NOUVEAU
IF EXIST %BOSO%\Sources\App_Data\boso.mdf DEL %BOSO%\Sources\App_Data\boso.mdf
:CREER
ECHO Creation de %BOSO%\Sources\App_Data\boso.mdf
SQLCMD --createmdf=%BOSO%\Sources\App_Data\boso.mdf
SQLCMD -S %BOSO%\Sources\App_Data\boso.mdf -f i:1252 -i %BOSO%\Script\boso.sql
SQLCMD -S %BOSO%\Sources\App_Data\boso.mdf -i C:\SQLDATA\BOSODEMO.SQL
GOTO ALIAS
:EXISTE
ECHO %BOSO%\Sources\App_Data\boso.mdf existe deja (BOSODB /NOUVEAU pour le recreer)
:ALIAS
SQLCMD --alias=mssql.gladir.com/boso=%BOSO%\Sources\App_Data\boso.mdf
ECHO Base prete : administrateur de Web.config, ou CIN 001, demo / demo
GOTO FIN
:SANSSCRIPT
ECHO %BOSO%\Script\boso.sql introuvable : donner la racine du depot boso
:FIN
