#!/bin/bash
# BUILD.sh - Construit OS/2-0 et le CD-ROM amorcable IMAGE/OS2CD.ISO
#
#  1. compile les outils avec Free Pascal : TOOLS/OS2PC.PAS (OS/2 Pascal
#     Compiler) et TOOLS/MAKEISO.PAS ;
#  2. compile le noyau avec OS2PC :
#        OS2PC -COS2BOOT OS2BOOT.PAS   -> OS2BOOT  (secteur d'amorce El Torito)
#        OS2PC -COS2LDR  OS2LDR.PAS    -> OS2LDR   (chargeur 16 -> 32 bits)
#        OS2PC -COS2KRNL OS2KRNL.PAS   -> OS2KRNL  (noyau 32 bits)
#     (le logo de l'ecran de demarrage est dans OS2KRNL.PAS meme, tableaux
#     SplPal et SplLogo ecrits par TOOLS/MKLOGO.PY depuis IMAGE/LOGO_OS2ZERO.png ;
#     aucun fichier inclus) ;
#  3. compile CMD.PAS et les commandes de la racine du depot (OS2PC -COS2) ;
#     dont les jeux du dossier Jeux du bureau : KLONDIKE.PAS (Solitaire -
#     Klondike), ECHECS.PAS (Echecs), MAHJONGG.PAS (Mahjongg Solitaire) et
#     SUDOKU.PAS (Sudoku), OTHELLO.PAS (Othello), TILEMAN.PAS (TileMan),
#     HEX2048.PAS (Hex 2048), BACKGAM.PAS (Backgammon), POKER.PAS (Poker),
#     BILLARD.PAS (Billard), CHECKERS.PAS (Dames), YATHZEE.PAS (Yahtzee),
#     BATTLE.PAS (Bataille navale, en cinq langues), POWER4.PAS (Puissance 4),
#     SOKOBAN.PAS (Soko-Ban), BACCARAT.PAS (Baccarat), HANOIS.PAS (Tours de
#     Hanoi), BABY.PAS (Baby, sauvetage de bebes), 421.PAS (421, des),
#     CENTIPED.PAS (Mille-pattes), ASTEROID.PAS (Asteroide), BADUGI.PAS
#     (Badugi, poker coreen), TTT.PAS (Tic-Tac-Toe), BASEBALL.PAS (Baseball),
#     EXCAVAT.PAS (Excavateur), PINBALL.PAS (Machine a boule : tables et sons dans le
#     programme), BARBU.PAS (Barbu), BREAKOUT.PAS (Casse-Brique),
#     BATAILLE.PAS (Bataille), INVADERS.PAS (Invasion de l'espace),
#     FREECELL.PAS (FreeCell), MISSILE.PAS (Commandement des missiles),
#     L25.PAS (L25, parcours du cavalier), BUBBLE.PAS (Bubble Shooter, porte
#     du prototype BS.PAS de 7iles), BLACKJAK.PAS (BlackJack), BLOX.PAS
#     (Blox), GOLF.PAS (Golf, cartes), FROGGER.PAS (Grenouille), HANGMAN.PAS
#     (Bonhomme pendu), LIGHTS.PAS (Lights), LUNAR.PAS (Alunissage), BOSTON.PAS
#     (Boston), CANNONBA.PAS (Cannonball), BINGO.PAS (Bingo), CRAPS.PAS (Craps),
#     ROULETTE.PAS (Roulette), XIANGQI.PAS (Xiangqi), TTT3D.PAS (Tic-Tac-Toe
#     3D), PATIENCE.PAS (Patience), PLOMBIER.PAS (Le Plombier), SOCCER.PAS
#     (Soccer, onze contre onze vu de dessus : regles, Coupe, tirs au but), 747.PAS
#     (Loto 7/47, d'apres le prototype 649.PAS de 7iles : sept boules sur 47),
#     ANAGRAM.PAS (Anagramme, d'apres le prototype de 7iles : tuiles, chronometre),
#     1942.PAS (Aviation de 1942, tir a defilement vertical selon les regles du 1942
#     de la NES : 32 etapes, loopings, medailles POW, forteresses ; produit 1942.EXE),
#     KENO.PAS (Keno, d'apres le prototype de 7iles : 20 numeros sur 80, table des
#     gains et probabilites, boulier a air), LODERUNN.PAS (Coureur de filons :
#     creuser, trous qui se referment, gardiens, 20 niveaux verifies par un solveur),
#     ARRAYP.PAS (Casse-tete de fleches : grilles de fleches toujours gagnables),
#     MARSIEN.PAS (Les bulles du marsien : jeu de plates-formes a bulles, 5 niveaux,
#     la soucoupe atterrit sur l'immeuble et aspire les ennemis emprisonnes),
#     LORENZO.PAS (Lorenzo : plateformes a defilement horizontal, 8 mondes de 4
#     niveaux originaux, orages, crocodiles, rats, clefs de plombier ; demonstration
#     qui finit le jeu, manette par GAMEPAD.DLL), SPACE.PAS (ZeroSpace : combat de
#     vaisseaux sans friction, 8 vaisseaux, 7 modes, Etoile OS2-Zero de la mort,
#     robots, jeu en ligne par le Serveur de jeux ; produit SPACE.EXE), APOCAL.PAS
#     (L'Apocalypse des Smilings : jeu de tir a la premiere personne par lancer
#     de rayons, le pere Noel bleu et ses fusils a peinture contre les Smilings,
#     27 niveaux en 3 episodes, manette ; produit APOCAL.EXE), et
#     DIGAUDIO.PAS (Audio numerique, dossier Multimedia), MP3PLAY.PAS
#     (Lecteur MP3 : decodeur, liste de lecture et egaliseur dans le meme
#     fichier, dossier Multimedia ; son exemple IMAGE/MUSIQUE/*.MP3 est
#     copie sur le CD-ROM), NOTATOR.PAS
#     (Notator for OS2-Zero, sequenceur et editeur de partition porte de
#     NOTATOR.PAS du depot OFFICE-0, dossier Multimedia ; ses exemples de
#     IMAGE/NOTATOR, .SON et .MID, sont copies sur le CD-ROM), TASKMGR.PAS
#     (Gestionnaire des taches, dossier Systeme OS2-Zero) et BROWSER.PAS
#     (Navigateur Web : HTML, CSS, JavaScript, codes QR, outils F12 ;
#     bureau et dossier Systeme OS2-Zero), PASDEV.PAS (Pascal Developer,
#     environnement de developpement du dossier Developer Kit), GETSRC.PAS
#     (Telecharger le code source d'OS2-Zero depuis GitHub, dossier
#     Developer Kit), CALC.PAS
#     (Calculatrice portee de Pasdows 95, dossier Productivite) et
#     EXPLORER.PAS (Explorateur OS2-Zero, porte de l'Explorateur Pasdows :
#     dossier Productivite et menu contextuel du bureau) et OUTLINK.PAS
#     (Outlink, client de messagerie porte de OUTLOOK.PAS du depot
#     OFFICE-0 : IMAP, POP3 et SMTP par TCPIP32.DLL, TLS et STARTTLS par
#     TLS32.DLL ; dossier Productivite) et WORDIUM.PAS (WorDium, traitement
#     de texte porte de WORD.PAS du depot OFFICE-0 : DOCX, DOC, PDF, GAT du
#     MonsterBook, correcteur d'orthographe ; dossier Productivite) et
#     EXCELSIO.PAS (Excelsior, tableur porte de EXCEL.PAS du depot
#     OFFICE-0 : XLC, XLS, XLSX, formules, graphiques ; dossier
#     Productivite) et VOITURE.PAS (Test de conduite, simulateur de
#     conduite vu du siege du conducteur : six modeles imaginaires,
#     retroviseur, circulation, police et radar ; dossier Loisirs) ;
#  3a. compile APPS/PAINT.PAS (Paint, porte de Pasdows 95, dossier
#     Productivite) avec OS2PC, qui accepte les AnsiString, Int64, QWord,
#     PByte, tableaux dynamiques, types proceduraux et Try/Except de Free
#     Pascal qu'utilise PAINT ;
#  3c. compile APPS/ASTROMAN.PAS (Astromancie, interpretation de
#     l'astrologie) et APPS/REVES.PAS (Onirologie, interpretation des
#     reves), portes du depot Mystix, et APPS/CROSSGEN.PAS (Generateur
#     de mots croises, d'apres CROSSGEN.PAS du depot VIE) et
#     APPS/GSODOKU.PAS (Generateur de Sodoku, d'apres GSODOKU.PAS du
#     depot VIE), APPS/MAKEMAZE.PAS (Generateur de labyrinthe, d'apres
#     MAKEMAZE.PAS du depot VIE) et APPS/FRACTAL.PAS (Generateur de
#     Fractal) (dossier Loisirs du bureau) ;
#     APPS/CUISINE.PAS (Cuisiner, recettes de cuisine, dossier Loisirs du
#     bureau) est compile juste apres, puis APPS/MARIAGE.PAS (Mariage,
#     planification d'un mariage, dossier Loisirs), APPS/CADBLOC.PAS
#     (Cadre de Bloc, modeles de briques en 3D, dossier Loisirs),
#     APPS/PISCINE.PAS (Piscine : vue aerienne, proprietes, entretien et
#     consommation electrique d'une piscine, dossier Loisirs) et
#     APPS/GEIGER.PAS (Compteur Geiger, dossier Urgence) ;
#  3d. compile APPS/ASTRO.PAS (Astronomie) et APPS/SIMUPLAN.PAS
#     (Simulateur de planete) du depot Axtro, APPS/CS3DA.PAS (Anatomie 3D
#     du systeme circulatoire, donnees APPS/HUMAN.C3D et APPS/PHYSIO.CFG)
#     du depot BIOLOGIE-0, APPS/ELEMENTS.PAS (Table des elements) et
#     APPS/CHEMDRAW.PAS (Dessin de chimie) du depot QCHIMIE (dossier
#     Science du bureau) ;
#  3e. compile APPS/MAXIMIZE.PAS (Maximilien CRM), APPS/SIMPLY.PAS
#     (Sample Accounting), APPS/ACROBAT.PAS (Acrodoc), APPS/NEWS.PAS
#     (News Master) et APPS/POWERPNT.PAS (PresentPoint) du depot OFFICE-0
#     et APPS/NOTEPAD.PAS (Bloc-notes de Pasdows 95) (dossier Productivite
#     du bureau), APPS/OS2DBG.PAS (OS2-Zero Debugger, dossier Developer
#     Kit) ;
#     APPS/CORELDRW.PAS (CorailDRAW, dessin vectoriel porte du depot
#     CloneDRAW : menus, boutons, champs de saisie et boites de PM ; dossier
#     Productivite du bureau) ;
#     APPS/PSP.PAS (PhotoEditor, retouche d'images portee du depot
#     CloneDRAW : menus, boutons, champs de saisie et boites de PM, boites
#     specialisees dans des cadres de PM ; dossier Productivite du bureau) ;
#  3f. compile APPS/NC.PAS (North Commander, gestionnaire de fichiers a
#     deux panneaux d'apres NC.PAS du depot NORTONCOMMANDER-0, dossier
#     Systeme OS2-Zero du bureau) ;
#  3g. compile APPS/TRANSLAT.PAS (Traducteur de langue, interface PM
#     d'ARGOS-TRANSLATE.PAS du depot VIE, 22 langues d'origine, dossier
#     Productivite du bureau) ;
#  3b. compile OS2PC.PAS avec OS2PC lui-meme : OS2PC.EXE, le compilateur
#     natif d'OS/2-0 qu'utilise Pascal Developer ; les exemples de
#     IMAGE/EXEMPLES (BONJOUR.PAS, HELLO.PAS, PAYSAGE.BMP pour Paint,
#     MONSTER.GAT et LETTRE.PDF pour WorDium, BUDGET.XLC pour Excelsior,
#     REVE.TXT pour Onirologie)
#     sont copies sur le CD-ROM ; les 60 exemples de Pascal Developer
#     (IMAGE/PASCAL/*.PAS) vont dans C:\PASCAL (voir Exemples PASCAL) ;
#  4. compile les bibliotheques DLL/DOSCALLS.PAS (DOSCALLS.DLL),
#     DLL/FKA.PAS (FKA.DLL), DLL/NTFS.PAS (NTFS.IFS, NTFS en lecture, ecriture
#     et formatage, porte de Pasdows 95), DLL/HPFS.PAS (HPFS.IFS, systeme de
#     fichiers installable), DLL/VIOCALLS.PAS (VIOCALLS.DLL, video) et
#     DLL/MOUCALLS.PAS (MOUCALLS.DLL, souris), DLL/NLS.PAS (NLS.DLL,
#     langues nationales), DLL/KBDCALLS.PAS (KBDCALLS.DLL, clavier) et
#     DLL/MONCALLS.PAS (MONCALLS.DLL, moniteurs de peripheriques),
#     DLL/MSG.PAS (MSG.DLL, messages), DLL/NAMPIPES.PAS (NAMPIPES.DLL,
#     tuyaux nommes), DLL/SESMGR.PAS (SESMGR.DLL, sessions),
#     DLL/QUECALLS.PAS (QUECALLS.DLL, files d'attente), DLL/SPOOLCP.PAS
#     (SPOOLCP.DLL, polices des imprimantes), DLL/RMINFO.PAS (RMINFO.DLL,
#     gestionnaire de ressources), DLL/OS2SM.PAS (OS2SM.DLL, liste des
#     taches), DLL/HELPMGR.PAS (HELPMGR.DLL, aide IPF), DLL/LIBUNI.PAS
#     (LIBUNI.DLL, Unicode et locales), DLL/PMDRAG.PAS (PMDRAG.DLL,
#     glisser-deposer), DLL/PMWIN.PAS (PMWIN.DLL, gestionnaire de
#     fenetres de PM), DLL/PMGPI.PAS (PMGPI.DLL, interface graphique
#     GPI de PM), DLL/PMMERGE.PAS (PMMERGE.DLL, PM fusionne de Warp 4),
#     DLL/PMPIC.PAS (PMPIC.DLL, impression et conversion d'images),
#     DLL/PMSHAPI.PAS (PMSHAPI.DLL, interface de l'interpreteur de PM),
#     DLL/PMSPL.PAS (PMSPL.DLL, tampon d'impression de PM),
#     DLL/PMVIOP.PAS (PMVIOP.DLL, bouclier VIO : fenetres OS/2),
#     DLL/API16.PAS (API16.DLL, fonctions des programmes 16 bits d'OS/2 1.x),
#     DLL/PMWP.PAS (PMWP.DLL, objets du Workplace Shell), DLL/PMCTLS.PAS
#     (PMCTLS.DLL, dialogues standard Fichier et Police),
#     DLL/MDM.PAS (MDM.DLL, multimedia MMPM/2 : MCI, son numerique),
#     DLL/OPENGL.PAS (OPENGL.DLL, OpenGL 1.1 logiciel porte de Pasdows 95,
#     interface PGL d'OS/2 ; exemple APPS/GLTEST.PAS, Essai OpenGL) et
#     les pilotes des cartes son DLL/SBAUDIO.PAS (Sound Blaster),
#     DLL/ICHAUDIO.PAS (AC'97 Intel ICH) et DLL/ESAUDIO.PAS (Ensoniq
#     AudioPCI), DLL/VBOXGST.PAS (VBOXGST.DLL, Additions VirtualBox :
#     souris integree, taille de l'ecran), DLL/VMWTOOLS.PAS (VMWTOOLS.DLL,
#     VMware Tools : souris vmmouse, Resolution_Set), DLL/TCPIP32.PAS (TCPIP32.DLL,
#     pile TCP/IP), DLL/TLS32.PAS (TLS32.DLL, TLS 1.3/1.2 pour https://), DLL/SMB.PAS
#     (SMB.IFS, lecteurs reseau Windows et Samba : SMB2, NTLMv2, signature ;
#     DosFSAttach, NET USE, Explorateur OS2-Zero) et les pilotes reseau DLL/E1000.PAS (Intel PRO/1000)
#     (SMB.IFS exporte SMBSTATUS et SMBCANCEL, TCPIP32.DLL soabort et TCPIPSTATS : boite de
#     progression non bloquante de Connecter un lecteur reseau dans l'Explorateur OS2-Zero)
#     (DLL/VBOXSF.PAS : VBOXSF.IFS, dossiers partages de VirtualBox par HGCM, \\VBOXSVR\nom)
#     (TCPIP32.DLL : DHCP a attentes croissantes, journal TCPIPDHCPLOG lu par IPCONFIG /RENEW)
#     et DLL/PCNET.PAS (AMD PCnet), et leurs programmes d'essai TESTDOS, TESTFKA,
#     TESTHPFS, TESTVIO, TESTMOU, TESTNLS, TESTKBD, TESTMON, TESTMSG,
#     TESTNMP, TESTSES, TESTQUE, TESTPFS, TESTRM, TESTSM, TESTHLP,
#     TESTUNI, TESTDRG, TESTWIN, TESTGPI, TESTMRG, TESTPIC, TESTSHA,
#     TESTSPL, TESTVIOP et TESTMDM, et TESTVDM (programme MS-DOS 16 bits
#     de la session DOS, OS2PC -CD) ; les sons de IMAGE/SONS (WAV) sont
#     copies sur le CD-ROM ;
#  5. fabrique le CD-ROM : MAKEISO OS2CD.ISO /BOOT:OS2BOOT ... ;
#  6. fabrique le CD-ROM d'installation IMAGE/OS2INST.ISO : memes fichiers,
#     CONFIG.SYS de IMAGE/INSTALL (PROTSHELL=C:\INSTALL.EXE : INSTALL.PAS,
#     programme d'installation graphique sur un disque dur).
#     KERNEL/HDBOOT.ASM (MBR du disque dur) est deja assemble dans
#     INSTALL.PAS (tableau MbrCode : nasm -f bin HDBOOT.ASM).
#
# Variables : FPC (compilateur Free Pascal, defaut fpc), W (dossier de
# travail, defaut BUILD a la racine du depot).
# Test : qemu-system-i386 -m 64 -cdrom IMAGE/OS2CD.ISO -boot d
# Console serie (COM1, console serie d'AWS EC2) : ajouter
#   -serial tcp:127.0.0.1:4555,server=on,wait=off puis telnet 127.0.0.1 4555
#   (CMD.EXE s'ouvre a la premiere touche recue ; EXIT la ferme)
# Installation : qemu-img create -f raw disque.img 300M, puis
#   qemu-system-i386 -m 64 -cdrom IMAGE/OS2INST.ISO -hda disque.img -boot d
# et ensuite (demarrage du disque dur) : qemu-system-i386 -m 64 -hda disque.img
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$HERE/.." && pwd)
FPC=${FPC:-fpc}
W=${W:-$ROOT/BUILD}
mkdir -p "$W/obj" "$W/cd"

echo "== Outils (Free Pascal)"
"$FPC" -O1 -FU"$W/obj" -o"$W/os2pc" "$ROOT/TOOLS/OS2PC.PAS" > "$W/os2pc.log" || { cat "$W/os2pc.log"; exit 1; }
"$FPC" -FU"$W/obj" -o"$W/makeiso" "$ROOT/TOOLS/MAKEISO.PAS" > "$W/makeiso.log" || { cat "$W/makeiso.log"; exit 1; }
# MKPAK : archive UNIPASCL.PAK (dossier UNIPASCAL et ses sous-dossiers ; MAKEISO ne
# place des fichiers qu'a la racine du CD-ROM), extraite par UniPascal Administration
# MKPAK /Z : archive compressee (format UPAK version 2, entrees 'Z' : flux zlib,
# deflate de niveau 9 repris de MKZEXE) ; CARTOGRA.PAK, cartes de Cartographium
# du CD d'installation, depliees par INSTALL dans C:\CARTOGRA
"$FPC" -FU"$W/obj" -o"$W/mkpak" "$ROOT/TOOLS/MKPAK.PAS" > "$W/mkpak.log" || { cat "$W/mkpak.log"; exit 1; }
# IPFC : compilateur IPF -> .INF (documents en ligne lus par VIEW : Reference
# des commandes CMDREF.INF, Utilisation de VIEW VIEW.INF)
"$FPC" -FU"$W/obj" -o"$W/ipfc" "$ROOT/TOOLS/IPFC.PAS" > "$W/ipfc.log" || { cat "$W/ipfc.log"; exit 1; }
# MKZEXE : compresse les programmes .EXE de plus de 100 Ko (102400 octets) du
# CD-ROM (755000 avant la demande 64, puis 300000), sauf SQLCMD.EXE
# (format OS2Z : deflate de zlib, en-tete et table d'importation gardes en
# clair) ; le noyau les decompresse au chargement. Jamais les DLL
"$FPC" -O1 -FU"$W/obj" -o"$W/mkzexe" "$ROOT/TOOLS/MKZEXE.PAS" > "$W/mkzexe.log" || { cat "$W/mkzexe.log"; exit 1; }

echo "== Noyau (OS2PC)"
"$W/os2pc" -COS2BOOT "$HERE/OS2BOOT.PAS" "$W/cd/OS2BOOT"
"$W/os2pc" -COS2LDR "$HERE/OS2LDR.PAS" "$W/cd/OS2LDR"
"$W/os2pc" -COS2KRNL "$HERE/OS2KRNL.PAS" "$W/cd/OS2KRNL"

