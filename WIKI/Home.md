<p align="center">
  <img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/LOGO_OS2ZERO.png" width="640" alt="OS2-Zero">
</p>

<p align="center"><b>Un système d'exploitation compatible OS/2 Warp 3, écrit entièrement en Pascal : du secteur d'amorce au Workplace Shell.</b></p>

## Introduction

**OS2-Zero** (on trouve aussi « OS/2-0 » ou « OS2-0 ») est un système d'exploitation 32 bits qui reproduit OS/2 Warp 3, avec quelques apports de Warp 4. Tout y est écrit en Pascal et compilé par **OS2PC**, le compilateur du projet : l'amorce du CD-ROM et du disque dur, le chargeur, le noyau multitâche, les bibliothèques de l'API d'OS/2 (DOSCALLS, VIOCALLS, KBDCALLS, MOUCALLS, PMWIN, PMGPI, PMMERGE et une trentaine d'autres DLL), les systèmes de fichiers installables (HPFS, NTFS, FAT32, SMB, VBOXSF), Presentation Manager, le bureau Workplace Shell, les commandes, les applications et les jeux. Il n'y a ni C, ni bibliothèque extérieure : un programme est un seul fichier `.PAS`.

Le résultat est deux images de CD-ROM amorçables : **OS2CD.ISO** (le système en direct) et **OS2INST.ISO** (l'installation sur un disque dur). OS2-Zero démarre dans QEMU, VirtualBox (y compris au-dessus de Hyper-V), VMware ou sur un vrai PC, en VGA 640 × 480 en 16 couleurs ou en VESA jusqu'à 1024 × 768.

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PMSHELL.png" width="400" alt="Le bureau Workplace Shell"><br><i>Le bureau (Workplace Shell) et ses dossiers d'objets</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ARCHITECTURE.png" width="400" alt="Architecture, vue d'ensemble"><br><i>L'application Architecture : la vue d'ensemble du système</i></td>
	</tr>
</table>

Ce wiki reprend la documentation du dépôt, partie par partie, avec les captures d'écran faites dans OS2-Zero (QEMU). Il est publié automatiquement à partir du dossier `WIKI` du dépôt à chaque mise à jour de la branche `main` : pour corriger une page, on modifie le fichier `WIKI/<page>.md` du dépôt, pas la page du wiki.

## Sommaire

**Démarrer**

- [Installation](Installation) : essayer le CD-ROM en direct, installer OS2-Zero sur un disque dur.
- [Construction](Construction) : construire les images ISO, le compilateur OS2PC et ses options (dont la cible ARM pour Linux et le Raspberry Pi), les programmes compressés.

**Architecture du système**

- [Architecture](Architecture) : vue d'ensemble, couches, mémoire, appels système et l'application Architecture.
- [Amorce et noyau](Amorce-et-noyau) : OS2BOOT, OS2LDR, OS2KRNL, multitâche et sessions, console série, sécurité, écran de démarrage.
- [Systèmes de fichiers](Systèmes-de-fichiers) : routeur IFS, HPFS, NTFS, FAT32, lecteurs réseau SMB, dossiers partagés de VirtualBox.
- [Bibliothèques du système](Bibliothèques-du-système) : DOSCALLS, VIOCALLS, KBDCALLS, MOUCALLS, SESMGR, NLS, MSG et les autres DLL de base.
- [Presentation Manager](Presentation-Manager) : PMWIN, PMGPI, PMMERGE, PMDRAG, PMSPL, PMVIOP (fenêtres OS/2).
- [Workplace Shell](Workplace-Shell) : le bureau PMSHELL, les carnets de paramètres, le presse-papiers, le LaunchPad.
- [Réseau](Réseau) : pile TCP/IP (TCPIP32.DLL), pilotes réseau, configuration TCP/IP.
- [Matériel et multimédia](Matériel-et-multimédia) : son (MDM.DLL), manettes et caméras USB, OpenGL.
- [Compatibilité et virtualisation](Compatibilité-et-virtualisation) : sessions DOS (V86), programmes d'OS/2 1.x et 2.x, programmes Linux (ELF), VirtualBox, VMware, machines virtuelles.

**Utiliser OS2-Zero**

- [Commandes](Commandes) : CMD.EXE, tubes et redirections, Bash et ses 172 commandes Linux intégrées, la liste des commandes et leurs options.
- [Programmes](Programmes) : les applications, rangées comme les dossiers du bureau.
  - [Applications principales](Applications-principales) : Explorateur, Calculatrice, Navigateur Web, WorDium, Excelsior, Outlink, Paint, Gestionnaire des tâches.
  - [Système OS2-Zero](Programmes-Système) · [Productivité](Programmes-Productivité) · [Jeux](Programmes-Jeux) · [Multimédia](Programmes-Multimédia) · [Loisirs](Programmes-Loisirs) · [Urgence](Programmes-Urgence) · [Science](Programmes-Science) · [Technologie](Programmes-Technologie) · [Developer Kit](Programmes-Developer-Kit) · [Outils réseau](Programmes-Outils-réseau) · [Outils IA](Programmes-Outils-IA)
  - [Serveurs](Serveurs) : Serveur Web, Bureau à distance, SSH, Serveur FTP, Serveur de courriel (SMTP, POP2, POP3, IMAP), Serveur Git, ZeroSMB (SMB2/SMB3), Serveur de jeux, Serveur Gopher, Serveur DNS, Serveur VPN (WireGuard), UniPascal, CMS d'OS2-Zero (blogue en pages PSP, CMS Administration), JURON (gestion de projets agile en pages PSP, JURON Administration).

**Référence**

- [Liste des fichiers](Liste-des-fichiers) : les fichiers sources du dépôt et ce qu'ils font.
- [Conventions du projet (CLAUDE.md)](https://github.com/gladir/OS2-0/blob/main/CLAUDE.md) : à lire avant de contribuer.
- [Dépôt GitHub](https://github.com/gladir/OS2-0) · [Documentation du CD-ROM (LISEZMOI.TXT)](https://github.com/gladir/OS2-0/blob/main/IMAGE/LISEZMOI.TXT)

## Ce qu'OS2-0 sait faire


<ul>
	<li><b>Noyau 32 bits</b> (OS2KRNL) : mode protégé, pagination, tâches préemptives, sessions plein écran et fenêtrées, chargeur de programmes et de DLL 32 bits (PE et LX), programmes 16 bits d'OS/2 1.x (NE), machine virtuelle DOS en mode V86 (Turbo Pascal 7, BGI, DPMI) programmes Linux liés statiquement (ELF x86-64 et i386, couche ELFRUN) et programmes macOS en mode console (Mach-O x86-64 et arm64, couche MACHORUN).</li>
	<li><b>Systèmes de fichiers</b> : HPFS par défaut, NTFS en lecture, écriture et formatage pour partager ses fichiers avec Windows et Linux, FAT12, FAT16 et FAT32 sur disque dur et clé USB (FAT32.IFS : lecture, écriture, formatage et démarrage), FAT12 sur disquette, ISO 9660 sur CD-ROM, disque virtuel en mémoire ; pilotes IFS chargés par <code>IFS=</code> de CONFIG.SYS.</li>
	<li><b>Presentation Manager et Workplace Shell</b> : fenêtres, menus, contrôles, GPI, presse-papiers, glisser-déposer, raccourcis, modèles, LaunchPad, carnets Système, Souris, Pays et Langue ; de 640 × 480 en 16 couleurs (VGA) à 1024 × 768 en 16 millions de couleurs (VESA).</li>
	<li><b>Applications</b> : Explorateur OS2-Zero, Calculatrice, Paint (dessin bitmap), WorDium (traitement de texte : DOCX, PDF, GAT du MonsterBook, correcteur d'orthographe), Excelsior (tableur : XLC, XLS, XLSX, formules, graphiques), Outlink (courrier IMAP, POP3 et SMTP), Archive compressé (ZIP, ARJ, LZH, ARC, ZOO, GZIP, TAR, BZIP2, XZ, dans le genre de WinZip ou 7-Zip), Navigateur Web, Gestionnaire des tâches, Gestionnaire de périphériques, Audio numérique, Lecteur MP3, Notator for OS2-Zero, Essai OpenGL (OPENGL.DLL, OpenGL 1.1), Manette de jeu (manettes USB Xbox One et Series, ASUS ROG Raikiri Pro, Xbox 360 et HID : essai, informations, données brutes, vibrations ; pilote GAMEPAD.DLL), Caméra (caméras USB de la classe vidéo UVC comme l'Anker PowerConf C200 : aperçu en direct, formats, réglages, informations, essai, photos ; pilote CAMERA.DLL), Client FTP (FTP et SFTP), Client SSH (terminal xterm, SFTP, macros) et Connexion Bureau à distance (RDP vers Windows Server, TLS et NLA) du dossier Outils réseau, North Commander (gestionnaire de fichiers à deux panneaux d'après NC.PAS du dépôt NORTONCOMMANDER-0, touches de fonction en bas, visualiseur ASCII et hexadécimal), ScanDisk (vérification et correction des disques, balayage de surface, port de ScanDisk de Pasdows 95), Formatage (disquettes, partitions, espace libre, clés USB, disque virtuel : aperçu du disque cible et progression), Copie de disque (disquettes, partitions et fichiers images) et Outil de migration (OS/2-0 dans une image de disque IMG, VHD, VDI, VMDK ou QCOW2, dans le nuage Amazon Web Services et Oracle Cloud Infrastructure, ou sur une clé USB amorçable) du dossier Système OS2-Zero, Pascal Developer, Astromancie (interprétation de l'astrologie), Onirologie (interprétation des rêves) Générateur de mots croisés (d'après CROSSGEN du dépôt VIE) Générateur de Sodoku (d'après GSODOKU du dépôt VIE) Générateur de labyrinthe (d'après MAKEMAZE du dépôt VIE) et Générateur de Fractal (18 fractales prédéfinies), Test de conduite (simulateur de conduite vu du siège du conducteur : six voitures imaginaires, rétroviseur, circulation, police et radar), Flight (simulateur de vol porté de FLIGHT.PAS du dépôt AVIONIX : 222 avions, vue 3D, instruments, météo, pilote et décollage automatiques), Cuisiner (recettes de la section Cuisine de gladir.com, recettes personnelles, liste d'épicerie, convertisseur et minuterie) et Mariage (planification d'un mariage : étapes avec leur statut, cérémonie, faire-part, tenues, repas, invités, budget) Cadre de Bloc (modèles de briques de construction en 3D, fichiers LDraw) et Piscine (vue aérienne d'une piscine d'après ses propriétés, arbre des entretiens avec analyses de l'eau, consommation électrique théorique de la pompe et de la thermopompe) du dossier Loisirs, Compteur Geiger (compteurs GQ GMC, échelle des dangers) du dossier Urgence, Astronomie, Simulateur de planète, Anatomie 3D du système circulatoire, Table des éléments, Dessin de chimie et Cartographium (système d'information géographique) du dossier Science, Maximilien CRM, Sample Accounting, Acrodoc (PDF), News Master, PresentPoint, Bloc-notes, Traducteur de langue (d'après ARGOS-TRANSLATE du dépôt VIE : 22 langues d'origine vers le français, l'anglais ou l'allemand) CorailDRAW (dessin vectoriel d'après CORELDRW du dépôt CloneDRAW) et PhotoEditor (retouche d'images d'après PSP du dépôt CloneDRAW : calques, filtres, rotation, 3D) du dossier Productivité, OS2-Zero Debugger (débogueur graphique dans l'esprit de Turbo Debugger), Web Developer (éditeur de pages Web HTML, ASP, PSP, PHP, CSS et JavaScript dans le genre de HomeSite), SQL Developer (PostgreSQL, MariaDB et MySQL, SQL Server en fichiers .MDF, tables dBASE, CSV, Clarion, Btrieve et MyISAM, dans l'esprit de SSMS), PascalFlow (flux d'automatisation dans l'esprit de Power Automate, enregistrés en Pascal), Visual Pascal (feuilles, contrôles et événements dans l'esprit de Visual Basic 6, programmes en Pascal compilés par OS2PC), Zero GW-BASIC (interpréteur GW-BASIC du dépôt GWBASIC-0 : mode texte, graphiques CGA et EGA, SOUND et PLAY), Pascal/4 Developer (environnement de développement de Pascal/4 : concepteur d'écrans et de formulaires, importation et conversion de programmes ABAP/4), Client GitHub et Client SVN du dossier Developer Kit (aussi dans Outils réseau), Serveur Web (HTTP, HTTPS, PSP, ASP et PHP, console dans le style d'IIS), Serveur Bureau à distance (RDP sur le port 3389, toujours chiffré par TLS et authentifié par NLA : le bureau d'OS/2-0 commandé depuis la Connexion Bureau à distance de Windows ou FreeRDP), Client IRC (Internet Relay Chat : canaux et conversations privées en onglets, TLS, SASL, couleurs de mIRC), Client Usenet (groupes de discussion NNTP : abonnements, articles en fils de discussion, MIME et pièces jointes, TLS, rédaction et réponses), Client Gopher (espace Gopher : menus, textes, recherches, téléchargements, signets), Serveur de jeux (comptes, salons, relais en temps réel des jeux à deux, statistiques et trophées cumulés des postes ; Blox se joue en ligne) et UniPascal Administration (installe et configure UniPascal, CRM et gestion d'entreprise en pages PSP sur une base Btrieve) du dossier Outils réseau, jeux (Solitaire Klondike, Échecs, Mahjongg, Sudoku, Othello, TileMan, Hex 2048, Backgammon, Poker, Billard, Dames, Yahtzee, Bataille navale, Puissance 4, Soko-Ban, Baccarat, Tours de Hanoï, Baby, 421, Mille-pattes, Astéroïde, Badugi, Tic-Tac-Toe, Baseball, Excavateur, Machine à boule, Barbu, Casse-Brique, Bataille, Invasion de l'espace, FreeCell, Commandement des missiles, L25, Bubble Shooter, BlackJack, Blox, Golf, Grenouille, Bonhomme pendu, Lights, Alunissage, Boston, Cannonball, Bingo, Craps, Roulette, Xiangqi, Le Plombier, Tic-Tac-Toe 3D, Patience, Soccer, Loto 7/47, Anagramme, Aviation de 1942, Keno, Coureur de filons, Casse-tête de flèches, Les bulles du marsien, Globule blanc, L'homme à la bombe) avec la banderole des trophées du dossier Jeux et Statistiques de jeu (pointages, trophées d'or, d'argent et de bronze gardés par GAMERS.DLL), fenêtres OS/2 et DOS, les commandes d'OS/2 (CMD.EXE, CHKDSK, FORMAT, XCOPY, MODE, TREE…).</li>
	<li><b>Matériel</b> : disques IDE et ATAPI, clés USB par le BIOS (INT 13h : écrire OS/2-0 sur une clé et en démarrer), lecteur de disquettes, cartes son (Sound Blaster, AC'97, AudioPCI), réseau (Intel PRO/1000, AMD PCnet) avec pile TCP/IP, DHCP, DNS et TLS ; outils invités de VirtualBox et de VMware (souris absolue, écran redimensionnable).</li>
	<li><b>Console série</b> (COM1, pour la <b>console série d'AWS EC2</b> ou tout terminal VT100/xterm) : une invite CMD.EXE s'ouvre à la première touche reçue, sans aucun port réseau ; pilote par interruptions qui ne coûte rien tant que le port ne sert pas.</li>
	<li><b>Virtualisation</b> : machines virtuelles de VirtualBox (.vbox, VHD, VDI) exécutées directement sur le processeur par <b>AMD-V</b> (SVM et tables imbriquées NPT), <b>Intel VT-x</b> (VMX, EPT, invité sans restriction) ou, à défaut, le <b>mode virtuel 8086</b> du 80386 ; MS-DOS 6.22 y démarre ; installation de MSDOS-0, UNIX-0, OS2-Zero et Pasdows95 à partir de leur image ISO téléchargée de GitHub (CD-ROM El Torito, IDE ATA/ATAPI, VGA planaire émulé).</li>
	<li><b>Installation</b> graphique dans le style de Warp 3, sur une partition HPFS, NTFS ou FAT32, en quarante-neuf langues, chacune dans son écriture (dont le japonais, le chinois, le coréen, le russe, l'arabe, le grec, l'hébreu, le thaï, le vietnamien, neuf écritures de l'Inde, l'irlandais et le maltais) ; le bureau et le LaunchPad parlent les mêmes langues et en changent aussitôt.</li>
</ul>

## Licence

<ul>
 <li>Le code source est publié sous la licence <a href="https://github.com/gladir/OS2-0/blob/main/LICENSE">MIT</a>.</li>
 <li>Le paquet original est publié sous la licence <a href="https://github.com/gladir/OS2-0/blob/main/LICENSE">MIT</a>.</li>
</ul>
