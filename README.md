<p align="center">
  <img src="IMAGE/LOGO_OS2ZERO.png" width="640" alt="OS/2 Zero (clone)">
</p>

<h1 align="center">OS2-0 (OS/2 Zero)</h1>

<p align="center"><b>Un clone d'OS/2 Warp 3 écrit entièrement en Pascal : du secteur d'amorce au Workplace Shell.</b></p>

OS2-0 est un système d'exploitation 32 bits qui reproduit OS/2 Warp 3 : un noyau multitâche protégé, les bibliothèques de l'API d'OS/2 (DOSCALLS, VIOCALLS, KBDCALLS, MOUCALLS, PMWIN, PMGPI, PMMERGE et une trentaine d'autres DLL, IFS compris), Presentation Manager et un bureau Workplace Shell avec ses dossiers d'objets, son LaunchPad et ses carnets de paramètres. Tout est écrit en Pascal, plus de 240 000 lignes, et compilé par **OS2PC**, le compilateur du projet, qui produit le secteur d'amorce, le chargeur, le noyau, les DLL et les programmes. OS2PC se compile aussi lui-même : OS2-0 peut donc reconstruire ses propres programmes avec Pascal Developer, son environnement de développement.

OS2-0 démarre d'un CD-ROM ou d'un disque dur, dans QEMU, VirtualBox (y compris au-dessus de Hyper-V) ou VMware.

<table>
	<tr>
		<td align="center"><img src="IMAGE/PMSHELL.png" width="400" alt="Le bureau Workplace Shell"><br><i>Le bureau (Workplace Shell) et ses dossiers d'objets</i></td>
		<td align="center"><img src="IMAGE/EXPLORATEUR.png" width="400" alt="Explorateur OS2-Zero"><br><i>Explorateur OS2-Zero, un explorateur à deux volets</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/WEB_GLADIR.png" width="400" alt="Navigateur Web"><br><i>Navigateur Web : HTML, CSS, JavaScript, HTTPS (TLS 1.3)</i></td>
		<td align="center"><img src="IMAGE/PASDEV.png" width="400" alt="Pascal Developer"><br><i>Pascal Developer : compiler et exécuter dans OS/2-0</i></td>
	</tr>
</table>

<h2>Ce qu'OS2-0 sait faire</h2>