# Les programmes de la racine, dont SQLCMD.PAS (clone de SQL Server pour les .MDF,
# lance par SQL Developer) et PF.PAS (PascalFlow, flux d'automatisation enregistres
# en Pascal, dossier Developer Kit), sont compiles par cette boucle ; VP.PAS (Visual
# Pascal, feuilles et evenements dans l'esprit de Visual Basic 6) aussi : il genere
# des programmes Pascal et les compile avec OS2PC.EXE dans OS/2-0
echo "== Commandes (OS2PC -COS2)"
for F in "$ROOT"/*.PAS; do
  B=$(basename "$F" .PAS)
  # nom 8.3 sur le CD-ROM (ISO 9660 niveau 1)
  O=$B; [ "$B" = LAUNCHPAD ] && O=LAUNCHPD
  if "$W/os2pc" -Q "$F" "$W/cd/$O.EXE" > "$W/$B.log" 2>&1 && [ -f "$W/cd/$O.EXE" ]; then
    echo "   $O.EXE"
  else
    echo "   $B : echec (voir $W/$B.log)"
    rm -f "$W/cd/$O.EXE"
  fi
done
# Machine virtuelle Java (JVM.PAS, portage de JVM.PAS du depot DEV-COOLS,
# compilee par la boucle ci-dessus) : livree aussi sous le nom JAVA.EXE
# ("java Classe", "java -jar x.jar", "java -cp ...") ; les exemples compiles
# (DEMOS.JAR, classes produites par JAVAC.PAS) et leurs sources (*.JAV) vont
# dans C:\JAVADEMO (voir Exemples JAVADEMO plus bas)
[ -f "$W/cd/JVM.EXE" ] && cp "$W/cd/JVM.EXE" "$W/cd/JAVA.EXE" && echo "   JAVA.EXE (copie de JVM.EXE)"

echo "== Paint (OS2PC : APPS/PAINT.PAS, porte de Pasdows 95)"
"$W/os2pc" -Q "$ROOT/APPS/PAINT.PAS" "$W/cd/PAINT.EXE" > "$W/PAINT.log" 2>&1 || { cat "$W/PAINT.log"; exit 1; }
echo "   PAINT.EXE"
echo "== Loisirs (OS2PC : APPS/ASTROMAN.PAS et APPS/REVES.PAS du depot Mystix, APPS/CROSSGEN.PAS, APPS/GSODOKU.PAS et APPS/MAKEMAZE.PAS du depot VIE, APPS/FRACTAL.PAS)"
for B in ASTROMAN REVES CROSSGEN GSODOKU MAKEMAZE FRACTAL; do
  "$W/os2pc" -Q "$ROOT/APPS/$B.PAS" "$W/cd/$B.EXE" > "$W/$B.log" 2>&1 || { cat "$W/$B.log"; exit 1; }
  echo "   $B.EXE"
done
# Dossier Loisirs : Cuisiner (APPS/CUISINE.PAS), recettes de la section
# Cuisine de gladir.com (repas, sauces avec quantites, ingredients avec
# recherche, annexe), recettes personnelles (CUISINER.DAT), liste
# d'epicerie, convertisseur de mesures et minuterie ; le texte et les
# vignettes des photos sont dans le source (ecrits par TOOLS/MKCUISIN.PY)
echo "== Cuisiner (OS2PC : APPS/CUISINE.PAS)"
"$W/os2pc" -Q "$ROOT/APPS/CUISINE.PAS" "$W/cd/CUISINE.EXE" > "$W/CUISINE.log" 2>&1 || { cat "$W/CUISINE.log"; exit 1; }
echo "   CUISINE.EXE"
# Dossier Loisirs : Mariage (APPS/MARIAGE.PAS), planification d'un mariage :
# liste des etapes par periode avec leur statut (non commencee, en cours,
# completee), les maries, la ceremonie (religieuse, civile, laique), les
# faire-part composes et dessines, les tenues, le repas et la reception,
# les invites, le budget, les prestataires et le jour J (fichier .MAR)
echo "== Mariage (OS2PC : APPS/MARIAGE.PAS)"
"$W/os2pc" -Q "$ROOT/APPS/MARIAGE.PAS" "$W/cd/MARIAGE.EXE" > "$W/MARIAGE.log" 2>&1 || { cat "$W/MARIAGE.log"; exit 1; }
echo "   MARIAGE.EXE"
# Dossier Loisirs : Cadre de Bloc (APPS/CADBLOC.PAS), portage sur Presentation
# Manager de LEOCAD.PAS du depot CloneDRAW : modeles de briques en 3D (fichiers
# LDraw .LDR et .MPD, pieces .DAT), rendu 3D logiciel, etapes de montage,
# exports ; pieces et plans de montage IMAGE/CADBLOC dans C:\CADBLOC (voir
# Exemples plus bas)
echo "== Cadre de Bloc (OS2PC : APPS/CADBLOC.PAS, d'apres LEOCAD.PAS du depot CloneDRAW)"
"$W/os2pc" -Q "$ROOT/APPS/CADBLOC.PAS" "$W/cd/CADBLOC.EXE" > "$W/CADBLOC.log" 2>&1 || { cat "$W/CADBLOC.log"; exit 1; }
echo "   CADBLOC.EXE"
# Dossier Loisirs : Piscine (APPS/PISCINE.PAS) : vue aerienne de la piscine
# dessinee d'apres ses proprietes (creusee, hors-terre ou semi-creusee ; ronde,
# ovale, rectangulaire, en L, en U ou haricot ; dimensions, profondeur, fond
# incline), liste des proprietes (temperature exterieure, pompe de filtration,
# thermopompe, toile solaire, tarif), arbre des entretiens (chlore, pH,
# alcalinite... avec echeances et doses theoriques) et consommation
# electrique theorique en barre d'etat (fichier .PSC) ; exemples IMAGE/PISCINE
# dans C:\PISCINE (voir Exemples plus bas)
echo "== Piscine (OS2PC : APPS/PISCINE.PAS)"
"$W/os2pc" -Q "$ROOT/APPS/PISCINE.PAS" "$W/cd/PISCINE.EXE" > "$W/PISCINE.log" 2>&1 || { cat "$W/PISCINE.log"; exit 1; }
echo "   PISCINE.EXE"
# Dossier Productivite : AutraCAD (APPS/AUTRACAD.PAS), portage sur
# Presentation Manager d'AUTOCAD.PAS du depot CloneDRAW : dessin assiste par
# ordinateur en 2D (lignes, cercles, arcs, polylignes, splines, hachures,
# textes, cotations, calques, blocs et XREF, poignees, AutoLISP, ligne de
# commande "Command:"), fichiers DWG, DXF, SVG et Visio ; barre de menus de
# PM, boites de saisie d'origine dans des fenetres de dialogue de PM ; dessins
# d'exemple IMAGE/AUTRACAD dans C:\AUTRACAD (voir Exemples plus bas)
echo "== AutraCAD (OS2PC : APPS/AUTRACAD.PAS, d'apres AUTOCAD.PAS du depot CloneDRAW)"
"$W/os2pc" -Q "$ROOT/APPS/AUTRACAD.PAS" "$W/cd/AUTRACAD.EXE" > "$W/AUTRACAD.log" 2>&1 || { cat "$W/AUTRACAD.log"; exit 1; }
echo "   AUTRACAD.EXE"
# Dossier Urgence (nouveau dossier du bureau) : Compteur Geiger
# (APPS/GEIGER.PAS) : compteurs de rayonnement GQ GMC-300E, GMC-500+,
# GMC-600 PRO... (protocole GQ-RFC1201) par USB (convertisseur CH340, FTDI,
# par la couche USB de GAMEPAD.DLL) ou par un port serie, et demonstration ;
# cadran et echelle des dangers, graphe, alarmes, journal CSV
echo "== Compteur Geiger (OS2PC : APPS/GEIGER.PAS)"
"$W/os2pc" -Q "$ROOT/APPS/GEIGER.PAS" "$W/cd/GEIGER.EXE" > "$W/GEIGER.log" 2>&1 || { cat "$W/GEIGER.log"; exit 1; }
echo "   GEIGER.EXE"
echo "== Science (OS2PC : APPS/ASTRO.PAS, SIMUPLAN.PAS, CS3DA.PAS, ELEMENTS.PAS et CHEMDRAW.PAS)"
for B in ASTRO SIMUPLAN CS3DA ELEMENTS CHEMDRAW; do
  "$W/os2pc" -Q "$ROOT/APPS/$B.PAS" "$W/cd/$B.EXE" > "$W/$B.log" 2>&1 || { cat "$W/$B.log"; exit 1; }
  echo "   $B.EXE"
done
# modele du corps humain et physiologie de l'Anatomie 3D (a cote de CS3DA.EXE)
cp "$ROOT/APPS/HUMAN.C3D" "$ROOT/APPS/PHYSIO.CFG" "$W/cd/"
echo "== Productivite et Developer Kit (OS2PC : APPS/MAXIMIZE.PAS, SIMPLY.PAS, ACROBAT.PAS, NEWS.PAS, POWERPNT.PAS, NOTEPAD.PAS et OS2DBG.PAS)"
for B in MAXIMIZE SIMPLY ACROBAT NEWS POWERPNT NOTEPAD OS2DBG; do
  "$W/os2pc" -Q "$ROOT/APPS/$B.PAS" "$W/cd/$B.EXE" > "$W/$B.log" 2>&1 || { cat "$W/$B.log"; exit 1; }
  echo "   $B.EXE"
done
echo "== CorailDRAW (OS2PC : APPS/CORELDRW.PAS, dessin vectoriel du depot CloneDRAW, dossier Productivite)"
"$W/os2pc" -Q "$ROOT/APPS/CORELDRW.PAS" "$W/cd/CORELDRW.EXE" > "$W/CORELDRW.log" 2>&1 || { cat "$W/CORELDRW.log"; exit 1; }
echo "   CORELDRW.EXE"
echo "== PhotoEditor (OS2PC : APPS/PSP.PAS, retouche d'images du depot CloneDRAW, dossier Productivite)"
"$W/os2pc" -Q "$ROOT/APPS/PSP.PAS" "$W/cd/PSP.EXE" > "$W/PSP.log" 2>&1 || { cat "$W/PSP.log"; exit 1; }
echo "   PSP.EXE"
echo "== OS2PC.EXE (compilateur natif : OS2PC.PAS compile par OS2PC) et exemples de Pascal Developer"
"$W/os2pc" -Q "$ROOT/TOOLS/OS2PC.PAS" "$W/cd/OS2PC.EXE"
cp "$ROOT"/IMAGE/EXEMPLES/*.PAS "$W/cd/"
# BMP : PAYSAGE.BMP (PAINT), FONDOS2.BMP et TUILE.BMP (arriere-plan du bureau,
# onglet Arriere-plan de PMSHELL : image etiree ou en mosaique)
cp "$ROOT"/IMAGE/EXEMPLES/*.BMP "$W/cd/"
cp "$ROOT"/IMAGE/EXEMPLES/*.GAT "$ROOT"/IMAGE/EXEMPLES/*.PDF "$ROOT"/IMAGE/EXEMPLES/*.XLC "$W/cd/"
# exemple de recit de reve pour Onirologie (REVES REVE.TXT)
cp "$ROOT"/IMAGE/EXEMPLES/REVE.TXT "$W/cd/"
echo "== Bibliotheques DOSCALLS.DLL, FKA.DLL, HPFS.IFS, NTFS.IFS, VIOCALLS.DLL, MOUCALLS.DLL, NLS.DLL, KBDCALLS.DLL, MONCALLS.DLL, MSG.DLL, NAMPIPES.DLL, SESMGR.DLL, QUECALLS.DLL, SPOOLCP.DLL, RMINFO.DLL, OS2SM.DLL, HELPMGR.DLL, LIBUNI.DLL, PMDRAG.DLL, PMWIN.DLL, PMGPI.DLL, PMMERGE.DLL, PMPIC.DLL, PMSHAPI.DLL, PMSPL.DLL, PMVIOP.DLL, API16.DLL, PMWP.DLL et PMCTLS.DLL (OS2PC, Library)"
"$W/os2pc" -Q "$ROOT/DLL/DOSCALLS.PAS" "$W/cd/DOSCALLS.DLL"
"$W/os2pc" -Q "$ROOT/DLL/TESTDOS.PAS" "$W/cd/TESTDOS.EXE"
"$W/os2pc" -Q "$ROOT/DLL/FKA.PAS" "$W/cd/FKA.DLL"
"$W/os2pc" -Q "$ROOT/DLL/TESTFKA.PAS" "$W/cd/TESTFKA.EXE"
"$W/os2pc" -Q "$ROOT/DLL/HPFS.PAS" "$W/cd/HPFS.IFS"
"$W/os2pc" -Q "$ROOT/DLL/NTFS.PAS" "$W/cd/NTFS.IFS"
# FAT32.IFS : FAT12, FAT16 et FAT32 en lecture et ecriture (noms longs
# VFAT), formatage, CHKDSK, code d'amorce FAT32 (porte de Pasdows 95)
"$W/os2pc" -Q "$ROOT/DLL/FAT32.PAS" "$W/cd/FAT32.IFS"
"$W/os2pc" -Q "$ROOT/DLL/TESTNTFS.PAS" "$W/cd/TESTNTFS.EXE"
"$W/os2pc" -Q "$ROOT/DLL/TESTHPFS.PAS" "$W/cd/TESTHPFS.EXE"
"$W/os2pc" -Q "$ROOT/DLL/VIOCALLS.PAS" "$W/cd/VIOCALLS.DLL"
"$W/os2pc" -Q "$ROOT/DLL/TESTVIOR.PAS" "$W/cd/TESTVIOR.DLL"
"$W/os2pc" -Q "$ROOT/DLL/TESTVIO.PAS" "$W/cd/TESTVIO.EXE"
"$W/os2pc" -Q "$ROOT/DLL/MOUCALLS.PAS" "$W/cd/MOUCALLS.DLL"
"$W/os2pc" -Q "$ROOT/DLL/TESTMOU.PAS" "$W/cd/TESTMOU.EXE"
"$W/os2pc" -Q "$ROOT/DLL/NLS.PAS" "$W/cd/NLS.DLL"
"$W/os2pc" -Q "$ROOT/DLL/TESTNLS.PAS" "$W/cd/TESTNLS.EXE"
"$W/os2pc" -Q "$ROOT/DLL/KBDCALLS.PAS" "$W/cd/KBDCALLS.DLL"
"$W/os2pc" -Q "$ROOT/DLL/TESTKBD.PAS" "$W/cd/TESTKBD.EXE"
"$W/os2pc" -Q "$ROOT/DLL/MONCALLS.PAS" "$W/cd/MONCALLS.DLL"
"$W/os2pc" -Q "$ROOT/DLL/TESTMON.PAS" "$W/cd/TESTMON.EXE"
"$W/os2pc" -Q "$ROOT/DLL/MSG.PAS" "$W/cd/MSG.DLL"
"$W/os2pc" -Q "$ROOT/DLL/TESTMSG.PAS" "$W/cd/TESTMSG.EXE"
"$W/os2pc" -Q "$ROOT/DLL/NAMPIPES.PAS" "$W/cd/NAMPIPES.DLL"
"$W/os2pc" -Q "$ROOT/DLL/TESTNMP.PAS" "$W/cd/TESTNMP.EXE"
"$W/os2pc" -Q "$ROOT/DLL/SESMGR.PAS" "$W/cd/SESMGR.DLL"
"$W/os2pc" -Q "$ROOT/DLL/TESTSES.PAS" "$W/cd/TESTSES.EXE"
"$W/os2pc" -Q "$ROOT/DLL/QUECALLS.PAS" "$W/cd/QUECALLS.DLL"
"$W/os2pc" -Q "$ROOT/DLL/TESTQUE.PAS" "$W/cd/TESTQUE.EXE"
"$W/os2pc" -Q "$ROOT/DLL/SPOOLCP.PAS" "$W/cd/SPOOLCP.DLL"
"$W/os2pc" -Q "$ROOT/DLL/TESTPFS.PAS" "$W/cd/TESTPFS.EXE"
"$W/os2pc" -Q "$ROOT/DLL/RMINFO.PAS" "$W/cd/RMINFO.DLL"
"$W/os2pc" -Q "$ROOT/DLL/TESTRM.PAS" "$W/cd/TESTRM.EXE"
"$W/os2pc" -Q "$ROOT/DLL/OS2SM.PAS" "$W/cd/OS2SM.DLL"
"$W/os2pc" -Q "$ROOT/DLL/TESTSM.PAS" "$W/cd/TESTSM.EXE"
"$W/os2pc" -Q "$ROOT/DLL/HELPMGR.PAS" "$W/cd/HELPMGR.DLL"
"$W/os2pc" -Q "$ROOT/DLL/TESTHLP.PAS" "$W/cd/TESTHLP.EXE"
"$W/os2pc" -Q "$ROOT/DLL/LIBUNI.PAS" "$W/cd/LIBUNI.DLL"
# Polices a double octet (DBCS) du japonais (DBCSJPN.DLL, page 932,
# Shift-JIS), du chinois simplifie (DBCSCHS.DLL, page 1381, GB 2312) et du
# coreen (DBCSKOR.DLL, page 949, KS X 1001) : glyphes de 16 x 16 de GNU
# Unifont (OFL 1.1), ecrits dans le source par TOOLS/MKDBCS.PY ; PMWIN et
# PMGPI les chargent quand la page de codes d'un processus est a double
# octet (programme d'installation en japonais, chinois ou coreen)
"$W/os2pc" -Q "$ROOT/DLL/DBCSJPN.PAS" "$W/cd/DBCSJPN.DLL"
"$W/os2pc" -Q "$ROOT/DLL/DBCSCHS.PAS" "$W/cd/DBCSCHS.DLL"
"$W/os2pc" -Q "$ROOT/DLL/DBCSKOR.PAS" "$W/cd/DBCSKOR.DLL"
# Ecritures de l'Inde (ISCII.DLL, DLL/ISCII.PAS) : glyphes de 16 x 16 des
# neuf ecritures ISCII (devanagari, bengali, gurmukhi, gujarati, odia,
# tamoul, telougou, kannada, malayalam ; pages 57002 a 57011), classes des
# caracteres et mise en forme minimale (voyelles placees avant la
# consonne, signes au-dessus et au-dessous) ; glyphes de GNU Unifont
# (OFL 1.1) ecrits dans le source par TOOLS/MKISCII.PY. PMWIN la
# charge quand la page de codes d'un processus est une page ISCII
# (installation et bureau en hindi, bengali, tamoul...)
"$W/os2pc" -Q "$ROOT/DLL/ISCII.PAS" "$W/cd/ISCII.DLL"
"$W/os2pc" -Q "$ROOT/DLL/TESTUNI.PAS" "$W/cd/TESTUNI.EXE"
"$W/os2pc" -Q "$ROOT/DLL/PMDRAG.PAS" "$W/cd/PMDRAG.DLL"
"$W/os2pc" -Q "$ROOT/DLL/TESTDRG.PAS" "$W/cd/TESTDRG.EXE"
"$W/os2pc" -Q "$ROOT/DLL/PMWIN.PAS" "$W/cd/PMWIN.DLL"
"$W/os2pc" -Q "$ROOT/DLL/TESTWIN.PAS" "$W/cd/TESTWIN.EXE"
"$W/os2pc" -Q "$ROOT/DLL/PMGPI.PAS" "$W/cd/PMGPI.DLL"
"$W/os2pc" -Q "$ROOT/DLL/TESTGPI.PAS" "$W/cd/TESTGPI.EXE"
"$W/os2pc" -Q "$ROOT/DLL/PMMERGE.PAS" "$W/cd/PMMERGE.DLL"
"$W/os2pc" -Q "$ROOT/DLL/TESTMRG.PAS" "$W/cd/TESTMRG.EXE"
"$W/os2pc" -Q "$ROOT/DLL/PMPIC.PAS" "$W/cd/PMPIC.DLL"
"$W/os2pc" -Q "$ROOT/DLL/TESTPIC.PAS" "$W/cd/TESTPIC.EXE"
"$W/os2pc" -Q "$ROOT/DLL/PMSHAPI.PAS" "$W/cd/PMSHAPI.DLL"
"$W/os2pc" -Q "$ROOT/DLL/TESTSHA.PAS" "$W/cd/TESTSHA.EXE"
"$W/os2pc" -Q "$ROOT/DLL/PMSPL.PAS" "$W/cd/PMSPL.DLL"
"$W/os2pc" -Q "$ROOT/DLL/TESTSPL.PAS" "$W/cd/TESTSPL.EXE"
"$W/os2pc" -Q "$ROOT/DLL/PMVIOP.PAS" "$W/cd/PMVIOP.DLL"
"$W/os2pc" -Q "$ROOT/DLL/API16.PAS" "$W/cd/API16.DLL"
"$W/os2pc" -Q "$ROOT/DLL/PMWP.PAS" "$W/cd/PMWP.DLL"
"$W/os2pc" -Q "$ROOT/DLL/PMCTLS.PAS" "$W/cd/PMCTLS.DLL"
"$W/os2pc" -Q "$ROOT/DLL/TESTVIOP.PAS" "$W/cd/TESTVIOP.EXE"
echo "== VirtualBox (VBOXGST.DLL), VMware (VMWTOOLS.DLL) et reseau : TCPIP32.DLL, TLS32.DLL (https), pilotes E1000.DLL et PCNET.DLL"
# pilotes d'AWS EC2 : ENA.DLL (Amazon ENA des instances Nitro) et XENNET.DLL (netfront de Xen,
# hypercalls par KrnVirt 20/21 du noyau) ; le meme source donne sous Linux un essai devant une
# carte ENA ou un Xen simules : fpc -Mtp DLL/ENA.PAS ; fpc -Mtp DLL/XENNET.PAS
for B in VBOXGST VMWTOOLS TCPIP32 TLS32 E1000 PCNET ENA XENNET; do "$W/os2pc" -Q "$ROOT/DLL/$B.PAS" "$W/cd/$B.DLL"; done
# GAMEPAD.DLL (DLL/GAMEPAD.PAS) : pilote USB des manettes de jeu, scrute (sans IRQ) ;
# controleurs UHCI, OHCI, EHCI (avec ses compagnons) et xHCI, ports racine ; protocoles
# GIP (Xbox One/Series, ASUS ROG Raikiri Pro), XInput (Xbox 360) et HID ; SET GAMEPAD=TEST
# presente une tablette ou une souris USB comme manette (essais dans QEMU). Servi a
# MANETTE.EXE (Manette de jeu, dossier Multimedia) et au Casse-Brique (BREAKOUT.EXE)
echo "== Manettes de jeu USB : GAMEPAD.DLL"
"$W/os2pc" -Q "$ROOT/DLL/GAMEPAD.PAS" "$W/cd/GAMEPAD.DLL" > "$W/GAMEPAD.log" 2>&1 || { cat "$W/GAMEPAD.log"; exit 1; }
# GAMEPAD.DLL exporte aussi une couche USB generique (UsbDevInfo, UsbCtl, flux isochrones et
# en bloc sur EHCI et xHCI) ; CAMERA.DLL (DLL/CAMERA.PAS) s'en sert : pilote des cameras USB
# de la classe video (UVC 1.0/1.1/1.5 : Anker PowerConf C200, Logitech...), formats MJPEG,
# YUY2 et NV12, commandes de l'image (luminosite, contraste...). Servi a WEBCAM.EXE (Camera,
# dossier Multimedia) et au Gestionnaire de peripheriques (DEVMGR.EXE, categorie Cameras)
# GAMEPAD.DLL lit aussi un point d'interruption generique (UsbIntOpen, UsbIntRead,
# UsbIntClose : file de 4 Ko) et reconnait les adaptateurs Bluetooth (classe
# E0h/01h/01h) : les evenements HCI de BLUETOOT.EXE (Bluetooth, Outils reseau)
# GAMEPAD.DLL reconnait aussi les onduleurs USB (interface HID dont le descripteur de
# rapport est de la classe Power Device, pages 84h/85h : genre K_UPS = 14), lus par
# UPS.EXE (UPS, dossier Systeme OS2-Zero) par UsbCtl et UsbIntOpen/UsbIntRead
echo "== Cameras USB (UVC) : CAMERA.DLL"
"$W/os2pc" -Q "$ROOT/DLL/CAMERA.PAS" "$W/cd/CAMERA.DLL" > "$W/CAMERA.log" 2>&1 || { cat "$W/CAMERA.log"; exit 1; }
# W32GUI.DLL (DLL/W32GUI.PAS) : fenetre et dessin Win32 (RegisterClassA, CreateWindowExA,
# GetMessageA, LineTo, Ellipse, FloodFill, TextOutA...) pour les programmes OS2PC qui
# utilisent les unites Graph, Graph3 ou MSGraph (OS2PC les lie a W32GUI.DLL au lieu de
# DOSCALLS.DLL) : un fil de Presentation Manager par programme possede la fenetre
# (640 x 480), le dessin se fait dans une image en memoire recopiee par GpiDrawBits
echo "== Unite Graph d'OS2PC : W32GUI.DLL"
"$W/os2pc" -Q "$ROOT/DLL/W32GUI.PAS" "$W/cd/W32GUI.DLL" > "$W/W32GUI.log" 2>&1 || { cat "$W/W32GUI.log"; exit 1; }
# GAMERS.DLL (DLL/GAMERS.PAS) : statistiques du joueur courant (joueurs, parties, meilleurs
# pointages, temps de jeu, trophees d'or, d'argent et de bronze par jeu), fichier C:\GAMERS.DAT
# (SET GAMERS=...), export/import en texte. Chargee par DosLoadModule par les jeux (Globule
# blanc), par le Workplace Shell a l'ouverture du dossier Jeux (banderole des trophees) et
# par GAMESTAT.EXE (Statistiques de jeu) ; elle reste ensuite en memoire
echo "== Statistiques des joueurs : GAMERS.DLL"
"$W/os2pc" -Q "$ROOT/DLL/GAMERS.PAS" "$W/cd/GAMERS.DLL" > "$W/GAMERS.log" 2>&1 || { cat "$W/GAMERS.log"; exit 1; }
# GAMENET.DLL (DLL/GAMENET.PAS) : client du Serveur de jeux (protocole GNP/1, TCP 7700) pour
# les jeux en ligne : connexion dans une tache (resolution, PBKDF2, preuve d'identite
# SCRAM-SHA-256, signature du serveur verifiee), salons, partie rapide, relais des
# paquets des joueurs, resultats, envoi des statistiques de GAMERS.DLL, boite modale
# "Jouer en ligne" (GnLobby). Chargee par DosLoadModule par les jeux (Blox)
echo "== Jeux en ligne : GAMENET.DLL (client du Serveur de jeux)"
"$W/os2pc" -Q "$ROOT/DLL/GAMENET.PAS" "$W/cd/GAMENET.DLL" > "$W/GAMENET.log" 2>&1 || { cat "$W/GAMENET.log"; exit 1; }
echo "== Lecteurs reseau : SMB.IFS (client SMB2 des partages Windows et Samba)"
"$W/os2pc" -Q "$ROOT/DLL/SMB.PAS" "$W/cd/SMB.IFS"
echo "== Dossiers partages de VirtualBox : VBOXSF.IFS (HGCM VBoxSharedFolders du VMMDev)"
"$W/os2pc" -Q "$ROOT/DLL/VBOXSF.PAS" "$W/cd/VBOXSF.IFS"
# RDPDR.IFS (demande 392) : lecteurs du client du Bureau a distance. FSD distant
# attache par RDPSRV (DosFSAttach R:, S:...) pour chaque lecteur que le client RDP
# partage ; ses requetes passent par RDPSRV (canal rdpdr, IRP de MS-RDPEFS)
echo "== Lecteurs du client RDP : RDPDR.IFS (canal rdpdr de RDPSRV)"
"$W/os2pc" -Q "$ROOT/DLL/RDPDR.PAS" "$W/cd/RDPDR.IFS"
echo "== Multimedia : MDM.DLL et pilotes SBAUDIO.DLL, ICHAUDIO.DLL, ESAUDIO.DLL"
for B in MDM SBAUDIO ICHAUDIO ESAUDIO; do "$W/os2pc" -Q "$ROOT/DLL/$B.PAS" "$W/cd/$B.DLL"; done
"$W/os2pc" -Q "$ROOT/DLL/TESTMDM.PAS" "$W/cd/TESTMDM.EXE"
echo "== OpenGL : OPENGL.DLL (OpenGL 1.1 logiciel, interface PGL) et GLTEST.EXE (Essai OpenGL, dossier Multimedia)"
"$W/os2pc" -Q "$ROOT/DLL/OPENGL.PAS" "$W/cd/OPENGL.DLL"
"$W/os2pc" -Q "$ROOT/APPS/GLTEST.PAS" "$W/cd/GLTEST.EXE"
echo "== Outils reseau (OS2PC : APPS/FTPCLI.PAS, Client FTP et SFTP, APPS/SSHCLI.PAS, Client SSH, et APPS/MSTSC.PAS, Connexion Bureau a distance, APPS/GITCLI.PAS, Client GitHub, APPS/SVNCLI.PAS, Client SVN, portes de Pasdows 95)"
"$W/os2pc" -Q "$ROOT/APPS/FTPCLI.PAS" "$W/cd/FTPCLI.EXE"
"$W/os2pc" -Q "$ROOT/APPS/SSHCLI.PAS" "$W/cd/SSHCLI.EXE"
"$W/os2pc" -Q "$ROOT/APPS/MSTSC.PAS" "$W/cd/MSTSC.EXE"
"$W/os2pc" -Q "$ROOT/APPS/GITCLI.PAS" "$W/cd/GITCLI.EXE"
"$W/os2pc" -Q "$ROOT/APPS/SVNCLI.PAS" "$W/cd/SVNCLI.EXE"
# Client IRC (dossier Outils reseau) : un seul source, APPS/IRCCLI.PAS (Internet
# Relay Chat : plusieurs reseaux, canaux et conversations privees en onglets,
# liste des utilisateurs, TLS, SASL PLAIN, CAP, couleurs de mIRC, CTCP,
# journaux) ; fenetre de PM avec menus et barre d'outils d'OS/2
echo "== Client IRC (OS2PC : APPS/IRCCLI.PAS, Internet Relay Chat, TLS, SASL)"
"$W/os2pc" -Q "$ROOT/APPS/IRCCLI.PAS" "$W/cd/IRCCLI.EXE"
# Client Usenet (dossier Outils reseau) : un seul source, APPS/NNTPCLI.PAS (NNTP,
# RFC 3977 : abonnements, groupes, articles en fils de discussion, MIME, RFC 2047,
# pieces jointes, uuencode, TLS, AUTHINFO, redaction et reponses, annulation,
# marques de lecture au format .newsrc) ; fenetre de PM a trois volets
echo "== Client Usenet (OS2PC : APPS/NNTPCLI.PAS, NNTP, fils, MIME, TLS)"
"$W/os2pc" -Q "$ROOT/APPS/NNTPCLI.PAS" "$W/cd/NNTPCLI.EXE"
# Client Gopher (dossier Outils reseau) : un seul source, APPS/GOPHERCL.PAS (Gopher,
# RFC 1436 et adresses gopher:// RFC 4266 : menus, textes, recherches, fichiers
# telecharges, liens h vers le Navigateur Web, signets, historique, UTF-8 et
# Latin-1 vers la page 850) ; fenetre de PM avec barre d'adresse et barre d'outils
echo "== Client Gopher (OS2PC : APPS/GOPHERCL.PAS, Gopher RFC 1436, signets)"
"$W/os2pc" -Q "$ROOT/APPS/GOPHERCL.PAS" "$W/cd/GOPHERCL.EXE"
# Messagerie Telegram (dossier Outils reseau) : un seul source, APPS/TELEGRAM.PAS
# (MTProto 2.0 ecrit en Pascal : cle d'autorisation DH 2048 bits, AES-256 IGE,
# SHA-1/256/512, RSA ; transports TCP intermediaire, HTTP et HTTPS ; connexion
# a un vrai compte par le numero de telephone, le code et le mot de passe SRP ;
# conversations, photos, fichiers ; camera USB (CAMERA.DLL) : photos JPEG et
# messages video H.264/MP4 encodes dans le programme). Le schema TL est ecrit
# dans le source par l'outil hote TOOLS/MKTL.PY. L'api_id et l'api_hash sont
# ceux de l'utilisateur (my.telegram.org), saisis dans le programme.
echo "== Messagerie Telegram (OS2PC : APPS/TELEGRAM.PAS, MTProto 2.0, camera)"
"$W/os2pc" -Q "$ROOT/APPS/TELEGRAM.PAS" "$W/cd/TELEGRAM.EXE"
# Watchium (dossier Outils reseau) : un seul source, APPS/WATCHIUM.PAS (cameras
# de surveillance : Amazon Blink par son API non officielle, d'apres BlinkPy,
# connexion OAuth 2.0 + PKCE S256 et code de verification, jetons renouveles ;
# Reolink (api.cgi), TP-Link Tapo (RTSP, ONVIF), Amcrest/Dahua et Axis (Digest
# MD5, JPEG, MJPEG), cameras generiques (JPEG, MJPEG, RTSP, ONVIF) ; arbre des
# comptes et des cameras, mosaique, vue en direct, clips MP4 lus par VIDPLAY,
# extraits RTSP H.264 ecrits en MP4 ; fil reseau separe ; mode demonstration).
echo "== Watchium (OS2PC : APPS/WATCHIUM.PAS, Blink OAuth PKCE, Reolink, Tapo, Amcrest, Axis)"
"$W/os2pc" -Q "$ROOT/APPS/WATCHIUM.PAS" "$W/cd/WATCHIUM.EXE"
# Client Torrent (dossier Outils reseau) : un seul source, APPS/TORRENT.PAS
# (BitTorrent ecrit en Pascal : fichiers .torrent et liens magnet (ut_metadata),
# trackers HTTP, HTTPS (TLS32.DLL) et UDP, protocole entre pairs avec controle
# SHA-1 des pieces, partage, limites de debit, reprise, creation de torrents ;
# un fil reseau et des fils auxiliaires, le fil PM ne touche pas au reseau).
# Le meme source se compile aussi avec Free Pascal pour des essais sous Linux.
echo "== Client Torrent (OS2PC : APPS/TORRENT.PAS, BitTorrent, magnet, trackers)"
"$W/os2pc" -Q "$ROOT/APPS/TORRENT.PAS" "$W/cd/TORRENT.EXE"
# Client SourceForge (dossier Outils reseau) : un seul source, APPS/SFCLIENT.PAS ;
# projets Subversion de SourceForge (https://svn.code.sf.net/p/NOM/code) avec le
# moteur de la commande SVN dans un fil de travail, copie de travail a cases a
# cocher, differences en couleurs, API REST du site ; mot de passe jamais
# enregistre. Plus de 100 Ko : compresse par MKZEXE (OS2Z)
echo "== Client SourceForge (OS2PC : APPS/SFCLIENT.PAS, projets Subversion de SourceForge)"
"$W/os2pc" -Q "$ROOT/APPS/SFCLIENT.PAS" "$W/cd/SFCLIENT.EXE"
# Bluetooth (dossier Outils reseau) : un seul source, APPS/BLUETOOT.PAS ; detecte
# les peripheriques Bluetooth (classiques BR/EDR et basse consommation LE) par un
# adaptateur USB (classe E0h/01h/01h, aussi la partie Bluetooth des cartes PCIe
# combinees Wi-Fi + Bluetooth, branchee en USB interne) ; commandes HCI par la
# couche USB generique de GAMEPAD.DLL (UsbCtl, UsbIntOpen/UsbIntRead) : Inquiry
# avec RSSI et EIR, Remote Name Request, balayage LE ; liste, details, graphique
# de la force du signal, mode demonstration (donnees simulees, ainsi nomme)
echo "== Bluetooth (OS2PC : APPS/BLUETOOT.PAS, peripheriques Bluetooth par USB)"
"$W/os2pc" -Q "$ROOT/APPS/BLUETOOT.PAS" "$W/cd/BLUETOOT.EXE"
# WiFi (dossier Outils reseau) : un seul source, APPS/WIFI.PAS ; OS2-Zero n'a pas
# encore de pilote 802.11 : l'application reconnait les adaptateurs WiFi du bus
# PCI (classe 02h/80h, 0Dh et table de puces Intel, Atheros/Qualcomm, Broadcom,
# Realtek, MediaTek, Ralink, Marvell) et les cles USB (table VID:PID, recherche
# USB par GAMEPAD.DLL seulement sur demande : elle prend les controleurs au
# BIOS), avec le micrologiciel qu'ils exigeraient ; onglet Connexion : etat
# reel de lan0 par TCPIPINFO (fil de travail) ; mode demonstration (reseaux
# simules, ainsi nommes) : liste triable, signal, canaux 2,4/5 GHz, details,
# boite Se connecter (cle masquee, jamais enregistree), profils C:\WIFI.INI
echo "== WiFi (OS2PC : APPS/WIFI.PAS, adaptateurs sans fil et connexion actuelle)"
"$W/os2pc" -Q "$ROOT/APPS/WIFI.PAS" "$W/cd/WIFI.EXE"
# Support 24x7 (dossier Outils reseau, demande 394) : un seul source,
# APPS/SUPPORT.PAS ; surveille des sites Web (GET http/https par TCPIP32 et
# TLS32, chaque minute par defaut) : 2xx bon, 3xx suivi (5 au plus), 4xx, 5xx,
# delai, refus, nom introuvable, erreur TLS ou texte attendu absent = echec ;
# apres N echecs consecutifs, courriel d'alerte (SMTP, STARTTLS ou TLS direct,
# AUTH LOGIN/PLAIN), puis courriel au retour ; fil de travail (le bureau ne gele
# pas), historique, C:\SUPPORT.CFG (mot de passe masque) et C:\SUPPORT.LOG ;
# SUPPORT /TEST, /CHECK, /ROUND, /MAIL sur COM1
echo "== Support 24x7 (OS2PC : APPS/SUPPORT.PAS, surveillance de sites Web et alertes par courriel)"
"$W/os2pc" -Q "$ROOT/APPS/SUPPORT.PAS" "$W/cd/SUPPORT.EXE"
# Serveur Web (dossier Outils reseau) : un seul source, APPS/WEBSRV.PAS, pour
# le serveur (WEBSRV /SERVICE : HTTP/1.1, HTTPS TLS 1.3, hotes virtuels,
# moteurs PSP, ASP et PHP integres) et sa console de Presentation Manager dans le
# style d'IIS (WEBSRV sans parametre) ; aucune dependance externe
# ; bases Btrieve locales en lecture et en ecriture (Database.Connect('FOLDER=dossier'),
# ADODB, PDO btrieve:) : moteur Btrieve 5.x (FCR, arbres B, DDF d'Xtrieve) et SQL integres
# ; console : Appliquer et Creer un certificat montrent leurs etapes et leurs erreurs
echo "== Serveur Web (OS2PC : APPS/WEBSRV.PAS, HTTP/HTTPS, PSP, ASP, PHP, console dans le style d'IIS)"
"$W/os2pc" -Q "$ROOT/APPS/WEBSRV.PAS" "$W/cd/WEBSRV.EXE"
# Demande 326 : gestionnaires externes du Serveur Web (Mappage=.ext,CGI|ISAPI,...
# dans WEBSRV.CFG, WEBSRV /EXPRESS:dossier /MAP:...) ; leurs programmes d'essai :
# TESTCGI.EXE (programme CGI/1.1 : variables, POST sur l'entree standard, cookies,
# redirection, attente pour le delai) et TESTISAP.DLL (extension ISAPI :
# GetExtensionVersion, HttpExtensionProc, rappels de l'ECB, TerminateExtension)
echo "== Essais des gestionnaires externes du Serveur Web (OS2PC : DLL/TESTCGI.PAS, DLL/TESTISAP.PAS)"
"$W/os2pc" -Q "$ROOT/DLL/TESTCGI.PAS" "$W/cd/TESTCGI.EXE"
"$W/os2pc" -Q "$ROOT/DLL/TESTISAP.PAS" "$W/cd/TESTISAP.DLL"
# Serveur Bureau a distance (dossier Outils reseau) : un seul source, APPS/RDPSRV.PAS
# (RDP sur TLS 1.3/1.2 et NLA : CredSSP, NTLMv2 ; fenetre de PM ; RDPSRV /? pour
# les parametres ; ligne RUN=...RDPSRV.EXE /START de CONFIG.SYS pour le demarrer
# avec OS/2) ; il se compile aussi avec Free Pascal pour les essais sous Linux :
#   fpc -Mtp -O1 -ordpsrv APPS/RDPSRV.PAS
echo "== Serveur Bureau a distance (OS2PC : APPS/RDPSRV.PAS, RDP, TLS + NLA)"
"$W/os2pc" -Q "$ROOT/APPS/RDPSRV.PAS" "$W/cd/RDPSRV.EXE"
# Serveur SSH (dossier Outils reseau) : un seul source, APPS/SSHSRV.PAS (SSH-2
# toujours chiffre : curve25519-sha256, ecdsa-sha2-nistp256, aes128-gcm/ctr,
# hmac-sha2-256, echange strict ; compte et mot de passe PBKDF2 ; session CMD.EXE
# dans un pseudo-terminal du noyau ; fenetre de PM ; SSHSRV /? pour les parametres ;
# ligne RUN=...SSHSRV.EXE /START de CONFIG.SYS pour le demarrer avec OS/2) ; il se
# compile aussi avec Free Pascal pour les essais sous Linux (/bin/sh au lieu de CMD) :
#   fpc -Mtp -O1 -osshsrv APPS/SSHSRV.PAS
echo "== Serveur SSH (OS2PC : APPS/SSHSRV.PAS, SSH-2 chiffre, CMD.EXE)"
"$W/os2pc" -Q "$ROOT/APPS/SSHSRV.PAS" "$W/cd/SSHSRV.EXE"
# Serveur VPN (dossier Outils reseau) : un seul source, APPS/VPNSRV.PAS (WireGuard :
# Noise_IKpsk2, Curve25519, ChaCha20-Poly1305, BLAKE2s, cookies sous charge ; pile
# IP en espace utilisateur : ICMP, UDP, TCP relayes par TCPIP32 vers les services
# d'OS2-Zero, le reseau et Internet (NAT) ; pairs, configuration des clients
# (.conf) ; fenetre de PM ; VPNSRV /? pour les parametres, VPNSRV /SELFTEST pour
# les essais ; ligne RUN=...VPNSRV.EXE /START de CONFIG.SYS pour le demarrer avec
# OS/2) ; il se compile aussi avec Free Pascal pour les essais sous Linux :
#   fpc -Mtp -O1 -ovpnsrv APPS/VPNSRV.PAS
echo "== Serveur VPN (OS2PC : APPS/VPNSRV.PAS, WireGuard, UDP 51820)"
"$W/os2pc" -Q "$ROOT/APPS/VPNSRV.PAS" "$W/cd/VPNSRV.EXE"
# Serveur FTP (dossier Outils reseau) : un seul source, APPS/FTPSRV.PAS (RFC 959,
# FEAT/OPTS UTF8, MLSD/MLST, SIZE, MDTM, REST, PASV/EPSV et PORT/EPRT ; comptes
# avec dossier racine en lecture seule ou en lecture et ecriture, mots de passe
# en PBKDF2-HMAC-SHA-256, acces anonyme en lecture seule desactive par defaut ;
# fenetre de PM ; le serveur n'existe que tant que FTPSRV tourne, ligne
# RUN=...FTPSRV.EXE /START /MIN de CONFIG.SYS pour l'avoir au demarrage ;
# FTPSRV /? pour les parametres) ; il se compile aussi avec Free Pascal (essais
# sous Linux, sans fenetre) :
#   fpc -Mtp -O1 -oftpsrv APPS/FTPSRV.PAS
echo "== Serveur FTP (OS2PC : APPS/FTPSRV.PAS, RFC 959, mode passif, comptes)"
"$W/os2pc" -Q "$ROOT/APPS/FTPSRV.PAS" "$W/cd/FTPSRV.EXE"
# Serveur de courriel (dossier Outils reseau, demande 395) : un seul source,
# APPS/MAILSRV.PAS (SMTP RFC 5321 sur le port 25 et soumission RFC 6409 sur le
# port 587 avec AUTH PLAIN et LOGIN, POP2 RFC 937 sur le port 109, POP3 RFC 1939
# sur le port 110, IMAP4rev1 RFC 3501 sur le port 143 avec IDLE, LITERAL+,
# UIDPLUS et NAMESPACE ; comptes locaux en PBKDF2-HMAC-SHA-256 avec quota,
# domaines locaux, boites dans C:\MAILSRV\BOITES (un fichier .EML par message),
# relais sortant facultatif par un smarthost, jamais de relais ouvert ; fenetre
# de PM ; le serveur n'existe que tant que MAILSRV tourne, ligne
# RUN=...MAILSRV.EXE /START /MIN de CONFIG.SYS pour l'avoir au demarrage ;
# MAILSRV /? pour les parametres) ; il se compile aussi avec Free Pascal (essais
# sous Linux, sans fenetre) :
#   fpc -Mtp -O1 -omailsrv APPS/MAILSRV.PAS
echo "== Serveur de courriel (OS2PC : APPS/MAILSRV.PAS, SMTP, POP2, POP3, IMAP4rev1)"
"$W/os2pc" -Q "$ROOT/APPS/MAILSRV.PAS" "$W/cd/MAILSRV.EXE"
# ZeroSMB (dossier Outils reseau) : un seul source, APPS/ZEROSMB.PAS (serveur de
# fichiers SMB 2.0.2 a 3.1.1 sur TCP 445, et 139 en option ; SMB1 refuse ;
# NTLMv2 seulement, aucun partage tant qu'aucun compte n'existe ; signature
# exigee, chiffrement AES-128-CCM/GCM ; IPC$ et srvsvc pour la liste des
# partages ; fenetre de PM, Aide -> Architecture et Verifier la securite ;
# ZEROSMB /? pour les parametres ; lance avec OS/2 seulement si CONFIG.SYS
# contient RUN=C:\ZEROSMB.EXE /START) ; il se compile aussi avec Free Pascal
# pour les essais sous Linux :
#   fpc -Mtp -O1 -ozerosmb APPS/ZEROSMB.PAS
echo "== ZeroSMB (OS2PC : APPS/ZEROSMB.PAS, serveur SMB2/SMB3 compatible Windows)"
"$W/os2pc" -Q "$ROOT/APPS/ZEROSMB.PAS" "$W/cd/ZEROSMB.EXE"
# Serveur Git (dossier Outils reseau) : un seul source, APPS/GITSRV.PAS (depots
# Git nus dans C:\GIT ; git:// sur TCP 9418, comme git daemon, et smart HTTP sur
# TCP 8080 : clone, fetch, ls-remote, push ; packs v2 faits a la volee, index v2
# des packs recus, zlib et SHA-1 en Pascal ; envoi (push) par HTTP avec un compte
# (Basic, PBKDF2-HMAC-SHA-256, verrouillage des adresses) ; fenetre de PM avec
# Aide -> Protocole et Architecture ; GITSRV /? pour les parametres ; le serveur
# n'existe que tant que GITSRV tourne : lance avec OS/2 seulement si CONFIG.SYS
# contient RUN=C:\GITSRV.EXE /START /MIN) ; il se compile aussi avec Free Pascal
# pour les essais sous Linux avec le vrai git :
#   fpc -Mtp -O1 -ogitsrv APPS/GITSRV.PAS
echo "== Serveur Git (OS2PC : APPS/GITSRV.PAS, git:// et smart HTTP, clone/fetch/push)"
"$W/os2pc" -Q "$ROOT/APPS/GITSRV.PAS" "$W/cd/GITSRV.EXE"
# Migration de VCS (dossier Outils reseau, demande 300) : un seul source,
# APPS/VCSMIG.PAS ; migre un depot GitHub, GitLab, du Serveur Git d'OS2-Zero,
# Git, SVN (svn://), Mercurial (revlog v1, zlib ou zstd) ou CVS (fichiers ,v)
# vers Git, SVN ou le Serveur Git d'OS2-Zero, fichiers ET historique (auteurs,
# dates, messages, branches, etiquettes, correspondance des auteurs) ; fenetre
# de PM a deux panneaux (source a gauche, destination a droite), migration
# dans un fil separe ; VCSMIG /SRC:type:adresse /DST:type:adresse sans fenetre
# (VCSMIG /? pour les options, /DEMO cree un depot git de demonstration) ; il
# se compile aussi avec Free Pascal pour les essais sous Linux :
#   fpc -Mtp -O1 -ovcsmig APPS/VCSMIG.PAS
echo "== Migration de VCS (OS2PC : APPS/VCSMIG.PAS, Git, SVN, Mercurial, CVS -> Git, SVN)"
"$W/os2pc" -Q "$ROOT/APPS/VCSMIG.PAS" "$W/cd/VCSMIG.EXE"
# Serveur de jeux (dossier Outils reseau) : un seul source, APPS/GAMESRV.PAS
# (protocole GNP/1 sur TCP 7700 : comptes avec mot de passe PBKDF2 ou clef .GSK,
# invites, salons, partie rapide, relais en temps reel des paquets des joueurs,
# statistiques et trophees cumules des postes (GAMERS.DLL), classement Elo ;
# console de PM avec arbre a gauche ; GAMESRV /? pour les parametres ; ligne
# RUN=...GAMESRV.EXE /START de CONFIG.SYS pour le demarrer avec OS2-Zero ; plus de
# serveur quand la fenetre est fermee) ; il se compile aussi avec Free Pascal pour
# les essais sous Linux :
#   fpc -Mtp -O1 -ogamesrv APPS/GAMESRV.PAS
echo "== Serveur de jeux (OS2PC : APPS/GAMESRV.PAS, GNP/1, salons, relais, statistiques)"
"$W/os2pc" -Q "$ROOT/APPS/GAMESRV.PAS" "$W/cd/GAMESRV.EXE"
# Serveur Gopher (dossier Outils reseau) : un seul source, APPS/GOPHSRV.PAS
# (Gopher RFC 1436 sur TCP 70 : menus gophermap facon Gophernicus/Bucktooth ou
# listes automatiques, textes CP850 -> UTF-8, binaires, recherche plein texte de
# type 7, Gopher+ minimal ; selecteurs confines au dossier publie C:\GOPHER, cree
# avec un site d'exemple ; console de PM : apercu du menu, dossiers, editeur de
# gophermap, connexions, statistiques, journal ; GOPHSRV /? pour les parametres ;
# ligne RUN=...GOPHSRV.EXE /START de CONFIG.SYS pour le demarrer avec OS2-Zero ;
# plus de serveur quand la fenetre est fermee) ; il se compile aussi avec Free
# Pascal pour les essais sous Linux :
#   fpc -Mtp -O1 -ogophsrv APPS/GOPHSRV.PAS
echo "== Serveur Gopher (OS2PC : APPS/GOPHSRV.PAS, RFC 1436, gophermap, recherche, Gopher+)"
"$W/os2pc" -Q "$ROOT/APPS/GOPHSRV.PAS" "$W/cd/GOPHSRV.EXE"
# Serveur DNS (dossier Outils reseau) : un seul source, APPS/DNSSRV.PAS (DNS
# RFC 1034/1035 sur UDP et TCP 53, compression des noms, EDNS0 ; reponses qui font
# autorite pour les zones du fichier DNSZONE.TXT du repertoire ETC (A, NS, CNAME,
# SOA fabrique, PTR, MX, TXT, nom generique), zone inverse in-addr.arpa fabriquee
# d'apres les adresses, noms du fichier HOSTS ; relais avec cache vers les serveurs
# DNS amont (IP_DNS) ; fenetre de PM : enregistrements, requetes, journal,
# statistiques ; le serveur n'existe que tant que DNSSRV tourne, ligne
# RUN=...DNSSRV.EXE /START /MIN de CONFIG.SYS pour l'avoir au demarrage ;
# DNSSRV /? pour les parametres, DNSSRV /TEST pour les essais sur COM1) ; il se
# compile aussi avec Free Pascal (essais sous Linux, sans fenetre) :
#   fpc -Mtp -O1 -odnssrv APPS/DNSSRV.PAS
echo "== Serveur DNS (OS2PC : APPS/DNSSRV.PAS, RFC 1035, zones, zone inverse, relais et cache)"
"$W/os2pc" -Q "$ROOT/APPS/DNSSRV.PAS" "$W/cd/DNSSRV.EXE"
# Outil de migration (dossier Systeme OS2-Zero) : un seul source, APPS/MIGTOOLS.PAS
# (images de disque RAW, VHD, VDI, VMDK, QCOW2 ; AWS : EBS direct et AMI ; Oracle
# OCI : Object Storage et image personnalisee ; HTTPS ecrit en Pascal avec
# verification des certificats ; MIGTOOLS /? pour les parametres). Sous Linux, le
# meme source donne l'outil en ligne de commande pour les essais :
#   fpc -Mtp -O1 -omigtools APPS/MIGTOOLS.PAS
echo "== Outil de migration (OS2PC : APPS/MIGTOOLS.PAS, images de disque, AWS, OCI)"
"$W/os2pc" -Q "$ROOT/APPS/MIGTOOLS.PAS" "$W/cd/MIGTOOLS.EXE"
# UniPascal (CRM et gestion d'entreprise en PSP, base Btrieve) : pages WEB, unites
# Pascal UNIT (regles d'affaires), STUDIO, dans UNIPASCL.PAK ; UniPascal Administration
# (dossier Outils reseau) l'installe dans C:\SERVER\UNIPASCAL (D: depuis le CD-ROM),
# configure le site (WEBSRV /SITE), initialise la base (WEBSRV /PSPOUT SETUP.PSP)
echo "== UniPascal (MKPAK : UNIPASCAL -> UNIPASCL.PAK ; OS2PC : APPS/UPADMIN.PAS, UniPascal Administration)"
"$W/mkpak" "$W/cd/UNIPASCL.PAK" "$ROOT/UNIPASCAL" LOG BIN TEMP BACKUP CONFIG
"$W/os2pc" -Q "$ROOT/APPS/UPADMIN.PAS" "$W/cd/UPADMIN.EXE"
# CMS d'OS2-Zero (blogue et site Web a la maniere des CMS de publication : articles,
# pages, categories, etiquettes, commentaires moderes, medias, themes, menus, widgets,
# extensions, roles ; pages PSP et unites Pascal, base Btrieve) : dossier CMS (WEB, UNIT)
# dans CMS.PAK ; CMS Administration (dossier Outils reseau) l'installe dans
# C:\SERVER\CMS (D: depuis le CD-ROM), configure le site (WEBSRV /SITE ... /404:/INDEX.PSP,
# adresses lisibles), initialise la base et l'administrateur (WEBSRV /PSPOUT SETUP.PSP)
echo "== CMS (MKPAK : CMS -> CMS.PAK ; OS2PC : APPS/CMSADMIN.PAS, CMS Administration)"
"$W/mkpak" "$W/cd/CMS.PAK" "$ROOT/CMS" LOG TEMP BACKUP CONFIG
"$W/os2pc" -Q "$ROOT/APPS/CMSADMIN.PAS" "$W/cd/CMSADMIN.EXE"
# JURON (gestion de projets agile a la maniere des grands outils de suivi : projets a
# cle, backlog ordonne, sprints, tableau Scrum ou Kanban, taches, sous-taches,
# anomalies, epopees, commentaires, rapports, plusieurs utilisateurs et roles ;
# pages PSP et unites Pascal, base Btrieve) : dossier JURON (WEB, UNIT) dans JURON.PAK ;
# JURON Administration (dossier Outils reseau) l'installe dans C:\SERVER\JURON (D:
# depuis le CD-ROM), configure le site (WEBSRV /SITE JURON ... /404:/INDEX.PSP, port
# 8082), initialise la base et l'administrateur (WEBSRV /PSPOUT SETUP.PSP)
echo "== JURON (MKPAK : JURON -> JURON.PAK ; OS2PC : APPS/JURADMIN.PAS, JURON Administration)"
"$W/mkpak" "$W/cd/JURON.PAK" "$ROOT/JURON" LOG TEMP BACKUP CONFIG
"$W/os2pc" -Q "$ROOT/APPS/JURADMIN.PAS" "$W/cd/JURADMIN.EXE"
# Web Developer (dossier Developer Kit) : editeur de pages Web dans le genre de
# HomeSite (arbre des dossiers, liste des fichiers, coloration HTML, ASP, PSP,
# PHP, CSS et JavaScript) ; Executer la page appelle WEBSRV /PSPOUT
echo "== Web Developer (OS2PC : APPS/WEBDEV.PAS, editeur de pages Web dans le genre de HomeSite)"
"$W/os2pc" -Q "$ROOT/APPS/WEBDEV.PAS" "$W/cd/WEBDEV.EXE"
# SQL Developer (dossier Developer Kit) : Explorateur d'objets en arbre a gauche,
# editeur SQL colore et grille des resultats a droite, menus d'OS/2 inspires de
# SSMS ; PostgreSQL et MariaDB/MySQL (protocoles integres, TCPIP32), bases SQL
# Server en fichier .MDF par la commande separee SQLCMD.EXE (SQLCMD.PAS, compile
# avec les commandes de la racine ci-dessus), tables en fichiers dBASE, CSV,
# Clarion, Btrieve et MyISAM par son moteur SQL local ; aucune dependance externe
echo "== SQL Developer (OS2PC : APPS/SQLDEV.PAS, PostgreSQL, MariaDB/MySQL, .MDF par SQLCMD, dBASE, CSV, Clarion, Btrieve, MyISAM)"
"$W/os2pc" -Q "$ROOT/APPS/SQLDEV.PAS" "$W/cd/SQLDEV.EXE"
echo "== Virtualisation (OS2PC : APPS/VIRTUAL.PAS, machines de VirtualBox par AMD-V, Intel VT-x ou mode V86, KrnVirt du noyau)"
"$W/os2pc" -Q "$ROOT/APPS/VIRTUAL.PAS" "$W/cd/VIRTUAL.EXE"
# Emulateur PC (dossier Systeme OS2-Zero) : Virtualisation dont le processeur
# (8086, 80386, Pentium Pro) est emule en Pascal (moteur de Pasdows95) au lieu
# d'etre virtualise par KrnVirt : ni AMD-V ni VT-x, machines dans C:\EMULPC
echo "== Emulateur PC (OS2PC : APPS/EMULPC.PAS, processeur 8086/80386 emule en Pascal)"
"$W/os2pc" -Q "$ROOT/APPS/EMULPC.PAS" "$W/cd/EMULPC.EXE"
# North Commander (dossier Systeme OS2-Zero) : gestionnaire de fichiers a deux
# panneaux d'apres NC.PAS du depot NORTONCOMMANDER-0 ; touches de fonction en
# bas, visualiseur ASCII et hexadecimal, editeur, menu utilisateur, NCD
echo "== North Commander (OS2PC : APPS/NC.PAS, d'apres NC.PAS du depot NORTONCOMMANDER-0)"
"$W/os2pc" -Q "$ROOT/APPS/NC.PAS" "$W/cd/NC.EXE"
# Architecture (dossier Systeme OS2-Zero) : un seul source, APPS/ARCHITEC.PAS ;
# schemas techniques d'OS2-Zero dessines par GPI (vue d'ensemble par defaut, puis
# les menus Noyau, DLL, Fichiers (FAT16, HPFS, NTFS), Applications (DOS, OS/2),
# Serveur et Jeux)
echo "== Architecture (OS2PC : APPS/ARCHITEC.PAS, schemas techniques d'OS2-Zero)"
"$W/os2pc" -Q "$ROOT/APPS/ARCHITEC.PAS" "$W/cd/ARCHITEC.EXE"
# UPS (dossier Systeme OS2-Zero) : un seul source, APPS/UPS.PAS ; surveillance
# des onduleurs : UPS USB de la classe HID Power Device (CyberPower, APC, Eaton,
# Tripp Lite... : descripteur de rapport, GET_REPORT et point d'interruption par
# la couche USB generique de GAMEPAD.DLL, genre K_UPS) et UPS serie de COM2 a
# COM4 (Megatec Q1, APC smart) ; jauges, graphique, journal C:\UPS.LOG, reglages
# C:\UPS.INI, arret propre du systeme si la batterie est faible (si coche, compte
# a rebours annulable), mode demonstration (donnees simulees, ainsi nomme)
echo "== UPS (OS2PC : APPS/UPS.PAS, onduleurs USB HID Power Device et serie)"
"$W/os2pc" -Q "$ROOT/APPS/UPS.PAS" "$W/cd/UPS.EXE"
# Temperature et voltage (dossier Configuration du systeme) : un seul source,
# APPS/CAPTEURS.PAS ; temperatures du processeur (Intel : MSR 19Ch, 1B1h et
# TjMax 1A2h si CPUID les annonce ; AMD : PCI 00:18.3 A4h ou SMN 00059800h des
# Zen), puces Super I/O de la carte mere (ITE IT87xx, Winbond, Nuvoton NCT67xx,
# Fintek : temperatures, tensions, ventilateurs), mode demonstration (valeurs
# simulees, ainsi nommees) ; tape dans une invite plein ecran ou une fenetre
# OS/2 (commande CAPTEURS), le rapport est ecrit sur la console sans fenetre
echo "== Temperature et voltage (OS2PC : APPS/CAPTEURS.PAS, capteurs du processeur et de la carte mere)"
"$W/os2pc" -Q "$ROOT/APPS/CAPTEURS.PAS" "$W/cd/CAPTEURS.EXE"
# Gestion de l'alimentation (dossier Configuration du systeme, demande 225) :
# un seul source, APPS/ALIMENT.PAS ; carnet Situation (relevee dans le noyau,
# KrnDiskCtl 40 : secteur ou batterie ACPI, economie d'energie, temps de
# repos, ecran, APM, ACPI), Economie (reglages de POWER ADV:..., extinction de
# l'ecran apres n minutes) et Arret (arret et redemarrage comme SHUTDOWN)
echo "== Gestion de l'alimentation (OS2PC : APPS/ALIMENT.PAS, situation et reglages de l'alimentation)"
"$W/os2pc" -Q "$ROOT/APPS/ALIMENT.PAS" "$W/cd/ALIMENT.EXE"
# Traducteur de langue (dossier Productivite) : ARGOS-TRANSLATE.PAS du depot
# VIE (regles et lexiques de 22 langues) avec un editeur Unicode, la langue
# d'origine et la langue cible, une barre d'outils et la correspondance des
# phrases ; /O:fichier traduit sans fenetre comme la commande d'origine
echo "== Traducteur de langue (OS2PC : APPS/TRANSLAT.PAS, d'apres ARGOS-TRANSLATE.PAS du depot VIE)"
"$W/os2pc" -Q "$ROOT/APPS/TRANSLAT.PAS" "$W/cd/TRANSLAT.EXE"
# Python 3 (dossier Outils IA) : PYTHON3.PAS du depot DEV-COOLS (compilateur
# Python vers bytecode CPython 3.8, machine virtuelle, REPL, bibliotheque
# standard figee). Cible -COS2LX : executable LX d'OS/2 2.x/Warp qui n'importe
# que DOSCALLS.DLL (par ordinal), donc utilisable aussi sur un OS/2 d'origine.
echo "== Python 3 (OS2PC -COS2LX : APPS/PYTHON3.PAS, d'apres PYTHON3.PAS du depot DEV-COOLS)"
"$W/os2pc" -Q -COS2LX "$ROOT/APPS/PYTHON3.PAS" "$W/cd/PYTHON3.EXE"
# Sumy (dossier Outils IA) : SUMY.PAS du depot OCR-0 (resume automatique par
# LexRank, TextRank, LSA, Luhn, Edmundson, KL et SumBasic) devenu une application
# de PM : editeur de texte mis en forme (WYSIWYG) avec un volet du resume
echo "== Sumy (OS2PC : APPS/SUMY.PAS, d'apres SUMY.PAS du depot OCR-0)"
"$W/os2pc" -Q "$ROOT/APPS/SUMY.PAS" "$W/cd/SUMY.EXE"
# Agent conversationnel (dossier Outils IA) : moteur de LLAMA-CLI.PAS du depot
# VIE (modeles GGUF : Llama, Qwen2, Phi-3, Gemma...) dans une fenetre de PM ;
# telechargement des modeles depuis Hugging Face (TCPIP32.DLL et TLS32.DLL)
echo "== Agent conversationnel (OS2PC : APPS/AGENTIA.PAS, d'apres LLAMA-CLI.PAS du depot VIE)"
"$W/os2pc" -Q "$ROOT/APPS/AGENTIA.PAS" "$W/cd/AGENTIA.EXE"
# Dossier Technologie du bureau : Soufflerie (SOUFFLE.PAS du depot AVIONIX,
# simulateur aerodynamique 2D de profils d'aile .PRO) et VCCTL (VCCTL.PAS du
# depot CIMENT-0, laboratoire virtuel d'essais du ciment et du beton : projets
# .VCT) portes sur Presentation Manager (menus et apparence d'OS/2) ; les
# exemples IMAGE/SOUFFLERIE/*.PRO et IMAGE/VCCTL/*.VCT vont sur le CD-ROM
# Exemples des applications : chacun dans le repertoire de son application
# (C:\SOUFFLE, C:\VCCTL, C:\CHAIRGUN, C:\COMSOL, C:\OPENVSP, C:\CEMGEMS,
# C:\MATH), et non plus a la racine du CD ; MAKEISO fait un repertoire du CD de chaque
# sous-repertoire de $W/cd et INSTALL les recopie sur le disque dur. Lancee sans
# fichier, l'application se place dans son repertoire (boite Ouvrir). La copie
# laissee a la racine de $W/cd par une construction precedente est retiree.
Exemples() {
  D="$1"; shift
  mkdir -p "$W/cd/$D"
  for F in "$@"; do rm -f "$W/cd/${F##*/}"; cp "$F" "$W/cd/$D/"; done
}
echo "== Technologie (OS2PC : APPS/SOUFFLE.PAS du depot AVIONIX et APPS/VCCTL.PAS du depot CIMENT-0)"
for B in SOUFFLE VCCTL; do
  "$W/os2pc" -Q "$ROOT/APPS/$B.PAS" "$W/cd/$B.EXE" > "$W/$B.log" 2>&1 || { cat "$W/$B.log"; exit 1; }
  echo "   $B.EXE"
