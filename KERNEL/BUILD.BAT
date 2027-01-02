@ECHO OFF
REM BUILD.BAT - Construit OS/2-0 et le CD-ROM amorcable IMAGE\OS2CD.ISO
REM (a lancer depuis le dossier KERNEL, Free Pascal dans le PATH)
IF NOT EXIST ..\BUILD\CD\NUL MD ..\BUILD
IF NOT EXIST ..\BUILD\CD\NUL MD ..\BUILD\CD
ECHO == Outils (Free Pascal)
fpc -O1 -FE..\BUILD ..\TOOLS\OS2PC.PAS
IF ERRORLEVEL 1 GOTO ERREUR
fpc -FE..\BUILD ..\TOOLS\MAKEISO.PAS
IF ERRORLEVEL 1 GOTO ERREUR
REM MKPAK : archive UNIPASCL.PAK du dossier UNIPASCAL (UniPascal Administration l'extrait)
REM MKPAK /Z : archive compressee (UPAK version 2, flux zlib) : CARTOGRA.PAK,
REM cartes de Cartographium du CD d'installation, depliees par INSTALL
fpc -FE..\BUILD ..\TOOLS\MKPAK.PAS
IF ERRORLEVEL 1 GOTO ERREUR
REM IPFC : compilateur IPF -> .INF (documents en ligne lus par VIEW)
fpc -FE..\BUILD ..\TOOLS\IPFC.PAS
IF ERRORLEVEL 1 GOTO ERREUR
REM MKZEXE : compresse les programmes .EXE de plus de 100 Ko (102400 octets) du
REM CD-ROM (755000 avant la demande 64, puis 300000), sauf SQLCMD.EXE
REM (format OS2Z, decompresse par le noyau au chargement ; jamais les DLL)
fpc -FE..\BUILD ..\TOOLS\MKZEXE.PAS
IF ERRORLEVEL 1 GOTO ERREUR
ECHO == Noyau (OS2PC)
..\BUILD\OS2PC -COS2BOOT OS2BOOT.PAS ..\BUILD\CD\OS2BOOT
IF ERRORLEVEL 1 GOTO ERREUR
..\BUILD\OS2PC -COS2LDR OS2LDR.PAS ..\BUILD\CD\OS2LDR
IF ERRORLEVEL 1 GOTO ERREUR
REM (logo de l'ecran de demarrage : tableaux SplPal et SplLogo dans OS2KRNL.PAS, ecrits par TOOLS\MKLOGO.PY)
REM (OS2KRNL : console serie COM1 pour la console serie d'AWS EC2, CMD.EXE a la premiere touche recue)
..\BUILD\OS2PC -COS2KRNL OS2KRNL.PAS ..\BUILD\CD\OS2KRNL
IF ERRORLEVEL 1 GOTO ERREUR
ECHO == Commandes (OS2PC -COS2)
REM (dont les jeux KLONDIKE.PAS, ECHECS.PAS, MAHJONGG.PAS, SUDOKU.PAS, OTHELLO.PAS, TILEMAN.PAS,
REM HEX2048.PAS, BACKGAM.PAS, POKER.PAS, BILLARD.PAS, CHECKERS.PAS, YATHZEE.PAS, BATTLE.PAS, POWER4.PAS, SOKOBAN.PAS,
REM BACCARAT.PAS, HANOIS.PAS, BABY.PAS, 421.PAS, CENTIPED.PAS, ASTEROID.PAS, BADUGI.PAS, TTT.PAS
REM BASEBALL.PAS, EXCAVAT.PAS, PINBALL.PAS, BARBU.PAS, BREAKOUT.PAS, BATAILLE.PAS, INVADERS.PAS,
REM FREECELL.PAS, MISSILE.PAS, L25.PAS, BUBBLE.PAS, BLACKJAK.PAS, BLOX.PAS, GOLF.PAS,
REM FROGGER.PAS, HANGMAN.PAS, LIGHTS.PAS, LUNAR.PAS, BOSTON.PAS, CANNONBA.PAS, BINGO.PAS,
REM CRAPS.PAS, ROULETTE.PAS, XIANGQI.PAS, TTT3D.PAS, PATIENCE.PAS, PLOMBIER.PAS, SOCCER.PAS, 747.PAS, ANAGRAM.PAS
REM 1942.PAS (Aviation de 1942, produit 1942.EXE), KENO.PAS (Keno), LODERUNN.PAS (Coureur de filons)
REM ARRAYP.PAS (Casse-tete de fleches)
REM MARSIEN.PAS (Les bulles du marsien)
REM LORENZO.PAS (Lorenzo, plateformes a defilement horizontal, 8 mondes de 4 niveaux)
REM SPACE.PAS (ZeroSpace, combat de vaisseaux seul ou en ligne, produit SPACE.EXE)
REM et APOCAL.PAS (L'Apocalypse des Smilings, tir a la premiere personne a la peinture, produit APOCAL.EXE)
REM du dossier Jeux,
REM DIGAUDIO.PAS, Audio numerique, MP3PLAY.PAS, Lecteur MP3 (tout en un fichier,
REM exemple IMAGE\MUSIQUE\*.MP3), et NOTATOR.PAS, Notator for OS2-Zero (porte
REM d'OFFICE-0, exemples .SON et .MID de IMAGE\NOTATOR), du dossier Multimedia, TASKMGR.PAS,
REM Gestionnaire des taches, du dossier Systeme OS2-Zero, BROWSER.PAS,
REM Navigateur Web, du bureau et du dossier Systeme OS2-Zero (les dossiers Productivite, Jeux,
REM Multimedia et Loisirs sont sur le bureau), PASDEV.PAS,
REM Pascal Developer, et GETSRC.PAS, Telecharger le code source d'OS2-Zero (GitHub), du dossier
REM Developer Kit, CALC.PAS, Calculatrice, et
REM EXPLORER.PAS, Explorateur OS2-Zero, et OUTLINK.PAS, Outlink (client de messagerie
REM porte d'OFFICE-0 : IMAP, POP3, SMTP par TCPIP32.DLL et TLS32.DLL), du dossier Productivite)
REM WORDIUM.PAS, WorDium (traitement de texte porte de WORD.PAS d'OFFICE-0 : DOCX, DOC, PDF,
REM GAT du MonsterBook, correcteur d'orthographe), est aussi dans le dossier Productivite,
REM comme EXCELSIO.PAS, Excelsior (tableur porte d'EXCEL.PAS d'OFFICE-0 : XLC, XLS, XLSX)
REM VOITURE.PAS, Test de conduite (simulateur de conduite vu du siege du conducteur :
REM six modeles imaginaires, retroviseur, circulation, police et radar), du dossier Loisirs
REM (APPS\PAINT.PAS, Paint porte de Pasdows 95, utilise les AnsiString, Int64, PByte,
REM tableaux dynamiques et Try/Except de Free Pascal, qu'OS2PC accepte)
REM Programmes de la racine, dont SQLCMD.PAS (bases .MDF) et PF.PAS (PascalFlow)
REM et VP.PAS (Visual Pascal, qui compile ses programmes avec OS2PC.EXE dans OS/2-0)
FOR %%F IN (..\*.PAS) DO ..\BUILD\OS2PC -Q %%F ..\BUILD\CD\%%~nF.EXE
ECHO == Paint (OS2PC : APPS\PAINT.PAS, porte de Pasdows 95)
..\BUILD\OS2PC -Q ..\APPS\PAINT.PAS ..\BUILD\CD\PAINT.EXE
IF ERRORLEVEL 1 GOTO ERREUR
ECHO == Loisirs (OS2PC : APPS\ASTROMAN.PAS et APPS\REVES.PAS, portes du depot Mystix)
REM Astromancie (interpretation de l'astrologie) et Onirologie (interpretation des reves),
REM dossier Loisirs du bureau
..\BUILD\OS2PC -Q ..\APPS\ASTROMAN.PAS ..\BUILD\CD\ASTROMAN.EXE
IF ERRORLEVEL 1 GOTO ERREUR
..\BUILD\OS2PC -Q ..\APPS\REVES.PAS ..\BUILD\CD\REVES.EXE
IF ERRORLEVEL 1 GOTO ERREUR
REM Generateur de mots croises (d'apres CROSSGEN.PAS du depot VIE), dossier Loisirs
..\BUILD\OS2PC -Q ..\APPS\CROSSGEN.PAS ..\BUILD\CD\CROSSGEN.EXE
IF ERRORLEVEL 1 GOTO ERREUR
REM Generateur de Sodoku (d'apres GSODOKU.PAS du depot VIE), dossier Loisirs
..\BUILD\OS2PC -Q ..\APPS\GSODOKU.PAS ..\BUILD\CD\GSODOKU.EXE
IF ERRORLEVEL 1 GOTO ERREUR
REM Generateur de labyrinthe (d'apres MAKEMAZE.PAS du depot VIE), dossier Loisirs
..\BUILD\OS2PC -Q ..\APPS\MAKEMAZE.PAS ..\BUILD\CD\MAKEMAZE.EXE
IF ERRORLEVEL 1 GOTO ERREUR
REM Generateur de Fractal, dossier Loisirs
..\BUILD\OS2PC -Q ..\APPS\FRACTAL.PAS ..\BUILD\CD\FRACTAL.EXE
IF ERRORLEVEL 1 GOTO ERREUR
REM Cuisiner (APPS\CUISINE.PAS), recettes de la section Cuisine de gladir.com,
REM recettes personnelles, liste d'epicerie, convertisseur et minuterie ; texte
REM et vignettes dans le source (TOOLS\MKCUISIN.PY), dossier Loisirs
..\BUILD\OS2PC -Q ..\APPS\CUISINE.PAS ..\BUILD\CD\CUISINE.EXE
IF ERRORLEVEL 1 GOTO ERREUR
REM Mariage (APPS\MARIAGE.PAS), planification d'un mariage : etapes et leur
REM statut, ceremonie, faire-part, tenues, repas, invites, budget,
REM prestataires et jour J (fichier .MAR), dossier Loisirs
..\BUILD\OS2PC -Q ..\APPS\MARIAGE.PAS ..\BUILD\CD\MARIAGE.EXE
IF ERRORLEVEL 1 GOTO ERREUR
REM Cadre de Bloc (APPS\CADBLOC.PAS), portage de LEOCAD.PAS du depot
REM CloneDRAW : modeles de briques en 3D (LDraw .LDR, .MPD, pieces .DAT),
REM dossier Loisirs ; pieces et plans IMAGE\CADBLOC dans C:\CADBLOC (plus bas)
..\BUILD\OS2PC -Q ..\APPS\CADBLOC.PAS ..\BUILD\CD\CADBLOC.EXE
IF ERRORLEVEL 1 GOTO ERREUR
REM Piscine (APPS\PISCINE.PAS) : vue aerienne de la piscine, proprietes
REM (forme, dimensions, temperature exterieure, pompe, thermopompe...), arbre
REM des entretiens (chlore, pH...) et consommation electrique theorique
REM (fichier .PSC), dossier Loisirs ; exemples IMAGE\PISCINE dans C:\PISCINE
..\BUILD\OS2PC -Q ..\APPS\PISCINE.PAS ..\BUILD\CD\PISCINE.EXE
IF ERRORLEVEL 1 GOTO ERREUR
REM AutraCAD (APPS\AUTRACAD.PAS), portage d'AUTOCAD.PAS du depot CloneDRAW :
REM dessin assiste par ordinateur en 2D (DWG, DXF, SVG, Visio, AutoLISP),
REM dossier Productivite ; dessins d'exemple IMAGE\AUTRACAD dans C:\AUTRACAD
..\BUILD\OS2PC -Q ..\APPS\AUTRACAD.PAS ..\BUILD\CD\AUTRACAD.EXE
IF ERRORLEVEL 1 GOTO ERREUR
REM Compteur Geiger (APPS\GEIGER.PAS), dossier Urgence : compteurs GQ
REM GMC-300E, GMC-500+, GMC-600 PRO... par USB (CH340, FTDI) ou port serie,
REM cadran et echelle des dangers, graphe, alarmes, journal CSV
..\BUILD\OS2PC -Q ..\APPS\GEIGER.PAS ..\BUILD\CD\GEIGER.EXE
IF ERRORLEVEL 1 GOTO ERREUR
ECHO == Science (OS2PC : APPS\ASTRO.PAS, SIMUPLAN.PAS, CS3DA.PAS, ELEMENTS.PAS et CHEMDRAW.PAS)
REM Astronomie et Simulateur de planete (depot Axtro), Anatomie 3D du systeme
REM circulatoire (depot BIOLOGIE-0), Table des elements et Dessin de chimie
REM (depot QCHIMIE), dossier Science du bureau
FOR %%B IN (ASTRO SIMUPLAN CS3DA ELEMENTS CHEMDRAW) DO ..\BUILD\OS2PC -Q ..\APPS\%%B.PAS ..\BUILD\CD\%%B.EXE
IF NOT EXIST ..\BUILD\CD\CHEMDRAW.EXE GOTO ERREUR
COPY /Y ..\APPS\HUMAN.C3D ..\BUILD\CD\ > NUL
COPY /Y ..\APPS\PHYSIO.CFG ..\BUILD\CD\ > NUL
ECHO == Productivite et Developer Kit (OS2PC : APPS\MAXIMIZE.PAS, SIMPLY.PAS, ACROBAT.PAS, NEWS.PAS, POWERPNT.PAS, NOTEPAD.PAS et OS2DBG.PAS)
REM Maximilien CRM, Sample Accounting, Acrodoc, News Master et PresentPoint
REM (depot OFFICE-0) et le Bloc-notes (Pasdows 95), dossier Productivite du
REM bureau ; OS2-Zero Debugger, dossier Developer Kit
FOR %%B IN (MAXIMIZE SIMPLY ACROBAT NEWS POWERPNT NOTEPAD OS2DBG) DO ..\BUILD\OS2PC -Q ..\APPS\%%B.PAS ..\BUILD\CD\%%B.EXE
IF NOT EXIST ..\BUILD\CD\POWERPNT.EXE GOTO ERREUR
IF NOT EXIST ..\BUILD\CD\NOTEPAD.EXE GOTO ERREUR
IF NOT EXIST ..\BUILD\CD\OS2DBG.EXE GOTO ERREUR
ECHO == CorailDRAW (OS2PC : APPS\CORELDRW.PAS)
REM CorailDRAW : dessin vectoriel porte du depot CloneDRAW (menus, boutons,
REM champs de saisie et boites de PM), dossier Productivite du bureau
..\BUILD\OS2PC -Q ..\APPS\CORELDRW.PAS ..\BUILD\CD\CORELDRW.EXE
IF NOT EXIST ..\BUILD\CD\CORELDRW.EXE GOTO ERREUR
ECHO == PhotoEditor (OS2PC : APPS\PSP.PAS)
REM PhotoEditor : retouche d'images portee du depot CloneDRAW (menus,
REM boutons, champs de saisie et boites de PM), dossier Productivite
..\BUILD\OS2PC -Q ..\APPS\PSP.PAS ..\BUILD\CD\PSP.EXE
IF NOT EXIST ..\BUILD\CD\PSP.EXE GOTO ERREUR
REM nom 8.3 sur le CD-ROM (ISO 9660 niveau 1)
IF EXIST ..\BUILD\CD\LAUNCHPAD.EXE MOVE /Y ..\BUILD\CD\LAUNCHPAD.EXE ..\BUILD\CD\LAUNCHPD.EXE > NUL
REM Machine virtuelle Java (JVM.PAS, portage de JVM.PAS du depot DEV-COOLS,
REM compilee par la boucle des *.PAS) : livree aussi sous le nom JAVA.EXE
REM ("java Classe", "java -jar x.jar") ; exemples compiles (DEMOS.JAR, classes
REM produites par JAVAC.PAS) et sources (*.JAV) dans C:\JAVADEMO
IF EXIST ..\BUILD\CD\JVM.EXE COPY /Y ..\BUILD\CD\JVM.EXE ..\BUILD\CD\JAVA.EXE > NUL
IF NOT EXIST ..\BUILD\CD\JAVADEMO\NUL MD ..\BUILD\CD\JAVADEMO
COPY ..\IMAGE\JAVADEMO\*.* ..\BUILD\CD\JAVADEMO > NUL
ECHO == OS2PC.EXE (compilateur natif : OS2PC.PAS compile par OS2PC) et exemples de Pascal Developer
..\BUILD\OS2PC -Q ..\TOOLS\OS2PC.PAS ..\BUILD\CD\OS2PC.EXE
IF ERRORLEVEL 1 GOTO ERREUR
COPY ..\IMAGE\EXEMPLES\*.PAS ..\BUILD\CD > NUL
REM BMP : PAYSAGE.BMP (PAINT), FONDOS2.BMP et TUILE.BMP (arriere-plan du bureau,
REM onglet Arriere-plan de PMSHELL : image etiree ou en mosaique)
COPY ..\IMAGE\EXEMPLES\*.BMP ..\BUILD\CD > NUL
COPY ..\IMAGE\EXEMPLES\*.GAT ..\BUILD\CD > NUL
COPY ..\IMAGE\EXEMPLES\*.PDF ..\BUILD\CD > NUL
COPY ..\IMAGE\EXEMPLES\*.XLC ..\BUILD\CD > NUL
COPY ..\IMAGE\EXEMPLES\REVE.TXT ..\BUILD\CD > NUL
REM exemples de Pascal Developer : 60 programmes Pascal commentes (IMAGE\PASCAL)
REM dans C:\PASCAL, listes par Fichier -> Exemples de PASDEV.EXE
REM (demande 238) 56LINUX.PAS et 57LNXCRT.PAS : programmes pour Linux, a compiler
REM par OS2PC -CLINUX32 ou -CLINUX64 (ELF sans extension, lance par ELFRUN)
REM (demande 242) 58MACOS.PAS : programme pour macOS, a compiler par OS2PC
REM -CMACOS64 (Mach-O x86-64 sans extension, execute par MACHORUN.EXE)
REM (demande 253) 59MACARM.PAS : programme pour macOS ARM, a compiler par OS2PC
REM -CMACOSARM64 (Mach-O arm64 signe ad hoc, execute par MACHORUN.EXE)
REM (demandes 259 et 264) 60ANDROI.PAS : programme pour Android ARM64, a
REM compiler par OS2PC -CANDROID64 (ELF64 aarch64 PIE, execute par MACHORUN.EXE)
IF NOT EXIST ..\BUILD\CD\PASCAL\NUL MD ..\BUILD\CD\PASCAL
COPY ..\IMAGE\PASCAL\*.PAS ..\BUILD\CD\PASCAL > NUL
ECHO == Bibliotheques DOSCALLS.DLL, FKA.DLL, HPFS.IFS, NTFS.IFS, VIOCALLS.DLL, MOUCALLS.DLL, NLS.DLL, KBDCALLS.DLL, MONCALLS.DLL, MSG.DLL, NAMPIPES.DLL, SESMGR.DLL, QUECALLS.DLL, SPOOLCP.DLL, RMINFO.DLL, OS2SM.DLL, HELPMGR.DLL, LIBUNI.DLL, PMDRAG.DLL, PMWIN.DLL, PMGPI.DLL, PMMERGE.DLL, PMPIC.DLL, PMSHAPI.DLL, PMSPL.DLL, PMVIOP.DLL, API16.DLL, PMWP.DLL et PMCTLS.DLL
..\BUILD\OS2PC -Q ..\DLL\DOSCALLS.PAS ..\BUILD\CD\DOSCALLS.DLL
IF ERRORLEVEL 1 GOTO ERREUR
..\BUILD\OS2PC -Q ..\DLL\TESTDOS.PAS ..\BUILD\CD\TESTDOS.EXE
..\BUILD\OS2PC -Q ..\DLL\FKA.PAS ..\BUILD\CD\FKA.DLL
IF ERRORLEVEL 1 GOTO ERREUR
..\BUILD\OS2PC -Q ..\DLL\TESTFKA.PAS ..\BUILD\CD\TESTFKA.EXE
..\BUILD\OS2PC -Q ..\DLL\HPFS.PAS ..\BUILD\CD\HPFS.IFS
..\BUILD\OS2PC -Q ..\DLL\NTFS.PAS ..\BUILD\CD\NTFS.IFS
REM FAT32.IFS : FAT12, FAT16 et FAT32 en lecture et ecriture, formatage, amorce
..\BUILD\OS2PC -Q ..\DLL\FAT32.PAS ..\BUILD\CD\FAT32.IFS
..\BUILD\OS2PC -Q ..\DLL\TESTNTFS.PAS ..\BUILD\CD\TESTNTFS.EXE
IF ERRORLEVEL 1 GOTO ERREUR
..\BUILD\OS2PC -Q ..\DLL\TESTHPFS.PAS ..\BUILD\CD\TESTHPFS.EXE
..\BUILD\OS2PC -Q ..\DLL\VIOCALLS.PAS ..\BUILD\CD\VIOCALLS.DLL
IF ERRORLEVEL 1 GOTO ERREUR
..\BUILD\OS2PC -Q ..\DLL\TESTVIOR.PAS ..\BUILD\CD\TESTVIOR.DLL
..\BUILD\OS2PC -Q ..\DLL\TESTVIO.PAS ..\BUILD\CD\TESTVIO.EXE
..\BUILD\OS2PC -Q ..\DLL\MOUCALLS.PAS ..\BUILD\CD\MOUCALLS.DLL
IF ERRORLEVEL 1 GOTO ERREUR
..\BUILD\OS2PC -Q ..\DLL\TESTMOU.PAS ..\BUILD\CD\TESTMOU.EXE
..\BUILD\OS2PC -Q ..\DLL\NLS.PAS ..\BUILD\CD\NLS.DLL
IF ERRORLEVEL 1 GOTO ERREUR
..\BUILD\OS2PC -Q ..\DLL\TESTNLS.PAS ..\BUILD\CD\TESTNLS.EXE
..\BUILD\OS2PC -Q ..\DLL\KBDCALLS.PAS ..\BUILD\CD\KBDCALLS.DLL
IF ERRORLEVEL 1 GOTO ERREUR
..\BUILD\OS2PC -Q ..\DLL\TESTKBD.PAS ..\BUILD\CD\TESTKBD.EXE
..\BUILD\OS2PC -Q ..\DLL\MONCALLS.PAS ..\BUILD\CD\MONCALLS.DLL
IF ERRORLEVEL 1 GOTO ERREUR
..\BUILD\OS2PC -Q ..\DLL\TESTMON.PAS ..\BUILD\CD\TESTMON.EXE
..\BUILD\OS2PC -Q ..\DLL\MSG.PAS ..\BUILD\CD\MSG.DLL
IF ERRORLEVEL 1 GOTO ERREUR
..\BUILD\OS2PC -Q ..\DLL\TESTMSG.PAS ..\BUILD\CD\TESTMSG.EXE
..\BUILD\OS2PC -Q ..\DLL\NAMPIPES.PAS ..\BUILD\CD\NAMPIPES.DLL
IF ERRORLEVEL 1 GOTO ERREUR
..\BUILD\OS2PC -Q ..\DLL\TESTNMP.PAS ..\BUILD\CD\TESTNMP.EXE
..\BUILD\OS2PC -Q ..\DLL\SESMGR.PAS ..\BUILD\CD\SESMGR.DLL
IF ERRORLEVEL 1 GOTO ERREUR
..\BUILD\OS2PC -Q ..\DLL\TESTSES.PAS ..\BUILD\CD\TESTSES.EXE
..\BUILD\OS2PC -Q ..\DLL\QUECALLS.PAS ..\BUILD\CD\QUECALLS.DLL
IF ERRORLEVEL 1 GOTO ERREUR
..\BUILD\OS2PC -Q ..\DLL\TESTQUE.PAS ..\BUILD\CD\TESTQUE.EXE
..\BUILD\OS2PC -Q ..\DLL\SPOOLCP.PAS ..\BUILD\CD\SPOOLCP.DLL
IF ERRORLEVEL 1 GOTO ERREUR
..\BUILD\OS2PC -Q ..\DLL\TESTPFS.PAS ..\BUILD\CD\TESTPFS.EXE
..\BUILD\OS2PC -Q ..\DLL\RMINFO.PAS ..\BUILD\CD\RMINFO.DLL
IF ERRORLEVEL 1 GOTO ERREUR
..\BUILD\OS2PC -Q ..\DLL\TESTRM.PAS ..\BUILD\CD\TESTRM.EXE
..\BUILD\OS2PC -Q ..\DLL\OS2SM.PAS ..\BUILD\CD\OS2SM.DLL
IF ERRORLEVEL 1 GOTO ERREUR
..\BUILD\OS2PC -Q ..\DLL\TESTSM.PAS ..\BUILD\CD\TESTSM.EXE
..\BUILD\OS2PC -Q ..\DLL\HELPMGR.PAS ..\BUILD\CD\HELPMGR.DLL
IF ERRORLEVEL 1 GOTO ERREUR
..\BUILD\OS2PC -Q ..\DLL\TESTHLP.PAS ..\BUILD\CD\TESTHLP.EXE
..\BUILD\OS2PC -Q ..\DLL\LIBUNI.PAS ..\BUILD\CD\LIBUNI.DLL
IF ERRORLEVEL 1 GOTO ERREUR
REM Polices a double octet (DBCS) : japonais (DBCSJPN.DLL, page 932),
REM chinois simplifie (DBCSCHS.DLL, page 1381), coreen (DBCSKOR.DLL, page 949) ;
REM glyphes de GNU Unifont (OFL 1.1) ecrits par TOOLS/MKDBCS.PY
..\BUILD\OS2PC -Q ..\DLL\DBCSJPN.PAS ..\BUILD\CD\DBCSJPN.DLL
IF ERRORLEVEL 1 GOTO ERREUR
..\BUILD\OS2PC -Q ..\DLL\DBCSCHS.PAS ..\BUILD\CD\DBCSCHS.DLL
IF ERRORLEVEL 1 GOTO ERREUR
..\BUILD\OS2PC -Q ..\DLL\DBCSKOR.PAS ..\BUILD\CD\DBCSKOR.DLL
IF ERRORLEVEL 1 GOTO ERREUR
REM Ecritures de l'Inde (ISCII.DLL, pages 57002 a 57011 : hindi, bengali,
REM tamoul...) : glyphes de GNU Unifont (OFL 1.1) et classes des caracteres
REM ecrits par TOOLS/MKISCII.PY ; PMWIN la charge pour une page ISCII
..\BUILD\OS2PC -Q ..\DLL\ISCII.PAS ..\BUILD\CD\ISCII.DLL
IF ERRORLEVEL 1 GOTO ERREUR
..\BUILD\OS2PC -Q ..\DLL\TESTUNI.PAS ..\BUILD\CD\TESTUNI.EXE
..\BUILD\OS2PC -Q ..\DLL\PMDRAG.PAS ..\BUILD\CD\PMDRAG.DLL
IF ERRORLEVEL 1 GOTO ERREUR
..\BUILD\OS2PC -Q ..\DLL\TESTDRG.PAS ..\BUILD\CD\TESTDRG.EXE
..\BUILD\OS2PC -Q ..\DLL\PMWIN.PAS ..\BUILD\CD\PMWIN.DLL
IF ERRORLEVEL 1 GOTO ERREUR
..\BUILD\OS2PC -Q ..\DLL\TESTWIN.PAS ..\BUILD\CD\TESTWIN.EXE
..\BUILD\OS2PC -Q ..\DLL\PMGPI.PAS ..\BUILD\CD\PMGPI.DLL
IF ERRORLEVEL 1 GOTO ERREUR
..\BUILD\OS2PC -Q ..\DLL\TESTGPI.PAS ..\BUILD\CD\TESTGPI.EXE
..\BUILD\OS2PC -Q ..\DLL\PMMERGE.PAS ..\BUILD\CD\PMMERGE.DLL
IF ERRORLEVEL 1 GOTO ERREUR
..\BUILD\OS2PC -Q ..\DLL\TESTMRG.PAS ..\BUILD\CD\TESTMRG.EXE
..\BUILD\OS2PC -Q ..\DLL\PMPIC.PAS ..\BUILD\CD\PMPIC.DLL
IF ERRORLEVEL 1 GOTO ERREUR
..\BUILD\OS2PC -Q ..\DLL\TESTPIC.PAS ..\BUILD\CD\TESTPIC.EXE
..\BUILD\OS2PC -Q ..\DLL\PMSHAPI.PAS ..\BUILD\CD\PMSHAPI.DLL
IF ERRORLEVEL 1 GOTO ERREUR
..\BUILD\OS2PC -Q ..\DLL\TESTSHA.PAS ..\BUILD\CD\TESTSHA.EXE
..\BUILD\OS2PC -Q ..\DLL\PMSPL.PAS ..\BUILD\CD\PMSPL.DLL
IF ERRORLEVEL 1 GOTO ERREUR
..\BUILD\OS2PC -Q ..\DLL\TESTSPL.PAS ..\BUILD\CD\TESTSPL.EXE
..\BUILD\OS2PC -Q ..\DLL\PMVIOP.PAS ..\BUILD\CD\PMVIOP.DLL
..\BUILD\OS2PC -Q ..\DLL\API16.PAS ..\BUILD\CD\API16.DLL
..\BUILD\OS2PC -Q ..\DLL\PMWP.PAS ..\BUILD\CD\PMWP.DLL
..\BUILD\OS2PC -Q ..\DLL\PMCTLS.PAS ..\BUILD\CD\PMCTLS.DLL
IF ERRORLEVEL 1 GOTO ERREUR
..\BUILD\OS2PC -Q ..\DLL\TESTVIOP.PAS ..\BUILD\CD\TESTVIOP.EXE
ECHO == VirtualBox (VBOXGST.DLL), VMware (VMWTOOLS.DLL) et reseau : TCPIP32.DLL, TLS32.DLL, E1000.DLL, PCNET.DLL, ENA.DLL, XENNET.DLL
REM ENA.DLL : Amazon ENA (AWS EC2 Nitro) ; XENNET.DLL : netfront de Xen (AWS EC2 t2)
FOR %%B IN (VBOXGST VMWTOOLS TCPIP32 TLS32 E1000 PCNET ENA XENNET) DO ..\BUILD\OS2PC -Q ..\DLL\%%B.PAS ..\BUILD\CD\%%B.DLL
REM GAMEPAD.DLL : pilote USB des manettes de jeu (UHCI, OHCI, EHCI, xHCI ;
REM GIP Xbox One/Series, XInput Xbox 360, HID), pour MANETTE.EXE et BREAKOUT.EXE
ECHO == Manettes de jeu USB : GAMEPAD.DLL
..\BUILD\OS2PC -Q ..\DLL\GAMEPAD.PAS ..\BUILD\CD\GAMEPAD.DLL
IF NOT EXIST ..\BUILD\CD\GAMEPAD.DLL GOTO ERREUR
REM CAMERA.DLL : cameras USB de la classe video (UVC ; MJPEG, YUY2, NV12), sur la
REM couche USB generique de GAMEPAD.DLL ; pour WEBCAM.EXE (Camera) et DEVMGR.EXE
REM (GAMEPAD.DLL lit aussi un point d'interruption generique, UsbIntOpen/UsbIntRead :
REM evenements HCI des adaptateurs Bluetooth USB pour BLUETOOT.EXE)
REM (GAMEPAD.DLL reconnait aussi les onduleurs USB HID Power Device, genre K_UPS,
REM lus par UPS.EXE)
ECHO == Cameras USB (UVC) : CAMERA.DLL
..\BUILD\OS2PC -Q ..\DLL\CAMERA.PAS ..\BUILD\CD\CAMERA.DLL
IF NOT EXIST ..\BUILD\CD\CAMERA.DLL GOTO ERREUR
REM W32GUI.DLL : fenetre et dessin Win32 pour les programmes OS2PC qui utilisent les
REM unites Graph, Graph3 ou MSGraph (fil PM, image en memoire, GpiDrawBits)
ECHO == Unite Graph d'OS2PC : W32GUI.DLL
..\BUILD\OS2PC -Q ..\DLL\W32GUI.PAS ..\BUILD\CD\W32GUI.DLL
IF NOT EXIST ..\BUILD\CD\W32GUI.DLL GOTO ERREUR
REM GAMERS.DLL : statistiques du joueur courant (parties, meilleurs pointages,
REM trophees d'or, d'argent et de bronze par jeu) dans C:\GAMERS.DAT ; chargee par les
REM jeux (Globule blanc), le dossier Jeux du bureau (banderole) et GAMESTAT.EXE
ECHO == Statistiques des joueurs : GAMERS.DLL
..\BUILD\OS2PC -Q ..\DLL\GAMERS.PAS ..\BUILD\CD\GAMERS.DLL
IF NOT EXIST ..\BUILD\CD\GAMERS.DLL GOTO ERREUR
REM GAMENET.DLL : client du Serveur de jeux (GNP/1, TCP 7700) pour les jeux en ligne :
REM connexion dans une tache, salons, relais des paquets, resultats, statistiques, boite
REM "Jouer en ligne" ; chargee par DosLoadModule par les jeux (Blox)
ECHO == Jeux en ligne : GAMENET.DLL (client du Serveur de jeux)
..\BUILD\OS2PC -Q ..\DLL\GAMENET.PAS ..\BUILD\CD\GAMENET.DLL
IF NOT EXIST ..\BUILD\CD\GAMENET.DLL GOTO ERREUR
ECHO == Lecteurs reseau : SMB.IFS (client SMB2 des partages Windows et Samba)
REM SMB.IFS : SMBSTATUS et SMBCANCEL (boite de progression de l'Explorateur, Annuler)
REM TCPIP32.DLL : DHCP a attentes croissantes, TCPIPDHCPLOG (etapes de IPCONFIG /RENEW)
..\BUILD\OS2PC -Q ..\DLL\SMB.PAS ..\BUILD\CD\SMB.IFS
ECHO == Dossiers partages de VirtualBox : VBOXSF.IFS (HGCM VBoxSharedFolders)
..\BUILD\OS2PC -Q ..\DLL\VBOXSF.PAS ..\BUILD\CD\VBOXSF.IFS
REM RDPDR.IFS (demande 392) : lecteurs du client du Bureau a distance, FSD distant
REM attache par RDPSRV pour chaque lecteur partage par le client RDP (canal rdpdr)
ECHO == Lecteurs du client RDP : RDPDR.IFS (canal rdpdr de RDPSRV)
..\BUILD\OS2PC -Q ..\DLL\RDPDR.PAS ..\BUILD\CD\RDPDR.IFS
ECHO == Multimedia : MDM.DLL et pilotes SBAUDIO.DLL, ICHAUDIO.DLL, ESAUDIO.DLL
FOR %%B IN (MDM SBAUDIO ICHAUDIO ESAUDIO) DO ..\BUILD\OS2PC -Q ..\DLL\%%B.PAS ..\BUILD\CD\%%B.DLL
..\BUILD\OS2PC -Q ..\DLL\TESTMDM.PAS ..\BUILD\CD\TESTMDM.EXE
ECHO == OpenGL : OPENGL.DLL (OpenGL 1.1, interface PGL) et GLTEST.EXE (Essai OpenGL)
..\BUILD\OS2PC -Q ..\DLL\OPENGL.PAS ..\BUILD\CD\OPENGL.DLL
..\BUILD\OS2PC -Q ..\APPS\GLTEST.PAS ..\BUILD\CD\GLTEST.EXE
ECHO == Outils reseau (OS2PC : APPS\FTPCLI.PAS, APPS\SSHCLI.PAS, APPS\MSTSC.PAS, APPS\GITCLI.PAS, APPS\SVNCLI.PAS)
..\BUILD\OS2PC -Q ..\APPS\FTPCLI.PAS ..\BUILD\CD\FTPCLI.EXE
IF NOT EXIST ..\BUILD\CD\FTPCLI.EXE GOTO ERREUR
..\BUILD\OS2PC -Q ..\APPS\SSHCLI.PAS ..\BUILD\CD\SSHCLI.EXE
IF NOT EXIST ..\BUILD\CD\SSHCLI.EXE GOTO ERREUR
..\BUILD\OS2PC -Q ..\APPS\MSTSC.PAS ..\BUILD\CD\MSTSC.EXE
IF NOT EXIST ..\BUILD\CD\MSTSC.EXE GOTO ERREUR
..\BUILD\OS2PC -Q ..\APPS\GITCLI.PAS ..\BUILD\CD\GITCLI.EXE
IF NOT EXIST ..\BUILD\CD\GITCLI.EXE GOTO ERREUR
..\BUILD\OS2PC -Q ..\APPS\SVNCLI.PAS ..\BUILD\CD\SVNCLI.EXE
IF NOT EXIST ..\BUILD\CD\SVNCLI.EXE GOTO ERREUR
REM Client IRC (Outils reseau) : Internet Relay Chat, canaux et conversations en onglets, TLS, SASL
ECHO == Client IRC (OS2PC : APPS\IRCCLI.PAS, Internet Relay Chat, TLS, SASL)
..\BUILD\OS2PC -Q ..\APPS\IRCCLI.PAS ..\BUILD\CD\IRCCLI.EXE
IF NOT EXIST ..\BUILD\CD\IRCCLI.EXE GOTO ERREUR
REM Client Usenet (Outils reseau) : NNTP, groupes, fils de discussion, MIME, TLS, AUTHINFO
ECHO == Client Usenet (OS2PC : APPS\NNTPCLI.PAS, NNTP, fils, MIME, TLS)
..\BUILD\OS2PC -Q ..\APPS\NNTPCLI.PAS ..\BUILD\CD\NNTPCLI.EXE
IF NOT EXIST ..\BUILD\CD\NNTPCLI.EXE GOTO ERREUR
REM Client Gopher (Outils reseau) : Gopher RFC 1436, menus, textes, recherches, telechargements, signets
ECHO == Client Gopher (OS2PC : APPS\GOPHERCL.PAS, Gopher RFC 1436, signets)
..\BUILD\OS2PC -Q ..\APPS\GOPHERCL.PAS ..\BUILD\CD\GOPHERCL.EXE
IF NOT EXIST ..\BUILD\CD\GOPHERCL.EXE GOTO ERREUR
REM Messagerie Telegram (Outils reseau) : MTProto 2.0 en Pascal, vrai compte, photos et videos de la camera USB
ECHO == Messagerie Telegram (OS2PC : APPS\TELEGRAM.PAS, MTProto 2.0, camera)
..\BUILD\OS2PC -Q ..\APPS\TELEGRAM.PAS ..\BUILD\CD\TELEGRAM.EXE
IF NOT EXIST ..\BUILD\CD\TELEGRAM.EXE GOTO ERREUR
REM Watchium : cameras de surveillance (Blink OAuth PKCE, Reolink, Tapo, Amcrest, Axis)
ECHO == Watchium (OS2PC : APPS\WATCHIUM.PAS, Blink OAuth PKCE, Reolink, Tapo, Amcrest, Axis)
..\BUILD\OS2PC -Q ..\APPS\WATCHIUM.PAS ..\BUILD\CD\WATCHIUM.EXE
IF NOT EXIST ..\BUILD\CD\WATCHIUM.EXE GOTO ERREUR
REM Client Torrent (Outils reseau) : BitTorrent en Pascal, .torrent et liens magnet, trackers HTTP/HTTPS/UDP, partage, creation
ECHO == Client Torrent (OS2PC : APPS\TORRENT.PAS, BitTorrent, magnet, trackers)
..\BUILD\OS2PC -Q ..\APPS\TORRENT.PAS ..\BUILD\CD\TORRENT.EXE
IF NOT EXIST ..\BUILD\CD\TORRENT.EXE GOTO ERREUR
REM Client SourceForge (dossier Outils reseau) : projets Subversion de SourceForge
ECHO == Client SourceForge (OS2PC : APPS\SFCLIENT.PAS, projets Subversion de SourceForge)
..\BUILD\OS2PC -Q ..\APPS\SFCLIENT.PAS ..\BUILD\CD\SFCLIENT.EXE
IF NOT EXIST ..\BUILD\CD\SFCLIENT.EXE GOTO ERREUR
REM Bluetooth (dossier Outils reseau) : peripheriques Bluetooth (BR/EDR et LE) par
REM un adaptateur USB ou la partie Bluetooth d'une carte PCIe combinee ; HCI par
REM GAMEPAD.DLL (UsbCtl, UsbIntOpen/UsbIntRead) ; graphique du signal, demonstration
ECHO == Bluetooth (OS2PC : APPS\BLUETOOT.PAS, peripheriques Bluetooth par USB)
..\BUILD\OS2PC -Q ..\APPS\BLUETOOT.PAS ..\BUILD\CD\BLUETOOT.EXE
IF NOT EXIST ..\BUILD\CD\BLUETOOT.EXE GOTO ERREUR
REM WiFi (dossier Outils reseau) : adaptateurs WiFi du bus PCI et cles USB (puce,
REM micrologiciel exige ; pas encore de pilote 802.11), connexion actuelle par
REM TCPIPINFO, mode demonstration (reseaux simules) ; profils C:\WIFI.INI sans mot de passe
ECHO == WiFi (OS2PC : APPS\WIFI.PAS, adaptateurs sans fil et connexion actuelle)
..\BUILD\OS2PC -Q ..\APPS\WIFI.PAS ..\BUILD\CD\WIFI.EXE
IF NOT EXIST ..\BUILD\CD\WIFI.EXE GOTO ERREUR
REM Support 24x7 (dossier Outils reseau, demande 394) : surveille des sites Web
REM (GET http/https chaque minute ; 4xx, 5xx, delai, refus = echec) et envoie un
REM courriel d'alerte (SMTP, STARTTLS/TLS, AUTH) apres N echecs, puis au retour
ECHO == Support 24x7 (OS2PC : APPS\SUPPORT.PAS, surveillance de sites Web et alertes par courriel)
..\BUILD\OS2PC -Q ..\APPS\SUPPORT.PAS ..\BUILD\CD\SUPPORT.EXE
IF NOT EXIST ..\BUILD\CD\SUPPORT.EXE GOTO ERREUR
REM Serveur Web : aussi les bases Btrieve locales (Database.Connect('FOLDER=dossier'), ADODB, PDO btrieve:)
ECHO == Serveur Web (OS2PC : APPS\WEBSRV.PAS, HTTP/HTTPS, PSP, ASP, PHP, console dans le style d'IIS)
..\BUILD\OS2PC -Q ..\APPS\WEBSRV.PAS ..\BUILD\CD\WEBSRV.EXE
IF NOT EXIST ..\BUILD\CD\WEBSRV.EXE GOTO ERREUR
REM Demande 326 : gestionnaires externes du Serveur Web (CGI, ISAPI) ; programmes d'essai
REM TESTCGI.EXE (programme CGI/1.1) et TESTISAP.DLL (extension ISAPI)
ECHO == Essais des gestionnaires externes du Serveur Web (OS2PC : DLL\TESTCGI.PAS, DLL\TESTISAP.PAS)
..\BUILD\OS2PC -Q ..\DLL\TESTCGI.PAS ..\BUILD\CD\TESTCGI.EXE
IF NOT EXIST ..\BUILD\CD\TESTCGI.EXE GOTO ERREUR
..\BUILD\OS2PC -Q ..\DLL\TESTISAP.PAS ..\BUILD\CD\TESTISAP.DLL
IF NOT EXIST ..\BUILD\CD\TESTISAP.DLL GOTO ERREUR
ECHO == Serveur Bureau a distance (OS2PC : APPS\RDPSRV.PAS, RDP, TLS + NLA ; RDPSRV /? pour les parametres)
..\BUILD\OS2PC -Q ..\APPS\RDPSRV.PAS ..\BUILD\CD\RDPSRV.EXE
IF NOT EXIST ..\BUILD\CD\RDPSRV.EXE GOTO ERREUR
ECHO == Serveur SSH (OS2PC : APPS\SSHSRV.PAS, SSH-2 chiffre, CMD.EXE ; SSHSRV /? pour les parametres)
..\BUILD\OS2PC -Q ..\APPS\SSHSRV.PAS ..\BUILD\CD\SSHSRV.EXE
IF NOT EXIST ..\BUILD\CD\SSHSRV.EXE GOTO ERREUR
REM Serveur VPN : WireGuard (UDP 51820), pile IP en espace utilisateur et NAT ;
REM pairs et configuration des clients ; RUN=C:\VPNSRV.EXE /START dans CONFIG.SYS
ECHO == Serveur VPN (OS2PC : APPS\VPNSRV.PAS, WireGuard ; VPNSRV /? pour les parametres)
..\BUILD\OS2PC -Q ..\APPS\VPNSRV.PAS ..\BUILD\CD\VPNSRV.EXE
IF NOT EXIST ..\BUILD\CD\VPNSRV.EXE GOTO ERREUR
ECHO == Serveur FTP (OS2PC : APPS\FTPSRV.PAS, RFC 959, mode passif, comptes ; FTPSRV /? pour les parametres)
..\BUILD\OS2PC -Q ..\APPS\FTPSRV.PAS ..\BUILD\CD\FTPSRV.EXE
IF NOT EXIST ..\BUILD\CD\FTPSRV.EXE GOTO ERREUR
REM Serveur de courriel (demande 395) : SMTP (25, 587 avec AUTH), POP2 (109), POP3 (110),
REM IMAP4rev1 (143) ; comptes PBKDF2, boites dans C:\MAILSRV ; RUN=C:\MAILSRV.EXE /START /MIN
ECHO == Serveur de courriel (OS2PC : APPS\MAILSRV.PAS, SMTP, POP2, POP3, IMAP ; MAILSRV /? pour les parametres)
..\BUILD\OS2PC -Q ..\APPS\MAILSRV.PAS ..\BUILD\CD\MAILSRV.EXE
IF NOT EXIST ..\BUILD\CD\MAILSRV.EXE GOTO ERREUR
REM ZeroSMB : serveur de fichiers SMB2/SMB3 compatible Windows (NTLMv2, signature,
REM chiffrement ; aucun partage sans compte ; RUN=C:\ZEROSMB.EXE /START dans CONFIG.SYS)
ECHO == ZeroSMB (OS2PC : APPS\ZEROSMB.PAS, serveur SMB2/SMB3 ; ZEROSMB /? pour les parametres)
..\BUILD\OS2PC -Q ..\APPS\ZEROSMB.PAS ..\BUILD\CD\ZEROSMB.EXE
IF NOT EXIST ..\BUILD\CD\ZEROSMB.EXE GOTO ERREUR
REM Serveur Git : depots nus dans C:\GIT, git:// (9418) et smart HTTP (8080) ;
REM clone, fetch, push avec un compte ; RUN=C:\GITSRV.EXE /START /MIN dans CONFIG.SYS
ECHO == Serveur Git (OS2PC : APPS\GITSRV.PAS, git:// et smart HTTP ; GITSRV /? pour les parametres)
..\BUILD\OS2PC -Q ..\APPS\GITSRV.PAS ..\BUILD\CD\GITSRV.EXE
IF NOT EXIST ..\BUILD\CD\GITSRV.EXE GOTO ERREUR
REM Migration de VCS (demande 300) : GitHub, GitLab, Serveur Git d'OS2-Zero, Git,
REM SVN, Mercurial, CVS -> Git, SVN ou Serveur Git d'OS2-Zero, fichiers et historique ;
REM deux panneaux, migration dans un fil separe ; VCSMIG /? pour les parametres
ECHO == Migration de VCS (OS2PC : APPS\VCSMIG.PAS, Git, SVN, Mercurial, CVS -> Git, SVN)
..\BUILD\OS2PC -Q ..\APPS\VCSMIG.PAS ..\BUILD\CD\VCSMIG.EXE
IF NOT EXIST ..\BUILD\CD\VCSMIG.EXE GOTO ERREUR
ECHO == Serveur de jeux (OS2PC : APPS\GAMESRV.PAS, GNP/1, salons, relais, statistiques ; GAMESRV /? pour les parametres)
..\BUILD\OS2PC -Q ..\APPS\GAMESRV.PAS ..\BUILD\CD\GAMESRV.EXE
IF NOT EXIST ..\BUILD\CD\GAMESRV.EXE GOTO ERREUR
REM Serveur Gopher (Outils reseau) : Gopher RFC 1436 sur TCP 70, gophermap, listes,
REM recherche plein texte (type 7), Gopher+ minimal ; dossier publie C:\GOPHER ;
REM plus de serveur quand la fenetre est fermee ; RUN=C:\GOPHSRV.EXE /START dans CONFIG.SYS
ECHO == Serveur Gopher (OS2PC : APPS\GOPHSRV.PAS, RFC 1436, gophermap, recherche ; GOPHSRV /? pour les parametres)
..\BUILD\OS2PC -Q ..\APPS\GOPHSRV.PAS ..\BUILD\CD\GOPHSRV.EXE
IF NOT EXIST ..\BUILD\CD\GOPHSRV.EXE GOTO ERREUR
REM Serveur DNS (Outils reseau) : DNS RFC 1035 sur UDP et TCP 53, zones du fichier
REM DNSZONE.TXT (repertoire ETC), zone inverse, HOSTS, relais et cache vers IP_DNS ;
REM plus de serveur quand la fenetre est fermee ; RUN=C:\DNSSRV.EXE /START /MIN dans CONFIG.SYS
ECHO == Serveur DNS (OS2PC : APPS\DNSSRV.PAS, RFC 1035, zones, relais et cache ; DNSSRV /? pour les parametres)
..\BUILD\OS2PC -Q ..\APPS\DNSSRV.PAS ..\BUILD\CD\DNSSRV.EXE
IF NOT EXIST ..\BUILD\CD\DNSSRV.EXE GOTO ERREUR
ECHO == Outil de migration (OS2PC : APPS\MIGTOOLS.PAS, images de disque, AWS, OCI ; MIGTOOLS /? pour les parametres)
..\BUILD\OS2PC -Q ..\APPS\MIGTOOLS.PAS ..\BUILD\CD\MIGTOOLS.EXE
IF NOT EXIST ..\BUILD\CD\MIGTOOLS.EXE GOTO ERREUR
REM UniPascal : CRM et gestion d'entreprise en PSP (WEB, UNIT, STUDIO) dans UNIPASCL.PAK,
REM et UniPascal Administration (Outils reseau) qui l'installe et le configure
ECHO == UniPascal (MKPAK : UNIPASCAL -> UNIPASCL.PAK ; OS2PC : APPS\UPADMIN.PAS, UniPascal Administration)
..\BUILD\MKPAK ..\BUILD\CD\UNIPASCL.PAK ..\UNIPASCAL LOG BIN TEMP BACKUP CONFIG
IF NOT EXIST ..\BUILD\CD\UNIPASCL.PAK GOTO ERREUR
..\BUILD\OS2PC -Q ..\APPS\UPADMIN.PAS ..\BUILD\CD\UPADMIN.EXE
IF NOT EXIST ..\BUILD\CD\UPADMIN.EXE GOTO ERREUR
REM CMS d'OS2-Zero : blogue et site Web en PSP (WEB, UNIT, base Btrieve) dans CMS.PAK,
REM et CMS Administration (Outils reseau) qui l'installe, le configure et le gere
ECHO == CMS (MKPAK : CMS -> CMS.PAK ; OS2PC : APPS\CMSADMIN.PAS, CMS Administration)
..\BUILD\MKPAK ..\BUILD\CD\CMS.PAK ..\CMS LOG TEMP BACKUP CONFIG
IF NOT EXIST ..\BUILD\CD\CMS.PAK GOTO ERREUR
..\BUILD\OS2PC -Q ..\APPS\CMSADMIN.PAS ..\BUILD\CD\CMSADMIN.EXE
IF NOT EXIST ..\BUILD\CD\CMSADMIN.EXE GOTO ERREUR
REM JURON : gestion de projets agile en PSP (backlog, sprints, taches, sous-taches,
REM tableau, utilisateurs et roles ; WEB, UNIT, base Btrieve) dans JURON.PAK, et
REM JURON Administration (Outils reseau) qui l'installe, le configure et le gere
ECHO == JURON (MKPAK : JURON -> JURON.PAK ; OS2PC : APPS\JURADMIN.PAS, JURON Administration)
..\BUILD\MKPAK ..\BUILD\CD\JURON.PAK ..\JURON LOG TEMP BACKUP CONFIG
IF NOT EXIST ..\BUILD\CD\JURON.PAK GOTO ERREUR
..\BUILD\OS2PC -Q ..\APPS\JURADMIN.PAS ..\BUILD\CD\JURADMIN.EXE
IF NOT EXIST ..\BUILD\CD\JURADMIN.EXE GOTO ERREUR
ECHO == Web Developer (OS2PC : APPS\WEBDEV.PAS, editeur de pages Web dans le genre de HomeSite)
..\BUILD\OS2PC -Q ..\APPS\WEBDEV.PAS ..\BUILD\CD\WEBDEV.EXE
IF NOT EXIST ..\BUILD\CD\WEBDEV.EXE GOTO ERREUR
ECHO == SQL Developer (OS2PC : APPS\SQLDEV.PAS, PostgreSQL, MariaDB/MySQL, .MDF par SQLCMD, dBASE, CSV, Clarion, Btrieve, MyISAM)
..\BUILD\OS2PC -Q ..\APPS\SQLDEV.PAS ..\BUILD\CD\SQLDEV.EXE
IF NOT EXIST ..\BUILD\CD\SQLDEV.EXE GOTO ERREUR
ECHO == Virtualisation (OS2PC : APPS\VIRTUAL.PAS, AMD-V, Intel VT-x ou mode V86)
..\BUILD\OS2PC -Q ..\APPS\VIRTUAL.PAS ..\BUILD\CD\VIRTUAL.EXE
IF NOT EXIST ..\BUILD\CD\VIRTUAL.EXE GOTO ERREUR
REM Emulateur PC : Virtualisation dont le processeur (8086, 80386) est emule en Pascal
ECHO == Emulateur PC (OS2PC : APPS\EMULPC.PAS, processeur 8086/80386 emule en Pascal)
..\BUILD\OS2PC -Q ..\APPS\EMULPC.PAS ..\BUILD\CD\EMULPC.EXE
IF NOT EXIST ..\BUILD\CD\EMULPC.EXE GOTO ERREUR
ECHO == North Commander (OS2PC : APPS\NC.PAS, d'apres NC.PAS du depot NORTONCOMMANDER-0)
..\BUILD\OS2PC -Q ..\APPS\NC.PAS ..\BUILD\CD\NC.EXE
ECHO == Traducteur de langue (OS2PC : APPS\TRANSLAT.PAS, d'apres ARGOS-TRANSLATE.PAS du depot VIE)
..\BUILD\OS2PC -Q ..\APPS\TRANSLAT.PAS ..\BUILD\CD\TRANSLAT.EXE
ECHO == Python 3 (OS2PC -COS2LX : APPS\PYTHON3.PAS, d'apres PYTHON3.PAS du depot DEV-COOLS)
..\BUILD\OS2PC -Q -COS2LX ..\APPS\PYTHON3.PAS ..\BUILD\CD\PYTHON3.EXE
IF NOT EXIST ..\BUILD\CD\PYTHON3.EXE GOTO ERREUR
ECHO == Sumy (OS2PC : APPS\SUMY.PAS, d'apres SUMY.PAS du depot OCR-0)
..\BUILD\OS2PC -Q ..\APPS\SUMY.PAS ..\BUILD\CD\SUMY.EXE
IF NOT EXIST ..\BUILD\CD\SUMY.EXE GOTO ERREUR
ECHO == Agent conversationnel (OS2PC : APPS\AGENTIA.PAS, d'apres LLAMA-CLI.PAS du depot VIE)
..\BUILD\OS2PC -Q ..\APPS\AGENTIA.PAS ..\BUILD\CD\AGENTIA.EXE
IF NOT EXIST ..\BUILD\CD\AGENTIA.EXE GOTO ERREUR
IF NOT EXIST ..\BUILD\CD\NC.EXE GOTO ERREUR
ECHO == Architecture (OS2PC : APPS\ARCHITEC.PAS, schemas techniques d'OS2-Zero)
..\BUILD\OS2PC -Q ..\APPS\ARCHITEC.PAS ..\BUILD\CD\ARCHITEC.EXE
IF NOT EXIST ..\BUILD\CD\ARCHITEC.EXE GOTO ERREUR
REM UPS (dossier Systeme OS2-Zero) : onduleurs USB HID Power Device (CyberPower,
REM APC, Eaton... par GAMEPAD.DLL) et serie (Megatec Q1, APC smart) ; journal,
REM arret propre du systeme si la batterie est faible, mode demonstration
ECHO == UPS (OS2PC : APPS\UPS.PAS, onduleurs USB HID Power Device et serie)
..\BUILD\OS2PC -Q ..\APPS\UPS.PAS ..\BUILD\CD\UPS.EXE
IF NOT EXIST ..\BUILD\CD\UPS.EXE GOTO ERREUR
REM Temperature et voltage (dossier Configuration du systeme) : temperatures du
REM processeur (Intel MSR, AMD K10 et Zen), puces Super I/O de la carte mere
REM (ITE, Winbond, Nuvoton, Fintek : temperatures, tensions, ventilateurs),
REM mode demonstration ; commande CAPTEURS : rapport en mode texte
ECHO == Temperature et voltage (OS2PC : APPS\CAPTEURS.PAS, capteurs du processeur et de la carte mere)
..\BUILD\OS2PC -Q ..\APPS\CAPTEURS.PAS ..\BUILD\CD\CAPTEURS.EXE
IF NOT EXIST ..\BUILD\CD\CAPTEURS.EXE GOTO ERREUR
REM Gestion de l'alimentation (dossier Configuration du systeme, demande
REM 225) : situation relevee dans le noyau (KrnDiskCtl 40), reglages de
REM POWER, extinction de l'ecran, arret et redemarrage comme SHUTDOWN
ECHO == Gestion de l'alimentation (OS2PC : APPS\ALIMENT.PAS, situation et reglages de l'alimentation)
..\BUILD\OS2PC -Q ..\APPS\ALIMENT.PAS ..\BUILD\CD\ALIMENT.EXE
IF NOT EXIST ..\BUILD\CD\ALIMENT.EXE GOTO ERREUR
REM Dossier Technologie : Soufflerie (SOUFFLE.PAS du depot AVIONIX, profils
REM d'aile .PRO) et VCCTL (VCCTL.PAS du depot CIMENT-0, ciment et beton, projets
REM .VCT) portes sur Presentation Manager ; exemples IMAGE\SOUFFLERIE et IMAGE\VCCTL
ECHO == Technologie (OS2PC : APPS\SOUFFLE.PAS du depot AVIONIX et APPS\VCCTL.PAS du depot CIMENT-0)
..\BUILD\OS2PC -Q ..\APPS\SOUFFLE.PAS ..\BUILD\CD\SOUFFLE.EXE
IF NOT EXIST ..\BUILD\CD\SOUFFLE.EXE GOTO ERREUR
..\BUILD\OS2PC -Q ..\APPS\VCCTL.PAS ..\BUILD\CD\VCCTL.EXE
IF NOT EXIST ..\BUILD\CD\VCCTL.EXE GOTO ERREUR
REM Exemples des applications : chacun dans le repertoire de son application
REM (C:\SOUFFLE, C:\VCCTL, C:\CHAIRGUN, C:\COMSOL, C:\OPENVSP, C:\CEMGEMS,
REM C:\MATH), et non plus a la racine du CD ; MAKEISO fait un repertoire du CD de chaque
REM sous-repertoire de BUILD\CD et INSTALL les recopie sur le disque dur. Les
REM copies laissees a la racine par une construction precedente sont retirees.
FOR %%D IN (SOUFFLE VCCTL CHAIRGUN COMSOL OPENVSP CEMGEMS MATH) DO IF NOT EXIST ..\BUILD\CD\%%D\NUL MD ..\BUILD\CD\%%D
FOR %%E IN (PRO VCT CHG CSM VSP CGM M NB) DO IF EXIST ..\BUILD\CD\*.%%E DEL ..\BUILD\CD\*.%%E
IF EXIST ..\BUILD\CD\PARAMS.TXT DEL ..\BUILD\CD\PARAMS.TXT
COPY ..\IMAGE\SOUFFLERIE\*.PRO ..\BUILD\CD\SOUFFLE > NUL
COPY ..\IMAGE\VCCTL\*.VCT ..\BUILD\CD\VCCTL > NUL
REM Dossier Science : Histoire (HISTORY.PAS), dictionnaire des dates, Les bases
REM et Annexes de la section Histoire de gladir.com ; donnees et textes en constantes
ECHO == Histoire (OS2PC : APPS\HISTORY.PAS)
..\BUILD\OS2PC -Q ..\APPS\HISTORY.PAS ..\BUILD\CD\HISTORY.EXE
IF NOT EXIST ..\BUILD\CD\HISTORY.EXE GOTO ERREUR
REM Dossier Technologie (suite) : CHAIRGUN et COMSOL (depot BALLISTICS-0), OpenVSP
REM (depot AVIONIX) et CEMGEMS (depot CIMENT-0) portes sur Presentation Manager ;
REM exemples IMAGE\BALLIST, IMAGE\OPENVSP (.VSP) et IMAGE\CEMGEMS (.CGM)
ECHO == Technologie (OS2PC : CHAIRGUN, COMSOL, OPENVSP, CEMGEMS)
..\BUILD\OS2PC -Q ..\APPS\CHAIRGUN.PAS ..\BUILD\CD\CHAIRGUN.EXE
IF NOT EXIST ..\BUILD\CD\CHAIRGUN.EXE GOTO ERREUR
..\BUILD\OS2PC -Q ..\APPS\COMSOL.PAS ..\BUILD\CD\COMSOL.EXE
IF NOT EXIST ..\BUILD\CD\COMSOL.EXE GOTO ERREUR
..\BUILD\OS2PC -Q ..\APPS\OPENVSP.PAS ..\BUILD\CD\OPENVSP.EXE
IF NOT EXIST ..\BUILD\CD\OPENVSP.EXE GOTO ERREUR
..\BUILD\OS2PC -Q ..\APPS\CEMGEMS.PAS ..\BUILD\CD\CEMGEMS.EXE
IF NOT EXIST ..\BUILD\CD\CEMGEMS.EXE GOTO ERREUR
COPY ..\IMAGE\BALLIST\*.CHG ..\BUILD\CD\CHAIRGUN > NUL
COPY ..\IMAGE\BALLIST\*.CSM ..\BUILD\CD\COMSOL > NUL
COPY ..\IMAGE\BALLIST\PARAMS.TXT ..\BUILD\CD\COMSOL > NUL
COPY ..\IMAGE\OPENVSP\*.VSP ..\BUILD\CD\OPENVSP > NUL
COPY ..\IMAGE\CEMGEMS\*.CGM ..\BUILD\CD\CEMGEMS > NUL
REM Dossier Science (suite) : Math (MATH.PAS, d'apres MATHEMATICA.PAS du depot
REM MATHIX), carnets de calcul symbolique ; exemples IMAGE\MATH (.M, .NB)
ECHO == Math (OS2PC : APPS\MATH.PAS, d'apres MATHEMATICA.PAS du depot MATHIX)
..\BUILD\OS2PC -Q ..\APPS\MATH.PAS ..\BUILD\CD\MATH.EXE
IF NOT EXIST ..\BUILD\CD\MATH.EXE GOTO ERREUR
COPY ..\IMAGE\MATH\*.M ..\BUILD\CD\MATH > NUL
COPY ..\IMAGE\MATH\*.NB ..\BUILD\CD\MATH > NUL
REM Dossier Science (suite) : StormView (STORMVW.PAS, d'apres STORMVIEW.PAS du
REM depot METEOPOLIS), visionneuse de radar meteo ; echantillons IMAGE\STORMVW
REM (.SVR, QC_*.ASC, QC_ASC.LST) dans C:\STORMVW
ECHO == StormView (OS2PC : APPS\STORMVW.PAS, d'apres STORMVIEW.PAS du depot METEOPOLIS)
..\BUILD\OS2PC -Q ..\APPS\STORMVW.PAS ..\BUILD\CD\STORMVW.EXE
IF NOT EXIST ..\BUILD\CD\STORMVW.EXE GOTO ERREUR
IF NOT EXIST ..\BUILD\CD\STORMVW\NUL MD ..\BUILD\CD\STORMVW
COPY ..\IMAGE\STORMVW\*.* ..\BUILD\CD\STORMVW > NUL
REM Dossier Systeme OS2-Zero : Cleorium (CLEORIUM.PAS) et Emulateur NES (NES.PAS),
REM compiles avec les programmes de la racine ; base d'exemple IMAGE\CLEORIUM
REM (donnees fictives, mot de passe demo) dans C:\CLEORIUM, ROM de demonstration
REM IMAGE\NES\OS2DEMO.NES dans C:\NES
IF NOT EXIST ..\BUILD\CD\CLEORIUM\NUL MD ..\BUILD\CD\CLEORIUM
COPY ..\IMAGE\CLEORIUM\*.* ..\BUILD\CD\CLEORIUM > NUL
IF NOT EXIST ..\BUILD\CD\NES\NUL MD ..\BUILD\CD\NES
COPY ..\IMAGE\NES\*.NES ..\BUILD\CD\NES > NUL
REM Dossier Outils reseau : Zero TeleMate (TM.PAS, compile avec la racine,
REM demande 214 : modem et Telnet, ZMODEM, YMODEM, XMODEM, Kermit, scripts) ;
REM repertoire TM.FON et scripts d'exemple .SCR de IMAGE\TM dans C:\TM
IF NOT EXIST ..\BUILD\CD\TM\NUL MD ..\BUILD\CD\TM
COPY ..\IMAGE\TM\*.* ..\BUILD\CD\TM > NUL
REM Dossier Systeme OS2-Zero : Emulateur PS1 (PS1.PAS, compile avec les
REM programmes de la racine) ; demonstration originale IMAGE\PS1\OS2DEMO.EXE
REM et OS2DEMO.ISO (produites par TOOLS\MKPS1DEM.PAS, outil hote) dans C:\PS1
IF NOT EXIST ..\BUILD\CD\PS1\NUL MD ..\BUILD\CD\PS1
COPY ..\IMAGE\PS1\OS2DEMO.* ..\BUILD\CD\PS1 > NUL
REM Dossier Systeme OS2-Zero : Zero PowerSheller (ZPSHELL.PAS, compile avec
REM les programmes de la racine) ; scripts d'essai (ZPSHELL /TEST) et
REM d'exemple IMAGE\ZPSHELL\*.PS1 dans C:\ZPSHELL
IF NOT EXIST ..\BUILD\CD\ZPSHELL\NUL MD ..\BUILD\CD\ZPSHELL
COPY ..\IMAGE\ZPSHELL\*.PS1 ..\BUILD\CD\ZPSHELL > NUL
REM Dossier Loisirs : Cadre de Bloc (CADBLOC.PAS) : pieces (.DAT, PARTS.LST),
REM couleurs LDCONFIG.LDR et plans de montage IMAGE\CADBLOC dans C:\CADBLOC
IF NOT EXIST ..\BUILD\CD\CADBLOC\NUL MD ..\BUILD\CD\CADBLOC
COPY ..\IMAGE\CADBLOC\*.* ..\BUILD\CD\CADBLOC > NUL
REM Dossier Loisirs : Piscine (PISCINE.PAS) : piscines d'exemple (.PSC)
REM IMAGE\PISCINE dans C:\PISCINE
IF NOT EXIST ..\BUILD\CD\PISCINE\NUL MD ..\BUILD\CD\PISCINE
COPY ..\IMAGE\PISCINE\*.PSC ..\BUILD\CD\PISCINE > NUL
REM Dossier Productivite : AutraCAD (AUTRACAD.PAS) : dessins d'exemple (.DWG)
REM IMAGE\AUTRACAD dans C:\AUTRACAD
IF NOT EXIST ..\BUILD\CD\AUTRACAD\NUL MD ..\BUILD\CD\AUTRACAD
COPY ..\IMAGE\AUTRACAD\*.DWG ..\BUILD\CD\AUTRACAD > NUL
REM Dossier Science (suite) : Statistiques de temperature (TEMP.PAS, d'apres
REM TEMP.PAS et CONVERS.PAS du depot METEOPOLIS) : 249 pays, graphiques en
REM colonnes, exportations, menu Outils (conversions de temperatures)
ECHO == Statistiques de temperature (OS2PC : APPS\TEMP.PAS, d'apres le depot METEOPOLIS)
..\BUILD\OS2PC -Q ..\APPS\TEMP.PAS ..\BUILD\CD\TEMP.EXE
IF NOT EXIST ..\BUILD\CD\TEMP.EXE GOTO ERREUR
REM Dossier Science (suite) : Cartographium, systeme d'information geographique,
REM portage de QGIS.PAS (CARTOGRA.PAS, Presentation Manager) et de QGIS_PROCESS.PAS
REM (CARTPROC.PAS, moteur de traitement en console) du depot GEO-COMMANDER ;
REM cartes d'exemple IMAGE\CARTOGRA (.QGS, .GJS, SOURCES.TXT) dans C:\CARTOGRA
REM Demande 65 : les cartes (11 Mo) ne sont plus un repertoire du CD ; MKPAK /Z
REM les emballe dans CARTOGRA.PAK (environ 2,6 Mo), copie seulement sur le CD
REM d'installation (CDINST, plus bas) et deplie par INSTALL dans C:\CARTOGRA ;
REM le CD en direct ne les a plus du tout
ECHO == Cartographium (OS2PC : APPS\CARTOGRA.PAS et APPS\CARTPROC.PAS, d'apres le depot GEO-COMMANDER)
..\BUILD\OS2PC -Q ..\APPS\CARTOGRA.PAS ..\BUILD\CD\CARTOGRA.EXE
IF NOT EXIST ..\BUILD\CD\CARTOGRA.EXE GOTO ERREUR
..\BUILD\OS2PC -Q ..\APPS\CARTPROC.PAS ..\BUILD\CD\CARTPROC.EXE
IF NOT EXIST ..\BUILD\CD\CARTPROC.EXE GOTO ERREUR
IF EXIST ..\BUILD\CD\CARTOGRA\NUL RD /S /Q ..\BUILD\CD\CARTOGRA
..\BUILD\MKPAK /Z ..\BUILD\CARTOGRA.PAK ..\IMAGE\CARTOGRA
IF ERRORLEVEL 1 GOTO ERREUR
REM Dossier Multimedia : Convertisseur de format video (ANYMP4.PAS, d'apres
REM ANYMP4.PAS du depot FFMPEG-0) : conversions audio et video, Ripper, MV,
REM Collage, Boite a outils ; plus de 4 Mo en memoire (section .reloc, chargee
REM par le noyau a son adresse physique) ; exemples IMAGE\ANYMP4 dans C:\ANYMP4
ECHO == Convertisseur de format video (OS2PC : APPS\ANYMP4.PAS, d'apres ANYMP4.PAS du depot FFMPEG-0)
..\BUILD\OS2PC -Q ..\APPS\ANYMP4.PAS ..\BUILD\CD\ANYMP4.EXE
IF NOT EXIST ..\BUILD\CD\ANYMP4.EXE GOTO ERREUR
IF NOT EXIST ..\BUILD\CD\ANYMP4\NUL MD ..\BUILD\CD\ANYMP4
COPY ..\IMAGE\ANYMP4\*.* ..\BUILD\CD\ANYMP4 > NUL
REM Dossier Multimedia : Visionneuse video (VIDPLAY.PAS) : lecture des videos
REM MP4, MOV, FLV, AVI, WMV... avec le son (MDM.DLL) ; moteurs repris
REM d'ANYMP4.PAS ; plus de 4 Mo en memoire (section .reloc) ; exemples
REM IMAGE\VIDPLAY dans C:\VIDPLAY
ECHO == Visionneuse video (OS2PC : APPS\VIDPLAY.PAS)
..\BUILD\OS2PC -Q ..\APPS\VIDPLAY.PAS ..\BUILD\CD\VIDPLAY.EXE
IF NOT EXIST ..\BUILD\CD\VIDPLAY.EXE GOTO ERREUR
IF NOT EXIST ..\BUILD\CD\VIDPLAY\NUL MD ..\BUILD\CD\VIDPLAY
COPY ..\IMAGE\VIDPLAY\*.* ..\BUILD\CD\VIDPLAY > NUL
REM Dossier Developer Kit : GW-BASIC (GWBASIC.PAS, du depot GWBASIC-0),
REM interpreteur GW-BASIC sur Presentation Manager ; exemples IMAGE\GWBASIC
REM (.BAS) dans C:\GWBASIC
ECHO == GW-BASIC (OS2PC : APPS\GWBASIC.PAS, du depot GWBASIC-0)
..\BUILD\OS2PC -Q ..\APPS\GWBASIC.PAS ..\BUILD\CD\GWBASIC.EXE
IF NOT EXIST ..\BUILD\CD\GWBASIC.EXE GOTO ERREUR
IF NOT EXIST ..\BUILD\CD\GWBASIC\NUL MD ..\BUILD\CD\GWBASIC
COPY ..\IMAGE\GWBASIC\*.BAS ..\BUILD\CD\GWBASIC > NUL
REM Dossier Developer Kit : QBASIC (APPS\QBASIC.PAS), environnement QBasic
REM (editeur bleu, interpreteur structure, SCREEN 12/13) ; exemples
REM IMAGE\QBASIC (.BAS) dans C:\QBASIC
ECHO == QBASIC (OS2PC : APPS\QBASIC.PAS)
..\BUILD\OS2PC -Q ..\APPS\QBASIC.PAS ..\BUILD\CD\QBASIC.EXE
IF NOT EXIST ..\BUILD\CD\QBASIC.EXE GOTO ERREUR
IF NOT EXIST ..\BUILD\CD\QBASIC\NUL MD ..\BUILD\CD\QBASIC
COPY ..\IMAGE\QBASIC\*.BAS ..\BUILD\CD\QBASIC > NUL
REM Dossier Developer Kit : Zero QuickPascal (QP.PAS de la racine, compile
REM avec les commandes), EDI texte qui compile avec OS2PC --quickpascal ;
REM exemples IMAGE\QP (.PAS) dans C:\QP
IF NOT EXIST ..\BUILD\CD\QP\NUL MD ..\BUILD\CD\QP
COPY ..\IMAGE\QP\*.PAS ..\BUILD\CD\QP > NUL
REM Dossier Developer Kit : Zero CodeView (CV.PAS de la racine, compile par la
REM boucle des commandes), debogueur en mode texte dans l'esprit de CodeView ;
REM son exemple IMAGE\CV\CVDEMO.PAS est compile avec -GD (carte CVDEMO.MAP :
REM symboles des procedures) dans C:\CV, avec son source (CV /TEST s'en sert)
ECHO == Zero CodeView : exemple CVDEMO (OS2PC -GD : IMAGE\CV\CVDEMO.PAS)
IF NOT EXIST ..\BUILD\CD\CV\NUL MD ..\BUILD\CD\CV
..\BUILD\OS2PC -Q -GD ..\IMAGE\CV\CVDEMO.PAS ..\BUILD\CD\CV\CVDEMO.EXE
IF NOT EXIST ..\BUILD\CD\CV\CVDEMO.EXE GOTO ERREUR
COPY ..\IMAGE\CV\CVDEMO.PAS ..\BUILD\CD\CV > NUL
REM Zero CodeView (demande 148) : second exemple IMAGE\CV\CVEXC.PAS (division
REM par zero : arret sur l'exception, correction R EBX 4 puis reprise), lui
REM aussi compile avec -GD (carte CVEXC.MAP avec les lignes "LINE n adresse")
ECHO == Zero CodeView : exemple CVEXC (OS2PC -GD : IMAGE\CV\CVEXC.PAS)
..\BUILD\OS2PC -Q -GD ..\IMAGE\CV\CVEXC.PAS ..\BUILD\CD\CV\CVEXC.EXE
IF NOT EXIST ..\BUILD\CD\CV\CVEXC.EXE GOTO ERREUR
COPY ..\IMAGE\CV\CVEXC.PAS ..\BUILD\CD\CV > NUL
REM Dossier Developer Kit : MASM (MASM.PAS de la racine, compile avec les
REM commandes), macro assembleur 8086 du depot DEV-COOLS ; exemples
REM IMAGE\MASM (.ASM) dans C:\MASM
IF NOT EXIST ..\BUILD\CD\MASM\NUL MD ..\BUILD\CD\MASM
COPY ..\IMAGE\MASM\*.ASM ..\BUILD\CD\MASM > NUL
REM Dossier Developer Kit : HC et RC (HC.PAS et RC.PAS de la racine,
REM compiles avec les commandes), portes du depot DEV-COOLS : HC, compilateur
REM d'aide WinHelp (.HPJ + .RTF -> .HLP), exemples IMAGE\HC dans C:\HC ;
REM RC, compilateur de ressources d'OS/2 et de Windows, exemples IMAGE\RC dans
REM C:\RC ; RCDEMO.EXE compile par OS2PC, ressources liees par RC construit
REM pour l'hote par Free Pascal
REM Demande 277 : IMAGE\HC compte aussi CMDINDEX.HPJ et CMDINDEX.RTF (index
REM |KWBTREE de 286 mots-cles) et AIDE95.HPJ et AIDE95.RTF (projet WinHelp 4,
REM [CONTENTS] -> AIDE95.CNT) ; les .HLP et .CNT ne sont pas livres (HC les
REM produit)
IF NOT EXIST ..\BUILD\CD\HC\NUL MD ..\BUILD\CD\HC
COPY ..\IMAGE\HC\*.* ..\BUILD\CD\HC > NUL
IF NOT EXIST ..\BUILD\CD\RC\NUL MD ..\BUILD\CD\RC
COPY ..\IMAGE\RC\*.* ..\BUILD\CD\RC > NUL
fpc -Mtp -O1 -FE..\BUILD -oRCHOTE.EXE ..\RC.PAS
IF ERRORLEVEL 1 GOTO ERREUR
..\BUILD\OS2PC -Q ..\IMAGE\RC\RCDEMO.PAS ..\BUILD\CD\RC\RCDEMO.EXE
IF NOT EXIST ..\BUILD\CD\RC\RCDEMO.EXE GOTO ERREUR
CD ..\BUILD\CD\RC
..\..\RCHOTE RCDEMO.RC RCDEMO.EXE > NUL
CD ..\..\..\KERNEL
REM LXDEMO.EXE (demande 276) : executable LX compile par OS2PC -COS2LX ; RC
REM lie ses ressources (ASSOCTABLE, macros, BITMAP et FONT de Windows
REM converties au format d'OS/2...) dans un objet de ressources du LX
..\BUILD\OS2PC -Q -COS2LX ..\IMAGE\RC\LXDEMO.PAS ..\BUILD\CD\RC\LXDEMO.EXE
IF NOT EXIST ..\BUILD\CD\RC\LXDEMO.EXE GOTO ERREUR
CD ..\BUILD\CD\RC
..\..\RCHOTE LXDEMO.RC LXDEMO.EXE > NUL
CD ..\..\..\KERNEL
REM Dossier Developer Kit : assembleurs de DEV-COOLS a la racine (compiles
REM avec les commandes) : ML, ASM68, ASM8080, ASMZ80, ASM6502, ASMZ8000,
REM OS9ASM, ASM430, ASM89, ASMPCODE et ASMARM ; exemples IMAGE\ASMDEV dans
REM C:\ASMDEV, ouverts par Assembler Developer (APPS\ASMDEV.PAS)
IF NOT EXIST ..\BUILD\CD\ASMDEV\NUL MD ..\BUILD\CD\ASMDEV
COPY ..\IMAGE\ASMDEV\*.* ..\BUILD\CD\ASMDEV > NUL
REM Dossier Developer Kit : Assembler Developer (APPS\ASMDEV.PAS), EDI MDI des
REM onze assembleurs : coloration par processeur, choix du processeur dans le
REM menu Assembleur, F9 assembler, Ctrl+F9 executer (simulateur integre, ou
REM session OS/2 pour le 80386, emulateur Atari ST pour un .PRG 68000)
ECHO == Assembler Developer (OS2PC : APPS\ASMDEV.PAS, EDI des assembleurs de DEV-COOLS)
..\BUILD\OS2PC -Q ..\APPS\ASMDEV.PAS ..\BUILD\CD\ASMDEV.EXE
IF NOT EXIST ..\BUILD\CD\ASMDEV.EXE GOTO ERREUR
REM Dossier Developer Kit : Pascal/4 (PASCAL4.PAS de la racine, compile avec
REM les commandes), compilateur Pascal/4 (Pascal + apports de gestion
REM d'ABAP/4, SQL integre, rapports, ecrans, RFC) qui fait compiler par
REM OS2PC.EXE ; exemples IMAGE\PASCAL4 (.P4, ODBC.INI) dans C:\PASCAL4
IF NOT EXIST ..\BUILD\CD\PASCAL4\NUL MD ..\BUILD\CD\PASCAL4
COPY ..\IMAGE\PASCAL4\*.P4 ..\BUILD\CD\PASCAL4 > NUL
COPY ..\IMAGE\PASCAL4\ODBC.INI ..\BUILD\CD\PASCAL4 > NUL
REM Dossier Developer Kit : Pascal/4 Developer (P4DEV.PAS), EDI du langage
REM Pascal/4 (menus OS/2, compilateur externe PASCAL4.EXE, importation
REM ABAP/4 en Pascal/4, modeles, concepteur d'ecrans et de formulaires) ;
REM exemple ABAP/4 ZVENTES.ABP dans C:\PASCAL4
ECHO == Pascal/4 Developer (OS2PC : APPS\P4DEV.PAS, EDI de PASCAL4.EXE)
..\BUILD\OS2PC -Q ..\APPS\P4DEV.PAS ..\BUILD\CD\P4DEV.EXE
IF NOT EXIST ..\BUILD\CD\P4DEV.EXE GOTO ERREUR
COPY ..\IMAGE\PASCAL4\*.ABP ..\BUILD\CD\PASCAL4 > NUL
REM Dossier Developer Kit : Zero C# (CSC.PAS de la racine, compile avec les
REM commandes), compilateur compatible C# (executables OS/2 LX, Windows PE,
REM DOS MZ, sans outil externe) ; Zero C# Developer (APPS\CSDEV.PAS) est son
REM EDI (fenetres multiples, coloration C#), qui ne lance que CSC.EXE
ECHO == Zero C# Developer (OS2PC : APPS\CSDEV.PAS, EDI de CSC.EXE)
..\BUILD\OS2PC -Q ..\APPS\CSDEV.PAS ..\BUILD\CD\CSDEV.EXE
IF NOT EXIST ..\BUILD\CD\CSDEV.EXE GOTO ERREUR
REM Dossier Developer Kit : Zero Node.js (NODE.PAS, NPM.PAS et NPX.PAS de
REM la racine, compiles avec les commandes) : moteur JavaScript compatible
REM Node.js, gestionnaire de paquets compatible npm, executeur compatible npx ;
REM Zero Node.js Developer (APPS\NODEDEV.PAS) est leur EDI (fenetres
REM multiples, coloration JavaScript) ; exemples IMAGE\NODEJS dans C:\NODEJS
ECHO == Zero Node.js Developer (OS2PC : APPS\NODEDEV.PAS, EDI de NODE, NPM et NPX)
..\BUILD\OS2PC -Q ..\APPS\NODEDEV.PAS ..\BUILD\CD\NODEDEV.EXE
IF NOT EXIST ..\BUILD\CD\NODEDEV.EXE GOTO ERREUR
IF NOT EXIST ..\BUILD\CD\NODEJS\NUL MD ..\BUILD\CD\NODEJS
COPY ..\IMAGE\NODEJS\*.JS ..\BUILD\CD\NODEJS > NUL
REM Perl Developer (APPS\PERLDEV.PAS, dossier Developer Kit, demande 220) :
REM EDI multifenetre de Perl (coloration Perl, menus OS/2) qui lance
REM PERL.EXE dans un pseudo-terminal du noyau et CPAN.EXE dans une fenetre
REM OS/2 ; Fichier, Exemples ouvre C:\PERL
ECHO == Perl Developer (OS2PC : APPS\PERLDEV.PAS, EDI de PERL.EXE et CPAN.EXE)
..\BUILD\OS2PC -Q ..\APPS\PERLDEV.PAS ..\BUILD\CD\PERLDEV.EXE
IF NOT EXIST ..\BUILD\CD\PERLDEV.EXE GOTO ERREUR
REM PHP Developer (APPS\PHPDEV.PAS, dossier Developer Kit, demande 251) :
REM EDI multifenetre (MDI) de PHP, Smarty et Twig (coloration, menus OS/2)
REM qui execute les scripts par le PHP du Serveur Web (WEBSRV /PSP) dans un
REM pseudo-terminal du noyau ; exemples IMAGE\PHP dans C:\PHP
ECHO == PHP Developer (OS2PC : APPS\PHPDEV.PAS, EDI de PHP, Smarty et Twig)
..\BUILD\OS2PC -Q ..\APPS\PHPDEV.PAS ..\BUILD\CD\PHPDEV.EXE
IF NOT EXIST ..\BUILD\CD\PHPDEV.EXE GOTO ERREUR
IF NOT EXIST ..\BUILD\CD\PHP\NUL MD ..\BUILD\CD\PHP
COPY ..\IMAGE\PHP\*.* ..\BUILD\CD\PHP > NUL
REM Python Developer (APPS\PYDEV.PAS, dossier Developer Kit, demande 226) :
REM EDI multifenetre (MDI) de PYTHON3.EXE, menus OS/2, coloration Python ;
REM PYTHON3.EXE dans un pseudo-terminal du noyau (Sortie, console Python) ;
REM exemples IMAGE\PYTHON dans C:\PYTHON
ECHO == Python Developer (OS2PC : APPS\PYDEV.PAS, EDI de PYTHON3.EXE)
..\BUILD\OS2PC -Q ..\APPS\PYDEV.PAS ..\BUILD\CD\PYDEV.EXE
IF NOT EXIST ..\BUILD\CD\PYDEV.EXE GOTO ERREUR
IF NOT EXIST ..\BUILD\CD\PYTHON\NUL MD ..\BUILD\CD\PYTHON
COPY ..\IMAGE\PYTHON\*.PY ..\BUILD\CD\PYTHON > NUL
REM Zero Perl (PERL.PAS) et Zero CPAN (CPAN.PAS), racine, demande 219 :
REM interprete Perl 5 et clone de cpan(1), compiles avec les commandes ;
REM exemples IMAGE\PERL (.PL) dans C:\PERL (Perl Developer : Fichier, Exemples)
IF NOT EXIST ..\BUILD\CD\PERL\NUL MD ..\BUILD\CD\PERL
COPY ..\IMAGE\PERL\*.PL ..\BUILD\CD\PERL > NUL
REM Grep pour OS2Zero (APPS\ZGREP.PAS, dossier Systeme OS2-Zero) : recherche
REM de texte ou d'expressions regulieres dans les fichiers d'un dossier,
REM avec remplacement ; ouvert aussi par le menu contextuel de l'Explorateur.
ECHO == Grep pour OS2Zero (OS2PC : APPS\ZGREP.PAS)
..\BUILD\OS2PC -Q ..\APPS\ZGREP.PAS ..\BUILD\CD\ZGREP.EXE
IF NOT EXIST ..\BUILD\CD\ZGREP.EXE GOTO ERREUR

REM Editeur Hex (APPS\HEXEDIT.PAS, dossier Systeme OS2-Zero) : un fichier en
REM hexadecimal et en texte, barre de defilement, recherche de texte ou
REM d'octets, modification en mode edition ; ouvert aussi par le menu
REM contextuel d'un fichier dans l'Explorateur OS2-Zero
ECHO == Editeur Hex (OS2PC : APPS\HEXEDIT.PAS)
..\BUILD\OS2PC -Q ..\APPS\HEXEDIT.PAS ..\BUILD\CD\HEXEDIT.EXE
IF NOT EXIST ..\BUILD\CD\HEXEDIT.EXE GOTO ERREUR

REM Archive compresse (APPS\ARCHIVE.PAS, dossier Systeme OS2-Zero) : gestionnaire
REM d'archives dans l'esprit de 7-Zip et WinZip, a l'apparence d'OS/2 : parcourir
REM les disques et les archives comme des dossiers, ajouter, extraire, tester,
REM copier, deplacer, supprimer ; formats ZIP, ARJ, LZH, ARC, ZOO, GZIP, TAR,
REM TAR.GZ, BZIP2, XZ, COMPRESS (.Z), PAK et CPIO ; l'Explorateur OS2-Zero le
REM lance par le menu contextuel d'une archive (Visualiser, Decompresser ici,
REM Decompresser..., Tester) et de toute selection (Ajouter a l'archive...).
REM ARCHIVE /TEST fait l'essai de tous les formats (sortie sur COM1).
ECHO == Archive compresse (OS2PC : APPS\ARCHIVE.PAS)
..\BUILD\OS2PC -Q ..\APPS\ARCHIVE.PAS ..\BUILD\CD\ARCHIVE.EXE
IF NOT EXIST ..\BUILD\CD\ARCHIVE.EXE GOTO ERREUR
REM exemples de Zero C# IMAGE\CSHARP (.CS) dans C:\CSHARP
IF NOT EXIST ..\BUILD\CD\CSHARP\NUL MD ..\BUILD\CD\CSHARP
COPY ..\IMAGE\CSHARP\*.CS ..\BUILD\CD\CSHARP > NUL
REM demande 326 : C:\SQLDATA, base de demonstration du site ASP.NET boso
REM (BOSODB.CMD, BOSODEMO.SQL) pour le SqlClient de Zero C# sur SQLCMD
IF NOT EXIST ..\BUILD\CD\SQLDATA\NUL MD ..\BUILD\CD\SQLDATA
COPY ..\IMAGE\SQLDATA\BOSODB.CMD ..\BUILD\CD\SQLDATA > NUL
COPY ..\IMAGE\SQLDATA\BOSODEMO.SQL ..\BUILD\CD\SQLDATA > NUL
REM Dossier Developer Kit : ADAC (ADAC.PAS de la racine), compilateur Ada
REM (LX OS/2, PE Windows, MZ DOS, bibliotheque standard integree) ; Ada
REM Developer (APPS\ADADEV.PAS) est son EDI MDI ; exemples IMAGE\ADA dans C:\ADA
ECHO == Ada Developer (OS2PC : APPS\ADADEV.PAS, EDI de ADAC.EXE)
..\BUILD\OS2PC -Q ..\APPS\ADADEV.PAS ..\BUILD\CD\ADADEV.EXE
IF NOT EXIST ..\BUILD\CD\ADADEV.EXE GOTO ERREUR
IF NOT EXIST ..\BUILD\CD\ADA\NUL MD ..\BUILD\CD\ADA
COPY ..\IMAGE\ADA\*.AD? ..\BUILD\CD\ADA > NUL
REM Dossier Developer Kit : MODULA2C (MODULA2C.PAS de la racine), compilateur
REM Modula-2 (LX OS/2, PE Windows, MZ DOS, bibliotheques PIM et ISO integrees) ;
REM Modula-2 Developer (APPS\M2DEV.PAS) est son EDI MDI ; exemples IMAGE\MODULA2
REM dans C:\MODULA2
ECHO == Modula-2 Developer (OS2PC : APPS\M2DEV.PAS, EDI de MODULA2C.EXE)
..\BUILD\OS2PC -Q ..\APPS\M2DEV.PAS ..\BUILD\CD\M2DEV.EXE
IF NOT EXIST ..\BUILD\CD\M2DEV.EXE GOTO ERREUR
IF NOT EXIST ..\BUILD\CD\MODULA2\NUL MD ..\BUILD\CD\MODULA2
COPY ..\IMAGE\MODULA2\*.MOD ..\BUILD\CD\MODULA2 > NUL
COPY ..\IMAGE\MODULA2\*.DEF ..\BUILD\CD\MODULA2 > NUL
REM Dossier Developer Kit : OBERONC (OBERONC.PAS de la racine), compilateur
REM Oberon (LX OS/2, PE Windows, MZ DOS, modules Oakwood et DEV-COOLS integres) ;
REM Oberon Developer (APPS\OBERDEV.PAS) est son EDI MDI ; exemples IMAGE\OBERON
REM dans C:\OBERON
ECHO == Oberon Developer (OS2PC : APPS\OBERDEV.PAS, EDI d'OBERONC.EXE)
..\BUILD\OS2PC -Q ..\APPS\OBERDEV.PAS ..\BUILD\CD\OBERDEV.EXE
IF NOT EXIST ..\BUILD\CD\OBERDEV.EXE GOTO ERREUR
IF NOT EXIST ..\BUILD\CD\OBERON\NUL MD ..\BUILD\CD\OBERON
COPY ..\IMAGE\OBERON\*.OBN ..\BUILD\CD\OBERON > NUL
REM Dossier Developer Kit : F77C (F77C.PAS de la racine), compilateur
REM Fortran 77 de DEV-COOLS (cibles OS/2, Windows et DOS) ; Fortran 77
REM Developer (APPS\F77DEV.PAS) est son EDI MDI ; exemples IMAGE\F77 dans C:\F77
ECHO == Fortran 77 Developer (OS2PC : APPS\F77DEV.PAS, EDI de F77C.EXE)
..\BUILD\OS2PC -Q ..\APPS\F77DEV.PAS ..\BUILD\CD\F77DEV.EXE
IF NOT EXIST ..\BUILD\CD\F77DEV.EXE GOTO ERREUR
IF NOT EXIST ..\BUILD\CD\F77\NUL MD ..\BUILD\CD\F77
COPY ..\IMAGE\F77\*.F ..\BUILD\CD\F77 > NUL
REM Dossier Developer Kit : COBOLC (COBOLC.PAS de la racine), compilateur
REM COBOL de DEV-COOLS (cibles OS/2, Windows et DOS) ; Cobol Developer
REM (APPS\COBOLDEV.PAS) est son EDI MDI ; exemples IMAGE\COBOL dans C:\COBOL
ECHO == Cobol Developer (OS2PC : APPS\COBOLDEV.PAS, EDI de COBOLC.EXE)
..\BUILD\OS2PC -Q ..\APPS\COBOLDEV.PAS ..\BUILD\CD\COBOLDEV.EXE
IF NOT EXIST ..\BUILD\CD\COBOLDEV.EXE GOTO ERREUR
IF NOT EXIST ..\BUILD\CD\COBOL\NUL MD ..\BUILD\CD\COBOL
COPY ..\IMAGE\COBOL\*.* ..\BUILD\CD\COBOL > NUL
REM Dossier Developer Kit : CPPC (CPPC.PAS de la racine), compilateur C++ de
REM DEV-COOLS (cibles OS/2, Windows et DOS) ; C++ Developer (APPS\CPPDEV.PAS)
REM est son EDI MDI ; exemples IMAGE\CPP dans C:\CPP
REM demande 254 : CPPC /T:MACOSARM64 (Mach-O arm64 signe ad hoc) ; C++
REM Developer : Projet, Cible, macOS 64 bits ARM
ECHO == C++ Developer (OS2PC : APPS\CPPDEV.PAS, EDI de CPPC.EXE)
..\BUILD\OS2PC -Q ..\APPS\CPPDEV.PAS ..\BUILD\CD\CPPDEV.EXE
IF NOT EXIST ..\BUILD\CD\CPPDEV.EXE GOTO ERREUR
IF NOT EXIST ..\BUILD\CD\CPP\NUL MD ..\BUILD\CD\CPP
COPY ..\IMAGE\CPP\*.* ..\BUILD\CD\CPP > NUL
REM Dossier Developer Kit : Zero Turbo C++ (TC.PAS de la racine, compile par
REM la boucle des *.PAS ; demande 228), EDI texte a la facon de Turbo C++ 3.0
REM qui compile avec CPPC.EXE --turbocpp (cibles DOS, Windows et OS/2) ;
REM exemples IMAGE\TCPP dans C:\TCPP
REM demande 237 : cibles Linux 32 et 64 bits (CPPC /T:LINUX32, /T:LINUX64),
REM exemples LINUX.CPP et LINUXARG.CPP
REM demande 241 : cible macOS 64 bits (CPPC /T:MACOS64, Mach-O x86-64 lance
REM par MACHORUN.EXE), exemple MACOS.CPP
REM demande 254 : cible macOS 64 bits ARM (CPPC /T:MACOSARM64, Mach-O arm64
REM signe ad hoc, lance par MACHORUN.EXE), exemple MACARM.CPP
REM demande 262 : cible Android ARM64 (CPPC /T:ANDROID64, demande 263 : ELF
REM aarch64 PIE statique ; Ctrl+F9 le lance par MACHORUN.EXE), exemple
REM ANDROID.CPP ; C++ Developer : Projet, Cible, Android ARM64
IF NOT EXIST ..\BUILD\CD\TCPP\NUL MD ..\BUILD\CD\TCPP
COPY ..\IMAGE\TCPP\*.* ..\BUILD\CD\TCPP > NUL
REM Dossier Developer Kit : RUSTC (RUSTC.PAS de la racine), compilateur Rust
REM de DEV-COOLS (cibles OS/2, Windows et DOS) ; Rust Developer
REM (APPS\RUSTDEV.PAS) est son EDI MDI ; exemples IMAGE\RUST dans C:\RUST
ECHO == Rust Developer (OS2PC : APPS\RUSTDEV.PAS, EDI de RUSTC.EXE)
..\BUILD\OS2PC -Q ..\APPS\RUSTDEV.PAS ..\BUILD\CD\RUSTDEV.EXE
IF NOT EXIST ..\BUILD\CD\RUSTDEV.EXE GOTO ERREUR
IF NOT EXIST ..\BUILD\CD\RUST\NUL MD ..\BUILD\CD\RUST
COPY ..\IMAGE\RUST\*.* ..\BUILD\CD\RUST > NUL
REM Dossier Developer Kit : TSC (TSC.PAS de la racine), compilateur TypeScript
REM "Zero TypeScript" compatible tsc 5.9 (JavaScript ES3 a ESNext ; avec
REM --platform os2|win|dos, executables natifs LX, PE ou MZ) ; TypeScript
REM Developer (APPS\TSDEV.PAS) est son EDI MDI ; exemples IMAGE\TS dans C:\TS
ECHO == TypeScript Developer (OS2PC : APPS\TSDEV.PAS, EDI de TSC.EXE)
..\BUILD\OS2PC -Q ..\APPS\TSDEV.PAS ..\BUILD\CD\TSDEV.EXE
IF NOT EXIST ..\BUILD\CD\TSDEV.EXE GOTO ERREUR
IF NOT EXIST ..\BUILD\CD\TS\NUL MD ..\BUILD\CD\TS
COPY ..\IMAGE\TS\*.* ..\BUILD\CD\TS > NUL
REM Dossier Developer Kit : JAVAC (JAVAC.PAS de la racine ; demande 406),
REM compilateur Java de DEV-COOLS (fichiers .class, ou executables OS/2,
REM Windows et DOS avec /T:) ; exemples IMAGE\JAVA dans C:\JAVA
IF NOT EXIST ..\BUILD\CD\JAVA\NUL MD ..\BUILD\CD\JAVA
COPY ..\IMAGE\JAVA\*.JAV ..\BUILD\CD\JAVA > NUL

REM Dossier Developer Kit : PL1C (PL1C.PAS de la racine ; demande 270),
REM compilateur PL/I de DEV-COOLS (cibles OS/2, Windows et DOS) ; PL/1
REM Developer (APPS\PL1DEV.PAS ; demande 271) est son EDI MDI ; exemples
REM IMAGE\PL1 dans C:\PL1
ECHO == PL/1 Developer (OS2PC : APPS\PL1DEV.PAS, EDI de PL1C.EXE)
..\BUILD\OS2PC -Q ..\APPS\PL1DEV.PAS ..\BUILD\CD\PL1DEV.EXE
IF NOT EXIST ..\BUILD\CD\PL1DEV.EXE GOTO ERREUR
IF NOT EXIST ..\BUILD\CD\PL1\NUL MD ..\BUILD\CD\PL1
COPY ..\IMAGE\PL1\*.* ..\BUILD\CD\PL1 > NUL

REM Commande JOVIALC (JOVIALC.PAS de la racine ; demande 386), compilateur
REM Jovial 73 d'apres JOVIAL86.PAS et JOVCW32.PAS du depot DEV-COOLS (cibles
REM OS/2, Windows et DOS) ; exemples IMAGE\JOVIAL (.JOV, NAVCONST.CPL) dans
REM C:\JOVIAL
IF NOT EXIST ..\BUILD\CD\JOVIAL\NUL MD ..\BUILD\CD\JOVIAL
COPY ..\IMAGE\JOVIAL\*.* ..\BUILD\CD\JOVIAL > NUL
REM Jovial Developer (APPS\JOVDEV.PAS ; demande 404) : EDI MDI de JOVIALC
REM (coloration du Jovial 73, retrait automatique, procedures du fichier,
REM aller a la definition, COMPOOL, projets .JVP) ; il ne lance que
REM JOVIALC.EXE (progression par \SHAREMEM\ZJOVC.PRG) ; exemples dans C:\JOVIAL
ECHO == Jovial Developer (OS2PC : APPS\JOVDEV.PAS, EDI de JOVIALC.EXE)
..\BUILD\OS2PC -Q ..\APPS\JOVDEV.PAS ..\BUILD\CD\JOVDEV.EXE
IF NOT EXIST ..\BUILD\CD\JOVDEV.EXE GOTO ERREUR

REM Dossier Developer Kit (demandes 266 et 267) : RUBYC (RUBYC.PAS de la
REM racine), compilateur Ruby en code natif (cibles OS/2, Windows et DOS) ;
REM Ruby Developer (APPS\RUBYDEV.PAS) est son EDI MDI ; exemples IMAGE\RUBY
REM dans C:\RUBY
ECHO == Ruby Developer (OS2PC : APPS\RUBYDEV.PAS, EDI de RUBYC.EXE)
..\BUILD\OS2PC -Q ..\APPS\RUBYDEV.PAS ..\BUILD\CD\RUBYDEV.EXE
IF NOT EXIST ..\BUILD\CD\RUBYDEV.EXE GOTO ERREUR
IF NOT EXIST ..\BUILD\CD\RUBY\NUL MD ..\BUILD\CD\RUBY
COPY ..\IMAGE\RUBY\*.* ..\BUILD\CD\RUBY > NUL
REM Commande SASS (SASS.PAS de la racine, compilee avec les commandes ;
REM demande 272) : compilateur SCSS vers CSS porte du depot DEV-COOLS ;
REM exemples IMAGE\SASS (.SCS) dans C:\SASS
IF NOT EXIST ..\BUILD\CD\SASS\NUL MD ..\BUILD\CD\SASS
COPY ..\IMAGE\SASS\*.* ..\BUILD\CD\SASS > NUL
REM Dossier Developer Kit : Vitrine Studio (APPS\DEVENV.PAS), solutions .SLN,
REM generation par CSC.EXE et CPPC.EXE, Git ; solution d'exemple dans C:\VITRINE
ECHO == Vitrine Studio (OS2PC : APPS\DEVENV.PAS, solutions .SLN, CSC et CPPC)
..\BUILD\OS2PC -Q ..\APPS\DEVENV.PAS ..\BUILD\CD\DEVENV.EXE
IF NOT EXIST ..\BUILD\CD\DEVENV.EXE GOTO ERREUR
IF NOT EXIST ..\BUILD\CD\VITRINE\NUL MD ..\BUILD\CD\VITRINE
COPY ..\IMAGE\VITRINE\*.* ..\BUILD\CD\VITRINE > NUL
REM Dossier Developer Kit : Vitrine Studio Code (APPS\CODE.PAS), editeur de code
REM (CODE . ouvre le dossier courant) ; projet d'exemple dans C:\VSCODE
ECHO == Vitrine Studio Code (OS2PC : APPS\CODE.PAS, editeur de code, CODE .)
..\BUILD\OS2PC -Q ..\APPS\CODE.PAS ..\BUILD\CD\CODE.EXE
IF NOT EXIST ..\BUILD\CD\CODE.EXE GOTO ERREUR
IF NOT EXIST ..\BUILD\CD\VSCODE\NUL MD ..\BUILD\CD\VSCODE
COPY ..\IMAGE\VSCODE\*.* ..\BUILD\CD\VSCODE > NUL
REM Dossier Developer Kit : ZeroCode (APPS\ZEROCODE.PAS), agent de programmation
REM dans l'esprit d'OpenCode (sessions, outils, compilation, API d'Anthropic,
REM d'OpenAI, de Google, serveur compatible OpenAI, modele GGUF local ; /P,
REM /STDIO et /SERVEUR pour d'autres programmes) ; exemples dans C:\ZEROCODE
ECHO == ZeroCode (OS2PC : APPS\ZEROCODE.PAS, agent de programmation)
..\BUILD\OS2PC -Q ..\APPS\ZEROCODE.PAS ..\BUILD\CD\ZEROCODE.EXE
IF NOT EXIST ..\BUILD\CD\ZEROCODE.EXE GOTO ERREUR
IF NOT EXIST ..\BUILD\CD\ZEROCODE\NUL MD ..\BUILD\CD\ZEROCODE
COPY ..\IMAGE\ZEROCODE\*.* ..\BUILD\CD\ZEROCODE > NUL
REM Dossier Developer Kit : Logo (APPS\LOGO.PAS), langage Logo a tortue porte
REM de LOGO.PAS du depot DEV-COOLS ; exemples IMAGE\LOGO dans C:\LOGO
ECHO == Logo (OS2PC : APPS\LOGO.PAS, langage a tortue du depot DEV-COOLS)
..\BUILD\OS2PC -Q ..\APPS\LOGO.PAS ..\BUILD\CD\LOGO.EXE
IF NOT EXIST ..\BUILD\CD\LOGO.EXE GOTO ERREUR
IF NOT EXIST ..\BUILD\CD\LOGO\NUL MD ..\BUILD\CD\LOGO
COPY ..\IMAGE\LOGO\*.* ..\BUILD\CD\LOGO > NUL
REM Commande PSCRIPT (PSCRIPT.PAS de la racine) : interpreteur PascalScript
REM porte de DEV-COOLS ; exemples IMAGE\PSCRIPT dans C:\PSCRIPT
IF NOT EXIST ..\BUILD\CD\PSCRIPT\NUL MD ..\BUILD\CD\PSCRIPT
COPY ..\IMAGE\PSCRIPT\*.* ..\BUILD\CD\PSCRIPT > NUL
REM Commande CSCRIPT (CSCRIPT.PAS de la racine) : hote de script VBScript
REM porte de DEV-COOLS ; exemples IMAGE\CSCRIPT dans C:\CSCRIPT
IF NOT EXIST ..\BUILD\CD\CSCRIPT\NUL MD ..\BUILD\CD\CSCRIPT
COPY ..\IMAGE\CSCRIPT\*.* ..\BUILD\CD\CSCRIPT > NUL
REM Commande CONDA (CONDA.PAS de la racine) : clone de la commande conda
REM (environnements et paquets Python) ; canal local IMAGE\CONDAPKG dans C:\CONDAPKG
IF NOT EXIST ..\BUILD\CD\CONDAPKG\NUL MD ..\BUILD\CD\CONDAPKG
COPY ..\IMAGE\CONDAPKG\*.* ..\BUILD\CD\CONDAPKG > NUL
REM Commande PIP (PIP.PAS de la racine) : clone de pip 24.3.1 (wheels Python
REM pures, PyPI ou index local) ; index local IMAGE\PIPPKG (INDEX.JSN et wheels) dans C:\PIPPKG
IF NOT EXIST ..\BUILD\CD\PIPPKG\NUL MD ..\BUILD\CD\PIPPKG
COPY ..\IMAGE\PIPPKG\*.* ..\BUILD\CD\PIPPKG > NUL
REM Dossier Developer Kit : ZeroConda (APPS\ZCONDA.PAS), interface de gestion
REM des environnements et des paquets Python dans l'esprit d'Anaconda Navigator
ECHO == ZeroConda (OS2PC : APPS\ZCONDA.PAS, interface de CONDA.EXE)
..\BUILD\OS2PC -Q ..\APPS\ZCONDA.PAS ..\BUILD\CD\ZCONDA.EXE
IF NOT EXIST ..\BUILD\CD\ZCONDA.EXE GOTO ERREUR
REM Dossier Productivite : Davidson Project (APPS\DAVIDSON.PAS), gestion de
REM projets portee de PROJECT.PAS du depot OFFICE-0 (menus et boites de PM) ;
REM projets d'exemple IMAGE\DAVIDSON dans C:\DAVIDSON
ECHO == Davidson Project (OS2PC : APPS\DAVIDSON.PAS, gestion de projets du depot OFFICE-0)
..\BUILD\OS2PC -Q ..\APPS\DAVIDSON.PAS ..\BUILD\CD\DAVIDSON.EXE
IF NOT EXIST ..\BUILD\CD\DAVIDSON.EXE GOTO ERREUR
IF NOT EXIST ..\BUILD\CD\DAVIDSON\NUL MD ..\BUILD\CD\DAVIDSON
COPY ..\IMAGE\DAVIDSON\*.* ..\BUILD\CD\DAVIDSON > NUL
REM Dossier Productivite : Acces (APPS\ACCES.PAS), bases de donnees portees
REM de ACCESS.PAS du depot OFFICE-0 (menus et boites de PM) ; bases d'exemple
REM IMAGE\ACCES dans C:\ACCES
ECHO == Acces (OS2PC : APPS\ACCES.PAS, bases de donnees du depot OFFICE-0)
..\BUILD\OS2PC -Q ..\APPS\ACCES.PAS ..\BUILD\CD\ACCES.EXE
IF NOT EXIST ..\BUILD\CD\ACCES.EXE GOTO ERREUR
IF NOT EXIST ..\BUILD\CD\ACCES\NUL MD ..\BUILD\CD\ACCES
COPY ..\IMAGE\ACCES\*.* ..\BUILD\CD\ACCES > NUL
REM Dossier Multimedia : Televiseur (TV.PAS de la racine) ; demonstration
REM IMAGE\TV\DEMO.TS (flux ATSC) dans C:\TV
IF NOT EXIST ..\BUILD\CD\TV\NUL MD ..\BUILD\CD\TV
COPY ..\IMAGE\TV\*.TS ..\BUILD\CD\TV > NUL
REM Dossier Developer Kit : SolderRun-BPM (APPS\SOLDERUN.PAS), editeur de
REM diagrammes de flux de donnees (DFD) hierarchiques, portage de SR.PAS du
REM depot CloneDRAW (menus de PM, fenetres de diagramme dans le style d'OS/2,
REM boites de dialogue de PM ; SOLDERUN /EXEMPLE ouvre un modele d'exemple)
ECHO == SolderRun-BPM (OS2PC : APPS\SOLDERUN.PAS, diagrammes de flux de donnees)
..\BUILD\OS2PC -Q ..\APPS\SOLDERUN.PAS ..\BUILD\CD\SOLDERUN.EXE
IF NOT EXIST ..\BUILD\CD\SOLDERUN.EXE GOTO ERREUR
REM Dossier Developer Kit : Test de charge (APPS\PMETER.PAS), portage sur
REM Presentation Manager de PMETER de DEV-COOLS (tests de charge HTTP dans
REM l'esprit de JMeter) : menus d'OS/2, look & feel de Warp 3 et API d'OS/2
ECHO == Test de charge (OS2PC : APPS\PMETER.PAS, PMETER de DEV-COOLS)
..\BUILD\OS2PC -Q ..\APPS\PMETER.PAS ..\BUILD\CD\PMETER.EXE
IF NOT EXIST ..\BUILD\CD\PMETER.EXE GOTO ERREUR
REM Commandes d'OS/2 : PMREXX (APPS\PMREXX.PAS), interpreteur REXX porte de
REM REXX.PAS du depot DEV-COOLS, sortie dans une fenetre de Presentation
REM Manager ; exemples IMAGE\PMREXX (.CMD) dans C:\PMREXX ; exemples de
REM PICVIEW (IMAGE\PICVIEW, .PIF) dans C:\PICVIEW ; INI.RC et INISYS.RC
REM (valeurs par defaut lues par MAKEINI) a la racine du CD
ECHO == PMREXX (OS2PC : APPS\PMREXX.PAS, REXX.PAS de DEV-COOLS sur PM)
..\BUILD\OS2PC -Q ..\APPS\PMREXX.PAS ..\BUILD\CD\PMREXX.EXE
IF NOT EXIST ..\BUILD\CD\PMREXX.EXE GOTO ERREUR
IF NOT EXIST ..\BUILD\CD\PMREXX\NUL MD ..\BUILD\CD\PMREXX
COPY ..\IMAGE\PMREXX\*.CMD ..\BUILD\CD\PMREXX > NUL
IF NOT EXIST ..\BUILD\CD\PICVIEW\NUL MD ..\BUILD\CD\PICVIEW
COPY ..\IMAGE\PICVIEW\*.PIF ..\BUILD\CD\PICVIEW > NUL
COPY ..\IMAGE\OS2INI\INI.RC ..\BUILD\CD > NUL
COPY ..\IMAGE\OS2INI\INISYS.RC ..\BUILD\CD > NUL
REM Dossier Developer Kit : Atelier de ressources (APPS\WORKSHOP.PAS), portage
REM sur Presentation Manager de WORKSHOP.PAS du depot DEV-COOLS (editeur de
REM ressources : dialogues, menus, chaines, accelerateurs, version, images ;
REM .RC, .RES 16 et 32 bits, Macintosh, GEM, script OS/2) ; exemples
REM IMAGE\WORKSHOP dans C:\WORKSHOP
ECHO == Atelier de ressources (OS2PC : APPS\WORKSHOP.PAS, WORKSHOP.PAS de DEV-COOLS)
..\BUILD\OS2PC -Q ..\APPS\WORKSHOP.PAS ..\BUILD\CD\WORKSHOP.EXE
IF NOT EXIST ..\BUILD\CD\WORKSHOP.EXE GOTO ERREUR
IF NOT EXIST ..\BUILD\CD\WORKSHOP\NUL MD ..\BUILD\CD\WORKSHOP
COPY ..\IMAGE\WORKSHOP\*.* ..\BUILD\CD\WORKSHOP > NUL
REM Commandes d'OS/2 : VIEW (APPS\VIEW.PAS), visualiseur des documents .INF/.HLP ;
REM IPFC compile la Reference des commandes (CMDREF.INF) et VIEW.INF. SETVER, SHARE,
REM SUBST, UNDELETE, UNPACK, VMDISK, XDFCOPY et TRACEFMT sont a la racine
ECHO == VIEW (OS2PC : APPS\VIEW.PAS ; IPFC : CMDREF.INF, VIEW.INF)
..\BUILD\OS2PC -Q ..\APPS\VIEW.PAS ..\BUILD\CD\VIEW.EXE
IF NOT EXIST ..\BUILD\CD\VIEW.EXE GOTO ERREUR
..\BUILD\IPFC /Q ..\IMAGE\VIEW\CMDREF.IPF ..\BUILD\CD\CMDREF.INF
IF ERRORLEVEL 1 GOTO ERREUR
..\BUILD\IPFC /Q ..\IMAGE\VIEW\VIEW.IPF ..\BUILD\CD\VIEW.INF
IF ERRORLEVEL 1 GOTO ERREUR
REM Reference du langage Pascal d'OS2-Zero (PASCAL.INF) : mots reserves, unites,
REM routines, types, constantes ; ouverte par Pascal Developer (Aide -> Index)
..\BUILD\IPFC /Q ..\IMAGE\VIEW\PASCAL.IPF ..\BUILD\CD\PASCAL.INF
IF ERRORLEVEL 1 GOTO ERREUR
REM Aide du bureau (BUREAU.INF) : livre illustre ouvert par le bouton Aide (?)
REM du LaunchPad, F1 sur le bureau, l'article Aide du menu du bureau et l'objet
REM Aide du bureau ; images : captures en BMP de 16 couleurs de IMAGE\VIEW\BUREAU\
..\BUILD\IPFC /Q ..\IMAGE\VIEW\BUREAU.IPF ..\BUILD\CD\BUREAU.INF
REM Reference des API d'OS2-Zero (APIREF.INF) : chaque DLL et pilote du
REM systeme et chaque fonction exportee (declaration Pascal, parametres, valeur
REM rendue, ce que fait OS2-Zero, exemples), d'apres DLL\*.PAS et le noyau ;
REM objet Reference des API du dossier Developer Kit (VIEW APIREF)
..\BUILD\IPFC /Q ..\IMAGE\VIEW\APIREF.IPF ..\BUILD\CD\APIREF.INF
IF ERRORLEVEL 1 GOTO ERREUR
REM Dossier Loisirs : Flight (APPS\FLIGHT.PAS), simulateur de vol de FLIGHT.PAS
REM du depot AVIONIX porte sur Presentation Manager (menus et boites de dialogue
REM d'OS/2) ; les 222 fiches IMAGE\FLIGHT (.FLT) vont dans C:\FLIGHT, les modeles
REM 3D sont les .VSP de C:\OPENVSP ; FLIGHT /TEST : essais sur COM1
ECHO == Flight (OS2PC : APPS\FLIGHT.PAS, FLIGHT.PAS du depot AVIONIX)
..\BUILD\OS2PC -Q ..\APPS\FLIGHT.PAS ..\BUILD\CD\FLIGHT.EXE
IF NOT EXIST ..\BUILD\CD\FLIGHT.EXE GOTO ERREUR
IF NOT EXIST ..\BUILD\CD\FLIGHT\NUL MD ..\BUILD\CD\FLIGHT
IF EXIST ..\BUILD\CD\*.FLT DEL ..\BUILD\CD\*.FLT
COPY ..\IMAGE\FLIGHT\*.FLT ..\BUILD\CD\FLIGHT > NUL
REM WIN-OS/2 (dossier Systeme OS2-Zero) : APPS\WINOS2.PAS, Windows 3.1 ecrit
REM en Pascal pour les programmes Windows 16 bits (NE), sessions isolees en
REM fenetre de PM ou plein ecran ; le noyau (partie 13g) lui confie un
REM programme Windows lance de CMD ou du bureau
ECHO == WIN-OS/2 (OS2PC : APPS\WINOS2.PAS)
..\BUILD\OS2PC -Q ..\APPS\WINOS2.PAS ..\BUILD\CD\WINOS2.EXE
IF NOT EXIST ..\BUILD\CD\WINOS2.EXE GOTO ERREUR
REM Atari ST (dossier Systeme OS2-Zero : Fenetre Atari ST et Atari ST plein
REM ecran) : APPS\ATARIST.PAS, 68000 et electronique du ST ; TOS, GEM et OSS
REM Personal Pascal recrits en Pascal ; programmes du ST (sources et
REM binaires) de IMAGE\ATARIST dans C:\ATARIST, le disque C: du ST
ECHO == Atari ST (OS2PC : APPS\ATARIST.PAS)
..\BUILD\OS2PC -Q ..\APPS\ATARIST.PAS ..\BUILD\CD\ATARIST.EXE
IF NOT EXIST ..\BUILD\CD\ATARIST.EXE GOTO ERREUR
IF NOT EXIST ..\BUILD\CD\ATARIST\NUL MD ..\BUILD\CD\ATARIST
COPY ..\IMAGE\ATARIST\*.* ..\BUILD\CD\ATARIST > NUL
REM Amiga (dossier Systeme OS2-Zero : Fenetre Amiga et Amiga plein ecran) :
REM APPS\AMIGA.PAS, 68000 et electronique de l'Amiga ; AmigaOS, AmigaDOS et
REM Workbench recrits en Pascal ; programmes HUNK, sources, images et sons
REM de IMAGE\AMIGA dans C:\AMIGA, le disque Workbench (DH0:)
ECHO == Amiga (OS2PC : APPS\AMIGA.PAS)
..\BUILD\OS2PC -Q ..\APPS\AMIGA.PAS ..\BUILD\CD\AMIGA.EXE
IF NOT EXIST ..\BUILD\CD\AMIGA.EXE GOTO ERREUR
IF NOT EXIST ..\BUILD\CD\AMIGA\NUL MD ..\BUILD\CD\AMIGA
COPY ..\IMAGE\AMIGA\*.* ..\BUILD\CD\AMIGA > NUL
REM Dossier Productivite : Zero 1-2-3 (123.PAS, a la racine : compile avec
REM les commandes), tableur en mode texte facon Lotus 1-2-3 (prototype 123.PAS
REM du depot Corail) ; lit et ecrit les .WK1 et .WKS ; feuilles d'exemple
REM IMAGE\123\*.WK1 dans C:\123, ou 123 se place lance sans fichier
IF NOT EXIST ..\BUILD\CD\123\NUL MD ..\BUILD\CD\123
COPY ..\IMAGE\123\*.WK1 ..\BUILD\CD\123 > NUL
REM Dossier Multimedia : Zero Scream Tracker (ST.PAS, a la racine : compile
REM avec les commandes), lecteur et editeur de modules .STM et .MOD en mode
REM texte ; modules d'exemple originaux IMAGE\ST (TOOLS\MKMODS.PY) dans C:\ST
IF NOT EXIST ..\BUILD\CD\ST\NUL MD ..\BUILD\CD\ST
COPY ..\IMAGE\ST\*.MOD ..\BUILD\CD\ST > NUL
COPY ..\IMAGE\ST\*.STM ..\BUILD\CD\ST > NUL
REM Dossier Productivite : Zero dBASE (DBASE.PAS, a la racine : compile avec
REM les commandes), bases de donnees en mode texte facon dBASE III Plus
REM (prototype DBASE.PAS de Corail) ; les exemples IMAGE\DBASE\* (bases,
REM index, rapports, etiquettes, programmes .PRG) dans C:\DBASE, ou DBASE se
REM place lance sans programme
IF NOT EXIST ..\BUILD\CD\DBASE\NUL MD ..\BUILD\CD\DBASE
COPY ..\IMAGE\DBASE\*.* ..\BUILD\CD\DBASE > NUL
REM Emulateur C64 (dossier Systeme OS2-Zero : Fenetre C64 et C64 plein
REM ecran) : APPS\C64.PAS, 6510, VIC-II, SID, deux CIA et lecteur 8 (C:\C64,
REM images .D64) ; la ROM est la ROM maison APPS\C64ROM.PAS (KERNAL, BASIC V2
REM et caracteres, 45056 octets) compilee en 6502 natif par OS2PC -CC64ROM,
REM avant l'emulateur (C:\C64ROM.BIN) ; exemples IMAGE\C64 dans C:\C64, avec
REM BONJOUR.PRG (OS2PC -CC64, lance par C64 /TEST) et DEMO.PRG (-CC64ROM)
ECHO == ROM maison du C64 (OS2PC -CC64ROM : APPS\C64ROM.PAS)
..\BUILD\OS2PC -Q -CC64ROM ..\APPS\C64ROM.PAS ..\BUILD\CD\C64ROM.BIN
IF NOT EXIST ..\BUILD\CD\C64ROM.BIN GOTO ERREUR
ECHO == Emulateur C64 (OS2PC : APPS\C64.PAS)
..\BUILD\OS2PC -Q ..\APPS\C64.PAS ..\BUILD\CD\C64.EXE
IF NOT EXIST ..\BUILD\CD\C64.EXE GOTO ERREUR
IF NOT EXIST ..\BUILD\CD\C64\NUL MD ..\BUILD\CD\C64
COPY ..\IMAGE\C64\*.* ..\BUILD\CD\C64 > NUL
..\BUILD\OS2PC -Q -CC64 ..\IMAGE\C64\BONJOUR.PAS ..\BUILD\CD\C64\BONJOUR.PRG
IF NOT EXIST ..\BUILD\CD\C64\BONJOUR.PRG GOTO ERREUR
..\BUILD\OS2PC -Q -CC64ROM ..\IMAGE\C64\DEMO.PAS ..\BUILD\CD\C64\DEMO.PRG
IF NOT EXIST ..\BUILD\CD\C64\DEMO.PRG GOTO ERREUR
REM Apple II (dossier Systeme OS2-Zero : Fenetre Apple II et Apple II plein
REM ecran) : la ROM maison APPS\APPLEROM.PAS (moniteur et BASIC compatible
REM Applesoft en Pascal) compilee par OS2PC -CAPPLEIIROM en 14 Ko ($C800-$FFFF
REM depuis la demande 153 : banque maison en $C800, points d'entree pour DOS 3.3
REM et ProDOS), puis l'emulateur APPS\APPLE2.PAS (Disk II .DSK .DO .PO .NIB .WOZ
REM .2MG, disque dur ProDOS .HDV en connecteur 5, C:\APPLE2\APPLE2.ROM d'origine
REM prise si l'utilisateur l'a mise) ; exemples de IMAGE\APPLE2 (.BAS en
REM texte, .PAS compiles par OS2PC -CAPPLEIIBIN en .BIN) dans C:\APPLE2
ECHO == Apple II (OS2PC -CAPPLEIIROM : APPS\APPLEROM.PAS ; OS2PC : APPS\APPLE2.PAS)
IF NOT EXIST ..\BUILD\CD\APPLE2\NUL MD ..\BUILD\CD\APPLE2
..\BUILD\OS2PC -Q -CAPPLEIIROM ..\APPS\APPLEROM.PAS ..\BUILD\CD\APPLE2\OS2ZERO.ROM
IF NOT EXIST ..\BUILD\CD\APPLE2\OS2ZERO.ROM GOTO ERREUR
FOR %%F IN (..\IMAGE\APPLE2\*.PAS) DO ..\BUILD\OS2PC -Q -CAPPLEIIBIN %%F ..\BUILD\CD\APPLE2\%%~nF.BIN
..\BUILD\OS2PC -Q ..\APPS\APPLE2.PAS ..\BUILD\CD\APPLE2.EXE
IF NOT EXIST ..\BUILD\CD\APPLE2.EXE GOTO ERREUR
COPY ..\IMAGE\APPLE2\*.* ..\BUILD\CD\APPLE2 > NUL
REM Configuration des unites (DDINSTAL.PAS de la racine, demande 165) :
REM profils d'exemple IMAGE\DDINSTAL\*.DDP (Sound Blaster 16, AMD PCnet) et
REM les pilotes qu'ils installent, dans C:\DDINSTAL
ECHO == Configuration des unites : exemples C:\DDINSTAL (profils .DDP et pilotes)
IF NOT EXIST ..\BUILD\CD\DDINSTAL\NUL MD ..\BUILD\CD\DDINSTAL
COPY ..\IMAGE\DDINSTAL\*.DDP ..\BUILD\CD\DDINSTAL > NUL
COPY ..\BUILD\CD\SBAUDIO.DLL ..\BUILD\CD\DDINSTAL > NUL
COPY ..\BUILD\CD\PCNET.DLL ..\BUILD\CD\DDINSTAL > NUL
REM OS-9 Level I (dossier Systeme OS2-Zero : OS-9 Level I en fenetre et
REM plein ecran) : APPS\OS9.PAS, terminal OS-9 du Color Computer d'apres
REM DEVENV.PAS (DEV-COOLS) ; 68B09E, noyau OS-9, shell et disques RBF recrits
REM en Pascal ; le disque /D0 (C:\OS9\D0.OS9) est cree au premier lancement
REM Le meme OS9.EXE donne OS-9 Level II en fenetre et plein ecran (option
REM /L2 : CoCo 3, control -e et gshell d'office, Multi-Vue recrit en Pascal)
ECHO == OS-9 Level I (OS2PC : APPS\OS9.PAS)
..\BUILD\OS2PC -Q ..\APPS\OS9.PAS ..\BUILD\CD\OS9.EXE
IF NOT EXIST ..\BUILD\CD\OS9.EXE GOTO ERREUR
REM COS (Cray-1) (dossier Systeme OS2-Zero : COS (Cray-1) en fenetre et plein
REM ecran) : APPS\COS.PAS, station du COS 1.x du Cray-1 recrite en Pascal
REM (instructions de controle, jeux permanents C:\COS\PDS, CAL d'apres CAL.PAS
REM et emulateur du CPU d'apres CRAYRUN.PAS de DEV-COOLS, CFT, UPDATE) ;
REM exemples IMAGE\COS dans C:\COS, avec BONJOUR.ABS (OS2PC -CCRAY1)
ECHO == COS (Cray-1) (OS2PC : APPS\COS.PAS)
..\BUILD\OS2PC -Q ..\APPS\COS.PAS ..\BUILD\CD\COS.EXE
IF NOT EXIST ..\BUILD\CD\COS.EXE GOTO ERREUR
IF NOT EXIST ..\BUILD\CD\COS\NUL MD ..\BUILD\CD\COS
COPY ..\IMAGE\COS\*.* ..\BUILD\CD\COS > NUL
..\BUILD\OS2PC -Q -CCRAY1 ..\IMAGE\COS\BONJOUR.PAS ..\BUILD\CD\COS\BONJOUR.ABS
IF NOT EXIST ..\BUILD\CD\COS\BONJOUR.ABS GOTO ERREUR
REM Carnet d'adresses (dossier Productivite) : portage de WAB.PAS du depot
REM Pasdows95 pour Presentation Manager (contacts dans CARNET.WAB)
ECHO == Carnet d'adresses (OS2PC : APPS\CARNET.PAS, d'apres WAB.PAS du depot Pasdows95)
..\BUILD\OS2PC -Q ..\APPS\CARNET.PAS ..\BUILD\CD\CARNET.EXE
IF NOT EXIST ..\BUILD\CD\CARNET.EXE GOTO ERREUR
ECHO == Session DOS : TESTVDM.EXE (programme MS-DOS 16 bits, OS2PC -CD)
..\BUILD\OS2PC -Q -CD ..\DLL\TESTVDM.PAS ..\BUILD\CD\TESTVDM.EXE
COPY ..\IMAGE\SONS\*.WAV ..\BUILD\CD > NUL
COPY ..\IMAGE\MUSIQUE\*.MP3 ..\BUILD\CD > NUL
COPY ..\IMAGE\NOTATOR\*.SON ..\BUILD\CD > NUL
COPY ..\IMAGE\NOTATOR\*.MID ..\BUILD\CD > NUL
COPY ..\IMAGE\NOTATOR\NOTATOR.TXT ..\BUILD\CD > NUL
COPY ..\IMAGE\SYSTEM\CONFIG.SYS ..\BUILD\CD\CONFIG.SYS > NUL
REM Programmes compresses : les .EXE de plus de 100 Ko (PYTHON3, ANYMP4,
REM VIDPLAY, OS2PC, TRANSLAT...) au format OS2Z (deflate) ; le noyau les
REM decompresse au chargement (partie 13f de OS2KRNL.PAS). Le noyau, OS2LDR,
REM OS2BOOT, les DLL et les petits programmes restent tels quels
REM Seuil abaisse de 755000 a 300000 octets (demande 64) ; SQLCMD.EXE reste
REM tel quel (/SAUF:SQLCMD.EXE), a la demande de l'auteur
REM Seuil abaisse de 300000 octets a 100 Ko (102400 octets)
ECHO == Programmes compresses (MKZEXE, .EXE de plus de 100 Ko, sauf SQLCMD.EXE)
..\BUILD\MKZEXE /Q /SEUIL:102400 /SAUF:SQLCMD.EXE ..\BUILD\CD
IF ERRORLEVEL 1 GOTO ERREUR
ECHO == CD-ROM amorcable
..\BUILD\MAKEISO ..\IMAGE\OS2CD.ISO /BOOT:..\BUILD\CD\OS2BOOT /LABEL:OS2_0 ..\BUILD\CD\*.*
IF ERRORLEVEL 1 GOTO ERREUR
FOR %%F IN (OS2BOOT OS2LDR OS2KRNL CMD.EXE PMSHELL.EXE LAUNCHPD.EXE DOSCALLS.DLL FKA.DLL HPFS.IFS NTFS.IFS FAT32.IFS SMB.IFS VBOXSF.IFS OPENGL.DLL VIOCALLS.DLL MOUCALLS.DLL NLS.DLL KBDCALLS.DLL MONCALLS.DLL MSG.DLL NAMPIPES.DLL SESMGR.DLL QUECALLS.DLL SPOOLCP.DLL RMINFO.DLL OS2SM.DLL HELPMGR.DLL LIBUNI.DLL PMDRAG.DLL PMWIN.DLL PMGPI.DLL PMMERGE.DLL PMPIC.DLL PMSHAPI.DLL PMSPL.DLL PMVIOP.DLL API16.DLL PMWP.DLL PMCTLS.DLL MDM.DLL SBAUDIO.DLL ICHAUDIO.DLL ESAUDIO.DLL VBOXGST.DLL VMWTOOLS.DLL TCPIP32.DLL TLS32.DLL E1000.DLL PCNET.DLL ENA.DLL XENNET.DLL GAMEPAD.DLL CAMERA.DLL W32GUI.DLL GAMERS.DLL GAMENET.DLL DBCSJPN.DLL DBCSCHS.DLL DBCSKOR.DLL ISCII.DLL) DO COPY ..\BUILD\CD\%%F ..\IMAGE\SYSTEM > NUL
ECHO == CD-ROM d'installation (PROTSHELL=C:\INSTALL.EXE)
IF NOT EXIST ..\BUILD\CDINST MD ..\BUILD\CDINST
COPY ..\BUILD\CD\*.* ..\BUILD\CDINST > NUL
REM avec les repertoires des exemples (OPENVSP, SOUFFLE...)
FOR %%E IN (PRO VCT CHG CSM VSP CGM M NB) DO IF EXIST ..\BUILD\CDINST\*.%%E DEL ..\BUILD\CDINST\*.%%E
IF EXIST ..\BUILD\CDINST\PARAMS.TXT DEL ..\BUILD\CDINST\PARAMS.TXT
REM (APPLE2 : la ROM maison OS2ZERO.ROM et les exemples de l'Apple II, C:\APPLE2)
FOR %%D IN (SOUFFLE VCCTL CHAIRGUN COMSOL OPENVSP CEMGEMS MATH GWBASIC MASM PASCAL4 STORMVW CLEORIUM NES PS1 ZPSHELL ATARIST ADA AMIGA MODULA2 TV CADBLOC AUTRACAD ASMDEV CV C64 APPLE2) DO IF NOT EXIST ..\BUILD\CDINST\%%D\NUL MD ..\BUILD\CDINST\%%D
FOR %%D IN (HC RC) DO IF NOT EXIST ..\BUILD\CDINST\%%D\NUL MD ..\BUILD\CDINST\%%D
FOR %%D IN (SOUFFLE VCCTL CHAIRGUN COMSOL OPENVSP CEMGEMS MATH GWBASIC MASM PASCAL4 STORMVW CLEORIUM NES PS1 ZPSHELL ATARIST ADA AMIGA MODULA2 TV CADBLOC AUTRACAD ASMDEV CV C64 APPLE2) DO COPY ..\BUILD\CD\%%D\*.* ..\BUILD\CDINST\%%D > NUL
FOR %%D IN (HC RC) DO COPY ..\BUILD\CD\%%D\*.* ..\BUILD\CDINST\%%D > NUL
REM (DDINSTAL : profils .DDP et pilotes d'exemple de Configuration des unites)
IF NOT EXIST ..\BUILD\CDINST\DDINSTAL\NUL MD ..\BUILD\CDINST\DDINSTAL
COPY ..\BUILD\CD\DDINSTAL\*.* ..\BUILD\CDINST\DDINSTAL > NUL
REM (COS : jobs d'exemple et BONJOUR.ABS de COS (Cray-1), C:\COS)
IF NOT EXIST ..\BUILD\CDINST\COS\NUL MD ..\BUILD\CDINST\COS
COPY ..\BUILD\CD\COS\*.* ..\BUILD\CDINST\COS > NUL
REM (TM : repertoire et scripts d'exemple de Zero TeleMate, C:\TM)
IF NOT EXIST ..\BUILD\CDINST\TM\NUL MD ..\BUILD\CDINST\TM
COPY ..\BUILD\CD\TM\*.* ..\BUILD\CDINST\TM > NUL
REM feuilles d'exemple de Zero 1-2-3 (C:\123)
IF NOT EXIST ..\BUILD\CDINST\123\NUL MD ..\BUILD\CDINST\123
COPY ..\BUILD\CD\123\*.* ..\BUILD\CDINST\123 > NUL
REM modules d'exemple de Zero Scream Tracker (C:\ST)
IF NOT EXIST ..\BUILD\CDINST\ST\NUL MD ..\BUILD\CDINST\ST
COPY ..\BUILD\CD\ST\*.* ..\BUILD\CDINST\ST > NUL
REM piscines d'exemple de Piscine (C:\PISCINE)
IF NOT EXIST ..\BUILD\CDINST\PISCINE\NUL MD ..\BUILD\CDINST\PISCINE
COPY ..\BUILD\CD\PISCINE\*.* ..\BUILD\CDINST\PISCINE > NUL
REM bases, index, rapports et programmes d'exemple de Zero dBASE (C:\DBASE)
IF NOT EXIST ..\BUILD\CDINST\DBASE\NUL MD ..\BUILD\CDINST\DBASE
COPY ..\BUILD\CD\DBASE\*.* ..\BUILD\CDINST\DBASE > NUL
REM exemples d'OBERONC et d'Oberon Developer (C:\OBERON)
IF NOT EXIST ..\BUILD\CDINST\OBERON\NUL MD ..\BUILD\CDINST\OBERON
COPY ..\BUILD\CD\OBERON\*.* ..\BUILD\CDINST\OBERON > NUL
REM exemples de Zero QuickPascal (C:\QP)
IF NOT EXIST ..\BUILD\CDINST\QP\NUL MD ..\BUILD\CDINST\QP
COPY ..\BUILD\CD\QP\*.* ..\BUILD\CDINST\QP > NUL
REM exemples de Zero QBasic (C:\QBASIC), de Zero C# (C:\CSHARP), de Zero
REM Node.js (C:\NODEJS), de PMREXX (C:\PMREXX), de la visionneuse de metafichiers
REM (C:\PICVIEW) et du simulateur de vol (C:\FLIGHT) : BUILD.sh copie tout
REM le CD en direct, ces repertoires manquaient ici (demande 145)
FOR %%D IN (QBASIC CSHARP NODEJS PMREXX PICVIEW FLIGHT) DO IF NOT EXIST ..\BUILD\CDINST\%%D\NUL MD ..\BUILD\CDINST\%%D
FOR %%D IN (QBASIC CSHARP NODEJS PMREXX PICVIEW FLIGHT) DO COPY ..\BUILD\CD\%%D\*.* ..\BUILD\CDINST\%%D > NUL
REM exemples de Python Developer (C:\PYTHON, demande 226)
IF NOT EXIST ..\BUILD\CDINST\PYTHON\NUL MD ..\BUILD\CDINST\PYTHON
COPY ..\BUILD\CD\PYTHON\*.* ..\BUILD\CDINST\PYTHON > NUL
REM exemples SQL du SqlClient de Zero C# (C:\SQLDATA, demande 326)
IF NOT EXIST ..\BUILD\CDINST\SQLDATA\NUL MD ..\BUILD\CDINST\SQLDATA
COPY ..\BUILD\CD\SQLDATA\*.* ..\BUILD\CDINST\SQLDATA > NUL
REM exemples de PHP Developer (C:\PHP, demande 251)
IF NOT EXIST ..\BUILD\CDINST\PHP\NUL MD ..\BUILD\CDINST\PHP
COPY ..\BUILD\CD\PHP\*.* ..\BUILD\CDINST\PHP > NUL
REM exemples de l'Atelier de ressources (C:\WORKSHOP)
IF NOT EXIST ..\BUILD\CDINST\WORKSHOP\NUL MD ..\BUILD\CDINST\WORKSHOP
COPY ..\BUILD\CD\WORKSHOP\*.* ..\BUILD\CDINST\WORKSHOP > NUL
REM exemples de F77C et de Fortran 77 Developer (C:\F77)
IF NOT EXIST ..\BUILD\CDINST\F77\NUL MD ..\BUILD\CDINST\F77
COPY ..\BUILD\CD\F77\*.* ..\BUILD\CDINST\F77 > NUL
REM exemples de COBOLC et de Cobol Developer (C:\COBOL)
IF NOT EXIST ..\BUILD\CDINST\COBOL\NUL MD ..\BUILD\CDINST\COBOL
COPY ..\BUILD\CD\COBOL\*.* ..\BUILD\CDINST\COBOL > NUL
REM exemples de Pascal Developer (C:\PASCAL)
IF NOT EXIST ..\BUILD\CDINST\PASCAL\NUL MD ..\BUILD\CDINST\PASCAL
COPY ..\BUILD\CD\PASCAL\*.* ..\BUILD\CDINST\PASCAL > NUL
REM exemples de CPPC et de C++ Developer (C:\CPP)
IF NOT EXIST ..\BUILD\CDINST\CPP\NUL MD ..\BUILD\CDINST\CPP
COPY ..\BUILD\CD\CPP\*.* ..\BUILD\CDINST\CPP > NUL
REM exemples de RUSTC et de Rust Developer (C:\RUST)
IF NOT EXIST ..\BUILD\CDINST\RUST\NUL MD ..\BUILD\CDINST\RUST
COPY ..\BUILD\CD\RUST\*.* ..\BUILD\CDINST\RUST > NUL
REM exemples de TSC et de TypeScript Developer (C:\TS)
IF NOT EXIST ..\BUILD\CDINST\TS\NUL MD ..\BUILD\CDINST\TS
COPY ..\BUILD\CD\TS\*.* ..\BUILD\CDINST\TS > NUL
REM exemples de RUBYC et de Ruby Developer (C:\RUBY)
IF NOT EXIST ..\BUILD\CDINST\RUBY\NUL MD ..\BUILD\CDINST\RUBY
COPY ..\BUILD\CD\RUBY\*.* ..\BUILD\CDINST\RUBY > NUL
REM exemples de SASS (C:\SASS)
IF NOT EXIST ..\BUILD\CDINST\SASS\NUL MD ..\BUILD\CDINST\SASS
COPY ..\BUILD\CD\SASS\*.* ..\BUILD\CDINST\SASS > NUL
REM exemples de PSCRIPT (C:\PSCRIPT)
IF NOT EXIST ..\BUILD\CDINST\PSCRIPT\NUL MD ..\BUILD\CDINST\PSCRIPT
COPY ..\BUILD\CD\PSCRIPT\*.* ..\BUILD\CDINST\PSCRIPT > NUL
REM exemples de CSCRIPT (C:\CSCRIPT)
IF NOT EXIST ..\BUILD\CDINST\CSCRIPT\NUL MD ..\BUILD\CDINST\CSCRIPT
COPY ..\BUILD\CD\CSCRIPT\*.* ..\BUILD\CDINST\CSCRIPT > NUL
REM projets d'exemple de Davidson Project (C:\DAVIDSON)
IF NOT EXIST ..\BUILD\CDINST\DAVIDSON\NUL MD ..\BUILD\CDINST\DAVIDSON
COPY ..\BUILD\CD\DAVIDSON\*.* ..\BUILD\CDINST\DAVIDSON > NUL
REM bases d'exemple d'Acces (C:\ACCES)
IF NOT EXIST ..\BUILD\CDINST\ACCES\NUL MD ..\BUILD\CDINST\ACCES
COPY ..\BUILD\CD\ACCES\*.* ..\BUILD\CDINST\ACCES > NUL
REM solution d'exemple de Vitrine Studio (C:\VITRINE)
IF NOT EXIST ..\BUILD\CDINST\VITRINE\NUL MD ..\BUILD\CDINST\VITRINE
COPY ..\BUILD\CD\VITRINE\*.* ..\BUILD\CDINST\VITRINE > NUL
REM projet d'exemple de Vitrine Studio Code (C:\VSCODE)
IF NOT EXIST ..\BUILD\CDINST\VSCODE\NUL MD ..\BUILD\CDINST\VSCODE
COPY ..\BUILD\CD\VSCODE\*.* ..\BUILD\CDINST\VSCODE > NUL
REM exemples de ZeroCode (C:\ZEROCODE)
IF NOT EXIST ..\BUILD\CDINST\ZEROCODE\NUL MD ..\BUILD\CDINST\ZEROCODE
COPY ..\BUILD\CD\ZEROCODE\*.* ..\BUILD\CDINST\ZEROCODE > NUL
REM exemples de Logo (C:\LOGO)
IF NOT EXIST ..\BUILD\CDINST\LOGO\NUL MD ..\BUILD\CDINST\LOGO
COPY ..\BUILD\CD\LOGO\*.* ..\BUILD\CDINST\LOGO > NUL
REM canal local de CONDA (C:\CONDAPKG)
IF NOT EXIST ..\BUILD\CDINST\CONDAPKG\NUL MD ..\BUILD\CDINST\CONDAPKG
COPY ..\BUILD\CD\CONDAPKG\*.* ..\BUILD\CDINST\CONDAPKG > NUL
REM index local de PIP (C:\PIPPKG)
IF NOT EXIST ..\BUILD\CDINST\PIPPKG\NUL MD ..\BUILD\CDINST\PIPPKG
COPY ..\BUILD\CD\PIPPKG\*.* ..\BUILD\CDINST\PIPPKG > NUL
REM exemples du Convertisseur de format video (C:\ANYMP4)
IF NOT EXIST ..\BUILD\CDINST\ANYMP4\NUL MD ..\BUILD\CDINST\ANYMP4
COPY ..\BUILD\CD\ANYMP4\*.* ..\BUILD\CDINST\ANYMP4 > NUL
REM exemples de la Visionneuse video (C:\VIDPLAY)
IF NOT EXIST ..\BUILD\CDINST\VIDPLAY\NUL MD ..\BUILD\CDINST\VIDPLAY
COPY ..\BUILD\CD\VIDPLAY\*.* ..\BUILD\CDINST\VIDPLAY > NUL
COPY ..\IMAGE\INSTALL\CONFIG.SYS ..\BUILD\CDINST\CONFIG.SYS > NUL
REM cartes de Cartographium : CARTOGRA.PAK (MKPAK /Z) a la racine du CD
REM d'installation seulement (plus de repertoire CARTOGRA) ; INSTALL le deplie
REM dans C:\CARTOGRA
IF EXIST ..\BUILD\CDINST\CARTOGRA\NUL RD /S /Q ..\BUILD\CDINST\CARTOGRA
COPY ..\BUILD\CARTOGRA.PAK ..\BUILD\CDINST > NUL
..\BUILD\MAKEISO ..\IMAGE\OS2INST.ISO /BOOT:..\BUILD\CDINST\OS2BOOT /LABEL:OS2_0_INSTALL ..\BUILD\CDINST\*.*
IF ERRORLEVEL 1 GOTO ERREUR
ECHO Termine : ..\IMAGE\OS2CD.ISO et ..\IMAGE\OS2INST.ISO
GOTO FIN
:ERREUR
ECHO Echec de la construction.
:FIN