<ul>
	<li><b>Noyau 32 bits</b> (OS2KRNL) : mode protégé, pagination, tâches préemptives, sessions plein écran et fenêtrées, chargeur de programmes et de DLL 32 bits (PE et LX), programmes 16 bits d'OS/2 1.x (NE), machine virtuelle DOS en mode V86 (Turbo Pascal 7, BGI, DPMI) et programmes Linux liés statiquement (ELF x86-64 et i386, couche ELFRUN).</li>
	<li><b>Systèmes de fichiers</b> : HPFS par défaut, NTFS en lecture, écriture et formatage pour partager ses fichiers avec Windows et Linux, FAT12, FAT16 et FAT32 sur disque dur et clé USB (FAT32.IFS : lecture, écriture, formatage et démarrage), FAT12 sur disquette, ISO 9660 sur CD-ROM, disque virtuel en mémoire ; pilotes IFS chargés par <code>IFS=</code> de CONFIG.SYS.</li>
	<li><b>Presentation Manager et Workplace Shell</b> : fenêtres, menus, contrôles, GPI, presse-papiers, glisser-déposer, raccourcis, modèles, LaunchPad, carnets Système, Souris, Pays et Langue ; de 640 × 480 en 16 couleurs (VGA) à 1024 × 768 en 16 millions de couleurs (VESA).</li>
	<li><b>Applications</b> : Explorateur OS2-Zero, Calculatrice, Paint (dessin bitmap), WorDium (traitement de texte : DOCX, PDF, GAT du MonsterBook, correcteur d'orthographe), Excelsior (tableur : XLC, XLS, XLSX, formules, graphiques), Outlink (courrier IMAP, POP3 et SMTP), Navigateur Web, Gestionnaire des tâches, Gestionnaire de périphériques, Audio numérique, Lecteur MP3, Notator for OS2-Zero, Essai OpenGL (OPENGL.DLL, OpenGL 1.1), Manette de jeu (manettes USB Xbox One et Series, ASUS ROG Raikiri Pro, Xbox 360 et HID : essai, informations, données brutes, vibrations ; pilote GAMEPAD.DLL), Caméra (caméras USB de la classe vidéo UVC comme l'Anker PowerConf C200 : aperçu en direct, formats, réglages, informations, essai, photos ; pilote CAMERA.DLL), Client FTP (FTP et SFTP), Client SSH (terminal xterm, SFTP, macros) et Connexion Bureau à distance (RDP vers Windows Server, TLS et NLA) du dossier Outils réseau, North Commander (gestionnaire de fichiers à deux panneaux d'après NC.PAS du dépôt NORTONCOMMANDER-0, touches de fonction en bas, visualiseur ASCII et hexadécimal), ScanDisk (vérification et correction des disques, balayage de surface, port de ScanDisk de Pasdows 95), Formatage (disquettes, partitions, espace libre, clés USB, disque virtuel : aperçu du disque cible et progression), Copie de disque (disquettes, partitions et fichiers images) et Outil de migration (OS/2-0 dans une image de disque IMG, VHD, VDI, VMDK ou QCOW2, dans le nuage Amazon Web Services et Oracle Cloud Infrastructure, ou sur une clé USB amorçable) du dossier Système OS2-Zero, Pascal Developer, Astromancie (interprétation de l'astrologie), Onirologie (interprétation des rêves) Générateur de mots croisés (d'après CROSSGEN du dépôt VIE) Générateur de Sodoku (d'après GSODOKU du dépôt VIE) Générateur de labyrinthe (d'après MAKEMAZE du dépôt VIE) et Générateur de Fractal (18 fractales prédéfinies), Test de conduite (simulateur de conduite vu du siège du conducteur : six voitures imaginaires, rétroviseur, circulation, police et radar), Flight (simulateur de vol porté de FLIGHT.PAS du dépôt AVIONIX : 222 avions, vue 3D, instruments, météo, pilote et décollage automatiques) du dossier Loisirs, Astronomie, Simulateur de planète, Anatomie 3D du système circulatoire, Table des éléments et Dessin de chimie du dossier Science, Maximilien CRM, Sample Accounting, Acrodoc (PDF), News Master, PresentPoint, Bloc-notes, Traducteur de langue (d'après ARGOS-TRANSLATE du dépôt VIE : 22 langues d'origine vers le français, l'anglais ou l'allemand) CorailDRAW (dessin vectoriel d'après CORELDRW du dépôt CloneDRAW) et PhotoEditor (retouche d'images d'après PSP du dépôt CloneDRAW : calques, filtres, rotation, 3D) du dossier Productivité, OS2-Zero Debugger (débogueur graphique dans l'esprit de Turbo Debugger), Web Developer (éditeur de pages Web HTML, ASP, PSP, PHP, CSS et JavaScript dans le genre de HomeSite), SQL Developer (PostgreSQL, MariaDB et MySQL, SQL Server en fichiers .MDF, tables dBASE, CSV, Clarion, Btrieve et MyISAM, dans l'esprit de SSMS), PascalFlow (flux d'automatisation dans l'esprit de Power Automate, enregistrés en Pascal), Visual Pascal (feuilles, contrôles et événements dans l'esprit de Visual Basic 6, programmes en Pascal compilés par OS2PC), Zero GW-BASIC (interpréteur GW-BASIC du dépôt GWBASIC-0 : mode texte, graphiques CGA et EGA, SOUND et PLAY), Pascal/4 Developer (environnement de développement de Pascal/4 : concepteur d'écrans et de formulaires, importation et conversion de programmes ABAP/4), Client GitHub et Client SVN du dossier Developer Kit (aussi dans Outils réseau), Serveur Web (HTTP, HTTPS, PSP, ASP et PHP, console dans le style d'IIS), Serveur Bureau à distance (RDP sur le port 3389, toujours chiffré par TLS et authentifié par NLA : le bureau d'OS/2-0 commandé depuis la Connexion Bureau à distance de Windows ou FreeRDP), Client IRC (Internet Relay Chat : canaux et conversations privées en onglets, TLS, SASL, couleurs de mIRC), Client Usenet (groupes de discussion NNTP : abonnements, articles en fils de discussion, MIME et pièces jointes, TLS, rédaction et réponses), Client Gopher (espace Gopher : menus, textes, recherches, téléchargements, signets), Serveur de jeux (comptes, salons, relais en temps réel des jeux à deux, statistiques et trophées cumulés des postes ; Blox se joue en ligne) et UniPascal Administration (installe et configure UniPascal, CRM et gestion d'entreprise en pages PSP sur une base Btrieve) du dossier Outils réseau, jeux (Solitaire Klondike, Échecs, Mahjongg, Sudoku, Othello, TileMan, Hex 2048, Backgammon, Poker, Billard, Dames, Yahtzee, Bataille navale, Puissance 4, Soko-Ban, Baccarat, Tours de Hanoï, Baby, 421, Mille-pattes, Astéroïde, Badugi, Tic-Tac-Toe, Baseball, Excavateur, Machine à boule, Barbu, Casse-Brique, Bataille, Invasion de l'espace, FreeCell, Commandement des missiles, L25, Bubble Shooter, BlackJack, Blox, Golf, Grenouille, Bonhomme pendu, Lights, Alunissage, Boston, Cannonball, Bingo, Craps, Roulette, Xiangqi, Le Plombier, Tic-Tac-Toe 3D, Patience, Soccer, Loto 7/47, Anagramme, Aviation de 1942, Keno, Coureur de filons, Casse-tête de flèches, Les bulles du marsien, Globule blanc) avec la banderole des trophées du dossier Jeux et Statistiques de jeu (pointages, trophées d'or, d'argent et de bronze gardés par GAMERS.DLL), fenêtres OS/2 et DOS, les commandes d'OS/2 (CMD.EXE, CHKDSK, FORMAT, XCOPY, MODE, TREE…).</li>
	<li><b>Matériel</b> : disques IDE et ATAPI, clés USB par le BIOS (INT 13h : écrire OS/2-0 sur une clé et en démarrer), lecteur de disquettes, cartes son (Sound Blaster, AC'97, AudioPCI), réseau (Intel PRO/1000, AMD PCnet) avec pile TCP/IP, DHCP, DNS et TLS ; outils invités de VirtualBox et de VMware (souris absolue, écran redimensionnable).</li>
	<li><b>Console série</b> (COM1, pour la <b>console série d'AWS EC2</b> ou tout terminal VT100/xterm) : une invite CMD.EXE s'ouvre à la première touche reçue, sans aucun port réseau ; pilote par interruptions qui ne coûte rien tant que le port ne sert pas.</li>
	<li><b>Virtualisation</b> : machines virtuelles de VirtualBox (.vbox, VHD, VDI) exécutées directement sur le processeur par <b>AMD-V</b> (SVM et tables imbriquées NPT), <b>Intel VT-x</b> (VMX, EPT, invité sans restriction) ou, à défaut, le <b>mode virtuel 8086</b> du 80386 ; MS-DOS 6.22 y démarre ; installation de MSDOS-0, UNIX-0, OS2-Zero et Pasdows95 à partir de leur image ISO téléchargée de GitHub (CD-ROM El Torito, IDE ATA/ATAPI, VGA planaire émulé).</li>
	<li><b>Installation</b> graphique dans le style de Warp 3, sur une partition HPFS, NTFS ou FAT32, en quarante-neuf langues, chacune dans son écriture (dont le japonais, le chinois, le coréen, le russe, l'arabe, le grec, l'hébreu, le thaï, le vietnamien, neuf écritures de l'Inde, l'irlandais et le maltais) ; le bureau et le LaunchPad parlent les mêmes langues et en changent aussitôt.</li>
</ul>

<h2>Documentation : le wiki d'OS2-Zero</h2>

La documentation complète d'OS2-Zero, partie par partie et avec les captures d'écran, est dans le <b><a href="https://github.com/gladir/OS2-0/wiki/">wiki du dépôt</a></b>. Elle est écrite dans le dossier <a href="WIKI">WIKI</a> et publiée automatiquement dans le wiki à chaque mise à jour de la branche <code>main</code> (<a href=".github/workflows/publish-wiki.yml">.github/workflows/publish-wiki.yml</a>).

<table>
	<tr><th>Partie</th><th>Pages du wiki</th></tr>
	<tr><td>Démarrer</td><td><a href="https://github.com/gladir/OS2-0/wiki/Home">Accueil et sommaire</a> · <a href="https://github.com/gladir/OS2-0/wiki/Installation">Installation</a> · <a href="https://github.com/gladir/OS2-0/wiki/Construction">Construction et compilateur OS2PC</a></td></tr>
	<tr><td>Architecture</td><td><a href="https://github.com/gladir/OS2-0/wiki/Architecture">Vue d'ensemble</a> · <a href="https://github.com/gladir/OS2-0/wiki/Amorce-et-noyau">Amorce et noyau</a> · <a href="https://github.com/gladir/OS2-0/wiki/Syst%C3%A8mes-de-fichiers">Systèmes de fichiers</a> · <a href="https://github.com/gladir/OS2-0/wiki/Biblioth%C3%A8ques-du-syst%C3%A8me">Bibliothèques du système</a> · <a href="https://github.com/gladir/OS2-0/wiki/Presentation-Manager">Presentation Manager</a> · <a href="https://github.com/gladir/OS2-0/wiki/Workplace-Shell">Workplace Shell</a> · <a href="https://github.com/gladir/OS2-0/wiki/R%C3%A9seau">Réseau</a> · <a href="https://github.com/gladir/OS2-0/wiki/Mat%C3%A9riel-et-multim%C3%A9dia">Matériel et multimédia</a> · <a href="https://github.com/gladir/OS2-0/wiki/Compatibilit%C3%A9-et-virtualisation">Compatibilité et virtualisation</a></td></tr>
	<tr><td>Commandes</td><td><a href="https://github.com/gladir/OS2-0/wiki/Commandes">CMD.EXE, tubes, redirections, Bash et la liste des commandes</a></td></tr>
	<tr><td>Programmes</td><td><a href="https://github.com/gladir/OS2-0/wiki/Programmes">Vue des dossiers</a> · <a href="https://github.com/gladir/OS2-0/wiki/Applications-principales">Applications principales</a> · <a href="https://github.com/gladir/OS2-0/wiki/Programmes-Syst%C3%A8me">Système OS2-Zero</a> · <a href="https://github.com/gladir/OS2-0/wiki/Programmes-Productivit%C3%A9">Productivité</a> · <a href="https://github.com/gladir/OS2-0/wiki/Programmes-Jeux">Jeux</a> · <a href="https://github.com/gladir/OS2-0/wiki/Programmes-Multim%C3%A9dia">Multimédia</a> · <a href="https://github.com/gladir/OS2-0/wiki/Programmes-Loisirs">Loisirs</a> · <a href="https://github.com/gladir/OS2-0/wiki/Programmes-Science">Science</a> · <a href="https://github.com/gladir/OS2-0/wiki/Programmes-Technologie">Technologie</a> · <a href="https://github.com/gladir/OS2-0/wiki/Programmes-Developer-Kit">Developer Kit</a> · <a href="https://github.com/gladir/OS2-0/wiki/Programmes-Outils-r%C3%A9seau">Outils réseau</a> · <a href="https://github.com/gladir/OS2-0/wiki/Serveurs">Serveurs</a> · <a href="https://github.com/gladir/OS2-0/wiki/Programmes-Outils-IA">Outils IA</a></td></tr>
	<tr><td>Référence</td><td><a href="https://github.com/gladir/OS2-0/wiki/Liste-des-fichiers">Liste des fichiers</a></td></tr>
</table>

<table>
	<tr>
		<td align="center"><img src="IMAGE/ARCHITECTURE.png" width="400" alt="Architecture, vue d'ensemble"><br><i>L'application Architecture : 29 schémas du système</i></td>
		<td align="center"><img src="IMAGE/JEUX.png" width="400" alt="Le dossier Jeux"><br><i>Le dossier Jeux et ses jeux de Presentation Manager</i></td>
	</tr>
</table>

<h2>Essayer OS2-0</h2>

Construire les images (Free Pascal) puis démarrer le CD-ROM dans QEMU :

<pre>KERNEL/BUILD.sh
qemu-system-i386 -m 64 -cdrom IMAGE/OS2CD.ISO -boot d</pre>

Installer sur un disque dur, puis démarrer depuis le disque :

<pre>qemu-img create -f raw disque.img 300M
qemu-system-i386 -m 64 -cdrom IMAGE/OS2INST.ISO -hda disque.img -boot d
qemu-system-i386 -m 64 -hda disque.img</pre>

Sous Windows, <code>KERNEL\BUILD.BAT</code> fait la même construction. La documentation complète d'OS2-0 est dans le <a href="https://github.com/gladir/OS2-0/wiki">wiki</a> ; un résumé en texte, <a href="IMAGE/LISEZMOI.TXT">IMAGE/LISEZMOI.TXT</a>, est copié sur le CD-ROM.

Les conventions du projet (langue, un programme par fichier Pascal, OS2PC, intégration au bureau et à l'installation, documentation toujours complétée, essais dans QEMU) sont décrites dans <a href="CLAUDE.md">CLAUDE.md</a>, à lire avant de contribuer.

<h2>Installation sur un disque dur (INSTALL.PAS, CD-ROM IMAGE/OS2INST.ISO)</h2>

Le fichier <b>INSTALL.PAS</b> est le programme OS/2 <b>INSTALL.EXE</b>, le programme d'installation graphique d'OS/2-0, à l'apparence de l'installation d'OS/2 Warp 3 (fenêtres de Presentation Manager sur fond turquoise). Le nouveau CD-ROM <b>IMAGE/OS2INST.ISO</b> contient les mêmes fichiers que <b>IMAGE/OS2CD.ISO</b>, avec le CONFIG.SYS de <b>IMAGE/INSTALL</b> (<code>PROTSHELL=C:\INSTALL.EXE</code>) : il démarre directement dans l'installation. Une fois OS/2-0 installé, l'ordinateur démarre du disque dur, sans CD-ROM, et la partition HPFS devient l'unité C:.

<img width="640" height="480" alt="OS/2-0 : installation, page Bienvenue" src="IMAGE/INSTALL_BIENVENUE.png" />
<img width="640" height="480" alt="OS/2-0 : installation, page Configuration du système (avec le choix de la langue)" src="IMAGE/INSTALL_CONFIG.png" />

<b>Fichiers oubliés (corrigé)</b> : INSTALL.EXE ne retenait que les 200 premiers fichiers de la racine du CD-ROM, qui en compte maintenant plus de 230 ; les derniers dans l'ordre alphabétique (WEBDEV.EXE, <b>WEBSRV.EXE</b>, WGET.EXE, WORDIUM.EXE, XCOPY.EXE, XIANGQI.EXE, YATHZEE.EXE…) n'étaient pas copiés, sans message (UniPascal Administration disait alors « Serveur Web introuvable (WEBSRV.EXE) »). La liste en garde maintenant 1 024 ; l'essai de régression vérifie ces fichiers sur le disque installé.

<table>
	<tr><th>Étape</th><th>Rôle</th></tr>
	<tr><td>Bienvenue</td><td>Installation facile (premier disque dur : partition HPFS existante, ou tout l'espace libre ; choix par défaut) ou avancée ; Quitter redémarre l'ordinateur.</td></tr>
	<tr><td>Configuration du système</td><td>Le tableau de bord de Warp 3 : pays, clavier, <b>langue</b> (nouveau, français par défaut), souris, ports série, affichage principal (VGA 640 x 480 ou un mode VESA : <code>SET PMRESOLUTION=</code>), affichage secondaire, gestion de l'alimentation, PCMCIA, CD-ROM, imprimante, multimédia, SCSI. Un clic sur l'icône (ou le titre) d'un choix ouvre la liste de ses valeurs ; les champs à flèches changent de valeur. L'assistant change aussitôt de langue (français, anglais, allemand, espagnol, italien, albanais, portugais, suédois, danois, japonais, chinois, coréen, russe, arabe, roumain), le pays et le clavier suivent.</td></tr>
	<tr><td>Partitionnement du disque dur</td><td>Comme FDISK : disques IDE (modèle, taille), partitions principales et espaces libres ; création d'une partition HPFS (07h) dont on donne la taille en Mo (alignée sur 1 Mo, après les 4 premiers Mo du disque), suppression (après confirmation), choix de la partition. La table est écrite au secteur 0 du disque.</td></tr>
	<tr><td>Formatage</td><td><b>HPFS</b> (choix par défaut, le système de fichiers d'OS/2, par HPFS.IFS : FS_FSCTL 8000h) ou <b>NTFS</b> (par NTFS.IFS : KrnDiskCtl 11 ; les fichiers se partagent alors facilement avec Windows et Linux) ou <b>FAT32</b> (par FAT32.IFS : KrnDiskCtl 11 ; partition de type 0Ch, lisible par DOS, Windows et Linux ; <code>INSTALL /FAT32</code> ou <code>SET INSTALL_FS=FAT32</code>), avec le nom du volume ; « Ne pas formater » garde les fichiers d'une partition HPFS, NTFS ou FAT32 existante (réinstallation). <code>SET INSTALL_FS=NTFS</code> dans le CONFIG.SYS du CD-ROM d'installation fait de NTFS le choix initial (et le choix de l'installation facile).</td></tr>
	<tr><td>Composants</td><td>Système de base et Presentation Manager (obligatoire), bureau et LaunchPad (sinon <code>PROTSHELL=C:\CMD.EXE</code>), utilitaires, programmes d'essai TEST*.EXE, disque virtuel de 4 Mo (les applications, dont celles des dossiers Science et Productivité, sont toujours installées), jeux (Solitaire - Klondike, Échecs, Mahjongg, Sudoku, Othello, TileMan, Hex 2048, Backgammon, Poker, Billard, Dames, Yahtzee, Bataille navale, Puissance 4, Soko-Ban, Baccarat, Tours de Hanoï, Baby, 421, Mille-pattes, Astéroïde, Badugi, Tic-Tac-Toe, Baseball, Excavateur, Machine à boule, Barbu, Casse-Brique, Bataille, Invasion de l'espace, FreeCell, Commandement des missiles, L25, Bubble Shooter, BlackJack, Blox, Golf, Grenouille, Bonhomme pendu, Lights, Alunissage, Boston, Cannonball, Bingo, Craps, Roulette, Xiangqi, Le Plombier, Tic-Tac-Toe 3D, Patience, Soccer, Loto 7/47, Anagramme, Aviation de 1942, Keno, Coureur de filons, Casse-tête de flèches, Les bulles du marsien) et loisirs (Astromancie, Onirologie et son récit d'exemple REVE.TXT), multimédia (Audio numérique, Lecteur MP3 et son morceau d'exemple, Notator for OS2-Zero et ses exemples, MDM.DLL, Manette de jeu, pilotes des cartes son, sons), réseau TCP/IP (TCPIP32.DLL, E1000.DLL, PCNET.DLL, ENA.DLL, XENNET.DLL, IFCONFIG, IPCONFIG, PING, HOST, WGET, CURL, Outlink) ; espace nécessaire et espace disponible.</td></tr>
	<tr><td>Transfert des fichiers</td><td>Barre de progression aux logos OS/2, fichier courant ; copie des fichiers du CD-ROM, création de C:\DESKTOP et C:\AIDE, CONFIG.SYS du disque dur (<code>IFS=C:\HPFS.IFS /CACHE:64 /AUTOCHECK:C</code>, <code>SET LANGUAGE=</code>, <code>COUNTRY=</code>, <code>DEVINFO=KBD,...</code>, <code>SET PMRESOLUTION=</code>...), zone d'amorçage et secteur d'amorce principal.</td></tr>
	<tr><td>Fin</td><td>Retirer le CD-ROM puis Redémarrer (les tampons des volumes sont vidés, puis remise à zéro par le contrôleur du clavier).</td></tr>
</table>

<img width="640" height="480" alt="OS/2-0 : installation, partitionnement du disque dur" src="IMAGE/INSTALL_DISQUE.png" />
<img width="640" height="480" alt="OS/2-0 : installation, transfert des fichiers" src="IMAGE/INSTALL_COPIE.png" />

Démarrage du disque dur : le secteur d'amorce principal (<b>KERNEL/HDBOOT.ASM</b>, assemblé une fois et recopié dans le tableau MbrCode de INSTALL.PAS) cherche la partition active, lit le répertoire de la <b>zone d'amorçage</b> (secteur 1 du disque : <code>OS20BOOT</code>, puis des entrées nom, LBA, taille) et charge OS2LDR en 2000:0000 ; la zone d'amorçage (secteurs 1 à 8191, avant la première partition) contient OS2LDR, OS2KRNL et HPFS.IFS. OS2LDR lit alors des secteurs de 512 octets au lieu de 2048, charge le noyau et recopie HPFS.IFS en 00600000h ; le bloc d'information d'amorçage reçoit <code>'HD'</code> (+34h), le début de la partition active (+38h) et l'adresse de HPFS.IFS (+40h). Le noyau charge ce pilote depuis la mémoire, monte la partition active en <b>C:</b> (HPFS), puis lit C:\CONFIG.SYS et les DLL sur le disque ; le lecteur de CD-ROM n'est plus nécessaire. Nouvelle API du noyau <b>KrnDiskCtl</b> (disques IDE : description, lecture et écriture de secteurs, formatage et montage d'une partition, démontage, vidage des tampons, redémarrage) et <b>SetEnvironmentVariableA</b> (environnement du système).

<pre>qemu-img create -f raw disque.img 300M
qemu-system-i386 -m 64 -cdrom IMAGE/OS2INST.ISO -hda disque.img -boot d
qemu-system-i386 -m 64 -hda disque.img</pre>

<b>Formatage des disques de plus de 256 Mo (corrigé)</b> : sur un disque de 300 Mo ou plus, l'installation s'arrêtait sur « Le formatage a échoué (erreur 31) » ; le noyau écrivait dans son journal « SYS1719: formatage de E: impossible (erreur 29) ». La cause n'était pas une limite de taille de HPFS.IFS : après chaque écriture, le pilote IDE du noyau envoie au disque la commande <b>CACHE FLUSH</b> (E7h). Il attendait la fin de ce vidage pendant au plus un million de lectures du registre d'état, une durée qui n'était pas mesurée. Un vidage peut durer plusieurs secondes (jusqu'à 30 s selon la norme ATA ; dans QEMU, c'est un <code>fsync</code> du fichier image). L'écriture était alors comptée comme ratée (erreur 29, « write fault »). Le formatage écrit la bitmap de chaque bande de 8 Mo : plus le disque est gros, plus il y a de vidages et plus l'échec devient probable (ici, la bitmap de la bande 7). Le noyau attend maintenant à la minuterie (<code>HdWaitMs</code> : 5 s pour la fin de l'écriture, 30 s pour le vidage) ; le pilote AHCI a la même garde de 30 s pour ses commandes. Essai : installation complète (<code>INSTALL /AUTO</code>) sur un disque de 400 Mo dans QEMU, puis démarrage du disque.


<h2>Construction</h2>

Tout OS2-Zero est compilé par <b>OS2PC</b> (<code>TOOLS/OS2PC.PAS</code>), le compilateur Pascal du projet ; Free Pascal ne sert qu'à construire les outils hôtes (OS2PC, MAKEISO, MKPAK, IPFC, MKZEXE). Sous Linux :

<pre>W=/chemin/de/travail bash KERNEL/BUILD.sh</pre>

Sous Windows, <code>KERNEL\BUILD.BAT</code> fait la même construction. Le script écrit <code>IMAGE/OS2CD.ISO</code>, <code>IMAGE/OS2INST.ISO</code> et <code>IMAGE/SYSTEM/</code>. Pour compiler un seul programme : <code>$W/os2pc -Q FICHIER.PAS $W/cd/NOM.EXE</code>. Les détails (options d'OS2PC, programmes compressés) sont dans la page <a href="https://github.com/gladir/OS2-0/wiki/Construction">Construction</a> du wiki.

<h2>Licence</h2>
<ul>
 <li>Le code source est publié sous la licence <a href="https://github.com/gladir/OS2-0/blob/main/LICENSE">MIT</a>.</li>
 <li>Le paquet original est publié sous la licence <a href="https://github.com/gladir/OS2-0/blob/main/LICENSE">MIT</a>.</li>
</ul>