done
Exemples SOUFFLE "$ROOT"/IMAGE/SOUFFLERIE/*.PRO
Exemples VCCTL "$ROOT"/IMAGE/VCCTL/*.VCT
# Exemples de la machine virtuelle Java (JVM.EXE / JAVA.EXE) : DEMOS.JAR
# (Bonjour, Calcul, Collec, Except, Fils, Fenetre : classes compilees par
# JAVAC.PAS) et les sources *.JAV dans C:\JAVADEMO ; JAVA -cp
# C:\JAVADEMO\DEMOS.JAR Bonjour
Exemples JAVADEMO "$ROOT"/IMAGE/JAVADEMO/*
# Dossier Science du bureau : Histoire (HISTORY.PAS), dictionnaire des dates,
# Les bases et Annexes de la section Histoire de gladir.com, recherches,
# graphiques de comparaison et tableaux de progression ; toutes les donnees
# et tous les textes sont des constantes du source (aucun fichier de donnees)
echo "== Histoire (OS2PC : APPS/HISTORY.PAS)"
"$W/os2pc" -Q "$ROOT/APPS/HISTORY.PAS" "$W/cd/HISTORY.EXE" > "$W/HISTORY.log" 2>&1 || { cat "$W/HISTORY.log"; exit 1; }
# Dossier Technologie (suite) : CHAIRGUN (balistique exterieure des carabines a
# air, CHAIRGUN.PAS) et COMSOL (elements finis 2D : thermique et electrostatique,
# mode lot, COMSOL.PAS) du depot BALLISTICS-0, OpenVSP (modeleur d'avions
# parametriques .VSP, maillage, CompGeom, aerodynamique, OPENVSP.PAS) du depot
# AVIONIX et CEMGEMS (thermodynamique de l'hydratation du ciment, solveur de
# Gibbs, recettes .CGM, CEMGEMS.PAS) du depot CIMENT-0, portes sur Presentation
# Manager ; exemples IMAGE/BALLIST (.CHG, .CSM, PARAMS.TXT), IMAGE/OPENVSP
# (338 avions .VSP) et IMAGE/CEMGEMS (.CGM) copies sur le CD-ROM
echo "== Technologie (OS2PC : CHAIRGUN, COMSOL, OPENVSP, CEMGEMS)"
for B in CHAIRGUN COMSOL OPENVSP CEMGEMS; do
  "$W/os2pc" -Q "$ROOT/APPS/$B.PAS" "$W/cd/$B.EXE" > "$W/$B.log" 2>&1 || { cat "$W/$B.log"; exit 1; }
  echo "   $B.EXE"
done
Exemples CHAIRGUN "$ROOT"/IMAGE/BALLIST/*.CHG
Exemples COMSOL "$ROOT"/IMAGE/BALLIST/*.CSM "$ROOT"/IMAGE/BALLIST/PARAMS.TXT
Exemples OPENVSP "$ROOT"/IMAGE/OPENVSP/*.VSP
Exemples CEMGEMS "$ROOT"/IMAGE/CEMGEMS/*.CGM
# Dossier Science (suite) : Math (MATH.PAS), portage de MATHEMATICA.PAS du depot
# MATHIX : carnets de calcul symbolique (analyseur et evaluateur, D, Integrate,
# Solve, Plot, Plot3D, ContourPlot ; carnets .NB, .M, .WL, .MX, .CDF, .WXF...)
# sur Presentation Manager ; exemples IMAGE/MATH (CALCUL.M, ALGEBRE.M, GRAPHES.NB)
echo "== Math (OS2PC : APPS/MATH.PAS, d'apres MATHEMATICA.PAS du depot MATHIX)"
"$W/os2pc" -Q "$ROOT/APPS/MATH.PAS" "$W/cd/MATH.EXE" > "$W/MATH.log" 2>&1 || { cat "$W/MATH.log"; exit 1; }
Exemples MATH "$ROOT"/IMAGE/MATH/*.M "$ROOT"/IMAGE/MATH/*.NB
# Dossier Science (suite) : StormView (STORMVW.PAS), portage de STORMVIEW.PAS
# du depot METEOPOLIS sur Presentation Manager : visionneuse de radar meteo
# (Level II NEXRAD, .SVR, grilles ASCII du Quebec), menus et apparence d'OS/2 ;
# echantillons IMAGE/STORMVW (.SVR, QC_*.ASC, QC_ASC.LST) dans C:\STORMVW
echo "== StormView (OS2PC : APPS/STORMVW.PAS, d'apres STORMVIEW.PAS du depot METEOPOLIS)"
"$W/os2pc" -Q "$ROOT/APPS/STORMVW.PAS" "$W/cd/STORMVW.EXE" > "$W/STORMVW.log" 2>&1 || { cat "$W/STORMVW.log"; exit 1; }
Exemples STORMVW "$ROOT"/IMAGE/STORMVW/*.SVR "$ROOT"/IMAGE/STORMVW/*.ASC "$ROOT"/IMAGE/STORMVW/QC_ASC.LST
# Dossier Systeme OS2-Zero : Cleorium (CLEORIUM.PAS, compile avec les
# programmes de la racine), gestionnaire de mots de passe qui lit et ecrit
# les bases KeePass ; base d'exemple IMAGE/CLEORIUM/EXEMPLE.KDBX (donnees
# fictives, mot de passe demo) dans C:\CLEORIUM (EXEMPLE.KDB en 8.3)
Exemples CLEORIUM "$ROOT"/IMAGE/CLEORIUM/EXEMPLE.KDBX
# Dossier Systeme OS2-Zero : Emulateur NES (NES.PAS, compile avec les
# programmes de la racine, portage du NES.PAS de DEV-COOLS) ; ROM de
# demonstration originale IMAGE/NES/OS2DEMO.NES dans C:\NES
Exemples NES "$ROOT"/IMAGE/NES/*.NES
# Dossier Outils reseau : Zero TeleMate (TM.PAS, compile avec les programmes
# de la racine, demande 214 : communication par modem et Telnet, ZMODEM,
# YMODEM, XMODEM, Kermit, scripts TMScript) ; repertoire de numerotation
# TM.FON et scripts d'exemple .SCR de IMAGE/TM dans C:\TM
Exemples TM "$ROOT"/IMAGE/TM/*.*
# Dossier Systeme OS2-Zero : Emulateur PS1 (PS1.PAS, compile avec les
# programmes de la racine) ; demonstration originale IMAGE/PS1/OS2DEMO.EXE
# et OS2DEMO.ISO (produites par TOOLS/MKPS1DEM.PAS, outil hote Free Pascal :
# fpc -Mtp -O1 -omkps1dem TOOLS/MKPS1DEM.PAS ; mkps1dem IMAGE/PS1) dans C:\PS1
Exemples PS1 "$ROOT"/IMAGE/PS1/OS2DEMO.EXE "$ROOT"/IMAGE/PS1/OS2DEMO.ISO
# Dossier Systeme OS2-Zero : Zero PowerSheller (ZPSHELL.PAS, compile avec les
# programmes de la racine) ; scripts d'essai (ZPSHELL /TEST) et d'exemple
# IMAGE/ZPSHELL/*.PS1 dans C:\ZPSHELL
Exemples ZPSHELL "$ROOT"/IMAGE/ZPSHELL/*.PS1
# Dossier Loisirs : Cadre de Bloc (CADBLOC.PAS) : bibliotheque de pieces
# (.DAT, a plat, index PARTS.LST), couleurs LDCONFIG.LDR et plans de montage
# (.LDR, .MPD) IMAGE/CADBLOC dans C:\CADBLOC
Exemples CADBLOC "$ROOT"/IMAGE/CADBLOC/*
# Dossier Loisirs : Piscine (PISCINE.PAS) : piscines d'exemple (.PSC : hors-terre
# ronde de 24 pieds, creusee rectangulaire 16 x 32 au sel, ovale 15 x 30 au
# brome) IMAGE/PISCINE dans C:\PISCINE ; lancee sans fichier, Piscine s'y place
Exemples PISCINE "$ROOT"/IMAGE/PISCINE/*.PSC
# Dossier Productivite : AutraCAD (AUTRACAD.PAS) : dessins d'exemple (.DWG)
# IMAGE/AUTRACAD dans C:\AUTRACAD ; lance sans fichier, AutraCAD s'y place
Exemples AUTRACAD "$ROOT"/IMAGE/AUTRACAD/*.DWG
# Dossier Science (suite) : Statistiques de temperature (TEMP.PAS), d'apres
# TEMP.PAS et CONVERS.PAS du depot METEOPOLIS : 249 pays (moyennes, minimums
# et maximums mensuels en constantes du source), graphiques en colonnes,
# tableau, comparaison, classement, carte du monde, exportations TXT, CSV, SQL,
# XML et HTML, menu Outils (conversions de temperatures) ; garde les parametres
# de la ligne de commande d'origine (/SQL, /XML, /CONV...)
echo "== Statistiques de temperature (OS2PC : APPS/TEMP.PAS, d'apres le depot METEOPOLIS)"
"$W/os2pc" -Q "$ROOT/APPS/TEMP.PAS" "$W/cd/TEMP.EXE" > "$W/TEMP.log" 2>&1 || { cat "$W/TEMP.log"; exit 1; }
# Dossier Science (suite) : Cartographium, systeme d'information geographique,
# portage de QGIS.PAS (CARTOGRA.PAS, application Presentation Manager : couches,
# carte, table d'attributs, identification, selection, mesure, exportations) et
# de QGIS_PROCESS.PAS (CARTPROC.PAS, moteur de traitement en console : les
# algorithmes des menus Vecteur, Raster et Traitement) du depot GEO-COMMANDER ;
# cartes d'exemple IMAGE/CARTOGRA (projets .QGS et couches GeoJSON .GJS en noms
# 8.3, SOURCES.TXT : origine et licences) dans C:\CARTOGRA
# Demande 65 : les cartes (255 fichiers, 11 Mo) ne sont plus un repertoire du
# CD. MKPAK /Z les emballe dans CARTOGRA.PAK (environ 2,6 Mo, deflate), copie
# seulement sur le CD d'installation (cdinst, plus bas) : INSTALL le deplie dans
# C:\CARTOGRA du disque dur sans recopier l'archive. Le CD en direct n'a plus du
# tout les cartes (Cartographium y demarre sans elles et Projet -> Cartes
# d'exemple dit ou les trouver). Le repertoire CARTOGRA laisse dans $W/cd par
# une construction precedente est retire.
echo "== Cartographium (OS2PC : APPS/CARTOGRA.PAS et APPS/CARTPROC.PAS, d'apres QGIS.PAS et QGIS_PROCESS.PAS du depot GEO-COMMANDER)"
for B in CARTOGRA CARTPROC; do
  "$W/os2pc" -Q "$ROOT/APPS/$B.PAS" "$W/cd/$B.EXE" > "$W/$B.log" 2>&1 || { cat "$W/$B.log"; exit 1; }
  echo "   $B.EXE"
done
rm -rf "$W/cd/CARTOGRA" "$W/cd/CARTOGRA.PAK"
"$W/mkpak" /Z "$W/CARTOGRA.PAK" "$ROOT/IMAGE/CARTOGRA" || exit 1
# Dossier Multimedia : Convertisseur de format video (ANYMP4.PAS), portage sur
# Presentation Manager d'ANYMP4.PAS du depot FFMPEG-0 : onglets Convertisseur,
# Ripper (DVD, Blu-ray), MV (diaporama), Collage et Boite a outils, menus et
# apparence d'OS/2 ; moteurs en Pascal (H.264, HEVC, VP8, VP9, AV1, ProRes,
# DNxHD, MP3, AAC, FLAC, Vorbis, Opus, WMA, AC-3 ; MP4, MKV, WebM, AVI, FLV, TS,
# MXF...). Plus de 4 Mo en memoire : OS2PC lui ajoute une section .reloc et le
# noyau le charge a son adresse physique. Compilation d'environ 30 s ;
# exemples IMAGE/ANYMP4 (IN264.MP4, INVP9.WEB, IN.MP3, IN.BMP) dans C:\ANYMP4
echo "== Convertisseur de format video (OS2PC : APPS/ANYMP4.PAS, d'apres ANYMP4.PAS du depot FFMPEG-0)"
"$W/os2pc" -Q "$ROOT/APPS/ANYMP4.PAS" "$W/cd/ANYMP4.EXE" > "$W/ANYMP4.log" 2>&1 || { cat "$W/ANYMP4.log"; exit 1; }
Exemples ANYMP4 "$ROOT"/IMAGE/ANYMP4/*.*
# Dossier Multimedia : Visionneuse video (VIDPLAY.PAS), lecteur de videos MP4,
# M4V, MOV, 3GP, 3G2, F4V, FLV, AVI, DivX, WMV, ASF et MKV avec le son (MDM.DLL,
# horloge maitresse) ; moteurs repris du Convertisseur (ANYMP4.PAS), fils de
# decodage preemptibles (KrnTaskCtl 37), menus et barre de commande a la
# MMPM/2. Plus de 4 Mo en memoire (section .reloc, comme ANYMP4) ; exemples
# IMAGE/VIDPLAY (MANDEL.MP4, VIE.FLV, MIRE.AVI, DEGRADE.WMV, BARRES.MOV) dans
# C:\VIDPLAY
echo "== Visionneuse video (OS2PC : APPS/VIDPLAY.PAS)"
"$W/os2pc" -Q "$ROOT/APPS/VIDPLAY.PAS" "$W/cd/VIDPLAY.EXE" > "$W/VIDPLAY.log" 2>&1 || { cat "$W/VIDPLAY.log"; exit 1; }
Exemples VIDPLAY "$ROOT"/IMAGE/VIDPLAY/*.*
# Dossier Developer Kit : GW-BASIC (GWBASIC.PAS), interpreteur GW-BASIC porte
# du depot GWBASIC-0 sur Presentation Manager : ecran texte 80/40 colonnes et
# graphiques SCREEN 1, 2, 7, 8, 9 dans une image en memoire, menus OS/2
# (Fichier, Edition, Programme, Options, Aide), boite Ouvrir/Enregistrer,
# SOUND/PLAY par MDM.DLL, SHELL dans une session OS/2 ; exemples IMAGE/GWBASIC
# (.BAS) dans C:\GWBASIC
echo "== GW-BASIC (OS2PC : APPS/GWBASIC.PAS, du depot GWBASIC-0)"
"$W/os2pc" -Q "$ROOT/APPS/GWBASIC.PAS" "$W/cd/GWBASIC.EXE" > "$W/GWBASIC.log" 2>&1 || { cat "$W/GWBASIC.log"; exit 1; }
Exemples GWBASIC "$ROOT"/IMAGE/GWBASIC/*.BAS
# Dossier Developer Kit : QBASIC (APPS/QBASIC.PAS), environnement QBasic sur
# Presentation Manager : editeur plein ecran bleu (menus Fichier, Edition,
# Affichage, Recherche, Execution, Debogage, Options, Aide), interpreteur
# structure (SUB/FUNCTION, SELECT CASE, DO/LOOP, TYPE), SCREEN 12/13 dans une
# image en memoire, options /B /EDITOR /G /H /MBF /NOHI /RUN ; exemples
# IMAGE/QBASIC (.BAS) dans C:\QBASIC
echo "== QBASIC (OS2PC : APPS/QBASIC.PAS)"
"$W/os2pc" -Q "$ROOT/APPS/QBASIC.PAS" "$W/cd/QBASIC.EXE" > "$W/QBASIC.log" 2>&1 || { cat "$W/QBASIC.log"; exit 1; }
Exemples QBASIC "$ROOT"/IMAGE/QBASIC/*.BAS
# Dossier Developer Kit : Zero QuickPascal (QP.PAS de la racine, compile par
# la boucle des commandes), EDI texte a la facon de QuickPascal (plein ecran
# et fenetre OS/2, menus, fenetres d'edition, aide, debogueur) qui compile
# avec OS2PC --quickpascal ; exemples IMAGE/QP (.PAS, dont DESSIN.PAS avec
# MSGraph) dans C:\QP
Exemples QP "$ROOT"/IMAGE/QP/*.PAS
# Dossier Developer Kit : Zero CodeView (CV.PAS de la racine, compile par la
# boucle des commandes), debogueur en mode texte dans l'esprit de CodeView
# (plein ecran ou fenetre OS/2) ; son exemple IMAGE/CV/CVDEMO.PAS est compile
# avec -GD (carte CVDEMO.MAP : symboles des procedures) dans C:\CV, avec son
# source ; CV /TEST s'en sert pour ses essais automatiques
echo "== Zero CodeView : exemple CVDEMO (OS2PC -GD : IMAGE/CV/CVDEMO.PAS)"
mkdir -p "$W/cd/CV"
"$W/os2pc" -Q -GD "$ROOT/IMAGE/CV/CVDEMO.PAS" "$W/cd/CV/CVDEMO.EXE" > "$W/CVDEMO.log" 2>&1 || { cat "$W/CVDEMO.log"; exit 1; }
mv -f "$W/cd/CV/CVDEMO.map" "$W/cd/CV/CVDEMO.MAP"
Exemples CV "$ROOT"/IMAGE/CV/CVDEMO.PAS
# Zero CodeView (demande 148) : second exemple IMAGE/CV/CVEXC.PAS (division
# par zero : arret sur l'exception, correction R EBX 4 puis reprise), lui
# aussi compile avec -GD (carte CVEXC.MAP avec les lignes "LINE n adresse")
echo "== Zero CodeView : exemple CVEXC (OS2PC -GD : IMAGE/CV/CVEXC.PAS)"
"$W/os2pc" -Q -GD "$ROOT/IMAGE/CV/CVEXC.PAS" "$W/cd/CV/CVEXC.EXE" > "$W/CVEXC.log" 2>&1 || { cat "$W/CVEXC.log"; exit 1; }
mv -f "$W/cd/CV/CVEXC.map" "$W/cd/CV/CVEXC.MAP"
Exemples CV "$ROOT"/IMAGE/CV/CVEXC.PAS
# Dossier Developer Kit : MASM (MASM.PAS de la racine, compile par la boucle
# des commandes), macro assembleur 8086 compatible MASM 5.x porte du depot
# DEV-COOLS ; MASM /EXE ecrit un executable MS-DOS lance par la machine
# virtuelle DOS ; exemples IMAGE/MASM (.ASM) dans C:\MASM
Exemples MASM "$ROOT"/IMAGE/MASM/*.ASM
# Dossier Developer Kit : HC et RC (HC.PAS et RC.PAS de la racine, compiles par
# la boucle des commandes), portes du depot DEV-COOLS. HC : compilateur d'aide
# WinHelp (.HPJ + .RTF -> .HLP) ; exemples IMAGE/HC dans C:\HC. RC : compilateur
# de ressources d'OS/2 (.RES de Presentation Manager, liaison dans un .EXE) et de
# Windows (.RES 16 et 32 bits) ; exemples IMAGE/RC dans C:\RC. RCDEMO.EXE est
# compile par OS2PC puis ses ressources (RCDEMO.RC : icone, menu, touches,
# dialogue, chaines) sont compilees et liees par RC lui-meme, construit pour
# l'hote par Free Pascal (fpc -Mtp RC.PAS) : RC RCDEMO.RC RCDEMO.EXE
# Demande 277 : IMAGE/HC compte aussi CMDINDEX.HPJ et CMDINDEX.RTF (index
# |KWBTREE de 286 mots-cles sur plusieurs pages) et AIDE95.HPJ et AIDE95.RTF
# (projet WinHelp 4, [CONTENTS] -> AIDE95.CNT) ; les .HLP et .CNT ne sont pas
# livres : HC les produit (HC CMDINDEX.HPJ, HC AIDE95.HPJ)
Exemples HC "$ROOT"/IMAGE/HC/*.*
Exemples RC "$ROOT"/IMAGE/RC/*.*
"$FPC" -Mtp -O1 -FU"$W/obj" -o"$W/rc" "$ROOT/RC.PAS" > "$W/rc.log" 2>&1 || { cat "$W/rc.log"; exit 1; }
"$W/os2pc" -Q "$ROOT/IMAGE/RC/RCDEMO.PAS" "$W/cd/RC/RCDEMO.EXE" > "$W/RCDEMO.log" 2>&1 || { cat "$W/RCDEMO.log"; exit 1; }
(cd "$W/cd/RC" && "$W/rc" RCDEMO.RC RCDEMO.EXE > "$W/RCDEMO-RC.log" 2>&1) || { cat "$W/RCDEMO-RC.log"; exit 1; }
echo "   RC\RCDEMO.EXE (ressources liees par RC)"
# LXDEMO.EXE (demande 276) : executable LX d'OS/2 compile par OS2PC -COS2LX,
# dont RC lie les ressources (LXDEMO.RC : ASSOCTABLE, macros a parametres,
# #if/#ifdef, BITMAP d'un BMP de Windows et FONT d'une police .FNT de Windows
# converties au format d'OS/2, menu, touches, dialogue, chaines) dans un objet
# de ressources du LX : RC LXDEMO.RC LXDEMO.EXE
"$W/os2pc" -Q -COS2LX "$ROOT/IMAGE/RC/LXDEMO.PAS" "$W/cd/RC/LXDEMO.EXE" > "$W/LXDEMO.log" 2>&1 || { cat "$W/LXDEMO.log"; exit 1; }
(cd "$W/cd/RC" && "$W/rc" LXDEMO.RC LXDEMO.EXE > "$W/LXDEMO-RC.log" 2>&1) || { cat "$W/LXDEMO-RC.log"; exit 1; }
echo "   RC\LXDEMO.EXE (programme LX, ressources liees par RC)"
# Dossier Developer Kit : assembleurs de DEV-COOLS a la racine (compiles par la
# boucle des commandes) : ML (80386, MASM 6, executable PE32), ASM68 (68000),
# ASM8080, ASMZ80, ASM6502, ASMZ8000, OS9ASM (6809, ancien ASM.PAS), ASM430
# (MSP430), ASM89 (8089), ASMPCODE (p-code UCSD) et ASMARM (ARM et Thumb,
# nouveau) ; exemples de chaque processeur IMAGE/ASMDEV dans C:\ASMDEV, ouverts
# par Assembler Developer (APPS/ASMDEV.PAS)
Exemples ASMDEV "$ROOT"/IMAGE/ASMDEV/*
# Dossier Developer Kit : Assembler Developer (APPS/ASMDEV.PAS), EDI des onze
# assembleurs ci-dessus : fenetres multiples (MDI), menus OS/2, coloration
# propre a chaque processeur ; le processeur se choisit dans le menu
# Assembleur (aussi ligne "; ASMDEV: xxx", contenu ou extension). F9 lance
# l'assembleur en asynchrone (erreurs dans la fenetre Messages), Ctrl+F9
# execute le programme dans un simulateur integre (Z80/8080, 6502, 68000,
# ARM, MSP430, 6809 OS-9, Z8000, p-code, 8089 ; pas a pas, points d'arret),
# ou dans une session OS/2 pour le 80386 (ML) ; un programme 68000 peut aussi
# partir dans l'emulateur Atari ST (.PRG). Exemples : C:\ASMDEV
echo "== Assembler Developer (OS2PC : APPS/ASMDEV.PAS, EDI des assembleurs de DEV-COOLS)"
"$W/os2pc" -Q "$ROOT/APPS/ASMDEV.PAS" "$W/cd/ASMDEV.EXE" > "$W/ASMDEV.log" 2>&1 || { cat "$W/ASMDEV.log"; exit 1; }
# Dossier Developer Kit : Pascal/4 (PASCAL4.PAS de la racine, compile par la
# boucle des commandes), compilateur Pascal/4 : Pascal etendu des apports de
# gestion d'ABAP/4 (tables internes, SQL integre pour SQLite, PostgreSQL,
# MariaDB, SQL Server, Oracle par ORDS et ODBC, DOMAIN, rapports, ecrans,
# PARAMETERS, TRANSACTION, RFC...) ; il traduit le programme .P4 en Pascal et
# le fait compiler par OS2PC.EXE ; exemples IMAGE/PASCAL4 (.P4, ODBC.INI) dans
# C:\PASCAL4
Exemples PASCAL4 "$ROOT"/IMAGE/PASCAL4/*.P4 "$ROOT"/IMAGE/PASCAL4/ODBC.INI
# Dossier Developer Kit : Pascal/4 Developer (P4DEV.PAS), EDI du langage
# Pascal/4 a la facon de Pascal Developer (menus OS/2, fenetres multiples,
# coloration) : il lance le compilateur externe PASCAL4.EXE (option /PRG pour
# la boite de progression), importe un programme ABAP/4 et le transforme en
# Pascal/4 (convertisseur integre), modeles de programmes, concepteur
# d'ecrans et de formulaires (SCREEN, FORM) ; exemple ABAP/4 ZVENTES.ABP
# dans C:\PASCAL4
echo "== Pascal/4 Developer (OS2PC : APPS/P4DEV.PAS, EDI de PASCAL4.EXE)"
"$W/os2pc" -Q "$ROOT/APPS/P4DEV.PAS" "$W/cd/P4DEV.EXE" > "$W/P4DEV.log" 2>&1 || { cat "$W/P4DEV.log"; exit 1; }
Exemples PASCAL4 "$ROOT"/IMAGE/PASCAL4/*.ABP
# Dossier Developer Kit : Zero C# (CSC.PAS de la racine, compile par la boucle
# des commandes), compilateur compatible C# ecrit en un seul fichier : il
# produit lui-meme des executables LX pour OS/2 (cible par defaut), PE pour
# Windows et MZ pour DOS 8086, sans outil externe, avec ses bibliotheques
# integrees. Zero C# Developer (APPS/CSDEV.PAS) est son EDI : fenetres
# multiples, coloration C#, menus OS/2 ; il ne lance que CSC.EXE (en
# asynchrone, progression par memoire partagee \SHAREMEM\ZCSC.PRG)
echo "== Zero C# Developer (OS2PC : APPS/CSDEV.PAS, EDI de CSC.EXE)"
"$W/os2pc" -Q "$ROOT/APPS/CSDEV.PAS" "$W/cd/CSDEV.EXE" > "$W/CSDEV.log" 2>&1 || { cat "$W/CSDEV.log"; exit 1; }
# Dossier Developer Kit : Zero Node.js (NODE.PAS, NPM.PAS et NPX.PAS de la
# racine, compiles par la boucle des commandes) : moteur JavaScript et
# environnement compatibles Node.js, gestionnaire de paquets compatible npm
# (registre registry.npmjs.org en HTTPS), executeur de paquets compatible npx.
# Zero Node.js Developer (APPS/NODEDEV.PAS) est leur EDI : fenetres
# multiples, coloration JavaScript, menus OS/2 ; il lance NODE.EXE, NPM.EXE
# et NPX.EXE dans un pseudo-terminal du noyau (sans geler le bureau).
# Exemples IMAGE/NODEJS (.JS) dans C:\NODEJS
echo "== Zero Node.js Developer (OS2PC : APPS/NODEDEV.PAS, EDI de NODE, NPM et NPX)"
"$W/os2pc" -Q "$ROOT/APPS/NODEDEV.PAS" "$W/cd/NODEDEV.EXE" > "$W/NODEDEV.log" 2>&1 || { cat "$W/NODEDEV.log"; exit 1; }
Exemples NODEJS "$ROOT"/IMAGE/NODEJS/*.JS
# Perl Developer (APPS/PERLDEV.PAS, dossier Developer Kit, demande 220) :
# EDI multifenetre de Perl, menus OS/2, coloration Perl (variables, POD,
# here-docs, expressions regulieres) ; il lance PERL.EXE (perl -c, perl -w,
# perl -e, perl fichier arguments) dans un pseudo-terminal du noyau, par
# CMD.EXE /C pour lire le code de sortie, et CPAN.EXE dans une fenetre OS/2
# (commandes CPAN grisees sans CPAN.EXE) ; Fichier, Exemples ouvre C:\PERL
echo "== Perl Developer (OS2PC : APPS/PERLDEV.PAS, EDI de PERL.EXE et CPAN.EXE)"
"$W/os2pc" -Q "$ROOT/APPS/PERLDEV.PAS" "$W/cd/PERLDEV.EXE" > "$W/PERLDEV.log" 2>&1 || { cat "$W/PERLDEV.log"; exit 1; }
# PHP Developer (APPS/PHPDEV.PAS, dossier Developer Kit, demande 251) : EDI
# multifenetre (MDI) de PHP, menus OS/2, coloration PHP (variables, chaines,
# heredoc, <?php ?>), HTML, gabarits Smarty (.tpl) et Twig (.twig) ; il
# execute les scripts par le PHP du Serveur Web (WEBSRV /PSP fichier
# requete) dans un pseudo-terminal du noyau, et Ctrl+F5 montre le resultat
# HTML (WEBSRV /PSPOUT) ; exemples IMAGE/PHP dans C:\PHP (Fichier, Exemples)
echo "== PHP Developer (OS2PC : APPS/PHPDEV.PAS, EDI de PHP, Smarty et Twig)"
"$W/os2pc" -Q "$ROOT/APPS/PHPDEV.PAS" "$W/cd/PHPDEV.EXE" > "$W/PHPDEV.log" 2>&1 || { cat "$W/PHPDEV.log"; exit 1; }
Exemples PHP "$ROOT"/IMAGE/PHP/*
# Python Developer (APPS/PYDEV.PAS, dossier Developer Kit, demande 226) :
# EDI multifenetre (MDI) de PYTHON3.EXE, menus OS/2, coloration Python
# (f-strings, chaines triples, decorateurs), retrait automatique ; il lance
# PYTHON3.EXE dans un pseudo-terminal du noyau (Sortie avec zone Entree
# pour input(), tracebacks cliquables) et une console Python (python -i) ;
# explorateur de dossier, ZeroConda dans le menu Outils.
# Exemples IMAGE/PYTHON (.PY) dans C:\PYTHON
echo "== Python Developer (OS2PC : APPS/PYDEV.PAS, EDI de PYTHON3.EXE)"
"$W/os2pc" -Q "$ROOT/APPS/PYDEV.PAS" "$W/cd/PYDEV.EXE" > "$W/PYDEV.log" 2>&1 || { cat "$W/PYDEV.log"; exit 1; }
Exemples PYTHON "$ROOT"/IMAGE/PYTHON/*.PY
# Zero Perl (PERL.PAS, racine, demande 219) : interprete Perl 5 en Pascal
# (options -e -n -p -l -a -F -i -c -w -M...), modules en Perl pur dans
# C:\PERL\LIB et C:\PERL\SITE\LIB, une soixantaine de modules integres ;
# Zero CPAN (CPAN.PAS, racine) : clone de cpan(1), index 02packages en
# HTTPS (TLS32.DLL), inflate et tar en Pascal, tests t/*.t par PERL.EXE,
# refus des modules XS, depot integre zero: hors ligne. Tous deux compiles
# avec les commandes. Exemples IMAGE/PERL (.PL) dans C:\PERL (Perl
# Developer : Fichier, Exemples)
Exemples PERL "$ROOT"/IMAGE/PERL/*.PL
# Grep pour OS2Zero (APPS/ZGREP.PAS, dossier Systeme OS2-Zero) : recherche
# de texte ou d'expressions regulieres dans les fichiers d'un dossier, dans
# l'esprit de grepWin, avec remplacement ; l'Explorateur OS2-Zero l'ouvre sur
# un dossier par son menu contextuel.
echo "== Grep pour OS2Zero (OS2PC : APPS/ZGREP.PAS)"
"$W/os2pc" -Q "$ROOT/APPS/ZGREP.PAS" "$W/cd/ZGREP.EXE" > "$W/ZGREP.log" 2>&1 || { cat "$W/ZGREP.log"; exit 1; }

# Editeur Hex (APPS/HEXEDIT.PAS, dossier Systeme OS2-Zero) : un fichier en
# hexadecimal et en texte, barre de defilement, recherche de texte ou
# d'octets, modification en mode edition ; ouvert aussi par le menu
# contextuel d'un fichier dans l'Explorateur OS2-Zero
echo "== Editeur Hex (OS2PC : APPS/HEXEDIT.PAS)"
"$W/os2pc" -Q "$ROOT/APPS/HEXEDIT.PAS" "$W/cd/HEXEDIT.EXE" > "$W/HEXEDIT.log" 2>&1 || { cat "$W/HEXEDIT.log"; exit 1; }

# Archive compresse (APPS/ARCHIVE.PAS, dossier Systeme OS2-Zero) : gestionnaire
# d'archives dans l'esprit de 7-Zip et WinZip, a l'apparence d'OS/2 : parcourir
# les disques et les archives comme des dossiers, ajouter, extraire, tester,
# copier, deplacer, supprimer ; formats ZIP, ARJ, LZH, ARC, ZOO, GZIP, TAR,
# TAR.GZ, BZIP2, XZ, COMPRESS (.Z), PAK et CPIO ; l'Explorateur OS2-Zero le
# lance par le menu contextuel d'une archive (Visualiser, Decompresser ici,
# Decompresser..., Tester) et de toute selection (Ajouter a l'archive...).
# ARCHIVE /TEST fait l'essai de tous les formats (sortie sur COM1).
echo "== Archive compresse (OS2PC : APPS/ARCHIVE.PAS)"
"$W/os2pc" -Q "$ROOT/APPS/ARCHIVE.PAS" "$W/cd/ARCHIVE.EXE" > "$W/ARCHIVE.log" 2>&1 || { cat "$W/ARCHIVE.log"; exit 1; }
# exemples de Zero C# IMAGE/CSHARP (.CS) dans C:\CSHARP (BONJOUR, fonctions
# hors des classes, LINQ, iterateurs, fichiers, jeu de devinette, Mandelbrot...)
Exemples CSHARP "$ROOT"/IMAGE/CSHARP/*.CS
# demande 326 : C:\SQLDATA, base de demonstration du site ASP.NET boso pour le
# SqlClient de Zero C# (moteur SQLCMD) : BOSODB.CMD cree <depot boso>\Sources\
# App_Data\boso.mdf (Script\boso.sql de boso puis BOSODEMO.SQL) et ecrit l'alias
# mssql.gladir.com/boso dans SQLALIAS.INI (SQLCMD --alias)
Exemples SQLDATA "$ROOT"/IMAGE/SQLDATA/BOSODB.CMD "$ROOT"/IMAGE/SQLDATA/BOSODEMO.SQL
# Dossier Developer Kit : ADAC (ADAC.PAS de la racine, compile par la boucle
# des commandes), compilateur Ada ecrit en un seul fichier, d'apres ADA86 et
# ADACW32 du depot DEV-COOLS : il produit lui-meme des executables LX pour
# OS/2 (cible par defaut), PE pour Windows et MZ pour DOS, avec la bibliotheque
# standard d'Ada integree. Ada Developer (APPS/ADADEV.PAS) est son EDI :
# fenetres multiples (MDI), coloration Ada 2012, menus OS/2 ; il ne lance que
# ADAC.EXE (en asynchrone, progression par memoire partagee \SHAREMEM\ZADAC.PRG).
# Exemples IMAGE/ADA (.ADB, .ADS) dans C:\ADA
echo "== Ada Developer (OS2PC : APPS/ADADEV.PAS, EDI de ADAC.EXE)"
"$W/os2pc" -Q "$ROOT/APPS/ADADEV.PAS" "$W/cd/ADADEV.EXE" > "$W/ADADEV.log" 2>&1 || { cat "$W/ADADEV.log"; exit 1; }
Exemples ADA "$ROOT"/IMAGE/ADA/*.AD?
# Dossier Developer Kit : MODULA2C (MODULA2C.PAS de la racine, compile par la
# boucle des commandes), compilateur Modula-2 (PIM3/PIM4 et apports d'ISO) en un
# seul fichier, d'apres les compilateurs Modula-2 du depot DEV-COOLS : il ecrit
# lui-meme des executables LX pour OS/2 (cible par defaut), PE pour Windows et
# MZ pour DOS, bibliotheques PIM et ISO integrees. Modula-2 Developer
# (APPS/M2DEV.PAS) est son EDI : fenetres multiples (MDI), coloration Modula-2,
# menus OS/2 ; il ne lance que MODULA2C.EXE (en asynchrone, progression par
# memoire partagee \SHAREMEM\ZM2C.PRG). Exemples IMAGE/MODULA2 (.MOD, .DEF)
# dans C:\MODULA2
echo "== Modula-2 Developer (OS2PC : APPS/M2DEV.PAS, EDI de MODULA2C.EXE)"
"$W/os2pc" -Q "$ROOT/APPS/M2DEV.PAS" "$W/cd/M2DEV.EXE" > "$W/M2DEV.log" 2>&1 || { cat "$W/M2DEV.log"; exit 1; }
Exemples MODULA2 "$ROOT"/IMAGE/MODULA2/*.MOD "$ROOT"/IMAGE/MODULA2/*.DEF
# Dossier Developer Kit : OBERONC (OBERONC.PAS de la racine, compile par la
# boucle des commandes), compilateur Oberon (Oberon, Oberon-2 et Oberon-07) en
# un seul fichier, d'apres les compilateurs Oberon du depot DEV-COOLS (OBERCW32,
# OBERON86, OBERON2C) : il ecrit lui-meme des executables LX pour OS/2 (cible
# par defaut), PE pour Windows et MZ pour DOS ; modules Oakwood (Out, In, Files,
# Math, Strings...) et de DEV-COOLS integres. Oberon Developer (APPS/OBERDEV.PAS)
# est son EDI : fenetres multiples (MDI), coloration Oberon, menus OS/2 ; il ne
# lance que OBERONC.EXE (en asynchrone, progression par memoire partagee
# \SHAREMEM\ZOBC.PRG). Exemples IMAGE/OBERON (.OBN) dans C:\OBERON
echo "== Oberon Developer (OS2PC : APPS/OBERDEV.PAS, EDI d'OBERONC.EXE)"
"$W/os2pc" -Q "$ROOT/APPS/OBERDEV.PAS" "$W/cd/OBERDEV.EXE" > "$W/OBERDEV.log" 2>&1 || { cat "$W/OBERDEV.log"; exit 1; }
Exemples OBERON "$ROOT"/IMAGE/OBERON/*.OBN
# Dossier Developer Kit : F77C (F77C.PAS de la racine, compile par la boucle
# des *.PAS), compilateur Fortran 77 d'apres F77C86 et F77CW32 du depot
# DEV-COOLS : il ecrit lui-meme des executables LX pour OS/2 (cible par
# defaut), PE pour Windows et MZ pour MS-DOS, avec la bibliotheque de
# Fortran 77 integree (E/S formatees, fichiers sequentiels et directs,
# intrinseques). Fortran 77 Developer (APPS/F77DEV.PAS) est son EDI MDI
# (colonnes du format fixe, coloration, etiquettes) : il ne lance que F77C.EXE
# (en asynchrone, progression par \SHAREMEM\ZF77C.PRG). Exemples IMAGE/F77
# (.F) dans C:\F77
echo "== Fortran 77 Developer (OS2PC : APPS/F77DEV.PAS, EDI de F77C.EXE)"
"$W/os2pc" -Q "$ROOT/APPS/F77DEV.PAS" "$W/cd/F77DEV.EXE" > "$W/F77DEV.log" 2>&1 || { cat "$W/F77DEV.log"; exit 1; }
Exemples F77 "$ROOT"/IMAGE/F77/*.F
# Dossier Developer Kit : COBOLC (COBOLC.PAS de la racine, compile par la
# boucle des *.PAS), compilateur COBOL (COBOL-85 et une bonne part de COBOL
# 2002) d'apres les compilateurs COBOL du depot DEV-COOLS : le COBOL est
# traduit en un module intermediaire compile par l'arriere de MODULA2C, avec
# la bibliotheque COBLIB integree (decimal exact, fichiers sequentiels,
# relatifs et indexes, SORT, 92 fonctions) ; executables LX pour OS/2 (cible
# par defaut), PE pour Windows et MZ pour MS-DOS. Cobol Developer
# (APPS/COBOLDEV.PAS) est son EDI MDI (regle des colonnes, plan, livres de
# copie) : il ne lance que COBOLC.EXE (en asynchrone, progression par
# \SHAREMEM\ZCOBC.PRG). Exemples IMAGE/COBOL (.CBL et .CPY) dans C:\COBOL
echo "== Cobol Developer (OS2PC : APPS/COBOLDEV.PAS, EDI de COBOLC.EXE)"
"$W/os2pc" -Q "$ROOT/APPS/COBOLDEV.PAS" "$W/cd/COBOLDEV.EXE" > "$W/COBOLDEV.log" 2>&1 || { cat "$W/COBOLDEV.log"; exit 1; }
Exemples COBOL "$ROOT"/IMAGE/COBOL/*
# Dossier Developer Kit : exemples de Pascal Developer (PASDEV.PAS de la racine,
# EDI d'OS2PC) : 60 programmes Pascal commentes (IMAGE/PASCAL, 01BONJOU.PAS a
# 60ANDROI.PAS : bases du langage, algorithmes, fichiers, unites Dos, Crt,
# Strings, Graph et SANE, API d'OS/2 et Presentation Manager) dans C:\PASCAL ;
# Fichier -> Exemples (ou Aide -> Exemples de programmes) les liste avec leur
# description (premiere ligne du commentaire d'en-tete). Chacun se compile par
# OS2PC et s'execute dans OS2-Zero.
Exemples PASCAL "$ROOT"/IMAGE/PASCAL/*.PAS
# (demande 238) 56LINUX.PAS et 57LNXCRT.PAS : programmes pour Linux, a compiler
# par OS2PC -CLINUX32 ou -CLINUX64 (ELF i386 ou x86-64 statique, sans extension ;
# dans OS2-Zero, le noyau le fait executer par ELFRUN) ; Boreal Pascal et Zero
# Turbo Pascal : Compiler, Cible, Linux 32 bits ou Linux 64 bits.
# (demande 242) 58MACOS.PAS : programme pour macOS, a compiler par OS2PC
# -CMACOS64 (Mach-O 64 bits x86-64 en mode console, sans extension ; dans
# OS2-Zero, MACHORUN.EXE l'execute) ; Boreal Pascal, Zero Turbo Pascal et
# Pascal Developer : Compiler, Cible, macOS 64 bits.
# (demande 253) 59MACARM.PAS : programme pour macOS ARM, a compiler par OS2PC
# -CMACOSARM64 (Mach-O 64 bits arm64 signe ad hoc, sans extension ; dans
# OS2-Zero, MACHORUN.EXE l'execute) ; Boreal Pascal, Zero Turbo Pascal et
# Pascal Developer : Compiler, Cible, macOS 64 bits ARM.
# (demandes 259 et 264) 60ANDROI.PAS : programme pour Android ARM64, a compiler
# par OS2PC -CANDROID64 (ELF64 aarch64 statique et PIE, sans extension ; sur le
# telephone : adb push, adb shell ; dans OS2-Zero, le noyau le fait executer par
# MACHORUN.EXE) ; Boreal Pascal, Zero Turbo Pascal et Pascal Developer :
# Compiler, Cible, Android ARM64.
# Dossier Developer Kit : CPPC (CPPC.PAS de la racine, compile par la boucle
# des *.PAS), compilateur C++ d'apres les compilateurs C++ du depot DEV-COOLS,
# avec la bibliotheque de base du C++ integree ; il ecrit lui-meme des
# executables LX pour OS/2 (cible par defaut), PE pour Windows et MZ pour
# MS-DOS. C++ Developer (APPS/CPPDEV.PAS) est son EDI MDI (coloration, classes,
# en-tetes, projets .CPJ) : il ne lance que CPPC.EXE (en asynchrone,
# progression par \SHAREMEM\ZCPPC.PRG). Exemples IMAGE/CPP dans C:\CPP
# Demande 254 : CPPC /T:MACOSARM64 (Mach-O arm64 signe ad hoc pour les Mac a
# processeur Apple ; code 80386 traduit en AArch64) ; C++ Developer : Projet,
# Cible, macOS 64 bits ARM.
# Demande 263 : CPPC /T:ANDROID64 (ELF64 aarch64 PIE statique pour Android 5.0
# et plus, code AArch64 de /T:MACOSARM64, appels systeme de Linux aarch64) ;
# demande 262 : C++ Developer, Projet, Cible, Android ARM64 (Cible=ANDROID64).
echo "== C++ Developer (OS2PC : APPS/CPPDEV.PAS, EDI de CPPC.EXE)"
"$W/os2pc" -Q "$ROOT/APPS/CPPDEV.PAS" "$W/cd/CPPDEV.EXE" > "$W/CPPDEV.log" 2>&1 || { cat "$W/CPPDEV.log"; exit 1; }
Exemples CPP "$ROOT"/IMAGE/CPP/*
# Dossier Developer Kit : Zero Turbo C++ (TC.PAS de la racine, compile par la
# boucle des *.PAS ; demande 228), EDI en mode texte a la facon de Turbo C++
# 3.0 qui compile avec CPPC.EXE --turbocpp (mots reserves et extensions de
# Turbo C++ : pseudo-registres, asm, interrupt, conio.h, dos.h ; cibles DOS,
# Windows et OS/2) et debogue par TD.EXE ; exemples IMAGE/TCPP (BONJOUR.CPP,
# REGISTRE.CPP, HORLOGE.CPP, COULEURS.CPP, CIBLE.CPP, projet DEMO.PRJ) dans
# C:\TCPP ; demande 237 : cibles Linux 32 et 64 bits (CPPC /T:LINUX32 et
# /T:LINUX64, programmes ELF lances par ELFRUN.EXE), exemples LINUX.CPP et
# LINUXARG.CPP ; demande 241 : cible macOS 64 bits (CPPC /T:MACOS64,
# executable Mach-O x86-64 en console, lance par MACHORUN.EXE), exemple
# MACOS.CPP ; demande 254 : cible macOS 64 bits ARM (CPPC /T:MACOSARM64,
# executable Mach-O arm64 signe ad hoc, code 80386 traduit en AArch64 par
# CPPC, lance lui aussi par MACHORUN.EXE), exemple MACARM.CPP ; demande 262 :
# cible Android ARM64 (CPPC /T:ANDROID64, demande 263 : ELF aarch64 PIE
# statique ; Ctrl+F9 le lance par MACHORUN.EXE, qui execute aussi les ELF
# aarch64 statiques), exemple ANDROID.CPP
Exemples TCPP "$ROOT"/IMAGE/TCPP/*
# Dossier Developer Kit : RUSTC (RUSTC.PAS de la racine, compile par la boucle
# des *.PAS), compilateur Rust (edition 2021 : proprietaire et emprunts,
# traits, generiques, enum et match, iterateurs, Vec, String, HashMap,
# Option et Result, modules) d'apres les compilateurs Rust du depot
# DEV-COOLS, avec la bibliotheque std de base integree ; il ecrit lui-meme
# des executables LX pour OS/2 (cible par defaut), PE pour Windows et MZ
# pour MS-DOS. Rust Developer (APPS/RUSTDEV.PAS) est son EDI MDI
# (coloration, structure, aller a la definition, projets Cargo.toml et
# .RSP) : il ne lance que RUSTC.EXE (en asynchrone, progression par
# \SHAREMEM\ZRUSTC.PRG). Exemples IMAGE/RUST (.RS en UTF-8) dans C:\RUST
echo "== Rust Developer (OS2PC : APPS/RUSTDEV.PAS, EDI de RUSTC.EXE)"
"$W/os2pc" -Q "$ROOT/APPS/RUSTDEV.PAS" "$W/cd/RUSTDEV.EXE" > "$W/RUSTDEV.log" 2>&1 || { cat "$W/RUSTDEV.log"; exit 1; }
Exemples RUST "$ROOT"/IMAGE/RUST/*
# Dossier Developer Kit : TSC (TSC.PAS de la racine, compile par la boucle des
# *.PAS), compilateur TypeScript "Zero TypeScript" compatible tsc 5.9 (tsc
# programme.ts, --target, --outDir, --noEmit, --noCheck, --watch, --init,
# --declaration, --sourceMap, --version, tsconfig.json) : il produit le
# JavaScript (ES3 a ESNext, CommonJS ou modules ES) et, avec --platform
# os2|win|dos, traduit le programme en code natif (executables LX, PE console
# ou MZ ecrits par lui-meme, sans moteur JavaScript). TypeScript Developer
# (APPS/TSDEV.PAS) est son EDI MDI (coloration TypeScript, cible et options de
# compilation, messages de tsc cliquables, compiler et executer) : il lance
# TSC.EXE, NODE.EXE et NPM.EXE dans un pseudo-terminal, sans geler le bureau.
# Exemples IMAGE/TS (.TS et TSCONFIG.JSON) dans C:\TS
echo "== TypeScript Developer (OS2PC : APPS/TSDEV.PAS, EDI de TSC.EXE)"
"$W/os2pc" -Q "$ROOT/APPS/TSDEV.PAS" "$W/cd/TSDEV.EXE" > "$W/TSDEV.log" 2>&1 || { cat "$W/TSDEV.log"; exit 1; }
Exemples TS "$ROOT"/IMAGE/TS/*
# Dossier Developer Kit : JAVAC (JAVAC.PAS de la racine, compile par la boucle
# des *.PAS ; demande 406), compilateur Java en un seul fichier, portage de
# JAVAC.PAS (Java -> .class) du depot DEV-COOLS, avec les cibles natives de
# JAVACW32.PAS et JAVAC86.PAS : par defaut des fichiers .class comme le javac
# du JDK ; avec /T:OS2, /T:WIN ou /T:DOS, il traduit le bytecode en code
# 80386 et ecrit lui-meme un executable LX (DOSCALLS par ordinal), PE
# (KERNEL32) ou MZ, avec une petite bibliotheque Java integree (java.lang,
# java.util, java.util.function, console). Exemples IMAGE/JAVA (.JAV) dans
# C:\JAVA
Exemples JAVA "$ROOT"/IMAGE/JAVA/*.JAV

# Dossier Developer Kit : PL1C (PL1C.PAS de la racine, compile par la boucle
# des *.PAS ; demande 270), compilateur PL/I (PL/1) en un seul fichier,
# d'apres les compilateurs PL/I du depot DEV-COOLS (PLI86, PL1CW32) : le PL/I
# (DECLARE, structures, PICTURE, PUT/GET LIST et EDIT, fichiers STREAM et
# RECORD, ON-units, BASED, %INCLUDE...) est traduit en un module intermediaire
# compile par l'arriere de MODULA2C, avec la bibliotheque PL1LIB integree ; il
# ecrit lui-meme des executables LX pour OS/2 (cible par defaut), PE pour
# Windows et MZ pour MS-DOS. PL/1 Developer (APPS/PL1DEV.PAS ; demande 271)
# est son EDI MDI (coloration PL/I, retrait automatique, procedures du
# fichier, aller a la definition, %INCLUDE, projets .PLP) : il ne lance que
# PL1C.EXE (en asynchrone, progression par \SHAREMEM\ZPL1C.PRG). Exemples
# IMAGE/PL1 (.PLI et CONST.INC) dans C:\PL1
echo "== PL/1 Developer (OS2PC : APPS/PL1DEV.PAS, EDI de PL1C.EXE)"
"$W/os2pc" -Q "$ROOT/APPS/PL1DEV.PAS" "$W/cd/PL1DEV.EXE" > "$W/PL1DEV.log" 2>&1 || { cat "$W/PL1DEV.log"; exit 1; }
Exemples PL1 "$ROOT"/IMAGE/PL1/*

# Commande JOVIALC (JOVIALC.PAS de la racine, compilee par la boucle des
# *.PAS ; demande 386) : compilateur Jovial 73 (MIL-STD-1589C) en un seul
# fichier, d'apres les compilateurs Jovial du depot DEV-COOLS (JOVIAL86.PAS
# vers le 8086 et JOVCW32.PAS vers Win32) : ITEM (S, U, F, A, B, C, STATUS,
# P), TABLE, BLOCK, TYPE, CONSTANT, DEFINE, procedures et fonctions, IF,
# CASE, WHILE, FOR, GOTO, COMPOOL, OUTPUT/INPUT, dialecte MODULE de
# DEV-COOLS ; il traduit le Jovial en un module intermediaire compile par
# l'arriere de MODULA2C (bibliotheque JOVLIB integree) et ecrit lui-meme des
# executables LX pour OS/2 (cible par defaut), PE pour Windows et MZ pour
# MS-DOS. Exemples IMAGE/JOVIAL (.JOV et le COMPOOL NAVCONST.CPL) dans
# C:\JOVIAL
Exemples JOVIAL "$ROOT"/IMAGE/JOVIAL/*

# Jovial Developer (APPS/JOVDEV.PAS ; demande 404) : EDI MDI de JOVIALC,
# tire de PL/1 Developer (coloration du Jovial 73 : mots reserves, lettres
# de type S U F A B C P, commentaires " " et % %, texte des DEFINE,
# directives !COMPOOL ; retrait automatique BEGIN/END et instructions
# suspendues IF/WHILE/FOR ; procedures du fichier, aller a la definition,
# ouverture du COMPOOL ; projets .JVP ; sources UTF-8) : il ne lance que
# JOVIALC.EXE (en asynchrone, progression par \SHAREMEM\ZJOVC.PRG) et
# execute le programme produit ; lance sans fichier, il se place dans
# C:\JOVIAL (exemples ci-dessus)
echo "== Jovial Developer (OS2PC : APPS/JOVDEV.PAS, EDI de JOVIALC.EXE)"
"$W/os2pc" -Q "$ROOT/APPS/JOVDEV.PAS" "$W/cd/JOVDEV.EXE" > "$W/JOVDEV.log" 2>&1 || { cat "$W/JOVDEV.log"; exit 1; }

# Dossier Developer Kit (demandes 266 et 267) : RUBYC (RUBYC.PAS de la
# racine, compile par la boucle des *.PAS), compilateur Ruby en code natif
# (classes, modules, mixins, blocs, proc et lambda, exceptions, entiers
# illimites, Float, String, Symbol, Array, Hash, Range, Regexp, Struct, Set,
# Time, File, Comparable, Enumerable), avec sa bibliotheque de base
# integree ; il ecrit lui-meme des executables LX pour OS/2 (cible par
# defaut), PE pour Windows et MZ pour MS-DOS (demande 266B). Ruby Developer
# (APPS/RUBYDEV.PAS) est son EDI MDI (coloration du Ruby, retrait par blocs,
# structure, aller a la definition, projets .RBP, choix de la cible) : il ne
# lance que RUBYC.EXE (en asynchrone, progression par \SHAREMEM\ZRUBYC.PRG).
# Exemples IMAGE/RUBY (.RB en UTF-8) dans C:\RUBY
echo "== Ruby Developer (OS2PC : APPS/RUBYDEV.PAS, EDI de RUBYC.EXE)"
"$W/os2pc" -Q "$ROOT/APPS/RUBYDEV.PAS" "$W/cd/RUBYDEV.EXE" > "$W/RUBYDEV.log" 2>&1 || { cat "$W/RUBYDEV.log"; exit 1; }
Exemples RUBY "$ROOT"/IMAGE/RUBY/*
# Commande SASS (SASS.PAS de la racine, compile par la boucle des commandes ;
# demande 272) : compilateur SCSS vers CSS porte du depot DEV-COOLS
# (variables, imbrication, mixins, @extend, @each/@for, fonctions de couleur) ;
# exemples IMAGE/SASS (.SCS, partiel _BASE.SCS) dans C:\SASS
Exemples SASS "$ROOT"/IMAGE/SASS/*
# Dossier Developer Kit : Vitrine Studio (APPS/DEVENV.PAS), environnement de
# developpement dans l'esprit de Visual Studio 2022 : solutions .SLN et projets
# .CSPROJ/.VCXPROJ reels, editeur a onglets (coloration C#, C++, XML),
# Explorateur de solutions, Liste d'erreurs, generation par Zero C# (CSC.EXE)
# et CPPC.EXE, Git par GIT.EXE ; solution d'exemple IMAGE/VITRINE dans
# C:\VITRINE
echo "== Vitrine Studio (OS2PC : APPS/DEVENV.PAS, solutions .SLN, CSC et CPPC)"
"$W/os2pc" -Q "$ROOT/APPS/DEVENV.PAS" "$W/cd/DEVENV.EXE" > "$W/DEVENV.log" 2>&1 || { cat "$W/DEVENV.log"; exit 1; }
Exemples VITRINE "$ROOT"/IMAGE/VITRINE/*
# Dossier Developer Kit : Vitrine Studio Code (APPS/CODE.PAS), editeur de code
# dans l'esprit de VS Code : barre d'activite, Explorateur, Rechercher,
# Controle de code source (GIT.EXE), Executer (launch.json, tasks.json),
# terminal integre, palette de commandes ; "CODE ." ouvre le dossier courant.
# Projet d'exemple IMAGE/VSCODE dans C:\VSCODE
echo "== Vitrine Studio Code (OS2PC : APPS/CODE.PAS, editeur de code, CODE .)"
"$W/os2pc" -Q "$ROOT/APPS/CODE.PAS" "$W/cd/CODE.EXE" > "$W/CODE.log" 2>&1 || { cat "$W/CODE.log"; exit 1; }
Exemples VSCODE "$ROOT"/IMAGE/VSCODE/*
# Dossier Developer Kit : ZeroCode (APPS/ZEROCODE.PAS), agent de programmation
# dans l'esprit d'OpenCode : conversations (sessions dans C:\ZEROCODE\SESSIONS),
# outils read/list/glob/grep/write/edit/cmd/compile, modeles d'Anthropic,
# d'OpenAI, de Google, d'un serveur compatible OpenAI (Ollama, llama.cpp...)
# ou modele GGUF local ; ligne de commande (/P, /JSON) et protocole JSON
# (/STDIO, /SERVEUR : tube \PIPE\ZEROCODE) pour d'autres programmes.
# Exemples IMAGE/ZEROCODE dans C:\ZEROCODE (dossier de travail par defaut)
echo "== ZeroCode (OS2PC : APPS/ZEROCODE.PAS, agent de programmation)"
"$W/os2pc" -Q "$ROOT/APPS/ZEROCODE.PAS" "$W/cd/ZEROCODE.EXE" > "$W/ZEROCODE.log" 2>&1 || { cat "$W/ZEROCODE.log"; exit 1; }
Exemples ZEROCODE "$ROOT"/IMAGE/ZEROCODE/*
# Dossier Developer Kit : Logo (APPS/LOGO.PAS), langage Logo a tortue porte
# de LOGO.PAS du depot DEV-COOLS pour PM : menus d'OS/2, zone de dessin de
# la tortue, editeur du programme, ligne de commande, primitives francaises
# et anglaises (AVANCE/FD, REPETE/REPEAT, POUR/TO...). Exemples .LGO
# IMAGE/LOGO dans C:\LOGO
echo "== Logo (OS2PC : APPS/LOGO.PAS, langage a tortue du depot DEV-COOLS)"
"$W/os2pc" -Q "$ROOT/APPS/LOGO.PAS" "$W/cd/LOGO.EXE" > "$W/LOGO.log" 2>&1 || { cat "$W/LOGO.log"; exit 1; }
Exemples LOGO "$ROOT"/IMAGE/LOGO/*
# Commande PSCRIPT (PSCRIPT.PAS de la racine, compile par la boucle des *.PAS) :
# interpreteur PascalScript en mode console, porte de DEV-COOLS ; ses 14
# exemples (.PSC) vont dans C:\PSCRIPT
Exemples PSCRIPT "$ROOT"/IMAGE/PSCRIPT/*
# Commande CSCRIPT (CSCRIPT.PAS de la racine, compile par la boucle des *.PAS) :
# hote de script VBScript en mode console, porte de DEV-COOLS ; ses 14
# exemples (.VBS) vont dans C:\CSCRIPT
Exemples CSCRIPT "$ROOT"/IMAGE/CSCRIPT/*
# Commande CONDA (CONDA.PAS de la racine, compile par la boucle des *.PAS) :
# clone de la commande conda (environnements Python, paquets .tar.bz2,
# repodata.json, resolution des dependances) ; son canal local "zero"
# (IMAGE/CONDAPKG : REPODATA.JSN et paquets Python purs .TB2) va dans
# C:\CONDAPKG
Exemples CONDAPKG "$ROOT"/IMAGE/CONDAPKG/*
# Commande PIP (PIP.PAS de la racine, compile par la boucle des *.PAS) :
# clone de pip 24.3.1 (wheels Python pures, PyPI en HTTPS, resolution des
# dependances PEP 440/508, RECORD, desinstallation) ; son index local
# (IMAGE/PIPPKG : INDEX.JSN et 18 wheels pures de PyPI sous des noms 8.3,
# copiees octet pour octet) va dans C:\PIPPKG, utilise sans reseau
Exemples PIPPKG "$ROOT"/IMAGE/PIPPKG/*
# Dossier Developer Kit : ZeroConda (APPS/ZCONDA.PAS), interface de gestion
# des environnements et des paquets Python dans l'esprit d'Anaconda
# Navigator (Accueil, Environnements, Canaux) ; travaille en lancant
# CONDA.EXE (--json) sans bloquer le bureau
echo "== ZeroConda (OS2PC : APPS/ZCONDA.PAS, interface de CONDA.EXE)"
"$W/os2pc" -Q "$ROOT/APPS/ZCONDA.PAS" "$W/cd/ZCONDA.EXE" > "$W/ZCONDA.log" 2>&1 || { cat "$W/ZCONDA.log"; exit 1; }
# Dossier Productivite : Davidson Project (APPS/DAVIDSON.PAS), gestion de
# projets (Gantt, reseau PERT, ressources, calendriers, nivellement, mesures
# COSMIC et IFPUG), portage de PROJECT.PAS du depot OFFICE-0 : barre de menus
# de PM, chaque boite de l'original dans sa propre fenetre de dialogue PM,
# boites de fichiers, messages, menu surgissant et presse-papiers de PM ;
# DAVIDSON /TEST fait les essais (sortie sur COM1). Projets d'exemple
# IMAGE/DAVIDSON (.MPP, .XML, .COS, .MPX) dans C:\DAVIDSON
echo "== Davidson Project (OS2PC : APPS/DAVIDSON.PAS, gestion de projets du depot OFFICE-0)"
"$W/os2pc" -Q "$ROOT/APPS/DAVIDSON.PAS" "$W/cd/DAVIDSON.EXE" > "$W/DAVIDSON.log" 2>&1 || { cat "$W/DAVIDSON.log"; exit 1; }
Exemples DAVIDSON "$ROOT"/IMAGE/DAVIDSON/*
# Dossier Productivite : Acces (APPS/ACCES.PAS), gestionnaire de bases de
# donnees porte de ACCESS.PAS du depot OFFICE-0 : fenetre Base de donnees
# (tables, requetes, formulaires, etats), feuille de donnees, mode Creation,
# requetes SQL (SELECT, INSERT, UPDATE, DELETE, CREATE/DROP TABLE),
# relations ; menus, boites de fichiers et presse-papiers de PM. Bases
# d'exemple IMAGE/ACCES (.MDB et .SQL) dans C:\ACCES
echo "== Acces (OS2PC : APPS/ACCES.PAS, bases de donnees du depot OFFICE-0)"
"$W/os2pc" -Q "$ROOT/APPS/ACCES.PAS" "$W/cd/ACCES.EXE" > "$W/ACCES.log" 2>&1 || { cat "$W/ACCES.log"; exit 1; }
Exemples ACCES "$ROOT"/IMAGE/ACCES/*
# Dossier Multimedia : Televiseur (TV.PAS de la racine, compile par la boucle
# des commandes), syntoniseur TV de la cle USB Mygica A681B (par GAMEPAD.DLL) ;
# sans cle, demonstration : flux ATSC IMAGE/TV/DEMO.TS dans C:\TV
Exemples TV "$ROOT"/IMAGE/TV/*.TS
# Dossier Developer Kit : SolderRun-BPM (APPS/SOLDERUN.PAS), editeur de
# diagrammes de flux de donnees (DFD) hierarchiques, portage de SR.PAS du depot
# CloneDRAW : barre de menus et menus surgissants de PM, fenetres de diagramme
# dans le style d'OS/2, boites de dialogue de PM ; fichiers .SRD et .DFD
# (SolderRun 3.1 / 2.2.4) ; SOLDERUN /EXEMPLE ouvre un modele d'exemple
echo "== SolderRun-BPM (OS2PC : APPS/SOLDERUN.PAS, diagrammes de flux de donnees)"
"$W/os2pc" -Q "$ROOT/APPS/SOLDERUN.PAS" "$W/cd/SOLDERUN.EXE" > "$W/SOLDERUN.log" 2>&1 || { cat "$W/SOLDERUN.log"; exit 1; }
# Dossier Developer Kit : Test de charge (APPS/PMETER.PAS), portage sur
# Presentation Manager de PMETER de DEV-COOLS (tests de charge HTTP dans
# l'esprit de JMeter) : menus d'OS/2, look & feel de Warp 3 et API d'OS/2
# (DosCreateThread, TCPIP32.DLL) ; FDISKPM.PAS (Partitionnement des disques)
# est a la racine et compile avec les autres programmes
echo "== Test de charge (OS2PC : APPS/PMETER.PAS, PMETER de DEV-COOLS)"
"$W/os2pc" -Q "$ROOT/APPS/PMETER.PAS" "$W/cd/PMETER.EXE" > "$W/PMETER.log" 2>&1 || { cat "$W/PMETER.log"; exit 1; }
# Commandes d'OS/2 : PMREXX (APPS/PMREXX.PAS), interpreteur REXX porte de
# REXX.PAS du depot DEV-COOLS, execute dans un fil a part, sortie dans une
# fenetre de Presentation Manager (PMREXX fichier arguments) ; exemples
# IMAGE/PMREXX (.CMD) dans C:\PMREXX. PICVIEW.PAS (visionneuse de metafichiers
# .MET/.PIF/.SPL), MAKEINI.PAS, PATCH.PAS, MEM.PAS et MODE.PAS sont a la
# racine et compiles avec les autres programmes ; exemples de PICVIEW
# (IMAGE/PICVIEW, .PIF) dans C:\PICVIEW ; INI.RC et INISYS.RC (valeurs par
# defaut d'OS2.INI et d'OS2SYS.INI, lues par MAKEINI) a la racine du CD
echo "== PMREXX (OS2PC : APPS/PMREXX.PAS, REXX.PAS de DEV-COOLS sur PM)"
"$W/os2pc" -Q "$ROOT/APPS/PMREXX.PAS" "$W/cd/PMREXX.EXE" > "$W/PMREXX.log" 2>&1 || { cat "$W/PMREXX.log"; exit 1; }
Exemples PMREXX "$ROOT"/IMAGE/PMREXX/*.CMD
Exemples PICVIEW "$ROOT"/IMAGE/PICVIEW/*.PIF
cp "$ROOT"/IMAGE/OS2INI/INI.RC "$ROOT"/IMAGE/OS2INI/INISYS.RC "$W/cd/"
# Dossier Developer Kit : Atelier de ressources (APPS/WORKSHOP.PAS), portage
# sur Presentation Manager de WORKSHOP.PAS du depot DEV-COOLS (editeur de
# ressources dans l'esprit de Resource Workshop) : arbre du projet, editeurs
# de dialogues, menus, chaines, accelerateurs, VERSIONINFO, RCDATA, bitmaps,
# icones et curseurs (animes) ; .RC/.H, .RES 16 et 32 bits, importation des
# ressources Macintosh et GEM (.RSC), exportation d'un script OS/2 ; WORKSHOP
# /TEST sur COM1 ; exemples IMAGE/WORKSHOP (projet CARNET.RC, CARNET.H et ses images,
# .RES, GEMDEMO.RSC, MACDEMO.RSR) dans C:\WORKSHOP
echo "== Atelier de ressources (OS2PC : APPS/WORKSHOP.PAS, WORKSHOP.PAS de DEV-COOLS)"
"$W/os2pc" -Q "$ROOT/APPS/WORKSHOP.PAS" "$W/cd/WORKSHOP.EXE" > "$W/WORKSHOP.log" 2>&1 || { cat "$W/WORKSHOP.log"; exit 1; }
Exemples WORKSHOP "$ROOT"/IMAGE/WORKSHOP/*.*
# Commandes d'OS/2 : VIEW (APPS/VIEW.PAS), visualiseur des documents en ligne
# .INF/.HLP de l'IPF (table des matieres, index, recherche, liens) ; IPFC
# compile IMAGE/VIEW/CMDREF.IPF (Reference des commandes : VIEW CMDREF DIR,
# VIEW /MEM avec SET BOOKSHELF) et VIEW.IPF. SETVER, SHARE, SUBST, UNDELETE,
# UNPACK, VMDISK, XDFCOPY et TRACEFMT (tampon de TRACE, PM) sont a la racine
# et compiles avec les autres programmes
echo "== VIEW (OS2PC : APPS/VIEW.PAS ; IPFC : CMDREF.INF, VIEW.INF)"
"$W/os2pc" -Q "$ROOT/APPS/VIEW.PAS" "$W/cd/VIEW.EXE" > "$W/VIEW.log" 2>&1 || { cat "$W/VIEW.log"; exit 1; }
"$W/ipfc" /Q "$ROOT/IMAGE/VIEW/CMDREF.IPF" "$W/cd/CMDREF.INF" || exit 1
"$W/ipfc" /Q "$ROOT/IMAGE/VIEW/VIEW.IPF" "$W/cd/VIEW.INF" || exit 1
# Reference du langage Pascal d'OS2-Zero (PASCAL.INF) : mots reserves,
# unites, procedures et fonctions, types, constantes, directives, erreurs
# et appels a l'API d'OS/2 ; ouverte par Pascal Developer (Aide -> Index,
# Sommaire, Aide sur le mot Ctrl+F1, Mots reserves) avec VIEW /INDEX
"$W/ipfc" /Q "$ROOT/IMAGE/VIEW/PASCAL.IPF" "$W/cd/PASCAL.INF" || exit 1
# Aide du bureau (BUREAU.INF) : livre illustre ouvert par le bouton Aide (?)
# du LaunchPad, F1 sur le bureau, l'article Aide du menu du bureau et l'objet
# Aide du bureau ; images (:artwork.) : captures en BMP de 16 couleurs de
# IMAGE/VIEW/BUREAU/, rangees dans le .INF par IPFC
"$W/ipfc" /Q "$ROOT/IMAGE/VIEW/BUREAU.IPF" "$W/cd/BUREAU.INF" || exit 1
# Reference des API d'OS2-Zero (APIREF.INF) : chaque DLL et pilote du
# systeme et chaque fonction exportee (declaration Pascal, parametres, valeur
# rendue, ce que fait OS2-Zero, exemples), d'apres DLL/*.PAS et le noyau ;
# objet Reference des API du dossier Developer Kit (VIEW APIREF)
"$W/ipfc" /Q "$ROOT/IMAGE/VIEW/APIREF.IPF" "$W/cd/APIREF.INF" || exit 1
# Dossier Loisirs : Flight (APPS/FLIGHT.PAS), simulateur de vol de FLIGHT.PAS
# du depot AVIONIX porte sur Presentation Manager : vue 3D (cockpit, exterieure,
# tour de controle, carte), instruments, physique des fiches .FLT, pilote et
# decollage automatiques, meteo ; barre de menus d'OS/2, boites de dialogue
# (choix de l'avion avec apercu 3D, pause, aide), dessin dans une image en
# memoire (GpiDrawBits). Les 222 fiches IMAGE/FLIGHT (.FLT) vont dans C:\FLIGHT ;
# les modeles 3D sont les .VSP de C:\OPENVSP. FLIGHT /TEST : essais sur COM1
echo "== Flight (OS2PC : APPS/FLIGHT.PAS, FLIGHT.PAS du depot AVIONIX)"
"$W/os2pc" -Q "$ROOT/APPS/FLIGHT.PAS" "$W/cd/FLIGHT.EXE" > "$W/FLIGHT.log" 2>&1 || { cat "$W/FLIGHT.log"; exit 1; }
Exemples FLIGHT "$ROOT"/IMAGE/FLIGHT/*.FLT
# WIN-OS/2 (dossier Systeme OS2-Zero) : un seul source, APPS/WINOS2.PAS ;
# Windows 3.1 ecrit en Pascal pour les programmes Windows 16 bits (NE) :
# modules KERNEL, USER, GDI... en Pascal, sessions isolees en fenetre de PM
# ou plein ecran (/FS), session commune ou distincte (/SEP), Gestionnaire de
# programmes et accessoires ; le noyau (partie 13g, KrnTaskCtl 220 a 227)
# confie a WINOS2.EXE un programme Windows lance de CMD ou du bureau
echo "== WIN-OS/2 (OS2PC : APPS/WINOS2.PAS)"
"$W/os2pc" -Q "$ROOT/APPS/WINOS2.PAS" "$W/cd/WINOS2.EXE" > "$W/WINOS2.log" 2>&1 || { cat "$W/WINOS2.log"; exit 1; }
# Atari ST (dossier Systeme OS2-Zero : Fenetre Atari ST et Atari ST plein
# ecran) : un seul source, APPS/ATARIST.PAS ; processeur 68000, Shifter,
# MFP, IKBD, YM2149, et a la place de la ROM d'Atari, TOS (GEMDOS, BIOS,
# XBIOS, Line-A), GEM (AES, VDI, bureau) et OSS Personal Pascal (compilateur
# d'OSSPAS.PAS de DEV-COOLS) recrits en Pascal. Les programmes du ST livres
# (accessoires, demonstrations, jeu SERPENT, lanceur PASCAL.PRG) sont ecrits
# en Personal Pascal ; IMAGE/ATARIST (sources et binaires, que
# "ATARIST /COMPILE source destination" reproduit a l'identique) va dans
# C:\ATARIST, le disque C: du ST
echo "== Atari ST (OS2PC : APPS/ATARIST.PAS)"
"$W/os2pc" -Q "$ROOT/APPS/ATARIST.PAS" "$W/cd/ATARIST.EXE" > "$W/ATARIST.log" 2>&1 || { cat "$W/ATARIST.log"; exit 1; }
Exemples ATARIST "$ROOT"/IMAGE/ATARIST/*.*
# Amiga (dossier Systeme OS2-Zero : Fenetre Amiga et Amiga plein ecran) :
# un seul source, APPS/AMIGA.PAS ; processeur 68000 (et 68020 courant),
# Agnus (DMA, Copper, Blitter), Denise, Paula et CIA, et a la place de la
# ROM Kickstart, AmigaOS (exec, graphics, intuition...), AmigaDOS, le
# Workbench et ses programmes recrits en Pascal. L'EXE depasse 755000
# octets : MKZEXE le compresse plus bas. IMAGE/AMIGA (programmes HUNK
# assembles par "AMIGA /ASM", leurs sources, images et sons IFF) va dans
# C:\AMIGA, le disque Workbench (DH0:)
echo "== Amiga (OS2PC : APPS/AMIGA.PAS)"
"$W/os2pc" -Q "$ROOT/APPS/AMIGA.PAS" "$W/cd/AMIGA.EXE" > "$W/AMIGA.log" 2>&1 || { cat "$W/AMIGA.log"; exit 1; }
Exemples AMIGA "$ROOT"/IMAGE/AMIGA/*.*
# Dossier Productivite : Zero 1-2-3 (123.PAS, a la racine : compile avec les
# commandes), tableur en mode texte facon Lotus 1-2-3 pour MS-DOS d'apres le
# prototype 123.PAS du depot Corail (plein ecran ou fenetre OS/2, menus en
# francais par la barre oblique, formules et fonctions @, macros, graphiques
# en mode texte) ; lit et ecrit les .WK1 et .WKS, lit les .WK3/.WK4 ; les
# feuilles d'exemple IMAGE/123/*.WK1 (BUDGET, PRET, CLIENTS, VENTES, ecrites
# par "123 /EXEMPLES") vont dans C:\123, ou 123 se place lance sans fichier
Exemples 123 "$ROOT"/IMAGE/123/*.WK1
# Dossier Multimedia : Zero Scream Tracker (ST.PAS, a la racine : compile
# avec les commandes ; aussi commande ST), lecteur et editeur de modules
# .STM et .MOD en mode texte a la facon de Scream Tracker 2.2 (plein ecran
# ou fenetre OS/2, son par MDM.DLL). Les modules d'exemple IMAGE/ST
# (ETOILES.MOD, CASCADE.STM, HORIZON.MOD 8 canaux, RETRO.MOD 15
# instruments : des compositions originales, samples synthetises, ecrits
# par TOOLS/MKMODS.PY) vont dans C:\ST, ou ST se place lance sans fichier
Exemples ST "$ROOT"/IMAGE/ST/*.MOD "$ROOT"/IMAGE/ST/*.STM
# Dossier Productivite : Zero dBASE (DBASE.PAS, a la racine : compile avec les
# commandes), gestionnaire de bases de donnees en mode texte facon dBASE III
# Plus d'apres le prototype DBASE.PAS du depot Corail (Assistant, point
# d'invite, langage de commandes et programmes .PRG) ; les exemples
# IMAGE/DBASE/* (CLIENTS, PRODUITS, FACTURES .DBF/.DBT/.NDX, rapports .FRM,
# etiquettes .LBL, ecran .FMT, requete .QRY, vue .VUE, programmes .PRG,
# ecrits par "DBASE /EXEMPLES") vont dans C:\DBASE, ou DBASE se place lance
# sans programme
Exemples DBASE "$ROOT"/IMAGE/DBASE/*.*
# Emulateur C64 (dossier Systeme OS2-Zero : Fenetre C64 et C64 plein
# ecran) : un seul source, APPS/C64.PAS ; 6510, VIC-II, SID, deux CIA et le
# lecteur 8 (repertoire C:\C64, images .D64). La ROM n'est pas celle du C64 :
# c'est la ROM maison APPS/C64ROM.PAS (KERNAL, BASIC V2 en quatre banques et
# caracteres, 45056 octets) compilee en code 6502 natif par OS2PC -CC64ROM,
# donc apres OS2PC et avant l'emulateur, qui la lit dans C:\C64ROM.BIN.
# Exemples IMAGE/C64 dans C:\C64 : sources, listings .BAS, BONJOUR.PRG
# (OS2PC -CC64, lance par "C64 /TEST") et DEMO.PRG (OS2PC -CC64ROM)
echo "== ROM maison du C64 (OS2PC -CC64ROM : APPS/C64ROM.PAS)"
"$W/os2pc" -Q -CC64ROM "$ROOT/APPS/C64ROM.PAS" "$W/cd/C64ROM.BIN" > "$W/C64ROM.log" 2>&1 || { cat "$W/C64ROM.log"; exit 1; }
[ "$(stat -c %s "$W/cd/C64ROM.BIN")" = 45056 ] || { cat "$W/C64ROM.log"; echo "C64ROM.BIN : taille inattendue"; exit 1; }
echo "== Emulateur C64 (OS2PC : APPS/C64.PAS)"
"$W/os2pc" -Q "$ROOT/APPS/C64.PAS" "$W/cd/C64.EXE" > "$W/C64.log" 2>&1 || { cat "$W/C64.log"; exit 1; }
Exemples C64 "$ROOT"/IMAGE/C64/*.*
"$W/os2pc" -Q -CC64 "$ROOT/IMAGE/C64/BONJOUR.PAS" "$W/cd/C64/BONJOUR.PRG" > "$W/C64BONJ.log" 2>&1 || { cat "$W/C64BONJ.log"; exit 1; }
"$W/os2pc" -Q -CC64ROM "$ROOT/IMAGE/C64/DEMO.PAS" "$W/cd/C64/DEMO.PRG" > "$W/C64DEMO.log" 2>&1 || { cat "$W/C64DEMO.log"; exit 1; }
# Apple II (dossier Systeme OS2-Zero : Fenetre Apple II et Apple II plein
# ecran) : la ROM maison d'abord, APPS/APPLEROM.PAS (moniteur et BASIC
# compatible Applesoft ecrits en Pascal), compilee par OS2PC -CAPPLEIIROM
# (compilateur Pascal -> 6502 R65 d'OS2PC) en une image de 14 Ko
# ($C800-$FFFF depuis la demande 153 : banque maison en $C800, points
# d'entree d'Applesoft appeles par DOS 3.3 et ProDOS) ; puis l'emulateur,
# APPS/APPLE2.PAS (6502, 48 Ko et carte langage, texte, basse et haute
# resolution, haut-parleur, manettes, Disk II avec images .DSK .DO .PO
# .NIB .WOZ .2MG, disque dur ProDOS .HDV en connecteur 5 ; une ROM
# d'origine fournie par l'utilisateur, C:\APPLE2\APPLE2.ROM, est prise si
# elle existe : aucune n'est livree). Les exemples de IMAGE/APPLE2 vont dans C:\APPLE2 avec la ROM :
# programmes BASIC (.BAS, en texte) et programmes Pascal (.PAS) compiles
# par OS2PC -CAPPLEIIBIN en binaires de DOS 3.3 (.BIN)
echo "== Apple II (OS2PC -CAPPLEIIROM : APPS/APPLEROM.PAS ; OS2PC : APPS/APPLE2.PAS)"
mkdir -p "$W/cd/APPLE2"
"$W/os2pc" -Q -CAPPLEIIROM "$ROOT/APPS/APPLEROM.PAS" "$W/cd/APPLE2/OS2ZERO.ROM" > "$W/APPLEROM.log" 2>&1 || { cat "$W/APPLEROM.log"; exit 1; }
for F in "$ROOT"/IMAGE/APPLE2/*.PAS; do
  B=$(basename "$F" .PAS)
  "$W/os2pc" -Q -CAPPLEIIBIN "$F" "$W/cd/APPLE2/$B.BIN" > "$W/APPLE2_$B.log" 2>&1 || { cat "$W/APPLE2_$B.log"; exit 1; }
done
"$W/os2pc" -Q "$ROOT/APPS/APPLE2.PAS" "$W/cd/APPLE2.EXE" > "$W/APPLE2.log" 2>&1 || { cat "$W/APPLE2.log"; exit 1; }
Exemples APPLE2 "$ROOT"/IMAGE/APPLE2/*.*
# Configuration des unites (DDINSTAL.PAS de la racine, dossier Configuration
# du systeme, demande 165 : installation de pilotes par leurs profils .DDP, a
# la facon de Device Driver Install d'OS/2 Warp) : profils d'exemple
# IMAGE/DDINSTAL/*.DDP (Sound Blaster 16, AMD PCnet) et les pilotes qu'ils
# installent, recopies dans C:\DDINSTAL (le repertoire source a choisir pour
# les essayer) ; les DLL restent aussi a la racine du CD (pas de Exemples,
# qui les en retirerait)
echo "== Configuration des unites : exemples C:\DDINSTAL (profils .DDP et pilotes)"
mkdir -p "$W/cd/DDINSTAL"
cp "$ROOT"/IMAGE/DDINSTAL/*.DDP "$W/cd/DDINSTAL/"
cp "$W/cd/SBAUDIO.DLL" "$W/cd/PCNET.DLL" "$W/cd/DDINSTAL/"
# OS-9 Level I en fenetre et OS-9 Level I plein ecran (dossier Systeme
# OS2-Zero) : un seul source, APPS/OS9.PAS, terminal OS-9 Level I du Color
# Computer d'apres le terminal OS-9 de DEVENV.PAS (depot DEV-COOLS) ;
# processeur 68B09E (6809), noyau OS-9 (appels SWI2), shell et disques RBF
# recrits en Pascal ; les programmes 6809 d'exemple et leurs sources sont
# dans le source et vont sur le disque /D0 (C:\OS9\D0.OS9) cree au premier
# lancement ; "OS9 image.OS9" monte une disquette OS-9 en /D1
# Le meme OS9.EXE donne aussi OS-9 Level II en fenetre et plein ecran
# (option /L2 : ecran 80 colonnes du CoCo 3, control -e et gshell lances
# d'office, Multi-Vue recrit en Pascal ; disque C:\OS9\D0L2.OS9)
echo "== OS-9 Level I (OS2PC : APPS/OS9.PAS)"
"$W/os2pc" -Q "$ROOT/APPS/OS9.PAS" "$W/cd/OS9.EXE" > "$W/OS9.log" 2>&1 || { cat "$W/OS9.log"; exit 1; }
# COS (Cray-1) en fenetre et COS (Cray-1) plein ecran (dossier Systeme
# OS2-Zero) : un seul source, APPS/COS.PAS, station du COS 1.x (Cray Operating
# System) du Cray-1 recrite en Pascal : instructions de controle (JOB, ACCOUNT,
# ACCESS, SAVE, IF, LOOP, PROC...), jeux de donnees locaux et permanents
# (C:\COS\PDS), assembleur CAL (d'apres CAL.PAS de DEV-COOLS), sous-ensemble de
# CFT (Fortran, boucles vectorisees), UPDATE, et emulateur du CPU du Cray-1
# (d'apres CRAYRUN.PAS de DEV-COOLS) qui charge les images .ABS de CAL, de CFT et
# d'OS2PC -CCRAY1. Exemples IMAGE/COS (jobs .JOB) dans C:\COS, avec BONJOUR.ABS
# compile ici par OS2PC -CCRAY1 (lu par BONJOUR.JOB avec FETCH)
echo "== COS (Cray-1) (OS2PC : APPS/COS.PAS)"
"$W/os2pc" -Q "$ROOT/APPS/COS.PAS" "$W/cd/COS.EXE" > "$W/COS.log" 2>&1 || { cat "$W/COS.log"; exit 1; }
Exemples COS "$ROOT"/IMAGE/COS/*.*
"$W/os2pc" -Q -CCRAY1 "$ROOT/IMAGE/COS/BONJOUR.PAS" "$W/cd/COS/BONJOUR.ABS" > "$W/COSBONJ.log" 2>&1 || { cat "$W/COSBONJ.log"; exit 1; }
# Carnet d'adresses (dossier Productivite) : portage de WAB.PAS du depot
# Pasdows95 pour Presentation Manager (liste des contacts, fiche a onglets,
# recherche, importation/exportation CSV et vCard, impression) ; les contacts
# vont dans %HOME%\CARNET.WAB (sinon C:\CARNET.WAB), au format de Pasdows95
echo "== Carnet d'adresses (OS2PC : APPS/CARNET.PAS, d'apres WAB.PAS du depot Pasdows95)"
"$W/os2pc" -Q "$ROOT/APPS/CARNET.PAS" "$W/cd/CARNET.EXE"
echo "== Session DOS : TESTVDM.EXE (programme MS-DOS 16 bits, OS2PC -CD)"
"$W/os2pc" -Q -CD "$ROOT/DLL/TESTVDM.PAS" "$W/cd/TESTVDM.EXE"
cp "$ROOT"/IMAGE/SONS/*.WAV "$W/cd/"
cp "$ROOT"/IMAGE/MUSIQUE/*.MP3 "$W/cd/"
cp "$ROOT"/IMAGE/NOTATOR/*.SON "$ROOT"/IMAGE/NOTATOR/*.MID "$ROOT"/IMAGE/NOTATOR/NOTATOR.TXT "$W/cd/"
cp "$ROOT/IMAGE/SYSTEM/CONFIG.SYS" "$W/cd/CONFIG.SYS"

# Programmes compresses : les .EXE de plus de 100 Ko (PYTHON3, ANYMP4,
# VIDPLAY, OS2PC, TRANSLAT...) au format OS2Z ; le noyau les decompresse au
# chargement (partie 13f de OS2KRNL.PAS). Le noyau, OS2LDR, OS2BOOT, les DLL
# et les petits programmes restent tels quels. MKZEXE /D les remet dans leur
# etat d'origine (ex. pour lancer PYTHON3.EXE sur un OS/2 d'origine)
# Seuil abaisse de 755000 a 300000 octets (demande 64) : les programmes de
# taille moyenne (CALC, EXCELSIO, CARTOGRA...) sont compresses aussi.
# Seuil abaisse de 300000 octets a 100 Ko (102400 octets) : environ
# 125 programmes de plus (jeux, commandes, EDI...), environ 15 Mo de moins par ISO.
# /SAUF:SQLCMD.EXE : SQLCMD (clone de SQL Server pour les .MDF, lance par SQL
# Developer) reste tel quel, a la demande de l'auteur
echo "== Programmes compresses (MKZEXE, .EXE de plus de 100 Ko, sauf SQLCMD.EXE)"
"$W/mkzexe" /Q /SEUIL:102400 /SAUF:SQLCMD.EXE "$W/cd" || exit 1

echo "== CD-ROM amorcable"
"$W/makeiso" "$ROOT/IMAGE/OS2CD.ISO" /BOOT:"$W/cd/OS2BOOT" /LABEL:OS2_0 "$W/cd/*"
for F in OS2BOOT OS2LDR OS2KRNL CMD.EXE PMSHELL.EXE LAUNCHPD.EXE DOSCALLS.DLL FKA.DLL HPFS.IFS NTFS.IFS FAT32.IFS SMB.IFS VBOXSF.IFS OPENGL.DLL VIOCALLS.DLL MOUCALLS.DLL NLS.DLL KBDCALLS.DLL MONCALLS.DLL MSG.DLL NAMPIPES.DLL SESMGR.DLL QUECALLS.DLL SPOOLCP.DLL RMINFO.DLL OS2SM.DLL HELPMGR.DLL LIBUNI.DLL PMDRAG.DLL PMWIN.DLL PMGPI.DLL PMMERGE.DLL PMPIC.DLL PMSHAPI.DLL PMSPL.DLL PMVIOP.DLL API16.DLL PMWP.DLL PMCTLS.DLL MDM.DLL SBAUDIO.DLL ICHAUDIO.DLL ESAUDIO.DLL VBOXGST.DLL VMWTOOLS.DLL TCPIP32.DLL TLS32.DLL E1000.DLL PCNET.DLL ENA.DLL XENNET.DLL GAMEPAD.DLL CAMERA.DLL W32GUI.DLL GAMERS.DLL GAMENET.DLL DBCSJPN.DLL DBCSCHS.DLL DBCSKOR.DLL ISCII.DLL; do cp "$W/cd/$F" "$ROOT/IMAGE/SYSTEM/$F"; done
echo "== CD-ROM d'installation"
rm -rf "$W/cdinst"; mkdir -p "$W/cdinst"
# -r : avec les repertoires des exemples (OPENVSP, SOUFFLE...)
cp -r "$W/cd/"* "$W/cdinst/"
cp "$ROOT/IMAGE/INSTALL/CONFIG.SYS" "$W/cdinst/CONFIG.SYS"
# cartes de Cartographium : CARTOGRA.PAK (MKPAK /Z, plus haut) a la racine du
# CD d'installation seulement (ISO 9660 niveau 1 : nom 8.3) ; INSTALL le deplie
# dans C:\CARTOGRA
cp "$W/CARTOGRA.PAK" "$W/cdinst/CARTOGRA.PAK"
"$W/makeiso" "$ROOT/IMAGE/OS2INST.ISO" /BOOT:"$W/cdinst/OS2BOOT" /LABEL:OS2_0_INSTALL "$W/cdinst/*"
echo "Termine : $ROOT/IMAGE/OS2CD.ISO et $ROOT/IMAGE/OS2INST.ISO"
