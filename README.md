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
	<li><b>Noyau 32 bits</b> (OS2KRNL) : mode protégé, pagination, tâches préemptives, sessions plein écran et fenêtrées, chargeur de programmes et de DLL 32 bits (PE et LX), programmes 16 bits d'OS/2 1.x (NE) et machine virtuelle DOS en mode V86 (Turbo Pascal 7, BGI, DPMI).</li>
	<li><b>Systèmes de fichiers</b> : HPFS par défaut, NTFS en lecture, écriture et formatage pour partager ses fichiers avec Windows et Linux, FAT12, FAT16 et FAT32 sur disque dur et clé USB (FAT32.IFS : lecture, écriture, formatage et démarrage), FAT12 sur disquette, ISO 9660 sur CD-ROM, disque virtuel en mémoire ; pilotes IFS chargés par <code>IFS=</code> de CONFIG.SYS.</li>
	<li><b>Presentation Manager et Workplace Shell</b> : fenêtres, menus, contrôles, GPI, presse-papiers, glisser-déposer, raccourcis, modèles, LaunchPad, carnets Système, Souris, Pays et Langue ; de 640 × 480 en 16 couleurs (VGA) à 1024 × 768 en 16 millions de couleurs (VESA).</li>
	<li><b>Applications</b> : Explorateur OS2-Zero, Calculatrice, Paint (dessin bitmap), WorDium (traitement de texte : DOCX, PDF, GAT du MonsterBook, correcteur d'orthographe), Excelsior (tableur : XLC, XLS, XLSX, formules, graphiques), Outlink (courrier IMAP, POP3 et SMTP), Navigateur Web, Gestionnaire des tâches, Gestionnaire de périphériques, Audio numérique, Lecteur MP3, Notator for OS2-Zero, Essai OpenGL (OPENGL.DLL, OpenGL 1.1), Manette de jeu (manettes USB Xbox One et Series, ASUS ROG Raikiri Pro, Xbox 360 et HID : essai, informations, données brutes, vibrations ; pilote GAMEPAD.DLL), Caméra (caméras USB de la classe vidéo UVC comme l'Anker PowerConf C200 : aperçu en direct, formats, réglages, informations, essai, photos ; pilote CAMERA.DLL), Client FTP (FTP et SFTP), Client SSH (terminal xterm, SFTP, macros) et Connexion Bureau à distance (RDP vers Windows Server, TLS et NLA) du dossier Outils réseau, North Commander (gestionnaire de fichiers à deux panneaux d'après NC.PAS du dépôt NORTONCOMMANDER-0, touches de fonction en bas, visualiseur ASCII et hexadécimal), ScanDisk (vérification et correction des disques, balayage de surface, port de ScanDisk de Pasdows 95), Formatage (disquettes, partitions, espace libre, clés USB, disque virtuel : aperçu du disque cible et progression), Copie de disque (disquettes, partitions et fichiers images) et Outil de migration (OS/2-0 dans une image de disque IMG, VHD, VDI, VMDK ou QCOW2, dans le nuage Amazon Web Services et Oracle Cloud Infrastructure, ou sur une clé USB amorçable) du dossier Système OS2-Zero, Pascal Developer, Astromancie (interprétation de l'astrologie), Onirologie (interprétation des rêves) Générateur de mots croisés (d'après CROSSGEN du dépôt VIE) Générateur de Sodoku (d'après GSODOKU du dépôt VIE) Générateur de labyrinthe (d'après MAKEMAZE du dépôt VIE) et Générateur de Fractal (18 fractales prédéfinies), Test de conduite (simulateur de conduite vu du siège du conducteur : six voitures imaginaires, rétroviseur, circulation, police et radar), Flight (simulateur de vol porté de FLIGHT.PAS du dépôt AVIONIX : 222 avions, vue 3D, instruments, météo, pilote et décollage automatiques) du dossier Loisirs, Astronomie, Simulateur de planète, Anatomie 3D du système circulatoire, Table des éléments et Dessin de chimie du dossier Science, Maximilien CRM, Sample Accounting, Acrodoc (PDF), News Master, PresentPoint, Bloc-notes, Traducteur de langue (d'après ARGOS-TRANSLATE du dépôt VIE : 22 langues d'origine vers le français, l'anglais ou l'allemand) CorailDRAW (dessin vectoriel d'après CORELDRW du dépôt CloneDRAW) et PhotoEditor (retouche d'images d'après PSP du dépôt CloneDRAW : calques, filtres, rotation, 3D) du dossier Productivité, OS2-Zero Debugger (débogueur graphique dans l'esprit de Turbo Debugger), Web Developer (éditeur de pages Web HTML, ASP, PSP, PHP, CSS et JavaScript dans le genre de HomeSite), SQL Developer (PostgreSQL, MariaDB et MySQL, SQL Server en fichiers .MDF, tables dBASE, CSV, Clarion, Btrieve et MyISAM, dans l'esprit de SSMS), PascalFlow (flux d'automatisation dans l'esprit de Power Automate, enregistrés en Pascal), Visual Pascal (feuilles, contrôles et événements dans l'esprit de Visual Basic 6, programmes en Pascal compilés par OS2PC), GW-BASIC (interpréteur GW-BASIC du dépôt GWBASIC-0 : mode texte, graphiques CGA et EGA, SOUND et PLAY), Pascal/4 Developer (environnement de développement de Pascal/4 : concepteur d'écrans et de formulaires, importation et conversion de programmes ABAP/4), Client GitHub et Client SVN du dossier Developer Kit (aussi dans Outils réseau), Serveur Web (HTTP, HTTPS, PSP, ASP et PHP, console dans le style d'IIS), Serveur Bureau à distance (RDP sur le port 3389, toujours chiffré par TLS et authentifié par NLA : le bureau d'OS/2-0 commandé depuis la Connexion Bureau à distance de Windows ou FreeRDP), Client IRC (Internet Relay Chat : canaux et conversations privées en onglets, TLS, SASL, couleurs de mIRC), Client Usenet (groupes de discussion NNTP : abonnements, articles en fils de discussion, MIME et pièces jointes, TLS, rédaction et réponses), Client Gopher (espace Gopher : menus, textes, recherches, téléchargements, signets), Serveur de jeux (comptes, salons, relais en temps réel des jeux à deux, statistiques et trophées cumulés des postes ; Blox se joue en ligne) et UniPascal Administration (installe et configure UniPascal, CRM et gestion d'entreprise en pages PSP sur une base Btrieve) du dossier Outils réseau, jeux (Solitaire Klondike, Échecs, Mahjongg, Sudoku, Othello, TileMan, Hex 2048, Backgammon, Poker, Billard, Dames, Yahtzee, Bataille navale, Puissance 4, Soko-Ban, Baccarat, Tours de Hanoï, Baby, 421, Mille-pattes, Astéroïde, Badugi, Tic-Tac-Toe, Baseball, Excavateur, Machine à boule, Barbu, Casse-Brique, Bataille, Invasion de l'espace, FreeCell, Commandement des missiles, L25, Bubble Shooter, BlackJack, Blox, Golf, Grenouille, Bonhomme pendu, Lights, Alunissage, Boston, Cannonball, Bingo, Craps, Roulette, Xiangqi, Le Plombier, Tic-Tac-Toe 3D, Patience, Soccer, Loto 7/47, Anagramme, Aviation de 1942, Keno, Coureur de filons, Casse-tête de flèches, Les bulles du marsien, Globule blanc) avec la banderole des trophées du dossier Jeux et Statistiques de jeu (pointages, trophées d'or, d'argent et de bronze gardés par GAMERS.DLL), fenêtres OS/2 et DOS, les commandes d'OS/2 (CMD.EXE, CHKDSK, FORMAT, XCOPY, MODE, TREE…).</li>
	<li><b>Matériel</b> : disques IDE et ATAPI, clés USB par le BIOS (INT 13h : écrire OS/2-0 sur une clé et en démarrer), lecteur de disquettes, cartes son (Sound Blaster, AC'97, AudioPCI), réseau (Intel PRO/1000, AMD PCnet) avec pile TCP/IP, DHCP, DNS et TLS ; outils invités de VirtualBox et de VMware (souris absolue, écran redimensionnable).</li>
	<li><b>Console série</b> (COM1, pour la <b>console série d'AWS EC2</b> ou tout terminal VT100/xterm) : une invite CMD.EXE s'ouvre à la première touche reçue, sans aucun port réseau ; pilote par interruptions qui ne coûte rien tant que le port ne sert pas.</li>
	<li><b>Virtualisation</b> : machines virtuelles de VirtualBox (.vbox, VHD, VDI) exécutées directement sur le processeur par <b>AMD-V</b> (SVM et tables imbriquées NPT), <b>Intel VT-x</b> (VMX, EPT, invité sans restriction) ou, à défaut, le <b>mode virtuel 8086</b> du 80386 ; MS-DOS 6.22 y démarre ; installation de MSDOS-0, UNIX-0, OS2-Zero et Pasdows95 à partir de leur image ISO téléchargée de GitHub (CD-ROM El Torito, IDE ATA/ATAPI, VGA planaire émulé).</li>
	<li><b>Installation</b> graphique dans le style de Warp 3, sur une partition HPFS, NTFS ou FAT32, en six langues.</li>
</ul>

<h2>Essayer OS2-0</h2>

Construire les images (Free Pascal) puis démarrer le CD-ROM dans QEMU :

<pre>KERNEL/BUILD.sh
qemu-system-i386 -m 64 -cdrom IMAGE/OS2CD.ISO -boot d</pre>

Installer sur un disque dur, puis démarrer depuis le disque :

<pre>qemu-img create -f raw disque.img 300M
qemu-system-i386 -m 64 -cdrom IMAGE/OS2INST.ISO -hda disque.img -boot d
qemu-system-i386 -m 64 -hda disque.img</pre>

Sous Windows, <code>KERNEL\BUILD.BAT</code> fait la même construction. La documentation complète d'OS2-0 est dans <a href="IMAGE/LISEZMOI.TXT">IMAGE/LISEZMOI.TXT</a>, également copiée sur le CD-ROM.

Les conventions du projet (langue, un programme par fichier Pascal, OS2PC, intégration au bureau et à l'installation, documentation toujours complétée, essais dans QEMU) sont décrites dans <a href="CLAUDE.md">CLAUDE.md</a>, à lire avant de contribuer.

<h2>Liste des fichiers</h2>

Voici la liste des différents fichiers proposés dans OS2-0 :

<table>
		<tr>
			<th>Nom</th>
			<th>Description</th>	
		</tr>
		<tr>
		 	<td><b>APPEND.PAS</b></td>
			<td>Cette commande permet d'ouvrir des fichiers quelconque se trouvant dans les répertoires spécifiés comme s'il s'agissait du répertoire courant.</td>
		</tr>
		<tr>
			<td><b>ASSIGN.PAS</b></td>
			<td>Cette commande permet de créer un disque virtuel à partir d'un autre disque.</td>
		</tr>
		<tr>
			<td><b>ATTRIB.PAS</b></td>
			<td>Cette commande permet de demander ou de changer les attributs d'un fichier.</td>
		</tr>
		<tr>
			<td><b>BACKUP.PAS</b></td>
			<td>Cette commande permet de sauvegarder des fichiers sur disquettes (A:, plusieurs disquettes au besoin, un fichier trop gros est coupé) ou dans le répertoire \BACKUP d'une unité de disque dur, au format BACKUP.nnn / CONTROL.nnn de DOS 3.3 et d'OS/2 (/S, /M, /A, /D:, /T:, /F:, /L).</td>
		</tr>
		<tr>
			<td><b>BROWSER.PAS</b></td>
			<td>Navigateur Web de Presentation Manager avec l'apparence d'OS/2 Warp 3 (adapté du BROWSER.PAS de DEV-COOLS) : HTML, CSS, JavaScript, images GIF, PNG, JPEG et BMP, code source, codes QR, menu contextuel et outils de développement F12 (Inspecteur, Débogueur, Éditeur de style, Console, Réseau). Depuis 2026 : rendu CSS 2, moteur JavaScript Jx (ECMAScript 2025) et cookies RFC 6265 repris du BROWSER.PAS de Pasdows95, sans jamais geler le bureau.</td>
		</tr>
		<tr>
			<td><b>CACHE.PAS</b></td>
			<td>Cette commande permet de régler l'antémémoire du système de fichiers HPFS : écriture différée (<code>/LAZY:ON|OFF</code>), âge maximal des tampons (<code>/MAXAGE:</code>), délais d'inactivité du disque et des tampons (<code>/DISKIDLE:</code>, <code>/BUFFERIDLE:</code>, 500 ms par défaut) ; sans paramètre, elle affiche les réglages et les statistiques (lectures trouvées, secteurs à écrire, démon d'écriture).</td>
		</tr>
		<tr>
			<td><b>CALC.PAS</b></td>
			<td>Calculatrice de Presentation Manager (bureau → Productivité), portée de celle de Pasdows 95 vers l'API d'OS/2 (PMWIN, PMGPI) et l'apparence de Warp 3 : mode Standard, mémoire, presse-papiers de PM.</td>
		</tr>
		<tr>
			<td><b>CHKDSK.PAS</b></td>
			<td>Cette commande permet de vérifier le disque : analyse des unités FAT12, FAT16, FAT32, HPFS et NTFS (moteur de ScanDisk de Pasdows 95) et correction des erreurs par le pilote du volume avec /F.</td>
		</tr>		
		<tr>
			<td><b>CMD.PAS</b></td>
			<td>Cette commande permet de lancer l'interpréteur de commande OS/2. Il s'agit d'un équivalent du CMD de OS/2.</td>
		</tr>  
		<tr>
			<td><b>COMMAND.PAS</b></td>
			<td>Logiciel clone d'un <i>COMMAND.COM</i> du système d'exploitation <a href="https://www.gladir.com/OS/DOS/intro.htm"><i>DOS</i></a>.</td>
		</tr>
		<tr>
			<td><b>COMP.PAS</b></td>
			<td>Cette commande permet de comparer deux fichiers. Cette commande est un equivalent du <a href="https://www.gladir.com/OS/PCDOS/intro.htm">PC-DOS</a> ou <a href="https://www.gladir.com/OS/MSDOS/intro.htm">MS-DOS</a>.</td>
		</tr>
		<tr>
			<td><b>COPYDISK.PAS</b></td>
			<td>Copie de disque (dossier Système OS2-Zero du bureau, menu « Copier le disque... » des lecteurs) : copie secteur par secteur d'une disquette, d'une partition de disque dur ou de clé USB, ou d'un fichier image vers une autre unité ou un fichier image, avec un seul lecteur de disquettes (changement de disquette), vérification de la copie et progression sans figer le bureau.</td>
		</tr>
		<tr>
			<td><b>CREATEDD.PAS</b></td>
			<td>Cette commande permet de préparer une disquette de vidage (<code>CREATEDD A:</code>) : étiquette DUMP DISK 1 et fichier DUMPDATA.001 qui occupe tout l'espace libre en amas consécutifs, avec un en-tête signé 'OS2ZDUMP'.</td>
		</tr>
		<tr>
			<td><b>CURL.PAS</b></td>
			<td>Cette commande transfère une URL (<b>http://</b> et <b>https://</b>), comme la commande curl de Windows 10 : -o, -O, -I, -i, -X, -d, -H, -A, -L, -s, -v, -f, -x (proxy, ou <code>SET HTTPS_PROXY</code>/<code>HTTP_PROXY</code>). Elle est portée de Pasdows 95 : WININET y est remplacé par TCPIP32.DLL et TLS32.DLL (HTTP/1.1, corps « chunked », tunnel CONNECT).</td>
		</tr>
		<tr>
			 <td><b>DEBUG.PAS</b></td>
			 <td>Cette commande permet de deboguer un programme.</td>
		</tr>
		<tr>
			<td><b>DISKCOMP.PAS</b></td>
			<td>Cette commande permet de comparer des disquettes ou des images.</td>
		</tr>		
		<tr>
		    	<td><b>DISKCOPY.PAS</b></td>
		    	<td>Cette commande permet de copier des disquettes ou des images.</td>
		</tr>	
		<tr>
			<td><b>DOSKEY.PAS</b></td>
			<td>Cette commande permet de charger le programme DOSKEY.</td>
		</tr>
		<tr>
			<td><b>EDLIN.PAS</b></td>
			<td>Cette commande permet de lancer l'éditeur en ligne de commande.</td>
		</tr>
		<tr>
			<td><b>EXE2BIN.PAS</b></td>
			<td>Cette commande permet de convertir un fichier EXE en binaire (COM).</td>
		</tr>
		<tr>
			<td><b>EXPLORER.PAS</b></td>
			<td>Explorateur OS2-Zero : explorateur de fichiers à deux volets dans le style de Windows 95 (arbre des dossiers, Grandes icônes ou Détails, barre d'état, Connecter un lecteur réseau), porté de l'Explorateur Pasdows ; application de Presentation Manager indépendante (bureau → Productivité, menu contextuel du bureau).</td>
		</tr>
		<tr>
			<td><b>FDISK.PAS</b></td>
			<td>Cette commande permet de gérer les partitions d'un disque dur ou d'un fichier image de disque (créer, supprimer, activer, afficher, effacer la table), en menu interactif ou en ligne de commande (<code>list</code>, <code>create</code>, <code>delete</code>, <code>activate</code>, <code>init</code>, <code>image</code>, <code>/DISK:n</code>). Importée de MSDOS-0, elle passe par le noyau (<code>KrnDiskCtl</code>) au lieu de l'INT 13h du BIOS.</td>
		</tr>
		<tr>
			<td><b>FDISKPM.PAS</b></td>
			<td>Partitionnement des disques (dossier Système OS2-Zero du bureau) : outil graphique de partitionnement dans l'esprit du FDISKPM d'OS/2, avec les menus et l'apparence de Warp 3 : liste des disques, barre du disque à l'échelle avec la couleur de chaque type, table des partitions (unité, état, type, début, taille, nom du volume), création, suppression, partition amorçable, changement de type, montage, formatage par l'application Formatage, changements appliqués aussitôt ou enregistrés en une fois.</td>
		</tr>
		<tr>
			<td><b>FIND.PAS</b></td>
			<td>Cette commande permet de rechercher une chaine de caractères dans des fichiers. Cette commande est un équivalent du DOS.</td>
		</tr>
		<tr>
			<td><b>FORMAT.PAS</b></td>
			<td>Cette commande permet de formater une disquette, une partition de disque dur ou de clé USB, le disque virtuel ou un fichier image de disquette, en FAT12, FAT16, FAT32, HPFS ou NTFS (/FS:, /V:, /Q, /F:, /Y).</td>
		</tr>
		<tr>
			<td><b>FSACCESS.PAS</b></td>
			<td>Cette commande permet de choisir les unités d'OS/2 que voient les sessions DOS : <code>FSACCESS [!] E:</code> (cacher ou montrer une lettre), <code>FSACCESS [!] D-G</code> (une plage), <code>FSACCESS E = C:</code> ou <code>FSACCESS F = C:\JEUX</code> (une lettre DOS associée à une unité d'OS/2 ou à un répertoire : des unités virtuelles faites de répertoires). Table du noyau (KrnTaskCtl 96/97), aussi commande interne de COMMAND.COM.</td>
		</tr>
		<tr>
			<td><b>FORMATER.PAS</b></td>
			<td>Formatage (dossier Système OS2-Zero du bureau, menu « Formater le disque... » des lecteurs) : formate une disquette, une partition, l'espace libre d'un disque, un disque entier (clé USB neuve) ou le disque virtuel, avec un aperçu du disque cible, la liste des étapes et la carte de la surface, sans figer la souris ni le bureau.</td>
		</tr>
		<tr>
			<td><b>GRAFTABL.PAS</b></td>
			<td>Cette commande permet d'effectuer le chargement en mémoire conventionnelle d'une table de police de caractères pour les modes graphiques.</td>
		</tr>
		<tr>
			<td><b>IPCONFIG.PAS</b></td>
			<td>Cette commande affiche la configuration IP de l'ordinateur, comme IPCONFIG de Windows : adresse, masque et passerelle de lan0 ; <code>/ALL</code> ajoute le nom de l'hôte, la carte, l'adresse physique, le DHCP (serveur, bail) et le DNS ; <code>/RENEW</code> refait la demande DHCP. Elle est portée de Pasdows 95 : IPHLPAPI y est remplacé par TCPIP32.DLL (TCPIPINFO). <code>/RENEW</code> affiche chaque étape du DHCP pendant la demande (TCPIPDHCPLOG) et un diagnostic en cas d'échec.</td>
		</tr>
		<tr>
			<td><b>JOIN.PAS</b></td>
			<td>Cette commande permet de créer une unité de disque virtuelle dont la racine est un répertoire (<code>JOIN X: C:\JEUX</code>) et de la retirer (<code>JOIN X: /D</code>) ; sans paramètre, elle affiche les unités virtuelles. Le noyau traduit les chemins (KrnTaskCtl 94/95) pour tous les programmes OS/2 et les sessions DOS.</td>
		</tr>
		<tr>
			<td><b>KEYB.PAS</b></td>
			<td>Cette commande permet de choisir la disposition du clavier : <code>KEYB xx[,yyy[,fichier]] [/E] [/ID:nnn]</code>, 23 pays (BE BR CF CZ DK FR GR HU IT LA NL NO PL PO SF SG SL SP SU SV UK US YU), pages de codes 437, 850, 852, 860, 863 et 865 ; plans normal, Maj et Alt Gr, touches mortes. Les dispositions sont écrites dans KEYB.PAS par <b>TOOLS/MKKEYB.PY</b> ; le noyau les applique (KrnKbdCtl 6) aux programmes en mode texte, aux sessions DOS et à Presentation Manager.</td>
		</tr>
		<tr>
			<td><b>KEYS.PAS</b></td>
			<td>Cette commande permet de rappeler les commandes déjà tapées : <code>KEYS ON</code> (flèches haut et bas), <code>KEYS OFF</code>, <code>KEYS LIST</code> (les commandes gardées) ; sans paramètre, l'état actuel. L'historique est celui de l'éditeur de ligne du noyau (KrnTaskCtl 98/99).</td>
		</tr>
		<tr>
			<td><b>LABEL.PAS</b></td>
			<td>Cette commande permet d'afficher, de créer, de changer ou de supprimer le nom d'un volume (<code>LABEL [lecteur:][nom]</code>), comme LABEL d'OS/2 : numéro de série et nom par DosQueryFSInfo, nouveau nom par DosSetFSInfo (niveau 2) sur le système de fichiers de l'unité (HPFS, FAT32, NTFS...).</td>
		</tr>
		<tr>
			<td><b>MAKEINI.PAS</b></td>
			<td>Cette commande permet de recréer les fichiers d'initialisation du système (OS2.INI et OS2SYS.INI) avec les valeurs par défaut : <code>MAKEINI fichier.INI fichier.RC</code> (INI.RC pour OS2.INI, INISYS.RC pour OS2SYS.INI) ou <code>MAKEINI utilisateur.INI système.INI</code> (les deux) ; le fichier endommagé est renommé en .BAK, les clés d'un fichier sain sont gardées ou remplacées selon le .RC (REPLACEMODE, KEEPDATA).</td>
		</tr>
		<tr>
			<td><b>MANETTE.PAS</b></td>
			<td>Cette application (dossier Multimédia) permet d'essayer la manette de jeu USB en service et d'obtenir ses informations : vue Test (boutons, sticks, gâchettes, croix, débit des rapports), vue Informations (VID/PID, fabricant, produit, protocole, vitesse, contrôleur hôte et port, points d'accès, contrôleurs USB et ports racine), vue Données brutes (dernier rapport et descripteurs USB décodés), vibrations, rapport dans C:\MANETTE.TXT ; pilote GAMEPAD.DLL.</td>
		</tr>
		<tr>
			<td><b>WEBCAM.PAS</b></td>
			<td>Cette application, Caméra (dossier Multimédia), permet d'essayer la caméra USB en service et d'obtenir ses informations : vue Aperçu (image en direct, MJPEG décodé dans le programme, YUY2, NV12), vue Formats (tailles et cadences), vue Réglages (luminosité, contraste, balance des blancs, exposition...), vue Informations (fabricant, VID/PID, vitesse, contrôleur, descripteurs UVC décodés), vue Test (essai complet) ; photos BMP et JPEG, rapport dans C:\CAMERA.TXT ; pilote CAMERA.DLL sur la pile USB de GAMEPAD.DLL.</td>
		</tr>
		<tr>
			<td><b>GLOBULE.PAS</b></td>
			<td>Ce jeu, Globule blanc (dossier Jeux), est un jeu de poursuite original : un globule blanc qui mange les virus et les méchantes bactéries dans les vaisseaux sanguins (roses, aux parois courbes) du corps humain. Le globule reste au centre de la fenêtre et le corps défile sous lui ; à droite, le corps humain complet avec un rectangle qui montre la partie affichée. Le plomb est mortel, les globules rouges et les bonnes bactéries font perdre des points, le sel, les minéraux et le sucre n'ont presque pas d'effet ; indicateur de contamination (0 % : partie gagnée) ; trophées et pointages inscrits dans GAMERS.DLL ; manette de jeu (GAMEPAD.DLL).</td>
		</tr>
		<tr>
			<td><b>GAMESTAT.PAS</b></td>
			<td>Cette application, Statistiques de jeu (dossier Jeux, et banderole des trophées en haut du dossier Jeux), montre les statistiques du joueur courant gardées par GAMERS.DLL : carnet à quatre onglets (Vue d'ensemble, Par jeu, Trophées, Comparaisons) avec graphiques en pointes de tarte, histogrammes et comparaisons des jeux et des joueurs ; menus Fichier (exporter, importer, remettre à zéro), Joueur (changer, créer, renommer, supprimer), Affichage et Aide.</td>
		</tr>
		<tr>
			<td><b>MAITMOTS.PAS</b></td>
			<td>Ce jeu, Maître des mots (dossier Jeux), est une grille de mots croisés à compléter lettre par lettre dans le genre de Master Word : la grille couvre tout le plateau de 15 × 15 cases et elle est montrée en entier dès le départ, une partie des lettres est cachée et les lettres manquantes sont proposées sur le chevalet en bas de la fenêtre ; une lettre se pose sur n'importe quelle case vide et elle est jugée seule (bonne ou mauvaise), 3 chances par grille, 3 indices par partie ; grilles fabriquées au hasard à partir d'un dictionnaire de 311 494 mots écrit dans le source (graphe de mots fait par <code>TOOLS/MKDICO.PY</code>) ; trophées dans GAMERS.DLL.</td>
		</tr>
		<tr>
			<td><b>CHARS.PAS</b></td>
			<td>Ce jeu, Bataille de chars (dossier Jeux), est une réalisation originale dans le genre des jeux de chars en labyrinthe : protéger son quartier général et détruire les 20 chars ennemis de chacun des 24 niveaux (briques, acier, eau, buissons, glace, six bonus), à la manette USB ou au clavier, ou en duel en ligne par le Serveur de jeux.</td>
		</tr>
		<tr>
			<td><b>PCMAN.PAS</b></td>
			<td>Ce jeu, Croque-Bonbons (dossier Jeux), est une réalisation originale dans le genre de PC-Man (jeu de labyrinthe DOS de 1982) : un glouton mange les pastilles de quatre labyrinthes originaux, poursuivi par quatre Garnements qui chassent chacun à sa façon ; pastilles d'énergie, tunnels, et des bonbons à la place des fruits (sucette, réglisse, caramel, menthe, guimauve, jujube, berlingot, dragée).</td>
		</tr>
		<tr>
			<td><b>DOMINO.PAS</b></td>
			<td>Ce jeu, Dominos (dossier Jeux), est le prototype DOMINO.PAS du dépôt 7iles porté sur Presentation Manager : dominos double-six contre l'ordinateur, avec pioche, chaîne qui tourne aux bords de la table et partie en points.</td>
		</tr>
		<tr>
			<td><b>BOWLING.PAS</b></td>
			<td>Ce jeu, Quilles (dossier Jeux), est le prototype BOWLING.PAS du dépôt 7iles (mode texte) porté sur Presentation Manager : bowling à 10 quilles en perspective pour 1 à 4 quilleurs, humains ou ordinateur, avec la vraie feuille de pointage.</td>
		</tr>
		<tr>
			<td><b>MASTERMD.PAS</b></td>
			<td>Ce jeu, Maître du code (dossier Jeux), est le prototype MASTERMD.PAS du dépôt 7iles porté sur Presentation Manager : jeu de code secret de couleurs à deviner, ou que l'ordinateur devine (méthode de Knuth).</td>
		</tr>
		<tr>
			<td><b>MOUSETRP.PAS</b></td>
			<td>Ce jeu, Trappe de souris (dossier Jeux), est le prototype MOUSETRP.PAS du dépôt 7iles porté sur Presentation Manager : la souris mange le fromage et ferme les portes de couleur au nez des chats ; un os la change en chien qui chasse les chats.</td>
		</tr>
		<tr>
			<td><b>MONOPOLY.PAS</b></td>
			<td>Ce jeu, Immopolis (dossier Jeux), est le prototype MONOPOLY.PAS du dépôt 7iles porté sur Presentation Manager sous un nouveau nom : jeu de propriétés immobilières de 2 à 6 joueurs (humains ou ordinateur à trois niveaux), avec les règles classiques complètes (achats, enchères, maisons et hôtels, hypothèques, échanges, prison, faillite), sur un plateau aux quartiers francophones inventés.</td>
		</tr>
		<tr>
			<td><b>FERME.PAS</b></td>
			<td>Ce jeu, Histoire de petite ferme (dossier Jeux), est un jeu de ferme original en 3D façon dessin animé : défricher les terres et la forêt, labourer, semer, arroser, récolter 14 cultures dessinées de façon réaliste, vendre au kiosque à des clients, cuisiner dans 5 usines, banquier, ouvriers, lac avec chaloupe et pêche.</td>
		</tr>
		<tr>
			<td><b>ZOO.PAS</b></td>
			<td>Ce jeu, Mon Zoo (dossier Jeux), est un jeu original de gestion de zoo en vue isométrique 3D : enclos, terrains, clôtures, allées, plantes, installations pour les visiteurs, 42 espèces modélisées en 3D (animaux terrestres et marins, dinosaures dont le Parasaurolophus, licorne et monstre du loch Ness), visiteurs et personnel en dessin animé, bassins, tunnel sous-marin, baignade avec les dauphins, mode visiteur, fenêtre agrandissable.</td>
		</tr>
		<tr>
			<td><b>SMILINGS.PAS</b></td>
			<td>Ce jeu, Les Smilings (dossier Jeux), est un jeu de sauvetage d'après SMILINGS.PAS du dépôt 7iles : guider les Smilings de la trappe à la sortie grâce à huit compétences (grimpeur, parachutiste, bombe, bloqueur, constructeur, tunnelier, mineur, creuseur), dans 25 niveaux de cavernes (les 10 d'origine redessinés et 15 nouveaux), chacun avec une solution enregistrée.</td>
		</tr>
		<tr>
			<td><b>IMPERIUM.PAS</b></td>
			<td>Ce jeu, Imperium (dossier Jeux), est un jeu original de stratégie 4X au tour par tour sur une carte hexagonale : fonder des villes, rechercher les technologies de huit ères, lever des armées et des flottes dessinées en détail, négocier avec quinze dirigeants caricaturés et animés, gagner par la domination, la science, la culture, la diplomatie ou le score ; IA optimisée (A* à tas, cartes d'influence, budget de temps par tour) et conseiller Sophos qui explique les coups.</td>
		</tr>
		<tr>
			<td><b>WINTER.PAS</b></td>
			<td>Ce jeu, Les jeux d'hiver (dossier Jeux), est une compétition de sports d'hiver de 1 à 8 joueurs en 10 épreuves (patinage de vitesse 500 m et 1500 m, saut à ski au grand tremplin, biathlon, bobsleigh à deux, luge, patinage artistique, ski acrobatique, slalom géant, combiné nordique), avec cérémonies d'ouverture et de clôture, choix du pays parmi 25 drapeaux, notes des juges, podiums, tableau des médailles et records du monde enregistrés dans <code>WINTER.INI</code>.</td>
		</tr>
		<tr>
			<td><b>VIVEO.PAS</b></td>
			<td>Ce jeu, Vivéo (dossier Jeux), est un simulateur de vie original : on crée une famille de Vivéos, on choisit ou construit sa maison dans le quartier des Érables, on la meuble, puis on guide les Vivéos dans leurs besoins, leurs relations, leurs compétences et leur carrière. Les personnages sont calculés en relief par un petit moteur de rendu écrit en Pascal ; la monnaie est le Vivor (V$).</td>
		</tr>
		<tr>
			<td><b>VOITURE.PAS</b></td>
			<td>Cette application, Test de conduite (dossier Loisirs), est un simulateur de conduite original vu du siège du conducteur : six voitures imaginaires (Strada 2.0, Mistral RS, Lince Turbo, Vento GT, Aquila V10, Condor V12) choisies dans une salle d'exposition, route de montagne de 24 km à deux voies avec circulation dans les deux sens, rétroviseur rendu réellement vers l'arrière, volant qui tourne, compte-tours et indicateur de vitesse à aiguilles, rapport engagé, jauge d'essence et crédit d'essai en kilomètres (« ESSAI : 12,4 km »), collisions, police et radars, bilan à la fin de l'essai ; son du moteur par MDM.DLL, manette par GAMEPAD.DLL, modes <code>/TEST</code> (13 essais sur COM1) et <code>/AUTO</code> (démonstration).</td>
		</tr>
		<tr>
			<td><b>APPS/FLIGHT.PAS</b></td>
			<td>Cette application, Flight (dossier Loisirs), est le simulateur de vol FLIGHT.PAS du dépôt AVIONIX porté sur Presentation Manager : 222 avions décrits par des fiches .FLT (C:\FLIGHT) et dessinés d'après leur modèle OpenVSP (.VSP de C:\OPENVSP), vue 3D (cockpit, extérieure, tour de contrôle, carte), tableau de bord à instruments, quatre aéroports, relief, villes, nuages, météo, vent, jour et nuit, pilote et décollage automatiques ; barre de menus d'OS/2 (Vol, Avion, Commandes, Options, Affichage, Aide), boîtes Choix de l'avion (aperçu 3D tournant et fiche technique), Pause et Commandes ; manette de jeu USB (GAMEPAD.DLL : stick = manche, gâchettes = gaz, vibrations) ; mode <code>/TEST</code> (21 essais sur COM1).</td>
		</tr>
		<tr>
			<td><b>TCPCFG.PAS</b></td>
			<td>Cette application, TCP/IP (dossier Outils réseau), est le carnet Configuration TCP/IP : adresse fixe ou DHCP, masque, passerelle et routes, nom d'hôte, domaine, DNS principal et secondaire, fichier HOSTS, pilote de la carte, serveurs lancés au démarrage (RUN=), état de l'interface ; Appliquer écrit CONFIG.SYS et met la configuration en service sans redémarrer.</td>
		</tr>
		<tr>
			<td><b>MASM.PAS</b></td>
			<td>Macro assembleur 8086 compatible MASM 5.x, porté de MASM.PAS du dépôt DEV-COOLS (commande de CMD.EXE) : assemblage en deux passes, fichiers .OBJ (OMF) et .LST, macros, STRUC, blocs IF ; l'option /EXE écrit un exécutable MS-DOS que la machine virtuelle DOS lance directement ; exemples dans C:\MASM.</td>
		</tr>
		<tr>
			<td><b>MEM.PAS</b></td>
			<td>Cette commande permet d'afficher les informations sur la mémoire, comme MEM d'OS/2 : résumé (mémoire physique, zone des processus, tas du noyau, images des DLL), <code>/CLASSIFY</code> (programmes et DLL), <code>/DEBUG</code> (chaque bloc de mémoire physique et son propriétaire), <code>/FREE</code> (zones libres), <code>/MODULE nom</code>, <code>/PAGE</code> (pause à chaque écran) ; valeurs de MEMMAN= et MAXWAIT= de CONFIG.SYS ; blocs (MCB) d'une session DOS ouverte. Aussi commande interne de COMMAND.COM.</td>
		</tr>
		<tr>
			<td><b>MODE.PAS</b></td>
			<td>Cette commande permet d'effectuer la gestion des paramètres d'un périphérique, comme MODE d'OS/2 : état de tous les périphériques (<code>/STATUS</code>), ports série (<code>MODE COM2 9600,E,7,2</code> ou <code>BAUD= PARITY= DATA= STOP= RETRY=</code>, programmation de l'UART), imprimantes (<code>MODE LPT1 132,8,P</code>, <code>COLS= LINES= RETRY=</code>, redirection <code>MODE LPT1=COM2</code>), clavier (<code>MODE CON RATE= DELAY=</code>), écran (<code>MODE CO80</code>, <code>MODE CON COLS= LINES=</code>) et pages de codes (<code>CODEPAGE PREPARE / SELECT / REFRESH / STATUS</code>).</td>
		</tr>
		<tr>
			<td><b>MORE.PAS</b></td>
			<td>Cette commande permet de recevoir l'entrée puis l'affichage sur un périphérique un écran à la fois.</td>
    		</tr>	
    		<tr>
			<td><b>MOVE.PAS</td>
			<td>Cette commande permet de déplacer un fichier.</td>
		</tr>
		<tr>
			<td><b>OUTLINK.PAS</b></td>
			<td>Outlink : client de messagerie dans l'esprit d'Outlook, porté de <code>OUTLOOK.PAS</code> du dépôt OFFICE-0 vers Presentation Manager (bureau → Productivité) ; réception IMAP et POP3, envoi SMTP, TLS et STARTTLS, par les sockets de TCPIP32.DLL et TLS32.DLL.</td>
		</tr>
		<tr>
			<td><b>WORDIUM.PAS</b></td>
			<td>WorDium : traitement de texte porté de <code>WORD.PAS</code> du dépôt OFFICE-0 vers Presentation Manager (bureau → Productivité) ; formats WPD, DOCX, DOC, PDF et GAT du MonsterBook, correcteur d'orthographe en cinq langues, impression par le tampon d'impression d'OS/2.</td>
		</tr>
		<tr>
			<td><b>EXCELSIO.PAS</b></td>
			<td>Excelsior : tableur porté de <code>EXCEL.PAS</code> du dépôt OFFICE-0 vers Presentation Manager (bureau → Productivité) ; 16 feuilles de 4096 lignes sur 256 colonnes, formules, graphiques, formats XLC, XLS (BIFF8) et XLSX.</td>
		</tr>
		<tr>
			<td><b>APPS/PAINT.PAS</b></td>
			<td>Paint : programme de dessin bitmap dans l'esprit de Paint, porté de Pasdows 95 (CloneDRAW) vers Presentation Manager (bureau → Productivité).</td>
		</tr>
		<tr>
			<td><b>PASCAL4.PAS</b></td>
			<td>Pascal/4 : compilateur d'un Pascal étendu aux instructions de gestion d'ABAP/4 (tables internes, SQL intégré pour SQLite, PostgreSQL, MariaDB, Oracle, SQL Server et ODBC, domaines, tables persistantes, types DECIMAL/DATE/QUANTITY, écrans de sélection, formulaires, rapports, événements, transactions, droits, verrous, modules fonction, RFC, travaux d'arrière-plan) ; traduit le .P4 en Pascal et appelle OS2PC.EXE ; exemples dans C:\PASCAL4.</td>
		</tr>
		<tr>
			<td><b>PASDEV.PAS</b></td>
			<td>Pascal Developer : environnement de développement intégré Pascal de Presentation Manager (dossier Developer Kit du bureau), dans l'esprit de Borland Pascal mais avec l'apparence d'OS/2 : fenêtres d'édition MDI à coloration syntaxique, compilation par OS2PC.EXE, exécution, boîte Information.</td>
		</tr>
		<tr>
			<td><b>PATCH.PAS</b></td>
			<td>Cette commande permet d'appliquer des correctifs (octets) à un fichier : <code>PATCH fichier</code> (mode interactif : position, 16 octets affichés, nouvelles valeurs, confirmation avant l'écriture) ou <code>PATCH fichier.PAT /A</code> (fichier de correctifs à lignes FILE, VER, CHA : toutes les vérifications avant le premier changement ; code de sortie 2 si une vérification échoue).</td>
		</tr>
		<tr>
			<td><b>PICVIEW.PAS</b></td>
			<td>Visionneuse d'images (dossier Productivité du bureau), comme PICVIEW d'OS/2 : affiche les métafichiers .MET, les fichiers d'échange d'images .PIF et les fichiers du spouleur .SPL, ajustés à la fenêtre ; <code>PICVIEW fichier [/P] [/S]</code> (/P imprime sans ouvrir de fenêtre, /S remet la fenêtre à sa position par défaut) ; exemples dans C:\PICVIEW.</td>
		</tr>
		<tr>
			<td><b>APPS/PMREXX.PAS</b></td>
			<td>PMREXX (dossier Developer Kit du bureau) : exécute une procédure REXX dans une fenêtre de Presentation Manager (<code>PMREXX fichier arguments</code>), avec l'interpréteur REXX de REXX.PAS du dépôt DEV-COOLS dans un fil séparé : sortie dans la fenêtre, ligne de saisie pour PULL et les questions, menus Fichier, Édition (copier la sortie), Options (Pause, Arrêter, Relancer) et Aide ; exemples dans C:\PMREXX.</td>
		</tr>
		<tr>
			<td><b>GETSRC.PAS</b></td>
			<td>Télécharger le code source d'OS2-Zero (dossier Developer Kit du bureau) : copie le code source actuel d'OS/2-0 depuis GitHub dans C:\SOURCE\OS2-0\ (sans les données de Git), avec barre de progression ; Mettre à jour ne copie que les fichiers modifiés.</td>
		</tr>
		<tr>
			<td><b>APPS/OS2DBG.PAS</b></td>
			<td>OS2-Zero Debugger (dossier Developer Kit du bureau) : débogueur des programmes d'OS/2-0 dans l'esprit de Turbo Debugger, avec l'apparence de Presentation Manager : désassembleur x86 32 bits coloré, registres, mémoire, pile, points d'arrêt, pas à pas, exceptions.</td>
		</tr>
		<tr>
			<td><b>APPS/WEBDEV.PAS</b></td>
			<td>Web Developer (dossier Developer Kit du bureau) : éditeur des pages Web dans le genre de HomeSite, avec l'apparence de Presentation Manager : arbre des dossiers et liste des fichiers à gauche, éditeur à coloration syntaxique selon l'extension (HTML, ASP, PSP, PHP, CSS, JavaScript) à droite, barre de balises, onglets des documents, Parcourir dans le Navigateur Web (par le Serveur Web s'il est en marche) et Exécuter la page (PSP, ASP, PHP).</td>
		</tr>
		<tr>
			<td><b>APPS/SQLDEV.PAS</b></td>
			<td>SQL Developer (dossier Developer Kit du bureau) : outil des bases de données dans l'esprit de SQL Server Management Studio, avec les menus et l'apparence d'OS/2 : Explorateur d'objets en arbre à gauche, éditeur SQL à coloration syntaxique en haut à droite, grille des résultats et messages en bas à droite ; PostgreSQL et MariaDB/MySQL par le réseau, bases SQL Server en fichiers .MDF par SQLCMD.EXE, tables en fichiers dBASE, CSV, Clarion, Btrieve et MyISAM par son moteur SQL local (cellules modifiables dans la grille).</td>
		</tr>
		<tr>
			<td><b>PF.PAS</b></td>
			<td>PascalFlow (dossier Developer Kit du bureau) : flux d'automatisation dans l'esprit de Power Automate, avec l'apparence et les menus d'OS/2 : actions reliées par des flèches (Condition à branches Vrai et Faux, Appliquer à chacun, Faire jusqu'à), bouton + sur les flèches, menus contextuels, barre verticale des actions à gauche, propriétés à droite ; Tester et Exécuter manuellement marquent chaque action d'un crochet vert ou d'un X rouge ; les flux sont enregistrés en Pascal (fichiers .pf).</td>
		</tr>
		<tr>
			<td><b>VP.PAS</b></td>
			<td>Visual Pascal (dossier Developer Kit du bureau) : environnement visuel dans l'esprit de Visual Basic 6, avec les menus et l'apparence d'OS/2 : barre d'icônes horizontale, boîte à outils verticale des contrôles (Label, TextBox, CommandButton, Frame, CheckBox, OptionButton, ListBox, ComboBox, Timer), feuille en conception sur une grille, explorateur de projet et fenêtre des propriétés à droite, fenêtre de code avec les listes Objet et Procédure. Le code des événements est du Pascal (Text1.Text := ...) ; Visual Pascal en fait un programme du Presentation Manager compilé par OS2PC.EXE (F5) ; exemples Calculatrice et Démonstration ; projets .VPP.</td>
		</tr>
		<tr>
			<td><b>APPS/GWBASIC.PAS</b></td>
			<td>GW-BASIC (dossier Developer Kit du bureau) : interpréteur GW-BASIC porté du dépôt GWBASIC-0 sur Presentation Manager : écran texte de 80 ou 40 colonnes et graphiques SCREEN 1, 2, 7, 8 et 9 dans une image en mémoire, menus d'OS/2 (Fichier, Édition, Programme, Options, Aide), boîtes Ouvrir et Enregistrer, SOUND et PLAY par MDM.DLL, SHELL dans une session OS/2 ; programmes d'exemple dans C:\GWBASIC.</td>
		</tr>
		<tr>
			<td><b>APPS/QBASIC.PAS</b></td>
			<td>QBasic (dossier Developer Kit du bureau) : environnement QBasic sur Presentation Manager, bâti sur l'interpréteur de GWBASIC.PAS : éditeur plein écran bleu sans numéros de ligne (menus Fichier, Édition, Affichage, Recherche, Exécution, Débogage, Options, Aide, fenêtre Immédiate), SUB et FUNCTION récursives, SELECT CASE, DO/LOOP, IF en bloc, TYPE, CONST, SCREEN 12 et 13 ; <code>QBASIC [/B] [/EDITOR] [/G] [/H] [/MBF] [/NOHI] [[/RUN]fichier]</code> ; programmes d'exemple dans C:\QBASIC.</td>
		</tr>
		<tr>
			<td><b>APPS/P4DEV.PAS</b></td>
			<td>Pascal/4 Developer (dossier Developer Kit du bureau) : environnement de développement du langage Pascal/4 avec les menus et l'apparence d'OS/2 : éditeur à fenêtres multiples avec la coloration de Pascal et de Pascal/4, compilation par PASCAL4.EXE (fichier externe) suivie dans une boîte de progression, fenêtre Messages, exécution dans une fenêtre OS/2, modèles de programmes, concepteur d'écrans et de formulaires (SCREEN et FORM) et importation d'un programme ABAP/4 converti automatiquement en Pascal/4.</td>
		</tr>
		<tr>
			<td><b>APPS/SOLDERUN.PAS</b></td>
			<td>SolderRun-BPM (dossier Developer Kit du bureau) : éditeur de diagrammes de flux de données (DFD) hiérarchiques, portage de SR.PAS du dépôt CloneDRAW sur Presentation Manager, avec les menus et l'apparence d'OS/2 : processus, magasins de données, entités externes et flux, décomposition 1, 1.1, 1.1.1..., dictionnaires, rapports, vérification du modèle, fichiers .SRD, lecture des .DFD de SolderRun, export SVG et CSV ; SOLDERUN /EXEMPLE ouvre un modèle d'exemple.</td>
		</tr>
		<tr>
			<td><b>APPS/PMETER.PAS</b></td>
			<td>Test de charge (dossier Developer Kit du bureau) : portage sur Presentation Manager de PMETER (clone de JMeter du dépôt DEV-COOLS), avec les menus et l'apparence d'OS/2 : plan de test en arbre (.PMT ou .JMX de JMeter), groupes d'unités virtuelles, requêtes HTTP et HTTPS, TCP, DNS, contrôleurs, assertions, extracteurs ; rapport de synthèse, rapport agrégé, arbre de résultats, graphiques, fichiers JTL et CSV, tableau de bord HTML. Le test tourne dans un fil séparé (<code>DosCreateThread</code>) ; <code>PMETER /TEST plan.pmt</code> l'exécute sans fenêtre.</td>
		</tr>
		<tr>
			<td><b>SQLCMD.PAS</b></td>
			<td>SQLCMD : clone de SQL Server en ligne de commande (copie de SQLCMD.PAS de DEV-COOLS) qui lit et écrit directement les fichiers .MDF ; programme séparé, lancé par SQL Developer pour les bases .MDF.</td>
		</tr>
		<tr>
			<td><b>APPS/VIRTUAL.PAS</b></td>
			<td>Virtualisation (dossier Système OS2-Zero du bureau) : gestionnaire de machines virtuelles à la façon de VirtualBox, avec les menus et l'apparence d'OS/2 ; machines au format de VirtualBox (.vbox, disques VHD, VDI, IMG) exécutées directement sur le processeur par AMD-V, Intel VT-x ou le mode virtuel 8086 du 80386 (KrnVirt du noyau), menu Information de virtualisation ; type de système en liste déroulante, image ISO d'installation de MSDOS-0, UNIX-0, OS2-Zero ou Pasdows95 téléchargée de GitHub puis installée, CD-ROM El Torito, contrôleurs IDE ATA/ATAPI, modes VGA planaires émulés.</td>
		</tr>
		<tr>
			<td><b>APPS/NC.PAS</b></td>
			<td>North Commander (dossier Système OS2-Zero du bureau) : gestionnaire de fichiers à deux panneaux d'après NC.PAS du dépôt NORTONCOMMANDER-0, avec les menus et l'apparence d'OS/2 ; panneaux bref, complet, info, arbre et vue rapide, tris, filtres, sélection par groupe ; barre des touches de fonction en bas (F1 à F10, avec Maj, Ctrl et Alt) ; visualiseur ASCII et hexadécimal, éditeur interne, ligne de commande avec historique et écran de sortie, menu utilisateur NC.MNU, extensions NC.EXT, recherche de fichiers, arbre NCD, comparaison des répertoires, configuration NC.INI.</td>
		</tr>
		<tr>
			<td><b>APPS/ARCHITEC.PAS</b></td>
			<td>Architecture (dossier Système OS2-Zero du bureau) : schémas techniques de l'architecture d'OS2-Zero dans une fenêtre à menus déroulants d'OS/2 ; vue d'ensemble au démarrage, puis 22 schémas choisis par les menus Noyau, DLL, Systèmes de fichiers (FAT16, HPFS, NTFS, FAT32, routeur IFS), Applications (DOS, OS/2 32 bits, OS/2 1.x), Serveur et Jeux ; dessin dans une image en mémoire recopiée par GpiDrawBits ; ARCHITEC /VUE:n</td>
		</tr>
		<tr>
			<td><b>APPS/TRANSLAT.PAS</b></td>
			<td>Traducteur de langue (dossier Productivité du bureau) : l'interface du Presentation Manager d'ARGOS-TRANSLATE.PAS du dépôt VIE (règles de traduction et lexiques de 22 langues d'origine, vers le français, l'anglais ou l'allemand), avec les menus et l'apparence d'OS/2 ; éditeur Unicode du texte à traduire à gauche (lettres absentes de la police de l'écran dessinées), traduction à droite, langue d'origine en haut à gauche et langue cible en haut à droite, barre des caractères spéciaux de la langue, barre d'outils, correspondance des phrases, fichiers UTF-8, UTF-16 et page 850, page Web à deux colonnes ; toutes les options d'ARGOS-TRANSLATE (-f, -t, -l, -V, -h) par les menus et les boîtes de dialogue, /O:fichier pour traduire sans fenêtre.</td>
		</tr>
		<tr>
			<td><b>APPS/CORELDRW.PAS</b></td>
			<td>CorailDRAW (dossier Productivité du bureau) : logiciel de dessin vectoriel (clone de CorelDRAW) porté de CORELDRW.PAS du dépôt CloneDRAW vers le Presentation Manager, en un seul fichier source : courbes de Bézier, formes, texte, remplissages unis, dégradés et motifs, contours, ombre et extrusion, calques, pages, repères, opérations booléennes, mélange, contour, enveloppes ; fichiers CDR (natif et CorelDRAW 5 à 9), WPG, SVG, PDF, EPS, DXF, WMF, EMF, BMP, PCX, PNG, GIF, TIFF et JPEG. Barre de menus, menu contextuel, boutons, champs de saisie, barres de défilement et boîtes de dialogue de PM ; /TEST (essais sur COM1), /CONVERT (conversion sans fenêtre).</td>
		</tr>
		<tr>
			<td><b>APPS/PSP.PAS</b></td>
			<td>PhotoEditor (dossier Productivité du bureau) : logiciel de retouche d'images (clone simplifié de Photoshop) porté de PSP.PAS du dépôt CloneDRAW vers le Presentation Manager, en un seul fichier source : 24 outils (pinceau, crayon, gomme, pot de peinture, pipette, sélection, plume et tracé, formes...), 8 calques, annuler, filtres (inverser, niveaux de gris, lumière, flou directionnel, netteté), rotation et taille de l'image, calques 3D (OBJ, STL, extrusions, maillages, peinture de textures, UV, rendu, impression 3D) ; fichiers BMP, GIF, JPEG, PNG, PCX, PSD, BGX, ARW, CR2, CUR (lecture), BMP, PSD, TGA et PPM (écriture). Barre de menus, menu contextuel, boutons, champs de saisie, liste des calques et boîtes de dialogue de PM ; les 27 boîtes spécialisées dans des cadres de PM avec leurs boutons, cases à cocher et champs de saisie de PM ; /TEST et /TEST2 (essais sur COM1).</td>
		</tr>
		<tr>
			<td><b>APPS/PYTHON3.PAS</b></td>
			<td>Python 3 (dossier Outils IA du bureau) : PYTHON3.PAS du dépôt DEV-COOLS (compilateur Python vers le bytecode de CPython 3.8, machine virtuelle, invite interactive, bibliothèque standard figée) porté vers OS/2 ; compilé par <code>OS2PC -COS2LX</code> en exécutable LX d'OS/2 2.x/Warp qui n'importe que DOSCALLS.DLL (par ordinal), donc utilisable aussi sur un OS/2 d'origine.</td>
		</tr>
		<tr>
			<td><b>APPS/SUMY.PAS</b></td>
			<td>Résumé automatique (dossier Outils IA du bureau) : SUMY.PAS du dépôt OCR-0 (clone de la commande sumy : LexRank, TextRank, LSA, Luhn, Edmundson, SumBasic, KL-Sum, Réduction, hasard ; neuf langues) devenu une application du Presentation Manager : traitement de texte en mode Mise en page (WYSIWYG, idées de WorDium), volet du résumé, phrases retenues surlignées, export HTML ; <code>SUMY /TEST</code> donne les mêmes phrases que sumy.</td>
		</tr>
		<tr>
			<td><b>APPS/AGENTIA.PAS</b></td>
			<td>Agent conversationnel (dossier Outils IA du bureau) : grand modèle de langage (LLM) au format GGUF exécuté localement, avec le moteur de LLAMA-CLI.PAS du dépôt VIE (Llama, Qwen2, Phi-3, Gemma, SmolLM... ; quantifications Q4_0 à Q8_0 et K-quants) dans une fenêtre de PM aux menus d'OS/2 ; téléchargement des modèles depuis Hugging Face (liste des fichiers GGUF d'un dépôt, proxy, reprise), calcul dans un fil séparé qui laisse le bureau utilisable.</td>
		</tr>
		<tr>
			<td><b>APPS/SOUFFLE.PAS</b></td>
			<td>Soufflerie (dossier Technologie du bureau) : SOUFFLE.PAS du dépôt AVIONIX (soufflerie 2D : écoulement de particules autour d'un profil d'aile au format .PRO, angle d'attaque, vitesse du vent, traînées, indicateur de pression) porté sur le Presentation Manager : menus d'OS/2 (Fichier, Profil, Simulation, Affichage, Aide), boîtes de dialogue grises, simulation à la minuterie ; profils Eppler EPP168 à EPP180 fournis ; <code>SOUFFLE /TEST</code> (essais sur COM1).</td>
		</tr>
		<tr>
			<td><b>APPS/VCCTL.PAS</b></td>
			<td>VCCTL - Laboratoire virtuel d'essais du ciment et du béton (dossier Technologie du bureau) : VCCTL.PAS du dépôt CIMENT-0 (microstructure 3D de pâte de ciment, hydratation par automate cellulaire, porosité, percolation, modules élastiques, résistance, conductivité, zone de transition) porté sur le Presentation Manager : barre de menus d'OS/2, calculs qui laissent le bureau utilisable ; projets d'exemple .VCT fournis ; mode lot <code>VCCTL /B</code> et <code>VCCTL /TEST</code>.</td>
		</tr>
		<tr>
			<td><b>APPS/HISTORY.PAS</b></td>
			<td>Histoire (dossier Science du bureau) : logiciel de référence historique d'après la section Science &gt; Histoire de gladir.com (dictionnaire des dates de 1460 à 2020, les 11 pages « Les bases », les meilleurs amiraux, référence des vice-rois ; toutes les données sont des constantes du source) : tableaux triables et filtrés, recherches (mot-clé, période, lieu, recherche avancée, « Que s'est-il passé en... », comparaisons, personnages), graphiques (histogrammes, comparaison de régions, secteurs, frise chronologique, Gantt), tableaux de progression et statistiques, exportation texte/CSV/HTML ; <code>HISTORY /TEST</code> (25 essais sur COM1).</td>
		</tr>
		<tr>
			<td><b>APPS/CHAIRGUN.PAS</b></td>
			<td>CHAIRGUN (dossier Technologie du bureau) : CHAIRGUN.PAS du dépôt BALLISTICS-0 (balistique extérieure des carabines à air : trajectoires de quatre distances de zéro, table de tir, réticules Mil-Dot et Duplex, énergie, vitesse, dérive au vent, temps de vol, zéro optimal, mesure du BC, estimation de la distance ; profils .CHG) porté sur le Presentation Manager ; <code>CHAIRGUN /TEST</code>.</td>
		</tr>
		<tr>
			<td><b>APPS/COMSOL.PAS</b></td>
			<td>COMSOL (dossier Technologie du bureau) : COMSOL.PAS du dépôt BALLISTICS-0 (éléments finis 2D : transfert thermique et potentiel électrique, arbre du modèle, maillage, étude, carte de couleurs et flux ; modèles .CSM, export CSV ; mode lot de comsolbatch) porté sur le Presentation Manager, calcul découpé à la minuterie ; <code>COMSOL /TEST</code>.</td>
		</tr>
		<tr>
			<td><b>APPS/OPENVSP.PAS</b></td>
			<td>OpenVSP (dossier Technologie du bureau) : OPENVSP.PAS du dépôt AVIONIX (modeleur d'avions paramétriques .VSP : fuselages, ailes, nacelles, hélices ; maillage, CompGeom, masse et inerties, traînée parasite, ligne portante, polaires ; exports STL, OBJ, CSV) porté sur le Presentation Manager ; 338 avions d'exemple ; <code>OPENVSP /TEST</code>.</td>
		</tr>
		<tr>
			<td><b>APPS/CEMGEMS.PAS</b></td>
			<td>CEMGEMS (dossier Technologie du bureau) : CEMGEMS.PAS du dépôt CIMENT-0 (thermodynamique du ciment : solveur de Gibbs, base Cemdata18 simplifiée, hydratation de Parrot-Killoh, mélange, lixiviation, carbonatation, chlorures ; recettes .CGM, CSV, BMP) porté sur le Presentation Manager ; mode lot <code>CEMGEMS /B</code> et <code>CEMGEMS /TEST</code>.</td>
		</tr>
		<tr>
			<td><b>APPS/MATH.PAS</b></td>
			<td>Math (dossier Science du bureau) : MATHEMATICA.PAS du dépôt MATHIX, renommé Math et porté sur le Presentation Manager : carnet de cellules In[n] / Out[n], langage inspiré du Wolfram Language (calcul numérique et symbolique : D, Integrate, Simplify, Expand, Solve, règles), graphiques (Plot, ListPlot, ParametricPlot, Plot3D, ContourPlot), palettes, carnets .NB, .M, .WL, .MX, .CDF, .WXF et .NBP ; exemples CALCUL.M, ALGEBRE.M et GRAPHES.NB ; <code>MATH /TEST</code> (essais sur COM1).</td>
		</tr>
		<tr>
			<td><b>APPS/STORMVW.PAS</b></td>
			<td>StormView (dossier Science du bureau) : STORMVIEW.PAS du dépôt METEOPOLIS, visionneuse de radar météo, porté sur le Presentation Manager avec les menus et l'apparence d'OS/2 : séquences d'images radar (.SVR, grilles ESRI ASCII .ASC et listes .LST), carte, lieux, stations, foudre, alertes, cellules orageuses, suivi et trajectoire prévue, mesure, animation ; échantillons dans <code>C:\STORMVW</code> ; <code>STORMVW /TEST</code> (essais sur COM1).</td>
		</tr>
		<tr>
			<td><b>APPS/TEMP.PAS</b></td>
			<td>Statistiques de température (dossier Science du bureau) : d'après TEMP.PAS et CONVERS.PAS du dépôt METEOPOLIS ; températures mensuelles (moyennes, minimums, maximums) de 249 pays et territoires dans le source, graphiques en colonnes, tableau, comparaison, classement, carte du monde et histogramme, exportations TXT, CSV, SQL, XML et HTML, menu Outils (conversions entre huit échelles) ; ligne de commande d'origine conservée (<code>/SQL</code>, <code>/XML</code>, <code>/TEXTE</code>, <code>/CONV</code>) ; <code>TEMP /TEST</code> (essais sur COM1).</td>
		</tr>
		<tr>
			<td><b>APPS/GITCLI.PAS</b></td>
			<td>Client GitHub (dossiers Outils réseau et Developer Kit du bureau) : client Git et GitHub dans le genre de GitHub Desktop, celui de Pasdows 95 porté de l'API Win32 vers celle d'OS/2 (PMWIN, PMGPI, DOSCALLS, TCPIP32, TLS32) en un seul fichier source : Git écrit en Pascal (SHA-1, zlib, objets, packs, deltas, index, fusion à trois voies), cloner, récupérer, tirer et pousser en <b>http://</b>, <b>https://</b> et <b>git://</b>, branches, historique, différences, API de GitHub.com ; <code>GITCLI /TEST</code> vérifie le tout sur COM1.</td>
		</tr>
		<tr>
			<td><b>APPS/SVNCLI.PAS</b></td>
			<td>Client SVN (dossiers Outils réseau et Developer Kit du bureau) : client <b>Subversion</b> dans le genre du Client GitHub, celui de Pasdows 95 porté de l'API Win32 vers celle d'OS/2 (PMWIN, PMGPI, PMMERGE, DOSCALLS, TCPIP32, TLS32) en un seul fichier source : extraction, mise à jour avec fusion à trois voies, validation, annulation, svn:ignore, branches, historique et différences en couleurs, en <b>svn://</b> (CRAM-MD5), <b>http://</b> et <b>https://</b> (Apache et mod_dav_svn) ; <code>SVNCLI /TEST</code> vérifie le tout sur COM1.</td>
		</tr>
		<tr>
			<td><b>APPS/IRCCLI.PAS</b></td>
			<td>Client IRC (dossier Outils réseau du bureau) : client <b>Internet Relay Chat</b> complet en un seul fichier source (PMWIN, PMGPI, PMMERGE, DOSCALLS, TCPIP32, TLS32) : plusieurs canaux et conversations privées en onglets, liste des utilisateurs, sujet et modes, TLS (port 6697), SASL PLAIN, capacités IRCv3, couleurs et mise en forme de mIRC, CTCP, liste des canaux, complétion, journaux, reconnexion automatique ; menus, barre d'outils et boîtes grises d'OS/2.</td>
		</tr>
		<tr>
			<td><b>APPS/NNTPCLI.PAS</b></td>
			<td>Client Usenet (dossier Outils réseau du bureau) : lecteur de <b>nouvelles Usenet</b> (protocole <b>NNTP</b>, RFC 3977) complet en un seul fichier source (PMWIN, PMGPI, PMMERGE, DOSCALLS, TCPIP32, TLS32) : abonnements parmi tous les groupes du serveur, liste des articles en <b>fils de discussion</b> (tri par date, numéro, sujet ou auteur), lecture avec citations en couleur, MIME (quoted-printable, base64, multipart, HTML), en-têtes RFC 2047, pièces jointes et uuencode, rédaction d'un article ou d'une réponse citée, annulation, TLS (port 563), AUTHINFO, marques de lecture au format .newsrc ; trois volets, menus, barre d'outils et boîtes grises d'OS/2.</td>
		</tr>
		<tr>
			<td><b>APPS/GOPHERCL.PAS</b></td>
			<td>Client Gopher (dossier Outils réseau du bureau) : navigateur de l'<b>espace Gopher</b> (RFC 1436, adresses gopher:// de la RFC 4266) en un seul fichier source (PMWIN, PMGPI, PMMERGE, DOSCALLS, TCPIP32) : menus dessinés avec une icône par type d'élément, documents texte, recherches (type 7), téléchargement des fichiers binaires et des images dans C:\RESEAU\GOPHER\, liens Web ouverts dans le Navigateur Web, UTF-8 ou Latin-1 détecté, historique, signets, page d'accueil ; connexion dans une tâche séparée (l'interface n'est jamais bloquée) ; menus, barre d'outils et boîtes grises d'OS/2.</td>
		</tr>
		<tr>
			<td><b>APPS/TELEGRAM.PAS</b></td>
			<td>Messagerie Telegram (dossier Outils réseau) : client <b>Telegram</b> pour un vrai compte, en un seul fichier source (PMWIN, PMGPI, DOSCALLS, TCPIP32, TLS32, CAMERA.DLL) : protocole <b>MTProto 2.0</b> (clé d'autorisation Diffie-Hellman, AES-256 IGE, RSA, SRP pour la validation en deux étapes) par TCP ou HTTPS, conversations, messages, photos ; la <b>caméra USB</b> sert aux photos (JPEG) et aux messages vidéo (H.264 dans du MP4, vidéos rondes) ; schéma TL écrit dans le source par <code>TOOLS/MKTL.PY</code>.</td>
		</tr>
		<tr>
			<td><b>APPS/WEBSRV.PAS</b></td>
			<td>Serveur Web (dossier Outils réseau du bureau) : un seul fichier source pour le serveur (<code>WEBSRV /SERVICE</code> : HTTP/1.1, HTTPS en TLS 1.3, hôtes virtuels, pages <b>.psp</b> (Pascal Server Pages), <b>.asp</b> (VBScript) et <b>.php</b> (PHP) compilées et exécutées dans le serveur) et sa console de Presentation Manager dans le style d'IIS (arbre des sites et des fonctionnalités, panneau qui suit l'arbre, volet Actions, menus déroulants) ; démarrage avec OS/2 par une ligne <code>RUN=</code> de CONFIG.SYS, désactivé par défaut.</td>
		</tr>
		<tr>
			<td><b>APPS/MIGTOOLS.PAS</b></td>
			<td>Outil de migration (dossier Système OS2-Zero du bureau) : assistant de sept étapes (destination, taille du disque, contenu, Bureau à distance, Serveur SSH, connexion au nuage, fabrication et téléversement) dans une fenêtre de Presentation Manager à menus déroulants ; images de disque RAW/IMG, VHD fixe ou dynamique, VDI, VMDK et QCOW2 ; contenu : tout le disque, le système et les composants de base, ou le Serveur Web seulement (disque neuf construit avec son volume HPFS) ; Amazon Web Services (instantané EBS direct puis AMI) et Oracle Cloud Infrastructure (Object Storage puis image personnalisée en mode émulé) en HTTPS avec vérification des certificats ; clé USB amorçable (écrite par l'INT 13h du BIOS). Se compile aussi avec Free Pascal pour les essais sous Linux.</td>
		</tr>
		<tr>
			<td><b>APPS/RDPSRV.PAS</b></td>
			<td>Serveur Bureau à distance (dossier Outils réseau du bureau) : serveur RDP (port 3389) toujours chiffré (TLS 1.3 ou 1.2) et authentifié avant la session (NLA : CredSSP, NTLMv2), comptes et mots de passe obligatoires, fenêtre de Presentation Manager à menus déroulants (Paramètres, Utilisateurs), paramètres <code>/?</code>, <code>/START</code>, <code>/PORT:n</code> ; démarrage avec OS/2 par une ligne <code>RUN=</code> de CONFIG.SYS, désactivé par défaut. Se compile aussi avec Free Pascal pour les essais sous Linux.</td>
		</tr>
		<tr>
			<td><b>APPS/SSHSRV.PAS</b></td>
			<td>Serveur SSH (dossier Outils réseau du bureau) : serveur SSH-2 (port 22) toujours chiffré (curve25519-sha256, clé d'hôte ecdsa-sha2-nistp256, aes128-gcm@openssh.com ou aes128-ctr avec hmac-sha2-256, échange de clés strict contre l'attaque Terrapin), compte et mot de passe obligatoires (PBKDF2-HMAC-SHA-256 salé), clés d'accès Ed25519, ECDSA P-256 et RSA (Fichier → <b>Exporter</b> une clé .pem/.ppk pour OpenSSH, PuTTY ou MobaXterm, ou <b>Importer</b> une clé .pem/.ppk/.pub existante), session CMD.EXE dans un pseudo-terminal du noyau (<code>ssh hôte commande</code> : CMD.EXE /C), fenêtre de Presentation Manager à menus déroulants (Paramètres, Utilisateurs), paramètres <code>/?</code>, <code>/START</code>, <code>/PORT:n</code> ; démarrage avec OS/2 par une ligne <code>RUN=</code> de CONFIG.SYS. Se compile aussi avec Free Pascal pour les essais sous Linux.</td>
		</tr>
		<tr>
			<td><b>APPS/GAMESRV.PAS</b></td>
			<td>Serveur de jeux (dossier Outils réseau du bureau) : protocole GNP/1 sur TCP 7700, comptes des joueurs (mot de passe jamais transmis ni enregistré, ou clef d'accès .GSK ; invités facultatifs), salons de 2 à 6 joueurs (partie rapide, nouveau salon, rejoindre), relais en temps réel des paquets des jeux à plusieurs (Blox, Bataille de chars, Bataille navale, Échecs, Dames, Puissance 4, Billard, Soccer, Tic-Tac-Toe, Backgammon, Immopolis…), statistiques et trophées cumulés des postes OS2-Zero (GAMERS.DLL), classements Elo, ressources utilisées ; fenêtre de Presentation Manager à l'arbre (dans le genre du Serveur Web) ; démarrage avec OS2-Zero par une ligne <code>RUN=</code> de CONFIG.SYS ; le serveur s'arrête quand on ferme l'application. Se compile aussi avec Free Pascal pour les essais sous Linux.</td>
		</tr>
		<tr>
			<td><b>DLL/GAMENET.PAS</b></td>
			<td>GAMENET.DLL : API cliente du Serveur de jeux pour les jeux (boîte « Jouer en ligne », connexion par mot de passe, clef ou en invité, salons, envoi et réception des paquets de jeu sans jamais bloquer la minuterie du jeu, résultats, classement, envoi des statistiques de GAMERS.DLL). Facultative : sans elle, les jeux se jouent seuls comme avant.</td>
		</tr>
		<tr>
			<td><b>APPS/UPADMIN.PAS</b></td>
			<td>UniPascal Administration (dossier Outils réseau du bureau) : installe UniPascal (archive UNIPASCL.PAK) dans <code>C:\SERVER\UNIPASCAL</code>, ajoute son site au Serveur Web, initialise sa base Btrieve, démarre et arrête le serveur, sauvegarde la base, déploie un environnement vers un autre (DEV → PROD), diagramme de l'architecture ; menus et apparence d'OS/2, travaux de fond sans figer le bureau.</td>
		</tr>
		<tr>
			<td><b>UNIPASCAL/</b></td>
			<td>UniPascal : CRM et gestion d'entreprise dans l'esprit de Dynamics, en pages PSP (<code>WEB/</code> : CRM, ventes, finances, inventaire, administration ; <code>STUDIO/</code> : personnalisation) dont les règles d'affaires sont dans des unités Pascal (<code>UNIT/</code>), sur une base au format de Btrieve 5.x (<code>DB/</code>). Empaqueté par <b>TOOLS/MKPAK.PAS</b> en UNIPASCL.PAK.</td>
		</tr>
		<tr>
			<td><b>APPS/NOTEPAD.PAS</b></td>
			<td>Bloc-notes (dossier Productivité du bureau) : le Bloc-notes de Pasdows 95 porté de l'API Win32 vers celle d'OS/2 (PMWIN, DOSCALLS).</td>
		</tr>
		<tr>
			<td><b>REPLACE.PAS</b></td>
			<td>Cette commande permet de remplacer un fichier. Cette commande est un équivalent du DOS.</td>
		</tr>
		<tr>
			<td><b>RESTORE.PAS</b></td>
			<td>Cette commande permet de restaurer les fichiers sauvegardés par BACKUP, à leur chemin d'origine, depuis des disquettes (demandées une par une, parties recollées) ou une unité de disque dur (/S, /P, /M, /N, /B:, /A:, /E:, /L:).</td>
		</tr>
		<tr>
			<td><b>SCANDISK.PAS</b></td>
			<td>ScanDisk (dossier Système OS2-Zero du bureau) : port pour Presentation Manager de ScanDisk de Pasdows 95. Vérification standard ou minutieuse (balayage de surface) des unités FAT12, FAT16, FAT32, HPFS et NTFS, carte du disque, correction par le pilote du volume, rapport enregistrable.</td>
		</tr>
		<tr>
			<td><b>SETVER.PAS</b></td>
			<td>Cette commande permet de gérer la table des versions de DOS (C:\SETVER.DAT) : <code>SETVER [lecteur:chemin]</code> liste la table, <code>SETVER fichier n.nn</code> ajoute une entrée, <code>SETVER fichier /DELETE [/QUIET]</code> l'enlève ; le noyau relit la table et la session DOS rend cette version (INT 21h fonction 30h) au programme nommé.</td>
		</tr>
		<tr>
			<td><b>SHARE.PAS</b></td>
			<td>Cette commande permet d'activer le contrôle du partage des fichiers dans le noyau : <code>SHARE [/F:espace] [/L:verrous]</code> (modes de partage d'OS/2 pour tous les systèmes de fichiers, espace des noms et nombre de verrous limités) ; sans paramètre, elle affiche l'état et les fichiers ouverts.</td>
		</tr>
		<tr>
			<td><b>SORT.PAS</b></td>
			<td>Cette commande permet de trier une fichier texte ASCII et de retourner le résultat. Cette commande est un équivalent de la commande du DOS.</td>
		</tr>
		<tr>
			<td><b>SUBST.PAS</b></td>
			<td>Cette commande permet d'associer une lettre d'unité à un répertoire : <code>SUBST X: C:\CHEMIN</code>, <code>SUBST X: /D</code> pour l'enlever, <code>SUBST</code> seul pour la liste (même table du noyau que JOIN), d'après SUBST.PAS de MSDOS-0.</td>
		</tr>
		<tr>
			<td><b>TASKMGR.PAS</b></td>
			<td>Gestionnaire des tâches de Presentation Manager : applications, processus, performances (processeur et mémoire), réseau et utilisateurs, dans le style du Gestionnaire des tâches de Windows XP avec l'apparence d'OS/2 Warp 3.</td>
		</tr>
		<tr>
			<td><b>TRACEFMT.PAS</b></td>
			<td>Tampon de traçage (dossier Système OS2-Zero) : affiche dans une fenêtre de Presentation Manager les événements du tampon de traçage du noyau (TRACEBUF=, TRACE ON), du plus récent au plus ancien, en couleur selon le type ; menus Fichier, Traçage (ON, OFF, suspendre, reprendre, vider), Affichage (ordre, actualisation automatique) et Aide ; <code>TRACEFMT /F:fichier</code> écrit la liste dans un fichier texte.</td>
		</tr>
		<tr>
			<td><b>TREE.PAS</b></td>
			<td>Cette commande permet d'afficher un arbre de répertoire.</td>
		</tr>
		<tr>
			<td><b>UNDELETE.PAS</b></td>
			<td>Cette commande permet de récupérer les fichiers effacés gardés dans le répertoire de DELDIR (<code>SET DELDIR=C:\DELETE,512;</code>) : <code>UNDELETE [[unité:]chemin]nomfich [/L] [/S] [/A] [/F]</code> (/L liste, /S sous-répertoires, /A sans question, /F efface définitivement).</td>
		</tr>
		<tr>
			<td><b>UNPACK.PAS</b></td>
			<td>Cette commande permet d'extraire les fichiers d'une archive PAK d'OS2-Zero (comme UNIPASCL.PAK) : <code>UNPACK [unité:[chemin]]nomfich [unité:[chemin]] [/V] [/F] [/N:nomfich]</code> ou <code>UNPACK nomfich /SHOW</code> pour lister le contenu.</td>
		</tr>
		<tr>
			<td><b>APPS/VIEW.PAS</b></td>
			<td>VIEW (Référence des commandes, dossier Système OS2-Zero) : visualiseur des documents en ligne .INF et des aides .HLP de l'IPF (table des matières, index, recherche, liens, historique) ; <code>VIEW [unité:chemin]nomfich [sujet]</code> ou <code>VIEW /sujet</code> (livres de SET BOOKSHELF). TOOLS/IPFC.PAS compile les sources IMAGE/VIEW/*.IPF en CMDREF.INF et VIEW.INF.</td>
		</tr>
		<tr>
			<td><b>VMDISK.PAS</b></td>
			<td>Cette commande permet de copier une disquette dans un fichier image brut : <code>VMDISK A: C:\VMB\DOS.IMG</code> ou <code>VMDISK A: C: \VMB DOS.IMG</code> (360 Ko à 2,88 Mo, format reconnu tout seul).</td>
		</tr>
		<tr>
			<td><b>XCOPY.PAS</b></td>
			<td>Cette commande permet d'effectuer la copie étendue avec sous-répertoire de fichier(s) vers un nouvel emplacement.</td>
		</tr>
		<tr>
			<td><b>XDFCOPY.PAS</b></td>
			<td>Cette commande permet de copier une disquette par un fichier image : <code>XDFCOPY A: fichier</code> (disquette vers image), <code>XDFCOPY fichier A:</code> (image vers disquette, vérifiée piste par piste) ou <code>XDFCOPY A: fichier A:</code> (les deux : copie de disquette par une image). Les disquettes XDF de 1,86 Mo d'IBM ne sont pas lisibles (secteurs de 512 octets seulement).</td>
		</tr>
	</table>

<h2>Jeux (KLONDIKE.PAS, ECHECS.PAS, MAHJONGG.PAS, SUDOKU.PAS, OTHELLO.PAS, TILEMAN.PAS, HEX2048.PAS, BACKGAM.PAS, POKER.PAS, BILLARD.PAS, CHECKERS.PAS, YATHZEE.PAS, BATTLE.PAS, POWER4.PAS, SOKOBAN.PAS, BACCARAT.PAS, HANOIS.PAS, BABY.PAS, 421.PAS, CENTIPED.PAS, ASTEROID.PAS, BADUGI.PAS, TTT.PAS, BASEBALL.PAS, EXCAVAT.PAS, PINBALL.PAS, BARBU.PAS, BREAKOUT.PAS, BATAILLE.PAS, INVADERS.PAS, FREECELL.PAS, MISSILE.PAS, L25.PAS, BUBBLE.PAS, BLACKJAK.PAS, BLOX.PAS, GOLF.PAS, FROGGER.PAS, HANGMAN.PAS, LIGHTS.PAS, LUNAR.PAS, BOSTON.PAS, CANNONBA.PAS, BINGO.PAS, CRAPS.PAS, ROULETTE.PAS, XIANGQI.PAS, TTT3D.PAS, PATIENCE.PAS, PLOMBIER.PAS, SOCCER.PAS, 747.PAS, ANAGRAM.PAS, 1942.PAS, KENO.PAS, LODERUNN.PAS, ARRAYP.PAS, MARSIEN.PAS, MAITMOTS.PAS, CHARS.PAS, PCMAN.PAS, DOMINO.PAS, BOWLING.PAS, MASTERMD.PAS, MOUSETRP.PAS, MONOPOLY.PAS, FERME.PAS, ZOO.PAS, SMILINGS.PAS, IMPERIUM.PAS, WINTER.PAS, VIVEO.PAS)</h2>

Comme OS/2 Warp 3, le bureau a un dossier <b>Jeux</b> avec cinquante-huit jeux de Presentation Manager, écrits en Pascal et compilés par OS2PC. Ce sont des réalisations originales des jeux traditionnels (dessins vectoriels faits par les programmes, aucune image d'IBM). Ils s'exécutent dans la session de Presentation Manager, en même temps que le bureau ; le programme d'installation les copie si le composant « Jeux » est choisi (le dossier n'affiche que les jeux présents).

<img width="640" height="480" alt="OS/2-0 : le dossier Jeux du bureau" src="IMAGE/JEUX.png" />

<table>
	<tr><th>Jeu</th><th>Description</th></tr>
	<tr><td><b>Solitaire - Klondike</b> (KLONDIKE.EXE)</td><td>La patience Klondike : pioche, défausse, quatre fondations (de l'as au roi par couleur), sept colonnes (rouge et noir en alternance, un roi seul dans une colonne vide). Glisser une carte (et celles qui la recouvrent) ou cliquer la carte puis sa destination ; double clic : vers sa fondation ; une carte cachée se retourne d'un clic. Menus Partie (Nouvelle partie F2, Annuler Ctrl+Z, Terminer automatiquement), Options (tirer 1 ou 3 cartes), Aide. Score : fondation +10, défausse vers une colonne +5, carte retournée +5, fondation vers une colonne −15, pioche recyclée −100 (tirage de 1). Paramètre <code>/SEED:n</code> : donne reproductible.</td></tr>
	<tr><td><b>Échecs</b> (ECHECS.EXE)</td><td>Toutes les règles : roque (petit et grand), prise en passant, promotion, échec, mat, pat, règle des 50 coups, matériel insuffisant. L'ordinateur joue les noirs (ou les blancs, ou personne : Deux joueurs) : recherche alpha-bêta à 1, 2 ou 3 demi-coups selon le niveau (facile, moyen, difficile), puis recherche des prises ; évaluation par le matériel et la position des pièces. Cliquer une pièce marque ses cases d'arrivée ; dernier coup encadré ; liste des coups en notation française (R, D, T, F, C ; <code>O-O</code>, <code>+</code>, <code>#</code>) ; Ctrl+Z annule le coup du joueur et la réponse. <b>En ligne</b> : Le menu <b>Partie → Jouer en ligne...</b> d'Échecs ouvre la boîte du Serveur de jeux (GAMENET.DLL, chargée seulement à ce moment ; identifiant du jeu <code>CHESS</code>). La place 0 du salon joue les Blancs, la place 1 les Noirs ; l'échiquier est tourné pour que chacun voie ses pièces en bas. Chaque coup (case de départ, case d'arrivée, promotion) est envoyé à l'adversaire, qui le vérifie avec ses propres règles avant de le jouer : un coup illégal ou hors de son tour arrête la partie. La ligne d'état indique « à vous de jouer » ou « au tour de &lt;nom&gt; ». Pas d'annulation, de conseil ni d'ordinateur en ligne ; « Nouvelle partie » demande d'abandonner (partie perdue). Mat, pat, nulles (50 coups, matériel insuffisant) et abandon sont envoyés au serveur (GnResult), qui tient les statistiques ; si l'adversaire quitte, on gagne par forfait.</td></tr>
	<tr><td><b>Mahjongg Solitaire</b> (MAHJONGG.EXE)</td><td>144 tuiles en cinq étages selon la disposition de la tortue : cercles, bambous et caractères de 1 à 9, vents (E, S, O, N), dragons rouge, vert et blanc (4 de chaque), 4 fleurs et 4 saisons (deux fleurs ou deux saisons forment une paire). On retire les paires de tuiles libres (rien dessus, côté gauche ou droit dégagé). Chaque donne est faisable : elle est construite en vidant un plateau plein par paires de tuiles libres. Indice (I), Annuler (Ctrl+Z), Recommencer la partie, nombre de tuiles et de paires jouables, fin de partie détectée ; <code>/SEED:n</code>.</td></tr>
	<tr><td><b>Sudoku</b> (SUDOKU.EXE)</td><td>Porté du prototype <code>SODOKU.PAS</code> du dépôt 7iles (Turbo Pascal et BGI, clavier seulement) vers Presentation Manager. Remplir la grille de 9 × 9 pour que chaque ligne, colonne et carré de 3 × 3 contienne une fois les chiffres de 1 à 9. Chaque grille est construite au hasard (solution complète par retour arrière, puis cases retirées par paires symétriques tant que la solution reste unique ; le prototype ne vérifiait pas les carrés) ; niveaux Facile, Moyen et Difficile (38, 30 et 25 chiffres donnés environ). Cliquer une case puis un chiffre du pavé, ou taper 1 à 9 ; bouton 2, Suppr ou Espace : effacer. Chiffres donnés sur fond gris, les vôtres en bleu, ceux en conflit en rouge, le même chiffre éclairé dans toute la grille. Menu Partie : nouvelle partie (F2), recommencer, annuler (Ctrl+Z), indice (I), vérifier (V : chiffres faux sur fond rouge), solution, niveau ; chronomètre dans la barre d'état ; <code>/SEED:n</code>.</td></tr>
	<tr><td><b>Othello</b> (OTHELLO.EXE)</td><td>Porté du prototype <code>OTHELLO.PAS</code> du dépôt 7iles (Turbo Pascal et BGI, clavier seulement, écran de titre) vers Presentation Manager. Avoir le plus de pions de sa couleur à la fin : chaque coup doit encadrer en ligne droite au moins un pion adverse, et tous les pions encadrés sont retournés ; qui ne peut pas jouer passe son tour (automatiquement), la partie finit quand personne ne peut jouer. Contre l'ordinateur (vous jouez les noirs) ou à deux joueurs ; niveaux Facile (coup glouton avec du hasard, comme le prototype), Moyen (poids des cases et mobilité) et Difficile (recherche alpha-bêta sur quatre demi-coups). Cliquer une case, ou flèches et Entrée ; coups possibles marqués d'un point, dernier coup d'un carré rouge ; H : indices (nombre de pions retournés par chaque coup) ; Ctrl+Z annule jusqu'au dernier coup du joueur ; panneau des scores, menus Partie et Aide, barre d'état ; résultat en fin de partie. <code>/SEED:n</code> ; <code>/AUTO</code> : l'ordinateur joue les deux couleurs (démonstration).</td></tr>
	<tr><td><b>TileMan</b> (TILEMAN.EXE)</td><td>Porté du prototype <code>TILEMAN.PAS</code> du dépôt 7iles (Turbo Pascal et BGI, clavier seulement, écrans de titre et de fin) vers Presentation Manager. Conquête de terrain sur 35 × 25 cases : le disque jaune part de son territoire (tuiles bleues) et laisse une trace (cyan) en dehors ; en y revenant, la trace et toutes les zones fermées sans ennemi deviennent territoire (le prototype ne gardait que les zones entourées, sans toucher les murs). Les ennemis rouges rebondissent en diagonale sur les murs et le territoire ; s'ils touchent le joueur ou sa trace, ou si le joueur recoupe sa trace, une vie de moins (trois vies) et retour au point de sortie. Niveau terminé à 75 % du terrain (bonus) ; chaque niveau ajoute un ennemi et les accélère. Flèches, Espace (s'arrêter dans son territoire), P ou Pause ; vitesse lente, normale ou rapide ; panneau (pointage, niveau, vies, trace, barre de progression avec l'objectif) ; bandeaux de niveau, de pause et de fin. Dessin seulement de ce qui change (pas de scintillement) ; le jeu s'arrête de lui-même pendant les menus et les boîtes de message. <code>/SEED:n</code> ; <code>/AUTO</code> : pilote automatique (démonstration).</td></tr>
	<tr><td><b>Hex 2048</b> (HEX2048.EXE)</td><td>Porté du prototype <code>HEX2048.PAS</code> du dépôt 7iles vers Presentation Manager. Le 2048 sur une grille hexagonale de 19 cases (3-4-5-4-3) : glisser toutes les tuiles dans une des six directions ; deux tuiles égales qui se rencontrent fusionnent une fois par glissement, le pointage gagne leur somme, une tuile (2, ou 4 une fois sur dix) apparaît ; atteindre 2048 (continuer ensuite), fin quand plus rien ne glisse. Le prototype ne déplaçait chaque tuile que d'une case et ajoutait quatre tuiles par coup. Touches Q W E A S D (comme le prototype), 7 8 9 1 2 3 du pavé numérique, Début, Pg préc, Fin, Pg suiv, flèches haut et bas ; clic sur le plateau du côté où glisser, ou sur la rose des directions ; Ctrl+Z annule le dernier glissement ; tuiles en relief avec une couleur par valeur, nouvelle tuile qui apparaît en grandissant ; meilleur pointage de la séance. <code>/SEED:n</code> ; <code>/AUTO</code> : l'ordinateur joue seul.</td></tr>
	<tr><td><b>Backgammon</b> (BACKGAM.EXE)</td><td>Porté du prototype <code>BACKGAM.PAS</code> du dépôt 7iles (coups tapés par lettres de cases) vers Presentation Manager, avec les règles complètes que le prototype n'avait pas : barre et entrée, pions frappés, sortie des pions (avec un dé plus fort si aucun pion plus loin), obligation de jouer le plus de dés possible (ou le plus fort), doubles joués quatre fois, lancer d'ouverture, gammon et backgammon (2 et 3 points). Plateau en bois avec les numéros des cases, pions blancs (vous) et noirs (l'ordinateur), plateau de sortie, dés dessinés (grisés une fois joués). Lancer les dés (bouton, Espace ou clic sur le plateau), cliquer un pion blanc : ses cases d'arrivée sont marquées d'un point jaune ; Ctrl+Z remet les pions du tour ; les coups de l'ordinateur sont joués un à un, ses cases d'arrivée marquées en cyan. L'ordinateur Normal évalue toutes ses suites de coups (course, pions exposés aux coups directs et indirects, cases faites, barrages, pions sur la barre) ; Facile joue au hasard. Panneau : course (pips) et pions sortis de chacun, parties gagnées. <code>/SEED:n</code> ; <code>/AUTO</code> : l'ordinateur joue les deux couleurs. <b>En ligne</b> : <b>Partie → Jouer en ligne...</b> (identifiant <code>BACKGAM</code>) : chaque joueur voit ses pions en blanc, en bas à droite comme hors ligne. Le lancer d'ouverture vient de la graine commune du salon (les deux postes tirent les mêmes dés) ; ensuite le joueur au trait lance ses dés et joue. Rien n'est envoyé tant qu'il peut encore annuler (Ctrl+Z) : à la fin du tour, les dés et les pions joués partent d'un seul paquet, et l'adversaire revérifie chaque pion avec ses propres règles (jouer le plus de dés possible, le plus fort...) avant de les rejouer un par un ; un tour incohérent arrête la partie. Le premier qui sort ses quinze pions gagne 1, 2 ou 3 points (simple, gammon, backgammon), envoyés au serveur de jeux ; un adversaire qui quitte perd par forfait.</td></tr>
	<tr><td><b>Poker</b> (POKER.EXE)</td><td>Porté du prototype <code>POKER.PAS</code> du dépôt 7iles (Turbo Pascal et BGI) vers Presentation Manager. Poker à cinq cartes (draw) contre l'ordinateur : chacun mise (10, 25, 50 ou 100 $ ; 50 $ comme le prototype) et reçoit cinq cartes ; on choisit les cartes à échanger (clic ou 1 à 5), puis Abattre, Relancer (doubler la mise : l'ordinateur suit ou se couche selon sa main) ou Se coucher. Mains nommées en français (« Paire de rois », « Full aux dames par les 3 »…) ; à combinaison égale, les hauteurs départagent (le prototype ne comparait que les combinaisons). L'ordinateur échange comme un joueur (garde ses paires, tire à la couleur ou à la quinte ouverte, sinon garde sa figure). Cartes dessinées comme celles du Solitaire, tapis vert, argent (1000 $ au départ), donnes gagnées ; menu Aide : règles et liste des combinaisons. <code>/SEED:n</code>.</td></tr>
	<tr><td><b>Billard</b> (BILLARD.EXE)</td><td>Porté du prototype <code>BILLARD.PAS</code> du dépôt 7iles (visée aux flèches, écran de titre) vers Presentation Manager. Billard américain à 8 boules : après la casse, le premier qui empoche prend les pleines (1 à 7) ou les rayées (9 à 15) ; on rejoue tant qu'on empoche une de ses boules sans faute ; la 8 en dernier (trop tôt ou avec une faute : partie perdue) ; fautes : blanche empochée (remise sur son point), aucune boule touchée, première boule touchée qui n'est pas des siennes. Physique en virgule fixe : frottement du tapis, chocs élastiques entre boules, rebonds amortis sur les bandes, six poches. Visée à la souris (la queue suit le pointeur ; ligne de visée et boule fantôme sur la première boule touchée) ; maintenir le bouton dose la puissance (jauge), le relâcher tire ; ou flèches, Espace (puissance) et Entrée comme le prototype. Contre l'ordinateur (il vise la boule la mieux placée vers une poche par la méthode de la boule fantôme ; Facile ou Normal) ou à deux joueurs. La table est dessinée dans une image en mémoire de 256 couleurs, affichée par GpiDrawBits seulement là où les boules bougent : pas de scintillement. <code>/SEED:n</code> ; <code>/AUTO</code>. <b>En ligne</b> : <b>Partie → Jouer en ligne...</b> (identifiant <code>BILLARD</code>) : la graine commune du salon place le même triangle sur les deux postes ; la place 0 casse. Pendant qu'un joueur vise, l'autre voit sa queue bouger (paquet de visée, au plus cinq fois par seconde) ; le tir (direction et puissance) est rejoué par les deux postes avec la même physique en entiers, puis le tireur envoie les positions finales des seize boules pour recaler l'autre poste. Un tir hors de son tour ou une boule hors de la table arrête la partie. La 8 empochée termine la partie et le résultat va au serveur de jeux.</td></tr>
	<tr><td><b>Dames</b> (CHECKERS.EXE, autrefois « Checkers »)</td><td>Porté du prototype <code>CHECKERS.PAS</code> du dépôt 7iles (deux curseurs au clavier, historique des coups) vers Presentation Manager. Dames anglaises sur les cases foncées : un pion avance d'une case en diagonale et prend en sautant (vers l'avant), en rafle tant qu'il peut ; prise obligatoire ; un pion qui atteint la dernière rangée devient dame (couronne) et va dans les quatre directions ; plus de pion ou de coup : partie perdue ; 40 coups chacun sans prise ni pion avancé : nulle (le prototype n'avait ni prise obligatoire, ni rafle, ni prise par les dames). Contre l'ordinateur (recherche alpha-bêta qui poursuit les prises au-delà de l'horizon ; Facile, Moyen, Difficile) ou à deux ; on choisit qui commence, comme le prototype. Clic sur un pion puis sur une case marquée d'un point (une rafle se joue sur sa case d'arrivée), ou flèches et Entrée ; dernier coup encadré ; liste des coups en notation du prototype (colonne et rangée, <code>x</code> pour une prise) ; Ctrl+Z. <code>/SEED:n</code> ; <code>/AUTO</code>. <b>En ligne</b> (Partie → Jouer en ligne..., GAMENET.DLL et Serveur de jeux) : deux joueurs à distance ; la place 0 du salon a les blancs (en bas) et commence, la place 1 a les rouges. Un coup est envoyé avec tout son chemin (départ et chaque arrivée d'une rafle) ; à la réception, il doit être l'un des coups permis (prise obligatoire, rafle complète), sinon la partie est arrêtée. Pas de coup pendant le tour de l'adversaire, pas d'annulation en ligne ; Nouvelle partie ou un autre mode demandent d'abandonner (la partie est perdue). Le résultat (gagné, perdu ou nul) est envoyé au Serveur de jeux ; un adversaire qui quitte perd par forfait.</td></tr>
	<tr><td><b>Yahtzee</b> (YATHZEE.EXE)</td><td>Porté du prototype <code>YATHZEE.PAS</code> du dépôt 7iles (mode texte, feuille de pointage en caractères semi-graphiques) vers Presentation Manager. Treize tours d'au plus trois lancers de cinq dés ; on garde des dés d'un clic (ou 1 à 5) entre les lancers, puis on clique une case libre de sa colonne, où les points possibles sont affichés en gris sur fond jaune. Section supérieure (as à six, prime de 35 à partir de 63 points), brelan, carré, full (25), petite suite (30), grande suite (40), Yahtzee (50, puis prime de 100 par Yahtzee de plus), chance. Seul (comme le prototype), contre l'ordinateur (il garde ses dés selon les cases libres et choisit la case qui rapporte le plus) ou à deux joueurs ; dés qui roulent ; meilleur pointage de la séance. <code>/SEED:n</code> ; <code>/AUTO</code>.</td></tr>
	<tr><td><b>Bataille navale</b> (BATTLE.EXE)</td><td>Jeu écrit pour OS/2-0 (sans prototype), le jeu classique de la bataille navale : chaque joueur place en secret sa flotte sur une grille de 10 × 10 (porte-avions 5 cases, cuirassé 4, croiseur 3, sous-marin 3, torpilleur 2), puis on tire chacun son tour sur une case de la grille adverse : dans l'eau (point blanc), touché (feu), touché-coulé ; le premier qui coule toute la flotte adverse gagne. Option tir en salve : autant de tirs par tour que de navires encore à flot. Chaque type de navire a sa silhouette : vue de dessus sur la grille (pont d'envol et îlot du porte-avions, trois tourelles du cuirassé, kiosque du sous-marin…) et de profil sur l'eau dans le panneau de placement et la liste de la flotte. Placement à la souris (le navire suit le pointeur, vert s'il tient, rouge sinon ; bouton 2 ou R : pivoter ; un clic sur un navire placé le reprend) ou au clavier, ou au hasard (A). Modes : humain contre l'ordinateur (par défaut), deux joueurs (un rideau cache la flotte de l'autre entre les tours) et ordinateur contre ordinateur. L'ordinateur Normal tire selon la densité des positions encore possibles des navires restants et achève les navires touchés ; Facile tire au hasard autour de ses coups au but. En cinq langues : français, anglais, espagnol, italien et allemand (menu Langue, qui refait les menus ; au départ la langue du système, <code>SET LANGUAGE=</code> de CONFIG.SYS, ou <code>/LANG:FR</code>, <code>EN</code>, <code>ES</code>, <code>IT</code>, <code>DE</code>). <code>/SEED:n</code> ; <code>/AUTO</code>. <b>En ligne</b> (Partie → Jouer en ligne..., GAMENET.DLL et Serveur de jeux) : deux joueurs à distance placent chacun leur flotte, qui reste cachée : seul son propriétaire la connaît et annonce le résultat de chaque tir (dans l'eau, touché ou coulé ; un navire coulé est dévoilé). La place 0 du salon tire la première ; un tir par tour (pas de salve en ligne). Tout est vérifié : numéro du tir, tour, case pas encore visée, nombre de touches de chaque navire (un navire n'est coulé qu'à sa dernière case). À la fin, chacun dévoile sa flotte, qui doit correspondre à toutes ses réponses (sinon un message le signale). Nouvelle partie ou un autre mode pendant la partie demandent d'abandonner (la partie est perdue) ; un adversaire qui quitte perd par forfait. Les messages du jeu en ligne existent dans les cinq langues du jeu.</td></tr>
	<tr><td><b>Puissance 4</b> (POWER4.EXE)</td><td>Porté du prototype <code>POWER4.PAS</code> du dépôt 7iles (Turbo Pascal et BGI) vers Presentation Manager. Aligner quatre jetons de sa couleur (horizontale, verticale ou diagonale) sur la grille de 7 colonnes et 6 rangées ; chaque jeton tombe au plus bas de la colonne choisie (chute animée) ; grille pleine : nulle ; l'alignement gagnant est marqué. Contre l'ordinateur (vous avez les rouges, comme le prototype ; l'ordinateur peut commencer) ou à deux joueurs. L'ordinateur cherche par alpha-bêta (Facile 2 demi-coups avec du hasard, Moyen 5, Difficile 7) en comptant les alignements encore possibles ; le prototype ne voyait que le coup gagnant immédiat. Clic sur une colonne (le jeton suit la souris au-dessus de la grille), flèches et Entrée, 1 à 7 ; Ctrl+Z annule jusqu'au dernier coup du joueur ; victoires et parties nulles comptées. <code>/SEED:n</code> ; <code>/AUTO</code>. <b>En ligne</b> (Partie → Jouer en ligne..., GAMENET.DLL et Serveur de jeux) : deux joueurs à distance ; la place 0 du salon a les rouges et commence, la place 1 a les jaunes. Chaque coup reçu est vérifié (numéro du coup, tour de l'adversaire, colonne pas pleine) ; un paquet incohérent arrête la partie. Pendant le tour de l'adversaire, on ne peut pas jouer ; pas d'annulation en ligne ; Nouvelle partie demande d'abandonner (la partie est perdue). Le résultat (gagné, perdu ou nul) est envoyé au Serveur de jeux ; un adversaire qui quitte perd par forfait.</td></tr>
	<tr><td><b>Soko-Ban</b> (SOKOBAN.EXE)</td><td>Porté du prototype <code>SOKOBAN.PAS</code> du dépôt 7iles (1992, Turbo Pascal en mode texte) vers Presentation Manager, avec ses 85 étages repris tels quels. Pousser toutes les caisses sur les cibles : le magasinier pousse une caisse à la fois en marchant contre elle, il ne peut ni tirer ni pousser deux caisses. Murs de briques roses en relief, caisses en bois (vertes une fois rangées), cibles en losange, magasinier dessiné. Flèches pour marcher et pousser ; clic sur une case libre : le magasinier y va par le plus court chemin (sans pousser) ; clic sur une caisse voisine : la pousser. Annulation illimitée (Ctrl+Z ou Retour arrière), F10 ou Échap (recommencer), F8 et F9 (étage précédent et suivant, comme le prototype), choix de l'étage parmi les 85 (F2 ; étages réussis en vert), démonstration de l'étage 1 (F3, la solution du prototype) ; pas, poussées, caisses rangées, record de la séance. <code>/LEVEL:n</code> ; <code>/DEMO</code>. Se joue aussi à la manette USB (menu Manette) : croix ou stick pour marcher, avec répétition quand on les tient, B pour annuler un pas, Y pour recommencer, LB et RB pour changer d'étage, Menu pour choisir l'étage, A pour passer à l'étage suivant, et une petite vibration à chaque caisse posée sur une cible.</td></tr>
	<tr><td><b>Baccarat</b> (BACCARAT.EXE)</td><td>Porté du prototype <code>BACCARAT.PAS</code> du dépôt 7iles (Turbo Pascal et BGI) vers Presentation Manager : tapis vert, mains du Joueur et du Banquier, cartes dessinées (comme le Poker) montrées une à une, trois cases de mise cliquables (Joueur 1 pour 1, Banquier 0,95 pour 1, Égalité 8 pour 1) avec le jeton de la mise, sabot de six jeux, panneau de l'argent (1000 $ au départ, comme le prototype) et historique des 18 derniers coups. Règle classique du tirage (naturel 8 ou 9, troisième carte du Joueur avec 0 à 5, tableau du Banquier) ; contrairement au prototype, le naturel est appliqué et un gain rend aussi la mise. 1, 2, 3 (case), + et - (mise), Espace (distribuer), donne rapide (menu). <code>/SEED:n</code>.</td></tr>
	<tr><td><b>Tours de Hanoï</b> (HANOIS.EXE)</td><td>Porté du prototype <code>HANOIS.PAS</code> du dépôt 7iles (2011, mode texte) : socle et tiges de bois, disques de couleur en relief. Comme le prototype, la pile est sur la tige 2 et doit aller sur la tige 1 ou 3, sans poser un disque sur un plus petit (127 coups au moins pour 7 disques). Souris (cliquer une tige pour prendre son disque, puis une autre pour le poser) ou clavier (1, 2, 3 comme le « De : » et « à : » du prototype, flèches et Espace), annulation (Ctrl+Z), 3 à 8 disques (menu Disques), solution animée depuis la position courante (F3), record par nombre de disques. <code>/DISKS:n</code> ; <code>/SOLVE</code> ; <code>/NOSOUND</code>. <b>Sons</b> (menu Options → Son, ou touche S ; fabriqués dans le programme et joués par MDM.DLL, muet sans carte son) : glissando quand on prend un disque, choc de bois amorti quand on le pose, d'autant plus grave que le disque est grand (aussi pendant la solution animée), bourdonnement pour un coup illégal, glissando descendant pour l'annulation, deux notes à la nouvelle partie, fanfare quand la pile est déplacée et fanfare plus longue en nombre minimum de coups.</td></tr>
	<tr><td><b>Baby</b> (BABY.EXE)</td><td>Porté du prototype <code>BABY.PAS</code> du dépôt 7iles (2024, Turbo Pascal et BGI) avec ses images (immeuble en feu, 26 positions du bébé, pompiers, ambulance) : des bébés sautent de l'immeuble en feu et les deux pompiers doivent les faire rebondir trois fois sur leur toile jusqu'à l'ambulance. Image en mémoire (GpiDrawBits, seuls les rectangles changés sont recopiés), ciel de nuit étoilé, flammes animées, chaussée ; 25 points par bébé sauvé, vagues de 26 bébés de plus en plus rapides, trois vies. Flèches (comme le prototype), A B C ou 1 2 3, souris, pause (P). <code>/SEED:n</code> ; <code>/AUTO</code> (pompiers automatiques).</td></tr>
	<tr><td><b>421</b> (421.EXE)</td><td>Porté du prototype <code>421.PAS</code> du dépôt 7iles (Turbo Pascal et BGI) : piste de bois et de feutre, dés en relief qui roulent (le 1 rouge), 21 jetons par joueur, 11 manches. Trois lancers par manche en gardant des dés (clic ou 1 2 3, fond jaune) ; 421 (10 points), brelans (8), suites (6), sinon les as ; sur un 421 chaque autre joueur paie 2 jetons au gagnant, 1 sur un brelan ou une suite. Contre 1, 2 ou 3 ordinateurs (menu Options), qui s'arrêtent sur une combinaison. <code>/SEED:n</code> ; <code>/AUTO</code> ; <code>/OPP:n</code>.</td></tr>
	<tr><td><b>Mille-pattes</b> (CENTIPED.EXE)</td><td>Porté du prototype <code>CENTIPED.PAS</code> du dépôt 7iles (2024, mode texte de 40 × 23 caractères) vers Presentation Manager, en graphique : chaque caractère du prototype devient un carreau dessiné (jardin de nuit, bordure de pierres, champignons, mille-pattes avec tête et pattes, araignée, canon), dans une image en mémoire dont seuls les carreaux changés sont recopiés (GpiDrawBits). Les règles et les déplacements du prototype sont repris : un mille-pattes touché au milieu se coupe en deux et accélère, chaque anneau touché devient un champignon (violet), un champignon tient deux tirs, l'araignée invincible sème des champignons et détruit le canon ; pointage du prototype (50 au départ, −2 par tir, +10, +100). Un mille-pattes qui atteint la terre coûte une vie (le prototype terminait la partie). Flèches (ou 1 3, 4 6, 7 9 comme le prototype), Espace, souris (le canon suit la souris, clic pour tirer), trois vitesses (menu Options), pause. Bruitages joués par MDM.DLL (tir, champignon et anneau touchés, canon perdu, nouvelle vague ; menu Options, Son). <code>/SEED:n</code> ; <code>/AUTO</code> (canon automatique) ; <code>/NOSOUND</code>.</td></tr>
	<tr><td><b>Astéroïde</b> (ASTEROID.EXE)</td><td>Porté du prototype <code>ASTEROID.PAS</code> du dépôt 7iles (mode texte, vaisseau fixe au centre qui tourne et tire sur les astéroïdes venus des bords) vers Presentation Manager, en graphique : ciel étoilé avec nébuleuse et planète à anneaux, vaisseau dessiné qui pivote en douceur, astéroïdes de pierre ombrés et cratérisés aux contours irréguliers, tirs lumineux, explosions en particules, dans une image en mémoire dont seuls les rectangles changés sont recopiés (GpiDrawBits). Comme le prototype, le vaisseau reste au centre ; en plus, les astéroïdes arrivent par vagues de plus en plus rapides (une vague tous les 15 astéroïdes détruits), trois vies et un record. Flèches gauche et droite (tourner), Espace (tirer, tir continu en gardant la touche), souris (le vaisseau vise le pointeur, clic pour tirer), pause (P). Bruitages joués par MDM.DLL (tir, explosion des astéroïdes et du vaisseau, nouvelle vague ; menu Options, Son). <code>/SEED:n</code> ; <code>/AUTO</code> (visée automatique) ; <code>/NOSOUND</code>. Se joue aussi à la manette USB (menu Manette) : le vaisseau vise la direction du stick, la croix le fait tourner, A ou la gâchette droite tire (tir continu en la tenant), Menu met en pause, Affichage recommence la partie, et la manette vibre quand le vaisseau est touché ou qu'un astéroïde explose.</td></tr>
	<tr><td><b>Badugi</b> (BADUGI.EXE)</td><td>Porté du prototype <code>BADUGI.PAS</code> du dépôt 7iles (poker coréen à quatre cartes) : tapis vert, quatre joueurs (vous au sud contre trois ordinateurs), cartes dessinées comme au Poker, jetons et pot. Le prototype ne faisait qu'une donne et un échange ; le jeu suit maintenant la vraie règle : petite et grosse blinde (10 et 20 sur 1000 jetons), quatre tours de mise (parole, relance, se coucher, au plus quatre relances) entre trois échanges, et la vraie valeur des mains (un badugi a quatre cartes de quatre couleurs et de quatre rangs différents ; moins de cartes valables perd, puis la plus basse gagne, l'as est bas). L'ordinateur mise et échange selon sa main. Clic sur les cartes ou 1 2 3 4 pour choisir celles à échanger, C (parole ou suivre), R (relancer), P (se coucher), D (échanger), S (servi), Entrée (donne suivante). <code>/SEED:n</code> ; <code>/AUTO</code>.</td></tr>
	<tr><td><b>Tic-Tac-Toe</b> (TTT.EXE)</td><td>Porté du prototype <code>TTT.PAS</code> du dépôt 7iles (mode texte, contre l'ordinateur) : grille de 3 × 3 en relief, X verts en traits épais, O rouges en anneaux, ligne gagnante barrée, panneau des victoires, défaites et nulles. Trois niveaux (menu Options) : Facile, Moyen (la stratégie du prototype : gagner, bloquer, centre, coins) et Difficile (minimax, imbattable). L'ordinateur commence comme dans le prototype, ou vous (menu « Vous commencez »). Souris, touches 1 à 9 (comme le pavé numérique), flèches et Entrée, annulation (Ctrl+Z), N (nouvelle partie). <code>/SEED:n</code>. <b>En ligne</b> (Partie → Jouer en ligne..., GAMENET.DLL et Serveur de jeux) : deux joueurs à distance ; la place 0 du salon a les X et commence, la place 1 a les O. Chaque coup reçu est vérifié (numéro du coup, tour de l'adversaire, case libre) ; un paquet incohérent arrête la partie. Pas de coup pendant le tour de l'adversaire, pas d'annulation en ligne ; Nouvelle partie demande d'abandonner (la partie est perdue). Le résultat (gagné, perdu ou nul) est envoyé au Serveur de jeux ; un adversaire qui quitte perd par forfait.</td></tr>
	<tr><td><b>Baseball</b> (BASEBALL.EXE)</td><td>Porté du prototype <code>BASEBALL.PAS</code> du dépôt 7iles (simulation en mode texte) en graphique : terrain vu d'en haut (pelouse rayée, losange de terre, buts, monticule, clôture, estrades et foule), joueurs dessinés, lancer et vol de la balle animés, coureurs qui avancent de but en but, tableau des points par manche, voyants des balles, prises et retraits. Les règles du prototype sont gardées (frappes selon la moyenne du frappeur et la qualité du lancer, simple, double, triple ou circuit, roulant souvent retiré) ; vous jouez maintenant une des deux équipes contre l'ordinateur : au bâton, le moment du coup d'élan compte (Espace ou clic au passage de la balle), au monticule, choix de la force du lancer (+ et -). Neuf manches, pas de fin de neuvième si les Locaux mènent, victoire sur le dernier point. Bruitages joués par MDM.DLL (lancer, élan, frappe du bâton, balle dans le gant, retrait, point marqué, la foule au coup de circuit, fin de partie ; menu Options, Son). <code>/SEED:n</code> ; <code>/AUTO</code> ; <code>/NOSOUND</code>. Avec une manette USB (menu Manette), A lance la balle au monticule et frappe au bâton, le stick ou la croix règle la puissance du lancer, Menu (ou P) met en pause ; vibrations au contact du bâton, au retrait sur trois prises et au coup de circuit.</td></tr>
	<tr><td><b>Excavateur</b> (EXCAVAT.EXE)</td><td>Jeu du genre des creuseurs de galeries, écrit à partir des règles d'un clone en Turbo Pascal fourni (<i>DigMan In the Rock</i>, de l'équipe dark-cloud, mode 320 × 200) : les dessins, les huit niveaux, les créatures et l'apparence sont propres à OS/2-0. Image en mémoire (GpiDrawBits, seules les parties qui changent sont recopiées) : ciel avec le chevalement de la mine, terre en quatre couches avec cailloux et racines, galeries creusées au pixel près, excavatrice jaune à foret (tournée dans les quatre directions), taupes, foreuses casquées, pierres précieuses taillées (émeraudes, rubis, saphirs, améthystes, topazes selon le niveau), sacs d'or, tas d'or, lanterne. L'excavatrice creuse où elle va et ramasse les pierres (25 points ; huit à la suite : 250 de plus). Un sac que plus rien ne soutient se balance puis tombe (pas tant que l'excavatrice est juste dessous) ; tombé de deux étages ou plus, il s'ouvre (or : 500 points) ; il écrase ce qui est dessous ; il se pousse à gauche ou à droite. Les taupes sortent du repaire et suivent les galeries ; certaines deviennent des foreuses qui creusent et mangent les pierres. Le tir part dans la galerie et se recharge. La lanterne, au repaire quand la moitié des créatures sont vaincues, les effraie : on les attrape (200 à 1600 points). Trois vies, une de plus tous les 20000 points. Flèches (une case par appui, la répétition de la touche fait continuer : Presentation Manager ne signale pas le relâchement), Espace, P, trois vitesses (menu Options). <code>/SEED:n</code> ; <code>/AUTO</code> (démonstration) ; <code>/LEVEL:n</code>.</td></tr>
	<tr><td><b>Machine à boule</b> (PINBALL.EXE)</td><td>Porté du flipper fourni (Turbo Pascal, mode X 320 × 400, Sound Blaster ; jeu d'origine de Ansgar Scherp et Joachim Gelhaus, dont les sources, les tables et les sons sont réutilisables en citant les auteurs) avec ses deux tables, <b>Glace</b> et <b>Rat de l'espace</b>, leurs masques de collision, les bras des batteurs, la balle, le ressort, les polices de l'afficheur et ses quatorze sons. Tout est dans le programme (constantes Pascal, compressées en LZSS) : un seul fichier, PINBALL.EXE. La physique d'origine est reprise (la balle suit le masque au pixel près, gravité réduite sur la table du rat), ainsi que les événements des deux tables : bumpers, lumières, P-C-S et SPECIAL, trou de ver, boucles, température et feux pour la glace ; R-A-T, P-H-A-S-E-R, porte et balle verrouillée, rampe, trous de sortie, relance pour le rat ; bonus comptés en fin de balle. Fenêtre de Presentation Manager : la table défile pour suivre la balle, afficheur à points rouges au-dessus (messages traduits, tapés puis défilant comme l'original), panneau des pointages de 1 à 4 joueurs avec la table en miniature, menus Partie, Options (table, joueurs, son) et Aide. Sons joués à leur fréquence d'origine par MDM.DLL. Batteurs : Maj gauche et Maj droite tenues (état du clavier lu à chaque image, comme l'original ; flèches : un coup) ; ressort : Espace puis Espace (ou Ctrl tenu puis relâché) ; K secoue la table (cinq fois : TILT, la balle est perdue). Le lancement de la table du rat est plus fort que l'original, qui ne franchissait pas la courbe du haut. <code>/TABLE:1</code> ou <code>2</code> ; <code>/AUTO</code> (démonstration) ; <code>/NOSOUND</code> ; <code>/SEED:n</code>. Se joue aussi à la manette USB (menu Manette) : LB ou gâchette gauche et RB ou gâchette droite pour les batteurs, A ou le stick tiré vers le bas pour le ressort, Y ou un coup de stick pour secouer la table, Menu pour la pause et Affichage pour une nouvelle partie, avec des vibrations pour la balle perdue, le TILT, les secousses et les bumpers.</td></tr>
	<tr><td><b>Barbu</b> (BARBU.EXE)</td><td>Porté du prototype <code>BARBU.PAS</code> du dépôt 7iles (Turbo Pascal et BGI, cartes en rectangles) : tapis vert dans un cadre de bois, vous au sud contre Ouest, Nord et Est (l'ordinateur), cartes dessinées comme au Poker, mains adverses en éventail, levée au centre, cartes jouables surlignées, panneau de la donne, du contrat et des points. Le donneur choisit le contrat : <b>Pas de levées</b> (2 par levée), <b>Pas de cœurs</b> (2 par cœur), <b>Pas de dames</b> (6 par dame), <b>Le Barbu</b> (le roi de cœur, 16), <b>Pas la dernière levée</b> (16) ou <b>La salade</b> (tout à la fois) ; le moins de points gagne. Ajouts au prototype : la salade, le choix du contrat par le donneur, partie courte (6 donnes) ou complète (24 donnes, chaque donneur joue chaque contrat), l'as le plus fort, pas d'entame à cœur tant qu'on a autre chose, le roi de cœur à défausser au Barbu, la donne qui s'arrête quand toutes les pénalités sont tombées, un ordinateur qui passe sous la carte maîtresse et se défait de ses cartes dangereuses. Souris, ou flèches et Entrée ; 1 à 6 pour le contrat. Menus Partie, Options et Aide. <code>/AUTO</code> ; <code>/SEED:n</code>.</td></tr>
	<tr><td><b>Casse-Brique</b> (BREAKOUT.EXE)</td><td>Porté du prototype <code>BREAKOUT.PAS</code> du dépôt 7iles (mode texte de 40 colonnes) en graphique : image en mémoire recopiée par morceaux, mur métallique riveté, six rangées de 19 briques en relief (deux rouges à 7 points, une orange et deux vertes à 4 points, une bleue à 1 point), raquette chromée, balle lumineuse, éclats des briques, panneau du pointage, des balles et du niveau, bruitages synthétisés joués par MDM.DLL. Comme le prototype : 5 balles, une balle de plus et un nouveau mur à chaque mur abattu. Ajouts : la balle rebondit selon l'endroit où elle touche la raquette et accélère au fil des coups, chaque nouveau mur commence plus bas, la souris guide la raquette, record de la séance. Options : balles illimitées, briques restantes, son. <code>/FULLBALLS</code> ; <code>/SHOWBRICKS</code> ; <code>/NOSOUND</code> ; <code>/AUTO</code> ; <code>/SEED:n</code>. Se joue aussi à la <b>manette de jeu</b> USB (menu Manette, vibrations) : voir « Manettes de jeu USB ».</td></tr>
	<tr><td><b>Bataille</b> (BATAILLE.EXE)</td><td>Porté du prototype <code>BATAILLE.PAS</code> du dépôt 7iles (Turbo Pascal et BGI) : tapis vert, paquets en relief, cartes dessinées retournées une à une, batailles montrées carte par carte (trois cartes cachées, une visible, et ainsi de suite), panneau du compte des cartes avec jauges, plis, batailles et parties gagnées. Celui qui ne peut pas finir une bataille perd la partie ; les cartes gagnées vont sous le paquet dans un ordre mélangé. Espace ou clic pour jouer, jeu automatique en trois vitesses. <code>/AUTO</code> ; <code>/BATAILLE</code> (le premier pli est une bataille) ; <code>/SEED:n</code>.</td></tr>
	<tr><td><b>Invasion de l'espace</b> (INVADERS.EXE)</td><td>Porté du prototype <code>INVADERS.PAS</code> du dépôt 7iles (Turbo Pascal et BGI en noir et blanc, titre en caractères) en couleur : image en mémoire recopiée par morceaux, ciel étoilé avec planète et nébuleuse, envahisseurs dessinés d'après les dessins de 24 × 16 points du prototype (en couleur, avec relief et ombre, deux poses qui alternent), quatre abris qui s'effritent au point près, canon, vaisseau mère, explosions, écran titre avec la table des pointages, panneau du pointage, des canons et des envahisseurs restants. Comme le prototype : cinq rangées de douze envahisseurs qui descendent à chaque bord et tirent, 40, 30, 20 et 10 points selon la rangée, 100 points pour le vaisseau mère, trois canons, un canon de plus par tableau terminé. Ajouts : la marche des envahisseurs s'accélère quand il en reste peu, chaque tableau commence plus bas, un tir peut détruire une bombe, la souris, le record de la séance, une démonstration (menu Options). Bruitages joués par MDM.DLL (tirs, explosions, vaisseau mère, marche des envahisseurs). <code>/AUTO</code> ; <code>/LEVEL:n</code> ; <code>/NOSOUND</code> ; <code>/SEED:n</code>. Se joue aussi à la manette USB (menu Manette) : stick ou croix pour le canon, A pour tirer, Menu pour la pause, Affichage pour une nouvelle partie, avec des vibrations quand le canon est détruit, pour le vaisseau mère et pour chaque envahisseur abattu.</td></tr>
	<tr><td><b>FreeCell</b> (FREECELL.EXE)</td><td>Porté du prototype <code>FREECELL.PAS</code> du dépôt 7iles (Turbo Pascal et BGI, cartes en rectangles de 50 × 70) : tapis vert, cartes dessinées comme au Poker (cartes recouvertes dessinées en allégé pour un affichage rapide), quatre cellules libres et quatre fondations marquées de leur couleur, cartes choisies surlignées, colonnes resserrées quand elles s'allongent. Comme le prototype : 52 cartes visibles en huit colonnes, une carte se pose sur la suivante de l'autre couleur, toute carte va sur une colonne vide, fondations de l'as au roi ; clic pour choisir puis clic pour déposer. Ajouts : les donnes numérotées (les mêmes que celles du FreeCell de Windows, la donne 1 commence par le valet de carreau), le déplacement d'une suite d'un coup selon les cellules et colonnes libres, les cartes qui montent seules aux fondations quand elles ne servent plus, le double clic, l'annulation (Ctrl+Z), donne suivante et rejouer la donne, clavier (1 à 8, A à D, H). <code>/DEAL:n</code> ; <code>/AUTO</code> (coups évidents) ; <code>/SEED:n</code>.</td></tr>
	<tr><td><b>Commandement des missiles</b> (MISSILE.EXE)</td><td>Porté du prototype <code>MISSILE.PAS</code> du dépôt 7iles (Turbo Pascal, mode 13h de 320 × 200, souris obligatoire) : image en mémoire recopiée par morceaux, ciel de nuit étoilé avec lune, collines, six villes aux fenêtres éclairées, batterie au centre dont le canon suit le viseur, traînées des missiles, boules de feu, panneau du pointage, bruitages joués par MDM.DLL. Comme le prototype : les missiles tombent sur six villes, une ville touchée est détruite pour de bon, la partie est perdue quand il n'en reste plus ; chaque niveau envoie plus de missiles, plus vite ; 100 points par missile, 75 par ville restante en fin de niveau. Ce qui change : le clic envoie un antimissile qui explose au point visé, et sa boule de feu détruit les missiles qui la traversent (chacun explose à son tour : réactions en chaîne) ; 30 antimissiles par niveau, batterie touchée muette jusqu'au niveau suivant, missiles qui se divisent à partir du niveau 3, une ville de plus tous les 10 000 points. Souris, ou flèches et Espace. <code>/AUTO</code> ; <code>/LEVEL:n</code> ; <code>/NOSOUND</code> ; <code>/SEED:n</code>.</td></tr>
	<tr><td><b>L25</b> (L25.EXE)</td><td>Porté du prototype <code>L25.PAS</code> du dépôt 7iles (menu en mode texte, damier BGI de 16 points, flèches et Entrée) : échiquier de 5 × 5 dans un cadre de bois avec ses coordonnées, cavalier dessiné, cases parcourues numérotées et reliées par le chemin du cavalier, sauts possibles marqués d'un point jaune. Comme le prototype : le cavalier part du coin en haut à gauche et doit passer par les 25 cases sans jamais repasser par la même ; sans saut possible avant la 25e, la partie est perdue. Ajouts : la souris, l'annulation, le départ au choix, une solution montrée coup par coup depuis la position atteinte (recherche avec retour arrière, cases les plus contraintes d'abord), le meilleur parcours. <code>/AUTO</code> (la solution se joue en boucle).</td></tr>
	<tr><td><b>Bubble Shooter</b> (BUBBLE.EXE)</td><td>Porté du prototype <code>BS.PAS</code> du dépôt 7iles (Turbo Pascal et BGI, bulles en cercles plats) vers Presentation Manager, et corrigé : viser avec la souris (ou les flèches) et tirer la bulle chargée ; elle rebondit sur les murs et s'accroche dans une grille hexagonale décalée ; un groupe de 3 bulles ou plus de la même couleur éclate (trouvé par remplissage, les bulles sont vraiment retirées : le prototype en oubliait parfois) et les bulles qui ne tiennent plus au plafond tombent (20 points chacune). La couleur chargée est toujours une couleur encore présente ; le plafond métallique riveté descend après quelques tirs ratés ; la partie est perdue quand les bulles passent la ligne rouge, gagnée quand le plateau est vidé (bonus, niveau suivant plus difficile). Bulles en relief, fond en dégradé, canon en dôme, ligne de visée avec rebonds (Options), bulle suivante, panneau avec pointage, niveau, tirs, plafond et record ; animation au minuteur dans une image en mémoire, sans scintillement. Menus Partie (Nouvelle partie F2, Pause P), Options (Ligne de visée, Démonstration, Son), Aide (Règles F1, À propos). <code>/SEED:n</code>, <code>/LEVEL:n</code>, <code>/AUTO</code> (l'ordinateur joue), <code>/NOSOUND</code>, <code>/TEST</code> (essais de l'accrochage, de l'éclatement, des chutes et des rebonds, puis 120 tirs reproductibles, résultats sur le port série). Se joue aussi à la manette USB (menu Manette) : le stick gauche ou la croix tournent le canon (LB et RB pour le réglage fin, le stick droit pour viser directement), A tire, Menu met en pause, Affichage recommence la partie après confirmation ; la manette vibre quand une grappe éclate, quand le plafond descend et quand la partie est perdue.</td></tr>
	<tr><td><b>BlackJack</b> (BLACKJAK.EXE)</td><td>Porté du prototype <code>BLACKJAK.PAS</code> du dépôt 7iles (Turbo Pascal et BGI) vers Presentation Manager. Le BlackJack contre le croupier : tapis vert en dégradé, rebord de bois, sabot de quatre jeux (mélangé quand il reste moins de 52 cartes), cartes dessinées (as, symboles, figures, dos bleu) qui glissent du sabot, jetons de 5 à 500 $ et cercle de mise ; boutons Distribuer, Tirer, Rester, Doubler et Effacer la mise (grisés quand ils ne s'appliquent pas) ; le croupier tire jusqu'à 16 et vérifie sa carte cachée devant un as ou un 10 ; BlackJack payé 3 contre 2, solde de départ de 1000 $, record de la séance. Options : Son, Distribution rapide, Afficher les totaux, Démonstration (l'ordinateur suit la stratégie de base). Corrigé : la carte cachée du croupier et son total, le paquet remélangé à chaque donne. <code>/SEED:n</code>, <code>/AUTO</code>, <code>/NOSOUND</code>, <code>/TEST</code>.</td></tr>
	<tr><td><b>Blox</b> (BLOX.EXE)</td><td>Porté du prototype <code>BLOX.PAS</code> du dépôt 7iles (Turbo Pascal et BGI) vers Presentation Manager. Des pièces de quatre blocs tombent dans un puits de 10 × 20 ; une ligne complète disparaît (après un clignotement). Sa particularité, gardée du prototype : des <b>briques maçonnées sont déjà posées au fond</b> (3 à 11 rangées selon le niveau de départ, toujours trouées), et tous les 10 lignes le niveau monte, la chute accélère et une nouvelle rangée de briques monte du fond ; détruire toutes les briques rapporte une prime. Blocs en relief, pièce suivante, ombre de la pièce, titre en petits blocs, panneaux de Warp 3 ; rotation dans les deux sens avec décalage contre les murs, chute immédiate (Espace), pause (P) ; pièces tirées d'un sac de sept. Options : Niveau de départ (1 à 9), Ombre, Son, Démonstration. Corrigé : tirage inégal des pièces, briques de départ formant une ligne complète, couleurs changeantes. <code>/SEED:n</code>, <code>/LEVEL:n</code>, <code>/AUTO</code>, <code>/NOSOUND</code>, <code>/TEST</code>. Se joue aussi à la manette USB (menu Manette) : la croix ou le stick gauche déplacent et font descendre la pièce, avec répétition comme au clavier, A tourne, B tourne dans l'autre sens, X fait tomber la pièce, Menu met en pause et Affichage recommence la partie après confirmation ; la manette vibre pour les lignes complètes et quand la partie est perdue. <b>En ligne</b> (Partie → Jouer en ligne..., GAMENET.DLL et Serveur de jeux) : deux joueurs à distance reçoivent les mêmes briques et les mêmes pièces, chacun voit le puits de l'adversaire en direct, et 2 lignes ou plus envoient des rangées de briques chez l'autre ; le premier qui déborde perd.</td></tr>
	<tr><td><b>Golf</b> (GOLF.EXE)</td><td>Porté du prototype <code>GOLF.PAS</code> du dépôt 7iles (Turbo Pascal et BGI) vers Presentation Manager. Le Golf à six cartes contre l'ordinateur : deux cartes retournées au début de chaque trou ; on pioche ou on prend la défausse, on échange avec une de ses cartes ou on défausse puis on retourne une carte ; deux cartes de même rang dans une colonne valent 0 ; quand un joueur a tout retourné, l'autre joue un dernier tour ; parcours de 9 ou 3 trous, le plus petit total gagne. Tapis vert, cartes dessinées qui glissent (dos au drapeau de golf), paires entourées en vert, carnet de pointage, démonstration. Corrigé : cartes retournées jamais comptées (la donne ne finissait pas), pointage d'un seul chiffre, pioche vide, cartes cachées oubliées au compte. <code>/SEED:n</code>, <code>/HOLES:n</code>, <code>/AUTO</code>, <code>/NOSOUND</code>, <code>/TEST</code>.</td></tr>
	<tr><td><b>Grenouille</b> (FROGGER.EXE)</td><td>Porté du prototype <code>FROGGER.PAS</code> du dépôt 7iles (Turbo Pascal et BGI) vers Presentation Manager. Jeu d'arcade, dessins originaux : la grenouille traverse quatre voies (voitures, tracteurs, bolides, camions), puis la rivière en sautant sur des troncs et des tortues (certaines plongent) pour atteindre les cinq nénuphars de la haie ; vies, barre de temps, mouche bonus, niveaux de plus en plus rapides, trois difficultés ; flèches ou clic autour de la grenouille, P : pause ; animation à 25 images par seconde dans une image en mémoire. Corrigé : couleurs des voitures, grenouille portée par tous les troncs à la fois, collisions, minuterie dépendante du processeur, fin de partie sans message. <code>/SEED:n</code>, <code>/LEVEL:n</code>, <code>/AUTO</code>, <code>/NOSOUND</code>, <code>/TEST</code>. Se joue aussi à la manette USB (menu Manette) : un bond par appui sur la croix ou par inclinaison du stick (répété lentement si on les tient), A pour bondir vers le haut, Menu pour la pause, des vibrations quand une grenouille est perdue, à chaque nénuphar et à chaque niveau réussi, et l'état de la manette affiché dans le panneau.</td></tr>
	<tr><td><b>Bonhomme pendu</b> (HANGMAN.EXE)</td><td>Porté du prototype <code>HANGMAN.PAS</code> du dépôt 7iles (Turbo Pascal et BGI) vers Presentation Manager. Le jeu du pendu, avec un <b>bonhomme dessiné en style dessin animé</b> : ciel en dégradé, soleil, nuages, collines, potence en bois (planches, veinures, vis, jambe de force), corde torsadée ; à chaque erreur une partie du bonhomme s'ajoute (grosse tête ronde avec cheveux et oreilles, chemise à boutons, ceinture, bras, pantalon, chaussures) et son visage change (sourire, inquiétude, peur avec goutte de sueur ; yeux en croix et langue tirée s'il est pendu, grand sourire et bras levés s'il est sauvé). Clavier de lettres cliquable (vert : lettre du mot, rouge : absente) et clavier physique (lettres accentuées comprises), cœurs des erreurs restantes, pointage, série et record ; niveaux Débutant, Chevalier et Roi (listes du prototype). Corrigé : une bonne lettre tapée deux fois comptait deux fois, le dernier mot de chaque liste n'était jamais tiré. <code>/SEED:n</code>, <code>/LEVEL:</code>, <code>/AUTO</code>, <code>/NOSOUND</code>, <code>/TEST</code>.</td></tr>
	<tr><td><b>Lights</b> (LIGHTS.EXE)</td><td>Porté du prototype <code>LIGHTS.PAS</code> du dépôt 7iles (Turbo Pascal et BGI) vers Presentation Manager. Casse-tête de lampes : cliquer une lampe l'inverse avec ses quatre voisines ; il faut toutes les éteindre. Lampes de verre dans des douilles de métal en relief, halo, fondu à l'allumage et à l'extinction ; souris ou curseur au clavier, annulation sans limite, indice (anneau vert), solution, nombre minimal de coups calculé exactement (algèbre de GF(2)) ; les 25 niveaux du prototype puis des niveaux au hasard toujours solubles. Corrigé : le niveau 14 était insoluble, compteur de coups de deux chiffres, pas de souris. <code>/SEED:n</code>, <code>/LEVEL:n</code>, <code>/AUTO</code>, <code>/NOSOUND</code>, <code>/TEST</code>.</td></tr>
	<tr><td><b>Alunissage</b> (LUNAR.EXE)</td><td>Porté du prototype <code>LUNAR.PAS</code> du dépôt 7iles (Turbo Pascal et BGI) vers Presentation Manager. Poser le module lunaire sur une piste, doucement, en dosant le moteur principal et les propulseurs (gravité lunaire, carburant compté). Ciel étoilé avec la Terre, montagnes lointaines, sol en relief éclairé de côté avec ses cratères, pistes balisées à multiplicateur (x1 à x5 : plus étroite, mieux payée), module dessiné (étage de descente doré, pieds, antenne), flamme et jets, poussière soulevée, explosion en débris qui retombent ; instruments (altitude, descente, dérive, carburant), un terrain par niveau, trois modules, trois difficultés, pause, pilote automatique, souris (bouton maintenu : moteur). Corrigé : poussée selon le tampon du clavier, carburant par touche, contact au sol sur deux points, vitesse horizontale non vérifiée, explosion jamais effacée. <code>/SEED:n</code>, <code>/LEVEL:n</code>, <code>/AUTO</code>, <code>/NOSOUND</code>, <code>/TEST</code>.</td></tr>
	<tr><td><b>Boston</b> (BOSTON.EXE)</td><td>Porté du prototype <code>BOSTON.PAS</code> du dépôt 7iles (Turbo Pascal et BGI) vers Presentation Manager. Jeu de levées à quatre : vous (Sud) contre Ouest, Nord et Est. Enchères de 5 à 13 levées à trèfle, carreau, coeur, pique ou sans atout (boîte d'enchères en relief, bulles des annonces, conseil sur la valeur de votre main) ; le demandeur joue seul contre les trois autres ; il faut fournir, l'atout l'emporte. Tapis dans un cadre de bois, cartes dessinées, dos à croisillons, cartes qui glissent vers la levée, cartes injouables grisées, dernière levée, pointage du Boston à somme nulle, partie de 4 ou 8 donnes avec donneur tournant, ordinateur qui évalue sa main, compte les cartes et tire les atouts. Corrigé : contrat imposé sans enchères, touches 1 à 9 seulement, une seule donne sans pointage, attentes bloquantes. <code>/SEED:n</code>, <code>/AUTO</code>, <code>/NOSOUND</code>, <code>/TEST</code>.</td></tr>
	<tr><td><b>Cannonball</b> (CANNONBA.EXE)</td><td>Porté du prototype <code>CANNONBA.PAS</code> du dépôt 7iles (Turbo Pascal et BGI) vers Presentation Manager. L'homme-canon du cirque : régler l'angle (10 à 80°) et la puissance, tirer, puis déplacer le filet sur son chariot pour rattraper l'artiste. Intérieur de chapiteau (toile rayée, lambrequin festonné, guirlande de fanions, public dans les gradins, piste de sciure, projecteurs), canon peint sur son affût à roue, artiste orienté selon sa trajectoire, traînée, fumée, filet qui rebondit, confettis, étoiles en cas de chute ; spectacles de 10 artistes, pointage (précision, distance, vent, séries), courants d'air, point de chute prévu en option, trois largeurs de filet, souris (le pointeur vise, le filet suit). Corrigé : trajectoire effacée en trouant le décor, filet par à-coups, pas de fin de partie ni de pointage, artiste hors de l'écran. <code>/SEED:n</code>, <code>/AUTO</code>, <code>/NOSOUND</code>, <code>/TEST</code>.</td></tr>
	<tr><td><b>Bingo</b> (BINGO.EXE)</td><td>Porté du prototype <code>BINGO.PAS</code> du dépôt 7iles (Turbo Pascal et BGI) vers Presentation Manager. Bingo à 75 boules (B 1-15, I 16-30, N 31-45, G 46-60, O 61-75, case centrale libre) contre 1 à 3 ordinateurs : carton de papier avec les lettres sur des boules de couleur, case libre étoilée, marques d'encreur, boule tirée qui roule jusqu'à sa place, dernières boules, tableau des 75 numéros, cartons des adversaires ; on marque soi-même ses numéros (clic, ou flèches et Entrée) et on crie BINGO (ligne, colonne ou diagonale), avant que les ordinateurs ne le crient ; faux bingo refusé, bingo partagé, tirage et marquage automatiques en option, manches et score de la séance. Corrigé : le joueur n'avait rien à faire, il gagnait toujours en cas d'égalité, le tirage par essais pouvait finir la partie trop tôt, le mode automatique bloquait le programme. <code>/SEED:n</code>, <code>/AUTO</code>, <code>/NOSOUND</code>, <code>/TEST</code>.</td></tr>
	<tr><td><b>Craps</b> (CRAPS.EXE)</td><td>Porté du prototype <code>CRAPS.PAS</code> du dépôt 7iles (Turbo Pascal et BGI) vers Presentation Manager. Jeu de dés de casino : au premier lancer 7 ou 11 gagnent, 2, 3 ou 12 perdent, les autres totaux deviennent le point à refaire avant le 7. Table de bois et de feutre, cases des points 4, 5, SIX, 8, NEUF, 10 avec le palet ON/OFF, dés rouges en relief qui roulent, rebondissent et tournent sur le tapis ; mises en jetons (5 à 100 $) sur la ligne de passe, Ne passe pas (12 nul), le champ (2 et 12 doubles) et la cote au juste prix (2 pour 1, 3 pour 2, 6 pour 5) ; mise précédente rejouée d'une touche, statistiques, record, démonstration. Corrigé : un 11 pendant le point faisait perdre, la mise changeait en cours de coup, il fallait N pour rejouer, rien n'arrêtait la partie sans argent. <code>/SEED:n</code>, <code>/AUTO</code>, <code>/NOSOUND</code>, <code>/TEST</code>.</td></tr>
	<tr><td><b>Roulette</b> (ROULETTE.EXE)</td><td>Porté du prototype <code>ROULETTE.PAS</code> du dépôt 7iles (Turbo Pascal et BGI) vers Presentation Manager. Roulette européenne à un zéro : cylindre dessiné avec soin (jante de bois, piste et losanges, numéros dans l'ordre du cylindre, cases et cloisons d'argent, cône et croisillon dorés) qui tourne vraiment pendant que la bille tourne en sens inverse, ralentit, rebondit et tombe dans sa case ; tapis complet (pleins 35 pour 1, colonnes et douzaines 2 pour 1, rouge, noir, pair, impair, manque, passe 1 pour 1), jetons de 1 à 100 $ empilés, curseur au clavier sur tout le tapis, cases gagnantes en or, douze derniers numéros, mise rejouée, lancer rapide, démonstration. Corrigé : numéros de la roue dans l'ordre 0 à 36, roue immobile, manque, passe et douzaines inaccessibles à la souris, mise négative possible, dix mises au plus. <code>/SEED:n</code>, <code>/AUTO</code>, <code>/NOSOUND</code>, <code>/TEST</code>.</td></tr>
	<tr><td><b>Xiangqi</b> (XIANGQI.EXE)</td><td>Porté du prototype <code>XIANGQI.PAS</code> du dépôt 7iles (Turbo Pascal et BGI) vers Presentation Manager. Les échecs chinois contre l'ordinateur ou à deux : plateau de bois veiné de 9 × 10 intersections, rivière (楚河 漢界 en idéogrammes), palais et diagonales, repères des canons et des soldats ; pièces rondes d'ivoire en relief à l'anneau et à l'idéogramme gravés, rouges ou noires, qui se soulèvent et glissent ; coups possibles et dernier coup marqués, échec signalé, liste des coups en notation chinoise. Ordinateur alpha-bêta en trois niveaux, indice, annulation, jouer les noirs (plateau retourné), démonstration ; nulle par triple répétition, 60 coups sans prise ou manque de pièces d'attaque. Corrigé : l'échec n'était jamais détecté (ni mat, ni interdiction de laisser son Général en prise), Généraux face à face permis, pat compté nul (au Xiangqi il perd), ordinateur à un demi-coup, pas de souris. <code>/SEED:n</code>, <code>/LEVEL:n</code>, <code>/AUTO</code>, <code>/NOSOUND</code>, <code>/TEST</code>.</td></tr>
	<tr><td><b>Tic-Tac-Toe 3D</b> (TTT3D.EXE)</td><td>Porté du prototype <code>TTT3D.PAS</code> du dépôt 7iles (Turbo Pascal et BGI) vers Presentation Manager. Le morpion dans un cube de 4 × 4 × 4 (ou 3 × 3 × 3) contre l'ordinateur ou à deux : quatre plateaux de verre empilés en perspective et reliés par les arêtes du cube, billes rouges et bleues en relief qui tombent sur leur case avec leur ombre, niveau courant éclairé, ligne gagnante dorée ; souris, ou flèches et Pg Préc/Suiv au clavier. Ordinateur en trois niveaux (gain, parade, fourchette, suites de menaces forcées), premier joueur en alternance, annulation, indice, démonstration, pointage de la séance. Corrigé : seules 44 des 76 lignes gagnantes étaient vérifiées (colonnes verticales et diagonales des plans verticaux oubliées), niveaux superposés dans la vue 3D, ordinateur qui prenait la première case libre, pas de souris. <code>/SEED:n</code>, <code>/LEVEL:n</code>, <code>/SIZE:3</code>, <code>/AUTO</code>, <code>/NOSOUND</code>, <code>/TEST</code>.</td></tr>
	<tr><td><b>Patience</b> (PATIENCE.EXE)</td><td>Porté du prototype <code>PATIENCE.PAS</code> du dépôt 7iles (Turbo Pascal, mode texte, 1992) vers Presentation Manager. Patience en solitaire : la carte de départ donne le rang de base, quatre réserves de trois cartes, pioche retournée trois par trois (ou une à une) sans limite ; quatre rangées par couleur ouvertes par les cartes du rang de base, la première reçoit toute carte de sa couleur, les suivantes seulement si la rangée du dessus a déjà ce rang. Tapis de feutre, cartes dessinées (points disposés, As dans un anneau doré, portraits de Valet, Dame et Roi, dos bordeaux à treillis doré), cartes qui glissent, cartes rangées par colonnes de rang. Annulation sans limite, indice, même donne, démonstration, statistiques. Corrigé : cartes empilées dans l'ordre d'arrivée, défausse mal effacée, partie bloquée jamais détectée, programme qui quittait à la victoire. <code>/SEED:n</code>, <code>/DRAW:1</code>, <code>/AUTO</code>, <code>/NOSOUND</code>, <code>/TEST</code>.</td></tr>
	<tr><td><b>Le Plombier</b> (PLOMBIER.EXE)</td><td>Réalisé à partir du prototype inachevé <code>MARIO.PAS</code> du dépôt 7iles (Turbo Pascal et BGI) pour Presentation Manager, entièrement redessiné (dessins et bruitages originaux). Jeu de plateformes à un écran dans le genre des jeux d'arcade de 1983 : Lorenzo le plombier (chandail gris, salopette ocre, casquette sarcelle), déplacé par les flèches (il continue d'avancer jusqu'à une autre flèche) et qui saute avec Espace, frappe le dessous des plateformes (carrés à quatre triangles : 13+13, 3+16+3, 11+POW+11, plancher de briques rouges) pour retourner les ennemis sortis à tour de rôle de deux tuyaux bleu acier, puis les élimine en les touchant ; tuyaux de retour gris. Tortues, crabes (deux coups), mouches combattantes, rats (petits, rapides, demi-tours au hasard), crocodiles (lents, deux coups), verglas qui gèle les plateformes, pièces ; bloc POW (3 coups par phase), clefs de plombier à ramasser en bas et à déposer sur la plateforme du haut (bonus), éliminations à la suite, phases bonus chronométrées (4 et 9, plancher glissant), les 10 phases demandées puis reprise plus rapide, nacelle de retour, vie de plus à 20 000 points ; pointage en haut à gauche, record en haut à droite, phase en bas à gauche sous le tuyau ; démonstration (l'ordinateur essaie chaque action sur une seconde de jeu simulée), souris. Corrigé : saut sans gravité jusqu'au plafond, coup de tête qui retournait tous les ennemis de la même hauteur, ennemis jamais dangereux (ni vies ni fin de phase), ennemis disparus aux tuyaux du bas, scintillement (GetImage/PutImage), vitesse liée à l'ordinateur. <code>/SEED:n</code>, <code>/PHASE:n</code>, <code>/AUTO</code>, <code>/NOSOUND</code>, <code>/TEST</code>. Se joue aussi à la manette USB (menu Manette) : stick ou croix pour faire avancer Lorenzo, qui s'arrête dès qu'on les lâche, A, B ou croix haut pour sauter, Menu pour la pause, et des vibrations quand Lorenzo perd une vie, au bloc POW, à chaque ennemi éliminé et à chaque phase terminée.</td></tr>
	<tr><td><b>Soccer</b> (SOCCER.EXE)</td><td>Réalisation originale d'OS2-Zero : match de soccer à onze contre onze vu de dessus, dans une fenêtre de Presentation Manager avec les menus d'OS/2 (Partie, Votre équipe, Adversaire, Tactique, Options, Aide). Terrain de 105 × 68 m à l'échelle (8 points par mètre) : pelouse tondue en bandes, toutes les lignes (rond central de 9,15 m, surfaces de réparation et de but, points de penalty, arcs, quarts de cercle des coins), drapeaux, buts et filets, panneaux publicitaires ; la caméra suit le ballon. Vingt-deux joueurs animés (course, tacle glissé, chute, plongeon et gants des gardiens, joie après un but), arbitre, ballon avec ombre et hauteur (passes, lobs, centres, têtes, tirs, rebonds, poteaux et barre transversale). À droite : tableau d'affichage avec les couleurs des équipes, radar du terrain (champ de la caméra), tactique, niveau et statistiques (possession, tirs, tirs cadrés, corners, fautes, hors-jeu, cartons) ; barre d'état pour les décisions de l'arbitre ; statistiques complètes et buteurs par F3. Règles du jeu : coup d'envoi, rentrée de touche, coup de pied de but, corner, coup franc direct (mur à 9,15 m), coup franc indirect, penalty, hors-jeu au départ de la passe (option), cartons jaune et rouge (deux jaunes : expulsion, l'équipe joue à dix), deux mi-temps avec changement de côté ; un but dévié par le gardien revient au tireur. Huit sélections (Canada, France, Brésil, Italie, Allemagne, Argentine, Angleterre, Espagne) avec maillot, short, bas et maillot de gardien, et maillot de remplacement quand les couleurs se confondent ; tactiques 4-4-2, 4-3-3, 5-3-2 et 3-5-2, jeu offensif, équilibré ou défensif ; trois niveaux ; mi-temps de 2, 4, 6 ou 10 minutes (le chronomètre affiche le temps du match). Match amical, Coupe (quart de finale, demi-finale, finale contre l'adversaire le plus fort ; en cas d'égalité, deux prolongations puis la séance de tirs au but, cinq tirs chacun puis mort subite, résultats affichés tir par tir) et démonstration. L'ordinateur joue l'adversaire et vos coéquipiers : placement selon la tactique et le ballon, pressing et couverture, appels qui respectent le hors-jeu, passes vers le coéquipier le plus libre en anticipant sa course, centres depuis les ailes, tirs, gardiens qui se placent, plongent, captent ou repoussent (souvent en corner), puis relancent. Flèches (le joueur marqué d'un triangle jaune), Espace (passe, ou tacle sans le ballon), X (passe aérienne ou centre), Entrée (tir, une flèche tenue vise un côté du but), Tab (changer de joueur), P (pause), F1 (règles), F2 (nouveau match), F3 (statistiques) ; coups de pied arrêtés : flèche jaune de visée ; penalty contre vous : une flèche fait plonger le gardien. Le match avance au temps réel (pas de 40 ms, rattrapage quand l'image tarde) et s'arrête quand un menu est ouvert ou que la fenêtre n'est plus active ; MDM.DLL est chargée à l'exécution (DosLoadModule) : sans le composant Multimédia, le jeu démarre sans son. <code>/SEED:n</code>, <code>/AUTO</code>, <code>/COUPE</code> (avec <code>/AUTO</code> : démonstration d'un match de Coupe), <code>/DUREE:n</code>, <code>/NOSOUND</code>, <code>/TEST</code> (six matchs simulés, résultats et compteurs sur COM1). Avec une manette USB (menu Manette), le stick gauche analogique déplace le joueur (sensibilité réglable), A passe ou tacle, X centre, B tire d'autant plus fort qu'il est tenu, Y ou LB change de joueur, Menu met en pause ; vibrations sur les buts, les tacles et les fautes. <b>En ligne</b> : <b>Partie → Jouer en ligne...</b> (identifiant <code>SOCCER</code>) : chacun choisit son équipe, sa formation et son style ; le poste de la place 0 (l'hôte) dirige l'équipe de gauche et calcule tout le match (joueurs, ballon, arbitre, hors-jeu, cartons), l'invité dirige l'équipe de droite. L'invité envoie ses commandes (touches ou manette, tir chargé, changement de joueur) toutes les deux étapes ; l'hôte renvoie l'état complet du terrain, du ballon et des 22 joueurs, que l'invité affiche en prolongeant les mouvements entre deux paquets. Bandeaux (« BUT ! », « MI-TEMPS »...) et sons suivent sur les deux postes. Pas de pause, de coupe ni de démonstration en ligne ; « Nouvelle partie » demande d'abandonner (match perdu). Au coup de sifflet final, chaque poste envoie le pointage au serveur de jeux.</td></tr>
	<tr><td><b>7/47</b> (747.EXE)</td><td>Réalisé à partir du prototype <code>649.PAS</code> du dépôt 7iles (Lotto 6/49 en Turbo Pascal et BGI) pour Presentation Manager : les règles de la 6/49, mais sept numéros sur 47 au lieu de six sur 49. De 1 à 5 billets de 3 $ ; bulletin de 47 cases à cocher à la souris, aux flèches ou en tapant le numéro (cases AUTO et EFF.), choix automatique d'un billet ou de tous. Le tirage avance à la minuterie : les 47 boules numérotées (cinq couleurs par dizaine) tourbillonnent dans un boulier de verre soufflé par le fond, puis sept boules et le numéro complémentaire descendent une à une dans la rampe ; les numéros sortis s'allument sur les billets, les autres se grisent. Lots : 7/7 gros lot (5 000 000 $, et 1 000 000 $ de plus à chaque tirage sans gagnant), 6/7 + complémentaire 250 000 $, 6/7 5 000 $, 5/7 150 $, 4/7 20 $, 3/7 + complémentaire 10 $, 3/7 un billet gratuit ; solde de 100 $ au départ. Aide → Probabilités et lots : les chances calculées par le programme (C(47, 7) = 62 891 499 combinaisons ; 6/7 + compl. 1 sur 8 984 500, 3/7 1 sur 21,8). Statistiques de la séance (F3) : mises, gains, lots par catégorie, numéros les plus et les moins sortis. Options : vitesse du tirage (lente, normale, rapide), garder les mêmes numéros, son, démonstration. Corrigé par rapport au prototype : le tirage bloquait le programme cinq secondes, les boules du boulier n'étaient pas celles du tirage, un billet incomplet pouvait être joué, la saisie au clavier bloquait le jeu ; ajoutés : numéro complémentaire, lots, solde et gros lot. <code>/SEED:n</code>, <code>/AUTO</code>, <code>/NOSOUND</code>, <code>/TEST</code> (combinaisons, 20 000 tirages, 300 000 billets classés, 200 tirages complets).</td></tr>
	<tr><td><b>Anagramme</b> (ANAGRAM.EXE)</td><td>Réalisé à partir du prototype <code>ANAGRAM.PAS</code> du dépôt 7iles (jeu en mode texte) pour Presentation Manager : trouver un autre mot du français formé exactement des mêmes lettres (CHIEN → NICHE ou CHINE). Le mot donné est écrit sur des tuiles bleues, ses lettres mélangées sur des tuiles de bois : on les clique (ou on tape les lettres) pour remplir la rangée de la réponse ; une lettre cliquée dans la réponse revient avec les suivantes ; Mélanger, Indice (la lettre suivante d'une solution, moins 15 points), Passer. 95 familles d'anagrammes (211 mots) ; n'importe quel mot d'une famille peut être proposé ; les accents ne comptent pas. Parties de 10 ou 20 mots, niveaux facile (5 lettres au plus), moyen, difficile (7 et plus) ou tous ; chronomètre (45 s plus 5 s par lettre, bonus de points pour le temps restant) ; score, record de la séance, historique, démonstration. Corrigé par rapport au prototype : des familles fausses (Semaine/Animes, Premier/Empire), des mots en double, les accents qui faisaient refuser une bonne réponse, la réponse identique au mot donné. <code>/SEED:n</code>, <code>/AUTO</code>, <code>/NOSOUND</code>, <code>/TEST</code> (mêmes lettres dans chaque famille, accents, les 211 mots résolus par les indices, réponses refusées, 50 parties).</td></tr>
	<tr><td><b>Aviation de 1942</b> (1942.EXE)</td><td>Réalisé à partir du prototype <code>1942.PAS</code> du dépôt 7iles (un chasseur au-dessus du Pacifique en Turbo Pascal et BGI) pour Presentation Manager : jeu de tir à défilement vertical selon les règles du 1942 de la console NES, avec des dessins, des vagues et des noms propres à OS2-Zero. 32 étapes ; chacune commence par le décollage d'un porte-avions et finit par l'appontage sur un autre, avec une prime selon le taux d'avions abattus (100 points par pour cent, 10 000 de plus à 100 %). Entre les deux, l'océan défile (houle, îles avec plages, jungle et haut-fonds, côtes, nuages) et les escadrilles attaquent par vagues : chasseurs en piqué, en arc, de côté, en V, en boucle, piqueurs en zigzag ou à la poursuite, attaques par l'arrière, bombardiers moyens à partir de l'étape 3 et, toutes les quatre étapes, une forteresse volante à quatre moteurs qui arrête le défilement tant qu'elle n'est pas abattue (elle repart si on la laisse filer). Le chasseur bimoteur a deux canons et trois loopings par étape (X) : intouchable pendant la boucle, mais sans tirer. L'escadrille rouge (cinq chasseurs, deux fois par étape) abattue en entier laisse une médaille POW : rouge, quatre canons ; bleue, deux ailiers qui volent et tirent à côté (perdus s'ils sont touchés) ; blanche, éclair qui détruit les ennemis de l'écran ; jaune, un looping ; verte, un avion ; grise, 1 000 points. Avion de plus à 20 000 et 80 000 points, puis tous les 100 000. Champ de jeu de 256 × 400 points (image en mémoire, GpiDrawBits) ; le fond est fabriqué ligne par ligne dans un tampon circulaire au fil du défilement ; ombres portées des avions sur la mer, petits chasseurs tournés dans 32 directions, looping et décollage par mise à l'échelle, explosions. À droite, un panneau gris d'OS/2 : score, record, étape, avions, loopings, armes, avions abattus de l'étape et parcours jusqu'au porte-avions. Écran-titre avec démonstration ; Entrée commence ; flèches (deux flèches pour les diagonales), X ou L (looping), Espace (tir si le tir automatique est arrêté), P ou Échap (pause), F1, F2. Options : niveau facile (5 avions), normal, difficile ; tir automatique ; son ; démonstration (l'ordinateur pilote et esquive les balles). Le jeu avance au temps réel (pas de 40 ms, rattrapage) et s'arrête quand un menu est ouvert ; MDM.DLL est chargée à l'exécution. <code>/SEED:n</code>, <code>/AUTO</code>, <code>/ETAPE:n</code>, <code>/NOSOUND</code>, <code>/TEST</code> (dessins et 32 rotations, vagues des 32 étapes, trajectoires, collisions et loopings, médailles, forteresse et appontage, parties pilotées, les 32 étapes traversées). Se joue aussi à la manette USB (menu Manette) : le stick gauche pilote le chasseur en analogique (sensibilité réglable), la croix comme les flèches, A tire, B ou X fait un looping, Menu met en pause, et la manette vibre quand l'avion est abattu ou qu'un bombardier ou une forteresse tombe.</td></tr>
	<tr><td><b>Keno</b> (KENO.EXE)</td><td>Réalisé à partir du prototype <code>KENO.PAS</code> du dépôt 7iles (Keno en Turbo Pascal et BGI) pour Presentation Manager, selon les règles du Keno : on joue de 1 à 10 numéros sur 80, le boulier en tire 20, et le gain dépend du nombre de numéros joués et du nombre de bons numéros, multiplié par la mise (1, 2, 5, 10 ou 25 $). Table des gains de casino (pour 1 $ : 1 numéro, 3 $ ; 7 numéros, de 1 $ pour 3 bons à 5 000 $ pour 7 ; 10 numéros, 2 $ pour aucun bon et 100 000 $ pour 10), dont le retour théorique (de 68 à 75 % selon le nombre de numéros) et les chances de chaque gain sont calculés par le programme avec la loi hypergéométrique (Aide → Table des gains et probabilités). Billet de Keno de 80 cases (1 à 40 en haut, 41 à 80 en bas) : numéros joués marqués au crayon, numéros sortis allumés par leur boule, bons numéros sur fond doré ; boulier à air où tourbillonnent les 80 boules (huit couleurs, une par dizaine), chaque boule tirée monte par le tube et rejoint la rangée des 20 boules ; à droite, la table des gains du billet avec la ligne atteinte. Le même billet se rejoue (Entrée) ou pour 2, 5, 10 ou 20 tirages consécutifs (menu Mise, Échap arrête la série) ; solde de 100 $, statistiques de la séance (F3), vitesse du tirage, démonstration. Clavier : flèches et Espace, numéro tapé, A (au hasard), Retour arrière, + et − (mise), Entrée. Corrigé par rapport au prototype : les gains ne suivaient pas de table, un numéro pouvait sortir deux fois, le tirage bloquait le programme. <code>/SEED:n</code>, <code>/AUTO</code>, <code>/NOSOUND</code>, <code>/TEST</code> (probabilités et retour théorique, 20 000 tirages, 700 000 billets comparés aux probabilités, billets construits, 200 tirages complets avec le boulier).</td></tr>
	<tr><td><b>Coureur de filons</b> (LODERUNN.EXE)</td><td>Réalisé à partir du prototype <code>LODERUNN.PAS</code> du dépôt 7iles (jeu en mode texte où l'on ne pouvait pas creuser et où les gardiens restaient immobiles) pour Presentation Manager : jeu de plates-formes où l'on ramasse l'or en creusant le sol. Le coureur court, grimpe aux échelles, avance le long des cordes (bas : lâcher), tombe dans le vide (une corde rattrape la chute) et ne saute pas ; Z et X creusent la brique en bas à gauche ou à droite (pas le béton gris) ; le trou se referme après quelques secondes et ce qui est dedans meurt. Les gardiens poursuivent le coureur par le plus court chemin ; pris dans un trou, ils y restent un moment, lâchent l'or qu'ils portaient au-dessus du trou puis remontent ; on peut leur marcher sur la tête ; ensevelis, ils réapparaissent en haut. Toutes les pépites ramassées, des échelles cachées apparaissent : il faut grimper tout en haut de l'écran. Briques pièges qui ne portent rien. 20 niveaux originaux (les tableaux du prototype reprenaient ceux d'un jeu commercial et ne sont pas repris), chacun vérifié par un solveur intégré (recherche en largeur sur la case et les pépites ramassées, avec le creusage) ; un coureur de plus par niveau, points (pépite 250, gardien pris 75, enseveli 75, niveau 1 500). Tableau de 28 × 16 cases de 20 points : personnages dessinés en traits et animés (course, échelle, corde, chute, creusage avec étincelles), trous qui se creusent et se rebouchent, lingots qui scintillent, bande d'état (score, coureurs, niveau, or) ; seules les cases qui changent sont recopiées. Options : vitesse du jeu, gardiens lents, normaux ou rapides, son, démonstration (l'ordinateur suit la solution du solveur ; les gardiens ne l'arrêtent pas) ; R recommence le niveau, Pg.Préc et Pg.Suiv changent de niveau (essai, sans points). <code>/SEED:n</code>, <code>/NIVEAU:n</code>, <code>/AUTO</code>, <code>/NOSOUND</code>, <code>/TEST</code> (les 20 niveaux résolus par le solveur puis chaque solution rejouée par le moteur, creuser et trous, gardiens, corde, échelle, piège). Se joue aussi à la manette USB (menu Manette) : stick ou croix pour courir et grimper, X/LB ou B/RB pour creuser à gauche ou à droite, A pour creuser devant soi, Menu pour la pause et Affichage pour une nouvelle partie, avec des vibrations quand un coureur est perdu, quand le niveau est réussi, quand un gardien est piégé ou enseveli et quand une pépite est ramassée.</td></tr>
	<tr><td><b>Casse-tête de flèches</b> (ARRAYP.EXE)</td><td>Réalisation originale d'OS2-Zero dans le genre du « puzzle de flèches » : la grille est couverte de flèches en serpentins (des traits qui suivent les cases et finissent par une pointe). Cliquer une flèche la fait avancer dans la direction de sa pointe : tout le serpentin suit et sort de la grille. Si une autre flèche est sur le chemin, la flèche la heurte (elle devient rouge), revient à sa place et l'on perd une vie (trois cœurs par grille). Il faut vider la grille en choisissant les flèches dans le bon ordre. Les grilles sont fabriquées par le programme pour être toujours gagnables : les flèches sont posées du centre vers les bords, chacune avec un chemin de sortie libre au moment de sa pose, si bien que l'ordre inverse de la pose est une solution ; retirer une flèche ne faisant que libérer des cases, la grille reste gagnable quel que soit l'ordre choisi et une flèche au moins peut toujours sortir. Quatre niveaux : facile (7 × 9), moyen (10 × 12), difficile (14 × 17), cauchemar (22 × 27, plus de cent flèches) ; environ 87 % des cases couvertes. En haut : niveau, cœurs, temps, flèches restantes ; la flèche sous la souris est surlignée en bleu ; H fait clignoter en vert une flèche qui peut sortir ; G affiche la grille ; R recommence la même grille ; record de temps par niveau ; démonstration. <code>/SEED:n</code>, <code>/NIVEAU:n</code>, <code>/AUTO</code>, <code>/NOSOUND</code>, <code>/TEST</code> (300 grilles : couverture et cohérence, vidées dans l'ordre inverse de la pose, 200 grilles vidées dans un ordre au hasard, collisions et vies, 40 grilles vidées par la démonstration).</td></tr>
	<tr><td><b>Les bulles du marsien</b> (MARSIEN.EXE)</td><td>Réalisation originale d'OS2-Zero dans le genre du jeu de plates-formes « à bulles » : un petit marsien vert, très faible (un ennemi qui le touche lui coûte une vie), explore un immeuble envahi de robots, de gelées sauteuses et de drones. Sa seule arme : des bulles (Espace ou X). Une bulle lancée qui touche un ennemi l'emprisonne (100 points) ; les bulles flottent ensuite d'elles-mêmes vers la soucoupe volante posée sur le toit et, par la trappe du toit, chaque prisonnier est aspiré dans le vaisseau (1 000 points) ; la soucoupe lâche alors un bonus (cristal 500, boulon 300, étoile 1 000) qui tombe sur les plates-formes. À chaque niveau, on voit la soucoupe atterrir sur l'immeuble ; quand tous les ennemis sont à bord, elle redécolle vers le niveau suivant. Le marsien court, saute à travers les plates-formes par-dessous et retombe dessus ; les robots marchent et sautent vers lui, les gelées sautillent, les drones volent en diagonale à travers les plates-formes ; après une minute, les ennemis se fâchent (rouges et plus rapides). Cinq niveaux originaux (le hall d'entrée, les bureaux, la cage d'escalier, le grand atelier, le toit-terrasse), trois vies et une de plus à 30 000 points, trois vitesses, sons, démonstration. <code>/SEED:n</code>, <code>/NIVEAU:n</code>, <code>/AUTO</code>, <code>/NOSOUND</code>, <code>/NOMUSIC</code>, <code>/TEST</code> (niveaux et plates-formes toutes atteignables, saut et chute, bulle, soucoupe et bonus, contact, les cinq niveaux joués par l'ordinateur). Se jouent aussi à la manette USB (menu Manette) : le stick gauche ou la croix font courir le marsien, A saute, B ou X soufflent une bulle, Menu met en pause et Affichage recommence la partie après confirmation ; la manette vibre quand un ennemi est pris ou aspiré dans la soucoupe et quand le marsien perd une vie.</td></tr>
	<tr><td><b>Maître des mots</b> (MAITMOTS.EXE)</td><td>Réalisation originale d'OS2-Zero dans le genre de Master Word : une grille de mots croisés qui couvre <b>tout le plateau</b> de 15 × 15 cases (une trentaine de mots qui se croisent, de 17 à 50), <b>montrée en entier dès le départ</b>, avec cases bonus (lettre double LD, lettre triple LT, mot double MD, mot triple MT, étoile du centre). Une partie des lettres est cachée ; les lettres qui manquent sont proposées sur le chevalet de 7 lettres <b>en bas de la fenêtre</b> (complété avec la réserve à chaque lettre posée). On glisse une lettre (souris, ou clic sur la lettre puis sur la case, ou curseur du clavier et lettre tapée) sur <b>n'importe quelle case vide</b> : les lettres ne sont pas liées à un mot, on peut en mettre deux dans un mot, deux dans un autre, une dans un troisième… <b>Chaque lettre est jugée seule</b>, dès qu'elle est posée : bonne, elle reste sur la grille (en vert) et rapporte ses points ; mauvaise, la case clignote en rouge, la lettre revient au chevalet et une <b>chance</b> est perdue (3 par grille, ou 5, ou illimitées) ; sans chance, la partie est terminée et la grille est dévoilée (lettres manquantes en rouge). <b>3 indices par partie</b> (5 dans Options, F8) : un indice montre une case où la lettre choisie peut être mise (cadre doré). Points : valeur de la lettre (doublée ou triplée sur LD, LT) ; un mot complété rapporte la somme de ses lettres, doublée ou triplée par les cases MD et MT remplies par le joueur (liste « Mots trouvés ») ; grille terminée : 50 points plus 10 par chance qui reste, puis grille suivante, avec plus de lettres cachées. Grilles faciles, moyennes ou difficiles (mots de 7, 8 ou 9 lettres au plus, 25, 33 ou 41 % de lettres cachées au départ). Les grilles sont fabriquées au hasard en quelques dizaines de millisecondes : chaque mot est cherché dans le dictionnaire de 311 494 mots de 2 à 15 lettres (liste « an-array-of-french-words », licence MIT) écrit dans le source sous forme de graphe de mots (31 173 nœuds) par l'outil hôte <code>TOOLS/MKDICO.PY</code>, et toutes les suites de lettres de la grille sont des mots du dictionnaire. Pointage et trophées inscrits dans GAMERS.DLL ; sons. <code>/SEED:n</code>, <code>/NOSOUND</code>, <code>/AUTO</code> (démonstration), <code>/TEST</code> (17 essais sur COM1 : dictionnaire, 120 grilles vérifiées case par case, lettres bonnes et mauvaises, chances, indices, mots complétés, grille terminée, fin de partie).</td></tr>
	<tr><td><b>Bataille de chars</b> (CHARS.EXE)</td><td>Réalisation originale d'OS2-Zero dans le genre des jeux de chars en labyrinthe : protéger son quartier général (bunker au drapeau) et détruire les 20 chars ennemis de chacun des 24 niveaux (briques cassées quart par quart, acier, eau, buissons, glace ; ennemis léger, rapide, à tir rapide et blindé ; six bonus). Clavier ou manette USB ; trois niveaux de difficulté, démonstration ; <b>duel en ligne</b> par le Serveur de jeux (QG adverse ou 5 coups au but). Détails et captures plus bas, section « Bataille de chars ». <code>/SEED:n</code>, <code>/NIVEAU:n</code>, <code>/AUTO</code>, <code>/NOSOUND</code>, <code>/TEST</code> (13 essais sur COM1).</td></tr>
	<tr><td><b>Croque-Bonbons</b> (PCMAN.EXE)</td><td>Réalisation originale d'OS2-Zero dans le genre de PC-Man (jeu de labyrinthe DOS de 1982, lui-même une variante du célèbre jeu de labyrinthe des salles d'arcade, avec des bonbons à la place des fruits) : labyrinthes, dessins, noms et sons sont propres au jeu. Un glouton rond mange les pastilles (10 points) ; les pastilles d'énergie (50) rendent les poursuivants bleus et vulnérables (200, 400, 800 puis 1 600 points ; leurs yeux rentrent à la maison). Quatre « Garnements » chassent chacun à sa façon : Bougon fonce droit sur le glouton, Malice lui coupe la route, Zigzag attaque en tenaille, Frousse fuit quand il est près ; alternance dispersion et poursuite, tunnels de côté. Huit bonbons, deux fois par niveau, de 100 à 5 000 points. Quatre labyrinthes originaux. Détails et captures plus bas, section « Croque-Bonbons ». <code>/SEED:n</code>, <code>/AUTO</code>, <code>/NOSOUND</code>, <code>/TEST</code> (40 essais sur COM1).</td></tr>
	<tr><td><b>Dominos</b> (DOMINO.EXE)</td><td>Porté du prototype <code>DOMINO.PAS</code> du dépôt 7iles (Turbo Pascal et BGI, sans pioche, chaîne qui sortait de l'écran, un point par manche) vers Presentation Manager. Dominos double-six contre l'ordinateur : sept dominos chacun, on pose à l'un des deux bouts de la chaîne un domino qui porte le même nombre, on pioche si rien ne va (on passe si la pioche est vide) ; le plus gros double ouvre ; le gagnant de la manche marque les points restant dans la main adverse, partie en 50, 100, 150 ou 200 points. Dominos blancs en relief, chaîne qui tourne aux bords de la table, doubles en travers ; clic sur un domino de sa main (s'il va aux deux bouts, clic sur la place voulue) ou flèches et Entrée ; Piocher, Passer, annulation (Ctrl+Z) ; ordinateur Facile (au hasard) ou Normal (gros points d'abord, doubles gardés, blocage) ; variante bloquée sans pioche ; animation de pose, bandeaux de fin de manche, panneau des pointages, trophées GAMERS.DLL. <code>/SEED:n</code>, <code>/AUTO</code>, <code>/NOSOUND</code>, <code>/TEST</code> (8 essais : 2 000 manches jouées sans erreur de règle, 300 chaînes de 28 dominos toujours sur la table, annulation).</td></tr>
	<tr><td><b>Quilles</b> (BOWLING.EXE)</td><td>Porté du prototype <code>BOWLING.PAS</code> du dépôt 7iles (mode texte) vers Presentation Manager. Bowling à 10 quilles, de 1 à 4 quilleurs nommés (boîte Quilleurs : humain ou ordinateur Débutant, Moyen, Expert, Champion). Vraies règles : dix carreaux, abat (X), réserve (/), primes, dixième carreau à trois boules, splits en rouge ; feuille de pointage avec cumuls. Allée en perspective (caméra qui suit la boule), quilles en 3 D, physique des chocs (effet domino, plaques latérales, dalots, fosse), effet de la boule, machine qui relève et balaie les quilles. Position et effet aux flèches ou à la souris, jauges de direction et de puissance arrêtées par Espace ou un clic. Record et trophées (GAMERS.DLL), manette (GAMEPAD.DLL), sons. Corrigé : premier coup compté deux fois, abat jamais affiché, dixième carreau faux, quilles qui ne s'abattaient pas entre elles. <code>/SEED:n</code>, <code>/AUTO</code>, <code>/NOSOUND</code>, <code>/TEST</code> (37 essais : partie parfaite 300, 5/ partout 150, dixième carreau, splits, physique, ordinateur de chaque niveau).</td></tr>
	<tr><td><b>Maître du code</b> (MASTERMD.EXE)</td><td>Porté du prototype <code>MASTERMD.PAS</code> du dépôt 7iles (Turbo Pascal et BGI, clavier seulement) vers Presentation Manager. Jeu de code secret de couleurs : trouver le code caché sous le cache du plateau en bois, chaque essai recevant des fiches noires (bonne couleur bien placée) et blanches (bonne couleur mal placée), répétitions comprises ; 4 ou 5 trous, 6 ou 8 couleurs, répétitions et trous vides permis ou non, 8, 10 ou 12 essais, chiffres sur les pions pour les daltoniens. Clic sur une couleur puis sur un trou, ou glisser ; touches 1 à 8 et flèches. Mode inverse : l'ordinateur devine votre code par la méthode de Knuth (5 essais au plus avec 4 trous et 6 couleurs, 4,47 en moyenne), fiches calculées ou données par vous et vérifiées. Indice, annulation, chronomètre, statistiques, trophées et record par GAMERS.DLL. Corrigé : la rangée gagnante disparaissait, la 10e rangée s'affichait « : », Retour arrière effaçait le mauvais pion. <code>/SEED:n</code>, <code>/AUTO</code> (l'ordinateur cherche un code au hasard), <code>/NOSOUND</code>, <code>/TEST</code> (40 essais).</td></tr>
	<tr><td><b>Trappe de souris</b> (MOUSETRP.EXE)</td><td>Porté du prototype <code>MOUSETRP.PAS</code> du dépôt 7iles (Turbo Pascal et BGI) vers Presentation Manager, sous un nouveau nom. Dans le labyrinthe d'une maison, la souris mange les miettes (10 points) et les fromages (50) en fermant au nez des chats les portes de trois couleurs (R, J, V ou 1, 2, 3 ; Espace : la porte la plus proche) ; un os (100) la change un moment en chien qui chasse les chats (100, 200, 400, 800). Les personnages sont dessinés point par point et animés : la souris grise aux grandes oreilles roses, au museau pointu et à la longue queue ; les chats à oreilles pointues, yeux verts en amande et queue dressée (roux tigré, noir et blanc, blanc et roux, siamois) ; le chien brun au collier rouge. Dix niveaux, un par pièce de la maison (de la cuisine au moulin), chats de plus en plus rapides, trois vies et une de plus tous les 10 000 points. Corrigé : rangées du labyrinthe trop courtes, porte dans un mur, portes qui ne bloquaient que dans un sens, collisions vues seulement sur la même case, pas de fin de niveau ni de fin de partie, personnages en carrés. Détails et captures plus bas, section « Trappe de souris ». <code>/SEED:n</code>, <code>/NIVEAU:n</code>, <code>/AUTO</code>, <code>/NOSOUND</code>, <code>/TEST</code> (9 essais).</td></tr>
	<tr><td><b>Immopolis</b> (MONOPOLY.EXE)</td><td>Porté du prototype <code>MONOPOLY.PAS</code> du dépôt 7iles (Turbo Pascal et BGI) vers Presentation Manager, sous un nouveau nom et avec des noms francophones inventés pour toutes les cases : jeu de propriétés immobilières de 2 à 6 joueurs, humains ou ordinateur (facile, normal, difficile), selon les règles classiques complètes. 40 cases, 22 terrains en 8 quartiers (de la Ruelle des Potiers à la Terrasse du Château), quatre gares (Gare du Palais, Centrale, Maritime, des Cantons), deux compagnies (Hydro-Cité, Société des Eaux Vives), cartes Hasard et Coffre commun (16 chacune, textes propres au jeu). Achat ou enchères, loyer doublé sur un quartier complet, maisons et hôtels construits également (banque de 32 maisons et 12 hôtels), gares de 25 à 200 $, compagnies à 4 ou 10 fois les dés, doubles et prison, hypothèques, échanges, faillite, 200 $ au Départ. Détails et captures plus bas, section « Immopolis ». Se joue aussi en ligne, de 2 à 6 joueurs, par le Serveur de jeux (Partie → Jouer en ligne...). <code>/SEED:n</code>, <code>/AUTO</code>, <code>/NOSOUND</code>, <code>/TEST</code> (57 essais).</td></tr>
	<tr><td><b>Histoire de petite ferme</b> (FERME.EXE)</td><td>Jeu de ferme original en 3D, dans le genre des jeux de petite ferme sur mobile (nom, personnages, village et dessins propres à OS2-Zero) : rendu 3D logiciel (tampon de profondeur, ombrage de Gouraud, contours noirs de dessin animé) d'un monde de 96 × 96 cases autour du fermier, caméra qui tourne et zoome. Défricher (herbes, pierres, arbres et souches de la forêt), labourer, semer, arroser, récolter 14 cultures au rendu réaliste (blé, carottes, tomates, laitue, concombres, échalotes, maïs, fraises, choux, brocoli, poivrons, aubergines, citrouilles, pommes), vendre au kiosque à des clients qui font la file, cuisiner dans 5 usines (13 recettes), banque, graineterie, ouvriers, lac avec chaloupe et pêche, 22 objectifs. Détails et captures plus bas, section « Histoire de petite ferme ». <code>/SEED:n</code>, <code>/AUTO</code>, <code>/NOSOUND</code>, <code>/TEST</code> (33 essais).</td></tr>
	<tr><td><b>Mon Zoo</b> (ZOO.EXE)</td><td>Jeu original de gestion de zoo en vue isométrique 3D, dans le genre des jeux de construction de zoo de la fin des années 1990 (nom, dessins, interface, cartes et scénarios propres à OS2-Zero) : carte de 128 × 128 cases, 4 orientations, 3 zooms, fenêtre redimensionnable qui montre une plus grande partie du zoo quand on l'agrandit. Enclos (11 terrains, 6 sortes de clôtures avec portes), 46 objets (plantes, rochers, abris, jouets, toilettes, kiosques, restaurant, bancs, poubelles…), 42 espèces rendues en 3D dont le tigre de Sibérie, la panthère nébuleuse, le fourmilier géant, les baleines, le calmar géant, le Parasaurolophus, la licorne et le monstre du loch Ness ; visiteurs et personnel en dessin animé, argent, bilan, note, recherche, naissances, évasions, tunnel sous-marin, baignade avec les dauphins, modes visiteur et gardien. Détails et captures plus bas, section « Mon Zoo ». <code>/SEED:n</code>, <code>/MAP:n</code>, <code>/LIBRE</code>, <code>/AUTO</code>, <code>/NOSOUND</code>, <code>/TEST</code> (45 essais).</td></tr>
	<tr><td><b>Les Smilings</b> (SMILINGS.EXE)</td><td>Jeu de sauvetage d'après SMILINGS.PAS du dépôt 7iles, avec les règles des jeux de sauvetage de petits personnages des années 1990 (dessins, niveaux et textes propres à OS2-Zero) : les Smilings sortent d'une trappe et marchent droit devant eux ; on leur donne une des huit compétences (grimpeur, parachutiste, bombe, bloqueur, constructeur, tunnelier, mineur, creuseur) pour qu'assez d'entre eux atteignent la sortie avant la fin du temps. 25 niveaux de cavernes qui défilent (6 décors, acier, murs fléchés, eau, acide, lave, pics, flammes, écrabouilleurs, échelles), minicarte, débit, accéléré, évacuation générale. Détails et captures plus bas, section « Les Smilings ». <code>/LEVEL:n</code>, <code>/SEED:n</code>, <code>/AUTO</code>, <code>/NOSOUND</code>, <code>/TEST</code> (58 essais).</td></tr>
	<tr><td><b>Imperium</b> (IMPERIUM.EXE)</td><td>Jeu original de stratégie 4X au tour par tour (explorer, s'étendre, exploiter, exterminer), de 4000 av. J.-C. à 2050, sur une carte hexagonale générée (6 tailles, 7 types de monde). Villes, 74 technologies sur huit ères, ouvriers, combat rapproché et à distance, promotions, diplomatie avec quinze dirigeants en dessin animé, cités-États, 37 merveilles, politiques et idéologies, religion, personnages illustres, routes commerciales, Congrès mondial, barbares et cinq victoires. Détails et captures plus bas, section « Imperium ». <code>/SEED:n</code>, <code>/AUTO</code>, <code>/NOSOUND</code>, <code>/TEST</code> (103 essais et une partie IA chronométrée). Se joue aussi entièrement à la manette.</td></tr>
	<tr><td><b>Les jeux d'hiver</b> (WINTER.EXE)</td><td>Compétition de sports d'hiver de 1 à 8 joueurs (ou contre l'ordinateur, 8 niveaux) en 10 épreuves : patinage de vitesse 500 m et 1500 m, saut à ski, biathlon, bobsleigh à deux, luge, patinage artistique, ski acrobatique, slalom géant et combiné nordique. Cérémonies d'ouverture et de clôture, 25 pays, notes des juges, podiums avec hymne, tableau des médailles, records du monde. Détails et captures plus bas, section « Les jeux d'hiver ». <code>/SEED:n</code>, <code>/EVENT:n</code>, <code>/AUTO</code>, <code>/NOSOUND</code>, <code>/TEST</code> (35 essais).</td></tr>
	<tr><td><b>Vivéo</b> (VIVEO.EXE)</td><td>Simulateur de vie original, dans une fenêtre de Presentation Manager avec les menus d'OS/2 : création de Vivéos et de familles (sexe, âge, peau, 8 formes de visage, 12 couleurs d'yeux, 20 coupes de cheveux, maquillage, personnalité en cinq axes et 25 points, signe, aspiration, vêtements), quartier des Érables (8 terrains, familles déjà installées, maison et terrains à vendre), modes Vie, Achat (50 objets) et Construction (murs, portes, fenêtres, sols, papiers peints, vue de dessus), huit besoins et humeur, 7 compétences, relations, 11 carrières avec covoiturage, école, factures, budget de départ de 20 000 V$. Détails et captures plus bas, section « Vivéo ». <code>/SEED:n</code>, <code>/VIE</code>, <code>/AUTO</code>, <code>/NOSOUND</code>, <code>/ECRAN:n</code>, <code>/TEST</code> (41 essais).</td></tr>
</table>

<img width="640" height="480" alt="OS/2-0 : Solitaire - Klondike" src="IMAGE/KLONDIKE.png" />
<img width="640" height="480" alt="OS/2-0 : Échecs (l'ordinateur a répondu au premier coup)" src="IMAGE/ECHECS.png" />
<img width="640" height="480" alt="OS2-Zero : Échecs en ligne, le poste qui joue les Noirs (échiquier tourné)" src="IMAGE/NETECHEC.png" />
<img width="640" height="480" alt="OS/2-0 : Mahjongg Solitaire" src="IMAGE/MAHJONGG.png" />
<img width="640" height="480" alt="OS/2-0 : Sudoku (un chiffre en conflit en rouge, un indice en vert)" src="IMAGE/SUDOKU.png" />
<img width="640" height="480" alt="OS/2-0 : Othello contre l'ordinateur, indices affichés" src="IMAGE/OTHELLO.png" />
<img width="640" height="480" alt="OS/2-0 : TileMan (territoire conquis en bleu, trace en cyan)" src="IMAGE/TILEMAN.png" />
<img width="640" height="480" alt="OS/2-0 : Hex 2048" src="IMAGE/HEX2048.png" />
<img width="640" height="480" alt="OS/2-0 : Backgammon (un pion choisi, ses cases d'arrivée marquées)" src="IMAGE/BACKGAM.png" />
<img width="640" height="480" alt="OS2-Zero : Backgammon en ligne contre bob" src="IMAGE/NETBACKG.png" />
<img width="640" height="480" alt="OS/2-0 : Poker (abattage : paire de 6 contre paire de 5)" src="IMAGE/POKER.png" />
<img width="640" height="480" alt="OS/2-0 : Billard (casse, visée à la souris)" src="IMAGE/BILLARD.png" />
<img width="640" height="480" alt="OS2-Zero : Billard en ligne, l'adversaire vise" src="IMAGE/NETBILL.png" />
<img width="640" height="480" alt="OS2-Zero : Dames contre l'ordinateur" src="IMAGE/CHECKERS.png" />
<img width="640" height="480" alt="OS2-Zero : Dames en ligne contre bob" src="IMAGE/NETDAMES.png" />
<img width="640" height="480" alt="OS/2-0 : Yahtzee (points possibles en jaune, deux dés gardés)" src="IMAGE/YAHTZEE.png" />
<img width="640" height="480" alt="OS/2-0 : Bataille navale, placement de la flotte (silhouette du cuirassé)" src="IMAGE/BATTLE.png" />
<img width="640" height="480" alt="OS/2-0 : Bataille navale en italien, ordinateur contre ordinateur" src="IMAGE/BATTLE_IT.png" />
<img width="640" height="480" alt="OS2-Zero : Bataille navale en ligne contre bob, porte-avions coulé et dévoilé" src="IMAGE/NETBATTL.png" />
<img width="640" height="480" alt="OS/2-0 : Puissance 4" src="IMAGE/POWER4.png" />
<img width="640" height="480" alt="OS2-Zero : Puissance 4 en ligne contre bob" src="IMAGE/NETPOW4.png" />
<img width="640" height="480" alt="OS/2-0 : Soko-Ban, étage 7" src="IMAGE/SOKOBAN.png" />
<img width="640" height="480" alt="OS/2-0 : Baccarat" src="IMAGE/BACCARAT.png" />
<img width="640" height="480" alt="OS/2-0 : Tours de Hanoï" src="IMAGE/HANOIS.png" />
<img width="640" height="480" alt="OS/2-0 : Baby" src="IMAGE/BABY.png" />
<img width="640" height="480" alt="OS/2-0 : 421" src="IMAGE/421.png" />
<img width="640" height="480" alt="OS/2-0 : Mille-pattes" src="IMAGE/CENTIPED.png" />
<img width="640" height="480" alt="OS/2-0 : Astéroïde" src="IMAGE/ASTEROID.png" />
<img width="640" height="480" alt="OS/2-0 : Badugi (échange des cartes)" src="IMAGE/BADUGI.png" />
<img width="640" height="480" alt="OS/2-0 : Tic-Tac-Toe (ligne gagnante barrée)" src="IMAGE/TTT.png" />
<img width="640" height="480" alt="OS2-Zero : Tic-Tac-Toe en ligne contre bob" src="IMAGE/NETTTT.png" />
<img width="640" height="480" alt="OS/2-0 : Baseball (un double)" src="IMAGE/BASEBALL.png" />
<img width="640" height="480" alt="OS/2-0 : Excavateur, niveau 2 (rubis)" src="IMAGE/EXCAVAT.png" />
<img width="640" height="480" alt="OS/2-0 : Excavateur, la lanterne effraie les taupes" src="IMAGE/EXCAVAT_LANTERNE.png" />
<img width="640" height="480" alt="OS/2-0 : Machine à boule, table Rat de l'espace" src="IMAGE/PINBALL.png" />
<img width="640" height="480" alt="OS/2-0 : Machine à boule, table Glace" src="IMAGE/PINBALL_GLACE.png" />
<img width="640" height="480" alt="OS/2-0 : Barbu, contrat Pas de coeurs (cartes jouables surlignées)" src="IMAGE/BARBU.png" />
<img width="640" height="480" alt="OS/2-0 : Casse-Brique" src="IMAGE/BREAKOUT.png" />
<img width="640" height="480" alt="OS/2-0 : Bataille (double bataille, 18 cartes)" src="IMAGE/BATAILLE.png" />
<img width="640" height="480" alt="OS/2-0 : Invasion de l'espace, écran titre" src="IMAGE/INVADERS_TITRE.png" />
<img width="640" height="480" alt="OS/2-0 : Invasion de l'espace" src="IMAGE/INVADERS.png" />
<img width="640" height="480" alt="OS/2-0 : FreeCell, donne 617 (une suite choisie)" src="IMAGE/FREECELL.png" />
<img width="640" height="480" alt="OS/2-0 : Commandement des missiles, niveau 7" src="IMAGE/MISSILE.png" />
<img width="640" height="480" alt="OS/2-0 : L25, solution montrée coup par coup" src="IMAGE/L25.png" />
<img width="640" height="480" alt="OS/2-0 : Bubble Shooter, partie en cours" src="IMAGE/BUBBLE.png" />
<img width="640" height="480" alt="OS/2-0 : Bubble Shooter, éclatement et chute de bulles (niveau 2)" src="IMAGE/BUBBLE_CHUTE.png" />
<img width="640" height="480" alt="OS/2-0 : BlackJack" src="IMAGE/BLACKJACK.png" />
<img width="640" height="480" alt="OS/2-0 : Blox, briques au fond du puits" src="IMAGE/BLOX.png" />
<img width="640" height="480" alt="OS/2-0 : Golf à six cartes" src="IMAGE/GOLF.png" />
<img width="640" height="480" alt="OS/2-0 : Grenouille, la route et la rivière" src="IMAGE/GRENOUILLE.png" />
<img width="640" height="480" alt="OS/2-0 : Bonhomme pendu, partie perdue" src="IMAGE/PENDU.png" />
<img width="640" height="480" alt="OS/2-0 : Bonhomme pendu, partie gagnée" src="IMAGE/PENDU_GAGNE.png" />
<img width="640" height="480" alt="OS/2-0 : Lights, indice" src="IMAGE/LIGHTS.png" />
<img width="640" height="480" alt="OS/2-0 : Alunissage, le module au-dessus de la piste x5" src="IMAGE/ALUNISSAGE.png" />
<img width="640" height="480" alt="OS/2-0 : Boston, une levée en cours" src="IMAGE/BOSTON.png" />
<img width="640" height="480" alt="OS/2-0 : Cannonball, l'artiste en vol au-dessus du filet" src="IMAGE/CANNONBALL.png" />
<img width="640" height="480" alt="OS/2-0 : Bingo, carton et tirage" src="IMAGE/BINGO.png" />
<img width="640" height="480" alt="OS/2-0 : Craps, dés sur le tapis" src="IMAGE/CRAPS.png" />
<img width="640" height="480" alt="OS/2-0 : Roulette, le cylindre et le tapis" src="IMAGE/ROULETTE.png" />
<img width="640" height="480" alt="OS/2-0 : Xiangqi, partie contre l'ordinateur" src="IMAGE/XIANGQI.png" />
<img width="640" height="480" alt="OS/2-0 : Tic-Tac-Toe 3D, le cube de 4 × 4 × 4" src="IMAGE/TTT3D.png" />
<img width="640" height="480" alt="OS/2-0 : Patience, partie en cours" src="IMAGE/PATIENCE.png" />
<img width="640" height="480" alt="OS/2-0 : Le Plombier, un crocodile sort du tuyau" src="IMAGE/PLOMBIER.png" />
<img width="640" height="480" alt="OS/2-0 : Le Plombier, tortues retournées par le bloc POW" src="IMAGE/PLOMBIER_POW.png" />
<img width="640" height="480" alt="OS2-Zero : Soccer, match en cours (radar, tableau d'affichage, statistiques)" src="IMAGE/SOCCER.png" />
<img width="640" height="480" alt="OS2-Zero : Soccer, but (bandeau et buteur)" src="IMAGE/SOCCER_BUT.png" />
<img width="640" height="480" alt="OS2-Zero : Soccer, menu Tactique" src="IMAGE/SOCCER_MENU.png" />
<img width="640" height="480" alt="OS2-Zero : Soccer, séance de tirs au but en Coupe" src="IMAGE/SOCCER_TAB.png" />
<img width="640" height="480" alt="OS2-Zero : Soccer en ligne vu par l'invité" src="IMAGE/NETSOCC.png" />
<img width="640" height="480" alt="OS2-Zero : 7/47, trois billets et le bulletin" src="IMAGE/LOTO747.png" />
<img width="640" height="480" alt="OS2-Zero : 7/47, brassage des 47 boules dans le boulier" src="IMAGE/LOTO747_TIRAGE.png" />
<img width="640" height="480" alt="OS2-Zero : 7/47, billet gagnant (4/7)" src="IMAGE/LOTO747_GAIN.png" />
<img width="640" height="480" alt="OS2-Zero : Anagramme, la réponse en cours" src="IMAGE/ANAGRAM.png" />
<img width="640" height="480" alt="OS2-Zero : Anagramme, bonne réponse" src="IMAGE/ANAGRAM_BRAVO.png" />
<img width="640" height="480" alt="OS2-Zero : Anagramme, menu Partie" src="IMAGE/ANAGRAM_MENU.png" />
<img width="640" height="480" alt="OS2-Zero : Aviation de 1942, combat au-dessus des îles" src="IMAGE/AVIA1942.png" />
<img width="640" height="480" alt="OS2-Zero : Aviation de 1942, écran-titre et démonstration" src="IMAGE/AVIA1942_TITRE.png" />
<img width="640" height="480" alt="OS2-Zero : Aviation de 1942, la forteresse volante" src="IMAGE/AVIA1942_FORT.png" />
<img width="640" height="480" alt="OS2-Zero : Aviation de 1942, menu Options" src="IMAGE/AVIA1942_MENU.png" />
<img width="640" height="480" alt="OS2-Zero : Keno, billet de 7 numéros et tirage en cours" src="IMAGE/KENO.png" />
<img width="640" height="480" alt="OS2-Zero : Keno, 6 bons numéros sur 7" src="IMAGE/KENO_GAIN.png" />
<img width="640" height="480" alt="OS2-Zero : Keno, menu Mise (mise et tirages consécutifs)" src="IMAGE/KENO_MENU.png" />
<img width="640" height="480" alt="OS2-Zero : Keno, table des gains et probabilités" src="IMAGE/KENO_TABLE.png" />
<img width="640" height="480" alt="OS2-Zero : Coureur de filons, démonstration au niveau 2" src="IMAGE/LODERUNN.png" />
<img width="640" height="480" alt="OS2-Zero : Coureur de filons, niveau réussi (échelles de sortie)" src="IMAGE/LODERUNN_REUSSI.png" />
<img width="640" height="480" alt="OS2-Zero : Coureur de filons, début du niveau 1" src="IMAGE/LODERUNN_NIVEAU.png" />
<img width="640" height="480" alt="OS2-Zero : Coureur de filons, menu Options" src="IMAGE/LODERUNN_MENU.png" />
<img width="640" height="480" alt="OS2-Zero : Casse-tête de flèches, grille Cauchemar" src="IMAGE/ARRAYP.png" />
<img width="640" height="480" alt="OS2-Zero : Casse-tête de flèches, une flèche heurte : un cœur de moins" src="IMAGE/ARRAYP_ERREUR.png" />
<img width="640" height="480" alt="OS2-Zero : Casse-tête de flèches, grille terminée" src="IMAGE/ARRAYP_FIN.png" />
<img width="640" height="480" alt="OS2-Zero : Casse-tête de flèches, menu Niveau" src="IMAGE/ARRAYP_MENU.png" />
<img width="640" height="480" alt="OS2-Zero : Les bulles du marsien, ennemis emprisonnés dans les bulles qui montent vers la soucoupe" src="IMAGE/MARSIEN.png" />
<img width="640" height="480" alt="OS2-Zero : Les bulles du marsien, la soucoupe atterrit sur l'immeuble au début du niveau" src="IMAGE/MARSIEN_SOUCOUPE.png" />
<img width="640" height="480" alt="OS2-Zero : Les bulles du marsien, niveau 5 (le toit-terrasse), la soucoupe aspire un prisonnier" src="IMAGE/MARSIEN_NIVEAU.png" />
<img width="640" height="480" alt="OS2-Zero : Les bulles du marsien, menu Options avec Son et Musique cochés" src="IMAGE/MARSIEN_MENU.png" />

<b>Musique des bulles du marsien</b> : le jeu a maintenant une musique d'ambiance originale, lente et mystérieuse, dans l'esprit des séries de science-fiction et d'enquêtes sur les ovnis. Des arpèges de piano électrique en ré mineur (ré mineur, si bémol, sol mineur, la suspendu puis la majeur, mi bémol) tournent sous une mélodie sifflée qui glisse d'une note à l'autre avec un vibrato. Une nappe grave respire lentement, une cloche aux partiels inharmoniques ouvre chaque phrase, et du vent enfle dans l'introduction et la coda ; un écho stéréo à la croche pointée donne l'espace. Les 24 mesures (environ 55 secondes) tournent en boucle ; la tonalité, les accords et la mélodie sont propres au jeu. Le menu <b>Options</b> a une case à cocher <b>Musique</b>, indépendante de <b>Son</b> (les bruitages) ; <code>/NOMUSIC</code> démarre sans musique, et <code>/NOSOUND</code> coupe les deux.

Comme MDM.DLL ne joue qu'un son à la fois, le jeu produit lui-même un flux (<code>MDMSTREAM</code>, <code>MDMFEED</code>, comme le Test de conduite) : à chaque tic de la minuterie, il synthétise à 11 025 Hz la musique et le bruitage en cours, les mélange, et écrit 0,22 s d'avance en 44 100 Hz, 16 bits, stéréo. Avant d'ouvrir une boîte de message, il écrit presque tout l'anneau (0,7 s) d'avance pour que la musique continue pendant que la boîte se dessine. Quand une autre fenêtre devient active, le flux s'arrête, ce qui rend la carte son aux autres programmes ; il reprend au retour. Sans <code>MDMSTREAM</code>, les bruitages sont joués comme avant par <code>MDMPLAY</code>, sans musique. Le mode <code>/TEST</code> a un sixième essai : une boucle entière de musique (niveau, pas de silence, retour au début) et le mélange d'un bruitage dans l'anneau.
<img width="640" height="480" alt="OS2-Zero : dossier Jeux avec Maître des mots" src="IMAGE/MAITMOTS0.png" />
<img width="640" height="480" alt="OS2-Zero : Maître des mots, début d'une partie : la grille couvre tout le plateau, les lettres manquantes sont sur le chevalet" src="IMAGE/MAITMOTS1.png" />
<img width="640" height="480" alt="OS2-Zero : Maître des mots, grille presque terminée : lettres trouvées en vert et mots trouvés" src="IMAGE/MAITMOTS2.png" />
<img width="640" height="480" alt="OS2-Zero : Maître des mots, un indice montre la case dorée où mettre la lettre F" src="IMAGE/MAITMOTS3.png" />
<img width="640" height="480" alt="OS2-Zero : Maître des mots, menu Options" src="IMAGE/MAITMOTS4.png" />
<img width="640" height="480" alt="OS2-Zero : Maître des mots, partie terminée : la grille est dévoilée, les lettres manquantes en rouge" src="IMAGE/MAITMOTS5.png" />
<img width="640" height="480" alt="OS2-Zero : Maître des mots, une lettre mal placée clignote en rouge et coûte une chance" src="IMAGE/MAITMOTS6.png" />
<img width="640" height="480" alt="OS2-Zero : Maître des mots, sixième grille après cinq grilles réussies" src="IMAGE/MAITMOTS7.png" />
<p>Toutes les cases vides de la grille sont dessinées en <b>creux clairs</b>, y compris les cases bonus : une case LD, LT, MD ou MT vide garde un cadre et une étiquette de couleur dans son creux, mais elle attend une lettre comme les autres (auparavant, une case bonus vide était un carré plein de couleur qu'on pouvait prendre pour un décor, et il semblait rester moins de cases que de lettres sur le chevalet). Le nombre de cases vides est toujours égal aux lettres à placer (chevalet + réserve), et chaque lettre du chevalet a au moins une case qui l'attend.</p>

<h3>Bataille de chars (CHARS.EXE)</h3>

Réalisation originale d'OS2-Zero dans le genre des jeux de chars en labyrinthe des consoles 8 bits, pour le Presentation Manager (dossier Jeux) : tous les dessins (chars, briques, acier, eau, buissons, glace, quartier général au drapeau, bonus), les 24 niveaux, la carte du duel et les sons sont propres au jeu et écrits dans <code>CHARS.PAS</code>.

<ul>
	<li><b>But</b> : protéger le quartier général (un bunker au drapeau, en bas au milieu, entouré d'un mur de briques) et détruire les 20 chars ennemis de chaque niveau ; ils arrivent par les trois points du haut, 4 à la fois au plus (5 au niveau difficile), et le panneau de droite compte ceux qui restent à venir. Un obus qui touche le QG, même un obus du joueur, fait perdre la partie. Après le 24e niveau, la partie est gagnée.</li>
	<li><b>Terrain</b> : 13 × 13 tuiles faites de 2 × 2 quarts. Les briques se cassent quart par quart (les deux quarts touchés de front), l'acier n'est cassé que par l'arme au niveau 3, l'eau arrête les chars mais pas les obus, les buissons cachent les chars, la glace fait glisser.</li>
	<li><b>Chars</b> : le joueur roule dans les quatre directions et tire un obus à la fois (en tournant, le char se cale sur la grille pour passer entre les murs). Ennemis : léger (100 points), rapide (200), à tir rapide (300) et blindé (4 coups, 400). Les 4e, 11e et 18e clignotent en rouge et laissent un bonus.</li>
	<li><b>Bonus</b> (clignotants, 500 points) : étoile (arme : obus rapides, deux obus, obus qui cassent l'acier), bouclier (10 s), rempart (mur d'acier autour du QG pendant 20 s), bombe (détruit les ennemis de l'écran), sablier (ennemis figés 10 s), char (une vie). Une vie de plus tous les 20 000 points.</li>
	<li><b>Fin de niveau</b> : tableau des chars détruits de chaque sorte et de leurs points, puis le niveau suivant.</li>
	<li><b>Jeu en ligne</b> (Partie → Jouer en ligne...) : duel à deux par le Serveur de jeux (GAMENET.DLL n'est chargée qu'à ce moment). Chacun a son QG (carte à symétrie centrale) et voit le sien en bas. On gagne en détruisant le QG adverse ou en touchant 5 fois le char adverse (1 000 points par coup, 5 000 pour le QG) ; un bonus apparaît au milieu toutes les 16 secondes. L'hôte fait toute la partie et envoie l'état 25 fois par seconde, l'invité envoie ses commandes ; pas de pause en ligne, F2 propose d'abandonner, et fermer la fenêtre abandonne. Le résultat va au classement du serveur.</li>
	<li><b>Apparence d'OS/2</b> : menus Partie, Options, Manette et Aide, boîtes de message grises, panneau gris à droite (points, record, niveau, vies, chars à venir, arme, bonus en cours ; en ligne, les deux joueurs), barre d'état. Le terrain est une image en mémoire agrandie deux fois et recopiée par GpiDrawBits ; le jeu avance au temps réel (pas de 40 ms) sans bloquer le bureau et s'arrête quand un menu ou une boîte est ouvert (sauf en ligne).</li>
	<li><b>Clavier</b> : flèches (rouler), Espace ou Ctrl (tirer), Entrée (commencer), P ou Échap (pause), F2 (nouvelle partie ; en ligne : abandonner), F1 (règles). Options : niveau facile (5 chars), normal, difficile ; son ; démonstration (l'ordinateur conduit le char).</li>
	<li><b>Manette USB</b> (menu Manette, GAMEPAD.DLL) : croix ou stick gauche pour rouler, A ou gâchette droite pour tirer, Menu pour la pause, Affichage pour une nouvelle partie ; la manette vibre quand le char ou le QG est touché, un peu pour un ennemi détruit ou un bonus.</li>
	<li><b>Statistiques</b> (GAMERS.DLL) : parties, record, trophées (or pour les 24 niveaux, argent au niveau 12, bronze au niveau 6 ; en ligne, selon les chars perdus). Rien n'est compté pendant la démonstration.</li>
	<li>Paramètres : <code>/SEED:n</code>, <code>/NIVEAU:n</code>, <code>/AUTO</code>, <code>/NOSOUND</code>, <code>/TEST</code> (13 essais sur COM1 : niveaux et carte du duel, collisions, briques, acier, QG, ennemis, bonus, fin de niveau, apparitions, paquets du jeu en ligne, règles du duel, dessin, parties conduites par l'ordinateur).</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : Bataille de chars, écran-titre" src="IMAGE/CHARS1.png" />
<img width="640" height="480" alt="OS2-Zero : Bataille de chars, partie au niveau 1" src="IMAGE/CHARS2.png" />
<img width="640" height="480" alt="OS2-Zero : Bataille de chars, menu Manette" src="IMAGE/CHARS3.png" />
<img width="640" height="480" alt="OS2-Zero : Bataille de chars, boîte Jouer en ligne" src="IMAGE/CHARS4.png" />
<img width="640" height="480" alt="OS2-Zero : Bataille de chars, duel en ligne vu par l'hôte" src="IMAGE/CHARS5.png" />
<img width="640" height="480" alt="OS2-Zero : Bataille de chars, victoire en ligne" src="IMAGE/CHARS6.png" />

<h3>Croque-Bonbons (PCMAN.EXE)</h3>

Réalisation originale d'OS2-Zero dans le genre de PC-Man, le jeu de labyrinthe DOS de 1982 où des bonbons remplacent les fruits. Les quatre labyrinthes, les dessins, les noms des poursuivants et les sons sont propres au jeu et écrits dans <code>PCMAN.PAS</code>.

<ul>
	<li><b>Le glouton</b> (rond, jaune, bouche ouverte dans sa direction) mange les pastilles (10 points) et les pastilles d'énergie (50) ; il garde sa direction et un virage demandé est retenu jusqu'à ce qu'il soit possible.</li>
	<li><b>Les quatre Garnements</b> : Bougon (rouge) fonce droit sur le glouton et accélère quand il reste peu de pastilles ; Malice (rose) vise devant lui ; Zigzag (vert) attaque en tenaille ; Frousse (cyan) fuit quand il est près. Ils alternent dispersion et poursuite selon un horaire, sortent de la maison centrale un à un et vont deux fois moins vite dans les tunnels de côté. Après une pastille d'énergie, ils deviennent bleus (et clignotent vers la fin, l'effet raccourcit avec les niveaux) : mangés, ils valent 200, 400, 800 puis 1 600 points et leurs yeux rentrent à la maison.</li>
	<li><b>Les bonbons</b> apparaissent deux fois par niveau (à 70 et 170 pastilles) : sucette 100, réglisse 300, caramel 500, menthe 700, guimauve 1 000, jujube 2 000, berlingot 3 000, dragée 5 000.</li>
	<li><b>Labyrinthes</b> : La Confiserie, Le Moulin à sucre, La Bonbonnière et Le Grand Bocal, chacun avec ses couleurs ; les murs clignotent quand le niveau est terminé, puis un intermède annonce le niveau suivant. Trois vies, une de plus à 10 000 points, jeu de plus en plus rapide.</li>
	<li><b>Apparence d'OS/2</b> : menus Partie, Options (Facile, Normal, Difficile ; jeu lent, normal, rapide ; son ; démonstration), Manette et Aide (Règles F1, Légende F3, Commandes, À propos) ; panneau à droite (pointage, record, niveau, vies, bonbons, temps des poursuivants bleus, pastilles), barre d'état ; écran-titre avec la légende. Le jeu s'arrête pendant les menus et les boîtes.</li>
	<li><b>Commandes</b> : flèches, P ou Échap (pause), Entrée ou F2 (nouvelle partie), clic dans le labyrinthe (le glouton va vers ce point) ; manette USB (GAMEPAD.DLL). Record, statistiques et trophées dans GAMERS.DLL (or à 7 niveaux réussis, argent à 4, bronze à 2).</li>
	<li>Paramètres : <code>/SEED:n</code>, <code>/AUTO</code> (démonstration, le pilote automatique prévoit les dangers), <code>/NOSOUND</code>, <code>/TEST</code> (40 essais sur COM1 : les quatre labyrinthes sans cul-de-sac, déplacements et tunnels, énergie, cibles des poursuivants, horaire, bonbons, vies, parties jouées par l'ordinateur).</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : Croque-Bonbons, écran-titre avec la légende des poursuivants et des bonbons" src="IMAGE/PCMAN1.png" />
<img width="640" height="480" alt="OS2-Zero : Croque-Bonbons, un poursuivant bleu est mangé" src="IMAGE/PCMAN2.png" />
<img width="640" height="480" alt="OS2-Zero : Croque-Bonbons, intermède entre deux niveaux" src="IMAGE/PCMAN3.png" />
<img width="640" height="480" alt="OS2-Zero : Croque-Bonbons, menu Options" src="IMAGE/PCMAN4.png" />

<h3>Dominos, Quilles et Maître du code (DOMINO.EXE, BOWLING.EXE, MASTERMD.EXE)</h3>

Trois prototypes du dépôt 7iles portés sur le Presentation Manager, avec les menus et les boîtes d'OS/2 (voir le tableau des jeux plus haut) :

<img width="640" height="480" alt="OS2-Zero : Dominos, choix du bout de la chaîne" src="IMAGE/DOMINO1.png" />
<img width="640" height="480" alt="OS2-Zero : Dominos, la chaîne tourne au bord de la table" src="IMAGE/DOMINO2.png" />
<img width="640" height="480" alt="OS2-Zero : Dominos, victoire en fin de partie" src="IMAGE/DOMINO3.png" />
<img width="640" height="480" alt="OS2-Zero : Dominos, menu Options" src="IMAGE/DOMINO4.png" />
<img width="640" height="480" alt="OS2-Zero : Quilles, partie à quatre quilleurs" src="IMAGE/BOWLING1.png" />
<img width="640" height="480" alt="OS2-Zero : Quilles, un abat" src="IMAGE/BOWLING2.png" />
<img width="640" height="480" alt="OS2-Zero : Quilles, partie terminée et feuille de pointage" src="IMAGE/BOWLING3.png" />
<img width="640" height="480" alt="OS2-Zero : Quilles, boîte Quilleurs" src="IMAGE/BOWLING4.png" />
<img width="640" height="480" alt="OS2-Zero : Maître du code, une couleur glissée vers un trou" src="IMAGE/MASTERMD1.png" />
<img width="640" height="480" alt="OS2-Zero : Maître du code, code trouvé en quatre essais" src="IMAGE/MASTERMD2.png" />
<img width="640" height="480" alt="OS2-Zero : Maître du code, mode inverse : l'ordinateur a trouvé le code" src="IMAGE/MASTERMD3.png" />
<img width="640" height="480" alt="OS2-Zero : Maître du code, menu Options" src="IMAGE/MASTERMD4.png" />

<h3>Trappe de souris (MOUSETRP.EXE)</h3>

Le prototype <code>MOUSETRP.PAS</code> du dépôt 7iles, renommé Trappe de souris et porté sur le Presentation Manager. Les personnages du prototype étaient des carrés de couleur ; ils sont maintenant dessinés point par point (20 × 20, deux images de marche chacun) pour qu'on reconnaisse au premier coup d'œil la souris (grise, grandes oreilles roses, museau pointu, moustaches, longue queue fine ; de profil ou vue de dessus selon sa direction), les chats (oreilles pointues, yeux verts en amande, moustaches, queue dressée ; quatre robes) et le chien (brun, collier rouge). Les chats effrayés deviennent bleus et clignotent.

<ul>
	<li><b>But</b> : manger toutes les miettes et les cinq fromages de chaque pièce sans se faire attraper par les chats. Les portes de couleur (rouge, jaune, verte) pivotent d'un coup de touche et bloquent le passage dans les deux sens ; un os change la souris en chien pour un moment.</li>
	<li><b>Menus</b> : Partie (Nouvelle partie F2, Pause, Statistiques de jeu, Quitter), Options (jeu lent, normal, rapide ; chats calmes, normaux, féroces ; son ; démonstration), Manette, Aide (Règles F1, Commandes, Personnages et objets, À propos). Pause automatique pendant les menus et les boîtes, et quand la fenêtre perd le focus.</li>
	<li><b>Manette USB</b> : croix ou stick, B, Y et A pour les portes de chaque couleur, X, LB ou RB pour la porte la plus proche, Menu pour la pause. Pointage, record et trophées dans GAMERS.DLL.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : Trappe de souris, écran-titre avec la légende des personnages" src="IMAGE/MOUSETRP1.png" />
<img width="640" height="480" alt="OS2-Zero : Trappe de souris, le chien chasse les chats" src="IMAGE/MOUSETRP2.png" />
<img width="600" height="720" alt="OS2-Zero : Trappe de souris, agrandissement : un chat roux tigré, la souris, le fromage et un chat noir et blanc" src="IMAGE/MOUSETRP3.png" />
<img width="640" height="480" alt="OS2-Zero : Trappe de souris, menu Aide pendant la pause" src="IMAGE/MOUSETRP4.png" />
<img width="640" height="480" alt="OS2-Zero : les nouveaux jeux à la fin du dossier Jeux" src="IMAGE/JEUX_NOUVEAUX.png" />

<h3>Immopolis (MONOPOLY.EXE)</h3>

Le prototype <code>MONOPOLY.PAS</code> du dépôt 7iles, renommé Immopolis et porté sur le Presentation Manager. Les règles sont celles du jeu de propriétés immobilières classique ; les noms des cases (rues, places, quais et boulevards francophones inventés), le texte des 32 cartes, les pions et tous les dessins sont propres au jeu.

<ul>
	<li><b>Plateau</b> de 40 cases avec les bandes de couleur des quartiers et les noms abrégés (complets dans la fiche et dans l'info-bulle) ; au centre, la ville, les paquets Hasard et Coffre commun, les dés animés et le journal des événements. Panneau des joueurs à droite : pion, argent, propriétés de chacun, prison ; boutons Lancer les dés, Fin du tour, Construire, Hypothèques, Échanger. Fiche de titre affichée comme une vraie carte (loyers de 0 à 4 maisons et avec un hôtel, prix de la maison, hypothèque, propriétaire).</li>
	<li><b>Boîtes de dialogue d'OS/2</b> : Nouvelle partie (jusqu'à 6 joueurs, type, nom et pion de chacun : voilier, cœur, étoile, feuille d'érable, couronne, montgolfière ; limite de temps ou de tours), Achat, Enchères (+10, +50, +100), Constructions et hypothèques, Échange (propriétés, argent et cartes de sortie de prison des deux côtés), Prison, Dette ; visionneuse des règles, des commandes, des cartes et du journal.</li>
	<li><b>Ordinateur</b> : il achète, enchérit, construit, hypothèque et lève ses hypothèques, juge les échanges proposés et en propose lui-même ; il devient plus conciliant au fil des tours pour qu'une partie bloquée se dénoue.</li>
	<li><b>Menus</b> : Partie (Nouvelle F2, Ouvrir F3, Enregistrer F4 dans <code>C:\IMMOPOLI.SAV</code>, Journal, Statistiques de jeu, Quitter), Joueur (Lancer les dés, Terminer le tour, Constructions, Hypothèques, Échanger, Abandonner), Options (vitesse, animations, son, limite de la partie, démonstration), Aide (Règles F1, Commandes, Cartes, À propos).</li>
	<li><b>Statistiques</b> (GAMERS.DLL) : la fortune finale du meilleur joueur humain, et un trophée à la victoire (or contre un ordinateur difficile, argent contre un normal, bronze sinon).</li>
	<li>Paramètres : <code>/SEED:n</code>, <code>/AUTO</code> (démonstration à quatre ordinateurs), <code>/NOSOUND</code>, <code>/TEST</code> (57 essais sur COM1 : plateau et quartiers, loyers, construction égale, banque limitée, hypothèques, prison, effet des 32 cartes, enchères, échanges, faillites, sauvegarde et relecture, limites, 10 parties automatiques complètes, paquets du jeu en ligne).</li>
	<li><b>Jeu en ligne</b> (Partie → <b>Jouer en ligne...</b>, GAMENET.DLL et Serveur de jeux) : salon de <b>2 à 6 joueurs humains</b> (Partie rapide, Nouveau salon, Rejoindre) ; l'hôte, qui a créé le salon, lance la partie quand il veut (Commencer) et choisit qui tient les places libres (absent ou ordinateur facile, normal, difficile), puis les pions et la limite. L'<b>hôte tient la partie</b> : il calcule tout et envoie l'état complet du plateau à chaque changement, avec le journal et les sons ; les autres postes envoient seulement leurs demandes (lancer les dés, fin du tour, construire, hypothéquer, échanger), que l'hôte vérifie. Les décisions d'un joueur à distance (achat ou enchères, enchérir, prison, dette, réponse à un échange) s'ouvrent sur son poste. Partie → <b>Message aux joueurs...</b> (M) écrit à tout le salon, dans le journal. Un joueur qui quitte est remplacé par l'ordinateur ; si l'hôte quitte, la partie est interrompue chez les autres. La fin de partie va au serveur (résultat, classement).</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : Immopolis, fiche de titre d'une propriété" src="IMAGE/IMMOPOL1.png" />
<img width="640" height="480" alt="OS2-Zero : Immopolis, boîte Nouvelle partie" src="IMAGE/IMMOPOL2.png" />
<img width="640" height="480" alt="OS2-Zero : Immopolis, enchères" src="IMAGE/IMMOPOL3.png" />
<img width="640" height="480" alt="OS2-Zero : Immopolis, boîte Échange" src="IMAGE/IMMOPOL4.png" />
<img width="640" height="480" alt="OS2-Zero : Immopolis, menu Joueur" src="IMAGE/IMMOPOL5.png" />
<img width="640" height="480" alt="OS2-Zero : Immopolis, partie terminée" src="IMAGE/IMMOPOL6.png" />
<img width="640" height="480" alt="OS2-Zero : Immopolis, Jouer en ligne : alice (hôte) et bruno dans le salon n° 1" src="IMAGE/IMMOPOL7.png" />
<img width="640" height="480" alt="OS2-Zero : Immopolis en ligne, partie commencée chez l'hôte : alice, bruno et Edmond (ordinateur)" src="IMAGE/IMMOPOL8.png" />
<img width="640" height="480" alt="OS2-Zero : Immopolis en ligne, poste de bruno : la boîte Achat s'ouvre chez le joueur à distance" src="IMAGE/IMMOPOL9.png" />
<img width="640" height="480" alt="OS2-Zero : Immopolis en ligne, journal chez l'hôte : loyer payé par l'ordinateur et message de bruno" src="IMAGE/IMMOPO10.png" />

<h3>Histoire de petite ferme (FERME.EXE)</h3>

Un jeu de ferme original en trois dimensions, au dessin de dessin animé, dans le genre des jeux de petite ferme sur téléphone. Le nom, les personnages, le village de Clairvallon, la carte, les objectifs et tous les dessins sont propres à OS2-Zero. Le joueur reprend une petite ferme et gagne quand elle vaut 25 000 $ ; une suite de 22 objectifs, affichés en haut de la vue, guide la partie.

<ul>
	<li><b>3D</b> : rendu logiciel en entiers (aucune virgule flottante) avec tampon de profondeur, ombrage par face ou de Gouraud, reflets et contour noir de dessin animé, recopié par <code>GpiDrawBits</code> sans scintillement. Caméra aux trois quarts qui suit le fermier, tourne (Pg.Préc, Pg.Suiv), zoome (+, -), vue plongeante ou rasante, trois niveaux de détails. Le monde fait 96 × 96 cases : la ferme et 21 parcelles (une au départ, les autres à acheter, dont des forêts), le kiosque au bord de la route, la rangée des usines, le village (graineterie, banque, auberge, mairie, maisons) et le lac avec son ponton. L'heure du jour et la pluie changent la lumière.</li>
	<li><b>Travail de la terre</b> : arracher les herbes, casser les pierres à la pioche, abattre les arbres et arracher les souches à la hache (du bois et des pierres), labourer à la houe, semer, arroser, récolter à la faucille. Mode Main : le fermier choisit lui-même l'outil utile ; un clic sur une case l'y envoie.</li>
	<li><b>Légumes et fruits réalistes</b> : chaque culture a ses stades (graine, pousse, plant, en fleur, mûre) et un modèle 3D détaillé, par exemple tomates rouges sur tuteur avec leur collerette verte, concombres en deux tons de vert sous les grandes feuilles rampantes, échalotes cuivrées, brocoli en bouquets de fleurettes, aubergines violettes luisantes, choux pommés, épis de maïs, fraisiers, citrouilles orange et leur queue, pommiers. Les produits ont des icônes de 32 × 32 points ombrées (sac, grange, étal, bulles des clients, boutique).</li>
	<li><b>Vente</b> : le kiosque à légumes avec son étal ; les clients arrivent, font la file et montrent dans une bulle ce qu'ils veulent ; le client pressé (étoile) paie 50 % de plus. Commandes des villageois, auberge qui achète les plats et les poissons.</li>
	<li><b>Usines</b> : moulin, cuisine, boulangerie, machine à maïs soufflé, conserverie ; 13 recettes à minuterie (farine, pain, sauce tomate, soupe au chou, salade composée, carottes au four, tarte à la citrouille, maïs soufflé, confiture de fraises, cornichons, jus de pomme, ratatouille...).</li>
	<li><b>Personnages</b> : le fermier en chapeau de paille et salopette, le banquier M. Aurèle Lécu en complet (Banque de Clairvallon : prêt à 3 % par jour, épargne à 1 %), la grainetière Mme Pétunia, l'aubergiste Rosa, le maire Bastien, le pêcheur Gaston, la petite voisine Lili ; ouvriers à embaucher (récolteur, arroseur, porteur).</li>
	<li><b>Lac</b> : on monte dans la chaloupe au ponton, on rame sur le lac et on pêche.</li>
	<li><b>Progression</b> : argent, expérience et niveaux qui débloquent cultures et bâtiments ; améliorations du sac, de l'arrosoir, de la hache, de la pioche, des bottes et de l'étal ; enregistrement dans <code>FERME.SAV</code> (F5, F9) ; record de la valeur de la ferme par GAMERS.DLL.</li>
	<li><b>Menus d'OS/2</b> : Partie (Nouvelle partie F2, Enregistrer, Charger, Pause, Quitter), Ferme (Boutique, Améliorer les outils, Construire une usine, Acheter une parcelle, Banque, Ouvriers, Inventaire, Objectifs), Affichage (rotation, zoom, caméra, détails, contours, noms des personnages), Options (sons, vitesse du temps, difficulté, démonstration), Manette (GAMEPAD.DLL), Aide (Règles F1, Touches, Guide des cultures, À propos).</li>
	<li>Commandes : flèches, ZQSD ou WASD pour marcher, Espace pour agir, Tab et 1 à 7 pour les outils, G et H pour la graine, B la boutique, I l'inventaire, O les objectifs, C la caméra par défaut ; souris ; manette en option. Paramètres : <code>/SEED:n</code>, <code>/AUTO</code> (le fermier joue seul), <code>/NOSOUND</code>, <code>/TEST</code> (33 essais sur COM1).</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : Histoire de petite ferme, champs de légumes en 3D" src="IMAGE/FERME1.png" />
<img width="640" height="480" alt="OS2-Zero : Histoire de petite ferme, choux, tomates et échalotes mûrs" src="IMAGE/FERME2.png" />
<img width="640" height="480" alt="OS2-Zero : Histoire de petite ferme, clients au kiosque à légumes" src="IMAGE/FERME3.png" />
<img width="640" height="480" alt="OS2-Zero : Histoire de petite ferme, inventaire (sac, graines, grange, étal)" src="IMAGE/FERME4.png" />
<img width="640" height="480" alt="OS2-Zero : Histoire de petite ferme, la chaloupe sur le lac" src="IMAGE/FERME5.png" />
<img width="640" height="480" alt="OS2-Zero : Histoire de petite ferme, le banquier devant la banque" src="IMAGE/FERME6.png" />
<img width="640" height="480" alt="OS2-Zero : Histoire de petite ferme, le moulin et les usines" src="IMAGE/FERME7.png" />
<img width="640" height="480" alt="OS2-Zero : Histoire de petite ferme, défrichage de la forêt" src="IMAGE/FERME8.png" />
<img width="640" height="480" alt="OS2-Zero : Histoire de petite ferme, graineterie de Mme Pétunia" src="IMAGE/FERME9.png" />

<h3>Mon Zoo (ZOO.EXE)</h3>

Un jeu original de gestion de zoo en vue isométrique 3D, dans le genre des jeux de construction de zoo de la fin des années 1990 : on bâtit des enclos, on y met des animaux, les visiteurs arrivent, il faut de l'argent et du personnel. Le nom, les dessins, la disposition de l'interface, les textes, les cartes et les scénarios sont propres à OS2-Zero ; le jeu commercial qui a inspiré la demande n'est pas reproduit. Tout le code et toutes les données (modèles 3D des animaux, palettes, sons, textes) sont dans <code>ZOO.PAS</code>.

<ul>
	<li><b>Vue 3D isométrique</b> : carte de 128 × 128 cases avec relief, eau et côte ; quatre orientations par quarts de tour (<code>,</code> et <code>.</code>), trois zooms (cases de 16, 32 et 64 points), défilement par les flèches, les bords de la fenêtre ou le bouton droit, mini-carte cliquable. Le terrain est dessiné une fois dans une image de fond ; chaque image du jeu y ajoute, du fond vers l'avant, objets, clôtures, animaux, visiteurs et personnel, puis tout est recopié par <code>GpiDrawBits</code>. <b>Fenêtre redimensionnable</b> : l'image suit la zone client (jusqu'à 1280 × 1024), donc une fenêtre agrandie montre une plus grande partie du zoo.</li>
	<li><b>Animaux réalistes</b> : chacune des 42 espèces est un petit modèle 3D (corps, cou, tête, museau, oreilles, pattes articulées, queue, cornes, défenses, crinière, nageoires) avec ses motifs (rayures, taches, rosettes, plaques), rendu avec tampon de profondeur, ombrage et contour dans des images mises en cache (8 directions, poses de marche, repos, sommeil, nage, deux tailles). Terrestres : lion, tigre de Sibérie, éléphant d'Afrique, girafe, zèbre, rhinocéros blanc, hippopotame, gorille, panda géant, ours polaire, manchot, flamant rose, crocodile du Nil, chameau de Bactriane, kangourou roux, loup gris, fourmilier géant, panthère nébuleuse, hyène tachetée. Marins : dauphin, orque, otarie, cachalot, baleine à bosse, baleine boréale, calmar géant, pieuvre du Pacifique, éléphant de mer, requin-tigre, thon rouge. Préhistoriques : Parasaurolophus, Apatosaurus, Allosaurus, Spinosaurus, Iguanodon, plésiosaure, mammouth laineux, tricératops, stégosaure, tyrannosaure. Légendaires : licorne et monstre du loch Ness. Chaque espèce a sa fiche (portrait, terrain, besoins, prix, solidité de clôture exigée, fait réel).</li>
	<li><b>Vie des animaux</b> : bonheur et santé selon le terrain, l'espace, les compagnons, l'abri, les jouets, les plantes, la propreté et la clôture ; les animaux mangent à la mangeoire, jouent, dorment la nuit, nagent, sautent (dauphins, orques) et soufflent (baleines). Un animal heureux a des petits ; un animal malheureux tombe malade ; une clôture trop faible ou abîmée le laisse s'échapper (les grands carnivores et les dinosaures en fuite effraient les visiteurs) jusqu'à ce qu'un gardien le rattrape.</li>
	<li><b>Construire</b> : 11 terrains (herbe, savane, sable, terre, neige, roche, jungle, eau douce, eau salée, marais, allée), relief, 6 clôtures (bois, fer forgé, béton, grillage, verre, haute clôture) avec portes, plantes par biome (chêne, acacia, palmier, bambous, sapin, baobab, fougère, cactus…), rochers, abris, jouets, et pour les visiteurs : toilettes, kiosques (boissons, glaces, hot-dogs, souvenirs, ballons), restaurant, bancs, poubelles, fontaine, pique-nique, borne d'information, belvédère, aire de jeux, statue. Bassins d'eau salée, <b>tunnel sous-marin</b> que les visiteurs traversent sous l'eau (Affichage → Vue du tunnel montre les animaux qui nagent au-dessus) et <b>baignade avec les dauphins</b> (payante). Démolir rend une partie du prix.</li>
	<li><b>Visiteurs et personnel en dessin animé</b> : grosses têtes, vêtements de couleurs vives, bulles de pensée (faim, soif, toilettes, fatigue, content, émerveillé, peur, colère). On embauche des gardiens (nourrissent, nettoient, rattrapent les fugueurs), des employés d'entretien (déchets, réparation des clôtures), des guides et des soigneurs marins.</li>
	<li><b>Gestion</b> : prix d'entrée, ventes des kiosques, dons, baignade ; salaires, nourriture, entretien, recherche (qui débloque les espèces, jusqu'aux baleines, aux dinosaures et aux créatures légendaires) ; bilan financier du mois et de l'année, note du zoo en étoiles, trophées, nouvelles, calendrier et hiver enneigé.</li>
	<li><b>Cartes et scénarios</b> : Terrain vierge, Petit zoo de campagne, Zoo du bord de mer (la mer, les animaux marins) et Vallée perdue (falaises, dinosaures), chacune avec ses objectifs, ou en mode libre.</li>
	<li><b>Modes visiteur et gardien</b> (V, G) : on marche soi-même dans le zoo ; Espace pour acheter au kiosque ou regarder un animal (visiteur), nourrir l'enclos ou ramasser les déchets (gardien).</li>
	<li><b>Menus d'OS/2</b> : Partie (Nouvelle partie, Enregistrer F2, Charger F3, Pause, Quitter), Construire, Animaux (Acheter A, Liste, Recherche), Personnel (Embaucher, Liste), Zoo (Prix d'entrée, Bilan F, Note, Objectifs, Statistiques, modes visiteur et gardien), Affichage (rotation, zoom, mini-carte, grille, masquer clôtures ou objets, Vue du tunnel), Options (sons, musique, vitesses 1, 2, 3, défilement par les bords, manette), Aide (Règles F1, Touches, Encyclopédie, À propos). Palette d'outils à droite, barre d'état en bas (argent, date, visiteurs, note, vitesse, rotation, zoom).</li>
	<li>Commandes : souris (outil de la palette, clic ou glisser ; bouton droit pour annuler ou faire glisser la vue), clavier (flèches, <code>,</code> <code>.</code>, + -, R pour tourner l'objet, Suppr, Espace, 1 à 3, F1 à F3, A, F, V, G), manette (GAMEPAD.DLL). Enregistrement dans <code>ZOO.SAV</code> (4 emplacements) ; valeur du zoo à GAMERS.DLL. Paramètres : <code>/SEED:n</code>, <code>/MAP:n</code> (carte 0 à 3), <code>/LIBRE</code>, <code>/AUTO</code> (le zoo se construit seul), <code>/NOSOUND</code>, <code>/TEST</code> (45 essais sur COM1).</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : Mon Zoo, vue d'ensemble d'un zoo animé" src="IMAGE/ZOO1.png" />
<img width="640" height="480" alt="OS2-Zero : Mon Zoo, éléphants parmi les baobabs" src="IMAGE/ZOO2.png" />
<img width="640" height="480" alt="OS2-Zero : Mon Zoo, girafes et acacias" src="IMAGE/ZOO3.png" />
<img width="640" height="480" alt="OS2-Zero : Mon Zoo, la vallée des dinosaures" src="IMAGE/ZOO4.png" />
<img width="640" height="480" alt="OS2-Zero : Mon Zoo, Parasaurolophus et stégosaure" src="IMAGE/ZOO5.png" />
<img width="640" height="480" alt="OS2-Zero : Mon Zoo, fiche d'un Parasaurolophus" src="IMAGE/ZOO6.png" />
<img width="640" height="480" alt="OS2-Zero : Mon Zoo, orques et tunnel sous-marin" src="IMAGE/ZOO7.png" />
<img width="640" height="480" alt="OS2-Zero : Mon Zoo, baignade avec les dauphins" src="IMAGE/ZOO8.png" />
<img width="640" height="480" alt="OS2-Zero : Mon Zoo, vue depuis le tunnel sous-marin" src="IMAGE/ZOO9.png" />
<img width="640" height="480" alt="OS2-Zero : Mon Zoo, catalogue d'achat des animaux" src="IMAGE/ZOO10.png" />
<img width="640" height="480" alt="OS2-Zero : Mon Zoo, bilan financier" src="IMAGE/ZOO11.png" />
<img width="640" height="480" alt="OS2-Zero : Mon Zoo, mode visiteur" src="IMAGE/ZOO12.png" />
<img width="640" height="480" alt="OS2-Zero : Mon Zoo, embaucher du personnel" src="IMAGE/ZOO13.png" />
<img width="640" height="480" alt="OS2-Zero : Mon Zoo, nouvelle partie (cartes et scénarios)" src="IMAGE/ZOO14.png" />
<img width="640" height="480" alt="OS2-Zero : Mon Zoo, fenêtre agrandie en 1024 × 768" src="IMAGE/ZOO15.png" />

<h3>Les Smilings (SMILINGS.EXE)</h3>

Un jeu de sauvetage repris de <code>SMILINGS.PAS</code> du dépôt 7iles (Turbo Pascal, unité Graph, 10 niveaux) et refait pour Presentation Manager, avec les menus et l'apparence d'OS/2. Les règles sont celles des jeux de sauvetage de petits personnages du début des années 1990 ; les dessins, les niveaux, leurs noms et les textes sont propres à OS2-Zero. Tout le code et toutes les données (25 niveaux, solutions, dessins, sons, police) sont dans <code>SMILINGS.PAS</code>.

<ul>
	<li><b>Le jeu</b> : les Smilings sortent d'une trappe en bois et marchent droit devant eux ; ils font demi-tour devant un mur, descendent les petites marches, tombent dans le vide et meurent d'une chute de plus de 80 points. On choisit une compétence dans le panneau, puis on clique sur un Smiling ; il faut en conduire assez jusqu'à la sortie (l'objectif, en %) avant la fin du temps.</li>
	<li><b>Huit compétences</b> : grimpeur et parachutiste (qui s'ajoutent aux autres : un athlète a les deux), bombe (compte à rebours de 5 secondes, cratère), bloqueur (repart si le sol disparaît), constructeur (12 marches), tunnelier, mineur (en diagonale) et creuseur (vers le bas). L'acier résiste à tout, les murs fléchés ne se creusent que dans leur sens.</li>
	<li><b>25 niveaux</b> : les 10 de 7iles redessinés et 15 nouveaux, en cinq groupes (Facile, Astucieux, Difficile, Expert, Infernal), de « Le premier mur » à « Le coeur du volcan » (30 Smilings, les huit compétences, flammes et écrabouilleur). Chaque niveau a une solution enregistrée ; la démonstration (<code>/AUTO</code>, menu Partie) la rejoue et <code>/TEST</code> vérifie qu'elle réussit.</li>
	<li><b>Cavernes</b> : vue de 624 × 256 qui défile (bords de la vue, flèches, minicarte cliquable), terre texturée, roche, briques, poutres d'acier, cristal, tuyaux, chaînes, rouages, torches, stalactites ; eau, acide et lave animés, pics, buses à flammes, écrabouilleurs, échelles ; sortie en arche de pierre lumineuse. Six décors.</li>
	<li><b>Panneau</b> : débit de sortie − et +, les huit compétences avec leur nombre et une icône animée, Pause, Accéléré, évacuation générale (deux fois N, ou Ctrl+N) ; compteurs Sortis, Sauvés, Objectif et Temps ; minicarte.</li>
	<li><b>Menus d'OS/2</b> : Partie (Nouvelle partie, Choisir un niveau F9, Recommencer R, Pause P, Démonstration, Quitter), Niveau (Accéléré F, Débit plus rapide et plus lent, Évacuation générale, Niveau suivant), Options (Sons, Défilement par les bords, Manette, Vibrations, État de la manette), Aide (Règles H, Compétences, Touches et manette, À propos).</li>
	<li>Commandes : souris, clavier (F1 à F8 ou 1 à 8 pour les compétences, flèches, Entrée, Échap), manette (GAMEPAD.DLL). Sons produits par le programme et joués par MDM.DLL ; résultats et trophées à GAMERS.DLL ; niveaux ouverts, records et options dans <code>SMILINGS.INI</code>, à côté du programme. Paramètres : <code>/LEVEL:n</code>, <code>/SEED:n</code>, <code>/AUTO</code>, <code>/NOSOUND</code>, <code>/TEST</code> (29 essais des règles et les 25 solutions, sur COM1).</li>
	<li><b>Boutons des compétences</b> : chaque bouton montre d'abord l'outil ou l'effet de la compétence, sur la moitié de l'image, avec un petit Smiling qui s'en sert : mur de briques et flèche vers le haut (grimpeur), grand parachute, grosse bombe à la mèche allumée, panneau STOP et flèches (bloqueur), escalier de briques (constructeur), tunnel horizontal avec flèche (tunnelier), grosse pioche et flèche en diagonale (mineur), pelle et trou avec flèche vers le bas (creuseur). Le bouton survolé est nommé, avec ce qu'il fait, dans la barre d'état ; Aide → Compétences décrit chaque icône.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : Les Smilings, écran titre, choix du niveau et les huit boutons de compétences" src="IMAGE/SMIL1.png" />
<img width="640" height="480" alt="OS2-Zero : Les Smilings, niveau 1, le premier mur" src="IMAGE/SMIL2.png" />
<img width="640" height="480" alt="OS2-Zero : Les Smilings, niveau 16, une bombe et un escalier" src="IMAGE/SMIL3.png" />
<img width="640" height="480" alt="OS2-Zero : Les Smilings, menu Aide" src="IMAGE/SMIL4.png" />
<img width="640" height="480" alt="OS2-Zero : Les Smilings, niveau 17, la cathédrale de cristal" src="IMAGE/SMIL5.png" />
<img width="640" height="480" alt="OS2-Zero : Les Smilings, niveau 19, le labyrinthe" src="IMAGE/SMIL6.png" />
<img width="640" height="480" alt="OS2-Zero : Les Smilings, niveau 12, les deux rivières de lave" src="IMAGE/SMIL7.png" />
<img width="640" height="480" alt="OS2-Zero : Les Smilings, menu Niveau au niveau 25" src="IMAGE/SMIL8.png" />
<img width="640" height="480" alt="OS2-Zero : Les Smilings, le bouton survolé nommé dans la barre d'état" src="IMAGE/SMIL9.png" />
<img width="640" height="480" alt="OS2-Zero : Les Smilings, aide des compétences" src="IMAGE/SMIL10.png" />
<img width="640" height="480" alt="OS2-Zero : Les Smilings, niveau 24, parachutistes et constructeurs" src="IMAGE/SMIL11.png" />

<h3>Imperium (IMPERIUM.EXE)</h3>

Un jeu original de stratégie 4X au tour par tour pour Presentation Manager, avec les menus et l'apparence d'OS/2 : le joueur dirige un peuple de 4000 av. J.-C. à 2050, fonde des villes, explore une carte hexagonale, recherche les technologies, aménage le terrain, lève des armées et des flottes, négocie ou fait la guerre avec les autres peuples dirigés par l'ordinateur. Les règles suivent le cahier des règles du jeu fourni pour OS2-Zero (rendements des terrains, formule de combat, croissance, bonheur, vitesses, difficultés) ; les dessins, les dirigeants caricaturés, les textes et l'interface sont propres à OS2-Zero. Tout le code et toutes les données (tables, dessins, portraits, sons, musique) sont dans <code>IMPERIUM.PAS</code> (environ 26 000 lignes).

<ul>
	<li><b>La carte</b> : hexagonale, générée (6 tailles de Minuscule à Immense, 7 types de monde : continents, pangée, archipel...), terrains, forêts, jungles, collines, montagnes, rivières, ressources, merveilles naturelles ; trois zooms, brouillard de guerre à trois états, minicarte, info-bulles et aperçu du chemin avec le nombre de tours. Rendu dans une image en 256 couleurs recopiée par <code>GpiDrawBits</code> ; fenêtre agrandissable.</li>
	<li><b>Unités et navires dessinés en détail</b> : chaque unité est une escouade animée (archers, lanciers, cavaliers au galop, chars à deux roues, catapultes, balistes, canons, mousquetaires, artillerie, chars d'assaut, avions...), aux couleurs de son peuple. Les navires vont de la trirème à rames au croiseur lance-missiles : galère, caravelle, galion, frégate et navire de ligne avec mâts, voiles, gréement et sabords, cuirassé, destroyer, croiseur, porte-avions avec ses avions, sous-marins, bateau de travail, cargo et transport, avec sillage, fumée et tir animés. La galerie des unités (F6) les montre en grand ; les scènes de combat (Options) mettent l'attaquant et le défenseur face à face, sur terre, sur mer ou à l'assaut d'une ville.</li>
	<li><b>Villes et empire</b> : fondation, croissance, cases travaillées, file de production, achat, bâtiments, frontières culturelles, capture ; ouvriers (fermes, mines, routes, mode automatique) ; or, entretien, bonheur, âge d'or ; arbre de 74 technologies sur huit ères, avec un but lointain atteint tout seul.</li>
	<li><b>Diplomatie</b> : quinze dirigeants historiques dessinés en caricatures originales, grands, au contour noir, devant le décor de leur palais. Ils respirent, clignent des yeux, bougent les lèvres en parlant (le texte s'écrit dans une bulle) et changent d'humeur (content, neutre, méfiant, furieux, moqueur, abattu). Rencontre, déclaration de guerre, paix, déclaration d'amitié, alliance défensive, dénonciation, tribut, plaintes ; écran d'échange à deux colonnes (or, or par tour, luxe, villes, libre passage, ambassade, pacte de recherche) que l'IA évalue en donnant ses raisons. Cités-États (marchande, culturelle, militariste, maritime, religieuse) avec émissaire, influence, quêtes et dons.</li>
	<li><b>Culture, religion, personnages illustres</b> : politiques sociales en carnet à reliure (neuf branches) et trois idéologies ; panthéon, fondation d'une religion, croyances, missionnaires et inquisiteurs ; savants, ingénieurs, marchands, artistes, écrivains, musiciens, généraux, amiraux et prophètes illustres, portraits dessinés, œuvres et tourisme ; routes commerciales tracées sur la carte ; 37 merveilles du monde, chacune avec sa scène ; Congrès mondial et ses résolutions ; barbares qui changent avec les ères.</li>
	<li><b>Cinq victoires</b> : domination (toutes les capitales), science (programme spatial), culture (influence sur tous les peuples), diplomatie (Congrès mondial) et score en 2050 ; écran « Progression vers la victoire » (F9) et écran de fin avec le portrait du vainqueur.</li>
	<li><b>Le conseiller Sophos</b>, un hibou dessiné, explique les coups au début de la partie et chaque nouveau système la première fois qu'il apparaît (« Ne plus afficher », Options -> Assistant, Aide -> Conseil du moment) ; aide de neuf pages.</li>
	<li><b>IA rapide</b> : chemins par A* avec un tas, cartes d'influence mises à jour par morceaux, objectifs par armée, plafond d'unités et budget de temps par tour (le travail est découpé par la minuterie, le bureau reste fluide). Dans QEMU, une partie IA de 500 tours sur une carte Standard (8 peuples, 16 cités-États) se joue en moins d'une minute ; après le tour 50, aucun tour ne dépasse 400 ms.</li>
	<li>Commandes : souris et clavier (B fonder, T technologies, O politiques, L religions, J personnages illustres, K commerce, X Congrès, F2 enregistrer, F3 charger, F4 à F9 les écrans de l'empire). Enregistrement compressé dans <code>IMPERIUM.SAV</code> (4 emplacements dont l'enregistrement automatique), réglages dans <code>IMPERIUM.CFG</code> ; sons et airs d'époque par MDM.DLL. Paramètres : <code>/SEED:n</code>, <code>/AUTO</code> (partie entre IA), <code>/TAILLE:n</code>, <code>/AVANCE:n</code>, <code>/NOSOUND</code>, <code>/TEST</code> ou <code>/TEST:n</code> (103 essais des règles et une partie IA chronométrée, sur COM1).</li>
	<li><b>Manette de jeu</b> : Imperium se joue entièrement à la manette (Xbox, XInput ou HID, par GAMEPAD.DLL), comme sur une console. Sur la carte, le stick gauche ou la croix déplace un curseur de case hexagonal (la carte défile seule aux bords, le stick droit la fait défiler), LB et RB passent d'une unité à l'autre, LT et RT zooment ; A choisit, déplace ou attaque (chemin affiché), B annule, X donne l'ordre principal (fonder, aménager, fortifier), Y ouvre une roue des ordres, Menu finit le tour (avec confirmation s'il reste des unités) et Affichage ouvre les écrans de l'empire. Dans toutes les fenêtres (ville, technologies, diplomatie, carnets, boîtes de message), un cadre de focus passe d'un bouton à l'autre ; une légende des boutons s'affiche en bas ; vibrations aux combats, aux guerres, aux merveilles et aux prises de villes. Options → Manette de jeu, Vibrations, vitesse du curseur ; Aide → Aide de la manette. Essais : <code>/PADTEST</code> (35 essais avec une manette simulée, sur COM1) ; le <code>/TEST</code> compte désormais 118 essais.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : Imperium, début de partie, le colon et le conseiller Sophos" src="IMAGE/IMP1.png" />
<img width="640" height="480" alt="OS2-Zero : Imperium, carte au tour 200, villes, troupes et routes commerciales" src="IMAGE/IMP2.png" />
<img width="640" height="480" alt="OS2-Zero : Imperium, écran d'une ville" src="IMAGE/IMP3.png" />
<img width="640" height="480" alt="OS2-Zero : Imperium, galerie des unités, troupes de l'Antiquité" src="IMAGE/IMP4.png" />
<img width="640" height="480" alt="OS2-Zero : Imperium, galerie des unités, galion, frégate, navire de ligne, cuirassé blindé, croiseur et transport" src="IMAGE/IMP5.png" />
<img width="640" height="480" alt="OS2-Zero : Imperium, galerie des unités, sous-marins, destroyer, cuirassé, porte-avions et croiseur lance-missiles" src="IMAGE/IMP6.png" />
<img width="640" height="480" alt="OS2-Zero : Imperium, galerie des unités, épéistes, cavaliers et catapulte" src="IMAGE/IMP7.png" />
<img width="640" height="480" alt="OS2-Zero : Imperium, diplomatie, Auguste de Rome" src="IMAGE/IMP8.png" />
<img width="640" height="480" alt="OS2-Zero : Imperium, Gengis Khan déclare la guerre" src="IMAGE/IMP9.png" />
<img width="640" height="480" alt="OS2-Zero : Imperium, Élisabeth Ière propose une alliance défensive" src="IMAGE/IMP10.png" />
<img width="640" height="480" alt="OS2-Zero : Imperium, écran d'échange avec Wu Zetian" src="IMAGE/IMP11.png" />
<img width="640" height="480" alt="OS2-Zero : Imperium, visite d'une cité-État" src="IMAGE/IMP12.png" />
<img width="640" height="480" alt="OS2-Zero : Imperium, scène de combat, lanciers contre cavaliers" src="IMAGE/IMP13.png" />
<img width="640" height="480" alt="OS2-Zero : Imperium, scène de combat naval, frégate contre galéasse" src="IMAGE/IMP14.png" />
<img width="640" height="480" alt="OS2-Zero : Imperium, scène de combat, chars" src="IMAGE/IMP15.png" />
<img width="640" height="480" alt="OS2-Zero : Imperium, politiques sociales, le carnet" src="IMAGE/IMP16.png" />
<img width="640" height="480" alt="OS2-Zero : Imperium, religions du monde" src="IMAGE/IMP17.png" />
<img width="640" height="480" alt="OS2-Zero : Imperium, personnages illustres" src="IMAGE/IMP18.png" />
<img width="640" height="480" alt="OS2-Zero : Imperium, merveilles du monde" src="IMAGE/IMP19.png" />
<img width="640" height="480" alt="OS2-Zero : Imperium, victoire culturelle" src="IMAGE/IMP20.png" />
<img width="640" height="480" alt="OS2-Zero : Imperium, à la manette, curseur de case, chemin du colon et légende des boutons" src="IMAGE/IMP21.png" />
<img width="640" height="480" alt="OS2-Zero : Imperium, à la manette, la roue des ordres (Y)" src="IMAGE/IMP22.png" />
<img width="640" height="480" alt="OS2-Zero : Imperium, à la manette, focus dans l'écran de ville" src="IMAGE/IMP23.png" />
<img width="640" height="480" alt="OS2-Zero : Imperium, à la manette, les écrans de l'empire (Affichage)" src="IMAGE/IMP24.png" />
<img width="640" height="480" alt="OS2-Zero : Imperium, à la manette, focus dans l'arbre des technologies" src="IMAGE/IMP25.png" />
<img width="640" height="480" alt="OS2-Zero : Imperium, aide de la manette" src="IMAGE/IMP26.png" />

<h3>Les jeux d'hiver (WINTER.EXE)</h3>

Une compétition de sports d'hiver pour Presentation Manager, avec les menus et l'apparence d'OS/2 : de 1 à 8 joueurs choisissent un nom et un pays, puis s'affrontent (entre eux et contre des concurrents tenus par l'ordinateur) dans dix épreuves, de la cérémonie d'ouverture à la cérémonie de clôture. Les épreuves, les décors, les athlètes et les écrans sont dessinés pour OS2-Zero. Tout le code et toutes les données (dessins, drapeaux, sons, hymnes) sont dans <code>WINTER.PAS</code> (environ 11 000 lignes).

<ul>
	<li>Patinage de vitesse 500 m et 1500 m : Gauche et Droite en alternance au rythme de la foulée, départ au pistolet (deux faux départs disqualifient), deux couloirs vus de profil et vue de l'anneau dans les virages ; un deuxième joueur peut courir au clavier (Q ou A et D). Au 1500 m, une jauge de forces à ménager.</li>
	<li>Saut à ski au grand tremplin : élan, impulsion au bout de la table, assiette en vol, réception en télémark ; huit juges dont les notes extrêmes sont écartées, distance et total.</li>
	<li>Biathlon : course de fond dans des décors successifs (stade, forêt, montée, pont sur la rivière, descente, village, lac), pouls et cœur au tableau de bord ; un stand vu de profil avec la loupe et un stand à la première personne où la mire tremble avec le pouls ; 20 s de pénalité par cible restée debout.</li>
	<li>Bobsleigh à deux et luge : poussée sous le portique de départ, saut dans le bob, pilotage dans le tube (le bob monte sur le mur dans les virages et peut chavirer), carte de la piste aux virages numérotés, vitesse en km/h et trois temps intermédiaires.</li>
	<li>Patinage artistique (programme libre en musique, notes technique et artistique), ski acrobatique (sauts notés avec un coefficient de difficulté), slalom géant (42 portes, 5 s par porte manquée) et combiné nordique (saut, puis course de fond à départ décalé).</li>
	<li>Formules : toutes les épreuves, quelques-unes, une seule ou entraînement ; classement après chaque épreuve, podium avec les drapeaux et l'hymne, tableau des médailles (F5), records du monde (F6) avec drapeau et date, « Nouveau record du monde ! », enregistrés dans <code>WINTER.INI</code> (bouton « Effacer les records »).</li>
	<li>Options : son et musique (MDM.DLL), niveau de l'ordinateur, manette et vibrations (GAMEPAD.DLL), médailles remises aux statistiques de jeu (GAMERS.DLL). Paramètres : <code>/SEED:n</code>, <code>/EVENT:n</code> (une seule épreuve), <code>/AUTO</code> (démonstration de la cérémonie à la clôture), <code>/NOSOUND</code>, <code>/TEST</code> (35 essais des règles et de la physique, sur COM1).</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : Les jeux d'hiver, l'écran titre et son village de montagne" src="IMAGE/WIN1.png" />
<img width="640" height="480" alt="OS2-Zero : Les jeux d'hiver, la cérémonie d'ouverture, la vasque est allumée" src="IMAGE/WIN2.png" />
<img width="640" height="480" alt="OS2-Zero : Les jeux d'hiver, l'inscription des joueurs et le choix des épreuves" src="IMAGE/WIN3.png" />
<img width="640" height="480" alt="OS2-Zero : Les jeux d'hiver, le choix du pays représenté, grille de drapeaux" src="IMAGE/WIN4.png" />
<img width="640" height="480" alt="OS2-Zero : Les jeux d'hiver, le patinage de vitesse 500 m, vue de l'anneau" src="IMAGE/WIN5.png" />
<img width="640" height="480" alt="OS2-Zero : Les jeux d'hiver, le saut à ski, les notes des huit juges" src="IMAGE/WIN6.png" />
<img width="640" height="480" alt="OS2-Zero : Les jeux d'hiver, le biathlon, le tir à la première personne" src="IMAGE/WIN7.png" />
<img width="640" height="480" alt="OS2-Zero : Les jeux d'hiver, le biathlon, le stand de tir et la loupe" src="IMAGE/WIN8.png" />
<img width="640" height="480" alt="OS2-Zero : Les jeux d'hiver, le biathlon, le pont sur la rivière" src="IMAGE/WIN9.png" />
<img width="640" height="480" alt="OS2-Zero : Les jeux d'hiver, le bobsleigh, la poussée au départ" src="IMAGE/WIN10.png" />
<img width="640" height="480" alt="OS2-Zero : Les jeux d'hiver, le bobsleigh, la descente dans le tube et la carte de la piste" src="IMAGE/WIN11.png" />
<img width="640" height="480" alt="OS2-Zero : Les jeux d'hiver, le patinage artistique" src="IMAGE/WIN12.png" />
<img width="640" height="480" alt="OS2-Zero : Les jeux d'hiver, le ski acrobatique, notes et coefficient de difficulté" src="IMAGE/WIN13.png" />
<img width="640" height="480" alt="OS2-Zero : Les jeux d'hiver, le slalom géant" src="IMAGE/WIN14.png" />
<img width="640" height="480" alt="OS2-Zero : Les jeux d'hiver, le podium" src="IMAGE/WIN15.png" />
<img width="640" height="480" alt="OS2-Zero : Les jeux d'hiver, le tableau des médailles" src="IMAGE/WIN16.png" />
<img width="640" height="480" alt="OS2-Zero : Les jeux d'hiver, les records du monde" src="IMAGE/WIN17.png" />
<img width="640" height="480" alt="OS2-Zero : Les jeux d'hiver, le menu Partie" src="IMAGE/WIN18.png" />

<h3>Vivéo (VIVEO.EXE)</h3>

Un simulateur de vie original pour Presentation Manager, avec les menus et l'apparence d'OS/2 : on crée une famille de Vivéos, on lui trouve une maison dans le quartier des Érables (ou on la construit), on la meuble, puis on la regarde vivre en guidant chacun dans ses besoins, ses relations, ses compétences et sa carrière. Il n'y a pas de victoire : chaque famille écrit son histoire. La monnaie est le Vivor (V$). Tout le jeu, données et dessins compris, est dans <code>VIVEO.PAS</code>.

<ul>
	<li><b>Création</b> (Mode → Création de Vivéo, F5), en quatre étapes : corps et visage (sexe, âge de l'enfant à l'aîné, quatre teintes de peau, 8 formes de visage : ovale, rond, carré, rectangulaire, cœur, diamant, triangle inversé, poire ; 12 couleurs d'yeux et yeux de deux couleurs ; lunettes, casquette, chapeau, barbe pour les hommes ; 8 visages proposés), cheveux (20 coupes en vignettes nommées, 15 pour les femmes et 6 pour les hommes, 8 couleurs, maquillage des yeux), personnalité (cinq axes et 25 points, roue des 12 signes, 6 aspirations, biographie), vêtements. Jusqu'à 8 membres par famille, photo de famille.</li>
	<li><b>Personnages en relief</b> : les Vivéos sont calculés par un petit moteur de rendu écrit en Pascal (champs de distance avec unions lisses, éclairage doux à trois lumières, occlusion ambiante, anticrénelage, diffusion d'erreur sur la peau) : portraits en buste, aperçu en pied aux proportions de l'âge, et personnages de la maison qui marchent et s'assoient, vus sous huit angles. Les images se calculent par petites tranches pendant que le jeu continue, puis sont gardées en cache.</li>
	<li><b>Quartier</b> (F1) : 8 terrains, trois familles déjà installées (Lavoie, Tremblay-Nguyen, Gagnon), une famille sans logement, une maison et deux terrains à vendre, le Café du Coin et le Parc des Tilleuls ; budget de départ de 20 000 V$ avec la répartition conseillée, finances de chaque famille.</li>
	<li><b>Vie</b> (F2) : huit besoins (faim, confort, vessie, énergie, hygiène, divertissement, social, environnement) et l'humeur ; chaque Vivéo choisit ses actions selon le cycle de décision du cahier (priorité P = U + I + A - D - R : urgence, personnalité, aspiration, distance, risques), trouve son chemin par A* et réserve les objets ; file d'actions, bulles de pensée, menus d'interactions ; Aide → Pensées du Vivéo (P) montre les actions classées. 7 compétences, relations de -100 à +100, 11 carrières de dix échelons (dont Informatique) avec covoiturage, l'école pour les enfants, factures tous les trois jours, facteur. Horloge de 24 heures, pause, x1, x3, x10 ; la nuit assombrit le dehors.</li>
	<li><b>Achat</b> (F3, 50 objets classés par fonction et par pièce) et <b>Construction</b> (F4 : murs, portes, fenêtres, sols, papiers peints, démolition) ; les pièces sont trouvées et nommées seules ; vue isométrique tournante (Pg.Préc, Pg.Suiv), rapprocher et éloigner, murs bas, coupés ou hauts, vue de dessus (D).</li>
	<li><b>Menus</b> : Partie (Nouvelle partie, Écran titre, Enregistrer Ctrl+S dans <code>VIVEO.SAV</code>, Enregistrer sous, Charger Ctrl+O, Quitter), Mode, Vivéo (suivant Tab, Centrer, Fiche, Souvenirs, Arbre familial, Photo de famille, Finances, Budget de départ), Affichage, Options (vitesse, autonomie, son, musique, manette, mesures), Aide (Guide du débutant, Règles, Commandes, Pensées du Vivéo, À propos). Réglages dans <code>VIVEO.INI</code>.</li>
	<li>Paramètres : <code>/SEED:n</code>, <code>/VIE</code> (directement chez les Lavoie), <code>/AUTO</code> (démonstration), <code>/NOSOUND</code>, <code>/ECRAN:n</code> (ouvre un écran pour les captures), <code>/TEST</code> (41 essais sur COM1 : besoins, humeur, A*, file d'actions, carrières, factures, construction, rendu des personnages).</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : Vivéo, l'écran titre et le quartier des Érables" src="IMAGE/VIVEO1.png" />
<img width="640" height="480" alt="OS2-Zero : Vivéo, le quartier : maisons, café, parc, terrains à vendre et familles" src="IMAGE/VIVEO2.png" />
<img width="640" height="480" alt="OS2-Zero : Vivéo, le budget de départ de 20 000 V$" src="IMAGE/VIVEO3.png" />
<img width="640" height="480" alt="OS2-Zero : Vivéo, la création d'une Vivéo : corps et visage, portrait, aperçu en pied, visages proposés" src="IMAGE/VIVEO4.png" />
<img width="640" height="480" alt="OS2-Zero : Vivéo, la création : les coupes de cheveux des femmes en vignettes, couleur et maquillage des yeux" src="IMAGE/VIVEO5.png" />
<img width="640" height="480" alt="OS2-Zero : Vivéo, la création d'un Vivéo : forme du visage, 12 couleurs d'yeux, barbe" src="IMAGE/VIVEO6.png" />
<img width="640" height="480" alt="OS2-Zero : Vivéo, la photo de famille : homme, femme, enfant et aîné" src="IMAGE/VIVEO7.png" />
<img width="640" height="480" alt="OS2-Zero : Vivéo, le mode Vie : Sophie prépare le repas, panneau des besoins" src="IMAGE/VIVEO8.png" />
<img width="640" height="480" alt="OS2-Zero : Vivéo, le mode Achat : catalogue des objets par fonction" src="IMAGE/VIVEO9.png" />
<img width="640" height="480" alt="OS2-Zero : Vivéo, le mode Construction : murs, portes, fenêtres, sols et papiers peints" src="IMAGE/VIVEO10.png" />
<img width="640" height="480" alt="OS2-Zero : Vivéo, la vue de dessus de la maison Lavoie, pièces nommées" src="IMAGE/VIVEO11.png" />
<img width="640" height="480" alt="OS2-Zero : Vivéo, les pensées du Vivéo : actions classées selon P = U + I + A - D - R" src="IMAGE/VIVEO12.png" />
<img width="640" height="480" alt="OS2-Zero : Vivéo, les compétences en 10 segments" src="IMAGE/VIVEO13.png" />
<img width="640" height="480" alt="OS2-Zero : Vivéo, les relations" src="IMAGE/VIVEO14.png" />
<img width="640" height="480" alt="OS2-Zero : Vivéo, l'arbre familial" src="IMAGE/VIVEO15.png" />
<img width="640" height="480" alt="OS2-Zero : Vivéo, les finances de la famille" src="IMAGE/VIVEO16.png" />
<img width="640" height="480" alt="OS2-Zero : Vivéo, Martin est au travail : horloge et argent toujours affichés" src="IMAGE/VIVEO17.png" />
<img width="640" height="480" alt="OS2-Zero : Vivéo, l'icône de Vivéo dans le dossier Jeux" src="IMAGE/VIVEO18.png" />


Les chaînes d'OS2PC font au plus 255 caractères : les règles des jeux et plusieurs aides (Othello, Sudoku, Klondike, Navigateur Web, Audio numérique, Pascal Developer, Gestionnaire des tâches…) étaient coupées en plein mot ; le texte est maintenant cumulé dans un tampon (<code>LClr</code>, <code>LAdd</code>) puis affiché par <code>LMsgBox</code>. Un nom de procédure identique à une procédure du Graph intégré d'OS2PC appelle celle d'OS2PC sans message : la fonction <code>Sector</code> d'Hex 2048 démarrait le Graph de Win32 au premier clic sur le plateau et le jeu se fermait (SYS1804 CreateSolidBrush) ; elle s'appelle maintenant <code>DirSector</code>, et les noms des procédures de tous les jeux ont été vérifiés contre la liste des fonctions intégrées d'OS2PC. Écrire ces jeux a fait apparaître des limites d'OS2PC. La borne d'une boucle <code>For</code> était gardée dans une variable statique : dans une fonction récursive (la recherche alpha-bêta des Échecs), un appel intérieur écrasait la borne de la boucle de l'appelant, qui ne se terminait plus. OS2PC la range maintenant dans le cadre de pile de la procédure (une case par <code>For</code> du corps, sous les variables locales) ; seul le programme principal garde une variable statique. Les tableaux à deux dimensions dans un enregistrement et la copie d'enregistrements entiers ne sont pas encore fiables (les jeux utilisent des tableaux globaux à une dimension).

<h2>Noyau OS/2 32 bits et CD-ROM amorçable</h2>

OS2-0 possède son propre noyau OS/2 32 bits écrit en Pascal. Comme sous OS/2, le démarrage se fait en trois fichiers, chacun écrit dans un seul fichier source Pascal (dossier <b>KERNEL</b>) :

<table>
	<tr><th>Fichier</th><th>Source</th><th>Description</th></tr>
	<tr><td><b>OS2BOOT</b></td><td>KERNEL/OS2BOOT.PAS</td><td>Secteur d'amorce du CD-ROM (El Torito sans émulation, mode réel 8086) : lit le système de fichiers ISO 9660 par l'INT 13h étendue et charge OS2LDR en 2000:0000.</td></tr>
	<tr><td><b>OS2LDR</b></td><td>KERNEL/OS2LDR.PAS</td><td>Chargeur 16 bits : charge l'image PE du noyau à 1 Mo (INT 15h/87h), relève la carte mémoire (E820h), active la ligne A20, installe une GDT plate et passe en mode protégé.</td></tr>
	<tr><td><b>OS2KRNL</b></td><td>KERNEL/OS2KRNL.PAS</td><td>Noyau 32 bits (80386, mode protégé) : console VGA, IDT, exceptions (écran TRAP), PIC, minuterie, clavier, souris PS/2, tas, pagination, pilote ATAPI, disques durs IDE, ISO 9660 et disque virtuel en mémoire, systèmes de fichiers installables (IFS=), couche API DOSCALLS, chargeur de programmes PE et processus, lecture de CONFIG.SYS et lancement du PROTSHELL (<b>PMSHELL.EXE</b>, le bureau ; CMD.EXE par défaut), Ctrl+Alt+Suppr (signalé au bureau, sinon redémarrage), appel du BIOS en mode réel (KERNEL/BIOSCALL.ASM), modes VESA (KrnVideo), lecteur de disquettes A: (FAT12) et machine virtuelle DOS (mode V86, TSS, LDT : sessions DOS).</td></tr>
</table>

<img width="720" height="400" alt="OS/2-0 : CMD.EXE sous le noyau OS2KRNL" src="IMAGE/OS2-0.png" />

Le compilateur <b>OS2PC.PAS</b> (« OS/2 Pascal Compiler », dossier <b>TOOLS</b>) est dérivé de <b>TPCW32.PAS</b> du dépôt <a href="https://github.com/gladir/DEV-COOLS">DEV-COOLS</a>. Il ajoute les destinations suivantes :

<table>
	<tr><th>Option</th><th>Description</th></tr>
	<tr><td><b>-COS2BOOT</b></td><td>Image binaire brute 8086 chargée en 07C0:0000, sans DOS (OS2BOOT).</td></tr>
	<tr><td><b>-COS2LDR</b></td><td>Image binaire brute 8086 chargée en 2000:0000, sans DOS (OS2LDR).</td></tr>
	<tr><td><b>-COS2KRNL</b></td><td>Noyau 32 bits : image PE liée à 1 Mo, assembleur 80386 natif (IN/OUT, INT, LGDT, LIDT, MOV CRn, IRETD...), procédures <i>Interrupt</i>, accès direct à Mem/MemW/MemL/Port/PortW ; les fonctions utilisées par le runtime (WriteFile, CreateFileA...) sont les procédures Pascal du noyau, exportées sous le nom DOSCALLS.DLL.</td></tr>
	<tr><td><b>-COS2</b></td><td>Destination par défaut : programme 32 bits pour OS/2-0 (CMD.EXE et les commandes), dont les importations sont liées par le noyau. Un source commençant par <code>Library</code> produit une DLL (clause <code>exports nom [Name 'externe'] [Index ordinal]</code>, jusqu'à 4095 exportations, base préférée fixée par <code>{$IMAGEBASE $00D00000}</code>, section <code>.reloc</code> produite pour que le noyau puisse la reloger ; une constante <code>Const NOM = 'texte';</code> ou entière peut aussi être exportée comme donnée) ; une fonction déclarée <code>External 'DLL' [Name 'nom']</code> est importée de cette DLL.</td></tr>
</table>

OS2PC accepte aussi la syntaxe de Free Pascal qu'utilisent les programmes écrits pour lui (comme <b>APPS/PAINT.PAS</b>, Paint) : <code>AnsiString</code> à compteur de références (<code>{$H+}</code>), <code>Int64</code> et <code>QWord</code>, <code>PByte</code>, <code>PtrUInt</code> et l'arithmétique des pointeurs, tableaux dynamiques (<code>SetLength</code>) et paramètres tableaux ouverts, types procéduraux, procédures imbriquées appelées par une procédure sœur (lien statique), <code>Try</code> ... <code>Except</code> / <code>Finally</code> et <code>Raise</code>. Ces ajouts viennent du compilateur de <a href="https://github.com/gladir/Pasdows95">Pasdows 95</a>, un descendant d'OS2PC, et y ont été réintégrés. Comme Turbo Pascal, OS2PC signale maintenant un identificateur inconnu (au lieu d'une adresse nulle) et un identificateur déclaré deux fois dans une même portée. Une procédure ou une fonction imbriquée n'est visible que dans la routine qui la contient : une variable globale du même nom déclarée plus loin (la variable <code>T</code> du Traducteur de langue après <code>LaMatchVerb.T</code>) ou un champ lu dans un <code>With</code> (<code>ID</code>, <code>Tag</code>, <code>W</code>, <code>B</code> des décodeurs d'images de Paint) ne prend plus l'adresse du sous-programme imbriqué. Dans un <code>With</code>, <code>SizeOf(Champ)</code> donne la taille du champ (il valait 4) : <code>FillChar(Progress, SizeOf(Progress), 255)</code> ne remplissait que 4 octets, et le décodeur JPEG de Paint refusait toutes les images (« Impossible de charger »), d'un lecteur réseau comme d'un disque.

<h3>OS2PC : identificateurs non déclarés et lignes de plus de 255 caractères</h3>

Jusqu'ici, OS2PC acceptait <b>sans rien dire</b> un identificateur qui n'était déclaré nulle part : une variable inconnue devenait une variable globale implicite de 4 octets, et une constante inconnue valait 0. Une faute de frappe ou une déclaration oubliée produisait donc un programme faux, sans aucun message. OS2PC refuse maintenant ces programmes : à la fin de la compilation, il donne la liste des noms inconnus avec leur numéro de ligne, puis s'arrête sur l'<b>erreur 3</b> (« identificateur(s) non déclaré(s) »), comme Turbo Pascal.

<pre>OS2PC: identificateur(s) non declare(s) (ligne) : HTI(2670)
OS2PC: FATAL: erreur 3 : 1 identificateur(s) non declare(s) (numero de ligne entre parentheses)</pre>

Avec cette vérification, tout le dépôt a été recompilé (amorce, chargeur, noyau, plus de 240 programmes et DLL, OS2PC lui-même). Elle a révélé de vrais défauts, corrigés :
<ul>
	<li><b>NNTPCLI.PAS</b> (Client Usenet) : <code>HtI := 0</code> au lieu de <code>HtL := 0</code> : la longueur du texte converti depuis le HTML n'était pas remise à zéro ;</li>
	<li><b>LABEL.PAS</b> : <code>MAX_PATH</code> n'était pas déclaré, le tampon du nom de volume avait donc 1 octet et l'appel écrasait la mémoire voisine ;</li>
	<li><b>APPS/PSP.PAS</b> : <code>Output</code>, inconnu d'OS2PC, était une variable de 4 octets que <code>Assign</code> pouvait déborder (le code est maintenant réservé à Free Pascal) ;</li>
	<li><b>EXCELSIO.PAS</b> et <b>WORDIUM.PAS</b> (<code>OS_CMD_QUIT</code>, <code>MB_ERROR</code>), <b>EXPLORER.PAS</b> (compteur <code>I</code> du programme principal), <b>APPS/SOLDERUN.PAS</b> (<code>WinGetKeyState</code> et <code>VK_SHIFT</code>, qui servent à Maj+clic, n'étaient pas déclarés) : déclarations ajoutées ;</li>
	<li><b>DOSKEY.PAS</b> et <b>APPS/PYTHON3.PAS</b> : des routines inutilisées écrites pour Turbo Pascal ou Free Pascal (assembleur 16 bits, <code>Array Of Const</code>) sont réservées à ces compilateurs.</li>
</ul>
Le travail a aussi corrigé trois défauts du compilateur lui-même :
<ul>
	<li><b>Lignes de plus de 255 caractères</b> : la version Linux d'OS2PC (Free Pascal) coupait sans message toute ligne du source au 255<sup>e</sup> caractère. Dans PASCAL4.PAS, la fin d'une ligne de mots-clés et la fonction qui la suivait disparaissaient ; dans INSTALL.PAS, les derniers jeux d'une condition de la fonction <code>Wanted</code> étaient perdus ; dans BATTLE.PAS, la fin des règles du jeu ; dans BROWSER.PAS, les deux derniers caractères de chaque ligne des données de la police. Les lignes sont maintenant lues en entier ; la version d'OS2PC compilée pour OS2-Zero, qui reste limitée à 255 caractères, le signale par un avertissement ;</li>
	<li><b>Routine <code>Assembler</code> avec des constantes locales</b> : la section <code>Const</code> ne s'arrêtait pas au mot <code>ASM</code> et avalait le corps de la routine ; la routine suivante devenait alors imbriquée dans celle-ci (DOSKEY) ;</li>
	<li><b><code>RandSeed</code></b> (germe de <code>Random</code>) est maintenant une variable connue du runtime (SQLCMD l'utilise), et <code>Int64(...)</code>, <code>QWord(...)</code>, <code>UInt64(...)</code> sont acceptés comme transtypages dans les expressions constantes (AGENTIA).</li>
</ul>
Les binaires produits par l'ancien et le nouveau compilateur ont été comparés un à un : seuls changent les cinq programmes ci-dessus dont le source était tronqué ou utilisait <code>RandSeed</code> (BATTLE, BROWSER, INSTALL, PASCAL4, SQLCMD) ; tous les autres sont identiques octet par octet.

<h3>OS2PC : des exécutables plus petits (ISO de 92,7 Mo à 71,5 Mo)</h3>

Le runtime d'OS2PC réserve dans le segment de données de chaque programme et de chaque DLL des tampons remplis de zéros : <code>STRRING</code> (anneau des chaînes temporaires, 64 Ko), <code>ASTRLIST</code> (16 Ko), <code>OUTBUF</code> (4 Ko), les tampons des paramètres et des fichiers... Ils étaient placés <b>avant</b> les constantes et les variables initialisées du programme : comme le .EXE ne peut omettre que les zéros de <b>fin</b> du segment de données, environ 80 Ko de zéros étaient écrits dans chaque fichier, soit à peu près 21 Mo pour l'ensemble du CD-ROM.
<ul>
	<li>Pour les cibles d'OS2-Zero (<code>-COS2</code>, et <code>-COS2LX</code>), ces tampons sont maintenant placés à la toute fin du segment de données, après les données du programme. Les zéros de fin ne sont pas écrits dans le fichier (la taille virtuelle de la section reste la même) et le chargeur du noyau met l'image à zéro, comme avant. Les autres cibles (DOS, Win32, noyau) ne changent pas.</li>
	<li>Exemples : TTT.EXE passe de 133 120 à 55 808 octets, CALC.EXE de 129 024 à 51 712, DEVMGR.EXE de 143 360 à 66 048.</li>
	<li>Chacune des deux images ISO passe de 92 710 912 octets à <b>71 493 632</b> octets.</li>
	<li>Les exemples d'OpenVSP (<code>C:\OPENVSP</code>) ne font que 0,8 Mo : les ranger dans un .PAK décompressé à l'installation aurait peu changé la taille de l'ISO.</li>
</ul>
Essais dans QEMU avec le CD-ROM reconstruit : démarrage du bureau, <code>WEBCAM /TEST /CON</code> (caméra UVC émulée, MJPEG et YUY2), compilation d'un programme par OS2PC.EXE dans OS2-Zero puis exécution du programme produit, <code>PYTHON3 -c</code> (exécutable LX), <code>MEM</code>, ouverture de WorDium.

<h3>Multitâche et sessions</h3>

Le noyau <b>OS2KRNL</b> est multitâche : chaque fil d'exécution est une tâche (la tâche 0 est le noyau lui-même), avec sa propre pile ; <code>CtxSwitch</code> passe de l'une à l'autre en sauvant les registres et les drapeaux. Une attente (clavier, <code>DosSleep</code>, sémaphore, fin d'un processus...) cède le processeur aux autres tâches, et le processeur s'arrête (<code>HLT</code>) quand toutes attendent. La minuterie (100 Hz) interrompt toutes les 30 ms une tâche qui exécute le code de son programme (fenêtre 00400000h-007FFFFFh) ; le noyau et les DLL, dont les données sont globales et partagées, ne sont jamais interrompus au milieu d'un appel, et un programme de Presentation Manager (dont PMWIN.DLL appelle les procédures de fenêtre) cède la main en attendant ses messages. <code>CreateProcessA</code> est asynchrone ; <code>DosExecPgm</code> attend la fin de l'enfant en <code>EXEC_SYNC</code>, la laisse à <code>DosWaitChild</code> en <code>EXEC_ASYNC</code> ou le détache (<code>EXEC_BACKGROUND</code>) ; <code>DosCreateThread</code> crée un vrai fil. La mémoire physique des processus est allouée par blocs et rendue à leur fin, quel que soit l'ordre ; le noyau gère 64 processus et 128 tâches.

Chaque <b>session</b> a son écran (tampon vidéo logique de 32 Ko), sa console (curseur, attribut, lignes réservées) et sa file du clavier. La table des pages des 4 premiers Mo est propre à chaque session : la session au premier plan voit le VGA en 000A0000h et 000B8000h, les autres écrivent dans leur tampon (les programmes, VIOCALLS et la console du noyau n'ont pas à le savoir). Les ports du VGA ne sont programmés que pour la session au premier plan (VIOCALLS, PMWIN et PMGPI le vérifient). <b>Alt+Échap</b> passe à la session suivante, <b>Ctrl+Échap</b> revient à Presentation Manager (puis, sur le bureau, ouvre la liste des fenêtres) et <b>Ctrl+Alt+Suppr</b> ouvre la boîte <a href="#securite">Sécurité d'OS/2</a> du bureau (sans bureau, il redémarre l'ordinateur). Les programmes de Presentation Manager partagent la session de PM (écran graphique, créée par le premier) ; un programme de PM lancé depuis une invite de commandes rejoint cette session, mais sa sortie standard reste dans la console de l'invite. Quand le dernier processus d'une session se termine, la session disparaît et l'écran revient à la session d'où elle a été lancée. <code>KrnTaskCtl</code> et <code>KrnSesCtl</code> (exportés par le noyau) servent DOSCALLS, PMWIN, VIOCALLS et le bureau.

<h3>Pilotes réseau d'AWS EC2 : ENA (Nitro) et Xen (netfront)</h3>

Une instance EC2 n'a ni carte Intel PRO/1000 ni AMD PCnet : selon son type, sa carte réseau est l'<b>Elastic Network Adapter</b> d'Amazon (instances <b>Nitro</b> : t3, t3a, m5, c5, r5…) ou la carte <b>paravirtuelle de Xen</b> (anciennes instances HVM : t2, m4, c4…). OS/2-0 a un pilote pour chacune :
<ul>
	<li><b>ENA.DLL</b> (<code>DLL/ENA.PAS</code>) : protocole de l'ENA en entier, en mémoire de l'ordinateur (registres, lecture des registres par la carte, files d'administration et d'événements, files d'émission et de réception avec leurs files de complétion et leurs bits de phase) ;</li>
	<li><b>XENNET.DLL</b> (<code>DLL/XENNET.PAS</code>) : frontal « netfront » (xenstore, table d'autorisations, canal d'événements, anneaux), avec deux nouvelles opérations du noyau : <code>KrnVirt</code> 20 (détection de Xen par CPUID, page d'hypercalls installée par le MSR qu'il annonce) et 21 (hypercall, en anneau 0, comme l'exige Xen).</li>
</ul>
TCPIP32.DLL les essaie après E1000 et PCNET (<code>SET NETDRIVER=ENA</code> ou <code>XENNET</code> pour en forcer un) ; l'adresse vient du DHCP d'AWS. L'<b>Outil de migration</b> les copie avec le système (et avec le Serveur Web seul) quand la destination est AWS, le dit dans son journal, et ne reprend pas pour le nuage le pilote ni l'adresse fixe de l'ordinateur d'origine (<code>SET NETDRIVER=</code>, <code>SET IP_…</code>), qui y couperaient le réseau. L'AMI est enregistrée avec <code>EnaSupport=true</code>.

<b>Essais</b> : aucun émulateur n'imite ces cartes (QEMU n'a pas d'ENA, et son émulation de Xen exige KVM). Comme pour l'Outil de migration et le Serveur Bureau à distance, chaque source se compile aussi sous Linux avec Free Pascal (<code>fpc -Mtp DLL/ENA.PAS</code>, <code>fpc -Mtp DLL/XENNET.PAS</code>) : le même pilote y tourne devant un <b>simulateur</b> écrit d'après les mêmes interfaces publiques, qui vérifie ce que le pilote écrit (bits de phase, alignement des files, tailles des entrées, bit réservé à un des descripteurs de réception, lecture des registres exigée par la carte, autorisations en lecture seule ou en écriture, domaine du dorsal, clés du xenstore avant l'état Connected…) :
<ul>
	<li>ENA : 45 essais sur trois cartes simulées (lecture des registres par la carte ou directe ; carte qui exige le mode interruption) : adresse MAC, lien par AENQ (perdu, retrouvé), MTU 1500, 100 trames émises identiques (trois tours de l'anneau), 150 trames reçues une à une et par rafales, trame de 3 000 octets sur deux tampons jetée, aucune faute ;</li>
	<li>Xen : 24 essais (table d'autorisations dans la carte de la plate-forme ou dans une page à nous ; hors de Xen) : xenstore, connexion du dorsal, 300 trames émises (plus d'un tour de l'anneau de 256), 420 trames reçues (décalages 0 et 2, rafales), trame en plusieurs morceaux jetée, aucune faute ;</li>
	<li>dans OS/2-0 (QEMU) : sans carte réseau, TCPIP32 charge E1000, PCNET, ENA puis XENNET, qui refusent proprement (la sonde Xen par CPUID rend 0 hors de Xen) ; avec une e1000, rien ne change.</li>
</ul>
Ces pilotes n'ont pas encore été essayés sur une vraie instance EC2 : s'ils n'y fonctionnent pas, la <b>console série d'EC2</b> (types Nitro) permet de lire <code>IFCONFIG</code>, qui donne le motif (par exemple « Carte ENA : commande ENA 3 refusée : état 5 »), et le Gestionnaire de périphériques montre la carte.

<h3>Console série (COM1) : console série d'AWS EC2</h3>

Pour faire fonctionner OS2-Zero dans une instance <b>EC2 d'Amazon</b> sans ouvrir aucun port réseau, le noyau contient un <b>pilote du port série</b> COM1 (3F8h, IRQ 4, 115200 bauds, 8N1) qui sert de console : on se connecte par la <b>console série EC2</b> (EC2 Serial Console : console dans le navigateur, ou <code>ssh</code> vers <code>serial-console.ec2-instance-connect.&lt;région&gt;.aws</code>), ou par n'importe quel terminal VT100, xterm ou PuTTY relié à COM1 (sous QEMU : <code>-serial tcp:127.0.0.1:4555,server=on,wait=off</code> puis <code>telnet 127.0.0.1 4555</code>, ou <code>-serial stdio</code>).

<ul>
	<li><b>Seulement si le port est utilisé</b> : rien ne démarre tant que personne n'écrit sur le port. À la <b>première touche reçue</b> (cette touche n'est pas transmise), le noyau ouvre une session « Console série (COM1) » avec <b>CMD.EXE</b> et écrit un message d'accueil ; <code>EXIT</code> ferme la console (« Console série fermée »), une autre touche en rouvre une. La session tourne en arrière-plan : le bureau de Presentation Manager reste à l'écran et n'est pas dérangé.</li>
	<li><b>Aucun ralentissement</b> : l'ancien journal série attendait le port à chaque caractère (87 µs par caractère à 115200 bauds : un DIR de 2000 caractères bloquait le système 0,17 s, et un port qui ne suivait plus pouvait le figer). L'émission passe maintenant par un tampon circulaire de 16 Ko que l'interruption « registre d'émission vide » du 16550 vide par paquets de 16 octets (FIFO) ; la réception range les octets dans un tampon de 1 Ko et ne fait rien d'autre. La tâche du noyau ne regarde que deux variables tant que rien n'arrive. Un terminal qui ne lit plus (port bloqué) ne bloque pas le système : quand le tampon est plein, les octets sont perdus sans attente jusqu'à ce que le port reprenne. Si l'IRQ 4 n'arrive jamais (port sans interruption), le noyau revient tout seul à l'écriture directe.</li>
	<li><b>Terminal</b> : la sortie de la session (et les messages du noyau) part en <b>UTF-8</b> (page de code 850 convertie : é, è, à, ç...) ; l'édition de ligne de CMD est renvoyée au terminal (seule la partie changée de la ligne, retour arrière, Suppr, Début, Fin, flèches gauche et droite, historique par flèches haut et bas) ; les touches reçues sont décodées : Entrée (CR, LF ou CR LF), Retour arrière (BS ou DEL), Tab, Échap, Ctrl+lettre, flèches, Début, Fin, Inser, Suppr, Pg préc, Pg suiv (séquences VT100/xterm <code>ESC [ ...</code> et <code>ESC O ...</code>), F1 à F12, caractères accentués en UTF-8. Couleurs de SetConsoleTextAttribute en séquences ANSI, effacement de l'écran (CLS) et de la fin de ligne, déplacements du curseur.</li>
	<li><b>CONFIG.SYS</b> : <code>SET SERIALCONSOLE=NON</code> (ou OFF) : le port ne sert qu'au journal, la réception est ignorée.</li>
	<li>Essais (QEMU, sans fenêtre) : ouverture à la première touche, <code>VER</code>, flèches (<code>echo abc</code>, deux fois gauche, <code>X</code> → <code>aXbc</code>), Retour arrière, UTF-8 (<code>echo été</code>), <code>DIR C:\</code> (11 Ko), <code>EXIT</code> puis réouverture ; terminal qui ne lit plus pendant 12 DIR (tube de 64 Ko plein) : le système continue et répond aussitôt à la reprise.</li>
</ul>

Limite : les programmes plein écran qui écrivent directement dans la mémoire vidéo (Crt, VIOCALLS) ne sont pas recopiés sur le terminal ; la console série est faite pour l'invite de commandes et les commandes en mode ligne.

<h3>Bibliothèque DOSCALLS.DLL</h3>

Le fichier <b>DLL/DOSCALLS.PAS</b> est la bibliothèque OS/2 <b>DOSCALLS.DLL</b> : elle implémente les 315 fonctions <b>Dos*</b> des API d'OS/2 1.x et 2.x : fichiers et répertoires, recherche, attributs, tuyaux anonymes et nommés, mémoire (objets, mémoire partagée, segments, sous-allocation), sémaphores (événement, mutex, MuxWait, système, RAM), minuteries, processus et processus légers, exceptions et signaux, modules et ressources, pays, pages de codes et messages, périphériques, moniteurs, etc. Elle se compile avec OS2PC (<code>Library DOSCALLS; ... exports ...</code>) en une DLL liée à 00C00000h, que le noyau charge au démarrage et partage entre tous les processus. Le noyau place chaque DLL à sa base préférée si la place est libre, sinon il la reloge (section <code>.reloc</code> produite par OS2PC) à la première place libre de la région 00800000h-00FFFFFFh (8 Mo) ; quand elle est pleine, la DLL va dans un bloc de mémoire physique pris à la demande au-delà de 16 Mo, vu à la même adresse par tous les processus. La table des modules grandit au besoin. Un programme l'utilise ainsi (convention <i>_System</i> d'OS/2) :

<pre>Function DosBeep(Freq, Duration : LongInt) : LongInt; External 'DOSCALLS';</pre>

Le programme <b>DLL/TESTDOS.PAS</b> vérifie un échantillon de ces fonctions sous OS/2-0 (59 vérifications).

<h3>Bibliothèque FKA.DLL</h3>

Le fichier <b>DLL/FKA.PAS</b> est la bibliothèque OS/2 <b>FKA.DLL</b> (<i>Function Key Area</i>, zone des touches de fonction des versions DBCS d'OS/2), liée à 00D00000h, avec ses ordinaux d'origine :

<table>
	<tr><th>Fonction</th><th>Ordinal</th><th>Description</th></tr>
	<tr><td>FKAInit</td><td>64</td><td>Initialiser la FKA pour le processus.</td></tr>
	<tr><td>QueryFKADisplayDetails</td><td>65</td><td>Détails d'affichage (forme, lignes, touches, focus, touche choisie).</td></tr>
	<tr><td>WINFKAWNDPROC</td><td>66</td><td>Procédure de fenêtre : WM_CHAR (F1-F12, flèches, Entrée), WM_PAINT, WM_DESTROY, FKAM_SETTEXT...</td></tr>
	<tr><td>WINLOADFKA</td><td>67</td><td>Charger une FKA (ressource RT_FKA ou fichier FKAnnnn.TXT).</td></tr>
	<tr><td>WINCREATEFKA</td><td>68</td><td>Créer une FKA à partir de libellés.</td></tr>
	<tr><td>WINSETFKAFORM</td><td>69</td><td>Fixer la forme : masquée, courte (1 ligne) ou longue (2 lignes).</td></tr>
	<tr><td>WINQUERYFKAFORM</td><td>70</td><td>Demander la forme.</td></tr>
	<tr><td>WINGOTOFKA</td><td>71</td><td>Donner le focus à la FKA.</td></tr>
	<tr><td>WINGOFROMFKA</td><td>72</td><td>Rendre le focus à l'application.</td></tr>
</table>

Sans Presentation Manager, la zone est dessinée en mode texte sur les dernières lignes de l'écran, retirées de la zone de défilement de la console. Le programme <b>DLL/TESTFKA.PAS</b> la vérifie (24 vérifications, et <code>TESTFKA VOIR</code> pour la parcourir au clavier).

<h3>Commande CHKDSK : vérification et correction des disques (CHKDSK.PAS)</h3>

<b>CHKDSK</b> vérifie vraiment le système de fichiers d'une unité et, avec <b>/F</b>, corrige les erreurs. Syntaxe : <code>CHKDSK [unité:] [/F] [/V] [/?]</code> (<b>/V</b> : détail de la vérification, répertoires parcourus et remarques). Le moteur de vérification est celui de <b>ScanDisk</b> de <a href="https://github.com/gladir/pasdows95">Pasdows 95</a> (<code>DOS/SCANDISK.PAS</code>, vérification 32 bits de FAT12, FAT16, FAT32, HPFS et NTFS) et la présentation du rapport reprend celle de <code>DOS/CHKDSK.PAS</code> du même projet ; les deux sont réunis dans le seul fichier CHKDSK.PAS.
<ul>
	<li><b>Lecture</b> : l'unité doit être montée par un pilote de systèmes de fichiers (HPFS.IFS, NTFS.IFS, FAT32.IFS ; le disque virtuel compris). Les tampons des pilotes sont d'abord écrits, puis CHKDSK lit les secteurs du volume tels quels, sans rien écrire, par trois nouvelles opérations du noyau : <code>KrnDiskCtl</code> <b>17</b> (description de l'unité : périphérique, premier secteur, taille, nom du pilote), <b>18</b> (lecture de secteurs relatifs au volume) et <b>19</b> (appel du <code>FS_FSCTL</code> du pilote).</li>
	<li><b>Cinq phases</b> selon le système de fichiers : FAT (secteur d'amorce, copies de la FAT, arborescence et chaînes de clusters, clusters croisés, chaînes perdues), HPFS (superbloc et bloc de réserve, bitmaps, arbre des dnodes et fnodes, bande des répertoires, espace libre), NTFS (secteur d'amorce, MFT et ses correctifs, index des répertoires, bitmap de la MFT, <code>$Bitmap</code>). La progression s'affiche sur une ligne par phase.</li>
	<li><b>Rapport</b> à la façon de CHKDSK : type du système de fichiers, nom et numéro de série du volume, liste des erreurs, Ko d'espace total, dans les répertoires, dans les fichiers, réservés au système, dans des secteurs défectueux et disponibles, taille et nombre des unités d'allocation. Un volume qui n'a pas été fermé proprement est signalé (<code>DosFSCtl</code> 8002h).</li>
	<li><b>Sans /F</b>, rien n'est écrit : « Des erreurs ont été trouvées ; le paramètre F n'est pas spécifié. Les corrections ne seront pas écrites sur le disque. » <b>Avec /F</b>, la correction est faite par le pilote du volume lui-même, le seul qui puisse écrire un volume en service sans contredire ses tampons : <code>DosFSCtl</code> 8001h avec l'option « corriger » (DOSCALLS la transmet maintenant au pilote de l'unité) ; HPFS.IFS remet les bitmaps d'accord avec l'arborescence, FAT32.IFS libère les chaînes perdues et coupe les chaînes invalides, NTFS.IFS corrige les bitmaps. CHKDSK affiche le nombre d'erreurs corrigées et d'unités libérées, puis refait toute la vérification.</li>
	<li>Pour une unité qu'aucun pilote local ne porte (CD-ROM, disquette A:, dossier partagé), CHKDSK dit qu'il ne peut pas en lire les secteurs et donne l'espace total et libre ; une unité réseau est refusée. Codes de sortie : 0 aucune erreur, 1 erreurs (sans /F), 2 erreurs restantes après /F, 3 vérification impossible. Messages en français, ou en anglais avec <code>SET LANGUAGE=EN</code>.</li>
	<li><b>Essais</b> (QEMU, disque HPFS de 64 Mo construit par MIGTOOLS, disques FAT32 et NTFS formatés sous Linux) : volumes sains sans fausse erreur (HPFS, FAT32, NTFS écrit par NTFS.IFS, disque virtuel) ; HPFS abîmé à la main (fnode de la racine marqué libre, quatre secteurs libres marqués occupés) : deux erreurs trouvées, corrigées par <code>CHKDSK D: /F</code>, bitmaps vérifiés ensuite depuis Linux ; FAT32 avec une chaîne perdue de trois clusters : trouvée, libérée par /F, puis <code>fsck.fat</code> de Linux ne trouve plus rien.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : CHKDSK D: trouve deux erreurs dans les bitmaps d'un volume HPFS, dans une fenêtre OS/2" src="IMAGE/CHKDSK.png" />
<img width="640" height="480" alt="OS2-Zero : CHKDSK D: /F fait corriger les erreurs par HPFS.IFS puis vérifie de nouveau le disque" src="IMAGE/CHKDSK_F.png" />

<h3>Système OS2-Zero : ScanDisk (SCANDISK.PAS)</h3>

<b>ScanDisk</b> (dossier <b>Système OS2-Zero</b> du bureau, <code>C:\SCANDISK.EXE</code>) est le port pour Presentation Manager de l'application ScanDisk de <a href="https://github.com/gladir/pasdows95">Pasdows 95</a> (<code>DOS/SCANDISK.PAS</code>). Il vérifie une unité FAT12, FAT16, FAT32, HPFS ou NTFS avec le même moteur que CHKDSK, mais dans une fenêtre de Presentation Manager à l'apparence de Warp 3 :

<ul>
	<li><b>Unité à vérifier</b> : la liste donne les unités montées par un pilote de disque (HPFS.IFS, NTFS.IFS, FAT32.IFS, le disque virtuel compris) avec leur système de fichiers, leur taille et leur nom de volume (<code>KrnDiskCtl</code> 17 et <code>DosQueryFSInfo</code>). La disquette, le CD-ROM et les unités réseau ne sont pas proposés.</li>
	<li><b>Type de vérification</b> : <b>Standard</b> (fichiers et dossiers, en cinq étapes dont les noms suivent le système de fichiers : superbloc, bitmaps, fnodes et bande des répertoires en HPFS ; FAT, répertoires et chaînes de clusters en FAT ; MFT, index et bitmaps en NTFS) ou <b>Minutieuse</b> (en plus, <b>balayage de surface</b> : lecture de tous les secteurs du volume par blocs de 64, puis secteur par secteur dans un bloc illisible). Case <b>Correction automatique</b> : corriger sans poser la question.</li>
	<li><b>Vérifications</b> : chaque étape reçoit une flèche pendant le travail, puis une coche verte ou une croix rouge ; le nombre d'erreurs s'affiche en dessous. Une barre de progression et une ligne d'état décrivent l'opération en cours (« Comparaison avec les bitmaps », nombre de secteurs examinés...).</li>
	<li><b>Carte du disque</b> : une case par groupe de secteurs, d'après les bitmaps ou la FAT : libre, en partie utilisée, utilisée ; pendant le balayage de surface, les cases s'allument au fur et à mesure de la lecture et un secteur illisible devient rouge (défectueux).</li>
	<li><b>Correction</b> : s'il y a des erreurs, ScanDisk demande s'il faut corriger le volume ; la correction est faite par le pilote du volume lui-même (<code>DosFSCtl</code> 8001h, option « corriger », comme <code>CHKDSK /F</code>), puis tout est vérifié de nouveau. Le rapport garde les erreurs trouvées avant la correction, le nombre d'erreurs corrigées et de secteurs libérés, et le nouvel état.</li>
	<li><b>Rapport</b> : unité, pilote, nom et numéro de série du volume, type de vérification, erreurs, espace total, dans les fichiers, dans les répertoires, réservé au système, disponible, unités d'allocation et résultat du balayage de surface ; bouton <b>Enregistrer</b> (<code>%TEMP%\SCANDISK.LOG</code>, ou <code>C:\SCANDISK.LOG</code>).</li>
	<li>Le travail se fait dans un fil séparé (<code>DosCreateThread</code>) qui cède la main toutes les 20 ms environ : le bureau reste utilisable. <b>Arrêter</b> (ou Échap) interrompt la vérification ; fermer la fenêtre pendant le travail attend la fin propre du fil. Menus Fichier, Options et Aide (F1 aide, F3 quitter) ; ligne de commande <code>SCANDISK [unité:] [/SURFACE] [/AUTOFIX] [/N]</code> (<b>/N</b> : démarrer tout de suite). Logiciel libre sous licence MIT.</li>
	<li><b>Essais</b> (QEMU) : vérification standard d'un volume HPFS de 60 Mo et vérification minutieuse d'un volume FAT32 de 63 Mo sans fausse erreur ; volume HPFS abîmé à la main (fnode de la racine marqué libre, secteur 50000 marqué occupé) : deux erreurs trouvées, corrigées par HPFS.IFS après la question, nouvelle vérification et balayage de surface sans erreur ; rapport enregistré ; arrêt et fermeture pendant le balayage.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : ScanDisk a vérifié l'unité D: (HPFS) : étapes cochées et carte du disque" src="IMAGE/SCANDISK.png" />
<img width="640" height="480" alt="OS2-Zero : ScanDisk pendant le balayage de surface d'une unité FAT32" src="IMAGE/SCANDISK_S.png" />
<img width="640" height="480" alt="OS2-Zero : ScanDisk a trouvé deux erreurs et propose de faire corriger le volume par HPFS.IFS" src="IMAGE/SCANDISK_Q.png" />
<img width="640" height="480" alt="OS2-Zero : rapport de ScanDisk après la correction du volume HPFS" src="IMAGE/SCANDISK_F.png" />
<img width="640" height="480" alt="OS2-Zero : rapport de ScanDisk d'une unité HPFS sans erreur" src="IMAGE/SCANDISK_R.png" />

<h3>Commande FORMAT : disques durs, clés USB et disque virtuel (FORMAT.PAS)</h3>

La commande <b>FORMAT</b> ne savait formater qu'une disquette, par l'INT 13h du BIOS (version Turbo Pascal de 2022, qui ne fonctionnait plus sous OS2-Zero). Elle passe maintenant par le noyau et formate aussi les partitions des disques durs (IDE, SATA) et des clés USB vues par le BIOS, le disque virtuel et les fichiers images de disquette. Syntaxe :

<pre>
FORMAT unité: [/FS:système] [/V:nom] [/Q] [/F:taille] [/Y]
FORMAT fichier [/F:taille] [/V:nom]
FORMAT A: [360|720|1200|1440|2880] [NV]      (ancienne syntaxe)
</pre>

<ul>
	<li><b>/FS:</b> HPFS, NTFS, FAT32, FAT16, FAT12 ou FAT (FAT12, FAT16 ou FAT32 selon la taille, comme FAT32.IFS) ; par défaut, celui de l'unité (toujours FAT12 sur une disquette). <b>/V:</b> nom de volume, <b>/Q</b> formatage rapide (seules les structures du système de fichiers sont écrites), <b>/F:</b> format de la disquette en Ko, <b>/Y</b> sans confirmation, <b>NV</b> sans lecture de contrôle des pistes.</li>
	<li><b>Disquette</b> : accès direct au contrôleur 765 par la nouvelle opération <code>KrnDiskCtl</code> <b>20</b> du noyau (type du lecteur d'après le CMOS, formatage de chaque piste par la commande 4Dh, lecture de contrôle, écriture et lecture d'une piste au plus par appel), puis secteur d'amorce, deux FAT et répertoire racine.</li>
	<li><b>Partition</b> : les tampons des pilotes sont écrits et l'unité est démontée (<code>KrnDiskCtl</code> 8 et 6) ; sans /Q, tout le volume est mis à zéro puis relu (secteurs illisibles comptés) ; les structures sont écrites par le code de formatage des pilotes d'OS2-Zero (<code>FormatVol</code> de DLL/FAT32.PAS, DLL/HPFS.PAS et DLL/NTFS.PAS, repris dans le programme) ; le type de la partition est mis à jour dans le MBR (07h HPFS et NTFS, 0Ch FAT32, 06h/04h FAT16, 01h FAT12) ; l'unité est remontée sur la même lettre (nouvelle opération <code>KrnDiskCtl</code> <b>21</b>). L'unité du système (C: après un démarrage du disque dur) et le CD-ROM sont refusés.</li>
	<li><b>Disque virtuel</b> : formaté en mémoire par son pilote (nouvelle opération <code>KrnDiskCtl</code> <b>22</b>, formatage d'une unité montée).</li>
	<li>Les écritures se font par blocs de 64 secteurs au plus et le programme cède le processeur toutes les 20 ms environ : le formatage d'un pilote fait d'un seul appel au noyau figeait la souris et le bureau jusqu'à la fin ; ici, le bureau reste utilisable. Progression en pour cent ; codes de sortie 0 (terminé), 1 (erreur), 2 (format refusé), 3 (unité introuvable ou interdite), 4 (abandon).</li>
</ul>

<h3>Système OS2-Zero : Formatage (FORMATER.PAS)</h3>

<b>Formatage</b> (dossier <b>Système OS2-Zero</b> du bureau, <code>C:\FORMATER.EXE</code>) formate une disquette, une partition d'un disque dur ou d'une clé USB, l'espace libre d'un disque, un disque entier ou le disque virtuel, dans une fenêtre de Presentation Manager à l'apparence de Warp 3 (menus Fichier, Options et Aide, cadres gravés, boutons de PM). <code>FORMATER [unité:]</code> choisit l'unité au démarrage : c'est ainsi que le menu « Formater le disque... » d'un lecteur le lance.

<ul>
	<li><b>Disque cible</b> : la disquette (type du lecteur d'après le CMOS), les partitions principales des disques durs et des clés USB avec leur système de fichiers, leur taille et leur nom, une partition qu'aucun pilote ne monte (<b>--</b>), l'<b>espace libre</b> d'un disque (une partition principale y est créée, alignée sur 1 Mo), un <b>disque entier</b> sans table de partitions (clé USB neuve : un nouveau MBR est écrit) et le disque virtuel. L'unité C: d'un système démarré du disque dur est affichée mais protégée ; le CD-ROM n'est pas proposé.</li>
	<li><b>Options</b> : système de fichiers HPFS, FAT (FAT12, FAT16 ou FAT32 selon la taille) ou NTFS ; pour une disquette, sa capacité ; nom de volume ; <b>Formatage rapide</b> (sans effacer la surface) et <b>Vérifier la surface</b> (relecture de tous les secteurs).</li>
	<li><b>Aperçu du disque cible</b> : le disque entier en une barre, ses partitions à l'échelle et en couleur selon leur système de fichiers, l'espace libre en blanc ; la cible est encadrée et désignée par une flèche. Dessous : le disque, la position de la cible en secteurs, son contenu actuel et ce qu'elle deviendra (« HPFS -> HPFS », « libre -> FAT »...).</li>
	<li><b>Traitement</b> : les étapes qui seront faites pour cette cible et ces options (création de la partition, démontage, effacement, vérification de la surface, écriture du système de fichiers, type de partition dans le MBR, montage ; les étapes sautées sont grisées), cochées au fur et à mesure ; la <b>carte de la surface</b> (cases effacées, vérifiées, structures écrites, défectueuses) ; la barre de progression, l'étape en cours, la quantité traitée et le débit. Une confirmation résume ce qui sera fait, un bilan donne l'unité montée, le système de fichiers et l'espace disponible.</li>
	<li><b>Pas de souris figée</b> : le travail se fait dans un fil séparé (<code>DosCreateThread</code>) ; les structures sont écrites par le même moteur que la commande FORMAT, par blocs de 64 secteurs au plus (une piste au plus sur une disquette), et le fil cède le processeur toutes les 20 ms ; la fenêtre lit l'état du fil à la minuterie (150 ms) et ne redessine que ce qui a changé. Aucun appel au noyau ne dure plus de quelques millisecondes : la souris, les fenêtres et le bureau restent fluides pendant tout le formatage. <b>Arrêter</b> interrompt le travail après le bloc en cours (le volume est alors incomplet).</li>
	<li><b>Essais</b> (QEMU) : partition HPFS de 60 Mo avec vérification de la surface ; partition FAT32 de 63 Mo sans formatage rapide (effacement, vérification), puis arrêt en cours de route ; espace libre de 3 Mo (partition FAT16 créée et montée sur G:) ; disquette de 1,44 Mo (FAT12) ; NTFS sur D: ; partition de type 0Ch non montée formatée en HPFS ; disque entier sans table de partitions (nouveau MBR, FAT32) ; disque virtuel (FAT32 par son pilote).</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : Formatage de l'unité D: (HPFS) pendant la vérification de la surface : aperçu du disque, étapes cochées et carte de la surface" src="IMAGE/FORMATER.png" />
<img width="640" height="480" alt="OS2-Zero : Formatage complet de l'unité E: (FAT32) pendant l'effacement de la surface" src="IMAGE/FORMATER_E.png" />
<img width="640" height="480" alt="OS2-Zero : Formatage de l'espace libre d'un disque : une partition principale de 3072 Ko sera créée puis formatée" src="IMAGE/FORMATER_LIBRE.png" />
<img width="640" height="480" alt="OS2-Zero : Formatage d'une disquette de 1,44 Mo : confirmation" src="IMAGE/FORMATER_A.png" />

<h3>Système OS2-Zero : Copie de disque (COPYDISK.PAS)</h3>

<b>Copie de disque</b> (dossier <b>Système OS2-Zero</b> du bureau, <code>C:\COPYDISK.EXE</code>) est l'équivalent de la boîte « Copy Disk » de Warp : un lecteur source, un lecteur cible et un message (« Insérez la disquette source dans le lecteur A: »), avec les boutons Copier, Annuler et Aide. Elle copie secteur par secteur :

<ul>
	<li><b>Sources et cibles</b> : la disquette A: (format détecté parmi ceux que le lecteur accepte, de 360 Ko à 2,88 Mo), les partitions principales des disques durs et des clés USB (montées ou non), et un <b>fichier image</b> (.IMG, nom dans la zone « Fichier image »). Disquette vers disquette avec un seul lecteur : la source est lue en mémoire, puis le programme demande la disquette cible (bouton <b>Continuer</b>) ; une piste qui ne s'écrit pas est formatée puis écrite de nouveau. Disquette ou partition vers une image, image vers une disquette ou une partition, partition vers partition (la cible doit être au moins aussi grande).</li>
	<li><b>Vérifier la copie</b> (menu Options ou case à cocher) : relecture de toute la cible et comparaison avec la source. Les secteurs illisibles de la source sont copiés à zéro et comptés.</li>
	<li><b>Après la copie</b> : une disquette est relue par le noyau ; une partition cible reçoit le type du système de fichiers copié dans le MBR (07h HPFS et NTFS, 0Ch FAT32, 06h/04h FAT16, 01h FAT12) et est remontée (<code>KrnDiskCtl</code> 21), sur sa lettre ou sur une nouvelle. La copie refuse une même unité comme source et cible (sauf la disquette), l'unité du système, une cible trop petite et une image de partition de 2 Go ou plus.</li>
	<li>Comme Formatage, le travail se fait dans un fil séparé par blocs de 64 secteurs (une piste pour une disquette), en cédant le processeur toutes les 20 ms : la souris et le bureau ne figent pas. Étapes cochées, carte (lu, écrit, vérifié, illisible), barre de progression et bilan. Ligne de commande : <code>COPYDISK source: [cible:]</code>.</li>
	<li><b>Essais</b> (QEMU) : disquette vers disquette avec un seul lecteur (changement de disquette par le moniteur de QEMU) ; disquette vers <code>D:\DISQUE.IMG</code> avec vérification ; image vers une partition sans lettre (montée ensuite sur G:, FAT12) ; partition G: vers la partition E: d'un autre disque avec vérification ; refus de G: vers G:. Sous Linux, les images et les partitions obtenues sont identiques octet pour octet à la source (<code>cmp</code>).</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : Copie de disque A: vers A: : la source est lue en mémoire, le programme attend la disquette cible" src="IMAGE/COPYDISK.png" />
<img width="640" height="480" alt="OS2-Zero : Copie de disque d'une disquette vers le fichier image D:\DISQUE.IMG, vérification réussie" src="IMAGE/COPYDISK_IMG.png" />
<img width="640" height="480" alt="OS2-Zero : Copie de disque de l'unité G: vers l'unité E:, unité montée et vérification réussie" src="IMAGE/COPYDISK_FIN.png" />

<h3>Menus contextuels des lecteurs : Analyser/Réparer, Formater, Copier le disque</h3>

Comme dans le dossier Drives de Warp (« Check disk... », « Format disk... », « Copy disk... »), le menu contextuel d'un lecteur a trois nouvelles commandes, dans le dossier <b>Lecteurs</b> du bureau et dans l'<b>Explorateur OS2-Zero</b> (arbre des dossiers et Poste de travail) :

<ul>
	<li><b>Analyser/Réparer le disque...</b> lance ScanDisk sur ce lecteur (<code>SCANDISK X:</code>) ;</li>
	<li><b>Formater le disque...</b> lance Formatage avec ce lecteur comme cible par défaut (<code>FORMATER X:</code>) ;</li>
	<li><b>Copier le disque...</b> lance Copie de disque avec ce lecteur comme source (<code>COPYDISK X:</code>).</li>
</ul>

Elles ne sont pas proposées pour le CD-ROM ni pour une unité réseau ou un dossier partagé ; une commande dont le programme n'est pas installé est grisée. Le dossier Lecteurs montre aussi le lecteur de disquettes (<b>Lecteur A</b>, icône de disquette 3½ pouces) quand il existe. Les messages de l'Explorateur sont traduits dans ses cinq langues.

<img width="640" height="480" alt="OS2-Zero : menu contextuel du lecteur D dans le dossier Lecteurs : Analyser/Réparer, Formater et Copier le disque" src="IMAGE/LECTEURS_MENU.png" />
<img width="640" height="480" alt="OS2-Zero : menu contextuel de l'unité E: dans l'arbre de l'Explorateur OS2-Zero" src="IMAGE/EXPLORATEUR_MENU_DISQUE.png" />

<h3>Commande FDISK : partitions des disques durs (FDISK.PAS)</h3>

La commande <b>FDISK</b> est importée du dépôt <b>MSDOS-0</b> (FDISK.PAS, Turbo Pascal et Free Pascal) : même menu en mode texte (« Options de FDISK » : création, activation, suppression, affichage des partitions, choix du disque, création d'un fichier image) et mêmes commandes non interactives. Syntaxe :

<pre>
FDISK [/DISK:n] [fichier] [list | create [taille] [type] | delete n | activate n | init]
FDISK image fichier Mo
</pre>

<ul>
	<li><b>Accès au disque</b> : sous MS-DOS, FDISK lisait et écrivait le disque par l'INT 13h du BIOS (fonctions 02h, 03h et 08h, adressage CHS limité à 1024 cylindres). Sous OS2-Zero, il passe par <code>KrnDiskCtl</code> du noyau : 0 (nombre de disques : IDE, SATA/AHCI, disques du BIOS), 1 (taille et modèle), 2 et 3 (lecture et écriture en LBA, sans limite de cylindres), 4 (lettre d'une partition), 6, 7 et 8 (démonter, monter, vider les tampons). La taille du disque est celle lue par le noyau (IDENTIFY) et non plus une estimation sur 1024 cylindres ; les champs CHS de la table sont calculés avec 255 têtes et 63 secteurs par piste.</li>
	<li><b>Sécurité</b> : avant d'écrire la table, une partition montée dont l'entrée change (début, taille ou type) est vidée puis démontée ; la partition du système (unité C:) ne peut ni être supprimée ni changer. Après l'écriture, une partition reconnue par un pilote IFS (HPFS, FAT32, NTFS) reçoit une lettre ; une partition nouvelle se prépare avec FORMAT ou l'application Formatage. La liste des partitions montre la lettre que le noyau a donnée à chaque partition.</li>
	<li><b>/DISK:n</b> (nouveau) choisit le disque dur (1 = premier disque) ; les fichiers images RAW, VHD (fixe ou dynamique) et VMDK de MSDOS-0 sont toujours acceptés.</li>
	<li><b>Essais</b> (QEMU, disque vierge de 120 Mo en second disque) : création d'une partition HPFS de 50 Mo et d'une FAT32 avec le reste, activation, affichage, suppression ; refus de supprimer la partition du système ; image de 20 Mo créée sur C:, partitionnée et activée. Le MBR écrit a été relu sous Linux (type 07h actif, LBA 63, 102 400 secteurs, signature 55AAh).</li>
</ul>

<img width="720" height="400" alt="OS2-Zero : menu Options de FDISK sur le disque dur 2" src="IMAGE/FDISK.png" />
<img width="720" height="400" alt="OS2-Zero : FDISK affiche la partition HPFS active du disque 2" src="IMAGE/FDISK_LISTE.png" />

<h3>CD-ROM après un démarrage du disque dur</h3>

Après une installation, OS2-Zero démarré du disque dur ne montrait plus le lecteur de CD-ROM sous VirtualBox. Aucun pilote ne manquait : le lecteur ATAPI (IDE ou SATA/AHCI) est piloté par le noyau lui-même. Trois défauts du noyau sont corrigés :

<ul>
	<li><b>UNIT ATTENTION</b> : VirtualBox rend « support peut-être changé » (6/28h) aux premières commandes qui suivent la mise sous tension ; au démarrage du CD-ROM, le BIOS les a déjà consommées, mais pas au démarrage du disque dur, et la lecture du descripteur de volume échouait. Le noyau envoie maintenant TEST UNIT READY et REQUEST SENSE (IDE et AHCI) : les UNIT ATTENTION sont consommées, un disque qui tourne encore (2/04h) est attendu jusqu'à 5 s, un lecteur vide (2/3Ah) est reconnu.</li>
	<li><b>Lecteur encore muet</b> : un lecteur ATAPI qui n'a reçu aucune commande peut rendre un état 0 ; il est maintenant reconnu à sa signature (14h/EBh).</li>
	<li><b>Lecteur vide au démarrage</b> : comme sous OS/2, le lecteur reçoit toujours sa lettre (D: après les partitions) et apparaît dans le dossier Lecteurs ; un disque inséré ou changé plus tard est lu au premier accès (vérification au plus toutes les 2 s).</li>
</ul>

Essais (QEMU, démarrage du disque dur) : CD présent (IDE) ; lecteur vide en IDE et en AHCI (q35), puis insertion de <code>OS2CD.ISO</code> par le moniteur (<code>DIR D:\CMD.EXE</code> le trouve), éjection, puis insertion de <code>OS2INST.ISO</code> (<code>INSTALL.EXE</code> trouvé).

<img width="640" height="480" alt="OS2-Zero démarré du disque dur : le dossier Lecteurs montre le lecteur de CD-ROM D:" src="IMAGE/LECTEURS_CDROM.png" />

<h3>Partitionnement des disques (FDISKPM.PAS)</h3>

Le dossier <b>Système OS2-Zero</b> contient l'objet <b>Partitionnement des disques</b> (FDISKPM.EXE), l'outil graphique de partitionnement d'OS2-Zero, dans l'esprit du FDISKPM d'OS/2 Warp mais écrit pour OS2-Zero. Il a l'allure de Warp 3 : menus Fichier, Disque, Partition, Options et Aide avec leurs mnémoniques, cadres gravés, boîtes de dialogue grises. La logique des partitions (premier emplacement libre de la table, partition active, nouveau MBR, conversion LBA vers CHS, noms des types) vient du FDISK de MSDOS-0.

<pre>FDISKPM [n] [/?]          n : disque dur choisi au démarrage (1 = premier)</pre>

<ul>
	<li><b>Disques durs</b> : la liste des disques IDE, SATA et des disques vus par le BIOS (clé USB), avec leur modèle, leur taille et leur bus.</li>
	<li><b>Barre du disque</b> : le disque entier à l'échelle. Chaque partition a la couleur de son type : bleu pour HPFS ou NTFS (07h), vert pour FAT32, cyan foncé pour FAT16, brun pour FAT12, gris foncé pour une partition étendue (avec ses partitions logiques dessinées à l'intérieur), rouge foncé pour un autre type. L'espace libre est hachuré. Un clic choisit une partition ; le bouton 2 ouvre le menu contextuel de ses actions.</li>
	<li><b>Table des partitions</b> : numéro de l'entrée (1 à 4, puis 5 et plus pour les partitions logiques), unité, état (Amorçable, Système), type, début, taille en Mo et nom du volume. Un double clic crée une partition (espace libre) ou ouvre ses propriétés ; Inser crée, Suppr supprime.</li>
	<li><b>Actions</b> : créer une partition primaire (alignée sur 1 Mo, champs CHS calculés pour 255 têtes et 63 secteurs, 32 premiers secteurs mis à zéro), supprimer, rendre amorçable, changer le type, monter ou démonter une unité, formater (lance l'application Formatage), initialiser la table (nouveau MBR avec le code d'amorce d'OS2-Zero).</li>
	<li><b>Options</b> : par défaut, chaque changement est confirmé puis écrit aussitôt. Sinon, les changements s'accumulent en mémoire (la table porte une étoile) et <b>Enregistrer les modifications</b> les écrit en une fois.</li>
	<li><b>Sécurité</b> : seules les 4 entrées principales du MBR changent ; les partitions logiques d'une partition étendue sont affichées et peuvent être montées, mais pas modifiées. Comme pour FDISK, la partition du système en service ne peut pas être supprimée.</li>
	<li><b>Noyau</b> : FDISKPM passe par <code>KrnDiskCtl</code> (DOSCALLS.DLL) : nombre et description des disques, lecture et écriture des secteurs, lettre d'une partition, démontage, montage et vidage des tampons.</li>
</ul>

Essais dans QEMU (disque de 200 Mo en second disque, avec une partition FAT32, une partition étendue avec deux partitions logiques et une partition HPFS) :

<img width="640" height="480" alt="OS2-Zero : Partitionnement des disques, barre du disque 2 et table des partitions" src="IMAGE/FDISKPM.png" />
<img width="640" height="480" alt="OS2-Zero : menu Partition de Partitionnement des disques" src="IMAGE/FDISKPM_MENU.png" />
<img width="640" height="480" alt="OS2-Zero : boîte Créer une partition dans l'espace libre" src="IMAGE/FDISKPM_CREER.png" />
<img width="640" height="480" alt="OS2-Zero : menu contextuel d'une partition (bouton 2 sur la barre du disque)" src="IMAGE/FDISKPM_CONTEXTE.png" />
<img width="640" height="480" alt="OS2-Zero : boîte Monter une partition et attribuer une lettre" src="IMAGE/FDISKPM_MONTER.png" />
<img width="640" height="480" alt="OS2-Zero : boîte Changer le type de la partition" src="IMAGE/FDISKPM_TYPE.png" />

<h3>Test de charge (APPS/PMETER.PAS)</h3>

Le dossier <b>Developer Kit</b> contient l'objet <b>Test de charge</b> (PMETER.EXE) : le portage sur Presentation Manager de <b>PMETER</b> (version 2.00) du dépôt <b>DEV-COOLS</b>, un outil de tests de charge et de mesure des performances dans l'esprit d'Apache JMeter. Le moteur est repris tel quel ; Winsock, WinInet, la libc, OpenSSL et l'unité Graph de l'original sont remplacés par les services d'OS2-Zero (TCPIP32.DLL, TLS32.DLL, DOSCALLS, PMWIN et PMGPI).

<ul>
	<li><b>Plan de test</b> (fichier .PMT en texte, ou .JMX d'Apache JMeter) : groupes d'unités (utilisateurs virtuels) ; échantillonneurs HTTP et HTTPS, TCP, DNS, fichier, programme, pause ; contrôleurs (transaction, boucle, Si, Tant que, une seule fois, simple) ; en-têtes, témoins, valeurs HTTP par défaut, variables, source CSV ; minuteries, assertions et extracteurs ; variables et fonctions écrites <code>${...}</code>.</li>
	<li><b>Résultats</b> : rapport de synthèse, rapport agrégé (médiane, centiles 90, 95 et 99), arbre de résultats (onglets Résultat, Requête et Réponse), six graphiques, fichier JTL (CSV de JMeter), rapport CSV, tableau de bord HTML avec APDEX.</li>
	<li><b>Fenêtre</b> (640 × 480, 16 couleurs) : l'arbre du plan à gauche, les propriétés de l'élément choisi à droite (champs, cases à cocher, listes de PM), la vue du récepteur en bas du panneau ; menus Fichier, Édition, Exécuter, Options et Aide ; menu contextuel de l'arbre.</li>
	<li><b>Le bureau reste libre</b> : le test tourne dans un fil créé par <code>DosCreateThread</code> ; le moteur (boucle d'événements sur le <code>select</code> de TCPIP32) cède le processeur au moins toutes les 20 ms, et la fenêtre relit son état toutes les 250 ms. Échap arrête le test.</li>
	<li><b>Limites d'OS2-Zero</b> : 48 unités au plus (TCPIP32 a 96 sockets pour tout le système) ; TLS32 ne gère qu'une connexion à la fois, de façon bloquante : les requêtes HTTPS passent l'une après l'autre, sans connexion persistante.</li>
	<li><code>PMETER /TEST plan.pmt</code> exécute un plan sans fenêtre et recopie le journal et le résumé sur COM1.</li>
</ul>

Essai dans QEMU : un plan de 8 unités virtuelles (transaction de trois pages, une page absente pour vérifier les assertions) contre un serveur HTTP de l'hôte.

<img width="640" height="480" alt="OS2-Zero : Test de charge, plan de test en arbre et propriétés" src="IMAGE/PMETER.png" />
<img width="640" height="480" alt="OS2-Zero : Test de charge en cours, rapport agrégé" src="IMAGE/PMETER_ESSAI.png" />
<img width="640" height="480" alt="OS2-Zero : Test de charge, rapport de synthèse" src="IMAGE/PMETER_SYNTHESE.png" />
<img width="640" height="480" alt="OS2-Zero : Test de charge, graphique des temps de réponse" src="IMAGE/PMETER_GRAPHIQUE.png" />

<h3>Commandes d'OS/2 : APPEND, CACHE, CALL, CODEPAGE, DETACH, DPATH, DUMPPROCESS, ENDLOCAL, EXIT_VDM, EXTPROC</h3>

Ces commandes d'OS/2 Warp sont maintenant dans OS2-Zero, inspirées de MSDOS-0 et adaptées au noyau d'OS2-Zero. Les commandes internes sont dans CMD.EXE (et, pour EXIT_VDM, dans l'interpréteur des sessions DOS du noyau) ; APPEND et CACHE sont des programmes.

<table>
	<tr><th>Commande</th><th>Type</th><th>Ce qu'elle fait dans OS2-Zero</th></tr>
	<tr><td><b>APPEND</b></td><td>externe</td><td><code>APPEND [[lecteur:]chemin[;...]] [/X[:ON|:OFF]] [/PATH:ON|/PATH:OFF] [/E]</code> ; <code>APPEND ;</code> vide la liste. La liste est gardée par le noyau pour toutes les sessions DOS (<code>KrnTaskCtl</code> 90 et 91) ; l'INT 21h des sessions DOS l'utilise pour ouvrir un fichier (3Dh) et, avec /X, pour exécuter (4Bh) et chercher (4Eh). /E garde aussi la liste dans la variable APPEND. La commande existe aussi dans l'interpréteur des sessions DOS.</td></tr>
	<tr><td><b>CACHE</b></td><td>externe</td><td><code>CACHE [/LAZY:ON|OFF] [/MAXAGE:ms] [/DISKIDLE:ms] [/BUFFERIDLE:ms]</code> : règle l'antémémoire de HPFS.IFS par <code>DosFSCtl</code>. Avec l'écriture différée, les secteurs écrits restent dans l'antémémoire ; un démon (CACHE lancé en processus détaché) les écrit quand ils atteignent MAXAGE, quand le disque est inactif depuis DISKIDLE ou quand le tampon est inactif depuis BUFFERIDLE (500 ms par défaut). <code>CACHE /LAZY:OFF</code> écrit tout de suite les tampons en attente.</td></tr>
	<tr><td><b>CALL</b></td><td>interne</td><td>Appelle un fichier de commandes (.CMD ou .BAT) depuis un autre et revient au suivant ; %0 à %9, SHIFT et les variables %NOM% sont remplacés. Sans CALL, le second fichier remplace le premier, comme sous OS/2.</td></tr>
	<tr><td><b>CODEPAGE</b></td><td>interne</td><td><code>CODEPAGE [=] xxx[,yyy]</code> fixe ou affiche les pages de codes préparées (437, 850, 852, 860, 861, 862, 863, 864, 865, 936, 942, 944, 948), comme <code>CODEPAGE=</code> de CONFIG.SYS, que le noyau lit maintenant ; <b>CHCP</b> passe de l'une à l'autre (<code>DosSetProcessCp</code>) et refuse une page non préparée (SYS1023).</td></tr>
	<tr><td><b>DETACH</b></td><td>interne</td><td>Lance un programme détaché (<code>DosExecPgm</code>, en arrière-plan, sans fenêtre) et affiche son identificateur de processus ; l'invite revient tout de suite.</td></tr>
	<tr><td><b>DPATH</b></td><td>interne</td><td>Fixe ou affiche le chemin de recherche des fichiers de données des programmes OS/2 (variable DPATH) ; <code>DPATH ;</code> l'efface.</td></tr>
	<tr><td><b>DUMPPROCESS</b></td><td>interne</td><td><code>DUMPPROCESS [=] unité</code> (ou <code>OFF</code>), aussi en ligne <code>DUMPPROCESS=</code> de CONFIG.SYS : un programme arrêté par une exception (SYS3175) est décrit dans <code>unité:\PDUMP.nnn</code> (registres, code, pile, modules).</td></tr>
	<tr><td><b>SETLOCAL / ENDLOCAL</b></td><td>interne</td><td>SETLOCAL garde l'environnement et le répertoire courant ; ENDLOCAL les rétablit (variables changées, variables créées retirées, répertoire). À la fin d'un fichier de commandes, les SETLOCAL encore ouverts sont fermés.</td></tr>
	<tr><td><b>EXIT_VDM</b></td><td>interne (session DOS)</td><td>Ferme toute la session DOS, même depuis un COMMAND.COM imbriqué, alors qu'EXIT ne quitte que l'interpréteur courant. L'interpréteur interne des sessions DOS accepte maintenant <code>COMMAND</code> pour ouvrir un niveau de plus.</td></tr>
	<tr><td><b>EXTPROC</b></td><td>première ligne d'un fichier de commandes</td><td><code>EXTPROC programme [paramètres]</code> : CMD.EXE passe le fichier de commandes à un autre interpréteur (le nom du fichier et ses paramètres suivent ceux d'EXTPROC).</td></tr>
</table>

Deux corrections ont accompagné ces commandes : le runtime d'OS2PC (<code>EnvStr</code>) renvoyait un pointeur dans le bloc d'environnement, et SET montait des restes de la chaîne précédente ; il copie maintenant l'entrée dans un tampon terminé par un zéro. SET n'affiche plus la première variable deux fois.

Essais dans QEMU (démarrage du disque dur, console série COM1). SETLOCAL et ENDLOCAL dans un fichier de commandes, puis APPEND avec un programme MS-DOS 16 bits (APPT.EXE, compilé par <code>OS2PC -CD</code>, ouvre le fichier nommé et en écrit le contenu dans C:\APPT.OUT) :

<pre>
[C:\]SET ZZ=bonjour
[C:\]L
dans L : ZZ=change NOUV=1
apres : ZZ=bonjour NOUV=

[C:\]APPEND C:\DATA /X:ON /E
[C:\]APPEND
APPEND=C:\DATA
  /X:ON  /PATH:ON
[C:\]APPT X.TXT
Lancement de C:\APPT.EXE (session DOS 2)
DOS : C:\APPT.EXE termine (code 0)
[C:\]TYPE C:\APPT.OUT
APPT : X.TXT -> contenu du fichier X

[C:\]APPEND ;
[C:\]APPT X.TXT
[C:\]TYPE C:\APPT.OUT
APPT : X.TXT introuvable
</pre>

CACHE avec l'écriture différée, deux écritures dans un fichier, puis l'arrêt de l'écriture différée et CHKDSK (aucune erreur) :

<pre>
[C:\]CACHE /LAZY:ON /MAXAGE:3000 /BUFFERIDLE:800
Démon d'écriture différée lancé (processus 15).
...
[C:\]ECHO ligne 1> C:\T1.TXT
[C:\]ECHO ligne 2>> C:\T1.TXT
[C:\]CACHE
Antémémoire HPFS (unité C:)
  Ecriture différée (LAZY)    : ACTIVE
  Age maximal (MAXAGE)        : 3000 ms
  Disque inactif (DISKIDLE)   : 1000 ms
  Tampon inactif (BUFFERIDLE) : 800 ms
  Taille de l'antémémoire    : 64 secteurs (32 Ko)
  Lectures trouvées          : 2506 sur 2557 (98 %)
  Secteurs à écrire          : 0
  Ecritures différées         : 10
  Démon d'écriture           : processus 15
[C:\]CACHE /LAZY:OFF
[C:\]CHKDSK C:
...
CHKDSK n'a trouvé aucune erreur sur le disque.
</pre>

Dans une session DOS, deux COMMAND imbriqués, EXIT revient au niveau 2, puis EXIT_VDM ferme toute la session (« C:\COMMAND.COM termine (code 0) », « fin de la machine virtuelle » dans le journal du noyau) :

<img width="720" height="400" alt="OS2-Zero : session DOS avec COMMAND imbriqués avant EXIT_VDM" src="IMAGE/EXITVDM.png" />

<h3>Commandes BACKUP, RESTORE et CREATEDD</h3>

Les commandes <b>BACKUP</b> et <b>RESTORE</b> sauvegardent et restaurent des fichiers au format de DOS 3.3 et d'OS/2 : chaque disquette (ou le répertoire <code>\BACKUP</code> d'une unité de disque dur) reçoit <b>BACKUP.nnn</b>, le contenu des fichiers mis bout à bout, et <b>CONTROL.nnn</b>, leur description. Le format est décrit octet par octet dans l'en-tête de BACKUP.PAS : en-tête de 139 octets, bloc de 70 octets par répertoire, entrée de 34 octets par fichier.

<pre>
BACKUP [[unité:]chemin]nomfic [unitécible:] [/S] [/M] [/A] [/D:jj-mm-aa] [/T:hh:mm:ss] [/F:taille] [/L[:nomfich]]
RESTORE unitésource: [unitécible:][chemin]nomfic [/S] [/P] [/M] [/N] [/B:jj-mm-aa] [/A:jj-mm-aa] [/E:hh:mm:ss] [/L:hh:mm:ss]
CREATEDD A:
</pre>

<ul>
	<li><b>Disquettes</b> : BACKUP écrit lui-même le FAT12 de la disquette A: en secteurs bruts (<code>KrnDiskCtl</code> 20). Il formate une disquette vierge (ou toujours avec <code>/F:360|720|1200|1440|2880</code>), écrit l'étiquette « BACKUP  nnn », coupe un fichier trop gros pour la place qui reste et demande la disquette suivante. <code>/A</code> ajoute à la dernière disquette d'un jeu.</li>
	<li><b>Disque dur</b> : les fichiers vont dans <code>X:\BACKUP\</code> ; la place nécessaire est vérifiée avant d'effacer une ancienne sauvegarde (SYS0112 sinon).</li>
	<li><b>Sélection</b> : <code>/S</code> sous-répertoires, <code>/M</code> fichiers modifiés (bit archive, effacé ensuite), <code>/D:</code> et <code>/T:</code> date et heure ; <code>/L</code> tient un journal (numéro de disquette et chemin de chaque fichier). Les noms longs de HPFS, qui n'existent pas dans le format, sont signalés et ignorés.</li>
	<li><b>RESTORE</b> remet les fichiers à leur chemin d'origine sur l'unité cible, avec leur date, leur heure et leurs attributs ; il demande les disquettes dans l'ordre et refuse la mauvaise ; <code>/P</code> demande avant de remplacer un fichier en lecture seule ou plus récent, <code>/M</code> et <code>/N</code> ne remettent que les fichiers modifiés ou effacés, ou absents. L'option /F de RESTORE d'OS/2 n'est pas gérée (SYS0087).</li>
	<li><b>CREATEDD</b> prépare une disquette de vidage : étiquette « DUMP DISK 1 » et fichier <b>DUMPDATA.001</b> qui occupe tout l'espace libre en amas consécutifs, avec un en-tête signé 'OS2ZDUMP' (date, premier secteur, nombre de secteurs, géométrie, somme de contrôle). Le noyau n'écrit pas encore de vidage sur cette disquette : il lui faudrait un déclencheur (TRAP ou Ctrl+Alt+Verr Num deux fois) et un pilote de disquette sans interruptions ; c'est décrit dans l'en-tête de CREATEDD.PAS. Le vidage d'un processus arrêté par une exception se fait en attendant par DUMPPROCESS (fichier PDUMP.nnn).</li>
	<li>Le lecteur B: n'est pas géré (le noyau n'a qu'un lecteur de disquettes).</li>
</ul>

Essais dans QEMU (console COM1, disquettes changées par le moniteur) : sauvegarde de six fichiers (dont un de 2,8 Mo et un de 300 Ko) sur trois disquettes de 1,44 Mo, relues sous Linux (<code>fsck.fat</code> sans erreur ; les fichiers recollés depuis CONTROL et BACKUP sont identiques aux originaux), puis restauration sur une autre unité, comparée par COMP. Sauvegarde sur le disque virtuel E:, RESTORE /N, /P et /M, /A sur disquette, /F:720, disquette protégée en écriture (SYS0019), CREATEDD sur disquette vierge et formatée.

<pre>
[C:\]BACKUP C:\BKT\*.* A: /S /L
...
*** Sauvegarde sur la disquette n° 3 ***
\BKT\SUB\MID.DAT
\BKT\SUB\DEEP\DEEP.TXT
6 fichier(s) sauvegardé(s) sur 3 disquette(s).
Journal : C:\BACKUP.LOG
[C:\]DIR A:
BACKUP.003            261302 2026-12-07 20:34
CONTROL.003              347 2026-12-07 20:34
[C:\]TYPE C:\BACKUP.LOG
07-12-2026  20:34:24
001  \BKT\LETTRE.TXT
001  \BKT\RO.TXT
001  \BKT\VIDE.TXT
001  \BKT\SUB\BIG.BIN
002  \BKT\SUB\MID.DAT
003  \BKT\SUB\DEEP\DEEP.TXT

[C:\]RESTORE A: E:\BKT\*.* /S
...
*** Disquette n° 3 ***
\BKT\SUB\DEEP\DEEP.TXT
6 fichier(s) restauré(s).
[C:\]DIR E:\BKT\SUB
BIG.BIN              2864640 2026-12-07 20:22
DEEP         &lt;DIR&gt;           2026-12-07 20:35
MID.DAT               300001 2026-12-07 20:22
</pre>

<h3>Commandes FOR, GOTO, IF, LIBPATH, LOADHIGH, KEYS, LABEL, JOIN, FSACCESS et KEYB</h3>

Ce lot complète les commandes d'OS/2 (d'après MSDOS-0 pour la syntaxe et les messages) :

<pre>
FOR %%variable IN (groupe) DO commande [param]       (dans un fichier .CMD)
FOR %variable IN (groupe) DO commande [param]        (à l'invite)
GOTO étiquette
IF [NOT] ERRORLEVEL nombre commande
IF [NOT] chaîne1==chaîne2 commande
IF [NOT] EXIST fichier commande
LIBPATH = unité:chemin;...
LOADHIGH [/L:région1[,taillemin1][;région2...] [/S]] [lecteur:][chemin]fichier [paramètres]
KEYS [ON | OFF | LIST]
LABEL [lecteur:][nom]
JOIN unitéACréer: unité:\répertoire  |  JOIN unité: /D
FSACCESS [!] lettreDOS  |  FSACCESS [!] lettreDOS - lettreDOS  |  FSACCESS lettreDOS = unitéOS2[:\répertoire]
KEYB [xx[,[yyy][,[lecteur:][chemin]fichier]]] [/E] [/ID:nnn]
</pre>

<ul>
	<li><b>FOR, GOTO, IF</b> (commandes internes de CMD.EXE) : le groupe de FOR accepte les jokers (<code>*.SYS</code> donne les fichiers trouvés) ; GOTO relit le fichier de commandes depuis le début et cherche <code>:étiquette</code> (8 caractères significatifs, SYS1739 si elle manque) ; IF ERRORLEVEL compare le code de retour du dernier programme (<code>DosExitCode</code>, 1 pour une commande inconnue).</li>
	<li><b>LIBPATH</b> (interne) : sans paramètre, affiche le chemin des DLL ; <code>LIBPATH = ...</code> le change dans le noyau (KrnTaskCtl 92/93), qui s'en sert pour charger les DLL. <b>LOADHIGH</b> (ou <b>LH</b>, interne de CMD.EXE et de COMMAND.COM) lance le programme ; /L et /S sont acceptés et ignorés, il n'y a pas de mémoire supérieure à gérer.</li>
	<li><b>KEYS</b> : l'éditeur de ligne du noyau garde les 16 dernières commandes (une ligne tapée deux fois de suite n'est gardée qu'une fois) ; <code>KEYS OFF</code> vide l'historique, <b>F3</b> redonne toujours la dernière ligne.</li>
	<li><b>LABEL</b> était un portage pour Windows (SetVolumeLabelA) : il est refait pour OS/2 avec DosQueryFSInfo et DosSetFSInfo (niveau 2), que DOSCALLS passe à FS_FSINFO du système de fichiers. <code>LABEL</code> seul affiche le nom et le numéro de série puis demande le nouveau nom ; Entrée sans nom propose de supprimer le nom actuel (O/N). VOL et DIR de CMD.EXE lisent maintenant le nom par DosQueryFSInfo (le nom d'un volume HPFS n'était pas trouvé).</li>
	<li><b>JOIN</b> : la lettre créée n'est pas une unité réelle ; chaque chemin complet est traduit par le noyau avant d'aller au système de fichiers (<code>X:\PACMAN</code> → <code>C:\JEUX\PACMAN</code>), mais le répertoire courant, l'invite et GetFullPathName gardent la lettre <code>X:</code>. L'unité compte dans les unités logiques et dure jusqu'au redémarrage.</li>
	<li><b>FSACCESS</b> : sous OS/2, il se tape dans une session DOS démarrée d'une image de disquette ; dans OS2-Zero, les sessions DOS sont servies par le DOS du noyau et la table vaut pour toutes. Une lettre cachée donne « Lecteur non valide » ; une lettre associée à un répertoire crée une unité virtuelle de la session (<code>FSACCESS F = C:\JEUX</code>).</li>
	<li><b>KEYB</b> : les 23 dispositions (rangée des chiffres, trois rangées de lettres, touche \ et touche 56h des claviers à 102 touches, en plans normal, Maj et Alt Gr) sont gardées en Unicode et converties dans la page de codes choisie ; les touches mortes (^ ` ~ ´ ¨ ¸ ˇ ˘ ˛ ˙ ˝ ˚) se combinent avec la lettre suivante (101 combinaisons). Le fichier KEYBOARD.SYS donné doit exister mais n'est pas lu : les tables sont dans KEYB.EXE. <code>KEYB US</code> rétablit le clavier américain du noyau, <code>KEYB</code> seul affiche la disposition, la page de codes et l'identificateur. KBDCALLS.DLL (donc Presentation Manager) prend le caractère traduit par le noyau quand une disposition est chargée.</li>
</ul>

Essais dans QEMU (console COM1 puis clavier par le moniteur) :

<pre>
[C:\]E X
Element A
Element B
CONFIG existe
RIEN absent
param X
SYS1739: Le système ne trouve pas l'étiquette indiquée - NULLE.
[C:\]FOR %F IN (C:\*.SYS) DO ECHO trouve %F
trouve C:\CONFIG.SYS
[C:\]LIBPATH = C:\;C:\OS2\DLL
[C:\]LIBPATH
LIBPATH=C:\;C:\OS2\DLL
[C:\]KEYS LIST
 12  E
 13  E X
 ...
[C:\]LABEL C: OS2ZERO
[C:\]VOL C:
Le volume de l'unite C est OS2ZERO
[C:\]JOIN X: C:\JEUX
L'unité X: est le répertoire C:\JEUX.
[C:\]X:
[X:\]DIR
...
TEST.TXT                   9 2026-12-07 21:32
[X:\]C:
[C:\]JOIN Y: C:\RIEN
SYS0003: Le répertoire C:\RIEN est introuvable.
[C:\]KEYB FR
Clavier FR, page de codes 850, identificateur 189.
[C:\]KEYB FR /ID:999
SYS1800: L'identificateur de clavier 999 n'est pas valide pour FR (189,120).
</pre>

Session DOS après <code>JOIN X: C:\JEUX</code>, <code>FSACCESS ! D</code>, <code>FSACCESS F = C:\JEUX</code> et <code>KEYB FR</code> : la ligne <code>echo</code> est tapée au clavier AZERTY (Alt Gr+à et Alt Gr+", accent circonflexe mort puis e, é, è, à) :

<img width="720" height="400" alt="OS2-Zero : session DOS avec FSACCESS, JOIN et le clavier FR" src="IMAGE/KEYBDOS.png" />

Le même clavier FR dans le Bloc-notes (Presentation Manager) :

<img width="640" height="480" alt="OS2-Zero : Bloc-notes avec le clavier FR (KEYB FR)" src="IMAGE/KEYBPM.png" />

<h3>Commandes MAKEINI, MAXWAIT, MEM, MEMMAN, MODE, PATCH, PICVIEW et PMREXX</h3>

Ce lot ajoute les commandes d'OS/2 suivantes (d'après MSDOS-0 pour MEM et MODE, d'après REXX.PAS du dépôt DEV-COOLS pour PMREXX) :

<pre>
MAKEINI fichier.INI fichier.RC  |  MAKEINI utilisateur.INI système.INI
MAXWAIT = x                                        (CONFIG.SYS, 1 à 255 secondes)
MEM [/CLASSIFY | /DEBUG | /FREE | /MODULE programme] [/PAGE]
MEMMAN = [SWAP | NOSWAP] [, MOVE | NOMOVE] [, COMMIT] [, PROTECT]   (CONFIG.SYS)
MODE [périphérique] [/STATUS]
MODE périphérique CODEPAGE PREPARE=((cp,cp) [unité:][chemin]fichier.DCP)
MODE périphérique CODEPAGE SELECT=cp  |  CODEPAGE REFRESH  |  CODEPAGE /STATUS
MODE COMm[:] b[,p[,d[,s[,r]]]]  |  MODE COMm BAUD=b PARITY=p DATA=d STOP=s RETRY=r
MODE CON RATE=r DELAY=d  |  MODE CON COLS=c LINES=n
MODE LPTn[:] c[,l[,r]]  |  MODE LPTn COLS=c LINES=l RETRY=r  |  MODE LPTn[:]=COMm[:]
MODE adaptateur[,décalage[,T]]  |  MODE [adaptateur][,n]
PATCH [unité:][chemin]nomfich.suf [/A]
PICVIEW fichier [/P] [/S]
PMREXX fichier arguments
</pre>

<ul>
	<li><b>MAXWAIT</b> (CONFIG.SYS) : une tâche prête qui n'a pas eu le processeur depuis MAXWAIT secondes (3 par défaut) passe devant les autres au tour suivant de l'ordonnanceur ; MEM affiche la valeur et le nombre de tâches relancées depuis le démarrage. Une valeur hors de 1 à 255 donne SYS1721 et garde la valeur par défaut.</li>
	<li><b>MEMMAN</b> (CONFIG.SYS) : la valeur est lue, vérifiée (SYS1721 si un mot est inconnu) et affichée par MEM, mais OS2-Zero n'a pas de fichier d'échange : toute la mémoire est physique, SWAP et MOVE ne changent pas la pagination.</li>
	<li><b>MEM</b> lit les tables du noyau (KrnTaskCtl 34, 35 et 100 à 104) : résumé de la mémoire physique, programmes avec leurs fils (<code>/C</code>), chaque bloc de la zone des processus avec son genre (programme, DosAllocMem, pile de fil, DLL, machine DOS) et son propriétaire (<code>/D</code>), zones libres (<code>/F</code>), un module (<code>/M</code>), pause à chaque écran (<code>/P</code>). Quand une session DOS est ouverte, ses blocs de mémoire (MCB) sont ajoutés. COMMAND.COM a la même commande en interne.</li>
	<li><b>MODE</b> : les ports série sont reprogrammés (diviseur, bits de données, parité, bits d'arrêt de l'UART) ; <code>RETRY</code> choisit ce que fait l'écriture quand le port est occupé (B, E, P, R, N). Une imprimante peut être redirigée vers un port série (<code>MODE LPT1=COM2</code>) : tout ce qui part vers LPT1 sort alors sur COM2 ; <code>MODE LPT1</code> annule la redirection. Les colonnes et les lignes par pouce d'une imprimante envoient les codes ESC/P correspondants. <code>MODE CON RATE= DELAY=</code> programme la cadence du clavier (commande F3h du contrôleur). Les pages de codes préparées (au plus deux, parmi 437, 850, 852, 860, 863, 865) sont celles qu'une session DOS peut choisir par INT 21h fonction 66h.</li>
	<li><b>MAKEINI</b> lit un fichier .RC (STRINGTABLE, REPLACEMODE et KEEPDATA, chaînes avec \n, \t et \xHH) et écrit un fichier INI au format binaire d'OS/2 ; un fichier existant est fusionné, un fichier endommagé est renommé en .BAK. INI.RC (valeurs du bureau) et INISYS.RC (spouleur) sont à la racine du CD. Il faut redémarrer pour que PMMERGE relise OS2.INI ou OS2SYS.INI.</li>
	<li><b>PATCH</b> : en mode interactif, il demande la position, montre les 16 octets en hexadécimal et en caractères, puis les nouvelles valeurs (<code>.</code> garde l'octet) ; rien n'est écrit avant la confirmation. Avec <code>/A</code>, toutes les vérifications <code>VER</code> d'un fichier passent avant le premier <code>CHA</code>.</li>
	<li><b>PICVIEW</b> (Visionneuse d'images, dossier Productivité) affiche les métafichiers .MET, les fichiers .PIF (convertis par PMPIC.DLL) et les travaux d'impression .SPL du spouleur, ajustés à la fenêtre ; <code>/P</code> imprime sans ouvrir de fenêtre, <code>/S</code> ne relit pas la position gardée dans OS2.INI.</li>
	<li><b>PMREXX</b> (dossier Developer Kit) exécute une procédure REXX (.CMD) dans un fil séparé : la sortie s'ajoute dans la fenêtre, les lignes demandées par PULL se tapent dans la zone Entrée, le menu Options met le programme en pause, l'arrête (SIGNAL ON HALT) ou le relance ; une commande pour CMD.EXE s'ouvre dans une fenêtre OS/2.</li>
</ul>

Essais par la console série (COM1), sur un disque dont CONFIG.SYS contient <code>MAXWAIT=2</code>, <code>MEMMAN=NOSWAP,MOVE,PROTECT</code> et une ligne fautive <code>MEMMAN=FOO</code> (refusée) :

<pre>
[C:\]MEM
Mémoire physique totale ...............    130 944 Ko
  noyau, DLL du système, VGA (0-16 Mo)      16 384 Ko
  zone des processus ..................    110 464 Ko
    utilisée (  17 blocs) .............      2 648 Ko
    libre ..............................    107 816 Ko
Tas du noyau ...........................      1 552 Ko
  utilisé ..............................        426 Ko
  dont processus .......................         42 Ko
Images des DLL ( 14) ...................      6 156 Ko

Processus : 4   Fils : 5   Handles : 9
MEMMAN = NOSWAP,MOVE,PROTECT
         (pas de fichier d'échange : toute la mémoire est physique)
MAXWAIT = 2 s  (0 tâche(s) relancée(s) depuis le démarrage)

[C:\]MEM /C
Programme        PID  Fils   Mémoire (octets)  Image (octets)
---------------  ----  ----  -----------------  --------------
PMSHELL.EXE         2     1          1 153 296         593 920
LAUNCHPD.EXE        3     1            454 864         184 320
CMD.EXE             4     1            544 768         282 624
MEM.EXE             5     1            405 504         143 360
Total : 2 558 432 octets pour 4 programme(s)

DLL              Base       Taille (octets)  Chemin
---------------  ---------  ---------------  ----------------------
HPFS.IFS         00E00000h          462 848  C:\HPFS.IFS
DOSCALLS.DLL     00C00000h          450 560  C:\DOSCALLS.DLL
PMWIN.DLL        00800000h        1 486 848  C:\PMWIN.DLL
...
[C:\]MODE COM2 9600,E,7,2
État de COM2 : (port 2F8h)
  BAUD = 9600   PARITY = E   DATA = 7   STOP = 2   RETRY = N
[C:\]MODE COM2 BAUD=2400 PARITY=O DATA=7 STOP=1 RETRY=B
État de COM2 : (port 2F8h)
  BAUD = 2400   PARITY = O   DATA = 7   STOP = 1   RETRY = B
[C:\]MODE LPT1=COM2
LPT1: redirigé vers COM2:
[C:\]MODE LPT2=COM3
MODE : Le port COM3 n'existe pas.
[C:\]COPY C:\PTEST.BIN LPT1                (le texte sort sur COM2)
1 fichier copie
[C:\]MODE CON CP PREP=((437,865))
Pages de codes préparées pour CON : 437, 865
[C:\]MODE CON CP SEL=865
Page de codes active pour CON : 865
[C:\]MODE CON CP SEL=850
MODE : La page de codes 850 n'est pas préparée (MODE CON CODEPAGE PREPARE=...) : pages préparées 437, 865.
[C:\]MODE CON RATE=20 DELAY=2
Clavier : RATE = 20   DELAY = 2 (500 ms)
[C:\]MAKEINI C:\ESSAI.INI C:\INI.RC
C:\ESSAI.INI créé d'après C:\INI.RC : 20 clé(s) ajoutée(s), 0 remplacée(s), 0 gardée(s).
[C:\]MAKEINI C:\ESSAI.INI C:\INISYS.RC
C:\ESSAI.INI : 20 clé(s) conservée(s).
C:\ESSAI.INI mis à jour d'après C:\INISYS.RC : 7 clé(s) ajoutée(s), 0 remplacée(s), 0 gardée(s).
[C:\]MAKEINI C:\MAUVAIS.INI C:\INI.RC
C:\MAUVAIS.INI est endommagé : renommé en C:\MAUVAIS.BAK.
C:\MAUVAIS.INI créé d'après C:\INI.RC : 20 clé(s) ajoutée(s), 0 remplacée(s), 0 gardée(s).
[C:\]MAKEINI C:\U.INI C:\S.INI
C:\U.INI créé d'après INI.RC : 20 clé(s) ajoutée(s), 0 remplacée(s), 0 gardée(s).
C:\S.INI créé d'après INISYS.RC : 7 clé(s) ajoutée(s), 0 remplacée(s), 0 gardée(s).
[C:\]PATCH C:\PTEST.PAT /A                 (FILE, VER 0 41 42 43, CHA 0 58 59 5A, CHA 1A 2D)
Correction de C:\PTEST.BIN...
C:\PTEST.BIN : 3 octet(s) vérifié(s), 4 octet(s) changé(s).
[C:\]TYPE C:\PTEST.BIN
XYZDEFGHIJKLMNOPQRSTUVWXYZ-12345
[C:\]PATCH C:\PTEST.PAT /A
Correction de C:\PTEST.BIN...
PATCH : C:\PTEST.BIN : la vérification a échoué à la position 00000000h (58 au lieu de 41).
        Le fichier n'est pas modifié (autre version, ou correctif déjà appliqué).
[C:\]IF ERRORLEVEL 2 ECHO NIVEAU 2
NIVEAU 2
</pre>

MEM, commande interne de COMMAND.COM, dans une session DOS :

<img width="720" height="400" alt="OS2-Zero : MEM /C dans une session DOS" src="IMAGE/MEMDOS.png" />

La Visionneuse d'images (PICVIEW) avec l'exemple MAISON.PIF, et l'objet du dossier Productivité :

<img width="640" height="480" alt="OS2-Zero : PICVIEW, Visionneuse d'images" src="IMAGE/PICVIEW1.png" />

<img width="640" height="480" alt="OS2-Zero : dossier Productivité avec la Visionneuse d'images" src="IMAGE/PICVIEW2.png" />

<code>PICVIEW C:\PICVIEW\GRAPHE.PIF /P</code> imprime sans ouvrir de fenêtre : 38 883 octets d'ESC/P en mode graphique sont sortis sur le port parallèle (relevé dans un fichier par QEMU, image décodée conforme au graphique).

PMREXX avec l'exemple CALCUL.CMD (procédures récursives, puis PULL : <code>12 * 4</code>, <code>100 / 8</code> et <code>FIN</code> tapés dans la zone Entrée), et l'objet du dossier Developer Kit :

<img width="640" height="480" alt="OS2-Zero : PMREXX exécutant CALCUL.CMD" src="IMAGE/PMREXX1.png" />

<img width="640" height="480" alt="OS2-Zero : dossier Developer Kit avec PMREXX" src="IMAGE/PMREXX2.png" />

<h3>Commandes PROMPT, QBASIC, SETVER, SHARE, SUBST, THREADS, TIMESLICE, TRACE, TRACEBUF, TRACEFMT, TRAPDUMP, UNDELETE, UNPACK, VIEW, VMDISK et XDFCOPY</h3>

Ce lot ajoute les commandes d'OS/2 suivantes (SUBST, SETVER, SHARE et UNDELETE d'après MSDOS-0) :

<pre>
PROMPT [texte]                       ($$ $B $D $E $G $H $L $N $P $Q $T $V $_)
QBASIC [/B] [/EDITOR] [/G] [/H] [/MBF] [/NOHI] [[/RUN][unité:][chemin]fichier]
SETVER [unité:chemin]  |  SETVER [unité:chemin] fichier n.nn  |  SETVER fichier /DELETE [/QUIET]
SHARE [/F:espace] [/L:verrous]
SUBST [unité1: [unité2:]chemin]  |  SUBST unité1: /D
THREADS=x                                          (CONFIG.SYS, 128 au plus)
TIMESLICE=x[,y]                                    (CONFIG.SYS, x ≥ 32, y ≤ 65536)
TRACE OFF | ON [codes] [/P:pid] [/S] [/R] [/C]     (commande, et TRACE=ON dans CONFIG.SYS)
TRACEBUF=x                                         (CONFIG.SYS, en tranches de 4 Ko)
TRACEFMT [/F:fichier]
TRAPDUMP=[ON[,X:] | OFF | R0[,X:] | HF,X: | EF,X: | LS,X:]   (CONFIG.SYS)
UNDELETE [[unité:]chemin]nomfich [/L] [/S] [/A] [/F]
UNPACK [unité:[chemin]]nomfich [unité:[chemin]] [/V] [/F] [/N:nomfich]  |  UNPACK nomfich /SHOW
VIEW /sujet  |  VIEW [unité:chemin]nomfich [sujet]
VMDISK unité_source [unité_cible][chemin]nomfich  |  VMDISK unité_source unité_cible chemin nomfich
XDFCOPY unité_source fichier_image unité_cible     (ou les deux premiers, ou les deux derniers)
</pre>

<ul>
	<li><b>PROMPT</b> est une commande interne de CMD.EXE : elle change la variable PROMPT ; tous les codes $ d'OS/2 sont reconnus, et <code>PROMPT</code> seul revient à l'invite <code>[$P]</code>.</li>
	<li><b>SHARE</b> active dans le noyau un second contrôle du partage, commun à tous les systèmes de fichiers et aux sessions DOS : modes de partage d'OS/2 (refus : erreur 32), espace des noms des fichiers ouverts (<code>/F</code>) et nombre de régions verrouillées (<code>/L</code>). Les verrous de plages (DosSetFileLocks, erreur 33) marchent toujours ; HPFS.IFS applique déjà lui-même les modes de partage, comme le vrai OS/2.</li>
	<li><b>SUBST</b> range ses unités dans la même table du noyau que JOIN : tout chemin complet est traduit avant d'aller au système de fichiers, pour les programmes OS/2 comme pour les sessions DOS.</li>
	<li><b>QBASIC</b> (dossier Developer Kit) ouvre l'environnement QBasic : un éditeur plein écran (lignes sans numéros, étiquettes, F1 aide sur le mot, F2 liste des SUB, F5 exécuter, F8 pas à pas, F9 point d'arrêt) et l'interpréteur de GW-BASIC enrichi des structures de QBasic (SUB, FUNCTION, SELECT CASE, DO/LOOP, IF ... ELSEIF ... END IF, TYPE, CONST, DIM ... AS, REDIM, SCREEN 12 et 13). <code>/RUN fichier</code> exécute le programme puis revient à l'éditeur ; <code>/EDITOR</code> ne garde que l'éditeur (sans les menus Exécution et Débogage) ; <code>/B</code> passe en noir et blanc ; <code>/H</code> montre 50 lignes ; <code>/MBF</code> fait lire et écrire les nombres au format binaire de Microsoft par MKS$, MKD$, CVS et CVD ; <code>/NOHI</code> se limite à 8 couleurs ; <code>/G</code> est accepté sans effet. Exemples dans C:\QBASIC (RECURS, NOMBRES, GRAPHE, MUSIQUE, DEVINE). QBASIC.EXE se sert de MDM.DLL (SOUND et PLAY), comme GW-BASIC.</li>
	<li><b>SETVER</b> écrit C:\SETVER.DAT et le noyau relit la table : un programme nommé reçoit cette version de DOS (INT 21h fonction 30h) dans une session DOS.</li>
	<li><b>THREADS</b> et <b>TIMESLICE</b> sont lus au démarrage et affichés par MEM. Le noyau a au plus 128 tâches : <code>THREADS=256</code> est ramené à 128. <code>TIMESLICE=32,64</code> donne des tranches de 32 à 64 ms (30 ms sans la ligne).</li>
	<li><b>TRACE</b> (commande interne de CMD.EXE et ligne de CONFIG.SYS), <b>TRACEBUF</b> et <b>TRACEFMT</b> : le noyau garde ses événements dans un tampon circulaire de TRACEBUF × 4 Ko (64 octets par événement). Les codes sont 1 PROC (début et fin des programmes), 2 THREAD, 3 MODULE (DLL chargées et libérées), 4 FILE (ouvertures, DELDIR, partage refusé, verrous), 5 SESSION, 6 EXCEPT (trappes), 7 VDM, 8 MEM et 9 LOG. <code>TRACE ON codes</code> ajoute des codes, <code>TRACE OFF codes</code> en retire ; <code>/P</code> ne garde qu'un processus, <code>/S</code> suspend, <code>/R</code> reprend, <code>/C</code> vide le tampon. TRACEFMT (dossier Système OS2-Zero) les montre du plus récent au plus ancien.</li>
	<li><b>TRAPDUMP</b> : à une trappe, le noyau écrit X:\TRAPDUMP.nnn (registres, pile, liste des processus, THREADS et TIMESLICE, derniers événements du traçage) ; <code>LS,X:</code> ajoute ses alertes à X:\TRAPLOG.TXT.</li>
	<li><b>UNDELETE</b> : avec <code>SET DELDIR=C:\DELETE,512;</code> dans CONFIG.SYS, DEL et DosDelete déplacent le fichier dans C:\DELETE (liste DELDIR.LST, les plus anciens purgés au-delà de 512 Ko) ; UNDELETE les liste (<code>/L</code>, <code>/S</code>), les remet en place (<code>/A</code> sans question) ou les efface pour de bon (<code>/F</code>, DosForceDelete).</li>
	<li><b>UNPACK</b> extrait les archives PAK d'OS2-Zero (celles de MKPAK, comme UNIPASCL.PAK) ; <code>/F</code> est accepté sans effet, et les archives PACK des disquettes d'IBM ne sont pas lues. Le format PACK d'IBM est décrit dans <a href="https://www.os2.kr/komh/os2books/os2tk45/toolsref/345_L3_RunningPACKWithIndiv.html">Running PACK with Individual Files</a> et <a href="https://discmaster.textfiles.com/view/21568/36-Tips.zip/os2unpac.txt">os2unpac.txt</a>.</li>
	<li><b>VIEW</b> (Référence des commandes, dossier Système OS2-Zero) lit les documents en ligne .INF et les aides .HLP de l'IPF : table des matières, index, recherche, liens, historique. L'outil de construction TOOLS/IPFC.PAS compile IMAGE/VIEW/CMDREF.IPF (toutes les commandes d'OS2-Zero) en CMDREF.INF. <code>VIEW CMDREF DIR</code> ouvre la page de DIR ; <code>VIEW /sujet</code> cherche dans les livres de SET BOOKSHELF.</li>
	<li><b>VMDISK</b> et <b>XDFCOPY</b> lisent et écrivent la disquette par l'accès direct au lecteur (KrnDiskCtl 20) : le système de fichiers FAT de A: reste en lecture seule. Le pilote ne connaît que les secteurs de 512 octets : une vraie disquette XDF (1,86 Mo) est refusée.</li>
</ul>

Essais par la console série (COM1), sur un disque dont CONFIG.SYS contient <code>THREADS=256</code>, <code>TIMESLICE=32,64</code>, <code>TRACEBUF=8</code>, <code>TRACE=ON</code>, <code>TRAPDUMP=ON</code> et <code>SET DELDIR=C:\DELETE,512;</code>, avec une disquette de 1,44 Mo dans A: :

<pre>
[C:\]xdfcopy a: c:\vmb\x.img a:
Insérer la disquette SOURCE dans A:.
Appuyer sur Entrée pour continuer...
Disquette de 1440 Ko.
1474560 octets écrits dans C:\VMB\X.IMG.
Image de 1440 Ko.
Insérer la disquette CIBLE dans A: ; son contenu sera remplacé.
Appuyer sur Entrée pour continuer...
Copie terminée : 1440 Ko écrits et vérifiés sur A:.
[C:\]type a:\lisez.txt
Fichier sur la disquette d'essai
[C:\]prompt [$d $t] $n:$_$p$g
[08-12-2026 00:57:10,00] C:
C:\>cd \vmb
[08-12-2026 00:57:13,00] C:
C:\vmb>prompt
[C:\vmb]cd \
[C:\]subst w: c:\vmb
[C:\]subst
W: => C:\VMB
[C:\]dir w:\
Le volume de l'unite W est OS2-0
.            &lt;DIR&gt;           2026-12-08  0:53
..           &lt;DIR&gt;           2026-12-08  0:51
X.IMG                1474560 2026-12-08  0:53
 Les 3 fichier(s) utilisent 1474560 octet(s)
 240704000 octet(s) de libre
[C:\]subst w: /d
[C:\]setver jeu.exe 5.00
La table des versions a été mise à jour.
Le changement vaut pour les programmes DOS lancés dorénavant.
[C:\]setver monprog.exe 3.30
...
[C:\]setver
JEU.EXE       5.00
MONPROG.EXE   3.30
[C:\]setver jeu.exe /delete /quiet
[C:\]share /f:4096 /l:40
SHARE actif : /F:4096 /L:40
SHARE est installé.
SHARE est actif : /F:4096 /L:40
  Fichiers ouverts : 0 (0 octets sur 4096)
  Régions verrouillées : 0 sur 40
[C:\]echo bonjour > c:\essai.txt
[C:\]del c:\essai.txt
1 fichier de supprime
[C:\]undelete c:\*.* /l
Répertoire DELDIR : C:\DELETE (512 Ko au plus)
Fichiers : C:\*.*
  2026-12-08 00:57          9  C:\ESSAI.TXT
1 fichier(s) récupérable(s).
[C:\]undelete c:\essai.txt /a
Répertoire DELDIR : C:\DELETE (512 Ko au plus)
Fichiers : C:\ESSAI.TXT
  C:\ESSAI.TXT récupéré.
1 fichier(s) récupéré(s).
[C:\]type c:\essai.txt
bonjour
[C:\]unpack c:\unipascl.pak c:\up /n:*.css /v
Extraction de C:\UNIPASCL.PAK vers C:\UP\
  C:\UP\WEB\SHARED\STYLE.CSS
1 fichier(s) extrait(s), 4908 octets.
[C:\]trace
TRACE : actif
  Processus : tous
  Codes     : PROC THREAD MODULE FILE SESSION EXCEPT VDM MEM LOG 10-255
  Tampon    : 32 Ko (512 événements), 119 gardés, 119 en tout
[C:\]tracefmt /f:c:\trace.txt
122 événement(s) écrit(s) dans c:\trace.txt.
[C:\]type c:\trace.txt
TRACEFMT - OS2-Zero
Traçage actif - 122 événement(s) sur 512 (total 122), TRACEBUF=8
Codes : PROC,THREAD,MODULE,FILE,SESSION,EXCEPT,VDM,MEM,LOG
   Temps   N°   PID TID Type    Mi Texte
  341,61   122   4   1 PROC     1 debut TRACEFMT.EXE (PID 18)
  341,61   121   4   1 THREAD   1 fil 1 de TRACEFMT.EXE
  341,56   120   4   1 FILE     1 C:\TRACEFMT.EXE
  329,75   119  17   1 PROC     2 fin UNPACK.EXE code 0
  329,70   118  17   1 FILE     1 C:\UP\WEB\SHARED\STYLE.CSS
  ...
  317,74    99   4   1 FILE     2 DELDIR C:\ESSAI.TXT
  ...
  308,74    90  13   1 LOG      1 SHARE actif : /F:4096 /L:40
  ...
</pre>

Dans les essais précédents du même lot : deux ouvertures en lecture/écriture exclusives du même fichier donnent l'erreur 32 (avec SHARE actif, le traçage note « partage refusé »), une lecture dans une région verrouillée par un autre handle donne l'erreur 33 puis réussit après le déverrouillage ; un programme qui divise par zéro, avec <code>TRAPDUMP=ON</code>, laisse C:\TRAPDUMP.001 ; <code>UNPACK C:\UNIPASCL.PAK /SHOW</code> liste toute l'archive ; <code>VMDISK A: C: \VMB DOS.IMG</code> écrit une image de 1 474 560 octets.

Le Tampon de traçage (TRACEFMT) en fenêtre de Presentation Manager, après les essais ci-dessus :

<img width="640" height="480" alt="OS2-Zero : QBASIC, l'éditeur avec NOMBRES.BAS" src="IMAGE/QBASIC1.png" />

<img width="640" height="480" alt="OS2-Zero : QBASIC /RUN NOMBRES.BAS, sortie du programme" src="IMAGE/QBASIC2.png" />

<img width="640" height="480" alt="OS2-Zero : TRACEFMT, Tampon de traçage" src="IMAGE/TRACEFMT.png" />

VIEW avec la Référence des commandes (CMDREF.INF) :

<img width="640" height="480" alt="OS2-Zero : VIEW, Référence des commandes" src="IMAGE/VIEW1.png" />

<img width="640" height="480" alt="OS2-Zero : VIEW, recherche dans la Référence des commandes" src="IMAGE/VIEW2.png" />

<h3>Manettes de jeu USB : GAMEPAD.DLL, Manette de jeu et Casse-Brique</h3>

OS2-Zero sait lire les <b>manettes de jeu USB</b> : l'<b>ASUS ROG Raikiri Pro</b> et les autres manettes de style Xbox (Xbox One et Series, Xbox 360), ainsi que les manettes et joysticks HID. Le pilote est <b>GAMEPAD.DLL</b> (<code>DLL/GAMEPAD.PAS</code>), la première pile USB du système, réduite à ce qu'il faut pour les manettes ; l'application <b>Manette de jeu</b> (MANETTE.EXE, dossier <b>Multimédia</b>) l'essaie et en donne les informations, et le <b>Casse-Brique</b> se joue à la manette.

<ul>
	<li><b>Contrôleurs</b> : GAMEPAD.DLL ne touche à rien avant le premier <code>GpOpen</code> ; il cherche alors sur le bus PCI les contrôleurs USB (classe 0Ch, sous-classe 03h) <b>UHCI</b>, <b>OHCI</b>, <b>EHCI</b> et <b>xHCI</b> (8 au plus), les prend au BIOS (OHCI : OwnershipChangeRequest ; EHCI et xHCI : capacité « USB Legacy Support », bit « OS Owned » ; UHCI : SMI coupées), les remet à zéro et alimente leurs ports racine. Un port pleine ou basse vitesse de l'EHCI est rendu à son contrôleur compagnon (OHCI ou UHCI) ; sur les chipsets Intel, les ports partagés sont dirigés vers le xHCI. Si le système a démarré d'une clé USB lue par le BIOS, les contrôleurs restent au BIOS (état « laissé au BIOS »).</li>
	<li><b>Pilote scruté</b>, comme le réseau : pas d'interruption ; chaque <code>GpPoll</code> sert les contrôleurs, relit les ports racine toutes les 50 ms, énumère un appareil branché (descripteurs, adresse, configuration, chaînes) et relit les transferts d'interruption en file. La mémoire des échanges vient du tas du noyau (adresse linéaire = adresse physique) ; les registres sont lus à leur adresse physique (projection à l'identique des 4 Go).</li>
	<li><b>Protocoles</b> : <b>GIP</b> (Xbox One et Series, ROG Raikiri Pro ; interface FFh/47h/D0h, paquets d'initialisation, touche Xbox acquittée, vibrations par la commande 09h), <b>XInput</b> (Xbox 360 ; DEL du numéro de manette, vibrations) et <b>HID</b> (descripteur de rapport analysé : sticks, gâchettes, chapeau, jusqu'à 27 boutons ; pas de vibreur). Quatre manettes au plus ; état commun de 64 octets (boutons, sticks de -32768 à 32767, gâchettes de 0 à 255, croix).</li>
	<li><b>Interface</b> (exports par nom) : <code>GpOpen</code>, <code>GpClose</code>, <code>GpCount</code>, <code>GpPoll</code>, <code>GpInfo</code>, <code>GpRumble</code>, <code>GpRaw</code>, <code>GpDesc</code>, <code>GpHostCount</code>, <code>GpHostInfo</code>, <code>GpPortInfo</code>. Les programmes la chargent par <code>DosLoadModule</code> et fonctionnent sans elle.</li>
	<li><b>Mode d'essai</b> : <code>SET GAMEPAD=TEST</code> fait aussi d'une souris ou d'une tablette USB HID une manette (déplacement → stick gauche, boutons → A, B…) ; c'est ce qui a servi aux essais dans QEMU (<code>-device pci-ohci,id=oh -device usb-tablet,bus=oh.0</code>), QEMU n'émulant pas de manette Xbox.</li>
	<li><b>VirtualBox</b> : brancher la manette à la machine virtuelle par un filtre USB (Configuration → USB, contrôleur USB 2.0 OHCI + EHCI ou USB 3.0 xHCI, filtre « ASUSTeK ROG RAIKIRI PRO »), puis lancer Manette de jeu.</li>
	<li><b>Limites</b> : les concentrateurs (hubs) USB externes ne sont pas gérés (seuls les ports racine) ; une fois les contrôleurs pris par GAMEPAD.DLL, le clavier et la souris USB émulés par le BIOS ne répondent plus (le clavier et la souris PS/2 restent) ; les manettes HID n'ont pas de vibreur. Les protocoles GIP et XInput sont écrits d'après les sources publiques (xpad de Linux) ; ils n'ont pas encore été essayés avec une vraie manette Xbox ou Raikiri Pro : les quatre types de contrôleurs et le chemin HID ont été essayés dans QEMU.</li>
</ul>

<b>Manette de jeu</b> (MANETTE.EXE) : fenêtre à l'apparence d'OS/2 Warp 3 (menus Fichier, Affichage, Manette, Aide) avec trois vues choisies par les onglets ou le menu Affichage, et les boutons 1 à 4 (voyant vert : manette branchée) pour choisir la manette :

<ul>
	<li><b>Test</b> : la manette dessinée dont les boutons s'allument (A, B, X, Y, LB, RB, View, Menu, Xbox, Partager, clics des sticks, croix), les deux sticks avec leur point et leurs valeurs, les gâchettes en barres, le chapeau, les 32 bits du masque des boutons, le nombre de rapports reçus et leur débit ;</li>
	<li><b>Informations</b> : VID/PID, fabricant, produit, numéro de série, protocole, vitesse USB, contrôleur hôte et port, points d'accès et intervalle, boutons, axes, vibreur, erreurs, puis la liste des contrôleurs USB et de leurs ports racine ;</li>
	<li><b>Données brutes</b> : le dernier rapport reçu et les descripteurs USB en hexadécimal, avec un court décodage (appareil, configuration, interface, point d'accès, HID).</li>
</ul>

Manette → Vibrations... règle les deux moteurs et les essaie ; Fichier → Enregistrer le rapport écrit tout dans <code>C:\MANETTE.TXT</code> ; <code>MANETTE /TEST</code> écrit les informations sur COM1 (essais automatiques). Sans GAMEPAD.DLL, l'application démarre et dit ce qui manque.

<b>Casse-Brique</b> : nouveau menu <b>Manette</b> (Utiliser la manette, Vibrations, Sensibilité lente, normale ou rapide, Manette 1 à 4, État de la manette...). Le stick gauche ou la croix déplace la raquette, A lance la balle, Menu met en pause, View commence une nouvelle partie (confirmation à la manette) ; la manette vibre quand une balle est perdue et, légèrement, à chaque brique cassée ; une manette débranchée met la partie en pause. Sans GAMEPAD.DLL ou sans manette, le jeu se joue comme avant au clavier et à la souris.

Manette de jeu, vue Test (mode d'essai dans QEMU : la tablette USB tient lieu de manette, boutons A et B pressés) :

<img width="640" height="480" alt="OS2-Zero : Manette de jeu, vue Test" src="IMAGE/MANETTE1.png" />

Vue Informations (appareil, contrôleur OHCI et port racine) :

<img width="640" height="480" alt="OS2-Zero : Manette de jeu, vue Informations" src="IMAGE/MANETTE2.png" />

Vue Données brutes (rapport et descripteurs USB décodés) :

<img width="640" height="480" alt="OS2-Zero : Manette de jeu, vue Données brutes" src="IMAGE/MANETTE3.png" />

L'objet Manette de jeu dans le dossier Multimédia :

<img width="640" height="480" alt="OS2-Zero : dossier Multimédia avec Manette de jeu" src="IMAGE/MANETTE4.png" />

Le Casse-Brique joué à la manette (« Manette 1 : prête ») et son menu Manette :

<img width="640" height="480" alt="OS2-Zero : Casse-Brique joué à la manette" src="IMAGE/BREAKOUT2.png" />

<img width="640" height="480" alt="OS2-Zero : Casse-Brique, menu Manette" src="IMAGE/BREAKOUT3.png" />

<h4>Jeux à la manette</h4>

En plus du Casse-Brique, treize jeux se jouent à la manette USB : Le Plombier, Grenouille, Machine à boule, Bubble Shooter, Coureur de filons, Blox, Astéroïde, Baseball, Soccer, Aviation de 1942, Invasion de l'espace, Soko-Ban et Les bulles du marsien. Chacun reprend la charpente du Casse-Brique : GAMEPAD.DLL est chargée par <code>DosLoadModule</code> si elle est présente (fonctions cherchées par leur nom), la manette est lue à chaque tic de la minuterie du jeu, et un menu <b>Manette</b>, placé avant <b>Aide</b>, offre <i>Utiliser la manette de jeu</i>, <i>Vibrations</i>, <i>Sensibilité lente/normale/rapide</i> (seulement pour les jeux à déplacement analogique : Bubble Shooter, Astéroïde, Soccer, Aviation de 1942, Invasion de l'espace), <i>Manette 1</i> à <i>4</i> et <i>État de la manette...</i>. Sans GAMEPAD.DLL ou sans manette, le menu est grisé (sauf <i>État de la manette...</i>) et le jeu se joue exactement comme avant au clavier et à la souris.

Règles communes : <b>Menu</b> met en pause, <b>Affichage</b> propose une nouvelle partie (dans Soko-Ban : recommencer l'étage), confirmée dans le jeu quand une partie est en cours (A : oui, B : non), une manette débranchée en cours de partie met le jeu en pause avec un message et A reprend quand elle est rebranchée. Les vibrations sont coupées pendant les boîtes de dialogue, qui suspendent aussi la minuterie. Soko-Ban, jeu au tour par tour, a reçu une minuterie de 35 ms qui ne sert qu'à lire la manette ; les jeux sur grille (Soko-Ban, Blox, Grenouille) répètent le déplacement après un délai, comme une touche du clavier.

<table>
	<tr><th>Jeu</th><th>Se déplacer / viser</th><th>Actions</th><th>Vibrations</th></tr>
	<tr><td><b>Le Plombier</b> (PLOMBIER.EXE)</td><td>Stick gauche ou croix : Lorenzo avance tant qu'on les tient</td><td>A, B ou croix haut : sauter</td><td>Vie perdue, bloc POW, ennemi éliminé, phase terminée</td></tr>
	<tr><td><b>Grenouille</b> (FROGGER.EXE)</td><td>Croix ou stick : un bond par appui (répété lentement si tenu)</td><td>A : bond vers le haut</td><td>Grenouille perdue, nénuphar atteint, niveau réussi</td></tr>
	<tr><td><b>Machine à boule</b> (PINBALL.EXE)</td><td>LB / gâchette gauche / croix gauche : batteur gauche ; RB / gâchette droite / croix droite : batteur droit</td><td>A, croix bas ou stick vers le bas : ressort ; Y ou coup de stick : secouer (TILT)</td><td>Balle perdue, TILT, secousse, lancer, bumpers</td></tr>
	<tr><td><b>Bubble Shooter</b> (BUBBLE.EXE)</td><td>Stick gauche ou croix : tourner le canon ; LB / RB : réglage fin ; stick droit : visée directe</td><td>A ou croix haut : tirer</td><td>Grappe éclatée, plafond qui descend, partie perdue</td></tr>
	<tr><td><b>Coureur de filons</b> (LODERUNN.EXE)</td><td>Stick ou croix : courir, grimper, lâcher la corde</td><td>X / LB / gâchette gauche : creuser à gauche ; B / RB / gâchette droite : à droite ; A : devant soi</td><td>Coureur perdu, niveau réussi, gardien piégé ou enseveli, pépite</td></tr>
	<tr><td><b>Blox</b> (BLOX.EXE)</td><td>Croix ou stick : déplacer et descendre (répétition comme au clavier)</td><td>A / croix haut / RB : tourner ; B / LB : autre sens ; X / Y : chute</td><td>Lignes complètes, rangée de briques, partie perdue</td></tr>
	<tr><td><b>Astéroïde</b> (ASTEROID.EXE)</td><td>Le vaisseau vise la direction du stick ; la croix le fait tourner</td><td>A ou gâchette droite : tirer (tir continu si tenu)</td><td>Vaisseau touché, astéroïde qui explose</td></tr>
	<tr><td><b>Baseball</b> (BASEBALL.EXE)</td><td>Stick, croix haut/bas, LB / RB : puissance du lancer</td><td>A : lancer au monticule, frapper au bâton</td><td>Contact du bâton, retrait sur trois prises, coup de circuit</td></tr>
	<tr><td><b>Soccer</b> (SOCCER.EXE)</td><td>Stick gauche analogique (sensibilité réglable) ou croix : déplacer le joueur</td><td>A : passe ou tacle ; X : centre ; B : tir (tenu : plus fort) ; Y / LB : changer de joueur</td><td>Buts, tacles, fautes</td></tr>
	<tr><td><b>Aviation de 1942</b> (1942.EXE)</td><td>Stick gauche analogique (sensibilité réglable) ou croix : piloter</td><td>A : tirer ; B ou X : looping</td><td>Avion abattu, bombardier ou forteresse abattus</td></tr>
	<tr><td><b>Invasion de l'espace</b> (INVADERS.EXE)</td><td>Stick ou croix : déplacer le canon</td><td>A : tirer</td><td>Canon détruit, vaisseau mère, envahisseur abattu</td></tr>
	<tr><td><b>Soko-Ban</b> (SOKOBAN.EXE)</td><td>Croix ou stick : marcher (répétition si tenu)</td><td>B : annuler un pas ; Y : recommencer ; LB / RB : étage précédent / suivant ; A : étage suivant une fois réussi</td><td>Caisse sur une cible, étage réussi</td></tr>
	<tr><td><b>Les bulles du marsien</b> (MARSIEN.EXE)</td><td>Stick gauche ou croix : courir</td><td>A ou croix haut : sauter ; B ou X : souffler une bulle</td><td>Ennemi pris ou aspiré dans la soucoupe, vie perdue, partie perdue</td></tr>
	<tr><td><b>Bataille de chars</b> (CHARS.EXE)</td><td>Croix ou stick gauche : rouler</td><td>A ou gâchette droite : tirer</td><td>Char du joueur détruit ou QG touché, ennemi détruit, bonus</td></tr>
	<tr><td><b>Test de conduite</b> (VOITURE.EXE, dossier Loisirs)</td><td>Stick gauche (direction proportionnelle) ou croix : diriger</td><td>Gâchette droite ou A : accélérer ; gâchette gauche ou B : freiner ; RB ou Y : monter un rapport ; LB ou X : descendre ; stick droit vers le haut : klaxon</td><td>Choc (voiture, arbre, poteau, maison)</td></tr>
	<tr><td><b>Flight</b> (FLIGHT.EXE, dossier Loisirs)</td><td>Stick gauche : manche (ailerons et profondeur) ; stick droit ou LB / RB : palonnier ; croix : comme les flèches</td><td>Gâchettes : gaz ; stick droit haut/bas : volets ; A : freins ; B : pilote automatique ; X : train ; Y : vue ; Affichage : carte ; Menu : pause</td><td>Écrasement, toucher des roues, décrochage</td></tr>
</table>

Correction de GAMEPAD.DLL faite à cette occasion : une manette débranchée puis rebranchée reprend sa place (son numéro) au lieu d'en prendre une nouvelle, même si elle revient sur un autre port USB ; on cherche d'abord la même manette au même endroit, puis une manette débranchée du même modèle (VID/PID), puis la première débranchée, puis une place libre.

Essais : chaque jeu a été joué dans QEMU avec le mode d'essai de GAMEPAD.DLL (<code>SET GAMEPAD=TEST</code> : la tablette USB de QEMU devient la manette 1, sa position donne le stick gauche, ses boutons A, B et X), et le débranchement et le rebranchement à chaud ont été essayés (<code>device_del</code> / <code>device_add</code> dans QMP) ; les modes <code>/TEST</code> du Plombier, de Grenouille, de Blox et des bulles du marsien ont été relancés et réussissent toujours. La croix, Menu, Affichage, les gâchettes, LB/RB et les vibrations, que la tablette ne peut pas produire, ont été vérifiés à la lecture du code et, pour plusieurs jeux, avec une copie d'essai qui faisait passer ces boutons par la tablette.

Le menu Manette (ici dans Bubble Shooter) :

<img width="640" height="480" alt="OS2-Zero : menu Manette de Bubble Shooter" src="IMAGE/GAMEMENU.png" />

Le Plombier joué à la manette :

<img width="640" height="480" alt="OS2-Zero : Le Plombier joué à la manette" src="IMAGE/PLOMBPAD.png" />

Grenouille jouée à la manette (état de la manette dans le panneau) :

<img width="640" height="480" alt="OS2-Zero : Grenouille jouée à la manette (état de la manette dans le panneau)" src="IMAGE/FROGPAD.png" />

Machine à boule : ressort tiré à la manette :

<img width="640" height="480" alt="OS2-Zero : Machine à boule : ressort tiré à la manette" src="IMAGE/PINBPAD.png" />

Bubble Shooter : grappe éclatée à la manette :

<img width="640" height="480" alt="OS2-Zero : Bubble Shooter : grappe éclatée à la manette" src="IMAGE/BUBBLPAD.png" />

Coureur de filons : pause par le bouton Menu :

<img width="640" height="480" alt="OS2-Zero : Coureur de filons : pause par le bouton Menu" src="IMAGE/LODEPAD.png" />

Blox joué à la manette :

<img width="640" height="480" alt="OS2-Zero : Blox joué à la manette" src="IMAGE/BLOXPAD.png" />

Astéroïde joué à la manette :

<img width="640" height="480" alt="OS2-Zero : Astéroïde joué à la manette" src="IMAGE/ASTERPAD.png" />

Baseball joué à la manette :

<img width="640" height="480" alt="OS2-Zero : Baseball joué à la manette" src="IMAGE/BASEBPAD.png" />

Soccer : tir chargé avec B tenu :

<img width="640" height="480" alt="OS2-Zero : Soccer : tir chargé avec B tenu" src="IMAGE/SOCCPAD.png" />

Aviation de 1942 jouée à la manette :

<img width="640" height="480" alt="OS2-Zero : Aviation de 1942 jouée à la manette" src="IMAGE/1942PAD.png" />

Invasion de l'espace jouée à la manette :

<img width="640" height="480" alt="OS2-Zero : Invasion de l'espace jouée à la manette" src="IMAGE/INVADPAD.png" />

Soko-Ban joué à la manette :

<img width="640" height="480" alt="OS2-Zero : Soko-Ban joué à la manette" src="IMAGE/SOKOPAD.png" />

Les bulles du marsien : bulles soufflées à la manette :

<img width="640" height="480" alt="OS2-Zero : Les bulles du marsien : bulles soufflées à la manette" src="IMAGE/MARSPAD.png" />

<h3>Caméras USB : CAMERA.DLL, Caméra et Gestionnaire de périphériques</h3>

OS2-Zero sait se servir des <b>caméras USB</b> de la classe vidéo (<b>UVC</b>) : l'<b>Anker PowerConf C200</b> et la plupart des webcams (Logitech, Microsoft LifeCam...). Le pilote est <b>CAMERA.DLL</b> (<code>DLL/CAMERA.PAS</code>) ; l'application <b>Caméra</b> (WEBCAM.EXE, dossier <b>Multimédia</b>) montre l'image, essaie la caméra et en donne les informations ; le <b>Gestionnaire de périphériques</b> liste maintenant les caméras et les autres périphériques USB branchés.

<ul>
	<li><b>Une seule pile USB</b> : CAMERA.DLL ne touche pas au matériel. La pile USB reste dans <b>GAMEPAD.DLL</b>, qui exporte maintenant une <b>couche USB générique</b> : <code>UsbDevCount</code>, <code>UsbDevInfo</code> (fiche d'un appareil : VID/PID, classe, vitesse, contrôleur, port, adresse, chaînes), <code>UsbCtl</code> (transfert de contrôle), <code>UsbStrOpen</code> / <code>UsbStrRead</code> / <code>UsbStrInfo</code> / <code>UsbStrClose</code> (flux <b>isochrones</b> et <b>en bloc</b>) et <code>UsbPoll</code>. Les flux passent par <b>EHCI</b> (USB 2.0, haute vitesse : 64 iTD, une par trame, jusqu'à 3 × 1024 octets par micro-trame) et <b>xHCI</b> (USB 3 : anneau de TRB isochrones ou normaux). Un appareil vidéo ou audio n'est plus pris pour une manette.</li>
	<li><b>CAMERA.DLL</b> lit les descripteurs de la classe vidéo (terminal caméra, unité de traitement, unités d'extension, formats MJPEG, YUY2 et NV12 ; H.264 listé seulement), négocie le flux (PROBE / COMMIT, 26, 34 ou 48 octets selon la version UVC), choisit le plus grand réglage de bande passante que le contrôleur accepte (3 × 1024 octets par micro-trame au plus sur EHCI), réassemble les images (en-têtes UVC, bit FID, fin d'image ; une image incomplète est jetée) et pilote les commandes de l'image : luminosité, contraste, teinte, saturation, netteté, gamma, balance des blancs, contre-jour, gain, fréquence du secteur, exposition, mise au point, zoom. Exports : <code>CamOpen</code>, <code>CamScan</code>, <code>CamCount</code>, <code>CamInfo</code>, <code>CamModeCount</code>, <code>CamMode</code>, <code>CamAltCount</code>, <code>CamAlt</code>, <code>CamDesc</code>, <code>CamStart</code>, <code>CamStop</code>, <code>CamPoll</code>, <code>CamGetFrame</code>, <code>CamStats</code>, <code>CamCtlCount</code>, <code>CamCtlInfo</code>, <code>CamCtlSet</code>, <code>CamClose</code>.</li>
	<li><b>Caméra</b> (WEBCAM.EXE) : fenêtre à l'apparence d'OS/2 Warp 3, menus <b>Fichier</b> (Enregistrer la photo BMP, l'image JPEG, le rapport, Quitter), <b>Caméra</b> (caméra 1 à 4, En marche, format suivant et précédent, valeurs par défaut des réglages, Rechercher les caméras), <b>Affichage</b> (les cinq vues) et <b>Aide</b>, avec des onglets et les boutons 1 à 4 (voyant vert : caméra en marche).</li>
	<li><b>Décodage</b> dans le programme : JPEG de base (Huffman, IDCT entière, sans virgule flottante, réduction 1/2, 1/4 ou 1/8 au-delà de 640 points de large), YUY2 et NV12 convertis directement ; un <b>fil de calcul</b> (<code>DosCreateThread</code>) reçoit et décode, et cède le processeur toutes les 12 ms pour que le bureau reste fluide.</li>
	<li><b>Photos</b> : P écrit <code>C:\PHOTOnnn.BMP</code> (pleine taille, 24 bits) ; en MJPEG, Fichier → Enregistrer l'image JPEG écrit l'image de la caméra telle quelle (<code>C:\PHOTOnnn.JPG</code>, avec les tables de Huffman normalisées quand la caméra les omet). Fichier → Enregistrer le rapport écrit tout dans <code>C:\CAMERA.TXT</code>.</li>
	<li><b>Branchement à chaud</b> : les caméras sont recherchées toutes les 2 secondes ; une caméra débranchée arrête le flux (« Aucune caméra »), rebranchée elle reprend toute seule.</li>
	<li><code>WEBCAM /TEST</code> fait l'essai complet sans fenêtre et l'écrit sur COM1 (<code>/TEST /CON</code> : sur la sortie standard) : c'est ce qui a servi aux essais automatiques.</li>
	<li><b>Gestionnaire de périphériques</b> : les périphériques USB branchés sont lus auprès de GAMEPAD.DLL ; les caméras vont dans la nouvelle catégorie <b>Cameras</b> (pilote CAMERA.DLL sur GAMEPAD.DLL), les manettes, claviers et souris USB dans <b>Entrée</b>, les autres (concentrateurs, stockage...) dans <b>Périphériques USB</b>, avec la vitesse, le contrôleur, le port, l'adresse, le VID:PID, le fabricant et le numéro de série. Les contrôleurs USB ne sont plus marqués « Aucun pilote » : leur pilote est GAMEPAD.DLL.</li>
	<li><b>VirtualBox</b> : Configuration → USB, contrôleur <b>USB 2.0 (OHCI + EHCI)</b> ou <b>USB 3.0 (xHCI)</b>, filtre pour la caméra (par exemple « Anker PowerConf C200 »), puis lancer Caméra.</li>
	<li><b>Limites</b> : pas de concentrateur (hub) USB externe ; pas de flux vidéo par OHCI ou UHCI (une caméra doit être sur EHCI ou xHCI) ; H.264 non décodé ; pas de son (l'interface audio de la caméra est listée, sans pilote).</li>
</ul>

<b>Essais</b> : faits dans QEMU avec une caméra UVC émulée (redirection USB <code>usb-redir</code> vers un petit émulateur : 7 formats MJPEG et YUY2 de 160 × 120 à 1280 × 720, 13 commandes, 4 réglages de bande passante), sur EHCI et sur xHCI, en isochrone et en bloc ; pas encore avec une vraie caméra. <code>WEBCAM /TEST</code> donne dans les quatre cas « la caméra fonctionne », environ 30 images par seconde reçues dans chaque format, aucune image jetée et aucune erreur USB (par exemple sur xHCI en isochrone : 31 933 paquets, 18,3 Mo, 0 erreur, 0 paquet perdu). Les essais ont fait corriger le type des TRB isochrones du xHCI (type 5). Dans la fenêtre, sous QEMU sans accélération, le dessin de l'aperçu ralentit tout l'invité : la caméra montre alors de 3 à 16 images par seconde.

Caméra, vue Aperçu (image en direct de la caméra émulée, MJPEG 640 × 480) :

<img width="640" height="480" alt="OS2-Zero : Caméra, vue Aperçu" src="IMAGE/CAMERA1.png" />

Vue Formats (formats, tailles et cadences ; Entrée démarre le format choisi) :

<img width="640" height="480" alt="OS2-Zero : Caméra, vue Formats" src="IMAGE/CAMERA2.png" />

Vue Réglages (commandes de l'image envoyées à la caméra) :

<img width="640" height="480" alt="OS2-Zero : Caméra, vue Réglages" src="IMAGE/CAMERA3.png" />

Vue Informations (fabricant, VID:PID, vitesse, contrôleur EHCI et port, classe vidéo) :

<img width="640" height="480" alt="OS2-Zero : Caméra, vue Informations" src="IMAGE/CAMERA4.png" />

Vue Test après « Lancer l'essai » :

<img width="640" height="480" alt="OS2-Zero : Caméra, vue Test" src="IMAGE/CAMERA5.png" />

L'objet Caméra dans le dossier Multimédia :

<img width="640" height="480" alt="OS2-Zero : dossier Multimédia avec Caméra" src="IMAGE/CAMERA6.png" />

Le Gestionnaire de périphériques avec la catégorie Cameras :

<img width="640" height="480" alt="OS2-Zero : Gestionnaire de périphériques, catégorie Cameras" src="IMAGE/DEVMGR_CAM.png" />

<h3>Globule blanc, GAMERS.DLL et Statistiques de jeu</h3>

<b>Globule blanc</b> (GLOBULE.EXE, dossier <b>Jeux</b>) est un jeu de poursuite original, dans l'esprit des jeux de labyrinthe où l'on mange tout ce que l'on croise : le joueur est un <b>globule blanc</b> (un leucocyte, avec son noyau à plusieurs lobes) qui se promène dans les <b>vaisseaux sanguins du corps humain</b> et mange les virus et les méchantes bactéries.

<ul>
	<li><b>Le corps</b> : le réseau sanguin est un graphe de 47 points (cœur, aorte, carotides, cerveau, bras, mains, poumons, foie, estomac, reins, jambes, pieds, veines caves...) reliés par 64 vaisseaux. Chaque vaisseau est une <b>courbe continue</b> (courbe de Bézier et légère ondulation) : les parois ne sont pas des lignes droites mais suivent la courbe, comme dans le corps. Les vaisseaux sont <b>roses</b> : tissu de cellules, paroi en dégradé, endothélium clair et plasma rose pâle qui bat au rythme du cœur.</li>
	<li><b>Le globule reste au centre</b> de la fenêtre : c'est le corps qui défile sous lui, et la fenêtre n'en montre qu'une petite partie. <b>À droite</b>, le corps humain complet (silhouette et réseau des vaisseaux) avec un <b>rectangle jaune</b> qui montre la partie affichée et suit le globule ; on y voit aussi les virus (points verts), les méchantes bactéries (magenta), les cellules infectées (rouge) et le plomb (gris).</li>
	<li><b>La circulation</b> : le sang va du cœur vers les organes par les artères et revient par les veines ; les globules rouges, le <b>plomb</b>, le sel, les minéraux et le sucre suivent le courant (le plomb très lentement) et prennent au hasard un des vaisseaux à chaque embranchement.</li>
	<li><b>Règles</b> : virus 100 points, méchante bactérie 200, cellule infectée 250. Manger du <b>plomb</b> est mortel (une vie de moins : c'est l'équivalent des fantômes). Un <b>globule rouge</b> mangé coûte 50 points, une <b>bonne bactérie</b> 150. Le sel, les minéraux et le sucre n'ont presque pas d'effet (10 points ; le sucre donne un peu d'élan). Un virus qui passe près d'une cellule de la paroi peut l'<b>infecter</b> : après l'incubation, la cellule éclate et libère d'autres virus, et les méchantes bactéries se divisent.</li>
	<li><b>Indicateur de contamination</b> sous la carte, au-dessus du pointage : à <b>0 %</b>, le corps est guéri et la partie est <b>gagnée</b> ; à 100 %, ou sans vie, elle est perdue. Une victoire rapporte un <b>trophée</b> d'or, d'argent ou de bronze selon les vies perdues et le temps.</li>
	<li>Menus d'OS/2 : Partie, Options (difficulté, vitesse, son, démonstration), Manette (GAMEPAD.DLL, vibrations) et Aide (règles, touches, légende F3, à propos). Flèches pour diriger le globule (il garde sa direction et glisse le long des parois courbes), Espace pour s'arrêter, P ou Échap pour la pause.</li>
</ul>

Le globule blanc dans les vaisseaux roses, avec le corps humain et le rectangle de la partie affichée à droite :

<img width="640" height="480" alt="OS2-Zero : Globule blanc, partie en cours" src="IMAGE/GLOBULE.png" />

Le globule blanc a mangé du plomb :

<img width="640" height="480" alt="OS2-Zero : Globule blanc, le globule a mangé du plomb" src="IMAGE/GLOBULE2.png" />

La légende (F3) :

<img width="640" height="480" alt="OS2-Zero : Globule blanc, légende" src="IMAGE/GLOBULE3.png" />

<b>GAMERS.DLL</b> (<code>DLL/GAMERS.PAS</code>) est le <b>point central des statistiques de jeu</b> du joueur courant d'OS2-Zero : lancements, parties jouées, gagnées, perdues et abandonnées, meilleur et dernier pointage, temps de jeu, et <b>trophées d'or, d'argent et de bronze</b> avec le jeu où ils ont été gagnés, la date, le pointage et le motif. Elle garde plusieurs joueurs et écrit ses données dans <code>C:\GAMERS.DAT</code> (dans <code>D:\</code> sur le CD en direct ; <code>SET GAMERS=</code> choisit un autre fichier).

<ul>
	<li><b>Résidente</b> : elle est chargée par les jeux qui s'en servent (Globule blanc), par le bureau à l'ouverture du dossier Jeux et par Statistiques de jeu ; une fois chargée, elle reste en mémoire jusqu'à l'arrêt du système et ses données sont communes à tous les programmes.</li>
	<li><b>Interface</b> (exportée par nom) : <code>GmVersion</code>, <code>GmSerial</code> (compteur de modifications), <code>GmPlayer</code>, <code>GmSetPlayer</code>, <code>GmPlayerCount</code>, <code>GmPlayerName</code>, <code>GmRenamePlayer</code>, <code>GmDeletePlayer</code>, <code>GmLaunched</code>, <code>GmGameStart</code>, <code>GmGameEnd</code>, <code>GmAward</code>, <code>GmBestScore</code>, <code>GmTrophies</code>, <code>GmTrophiesOf</code>, <code>GmGameCount</code>, <code>GmGameInfo</code>, <code>GmTrophyCount</code>, <code>GmTrophyInfo</code>, <code>GmExport</code>, <code>GmImport</code>, <code>GmReset</code>, <code>GmDataPath</code>.</li>
	<li><b>Exportation et importation</b> en texte lisible (<code>[GAMERS 1]</code>, lignes <code>JOUEUR=</code>, <code>JEU=</code> et <code>TROPHEE=</code>) ; l'importation s'ajoute au joueur courant (fusion) ou remplace ses données.</li>
</ul>

<b>Banderole des trophées</b> : en haut de la fenêtre du dossier <b>Jeux</b>, une banderole affiche le joueur et le nombre de trophées de chaque catégorie, <b>Or</b>, <b>Argent</b> et <b>Bronze</b> ; elle se met à jour dès qu'un jeu inscrit un trophée. Le premier bouton de la souris sur la banderole ouvre <b>Statistiques de jeu</b> ; le deuxième bouton ouvre le menu contextuel <b>Exporter les statistiques</b> (fichier <code>STATJEUX.TXT</code> sur le bureau), <b>Importer les statistiques...</b> et <b>Statistiques détaillées...</b>. Le bureau compte aussi les lancements des jeux du dossier.

<img width="640" height="480" alt="OS2-Zero : dossier Jeux avec la banderole des trophées" src="IMAGE/JEUXBAN.png" />

<img width="640" height="480" alt="OS2-Zero : menu contextuel de la banderole des trophées" src="IMAGE/JEUXMENU.png" />

<b>Statistiques de jeu</b> (GAMESTAT.EXE, dossier Jeux) montre tout le détail dans un carnet à quatre onglets, avec les menus d'OS/2 Fichier (exporter, importer, remettre à zéro), Joueur (changer de joueur, nouveau joueur, renommer, supprimer), Affichage et Aide :

<ul>
	<li><b>Vue d'ensemble</b> : médailles d'or, d'argent et de bronze, résumé (jeux, lancements, parties, taux de victoire, temps de jeu, points, meilleur pointage, dernière partie), graphique en pointes de tarte des résultats et histogramme des parties par jeu ;</li>
	<li><b>Par jeu</b> : la fiche de chaque jeu (compteurs, pointages meilleur, moyen et dernier, dates, durée moyenne, graphiques) ;</li>
	<li><b>Trophées</b> : tous les trophées, du plus récent au plus ancien ;</li>
	<li><b>Comparaisons</b> : les jeux comparés selon le temps de jeu, les parties, le taux de victoire ou les trophées, et les joueurs du système comparés entre eux.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : Statistiques de jeu, Vue d'ensemble" src="IMAGE/GAMESTAT1.png" />

<img width="640" height="480" alt="OS2-Zero : Statistiques de jeu, Par jeu" src="IMAGE/GAMESTAT2.png" />

<img width="640" height="480" alt="OS2-Zero : Statistiques de jeu, Trophées" src="IMAGE/GAMESTAT3.png" />

<img width="640" height="480" alt="OS2-Zero : Statistiques de jeu, Comparaisons" src="IMAGE/GAMESTAT4.png" />

<h3>Système de fichiers HPFS.IFS</h3>

Le fichier <b>DLL/HPFS.PAS</b> est le pilote de système de fichiers installable OS/2 <b>HPFS.IFS</b> (<i>High Performance File System</i>), lié à 00E00000h. Il utilise le vrai format HPFS sur disque : secteur d'amorce, superbloc, bloc de réserve, bitmaps par bandes de 8 Mo, bande des répertoires, fnodes, arbres B+ d'allocation (anodes), répertoires en arbres B de dnodes triés sans tenir compte de la casse (page de codes 850), noms longs (254 caractères) à casse conservée, dates de création, d'accès et d'écriture, attributs étendus (EA). Le noyau le charge d'après CONFIG.SYS :

<pre>IFS=C:\HPFS.IFS /CACHE:32 /AUTOCHECK:D /RAMDISK:4096</pre>

puis lui présente les partitions de type 07h des disques durs IDE et un disque virtuel de 4 Mo (<code>/RAMDISK</code>, formaté au démarrage). Chaque volume reconnu reçoit une lettre d'unité (D:, E:...) : CMD.EXE, DOSCALLS.DLL et tous les programmes y accèdent normalement (DIR, COPY, MD, programmes lancés depuis D:...), le noyau aiguillant les fichiers de ces unités vers les points d'entrée du pilote. Un volume mal fermé cité par <code>/AUTOCHECK</code> est vérifié et corrigé au démarrage.

Le pilote exporte les 43 points d'entrée d'un IFS d'OS/2 (adaptés à OS/2-0 : paramètres de 32 bits, convention <i>_System</i>) :

<table>
	<tr><th>Points d'entrée</th><th>Rôle</th></tr>
	<tr><td>FS_NAME, FS_ATTRIBUTE</td><td>Données exportées : nom du système de fichiers (« HPFS ») et attributs du pilote.</td></tr>
	<tr><td>FS_INIT, FS_MOUNT, FS_ATTACH, FS_FSINFO, FS_FSCTL, FS_FLUSHBUF, FS_SHUTDOWN, FS_EXIT</td><td>Initialisation, reconnaissance des volumes, nom de volume et espace libre, contrôle du pilote (formatage, vérification de type CHKDSK, statistiques), écriture des tampons, arrêt, fin de processus.</td></tr>
	<tr><td>FS_OPENCREATE, FS_CLOSE, FS_READ, FS_WRITE, FS_CHGFILEPTR, FS_NEWSIZE, FS_COMMIT, FS_FILEINFO, FS_FILEIO, FS_FILELOCKS, FS_CANCELLOCKREQUEST, FS_IOCTL</td><td>Fichiers ouverts : partage, lecture et écriture, taille, informations et EA, entrées/sorties groupées, verrous de plages, contrôle de périphérique.</td></tr>
	<tr><td>FS_PATHINFO, FS_FILEATTRIBUTE, FS_DELETE, FS_MKDIR, FS_RMDIR, FS_MOVE, FS_COPY, FS_CHDIR, FS_PROCESSNAME</td><td>Opérations par chemin : informations, attributs, suppression, répertoires, renommage et déplacement, copie avec les EA, répertoire courant, forme canonique des noms.</td></tr>
	<tr><td>FS_FINDFIRST, FS_FINDNEXT, FS_FINDFROMNAME, FS_FINDCLOSE, FS_FINDNOTIFYFIRST, FS_FINDNOTIFYNEXT, FS_FINDNOTIFYCLOSE</td><td>Recherche de fichiers (niveaux 1 à 3, avec EA) et surveillance des changements d'un répertoire.</td></tr>
	<tr><td>FS_OPENPAGEFILE, FS_ALLOCATEPAGESPACE, FS_DOPAGEIO, FS_SETSWAP</td><td>Fichier d'échange (pages de 4 Ko).</td></tr>
	<tr><td>FS_NMPIPE</td><td>Tuyaux nommés : ils ne sont pas sur un volume HPFS (ERROR_NOT_SUPPORTED, comme sous OS/2).</td></tr>
</table>

Le programme <b>DLL/TESTHPFS.PAS</b> vérifie ces points d'entrée (79 vérifications : arbre B de 150 fichiers, fichiers fragmentés à anodes, EA, verrous, copie, déplacement, cohérence du volume...).

<h3>Système de fichiers NTFS.IFS</h3>

<b>DLL/NTFS.PAS</b> produit <b>NTFS.IFS</b>, le pilote de système de fichiers installable NTFS d'OS/2-0, porté du pilote NTFS de <a href="https://github.com/gladir/Pasdows95">Pasdows 95</a> (KERNEL/VMM32.PAS, partie 3c, et le formatage de SETUP/INSTALL.PAS). Il présente les mêmes 43 points d'entrée FS_* que HPFS.IFS (<code>FS_NAME</code> = <code>NTFS</code>) : les partitions 07h dont le secteur d'amorce porte <code>NTFS    </code> reçoivent une lettre, et CMD.EXE, DOSCALLS.DLL, le bureau et tous les programmes y lisent et y écrivent.

<table>
	<tr><th>Fonction</th><th>Détail</th></tr>
	<tr><td>Lecture</td><td>NTFS 3.x (Windows 2000, XP et suivants) : enregistrements de la MFT et leurs correctifs de secteurs, attributs résidents et non résidents (listes de runs, fichiers creux), listes d'attributs et enregistrements d'extension, répertoires (index $I30 en arbre B+, noms comparés par la table $UpCase du volume). Noms UTF-16 convertis en page de codes 850.</td></tr>
	<tr><td>Écriture</td><td>Création, écriture, troncature (résident puis non résident), renommage, déplacement, suppression, MD/RD ; bitmap des clusters et de la MFT, extension de la MFT, index reconstruits (petit index dans $INDEX_ROOT ou arbre de blocs INDX), $MFTMirr ; noms longs dans l'espace de noms POSIX (comme ntfs-3g), noms 8.3 valides dans l'espace DOS+Win32. Le journal $LogFile n'est pas tenu : il est vidé (FFh) comme le fait ntfs-3g. Bit « volume sale » de $Volume tenu ; un volume mal fermé est vérifié et réparé au montage (<code>/AUTOCHECK</code>).</td></tr>
	<tr><td>Formatage</td><td>FS_FSCTL 8000h (NTFS 3.1, clusters de 4 Ko, fichiers système, $Secure, $UpCase, journal à la taille de mkntfs) ; par le noyau : <code>KrnDiskCtl(11, disque, bloc)</code> avec le système de fichiers <code>NTFS</code> en +16 (INSTALL.EXE).</td></tr>
	<tr><td>Vérification</td><td>FS_FSCTL 8001h (comme CHKDSK) et 8002h (statistiques).</td></tr>
	<tr><td>Démarrage</td><td>OS/2-0 démarre d'un C: en NTFS : INSTALL met NTFS.IFS dans la zone d'amorçage, OS2LDR le charge (octet +48h du bloc d'information = <code>N</code>) et le noyau monte C: avec lui avant de lire CONFIG.SYS (<code>IFS=C:\NTFS.IFS /AUTOCHECK:C</code>, puis HPFS.IFS pour les autres volumes et le disque virtuel).</td></tr>
	<tr><td>Limites</td><td>Fichiers compressés ou chiffrés non lus ; attributs étendus d'OS/2 non enregistrés (ERROR_EAS_NOT_SUPPORTED) ; un fichier à liste d'attributs se lit mais ne s'écrit pas ; fichiers de 2 Go et plus en lecture seule ; heures enregistrées en heure locale ; pas de noms 8.3 générés.</td></tr>
</table>

Essais : <b>TESTNTFS</b> [unité] [GARDER | FORMATER [GRAND] | NOYAU] (DLL/TESTNTFS.PAS) vérifie les points d'entrée sur un volume préparé sous Linux (mkntfs et ntfs-3g : fichiers résidents et de 300 Ko, accents, arbre B+ de 300 fichiers, répertoire dans un enregistrement d'extension), puis sur un volume formaté par le pilote (700 fichiers, arbre B+ à trois niveaux, MFT étendue) ; chaque volume est ensuite vérifié sous Linux (ntfsfix, ntfsresize, ntfs-3g). Clusters de 512 octets à 64 Ko, volumes de 2 et 3 Go. Une installation complète sur NTFS (INSTALL.EXE), puis le démarrage du disque dur jusqu'au bureau, ont été faits sous QEMU ; le volume obtenu est validé par ntfsfix. Les volumes de référence sont ceux de mkntfs et ntfs-3g : aucun volume créé par Windows n'a été essayé.

<img width="640" height="480" alt="OS/2-0 démarré d'un disque dur en NTFS" src="IMAGE/NTFS_BUREAU.png" />

<h3>Système de fichiers FAT32.IFS</h3>

<b>DLL/FAT32.PAS</b> produit <b>FAT32.IFS</b>, le pilote de système de fichiers installable FAT d'OS2-Zero, d'après le code FAT de <a href="https://github.com/gladir/Pasdows95">Pasdows 95</a> (partie 3b de KERNEL/VMM32.PAS, son formatage FAT32 et le secteur d'amorce SETUP/BOOT32.ASM), adapté à l'interface IFS d'OS2-Zero. Il présente les mêmes 43 points d'entrée FS_* que HPFS.IFS et NTFS.IFS (<code>FS_NAME</code> = <code>FAT32</code>) : les partitions FAT32 (types 0Bh et 0Ch) et FAT12/FAT16 (01h, 04h, 06h, 0Eh) des disques durs et des clés USB reçoivent une lettre, et CMD.EXE, DOSCALLS.DLL, le bureau et tous les programmes y lisent et y écrivent. On y échange facilement des fichiers avec DOS, Windows et Linux.

<table>
	<tr><th>Fonction</th><th>Détail</th></tr>
	<tr><td>Lecture</td><td>FAT12, FAT16 et FAT32 (secteur d'amorce, FSInfo, deux FAT, racine fixe ou en chaîne de clusters) ; noms longs VFAT (UTF-16 converti en page de codes 850) et noms 8.3, comparés sans tenir compte de la casse ; dates de création, d'accès et de modification.</td></tr>
	<tr><td>Écriture</td><td>Création, écriture, troncature, renommage (nom long et nom court <code>NOM~N.EXT</code> générés comme Windows), déplacement, suppression, MD/RD ; compteurs de FSInfo et bit « volume fermé proprement » de la FAT tenus ; un volume mal fermé est vérifié et corrigé au montage (<code>/AUTOCHECK</code>). Antémémoire à écriture différée (<code>/CACHE:n</code>, 128 Ko au plus) dont les secteurs consécutifs sont écrits en une seule commande : la copie d'un fichier de 3,3 Mo par COPY prend environ 5 secondes sous QEMU.</td></tr>
	<tr><td>Formatage</td><td>FS_FSCTL 8000h (FAT32, taille des clusters selon celle du volume, code d'amorçage d'OS2-Zero dans le secteur d'amorce et sa copie) ; par le noyau : <code>KrnDiskCtl(11, disque, bloc)</code> avec le système de fichiers <code>FAT32</code> (INSTALL.EXE).</td></tr>
	<tr><td>Vérification</td><td>FS_FSCTL 8001h (chaînes de clusters, clusters perdus, compteurs, comme CHKDSK) et 8002h (statistiques).</td></tr>
	<tr><td>Démarrage</td><td>OS2-Zero démarre d'un C: en FAT32. Le MBR d'OS2-Zero charge la zone d'amorçage écrite par INSTALL (OS2LDR, OS2KRNL, FAT32.IFS) ; ou bien un autre MBR charge le secteur d'amorce de la partition active, dont le code trouve OS2LDR dans la racine, et OS2LDR lit OS2KRNL et FAT32.IFS dans la FAT32. Le noyau monte alors C: par FAT32.IFS avant de lire CONFIG.SYS (<code>IFS=C:\FAT32.IFS /CACHE:64 /AUTOCHECK:C</code>, puis HPFS.IFS et NTFS.IFS pour les autres volumes et le disque virtuel).</td></tr>
	<tr><td>Limites</td><td>Fichiers de 2 Go - 1 octet au plus (le noyau compte en 32 bits signés) ; attributs étendus d'OS/2 non enregistrés ; la disquette A: (FAT12/16) reste lue par le noyau seul, sans écriture.</td></tr>
</table>

Essais sous QEMU : un volume FAT32 créé sous Linux (mkfs.fat) est monté, lu (noms longs, TYPE, DIR), puis modifié par COPY, MD, RD, REN et DEL ; fsck.fat le trouve ensuite sans erreur, et les fichiers relus par mtools sont identiques aux originaux (md5). L'installation facile <code>INSTALL /AUTO /FAT32</code> sur un disque vierge de 300 Mo crée une partition 0Ch, la formate et copie 601 fichiers ; le disque démarre ensuite jusqu'au bureau, par le MBR d'OS2-Zero comme par un MBR générique qui ne fait que charger le secteur d'amorce de la partition. fsck.fat trouve le volume sans erreur après ces démarrages.

<img width="640" height="480" alt="Installation : choix du système de fichiers FAT32" src="IMAGE/FAT32_FORMAT.png" />

<img width="640" height="480" alt="Installation terminée sur une partition FAT32" src="IMAGE/FAT32_INSTALL.png" />

<img width="640" height="480" alt="OS2-Zero démarré d'un disque dur en FAT32" src="IMAGE/FAT32_BUREAU.png" />

<h3>Bibliothèque VIOCALLS.DLL</h3>

Le fichier <b>DLL/VIOCALLS.PAS</b> est le sous-système vidéo OS/2 <b>VIOCALLS.DLL</b> (lié à 00F00000h), avec ses 76 fonctions et leurs ordinaux d'origine (1 VioEndPopup ... 76 XVioGetCAState ; alias VioScrollRi, VioSetCursorPos et VioScrollLe). Les programmes et les DLL d'OS/2-0 s'exécutant en anneau 0, VIOCALLS écrit directement dans la mémoire de l'écran (000B8000h) et programme le VGA par ses ports (OS2PC émet de vraies instructions IN/OUT dans les blocs asm de la cible -COS2) ; la position du curseur et l'attribut courant sont ceux de la console du noyau, si bien que VIO et WriteLn restent cohérents.

<table>
	<tr><th>Fonctions</th><th>Rôle</th></tr>
	<tr><td>VioWrtCharStr, VioWrtCharStrAtt, VioWrtCellStr, VioWrtNChar, VioWrtNAttr, VioWrtNCell, VioReadCharStr, VioReadCellStr</td><td>Écriture et lecture de caractères, d'attributs et de cellules.</td></tr>
	<tr><td>VioScrollUp, VioScrollDn, VioScrollLf, VioScrollRt</td><td>Défilement d'un rectangle dans les quatre directions.</td></tr>
	<tr><td>VioWrtTty, VioGetAnsi, VioSetAnsi</td><td>Sortie télétype avec les séquences ANSI (position, déplacements, effacements, couleurs).</td></tr>
	<tr><td>VioGetCurPos, VioSetCurPos, VioGetCurType, VioSetCurType</td><td>Position et forme du curseur (registres du CRTC).</td></tr>
	<tr><td>VioGetMode, VioSetMode, VioGetConfig, VioGetState, VioSetState, VioGetFont, VioSetFont, VioGetCp, VioSetCp</td><td>Mode texte 80 x 25 et modes graphiques du VGA : 640 x 480 x 16 (12h), 640 x 480 x 2 (11h), 640 x 350 x 16 (10h), 640 x 200 x 16 (0Eh), 320 x 200 x 16 (0Dh), 320 x 200 x 256 (13h), mémoire en 000A0000h par VioGetPhysBuf (les fonctions du mode texte rendent alors ERROR_VIO_MODE ; le retour au texte recharge la police et la palette) ; configuration, palette, registres de couleur, bordure, clignotement, soulignement, police du générateur de caractères, page de codes. Modes VESA du BIOS de la carte (VBE, par le noyau) : toute résolution proposée (800 x 600, 1024 x 768, 1280 x 1024...) en 256 couleurs ou en couleurs directes (15, 16, 24, 32 bits), mémoire linéaire ; ordinaux internes VIOQUERYMODES (1002) et VIOQUERYVBE (1003).</td></tr>
	<tr><td>VioGetBuf, VioShowBuf, VioGetPhysBuf</td><td>Tampon vidéo logique (LVB) et accès au tampon physique.</td></tr>
	<tr><td>VioPopUp, VioEndPopup, VioScrLock, VioScrUnlock, VioSavRedrawWait, VioSavRedrawUndo, VioModeWait, VioModeUndo, VioSave, VioRestore, VioSswSwitch, VioRedrawSize, VioSrfBlock, VioSrfUnblock</td><td>Fenêtres surgissantes, verrou de l'écran, attentes du gestionnaire de sessions, sauvegarde, bascule et blocage de l'affichage.</td></tr>
	<tr><td>VioPrtSc, VioPrtScToggle, Avs_Prtsc, Avs_PrtscToggle</td><td>Impression et capture de l'écran (fichier C:\PRTSC.TXT, copie de la sortie télétype).</td></tr>
	<tr><td>VioRegister, VioGlobalReg, VioDeRegister</td><td>Remplacement de fonctions par un sous-système vidéo chargé depuis une DLL.</td></tr>
	<tr><td>VioCreatePS, VioDestroyPS, VioAssociate, VioShowPS, VioSetOrg, VioGetOrg, VioCreateLogFont, VioDeleteSetId, VioQuerySetIds, VioQueryFonts, VioGetDeviceCellSize, VioSetDeviceCellSize, VioGetPSAddress</td><td>Espaces de présentation AVIO (cellules de 2 ou 4 octets), affichés à l'écran une fois associés ; associés au DC d'une fenêtre de PM (WinOpenWindowDC), ils sont dessinés dans la fenêtre (cellule VioSetOrg en haut à gauche) et chaque écriture y apparaît aussitôt. Ordinaux internes VIOAVIOSIZE (1004, taille de la fenêtre gardée dans les PS d'un DC, appelé par WinDefAVioWindowProc) et VIOQUERYAVIOSIZE (1005).</td></tr>
	<tr><td>VioInit, VioShellInit, VioHetInit, VioFree, VioQueryConsole</td><td>Initialisation, remise à l'état d'origine du VGA, libération des ressources d'un processus, état de la console.</td></tr>
	<tr><td>VioCheckCharType, XVioCheckCharType, XVioCreateCA, XVioDestroyCA, XVioSetCAState, XVioGetCAState</td><td>Caractères à double octet (pages de codes 932, 936, 942, 949, 950) et jeux d'attributs étendus.</td></tr>
</table>

Le programme <b>DLL/TESTVIO.PAS</b> vérifie ces fonctions (127 vérifications, relues par VIO, directement dans la mémoire de l'écran et dans les registres du VGA, dont les modes graphiques) avec la DLL de remplacement <b>DLL/TESTVIOR.PAS</b>.

<h3>Bibliothèque MOUCALLS.DLL</h3>
 La <b>molette</b> d'une souris PS/2 IntelliMouse est reconnue (paquets de 4 octets) : MouReadEventQue rend les événements $0100 (cran vers le haut) et $0200 (cran vers le bas) quand le masque des événements (MouSetEventMask, jusqu'à $37F) les demande, et PMWIN les change en <code>WM_VSCROLL</code> pour la fenêtre sous le pointeur.

Les <b>listes</b> de Presentation Manager (<code>WC_LISTBOX</code> de PMWIN.DLL) ont une <b>barre de défilement verticale</b> dès que leurs articles dépassent leur hauteur (par exemple la liste des résolutions de <i>Système - Paramètres</i>, page Écran) : flèches (une ligne), clic dans la piste (une page), curseur à glisser, et molette (trois lignes par cran) ; le clavier (flèches, Pg préc., Pg suiv., Début, Fin) fonctionne toujours. Toutes les applications qui utilisent ces listes en profitent, y compris les listes déroulantes des champs combinés.

<img width="640" height="480" alt="OS/2-0 : Système - Paramètres, page Écran : la liste des résolutions avec sa barre de défilement" src="IMAGE/SYSTEME_RESOLUTIONS.png" />
Le fichier <b>DLL/MOUCALLS.PAS</b> est le sous-système souris OS/2 <b>MOUCALLS.DLL</b> (lié à 00F40000h), avec ses 29 fonctions et leurs ordinaux d'origine (1 MouGetPtrShape ... 30 MouSetThreshold). Le noyau reçoit les paquets de la souris PS/2 (IRQ 12, port auxiliaire du 8042) et les met à disposition par KrnMouRead ; MOUCALLS en fait des événements et dessine le pointeur dans l'écran texte. Quand l'écran est en mode graphique (VioSetMode), les lignes et colonnes rapportées sont des pels (0 à 479 et 0 à 639 en 640 x 480) et le pointeur est dessiné par le programme (PMWIN.DLL pour Presentation Manager).

<table>
	<tr><th>Fonctions</th><th>Rôle</th></tr>
	<tr><td>MouOpen, MouClose, MouFree, MouShellInit, MouInitReal, MouSynch</td><td>Ouverture et fermeture de la souris, libération, initialisation de l'interpréteur, pilote de pointeur, accès synchronisé.</td></tr>
	<tr><td>MouReadEventQue, MouGetNumQueEl, MouFlushQue, MouGetEventMask, MouSetEventMask</td><td>File de 64 événements (déplacements et boutons, avec ou sans attente) et masque des événements rapportés.</td></tr>
	<tr><td>MouGetPtrPos, MouSetPtrPos, MouGetPtrShape, MouSetPtrShape, MouDrawPtr, MouRemovePtr</td><td>Position du pointeur (ligne, colonne), forme (masques ET et OU exclusif de la cellule), dessin et zone d'exclusion.</td></tr>
	<tr><td>MouGetScaleFact, MouSetScaleFact, MouGetThreshold, MouSetThreshold, MouGetNumMickeys, MouGetNumButtons</td><td>Facteurs d'échelle (mickeys par 8 pels), seuils d'accélération, résolution et nombre de boutons.</td></tr>
	<tr><td>MouGetDevStatus, MouSetDevStatus, MouGetHotKey, MouSetHotKey</td><td>État du périphérique (pointeur désactivé, déplacements en mickeys) et boutons de la touche de session.</td></tr>
	<tr><td>MouRegister, MouDeRegister</td><td>Remplacement de fonctions par un sous-système souris chargé depuis une DLL.</td></tr>
</table>

Le programme <b>DLL/TESTMOU.PAS</b> vérifie ces fonctions (60 vérifications ; la seconde partie attend des événements de la souris, envoyés sous QEMU par <code>mouse_move</code> et <code>mouse_button</code>).

<h3>Bibliothèque NLS.DLL</h3>

Le fichier <b>DLL/NLS.PAS</b> est la bibliothèque OS/2 <b>NLS.DLL</b> (langues nationales, liée à 00D40000h), avec ses 8 fonctions et leurs ordinaux d'origine. Elle contient les données du fichier de pays d'OS/2 pour 29 pays et les pages de codes 437, 850, 852, 857, 860, 861, 863, 865, 866 ainsi que les pages à double octet 932, 942, 936, 949 et 950.

<table>
	<tr><th>Fonction</th><th>Ordinal</th><th>Description</th></tr>
	<tr><td>DosCaseMap</td><td>1</td><td>Conversion en majuscules (OS/2 1.x, COUNTRYCODE de 16 bits).</td></tr>
	<tr><td>DosGetCollate</td><td>2</td><td>Table de tri (OS/2 1.x).</td></tr>
	<tr><td>DosGetCtryInfo</td><td>3</td><td>Informations du pays (COUNTRYINFO de 16 bits, 38 octets).</td></tr>
	<tr><td>DosGetDBCSEv</td><td>4</td><td>Vecteur des octets de tête DBCS (OS/2 1.x).</td></tr>
	<tr><td>DosQueryCtryInfo</td><td>5</td><td>Informations du pays (COUNTRYINFO de 32 bits, 44 octets) : date, heure, monnaie, séparateurs.</td></tr>
	<tr><td>DosQueryDBCSEnv</td><td>6</td><td>Vecteur des octets de tête DBCS.</td></tr>
	<tr><td>DosMapCase</td><td>7</td><td>Conversion en majuscules selon le pays et la page de codes (lettres accentuées, turc, cyrillique ; octets de queue DBCS gardés).</td></tr>
	<tr><td>DosQueryCollate</td><td>8</td><td>Table de tri (accents ignorés, ordre scandinave des lettres Æ, Ø, Å, Ä, Ö).</td></tr>
</table>

Le programme <b>DLL/TESTNLS.PAS</b> vérifie ces fonctions (31 vérifications).

<h3>Bibliothèque KBDCALLS.DLL</h3>

Le fichier <b>DLL/KBDCALLS.PAS</b> est le sous-système clavier OS/2 <b>KBDCALLS.DLL</b> (lié à 00C80000h), avec ses 25 fonctions et leurs ordinaux d'origine (1 KbdSetCustXt ... 25 KbdSetHWId). Le noyau range chaque frappe (IRQ 1) avec l'état des touches de changement d'état et l'heure, et la met à disposition par KrnKbdRead et KrnKbdCtl ; KBDCALLS la traduit avec la table du clavier logique (codes étendus 00h ou E0h compatibles avec le BIOS et OS/2).

<table>
	<tr><th>Fonctions</th><th>Rôle</th></tr>
	<tr><td>KbdCharIn, KbdPeek, KbdFlushBuffer</td><td>Lecture d'un caractère (KBDKEYINFO, avec ou sans attente), consultation sans retrait, vidage du tampon.</td></tr>
	<tr><td>KbdStringIn</td><td>Lecture d'une chaîne : en mode ASCII avec édition (Retour arrière, Échap, gabarit F1 et F3) et écho, en mode binaire caractère par caractère.</td></tr>
	<tr><td>KbdGetStatus, KbdSetStatus</td><td>Écho, mode ASCII ou binaire, caractère de fin (1 ou 2 octets), rapport des touches de changement d'état, verrouillages (avec les voyants).</td></tr>
	<tr><td>KbdOpen, KbdClose, KbdGetFocus, KbdFreeFocus</td><td>Claviers logiques et attribution du clavier physique.</td></tr>
	<tr><td>KbdGetCp, KbdSetCp, KbdSetCustXt, KbdXlate</td><td>Page de codes, table de traduction personnalisée, traduction d'un code de balayage.</td></tr>
	<tr><td>KbdGetHWId, KbdSetHWId</td><td>Identification du clavier (AB41h, clavier étendu).</td></tr>
	<tr><td>KbdRegister, KbdDeRegister</td><td>Remplacement de fonctions par un sous-système clavier chargé depuis une DLL.</td></tr>
	<tr><td>KbdInit, KbdShellInit, KbdLoadInstance, KbdSwitchFgnd, KbdSetFgnd, KbdFree, KbdSynch</td><td>Initialisation de la session et de l'interpréteur, premier plan, libération des ressources d'un processus, accès synchronisé.</td></tr>
</table>

Le programme <b>DLL/TESTKBD.PAS</b> vérifie ces fonctions (97 vérifications ; la seconde partie lit des touches, envoyées sous QEMU par <code>sendkey</code>).

<h3>Bibliothèque MONCALLS.DLL</h3>

Le fichier <b>DLL/MONCALLS.PAS</b> est la bibliothèque OS/2 <b>MONCALLS.DLL</b> des moniteurs de périphériques (liée à 00CB0000h), avec ses 5 fonctions et leurs ordinaux d'origine. Un moniteur s'insère dans le flux de données d'un périphérique de caractères : le noyau détourne vers la chaîne des moniteurs les frappes du clavier (KBD$, avant KBDCALLS et la console), les paquets de la souris (MOUSE$, avant MOUCALLS) et les données écrites sur l'imprimante (LPT1 à LPT3 et PRN, avant le port parallèle) ; chaque moniteur peut modifier, supprimer ou ajouter des paquets. Les fonctions DosMon* de DOSCALLS.DLL sont transmises à MONCALLS.DLL.

<table>
	<tr><th>Fonction</th><th>Ordinal</th><th>Description</th></tr>
	<tr><td>DosMonWrite</td><td>1</td><td>Rendre un paquet au flux par le tampon de sortie : il passe au moniteur suivant, ou au périphérique après le dernier.</td></tr>
	<tr><td>DosMonRead</td><td>2</td><td>Lire le paquet suivant de la chaîne dans le tampon d'entrée (avec ou sans attente).</td></tr>
	<tr><td>DosMonClose</td><td>3</td><td>Terminer la surveillance (les paquets en attente continuent vers le périphérique).</td></tr>
	<tr><td>DosMonOpen</td><td>4</td><td>Ouvrir KBD$, MOUSE$, LPT1 à LPT3 ou PRN pour le surveiller.</td></tr>
	<tr><td>DosMonReg</td><td>5</td><td>Enregistrer les tampons d'entrée et de sortie (MONIN, MONOUT) au début, à la fin ou à la place par défaut de la chaîne.</td></tr>
</table>

Le programme <b>DLL/TESTMON.PAS</b> vérifie ces fonctions (52 vérifications : chaîne de trois moniteurs de l'imprimante, touches modifiées, supprimées ou ajoutées, déplacement de la souris doublé).

<h3>Bibliothèque MSG.DLL</h3>

Le fichier <b>DLL/MSG.PAS</b> est la bibliothèque OS/2 <b>MSG.DLL</b> des messages (liée à 00D80000h), avec ses 9 points d'entrée et leurs ordinaux d'origine. Elle lit les fichiers de messages d'OS/2 au format MKMSGF (index de mots ou de doubles mots, types E, W, I, H, P), cherche le fichier dans le chemin indiqué, le répertoire courant, DPATH, C:\ et C:\OS2\SYSTEM, garde les fichiers ouverts jusqu'à DosCloseMessageFile et consulte d'abord un segment de messages en mémoire s'il est fourni. Les principaux messages système (OSO001.MSG) y sont intégrés. Les fonctions de messages de DOSCALLS.DLL (DosGetMessage, DosInsertMessage, DosPutMessage, DosQueryMessageCP...) lui sont transmises.

<table>
	<tr><th>Fonction</th><th>Ordinal</th><th>Description</th></tr>
	<tr><td>Dos16PutMessage, DosPutMessage (Dos32PutMessage)</td><td>1, 5</td><td>Écrire un message dans un fichier ou à l'écran (lignes coupées entre les mots à 80 colonnes).</td></tr>
	<tr><td>Dos16TrueGetMessage, DosTrueGetMessage (Dos32TrueGetMessage)</td><td>2, 6</td><td>Lire un message (préfixe « SYS0002: » des erreurs et avertissements, %0 sans fin de ligne) et y insérer les variables %1 à %9 ; message d'erreur SYS0317, SYS0318 ou SYS0319 si le message ou le fichier est introuvable.</td></tr>
	<tr><td>DosInsMessage, DosInsertMessage (Dos32InsertMessage)</td><td>3, 4</td><td>Insérer les variables %1 à %9 dans un message en mémoire.</td></tr>
	<tr><td>Dos16IQueryMessageCP, DosIQueryMessageCP (Dos32IQueryMessageCP)</td><td>7, 8</td><td>Pages de codes et langue d'un fichier de messages.</td></tr>
	<tr><td>DosCloseMessageFile (Dos32CloseMessageFile)</td><td>9</td><td>Fermer un fichier de messages gardé ouvert.</td></tr>
</table>

Les points d'entrée d'OS/2 1.x (Dos16*, DosInsMessage) rendent les longueurs dans un mot, ceux d'OS/2 2.x dans un double mot. Le programme <b>DLL/TESTMSG.PAS</b> vérifie ces fonctions (45 vérifications, avec des fichiers de messages qu'il fabrique sur le disque virtuel HPFS).

<h3>Bibliothèque NAMPIPES.DLL</h3>

Le fichier <b>DLL/NAMPIPES.PAS</b> est la bibliothèque OS/2 <b>NAMPIPES.DLL</b> des tuyaux nommés (liée à 00DB0000h), avec ses 14 fonctions et leurs ordinaux d'origine. Elle gère les instances multiples d'un même nom (\PIPE\nom), les tuyaux d'octets et de messages (chaque message précédé d'un en-tête de 2 octets), l'accès entrant, sortant ou bidirectionnel, le mode bloquant et le mode de lecture propres à chaque bout, et les sémaphores attachées (système ou d'événement). Les handles des tuyaux sont ceux de DOSCALLS.DLL : DosOpen (client), DosRead, DosWrite et DosClose s'y appliquent, et les fonctions DosXxxNPipe d'OS/2 2.x de DOSCALLS.DLL lui sont transmises.

<table>
	<tr><th>Fonctions</th><th>Rôle</th></tr>
	<tr><td>DosMakeNmPipe, DosConnectNmPipe, DosDisConnectNmPipe, DosWaitNmPipe</td><td>Création d'une instance (créée à l'écoute), attente d'un client, déconnexion, attente d'une instance libre.</td></tr>
	<tr><td>DosQNmPipeInfo, DosQNmPHandState, DosSetNmPHandState</td><td>Informations (PIPEINFO), état du handle, mode bloquant et mode de lecture (octets ou messages).</td></tr>
	<tr><td>DosPeekNmPipe, DosRawReadNmPipe, DosRawWriteNmPipe</td><td>Lecture sans retrait (AVAILDATA, état), lecture et écriture brutes (avec les en-têtes des messages).</td></tr>
	<tr><td>DosTransactNmPipe, DosCallNmPipe</td><td>Transaction sur un tuyau de messages bidirectionnel, appel (ouverture, transaction, fermeture).</td></tr>
	<tr><td>DosSetNmPipeSem, DosQNmPipeSemState</td><td>Sémaphore libérée quand des données arrivent, que de la place se libère ou que l'autre bout ferme ; état (PIPESEMSTATE).</td></tr>
</table>

Les processus s'exécutant un à la fois, une opération qui devrait attendre l'autre bout rend aussitôt une erreur (ERROR_NO_DATA, ERROR_PIPE_NOT_CONNECTED ou ERROR_SEM_TIMEOUT). Le programme <b>DLL/TESTNMP.PAS</b> vérifie ces fonctions (58 vérifications).

<h3>Bibliothèque SESMGR.DLL</h3>

Le fichier <b>DLL/SESMGR.PAS</b> est le gestionnaire de sessions OS/2 <b>SESMGR.DLL</b> (lié à 00FA0000h), avec ses 41 points d'entrée et leurs ordinaux d'origine (1 DosSMSGDoPopup ... 41 DosRegisterNotification ; QhKeybdHandle et QhMouseHandle sont des données). La session 1 est celle de CMD.EXE. Une session démarrée au premier plan exécute aussitôt son programme sur un écran propre ; à sa fin, l'écran, le curseur et le clavier de la session d'origine sont rendus. Une session démarrée en arrière-plan attend d'être choisie pour s'exécuter.

<table>
	<tr><th>Fonctions</th><th>Rôle</th></tr>
	<tr><td>DOSSTARTSESSION, DOSSELECTSESSION, DOSSETSESSION, DOSSTOPSESSION, Dos32StartSession, Dos32SelectSession, Dos32SetSession, Dos32StopSession</td><td>Démarrage (STARTDATA : session enfant ou indépendante, premier plan ou arrière-plan, type, PgmControl dont SSF_CONTROL_NOAUTOCLOSE, ObjectBuffer), choix, réglage (sélectionnable, liée) et arrêt des sessions enfants.</td></tr>
	<tr><td>DosSMInitialize, DosSMStart, DosSMSwitch, DosSMTerminate, DosSMGetStatus, DosSMSetSessionType, DosSMParentSwitch, DosSetMNLockTime, DosGetTimes</td><td>Interpréteur propriétaire du gestionnaire : sessions de premier niveau, bascule, fin, état des sessions, type, retour au parent, durée minimale au premier plan.</td></tr>
	<tr><td>DosSMGetAppReq, DosSMServeAppReq, DosSMDoAppReq</td><td>Demandes des applications : tant qu'un interpréteur est propriétaire, les DosStartSession, DosSelectSession, DosSetSession et DosStopSession des autres processus lui sont confiés.</td></tr>
	<tr><td>DosSMSetTitle, DosSMPause, DosSMRealPrtSc, DosSMPMPresent</td><td>Titre de la session, pause (Ctrl+Verr num), impression de l'écran, présence de Presentation Manager (absent).</td></tr>
	<tr><td>DosSMSGDoPopup, DosSMSGEndPopup, DosScrLock, DosScrUnlock, DosSavRedrawWait, DosSavRedrawUndo, DosModeWait, DosModeUndo</td><td>Fenêtres surgissantes, verrou de l'écran et processus légers de sauvegarde et de retraçage (VIOCALLS.DLL).</td></tr>
	<tr><td>DOSSMREGISTERDD, DosSMOpenDD, DosSMNotifyDD, DosSMNotifyDD2, DosSMHDEInit, DosSMSysInit, DosRegisterNotification</td><td>Pilotes avertis des changements de session (KBD$ : KbdSwitchFgnd), HARDERR, DLL appelées à chaque démarrage, fin, passage au premier plan ou changement de titre.</td></tr>
</table>

Le programme <b>DLL/TESTSES.PAS</b> vérifie ces fonctions (59 vérifications ; ses sessions enfants exécutent TESTSES lui-même).

<h3>Bibliothèque QUECALLS.DLL</h3>

Le fichier <b>DLL/QUECALLS.PAS</b> est la bibliothèque OS/2 <b>QUECALLS.DLL</b> des files d'attente (liée à 00E70000h), avec ses 16 fonctions et leurs ordinaux d'origine : les 8 points d'entrée d'OS/2 1.x (1 DosReadQueue ... 8 DosCreateQueue) et leurs équivalents 32 bits (9 Dos32ReadQueue ... 16 Dos32CreateQueue). Le processus qui crée une file (\QUEUES\nom) en est le propriétaire et le seul à la lire ; les autres l'ouvrent pour y écrire. Les éléments (code de requête, longueur, adresse des données, priorité) sont lus selon l'ordre de la file : FIFO, LIFO ou par priorités (15 la plus haute). DosPeekQueue rend un code d'élément que DosReadQueue peut lire ensuite ; une sémaphore (1.x : DosSemClear, 2.x : DosPostEventSem) est signalée à chaque élément ajouté. Les points d'entrée 1.x rendent QUEUERESULT (deux mots), ceux de 2.x REQUESTDATA (deux doubles mots). SESMGR.DLL y écrit la fin des sessions enfants (TermQ).

Le programme <b>DLL/TESTQUE.PAS</b> vérifie ces fonctions (31 vérifications, avec un écrivain d'un autre processus et la file de fin d'une session).

<h3>Bibliothèque SPOOLCP.DLL</h3>

Le fichier <b>DLL/SPOOLCP.PAS</b> est la bibliothèque OS/2 <b>SPOOLCP.DLL</b>, le commutateur de polices des imprimantes (liée à 00EA0000h), avec ses 5 fonctions et leurs ordinaux d'origine. Pour chaque imprimante (PRN, LPT1 à LPT3), elle connaît les polices résidentes et celles d'un fichier de polices, et pour chaque fichier ouvert vers l'imprimante (handle du port ou fichier de spoule) la page de codes et la police actives. Activer une police écrit sur ce handle la séquence de commande qui la choisit, précédée la première fois des données à télécharger dans l'imprimante.

<table>
	<tr><th>Fonction</th><th>Ordinal</th><th>Description</th></tr>
	<tr><td>DosPFSCloseUser</td><td>1</td><td>Le fichier est fermé : sa page de codes et sa police actives sont oubliées.</td></tr>
	<tr><td>DosPFSQueryAct</td><td>2</td><td>Page de codes et police actives d'un fichier.</td></tr>
	<tr><td>DosPFSInit</td><td>3</td><td>Installer le commutateur d'une imprimante : polices résidentes (HWFONTS) et fichier de polices.</td></tr>
	<tr><td>DosPFSActivate</td><td>4</td><td>Activer une page de codes et une police (téléchargement, puis séquence de choix).</td></tr>
	<tr><td>DosPFSVerifyFont</td><td>5</td><td>La page de codes et la police sont-elles disponibles ?</td></tr>
</table>

Le fichier de polices est un fichier texte propre à OS/2-0 (lignes TYPE, FONT et LOAD, octets en hexadécimal), et non le format .DCP d'IBM. Le programme <b>DLL/TESTPFS.PAS</b> vérifie ces fonctions (26 vérifications ; avec QEMU, <code>-parallel file:</code> recueille les séquences envoyées à LPT1).

<h3>Bibliothèque RMINFO.DLL</h3>

Le fichier <b>DLL/RMINFO.PAS</b> est la bibliothèque OS/2 <b>RMINFO.DLL</b> du gestionnaire de ressources (Resource Manager, liée à 00800000h), avec ses 34 points d'entrée et leurs ordinaux d'origine (les fonctions _RMxxx sont les seconds points d'entrée des fonctions RMxxx). Elle tient l'arbre des pilotes, adaptateurs, périphériques détectés et ressources matérielles (ports d'entrée/sortie, interruptions, mémoire, DMA, minuteries) ; une ressource exclusive ne peut être allouée deux fois, une ressource partagée ou multiplexée peut l'être par plusieurs pilotes du même mode. Au chargement, l'arbre décrit le matériel géré par le noyau (pilote OS2KRNL : contrôleur d'interruptions, minuterie, horloge, clavier, souris, IDE, VGA, ports COM et LPT présents) avec leurs identificateurs PnP (PNP0303...).

<table>
	<tr><th>Fonctions</th><th>Rôle</th></tr>
	<tr><td>RMCreateDriver, RMDestroyDriver</td><td>Inscription d'un pilote (DRIVERSTRUCT) ; sa destruction retire ses adaptateurs, périphériques et ressources.</td></tr>
	<tr><td>RMAllocResource, RMDeallocResource</td><td>Allocation (RESOURCESTRUCT : exclusive, partagée ou multiplexée) et libération des ressources.</td></tr>
	<tr><td>RMCreateAdapter, RMDestroyAdapter, RMCreateDetected, RMDestroyDetected</td><td>Adaptateurs (éventuellement imbriqués) et périphériques détectés, avec leurs ressources (AHRESOURCE).</td></tr>
	<tr><td>RMEnumNodes, RMGetNodeInfo, RMHandleToResourceHandleList, RMDevIDToHandleList</td><td>Énumération des nœuds, informations d'un nœud, ressources d'un nœud, recherche par identificateurs (HANDLELIST).</td></tr>
	<tr><td>RMConvertID</td><td>Identificateur EISA/PnP compressé ↔ texte (0303D041h ↔ PNP0303).</td></tr>
	<tr><td>RMGetSnoopLevel, RMSetSnoopLevel, RMSaveDetectedData, RMDeleteDetectedData</td><td>Niveau de détection du matériel ; sauvegarde des périphériques détectés (C:\RMDETECT.DAT).</td></tr>
</table>

Le programme <b>DLL/TESTRM.PAS</b> vérifie ces fonctions (37 vérifications ; <code>TESTRM LISTE</code> affiche l'arbre).

<h3>Bibliothèque OS2SM.DLL</h3>

Le fichier <b>DLL/OS2SM.PAS</b> est la bibliothèque OS/2 <b>OS2SM.DLL</b> (liée à 00850000h), la partie « gestion des sessions » de l'interpréteur de Presentation Manager, avec ses 46 points d'entrée et leurs ordinaux d'origine (1 à 45 et la donnée SHELLWINDOW, ordinal 103). Elle tient la liste des tâches (switch list : structures SWCNTRL, SWENTRY et SWBLOCK) et s'appuie sur SESMGR.DLL : une entrée désigne une session, la choisir l'exécute. OS2SM s'inscrit auprès de SESMGR (DosRegisterNotification, point d'entrée interne OS2SMNOTIFY, ordinal 200) : chaque session démarrée reçoit une entrée, une session terminée quitte la liste et la session courante est suivie. OS/2-0 n'a pas Presentation Manager : les handles de fenêtres sont conservés tels quels et un programme PM (PROG_PM) est refusé.

<table>
	<tr><th>Fonctions</th><th>Rôle</th></tr>
	<tr><td>WinInitSessionMgr</td><td>Le processus devient l'interpréteur propriétaire du gestionnaire de sessions (DosSMInitialize).</td></tr>
	<tr><td>WinAddSwitchEntry, WinCreateSwitchEntry, WinChangeSwitchEntry, WinSetSwEntry, WinQuerySwitchEntry, WinRemoveSwitchEntry, WinInitSwEntry, WinQuerySwitchHandle, WinQuerySwitchList</td><td>Entrées de la liste des tâches (HSWITCH : indice et génération ; un handle périmé est refusé).</td></tr>
	<tr><td>WinSwitchToProgram, WinSwitchToProgram2, WinSwitchToTaskManager, WinSetFgndWindow, WinProcessHotKey</td><td>Passage d'un programme à l'autre (DosSMSwitch ; Ctrl+Échap, Alt+Échap et Alt+Tab).</td></tr>
	<tr><td>SheStartProgram, SheStartLongProgram, WinInstStartApp, WinExecProgram</td><td>Démarrage d'un programme dans une session (STARTDATA, PROGDETAILS) ou dans la session courante (DosExecPgm).</td></tr>
	<tr><td>WinEndProgram, WinStopProgram, WinEndWindowSession, WinTerminateApp, WinInitSession, WinEndSession</td><td>Fin d'un programme ou d'une session et de ses entrées.</td></tr>
	<tr><td>WinQueryTaskTitle, WinQuerySessionTitle, WinSetTitle, WinQueryTaskSizePos, WinQueryExtIdFocus, WinSetExtIdFocus</td><td>Titres, taille et position (SWP) des tâches ; focus du clavier étendu.</td></tr>
	<tr><td>SheInitializeIniFile, StartSystemExecutables, ShlLoadPublicFonts, ShlUnloadPublicFonts, WinSave</td><td>Fichier de l'interpréteur C:\OS2SM.INI (lignes RUN= et FONT=, section [Bureau]).</td></tr>
	<tr><td>SheSystemShutdown, WinNoShutdown</td><td>Arrêt du système (bureau sauvé, tampons vidés), qui peut être empêché.</td></tr>
	<tr><td>WinStpRegister, WinSwitchProgramRegister, WinCplRegister, WinPMFileRegister, LPFNSHELLWNDPROC, LPFNICONWNDPROC, FNBADAPPDLGPROC</td><td>Inscriptions de fenêtres et de modules ; procédures de fenêtre de l'interpréteur.</td></tr>
</table>

Le programme <b>DLL/TESTSM.PAS</b> vérifie ces fonctions (62 vérifications ; les sessions exécutent <code>TESTSM KID titre</code>).

<h3>Bibliothèque HELPMGR.DLL</h3>

Le fichier <b>DLL/HELPMGR.PAS</b> est la bibliothèque OS/2 <b>HELPMGR.DLL</b> (liée à 00880000h), le gestionnaire d'aide IPF (Information Presentation Facility), avec ses 6 points d'entrée et leurs ordinaux d'origine (51 à 56, ceux qu'importent les programmes d'OS/2 comme l'installation d'IBM Works). Une application crée une instance d'aide à partir d'une structure HELPINIT (titre, tutoriel, bibliothèques .HLP, table d'aide), puis l'associe à ses fenêtres cadres. Les bibliothèques sont cherchées telles quelles, dans le répertoire courant, dans la variable HELP (<code>SET HELP=D:\AIDE;</code> dans le CONFIG.SYS du CD-ROM) puis dans C:\ ; un fichier .HLP commence par la signature HSP. OS/2-0 n'a pas Presentation Manager : les handles de fenêtres sont conservés tels quels.

<table>
	<tr><th>Fonction</th><th>Rôle</th></tr>
	<tr><td>WinCreateHelpInstance</td><td>Créer une instance d'aide (HELPINIT ; erreur dans ulReturnCode : HMERR_OPEN_LIB_FILE, HMERR_INVALID_LIB_FILE, HMERR_HELPTABLE_UNDEFINE, HMERR_NO_MEMORY).</td></tr>
	<tr><td>WinDestroyHelpInstance</td><td>Détruire une instance (ses associations sont retirées).</td></tr>
	<tr><td>WinAssociateHelpInstance, WinQueryHelpInstance</td><td>Associer une instance à une fenêtre cadre (instance nulle : retirer l'association) ; instance d'une fenêtre.</td></tr>
	<tr><td>WinCreateHelpTable, WinLoadHelpTable</td><td>Remplacer la table d'aide d'une instance : HELPTABLE et HELPSUBTABLE en mémoire (copiées), ou ressources RT_HELPTABLE et RT_HELPSUBTABLE d'un module (DosGetResource).</td></tr>
</table>

Deux points d'entrée internes à OS/2-0 donnent ce qu'IPF ferait à la touche F1 : HMQUERYPANELID (ordinal 100 : panneau d'aide d'une fenêtre selon la table d'aide) et HMQUERYINSTANCEINFO (ordinal 101). Le programme <b>DLL/TESTHLP.PAS</b> vérifie ces fonctions (29 vérifications ; OS2PC ne produisant pas de ressources, le module de WinLoadHelpTable est une image PE construite en mémoire).

<h3>Bibliothèque LIBUNI.DLL</h3>

Le fichier <b>DLL/LIBUNI.PAS</b> est la bibliothèque OS/2 <b>LIBUNI.DLL</b> (liée à 00900000h), les services Unicode et de locales (ULS, Universal Language Support), avec ses 78 points d'entrée et leurs ordinaux d'origine. Les chaînes sont en UniChar (UCS-2) ; les tables des caractères (attributs, majuscules et minuscules, valeurs numériques, classes bidirectionnelles, décompositions canoniques) couvrent le plan multilingue de base et sont générées à partir de la base Unicode 15.1. Douze locales sont fournies : C, POSIX, UNIVERSAL, en_US, en_GB, fr_FR, fr_CA, de_DE, es_ES, it_IT, nl_NL et pt_BR (jours, mois, formats des dates et des heures, nombres, monnaie, noms des langues et des pays) ; le nom vide désigne la locale par défaut (variables LC_ALL, LC_xxx, LANG, puis la fonction Locale).

<table>
	<tr><th>Fonctions</th><th>Rôle</th></tr>
	<tr><td>UniCreateLocaleObject, UniFreeLocaleObject, UniQueryLocaleObject, UniLocaleStrToToken, UniLocaleTokenToStr, UniMapCtryToLocale, Locale</td><td>Objets locales (nom, jeton, code de pays ; catégories LC_*).</td></tr>
	<tr><td>UniQueryLocaleItem, UniQueryLocaleValue, UniQueryLocaleInfo, UniFreeLocaleInfo, UniFreeMem</td><td>Éléments des locales (136 LocaleItem), structure UniLconv.</td></tr>
	<tr><td>UniQueryAlpha... UniQueryXdigit, UniQueryChar, UniQueryAttr, UniCreateAttrObject, UniQueryCharAttr, UniScanForAttr, UniFreeAttrObject</td><td>Attributs des caractères (CT_*).</td></tr>
	<tr><td>UniQueryCharType, UniQueryCharTypeTable, UniQueryStringType, UniQueryNumericValue</td><td>Types UNICTYPE (classe, bidi, écriture, attributs étendus, pages de codes), valeur numérique.</td></tr>
	<tr><td>UniToupper, UniTolower, UniTransUpper, UniTransLower, UniStrupr, UniStrlwr</td><td>Majuscules et minuscules.</td></tr>
	<tr><td>UniStrcat... UniStrtok (21 fonctions)</td><td>Chaînes UniChar.</td></tr>
	<tr><td>UniStrcoll, UniStrxfrm, UniMakeKey, UniGetColval</td><td>Collation à trois niveaux (lettre, accent, casse).</td></tr>
	<tr><td>UniCreateTransformObject, UniTransformStr, UniFreeTransformObject, UniProcessUconv</td><td>Transformations (upper, lower, compose, decompose, hiragana, katakana, fullwidth, halfwidth) ; page de codes 437 ou 850 vers Unicode.</td></tr>
	<tr><td>UniStrtol, UniStrtoul, UniStrtod, UniStrftime, UniStrptime, UniStrfmon</td><td>Nombres, dates et heures, montants selon la locale.</td></tr>
	<tr><td>UniMakeUserLocale, UniSetUserLocaleItem, UniGetOverride, UniDeleteUserLocale, UniCompleteUserLocale, UniQueryLocaleList, UniQueryLanguageName, UniQueryCountryName</td><td>Locales de l'utilisateur (C:\USERLOC.INI), liste des locales, noms des langues et des pays.</td></tr>
</table>

UniMakeKey, UniGetColval, UniGetOverride, UniProcessUconv et Locale ne sont pas documentées par IBM : leur rôle est décrit dans le source. Le programme <b>DLL/TESTUNI.PAS</b> vérifie ces fonctions (107 vérifications).

<h3>Bibliothèque PMDRAG.DLL</h3>

Le fichier <b>DLL/PMDRAG.PAS</b> est la bibliothèque OS/2 <b>PMDRAG.DLL</b> (liée à 00A00000h), la manipulation directe (glisser-déposer) de Presentation Manager, avec ses 76 points d'entrée : ordinaux 1 à 31 (points d'entrée 16 bits, noms en majuscules) et 32 à 62 (32 bits) pour les 31 fonctions de base, 63 à 66 pour DrgDragFiles et DrgAcceptDroppedFiles, 67 à 76 pour le glissement différé et les fonctions de Warp. OS/2-0 n'a pas Presentation Manager : PMDRAG tient un registre de fenêtres (point d'entrée interne DRGREGISTERWINDOW : handle, rectangle de l'écran en pels, procédure de fenêtre _System ou Pascal d'OS2PC) qui reçoivent les messages DM_* ; DrgDrag suit la souris (MOUCALLS.DLL) jusqu'au relâchement du bouton ou à Échap.

<table>
	<tr><th>Fonctions</th><th>Rôle</th></tr>
	<tr><td>DrgAllocDraginfo, DrgReallocDraginfo, DrgFreeDraginfo, DrgAccessDraginfo, DrgPushDraginfo, DrgQueryDragitem, DrgQueryDragitemCount, DrgQueryDragitemPtr, DrgSetDragitem, DrgQueryDraginfoPtr...</td><td>Structures DRAGINFO et DRAGITEM (mémoire partagée, accès comptés : après DM_DROP, la cible libère).</td></tr>
	<tr><td>DrgAddStrHandle, DrgDeleteStrHandle, DrgQueryStrName, DrgQueryStrNameLen, DrgDeleteDraginfoStrHandles</td><td>Chaînes par handles (HSTR C000h à C0FFh, partagées et comptées).</td></tr>
	<tr><td>DrgQueryNativeRMF, DrgVerifyRMF, DrgVerifyNativeRMF, DrgQueryFormat, DrgQueryTrueType, DrgVerifyTrueType, DrgVerifyType, DrgVerifyTypeSet</td><td>Mécanismes et formats de rendu (&lt;m,f&gt; et (m1,m2)x(f1,f2)), types.</td></tr>
	<tr><td>DrgDrag, DrgLazyDrag, DrgLazyDrop, DrgCancelLazyDrag, DrgQueryDragStatus, DrgSetDragPointer, DrgSetDragImage</td><td>Glissement à la souris (DM_DRAGOVER, DM_DRAGLEAVE, DM_DROP) ou différé.</td></tr>
	<tr><td>DrgAllocDragtransfer, DrgFreeDragtransfer, DrgSendTransferMsg, DrgPostTransferMsg</td><td>Transferts (DRAGTRANSFER) ; messages envoyés ou postés (remis à la fin du message en cours).</td></tr>
	<tr><td>DrgDragFiles, DrgAcceptDroppedFiles</td><td>Glissement de fichiers : la fenêtre cible copie ou déplace les fichiers dans son répertoire (DM_ENDCONVERSATION, DM_DRAGFILECOMPLETE ; DM_RENDERFILE si la source fait le rendu).</td></tr>
	<tr><td>DrgGetPS, DrgGetClipPS, DrgReleasePS</td><td>Espaces de présentation (handles sans dessin : pas de GPI).</td></tr>
</table>

Le programme <b>DLL/TESTDRG.PAS</b> vérifie ces fonctions (42 vérifications ; il se termine par trois glissements à la souris, voir son en-tête pour les événements à envoyer avec QEMU).

<h3>Bibliothèque PMWIN.DLL</h3>

Le fichier <b>DLL/PMWIN.PAS</b> est la bibliothèque OS/2 <b>PMWIN.DLL</b> (liée à 00B00000h), le gestionnaire de fenêtres de Presentation Manager, avec ses 649 ordinaux (387 fonctions : ordinaux 1 à 640 de l'interface 16 bits, noms en majuscules quand la fonction est aussi exportée à un ordinal 32 bits, et 700 à 996), plus les points d'entrée internes WINSYSCLASSPROC (ordinal 1000, procédure des classes du système), WINQUERYPSINFO (ordinal 1001, fenêtre, origine et rectangle visible d'un HPS, utilisé par PMGPI.DLL), WINQUERYSCREENTEXT (ordinal 1002, texte écrit à l'écran, pour les programmes d'essai) et WINHIDEOVERLAYS (ordinal 1003, retire le pointeur et le curseur avant un dessin direct de PMGPI.DLL).

PMWIN dessine en mode graphique : la première file de messages passe l'écran en 640 x 480 (VioSetMode ; origine en bas à gauche). Par défaut, c'est un mode VESA à mémoire linéaire (32, sinon 16 bits par pel, avec les couleurs du VGA) ; sans BIOS VESA, c'est le mode 12h du VGA (640 x 480 x 16 couleurs, quatre plans). <code>SET PMRESOLUTION=640x480x4</code> force le mode 12h. Le dessin direct dans les plans demandait, pour chaque octet, une lecture et une écriture de la fenêtre A0000h et des écritures dans les ports du VGA : sous VirtualBox au-dessus de Hyper-V, chacune est une sortie de la machine virtuelle et le dessin y devenait très lent (environ 420 000 accès pour afficher le bureau). En VGA 16 couleurs, PMWIN et PMGPI dessinent maintenant dans un <b>écran fantôme</b> en mémoire (un octet par pel, comme une mémoire linéaire de 8 bits) ; quand la file de messages est au repos (au plus toutes les 60 ms pendant un dessin continu), <code>GFlush</code> compare l'écran fantôme à ce que le VGA affiche et ne recopie que les groupes de 32 pels qui ont changé : une écriture de 32 bits en mode d'écriture 2 pour un groupe d'une seule couleur, quatre (une par plan, en mode d'écriture 0) sinon, et quatre écritures de port pour tout le vidage. Les zones effacées puis redessinées à l'identique ne vont plus au VGA, et rien n'y est relu. Ouvrir puis fermer un dossier : environ 632 000 accès au VGA avant, environ 20 000 écritures de 32 bits et 128 accès aux ports avec l'écran fantôme, pour une image identique au pel près. <code>SET PMSHADOW=NON</code> revient au dessin direct. Les fenêtres sont dessinées en pels, comme sous OS/2 Warp :

<table>
	<tr><th>Élément</th><th>Dessin</th></tr>
	<tr><td>Cadre (FS_SIZEBORDER, FS_DLGBORDER, FS_BORDER)</td><td>Bordure grise en relief de 4, 3 ou 1 pel ; barre de titre de 20 pels (couleur de la fenêtre active ou inactive, titre centré) ; menu système et boutons de réduction et d'agrandissement (ou de restauration) en relief ; une fenêtre se déplace en tirant sa barre de titre.</td></tr>
	<tr><td>Menus</td><td>Barre d'actions de 20 pels, menus déroulants en relief (lignes de 20 pels, mnémoniques soulignés, coches, séparateurs gravés, flèche des sous-menus, raccourcis après une tabulation alignés à droite), article choisi en surbrillance.</td></tr>
	<tr><td>Boutons</td><td>Boutons poussoirs en relief (enfoncés quand on clique, cadre noir pour le bouton par défaut, pointillés autour du texte qui a le focus), cases à cocher (coche dessinée, état indéterminé), boutons radio ronds.</td></tr>
	<tr><td>Champs, listes, défilement</td><td>Champs de saisie et textes multilignes en creux avec un curseur vertical, listes en creux (sélection en surbrillance, article courant en pointillés), listes déroulantes avec leur bouton, barres de défilement (flèches, curseur proportionnel à SBM_SETTHUMBSIZE que l'on peut glisser : SB_SLIDERTRACK puis SB_SLIDERPOSITION), groupes au cadre gravé.</td></tr>
	<tr><td>Dessin du programme</td><td>WinFillRect, WinDrawText (mnémonique souligné), WinDrawBorder, WinInvertRect, WinDrawBitmap (bitmaps OS/2 de 1, 4, 8 et 24 bits, étirées ; bitmaps du système), WinDrawPointer, WinScrollWindow (pels déplacés par octets entiers) ; les fonctions Gpi* de PMGPI.DLL dessinent dans les mêmes espaces de présentation.</td></tr>
	<tr><td>Pointeur et curseur</td><td>Flèche noire et blanche suivant la souris (positions en pels), curseur en rectangle inversé ; ils sont retirés avant un dessin qui les touche et remis quand le programme lit ses messages.</td></tr>
</table>

<img width="1296" height="480" alt="OS/2-0 : PMWIN.DLL en 640 x 480 x 16 couleurs (menu, dialogue)" src="IMAGE/PMWIN.png" />

Le texte est celui de la police 8 x 16 du VGA ; les couleurs CLR_*, SYSCLR_* et RVB deviennent les 16 couleurs du VGA. Quand le dernier programme de PM appelle WinTerminate, l'écran revient au mode texte ; CMD.EXE y revient aussi quand un programme se termine en laissant l'écran en mode graphique. Avec <b>SET PMMODE=TEXTE</b>, PM reste dans l'écran texte de 80 x 25 cellules, vu en coordonnées de 640 x 400 pels (une cellule = 8 x 16 pels). Le clavier (KBDCALLS.DLL) et la souris (MOUCALLS.DLL) sont lus par WinGetMsg et WinPeekMsg. Les procédures de fenêtre d'un programme OS2PC (adresses 00400000h à 007FFFFFh) sont appelées avec la convention Pascal, les autres avec la convention _System.

<table>
	<tr><th>Fonctions</th><th>Rôle</th></tr>
	<tr><td>WinInitialize, WinTerminate, WinCreateMsgQueue, WinDestroyMsgQueue, WinGetLastError, WinGetErrorInfo, WinQueryVersion...</td><td>Ancres (HAB), files de messages (HMQ), erreurs PMERR_* (gravité 4).</td></tr>
	<tr><td>WinRegisterClass, WinCreateWindow, WinCreateStdWindow, WinDestroyWindow, WinSetWindowPos, WinQueryWindow, WinQueryWindowULong, WinSetParent, WinWindowFromID, WinBeginEnumWindows...</td><td>Classes, arbre des parents et des propriétaires, ordre de superposition, mots réservés, texte, énumération.</td></tr>
	<tr><td>WinSendMsg, WinPostMsg, WinGetMsg, WinPeekMsg, WinDispatchMsg, WinBroadcastMsg, WinStartTimer, WinSetHook, WinSetFocus, WinSetActiveWindow, WinSetCapture...</td><td>Messages, WM_PAINT, minuteries, crochets (HK_INPUT, HK_SENDMSG, HK_MSGFILTER...), focus, activation, capture, clavier (WM_CHAR) et souris (WM_BUTTONxDOWN...).</td></tr>
	<tr><td>WinBeginPaint, WinGetPS, WinFillRect, WinDrawText, WinDrawBorder, WinInvalidateRect, WinUpdateWindow, WinScrollWindow, WinSetRect, WinIntersectRect...</td><td>Espaces de présentation, mise à jour, dessin en pels (en cellules avec PMMODE=TEXTE), rectangles.</td></tr>
	<tr><td>WinDefWindowProc, WinDefDlgProc, WinCreateDlg, WinDlgBox, WinProcessDlg, WinDismissDlg, WinMessageBox, WinCreateMenu, WinLoadMenu, WinPopupMenu...</td><td>Contrôles (cadre, barre de titre, bouton, statique, champ de saisie, liste, liste déroulante, barre de défilement, menu, texte multiligne), dialogues (modèles DLGTEMPLATE, unités de dialogue = 2 pels), boîtes de message, menus (barre d'actions, sous-menus, mnémoniques).</td></tr>
	<tr><td>WinCreateAccelTable, WinTranslateAccel, WinOpenClipbrd, WinSetClipbrdData, WinAddAtom, WinCreateHeap, WinLoadString, WinQuerySysValue, WinSetSysColors, WinUpper, WinCpTranslateString, WinSetPresParam...</td><td>Accélérateurs, presse-papiers, atomes, tas, ressources (RT_STRING, RT_MESSAGE, RT_MENU, RT_DIALOG, RT_ACCELTABLE), valeurs et couleurs du système, pages de codes 437 et 850, paramètres de présentation.</td></tr>
</table>

Limites : les fonctions Gpi* sont dans PMGPI.DLL (qui accepte les HPS et HDC de PMWIN) ; les régions de PMWIN se limitent à la fenêtre entière (en mode texte, une bitmap est dessinée en trame) ; une seule police ; les pointeurs du système sont dessinés en flèche ; WinCatch et WinThrow ne peuvent dérouler la pile (WinThrow rend FALSE), les messages envoyés à une fenêtre d'un autre processus ne sont remis que si sa procédure est dans une DLL. Le programme <b>DLL/TESTWIN.PAS</b> vérifie ces fonctions (75 vérifications ; il se termine par des entrées du clavier et de la souris, voir son en-tête pour les événements à envoyer avec QEMU).

<h3>Bibliothèque PMGPI.DLL</h3>
 <b>Découpage par les fenêtres placées au-dessus</b> : un espace de présentation obtenu hors de WM_PAINT (<code>WinGetPS</code>, <code>WinGetClipPS</code>, contexte de fenêtre), celui des animations comme l'Essai OpenGL, ne dessine pas sur les menus et les fenêtres qui le recouvrent : PMWIN donne leurs rectangles (point d'entrée interne WINQUERYOBSCURING, ordinal 1011) et PMGPI les retire de sa liste de rectangles de découpage. Un menu système ouvert sur une animation reste donc visible et utilisable.
Le fichier <b>DLL/PMGPI.PAS</b> est la bibliothèque OS/2 <b>PMGPI.DLL</b> (base préférée 00800000h, relogée par le noyau si la place est prise), l'interface graphique GPI de Presentation Manager, avec ses 572 ordinaux (303 fonctions Dev*, Gpi*, Dsp*, Mt*, Segs* et Fmt* : ordinaux 1 à 312 de l'interface 16 bits, noms en majuscules quand la fonction est aussi exportée à un ordinal 32 bits, et 351 à 657). Elle dessine dans quatre sortes de cibles :

<table>
	<tr><th>Cible</th><th>Dessin</th></tr>
	<tr><td>Bitmap en mémoire (DevOpenDC OD_MEMORY + GpiSetBitmap)</td><td>1, 4, 8 ou 24 bits par pel, lignes de bas en haut alignées sur 4 octets, table de couleurs RVB (format BITMAPINFOHEADER et BITMAPINFOHEADER2).</td></tr>
	<tr><td>Écran graphique (DevOpenDC OD_DIRECT, mode choisi par VioSetMode)</td><td>640 x 480 x 16 couleurs (mode 12h, VGA en mode d'écriture 2), 640 x 480 x 2, 640 x 350 x 16, 640 x 200 x 16, 320 x 200 x 16 et 320 x 200 x 256 couleurs (13h). Les couleurs par défaut de PM vont aux index usuels du pilote VGA (CLR_BLUE = bleu vif 9, CLR_DARKBLUE = 1...).</td></tr>
	<tr><td>Espaces de présentation de PMWIN (WinGetPS, WinBeginPaint, WinGetScreenPS)</td><td>Écran graphique de PM (640 x 480 x 16 couleurs), découpé par le rectangle visible de la fenêtre ; le pointeur et le curseur de PMWIN sont retirés avant le dessin. Avec PMMODE=TEXTE : 640 x 400 pels sur 80 x 25 cellules (une zone colore le fond des cellules, le texte s'écrit dans les cellules).</td></tr>
	<tr><td>Métafichier (OD_METAFILE)</td><td>Journal des appels Gpi* (rejoué par GpiPlayMetaFile, enregistré par GpiSaveMetaFile sous l'en-tête « OS20MF01 »).</td></tr>
	<tr><td>Tampon d'impression (OD_QUEUED)</td><td>Travail de PMSPL.DLL : DEVESC_STARTDOC, DEVESC_ENDDOC (numéro du travail), DEVESC_ABORTDOC, DEVESC_RAWDATA ; en PM_Q_STD, les appels Gpi* sont enregistrés comme un métafichier puis imprimés par PicPrint.</td></tr>
</table>

<table>
	<tr><th>Fonctions</th><th>Rôle</th></tr>
	<tr><td>DevOpenDC, DevCloseDC, DevQueryCaps, DevEscape, DevQueryDeviceNames, DevPostDeviceModes...</td><td>Contextes de périphériques (CAPS_*), la fermeture d'un DC de métafichier rend le HMF.</td></tr>
	<tr><td>GpiCreatePS, GpiAssociate, GpiDestroyPS, GpiSavePS, GpiRestorePS, GpiResetPS, GpiErase, GpiSetPS, GpiQueryPS...</td><td>Espaces de présentation (micro-PS et PS normaux, unités PU_PELS, PU_LOMETRIC, PU_HIMETRIC, PU_LOENGLISH, PU_HIENGLISH, PU_TWIPS, PU_ARBITRARY).</td></tr>
	<tr><td>GpiMove, GpiLine, GpiPolyLine, GpiBox, GpiFullArc, GpiPartialArc, GpiPointArc, GpiPolySpline, GpiPolyFillet, GpiPolyFilletSharp, GpiCharStringAt, GpiCharStringPosAt, GpiMarker, GpiPolyMarker, GpiImage, GpiSetPel, GpiQueryPel, GpiFloodFill, GpiPolygons...</td><td>Primitives : types et épaisseur de ligne, coins arrondis, arcs d'ellipse, Bézier, coniques, texte 8 x 16 de la police VGA (boîte de caractères, angle, cisaillement, direction, alignement), marqueurs, mélanges FM_* et BM_*, motifs PATSYM_* et motifs de bitmap.</td></tr>
	<tr><td>GpiBeginArea, GpiEndArea, GpiBeginPath, GpiEndPath, GpiFillPath, GpiStrokePath, GpiOutlinePath, GpiModifyPath, GpiPathToRegion, GpiSetClipPath...</td><td>Zones et chemins (alternance ou enroulement).</td></tr>
	<tr><td>GpiCreateRegion, GpiCombineRegion, GpiEqualRegion, GpiOffsetRegion, GpiPtInRegion, GpiRectInRegion, GpiQueryRegionRects, GpiPaintRegion, GpiSetClipRegion, GpiIntersectClipRectangle, GpiExcludeClipRectangle...</td><td>Régions (listes de rectangles), découpage.</td></tr>
	<tr><td>GpiSetModelTransformMatrix, GpiSetDefaultViewMatrix, GpiSetSegmentTransformMatrix, GpiTranslate, GpiScale, GpiRotate, GpiConvert, GpiSetPageViewport, GpiSetGraphicsField, GpiSetViewingLimits...</td><td>Transformations (MATRIXLF en FIXED 16.16), espaces de coordonnées monde, modèle, page par défaut, page et périphérique.</td></tr>
	<tr><td>GpiCreateBitmap, GpiSetBitmap, GpiQueryBitmapBits, GpiSetBitmapBits, GpiBitBlt, GpiWCBitBlt, GpiDrawBits, GpiLoadBitmap...</td><td>Bitmaps, transferts de blocs (les 256 opérations ROP sur source, motif et destination, étirement ou réduction par échantillonnage), conversion monochrome et couleur.</td></tr>
	<tr><td>GpiCreateLogColorTable, GpiQueryRGBColor, GpiCreatePalette, GpiSelectPalette, GpiQueryFonts, GpiCreateLogFont, GpiQueryFontMetrics, GpiLoadFonts...</td><td>Tables de couleurs (index, RVB), palettes, polices (System VIO et System Monospaced).</td></tr>
	<tr><td>GpiOpenSegment, GpiCloseSegment, GpiDrawChain, GpiDrawSegment, GpiSetElementPointer, GpiLabel, GpiQueryElement, GpiPutData, GpiCorrelateChain, GpiQueryBoundaryData, GpiPlayMetaFile, GpiLoadMetaFile, GpiSaveMetaFile...</td><td>Segments retenus (DM_RETAIN, éléments, étiquettes, attributs et priorités), corrélation (zone de sélection, balises), données de limites, métafichiers.</td></tr>
</table>

<img width="640" height="480" alt="OS/2-0 : PMGPI.DLL en 640 x 480 x 16 couleurs" src="IMAGE/PMGPI.png" />

Limites : une seule police (8 x 16 de VIOCALLS, agrandie ou réduite par la boîte de caractères) ; les éléments des segments et des métafichiers sont des appels Gpi* enregistrés (pas d'ordres GOCA) ; les codes PMERR_* sont transmis à WinGetLastError de PMWIN ; un programme qui passe l'écran en mode graphique doit revenir au mode texte (VioSetMode) avant de rendre la main à CMD. L'ordinal 541 porte le nom GPISETPATTERNSET de la liste fournie et appelle GpiSetPatternSet (dans OS/2, cet ordinal est GpiSetPattern). Les codes PMERR_* sont des valeurs approchées. Le programme <b>DLL/TESTGPI.PAS</b> vérifie ces fonctions (68 vérifications ; il affiche quelques secondes l'écran ci-dessus en 640 x 480, puis dessine dans un espace de présentation de PMWIN).

<h3>Bibliothèque PMMERGE.DLL</h3>

Le fichier <b>DLL/PMMERGE.PAS</b> est la bibliothèque OS/2 <b>PMMERGE.DLL</b> (base préférée 00800000h, relogée par le noyau si la place est prise), qui réunit dans OS/2 Warp 4 PMWIN, PMSHAPI (profils, liste des programmes) et des points d'entrée internes de PMGRE et de PMVIOP. Elle a 1039 ordinaux (2000 à 10021 ; le nom Win32CalcFrameRect est donné deux fois, l'ordinal 5118 l'exporte en majuscules) :

<table>
	<tr><th>Fonctions</th><th>Réalisation</th></tr>
	<tr><td>Win* et Win32* du gestionnaire de fenêtres (WinCreateWindow, Win32SendMsg, WinGetPS...)</td><td>Transmises à PMWIN.DLL (et GpiLoadBitmap), qui garde l'état : fenêtres, files, écran graphique.</td></tr>
	<tr><td>Liste des tâches et démarrage (WinAddSwitchEntry, WinQuerySwitchList, WinSwitchToProgram, SheSystemShutdown, StartSystemExecutables...)</td><td>Transmises à OS2SM.DLL ; WinStartApp démarre aussi un programme de Presentation Manager ; WinHAPPfromPID et WinHSWITCHfromHAPP lisent la liste des tâches.</td></tr>
	<tr><td>PrfOpenProfile, PrfQueryProfileString, PrfWriteProfileData, PrfQueryProfileSize, PrfReset, PrfQueryProfile, Prf32*, WinQueryProfile*, WinWriteProfile*, PrfWriteToDisk, PrfSuspendWriteToDisk...</td><td>Profils dans des fichiers INI au format binaire d'OS/2 (en-tête FFFFFFFFh, applications, clés, données) : HINI_USERPROFILE (OS2.INI), HINI_SYSTEMPROFILE (OS2SYS.INI), HINI_PROFILE (les deux en lecture), fichiers ouverts par PrfOpenProfile ; noms pris dans USER_INI et SYSTEM_INI (par défaut C:\OS2.INI et C:\OS2SYS.INI) ; listes des applications et des clés, suppression, écriture à chaque modification (ou retardée).</td></tr>
	<tr><td>PrfAddProgram, PrfChangeProgram, PrfQueryDefinition, PrfQueryProgramTitles, PrfCreateGroup, PrfDestroyGroup, PrfQueryProgramHandle, WinAddProgram, WinQueryProgramTitles...</td><td>Liste des programmes et des groupes (PROGDETAILS, PROGTITLE, SGH_ROOT), gardée dans le profil (applications PM_Programs et PM_Groups).</td></tr>
	<tr><td>WinSetProperty, WinQueryProperty, WinEnumProperties, WinSetClassProperty..., WinSetControlColors, WinQueryDesktopWorkArea, DAXCREATECARET, DaxSwapMouseButton, Win32AddClipbrdViewer, Win32IsWindowOfClass, WinMessageBox2, WinDrawTabbedText...</td><td>Fonctions de Warp 4 : propriétés des fenêtres et des classes, couleurs des contrôles (paramètres de présentation), zone de travail du bureau, curseur DAX, chaîne des visualiseurs du presse-papiers, boîte de message à boutons choisis.</td></tr>
	<tr><td>Edit* (EditCreate, EditSetSelection, EditReplace, EditCopy, EditCXFromICH...)</td><td>Agissent sur un champ de saisie de PMWIN désigné par son HWND.</td></tr>
	<tr><td>WinXX* (tas), SS* (mémoire), RamSem*, PMRequestMutexSem, WinMsp*...</td><td>Tas dans la mémoire partagée de la DLL, blocs de DosAllocMem, sémaphores en mémoire (LongInt : processus propriétaire), sémaphores mutex de DOSCALLS.</td></tr>
	<tr><td>Gre*, PmWinGreEntry*, InnerGre32Entry*, Dispatch16Gate*, PFN*R2, *_Call_16, GRE16*...</td><td>Entrées du moteur graphique et du code 16 bits, absents d'OS/2-0 : elles rendent 0 (fonction inconnue).</td></tr>
</table>

Limites : les entrées de données de Warp 4 (ShellWindow, PMSemaphores, PHandleTable, PSharedHeap, GreMemptrs, FPen, VPAULDefaultColors) sont des fonctions qui rendent l'adresse de la donnée ; GetIconWindows* ne lit pas les icônes de Windows ; les noms d'applications et de clés des profils distinguent les majuscules. Le programme <b>DLL/TESTMRG.PAS</b> vérifie ces fonctions (47 vérifications : ordinaux, profil et format du fichier INI, programmes et groupes, relais vers PMWIN, propriétés, champ de saisie, couleurs, tas, mémoire, sémaphores).

<h3>Bibliothèque PMPIC.DLL</h3>

Le fichier <b>DLL/PMPIC.PAS</b> est la bibliothèque OS/2 <b>PMPIC.DLL</b> (base préférée 00800000h, relogée si la place est prise), celle des outils PICPRINT et PICICHG d'OS/2 :

<table>
	<tr><th>Fonction</th><th>Rôle</th></tr>
	<tr><td>PicPrint(hab, pszFilename, lType, pszParams) (1)</td><td>Imprime un métafichier (PIP_MF 1) ou un fichier PIF (PIP_PIF 2) : l'image est dessinée par PMGPI.DLL dans une page de 640 x 480 pels (options /W:n et /H:n), puis envoyée en graphique ESC/P (ESC @, bandes de 8 lignes ESC * 1 à 120 points par pouce et ESC J 24, saut de page) à PRN, LPT1 à LPT3 ou à un fichier (premier mot de pszParams ; PRN par défaut).</td></tr>
	<tr><td>PicIchg(hab, pszFilename1, pszFilename2, lType) (2)</td><td>Conversion PIC_PIFTOMET (0) : fichier PIF -> métafichier ; PIC_SSTOFONT (2, jeu de symboles de GDDM -> police) rend FALSE.</td></tr>
	<tr><td>pif2met(pszPif, pszMet) (3)</td><td>Conversion d'un fichier PIF en métafichier de PMGPI.DLL.</td></tr>
</table>

Le fichier PIF (Picture Interchange Format de GDDM) est lu comme une suite d'ordres de dessin GDF/GOCA (nombres de 16 bits, octet fort en premier ; texte en EBCDIC, page de codes 037) : couleur et couleur étendue, mélanges, motif, type et largeur de ligne, marqueur, position courante, paramètres d'arc, boîte et angle des caractères, lignes (absolues et relatives), boîtes, cercles, arcs, filets, marqueurs, texte, zones ; les autres ordres (segments, commentaires...) sont sautés d'après leur longueur (formes courte, longue et très longue). Limites : les en-têtes d'enregistrements des fichiers de GDDM ne sont pas interprétés (le fichier doit commencer par les ordres), PIC_SSTOFONT n'est pas réalisée, l'impression est en noir et blanc (seuil de luminance) pour une imprimante ESC/P. Le programme <b>DLL/TESTPIC.PAS</b> vérifie ces fonctions (17 vérifications : conversion, pels du métafichier rejoué, sorties d'impression ; avec QEMU, <code>-parallel file:sortie.txt</code> recueille ce qui est envoyé à PRN).

<h3>Bibliothèque PMSHAPI.DLL</h3>

Le fichier <b>DLL/PMSHAPI.PAS</b> est la bibliothèque OS/2 <b>PMSHAPI.DLL</b> (base préférée 00800000h, relogée si la place est prise), l'interface de l'interpréteur de Presentation Manager d'OS/2 1.x, 2.x et Warp 3 : 144 ordinaux (1 à 213) pour les profils (Prf*, WinQueryProfile*, WinWriteProfile*), la liste des programmes et des groupes (PrfAddProgram, PrfQueryProgramTitles, WinAddProgram, WinCreateGroup...), la liste des tâches et le démarrage des programmes (WinAddSwitchEntry, WinQuerySwitchList, WinSwitchToProgram, WinStartApp, WinHAPPfromPID...) et les points d'entrée internes de l'interpréteur (ShePI*, Shp*, SheSystemShutdown, StartSystemExecutables, ShellWindow...).

Comme sous OS/2 Warp 4, où ces fonctions sont passées dans PMMERGE.DLL, chaque point d'entrée de PMSHAPI appelle par son nom la fonction de <b>PMMERGE.DLL</b> qui la réalise : un programme voit les mêmes profils, les mêmes programmes et la même liste des tâches, qu'il soit lié à PMSHAPI ou à PMMERGE. Quand un nom figure deux fois (ordinal 16 bits et ordinal 32 bits : PrfQueryProfileInt 32 et 114, WinStartApp 119 et 201...), l'ordinal le plus bas est exporté sous le nom en majuscules (PRFQUERYPROFILEINT, WINSTARTAPP). PMSHAPI ajoute le crochet des profils : <b>SheSetProfileHook</b>(pfnHook) l'installe ou le retire pour le processus appelant, il est appelé (fl = HINI, pszApp, pszKey) après chaque écriture réussie faite par PMSHAPI (PrfWriteProfileString, PrfWriteProfileData, WinWriteProfileString, WinWriteProfileData), et <b>SheProfileHook</b>(fl, pszApp, pszKey) l'appelle et rend sa valeur. Le programme <b>DLL/TESTSHA.PAS</b> vérifie ces fonctions (34 vérifications : ordinaux et noms, profils lus et écrits par PMSHAPI et PMMERGE, crochet, programmes et groupes, liste des tâches).

<h3>Bibliothèque PMSPL.DLL</h3>

Le fichier <b>DLL/PMSPL.PAS</b> est la bibliothèque OS/2 <b>PMSPL.DLL</b> (base préférée 00800000h, relogée si la place est prise), le tampon d'impression (spouleur) de Presentation Manager : 44 ordinaux (1 à 90, noms en majuscules) et un point d'entrée interne (1001, procédure de la fenêtre du délai de SplMessageBox).

<table>
	<tr><th>Fonctions</th><th>Rôle</th></tr>
	<tr><td>SPLQMOPEN, SPLQMSTARTDOC, SPLQMWRITE, SPLQMENDDOC, SPLQMCLOSE, SPLQMABORTDOC, SPLQMABORT (1 à 8)</td><td>Travail d'impression : SplQmOpen(pszToken, lCount, DEVOPENSTRUC) choisit la file (pszLogAddress : file, imprimante ou port ; vide : file par défaut) et le type de données (PM_Q_STD par défaut, PM_Q_RAW) et rend un HSPL ; les données vont dans le fichier de spoule <code>C:\SPOOL\file\nnnnn.SPL</code> ; SplQmEndDoc rend le numéro du travail ; SplQmClose termine le document commencé, SplQmAbort l'abandonne.</td></tr>
	<tr><td>SPLMESSAGEBOX (7)</td><td>Boîte de message du spouleur (file de messages créée si besoin) : texte complété par l'imprimante et les erreurs SPLDATA_*, icône d'après SPLINFO_* ; après trois minutes (clé MSGTIMEOUT de PM_SPOOLER, en secondes), elle rend MBID_RETRY.</td></tr>
	<tr><td>SPLINIT (20)</td><td>Initialisation : lit les files et les imprimantes du profil du système (applications PM_SPOOLER, PM_SPOOLER_QUEUE, PM_SPOOLER_QUEUE_DESCR, PM_SPOOLER_PRINTER, PM_SPOOLER_PRINTER_DESCR d'OS2SYS.INI) ; sans file, crée PRINTER1 (LPT1, pilote IBMNULL) et LPT1Q.</td></tr>
	<tr><td>SPLQMLISTQUEUES, SPLQMQUERYQINFO, SPLQMLISTJOBS, SPLQMQUERYJINFO, SPLQMQUERYPINFO (21 à 24, 33)</td><td>Listes et informations au format 32 bits d'OS/2 : PRQINFO3, PRQINFO6, niveau 4 (file suivie de ses PRJINFO2), numéros de travaux (niveau 0), PRJINFO2, PRJINFO3, PRDINFO3 ; chaînes placées à la fin du tampon ; ERROR_MORE_DATA, NERR_BufTooSmall et pcbNeeded.</td></tr>
	<tr><td>SPLQMHOLDQUEUE, SPLQMRELEASEQUEUE, SPLQMHOLDJOB, SPLQMRELEASEJOB, SPLQMCANCELJOB, SPLQMRESTARTJOB, SPLQMREPEATJOB, SPLQMPRINTJOBNEXT, SPLQMCHANGEJOBPRTY, SPLQMSETSTATUS, SPLQMUPDATEQPROCPARMS (25 à 32, 34, 36, 42)</td><td>Gestion : retenir et libérer une file ou un travail, annuler, reprendre depuis le début, copier un travail, le mettre en tête, changer sa priorité (1 à 99, 50 par défaut, PRTY=n), fixer les bits d'état PRJ_* et le texte d'état, changer les paramètres du processeur (COP=n : copies).</td></tr>
	<tr><td>SPLQMWRITEFILE, SPLQMQUERYPRINTDATA (35, 41)</td><td>Un fichier devient un travail PM_Q_RAW (commande PRINT) ; lecture des données d'un travail.</td></tr>
	<tr><td>SPLQMCREATEQUEUE, SPLQMDESTROYQUEUE, SPLQMLISTAVAILQUEUES, SPLQMLISTDIRECTPRINTERS (37 à 40)</td><td>Création d'une file (PRQINFO3 ; pszPrinters : imprimante, port ou « nom=port », le port pouvant être PRN, LPT1 à LPT3, COMn, NUL ou un fichier), suppression, noms des files, ports parallèles présents.</td></tr>
	<tr><td>SPLSTDOPEN, SPLSTDCLOSE, SPLSTDSTART, SPLSTDSTOP, SPLSTDDELETE, SPLSTDGETBITS, SPLSTDQUERYLENGTH (50 à 56)</td><td>Données PM_Q_STD : les appels de la GPI faits sur un DC de PMGPI.DLL sont enregistrés dans un métafichier (HSTD), lu par SplStdGetBits.</td></tr>
	<tr><td>PRTOPEN, PRTWRITE, PRTDEVIOCTL, PRTCLOSE, PRTABORT (70 à 73, 75)</td><td>Accès à l'imprimante : si une file sert le port, les données forment un travail PM_Q_RAW (imprimé à PrtClose, abandonné par PrtAbort), sinon le port est ouvert directement ; PrtDevIOCtl (ordre d'OS/2 1.x) gère la catégorie 5 (contrôle de la page, réessai, initialisation, police, état du port parallèle).</td></tr>
	<tr><td>SPLRING3 (90)</td><td>Appelle pfn(ulParam) et rend sa valeur (tout s'exécute en anneau 0 sous OS/2-0).</td></tr>
</table>

Un travail est imprimé dès qu'il est complet si sa file et lui-même ne sont pas retenus et si l'heure est dans la plage de la file. Le processeur PMPRINT envoie le fichier séparateur puis les données : PM_Q_RAW telles quelles, PM_Q_STD dessinées par PicPrint de PMPIC.DLL (graphique ESC/P) ; un port qui ne s'ouvre pas laisse le travail retenu avec PRJ_ERROR et PRJ_DESTOFFLINE. Un DC <b>OD_QUEUED</b> de PMGPI.DLL est maintenant un travail du spouleur : SplQmOpen à DevOpenDC, DEVESC_STARTDOC, DEVESC_ENDDOC (rend le numéro du travail), DEVESC_ABORTDOC, DEVESC_RAWDATA, et en PM_Q_STD l'enregistrement des appels de la GPI (points d'entrée internes GPISTDSTART 1001 et GPISTDSTOP 1002 de PMGPI). Limites : 16 files, 16 imprimantes, 64 travaux ; l'impression se fait dans le processus qui termine le travail ; un travail PM_Q_STD tient sur une page ; les pilotes d'imprimante ne sont pas chargés. Le programme <b>DLL/TESTSPL.PAS</b> vérifie ces fonctions (46 vérifications : files, travaux, impression dans un fichier, port en erreur, Prt* vers LPT1, SplStd*, DC OD_QUEUED imprimé par PicPrint, délai de SplMessageBox, SplRing3).

<h3>Bibliothèque PMVIOP.DLL et fenêtres OS/2</h3>

Le fichier <b>DLL/PMVIOP.PAS</b> est la bibliothèque OS/2 <b>PMVIOP.DLL</b> (base préférée 00800000h, relogée si la place est prise), le « bouclier VIO » (VIO Shield) de Presentation Manager : il montre un écran de caractères (cellules caractère + attribut du mode texte) dans une fenêtre de PM. C'est la base des <b>fenêtres OS/2</b> : l'objet <b>Fenêtre OS/2</b> du bureau (et du dossier Système OS2-Zero) lance CMD.EXE dans une nouvelle session dont l'écran est montré dans une fenêtre, à côté des autres, pendant que le bureau reste visible. Elle exporte les 73 ordinaux de la liste d'OS/2 (1 à 57 et 101 à 122), avec les noms en majuscules du PMVIOP.DLL d'origine (un module LX surtout en 16 bits, de 64 entrées : 44, 45, 50, 51 et 55 viennent d'une version plus récente) ; les variables de l'original (102, 104, 107, 108, 110 à 121, dans son segment de données) sont rendues par des fonctions (OS2PC n'exporte que des constantes).

<img width="640" height="480" alt="OS/2-0 : une fenêtre OS/2 (CMD.EXE dans une fenêtre du bureau, PMVIOP.DLL)" src="IMAGE/FENETREOS2.png" />

<b>Historique et barre de défilement.</b> Une fenêtre OS/2 garde les lignes qui sortent en haut de l'écran de sa session (1000 par défaut, jusqu'à 10 000) : la barre de défilement verticale, <b>Maj+Pg.préc.</b>, <b>Maj+Pg.suiv.</b>, <b>Maj+↑</b>, <b>Maj+↓</b>, <b>Ctrl+Maj+Début</b> et <b>Ctrl+Maj+Fin</b> parcourent cet historique ; Marquer et Copier prennent les lignes affichées, et une touche frappée pour le programme ramène à l'écran de la session. Les lignes sont gardées par le noyau, dans un tampon circulaire par session (<code>KrnSesCtl</code> 22 : taille ; 23 : lecture), au moment où elles quittent l'écran : aucune n'est perdue, même quand la sortie défile plus vite que la fenêtre ne se redessine. L'article <b>Paramètres...</b> du menu système (icône de la fenêtre) et du menu du bouton 2 ouvre une boîte où l'on choisit le nombre de lignes gardées et un <b>fichier d'historique</b> facultatif (par exemple <code>C:\HISTO.TXT</code>) : chaque ligne qui sort de l'écran y est ajoutée, puis le contenu de l'écran à la fermeture de la fenêtre. Ces choix sont retenus dans OS2.INI (application <code>PMVIOP</code>, clés <code>LIGNES</code> et <code>FICHIER</code>).

<table>
	<tr>
		<td align="center"><img src="IMAGE/FENETREOS2_HISTORIQUE.png" width="400" alt="Fenêtre OS/2 : historique et barre de défilement"><br><i>Maj+Pg.préc. : les lignes de HELP sorties de l'écran, barre de défilement à droite</i></td>
		<td align="center"><img src="IMAGE/FENETREOS2_PARAMETRES.png" width="400" alt="Fenêtre OS/2 : boîte Paramètres"><br><i>Paramètres : lignes gardées et fichier d'historique</i></td>
	</tr>
</table>

<table>
	<tr><th>Fonctions</th><th>Rôle</th></tr>
	<tr><td>WinCreateConsole, WinDestroyConsole, QueryConsole, HFrameWindowFromConsole, MakeVisible (1, 2, 41, 122, 42)</td><td>Console : fenêtre à titre, menu système et bouton de réduction (zone client de la classe PMVIOP_SHIELD, procédure VioShieldWindowProc ; cadre sous-classé par ShieldFrameProc) ; fl : 1 visible, 2 session (numéro dans les bits 8 à 15), 4 clavier ouvert. La fenêtre est bornée par l'écran (en 640 x 480 : 79 colonnes visibles, la zone visible suit le curseur). Handle 56430001h + rang (16 consoles).</td></tr>
	<tr><td>WinSyncWithPS, LockVioPS, UnlockVioPS, UnlockSemaphores, ClearData (3, 27, 28, 39, 40)</td><td>Console privée : son tampon est rempli depuis un espace de présentation AVIO de VIOCALLS.DLL (cellules de 2 ou 4 octets, taille du PS) ; verrou du redessin ; tampon vidé.</td></tr>
	<tr><td>ScreenGroupToFPConsole (101)</td><td>Console montrant une session : le tampon vidéo logique de la session est relu toutes les 120 ms (KrnSesCtl 18), les lignes changées et le curseur sont redessinés ; les touches frappées dans la fenêtre vont au clavier de la session (KrnSesCtl 19) ; pour une session DOS, la souris va aussi au pilote INT 33h de la machine (KrnSesCtl 21) ; la console se ferme quand la session se termine.</td></tr>
	<tr><td>WinConsoleSetStatus, WinConsoleGetStatus, WinShieldPreThaw, WinShieldAbort (6, 7, 35, 24)</td><td>État : 1 gelée (l'écran n'est plus redessiné), 2 marquage, 4 sélection faite ; dégel avec redessin complet ; abandon : fin des programmes de la session (KrnSesCtl 20) et console détruite.</td></tr>
	<tr><td>WinConsoleSetCP, WinConsoleGetCP, WinConsoleKbdXlate, WinConsoleSetCustXt, PCharXlateTblDefault (8, 10, 11, 12, 111)</td><td>Page de codes (437, 850, 852, 857, 860, 861, 863, 865, 866, 869) ; traduction d'une KBDKEYINFO par la table de la console (256 octets) ou la table par défaut.</td></tr>
	<tr><td>WinConsoleOpenKbd, WinConsoleCloseKbd, WinConsoleGetFocus, WinConsoleFreeFocus, WinConsoleReadKeyEvent, WinConsoleFlushKeyEvents, WinConsoleGetKbdHandle, KeyboardEvent, EstablishKbdEnvironment (4, 5, 13 à 16, 31, 105, 106)</td><td>Clavier : file de 32 événements (WM_CHAR de la fenêtre ou KeyboardEvent) lus en KBDKEYINFO, avec ou sans attente ; focus d'un processus (ERROR_BUSY pour les autres).</td></tr>
	<tr><td>WinConsoleQueuedPointerEvents, WinConsoleReadPointerEvent, WinConsoleFlushPointerEvents, WinConsoleGet/SetPointerFilterMask, WinConsoleGet/SetPtrPos, WinConsoleAttach/DetachMouseUser (17 à 23, 32, 33)</td><td>Souris : file de 32 MOUEVENTINFO (ligne et colonne de la cellule) pour les utilisateurs attachés ; masque des événements ignorés ; position du pointeur en cellules.</td></tr>
	<tr><td>WinDefAVioWindowProc (30)</td><td>Procédure AVIO par défaut : une application AVIO lui passe tous les WM_SIZE de la fenêtre à laquelle son espace de présentation AVIO est associé, avec les paramètres reçus ; la taille de la fenêtre est gardée dans le PS (VIOCALLS) qui est redessiné, et, pour une console, les cellules visibles sont recalculées. Ce n'est pas un remplacement de WinDefWindowProc, que l'application appelle comme d'habitude : les autres messages ne sont pas traités (elle rend 0).</td></tr>
	<tr><td>MarkingWindowProc, TaskMgrSubClassProc, GetPasteChar (29, 34, 43)</td><td>Bouton 2 dans la fenêtre (ou Maj+F10) : menu Marquer, Copier, Tout copier, Coller, Plein écran, Fermer. Marquer : glisser avec le bouton 1 choisit un rectangle de cellules (inversé), Copier le met dans le presse-papiers de PM (texte) ; Coller envoie le texte du presse-papiers au programme quelques caractères à la fois ; Fermer demande confirmation si un programme s'exécute.</td></tr>
	<tr><td>WinInitShield, Mortician, HMQTaskmgr, HMyModuleHandle, NPSZStrings, GetSelAccess, SelCommonList, usCommonSegSize, APFNVDMServ (36, 37, 110, 107, 104, 103, 119, 120, 102)</td><td>Initialisation (classes publiques, file de la liste des tâches) ; consoles des processus terminés ; données internes (chaînes, liste des consoles, table des services).</td></tr>
	<tr><td>Seamless*, VDM*, PM32ClipDDENotify, TerminateClipDDE, NotifyAllVDMs, Get32DisplayType, VdmRegisterHook, VdmDeregisterHook, FKbdHook, FMouHook, FSeamlessCaptured, HAPPSeamlessCommonVDM*, HMODSeamless (44 à 57, 108, 112 à 121)</td><td>Il n'y a pas de WIN-OS/2 dans OS/2-0 : SeamlessCommonVDM rend ERROR_NOT_SUPPORTED, les objets « seamless » sont seulement enregistrés ; NotifyAllVDMs poste un message à toutes les consoles ; Get32DisplayType rend 3 (VGA) ou 8 (BIOS VESA).</td></tr>
</table>

Le noyau a trois nouvelles opérations de KrnSesCtl : 18 (écran d'une session : tampon vidéo, curseur, lignes, colonnes, nombre de processus), 19 (touche ajoutée au clavier d'une session) et 20 (fin des processus d'une session). Le programme <b>DLL/TESTVIOP.PAS</b> vérifie ces fonctions (70 vérifications : ordinaux, console privée remplie depuis un PS AVIO et dessinée, fenêtre AVIO d'un programme (WM_SIZE passé à WinDefAVioWindowProc, PS associé au DC de la fenêtre et dessiné dedans, VioSetOrg), console redimensionnée, état, page de codes, traduction, clavier et souris par messages, marquage et presse-papiers, menu, entrées seamless et VDM, puis CMD.EXE dans une fenêtre OS/2 : commandes tapées par KeyboardEvent, WM_CHAR et Coller, sortie dessinée dans la fenêtre, WinShieldAbort).

<h3>Bureau PMSHELL.EXE (Workplace Shell)</h3>

Le fichier <b>PMSHELL.PAS</b> est le programme OS/2 <b>PMSHELL.EXE</b>, l'interpréteur de Presentation Manager : le CONFIG.SYS du CD-ROM contient <code>PROTSHELL=C:\PMSHELL.EXE</code> (et <code>SET RUNWORKPLACE=C:\PMSHELL.EXE</code>), le noyau le lance donc au démarrage à la place de CMD.EXE (et le relance s'il se termine), et OS/2-0 démarre sur son bureau, en 640 x 480 (mémoire linéaire VESA, sinon VGA 16 couleurs), prêt à être utilisé à la souris et au clavier. <code>COMSPEC</code> reste <code>C:\CMD.EXE</code> (le noyau ne le remplace plus quand CONFIG.SYS le fixe).

<img width="640" height="480" alt="OS/2-0 : le bureau PMSHELL.EXE (dossiers Lecteurs et C:\, menu contextuel)" src="IMAGE/PMSHELL.png" />

<table>
	<tr><th>Élément</th><th>Rôle</th></tr>
	<tr><td>Bureau</td><td>Fenêtre de tout l'écran, toujours sous les autres ; objets Système OS2-Zero, Lecteurs, Invite de commandes OS/2, Liste des fenêtres, Modèles, Broyeur, Arrêt et Fenêtre OS/2, Navigateur Web, les dossiers Developer Kit, Productivité, Jeux, Multimédia, Loisirs et Science, puis le contenu du répertoire du bureau (<code>C:\DESKTOP</code>, ou <code>D:\DESKTOP</code> si C: est en lecture seule) et les raccourcis du bureau. Les icônes se déplacent à la souris ; leur position est gardée dans OS2.INI (application PMSHELL).</td></tr>
	<tr><td>Dossiers</td><td>Système OS2-Zero (invite de commandes, lecteurs, liste des fenêtres, configuration du système, informations sur le système, gestionnaire des tâches, aide, arrêt, fenêtres OS/2 et DOS), Productivité, Jeux, Multimédia, Loisirs et Science (directement sur le bureau), Lecteurs (une icône par unité : C: CD-ROM, D: disque virtuel HPFS...) et les répertoires : sous-répertoires, programmes (.EXE, .COM), fichiers de commandes (.CMD, .BAT) et fichiers de données, triés, avec barre de défilement. Un dossier déjà ouvert est activé au lieu d'être rouvert.</td></tr>
	<tr><td>Glisser-déposer</td><td>Avec le bouton 2 (ou le bouton 1 dans un dossier), entre le bureau et les dossiers : un objet déposé sur un dossier ou dans la fenêtre d'un dossier y est déplacé (copié avec Ctrl, ou d'une unité à une autre) ; sur le <b>Broyeur</b>, il est supprimé après confirmation ; sur le <b>LaunchPad</b>, il y est ajouté. Comme dans le Workplace Shell, un objet programme d'un dossier du système (Jeux, Productivité, Loisirs, Système OS2-Zero…) ou un programme posé sur le bureau n'est pas un fichier du dossier : le déposer ailleurs crée un raccourci, son exécutable reste en place, et il ne peut pas être supprimé. Un glisser ne commence qu'au-delà de 10 pixels (un double clic un peu tremblé, ou la souris absolue de VirtualBox, ne déplace rien).</td></tr>
	<tr><td>Raccourcis (shadows)</td><td>Menu contextuel « Créer un raccourci » (sur le bureau), ou dépôt avec Ctrl+Maj : le raccourci (étiquette en couleur) ouvre l'objet d'origine ; le supprimer ne supprime que le raccourci. Ils sont gardés dans OS2.INI (application PMSHELL_RACCOURCIS).</td></tr>
	<tr><td>Modèles</td><td>Dossier Modèles : Dossier, Fichier de données, Fichier de commandes ; ouvrir un modèle (ou le déposer sur un dossier) crée un nouvel objet (DOSSIER, NOUVEAU.TXT, NOUVEAU.CMD, numérotés au besoin).</td></tr>
	<tr><td>Souris</td><td>Clic : sélection ; Ctrl+clic : ajouter un objet au choix ou l'en retirer ; double clic : ouvrir ; bouton 2 : menu contextuel de l'objet (Ouvrir, Ouvrir dans l'Explorateur, Modifier, Couper, Copier, Coller, Créer un raccourci ou Créer un autre, Supprimer, Renommer, Propriétés) ou du fond (Nouveau, Coller, Coller le raccourci, Sélectionner tout, Actualiser, Réorganiser, Trier, Liste des fenêtres, Informations système, Aide, Arrêt ; dans un dossier : Inverser la sélection, Dossier parent, Ouvrir dans l'Explorateur, Invite de commandes ici, Propriétés, Fermer). Clavier : Ctrl+A, Ctrl+X, Ctrl+C, Ctrl+V, Suppr, F2.</td></tr>
	<tr><td>Clavier</td><td>Flèches, Début, Fin, lettre : sélection ; Entrée : ouvrir ; Maj+F10 : menu contextuel ; Ctrl+Échap : liste des fenêtres ; F5 : actualiser ; Retour arrière : dossier parent ; Suppr : supprimer le fichier (après confirmation) ; F1 : aide ; Alt+F4 : fermer la fenêtre (sur le bureau : arrêt) ; Échap : fermer la visionneuse ou la liste des fenêtres.</td></tr>
	<tr><td>Programmes</td><td>Un programme, un fichier de commandes (COMSPEC /C) ou l'invite de commandes (COMSPEC) est lancé dans une nouvelle session plein écran (ou, pour les objets Fenêtre OS/2 et Fenêtre DOS, dans une fenêtre du bureau par PMVIOP.DLL), dans le répertoire de son dossier, et le bureau continue de s'exécuter : Ctrl+Échap y revient, la liste des fenêtres montre les sessions en cours et permet d'y retourner. Un programme de PM quitte sa session pour celle de Presentation Manager : ses fenêtres apparaissent sur le bureau, à côté des autres. Quand un programme en mode texte autre que l'invite de commandes se termine, le noyau attend une touche avant de revenir au bureau (pour lire ce qu'il a affiché).</td></tr>
	<tr><td>Visionneuse</td><td>Un fichier de données s'ouvre dans une fenêtre qui en montre les lignes (2000 au plus).</td></tr>
	<tr><td>Arrêt</td><td>Après confirmation, les fenêtres sont fermées, les fichiers écrits (DosShutdown) puis l'ordinateur est <b>mis hors tension</b> par l'ACPI (état S5) : la fenêtre de VirtualBox, de VMware ou de QEMU se ferme comme un PC qui s'éteint. Le noyau (<code>KrnDiskCtl</code> 16) trouve la table RSDP (zone EBDA ou E0000h-FFFFFh), la RSDT ou la XSDT, la FADT (registres PM1a_CNT et PM1b_CNT, SMI_CMD et ACPI_ENABLE) et l'objet <code>\_S5_</code> de la DSDT (SLP_TYPa, SLP_TYPb), passe en mode ACPI au besoin et écrit SLP_TYP et SLP_EN dans PM1a_CNT. Sur un ordinateur sans ACPI, l'écran indique que l'ordinateur peut être éteint ; <b>Ctrl+Alt+Suppr</b> redémarre l'ordinateur (le bureau le rend au noyau après l'arrêt).</td></tr>
	<tr><td>STARTUP.CMD</td><td>C:\STARTUP.CMD ou D:\STARTUP.CMD est exécuté au démarrage, avant l'affichage du bureau.</td></tr>
</table>

Pour cela, PMWIN.DLL a trois points d'entrée internes : WINSUSPENDSCREEN (1004) prête l'écran au programme lancé, WINRESUMESCREEN (1005) le rend à PM (tout est redessiné, les événements de la souris reçus entre-temps sont oubliés) et WINQUERYSCREENTAKEN (1006) dit si un programme de PM l'a pris. Les icônes sont dessinées par PMGPI.DLL sur l'espace de présentation des fenêtres ; les dossiers, menus, boîtes de message et listes sont ceux de PMWIN. Il n'y a pas de limite au nombre de fenêtres ni au nombre d'objets d'un dossier : les tables de PMSHELL grandissent à la demande (GetMem), et PMWIN.DLL gère jusqu'à 1024 fenêtres, 64 files de messages, 128 espaces de présentation et 128 minuteries. Avec <code>SET PMMODE=TEXTE</code>, le bureau s'affiche en mode texte. Pour démarrer sur la ligne de commande comme avant, mettre <code>PROTSHELL=C:\CMD.EXE</code> dans CONFIG.SYS.

Quand un programme s'arrête sur une exception (TRAP) ou, s'il est de Presentation Manager, sur une erreur d'exécution Pascal (Runtime error 200 à 217), le noyau garde le détail (KrnTaskCtl 21) et le bureau l'affiche dans une boîte <b>SYS3175</b>, comme OS/2 : programme, numéro et nom de l'exception, adresse (EIP, CR2). Sans elle, un programme de PM disparaissait sans message : l'écran texte du noyau est caché par PM, et la sortie standard d'un programme de PM n'est vue de personne.

<h3>Modes VESA et carnet « Système - Paramètres »</h3>

L'écran de Presentation Manager n'est plus limité au VGA 640 x 480 x 16 couleurs : OS/2-0 utilise le <b>BIOS VESA</b> (VBE) de la carte vidéo.

<table>
	<tr><th>Couche</th><th>Rôle</th></tr>
	<tr><td>Noyau (OS2KRNL)</td><td>Appel d'une interruption du BIOS en mode réel depuis le mode protégé : le petit programme <b>KERNEL/BIOSCALL.ASM</b> (assemblé une fois, recopié en 0000:7000) sauve CR0/CR3/CR4, la GDT et l'IDT, repasse en mode réel (pagination coupée, IVT du BIOS, PIC en 08h/70h avec les IRQ masquées), exécute INT 10h puis revient. Au démarrage, le noyau relève les modes du VBE (4F00h, 4F01h) : modes graphiques à mémoire linéaire de 640 x 480 au moins, 8 bits (palette) ou 15, 16, 24, 32 bits (couleurs directes) ; QEMU en propose 67 (VBE 3.0, 16 Mo). API <b>KrnVideo</b> : liste des modes, passage à un mode VESA (4F02h avec mémoire linéaire) ou à un mode du BIOS (retour au texte).</td></tr>
	<tr><td>VIOCALLS.DLL</td><td>VioSetMode accepte toute résolution VESA (hres, vres, bits par pel) ; VioGetMode donne l'adresse de la mémoire linéaire (buf_addr) et les octets par ligne (partial_length) ; le retour au mode texte, une fenêtre surgissante et la bascule des sessions quittent proprement le mode VESA.</td></tr>
	<tr><td>PMWIN.DLL, PMGPI.DLL</td><td>Dessin dans la mémoire linéaire en 8, 15, 16, 24 ou 32 bits par pel (remplissages par REP STOS, défilement par REP MOVS, pointeur, curseur, texte) ; les bitmaps gardent leurs couleurs RVB ; PMGPI dessine sur l'écran VESA (cible TG_LFB). La résolution se choisit par <code>SET PMRESOLUTION=1024x768x32</code> dans CONFIG.SYS, par OS2.INI (PM_Display, RESOLUTION) ou à chaud par WINSETSCREENMODE (ordinal interne 1007) : les fenêtres sont ramenées dans l'écran et tout est redessiné ; le LaunchPad se replace.</td></tr>
	<tr><td>PMSHELL.EXE</td><td>Carnet <b>Système - Paramètres</b> (Système OS2-Zero → Configuration du système → Système, Souris, Couleurs du bureau, Langue ou Pays ; ou le menu du bureau « Paramètres du système... ») : reliure à spirale et onglets comme sous Warp 3.</td></tr>
</table>

<table>
	<tr><th>Onglet</th><th>Réglages</th></tr>
	<tr><td>Écran</td><td>Écran choisi (VESA, version du VBE, mémoire) ; liste des résolutions « largeur x hauteur x nombre de couleurs » (VGA 640 x 480 x 16 et tous les modes VESA de la carte, jusqu'à 16 777 216 couleurs) ; fréquence de balayage ; Appliquer (changement immédiat, puis « La conserver ? »), Annuler, Par défaut (640 x 480 en mémoire linéaire), Capacités.</td></tr>
	<tr><td>Confirmations</td><td>Demander une confirmation avant de supprimer un dossier, un fichier ou un raccourci, avant l'arrêt du système.</td></tr>
	<tr><td>Titre</td><td>Objet de même nom : ajouter un numéro ou avertir sans créer l'objet.</td></tr>
	<tr><td>Fenêtre</td><td>Objet déjà ouvert : afficher la fenêtre existante ou en ouvrir une nouvelle.</td></tr>
	<tr><td>Entrée</td><td>Délai du double clic, boutons de la souris inversés (gaucher : SV_SWAPBUTTON, géré par PMWIN).</td></tr>
	<tr><td>Logo</td><td>Logo au démarrage du bureau : aucun, 3 ou 5 secondes, jusqu'à un clic.</td></tr>
	<tr><td>Général</td><td>Couleur du fond du bureau (16 couleurs).</td></tr>
	<tr><td>Langue</td><td>Langue des programmes (<code>SET LANGUAGE=</code> de CONFIG.SYS et environnement du système) : français, anglais, allemand, espagnol, italien, albanais, portugais, suédois, danois, japonais (romaji). Aussi par l'objet Langue de Configuration du système.</td></tr>
</table>

Les réglages sont gardés dans OS2.INI (application PMSHELL). Le programme <b>DLL/TESTVIO.PAS</b> vérifie les modes VESA (800 x 600 x 256 et 1024 x 768 x 32 bits : pels de la mémoire linéaire, retour au texte) ; TESTGPI et TESTWIN passent aussi en 1024 x 768 x 32 bits. Une correction d'OS2PC a accompagné ce travail : dans les blocs asm, STOSW, MOVSW, LODSW, SCASW et CMPSW (avec ou sans REP) sont maintenant de vraies instructions sur des mots de 16 bits (préfixe 66h) au lieu de devenir STOSD, MOVSD...

<img width="640" height="480" alt="OS/2-0 en 1024 x 768 x 16 millions de couleurs : carnet Système - Paramètres, onglet Écran (résolutions VESA)" src="IMAGE/PARAMETRES.png" />

<h3>Carnet « Souris - Paramètres »</h3>

L'objet <b>Souris</b> (Système OS2-Zero → Configuration du système) ouvre le carnet de la souris de Warp 3, dont chaque réglage agit tout de suite et est gardé dans OS2.INI (application PMSHELL) :

<img width="640" height="480" alt="OS/2-0 : carnet Souris - Paramètres, onglet Minutage (zone d'essai du double clic réussie)" src="IMAGE/SOURIS.png" />

<table>
	<tr><th>Onglet</th><th>Réglages</th></tr>
	<tr><td>Minutage</td><td>Double clic : curseur de Lent à Rapide (1000 à 200 ms, SV_DBLCLKTIME) et <b>zone d'essai</b> qui change de couleur quand le double clic est reconnu ; vitesse de déplacement : curseur de Lent à Rapide (facteurs d'échelle et seuils d'accélération de MOUCALLS.DLL : MouSetScaleFact, MouSetThreshold) ; Annuler, Par défaut, Aide. Les curseurs se glissent à la souris ou s'avancent par leurs flèches.</td></tr>
	<tr><td>Configuration</td><td>Droitier ou gaucher (boutons 1 et 2 inversés par PMWIN : SV_SWAPBUTTON), avec le dessin de la souris.</td></tr>
	<tr><td>Affectations</td><td>Liste des fenêtres : clic du bouton 3 (milieu), double clic du bouton 1 sur le fond du bureau, ou aucun ; menus contextuels : clic du bouton 2 ou Maj + clic du bouton 1 ; glisser-déposer : bouton 2 (et 1) ou bouton 1 seulement.</td></tr>
	<tr><td>Pointeurs</td><td>Taille normale (16 x 16) ou grande (32 x 32), blanc à bord noir ou noir à bord blanc, avec un aperçu (PMWIN : WINSETPOINTERSTYLE, ordinal interne 1009).</td></tr>
	<tr><td>Comète</td><td>Pointeur comète : une traînée d'images grises suit le pointeur et s'efface quand la souris s'arrête ; longueur de la traînée (1 à 6).</td></tr>
	<tr><td>Général</td><td>Titre de l'objet (renomme l'objet et le carnet) ; souris détectée (nombre de boutons) et réglages courants.</td></tr>
</table>

Le pointeur de PMWIN est maintenant fait de « lutins » : les pels qu'ils couvrent sont gardés (valeur du périphérique en mémoire linéaire, couleur sur les plans du VGA) et rendus dans l'ordre inverse du dessin, ce qui permet la grande taille et la traînée.

<h3>Carnet « Pays - Paramètres »</h3>

L'objet <b>Pays</b> de Configuration du système (Système OS2-Zero → Configuration du système → Pays) ouvre le carnet « Pays - Paramètres » de Warp 3 : reliure à spirale, onglets, boutons Annuler (valeurs à l'ouverture du carnet), Par défaut (valeurs du pays) et Aide, et un exemple mis à jour à chaque changement.

<img width="640" height="480" alt="OS/2-0 : carnet Pays - Paramètres, onglet Pays" src="IMAGE/PAYS.png" />

<table>
	<tr><th>Onglet</th><th>Réglages</th></tr>
	<tr><td>Pays</td><td>Pays (liste déroulante : États-Unis, Canada, Amérique latine, Pays-Bas, Belgique, France, Espagne, Italie, Suisse, Royaume-Uni, Danemark, Suède, Norvège, Allemagne, Brésil, Australie, Japon, Portugal, Albanie, Finlande) : tous les formats prennent les valeurs du pays (DosQueryCtryInfo), la ligne <code>COUNTRY=</code> de CONFIG.SYS et la variable <code>COUNTRY</code> de l'environnement changent ; mesures (métriques ou anglo-saxonnes) ; séparateur de liste.</td></tr>
	<tr><td>Heure</td><td>12 ou 24 heures, textes avant midi et après midi (AM, PM), séparateur.</td></tr>
	<tr><td>Date</td><td>Ordre (mois-jour-année, jour-mois-année, année-mois-jour), séparateur.</td></tr>
	<tr><td>Nombres</td><td>Séparateurs des milliers et des décimales, nombre de décimales, zéro avant la virgule, symbole monétaire et sa position (avant ou après le montant, avec ou sans espace).</td></tr>
	<tr><td>Général</td><td>Titre de l'objet.</td></tr>
</table>

Les valeurs sont gardées dans OS2.INI, application <code>PM_National</code>, sous les clés d'OS/2 (<code>iCountry</code>, <code>iMeasurement</code>, <code>sList</code>, <code>iTime</code>, <code>s1159</code>, <code>s2359</code>, <code>sTime</code>, <code>iDate</code>, <code>sDate</code>, <code>sThousand</code>, <code>sDecimal</code>, <code>iDigits</code>, <code>iLzero</code>, <code>sCurrency</code>, <code>iCurrency</code>), que les programmes de Presentation Manager lisent par PrfQueryProfileString. Le noyau met la ligne <code>COUNTRY=</code> de CONFIG.SYS dans la variable <code>COUNTRY</code> ; DOSCALLS.DLL la relit à chaque DosQueryCtryInfo (le changement de pays vaut tout de suite) et connaît maintenant les 20 pays de la liste (NLS.DLL : Albanie ajoutée). Les champs combinés de PMWIN (classe <code>WC_COMBOBOX</code>) déroulent maintenant leur liste au clic : choix au clic ou par Entrée, fermeture par un clic ailleurs.

<h3>Loisirs : Astromancie (APPS/ASTROMAN.PAS) et Onirologie (APPS/REVES.PAS)</h3>

Le dossier <b>Loisirs</b> du bureau contient deux applications portées du dépôt <b>Mystix</b> (Turbo Pascal 7 et Free Pascal, BGI en 640 x 480 x 16 couleurs) vers Presentation Manager : <b>Astromancie</b>, logiciel interactif d'interprétation de l'astrologie (clone graphique du logiciel URRIS de 1985), et <b>Onirologie</b>, interprète de rêves. Comme les autres applications, leurs sources sont dans le dossier <b>APPS</b> du dépôt, chacune en un seul fichier (moteur, textes d'interprétation, dictionnaire et interface). Le moteur d'origine est conservé tel quel ; ce qui change pour OS/2 :

<table>
	<tr><th>Élément</th><th>OS/2-0</th></tr>
	<tr><td>Fenêtre</td><td>Fenêtre de Presentation Manager : barre de titre (nom de la personne, titre du rêve), menu système, barre de menus d'OS/2 construite à partir des tables de menus d'origine dans la langue choisie (F10, Alt + lettre, souris ; raccourcis F1 à F9 et Alt+X affichés). La fenêtre tient dans un écran de 640 x 480 (32 lignes de texte par page au lieu de 34).</td></tr>
	<tr><td>Pages</td><td>Pages de texte, éditeur du récit et graphiques sur fond blanc, avec les couleurs d'origine assombries pour rester lisibles ; barre d'information et barre d'état grises ; barre de défilement d'OS/2 (flèches et pages à la souris). La carte du ciel et les pages d'accueil gardent leur ciel étoilé.</td></tr>
	<tr><td>Dialogues</td><td>Boîtes de dialogue, boutons, zones de saisie et listes dans le style d'OS/2 ; les messages et les questions (Oui/Non) passent par <code>WinMessageBox</code>.</td></tr>
	<tr><td>Menus</td><td>Astromancie : les choix qui demandent un thème sont grisés tant qu'aucun horoscope n'est ouvert. Onirologie : Surligner est un choix coché.</td></tr>
</table>

<img width="640" height="480" alt="Le dossier Loisirs du bureau : Astromancie et Onirologie" src="IMAGE/LOISIRS.png" />

<b>Astromancie</b> (ASTROMAN.EXE) : nouvel horoscope (nom, date et heure de naissance, pays, état, ville : les coordonnées et le décalage horaire sont retrouvés dans l'atlas intégré), calepin des personnes (ASTROMAN.CAL), thème natal (planètes, signes, maisons, mots-clés, planète dominante, ascendant), maisons, carte du ciel (roue du zodiaque, aspects, planètes du jour sur l'anneau extérieur), détail d'une planète ou d'une maison, thème du jour, prévisions, tarot astrologique, comparaison de deux thèmes, exportation de la page (ASTROMAN.TXT), guide ; cinq langues (variable <code>LANGUAGE</code> : FR, EN, DE, ES, IT).

<table>
	<tr>
		<td align="center"><img src="IMAGE/ASTROMANCIE.png" width="400" alt="Astromancie : thème natal"><br><i>Thème natal (15/03/1970, 14 h 30, Paris)</i></td>
		<td align="center"><img src="IMAGE/ASTROMANCIE_CARTE.png" width="400" alt="Astromancie : carte du ciel"><br><i>Carte du ciel (F7)</i></td>
	</tr>
</table>

<b>Onirologie</b> (REVES.EXE) : éditeur du récit (accents par Tab, mots-clés surlignés : symboles, émotions positives et négatives), propriétés du rêve (titre, date, rêveur, humeur au réveil, langue du récit, rêve récurrent ou lucide), analyse par un dictionnaire intégré de 442 symboles et 17 831 mots-clés en cinq langues (détection de la langue), sens du rêve, rapport complet, symboles, tonalité et émotions (camembert, jauge, évolution au fil du récit), thèmes et domaines de vie, classification, archétypes, dictionnaire (parcourir, chercher, par catégorie), journal des rêves (REVES.JNL) et ses statistiques, importation et exportation de textes. <code>REVES récit.txt</code> ouvre un récit dans l'éditeur ; le CD-ROM contient l'exemple <b>REVE.TXT</b>.

<table>
	<tr>
		<td align="center"><img src="IMAGE/ONIROLOGIE.png" width="400" alt="Onirologie : éditeur du récit"><br><i>Le récit, mots-clés surlignés</i></td>
		<td align="center"><img src="IMAGE/ONIROLOGIE_TONALITE.png" width="400" alt="Onirologie : tonalité et émotions"><br><i>Tonalité et émotions (F7)</i></td>
	</tr>
</table>

La couche d'OS/2 de chaque programme dessine dans une image en mémoire de 640 x 480 (les routines de l'unité Graph utilisées sont réécrites : traits, rectangles, cercles, arcs, secteurs, texte agrandi), montrée dans la fenêtre par <code>GpiDrawBits</code> ; la file de messages de PM alimente la boucle d'origine (touches, clics, choix des menus). Dans OS2PC, chaque élément d'un tableau de <code>String[n]</code> occupe 256 octets : les 17 831 mots-clés et les 3 872 lignes de texte d'Onirologie sont regroupés dans des chaînes de 200 caractères, indexées au démarrage (REVES.EXE passe de 6,7 Mo à 1,7 Mo, sous la limite de 4 Mo de l'image d'un programme). Le portage a été vérifié par les modes texte d'origine : <code>ASTROMAN /TEST</code> (deux thèmes : Paris 1970 et Montréal 1985) et <code>REVES /TEST</code> et <code>/RAPPORT</code> donnent exactement les mêmes lignes que les programmes d'origine compilés par Free Pascal sous Linux. Ce travail a corrigé trois défauts d'OS2PC, valables pour tous les programmes : une fonction qui rend un <code>Single</code> effaçait 8 octets au lieu de 4 en commençant (l'EBP sauvé de l'appelant était remis à zéro) ; un paramètre <code>Integer</code>, <code>Word</code> ou <code>Byte</code> passé par valeur et modifié dans la procédure (<code>A := A + 360</code>) n'était réécrit que sur 2 octets mais relu sur 4 ; <code>Read(F, S)</code> sur un fichier texte lisait toute la ligne au lieu de s'arrêter avant la fin de ligne, comme Turbo Pascal.

<h3>Loisirs : Générateur de mots croisés (APPS/CROSSGEN.PAS)</h3>

Le dossier <b>Loisirs</b> contient aussi le <b>Générateur de mots croisés</b> (CROSSGEN.EXE, icône d'une petite grille), l'interface graphique de la commande <b>CROSSGEN.PAS</b> du dépôt <b>VIE</b> (<a href="https://github.com/gladir/vie">gladir/vie</a>), avec les menus et l'apparence d'OS/2 : fenêtre de Presentation Manager à bordure de taille, menus déroulants d'OS/2 (<b>Fichier</b>, <b>Mots</b>, <b>Grille</b>, <b>Affichage</b>, <b>Jeu</b>, <b>Options</b>, <b>?</b>), menus contextuels du bouton 2, boîtes de dialogue d'OS/2 (zones de saisie, cases à cocher, listes déroulantes), barre d'outils et barre d'état. Un seul fichier source, APPS/CROSSGEN.PAS, compilé par OS2PC, sans dépendance externe ; le moteur est celui de CROSSGEN (liste de mots, plusieurs essais aléatoires, la meilleure grille est gardée : le plus de mots placés, puis le plus de croisements, puis la plus petite surface).

<img width="1024" height="768" alt="OS/2-0 : Générateur de mots croisés, la grille de la liste intégrée en cours de remplissage, les définitions à droite" src="IMAGE/CROSSGEN.png" />

<ul>
	<li><b>L'aperçu de la grille</b> est toujours affiché, sur une feuille blanche : cases noires, cases numérotées, grille à remplir ou <b>solution</b> (F9, bouton Solution). On peut la remplir : un clic sur une case (un second clic, ou Espace, change de sens), les lettres au clavier, Tab pour le mot suivant ; le mot et sa définition sont surlignés ; <b>Vérifier</b> (F8) marque les lettres fausses en rouge (« Bravo ! » quand tout est juste) ; Révéler la lettre, Révéler le mot, Effacer mes réponses.</li>
	<li><b>À droite</b>, l'onglet <b>Définitions</b> (Horizontalement, Verticalement ; un clic mène au mot) et l'onglet <b>Mots</b> : la liste, avec un crochet vert pour chaque mot placé, un X rouge pour ceux qui n'ont pas trouvé de place et un trait pour ceux que la longueur ou la taille de la grille écarte ; Ajouter, Modifier, Supprimer.</li>
	<li><b>La barre d'outils</b> : nouvelle liste (la liste intégrée), ouvrir une liste de mots, enregistrer la liste, exporter, <b>Générer</b> (F5, nouvelle graine), même graine (Maj+F5), <b>Solution</b>, vérifier, effacer les réponses, ajouter des mots, paramètres (F6), aide.</li>
	<li><b>Fichier de mots</b> : un mot par ligne, avec un indice facultatif (<code>MOT;indice</code> ou une tabulation ; les lignes qui commencent par ; ou # sont ignorées), en UTF-8, Latin-1, CP437 ou CP850 ; les mots sont mis en majuscules sans accents (ÉLÉPHANT devient ELEPHANT). La liste modifiée s'enregistre en CP850.</li>
</ul>

<img width="1024" height="768" alt="OS/2-0 : Générateur de mots croisés, la solution et l'onglet Mots (crochets verts et X rouges)" src="IMAGE/CROSSGEN_SOLUTION.png" />

Chaque option de la commande CROSSGEN a son menu ou sa boîte de dialogue :

<table>
	<tr><th>Option de CROSSGEN</th><th>Dans la fenêtre</th></tr>
	<tr><td><code>fichier</code>, <code>/F</code></td><td>Fichier → Ouvrir une liste de mots (Ctrl+O), avec la liste des fichiers .TXT et .LST</td></tr>
	<tr><td><code>/E:m1,m2=indice</code>, mots en paramètres</td><td>Mots → Ajouter des mots (Ins), Ajouter un mot et son indice</td></tr>
	<tr><td><code>/W</code>, <code>/HEIGHT</code>, <code>/SIZE</code></td><td>Grille → Taille (9 x 9 à 25 x 25, Personnalisée), Paramètres</td></tr>
	<tr><td><code>/N</code>, <code>/MIN</code>, <code>/MAX</code>, <code>/T</code>, <code>/S</code>, <code>/I</code></td><td>Grille → Paramètres de génération (F6), Grille → Graine</td></tr>
	<tr><td><code>/ORDER</code>, <code>/FULL</code></td><td>Grille → Ordre des mots (longs d'abord, courts d'abord, aléatoire, ordre de la liste), Garder toute la grille</td></tr>
	<tr><td><code>/A</code>, <code>/SOLONLY</code>, <code>/NOGRID</code>, <code>/NOCLUE</code>, <code>/FMT</code>, <code>/OUT</code>, <code>/G</code>, <code>/BLOCK</code>, <code>/EMPTY</code>, <code>/LC</code></td><td>Fichier → Exporter la grille (Ctrl+E) : texte, page Web (HTML en UTF-8) ou CSV ; Exporter rapidement ; Copier la grille (texte) dans le presse-papiers</td></tr>
	<tr><td><code>/CP437</code></td><td>Mots → Encodage des fichiers de mots (Automatique, CP437, CP850)</td></tr>
	<tr><td><code>/LANG</code></td><td>Options → Langue des grilles : français, anglais, allemand, espagnol, italien (titres, définitions par défaut et liste intégrée)</td></tr>
	<tr><td><code>/ALL</code>, <code>/Q</code>, <code>/V</code></td><td>Options → Avertir si des mots ne sont pas placés, Résumé après chaque génération ; Grille → Détail des essais, Statistiques</td></tr>
</table>

<img width="1024" height="768" alt="OS/2-0 : Générateur de mots croisés, les paramètres de génération" src="IMAGE/CROSSGEN_PARAMS.png" />

Les mêmes options sont acceptées en paramètres ; avec <code>/OUT:fichier</code>, la grille est générée et écrite sans ouvrir de fenêtre, comme la commande d'origine (par exemple <code>CROSSGEN MOTS.TXT /S:42 /A /FMT:HTML /OUT:D:\GRILLE.HTM</code>). Le hasard est un générateur pseudo-aléatoire propre au programme : une même graine redonne exactement la même grille. La police de Presentation Manager n'ayant pas les lettres accentuées de CP850 au-delà du code 175 (È, Ê, Î...), la liste les montre à l'écran par leur lettre de base, sans changer le texte enregistré.

<img width="1024" height="768" alt="Le dossier Loisirs du bureau : Astromancie, Onirologie et le Générateur de mots croisés" src="IMAGE/CROSSGEN_LOISIRS.png" />

<h3>Loisirs : Générateur de Sodoku (APPS/GSODOKU.PAS)</h3>

Le dossier <b>Loisirs</b> contient aussi le <b>Générateur de Sodoku</b> (GSODOKU.EXE, icône d'une petite grille 9 x 9), l'interface graphique de la commande <b>GSODOKU.PAS</b> du dépôt <b>VIE</b> (<a href="https://github.com/gladir/vie">gladir/vie</a>) et de sa compagne <b>SSODOKU</b> (résolution d'un fichier .SDK), avec les menus et l'apparence d'OS/2 : fenêtre de Presentation Manager à bordure de taille, menus déroulants d'OS/2 (<b>Fichier</b>, <b>Grille</b>, <b>Jeu</b>, <b>Affichage</b>, <b>Options</b>, <b>?</b>), menu contextuel du bouton 2, boîtes de dialogue d'OS/2, barre d'outils avec bulles d'aide et barre d'état. Un seul fichier source, APPS/GSODOKU.PAS, compilé par OS2PC, sans dépendance externe.

<img width="1024" height="768" alt="OS/2-0 : Générateur de Sodoku, une partie en cours : chiffres donnés en noir, saisis en bleu, un chiffre faux en rouge après Vérifier, des notes au crayon" src="IMAGE/GSODOKU.png" />

<ul>
	<li><b>L'aperçu de la grille</b> est toujours affiché, sur une feuille blanche, avec les traits épais des carrés 3 x 3 : chiffres donnés en noir, chiffres saisis en bleu, chiffres faux en rouge après <b>Vérifier</b> (F8), <b>solution</b> en vert (F9, bouton Solution). La ligne, la colonne et le carré de la case courante sont grisés, et les cases qui portent le même chiffre sont surlignées.</li>
	<li><b>Jouer</b> : un clic sur une case (ou les flèches), les chiffres au clavier ou sur le <b>pavé</b> à droite (chaque bouton indique combien il reste de ce chiffre), Effacer (Suppr, 0), <b>Notes</b> au crayon (N : jusqu'à neuf petits chiffres par case, Notes automatiques), Indice (H), Annuler (Ctrl+Z), Recommencer, Effacer mes réponses ; « Bravo ! » quand la grille est juste.</li>
	<li><b>À droite</b>, le panneau <b>Partie</b> : niveau, cases données, cases à remplir, erreurs vérifiées, indices, temps, graine (et nombre d'essais avec /SHOWTRY), barre de progression ; puis le pavé et les règles en vigueur.</li>
	<li><b>La barre d'outils</b> : nouvelle grille, ouvrir un fichier .SDK, enregistrer, exporter, <b>Générer</b> (F5, nouvelle graine ; Maj+F5 : même graine), <b>Résoudre</b> (F7), <b>Solution</b> (F9), vérifier, indice, notes, annuler, paramètres (F6), aide.</li>
	<li><b>Fichiers .SDK</b> : neuf lignes de neuf caractères, un chiffre de 1 à 9 ou un autre caractère (point, espace, 0) pour une case vide ; les lignes « 5 3 4 ... » de la sortie de GSODOKU sont aussi lues, celles qui commencent par ; ou # sont ignorées. <b>Grille → Saisir une grille</b> permet d'entrer une grille à la main (d'un journal, par exemple) puis de la résoudre ou de la jouer.</li>
</ul>

<img width="1024" height="768" alt="OS/2-0 : Générateur de Sodoku, la solution affichée en vert" src="IMAGE/GSODOKU_SOLUTION.png" />

Chaque paramètre de GSODOKU (et de SSODOKU) a son menu ou sa boîte de dialogue :

<table>
	<tr><th>Paramètre</th><th>Dans la fenêtre</th></tr>
	<tr><td><code>GSODOKU</code> (grille 9 x 9 complète)</td><td>Grille → Régénérer (F5), bouton Générer ; Niveau (Facile 40, Moyen 32, Difficile 27, Expert 23 cases données, Personnalisé) pour la grille à jouer</td></tr>
	<tr><td>Méthode d'origine de GSODOKU (lignes et colonnes sans les carrés)</td><td>Options → Règle des carrés 3 x 3 : décochée, la grille est faite par l'algorithme d'origine, essai par essai (carré latin, comme GSODOKU) ; Paramètres → Essais de la méthode d'origine</td></tr>
	<tr><td><code>/SHOWTRY</code></td><td>Options → Afficher le nombre d'essais : le panneau et le Détail de la génération donnent le nombre d'essais (« Nombre d'essaie », comme l'original)</td></tr>
	<tr><td><code>SSODOKU fichier.SDK</code></td><td>Fichier → Ouvrir (Ctrl+O), puis Grille → Résoudre (F7) : exacte (retour arrière) ou par essais aléatoires comme SSODOKU (Paramètres → Résolution, nombre d'essais) ; le nombre de solutions est indiqué</td></tr>
	<tr><td>Sortie texte de GSODOKU</td><td>Fichier → Enregistrer (.SDK), Enregistrer la solution, Exporter (texte ou page Web, avec ou sans solution), Copier la grille dans le presse-papiers</td></tr>
	<tr><td>Hasard (<code>Randomize</code>)</td><td>Grille → Graine (graine fixe ou au hasard), Paramètres → Graine fixe ; Solution unique et Cases retirées en symétrie centrale (Options)</td></tr>
</table>

<img width="1024" height="768" alt="OS/2-0 : Générateur de Sodoku, la boîte Paramètres" src="IMAGE/GSODOKU_PARAMS.png" />

Les mêmes options sont acceptées en paramètres : <code>GSODOKU [fichier.SDK] [/SHOWTRY] [/S:graine] [/LEVEL:F|M|D|E|n] [/CLASSIC] [/TRY:n] [/SOLVE] [/SSODOKU] [/PUZZLE] [/OUT:fichier]</code>. Avec <code>/OUT:fichier</code>, rien ne s'affiche : la grille complète est écrite comme par la commande d'origine (« 5 3 4 6 ... », précédée de « Nombre d'essaie : n » avec /SHOWTRY), la solution d'un fichier .SDK avec <code>/SOLVE</code> (comme SSODOKU), ou une grille à jouer en .SDK avec <code>/PUZZLE</code> (par exemple <code>GSODOKU /PUZZLE /LEVEL:D /S:42 /OUT:D:\GRILLE.SDK</code>). Le hasard est un générateur pseudo-aléatoire propre au programme : une même graine redonne exactement la même grille.

<img width="1024" height="768" alt="Le dossier Loisirs du bureau : Astromancie, Onirologie, le Générateur de mots croisés et le Générateur de Sodoku" src="IMAGE/GSODOKU_LOISIRS.png" />

<h3>Loisirs : Générateur de labyrinthe (APPS/MAKEMAZE.PAS)</h3>

Le dossier <b>Loisirs</b> contient aussi le <b>Générateur de labyrinthe</b> (MAKEMAZE.EXE, icône d'un petit labyrinthe traversé par son chemin), l'interface graphique de la commande <b>MAKEMAZE.PAS</b> du dépôt <b>VIE</b> (<a href="https://github.com/gladir/vie">gladir/vie</a>), avec les menus et l'apparence d'OS/2 : fenêtre de Presentation Manager à bordure de taille, menus déroulants d'OS/2 (<b>Fichier</b>, <b>Labyrinthe</b>, <b>Jeu</b>, <b>Affichage</b>, <b>Options</b>, <b>?</b>), menu contextuel du bouton 2, boîtes de dialogue d'OS/2, barre d'outils avec bulles d'aide et barre d'état. Un seul fichier source, APPS/MAKEMAZE.PAS, compilé par OS2PC, sans dépendance externe. Le moteur est celui de MAKEMAZE : les cellules frontières, les branches d'au plus <code>/MAXBRANCH</code> cases et la grille de 640 / n x 350 / n cases (l'écran graphique de l'original, au plus 200 x 109). La résolution est aussi celle de MAKEMAZE : on longe les murs, et le bit 7 de chaque case marque le chemin, ce qui efface les impasses.

<img width="1024" height="768" alt="OS/2-0 : Générateur de labyrinthe, une partie en cours : le chemin parcouru en bleu, les cases visitées en gris, un indice en rose" src="IMAGE/MAKEMAZE.png" />

<ul>
	<li><b>L'aperçu du labyrinthe</b> est toujours affiché, sur une feuille blanche : entrée (flèche verte) à gauche, sortie (flèche rouge) à droite. On y voit le chemin parcouru, les cases visitées, l'indice et la <b>solution</b> (F9, bouton Solution). <b>Résoudre</b> (F7) anime la résolution de MAKEMAZE : le chemin avance le long des murs et les impasses s'effacent. Avec <b>Animer la construction</b>, on voit les murs tomber un à un comme avec <code>/SHOWGRAPH</code>.</li>
	<li><b>Jouer</b> se fait comme la résolution à la main de l'original :
		<ul>
			<li>les flèches, WASD, ZQSD ou IJKM, le pavé de direction à droite, ou un clic sur une case du même couloir ;</li>
			<li>Maj+flèche court jusqu'au prochain carrefour ;</li>
			<li>Retour arrière revient d'un pas, H donne un indice (les 8 prochaines cases), X abandonne (comme dans MAKEMAZE, la solution s'affiche) et Ctrl+R fait recommencer.</li>
		</ul>
	« Bravo » donne le nombre de déplacements, le chemin le plus court et l'efficacité.</li>
	<li><b>À droite</b>, deux panneaux :
		<ul>
			<li><b>Labyrinthe</b> : dimensions, taille des cases, branche maximale, graine, longueur de la solution, culs-de-sac ;</li>
			<li><b>Partie</b> : déplacements, temps, indices, distance à la sortie et barre de progression.</li>
		</ul>
	</li>
	<li><b>La barre d'outils</b> : nouveau, ouvrir, enregistrer, exporter, <b>Générer</b> (F5, nouvelle graine ; Maj+F5 : même graine), <b>Solution</b> (F9), résoudre (F7), indice, retour, recommencer, paramètres (F6), aide.</li>
	<li><b>Styles</b> : papier (noir sur blanc), d'origine (murs verts sur fond noir et chemin blanc, les couleurs de MAKEMAZE), plan d'architecte (blanc sur bleu).</li>
</ul>

<img width="1024" height="768" alt="OS/2-0 : Générateur de labyrinthe, la solution dans le style d'origine de MAKEMAZE (murs verts sur fond noir)" src="IMAGE/MAKEMAZE_SOLUTION.png" />

Chaque paramètre de MAKEMAZE a son menu ou sa boîte de dialogue :

<table>
	<tr><th>Paramètre de MAKEMAZE</th><th>Dans la fenêtre</th></tr>
	<tr><td><code>/WIDTH=largeur</code> (2 à 95)</td><td>Labyrinthe → Difficulté : très facile (13 x 7), facile (19 x 10), moyen (39 x 21), difficile (79 x 43), expert (159 x 87), extrême (200 x 109) ; Paramètres → Taille des cases ; Dimensions personnalisées (2 x 2 à 200 x 109)</td></tr>
	<tr><td><code>/MAXBRANCH=branche</code></td><td>Labyrinthe → Branche maximale : illimitée (défaut de MAKEMAZE), 1 (facile), 5, 10, 25, 50 (difficile), Autre</td></tr>
	<tr><td><code>/SOLVE</code></td><td>Options → Afficher immédiatement la solution ; Jeu → Résoudre (F7, animé) ; Affichage → Solution (F9)</td></tr>
	<tr><td><code>/SHOWGRAPH</code></td><td>Options → Animer la construction (la fenêtre est l'écran graphique)</td></tr>
	<tr><td><code>/FILE:fichier</code></td><td>Fichier → Enregistrer sous : le texte de MAKEMAZE (3 x 3 caractères par case, points du chemin avec la solution) ; Fichier → Ouvrir le relit</td></tr>
	<tr><td><code>/SAVECSV:fichier</code></td><td>Fichier → Enregistrer en CSV : les drapeaux de chaque case (murs, type de cellule, bit 7 du chemin) ; Fichier → Ouvrir le relit</td></tr>
	<tr><td>Résolution à la main (flèches, IJKM, WASD, X)</td><td>Le jeu : clavier, pavé de direction, souris</td></tr>
</table>

<img width="1024" height="768" alt="OS/2-0 : Générateur de labyrinthe, la boîte Paramètres" src="IMAGE/MAKEMAZE_PARAMS.png" />

Fichier → Exporter écrit aussi un <b>texte compact</b> (un caractère par mur ou par case), une <b>page Web</b> ou une <b>image BMP</b>, avec ou sans la solution. Fichier → Copier met le texte compact dans le presse-papiers. Options → Ouvrir l'entrée et la sortie dans le fichier texte perce le bord du fichier à l'entrée et à la sortie, pour qu'on les retrouve en l'ouvrant. Décochée, le fichier est exactement celui de MAKEMAZE.

Les mêmes options sont acceptées en paramètres : <code>MAKEMAZE [fichier] [/SHOWGRAPH] [/WIDTH=largeur] [/MAXBRANCH=branche] [/SOLVE] [/FILE:fichier] [/SAVECSV:fichier] [/S:graine] [/SIZE:LxH] [/TEXT:fichier] [/HTML:fichier] [/BMP:fichier]</code>. Avec <code>/FILE</code> ou <code>/SAVECSV</code>, le labyrinthe est écrit sans fenêtre, comme la commande d'origine (par exemple <code>MAKEMAZE /WIDTH=16 /SOLVE /FILE:D:\LABY.TXT</code>). Avec <code>/SHOWGRAPH</code> en plus, la fenêtre s'ouvre ensuite et montre sa construction. Le hasard est un générateur pseudo-aléatoire propre au programme : une même graine redonne exactement le même labyrinthe. Sans <code>/WIDTH</code>, la taille des cases est 16 (MAKEMAZE la demandait au clavier).

<img width="1024" height="768" alt="Le dossier Loisirs du bureau : Astromancie, Onirologie, le Générateur de mots croisés, le Générateur de Sodoku et le Générateur de labyrinthe" src="IMAGE/MAKEMAZE_LOISIRS.png" />

<h3>Loisirs : Générateur de Fractal (APPS/FRACTAL.PAS)</h3>

Le dossier <b>Loisirs</b> contient aussi le <b>Générateur de Fractal</b> (FRACTAL.EXE, icône d'un petit ensemble de Mandelbrot). Il a les menus et l'apparence d'OS/2 : fenêtre de Presentation Manager à bordure de taille, menus déroulants d'OS/2 (<b>Fichier</b>, <b>Fractale</b>, <b>Affichage</b>, <b>Options</b>, <b>?</b>), menus contextuels du bouton 2, boîtes de dialogue d'OS/2, barre d'outils avec bulles d'aide et barre d'état. Un seul fichier source, APPS/FRACTAL.PAS, compilé par OS2PC, sans dépendance externe.

<img width="1024" height="768" alt="OS/2-0 : Générateur de Fractal, la vallée des hippocampes de l'ensemble de Mandelbrot, la liste des fractales à gauche et les propriétés à droite" src="IMAGE/FRACTAL.png" />

<ul>
	<li><b>À gauche, la liste des fractales prédéfinies</b>, chacune avec une miniature calculée au démarrage, en quatre familles :
		<ul>
			<li><b>Temps d'échappement</b> : Mandelbrot, Julia, Burning Ship, Tricorne, Multibrot, Newton (z<sup>n</sup> = 1, une couleur par racine), Phoenix ;</li>
			<li><b>Fonctions itérées (IFS)</b> : fougère de Barnsley, triangle et tapis de Sierpinski, courbe du dragon, courbe de Lévy ;</li>
			<li><b>Courbes et arbres</b> : flocon de Koch (angle réglable), courbe de Hilbert, arbre fractal, arbre de Pythagore ;</li>
			<li><b>Attracteurs étranges</b> : Lorenz, Clifford.</li>
		</ul>
	</li>
	<li><b>Au centre, l'aperçu</b>, toujours affiché et calculé par étapes (un aperçu grossier, puis l'image précise, avec une barre de progression ; Échap arrête le calcul). Un clic agrandit autour du point, Maj+clic éloigne, et un rectangle tracé à la souris devient la vue. Le bouton 2 ouvre un menu : centrer, vue initiale, <b>ensemble de Julia de ce point</b> (depuis Mandelbrot, Multibrot, Burning Ship ou Tricorne). Les flèches déplacent la vue, + et − font le zoom. Les coordonnées du pointeur s'affichent dans la barre d'état.</li>
	<li><b>À droite, les propriétés</b> de la fractale choisie, dans une grille. Un clic choisit une ligne, un double clic (ou Entrée) la modifie dans une boîte de dialogue. <b>Propriétés</b> (F6) les montre toutes dans une seule boîte, et <b>Par défaut</b> remet les valeurs initiales. Sous la grille, la formule et le détail du calcul (taille, temps, part de l'intérieur, itérations moyennes ou nombre de points).</li>
	<li><b>La barre d'outils</b> : nouveau (valeurs initiales), ouvrir et enregistrer les paramètres (.FRC), exporter l'image (BMP), <b>Générer</b> (F5), arrêter, zoom avant, zoom arrière, vue initiale, axes et coordonnées, <b>couleurs animées</b>, propriétés (F6), aide.</li>
</ul>

<img width="1392" height="885" alt="Les 18 fractales prédéfinies du Générateur de Fractal, dans l'ordre de la liste : Mandelbrot, Julia, Burning Ship, Tricorne, Multibrot, Newton, Phoenix, fougère de Barnsley, triangle et tapis de Sierpinski, courbe du dragon, courbe de Lévy, flocon de Koch, courbe de Hilbert, arbre fractal, arbre de Pythagore, attracteurs de Lorenz et de Clifford" src="IMAGE/FRACTAL_GALERIE.png" />

<img width="1024" height="768" alt="OS/2-0 : Générateur de Fractal, la fougère de Barnsley" src="IMAGE/FRACTAL_FOUGERE.png" />

Les propriétés dépendent de la fractale :

<table>
	<tr><th>Fractales</th><th>Propriétés</th></tr>
	<tr><td>Toutes</td><td>Centre X, centre Y, largeur visible ; palette (classique, feu, océan, arc-en-ciel, électrique, forêt, niveaux de gris, pastel), décalage de palette, palette inversée, fond ou intérieur (noir, blanc, bleu nuit)</td></tr>
	<tr><td>Temps d'échappement</td><td>Itérations maximales, rayon de fuite, coloration (lissée ou par bandes), densité des couleurs ; puissance (Multibrot) ; constante c (Julia, Phoenix) et p (Phoenix) ; degré n et relaxation (Newton)</td></tr>
	<tr><td>Fonctions itérées</td><td>Nombre de points, couleur des points (densité, par transformation, unie)</td></tr>
	<tr><td>Courbes et arbres</td><td>Profondeur, angle (Koch, arbres), rapport des branches, épaisseur des traits, couleur des traits (dégradé le long du tracé ou unie)</td></tr>
	<tr><td>Attracteurs</td><td>Paramètres a, b, c, d (Clifford) ou sigma, rho, bêta et rotation (Lorenz), nombre de points</td></tr>
</table>

<img width="1024" height="768" alt="OS/2-0 : Générateur de Fractal, la boîte Propriétés de l'ensemble de Julia" src="IMAGE/FRACTAL_PROPS.png" />

L'image est en 256 couleurs. Changer de palette, la décaler, l'inverser ou l'animer (<b>Couleurs animées</b>, C) ne refait donc pas le calcul. Fichier → Enregistrer écrit les paramètres de la fractale dans un fichier texte .FRC (<code>FRACTALE=MANDELBROT</code>, puis une ligne <code>CLE=valeur</code> par propriété), que Fichier → Ouvrir relit. Fichier → Exporter écrit l'image en BMP, à la taille de l'aperçu ou à une autre taille (jusqu'à 1280 x 1024, calculée à nouveau).

En paramètres : <code>FRACTAL [fichier.FRC] [/F:fractale] [/BMP:image] [/W:largeur] [/H:hauteur] [/ITER:n] [/PAL:n] [/SUM:fichier]</code>. Avec <code>/BMP</code>, l'image est calculée et écrite sans fenêtre (par exemple <code>FRACTAL /F:FOUGERE /W:800 /H:600 /BMP:D:\FOUGERE.BMP</code>). <code>/SUM</code> écrit une somme de contrôle de l'image. Le jeu du chaos des fonctions itérées utilise un générateur pseudo-aléatoire à graine fixe : une même fractale redonne exactement la même image.

<img width="1024" height="768" alt="Le dossier Loisirs du bureau avec le Générateur de Fractal" src="IMAGE/FRACTAL_LOISIRS.png" />

<h3>Loisirs : Test de conduite (VOITURE.PAS)</h3>

Le dossier <b>Loisirs</b> contient aussi <b>Test de conduite</b> (VOITURE.EXE, icône d'un volant), un simulateur de conduite automobile vu du <b>siège du conducteur</b> : le pare-brise (route, paysage, rétroviseur) en haut, le tableau de bord (cadrans, volant, levier de vitesses) en bas. C'est une réalisation originale d'OS2-Zero dans le genre des jeux d'essai routier des années 1980-1990 : les six voitures, la route, les dessins et les sons sont imaginaires et fabriqués par le programme lui-même (un seul fichier source, sans image ni son à côté). La fenêtre (576 × 398) tient dans un écran de 640 × 480 et l'image est en 256 couleurs.

<img width="640" height="480" alt="OS2-Zero : Test de conduite, la Condor V12 double une voiture verte ; volant tourné, aiguilles, rétroviseur et crédit d'essai au tableau de bord" src="IMAGE/VOITURE1.png" />

<ul>
	<li><b>Six voitures imaginaires</b>, choisies dans la <b>salle d'exposition</b> (Partie → Choisir la voiture..., F3 ; boutons Précédente et Suivante) : Strada 2.0 (150 ch), Mistral RS (235 ch), Lince Turbo (300 ch), Vento GT (340 ch), Aquila V10 (420 ch) et Condor V12 (480 ch). Chacune a sa puissance, son couple, sa masse, 5 ou 6 rapports, son régime maximal, son réservoir, sa consommation, sa couleur et <b>son tableau de bord</b> (garniture de bois, d'aluminium, de cuir ou de carbone, couleur de l'afficheur, graduation du compteur).</li>
	<li><b>L'essai</b> : une route de montagne de 24 km à deux voies (virages, côtes et descentes, forêts, champs, village) ; on roule à droite, la circulation vient en face et des voitures plus lentes roulent devant. L'essai dispose d'un <b>crédit en kilomètres</b> (10, 20 ou 40 km, menu Options), affiché au tableau de bord (« ESSAI : 12,4 km ») ; à 0, ou en panne sèche (le réservoir n'est pas plein au départ), l'essai est terminé et un <b>bilan</b> s'affiche : distance, temps, vitesses moyenne et maximale, accidents, contraventions, essence consommée.</li>
	<li><b>Collisions</b> : une voiture touchée, un arbre, un poteau ou une maison arrêtent la voiture, le pare-brise se fêle un moment et le compteur d'accidents augmente ; hors de la route, l'herbe freine et secoue la voiture.</li>
	<li><b>Police et radars</b> (option) : le détecteur du tableau de bord s'allume à l'approche d'une voiture de police ; passer devant à plus de 130 km/h déclenche une poursuite (on la voit arriver dans le rétroviseur, gyrophares allumés). Rattrapé, on est verbalisé (le crédit d'essai perd 1 km) ; semée sur 1,2 km, la police abandonne.</li>
	<li><b>Physique</b> (virgule fixe, un pas de 40 ms) : courbe de couple, force aux roues limitée par l'adhérence (patinage), résistance de l'air calculée pour la vitesse de pointe, roulement, pente ; le régime chute au passage d'un rapport supérieur et remonte en rétrogradant (refusé s'il dépasserait le régime maximal), limiteur, embrayage de 0,2 s ; boîte <b>manuelle</b> ou <b>automatique</b> ; force centrifuge et glissade dans les virages.</li>
	<li><b>Rendu</b> : pseudo-3D logiciel par segments de route projetés (900 m visibles), ciel en dégradé, montagnes enneigées et collines en parallaxe, brouillard de distance, sapins, arbres, rochers, maisons, poteaux, panneaux, bornes kilométriques ; le <b>rétroviseur</b> est un second rendu de la route vers l'arrière, en miroir, avec les voitures qui suivent ; le <b>volant</b> tourne avec la direction (rayons, moyeu et repères dessinés avec une rotation), le <b>levier de vitesses</b> suit le rapport engagé.</li>
	<li><b>Son</b> (MDM.DLL, chargée par <code>DosLoadModule</code> ; sans elle le jeu est muet) : un flux fabriqué à 11 025 Hz et joué à 44 100 Hz, 16 bits, stéréo ; le moteur (fréquence des allumages = régime × cylindres / 120, timbre propre à chaque moteur, de 4 à 12 cylindres), le crissement des pneus, le gravier, le klaxon (K), la sirène de la police, le choc et le changement de rapport.</li>
	<li><b>Manette</b> (GAMEPAD.DLL, chargée par <code>DosLoadModule</code>, menu Options → Manette de jeu et Vibrations) : stick gauche (direction proportionnelle) ou croix pour diriger, gâchette droite ou A pour accélérer, gâchette gauche ou B pour freiner, RB ou Y et LB ou X pour monter ou descendre un rapport, Menu : pause, Affichage : nouvel essai ; vibrations au choc.</li>
	<li><b>Clavier</b> : flèches gauche et droite (diriger), haut (accélérer), bas (freiner) ; A ou Maj (monter un rapport), Z ou Ctrl (descendre) ; K (klaxon) ; P, Pause ou Échap (pause) ; Entrée (commencer) ; F2 (nouvel essai) ; F3 (choisir la voiture) ; F1 (commandes).</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : Test de conduite, la salle d'exposition, Vento GT bleue, avec sa fiche technique" src="IMAGE/VOITURE2.png" />

<img width="640" height="480" alt="OS2-Zero : Test de conduite, la Lince Turbo, tableau de bord à afficheur vert, compte-tours dans la zone rouge" src="IMAGE/VOITURE5.png" />

<b>OpenGL ou rendu logiciel ?</b> OPENGL.DLL (OpenGL 1.1 en rendu logiciel) a été essayé par un programme de mesure qui dessinait la même route (60 segments, herbe, route, bandes, ligne, arbres : environ 650 triangles) dans une fenêtre de 528 × 300, plus le rétroviseur : 4 à 5 images par seconde avec tampon Z et brouillard, 5 à 6,6 sans, dans QEMU sans KVM. Le même décor en logiciel, en 256 couleurs, donne 14 images par seconde ; presque tout le temps y est la recopie par <code>GpiDrawBits</code> (59 ms pour 528 × 300 points), le dessin ne prenant que 0,8 ms. OpenGL étant deux à trois fois trop lent pour une conduite fluide, le jeu dessine en logiciel dans une image en mémoire et ne recopie à chaque image que ce qui change (la vue, les cadrans dont l'aiguille a bougé, le volant s'il a tourné, l'afficheur) : 10 à 15 images par seconde dans QEMU sans KVM, dont 4 à 5 ms de dessin par image.

<img width="640" height="480" alt="OS2-Zero : Test de conduite, le bilan de l'essai de la Condor V12" src="IMAGE/VOITURE3.png" />

En paramètres : <code>VOITURE [/VOITURE:n] [/KM:n] [/SEED:n] [/AUTO] [/NOSOUND] [/BENCH] [/TEST]</code>. <code>/VOITURE:n</code> choisit le modèle (1 à 6), <code>/KM:n</code> le crédit d'essai, <code>/AUTO</code> fait conduire l'ordinateur (démonstration, aussi au menu Options : il suit les voitures plus lentes, les double quand la voie d'en face est libre et freine avant les virages), <code>/BENCH</code> écrit la cadence sur COM1 et <code>/TEST</code> fait 13 essais sans fenêtre, résultats sur le port série COM1 : les six modèles, l'accélération de 0 à 100 km/h (de 6,6 s pour la Strada à 5,0 s pour la Condor), la vitesse de pointe (à 1 % près de la valeur annoncée), les rapports et le régime, le limiteur et la boîte automatique, la distance et le crédit, la fin de l'essai, les collisions, la sortie de route, la police, l'essence, le rendu (vue, rétroviseur, volant, cadrans) et 6 km conduits par l'ordinateur avec la circulation (sans accident, environ 140 km/h de moyenne).

<img width="640" height="480" alt="OS2-Zero : Test de conduite, le menu Options (boîte, circulation, police et radars, crédit d'essai, son, manette, démonstration)" src="IMAGE/VOITURE4.png" />

<img width="640" height="480" alt="Le dossier Loisirs du bureau avec Test de conduite (icône d'un volant)" src="IMAGE/VOITURE6.png" />

<h3>Loisirs : Flight, simulateur de vol (APPS/FLIGHT.PAS)</h3>

Le dossier <b>Loisirs</b> contient aussi <b>Flight</b> (FLIGHT.EXE, icône d'un avion blanc vu de dessus dans le ciel), le <b>simulateur de vol</b> FLIGHT.PAS du dépôt <b>AVIONIX</b> porté sur Presentation Manager. Tout le simulateur de la version DOS (Turbo Pascal, Graph et Crt) est conservé — fiches d'avions, physique, pilote automatique, météo, monde, moteur 3D, modèles OpenVSP, instruments, carte, langues — et il est mis dans une fenêtre d'OS/2 avec une barre de menus, des boîtes de dialogue grises et le look &amp; feel de Warp 3. Le programme est un seul fichier source (<code>APPS/FLIGHT.PAS</code>) ; ses données sont les 222 fiches <code>IMAGE/FLIGHT/*.FLT</code>, installées dans <b>C:\FLIGHT</b>, et les modèles 3D sont les 338 avions .VSP d'OpenVSP (dossier Technologie) de <b>C:\OPENVSP</b>.

<img width="640" height="480" alt="OS2-Zero : Flight, le Cessna 172 en montée après le décollage automatique, vue extérieure, tableau de bord et barre de menus d'OS/2" src="IMAGE/FLIGHT1.png" />

<ul>
	<li><b>Écran d'accueil</b> : le menu principal de la version DOS, dessiné de la même façon (avion, aéroport, départ sur la piste, en finale ou en croisière, heure, vent, météo, niveau de détail, stabilisateur) ; flèches haut et bas pour choisir, gauche et droite pour changer, Entrée pour voler, ou un clic de la souris. Les mêmes réglages sont dans le menu <b>Options</b>.</li>
	<li><b>Barre de menus d'OS/2</b> avec mnémoniques, coches et choix grisés : <b>Vol</b> (Décoller, Recommencer le vol, Pause, Décollage automatique, Pilote automatique, Menu principal, Quitter), <b>Avion</b> (Choisir l'avion..., Fiche technique...), <b>Commandes</b> (gaz, plein gaz, ralenti, train, volets, freins, centrer les commandes), <b>Options</b> (Aéroport, Départ, Heure, Vent, Météo, Niveau de détail, Stabilisateur, Alarme sonore, Manette de jeu, Vibrations de la manette), <b>Affichage</b> (Cockpit, Vue extérieure, Tour de contrôle, Carte, zoom de la carte, aéroport de destination) et <b>Aide</b> (Touches..., À propos). Pendant le vol, les options qui exigent de recommencer sont grisées.</li>
	<li><b>Choix de l'avion</b> : une liste de PM des 222 fiches (Cessna 172, Piper, Boeing, Airbus, Concorde, avions de chasse, hydravions, planeurs, avions anciens...), un <b>aperçu 3D qui tourne</b> du modèle OpenVSP et la fiche technique (moteur, vitesse maximale, masse, envergure, longueur, année) ; boutons Choisir, Voler et Annuler.</li>
	<li><b>Le vol</b> : la physique de la version DOS (portance, traînée, poussée, poids, effet de sol, vent et turbulence, décrochage, survitesse, facteur de charge ; atterrissage noté par le taux de chute ; écrasement sur le relief, un bâtiment, l'eau, train rentré...) avance à la minuterie de PM, une image tous les 40 ms et la physique en sous-pas de 25 ms. Le vol se fige quand un menu ou une boîte est ouvert ou que la fenêtre n'est pas active.</li>
	<li><b>Les vues</b> (V, menu Affichage) : cockpit, extérieure (derrière l'avion), tour de contrôle et carte (M, zoom avec [ et ], route vers l'aéroport de destination choisi par Tab).</li>
	<li><b>Pilote automatique</b> (A ; flèches : cap et altitude, + et - : vitesse) et <b>décollage automatique</b> (menu Vol ou boîte Pause) : plein gaz, volets de décollage, rotation et montée, puis le pilote automatique prend le relais (cap, altitude et vitesse affichés au bas du tableau de bord).</li>
	<li><b>Échap</b> ouvre la boîte <b>Pause</b> (Reprendre le vol, Décollage automatique, Menu principal, Quitter) ; F1, H ou ? ouvrent la boîte des <b>commandes</b>.</li>
	<li><b>Alarme de décrochage</b> : le <code>Sound(880)</code> de la version DOS devient un son fabriqué par le programme (onde carrée de 880 Hz) et joué par MDM.DLL ; sans carte son, l'alarme de PM. <code>/NOSOUND</code> ou le menu Options la coupe.</li>
	<li><b>Manette de jeu USB</b> (GAMEPAD.DLL, comme les jeux du dossier Jeux et le Test de conduite) : le <b>stick gauche</b> est le manche (pousser fait piquer, tirer fait cabrer, comme les flèches ; courbe exponentielle pour la finesse au centre, profondeur au neutre quand on le lâche), le <b>stick droit</b> le palonnier (gauche/droite) et les volets (haut : rentrer, bas : sortir), <b>LB / RB</b> le palonnier, les <b>gâchettes</b> les gaz progressifs (droite : plus, gauche : moins ; la vitesse du pilote automatique s'il est engagé) ; <b>A</b> freins, <b>B</b> pilote automatique, <b>X</b> train, <b>Y</b> vue suivante, <b>Affichage</b> carte, <b>Menu</b> pause, la <b>croix</b> fait comme les flèches. Sur l'écran d'accueil, la croix ou le stick choisissent les lignes et les options, A active la ligne et Menu fait décoller. La manette vibre à l'écrasement, au toucher des roues et pendant le décrochage ; débranchée en vol, elle met le vol en pause avec un message. Menu <b>Options</b> : <i>Manette de jeu</i> et <i>Vibrations de la manette</i> (grisés sans GAMEPAD.DLL) ; sans manette, Flight se pilote au clavier comme avant.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : Flight, l'écran d'accueil (menu principal de la version DOS) sous la barre de menus d'OS/2" src="IMAGE/FLIGHT2.png" />

<img width="640" height="480" alt="OS2-Zero : Flight, la boîte Choix de l'avion : liste des 222 fiches, aperçu 3D du Beriev Be-200 et fiche technique" src="IMAGE/FLIGHT4.png" />

<img width="640" height="480" alt="OS2-Zero : Flight, vue du cockpit en montée, pilote automatique engagé" src="IMAGE/FLIGHT3.png" />

<img width="640" height="480" alt="OS2-Zero : Flight, la carte : aéroports, lacs, montagnes et route vers l'aéroport de destination" src="IMAGE/FLIGHT6.png" />

<img width="640" height="480" alt="OS2-Zero : Flight, la boîte Pause ouverte par Échap" src="IMAGE/FLIGHT5.png" />

<img width="640" height="480" alt="OS2-Zero : Flight, le menu Options pendant le vol : sous-menus, Stabilisateur, Alarme sonore, Manette de jeu et Vibrations de la manette cochés" src="IMAGE/FLIGHT7.png" />

<img width="640" height="480" alt="OS2-Zero : Flight, la manette débranchée pendant le vol : le vol est mis en pause avec un message" src="IMAGE/FLIGHT9.png" />

<b>Le portage.</b> La version DOS dessine avec l'unité Graph (BGI, 640 × 480 en 16 couleurs) et lit le clavier avec Crt. FLIGHT.PAS garde ces appels et les fait aboutir dans une couche Graph écrite dans le programme (lignes, rectangles, polygones remplis, ellipses, police 8 × 8 du BGI, fenêtres de dessin) qui dessine dans une image en mémoire de 256 couleurs, recopiée par <code>GpiDrawBits</code> ; seules les bandes modifiées (la vue, le tableau de bord) sont recopiées. Les touches de PM (WM_CHAR) sont converties en codes du BIOS et mises dans une file lue par <code>KeyPressed</code> et <code>ReadKey</code>. Les boucles de la version DOS qui attendaient une touche (menu principal, pause, aide, choix de l'avion) sont devenues l'écran d'accueil et des boîtes de dialogue de PM, et la boucle de vol est devenue la minuterie. La fenêtre tient dans un écran de 640 × 480 : la vue 3D raccourcit d'autant (432 points de haut au lieu de 480), comme le fait la version DOS avec <code>-maxscreen</code>. Les options propres à Free Pascal et à Windows (<code>-maxscreen</code>, <code>-maxcolors</code>, <code>-gpu</code>, <code>-nogpu</code> : couleurs directes et Direct3D) sont retirées. Trois fiches ont un nom raccourci en 8.3, comme leurs modèles d'OpenVSP : ALBATROS, BLERIO11 et HURRICAN.

En paramètres : <code>FLIGHT [/NOSOUND]</code>, <code>FLIGHT /?</code> (aide) et <code>FLIGHT /TEST</code> : 21 essais sans fenêtre, résultats sur le port série COM1 — la liste des avions (222 fiches), la lecture de toutes les fiches, l'avion par défaut, le modèle 3D du C172 (1457 sommets, 1596 facettes) et ceux de tous les avions, l'avion posé sur la piste, l'accélération au roulage (94 kt après 30 s plein gaz), le décollage automatique et la montée, le dessin des quatre vues avec leur durée (4 à 22 ms par image), le tableau de bord, l'écran d'accueil, la manette (un état fabriqué, sans appeler GAMEPAD.DLL : stick gauche vers le manche, A et X vers les freins et le train, manche lâché au neutre, gâchette droite vers les gaz, RB et stick droit vers le palonnier et les volets) et un vol de nuit avec orage.

Essai de la manette dans QEMU, avec le mode d'essai de GAMEPAD.DLL (<code>SET GAMEPAD=TEST</code>, tablette USB de QEMU commandée par QMP) : choix des lignes de l'écran d'accueil au stick, décollage par A, freins relâchés par A, rotation et montée en tirant le stick, virage au stick, pilote automatique par B, débranchement en vol (pause et message) puis rebranchement à chaud (<code>device_del</code> / <code>device_add</code>). La croix, Menu, Affichage, les gâchettes, LB/RB, le stick droit et les vibrations, que la tablette ne produit pas, sont vérifiés par les essais de <code>/TEST</code> et à la lecture du code. La langue des textes du simulateur suit, comme la version DOS, la variable d'environnement LANGUAGE (français par défaut ; EN, GR, SP, IT, ALB, PT, SE, DK, JP).

<img width="640" height="480" alt="Le dossier Loisirs du bureau avec Flight (icône d'un avion)" src="IMAGE/FLIGHT8.png" />

<h3>Science : Astronomie, Simulateur de planète, Anatomie 3D, Table des éléments et Dessin de chimie (APPS)</h3>

Le dossier <b>Science</b> du bureau contient sept applications graphiques portées vers Presentation Manager, chacune en un seul fichier source du dossier <b>APPS</b> du dépôt :

<table>
	<tr><th>Application</th><th>Source</th><th>Dépôt d'origine</th><th>Contenu</th></tr>
	<tr><td>Astronomie</td><td><code>APPS/ASTRO.PAS</code> (ASTRO.EXE)</td><td>Axtro</td><td>Calendriers (jour julien, rang du jour, Pâques et fêtes mobiles, calendriers grégorien, julien, hébreu, maya…), coordonnées (équatoriales, écliptiques, galactiques, horizontales, géographiques), observation (équation du temps, réfraction, cadran solaire), éphémérides (planètes, étoiles doubles, comètes), phénomènes (phases de la Lune, lever, coucher et passage au méridien, satellites de Jupiter, Mars, Saturne, Uranus, Neptune et Pluton, réduction des observations physiques) ; vues graphiques : calendrier lunaire, système solaire, comètes, Voie lactée, catalogue de 92 planètes et exoplanètes, 88 constellations, 1000 étoiles.</td></tr>
	<tr><td>Simulateur de planète</td><td><code>APPS/SIMUPLAN.PAS</code> (SIMUPLAN.EXE)</td><td>Axtro</td><td>Simulation animée du système solaire : démarrer, pause, recommencer, vitesse ; orbites, noms des astres, ceinture d'astéroïdes, étoiles du fond ; système intérieur ou complet, zoom ; fiche des astres de la simulation.</td></tr>
	<tr><td>Anatomie 3D du système circulatoire</td><td><code>APPS/CS3DA.PAS</code> (CS3DA.EXE, avec <code>HUMAN.C3D</code> et <code>PHYSIO.CFG</code>)</td><td>BIOLOGIE-0</td><td>Modèle 3D du corps humain (artères, veines, capillaires, cœur), animation de la circulation, physiologie (fréquence cardiaque, pression, débit…), électrocardiogramme et courbe de pression.</td></tr>
	<tr><td>Table des éléments</td><td><code>APPS/ELEMENTS.PAS</code> (ELEMENTS.EXE)</td><td>QCHIMIE</td><td>Tableau périodique des 118 éléments (F5) ou liste des éléments (F6), fiche de chaque élément (numéro, symbole, masse, groupe, période, catégorie, état), recherche par nom, symbole ou numéro (F3), couleurs des catégories.</td></tr>
	<tr><td>Dessin de chimie</td><td><code>APPS/CHEMDRAW.PAS</code> (CHEMDRAW.EXE)</td><td>QCHIMIE</td><td>Éditeur de structures chimiques (atomes, liaisons, cycles, flèches, texte), importation et exportation SMILES, MOL, InChI, SVG, BMP, analyse (formule brute, masse, RMN, spectre de masse).</td></tr>
	<tr><td>Histoire</td><td><code>APPS/HISTORY.PAS</code> (HISTORY.EXE)</td><td>gladir.com (Science &gt; Histoire)</td><td>Dictionnaire des dates, Les bases, Annexes (amiraux, vice-rois), recherches historiques, graphiques de comparaison, frise chronologique, tableaux de progression ; décrite plus bas.</td></tr>
	<tr><td>Math</td><td><code>APPS/MATH.PAS</code> (MATH.EXE, avec <code>CALCUL.M</code>, <code>ALGEBRE.M</code> et <code>GRAPHES.NB</code>)</td><td>MATHIX (MATHEMATICA.PAS)</td><td>Carnet de calcul numérique et symbolique (dérivées, intégrales, simplification, développement, équations), graphiques 2D et 3D, palettes ; décrite plus bas.</td></tr>
	<tr><td>StormView</td><td><code>APPS/STORMVW.PAS</code> (STORMVW.EXE, avec ses échantillons dans <code>C:\STORMVW</code>)</td><td>METEOPOLIS (STORMVIEW.PAS)</td><td>Visionneuse de radar météo : séquences d'images, carte, cellules orageuses, suivi, alertes, foudre, animation ; décrite plus bas.</td></tr>
	<tr><td>Statistiques de température</td><td><code>APPS/TEMP.PAS</code> (TEMP.EXE)</td><td>METEOPOLIS (TEMP.PAS et CONVERS.PAS)</td><td>Températures mensuelles de 249 pays, graphiques en colonnes, comparaisons, classements, carte du monde, exportations, conversions ; décrite plus bas.</td></tr>
</table>

<img width="640" height="480" alt="Le dossier Science du bureau" src="IMAGE/SCIENCE.png" />

<b>Astronomie</b> utilise au maximum les composants d'OS/2 au lieu de dessiner elle-même ses contrôles, ce qui la rend plus fluide que la version DOS :

<table>
	<tr><th>Élément</th><th>OS/2-0</th></tr>
	<tr><td>Menus</td><td>Barre de menus de PM (Alt + lettre, F10, souris), construite à partir des tables de menus d'origine (le menu Phénomènes, limité à 18 choix dans la version DOS, perdait ses quatre derniers : Réduction Neptune, Réduction Pluton, Constellations et Étoiles ; il en a maintenant 22).</td></tr>
	<tr><td>Saisies</td><td>Boîte de dialogue modale de PM : champ de saisie (<code>WC_ENTRYFIELD</code>, texte proposé sélectionné), boutons <b>OK</b> et <b>Annuler</b> (<code>WC_BUTTON</code>), Entrée et Échap ; la fenêtre principale est désactivée pendant la saisie.</td></tr>
	<tr><td>Messages et questions</td><td><code>WinMessageBox</code> (information, Oui/Non).</td></tr>
	<tr><td>Résultats</td><td>Fenêtre de PM « Résultats » : texte dans la police du système, barres de défilement de PM verticale et horizontale (<code>WC_SCROLLBAR</code>), flèches, Pg préc., Pg suiv., Début, Fin, boutons <b>Enregistrer...</b> (fichier texte) et <b>Fermer</b>.</td></tr>
	<tr><td>Vues graphiques</td><td>Calendrier lunaire, système solaire, comètes, Voie lactée, planètes, constellations et étoiles s'ouvrent chacune dans sa propre fenêtre de PM (barre de titre, menu système) avec de vrais boutons de PM (Mois précédent, &lt; Heure, Jour &gt;&gt;, Fermer…) et, pour les catalogues, une liste de PM avec sa barre de défilement (jusqu'à 1000 étoiles) ; seuls les dessins scientifiques (orbites, figures des constellations, couleur des étoiles) restent dessinés.</td></tr>
	<tr><td>Barre d'outils</td><td>Icônes des sept vues sous la barre de menus (souris).</td></tr>
</table>

<table>
	<tr>
		<td align="center"><img src="IMAGE/ASTRONOMIE.png" width="400" alt="Astronomie : saisie de la date"><br><i>Saisie (Phases de la Lune)</i></td>
		<td align="center"><img src="IMAGE/ASTRONOMIE_RESULTATS.png" width="400" alt="Astronomie : fenêtre des résultats"><br><i>Fenêtre des résultats (date → jour julien)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/ASTRONOMIE_CONSTELLATIONS.png" width="400" alt="Astronomie : constellations"><br><i>Les 88 constellations (liste de PM)</i></td>
		<td align="center"><img src="IMAGE/ASTRONOMIE_SYSTEME.png" width="400" alt="Astronomie : système solaire"><br><i>Système solaire (boutons de PM)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/SIMUPLAN.png" width="400" alt="Simulateur de planète"><br><i>Simulateur de planète</i></td>
		<td align="center"><img src="IMAGE/CS3DA.png" width="400" alt="Anatomie 3D du système circulatoire"><br><i>Anatomie 3D du système circulatoire</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/ELEMENTS.png" width="400" alt="Table des éléments"><br><i>Table des éléments</i></td>
		<td align="center"><img src="IMAGE/CHEMDRAW.png" width="400" alt="Dessin de chimie"><br><i>Dessin de chimie (aspirine importée en SMILES)</i></td>
	</tr>
</table>

Les cinq programmes partagent une couche d'OS/2 qui remplace l'unité Graph du BGI, Crt et la souris : le dessin va dans une image en mémoire de 640 x 480 en 256 couleurs (palette d'origine et couleurs supplémentaires), montrée par <code>GpiDrawBits</code> et figée pendant qu'un menu ou une autre fenêtre est au premier plan ; la file de messages de PM alimente les boucles d'origine (touches, clics, choix des menus). La barre de menus dessinée par chaque programme est remplacée par celle de PM. Les saisies et les messages de l'Anatomie 3D, de la Table des éléments et du Dessin de chimie passent aussi par les boîtes de dialogue de PM. L'Anatomie 3D lit son modèle <code>HUMAN.C3D</code> et sa physiologie <code>PHYSIO.CFG</code> à côté de son programme ; ils sont copiés sur le CD-ROM et installés avec elle.

Ce travail a corrigé un défaut d'<b>OS2PC</b>, valable pour tous les programmes : une constante réelle déclarée dans une procédure (<code>Const G = 0.01720209895;</code>) était écrite en données sur 8 octets (Double) mais relue selon le type de son littéral (Extended, 10 octets, ou Single) : elle valait NaN ou 0 (la vue des comètes d'Astronomie bouclait sans fin). Elle est maintenant écrite dans le type de son littéral. Une sous-routine locale d'Astronomie qui déclarait un tableau de 1000 étoiles (100 Ko) sur la pile est passée sur le tas.

<h3>Histoire (APPS/HISTORY.PAS, dossier Science)</h3>

<b>Histoire</b> (HISTORY.EXE, icône d'un livre ouvert devant un sablier) est un logiciel de référence historique pour le Presentation Manager. Son contenu est celui de la section <b>Science &gt; Histoire</b> du site gladir.com (<a href="https://www.gladir.com/SCIENCE/HISTOIRE/index.htm">accueil</a>, <a href="https://www.gladir.com/SCIENCE/HISTOIRE/dictionnaire-des-dates.htm">dictionnaire des dates</a>), repris en entier : toutes les données et tous les textes sont des constantes Pascal du seul fichier <code>APPS/HISTORY.PAS</code>, sans fichier de données :

<ul>
	<li>le <b>Dictionnaire des dates</b> : 390 événements de 1460 à 2020 (date, emplacement, description), rattachés à un pays, à une grande région et à un siècle pour les calculs ;</li>
	<li>les 11 pages du menu <b>Les bases</b> : Introduction, L'étude des faits et événements historiques, Les sources historiques, La chronologie et périodisation, Les structures et organisations sociales, Les causes et conséquences, Les changements et continuités, Les interactions culturelles et échanges, L'histoire comparée et globale, Les méthodes et rigueur scientifique, L'utilité et les applications ;</li>
	<li>les <b>Annexes</b> : le Dictionnaire des dates, Les meilleurs amiraux de tous les temps (21) et la Référence des vice-rois (150).</li>
</ul>

La fenêtre s'ouvre sur le Dictionnaire des dates : tableau à colonnes triables par un clic sur l'en-tête, filtres Siècle et Région dans des listes déroulantes, aperçu de la ligne choisie et ligne d'état ; Entrée ou un double-clic ouvre la boîte <b>Détails</b> (Précédent, Suivant, Copier, « Que s'est-il passé en... ? »), le bouton droit un menu contextuel.

<img width="640" height="480" alt="OS2-Zero : Histoire, le Dictionnaire des dates" src="IMAGE/HISTORY.png" />

La barre de menus d'OS/2 compte neuf menus :

<ul>
	<li><b>Fichier</b> : exporter la vue en texte, CSV ou HTML (boîte Enregistrer sous), Quitter ;</li>
	<li><b>Édition</b> : Copier (Ctrl+C), Copier tout, Rechercher dans la vue (Ctrl+F), Rechercher le suivant (F3) ;</li>
	<li><b>Les bases</b> : chaque page s'ouvre dans une fenêtre de lecture (titres, texte justifié, puces ; Précédente, Suivante, Sommaire, Rechercher) ; dans l'Introduction, les liens ouvrent les pages ;</li>
	<li><b>Annexes</b> : Dictionnaire des dates, amiraux et vice-rois, chacun en tableau triable et filtrable avec ses détails ;</li>
	<li><b>Recherche</b> : par mot-clé (casse, accents, mots entiers, sources), par période, par lieu ou région, recherche avancée, « Que s'est-il passé en... ? » (événements de l'année et des années voisines, vice-rois en fonction, amiraux vivants), comparer deux périodes, comparer deux régions ou pays, personnage ; les résultats s'ouvrent dans une liste (Détails, Filtrer le tableau, Copier, Exporter) ;</li>
	<li><b>Graphiques</b> : histogrammes par siècle, demi-siècle, quart de siècle ou décennie (aussi empilés par région), <b>comparaison</b> de régions ou de pays, secteurs par région, <b>frise chronologique</b> (zoom, défilement), diagrammes de Gantt des mandats des vice-rois et de la vie des amiraux, courbe cumulative ;</li>
	<li><b>Tableaux</b> : <b>progression dans le temps</b> (nombre, cumul, part, variation par rapport à la période précédente), tableau croisé région × siècle, statistiques, périodes les plus riches, années à plusieurs événements, durée des mandats, longévité des amiraux ;</li>
	<li><b>Fenêtre</b> : jusqu'à 12 vues ouvertes (F6, Maj+F6, Ctrl+F4, Fermer toutes) ;</li>
	<li><b>Aide</b> : Index (F1), Utilisation, Touches, Sources, À propos.</li>
</ul>

<table>
	<tr>
		<td align="center"><img src="IMAGE/HISTORY_MENU.png" width="400" alt="Histoire : menu Les bases"><br><i>Le menu Les bases</i></td>
		<td align="center"><img src="IMAGE/HISTORY_LECTURE.png" width="400" alt="Histoire : page Les sources historiques"><br><i>La page « Les sources historiques »</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/HISTORY_RECHERCHE.png" width="400" alt="Histoire : résultats d'une recherche"><br><i>Recherche par mot-clé « guerre » : 116 résultats</i></td>
		<td align="center"><img src="IMAGE/HISTORY_DETAILS.png" width="400" alt="Histoire : détails d'un événement"><br><i>Détails de l'événement de 1534 (Nouvelle-France)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/HISTORY_COMPARAISON.png" width="400" alt="Histoire : comparaison de régions"><br><i>Comparaison de régions par siècle</i></td>
		<td align="center"><img src="IMAGE/HISTORY_FRISE.png" width="400" alt="Histoire : frise chronologique"><br><i>Frise chronologique de 1450 à 2030, un couloir par région</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/HISTORY_PROGRESSION.png" width="400" alt="Histoire : tableau de progression"><br><i>Tableau de progression par siècle</i></td>
		<td align="center"><img src="IMAGE/HISTORY_GANTT.png" width="400" alt="Histoire : Gantt des vice-rois"><br><i>Mandats des vice-rois (diagramme de Gantt)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/HISTORY_SECTEURS.png" width="400" alt="Histoire : secteurs par région"><br><i>Répartition des événements par région</i></td>
		<td align="center"><img src="IMAGE/HISTORY_APROPOS.png" width="400" alt="Histoire : À propos"><br><i>Aide : À propos de Histoire</i></td>
	</tr>
</table>

<code>HISTORY /TEST</code> fait 25 essais (données, tris, chaque recherche, tableaux, graphiques, exportation, presse-papiers, fenêtres) et écrit le résultat sur COM1. Un lieu qui nomme deux pays (« Angleterre / France ») compte pour les deux dans les filtres et les comparaisons, et pour le premier seulement dans les secteurs, le tableau croisé et la frise ; les dates de la Référence des vice-rois sont reprises telles que la source les donne.

<h3>Math (APPS/MATH.PAS, dossier Science)</h3>

<b>Math</b> (MATH.EXE, icône d'une page de carnet avec le signe d'intégrale et une sinusoïde) est le portage pour le Presentation Manager de <b>MATHEMATICA.PAS</b> du dépôt <b>MATHIX</b>, un clone de Mathematica écrit en Free Pascal (unités Graph et Crt, menus dessinés à la main). Le programme est renommé <b>Math</b> ; tout le noyau de calcul est conservé dans le seul fichier <code>APPS/MATH.PAS</code> et donne les mêmes résultats que la version d'origine :

<ul>
	<li><b>Carnet</b> de cellules : on tape une expression dans une cellule d'entrée, <b>Maj+Entrée</b> (ou Entrée du pavé numérique) l'évalue ; la cellule prend le numéro <code>In[n]</code> et le résultat s'affiche dans <code>Out[n]</code>. Cellules de texte, de graphique et de message ; couper, copier et coller par le presse-papiers de PM.</li>
	<li><b>Langage</b> inspiré du Wolfram Language : opérateurs transformés en formes pleines (<code>Plus</code>, <code>Times</code>, <code>Power</code>...), listes <code>{a, b}</code>, comparaisons, logique, règles <code>-&gt;</code> et <code>:&gt;</code>, <code>/.</code> et <code>//.</code>, affectations <code>x = y</code> et fonctions <code>f[x_] := ...</code>.</li>
	<li><b>Calcul</b> : entiers exacts de 32 bits et réels en double précision, fonctions élémentaires, <code>Factorial</code>, <code>GCD</code>, <code>LCM</code>, <code>Mod</code>, <code>PrimeQ</code> ; listes (<code>Range</code>, <code>Table</code>, <code>Sum</code>, <code>Product</code>, <code>Map</code>, <code>Apply</code>...).</li>
	<li><b>Symbolique</b> : <code>D</code> (dérivées), <code>Integrate</code> (primitives des polynômes, de Sin, Cos, Exp, Log ; intégrale définie par la méthode de Simpson), <code>Simplify</code>, <code>Expand</code>, <code>Solve</code> (équation linéaire), remplacements avec motifs.</li>
	<li><b>Graphiques</b> : <code>Plot</code> (une ou plusieurs courbes), <code>ListPlot</code>, <code>ParametricPlot</code>, <code>Plot3D</code> (fil de fer) et <code>ContourPlot</code> (carte de 8 couleurs), dessinés dans le carnet ; boîtes du menu Graphiques qui insèrent et évaluent la commande.</li>
	<li><b>Palettes</b> (mathématiques de base, symboles grecs et constantes, calcul, algèbre) : un bouton insère un modèle à la position du curseur.</li>
	<li><b>Fichiers</b> : carnets <code>.NB</code>, scripts <code>.M</code> et <code>.WL</code> (Importer, Exporter), conteneurs <code>.MX</code> et <code>.CDF</code>, <code>.WXF</code>, archives <code>.NBP</code>, définitions <code>.WDX</code>. Trois exemples sont copiés sur le disque, dans le répertoire <code>C:\MATH</code> : <code>CALCUL.M</code> (arithmétique, listes, variables), <code>ALGEBRE.M</code> (développement, dérivées, intégrales, Solve) et <code>GRAPHES.NB</code> (les cinq sortes de graphiques).</li>
</ul>

Pour OS/2, la barre de menus d'OS/2 reprend les huit menus d'origine (Fichier, Édition, Insertion, Évaluation, Graphiques, Palettes, Fenêtre, Aide) avec mnémoniques et raccourcis ; les boîtes Ouvrir, Enregistrer sous, Importer, Exporter, les boîtes des graphiques, l'aide et À propos sont des boîtes de dialogue grises d'OS/2 ; le carnet est dessiné dans une image en mémoire recopiée par <code>GpiDrawBits</code>, avec une barre d'état et une barre de défilement d'OS/2. Les fonctions laissées vides par la version d'origine sont réalisées (presse-papiers, supprimer la cellule courante, évaluer tout le carnet, effacer les sorties, abandonner un calcul). Les longs calculs rendent la main au bureau toutes les 100 ms et s'abandonnent par Échap ; un débordement de virgule flottante devient un message <code>$Failed</code> au lieu d'arrêter le programme. Un défaut de la version d'origine est corrigé : <code>Integrate</code> d'un produit de plusieurs facteurs en x (<code>x*x</code>, <code>3*x*x</code>) se rappelait sans fin et bloquait le programme ; les puissances de x sont maintenant additionnées, et un produit non géré (<code>x*Sin[x]</code>) donne <code>$Failed</code>. Les limites de la version d'origine restent : entiers de 32 bits (<code>Factorial</code> jusqu'à 12!), résultats symboliques peu simplifiés.

<table>
	<tr>
		<td align="center"><img src="IMAGE/MATH.png" width="400" alt="Math : le carnet CALCUL.M évalué"><br><i>Le carnet d'exemple CALCUL.M évalué</i></td>
		<td align="center"><img src="IMAGE/MATH_MENU.png" width="400" alt="Math : menu d'OS/2"><br><i>Barre de menus d'OS/2</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/MATH_PLOT.png" width="400" alt="Math : Plot"><br><i>Graphique Plot dans le carnet</i></td>
		<td align="center"><img src="IMAGE/MATH_GRAPHES.png" width="400" alt="Math : Plot3D et ContourPlot"><br><i>GRAPHES.NB : Plot3D et ContourPlot</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/MATH_PALETTE.png" width="400" alt="Math : palette"><br><i>La palette Calcul (un bouton insère un modèle)</i></td>
		<td align="center"><img src="IMAGE/MATH_CONTOUR.png" width="400" alt="Math : boîte ContourPlot"><br><i>Boîte du menu Graphiques (ContourPlot)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/MATH_OUVRIR.png" width="400" alt="Math : Ouvrir"><br><i>Boîte Ouvrir d'OS/2</i></td>
		<td align="center"><img src="IMAGE/MATH_AIDE.png" width="400" alt="Math : aide"><br><i>Aide en ligne</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/MATH_APROPOS.png" width="400" alt="Math : À propos"><br><i>Aide : À propos de Math</i></td>
		<td align="center"><img src="IMAGE/SCIENCE7.png" width="400" alt="Le dossier Science avec Math"><br><i>Le dossier Science avec Histoire et Math</i></td>
	</tr>
</table>

<code>MATH /TEST</code> évalue une série d'expressions (arithmétique, listes, dérivées, intégrales, Expand, Solve, règles, graphiques, débordements), enregistre et relit le carnet dans chaque format, et écrit le résultat sur COM1.

<h3>StormView (APPS/STORMVW.PAS, dossier Science)</h3>

<b>StormView</b> (STORMVW.EXE, icône d'un écran de radar rond avec un orage en couleurs) est le portage pour le Presentation Manager de <b>STORMVIEW.PAS</b> du dépôt <b>METEOPOLIS</b>, une visionneuse de radar météo écrite pour Turbo Pascal 7 et Free Pascal (unités Graph, Crt et Dos, souris par l'interruption 33h, menus et boîtes dessinés par le programme). Les données, la lecture des fichiers, les calculs, les dessins de la carte et des panneaux et toutes les commandes sont conservés dans le seul fichier <code>APPS/STORMVW.PAS</code> :

<ul>
	<li><b>Séquences</b> d'au plus 24 images radar sur une grille d'au plus 120 × 80 cases (2 dBZ par niveau) : fichiers <code>.SVR</code> (source, produit, boîte géographique, lieux, stations, foudre, alertes avec polygone, images), grilles ESRI ASCII <code>.ASC</code> (réduites au besoin) et listes <code>.LST</code> de grilles ; un balayage polaire est converti en grille.</li>
	<li><b>Carte</b> en projection équirectangulaire : contours, villes, grille de latitudes et longitudes, échelle, zoom et déplacement à la souris ; légende des dBZ, vue d'ensemble, état du lieu choisi, conditions des stations, alertes actives.</li>
	<li><b>Cellules orageuses</b> (zones connexes d'au moins 40 dBZ), <b>suivi</b> d'une cellule d'image en image avec vitesse, cap, trajectoire prévue à +1 h et +2 h et heure d'arrivée sur le lieu ; <b>mesure</b> de distance et de cap ; <b>animation</b> (lecture, boucle, image par image, ligne du temps).</li>
	<li><b>Sources</b> : MRMS (NOAA), NEXRAD niveau II, NOAA nowCOAST, HRRR, RainViewer, ECCC GeoMet (informations et adresse de chaque source) ; exportation de la séquence en <code>.SVR</code>.</li>
</ul>

Pour OS/2, la barre de menus d'OS/2 (Fichier, Source, Couches, Animation, Outils, Aide) remplace les menus dessinés, avec mnémoniques, raccourcis, coches et choix grisés ; un menu contextuel s'ouvre sur la carte (bouton 2). La barre d'outils, la ligne du temps et la barre d'état sont grises, en relief ; la carte et les panneaux gardent le fond noir du radar. Les boîtes Ouvrir, Exporter, Informations, Légende, Formats, Source, Aide et À propos sont des boîtes de dialogue grises d'OS/2. L'écran est dessiné dans une image en mémoire recopiée par <code>GpiDrawBits</code>, et l'animation avance à la minuterie de PM au lieu d'une boucle avec Delay. Les échantillons (Oklahoma, KTLX, Texas, Floride, Grands Lacs, Québec et quatre grilles ASCII du Québec) sont copiés dans <code>C:\STORMVW</code> ; lancé sans fichier, StormView ouvre <code>OKLAHOMA.SVR</code>. <code>STORMVW /TEST</code> lit tous les échantillons, cherche les cellules, suit une cellule, mesure, exporte puis relit la séquence, dessine l'écran et écrit le résultat sur COM1.

<table>
	<tr>
		<td align="center"><img src="IMAGE/STORMVW.png" width="400" alt="StormView : orages en Oklahoma"><br><i>Séquence OKLAHOMA.SVR : orages, lieux, stations et alerte</i></td>
		<td align="center"><img src="IMAGE/STORMVW_SOURCE.png" width="400" alt="StormView : menu Source"><br><i>Menu Source d'OS/2 pendant l'animation</i></td>
	</tr>
</table>

<h3>Statistiques de température (APPS/TEMP.PAS, dossier Science)</h3>

<b>Statistiques de température</b> (TEMP.EXE, icône d'un graphique en colonnes du froid au chaud à côté d'un thermomètre) est une application du Presentation Manager construite sur <b>TEMP.PAS</b> du dépôt <b>METEOPOLIS</b>, une commande qui affichait les températures mensuelles d'un pays ou d'une capitale à l'écran, en SQL ou en XML ; le menu <b>Outils</b> reprend les conversions de <b>CONVERS.PAS</b> du même dépôt. Tout est dans le seul fichier <code>APPS/TEMP.PAS</code>, données comprises : les 249 pays et territoires de l'original (nom, capitale, position, superficie, 12 moyennes, 12 minimums et 12 maximums mensuels) sont des tableaux constants du source.

<ul>
	<li><b>Fenêtre</b> : barre d'outils (vues, unités °C, °F, K, pays précédent et suivant), liste des pays avec une zone de recherche (les lettres tapées filtrent la liste, sans tenir compte des accents ni de la casse ; le nom de la capitale marche aussi), en-tête du pays (capitale, coordonnées, superficie, moyenne annuelle, régime thermique, mois le plus chaud et le plus froid), barre d'état ; le survol d'une colonne ou d'une case donne ses valeurs.</li>
	<li><b>Vues</b> : <b>Moyennes</b> (graphique en colonnes coloré selon la température, valeurs, moyenne annuelle en pointillé), <b>Min-Max</b> (minimums, moyennes et maximums groupés par mois), <b>Tableau</b> (minimum, moyenne, maximum, écart et écart à l'année de chaque mois, ligne de l'année, saisons selon l'hémisphère), <b>Comparer</b> (jusqu'à quatre pays), <b>Classement</b> (les 249 pays selon la moyenne annuelle, le mois le plus chaud ou le plus froid, l'amplitude, le maximum ou le minimum absolu) et <b>Monde</b> (carte des capitales colorées selon la moyenne annuelle, un clic choisit le pays, et histogramme par tranches de 5 °C).</li>
	<li><b>Menus</b> d'OS/2 : Fichier (exporter le pays, tous les pays ou le classement en texte, CSV, SQL, XML ou HTML par une boîte Enregistrer sous), Édition (copier la vue ou le tableau CSV, rechercher), Affichage (vues, unités, valeurs, quadrillage, moyenne), Analyse (fiche du pays, comparer des pays, critères de classement, statistiques mondiales), Outils et Aide ; menu contextuel par le bouton 2.</li>
	<li><b>Outils</b> : boîte <b>Conversion de températures</b> (Ctrl+T) qui convertit en direct entre Celsius, Fahrenheit, Kelvin, Rankine, Réaumur, Newton, Delisle et Rømer, table de conversion de -40 à 100 °C avec le zéro absolu, et formules. CONVERS.PAS prenait 273,16 et 491,69 ; les valeurs exactes 273,15 et 491,67 sont employées.</li>
	<li><b>Ligne de commande</b> de l'original conservée : <code>TEMP Canada /SQL</code>, <code>TEMP Ottawa /XML</code>, <code>TEMP Yaounde /TEXTE</code> écrivent la sortie d'origine sans ouvrir de fenêtre (l'étiquette XML de novembre, mal fermée dans l'original, est corrigée) ; <code>TEMP /CONV:37,5,C</code> et la syntaxe de CONVERS.PAS (<code>TEMP /CONV celcius TO fahrenheit 100</code>) convertissent ; <code>TEMP pays</code> ouvre la fenêtre sur ce pays, plusieurs pays ouvrent la comparaison, <code>/F</code>, <code>/K</code> et <code>/TABLEAU</code>, <code>/MONDE</code>... choisissent l'unité et la vue de départ.</li>
</ul>

Les données sont celles de la source, sans retouche : pour 90 mois, la moyenne de la capitale sort de l'intervalle minimum-maximum du pays (la fiche Aide → Sources l'explique). <code>TEMP /TEST</code> vérifie les données, la recherche, le filtre, les statistiques, les unités, les conversions, le classement, le dessin des six vues dans les trois unités, les sorties SQL, XML et texte de l'original, les exportations et la navigation, et écrit le résultat sur COM1 (12 essais).

<table>
	<tr>
		<td align="center"><img src="IMAGE/TEMP.png" width="400" alt="Statistiques de température : moyennes du Brésil"><br><i>Moyennes mensuelles du Brésil</i></td>
		<td align="center"><img src="IMAGE/TEMP_TABLEAU.png" width="400" alt="Statistiques de température : tableau"><br><i>Tableau mensuel et saisons de l'hémisphère sud</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/TEMP_COMPARER.png" width="400" alt="Statistiques de température : comparaison"><br><i>Comparaison de quatre pays</i></td>
		<td align="center"><img src="IMAGE/TEMP_MONDE.png" width="400" alt="Statistiques de température : monde"><br><i>Carte des capitales et histogramme mondial</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/TEMP_CONVERSION.png" width="400" alt="Statistiques de température : conversion"><br><i>Outils → Conversion de températures</i></td>
		<td align="center"><img src="IMAGE/SCIENCE8.png" width="400" alt="Le dossier Science avec StormView et Statistiques de température"><br><i>Le dossier Science avec StormView et Statistiques de température</i></td>
	</tr>
</table>

<h3>Productivité : Maximilien CRM, Sample Accounting, Acrodoc, News Master et PresentPoint (APPS)</h3>

Le dossier <b>Productivité</b> du bureau reçoit cinq applications du dépôt <b>OFFICE-0</b>, portées vers Presentation Manager avec l'apparence d'OS/2 et ses menus, chacune en un seul fichier source du dossier <b>APPS</b> :

<table>
	<tr><th>Application</th><th>Source</th><th>Contenu</th><th>Composants d'OS/2</th></tr>
	<tr><td>Maximilien CRM</td><td><code>APPS/MAXIMIZE.PAS</code> (MAXIMIZE.EXE)</td><td>Gestion des relations clients (clone de Maximizer CRM) : moteur MyISAM (.frm, .MYD, .MYI) et SQL intégrés, carnet d'adresses, contacts, notes, journée de travail, opportunités, hotlist, calendrier, courriels, bibliothèque de documents, commandes (OrderDesk), plans d'action, publipostage, rapports, console SQL ; accueil (exemple, nouveau CRM vide, CRM existant).</td><td>Barre de menus de PM (neuf menus, coches), menu contextuel de PM (clic droit, F9) avec ses sous-menus et ses choix grisés, fiches de PM (étiquettes, champs de saisie, cases à cocher, boutons de liste, barre de défilement, Tab et Maj+Tab, F2, F4), listes de PM, visionneuse de rapports avec barres de défilement de PM, boîtes de message et de saisie de PM ; tables, éditeur de texte, chronomètre et À propos dans des fenêtres de PM à part avec de vrais boutons ; boutons de PM sur l'écran d'accueil ; titre de la fenêtre = nom du CRM ouvert.</td></tr>
	<tr><td>Sample Accounting</td><td><code>APPS/SIMPLY.PAS</code> (SIMPLY.EXE)</td><td>Comptabilité (clone de Simply Accounting) : grand livre, comptes, fournisseurs, clients, paie, inventaire, projets, transactions, conciliation, rapports (bilan, état des résultats, journaux), graphiques.</td><td>Barre de menus de PM (neuf menus), fenêtres de la version DOS refaites en contrôles de PM (champs, cases, listes déroulantes, boutons, onglets), boîtes de message de PM.</td></tr>
	<tr><td>Acrodoc</td><td><code>APPS/ACROBAT.PAS</code> (ACROBAT.EXE)</td><td>Visionneuse et éditeur PDF (clone d'Acrobat) : filtres Flate, ASCIIHex, ASCII85, polices, images JPEG, JPEG 2000, JBIG2, CCITT, dégradés, calques ; commentaires (texte, note, surlignage, crayon, formes, tampon, signature, biffure), pages (insertion, rotation, recadrage, filigrane, numérotation), recherche, vignettes, enregistrement incrémental, exportation en texte et en BMP.</td><td>Barre de menus de PM (six menus, coches et choix grisés), rendu dans une image de 256 couleurs (cube 6 x 6 x 6 et gris), formulaires de PM (champs, listes déroulantes, cases à cocher, échantillons de couleur), boîte de fichiers de PM, boîtes de message de PM ; sélecteur de couleurs et boîtes d'information (À propos avec son illustration) dans des fenêtres de PM à part.</td></tr>
	<tr><td>News Master</td><td><code>APPS/NEWS.PAS</code> (NEWS.EXE)</td><td>Mise en page de journaux (clone de NewsMaster) : pages, colonnes, titres, textes, images, polices, impression.</td><td>Barre de menus de PM, menu principal et boîtes de la version DOS en boîtes de PM (boutons, saisies), boîte de fichiers de PM.</td></tr>
	<tr><td>PresentPoint</td><td><code>APPS/POWERPNT.PAS</code> (POWERPNT.EXE)</td><td>Présentations (clone de PowerPoint) : diapositives, texte, formes vectorielles, thèmes, transitions, animations, diaporama, mode plan.</td><td>Barre de menus de PM sur deux lignes (dix menus), boîte de fichiers de PM, boîtes de message et de saisie de PM.</td></tr>
</table>

<img width="640" height="480" alt="Le dossier Productivité du bureau" src="IMAGE/PRODUCTIVITE_OFFICE.png" />

<table>
	<tr>
		<td align="center"><img src="IMAGE/MAXIMIZE.png" width="400" alt="Maximilien CRM"><br><i>Maximilien CRM : carnet d'adresses</i></td>
		<td align="center"><img src="IMAGE/MAXIMIZE_FICHE.png" width="400" alt="Maximilien CRM : fiche de PM"><br><i>Fiche de PM (liste F4 « Statut »)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/MAXIMIZE_MENU.png" width="400" alt="Maximilien CRM : menu contextuel de PM"><br><i>Menu contextuel de PM (clic droit)</i></td>
		<td align="center"><img src="IMAGE/MAXIMIZE_TABLE.png" width="400" alt="Maximilien CRM : table des utilisateurs"><br><i>Table des utilisateurs dans sa fenêtre de PM</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/SIMPLY.png" width="400" alt="Sample Accounting"><br><i>Sample Accounting</i></td>
		<td align="center"><img src="IMAGE/ACROBAT.png" width="400" alt="Acrodoc"><br><i>Acrodoc : LETTRE.PDF</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/ACROBAT_FORMULAIRE.png" width="400" alt="Acrodoc : formulaire de PM"><br><i>Acrodoc : formulaire de PM (filigrane)</i></td>
		<td align="center"><img src="IMAGE/ACROBAT_APROPOS.png" width="400" alt="Acrodoc : À propos"><br><i>Acrodoc : À propos</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/NEWS.png" width="400" alt="News Master"><br><i>News Master : menu principal</i></td>
		<td align="center"><img src="IMAGE/POWERPNT.png" width="400" alt="PresentPoint"><br><i>PresentPoint</i></td>
	</tr>
</table>

Les cinq programmes partagent la couche d'OS/2 du dossier Science (unité Graph, Crt et souris sur la file de messages de PM, image en mémoire montrée par <code>GpiDrawBits</code>) ; la barre de titre et la barre de menus qu'ils dessinaient sont celles d'OS/2. Les fenêtres de PM communes (boucle modale qui garde sa boîte, vue dessinée dans une fenêtre de PM à part dont les boutons sont de vrais boutons de PM transmis au bouton dessiné, l'image d'avant revenant dans la fenêtre principale à la fermeture) servent à Maximilien CRM et à Acrodoc. <b>PMWIN</b> resserre l'espacement des titres d'une barre de menus qui ne tient pas sur une ligne, puis la répartit sur plusieurs lignes (Sample Accounting, PresentPoint) ; <code>WinCalcFrameRect</code> en tient compte.

Ce travail a corrigé deux défauts d'<b>OS2PC</b>, valables pour tous les programmes : <code>FillChar(X, N, ' ')</code> remplissait avec l'octet de poids faible de l'adresse de la chaîne <code>' '</code> au lieu du code du caractère (les champs vides des fiches de Maximilien CRM contenaient des <code>ÿ</code>) ; <code>With F(I)^ Do</code>, où <code>F</code> est une fonction qui rend un pointeur, n'était pas reconnu et les champs étaient pris pour des variables globales (Acrodoc l'emploie 29 fois). Le <code>FindNext</code> d'Acrodoc (recherche du texte suivant), du même nom que <code>FindNext(SR)</code> de l'unité DOS, est renommé.

<h3>Bloc-notes (APPS/NOTEPAD.PAS)</h3>

Le dossier <b>Productivité</b> a maintenant un <b>Bloc-notes</b> (NOTEPAD.EXE, avant Maximilien CRM) : celui de Pasdows 95, une application intégrée au noyau de Pasdows (<code>KERNEL/VMM32.PAS</code>), porté vers l'API d'OS/2 et compilé par OS2PC en un seul fichier source, <code>APPS/NOTEPAD.PAS</code>. Les fenêtres internes, la barre de menus, les boîtes Ouvrir, Enregistrer sous et Rechercher dessinées, le presse-papiers et les boîtes de message du noyau de Pasdows sont remplacés par les composants de Presentation Manager :

<img width="640" height="480" alt="OS/2-0 : le Bloc-notes, boîte Rechercher de PM" src="IMAGE/BLOCNOTES.png" />

<table>
	<tr><th>Élément</th><th>Pasdows 95</th><th>OS/2-0 (Presentation Manager)</th></tr>
	<tr><td>Fenêtre</td><td>Fenêtre interne du noyau</td><td>WinCreateStdWindow : titre, menu système, réduction, agrandissement, liste des fenêtres, bordure de taille, barres de défilement de PM (verticale et horizontale)</td></tr>
	<tr><td>Menus</td><td>Barre de menus dessinée</td><td>Gabarit de menu et WinCreateMenu : Fichier, Édition, Recherche, Aide ; mnémoniques, raccourcis, choix grisés à l'ouverture du menu (WM_INITMENU)</td></tr>
	<tr><td>Ouvrir, Enregistrer sous</td><td>Boîtes dessinées</td><td>Boîte de PM : champ du nom (WC_ENTRYFIELD), répertoire, liste des répertoires et des fichiers (WC_LISTBOX, DosFindFirst), masque, boutons</td></tr>
	<tr><td>Rechercher</td><td>Boîte dessinée</td><td>Boîte de PM : champ de saisie, case Respecter la casse, boutons Suivant et Annuler ; F3 cherche encore</td></tr>
	<tr><td>Presse-papiers, messages</td><td>Du noyau de Pasdows</td><td>Presse-papiers de PM (CF_TEXT) ; WinMessageBox (À propos, « Voulez-vous enregistrer les modifications ? » avec Oui, Non et Annuler)</td></tr>
	<tr><td>Fichiers</td><td>API du noyau</td><td>DosOpen, DosRead, DosWrite (CR LF ; LF seul et Ctrl+Z acceptés à la lecture)</td></tr>
</table>

Texte jusqu'à 256 Ko, sélection à la souris ou avec Maj et les flèches, Annuler (un second Annuler rétablit), Couper, Copier, Coller, Supprimer, Sélectionner tout, Heure/Date (F5), Rechercher (Ctrl+F) et Suivant (F3). Le bureau ouvre les fichiers .TXT, .INI, .LOG, .PAS, .CFG et .SYS avec le Bloc-notes (icône de bloc à spirale), et <code>NOTEPAD fichier</code> l'ouvre depuis l'invite de commandes. Ce travail a corrigé la constante <code>MB_YESNOCANCEL</code> (5 ; la valeur 3 donnait Abandonner, Réessayer, Ignorer) dans le Bloc-notes, Lecteur MP3, Pascal Developer, Audio numérique, Maximilien CRM, Sample Accounting et Acrodoc.

<h3>Bureau : menu Nouveau et fenêtres redimensionnables</h3>

Le menu contextuel du bureau (clic droit sur le fond, ou Maj+F10) et celui d'un dossier ont un sous-menu <b>Nouveau</b> : <b>Dossier</b> (« Nouveau dossier »), <b>Document texte</b> (« Nouveau document.TXT », ouvert par le Bloc-notes), <b>Image bitmap</b> (« Nouvelle image.BMP », une image BMP 24 bits blanche de 320 x 240, ouverte par Paint), <b>Document HTML</b> (« Nouvelle page.HTML », une page HTML minimale, ouverte par le Navigateur Web) et <b>Fichier de commandes</b> (« Nouveau fichier de commandes.CMD »). Un numéro est ajouté si le nom existe déjà.

<img width="640" height="480" alt="OS/2-0 : menu contextuel du bureau, sous-menu Nouveau" src="IMAGE/BUREAU_NOUVEAU.png" />

<h3>Bureau et dossiers : Couper, Copier, Coller, Sélectionner tout, Renommer</h3>

Le menu contextuel d'un objet (bouton 2 sur une icône du bureau ou d'un dossier) a maintenant les commandes d'un explorateur de fichiers :

<table>
	<tr><th>Commande</th><th>Effet</th></tr>
	<tr><td>Ouvrir</td><td>Ouvre l'objet, ou tous les objets choisis.</td></tr>
	<tr><td>Ouvrir dans l'Explorateur</td><td>Sur un dossier : l'Explorateur OS2-Zero sur ce dossier. Aussi « Invite de commandes ici ».</td></tr>
	<tr><td>Modifier (Bloc-notes)</td><td>Sur un fichier de commandes, une page HTML ou un fichier de données : l'ouvre dans le Bloc-notes au lieu de l'exécuter ou de l'afficher.</td></tr>
	<tr><td>Couper (Ctrl+X), Copier (Ctrl+C)</td><td>Met les objets choisis dans le presse-papiers, celui de l'Explorateur OS2-Zero (mémoire partagée <code>\SHAREMEM\EXPLORER.CLP</code> et texte CF_TEXT) : on copie sur le bureau et on colle dans l'Explorateur, ou l'inverse. Un programme ou un objet du système (dossier Jeux, Fenêtre OS/2…) se copie mais ne se coupe pas : Coller en fait un raccourci, comme le Workplace Shell.</td></tr>
	<tr><td>Coller (Ctrl+V)</td><td>Sur le fond : dans le bureau ou le dossier ; sur un dossier : dans ce dossier. Copie d'un lecteur à l'autre, déplacement (DosMove) sur le même lecteur pour Couper, « Copie de nom » si l'objet est collé dans son propre dossier, confirmation avant de remplacer un objet du même nom, refus de coller un dossier dans lui-même.</td></tr>
	<tr><td>Coller le raccourci</td><td>Crée des raccourcis vers les objets copiés.</td></tr>
	<tr><td>Sélectionner tout (Ctrl+A), Inverser la sélection</td><td>Choix de plusieurs objets ; Ctrl+clic ajoute un objet au choix ou l'en retire. Couper, Copier, Supprimer, Ouvrir et Propriétés agissent sur tout le choix.</td></tr>
	<tr><td>Supprimer… (Suppr)</td><td>Une seule confirmation pour plusieurs objets (« Supprimer ces 2 objets ? ») ; les objets du système ne sont jamais supprimés.</td></tr>
	<tr><td>Renommer… (F2)</td><td>Boîte Renommer (le nom sans l'extension est choisi) pour un fichier, un dossier ou un raccourci ; la position de l'icône sur le bureau suit le nouveau nom.</td></tr>
	<tr><td>Propriétés</td><td>Pour les fichiers et dossiers, la boîte Propriétés de l'Explorateur OS2-Zero (<code>EXPLORER /FPROPS fichier…</code>) : type, emplacement, taille, contenu, dates de création, de modification et de dernier accès, attributs modifiables ; pour plusieurs objets, leur taille totale. Sur le fond d'un dossier : les propriétés du dossier.</td></tr>
</table>

Les commandes qui ne s'appliquent pas sont grisées (MIA_DISABLED) : Couper, Supprimer et Renommer sur un objet du système, Coller quand le presse-papiers ne contient pas d'objets.

Le menu du fond du bureau et de chaque dossier a aussi un sous-menu <b>Trier</b>, avec une coche (MIA_CHECKED) sur le choix en cours : <b>Non trié</b> (par défaut : l'ordre d'origine), <b>Par ordre alphabétique</b> et <b>Par catégorie</b> : les dossiers d'abord, puis, dans le dossier Jeux, les jeux par genre (cartes, plateau, réflexion, arcade, dés et sport), les programmes, les documents par type (texte, HTML, WorDium et Excelsior, images, sons) et les raccourcis, chaque catégorie en ordre alphabétique. Le choix est gardé pour chaque dossier dans OS2.INI (application PMSHELL, clé <code>TRI</code>) ; sur le bureau, il remet les icônes en colonnes comme Réorganiser.

<img width="640" height="480" alt="OS/2-0 : dossier Jeux trié par catégorie, sous-menu Trier" src="IMAGE/JEUX_TRI.png" />

<img width="640" height="480" alt="OS/2-0 : menu contextuel d'un objet du bureau" src="IMAGE/BUREAU_MENU_OBJET.png" />

<img width="640" height="480" alt="OS/2-0 : boîte Renommer du bureau" src="IMAGE/BUREAU_RENOMMER.png" />

<img width="640" height="480" alt="OS/2-0 : Propriétés d'un fichier du bureau" src="IMAGE/BUREAU_PROPRIETES.png" />

<img width="640" height="480" alt="OS/2-0 : Supprimer plusieurs objets choisis par Ctrl+A" src="IMAGE/BUREAU_SUPPRIMER.png" />

Les fenêtres à bordure de taille (FCF_SIZEBORDER), dont les dossiers du bureau, se redimensionnent maintenant à la souris : <b>PMWIN</b> reconnaît le bord gauche, droit, haut ou bas et les quatre coins (16 pels) d'un cadre, même quand la souris est sur un contrôle du cadre (les coins du bas débordent sur le bouton de la barre de défilement), capture la souris et suit le glissement par WinSetWindowPos (taille d'au moins 100 x 60 pels) ; la fenêtre cliente reçoit WM_SIZE et se redessine. Le pointeur prend la forme des flèches de taille d'OS/2 (horizontale, verticale ou diagonale, comme SPTR_SIZEWE, SPTR_SIZENS, SPTR_SIZENWSE et SPTR_SIZENESW) dès qu'il survole un bord ou un coin.

<b>Pointeur bloqué en redimensionnement (corrigé)</b> : agrandir l'assistant de l'Outil de migration pouvait laisser la souris « coincée » dans l'état de redimensionnement, sans que même Ctrl+Alt+Suppr en sorte. Le bord saisi était celui de la fenêtre principale, désactivée sous l'assistant : PMWIN commençait le redimensionnement et lui donnait la souris, mais ne remet aucun message de souris à une fenêtre désactivée ; elle ne recevait donc jamais le relâchement du bouton et gardait la souris pour toujours. Maintenant un cadre désactivé ne se redimensionne pas (pas de flèches de taille sur ses bords), le relâchement du bouton 1 termine toujours un redimensionnement, une fenêtre qui tient la souris et qui disparaît ou devient désactivée la rend, et <b>Échap</b> pendant un redimensionnement le défait (taille et position de départ).

<b>Fenêtres recouvertes (clignotement corrigé)</b> : PMWIN dessine les fenêtres de bas en haut, sans découper le dessin d'une fenêtre par celles qui la recouvrent ; une fenêtre du dessous qui se redessine à chaque battement de sa minuterie peint donc par-dessus celles du dessus, qui doivent se redessiner aussitôt : elles clignotaient au-dessus de l'Outil de migration (deux fois par seconde) et d'UniPascal Administration (chaque seconde). Ces deux programmes ne se redessinent plus que si ce qu'ils affichent a changé. Essai : dossier ouvert par-dessus l'Outil de migration en 1024 x 768, quinze captures en trois secondes identiques au pel près (avec l'ancien MIGTOOLS.EXE, deux d'entre elles montraient l'Outil de migration à moitié redessiné). Un découpage général dans PMWIN a été essayé puis retiré : il perdait parfois un dessin.

<b>Tabulation hors des boîtes de dialogue</b> : dans une fenêtre faite d'un cadre et d'une fenêtre cliente (les boîtes d'UniPascal Administration, par exemple), Tab ne changeait pas de champ : seules les vraies boîtes de dialogue de PM le faisaient. <code>WinDefWindowProc</code> traite maintenant Tab et Maj+Tab que la fenêtre ne traite pas : le focus passe au contrôle suivant ou précédent qui a WS_TABSTOP parmi ses enfants, dans l'ordre visuel (de haut en bas, puis de gauche à droite, car des contrôles créés avec HWND_TOP sont empilés à l'envers de leur création), et le texte d'une zone de saisie est choisi en entier.

<b>Menu contextuel des listes</b> : le bouton 2 sur une liste (WC_LISTBOX) choisit la ligne sous le pointeur, puis envoie <code>WM_CONTEXTMENU</code> (position dans la liste) au propriétaire, comme dans PM, qui ouvre son menu par <code>WinPopupMenu</code>. Le presse-papiers garde jusqu'à 32 Ko de texte (16 Ko avant).

<b>Lecteurs</b> : au démarrage du CD-ROM, C: est le CD-ROM ; au démarrage du disque dur où OS/2-0 est installé, C: est sa partition et le CD-ROM reçoit maintenant la première lettre libre après les partitions (D: le plus souvent) : le noyau lit son volume ISO 9660 par l'ATAPI (IDE ou AHCI) avec le même code que le C: d'un démarrage du CD-ROM. Le dossier Lecteurs montre « Lecteur C » et « Lecteur D (CD-ROM) » ; avant, le CD-ROM n'avait pas de lettre et C: était toujours appelé CD-ROM.

<h3 id="securite">Sécurité d'OS/2 (Ctrl+Alt+Suppr)</h3>

Sur ce point, OS2-0 suit Windows NT et <a href="https://github.com/gladir/Pasdows95">Pasdows 95</a> plutôt qu'OS/2. Ctrl+Échap (liste des fenêtres), Alt+Échap (session suivante) et Ctrl+Alt+Verr Num (récupération) ne suffisent pas. <b>Ctrl+Alt+Suppr</b> ne redémarre donc plus l'ordinateur : il ouvre la boîte <b>Sécurité d'OS/2</b> du bureau (PMSHELL.EXE), dans l'apparence de Presentation Manager.

<ul>
	<li><b>Verrouiller l'ordinateur</b> (V) : un écran de la couleur du bureau couvre tout l'écran, LaunchPad compris. Le clavier et la souris ne vont plus aux programmes, qui continuent de tourner. Alt+Échap et Ctrl+Échap ne changent plus de session. <b>Ctrl+Alt+Suppr</b> le déverrouille.</li>
	<li><b>Fermer la session...</b> (F) : après confirmation, tous les programmes sont arrêtés (sauf le bureau et le LaunchPad) et les dossiers ouverts sont fermés ; le bureau reste.</li>
	<li><b>Arrêter...</b> (A) : l'Arrêt du bureau (confirmation, DosShutdown, mise hors tension).</li>
	<li><b>Gestionnaire des tâches</b> (G) : TASKMGR.EXE.</li>
	<li><b>Annuler</b> (Entrée ou Échap).</li>
</ul>

Le noyau signale la combinaison au bureau (<code>KrnSesCtl</code> 24 : le bureau s'inscrit au démarrage, puis demande toutes les 200 ms si elle a été pressée) et ramène Presentation Manager au premier plan si une session plein écran (invite de commandes, session DOS) y était. Sans bureau, le noyau redémarre l'ordinateur comme avant : démarrage, installation, PROTSHELL=CMD.EXE, après l'Arrêt. Il redémarre aussi quand un appui attend depuis plus de 5 secondes, si le bureau ne répond plus.

Sous <b>VirtualBox</b>, Windows (l'hôte) garde pour lui Ctrl+Alt+Suppr : envoyez-le avec la touche hôte (<b>Ctrl droit + Suppr</b>) ou par le menu <i>Entrée, Clavier, Insérer Ctrl-Alt-Suppr</i>. Sous QEMU, utilisez <i>sendkey ctrl-alt-delete</i> dans le moniteur.

<img width="640" height="480" alt="OS/2-0 : Ctrl+Alt+Suppr, Sécurité d'OS/2" src="IMAGE/SECURITE.png" />
<img width="640" height="480" alt="OS/2-0 : ordinateur verrouillé" src="IMAGE/VERROUILLE.png" />

<h3>Calculatrice (CALC.PAS)</h3>

OS/2 Warp 3 n'avait pas de calculatrice. OS/2-0 en a une : celle de Pasdows 95 (<code>APPS/CALC.PAS</code>, programme Win32), portée vers l'API d'OS/2 et l'apparence de Warp. Elle est dans le nouveau dossier <b>Productivité</b> de Système OS2-Zero (objet <b>Calculatrice</b>) ; <code>CALC</code> à l'invite de commandes la lance aussi. Le programme d'installation la copie toujours.

<img width="640" height="480" alt="OS/2-0 : la Calculatrice, ouverte depuis le dossier Productivité du bureau" src="IMAGE/CALCULATRICE.png" />

<table>
	<tr><th>Élément</th><th>Pasdows 95 (Win32)</th><th>OS/2-0 (Presentation Manager)</th></tr>
	<tr><td>Fenêtre</td><td>RegisterClassA, CreateWindowExA, AdjustWindowRect</td><td>WinRegisterClass, WinCreateStdWindow (titre, menu système, réduction, liste des fenêtres, bordure de dialogue : taille fixe), taille du cadre calculée par WinQueryWindowRect</td></tr>
	<tr><td>Menus</td><td>CreateMenu, AppendMenuA</td><td>Gabarit de menu de PM (MENUTEMPLATE) et WinCreateMenu : <u>É</u>dition (Copier Ctrl+C, Coller Ctrl+V), <u>A</u>ffichage (Standard coché, Scientifique désactivé), A<u>i</u>de (À propos)</td></tr>
	<tr><td>Dessin</td><td>GDI : FillRect, crayons, LineTo, TextOutA</td><td>WinFillRect, GpiSetColor, GpiMove, GpiLine, WinDrawText (DT_CENTER, DT_RIGHT, DT_VCENTER) ; origine en bas à gauche</td></tr>
	<tr><td>Apparence</td><td>Boutons en relief de Windows 95</td><td>Boutons poussoirs de PMWIN (blanc et noir à l'extérieur, gris foncé à l'intérieur ; inversés quand enfoncés), affichage en creux comme une zone de saisie, couleurs foncées lisibles même en VGA 16 couleurs</td></tr>
	<tr><td>Clavier et souris</td><td>WM_CHAR, WM_KEYDOWN, SetCapture</td><td>WM_CHAR de PM (KC_CHAR, KC_VIRTUALKEY, KC_CTRL), WM_BUTTON1DOWN/UP, WinSetCapture</td></tr>
	<tr><td>Presse-papiers</td><td>GlobalAlloc, SetClipboardData</td><td>WinOpenClipbrd, WinSetClipbrdData (CF_TEXT, CFI_POINTER), WinQueryClipbrdData</td></tr>
	<tr><td>Séparateur décimal</td><td>GetLocaleInfoA</td><td>Carnet Pays (OS2.INI, PM_National, sDecimal), sinon DosQueryCtryInfo</td></tr>
	<tr><td>Langue</td><td colspan="2">Variable <code>LANGUAGE</code> de CONFIG.SYS : français, anglais, allemand, italien, espagnol</td></tr>
	<tr><td>À propos, bip</td><td>MessageBoxA, MessageBeep</td><td>WinMessageBox, WinAlarm</td></tr>
</table>

Le calcul est celui de Pasdows 95, en double précision : chiffres, virgule, +/-, quatre opérations, racine carrée (<code>sqrt</code>), pourcentage, inverse (<code>1/x</code>), égal qui répète la dernière opération, mémoire (MC, MR, MS, M+, indicateur <b>M</b>), Retour arrière, CE et C ; affichage sur 15 chiffres significatifs, notation scientifique au-delà (<code>1,5e+020</code>). Clavier : chiffres, <code>.</code> ou <code>,</code>, <code>+ - * /</code>, Entrée ou <code>=</code>, <code>@</code> (racine), <code>%</code>, <code>R</code> (1/x), F9 (+/-), Retour arrière, Suppr (CE), Échap (C), Ctrl+L, R, M, P (mémoire), Ctrl+C et Ctrl+V (le texte collé est tapé touche par touche). Les exceptions du coprocesseur sont masquées et chaque résultat est vérifié : une division par zéro ou un dépassement affiche un message (« Impossible de diviser par zéro. », « Dépassement de capacité. ») au lieu d'une TRAP 0010 sous VirtualBox.

<h3>Explorateur OS2-Zero (EXPLORER.PAS)</h3>

Le Workplace Shell d'OS/2 montre les fichiers dans des dossiers d'objets, une fenêtre par dossier. Ce modèle convient à beaucoup de travaux, mais pas à tous : certains utilisateurs veulent parfois un explorateur à deux volets, l'arbre des dossiers d'un côté et le contenu de l'autre. <b>Explorateur OS2-Zero</b> répond à ce besoin sans toucher au bureau : c'est une application de Presentation Manager indépendante (comme un traitement de texte ou la Calculatrice), portée de l'Explorateur Pasdows de Pasdows 95, qui faisait partie du noyau <code>VMM32</code> et devient ici un programme qui utilise l'API d'OS/2. On l'ouvre de deux façons : l'objet <b>Explorateur OS2-Zero</b> du dossier <b>Productivité</b> (Système OS2-Zero), ou le menu contextuel du bureau (bouton 2), entre <i>Gestionnaire des tâches</i> et <i>Navigateur Web</i>. <code>EXPLORER [dossier]</code> à l'invite l'ouvre aussi.

<img width="640" height="480" alt="OS/2-0 : l'Explorateur OS2-Zero (arbre des dossiers et contenu de C:, Grandes icônes)" src="IMAGE/EXPLORATEUR.png" />
<img width="640" height="480" alt="OS/2-0 : l'Explorateur OS2-Zero en mode Détails" src="IMAGE/EXPLORATEUR_DETAILS.png" />

<table>
	<tr><th>Partie</th><th>Description</th></tr>
	<tr><td>Arbre « Tous les dossiers »</td><td>Bureau, Poste de travail, lecteurs (disque, CD-ROM, disquette), dossiers ; cases + et −, traits pointillés, branches dépliées à la demande ; l'arbre suit le dossier affiché. Clavier : flèches haut et bas (le contenu suit), gauche (replier ou remonter), droite (déplier).</td></tr>
	<tr><td>« Contenu de »</td><td><b>Grandes icônes</b> (cellules de 100 × 70 comme Pasdows 95, étiquettes sur deux lignes) ou <b>Détails</b> (nom, taille en Ko, type, date de modification). Dossiers d'abord, puis fichiers, par ordre alphabétique. Barres de défilement, flèches, Début, Fin, Pg.préc., Pg.suiv., une lettre : objet suivant qui commence par elle.</td></tr>
	<tr><td>Barre d'état</td><td>Nombre d'objets ou objet choisi (taille en octets ; espace libre et capacité d'un lecteur), espace disque libre du lecteur.</td></tr>
	<tr><td>Ouvrir (double clic, Entrée)</td><td>Dossier ou lecteur : l'affiche. <code>.EXE</code>, <code>.COM</code> : lance le programme (nouvelle session, comme les objets programme du bureau) ; <code>.CMD</code>, <code>.BAT</code> : par CMD.EXE ; textes et sources (<code>.TXT</code>, <code>.PAS</code>, <code>.INI</code>…) : Pascal Developer ; <code>.WAV</code> : Audio numérique ; <code>.MP3</code>, <code>.M3U</code> : Lecteur MP3 ; <code>.HTM</code> : Navigateur Web.</td></tr>
	<tr><td>Menus</td><td>Fichier (Ouvrir, Nouveau dossier, Supprimer, Renommer, Propriétés, Fermer), Édition (Couper, Copier, Coller, Sélectionner tout, Inverser la sélection), Affichage (Grandes icônes, Détails, Actualiser F5), Aller à (Dossier parent : Retour arrière, Poste de travail), Outils (Connecter un lecteur réseau…, Déconnecter un lecteur réseau…), ? (À propos). Bouton 2 : menu contextuel (voir ci-dessous) ; sur le Poste de travail et ses lecteurs, aussi Connecter et Déconnecter un lecteur réseau ; sur un lecteur réseau, Déconnecter. Tab passe de l'arbre au contenu.</td></tr>
	<tr><td>Propriétés (Alt+Entrée)</td><td>Fichier, dossier ou plusieurs éléments : boîte <b>Propriétés</b> (voir ci-dessous). Lecteur : boîte <b>Propriétés de (C:)</b> de Pasdows 95 (voir ci-dessous).</td></tr>
</table>

<b>Couper, Copier, Coller, Sélectionner tout, Propriétés.</b> L'Explorateur OS2-Zero reprend les nouveautés de l'Explorateur de Pasdows 95 (menus contextuels de Windows 95), avec l'API d'OS/2 :

<ul>
	<li><b>Menus contextuels</b> (bouton 2) : sur un fichier ou un dossier, <i>Ouvrir</i>, <b>Couper</b>, <b>Copier</b>, <b>Coller</b> (dans ce dossier), <i>Supprimer</i>, <i>Renommer</i>, <b>Sélectionner tout</b> et <b>Propriétés</b> ; sur le fond du dossier, <b>Sélectionner tout</b>, <b>Actualiser</b>, <b>Coller</b>, <i>Nouveau dossier</i> et <i>Propriétés</i> ; sur un dossier de l'arbre, <i>Coller</i> et <i>Nouveau dossier</i>.</li>
	<li><b>Sélection multiple</b> : <b>Ctrl+clic</b> ajoute ou retire un élément, <b>Maj+clic</b> (ou Maj+flèches) choisit une plage, <b>Sélectionner tout</b> (<b>Ctrl+A</b>) tout le dossier, <i>Inverser la sélection</i> ; la barre d'état donne « <i>n</i> objet(s) sélectionné(s) » et leur taille. Couper, Copier, Supprimer et Propriétés portent sur tous les éléments choisis (« Voulez-vous vraiment supprimer ces 2 éléments ? ») ; Renommer, sur un seul.</li>
	<li><b>Couper / Copier / Coller</b> (<b>Ctrl+X</b>, <b>Ctrl+C</b>, <b>Ctrl+V</b>) : fichiers et dossiers avec tout leur contenu (<code>DosCopy</code>), d'un lecteur à l'autre (HPFS, NTFS, disque virtuel, lecteurs réseau SMB, depuis le CD-ROM) ; Couper déplace (<code>DosMove</code> sur le même lecteur, sinon copie puis suppression). Copier dans le même dossier crée « Copie de <i>nom</i> », « Copie (2) de <i>nom</i> »… ; un élément qui existe déjà fait demander <i>Voulez-vous le remplacer ?</i> (Oui, Non, Annuler) ; copier un dossier dans lui-même est refusé. La liste des fichiers est gardée dans une mémoire partagée nommée (<code>\SHAREMEM\EXPLORER.CLP</code> : d'un Explorateur à l'autre) et le presse-papiers de PM reçoit leurs chemins en texte (un texte copié ensuite remplace la liste).</li>
	<li><b>Supprimer</b> (<b>Suppr</b>) avec confirmation, dossiers compris ; <b>Renommer</b> (<b>F2</b>) ; <b>Nouveau dossier</b> (« Nouveau dossier », puis la boîte Renommer comme sous Windows).</li>
	<li><b>Propriétés</b> d'un fichier ou d'un dossier (boîte de Presentation Manager) : icône et nom, <b>type</b>, <b>emplacement</b>, <b>taille</b> (« 126 Ko (129 024 octets) »), <b>contenu</b> d'un dossier (fichiers et sous-dossiers, taille totale), dates de <b>création</b>, de <b>modification</b> et de <b>dernier accès</b> (« samedi 21 novembre 2026 22:37:34 ») et <b>attributs</b> <i>Lecture seule</i>, <i>Masqué</i>, <i>Archive</i>, <i>Système</i>, modifiables (<code>DosSetPathInfo</code>) par OK ou Appliquer, grisés sur le CD-ROM. Pour plusieurs éléments : nombre de fichiers et de dossiers, dossier commun, taille totale, attributs communs.</li>
	<li>Un fichier <code>.MP3</code>, <code>.M3U</code> ou <code>.PLS</code> s'ouvre dans le <b>Lecteur MP3</b> (il n'était associé à rien).</li>
</ul>

<img width="640" height="480" alt="OS/2-0 : menu contextuel d'un fichier dans l'Explorateur OS2-Zero (Ouvrir, Couper, Copier, Supprimer, Renommer, Sélectionner tout, Propriétés)" src="IMAGE/EXPLORATEUR_MENU_FICHIER.png" />
<img width="640" height="480" alt="OS/2-0 : l'Explorateur OS2-Zero, deux éléments choisis (Copie de HANOIS.EXE et HANOIS.EXE) et la barre d'état" src="IMAGE/EXPLORATEUR_SELECTION.png" />
<img width="640" height="480" alt="OS/2-0 : Propriétés d'un fichier dans l'Explorateur OS2-Zero (type, emplacement, taille, dates, attributs)" src="IMAGE/EXPLORATEUR_PROPRIETES_FICHIER.png" />
<img width="640" height="480" alt="OS/2-0 : Propriétés de deux éléments dans l'Explorateur OS2-Zero" src="IMAGE/EXPLORATEUR_PROPRIETES_PLUSIEURS.png" />
<img width="640" height="480" alt="OS/2-0 : Coller sur un élément qui existe déjà : Confirmer le remplacement" src="IMAGE/EXPLORATEUR_REMPLACER.png" />

La boîte <b>Propriétés de (C:)</b> d'un lecteur reprend celle de Pasdows 95 : onglet <b>Général</b> avec l'icône du lecteur, son nom de volume (modifiable sur un disque dur ou le disque virtuel : <code>DosSetFSInfo</code> niveau 2, bouton Appliquer), son type et son système de fichiers, l'espace utilisé (bleu) et l'espace libre (magenta) en octets et en Ko, Mo ou Go, la capacité, et un <b>camembert en relief</b> (ellipse et flanc dessinés par segments, part libre dans le sens trigonométrique depuis 0°) avec « Lecteur C » ; onglet <b>Outils</b> (Vérifier maintenant… lance CHKDSK ; sauvegarde et défragmentation grisées) ; onglet <b>Partage</b> ; boutons OK, Annuler, Appliquer ; Tab et Maj+Tab changent d'onglet, Entrée vaut OK, Échap Annuler. Elle s'ouvre par Fichier → Propriétés ou le menu contextuel d'un lecteur dans l'Explorateur, et aussi par le menu contextuel d'un lecteur du dossier <b>Lecteurs</b> du bureau, qui lance <code>EXPLORER /PROPS:C:</code> (la boîte seule). De même, <code>EXPLORER /FPROPS fichier…</code> ouvre seule la boîte Propriétés de fichiers ou de dossiers (menu contextuel du bureau et des dossiers).

<img width="640" height="480" alt="OS/2-0 : Propriétés de (C:) ouvertes depuis le dossier Lecteurs du bureau, avec le camembert de l'espace utilisé et libre" src="IMAGE/EXPLORATEUR_PROPRIETES.png" />

Le portage remplace les services du noyau de Pasdows par l'API d'OS/2 : <code>DosFindFirst</code>/<code>DosFindNext</code> (FILEFINDBUF3 : nom, taille, attributs, date) au lieu du parcours direct des répertoires FAT et ISO 9660 ; <code>DosQueryCurrentDisk</code> pour les lecteurs, <code>DosQueryFSInfo</code> (étiquette de volume, espace libre) et <code>DosQueryFSAttach</code> (nom du système de fichiers) ; <code>DosExecPgm</code> pour ouvrir ; fenêtre standard, gabarit de menu, <code>WinPopupMenu</code> et <code>WinMessageBox</code> de PM. Les icônes de Pasdows 95 (grille de 32 × 32 mise à l'échelle : 32 points dans le contenu, 16 dans l'arbre et les Détails) sont redessinées par <code>WinFillRect</code> et <code>GpiLine</code> ; les reliefs, les en-têtes et la barre d'état gardent l'apparence de Windows 95. Langue : variable <code>LANGUAGE</code> (français, anglais, allemand, italien, espagnol).

<h3>Lecteurs réseau : Connecter un lecteur réseau (SMB.IFS, Windows Server, Samba)</h3>

L'Explorateur OS2-Zero monte maintenant un dossier partagé d'un serveur Windows (Windows Server 2019, 2016, 2022, Windows 10 et 11) ou Samba comme une unité d'OS/2-0 : menu <b>Outils → Connecter un lecteur réseau…</b>, ou bouton 2 sur le <b>Poste de travail</b> (dans l'arbre ou dans le contenu). C'est la boîte de Pasdows 95, faite ici des contrôles de Presentation Manager (liste déroulante, champs de saisie, case à cocher, boutons) :

<img width="640" height="480" alt="OS/2-0 : la boîte Connecter un lecteur réseau de l'Explorateur OS2-Zero (lecteur, chemin \\serveur\partage, nom d'utilisateur, mot de passe, Se reconnecter à l'ouverture de session)" src="IMAGE/EXPLORATEUR_RESEAU.png" />

<table>
	<tr><th>Champ</th><th>Rôle</th></tr>
	<tr><td>Lecteur</td><td>Les lettres libres de D: à Z: ; la première est proposée.</td></tr>
	<tr><td>Chemin</td><td><code>\\serveur\partage</code> : nom DNS ou adresse IP du serveur (par exemple <code>\\192.168.1.10\Public</code>), puis le nom du partage. Les barres obliques <code>/</code> sont acceptées et les <code>\\</code> ajoutés s'ils manquent.</td></tr>
	<tr><td>Nom d'utilisateur</td><td><code>nom</code>, ou <code>DOMAINE\nom</code> pour un compte de domaine Active Directory ; vide : compte invité.</td></tr>
	<tr><td>Mot de passe</td><td>Affiché en astérisques ; il ne reste pas en mémoire : SMB.IFS n'en garde que la clé NT (MD4).</td></tr>
	<tr><td>Se reconnecter à l'ouverture de session</td><td>Le lecteur est gardé dans OS2.INI (application <code>PM_NetworkDrives</code>, clé = la lettre : chemin, utilisateur et clé NT, jamais le mot de passe) ; au démarrage, le bureau (PMSHELL) le rattache sans attendre le serveur : la connexion se fait au premier accès.</td></tr>
</table>

En cas d'échec, une boîte explique pourquoi : serveur injoignable sur le port 445, partage introuvable, nom d'utilisateur ou mot de passe incorrect (le champ du mot de passe est alors sélectionné pour le retaper), accès refusé, lettre déjà utilisée. Une fois connecté, l'Explorateur ouvre le lecteur : <code>partage sur 'serveur' (Z:)</code>, avec l'icône d'un disque branché au réseau. On y lit, copie, renomme, crée et supprime fichiers et dossiers depuis l'Explorateur, les dossiers du bureau (le dossier <b>Lecteurs</b> montre `Lecteur Z (\\serveur\partage)`), CMD.EXE et tous les programmes, comme sur un disque local. <b>Outils → Déconnecter un lecteur réseau…</b> (liste des lecteurs réseau) ou <b>Déconnecter</b> du menu contextuel d'un lecteur réseau le détache et l'oublie dans OS2.INI.

<b>Boîte de progression de la connexion.</b> Après <b>OK</b>, l'Explorateur n'attend plus le serveur dans sa propre file de messages : <code>DosFSAttach</code> tourne dans un fil (<code>DosCreateThread</code>), et une boîte <b>Connexion du lecteur réseau</b> suit la connexion pendant que le reste du système (souris, bureau, autres programmes) continue de répondre. Avant, un serveur qui accepte la connexion TCP mais ne répond pas en SMB laissait l'Explorateur attendre jusqu'à une minute, et la souris semblait gelée. La boîte montre :

<table>
	<tr><th>Partie</th><th>Contenu</th></tr>
	<tr><td>Bandeau</td><td>Ce poste et le serveur reliés par un câble où passent les paquets envoyés (bleu) et reçus (vert) ; l'état (Connexion en cours, Annulation, Échec de la connexion, Connecté) et l'adresse IP du serveur.</td></tr>
	<tr><td>Étapes cochées</td><td>Vérification de la carte réseau (TCP/IP), recherche du serveur (DNS), connexion TCP au port 445, négociation SMB 2, ouverture de session (NTLMSSP), authentification NTLMv2, connexion au partage, lecteur prêt : coche verte et durée pour une étape faite, indicateur qui tourne pour l'étape en cours, croix rouge pour celle qui a échoué.</td></tr>
	<tr><td>Barre de progression</td><td>En blocs, comme celles d'OS/2 ; elle avance pendant l'étape en cours sans jamais s'arrêter, devient verte quand le lecteur est connecté, rouge en cas d'échec.</td></tr>
	<tr><td>Activité réseau</td><td>Paquets et octets envoyés et reçus par la carte depuis le début (<code>TCPIPSTATS</code> de TCPIP32.DLL), nombre de requêtes et de réponses SMB (<code>SMBSTATUS</code> de SMB.IFS), et un petit graphique des paquets par 300 ms (envoyés en cyan, reçus en vert).</td></tr>
	<tr><td>Ligne d'état</td><td>Temps écoulé ; « Le serveur ne répond pas encore : 7,0 s » quand une étape dure plus de 3 s ; le message d'erreur (en rouge) et le détail de SMB.IFS en cas d'échec.</td></tr>
	<tr><td>Boutons</td><td><b>Annuler</b> (ou Échap) abandonne aussitôt : <code>SMBCANCEL</code> fait passer le socket à l'état RESET et arrête les attentes du DNS et de l'ARP (<code>soabort</code> de TCPIP32.DLL), et la boîte Connecter un lecteur réseau revient pour corriger le chemin ou le mot de passe. Après un échec : <b>Réessayer</b> et <b>Fermer</b>. Après la connexion, la boîte se ferme seule et l'Explorateur ouvre le lecteur.</td></tr>
</table>

<img width="800" height="600" alt="OS/2-0 : la boîte Connexion du lecteur réseau de l'Explorateur OS2-Zero pendant l'attente d'un serveur muet (étapes cochées, indicateur sur Négociation du protocole SMB 2, barre de progression, paquets envoyés et reçus, graphique, Le serveur ne répond pas encore : 7,0 s, bouton Annuler)" src="IMAGE/RESEAU_PROGRESSION.png" />
<img width="800" height="600" alt="OS/2-0 : la boîte Connexion du lecteur réseau après un mauvais mot de passe (Authentification NTLMv2 en rouge, Nom d'utilisateur ou mot de passe incorrect, boutons Réessayer et Fermer)" src="IMAGE/RESEAU_PROGRESSION_ECHEC.png" />
<img width="800" height="600" alt="OS/2-0 : la boîte Connexion du lecteur réseau une fois le partage Samba connecté (huit étapes cochées, barre verte à 100 %, Le lecteur E: est connecté)" src="IMAGE/RESEAU_PROGRESSION_OK.png" />

<img width="640" height="480" alt="OS/2-0 : un partage Samba monté en E: et ouvert dans l'Explorateur OS2-Zero (dossiers, fichiers, 18,29 Go libres)" src="IMAGE/EXPLORATEUR_RESEAU_LECTEUR.png" />
<img width="640" height="480" alt="OS/2-0 : le Poste de travail de l'Explorateur OS2-Zero avec le lecteur réseau et son menu contextuel Ouvrir, Déconnecter, Propriétés" src="IMAGE/EXPLORATEUR_RESEAU_POSTE.png" />

<table>
	<tr><th>Élément</th><th>Rôle</th></tr>
	<tr><td><b>SMB.IFS</b> (DLL/SMB.PAS)</td><td>Système de fichiers installable <b>distant</b> (<code>FS_NAME</code> = <code>SMB</code>), comme le Requester de LAN Server : client <b>SMB2</b> (dialectes 2.0.2 et 2.1 ; Windows Server 2019 les accepte toujours, SMB1 n'est pas utilisé), session <b>NTLMv2</b> dans SPNEGO, messages <b>signés</b> (HMAC-SHA256, exigé par les contrôleurs de domaine et par <code>server signing = mandatory</code> de Samba), MD4, MD5, HMAC-MD5 et SHA-256 écrits en Pascal. Il porte le client SMB de Pasdows 95 vers les points d'entrée FS_* d'OS/2 : FS_ATTACH (attacher, détacher, informations), FS_OPENCREATE, FS_READ, FS_WRITE, FS_CHGFILEPTR, FS_CLOSE, FS_FINDFIRST/FINDNEXT/FINDCLOSE (QUERY_DIRECTORY, FILEFINDBUF3 avec dates et attributs), FS_PATHINFO et FS_FILEINFO, FS_MKDIR, FS_RMDIR, FS_DELETE, FS_MOVE (renommage), FS_NEWSIZE, FS_FILEATTRIBUTE, FS_FSINFO (espace libre : FileFsSizeInformation) ; FS_COPY laisse la copie au noyau. Lectures et écritures par blocs de la taille négociée avec le serveur ; une connexion perdue (serveur redémarré, réseau coupé) est rouverte à l'accès suivant. Le transport passe par les sockets de TCPIP32.DLL (port 445). Le point d'entrée <code>SMBLASTERROR</code> donne le texte de la dernière erreur (statut NT du serveur).</td></tr>
	<tr><td><b>DosFSAttach</b>, <b>DosQueryFSAttach</b> (DOSCALLS.DLL)</td><td>L'API d'OS/2 des unités distantes : <code>DosFSAttach("Z:", "SMB", "\\serveur\partage" 0 utilisateur 0 mot de passe 0, cb, FS_ATTACH)</code> attache l'unité, <code>FS_DETACH</code> la détache ; <code>DosQueryFSAttach</code> rend <code>FSAT_REMOTEDRV</code> (4), le nom du FSD (<code>SMB</code>) et le chemin réseau. Le noyau charge <code>C:\SMB.IFS</code> à la première demande (pas de ligne <code>IFS=</code> à ajouter) et lui envoie toutes les opérations de l'unité (<code>KrnDiskCtl</code> 13, 14 et 15).</td></tr>
	<tr><td><b>NET.EXE</b> (NET.PAS)</td><td>La commande <code>NET USE</code> du Requester d'OS/2 à l'invite : <code>NET USE</code> (liste), <code>NET USE Z: \\serveur\partage [motdepasse | *] [/USER:[domaine\]nom]</code>, <code>NET USE * …</code> (première lettre libre en partant de Z:), <code>NET USE Z: /DELETE</code>. <code>*</code> demande le mot de passe sans l'afficher.</td></tr>
</table>

Pour un serveur Windows Server 2019 : partager le dossier (Propriétés → Partage → Partage avancé, et les droits NTFS du compte), vérifier que le pare-feu laisse passer le « Partage de fichiers et d'imprimantes (SMB-Entrée) », port TCP 445. Le nom NetBIOS seul d'un serveur n'est pas résolu (pas de diffusion NetBIOS) : utiliser son nom DNS ou son adresse IP. Sous VirtualBox, la carte en NAT atteint un serveur du réseau local par son adresse IP ; en « accès par pont », OS/2-0 est sur le même réseau que le serveur. Essais : Samba 4 (signature obligatoire, NTLMv2 seulement) depuis QEMU, avec copie de fichiers de 165 Ko et 1,1 Mo dans les deux sens (identiques), MD, REN, RD, DEL, DIR avec les dates, connexion permanente rétablie au redémarrage d'une installation sur disque dur.

<h3>Dossiers partagés de VirtualBox (VBOXSF.IFS)</h3>

Dans une machine virtuelle VirtualBox, les dossiers de <b>Configuration → Dossiers partagés</b> (par exemple <code>BACKUP</code>, un dossier de l'hôte) se connectent maintenant comme une unité d'OS/2-0. Windows les montre sous le nom <code>\\VBOXSVR\BACKUP</code>, mais <code>VBOXSVR</code> n'est pas un serveur SMB : ils passent par le périphérique d'intégration de VirtualBox (VMMDev), sans réseau. La boîte <b>Connecter un lecteur réseau</b> de l'Explorateur OS2-Zero a deux boutons radio, <b>(•) Réseau</b> et <b>( ) VirtualBox</b> : avec VirtualBox, le champ devient <i>Dossier partagé</i> et l'on tape seulement le nom (<code>BACKUP</code>) ; le nom d'utilisateur et le mot de passe sont grisés. Un chemin <code>\\VBOXSVR\nom</code> tapé en mode Réseau passe aussi par VirtualBox (c'est ce chemin, envoyé à SMB.IFS, qui échouait). « Se reconnecter à l'ouverture de session » fonctionne comme pour un partage SMB. À l'invite : <code>NET USE Z: \\VBOXSVR\BACKUP</code>.

<img width="640" height="480" alt="OS/2-0 : la boîte Connecter un lecteur réseau de l'Explorateur OS2-Zero en mode VirtualBox (dossier partagé BACKUP)" src="IMAGE/EXPLORATEUR_VIRTUALBOX.png" />
<img width="640" height="480" alt="OS/2-0 : l'Explorateur OS2-Zero après la connexion : unité E: « BACKUP sur 'VBOXSVR' » avec le contenu du dossier partagé de l'hôte" src="IMAGE/EXPLORATEUR_VIRTUALBOX2.png" />

<table>
	<tr><th>Élément</th><th>Rôle</th></tr>
	<tr><td><b>VBOXSF.IFS</b> (DLL/VBOXSF.PAS)</td><td>Système de fichiers installable distant (<code>FS_NAME</code> = <code>VBOXSF</code>) qui remplace le pilote VBoxSF des Additions invité de VirtualBox. Il programme le VMMDev (PCI 80EE:CAFE) comme VBOXGST.DLL : requêtes HGCM <i>Connect</i> (service <code>VBoxSharedFolders</code> de l'hôte), <i>Call32</i> et <i>Disconnect</i> dont l'adresse est écrite dans le port du périphérique, réponses différées (<code>VINF_HGCM_ASYNC_EXECUTE</code>) attendues sur le drapeau <code>VBOX_HGCM_REQ_DONE</code>, tampons <i>LinAddr</i> dans la région des DLL (adresse linéaire = adresse physique). Fonctions du service (shflsvc.h) : MAP_FOLDER, CREATE (ouvrir, créer, remplacer, consulter), READ, WRITE, CLOSE, LIST, INFORMATION (taille, heures, attributs, espace du volume), REMOVE, RENAME, FLUSH, UNMAP_FOLDER ; noms en UTF-16 convertis depuis et vers la page de codes 850, heures RTTIMESPEC converties en date et heure DOS. Points d'entrée FS_* comme SMB.IFS (DIR, TYPE, COPY, MD, RD, DEL, REN, ATTRIB, espace libre). <code>VBOXSFLASTERROR</code> donne le texte de la dernière erreur : « Ce PC n'est pas une machine virtuelle VirtualBox », « Le dossier partagé BACKUP n'existe pas dans les paramètres de la machine VirtualBox »…</td></tr>
	<tr><td><b>DosFSAttach</b></td><td><code>DosFSAttach("Z:", "VBOXSF", "BACKUP" 0 "" 0 "" 0, cb, FS_ATTACH)</code> ; le noyau charge <code>C:\VBOXSF.IFS</code> à la première demande. NET USE, l'Explorateur et le bureau (connexions permanentes) choisissent VBOXSF pour <code>\\VBOXSVR\…</code>.</td></tr>
</table>

Essais : QEMU n'a pas de VMMDev ; un transport d'essai de VBOXSF.IFS (<code>VBOXSFTEST</code>, appelé seulement par le programme d'essai) envoie les mêmes requêtes HGCM, avec le contenu de leurs tampons, à un simulateur de l'hôte écrit d'après shflsvc.h (un dossier Linux partagé sous le nom BACKUP). Depuis OS/2-0 dans QEMU : NET USE, DIR (racine, sous-dossiers, nom accentué), TYPE, COPY dans les deux sens (fichier de 200 Ko identique), MD, RD, REN, DEL, ATTRIB +R, refus d'effacer un fichier en lecture seule, dossier inconnu, et la boîte de l'Explorateur. Le chemin du vrai VMMDev (port d'entrée-sortie) est celui de VBOXGST.DLL ; il n'a pas pu être essayé ici, faute de VirtualBox.

<h3>Outils réseau : Client FTP (APPS/FTPCLI.PAS)</h3>

Le dossier <b>Outils réseau</b> du bureau contient le <b>Client FTP</b> (FTPCLI.EXE), dans le genre de FileZilla : celui de <a href="https://github.com/gladir/Pasdows95">Pasdows 95</a>, porté de l'API Win32 vers celle d'OS/2 (PMWIN, PMGPI, DOSCALLS, TCPIP32) et compilé par OS2PC en un seul fichier source. Toutes ses fonctions sont reprises :

<ul>
	<li><b>FTP</b> : EPSV/PASV, FEAT, UTF-8, MLSD ou LIST (Unix et MS-DOS) ; <b>SFTP v3</b> sur SSH-2 : curve25519-sha256, clés d'hôte ssh-ed25519 et rsa-sha2-512/256 vérifiées, aes128-ctr, hmac-sha2-256, kex strict, mot de passe ou clavier interactif ; clé d'hôte inconnue présentée avec son empreinte SHA-256, puis mémorisée dans <code>knownhosts.txt</code> (commun avec le Client SSH).</li>
	<li>Barre d'outils, <b>connexion rapide</b> avec historique (<code>recentservers.xml</code>), journal en couleurs, panneaux <b>Site local</b> et <b>Site distant</b> (colonnes triables, sélection multiple, glisser-déposer).</li>
	<li><b>File d'attente</b> avec progression, onglets <i>Fichiers en attente</i>, <i>Transferts échoués</i> et <i>Transferts réussis</i> ; dossiers envoyés et téléchargés avec tout leur contenu ; transferts dans un fil de travail (<code>DosCreateThread</code>, sémaphore).</li>
	<li>Menus déroulants et contextuels : envoyer, télécharger, créer un dossier, supprimer, renommer, copier l'URL, <b>droits d'accès</b> (chmod), commande personnalisée, fichiers masqués, fichier existant (remplacer, reprendre, renommer, ignorer).</li>
	<li><b>Gestionnaire de sites</b> : <code>sitemanager.xml</code> au format de FileZilla 3 (dossiers, protocole, type d'ouverture de session, mot de passe en base64), importation et exportation.</li>
	<li>Les fichiers de configuration sont dans <code>C:\RESEAU\</code> (ou <code>D:\RESEAU\</code> au démarrage du CD-ROM).</li>
</ul>

<img width="640" height="480" alt="OS/2-0 : Client FTP, session SFTP, site local D:, transferts réussis" src="IMAGE/CLIENT_FTP_SFTP.png" />
<img width="640" height="480" alt="OS/2-0 : Client FTP, Gestionnaire de sites (site SFTP)" src="IMAGE/CLIENT_FTP_SITES.png" />
<img width="640" height="480" alt="OS/2-0 : Client FTP, clé d'hôte SSH inconnue et son empreinte SHA-256" src="IMAGE/CLIENT_FTP_HOTE.png" />
<img width="640" height="480" alt="OS/2-0 : Client FTP, droits d'accès d'un fichier distant (chmod)" src="IMAGE/CLIENT_FTP_DROITS.png" />
<img width="640" height="480" alt="OS/2-0 : Client FTP, session FTP" src="IMAGE/CLIENT_FTP.png" />
<img width="640" height="480" alt="OS/2-0 : Client FTP, menu contextuel du site distant" src="IMAGE/CLIENT_FTP_MENU.png" />

Écarts avec l'original : <i>Importer</i> et <i>Exporter</i> du Gestionnaire de sites demandent le chemin dans une boîte de saisie (la boîte standard de fichiers n'existe pas encore) ; <i>Ouvrir</i> un fichier local choisit l'application d'après l'extension, comme l'Explorateur OS2-Zero.

<h3>Outils réseau : Client SSH (APPS/SSHCLI.PAS)</h3>

Le dossier <b>Outils réseau</b> contient aussi le <b>Client SSH</b> (SSHCLI.EXE), dans le genre de MobaXterm : celui de Pasdows 95, porté de Win32 vers Presentation Manager, DOSCALLS et TCPIP32, et compilé par OS2PC en un seul fichier source. Toutes ses fonctions sont reprises :

<ul>
	<li><b>SSH-2</b> : curve25519-sha256, clés d'hôte ssh-ed25519 et rsa-sha2-512/256 vérifiées (<code>knownhosts.txt</code>, commun avec le Client FTP), aes128-ctr, hmac-sha2-256, kex strict, mot de passe ou clavier interactif ; canal session, pty-req, shell ou exec, maintien de la connexion, code de sortie (« Session terminée (code de sortie 3) »).</li>
	<li><b>Terminal xterm</b> : couleurs 16, 256 et RVB, région de défilement, écran alternatif (<code>top</code>, <code>vi</code>), UTF-8 affiché en page de codes, graphismes DEC, historique, sélection, copier, coller, changement de taille (window-change).</li>
	<li>Barre d'outils à grandes icônes, menus Terminal, Sessions, Affichage, Outils, Paramètres, Macros et ?, barre d'état ; <b>onglets des sessions</b> (accueil, jusqu'à 8 sessions, menu contextuel), <b>MultiExec</b> (la frappe va à toutes les sessions), reconnexion.</li>
	<li>Panneau de gauche : <b>connexion rapide</b> (<code>utilisateur@serveur:port</code>) et quatre onglets : <b>Sessions</b> (arbre à dossiers, <code>sessions.xml</code>, mot de passe facultatif en base64), <b>Outils</b> (programmes d'OS/2-0 : Invite de commandes, Gestionnaire des tâches, Gestionnaire de périphériques, Explorateur OS2-Zero, Bloc-notes, Calculatrice, Client FTP, Navigateur Web ; table ASCII, générateur de mots de passe), <b>Macros</b> (enregistrement des frappes, <code>macros.xml</code>) et <b>SFTP</b> (navigateur de la session active : télécharger, envoyer, créer, renommer, supprimer).</li>
	<li>Une tâche par session (<code>DosCreateThread</code>) qui attend le réseau par <b>select</b> ; un contexte SSH par tâche, échangé sous un sémaphore d'exclusion. Pour cela, <b>TCPIP32.DLL</b> exporte maintenant <code>select</code> (ordinal 12, select d'OS/2 : tableau de sockets, délai en millisecondes) et <code>bsdselect</code> (ordinal 32, select de BSD : <code>fd_set</code> et <code>timeval</code>).</li>
	<li>Les fichiers <code>sessions.xml</code>, <code>macros.xml</code>, <code>settings.xml</code> et <code>knownhosts.txt</code> sont dans <code>C:\RESEAU\</code> (ou <code>D:\RESEAU\</code> si C: est en lecture seule).</li>
</ul>

<img width="640" height="480" alt="OS/2-0 : Client SSH, session vers un serveur Linux : ls, couleurs 16, 256 et RVB, UTF-8, graphismes DEC" src="IMAGE/CLIENT_SSH.png" />
<img width="640" height="480" alt="OS/2-0 : Client SSH, top dans l'écran alternatif" src="IMAGE/CLIENT_SSH_TOP.png" />
<img width="640" height="480" alt="OS/2-0 : Client SSH, onglet SFTP du panneau de gauche" src="IMAGE/CLIENT_SSH_SFTP.png" />
<img width="640" height="480" alt="OS/2-0 : Client SSH, nouvelle session" src="IMAGE/CLIENT_SSH_SESSION.png" />
<img width="640" height="480" alt="OS/2-0 : Client SSH, clé d'hôte inconnue" src="IMAGE/CLIENT_SSH_CLE_HOTE.png" />
<img width="640" height="480" alt="OS/2-0 : Client SSH, onglet Outils" src="IMAGE/CLIENT_SSH_OUTILS.png" />

<h3>Outils réseau : Connexion Bureau à distance (APPS/MSTSC.PAS)</h3>

Le dossier <b>Outils réseau</b> contient aussi la <b>Connexion Bureau à distance</b> (MSTSC.EXE, icône d'un écran distant relié à un ordinateur) : le client <b>RDP</b> (Remote Desktop Protocol) de <a href="https://github.com/gladir/Pasdows95">Pasdows 95</a>, porté de Win32 vers Presentation Manager, DOSCALLS et TCPIP32, avec l'apparence d'OS/2 Warp 3, et compilé par OS2PC en un seul fichier source. Il ouvre une session sur <b>Windows Server 2008 à 2022</b> (dont Windows Server 2019), Windows 7 à 11, xrdp ou FreeRDP.

<ul>
	<li><b>Boîte de connexion</b> grise de PM (contrôles natifs) : <b>ordinateur</b> (nom ou adresse, <i>serveur:port</i> si le port n'est pas 3389), <b>nom d'utilisateur</b> (<i>DOMAINE\nom</i> ou <i>nom</i>), <b>mot de passe</b> (masqué), <b>domaine</b> et <b>taille de l'écran</b> (liste déroulante : 640 x 480, 800 x 600, 1024 x 768 ou plein écran) ; menus Connexion et Aide ; Tab et Maj+Tab, Entrée = Connexion, Échap = Quitter. Le dernier ordinateur, l'utilisateur de chaque serveur, le domaine et la taille sont gardés dans OS2.INI (application <code>PM_RemoteDesktop</code>) ; le mot de passe n'est jamais enregistré.</li>
	<li><b>Sécurité</b> : <b>TLS 1.2</b> (ECDHE x25519, AES-128-GCM, SHA-256) et l'authentification au niveau du réseau (<b>NLA</b>) de Windows Server 2019 : <b>CredSSP</b> version 6, NTLMv2 avec signature et scellement RC4, clé publique du serveur liée par SHA-256 avec un nonce, TSCredentials.</li>
	<li><b>Connexion</b> : X.224 (négociation de la sécurité), MCS et GCC, Erect Domain, Attach User, Channel Join, Client Info (ouverture de session automatique), licences, Demand Active / Confirm Active, Synchronize, Control, Font List ; messages d'erreur du serveur en français (mauvais mot de passe, compte désactivé…).</li>
	<li><b>Affichage</b> : mises à jour par le chemin rapide (fast-path, fragments réassemblés) ou classiques, bitmaps non compressés ou compressés en RLE entrelacé (8, 15, 16 et 24 bits), palette ; l'écran distant est gardé dans une image de 24 bits dessinée par <code>GpiDrawBits</code> dans une fenêtre de PM avec barres de défilement, ou en <b>plein écran</b> sans cadre (Ctrl+Alt+Pause ou Ctrl+Alt+Entrée).</li>
	<li><b>Entrées</b> : clavier par codes de balayage, souris (trois boutons) et <b>molette</b> par le chemin rapide ; menu <b>Session</b> : Envoyer Ctrl+Alt+Suppr (aussi Ctrl+Alt+Fin), Plein écran, Déconnecter (avec confirmation, retour à la boîte de connexion).</li>
	<li>La réception tourne dans une tâche (<code>DosCreateThread</code>) qui attend le réseau par <code>select</code> et parle à la fenêtre par <code>WinPostMsg</code> ; l'image de l'écran et les envois sont protégés par des sémaphores d'exclusion (<code>DosRequestMutexSem</code>).</li>
	<li><b>Molette de la souris</b> : ce travail l'a ajoutée à OS/2-0. Le noyau reconnaît la souris PS/2 IntelliMouse (paquets de 4 octets, message « Souris PS/2 a molette (IntelliMouse). » au démarrage), MOUCALLS.DLL produit les événements de molette ($0100 vers le haut, $0200 vers le bas, si le masque des événements les demande) et PMWIN.DLL envoie <code>WM_VSCROLL</code> (SB_LINEUP, SB_LINEDOWN) à la fenêtre sous le pointeur : les listes, les dossiers et les programmes avec une barre de défilement défilent à la molette (pas le bureau).</li>
</ul>

Essayé avec le serveur <b>FreeRDP</b> (shadow, NLA et NTLMv2 obligatoires, 800 x 600) et <b>xrdp</b> (TLS seul) : ouverture de session, affichage, frappe dans un terminal, souris, sélection et collage, molette, défilement, plein écran, mauvais mot de passe, déconnexion. Avec QEMU (<code>-nic user,model=e1000</code>), le serveur de l'hôte est <b>10.0.2.2</b>.

<img width="640" height="480" alt="OS/2-0 : Connexion Bureau à distance, boîte de connexion" src="IMAGE/BUREAU_DISTANCE.png" />
<img width="640" height="480" alt="OS/2-0 : Connexion Bureau à distance, session de 800 x 600 dans une fenêtre (serveur FreeRDP avec NLA)" src="IMAGE/BUREAU_DISTANCE_SESSION.png" />
<img width="640" height="480" alt="OS/2-0 : Connexion Bureau à distance en plein écran" src="IMAGE/BUREAU_DISTANCE_PLEIN_ECRAN.png" />

<h3>Outils réseau : Client GitHub (APPS/GITCLI.PAS)</h3>

Les dossiers <b>Outils réseau</b> et <b>Developer Kit</b> contiennent aussi le <b>Client GitHub</b> (deux objets, le même programme GITCLI.EXE, icône du disque noir de GitHub et d'un graphe de branches), dans le genre de GitHub Desktop : celui de <a href="https://github.com/gladir/Pasdows95">Pasdows 95</a>, porté de Win32 vers Presentation Manager, DOSCALLS, TCPIP32 et TLS32 en un seul fichier source compilé par OS2PC (aucune API d'OS/2 n'a manqué).

<ul>
	<li><b>Git en Pascal</b> : SHA-1, zlib (inflate et deflate), objets libres, <b>packs</b> et index v2, deltas OFS_DELTA et REF_DELTA, index DIRC, .gitignore, statut, <b>fusion à trois voies</b> avec conflits (marqueurs, MERGE_HEAD) et résolution, différences.</li>
	<li><b>Réseau</b> : protocole intelligent en <b>http://</b>, <b>https://</b> (TLS32) et <b>git://</b> : <b>cloner</b>, récupérer, <b>tirer</b>, <b>pousser</b>, publier ; API de GitHub.com avec un jeton (liste des dépôts, publication) ; WININET n'existant pas sous OS/2, un client HTTP/1.1 sur TCPIP32 (Content-Length, « chunked », redirections) ; proxy des Options ou de <code>SET HTTP_PROXY</code> (tunnel CONNECT).</li>
	<li><b>Fenêtre</b> : onglets <b>Modifications</b> (cases à cocher, résumé, description, Valider) et <b>Historique</b>, différences en couleurs, branches (nouvelle, renommer, supprimer, extraire une branche distante), liste des dépôts, boîtes Cloner, Options (jeton, identité, proxy), paramètres du dépôt et « Parcourir » (au lieu de SHBrowseForFolder) ; menus et menus contextuels de PM, contrôles natifs (MLE pour la description) ; fil réseau DosCreateThread ; Explorateur, Invite de commandes et Navigateur Web lancés par DosExecPgm ; réglages dans C:\RESEAU\GITCLI.INI (D:\RESEAU quand C: est en lecture seule).</li>
	<li><b>Corrigé</b> par rapport à Pasdows : le compteur d'avance et de retard (un retard de trop dans un long historique), la touche Tab de la fenêtre principale, le clavier qui ne revenait pas après la fermeture d'une boîte.</li>
	<li><b>Paramètres</b> : <code>GITCLI chemin</code>, <code>/CLONE:url /DIR:chemin</code>, <code>/TEST [/URL:url]... [/RO:url]...</code> : 23 essais (SHA-1, zlib, objets, packs et deltas, statut, diff, historique, branches, fusion et conflit, puis clonage, validation, push et pull sur des serveurs git://, http:// et https://, et clonages de dépôts publics de GitHub.com) ; <code>/INDEX:pack /DIR:chemin</code> indexe un pack reçu dans un dépôt neuf et mesure le temps sur COM1.</li>
	<li><b>Gros dépôts</b> : le noyau d'OS/2-0 ne préempte pas un programme de PM ; pendant un clonage, le fil réseau calculait donc sans rendre la main, et tout le système (pointeur de la souris compris) restait figé pendant la reconstitution des gros fichiers. Cloner OS2-0 lui-même montre bien le problème : 193 versions des images ISO de 26 à 48 Mo, plus de 5 Go à reconstituer et à hacher. Le fil cède maintenant le processeur toutes les 30 ms (DosSleep(0)) dans les longs calculs (inflate, deltas, SHA-1, lectures et écritures). La compression SHA-1 est en assembleur 386 déroulé : elle prenait la moitié du temps. Les objets reconstitués de 2 Mo au plus restent en mémoire (8 Mo en tout) pour les chaînes de deltas : un README.md de 50 versions n'est plus reconstitué depuis la racine de sa chaîne pour chaque version. La barre d'état avance à chaque gros objet. Le Client SVN cède aussi le processeur (MD5, svndiff, fichiers).</li>
	<li><b>OS2PC</b> : en écrivant ce SHA-1 en assembleur, des instructions disparaissaient du binaire sans message. Le lexeur lisait <code>6ED9EBA1h</code> comme le réel 6E9 suivi de <code>D9EBA1h</code>, et <code>08F1BBCDCh</code> comme 8 suivi d'un identificateur. Dans les blocs asm des programmes, <code>db</code>, <code>dw</code>, <code>bswap</code>, <code>jecxz</code>, <code>cli</code> et <code>sti</code> n'étaient pas assemblés. Les constantes hexadécimales à suffixe h sont maintenant lues comme telles pour toutes les cibles, et les blocs asm passent par l'assembleur du noyau (instructions système, <code>db/dw/dd</code>, <code>bswap</code>, <code>jecxz</code>). Une instruction qui ne produit aucun octet est maintenant une erreur de compilation, avec son numéro de ligne. Les PUSH, POP et MOV de registres de segment, sans objet en modèle plat, sont ignorés expressément. Effets sur les binaires : RDTSC (<code>db 0Fh, 31h</code>) est maintenant réellement exécuté dans TLS32.DLL, FTPCLI et MSTSC, au lieu de rendre le contenu d'EAX (une meilleure source d'aléa pour TLS). Do16CLI et Do16STI de PMMERGE.DLL masquent et autorisent vraiment les interruptions. DOSKEY garde son code résident DOS (INT 21h) pour Turbo Pascal seulement : sous OS/2-0, <code>DOSKEY</code> explique que ce mode n'existe pas et <code>DOSKEY /SHELL</code> lance l'interpréteur. Les autres binaires sont identiques octet pour octet, noyau compris.</li>
</ul>

<img width="800" height="600" alt="OS/2-0 : Client GitHub, modifications et différences" src="IMAGE/CLIENT_GITHUB.png" />
<img width="800" height="600" alt="OS/2-0 : Client GitHub, historique" src="IMAGE/CLIENT_GITHUB_HISTORIQUE.png" />
<img width="800" height="600" alt="OS/2-0 : Client GitHub, branches" src="IMAGE/CLIENT_GITHUB_BRANCHES.png" />
<img width="800" height="600" alt="OS/2-0 : Client GitHub, cloner un dépôt" src="IMAGE/CLIENT_GITHUB_CLONER.png" />

<h3>Outils réseau : Client SVN (APPS/SVNCLI.PAS)</h3>

Les dossiers <b>Outils réseau</b> et <b>Developer Kit</b> contiennent aussi le <b>Client SVN</b> (deux objets, le même programme SVNCLI.EXE, icône d'un dossier de copie de travail et des branches d'un dépôt) : le client <b>Subversion</b> de <a href="https://github.com/gladir/Pasdows95">Pasdows 95</a>, dans le genre du Client GitHub, porté de Win32 vers Presentation Manager, DOSCALLS, TCPIP32 et TLS32 en un seul fichier source compilé par OS2PC (aucune API d'OS/2 n'a manqué).

<ul>
	<li><b>Copie de travail</b> (.pasvn) : statut, <b>extraction</b>, <b>mise à jour</b> avec fusion à trois voies (conflits <i>.mine</i> et <i>.rN</i>, résolution), <b>validation</b> (ajouts, dossiers, suppressions, <b>svn:ignore</b>), annulation, <b>branches</b> (création, changement, retour), <b>historique</b> et <b>différences</b> en couleurs lues sur le serveur.</li>
	<li><b>Protocoles</b> : <b>svn://</b> (ra_svn, ANONYMOUS et CRAM-MD5, svndiff0) et WebDAV / HTTP v2 de mod_dav_svn en <b>http://</b> et <b>https://</b> : WININET n'existant pas sous OS/2, un client HTTP/1.1 sur TCPIP32 (connexion gardée, corps « chunked », réponses 100) et TLS32 pour https ; proxy des Options ou de <code>HTTP_PROXY</code> (tunnel CONNECT).</li>
	<li><b>Pour OS/2</b> : fenêtre de PM aux menus, onglets et boîtes de l'original (contrôles PM, MLE pour la description), fil réseau DosCreateThread avec verrou DosCreateMutexSem, réglages dans OS2.INI au lieu de SVNCLI.INI, boîte « Choisir un dossier » (lecteurs et sous-dossiers) au lieu de SHBrowseForFolder, DosExecPgm au lieu de ShellExecute.</li>
	<li><b>Paramètres</b> : <code>SVNCLI dossier</code> ouvre une copie de travail, <code>SVNCLI url dossier</code> en extrait une, <code>/CHECKOUT url dossier</code> extrait sans fenêtre, <code>/USER:</code> et <code>/PASS:</code>, <code>/TEST [urls]</code> : 45 essais (MD5, HMAC-MD5, svndiff, différences, fusions, protocoles, puis extraction, validation, fusion, conflit, annulation, suppression, historique et branches sur un serveur svn://, http:// et https://).</li>
</ul>

<img width="640" height="480" alt="OS/2-0 : Client SVN, copie de travail" src="IMAGE/CLIENT_SVN.png" />
<img width="640" height="480" alt="OS/2-0 : Client SVN, historique et différences" src="IMAGE/CLIENT_SVN_HISTORIQUE.png" />
<img width="640" height="480" alt="OS/2-0 : Client SVN, extraire une copie de travail" src="IMAGE/CLIENT_SVN_EXTRAIRE.png" />

<h3>Outils réseau : Client IRC (APPS/IRCCLI.PAS)</h3>

Le dossier <b>Outils réseau</b> contient le <b>Client IRC</b> (IRCCLI.EXE, icône d'une bulle blanche portant le <b>#</b> d'un canal et d'une bulle jaune de réponse) : un client <b>Internet Relay Chat</b> complet, écrit pour OS2-Zero en un seul fichier source compilé par OS2PC, avec l'apparence d'OS/2 Warp (menus déroulants à mnémoniques, barre d'outils à icônes dessinées, boîtes de dialogue grises) et les seules API d'OS/2 : PMWIN, PMGPI, PMMERGE, DOSCALLS, TCPIP32 et TLS32.

<ul>
	<li><b>Protocole</b> (RFC 1459, RFC 2812 et IRCv3 courant) : connexion TCP (port 6667) ou chiffrée par <b>TLS</b> (port 6697, TLS 1.3 ou 1.2 par TLS32.DLL), mot de passe du serveur (PASS), capacités <b>CAP LS 302</b> (multi-prefix, away-notify, sasl), authentification <b>SASL PLAIN</b>, pseudo de rechange (433), ISUPPORT (PREFIX, CHANTYPES, NETWORK, CASEMAPPING), canaux rejoints automatiquement, PING/PONG et mesure de la latence, reconnexion automatique avec retour dans les canaux, contrôle du débit des envois (anti-inondation), CTCP (ACTION, VERSION, PING, TIME, CLIENTINFO...), textes en UTF-8 ou Latin-1 convertis vers la page de codes 850.</li>
	<li><b>Fenêtre</b> : barre de menus Fichier, Édition, Affichage, Canal, Utilisateur, Options, Fenêtre, Aide ; onglets (état du serveur, canaux, conversations privées, liste des canaux, aide) colorés selon l'activité (message, mention de votre pseudo) ; ligne du sujet et des modes ; zone des messages dessinée par GPI avec horodatage, couleur de chaque pseudo, retrait des lignes suivantes d'un long message, <b>couleurs et mise en forme de mIRC</b> (gras, 16 couleurs, inverse, souligné) ; liste des utilisateurs triée par rang (~ &amp; @ % +) avec menu contextuel (Whois, opérateur, parole, expulser, bannir, ignorer, CTCP) ; barre d'état (pseudo et modes, serveur et chiffrement, latence, nombre d'utilisateurs).</li>
	<li><b>Saisie</b> : historique, complétion des pseudos, des canaux et des commandes par Tab, Alt+1 à Alt+9 pour changer de fenêtre, Pg.Préc / Pg.Suiv ; sélection de lignes à la souris copiées dans le presse-papiers ; double clic sur une adresse http(s):// (Navigateur Web) ou sur un #canal (rejoindre).</li>
	<li><b>Commandes</b> : /join /part /msg /query /me /notice /nick /topic /kick /ban /op /voice /mode /whois /who /away /list /names /invite /ctcp /ignore /raw /server /quit /help et une trentaine d'autres (fenêtre d'aide par /help).</li>
	<li><b>Boîte Connexion</b> : réseaux favoris (Libera.Chat, OFTC, EFnet, IRCnet, Undernet, DALnet, QuakeNet, Rizon, Snoonet ou serveur personnalisé), pseudo et pseudo de rechange, compte SASL ; réglages dans OS2.INI ; les mots de passe ne sont jamais enregistrés. Journaux (si l'option est cochée) dans C:\RESEAU\IRC\.</li>
	<li><b>Pour OS2-Zero</b> : un fil réseau (DosCreateThread) et deux files d'octets protégées par un sémaphore (DosCreateMutexSem) ; l'interface n'attend jamais le réseau. TLS32.DLL a reçu un septième point d'entrée, <b>TLSPENDING</b>, qui indique les enregistrements TLS déjà reçus que <code>select()</code> ne voit plus sur la socket.</li>
</ul>

Essais dans QEMU contre un serveur IRC d'essai : connexion en clair et en TLS 1.3 avec SASL, accueil et MOTD, canal avec ses robots (couleurs, /me, adresses, long message), envoi d'un message et réponse, liste des canaux, menus et boîtes.

<img width="640" height="480" alt="OS2-Zero : dossier Outils réseau avec le Client IRC" src="IMAGE/IRCCLI0.png" />
<img width="640" height="480" alt="OS2-Zero : Client IRC, boîte Connexion à un serveur IRC" src="IMAGE/IRCCLI1.png" />
<img width="640" height="480" alt="OS2-Zero : Client IRC, canal #os2zero" src="IMAGE/IRCCLI2.png" />
<img width="640" height="480" alt="OS2-Zero : Client IRC, liste des canaux" src="IMAGE/IRCCLI3.png" />

<h3>Outils réseau : Client Usenet (APPS/NNTPCLI.PAS)</h3>

Le dossier <b>Outils réseau</b> contient aussi le <b>Client Usenet</b> (NNTPCLI.EXE, icône d'un journal plié devant le globe du réseau) : un lecteur de <b>nouvelles Usenet</b> complet, écrit pour OS2-Zero en un seul fichier source compilé par OS2PC, avec l'apparence d'OS/2 Warp (menus déroulants à mnémoniques, barre d'outils à icônes dessinées, volets à barre de titre, boîtes de dialogue grises) et les seules API d'OS/2 : PMWIN, PMGPI, PMMERGE, DOSCALLS, TCPIP32 et TLS32.

<ul>
	<li><b>Protocole</b> (NNTP, RFC 3977) : connexion TCP (port 119) ou chiffrée par <b>TLS</b> (port 563, TLS 1.3 ou 1.2 par TLS32.DLL), CAPABILITIES, MODE READER, <b>AUTHINFO USER/PASS</b> (aussi quand le serveur la demande en cours de route, code 480), LIST ACTIVE et LIST NEWSGROUPS (descriptions), GROUP, <b>OVER</b> (ou XOVER pour les serveurs anciens), ARTICLE par numéro ou par Message-ID, POST, DATE ; une commande à la fois dans une file ; reconnexion automatique à la commande suivante quand le serveur a fermé une connexion inactive, avec reprise du groupe ouvert.</li>
	<li><b>Fenêtre à trois volets</b> : à gauche les <b>groupes abonnés</b> et leur nombre d'articles non lus ; à droite la <b>liste des articles</b> (marque des non lus, sujet en <b>fils de discussion</b> avec retrait, auteur, date, lignes ; tri par un clic sur l'en-tête d'une colonne) et, dessous, l'<b>article</b> (en-têtes principaux ou tous les en-têtes, texte replié à la largeur du volet, citations <code>&gt; &gt;&gt; &gt;&gt;&gt;</code> en couleur, signature en gris, adresses soulignées). Les séparateurs se déplacent à la souris ; barre d'état (serveur et chiffrement, articles et non lus, activité).</li>
	<li><b>Lecture</b> : MIME (text/plain, format=flowed, quoted-printable, base64, multipart/mixed et alternative, HTML ramené à du texte), jeux de caractères UTF-8, ISO-8859-1/15 et Windows-1252 convertis vers la page de codes 850, en-têtes encodés (RFC 2047) ; <b>pièces jointes</b> MIME et <b>uuencode</b> enregistrées dans C:\RESEAU\NEWS\PJ\ ; double clic sur une adresse http(s):// (Navigateur Web) ou sur un &lt;Message-ID&gt; (l'article cité) ; source de l'article ; copier, rechercher, enregistrer.</li>
	<li><b>Navigation au clavier</b> : N ou Espace (non lu suivant, d'un groupe à l'autre), P, T (fil suivant), M (lu / non lu), K (fil lu), C (groupe lu), R (répondre), Ctrl+N, F5, Tab entre les volets ; marques de lecture gardées par serveur en plages au format des fichiers <b>.newsrc</b> (C:\RESEAU\NEWS\serveur.RC).</li>
	<li><b>Abonnements</b> : la liste de tous les groupes du serveur (des dizaines de milliers chez les grands serveurs) dessinée par le programme, filtre par partie du nom ou motif (<code>comp.os.*</code>), descriptions, groupes modérés, case à cocher par groupe.</li>
	<li><b>Rédaction</b> : nouvel article ou <b>réponse</b> avec texte cité et References, dans un éditeur de texte maison (retour à la ligne automatique à 72 colonnes, citations en couleur, coller, Ctrl+U pour enlever une citation) ; signature ; envoi en UTF-8 8 bits, sujet et nom encodés selon la RFC 2047 ; un article refusé est gardé comme brouillon ; <b>annulation</b> de son propre article (Control: cancel). Identité (nom, adresse, organisation, fuseau horaire, signature) et préférences dans OS2.INI ; le mot de passe n'est jamais enregistré.</li>
	<li><b>Serveurs proposés</b> : Eternal September, Gmane, Solani, serveur local ou personnalisé.</li>
</ul>

Essais dans QEMU contre un serveur NNTP d'essai : connexion en clair et en TLS 1.3, compte demandé par le serveur (480, AUTHINFO USER/PASS), liste des groupes et abonnements, vue d'ensemble d'un groupe en fils, articles en quoted-printable, base64, multipart avec pièce jointe et uuencode, réponse citée envoyée par POST et relue dans le groupe.

<img width="640" height="480" alt="OS2-Zero : dossier Outils réseau avec le Client Usenet" src="IMAGE/NNTPCLI0.png" />
<img width="640" height="480" alt="OS2-Zero : Client Usenet, abonnements aux groupes" src="IMAGE/NNTPCLI1.png" />
<img width="640" height="480" alt="OS2-Zero : Client Usenet, articles en fils de discussion" src="IMAGE/NNTPCLI2.png" />
<img width="640" height="480" alt="OS2-Zero : Client Usenet, rédaction d'une réponse" src="IMAGE/NNTPCLI3.png" />

<h3>Outils réseau : Client Gopher (APPS/GOPHERCL.PAS)</h3>

Le dossier <b>Outils réseau</b> contient aussi le <b>Client Gopher</b> (GOPHERCL.EXE, icône d'un menu Gopher devant le globe du réseau) : un navigateur de l'<b>espace Gopher</b>, le système de documents en réseau né en 1991 à l'Université du Minnesota et toujours vivant (Floodgap, SDF, Quux...). Il est écrit pour OS2-Zero en un seul fichier source compilé par OS2PC, avec l'apparence d'OS/2 Warp (menus déroulants à mnémoniques, barre d'outils à icônes dessinées, barre d'adresse, barre d'état, boîtes de dialogue grises) et les seules API d'OS/2 : PMWIN, PMGPI, PMMERGE, DOSCALLS et TCPIP32.

<ul>
	<li><b>Protocole</b> (Gopher, RFC 1436 ; adresses <code>gopher://hôte:port/Tsélecteur</code>, RFC 4266) : une connexion TCP par requête (port 70 par défaut), sélecteur suivi de CR LF (pour une recherche : sélecteur, tabulation et mots cherchés), réception jusqu'à la fermeture ; fin de menu et de texte par un point seul, points doublés retirés. Toute la connexion (résolution du nom, connexion, envoi, réception) vit dans une <b>tâche séparée</b> (DosCreateThread) qui passe les octets à l'interface par une file protégée par un sémaphore : la fenêtre n'est jamais bloquée et le document s'affiche au fil de l'arrivée ; bouton Arrêter.</li>
	<li><b>Menus</b> dessinés dans la fenêtre avec une <b>icône par type d'élément</b> : dossier (1), feuille (0), loupe (7 recherche), globe (h page Web), terminal (8 et T Telnet), image (g, I, p), son (s), disquette (9, 5 et autres binaires), cercle rouge (3 erreur) ; lignes d'information (i) en noir. Un clic ouvre le lien ; Haut, Bas, Page précédente et suivante, Entrée au clavier ; la barre d'état montre l'adresse du lien sous le pointeur.</li>
	<li><b>Documents texte</b> avec défilement et retour à la ligne automatique ; <b>UTF-8</b> ou <b>Latin-1</b> détecté automatiquement (ou choisi dans Affichage) et converti vers la page de codes 850 ; recherche dans la page, copie de la page ou d'une adresse dans le presse-papiers, enregistrement de la page.</li>
	<li><b>Recherches</b> (type 7) : boîte de saisie des mots cherchés ; les résultats sont un menu comme les autres.</li>
	<li><b>Téléchargements</b> : fichiers binaires, images, sons et documents enregistrés par défaut dans C:\RESEAU\GOPHER\ (boîte d'enregistrement ; phase de la connexion et taille reçue dans la barre d'état) ; les liens <code>h</code> vers une adresse http:// ou https:// s'ouvrent dans le <b>Navigateur Web</b> d'OS2-Zero.</li>
	<li><b>Navigation</b> : Précédent et Suivant (Alt+Gauche, Alt+Droite), Haut (menu parent), Accueil, Actualiser (F5), historique de 64 pages qui garde la position de lecture (Ctrl+H, page about:historique), <b>signets</b> gardés dans OS2.INI (Ctrl+D pour ajouter, Ctrl+B ou menu Signets, page about:signets ; Floodgap, Veronica-2, Gopherpedia, Quux.org et SDF au départ), page d'accueil réglable, aide (F1).</li>
	<li><b>Erreurs</b> présentées en page : sélecteur introuvable (élément de type 3), serveur qui ne répond pas, serveur introuvable (nom inconnu), avec des liens vers la page d'accueil, les signets et l'aide.</li>
</ul>

Essais dans QEMU contre un serveur Gopher d'essai (menus en UTF-8, document texte avec point doublé, texte en Latin-1, recherche de type 7, logithèque) : navigation par clic et au clavier, Précédent, recherche « gopher », téléchargement d'un fichier binaire de 293 Ko dans C:\RESEAU\GOPHER\, ajout d'un signet, pages des signets et de l'historique, sélecteur introuvable et port fermé.

<img width="640" height="480" alt="OS2-Zero : dossier Outils réseau avec le Client Gopher" src="IMAGE/GOPHER0.png" />
<img width="640" height="480" alt="OS2-Zero : Client Gopher, menu d'un serveur Gopher" src="IMAGE/GOPHER1.png" />
<img width="640" height="480" alt="OS2-Zero : Client Gopher, document texte" src="IMAGE/GOPHER2.png" />
<img width="640" height="480" alt="OS2-Zero : Client Gopher, résultats d'une recherche" src="IMAGE/GOPHER3.png" />
<img width="640" height="480" alt="OS2-Zero : Client Gopher, logithèque (fichiers à télécharger)" src="IMAGE/GOPHER4.png" />

<h3>Outils réseau : Messagerie Telegram (APPS/TELEGRAM.PAS)</h3>

Le dossier <b>Outils réseau</b> contient la <b>Messagerie Telegram</b> (TELEGRAM.EXE, icône d'une bulle de conversation et d'un avion en papier) : un client <b>Telegram</b> qui se connecte à un <b>vrai compte</b> en parlant directement aux serveurs de Telegram, comme les applications officielles, avec menus déroulants et boîtes grises d'OS/2.

<ul>
	<li><b>Compte</b> : Telegram n'accepte que les programmes enregistrés. Chaque utilisateur crée sa propre application (gratuite) sur <code>https://my.telegram.org</code> (API development tools) et entre <b>api_id</b> et <b>api_hash</b> dans <b>Options → Paramètres de connexion</b> ; ils restent sur le poste (OS2.INI, application PM_Telegram), jamais dans le source. <b>Aide → Obtenir un api_id</b> donne la marche à suivre.</li>
	<li><b>Connexion</b> (Fichier → Connexion) : numéro de téléphone, code envoyé par Telegram (dans l'application des autres appareils ou par SMS), puis, si le compte en a un, mot de passe de la <b>validation en deux étapes</b> (SRP : PBKDF2-SHA512 à 100 000 tours, calcul modulaire de 2048 bits). La session chiffrée est gardée dans <code>C:\TELEGRAM\SESSION.DAT</code> ; Déconnexion du compte l'efface.</li>
	<li><b>Protocole MTProto 2.0</b> écrit en Pascal : SHA-1, SHA-256, SHA-512, HMAC, PBKDF2, AES-256 en mode IGE, RSA, Diffie-Hellman (multiplication de Montgomery en assembleur 386) pour créer la clé d'autorisation ; messages chiffrés, conteneurs, acquittements, sel du serveur, changements de centre de données (*_MIGRATE_X). Le schéma TL de la couche 237 est écrit dans le source par l'outil hôte <code>TOOLS/MKTL.PY</code> ; un décodeur générique lit chaque réponse en un arbre.</li>
	<li><b>Transports</b> : TCP (format « intermediate », port 443) ou HTTPS (POST <code>/apiw1</code> vers les serveurs web.telegram.org, par TLS32.DLL), avec un mandataire HTTP facultatif ; en mode automatique, TCP puis HTTPS. La tâche réseau tourne à part : la fenêtre n'est jamais bloquée.</li>
	<li><b>Conversations</b> : liste des conversations (personnes, groupes, canaux) à gauche, bulles des messages à droite (les miens à droite), ligne de saisie et bouton Envoyer ; nouveaux messages relevés toutes les 3 secondes (son à l'arrivée), messages plus anciens, recherche d'une conversation, marquer comme lue, enregistrer la conversation ; photos reçues dans une visionneuse ; envoi d'une image JPEG ou BMP.</li>
	<li><b>La caméra</b> (CAMERA.DLL, menu Caméra) : aperçu en direct, <b>photo</b> (encodeur JPEG de base 4:2:0 écrit dans le programme) envoyée dans la conversation, <b>message vidéo</b> de 10 secondes au plus (H.264 du profil de base en macroblocs I_PCM, 8 images par seconde, dans un fichier MP4) et <b>message vidéo rond</b> (240 × 240) comme dans les applications de Telegram ; voyant REC et secondes pendant l'enregistrement. Clavier de la fenêtre de la caméra : P photo, V vidéo, R vidéo ronde, Échap.</li>
	<li><b>Journal du protocole</b> (Options) : étapes de la connexion, transport, mandataire, décalage de l'heure du serveur, erreurs de Telegram.</li>
	<li><b>Limites</b> : pas d'appels vidéo en direct (le protocole VoIP de Telegram demande des codecs et un transport temps réel hors de portée d'une machine 640 × 480 en 16 couleurs) ; la caméra sert aux photos et aux messages vidéo. Pas de « conversations secrètes » (chiffrées de bout en bout), pas d'autocollants animés.</li>
	<li><code>TELEGRAM /TEST [mandataire]</code> écrit sur COM1 les essais du JPEG, du MP4, du calcul SRP et, avec un mandataire, une connexion à un centre de données (clé d'autorisation, help.getNearestDc, auth.sendCode).</li>
</ul>

Essais dans QEMU (carte e1000, caméra USB émulée) : la clé d'autorisation est créée avec un vrai centre de données de Telegram (DC2, par HTTPS à travers un mandataire), l'heure du serveur est lue et la boîte du numéro de téléphone s'ouvre ; un api_id inventé est refusé par Telegram (API_ID_INVALID) ; les photos JPEG et les vidéos MP4 produites par le programme ont été vérifiées par des décodeurs indépendants ; le calcul SRP donne le même résultat qu'une mise en œuvre de référence. La connexion à un compte réel demande l'api_id de l'utilisateur.

<img width="640" height="480" alt="OS2-Zero : dossier Outils réseau avec la Messagerie Telegram et TCP/IP" src="IMAGE/TELEGRAM0.png" />
<img width="640" height="480" alt="OS2-Zero : Messagerie Telegram, fenêtre principale" src="IMAGE/TELEGRAM1.png" />
<img width="640" height="480" alt="OS2-Zero : Messagerie Telegram, Paramètres de connexion" src="IMAGE/TELEGRAM2.png" />
<img width="640" height="480" alt="OS2-Zero : Messagerie Telegram, connexion : numéro de téléphone" src="IMAGE/TELEGRAM3.png" />
<img width="640" height="480" alt="OS2-Zero : Messagerie Telegram, journal du protocole" src="IMAGE/TELEGRAM4.png" />
<img width="640" height="480" alt="OS2-Zero : Messagerie Telegram, caméra : enregistrement d'un message vidéo rond" src="IMAGE/TELEGRAM5.png" />
<img width="640" height="480" alt="OS2-Zero : Messagerie Telegram, Aide : obtenir un api_id" src="IMAGE/TELEGRAM6.png" />

<h3>Outils réseau : Configuration TCP/IP (TCPCFG.PAS)</h3>

Dans le dossier <b>Outils réseau</b>, l'icône <b>TCP/IP</b> ouvre le carnet <b>Configuration TCP/IP</b> (TCPCFG.EXE), à la façon de celui d'OS/2 Warp 4 : reliure à spirale, onglets à droite, boutons Appliquer, Annuler, Par défaut et Aide, menus Fichier, Affichage et Aide. Sans lui, OS2-Zero ne connaît que le mode automatique (DHCP) ; le carnet permet d'en choisir un autre :

<ul>
	<li><b>Réseau</b> : interface lan0 (ou lo, la boucle locale), activer ou désactiver l'interface, adresse par DHCP ou fixe (adresse IP et masque, aussi écrit /24) ;</li>
	<li><b>Routage</b> : passerelle par défaut et table des routes en vigueur ;</li>
	<li><b>Noms d'hôtes</b> : nom de l'ordinateur, domaine local, serveurs DNS principal et secondaire, fichier HOSTS (noms locaux lus avant le DNS : <code>%ETC%\HOSTS</code>, puis <code>C:\HOSTS</code>, puis <code>D:\HOSTS</code>) ;</li>
	<li><b>Général</b> : pilote de la carte (détection automatique, E1000, PCNET, ENA, XENNET ou aucun) ;</li>
	<li><b>Démarrage</b> : Serveur Web, Serveur SSH et Bureau à distance lancés avec OS2-Zero (lignes RUN=) ;</li>
	<li><b>État</b> : carte, lien, adresse, passerelle, DNS, bail DHCP (bouton Renouveler le bail), trames et octets, mis à jour chaque seconde.</li>
</ul>

<b>Appliquer</b> vérifie les valeurs (adresse du réseau ou de diffusion, passerelle hors du sous-réseau, DNS secondaire sans principal, nom invalide), les écrit dans CONFIG.SYS (lignes SET IP_ADDRESS, IP_NETMASK, IP_GATEWAY, IP_DNS, IP_DNS2, IP_DOMAIN, HOSTNAME, IP_INTERFACE, NETDRIVER et RUN=, remplacées à leur place) et les met en service tout de suite, sans redémarrer (TCPIPRENEW dans un fil à part) : PING et IPCONFIG suivent aussitôt. En repassant au DHCP, le carnet demande si l'on garde la passerelle et les DNS fixes. Démarré du CD-ROM, OS2-Zero garde les réglages pour la session seulement. TCPIP32.DLL lit les nouvelles variables (IP_DNS2, IP_DOMAIN, HOSTNAME, IP_INTERFACE=OFF) et le fichier HOSTS ; <code>PING 127.0.0.1</code> et le PING de sa propre adresse répondent maintenant par la boucle locale. IPCONFIG /ALL montre le DNS secondaire et l'interface désactivée. <code>TCPCFG /PAGE:n</code> ouvre une page ; <code>TCPCFG /TEST</code> (et <code>/TEST /NET</code>) écrit 41 essais sur COM1.

Essais dans QEMU : DHCP 10.0.2.15, puis adresse fixe 10.0.2.20 et un nom dans HOSTS, Appliquer : IPCONFIG et PING suivent sans redémarrage ; sur un disque dur HPFS, l'adresse fixe reste en service après un redémarrage complet, et le retour au DHCP rend à CONFIG.SYS son contenu d'origine.

<img width="640" height="480" alt="OS2-Zero : Configuration TCP/IP, page Réseau en adresse fixe" src="IMAGE/TCPCFG1.png" />
<img width="640" height="480" alt="OS2-Zero : Configuration TCP/IP, page État" src="IMAGE/TCPCFG2.png" />
<img width="640" height="480" alt="OS2-Zero : IPCONFIG /ALL et PING d'un nom du fichier HOSTS après le passage en adresse fixe" src="IMAGE/TCPCFG3.png" />
<img width="640" height="480" alt="OS2-Zero : Configuration TCP/IP, page Routage" src="IMAGE/TCPCFG6.png" />

<h3>Outils réseau : Serveur Web (APPS/WEBSRV.PAS)</h3>

Le dossier <b>Outils réseau</b> contient le <b>Serveur Web</b> d'OS/2-0 (WEBSRV.EXE, icône d'un serveur et du globe du Web) : un vrai serveur HTTP et HTTPS, avec ses moteurs de pages <b>PSP</b> (Pascal Server Pages) et <b>ASP</b> (VBScript), et sa console d'administration dans le style du Gestionnaire des services Internet (IIS), aux couleurs et aux reliefs d'OS/2. Tout est dans un seul fichier source compilé par OS2PC : le serveur, TLS 1.3, la cryptographie (SHA-256, AES-GCM, X25519, ECDSA P-256), le compilateur PSP, le compilateur VBScript, la machine qui exécute les pages et la console. Aucune dépendance externe : OS/2-0 se compile toujours avec les seuls outils fournis.

<ul>
	<li><b>Console</b> (<code>WEBSRV</code> sans paramètre, ou bureau → Outils réseau → Serveur Web) : menus déroulants <b>Fichier</b>, <b>Action</b>, <b>Affichage</b>, <b>Outils</b> et <b>?</b> ; barre d'outils (Démarrer, Arrêter, Redémarrer, Actualiser, Ajouter un site, Parcourir) ; à gauche l'<b>arbre</b> du serveur : <i>Sites</i> (chaque site et ses fonctionnalités : Liaisons, Paramètres de base, Document par défaut, Exploration de répertoire, Pages d'erreurs, En-têtes de réponse HTTP, Répertoires virtuels, Authentification, Mappages de gestionnaires, Certificat SSL, Journalisation), <i>Types MIME</i>, <i>Paramètres du serveur</i>, <i>Surveillance</i> et <i>Journal du serveur</i> ; au centre le <b>panneau qui suit l'arbre</b>, comme IIS (page d'accueil avec les icônes des fonctionnalités, listes avec Ajouter, Modifier, Supprimer, formulaires avec Appliquer et Annuler) ; à droite le <b>volet Actions</b> (liens selon la sélection, caché quand la fenêtre est étroite) ; en bas la barre d'état. Appliquer enregistre <code>WEBSRV.CFG</code> et le serveur en marche relit sa configuration sans s'arrêter. La <b>Surveillance</b> trace en direct les requêtes par seconde et les connexions ; <b>Parcourir</b> ouvre le site dans le Navigateur Web d'OS/2-0.</li>
	<li><b>Démarrage</b> : la case <i>Démarrer le serveur Web avec OS/2</i> (page d'accueil du serveur, ou Outils) ajoute ou retire la ligne <code>RUN=C:\WEBSRV.EXE /SERVICE</code> de CONFIG.SYS. <b>Par défaut elle n'est pas cochée</b> : rien n'est chargé au démarrage. Sinon le serveur est lancé détaché, sans fenêtre, avant le bureau. <code>WEBSRV /START</code>, <code>/STOP</code> et <code>/STATUS</code> le pilotent depuis l'invite ; <code>WEBSRV /PSP page [requête]</code> exécute une page sans le réseau ; <code>WEBSRV /PSPOUT fichier page [requête]</code> fait la même chose et écrit le résultat dans un fichier (commande <i>Exécuter la page</i> de Web Developer).</li>
	<li><b>HTTP/1.1</b> : connexions persistantes, GET, HEAD, POST, réponses 304 (If-Modified-Since, If-None-Match), plages (206), documents par défaut, exploration de répertoire, pages d'erreurs personnalisées, en-têtes ajoutés, répertoires virtuels, types MIME, authentification de base, journal W3C par site (<code>LOGS\W3SVCn\exAAMMJJ.LOG</code>).</li>
	<li><b>HTTPS</b> : TLS 1.3 (TLS_AES_128_GCM_SHA256, X25519), certificat ECDSA P-256 auto-signé créé par la console (ou fourni en PEM).</li>
	<li><b>Appliquer</b> et <b>Créer un certificat auto-signé</b> montrent leurs étapes dans la barre d'état (enregistrement de WEBSRV.CFG, relecture par le serveur, chargement du certificat) ; la console attend l'accusé du serveur et signale une erreur de site (certificat impossible à créer ou illisible, port déjà pris) par un message clair, ou un serveur qui ne répond pas après 15 s. Le panneau Certificat SSL montre l'erreur du serveur en rouge.</li>
	<li><b>Hôtes virtuels</b> comme IIS : chaque site a ses liaisons (http ou https, adresse IP, port, nom d'hôte) ; une requête va au site qui répond à l'adresse IP et au port où elle est arrivée et au nom de domaine de son en-tête Host. Les pages .htm et .html partent telles quelles.</li>
	<li><b>PSP</b> : le langage des compilateurs PSP de DEV-COOLS (bloc <code>&lt;% ... %&gt;</code>, <code>&lt;%= ... %&gt;</code>, var, const, type, procédures et fonctions, tableaux, chaînes, boucles, case, unités de la bibliothèque) ; <b>ASP</b> : VBScript (Dim, ReDim, If, For, For Each, Do, While, Select Case, Function, Sub, With, On Error Resume Next). Les deux langages ont les objets d'ASP : Request (QueryString, Form, Cookies, ServerVariables, BinaryRead), Response, Server, Session, Application, Scripting.Dictionary, Scripting.FileSystemObject. Une page est compilée une fois en code intermédiaire (gardée tant que le fichier ne change pas).</li>
	<li><b>Fort trafic sans ralentir OS/2</b> : une seule tâche, sockets non bloquants et select (48 connexions en même temps par serveur), classe de priorité « temps libre » (<code>DosSetPriority</code> : tranches de 10 ms, le reste du système passe devant), pages PSP et ASP exécutées par tranches de 20 000 instructions entre lesquelles les autres connexions avancent, fichiers envoyés par blocs, journal écrit par paquets. Dans QEMU : 760 requêtes par seconde (pages statiques), 230 (pages PSP), un programme de calcul garde les deux tiers du processeur pendant la charge.</li>
	<li><b>Menu contextuel</b> : le bouton 2 de la souris sur un nœud de l'arbre ouvre son menu, comme dans IIS. Sur le serveur et sur <i>Sites</i> : Ajouter un site Web, Démarrer, Arrêter ou Redémarrer le serveur, Créer un certificat, Démarrer avec OS/2, Développer et Réduire tout, Actualiser. Sur un site : Démarrer ou Arrêter le site, Parcourir, Paramètres de base, Liaisons, Explorer le dossier, Ajouter un site, Supprimer le site. Sur une fonctionnalité : Parcourir le site, Accueil du site.</li>
	<li><b>Bases de données externes</b> : les pages PSP et ASP parlent directement à <b>PostgreSQL</b> (protocole v3 ; authentification SCRAM-SHA-256, md5 ou mot de passe en clair) et à <b>MariaDB</b> ou <b>MySQL</b> (protocole 4.1 ; mysql_native_password, et le chemin rapide de caching_sha2_password), sans pilote ni bibliothèque externe : MD5, SHA-1, PBKDF2, HMAC-SHA-256 et les deux protocoles sont dans WEBSRV.PAS. Une page qui attend sa base ne bloque pas le serveur : la machine des pages reprend l'instruction quand la réponse arrive, et les autres connexions sont servies entre-temps (le socket de la base est dans le <code>select</code> du service). Les connexions authentifiées restent en réserve d'une requête à l'autre (même chaîne de connexion ; huit au plus, fermées après une minute sans usage) : une page qui se reconnecte ne refait pas l'authentification.</li>
	<li><b>Machines externes</b> : le serveur écoute sur toutes les adresses de la carte réseau ; les autres ordinateurs du réseau l'atteignent par l'adresse d'OS/2-0 (IPCONFIG). Dans QEMU en réseau « user », il faut une redirection de port (<code>hostfwd=tcp::8080-:80</code>) ; dans VirtualBox ou VMware en accès par pont, l'adresse suffit.</li>
</ul>

Bases de données dans une page PSP (types <code>DatabaseConnection</code> et <code>RecordSet</code>, objet <code>Database</code>) :

<pre>
&lt;%
Var
  Connexion : DatabaseConnection;
  Resultats : RecordSet;
BEGIN
  Connexion := Database.Connect('Provider=PostgreSQL;Server=MONSERVEUR;Database=MaBase;User Id=nom;Password=mdp;');
  Resultats := Connexion.Query('SELECT * FROM ClientsDemo');
  While Not Resultats.Eof Do
  Begin
    WriteLn('Nom      : ' + Resultats['Nom']);
    WriteLn('Prenom   : ' + Resultats['Prenom']);
    Resultats.Next;
  End;
  Resultats.Close;
  Connexion.Close;
END.
%&gt;
</pre>

<ul>
	<li><b>Chaîne de connexion</b> : <code>Provider=PostgreSQL</code> ou <code>Provider=MariaDB</code> (ou <code>MySQL</code> ; sans Provider, le port 5432 ou 3306 décide), <code>Server</code> (ou <code>Host</code>, <code>Data Source</code> ; <code>hôte,port</code> ou <code>hôte:port</code>), <code>Port</code>, <code>Database</code> (ou <code>Initial Catalog</code>), <code>User Id</code> (ou <code>UID</code>), <code>Password</code> (ou <code>PWD</code>) ; ou la forme URL <code>postgresql://nom:mdp@hôte:port/base</code>, <code>mariadb://…</code>, <code>mysql://…</code>.</li>
	<li><b>Connexion</b> : <code>Query(sql)</code> rend un RecordSet ; <code>Execute(sql)</code> rend le nombre de lignes touchées (ou un RecordSet si la requête rend des colonnes) ; <code>Quote(texte)</code> rend un littéral SQL entre apostrophes (pour éviter l'injection SQL) ; <code>Connected</code> ; <code>Close</code> (la connexion retourne à la réserve).</li>
	<li><b>RecordSet</b> : <code>Resultats['Nom']</code> ou <code>Resultats[0]</code> (nom de colonne sans égard à la casse), <code>Eof</code>, <code>Bof</code>, <code>Next</code> (ou <code>MoveNext</code>), <code>MoveFirst</code>, <code>RecordCount</code>, <code>FieldCount</code>, <code>FieldName(i)</code>, <code>Fields('Nom').Name</code> et <code>.Value</code>, <code>RowsAffected</code>, <code>Close</code>. Les entiers, réels et booléens de la base deviennent des nombres et des booléens ; <code>NUMERIC</code> et <code>DECIMAL</code> restent du texte exact (1250.50) ; NULL est vide.</li>
	<li><b>ASP</b> : <code>Set Cn = Server.CreateObject("ADODB.Connection")</code>, <code>Cn.Open "Provider=MariaDB;…"</code>, <code>Set Rs = Cn.Execute("SELECT …")</code>, <code>Rs("Nom")</code>, <code>Rs.Fields("Nom").Value</code>, <code>Rs.Fields.Count</code>, <code>Rs.EOF</code>, <code>Rs.MoveNext</code>, et <code>ADODB.Recordset</code> avec <code>Rs.Open sql, Cn</code>.</li>
	<li><b>Erreurs</b> : une erreur de la base (mot de passe refusé, table inconnue…) arrête la page avec son message et son code SQLSTATE, comme les autres erreurs d'exécution (<code>On Error Resume Next</code> en ASP).</li>
	<li><b>Limites</b> : pas de chiffrement TLS vers la base (le serveur de bases doit accepter les connexions non chiffrées : <code>host</code> dans pg_hba.conf) ; pas de SQL Server pour l'instant ; caching_sha2_password de MySQL 8 n'accepte que le chemin rapide sans TLS : créez l'utilisateur avec mysql_native_password.</li>
	<li><code>WEBSRV /DBTEST</code> vérifie MD5, SHA-1, PBKDF2 et SCRAM-SHA-256 (vecteur de la RFC 7677).</li>
</ul>

<h4>Bases Btrieve locales (FOLDER=)</h4>

Une page PSP, ASP ou PHP peut aussi travailler, en lecture et en écriture, sur une base <b>Btrieve</b> locale : un dossier de fichiers de données (<code>.DAT</code>, <code>.BTR</code>…) décrit par le dictionnaire d'<b>Xtrieve</b> / Btrieve SQL (<code>FILE.DDF</code>, <code>FIELD.DDF</code>, <code>INDEX.DDF</code>). Le moteur Btrieve et sa couche SQL sont écrits dans WEBSRV.PAS : aucun BTRIEVE.EXE, BTRIEVE.NLM ni WBTRV32.DLL n'est nécessaire.

<pre>
&lt;%
Var
  Connexion : DatabaseConnection;
  Resultats : RecordSet;
BEGIN
  Connexion := Database.Connect('FOLDER=madossierbtrieve');
  Resultats := Connexion.Query('SELECT "ID Number", "Last Name", City FROM Customers ORDER BY "Last Name"');
  While Not Resultats.Eof Do
  Begin
    WriteLn(Resultats['Last Name'] + ' (' + Resultats['City'] + ')');
    Resultats.Next;
  End;
  Resultats.Close;
  Connexion.Execute('INSERT INTO Customers ("ID Number", "Last Name", City) VALUES (300, ' + Connexion.Quote('L''Heureux') + ', ''Laval'')');
  Connexion.Execute('UPDATE Customers SET City = ''Sherbrooke'' WHERE "ID Number" = 300');
  Connexion.Execute('DELETE FROM Customers WHERE "ID Number" = 300');
  Connexion.Close;
END.
%&gt;
</pre>

<ul>
	<li><b>Chaîne de connexion</b> : <code>FOLDER=dossier</code> (ou <code>Directory=</code>, <code>Data Directory=</code>, ou <code>Provider=Btrieve;Database=dossier</code>). Un chemin relatif part du dossier de la page (<code>madossierbtrieve</code> pour <code>C:\WWW\SITE1\index.psp</code> → <code>C:\WWW\SITE1\madossierbtrieve</code>), un chemin qui commence par <code>/</code> part de la racine du site ; un chemin complet (<code>D:\DONNEES\BTR</code>) est pris tel quel. ASP : <code>Cn.Open "FOLDER=madossierbtrieve"</code> ; PHP : <code>new PDO('btrieve:madossierbtrieve')</code> (<code>query</code>, <code>exec</code>, <code>prepare</code>/<code>execute</code>, <code>lastInsertId</code>).</li>
	<li><b>SQL</b> : <code>SELECT</code> (<code>DISTINCT</code>, <code>TOP n</code>, <code>WHERE</code>, <code>GROUP BY</code>, <code>HAVING</code>, <code>ORDER BY</code> par expression, alias ou position, <code>LIMIT</code>/<code>OFFSET</code>, <code>COUNT</code>, <code>SUM</code>, <code>AVG</code>, <code>MIN</code>, <code>MAX</code>, <code>LIKE</code>, <code>IN</code>, <code>BETWEEN</code>, <code>IS NULL</code>, <code>UPPER</code>, <code>LOWER</code>, <code>TRIM</code>, <code>SUBSTRING</code>, <code>CONCAT</code>, <code>ROUND</code>, <code>COALESCE</code>…), <code>INSERT</code> (plusieurs lignes ; <code>AUTOINC</code>/<code>IDENTITY</code> → <code>lastInsertId</code>), <code>UPDATE</code>, <code>DELETE</code>, <code>CREATE TABLE</code> (types SQL usuels, <code>PRIMARY KEY</code>, <code>UNIQUE</code>, <code>IDENTITY</code>, <code>USING 'fichier.dat'</code> ; les DDF sont créés s'ils n'existent pas, identiques à ceux d'Xtrieve), <code>CREATE INDEX</code>, <code>DROP TABLE</code>. Noms entre guillemets (<code>"Last Name"</code>) ou crochets. Une clé unique en double rend l'erreur Btrieve 5, une clé non modifiable l'erreur 10.</li>
	<li><b>Format</b> : le format original de Btrieve 5.x (pages de 512 à 4096 octets, FCR en page 0, pointeurs de 32 bits aux mots inversés, arbres B des index avec leurs pages de 12 octets d'en-tête, chaînes des doublons dans l'enregistrement, listes des enregistrements et des pages libérés, table de tri ACS, tous les types de clés : chaîne, entier, réel, réel BASIC, date, heure, décimal, numérique, monnaie, lstring, zstring, non signé, AUTOINC, clés descendantes, sans égard à la casse, nulles). Les pages sont écrites dans l'ordre et le FCR en dernier, avec ses compteurs (enregistrements, pages, dernière page, octets libres, compteur d'usage) tenus comme le fait Btrieve. Les fichiers de Btrieve 6.x (signature <code>FC</code>, deux FCR, table PAT), à longueur variable ou compressés se lisent mais ne s'écrivent pas (erreur 46).</li>
	<li><b>Vérifié</b> : sur les fichiers réels d'un projet de démonstration (CUST.DAT, POL.DAT, FILE/FIELD/INDEX.DDF), 16 séries de 12 000 opérations au hasard (ajouts, suppressions, modifications) comparées à un modèle, puis chaque fichier contrôlé par un vérificateur indépendant (ordre des clés, remplissage des pages, compteurs, chaînes des doublons, listes libres) ; et dans OS/2-0 même, le moteur compilé par OS2PC. 4 000 requêtes SQL au hasard donnent les mêmes résultats que SQLite.</li>
	<li><b>Limites</b> : pas de jointures (<code>JOIN</code>) ; chaînes de 255 caractères au plus ; <code>BEGIN</code>, <code>COMMIT</code> et <code>ROLLBACK</code> sont acceptés mais chaque instruction est écrite aussitôt (pas d'annulation) ; pas de verrous partagés avec un autre programme Btrieve qui aurait le fichier ouvert en même temps.</li>
</ul>

<h4>PHP compilé dans le Serveur Web</h4>

Le Serveur Web exécute aussi les pages <b>.php</b>. Le langage reprend le lexique et la bibliothèque du compilateur <b>PHPCW32</b> du projet DEV-COOLS, réécrits dans WEBSRV.PAS (OS/2-0 reste autonome : rien n'est lu dans un autre projet) et compilés par OS2PC comme le reste du serveur. Il n'y a pas d'interpréteur PHP externe ni de processus par requête : une page .php est <b>compilée une fois</b> vers la même machine que les pages PSP et ASP (instruction <code>opPhp</code> et ses sous-opérations, fonctions intégrées appelées par numéro), gardée tant que le fichier ne change pas, et exécutée par tranches entre lesquelles les autres connexions avancent. Le gestionnaire se coche par site dans la console (<i>Mappages de gestionnaires</i> → <code>*.php : PHP</code>, actif par défaut) et <code>index.php</code> fait partie des documents par défaut. Le Site Web par défaut contient <code>demo.php</code>.

<ul>
	<li><b>Syntaxe</b> : <code>&lt;?php ?&gt;</code>, <code>&lt;?= ?&gt;</code> et le HTML autour ; variables, constantes (<code>define</code>, <code>const</code>, <code>PHP_EOL</code>, <code>PHP_INT_MAX</code>, <code>M_PI</code>…) ; chaînes entre apostrophes et entre guillemets avec interpolation (<code>"$x"</code>, <code>"{$a['k']}"</code>, <code>"$a[0]"</code>), séquences <code>\n \t \x41 \u{e9}</code>, heredoc et nowdoc ; les opérateurs de PHP 8 (<code>. ** ?? ??= &lt;=&gt; === !==</code>, affectations composées, <code>++ --</code>, opérateurs de bits et de décalage, <code>and or xor</code>, ternaire et <code>?:</code>), conversions <code>(int) (float) (string) (bool) (array)</code> ; <code>if/elseif/else</code>, <code>while</code>, <code>do…while</code>, <code>for</code>, <code>foreach</code> (clé, valeur, par référence), <code>switch</code>, <code>break n</code>, <code>continue n</code>, syntaxe alternative (<code>if: … endif;</code>, <code>foreach: … endforeach;</code>…), <code>try/catch/finally</code> acceptés, <code>throw</code> arrête la page avec le message de l'exception (les blocs <code>catch</code> ne sont pas exécutés).</li>
	<li><b>Fonctions</b> : déclarées n'importe où dans la page (appel avant la déclaration), paramètres typés ou non, valeurs par défaut, passage par référence <code>&amp;$x</code>, récursivité, <code>global</code>, <code>static</code>, <code>return</code> ; <code>include</code>, <code>require</code>, <code>include_once</code> et <code>require_once</code> d'un fichier nommé par une constante (inséré à la compilation).</li>
	<li><b>Tableaux</b> : tableaux associatifs ordonnés comme ceux de PHP (clés entières et chaînes, <code>$a[] = x</code>, imbrication, copie à l'affectation), <code>list()</code> et <code>[$a, $b] = …</code>, <code>isset</code>, <code>empty</code>, <code>unset</code>.</li>
	<li><b>Environ 280 fonctions</b> : chaînes (<code>strlen</code>, <code>substr</code>, <code>strpos</code>, <code>str_replace</code>, <code>sprintf</code>/<code>printf</code>, <code>number_format</code>, <code>explode</code>/<code>implode</code>, <code>htmlspecialchars</code>, <code>trim</code>, <code>str_pad</code>, <code>ucwords</code>, <code>wordwrap</code>, <code>md5</code>, <code>sha1</code>, <code>crc32</code>, <code>base64_encode</code>, <code>urlencode</code>, <code>mb_*</code>…), tableaux (<code>count</code>, <code>array_keys</code>, <code>array_merge</code>, <code>array_slice</code>, <code>array_splice</code>, <code>in_array</code>, <code>array_search</code>, <code>sort</code>, <code>asort</code>, <code>ksort</code> et leurs inverses, <code>array_unique</code>, <code>array_column</code>, <code>array_filter</code>, <code>range</code>, <code>compact</code>…), mathématiques, types (<code>gettype</code>, <code>is_*</code>, <code>intval</code>…), affichage (<code>print_r</code>, <code>var_dump</code>, <code>var_export</code>), <b>JSON</b> (<code>json_encode</code>, <code>json_decode</code>), dates (<code>date</code>, <code>mktime</code>, <code>strtotime</code>, <code>checkdate</code>, <code>time</code>), fichiers (<code>file_get_contents</code>, <code>file_put_contents</code>, <code>file</code>, <code>fopen</code>/<code>fgets</code>/<code>fwrite</code>, <code>scandir</code>, <code>glob</code>…), HTTP (<code>header</code>, <code>http_response_code</code>, <code>setcookie</code>), sessions (<code>session_start</code>, <code>$_SESSION</code>), tampons de sortie (<code>ob_start</code>, <code>ob_get_clean</code>).</li>
	<li><b>Superglobales</b> : <code>$_GET</code>, <code>$_POST</code>, <code>$_REQUEST</code>, <code>$_COOKIE</code>, <code>$_SERVER</code> (REQUEST_METHOD, QUERY_STRING, REMOTE_ADDR, HTTP_HOST, SCRIPT_NAME, DOCUMENT_ROOT…), <code>$_FILES</code>, <code>$_ENV</code>, <code>$GLOBALS</code> et <code>$_SESSION</code> (partagée avec la Session des pages PSP et ASP).</li>
	<li><b>Bases de données</b> : <b>mysqli</b> (style procédural <code>mysqli_connect</code>, <code>mysqli_query</code>, <code>mysqli_fetch_assoc</code>, <code>mysqli_num_rows</code>, <code>mysqli_real_escape_string</code>… et style objet <code>new mysqli(...)</code>, <code>$db-&gt;query()</code>, <code>$r-&gt;fetch_assoc()</code>, requêtes préparées <code>prepare</code>/<code>bind_param</code>/<code>execute</code>/<code>get_result</code>, les valeurs étant prises à l'appel de <code>bind_param</code> ; <code>insert_id</code>, <code>affected_rows</code>), <b>pg_*</b> (<code>pg_connect</code>, <code>pg_query</code>, <code>pg_query_params</code>, <code>pg_fetch_assoc</code>, <code>pg_num_rows</code>…) et <b>PDO</b> (<code>new PDO('mysql:host=…;dbname=…', …)</code> ou <code>'pgsql:…'</code>, <code>query</code>, <code>prepare</code> avec <code>?</code> ou <code>:nom</code>, <code>execute</code>, <code>fetch</code>, <code>fetchAll</code>, <code>FETCH_ASSOC</code>, <code>FETCH_NUM</code>, <code>FETCH_COLUMN</code>, <code>fetchColumn</code>, <code>rowCount</code>, <code>lastInsertId</code> (MariaDB/MySQL), <code>beginTransaction</code>, <code>commit</code>, <code>rollBack</code>) ; tout passe par les clients PostgreSQL et MariaDB/MySQL du serveur décrits plus haut, sans bloquer les autres connexions.</li>
	<li><b>Comparé à PHP</b> : les pages d'essai (chaînes, tableaux, fonctions, contrôle, dates et JSON, gabarit, bases mysqli/pg/PDO) donnent, servies par OS/2-0, une sortie <b>identique octet par octet</b> à celle de PHP 8 sur l'hôte (format des réels à 14 chiffres, comparaisons souples de PHP 8, ordre des tableaux, <code>print_r</code>, <code>var_dump</code>). Les entiers sont de 32 bits (<code>PHP_INT_MAX</code> = 2147483647) et passent en réels au débordement, comme PHP sur une machine 32 bits.</li>
	<li><b>Limites</b> : pas de classes ni d'objets définis par la page (les objets mysqli, PDO et leurs résultats existent), donc pas d'exceptions attrapées ; pas de fonctions anonymes ni de <code>match</code>, pas d'expressions régulières <code>preg_*</code> ; <code>include</code> d'un nom calculé à l'exécution n'est pas pris en charge.</li>
	<li><code>WEBSRV /PSP page.php [requête]</code> exécute une page PHP sans le réseau, et Web Developer l'exécute par <i>Exécuter la page</i> (Ctrl+F9).</li>
</ul>

<pre>
&lt;?php
$db = new PDO('mysql:host=MONSERVEUR;dbname=demo', 'nom', 'mdp');
$st = $db-&gt;prepare('SELECT Nom, Prenom FROM ClientsDemo WHERE Solde &gt; ?');
$st-&gt;execute([100]);
foreach ($st-&gt;fetchAll(PDO::FETCH_ASSOC) as $c)
  echo "&lt;li&gt;{$c['Prenom']} {$c['Nom']}&lt;/li&gt;\n";
?&gt;
</pre>

<img width="1024" height="768" alt="OS/2-0 : page demo.php du Site Web par défaut, compilée par le Serveur Web et affichée dans le Navigateur Web" src="IMAGE/SERVEUR_WEB_PHP.png" />

Pour loger PHP dans le serveur, l'image de WEBSRV.EXE a dû rester sous la fenêtre de 4 Mo d'un processus d'OS/2-0 (le chargeur refuse une image plus grande : <i>erreur 8</i>) : les 32 768 entrées des dictionnaires et des tableaux PHP sont allouées sur le tas au démarrage au lieu d'être des variables globales. Un autre piège d'OS2PC a été contourné : <code>S + Chr(0)</code> n'ajoute rien à une chaîne (l'octet nul est pris pour la fin d'une chaîne ASCIIZ temporaire) ; le caractère nul est placé directement par <code>S[Length(S)] := Chr(0)</code>.

<img width="1024" height="768" alt="OS/2-0 : Serveur Web, accueil du Site Web par défaut, volet Actions" src="IMAGE/SERVEUR_WEB.png" />
<img width="1024" height="768" alt="OS/2-0 : page PSP servie par le Serveur Web dans le Navigateur Web" src="IMAGE/SERVEUR_WEB_PSP.png" />
<img width="640" height="480" alt="OS/2-0 : Serveur Web, surveillance en direct" src="IMAGE/SERVEUR_WEB_SURVEILLANCE.png" />
<img width="640" height="480" alt="OS/2-0 : Serveur Web, liaisons d'un site" src="IMAGE/SERVEUR_WEB_LIAISONS.png" />

Pour le Serveur Web, le système a reçu :
<ul>
	<li><b>TCPIP32.DLL, côté serveur</b> : <code>listen</code>, <code>accept</code> (file des connexions et réserve de tampons par socket d'écoute), <code>ioctl</code> (FIONBIO, FIONREAD), <code>setsockopt</code>, <code>getsockopt</code>, <code>getsockname</code>, <code>getpeername</code> ; 96 sockets ; émission par fenêtre glissante (plusieurs segments en vol), réémission par minuterie, retransmission rapide, MSS du correspondant, sockets laissés par un programme terminé récupérés ; <code>select</code> sur 128 sockets ; cache ARP de 64 adresses qui apprend des trames reçues ; <b>boucle locale</b> (127.0.0.1, <code>localhost</code> et la propre adresse de l'ordinateur : les paquets ne passent pas par la carte), pour que le Navigateur Web et CURL d'OS/2-0 atteignent le serveur ; un programme qui démarre pendant la demande DHCP d'un autre l'attend au lieu d'échouer.</li>
	<li><b>Pilotes réseau</b> : anneaux de réception plus grands (E1000 48 descripteurs, PCNET 64) pour les rafales de nombreux clients.</li>
	<li><b>Noyau</b> : ligne <code>RUN=</code> de CONFIG.SYS (jusqu'à 8 programmes détachés lancés avant le bureau) ; classe de priorité « temps libre » (<code>DosSetPriority</code>, KrnTaskCtl 36 : tranche de 10 ms, puis deux tours passés) ; recherche dans les répertoires du CD-ROM (ISO 9660) en une passe avec reprise à la dernière position : ouvrir ou interroger un fichier passe de 100 ms à 0,1 ms.</li>
</ul>

En écrivant les clients des bases de données, deux autres pièges d'OS2PC ont été contournés dans WEBSRV.PAS : un littéral chaîne contenant <code>#0</code> (<code>Salt + #0#0#0#1</code>) est coupé au premier octet nul (les littéraux sont rangés en chaînes ASCIIZ) ; et, dans un <code>With</code>, un champ nommé <code>Port</code> est pris pour le tableau <code>Port[]</code> de Turbo Pascal (le champ s'appelle <code>DbPort</code>).

Un troisième défaut d'OS2PC a été <b>corrigé</b> dans le compilateur : dans un <code>With</code>, un champ portant le nom d'une fonction ou d'une procédure du programme appelait celle-ci au lieu de lire le champ. Dans <code>With Sites[K] Do ... YesNo(Psp)</code>, le champ booléen <code>Psp</code> appelait la fonction <code>PSp(N)</code> des pages PHP, sans argument : elle ajoutait des espaces sans fin à une chaîne bornée à 255 caractères. Tout <i>Appliquer</i> de la console tournait donc sans fin, et comme un programme de Presentation Manager n'est pas préempté, OS/2-0 semblait figé (souris immobile). Le champ du <code>With</code> actif a maintenant priorité, dans les expressions comme dans les instructions, comme en Pascal ; une construction complète ne change que WEBSRV.EXE (et OS2PC.EXE).

Ce travail a corrigé deux défauts d'<b>OS2PC</b>, valables pour tous les programmes :
<ul>
	<li><b>Paramètre chaîne écrasé avant l'appel</b> : une chaîne passée en paramètre (un littéral, une concaténation, un résultat de fonction) est formée dans l'anneau des 256 chaînes temporaires (STRRING). Si un paramètre <i>suivant</i> appelait une fonction qui en usait plus de 256 (une boucle de concaténations : <code>L := L + Chr(...)</code> sur tout CONFIG.SYS), l'anneau faisait le tour et recouvrait le premier paramètre avant l'appel. <code>Check('Démarrer le serveur Web avec OS/2', AutoStartOn, ...)</code> recevait ainsi un libellé d'un caractère. Le tampon de l'anneau d'un paramètre chaîne suivi d'autres paramètres est maintenant <b>épinglé</b> (<code>_TPRT_STRPIN</code>) jusqu'à ce que tous les paramètres soient évalués ; l'allocateur de l'anneau (<code>_TPRT_RINGNEXT</code>) saute les tampons épinglés, et l'appelé recopie toujours ses paramètres chaîne dès son entrée.</li>
	<li><b>Adresse dans le résultat d'une fonction</b> : <code>@F^[I]</code>, <code>@F(X)^.Champ</code> ou <code>Move(F^[0], Dest, N)</code>, où <code>F</code> rend un pointeur, donnaient l'adresse du code de la fonction (ou la valeur de l'élément) au lieu de l'adresse de l'élément. La fonction est maintenant appelée et les suffixes (<code>^</code>, <code>[ ]</code>, <code>.</code>) s'appliquent au pointeur rendu, pour <code>@</code> comme pour les paramètres VAR et sans type.</li>
</ul>

<h4>Analyse de la sécurité du Serveur Web</h4>

Comme pour le Serveur SSH et le Bureau à distance, <b>Outils → Analyse de la sécurité...</b> de la console ouvre un compte rendu de la configuration du Serveur Web (tous les sites de WEBSRV.CFG) :
<ul>
	<li><b>Note globale sur 100</b> et verdict (Bon, Correct, Moyen, Insuffisant ; un risque interdit « Bon », deux « Correct », trois ou plus donnent au plus « Moyen »), <b>jauge</b>, compteurs et <b>graphique par domaine</b> (chiffrement, authentification, protection, exposition, surveillance).</li>
	<li><b>Points de contrôle</b> marqués <b>OK</b>, <b>!</b> (attention), <b>X</b> (risque) ou <b>i</b> (information), qui nomment le premier site en cause : HTTPS sur tous les sites (aucun : risque) ; TLS 1.3 seulement ; certificat auto-signé ou fourni ; HTTP et HTTPS sans <code>Strict-Transport-Security</code> ; authentification de base sur http (mot de passe en clair : risque) ou protégée par HTTPS ; mot de passe de l'authentification de base faible ou gardé en clair dans WEBSRV.CFG ; URL protégées (<code>..</code>, <code>\</code>, <code>:</code> refusés) ; délai de connexion (Slowloris) ; limites (connexions, POST, en-têtes) ; délai des pages actives ; dossier sensible publié (racine d'un disque, dossier du système, C:\WWW avec WEBSRV.CFG : risque) ; exploration de répertoire ; en-têtes de sécurité (<code>X-Content-Type-Options</code>, <code>X-Frame-Options</code>, <code>Content-Security-Policy</code>) ; en-tête <code>Server</code> qui annonce la version ; pages actives PSP, ASP, PHP ; démarrage avec OS/2 ; journal W3C de chaque site.</li>
	<li>Un clic sur une ligne (ou les flèches) affiche sa <b>recommandation</b> ; <b>Explication...</b> (ou double clic) donne le détail ; <b>Enregistrer le rapport</b> écrit <code>C:\WWW\SECURITE.TXT</code>. En ligne de commande : <code>WEBSRV /AUDIT</code>.</li>
</ul>
Exemples (essais sous Linux) : configuration par défaut (un site, http et https) : 88 / 100, « Correct » (certificat auto-signé, pas de HSTS, en-têtes de sécurité absents, version annoncée) ; site « Intranet » en http seulement avec authentification de base (mot de passe court), racine <code>C:\</code>, exploration active, journal coupé, délai de connexion de 600 s : 45 / 100, « Insuffisant » (5 risques). Dans QEMU (OS/2-0) : boîte ouverte par Outils, ligne choisie, recommandation affichée.

<img width="640" height="480" alt="OS/2-0 : Serveur Web, Outils → Analyse de la sécurité : note 88 / 100 (Correct), jauge, barres par domaine, points de contrôle, recommandation du point choisi" src="IMAGE/WEBSRV_SECURITE.png" />

<h4>Aide → Architecture (Serveur Web)</h4>

<b>? → Architecture...</b> ouvre une fenêtre de schémas techniques en trois pages (boutons ou flèches gauche et droite ; mêmes schémas dans les trois serveurs, dessinés par GPI dans le programme) :
<ul>
	<li><b>1. Requête</b> : le chemin d'une requête en onze étapes numérotées, du navigateur (GET, Host, cookies, POST ; TCP 80/443) jusqu'au journal : TCPIP32.DLL (select, 48 connexions non bloquantes), TLS 1.3 (SNI, X25519, ECDSA), lecture (en-têtes de 16 Ko), analyse HTTP/1.1, contrôle de l'URL (<code>..</code>, <code>\</code>, <code>:</code> : 403), site (hôte virtuel : IP, port, Host/SNI), authentification de base (401), chemin (racine ou répertoire virtuel, documents par défaut, exploration), gestionnaire selon l'extension (<b>.psp .asp .php</b> : page compilée ; autres : fichier statique, type MIME, 304, Range 206), réponse, envoi par blocs de 16 Ko en enregistrements AES-128-GCM, journal W3C ; à côté, les fichiers de C:\WWW et la console qui parle au service par <code>\SHAREMEM\WEBSRV</code>.</li>
	<li><b>2. Pages</b> : les pages actives <b>.psp</b> (Pascal, unités de UNIT\), <b>.asp</b> (VBScript) et <b>.php</b> passent par leur compilateur vers un code intermédiaire commun gardé en mémoire tant que le fichier ne change pas ; la machine du serveur les exécute par tranches (les autres connexions avancent), avec les objets Request, Response, Session, Application, Server, les bases (Btrieve local, PostgreSQL SCRAM-SHA-256, MariaDB/MySQL) ; la sortie (8 Mo au plus) devient la réponse HTTP puis passe par TLS jusqu'au navigateur.</li>
	<li><b>3. Sécurité</b> : TLS 1.3 du serveur et certificats par site, contrôles de chaque requête, WEBSRV.CFG, la mémoire partagée (état, compteurs, commandes), le démarrage (console, CONFIG.SYS, ligne de commande) et l'analyse de la sécurité.</li>
</ul>

<img width="640" height="480" alt="OS/2-0 : Serveur Web, ? → Architecture, page 1 : chemin d'une requête en onze étapes du navigateur au journal W3C" src="IMAGE/WEBSRV_ARCHITECTURE.png" />
<img width="640" height="480" alt="OS/2-0 : Serveur Web, ? → Architecture, page 2 : pages actives .psp, .asp, .php, compilateur, machine du serveur, objets, bases de données, sortie" src="IMAGE/WEBSRV_ARCHITECTURE_PAGES.png" />

<b>Correctif : TRAP 0010 de WEBSRV.EXE pendant l'installation d'UniPascal.</b> Sous VirtualBox, l'étape « Initialisation de la base » d'UniPascal Administration (<code>WEBSRV /PSPOUT ... SETUP.PSP</code>) s'arrêtait parfois sur <code>SYS3175 : WEBSRV.EXE ... TRAP 0010 (Erreur virgule flottante) EIP=0012FC70</code>, sans journal <code>SETUP.LOG</code>. L'adresse est dans le noyau : la fonction <code>strtod</code> (le <code>Val</code> des réels des programmes OS2PC). Pour savoir si <code>chaîne + valeur</code> est une addition ou une concaténation, les pages PSP testent la chaîne par <code>Val</code> ; un identifiant ou un sel hexadécimal tiré au hasard qui commence par exemple par <code>2e9137</code> faisait calculer 10<sup>9137</sup>. Les programmes OS2PC démasquent, comme Free Pascal, le dépassement (mot de contrôle x87 1332h) : un vrai processeur lève alors l'exception (VirtualBox et VMware imposent CR0.NE par VT-x), alors que QEMU ne la vérifiait qu'aux instructions FWAIT, d'où des essais qui passaient. Corrections :
<ul>
	<li><b>noyau</b> : <code>strtod</code> et <code>sprintf</code> masquent les exceptions x87 pendant leur calcul, effacent les indicateurs (FNCLEX) et rendent le mot de contrôle du programme ; un exposant trop grand donne l'infini (comme le <code>strtod</code> du C et le <code>Val</code> de Free Pascal), un exposant trop petit donne zéro, sans boucler jusqu'à 10 000 ;</li>
	<li><b>noyau</b> : CR0.NE est activé : une exception x87 non masquée arrive en TRAP 0010 partout, comme sous VirtualBox ;</li>
	<li><b>WEBSRV</b> : une chaîne qui ne vaut un nombre qu'en débordant (« 2e9137 ») n'est plus prise pour un nombre : <code>'2e9137' + 'x'</code> donne <code>2e9137x</code> ;</li>
	<li><b>essai</b> : un programme OS2PC fait <code>Val('2e9137')</code> suivi d'un FWAIT dans QEMU : EXCEPTION 10 avec l'ancien noyau, aucune avec le nouveau (régression <code>fpu.sh</code>).</li>
</ul>

<h3>Outils réseau : Serveur Bureau à distance (APPS/RDPSRV.PAS)</h3>

<b>RDPSRV.EXE</b> (dossier <b>Outils réseau</b> du bureau, objet « Serveur Bureau à distance ») fait d'OS/2-0 un serveur <b>RDP</b> (port 3389) : le bureau d'OS/2-0 s'affiche dans la <b>Connexion Bureau à distance</b> de Windows (mstsc), dans FreeRDP, Remmina ou le client MSTSC d'OS/2-0, et se commande au clavier et à la souris. Tout le code est dans <code>APPS/RDPSRV.PAS</code> (6 600 lignes, compilé par OS2PC) : TLS, CredSSP, NTLM, RDP et la fenêtre de Presentation Manager. Aucun processus ne tourne tant que le programme n'est pas lancé : le serveur est une tâche du programme et s'arrête avec lui.

<ul>
	<li><b>Fenêtre dans le style d'OS/2</b> : menus déroulants <b>Fichier</b> (Quitter, F3), <b>Serveur</b> (Démarrer, Arrêter, Déconnecter la session, Paramètres...), <b>Utilisateurs</b> (Gérer les utilisateurs..., Ajouter un utilisateur...), <b>Options</b> (Démarrer avec OS/2, Afficher le journal) et <b>Aide</b> ; panneau d'état : serveur (port, sécurité, empreintes SHA-1 et SHA-256 du certificat à comparer avec celles que montre le client), session ouverte (compte, adresse, client, durée, octets, images), compteurs et journal récent.</li>
	<li><b>Paramètres</b> (boîte Serveur → Paramètres) : port d'écoute, déconnexion après une inactivité, nombre d'échecs avant le verrouillage d'une adresse et durée du verrouillage, intervalle d'examen de l'écran, journal, démarrage avec OS/2.</li>
	<li><b>Utilisateurs</b> : un compte et un mot de passe sont obligatoires (aucune connexion possible sans compte) ; la boîte Utilisateurs ajoute, change le mot de passe (saisie masquée et confirmation) et supprime ; mots de passe de 8 caractères au moins, avec des lettres et des chiffres. RDPSRV.USR ne garde que le hachage NT (MD4), comme la base SAM de Windows, jamais le mot de passe. Noms d'utilisateur comme sous Windows : 1 à 20 caractères, <b>espaces permis</b> (« Jean Tremblay »), sans accents ni <code>" / \ [ ] : ; | = , + * ? &lt; &gt; @</code>, majuscules et minuscules confondues ; en ligne de commande, le nom avec espaces se met entre guillemets : <code>RDPSRV /ADDUSER:"Jean Tremblay" /PASSWORD:...</code>.</li>
	<li><b>CONFIG.SYS</b> : Options → Démarrer avec OS/2 ajoute (ou retire) la ligne <code>RUN=C:\RDPSRV.EXE /START /MIN</code> ; lancé ainsi avant le bureau, le programme attend Presentation Manager puis démarre le serveur. Désactivé par défaut.</li>
	<li><b>Paramètres de la ligne de commande</b> : <code>/?</code> (aide), <code>/START</code> (serveur démarré tout de suite), <code>/PORT:n</code> (port pour cette fois), <code>/MIN</code> (fenêtre réduite), <code>/ADDUSER:nom /PASSWORD:mot</code> et <code>/DELUSER:nom</code> (comptes, installation automatisée), <code>/SELFTEST</code> (MD4, MD5, SHA-256, HMAC-MD5, RC4, hachage NT, NTOWFv2 de MS-NLMP, FILETIME).</li>
</ul>

<b>Sécurité</b> (le serveur peut servir en production ; rien ne passe en clair) :
<ul>
	<li>seule la sécurité « hybride » est acceptée : TLS puis <b>NLA</b> (CredSSP) ; un client qui ne propose que la sécurité RDP d'origine (RC4 sans authentification du serveur) ou TLS sans NLA est refusé dès la négociation X.224 (HYBRID_REQUIRED_BY_SERVER) ;</li>
	<li><b>TLS 1.3</b> (TLS_AES_128_GCM_SHA256) ou <b>TLS 1.2</b> (ECDHE-ECDSA-AES128-GCM-SHA256 avec extended master secret), échange de clés <b>X25519</b> (confidentialité persistante) ; SSL 3, TLS 1.0 et 1.1 refusés ; certificat <b>ECDSA P-256</b> auto-signé créé au premier démarrage (RDPSRV.PEM) ;</li>
	<li>authentification <b>avant</b> l'ouverture de la session : <b>NTLMv2</b> seulement (LM et NTLMv1 refusés), vérification du MIC des trois messages NTLM, liaison CredSSP à la clé publique du certificat (version 5 et plus : condensats SHA-256 avec le nonce du client ; versions 2 à 4 : clé publique) contre un intermédiaire, puis TSCredentials comparés au compte (nom et mot de passe) ;</li>
	<li>comparaisons en temps constant, même travail pour un compte inconnu, une seconde d'attente après chaque échec, <b>verrouillage d'une adresse</b> après 5 échecs (5 minutes, réglable), 30 s pour négocier et s'authentifier, déconnexion après inactivité (réglable), une seule session à la fois (un deuxième client est refusé) ;</li>
	<li>toutes les longueurs reçues (TLS, DER, NTLM, X.224, MCS, GCC, entrées) sont vérifiées avant usage ; clés et mots de passe effacés de la mémoire après usage ;</li>
	<li>journal <b>RDPSRV.LOG</b> : démarrages, authentifications, échecs (avec la raison), refus, verrouillages, sessions et leur durée.</li>
</ul>

<b>RDP</b> : X.224 (négociation), MCS et GCC (canaux, canaux virtuels acceptés et ignorés), Client Info, licence (STATUS_VALID_CLIENT), Demand Active (système OS/2 annoncé au client) et Confirm Active, synchronisation, Control, Font Map ; l'écran part en <b>bitmaps de 16 bits</b> codés en <b>RLE entrelacé</b> (MS-RDPBCGR : fonds, répétitions, images) par tuiles de 64 × 64 qui ont changé depuis l'examen précédent (comparaison de la mémoire de l'écran), sur le chemin rapide (fast-path, ou le chemin lent si le client ne le connaît pas) ; Refresh Rect et Suppress Output (client réduit) sont suivis ; l'écran est celui de Presentation Manager en VGA 16 couleurs (écran fantôme) ou en VESA 8, 15, 16, 24 et 32 bits. Le <b>clavier</b> (codes de touches, touches étendues, verrouillages) et la <b>souris</b> (position absolue, trois boutons, molette) sont rendus à OS/2-0 comme s'ils venaient du clavier et de la souris : le noyau traite le code de touche (<code>KrnKbdCtl</code> 5) comme une frappe (disposition du clavier, Ctrl+Alt+Suppr, sessions DOS) et MOUCALLS.DLL place le pointeur sans accélération ; une machine sans souris PS/2 ni contrôleur 8042 (AWS EC2) a une souris dès la première connexion. <code>WINQUERYFRAMEBUFFER</code> (PMWIN.DLL, ordinal 1012) donne l'adresse et le format de l'écran.

Essais : sous Linux, le même source compilé par Free Pascal (<code>fpc -Mtp -O1 APPS/RDPSRV.PAS</code>, écran d'essai) accepte <b>xfreerdp</b> (FreeRDP 2) : NLA et TLS 1.3, image juste (couleurs, dégradé, carré animé), clavier et souris reçus, mauvais mot de passe (LOGON_FAILURE 0xC000006D), client sans NLA ou sans TLS refusé, verrouillage après 5 échecs ; TLS 1.2 vérifié avec OpenSSL. Dans QEMU, RDPSRV démarré par CONFIG.SYS (<code>RUN=</code>) est rejoint par xfreerdp depuis l'hôte (640 × 480 × 16 couleurs et 1024 × 768 × 32 bits) : menus ouverts et compte créé dans la boîte Utilisateurs entièrement depuis le client, puis connexion avec ce nouveau compte.

<h4>Analyse de la sécurité du Bureau à distance</h4>

Comme pour le Serveur SSH, <b>Serveur → Analyse de la sécurité...</b> ouvre un compte rendu de l'état du serveur RDP :
<ul>
	<li><b>Note globale sur 100</b> avec un verdict (<b>Bon</b> à partir de 90, <b>Correct</b> à partir de 75, <b>Moyen</b> à partir de 55, sinon <b>Insuffisant</b> ; un risque interdit « Bon », deux « Correct », trois ou plus donnent au plus « Moyen »), <b>jauge</b> de dix segments, nombre de points forts, de points à surveiller et de risques, et <b>graphique par domaine</b> (chiffrement, authentification, protection, exposition, surveillance).</li>
	<li><b>Points de contrôle</b> marqués <b>OK</b>, <b>!</b> (attention), <b>X</b> (risque) ou <b>i</b> (information) : TLS 1.3 ou 1.2 seulement (AES-128-GCM, X25519) ; RDP jamais en clair (NLA exigée) ; certificat propre à l'ordinateur ; certificat auto-signé (le client avertit : vérifier l'empreinte) ; NTLMv2 seulement avec MIC et liaison au certificat ; mots de passe gardés en hachage NT (MD4 sans sel, exigé par NTLM : un RDPSRV.USR volé permettrait le « pass-the-hash ») ; noms de comptes devinables (Administrator, admin, user…) ; verrouillage des adresses ; un essai par connexion ; une connexion à la fois avec 30 s pour s'authentifier (une connexion lente retarde les autres) ; port 3389 très visé ; déconnexion après inactivité (jamais par défaut) ; canaux virtuels ignorés (ni presse-papiers, ni lecteurs, ni imprimantes partagés) ; démarrage avec OS/2 ; journal ; échecs et adresses verrouillées.</li>
	<li>Un clic sur une ligne affiche sa <b>recommandation</b> ; <b>Explication...</b> (ou double clic) donne le détail ; <b>Paramètres...</b> ouvre les paramètres puis revient à l'analyse refaite ; <b>Enregistrer le rapport</b> écrit <code>C:\RDPSRV\SECURITE.TXT</code>. En ligne de commande : <code>RDPSRV /AUDIT</code>.</li>
</ul>
Exemples (essais sous Linux) : compte <code>Administrator</code>, réglages par défaut : 83 / 100, « Correct » (hachage NT, nom devinable, une connexion à la fois, port 3389, sessions jamais fermées) ; compte « Jean Tremblay », port 3390, inactivité de 20 minutes : 93 / 100, « Bon » ; journal coupé et verrouillage après 30 échecs : 70 / 100, « Moyen ». Dans QEMU (OS/2-0) : boîte ouverte par le menu Serveur, ligne choisie, Explication....

<img width="640" height="480" alt="OS/2-0 : Serveur Bureau à distance, Serveur → Analyse de la sécurité : note 83 / 100 (Correct), jauge, barres par domaine, points de contrôle, recommandation du point choisi" src="IMAGE/RDPSRV_SECURITE.png" />

<h4>Aide → Architecture (Bureau à distance)</h4>

<b>Aide → Architecture...</b> ouvre trois pages de schémas techniques :
<ul>
	<li><b>1. Couches</b> : la pile du serveur, du client RDP (mstsc, FreeRDP, Remmina ; TCP 3389) à OS/2-0 : TCPIP32.DLL, X.224 (PROTOCOL_HYBRID seulement), TLS 1.3/1.2 (AES-128-GCM, X25519, certificat ECDSA P-256), CredSSP (NLA : SPNEGO, NTLMv2, MIC, liaison à la clé publique), MCS/GCC puis RDP (Client Info, licence, capacités), chemin rapide (tuiles 64 × 64, 16 bits, RLE entrelacé ; touches, souris absolue) ; à côté, les fichiers de C:\RDPSRV, PMWIN.DLL (mémoire d'image) et le noyau (KrnKbdCtl 5, MOUCALLS).</li>
	<li><b>2. Connexion</b> : diagramme de séquence en treize étapes, de la négociation X.224 à la poignée de main TLS, aux trois messages NTLM dans CredSSP (défi, AV_PAIRS, NTLMv2, MIC), à la vérification du hachage NT, à pubKeyAuth et aux TSCredentials, puis MCS (Connect Initial/Response, Erect, Attach, Channel Join), Client Info, licence, Demand/Confirm Active et chemin rapide.</li>
	<li><b>3. Écran</b> : l'image (mémoire d'image, tuiles qui changent, conversion 16 bits, RLE, Bitmap Update de 16 Ko au plus, TLS) et les entrées (TS_FP_INPUT_EVENT, KrnKbdCtl 5, MOUCALLS.DLL, synchronisation des verrous, fin de session).</li>
</ul>

<img width="640" height="480" alt="OS/2-0 : Serveur Bureau à distance, Aide → Architecture, page 1 : pile X.224, TLS, CredSSP, MCS/GCC, RDP, chemin rapide" src="IMAGE/RDPSRV_ARCHITECTURE.png" />
<img width="640" height="480" alt="OS/2-0 : Serveur Bureau à distance, Aide → Architecture, page 2 : connexion pas à pas (NLA) en treize étapes" src="IMAGE/RDPSRV_ARCHITECTURE_NLA.png" />

<h3>Outils réseau : Serveur SSH (APPS/SSHSRV.PAS)</h3>

<b>SSHSRV.EXE</b> (dossier <b>Outils réseau</b> du bureau, objet « Serveur SSH ») fait d'OS/2-0 un serveur <b>SSH-2</b> (port 22) : <code>ssh nom@adresse</code> (OpenSSH, PuTTY, Client SSH d'OS/2-0…) ouvre la ligne de commande <b>CMD.EXE</b> d'OS/2-0 (CMD.PAS), et <code>ssh nom@adresse commande</code> exécute <code>CMD.EXE /C commande</code> et rend son code de sortie. Tout le code est dans <code>APPS/SSHSRV.PAS</code> (environ 5 000 lignes, compilé par OS2PC) : transport, authentification et connexion SSH, cryptographie et fenêtre de Presentation Manager. Aucun processus ne tourne tant que le programme n'est pas lancé : le serveur est une tâche du programme et s'arrête avec lui.

<ul>
	<li><b>Fenêtre dans le style d'OS/2</b> : menus déroulants <b>Fichier</b> (Exporter une clé d'accès, Importer une clé d'accès, Informations de connexion, Quitter F3), <b>Serveur</b> (Démarrer, Arrêter, Déconnecter la session, Paramètres...), <b>Utilisateurs</b> (Gérer les utilisateurs..., Ajouter un utilisateur...), <b>Options</b> (Démarrer avec OS/2, Afficher le journal, Nouvelle clé d'hôte...) et <b>Aide</b> ; panneau d'état : serveur (port, chiffrement, <b>empreinte SHA256 de la clé d'hôte</b> au format d'OpenSSH, à comparer à la première connexion), session ouverte (compte, adresse, client, durée, octets, programme, algorithmes), compteurs et journal récent.</li>
	<li><b>Paramètres</b> (boîte Serveur → Paramètres) : port d'écoute (22 par défaut), déconnexion après une inactivité (30 min par défaut), essais de mot de passe par connexion, échecs avant le verrouillage d'une adresse et durée du verrouillage, délai pour s'authentifier, programme de la session (CMD.EXE si vide), journal, démarrage avec OS/2. Un changement de port redémarre le serveur.</li>
	<li><b>Utilisateurs</b> : un compte et un mot de passe sont obligatoires (aucune connexion possible sans compte) ; la boîte Utilisateurs ajoute, change le mot de passe (saisie masquée et confirmation) et supprime ; mots de passe de 8 à 64 caractères, avec des lettres et des chiffres ; noms de 1 à 32 caractères (lettres sans accents, chiffres, <code>. _ -</code>). SSHSRV.USR ne garde jamais le mot de passe : <b>PBKDF2-HMAC-SHA-256</b> avec un sel aléatoire de 16 octets et 20 000 tours (le nombre de tours est enregistré avec chaque compte).</li>
	<li><b>CONFIG.SYS</b> : Options → Démarrer avec OS/2 ajoute (ou retire) la ligne <code>RUN=C:\SSHSRV.EXE /START /MIN</code> ; lancé ainsi avant le bureau, le programme attend Presentation Manager puis démarre le serveur. Désactivé par défaut (activé par l'Outil de migration pour AWS).</li>
	<li><b>Paramètres de la ligne de commande</b> : <code>/?</code> (aide), <code>/START</code> (serveur démarré tout de suite), <code>/PORT:n</code> (port pour cette fois), <code>/MIN</code> (fenêtre réduite), <code>/ADDUSER:nom /PASSWORD:mot</code> et <code>/DELUSER:nom</code> (comptes, installation automatisée), <code>/SELFTEST</code> (SHA-256, HMAC-SHA-256 de la RFC 4231, PBKDF2, AES-128 de FIPS-197, AES-GCM, X25519 de la RFC 7748, P-256).</li>
	<li><b>Session</b> : le noyau ouvre un <b>pseudo-terminal</b> (<code>KrnSesCtl</code> 25 à 29 : créer, lire, écrire, fermer, état) : CMD.EXE tourne dans une session à lui, son écran part au client en séquences ANSI et UTF-8 (comme la console série), les touches du client (séquences ANSI des flèches, F1 à F12, Inser, Suppr…, UTF-8) vont au clavier de cette session. Le pseudo-terminal est fermé (programme arrêté) à la fin de la session, et aussi si SSHSRV s'arrête.</li>
</ul>

<b>Sécurité</b> (le serveur peut servir en production ; rien ne passe en clair) :
<ul>
	<li><b>SSH-2 seulement</b> (SSH-1 refusé), aucun chiffrement ni code d'authentification « none » : tout ce qui suit l'échange de clés est chiffré et authentifié ;</li>
	<li>échange de clés <b>curve25519-sha256</b> (et curve25519-sha256@libssh.org ; X25519, confidentialité persistante, secret nul refusé), clé d'hôte <b>ECDSA P-256</b> (ecdsa-sha2-nistp256) créée au premier démarrage (SSHSRV.KEY, propre à chaque ordinateur) ;</li>
	<li>chiffrement <b>aes128-gcm@openssh.com</b> (AEAD) ou <b>aes128-ctr</b> avec <b>hmac-sha2-256-etm@openssh.com</b> ou hmac-sha2-256 ; comparaison des codes en temps constant ;</li>
	<li><b>échange de clés strict</b> (<code>kex-strict-s-v00@openssh.com</code>) : protection contre l'attaque <b>Terrapin</b> (CVE-2023-48795) : numéros de séquence remis à zéro à chaque NEWKEYS, tout message inattendu pendant l'échange initial coupe la connexion, le premier paquet du client doit être son KEXINIT ; renouvellement des clés à la demande du client ;</li>
	<li>authentification par <b>mot de passe</b> (<code>password</code> ou <code>keyboard-interactive</code>) ; un nom inconnu coûte le même calcul qu'un nom connu ; une seconde d'attente après chaque échec, <b>3 essais par connexion</b>, <b>verrouillage d'une adresse</b> après 5 échecs (5 minutes), 60 s pour s'authentifier, déconnexion après 30 minutes d'inactivité (tout est réglable) ;</li>
	<li>redirections de ports (<code>direct-tcpip</code>, <code>tcpip-forward</code>), agent, X11 et sous-systèmes (sftp) <b>refusés</b> ;</li>
	<li>une seule session à la fois : un autre client reçoit « busy » ; une connexion qui ne s'est pas authentifiée au bout de 10 s cède sa place à la suivante (pas de blocage du serveur par des connexions qui ne s'authentifient jamais) ;</li>
	<li>toutes les longueurs reçues sont vérifiées avant usage (paquets de 36 000 octets au plus, remplissage, chaînes, listes de noms) ; clés, mots de passe et tampons effacés après usage ;</li>
	<li>journal <b>SSHSRV.LOG</b> : démarrages, connexions (algorithmes choisis), commandes, échecs, refus, verrouillages, fins de session avec la raison et les octets échangés.</li>
</ul>

Fichiers : <code>C:\SSHSRV</code> (ou <code>D:\SSHSRV</code> si C: est en lecture seule) : SSHSRV.CFG, SSHSRV.USR, SSHSRV.AUT (clés publiques), SSHSRV.KEY, SSHSRV.LOG.

<h4>Clés d'accès : exporter et importer</h4>

En plus du mot de passe, un compte peut se connecter avec une <b>clé d'accès</b> (méthode <code>publickey</code> de SSH, RFC 4252). Le serveur ne garde que les <b>clés publiques</b>, dans <code>SSHSRV.AUT</code> (une ligne par clé : compte, type, clé, commentaire, comme <code>authorized_keys</code> d'OpenSSH).
<ul>
	<li><b>Fichier → Exporter une clé d'accès (.pem, .ppk)...</b> : crée une nouvelle clé <b>ECDSA P-256</b> pour un compte et écrit dans <code>C:\SSHSRV\CLES</code> (ou un autre dossier) : <code>nom.pem</code> (clé privée pour <b>OpenSSH</b> et <b>MobaXterm</b> : <code>ssh -i nom.pem nom@adresse</code>), <code>nom.ppk</code> (clé privée pour <b>PuTTY</b>, format PuTTY 2), <code>nom.pub</code> (clé publique) et <code>nom.txt</code> (la connexion exacte : adresse, port, compte et commande pour chaque client). Copiez la clé privée sur l'ordinateur client puis effacez-la du serveur.</li>
	<li><b>Fichier → Importer une clé d'accès (.pem, .ppk, .pub)...</b> : l'inverse : autorise pour un compte une clé que vous avez déjà (créée par <code>ssh-keygen</code>, PuTTYgen, MobaXterm, AWS…). Formats reconnus : clé publique OpenSSH (<code>.pub</code>, ou une ligne <code>ssh-… AAAA…</code> collée dans la boîte), <b>clé privée OpenSSH</b> (<code>id_ed25519</code>, <code>id_rsa</code>, <code>id_ecdsa</code>, même protégée par une phrase secrète : sa partie publique est en clair), <b>.ppk de PuTTY</b> (versions 2 et 3, même protégés), <b>.pem</b> RSA (PKCS #1, comme les paires de clés d'AWS EC2), EC (SEC 1), PKCS #8 (<code>BEGIN PRIVATE KEY</code>) et clé publique PEM (<code>BEGIN PUBLIC KEY</code>). Types acceptés : <b>Ed25519</b>, <b>ECDSA P-256</b> et <b>RSA</b> de 2 048 à 4 096 bits. Seule la clé publique est extraite et enregistrée : la clé privée n'est ni copiée ni gardée sur le serveur (le tampon lu est effacé). Une clé PEM chiffrée à l'ancienne (<code>Proc-Type: 4,ENCRYPTED</code>, <code>ENCRYPTED PRIVATE KEY</code>) est refusée : importez sa clé publique.</li>
	<li><b>Signatures vérifiées</b> : <code>ssh-ed25519</code> (RFC 8032, RFC 8709), <code>ecdsa-sha2-nistp256</code> (RFC 5656), <code>rsa-sha2-256</code> et <code>rsa-sha2-512</code> (RFC 8332) ; <code>ssh-rsa</code> avec SHA-1 est refusé. Le serveur annonce ces algorithmes par <code>server-sig-algs</code> (SSH_MSG_EXT_INFO, RFC 8308). Une clé n'est acceptée que pour le compte auquel elle a été donnée ; une clé inconnue ne compte pas comme un échec (le client essaie la suivante).</li>
	<li><b>Paramètres → Mots de passe permis</b> : décoché (<code>PasswordAuth=0</code> dans SSHSRV.CFG), seules les clés d'accès ouvrent une session (refusé tant qu'aucune clé n'est enregistrée).</li>
	<li><b>Utilisateurs</b> : la boîte montre le nombre de clés de chaque compte, avec les boutons <b>Clé d'accès...</b> (exporter), <b>Importer une clé...</b> et <b>Retirer les clés</b> ; supprimer un compte retire ses clés.</li>
	<li><b>Ligne de commande</b> : <code>/NEWKEY:nom [/KEYDIR:dossier]</code> (exporter), <code>/ADDKEY:nom /KEY:fichier</code> (importer ; <code>/PUB:</code> est accepté aussi), <code>/DELKEYS:nom</code> (retirer).</li>
	<li><b>Fichier → Informations de connexion...</b> : adresse IP, port et commandes OpenSSH, PuTTY et MobaXterm à utiliser.</li>
	<li><b>CMD.EXE /C</b> prend maintenant toute la suite de la ligne comme commande (<code>ssh nom@adresse TYPE C:\fichier</code> passait seulement <code>TYPE</code>).</li>
</ul>

<b>Essais des clés</b> : sous Linux, 13 formats importés (clé privée OpenSSH Ed25519 et RSA 3072, Ed25519 protégée par une phrase secrète, RSA PEM 2048, RSA PKCS #8 4096, EC PEM, EC PKCS #8, .pub ECDSA, clé publique PEM Ed25519 et RSA, Ed25519 PKCS #8 d'OpenSSL, .ppk 3) puis connexion <b>OpenSSH</b> avec chaque clé (dont rsa-sha2-256 et rsa-sha2-512 imposés) ; refusés : RSA 1024, ECDSA P-384, PEM chiffré, clé déjà autorisée, compte inconnu, clé d'un autre compte, <code>ssh-rsa</code> (SHA-1) ; clé exportée réimportée depuis son .pem, son .ppk et son .pub. Auto-test 14/14 (ajoute SHA-1, HMAC-SHA-1, vérification ECDSA, Ed25519 de la RFC 8032, clé publique Ed25519, SHA-512). Dans QEMU : clé créée sous OS/2-0 puis connexion OpenSSH avec son .pem ; clés Ed25519 et RSA importées par la boîte Importer, puis connexion OpenSSH avec chacune.

<img width="640" height="480" alt="OS/2-0 : Serveur SSH, Fichier → Importer une clé d'accès : clé RSA importée pour le compte testeur, avec la commande de connexion" src="IMAGE/SSHSRV_IMPORTER.png" />

<h4>Analyse de la sécurité</h4>

<b>Serveur → Analyse de la sécurité...</b> ouvre un compte rendu de l'état du serveur, calculé à partir de ses réglages, de ses comptes et clés, et de l'activité depuis le démarrage du programme :
<ul>
	<li><b>Note globale sur 100</b> avec un verdict (<b>Bon</b> à partir de 90, <b>Correct</b> à partir de 75, <b>Moyen</b> à partir de 55, sinon <b>Insuffisant</b>), une <b>jauge</b> de dix segments (rouge, orange, vert) et le nombre de points forts, de points à surveiller et de risques. Un risque interdit le verdict Bon, deux le verdict Correct, trois ou plus donnent au plus « Moyen ».</li>
	<li><b>Graphique par domaine</b> (barres en pourcentage) : chiffrement, authentification, protection contre les attaques, exposition et surveillance.</li>
	<li><b>Points de contrôle</b> (environ 16), chacun marqué <b>OK</b> (fort, vert), <b>!</b> (attention : à surveiller, orange), <b>X</b> (risque, rouge) ou <b>i</b> (information, hors note) : SSH-2 sans algorithme faible ; échange strict (Terrapin) ; clé d'hôte ; mots de passe permis ou clés d'accès seulement ; comptes sans clé ; noms de comptes devinables (admin, root, test, ec2-user…) ; stockage des mots de passe (PBKDF2, nombre de tours comparé à la recommandation de l'OWASP) ; essais par connexion ; verrouillage des adresses ; délai d'authentification ; une session à la fois ; aucun relais (redirections, agent, X11, sftp) ; port 22 exposé aux balayages ; déconnexion après inactivité ; démarrage avec OS/2 ; programme de session ; journal ; échecs d'authentification et adresses verrouillées en ce moment.</li>
	<li>Un clic sur une ligne affiche sa <b>recommandation</b> sous la liste ; <b>Explication...</b> (ou un double clic) donne le pourquoi complet. <b>Paramètres...</b> ouvre les paramètres puis revient à l'analyse refaite ; <b>Enregistrer le rapport</b> écrit <code>C:\SSHSRV\SECURITE.TXT</code> (note, barres par domaine, chaque point avec son explication et sa recommandation).</li>
	<li>En ligne de commande : <code>SSHSRV /AUDIT</code> écrit le même rapport sur la sortie.</li>
</ul>
Exemples (essais sous Linux) : compte <code>admin</code> avec mot de passe seulement, réglages par défaut : 85 / 100, « Correct » (mots de passe sans clé, nom devinable, PBKDF2 à 20 000 tours, port 22) ; clés d'accès seulement, port 2222 : 100 / 100, « Bon » ; journal coupé, sessions sans limite d'inactivité, 8 essais, verrouillage après 20 échecs, délai de 300 s : 54 / 100, « Insuffisant ».
Dans QEMU (OS/2-0) : boîte ouverte par le menu Serveur, ligne choisie à la souris (recommandation affichée), Explication..., Paramètres... et Enregistrer le rapport (SECURITE.TXT relu par une session SSH).

<img width="640" height="480" alt="OS/2-0 : Serveur SSH, Serveur → Analyse de la sécurité : note 85 / 100 (Correct), jauge, barres par domaine, points de contrôle OK / ! / i, recommandation du point choisi" src="IMAGE/SSHSRV_SECURITE.png" />

<h4>Aide → Architecture (Serveur SSH)</h4>

<b>Aide → Architecture...</b> ouvre trois pages de schémas techniques :
<ul>
	<li><b>1. Couches</b> : les couches SSH-2 et le chemin d'une frappe au clavier : client (OpenSSH, PuTTY, MobaXterm ; TCP 22), TCPIP32.DLL et le pilote réseau, transport (RFC 4253 : paquets, curve25519-sha256, kex-strict, clé d'hôte ECDSA P-256, AES-128-GCM ou CTR + HMAC), authentification (RFC 4252 : PBKDF2-SHA-256, clés Ed25519, ECDSA, RSA-SHA2 ; essais, attente, verrouillage), connexion (RFC 4254 : canal session, pty-req, shell, exec ; refus), pseudo-terminal du noyau (KrnSesCtl 25 à 29 : écran en ANSI + UTF-8, touches), CMD.EXE ; à côté, les fichiers de C:\SSHSRV, la fenêtre PM et le noyau.</li>
	<li><b>2. Clés</b> : diagramme de séquence en treize étapes de l'échange de clés : versions, KEXINIT, Q_C, calcul de K (X25519) et de H (SHA-256), KEX_ECDH_REPLY signé ECDSA, vérification de l'empreinte par le client, NEWKEYS (séquences remises à zéro contre Terrapin), dérivation des clés « A » à « F », EXT_INFO server-sig-algs, paquets chiffrés et renouvellement.</li>
	<li><b>3. Session</b> : la décision d'authentification (adresse verrouillée, nom inconnu, password/keyboard-interactive, publickey avec PK_OK puis signature, succès ou échec) et le canal de session (CHANNEL_OPEN, pty-req, shell/exec et KrnSesCtl 25, sortie par KrnSesCtl 26 en ANSI + UTF-8, entrée par KrnSesCtl 27, fin : exit-status, EOF, CLOSE, KrnSesCtl 28).</li>
</ul>

<img width="640" height="480" alt="OS/2-0 : Serveur SSH, Aide → Architecture, page 1 : couches SSH-2 et chemin d'une frappe au clavier jusqu'à CMD.EXE" src="IMAGE/SSHSRV_ARCHITECTURE.png" />
<img width="640" height="480" alt="OS/2-0 : Serveur SSH, Aide → Architecture, page 2 : échange de clés curve25519-sha256 en treize étapes" src="IMAGE/SSHSRV_ARCHITECTURE_CLES.png" />

<img width="640" height="480" alt="OS/2-0 : Serveur SSH (SSHSRV) en marche, session CMD.EXE ouverte depuis un client SSH, empreinte de la clé d'hôte, journal" src="IMAGE/SSHSRV.png" />
<img width="640" height="480" alt="OS/2-0 : Serveur SSH, boîte Paramètres du serveur (port, inactivité, essais, verrouillage, délai, programme, journal, démarrage avec OS/2)" src="IMAGE/SSHSRV_PARAMETRES.png" />
<img width="640" height="480" alt="OS/2-0 : dossier Outils réseau avec l'objet Serveur SSH" src="IMAGE/SSHSRV_OUTILS.png" />

<b>Essais</b> : sous Linux, le même source compilé par Free Pascal (<code>fpc -Mtp -O1 APPS/SSHSRV.PAS</code> ; <code>/bin/sh</code> au lieu de CMD.EXE) : auto-test 8/8 (14/14 avec les clés d'accès) ; client <b>OpenSSH 9.6</b> avec aes128-gcm@openssh.com, aes128-ctr + hmac-sha2-256 et aes128-ctr + hmac-sha2-256-etm, mot de passe et keyboard-interactive, code de sortie rendu, 3 Mo reçus et 2 Mo envoyés (fenêtres de flux), renouvellement des clés tous les 64 Ko, pseudo-terminal (<code>ssh -tt</code>), sftp refusé ; <b>paramiko</b> : 3 essais puis coupure, noms inconnus refusés, canal direct-tcpip refusé (code 1), deuxième connexion « busy », SSH-1.5 refusé, IGNORE avant KEXINIT refusé (échange strict), longueur absurde refusée, connexion lente remplacée, adresse verrouillée ; 60 connexions de messages aléatoires (types, longueurs, champs) chiffrés et authentifiés, avant et après l'authentification, sans plantage. Dans QEMU (OS/2-0, carte e1000) : SSHSRV démarré par la console série ou par <code>RUN=</code> (disque construit par l'Outil de migration), OpenSSH de l'hôte exécute <code>VER</code> et <code>DIR</code> (CMD.EXE /C) et ouvre une session interactive CMD.EXE (DIR, ECHO, EXIT ferme la session).

<h3>Outils réseau : Serveur de jeux (APPS/GAMESRV.PAS, DLL/GAMENET.PAS)</h3>

<b>GAMESRV.EXE</b> (dossier <b>Outils réseau</b> du bureau, objet « Serveur de jeux », icône d'un serveur relié à une manette) offre un <b>service de jeu</b> aux postes OS2-Zero : comptes des joueurs, salons, <b>relais en temps réel</b> des paquets des jeux à deux (ou jusqu'à six) joueurs à distance, et <b>statistiques et trophées cumulés</b> de plusieurs postes (collectés par GAMERS.DLL). Tout le serveur est dans <code>APPS/GAMESRV.PAS</code> (compilé par OS2PC) ; les jeux s'y connectent par <b>GAMENET.DLL</b> (<code>DLL/GAMENET.PAS</code>).

<ul>
	<li><b>Fenêtre</b> : menus déroulants d'OS/2 (Fichier, Serveur, Utilisateurs, Affichage, Options, Aide), barre d'outils, voyant « En marche », et un <b>arbre à gauche</b> comme le Serveur Web : <b>Serveur de jeux</b> (état, adresse, compteurs, case « Démarrer avec OS2-Zero »), <b>Connexions</b> (joueur, adresse, jeu, salon, ping, état ; Déconnecter, Message à tous), <b>Utilisateurs</b> (comptes, sorte, parties, victoires ; Compte..., Clef..., Passe..., Bloquer, Supprimer), <b>Salons</b> (jeu, nom, joueurs, état, paquets relayés ; Fermer le salon), <b>Jeux</b> (ce que le serveur relaie pour chaque jeu ; Protocole et API...), <b>Parties</b> (parties en ligne terminées), <b>Statistiques</b> → <b>Trophées</b> et <b>Classements</b> (cotes Elo par jeu, statistiques reçues des postes), <b>Ressources</b> (graphiques des 60 dernières secondes : connexions, paquets par seconde, débit, charge ; mémoire fixe), <b>Journal</b> et <b>Paramètres</b> (port, nom, message du jour, connexions et salons au plus, paquets par seconde, inactivité, échecs avant verrou, durée du verrou, invités, mots de passe, journal).</li>
	<li><b>Connexion des joueurs</b> : compte et <b>mot de passe</b> (dans l'esprit de SCRAM-SHA-256 : PBKDF2-HMAC-SHA-256 salé de 4096 tours, preuve et signature HMAC ; le mot de passe ne passe jamais sur le réseau et n'est jamais enregistré, et le client vérifie aussi le serveur), ou <b>clef d'accès</b> (fichier <code>nom.GSK</code> de 32 octets créé par Utilisateurs → Clef...), ou <b>invité</b> si le serveur l'accepte (sans envoi de statistiques). Cinq échecs d'une adresse la verrouillent 5 minutes ; un compte inconnu reçoit un sel stable (on ne devine pas quels comptes existent).</li>
	<li><b>Salons et relais</b> : <b>Partie rapide</b> (rejoint un salon libre du même jeu ou en crée un), <b>Nouveau salon</b>, <b>Rejoindre</b> (numéro du salon) ; la partie commence quand le salon est plein (ou quand l'hôte la lance dès 2 joueurs) avec une <b>graine commune</b> : les postes tirent les mêmes briques, les mêmes pièces, les mêmes cartes. Ensuite chaque paquet d'un jeu (position et pointage d'un tank, coup d'échecs, tir de bataille navale, état d'un puits de Blox…) est relayé tel quel à un joueur ou à tous ; messages de salon ; fin de partie avec le pointage et l'issue de chacun (MATCHES.TXT, classement Elo). Si un joueur quitte, les autres en sont avertis.</li>
	<li><b>Statistiques cumulées</b> : un poste peut envoyer les statistiques et trophées de son joueur (exportés de GAMERS.DLL, case « Envoyer mes statistiques et trophées » de la boîte Jouer en ligne) ; le serveur les garde par joueur et par poste (<code>STATS\</code>) et les cumule dans Trophées et Classements.</li>
	<li><b>Fluidité</b> : le serveur est une tâche du programme qui attend le réseau (<code>select</code> de TCPIP32 avec un délai de 50 ms ; accept, recv et send non bloquants) ; aucun long calcul (un paquet est relayé tel quel, une authentification ne coûte au serveur que trois HMAC-SHA-256) ; tampons fixes par connexion (la mémoire ne grandit pas) ; au plus 120 paquets par seconde par joueur (réglable) ; un client trop lent perd des paquets au lieu de ralentir les autres ; la fenêtre se redessine au plus une fois par seconde. Côté jeu, GAMENET.DLL ne fait attendre que la connexion (dans une tâche à elle, qui cède le processeur pendant le PBKDF2) ; ensuite tout est lu sans attente à chaque tic de la minuterie du jeu.</li>
	<li><b>Démarrage et arrêt</b> : Options → Démarrer avec OS2-Zero (ou la case de la page Serveur de jeux) ajoute ou retire la ligne <code>RUN=C:\GAMESRV.EXE /START /MIN</code> de CONFIG.SYS (le programme attend alors le bureau). Aucun serveur ne tourne si l'application n'est pas lancée : fermer la fenêtre (après confirmation s'il y a des joueurs) <b>arrête le serveur de jeux</b> ; il faut relancer l'application pour qu'il revienne. Paramètres : <code>/START</code>, <code>/MIN</code>, <code>/PORT:n</code>, <code>/ADDUSER:nom /PASSWORD:motdepasse</code>, <code>/ADDKEY:nom</code>, <code>/DELUSER:nom</code>, <code>/SELFTEST</code>, <code>/?</code>.</li>
	<li><b>Fichiers</b> : <code>C:\GAMESRV</code> (ou <code>D:\GAMESRV</code> si C: n'est pas accessible en écriture) : GAMESRV.CFG, GAMESRV.USR (comptes : sel, tours et clés dérivées seulement), GAMESRV.KEY (secret du serveur, créé au premier démarrage, jamais affiché), GAMESRV.LOG, MATCHES.TXT, STATS\, CLEFS\*.GSK. Côté poste, <code>C:\GAMENET.INI</code> retient serveur, port, joueur, fichier de clef et la case des statistiques (jamais le mot de passe).</li>
</ul>

<b>Protocole GNP/1</b> (TCP 7700) : trame = type (1 octet), longueur (2 octets), données (1024 octets au plus). Client → serveur : HELLO, AUTH, PING, LIST, CREATE, JOIN, QUICK, LEAVE, GO, DATA (destinataire, données), RESULT, STATS, CHAT, TOP, BYE ; serveur → client : CHALLENGE, WELCOME, DENIED, ROOMS, JOINED, ROOMSTATE, PEERLEFT, START (graine, place, noms), DATA (expéditeur, données), ERROR, STATSOK, CHAT, TOP, BYE. Un jeu n'a pas besoin de connaître le protocole : <b>GAMENET.DLL</b> lui donne <code>GnLobby</code> (la boîte « Jouer en ligne » à l'apparence d'OS/2), puis <code>GnInfo</code> (graine, place, joueurs, ping), <code>GnSend</code> / <code>GnNext</code> (paquets de jeu), <code>GnChat</code>, <code>GnResult</code>, <code>GnTop</code>, <code>GnSyncStats</code> et <code>GnClose</code>.

<b>Blox en ligne</b> : Partie → <b>Jouer en ligne...</b> ouvre la boîte de GAMENET.DLL (serveur, port, joueur, mot de passe ou clef .GSK, statistiques, numéro de salon ; Partie rapide, Nouveau salon, Rejoindre). La partie commence au niveau 2 avec les mêmes briques de départ et la même suite de pièces chez les deux joueurs ; le panneau de droite montre le <b>puits de l'adversaire en direct</b> (pointage, lignes, niveau, lignes envoyées) ; 2 lignes faites en une fois envoient 1 rangée de briques, 3 lignes en envoient 2 et 4 lignes en envoient 4 (moins les rangées en attente) ; les rangées reçues montent à l'arrivée de la pièce suivante ; le premier qui déborde perd (Victoire ! ou Défaite), et le serveur enregistre la partie. En ligne, la pause et la démonstration sont refusées.

<b>Autres jeux en ligne</b> : le même article Partie → <b>Jouer en ligne...</b> et la même boîte de GAMENET.DLL se trouvent dans <b>Bataille de chars</b> (duel en temps réel, <code>CHARS</code>), <b>Bataille navale</b> (<code>BATTLE</code>), <b>Échecs</b> (<code>CHESS</code>), <b>Dames</b> (<code>CHECKERS</code>), <b>Puissance 4</b> (<code>POWER4</code>), <b>Billard</b> (<code>BILLARD</code>), <b>Soccer</b> (temps réel, <code>SOCCER</code>), <b>Tic-Tac-Toe</b> (<code>TTT</code>) <b>Backgammon</b> (<code>BACKGAM</code>) et <b>Immopolis</b> (de 2 à 6 joueurs, <code>IMMOPOLI</code>) : ce sont les onze jeux connus du serveur (page Jeux). Dans chacun, la DLL n'est chargée qu'à ce moment ; ce qui arrive de l'adversaire est vérifié par le jeu (un coup ou un paquet incohérent arrête la partie) ; le résultat va au serveur (GnResult) et un adversaire qui quitte perd par forfait. Les jeux au tour par tour envoient leurs coups ; dans les jeux en temps réel (Bataille de chars, Soccer), l'hôte calcule la partie et l'invité envoie ses commandes. Dans Immopolis, l'hôte tient aussi la partie et envoie l'état du plateau ; un joueur qui quitte y est remplacé par l'ordinateur. Voir la section de chaque jeu.

<img width="640" height="480" alt="OS2-Zero : Serveur de jeux, page Serveur de jeux : état, adresse, compteurs, case Démarrer avec OS2-Zero" src="IMAGE/GAMESRV1.PNG" />
<img width="640" height="480" alt="OS2-Zero : Serveur de jeux, Connexions : alice et bob jouent à Blox, carol attend au Puissance 4" src="IMAGE/GAMESRV2.PNG" />
<img width="640" height="480" alt="OS2-Zero : Serveur de jeux, Salons : partie de Blox en jeu et salon de Puissance 4 en attente" src="IMAGE/GAMESRV3.PNG" />
<img width="640" height="480" alt="OS2-Zero : Serveur de jeux, Jeux relayés par le serveur" src="IMAGE/GAMESRV4.PNG" />
<img width="640" height="480" alt="OS2-Zero : Serveur de jeux, Utilisateurs : comptes, parties et victoires" src="IMAGE/GAMESRV5.PNG" />
<img width="640" height="480" alt="OS2-Zero : Serveur de jeux, Ressources : graphiques des connexions, paquets, débit et charge" src="IMAGE/GAMESRV6.PNG" />
<img width="640" height="480" alt="OS2-Zero : Serveur de jeux, Journal" src="IMAGE/GAMESRV7.PNG" />
<img width="640" height="480" alt="OS2-Zero : Serveur de jeux, Paramètres" src="IMAGE/GAMESRV8.PNG" />
<img width="640" height="480" alt="OS2-Zero : Serveur de jeux, confirmation à la fermeture : le serveur s'arrête" src="IMAGE/GAMESRV9.PNG" />
<img width="640" height="480" alt="OS2-Zero : dossier Outils réseau avec l'objet Serveur de jeux" src="IMAGE/GAMESRVD.PNG" />
<img width="640" height="480" alt="OS2-Zero : Blox, boîte Jouer en ligne de GAMENET.DLL" src="IMAGE/BLOXNET1.PNG" />
<img width="640" height="480" alt="OS2-Zero : Blox en ligne contre bob, puits de l'adversaire à droite" src="IMAGE/BLOXNET2.PNG" />
<img width="640" height="480" alt="OS2-Zero : Blox en ligne, rangées de briques envoyées par l'adversaire" src="IMAGE/BLOXNET3.PNG" />
<img width="640" height="480" alt="OS2-Zero : Blox en ligne, Victoire" src="IMAGE/BLOXNET4.PNG" />
<img width="640" height="480" alt="OS2-Zero : Blox en ligne, Défaite" src="IMAGE/BLOXNET5.PNG" />

<b>Essais</b> : sous Linux, le même source compilé par Free Pascal (<code>fpc -Mtp -O1 APPS/GAMESRV.PAS</code>) avec des clients Python : mot de passe juste et faux, clef .GSK, invité, signature du serveur vérifiée, verrouillage après 5 échecs, partie rapide à deux, salon de 4 lancé par l'hôte à 3 joueurs, paquets relayés à un joueur ou à tous, départ d'un joueur, messages, résultats et classement, statistiques reçues (refusées à un invité), inondation de paquets (limite de débit) et trame trop longue (connexion coupée) sans plantage. Dans QEMU (OS2-Zero, carte e1000) : comptes créés par <code>GAMESRV /ADDUSER</code>, trois joueurs connectés depuis l'hôte (deux en partie de Blox, un en attente au Puissance 4), lancement depuis le dossier Outils réseau, fermeture de l'application = plus de réponse sur le port 7700 ; Blox dans la VM contre un adversaire simulé (serveur sur l'hôte) : mêmes briques et mêmes pièces des deux côtés, puits de l'adversaire affiché, rangées de briques reçues, victoire et défaite enregistrées par le serveur.

<h3>Système OS2-Zero : Architecture (APPS/ARCHITEC.PAS)</h3>

Le dossier du bureau autrefois appelé « Système OS/2 » s'appelle maintenant <b>Système OS2-Zero</b> (icône du bureau, titre du dossier, LaunchPad, objet <code>&lt;WP_OS2SYS&gt;</code> de PMWP.DLL). Il contient <b>Architecture</b> (ARCHITEC.EXE, icône d'un plan bleu à quatre couches), une application Presentation Manager écrite dans un seul fichier Pascal qui explique comment OS2-Zero est construit et par où passent les données. Les faits des schémas sont relevés dans le code source (noyau, DLL, INSTALL.PAS, OS2PC) : numéros d'interruption, adresses, structures sur disque, noms de fonctions, limites.
<ul>
	<li><b>Fenêtre</b> à menus déroulants d'OS/2, avec une coche devant le schéma montré et une ligne d'état (menu, nom du schéma, numéro sur 22). Au démarrage, la <b>vue d'ensemble</b> : programmes, DLL partagées (00800000h à 00FFFFFFh), noyau OS2KRNL en anneau 0 (chargeurs, tâches, mémoire, disques et IFS, VDM), amorçage et matériel.</li>
	<li><b>Noyau</b> : Amorçage (BIOS, OS2BOOT ou MBR HDBOOT, OS2LDR, puis l'initialisation du noyau en treize étapes, dans l'ordre du code) ; Mémoire et protection (carte de la mémoire, GDT, IDT, pagination PSE, PDE 0 et PDE 1, allocateurs) ; Tâches et sessions (limites, préemption à 100 Hz, CtxSwitch, sessions, sémaphores) ; Appels système (liens directs de l'IAT sans interruption, KrnTaskCtl, KrnSesCtl, KrnDiskCtl, KrnVideo...) ; Pilotes et BIOS (IRQ, stockage, BIOSCALL en mode réel, VBE) ; Exceptions et SYS3175.</li>
	<li><b>DLL</b> : Couches des DLL (bases, nombres d'exportations, dépendances) ; Chargement d'un module (LoadModule en treize étapes, talons d'OS2PC) ; Presentation Manager (de l'IRQ du clavier ou de la souris au WM_CHAR, de WinBeginPaint à l'écran).</li>
	<li><b>Systèmes de fichiers</b> : FAT16 (la FAT12/FAT16 de la disquette A:, lue par le noyau seulement, sans écriture ; les partitions FAT du disque dur passent par FAT32.IFS), HPFS (secteurs 0 à 52+, fnode, dnode, chemin d'une lecture jusqu'à FSH_DoVolIO), NTFS (secteur d'amorce, enregistrements FILE, listes de segments, formatage NTFS 3.1), Routeur IFS (IFS= de CONFIG.SYS, tables du noyau, FSD locaux et distants).</li>
	<li><b>Applications</b> : Application DOS (machine virtuelle 8086, moniteur V86, BIOS, DOS, XMS, EMS, DPMI) ; Application OS/2 32 bits (de DosExecPgm à la boucle de messages) ; Application OS/2 1.x (NE 16 bits, porte d'appel LDT, API16.DLL).</li>
	<li><b>Serveur</b> : Pile TCP/IP (TCPIP32.DLL, sockets, TCP, pilotes réseau scrutés) et Services réseau (WEBSRV, SSHSRV, RDPSRV vus par le système : RUN=, mémoire partagée, pseudo-terminaux, capture de l'écran). Les protocoles de ces trois serveurs restent dans leur propre menu Aide → Architecture.</li>
	<li><b>Jeux</b> : Architecture d'un jeu (minuterie, double tampon GpiDrawBits, sons par MDM.DLL) et Catalogue des 58 jeux avec leur origine ; <b>Aide</b> : Légende des schémas, À propos.</li>
	<li><b>Touches</b> : Pg préc et Pg suiv (ou les flèches gauche et droite) pour le schéma voisin, Début pour la vue d'ensemble, Fin pour le dernier schéma, F3 pour quitter. <code>ARCHITEC /VUE:n</code> ouvre directement le schéma n.</li>
	<li><b>Dessin</b> : chaque schéma est une suite de commandes texte (boîtes, zones, flèches, étapes numérotées) tracée dans une image de 632 × 420 points en mémoire, avec la police VGA 8 × 16 de VioGetFont, puis recopiée par GpiDrawBits : le changement de schéma est immédiat, même en VGA 16 couleurs.</li>
</ul>

Essai dans QEMU (disque construit par MIGTOOLS) : les 22 vues affichées l'une après l'autre (Pg suiv), les touches Début, Fin et flèches, <code>ARCHITEC /VUE:12</code> et <code>/VUE:15</code>, les menus avec la coche.

<img width="640" height="480" alt="OS2-Zero : le dossier Système OS2-Zero avec l'objet Architecture" src="IMAGE/ARCHITECTURE_DOSSIER.png" />
<img width="640" height="480" alt="OS2-Zero : Architecture, vue d'ensemble (programmes, DLL, noyau, amorçage, matériel)" src="IMAGE/ARCHITECTURE.png" />
<img width="640" height="480" alt="OS2-Zero : Architecture, Noyau → Mémoire et protection" src="IMAGE/ARCHITECTURE_MEMOIRE.png" />
<img width="640" height="480" alt="OS2-Zero : Architecture, Systèmes de fichiers → HPFS" src="IMAGE/ARCHITECTURE_HPFS.png" />
<img width="640" height="480" alt="OS2-Zero : Architecture, Applications → Application DOS (machine virtuelle 8086)" src="IMAGE/ARCHITECTURE_DOS.png" />

Schéma 24, <b>Jeux → Jeux en ligne</b> : deux postes (le jeu et GAMENET.DLL de chacun) reliés en TCP 7700 au Serveur de jeux (GAMESRV : tâche du serveur, select, salons, relais, limite de débit, RUN=), le déroulement d'une partie en GNP/1 (HELLO, CHALLENGE, AUTH, WELCOME, QUICK, JOINED, START, DATA relayées, RESULT), l'authentification dans l'esprit de SCRAM et les fichiers de C:\GAMESRV. La vue d'ensemble compte aussi GAMESRV parmi les serveurs.

<img width="640" height="480" alt="OS2-Zero : Architecture, Jeux → Jeux en ligne (Serveur de jeux et GAMENET.DLL)" src="IMAGE/ARCHJEUX.PNG" />

<h3>Système OS2-Zero : Outil de migration (APPS/MIGTOOLS.PAS)</h3>

<b>MIGTOOLS.EXE</b> (dossier <b>Système OS2-Zero</b> du bureau, objet « Outil de migration ») copie OS/2-0 dans un <b>fichier d'image de disque</b> ou dans le <b>nuage</b> (Amazon Web Services, Oracle Cloud Infrastructure). Tout le code est dans <code>APPS/MIGTOOLS.PAS</code> (environ 9 000 lignes, compilé par OS2PC) : construction du disque, formats d'image, TLS, HTTP, signatures AWS et OCI et la fenêtre de Presentation Manager.
<ul>
	<li><b>Fenêtre</b> à menus déroulants d'OS/2 : Fichier (journal, Quitter), Migration (Assistant de migration, Démarrer avec les derniers réglages, Annuler, Tester la connexion au nuage), Options (vérifier les algorithmes de chiffrement), Aide ; état du système, progression et journal.</li>
	<li><b>Assistant</b> en sept étapes (colonne des étapes à gauche, comme l'installation) : 1. destination : fichier (RAW/IMG, VHD fixe, VHD dynamique, VDI de VirtualBox, VMDK de VMware, QCOW2 de QEMU), AWS ou Oracle OCI ; 2. taille du disque dur à créer (64 Mo à 64 Go) ; 3. contenu : a) tout le disque, secteur par secteur, sans exception, b) le système et les composants de base comme l'installation (noyau, pilotes, bibliothèques, bureau, utilitaires, réseau ; ni jeux, ni multimédia, ni documents), c) le Serveur Web seulement (système minimal sans bureau, réseau, <code>WEBSRV.EXE</code>, <code>C:\WWW</code> et les dossiers des sites, démarré par <code>RUN=C:\WEBSRV.EXE /SERVICE</code>) ; 4. <b>Bureau à distance</b> (RDPSRV) : activé, nom d'utilisateur, mot de passe et port ; 5. <b>Serveur SSH</b> (SSHSRV) : activé, nom d'utilisateur, mot de passe et port ; 6. identifiants du nuage et informations de connexion, avec un bouton <b>Tester la connexion</b> ; 7. fabrication de l'image et téléversement, avec progression, journal et annulation.</li>
	<li><b>Disque construit</b> (contenus b et c) : rien n'est écrit sur le disque d'OS/2-0 ; le disque neuf est fabriqué à la volée : secteur d'amorce principal d'INSTALL, zone d'amorçage (OS2LDR, OS2KRNL, HPFS.IFS), partition HPFS (2 Go au plus) formatée comme le fait HPFS.IFS, répertoires en arbres B de dnodes construits d'un coup, fichiers en extensions contiguës (anodes au besoin), CONFIG.SYS adapté (langue, pays, clavier, réseau repris de l'actuel).</li>
	<li><b>Amazon Web Services</b> : API <b>EBS direct</b> (StartSnapshot, PutSnapshotBlock par blocs de 512 Ko avec somme SHA-256 - les blocs vides ne sont pas envoyés -, CompleteSnapshot), attente de l'instantané (DescribeSnapshots) puis <b>RegisterImage</b> : AMI amorçable par le BIOS (HVM, x86_64, <code>/dev/sda1</code>) ; ni seau S3 ni rôle vmimport ; « Tester la connexion » appelle STS GetCallerIdentity ; signature <b>AWS Signature Version 4</b>.</li>
	<li><b>Oracle Cloud Infrastructure</b> : image QCOW2 produite en flux (relevé des grappes non vides, puis émission dans l'ordre), envoyée dans <b>Object Storage</b> en parties de 16 Mo, puis <b>CreateImage</b> en mode émulé (disque IDE et carte e1000 qu'OS/2-0 connaît) et attente de l'état AVAILABLE ; requêtes signées par la <b>clé d'API</b> (RSA-SHA256, empreinte vérifiée contre la clé) ; avec un utilisateur et un <b>jeton d'authentification</b>, l'image est déposée par l'API Swift et s'importe depuis la console.</li>
	<li><b>Sécurité</b> : HTTPS en TLS 1.3 ou 1.2 (AES-128-GCM ; échange de clés X25519 ou P-256, le second étant exigé par les points d'accès d'AWS) écrit en Pascal, avec <b>vérification des certificats</b> : chaîne jusqu'aux racines incluses (Amazon Root CA 1 et 2, Starfield Services Root G2, DigiCert Global Root G2, DigiCert TLS RSA4096 Root G5), signatures RSA PKCS #1 (SHA-256/384/512) et PSS, dates, nom du serveur (joker sur une étiquette) ; protection contre le déclassement de version ; une autorité de plus (mandataire d'entreprise) par <code>SET MIGTOOLS_CA=fichier.pem</code> ; mandataire HTTPS par <code>SET HTTPS_PROXY=hôte:port</code> ; la clé secrète AWS et le jeton OCI ne sont jamais enregistrés ni envoyés (seules les signatures partent) et sont effacés de la mémoire après la migration ; <code>MIGTOOLS.INI</code> ne garde que les réglages (région, seau, identifiants publics).</li>
	<li><b>Paramètres</b> : <code>MIGTOOLS /?</code>, <code>/DEST:FILE|AWS|OCI|VIRT|USB</code>, <code>/CONTENT:ALL|SYSTEM|WEB</code>, <code>/SIZE:n[M|G]</code>, <code>/FILE:</code>, <code>/FORMAT:RAW|VHD|VHDD|VDI|VMDK|QCOW2</code>, <code>/NAME:</code>, <code>/FORCLOUD:AWS|OCI</code> (fichier d'image préparé pour le nuage : carte détectée et DHCP, comme pour AWS ou OCI, à téléverser soi-même), <code>/REGION:</code>, <code>/KEY:</code>, <code>/TENANCY:</code>, <code>/USER:</code>, <code>/KEYFILE:</code>, <code>/BUCKET:</code>, <code>/TEST</code> (connexion seulement), <code>/SELFTEST</code> (vecteurs de référence) ; la clé secrète AWS se donne de préférence par <code>SET AWS_SECRET_ACCESS_KEY</code> et le jeton OCI par <code>SET OCI_AUTH_TOKEN</code> (pas sur la ligne de commande).</li>
	<li><b>Limites</b> : un fichier d'OS/2-0 fait 2 Go au plus (images RAW et VHD fixe de 2 047 Mo au plus ; les formats dynamiques décrivent des disques plus grands) ; sur EC2, le réseau passe par <b>ENA.DLL</b> (instances Nitro) ou <b>XENNET.DLL</b> (instances Xen, t2), copiés avec le système (voir « Pilotes réseau d'AWS EC2 ») ; écrits d'après les interfaces publiques et essayés devant des simulateurs, ils n'ont pas encore été essayés sur une vraie instance ; la <b>console série d'EC2</b> reste le recours ; sur OCI, le mode émulé donne disque et réseau (e1000).</li>
	<li><b>Console série d'EC2 : écran noir</b> : la console série d'EC2 ne montre que ce qui arrive après la connexion ; le démarrage est déjà passé, d'où un écran noir : <b>appuyez sur Entrée</b>, CMD.EXE s'ouvre (le noyau écrit à la fin du démarrage « console série (COM1) prête : appuyez sur Entrée », visible dans <i>Actions → Surveiller → Obtenir le journal système</i> ; <i>Obtenir une capture d'écran de l'instance</i> montre le bureau). Le noyau recevait les touches seulement par l'IRQ 4 du port série ; quand elle n'arrive pas (plate-forme qui ne la livre pas au contrôleur 8259), l'émission repassait en écriture directe mais la console ne lisait plus rien : écran noir même en tapant. Le port est maintenant aussi lu par scrutation à chaque tick (100 Hz) : essai dans QEMU avec COM1 branché sur l'IRQ 5 (l'IRQ 4 n'arrive jamais) : la console s'ouvre et <code>VER</code> répond. Avec <b>Tout le disque</b>, le système part tel quel : MIGTOOLS vérifie avant l'envoi et dit dans le journal ce qui manque pour le nuage (ENA.DLL ou XENNET.DLL absents, noyau sans ce correctif, pilote réseau imposé ou adresse fixe dans CONFIG.SYS, console série désactivée) ; pour AWS, le contenu <b>b) Système et composants de base</b> prépare tout (pilotes, DHCP, comptes RDP et SSH).</li>
	<li><b>Console série d'EC2 : type d'instance Nitro</b> : la console série d'EC2 n'existe que sur les instances <b>Nitro</b> (t3, t3a, m5, c5…), pas sur t2 (Xen) : AWS répond alors « instance type not supported ». Or une AMI enregistrée sans ENA ne pouvait pas être lancée sur un type Nitro (« Enhanced networking with ENA is required »). L'AMI est maintenant enregistrée avec <code>EnaSupport=true</code> : on la lance sur <code>t3.micro</code>, par exemple. Sur Nitro, le disque EBS est un contrôleur <b>NVMe</b> qu'OS/2-0 ne connaît pas, mais le BIOS d'EC2 le présente par l'INT 13h : le noyau monte alors C: sur le « disque du BIOS 80h » (même chemin que la clé USB). Essayé dans QEMU avec un seul disque NVMe (<code>-device nvme</code>, aucun disque IDE) : amorçage, C: monté par l'INT 13h, bureau. Activer une fois la console série pour le compte (EC2 → Paramètres du compte → Accès à la console série EC2) ; droit IAM <code>ec2-instance-connect:SendSerialConsoleSSHPublicKey</code>. Le contrôle d'accessibilité de l'instance d'EC2 passe quand le pilote ENA a obtenu son adresse par DHCP.</li>
	<li><b>Fichier d'image disque pour Virtualisation</b> (quatrième destination de l'étape 1) : l'image (RAW/IMG, VHD fixe ou dynamique, ou VDI, les formats que lit Virtualisation ; VDI dynamique par défaut) est écrite dans <code>C:\VMS</code> (<code>D:\VMS</code> si C: est en lecture seule, comme Virtualisation) ; l'étape 6 donne le nom de la machine et sa mémoire (16 à 128 Mo, 64 Mo par défaut) ; à la fin, la machine est décrite dans un fichier <code>.VBOX</code> (format de VirtualBox : type OS/2 Warp 3, distribution OS2-Zero, amorçage par le disque dur) écrit à côté du disque, inscrite dans le registre de Virtualisation (<code>OS2.INI</code>, application <code>PM_Virtualisation</code>) et Virtualisation s'ouvre avec elle (case « Ouvrir Virtualisation à la fin »). En ligne de commande : <code>MIGTOOLS /DEST:VIRT [/FILE:C:\VMS\OS2-0.VDI] [/VMNAME:nom] [/VMMEM:64]</code>.</li>
	<li><b>Taille du disque</b> (étape 2) : un nombre en Mo ou en Go selon le bouton coché, ou avec son unité (<code>512M</code>, <code>512 Mo</code>, <code>2G</code>, <code>2 Go</code>) ; avec Go coché, un nombre qui dépasse 64 Go (par exemple 100) fait demander « Vouliez-vous dire 100 Mo ? » ; un message dit si la taille est trop petite ou trop grande.</li>
	<li><b>La tâche et la fenêtre</b> : la migration tourne dans le fil de la fenêtre, qui traite ses messages pendant le travail (au plus toutes les 40 ms, et entre deux tranches de 50 ms des attentes du réseau) : la fenêtre se redessine, la progression et le journal avancent et le bouton <b>Annuler la migration</b> répond ; fermer la fenêtre annule la tâche puis quitte. Un second fil n'est pas utilisé : les chaînes temporaires des programmes d'OS2PC sont dans des tampons communs à tout le processus.</li>
</ul>

<img width="640" height="480" alt="OS/2-0 : Outil de migration, assistant, étape 1 (destination et format de l'image)" src="IMAGE/MIGTOOLS_DESTINATION.png" />
<img width="640" height="480" alt="OS/2-0 : Outil de migration, assistant, étape 3 (contenu de la migration)" src="IMAGE/MIGTOOLS_CONTENU.png" />
<img width="640" height="480" alt="OS/2-0 : Outil de migration, assistant, étape 5 (image VDI du Serveur Web fabriquée)" src="IMAGE/MIGTOOLS_FABRICATION.png" />
<img width="640" height="480" alt="OS/2-0 : Virtualisation ouverte par l'Outil de migration, avec la machine OS2-0 (migration) et son disque C:\VMS\OS2-0.VDI" src="IMAGE/MIGTOOLS_VIRTUALISATION.png" />

<b>Essais</b> (aucun compte AWS ou OCI réel : un simulateur des deux nuages, écrit à part en Python, vérifie de son côté chaque signature SigV4 et RSA, présente un certificat d'une autorité d'essai et garde les données reçues ; la signature SigV4 est aussi vérifiée contre le vecteur publié par AWS) :
<ul>
	<li><b>Sous Linux</b> (Free Pascal) : vecteurs de référence 9/9 ; disque construit du système (122 fichiers et dossiers) ; images VHD fixe et dynamique, VDI, VMDK et QCOW2 identiques à l'image brute selon <code>qemu-img compare</code>, et sans erreur selon <code>qemu-img check</code> ; tout le disque copié secteur par secteur, taille trop petite refusée ; AWS (instantané EBS + AMI), OCI (clé d'API, image QCOW2) et OCI Swift : les données reçues par le simulateur sont identiques à l'image de référence.</li>
	<li><b>Dans OS/2-0</b> (QEMU, commandes par la console série) : vecteurs 9/9 ; image VDI du système ; « Tester la connexion » AWS (TLS, chaîne de certificats vérifiée, STS) ; migration du Serveur Web vers AWS (AMI créée) et vers OCI (image prête) ; l'image reçue par le simulateur AWS démarre dans QEMU et WEBSRV y répond en HTTP cinq secondes après l'amorçage. Dans la fenêtre : assistant parcouru à la souris, migration vers un fichier VDI menée à terme, puis une autre annulée en cours de route.</li>
	<li><b>Tester la connexion vers le vrai AWS</b> : le client ne proposait que l'échange de clés X25519 ; les points d'accès d'AWS (STS, EBS, EC2) le refusent, en TLS 1.3 comme en TLS 1.2 ECDHE, et n'acceptent que P-256 : le serveur répondait par une alerte (« alerte du serveur ») avant toute vérification de la clé. MIGTOOLS propose maintenant X25519 et P-256, avec une part de clé pour chacun en TLS 1.3 (pas d'aller-retour HelloRetryRequest), et vérifie que le point P-256 du serveur est sur la courbe. Essayé depuis OS/2-0 dans QEMU, avec une fausse clé, contre <code>sts.us-east-1.amazonaws.com</code> et <code>sts.ca-central-1.amazonaws.com</code> : TLS 1.3, AES-128-GCM, P-256, chaîne de certificats d'Amazon vérifiée, puis réponse d'IAM <code>InvalidClientTokenId</code> (la clé est fausse : la négociation, la requête signée et la réponse passent). Un refus de la négociation s'affiche maintenant « négociation TLS refusée par le serveur », pour le distinguer d'un refus d'IAM (réponse HTTP 403 avec le code d'erreur d'AWS). Vecteur de référence P-256 (RFC 5903) dans <code>MIGTOOLS /SELFTEST</code> (10 vecteurs).</li>
	<li><b>Droits IAM</b> : « Tester la connexion » vérifie la clé (STS GetCallerIdentity) puis, si l'utilisateur a <code>iam:SimulatePrincipalPolicy</code>, les droits de la migration (IAM SimulatePrincipalPolicy sur <code>iam.amazonaws.com</code>) ; la migration fait de même avant de lire le disque et s'arrête, sans rien envoyer, s'il en manque. Une boîte <b>« Droits AWS (IAM) insuffisants »</b> nomme alors les droits manquants et donne la marche à suivre (console AWS : IAM → Utilisateurs → l'utilisateur → Autorisations → Ajouter des autorisations → Créer une stratégie en ligne → JSON), puis propose d'afficher la stratégie JSON, aussi écrite dans <code>C:\MIGTOOLS\AWS-IAM.JSON</code> et dans le menu <i>Aide → Droits AWS (IAM)</i>. Sans <code>iam:SimulatePrincipalPolicy</code>, un refus d'AWS en cours de route (HTTP 403 AccessDenied) est reconnu : le journal et la même boîte nomment le droit refusé, d'après le message d'AWS. Droits nécessaires : <code>ebs:StartSnapshot</code>, <code>ebs:PutSnapshotBlock</code>, <code>ebs:CompleteSnapshot</code>, <code>ec2:DescribeSnapshots</code>, <code>ec2:RegisterImage</code> ; <code>ec2:CreateTags</code> (nom de l'instantané) est facultatif. Les lignes longues du journal sont coupées aux espaces : l'assistant les montre en entier ; l'aide (F1) n'est plus tronquée à 255 caractères.</li>
	<li><b>Fichier des clés AWS</b> : la page AWS de l'assistant a une ligne <b>Fichier des clés</b> et un bouton <b>…</b> qui change la page de l'assistant en <i>Choisir un fichier</i> (unités, dossiers et fichiers .csv, ou tous les fichiers ; Ouvrir, Annuler) ; le fichier téléchargé de la console IAM (par exemple <code>os2migrationtools_accessKeys.csv</code> : <code>Access key ID,Secret access key</code>, ou <code>credentials.csv</code>) remplit la clé d'accès et la clé secrète, au lieu de les taper. À la ligne de commande : <code>MIGTOOLS /DEST:AWS /AWSKEYS:C:\CLES\accessKeys.csv</code>. La clé secrète n'est ni enregistrée ni affichée.</li>
</ul>

<img width="640" height="480" alt="OS/2-0 : Outil de migration, choisir le fichier des clés d'accès AWS (.csv)" src="IMAGE/MIGTOOLS_CLES.png" />
<img width="640" height="480" alt="OS/2-0 : Outil de migration, page AWS avec les clés lues du fichier .csv (clé secrète masquée)" src="IMAGE/MIGTOOLS_CLES2.png" />

<ul>
	<li><b>Lecture des droits IAM corrigée</b> : dans la réponse de <code>SimulatePrincipalPolicy</code>, AWS place <code>&lt;EvalDecision&gt;</code> <i>avant</i> <code>&lt;EvalActionName&gt;</code> dans chaque résultat (avec des <code>&lt;member&gt;</code> imbriqués : MatchedStatements, ResourceSpecificResults) ; MIGTOOLS cherchait la décision <i>après</i> le nom de l'action et lisait donc celle du résultat suivant : une clé qui avait tous les droits pouvait être annoncée « droits IAM manquants : ebs:StartSnapshot » (le simulateur des essais écrivait les balises dans l'ordre inverse d'AWS et ne voyait rien). Chaque <code>&lt;member&gt;</code> de premier niveau est maintenant lu en entier, sans supposer d'ordre ; le journal donne la décision d'IAM pour chaque droit (<code>ebs:StartSnapshot=allowed, …</code>) ; un refus <b>explicite</b> (<code>explicitDeny</code> : instruction Deny, limite d'autorisations ou SCP d'AWS Organizations, qu'un Allow ne corrige pas) est nommé comme tel. Le simulateur répond maintenant dans l'ordre d'AWS, résultats dans un ordre quelconque.</li>
	<li><b>Signature des blocs EBS corrigée</b> : PutSnapshotBlock est une opération à corps non signé (<code>v4-unsigned-body</code> dans les kits d'AWS) : la signature SigV4 doit porter <code>UNSIGNED-PAYLOAD</code>, aussi envoyé dans l'en-tête <code>x-amz-content-sha256</code> ; MIGTOOLS signait le SHA-256 du bloc et AWS répondait <code>InvalidSignatureException</code> au premier bloc (l'intégrité du bloc reste vérifiée par <code>x-amz-checksum</code>). Si AWS refusait encore la signature d'un bloc, MIGTOOLS essaie une fois l'autre façon (corps signé) et garde celle qui est acceptée. Le simulateur exige maintenant UNSIGNED-PAYLOAD pour PutSnapshotBlock, comme AWS. Le journal enregistré garde ses fins de ligne même pour une ligne de 255 caractères.</li>
	<li><b>Un 403 n'est pas toujours IAM</b> : seuls AccessDenied, UnauthorizedOperation et « not authorized » sont présentés comme un refus des droits ; une signature refusée (clé secrète erronée, heure décalée), une clé inconnue ou désactivée, un jeton expiré ou un service non activé sont nommés tels quels, et la boîte « Droits AWS (IAM) » montre le message exact d'AWS.</li>
	<li><b>Journal : copier et enregistrer</b> : le bouton 2 sur le journal (fenêtre principale, ou liste de la page 7 de l'assistant) ouvre un menu <i>Copier la ligne</i> (l'entrée entière, même coupée sur plusieurs lignes à l'écran), <i>Copier tout le journal</i>, <i>Enregistrer le journal sous…</i> ; aussi dans le menu <i>Fichier</i> et par les boutons <b>Copier le journal</b> et <b>Enregistrer le journal…</b> de la page 6. L'enregistrement passe par la page <i>Choisir un fichier</i> (unités, dossiers, fichiers .txt et .log ; <code>MIGTOOLS-JOURNAL.TXT</code> par défaut ; confirmation avant de remplacer un fichier) et écrit tout le journal de la session, lignes entières avec l'heure ; le presse-papiers en reçoit les 32 derniers Ko s'il est plus long. <i>Afficher le journal</i> ouvre toujours <code>C:\MIGTOOLS\MIGTOOLS.LOG</code> (toutes les sessions) dans le Bloc-notes.</li>
	<li><b>Fichiers de droits</b> (menu <i>Fichier</i>) : <i>Écrire le fichier de droits JSON d'AWS…</i> écrit, à l'endroit choisi (page <i>Choisir un fichier</i>, <code>OS2MIGRATION-AWS-IAM.JSON</code> par défaut), la stratégie IAM de l'utilisateur de la clé d'accès : les droits de la migration (<code>ebs:StartSnapshot</code>, <code>ebs:PutSnapshotBlock</code>, <code>ebs:CompleteSnapshot</code>, <code>ec2:DescribeSnapshots</code>, <code>ec2:RegisterImage</code>, <code>ec2:CreateTags</code>) et <code>iam:SimulatePrincipalPolicy</code> sur lui-même (<code>arn:aws:iam::*:user/${aws:username}</code>), pour que « Tester la connexion » vérifie ces droits d'avance. <i>Écrire la stratégie d'Oracle Cloud (OCI)…</i> écrit les instructions <code>Allow group OS2-0-Migration to …</code> (espace de noms, seaux, objets du seau choisi, images personnalisées ; compartiment de l'étape 4, sinon le locataire), en tableau JSON pour <code>oci iam policy create --statements file://…</code> ou, avec l'extension <code>.txt</code>, une instruction par ligne pour l'éditeur manuel de la console. Une boîte donne ensuite la marche à suivre dans la console (et la commande de la CLI).</li>
</ul>

<img width="640" height="480" alt="OS/2-0 : Outil de migration, menu Fichier : écrire le fichier de droits JSON d'AWS, écrire la stratégie d'Oracle Cloud" src="IMAGE/MIGTOOLS_DROITS.png" />

<img width="640" height="480" alt="OS/2-0 : Outil de migration, menu contextuel du journal (Copier la ligne, Copier tout le journal, Enregistrer le journal sous...)" src="IMAGE/MIGTOOLS_JOURNAL.png" />
<img width="640" height="480" alt="OS/2-0 : Outil de migration, page Fabrication de l'assistant pendant l'écriture d'une clé USB : barre de progression, état, boutons Copier le journal et Enregistrer le journal, liste du journal" src="IMAGE/MIGTOOLS_JOURNAL2.png" />

<h4>Bureau à distance : étape 4 de l'assistant</h4>

L'étape 4, <b>Bureau RDP</b>, installe le <b>Serveur Bureau à distance</b> (RDPSRV) sur le disque construit (contenu b, le système et les composants de base) :
<ul>
	<li><b>Activé par défaut</b> pour AWS et Oracle OCI (case « Activer le Serveur Bureau à distance (RDPSRV) »), désactivé pour un fichier, Virtualisation ou une clé USB (on peut le cocher). Le Serveur Web seul (contenu c) n'a pas de bureau, donc pas de RDP ; la copie de tout le disque (contenu a) garde le RDP et les comptes de cet ordinateur.</li>
	<li><b>Compte</b> : nom d'utilisateur (<code>Administrateur</code> par défaut ; 1 à 20 caractères, mêmes règles que RDPSRV), <b>mot de passe</b> et sa <b>confirmation</b> (8 à 64 caractères, lettres et chiffres), port TCP (3389 par défaut). Les deux mots de passe doivent être identiques ; revenu à l'étape 4, laisser les champs vides garde le mot de passe déjà choisi.</li>
	<li><b>Le mot de passe n'est jamais enregistré</b> : il est oublié dès l'étape lue ; seul son <b>hachage NT</b> (MD4 du mot de passe en UTF-16LE, ce qu'exige NTLM, comme la base SAM de Windows) est écrit, dans <code>C:\RDPSRV\RDPSRV.USR</code> du disque construit, au format de RDPSRV. <code>MIGTOOLS.INI</code> ne garde que le nom et le port. Le certificat (<code>RDPSRV.PEM</code>) n'est pas copié : RDPSRV le crée au premier démarrage, propre à chaque ordinateur migré.</li>
	<li><b>Démarrage</b> : <code>RUN=C:\RDPSRV.EXE /START /MIN</code> dans le CONFIG.SYS construit, <code>C:\RDPSRV\RDPSRV.CFG</code> avec le port choisi ; NLA obligatoire (TLS puis CredSSP, NTLMv2). Le résumé (étape 7) et le journal le rappellent.</li>
	<li><b>Dans le nuage</b> : ouvrir le port dans le groupe de sécurité d'AWS ou la liste de sécurité du VCN d'OCI <b>pour son adresse IP seulement</b>. Sur OCI (mode émulé, carte e1000) comme sur EC2 (ENA.DLL ou XENNET.DLL), le serveur écoute dès le démarrage.</li>
	<li><b>Ligne de commande</b> : <code>MIGTOOLS … /CONTENT:SYSTEM /RDPUSER:nom [/RDPPORT:n]</code>, mot de passe par <code>SET RDP_PASSWORD=…</code> (ou <code>/RDPPASSWORD:</code>, visible dans la liste des processus) ; <code>/NORDP</code> pour ne pas l'installer.</li>
	<li><b>Essais</b> : <code>MIGTOOLS /SELFTEST</code> vérifie MD4 (RFC 1320) et le hachage NT de référence (12 vecteurs) ; image construite avec <code>/RDPUSER:Testeur</code>, démarrée dans QEMU (e1000) : RDPSRV démarre seul par <code>RUN=</code>, <b>xfreerdp</b> de l'hôte se connecte en NLA avec ce compte et voit le bureau d'OS/2-0 ; un mauvais mot de passe est refusé.</li>
</ul>

<img width="640" height="480" alt="OS/2-0 : Outil de migration, assistant, étape 4 : Bureau à distance (compte, mot de passe, port)" src="IMAGE/MIGTOOLS_RDP.png" />

<h4>Serveur SSH : étape 5 de l'assistant</h4>

L'étape 5, <b>Serveur SSH</b>, installe le <b>Serveur SSH</b> (SSHSRV) sur le disque construit (contenu b, le système et les composants de base) : la ligne de commande de l'ordinateur migré reste accessible même sans bureau à distance.
<ul>
	<li><b>Activé par défaut pour AWS</b> (case « Activer le Serveur SSH (SSHSRV, SSH-2 chiffré) »), désactivé pour les autres destinations (on peut le cocher). Le Serveur Web seul (contenu c) n'en a pas ; la copie de tout le disque (contenu a) garde SSHSRV et les comptes de cet ordinateur.</li>
	<li><b>Compte</b> : nom d'utilisateur (<code>admin</code> par défaut ; 1 à 32 caractères, mêmes règles que SSHSRV), <b>mot de passe</b> et sa <b>confirmation</b> (8 à 64 caractères, lettres et chiffres), port TCP (22 par défaut, différent de celui du Bureau à distance). Revenu à l'étape 5, laisser les champs vides garde le mot de passe déjà choisi.</li>
	<li><b>Le mot de passe n'est jamais enregistré</b> : seul un <b>PBKDF2-HMAC-SHA-256</b> salé (sel aléatoire, 20 000 tours) est écrit dans <code>C:\SSHSRV\SSHSRV.USR</code> du disque construit, au format de SSHSRV ; <code>MIGTOOLS.INI</code> ne garde que le nom et le port. La clé d'hôte (<code>SSHSRV.KEY</code>) n'est pas copiée : elle est créée au premier démarrage, propre à chaque ordinateur migré (son empreinte est dans <code>C:\SSHSRV\SSHSRV.LOG</code>).</li>
	<li><b>Démarrage</b> : <code>RUN=C:\SSHSRV.EXE /START /MIN</code> dans le CONFIG.SYS construit, <code>C:\SSHSRV\SSHSRV.CFG</code> avec le port choisi. Le résumé (étape 7) et le journal le rappellent.</li>
	<li><b>Sur AWS</b> : ouvrir le port 22 dans le groupe de sécurité <b>pour son adresse IP seulement</b>, puis <code>ssh admin@adresse-IP-publique</code>.</li>
	<li><b>Ligne de commande</b> : <code>MIGTOOLS … /CONTENT:SYSTEM /SSHUSER:nom [/SSHPORT:n]</code>, mot de passe par <code>SET SSH_PASSWORD=…</code> (ou <code>/SSHPASSWORD:</code>, visible dans la liste des processus) ; <code>/NOSSH</code> pour ne pas l'installer ; pour AWS, sans mot de passe, le journal dit que le serveur SSH n'est pas installé.</li>
	<li><b>Essais</b> : image construite avec <code>/SSHUSER:testeur</code> et <code>SSH_PASSWORD</code>, démarrée dans QEMU (e1000) : SSHSRV démarre seul par <code>RUN=</code>, OpenSSH de l'hôte se connecte avec ce compte (le PBKDF2 écrit par MIGTOOLS est accepté par SSHSRV) ; un mot de passe trop court est refusé par MIGTOOLS.</li>
</ul>

<img width="640" height="480" alt="OS/2-0 : Outil de migration, assistant, étape 5 : Serveur SSH (activé pour AWS, compte, mot de passe, port)" src="IMAGE/MIGTOOLS_SSH.png" />

<h4>Clé USB : OS/2-0 amorçable sur une clé</h4>

La cinquième destination de l'étape 1, <b>Clé USB (OS/2-0 amorçable)</b>, écrit OS/2-0 directement sur une clé USB qui démarre ensuite seule, sur un PC ou une machine virtuelle dont le BIOS sait démarrer d'une clé (mode « Legacy » ou CSM).

<ul>
	<li><b>Sans pilote USB</b> : OS/2-0 n'a pas de pilote USB ; le BIOS, lui, présente la clé comme un disque dur (c'est ce qui permet de démarrer d'une clé) et offre l'INT 13h étendue pour la lire et l'écrire. Le noyau s'en sert : il relève les disques durs du BIOS (80h, 81h…, nombre en <code>0:0475</code>), écarte ceux que ses pilotes IDE et AHCI voient déjà (interface « ATA » ou « SATA » des paramètres EDD 3.0 de l'AH = 48h, sinon même taille et même secteur 0) et ajoute les autres à sa table des disques comme <b>disques du BIOS</b> (base <code>20000h</code> + unité). Lecture et écriture : AH = 42h / 43h par paquets de 32 Ko, tampon en mémoire basse (<code>60000h</code>), par le retour en mode réel de BIOSCALL (celui des modes VESA), trois essais avec remise à zéro du disque.</li>
	<li><b>Écriture de la clé</b> : le disque construit (système, ou Serveur Web) ou tout le disque d'OS/2-0 est écrit secteur par secteur sur la clé (mégaoctets non vides) ; le secteur 0 (table des partitions et amorce d'OS/2-0) est effacé d'abord et écrit en dernier, puis relu et comparé : une clé interrompue ne démarre pas à moitié écrite. L'étape 4 liste les disques du BIOS (taille, unité) ; la taille est ramenée à celle de la clé au besoin ; une boîte demande de confirmer l'effacement. Le disque dont OS/2-0 a démarré n'est jamais proposé. En ligne de commande : <code>MIGTOOLS /DEST:USB [/DISK:n] /CONTENT:SYSTEM /SIZE:1G /YES</code> (<code>/YES</code> obligatoire).</li>
	<li><b>Démarrer de la clé</b> : le MBR d'OS/2-0 et OS2LDR lisent déjà par l'INT 13h ; le noyau monte maintenant C: sur le disque du BIOS d'où il a démarré (unité en <code>0:0502</code>), même si un disque IDE porte aussi une partition d'OS/2-0 au même endroit. Le journal du noyau dit alors « Unité C: HPFS (disque du BIOS 80h) ». INSTALL.EXE voit aussi les disques du BIOS (installer OS/2-0 sur une clé par l'installation) et le Gestionnaire de périphériques les montre (« INT 13h, unité 81h »).</li>
	<li><b>Limites</b> : la clé doit être branchée <b>avant</b> le démarrage (le BIOS ne voit que les clés présentes à l'allumage) ; pendant un accès à la clé, les interruptions attendent (mode réel). Le BIOS de VirtualBox ne présente pas les clés USB : sous VirtualBox, faites une image RAW (.IMG) avec la première destination et copiez-la sur la clé avec Rufus, balenaEtcher ou <code>dd</code>.</li>
	<li><b>Essais</b> (QEMU, BIOS SeaBIOS, clé en <code>usb-storage</code>) : une image d'OS/2-0 branchée comme clé USB, sans aucun disque IDE, démarre jusqu'au bureau ; OS/2-0 démarré de son disque IDE avec une clé vierge (vieilles données au début) branchée voit « Disque du BIOS 81h » (le disque IDE n'est pas compté deux fois), MIGTOOLS y écrit OS/2-0 (ligne de commande et assistant), puis la clé seule démarre jusqu'au bureau avec C: sur le disque du BIOS 80h. La version Linux écrit la « clé » dans un fichier (<code>SET MIG_USB=image</code>) ; l'essai de régression l'amorce ensuite dans QEMU comme clé USB.</li>
</ul>

<img width="640" height="480" alt="OS/2-0 : Outil de migration, étape 1 : destination Clé USB (OS/2-0 amorçable)" src="IMAGE/MIGTOOLS_USB.png" />
<img width="640" height="480" alt="OS/2-0 : Outil de migration, étape 4 : choix de la clé USB vue par le BIOS (disque du BIOS 81h)" src="IMAGE/MIGTOOLS_USB2.png" />

<ul>
	<li>Boutons radio de l'assistant : les contrôles sont créés en dessous des précédents (<code>HWND_BOTTOM</code>), comme ceux d'une boîte de dialogue de PM ; créés au-dessus (<code>HWND_TOP</code>), leur ordre était inversé et deux boutons d'un même groupe pouvaient rester cochés (a et c de l'étape 3 ; Mo et Go de l'étape 2, d'où « 100 » lu comme 100 Go).</li>
	<li>Ces essais ont fait adapter le source à OS2PC : une chaîne construite par <code>S[0] := Chr(N)</code> et <code>Move</code> doit aussi se terminer par un octet nul ; une constante faite de deux chaînes jointes par <code>+</code> ne garde que la première ; la vérification de la chaîne de certificats est écrite avec une boucle <code>While</code>.</li>
</ul>

<h3>UniPascal : CRM et gestion d'entreprise en Pascal Server Pages (UNIPASCAL/, APPS/UPADMIN.PAS)</h3>

<b>UniPascal</b> est une application de gestion de la relation client et de gestion d'entreprise dans l'esprit de Dynamics 365, écrite en <b>PSP</b> (Pascal Server Pages) pour le Serveur Web d'OS/2-0, sur une base au format original de <b>Btrieve 5.x</b> (un fichier <code>.DAT</code> par table, dictionnaire <code>FILE.DDF</code>, <code>FIELD.DDF</code>, <code>INDEX.DDF</code> d'Xtrieve). Elle est installée dans <code>\SERVER\UNIPASCAL</code> :
<ul>
	<li><b>WEB\</b> : les pages PSP, sans règle d'affaires : <code>CRM\</code> (comptes, contacts, pistes, opportunités, activités), <code>SALES\</code> (produits, commandes), <code>FINANCE\</code> (factures, paiements), <code>INVENTORY\</code> (stocks, mouvements), <code>ADMIN\</code> (utilisateurs, rôles, paramètres, journal d'audit, profil, <code>SETUP.PSP</code>), <code>SHARED\</code> (feuille de style, script).</li>
	<li><b>UNIT\</b> : les <b>unités Pascal</b>, où sont les règles d'affaires : <code>CORE\</code> (UPCORE, UPLAYOUT : cadre des pages, formulaires, grilles), <code>DB\</code> (UPDB, UPSCHEMA : 25 tables, 17 index, rôles, données d'exemple), <code>SECURITY\</code> (UPSEC, UPUSERS), <code>CRM\</code>, <code>SALES\</code>, <code>FINANCE\</code>, <code>INVENTORY\</code>, <code>STUDIO\</code>. Chaque page commence par <code>Uses UpCore, UpDb, UpSec, UpLayout, ...</code> ; il n'y a aucun fichier inclus. Le Serveur Web cherche les unités dans le dossier <code>Unites=</code> du site, compile chaque page avec ses unités une seule fois et la recompile si une unité change ; ce qui est dans la partie <code>Implementation</code> d'une unité reste privé.</li>
	<li><b>STUDIO\</b> : la personnalisation sans programmation (répertoire virtuel <code>/STUDIO</code>) : <code>TABLES</code> (les fichiers Btrieve et leur dictionnaire, aperçu), <code>ENTITIES</code> (nouvelles entités : champs texte, nombre, montant, date, oui/non, choix, recherche ; publiées en tables Btrieve versionnées, données recopiées), <code>FORMS</code> (sections du formulaire), <code>VIEWS</code> (colonnes, filtre, tri), <code>WORKFLOWS</code> (à la création ou à la modification : définir un champ, créer une tâche), <code>RELATIONSHIPS</code> (N:1), <code>COMPONENTS</code> (tableau de bord), <code>APPLICATIONS</code> (menu de gauche).</li>
	<li><b>Champs du Studio</b> : Texte, Texte long, Nombre, Décimal (0 à 6 décimales), Montant, Date, Date heure, Oui/Non, Choix, Recherche, Courriel, Téléphone, Adresse Web et Numéro auto (préfixe, attribué à la création). <b>Modifier un champ</b> : libellé, section, Obligatoire, liste et ordre sans toucher à la table ; nom, type, taille ou entité de recherche républient la table aussitôt, données recopiées et <b>converties</b> ; les valeurs qui ne passent pas sont montrées (enregistrement et valeur) et ne sont vidées qu'avec accord explicite ; un champ renommé garde ses données et les vues, formulaires, flux de travail, relations et commandes suivent. La fiche de l'entité montre l'<b>aperçu de la publication</b> (colonnes ajoutées ou retirées, valeurs qui seraient perdues) et demande l'accord s'il y a des pertes.</li>
	<li><b>Barre de commandes</b> (Studio → Commandes) : boutons ajoutés à la fiche ou à la liste d'une entité du Studio ou standard (comptes, contacts, pistes, opportunités, produits, commandes, factures) : Adresse, Définir champ, Créer tâche, Flux de travail lancé à la main, Supprimer ; sur la liste, sur les lignes cochées ; marques <code>{Id}</code>, <code>{Champ}</code>, <code>{aujourdhui}</code>, <code>{utilisateur}</code> ; réservée à un rôle, visible selon une condition sur la fiche, confirmation, ordre. Les champs des entités standard qui suivent les règles d'affaires (numéros, états, montants) restent protégés.</li>
	<li><b>Thème du site</b> (Studio → Thème) : logo de l'entreprise (une ressource Web), nom affiché dans le bandeau, couleurs (bandeau et son texte, couleur principale des sections, du plan du site et des compteurs, liens, boutons principaux, fond du plan du site et des pages ; teintes claires calculées), police et taille du texte, feuille de style supplémentaire ; <b>Aperçu</b> applique les valeurs à un exemple de page sans rien enregistrer ; <b>Enregistrer</b> écrit <code>WEB\SHARED\THEME.CSS</code> (sa version dans l'adresse : les navigateurs reprennent la nouvelle feuille) et toutes les pages, connexion comprise, la suivent ; retour au thème d'origine.</li>
	<li><b>Ressources Web</b> (Studio → Ressources Web) : feuilles de style, scripts, images (PNG, GIF, JPEG, BMP, SVG, ICO), pages HTML et textes, envoyés (formulaire <code>multipart/form-data</code>) ou écrits dans le Studio, servis par le site sous <code>/RES/</code>. Le <b>type</b> est vérifié d'après l'extension et le contenu (signature de l'image, texte sans données binaires, SVG sans script) et la <b>taille</b> est limitée (paramètre <code>res.maxkb</code>, 512 Ko). Elles servent au thème (logo, feuille supplémentaire), aux formulaires (script du formulaire) et au tableau de bord (composant Ressource : page HTML insérée, image) ; une ressource utilisée ne peut pas être supprimée.</li>
	<li><b>Concepteur de formulaires</b> (Studio → Formulaires) : plusieurs formulaires par entité, du Studio ou standard, choisis selon le <b>rôle</b> de l'utilisateur (celui de son rôle, sinon celui par défaut ; le Studio passe de l'un à l'autre) ; <b>sections de 1 à 3 colonnes</b> ; chaque champ peut être en <b>lecture seule</b>, <b>masqué</b> ou <b>obligatoire</b> dans ce formulaire, avec une règle <b>« visible si »</b> ou <b>« obligatoire si »</b> (champ, opérateur, valeur ; vérifiée par le serveur à l'enregistrement et suivie pendant la saisie par le script de la page) ; <b>sous-listes</b> des enregistrements liés ; <b>script du formulaire</b> (ressource JavaScript). Un champ absent, masqué, en lecture seule ou caché par sa condition garde sa valeur. Pour les <b>entités standard</b> (comptes, contacts, pistes, opportunités, produits, commandes, factures), <i>Ajouter des champs</i> crée une <b>entité d'extension</b> (table liée par <code>RefId</code>) : ses champs paraissent sur la fiche standard, disposés par le formulaire, sont vérifiés avec elle et enregistrés avec elle.</li>
	<li><b>Relations</b> (Studio → Relations) : <b>1:N</b> (l'enfant, une entité du Studio, porte un champ Recherche vers le parent ; la fiche du parent montre la sous-liste de ses enfants et le bouton qui en crée un, parent déjà choisi) et <b>N:N</b> (table d'association <code>XR&lt;id&gt;</code> entre deux entités du Studio ou standard ; liens ajoutés et retirés depuis l'une ou l'autre fiche). À la suppression du parent : <b>Restreindre</b> (refusée s'il a des enfants), <b>Détacher</b> (leur liaison est vidée) ou <b>Cascade</b> (ils sont supprimés avec leurs propres relations) ; les liens N:N et les champs ajoutés partent avec l'enregistrement, aussi pour les comptes, contacts, pistes, opportunités, produits et commandes. Les relations N:1 d'une base plus ancienne deviennent des relations 1:N.</li>
	<li><b>Formules</b> : champ <b>Calculé</b> (formule sur les champs de l'enregistrement : <code>+ - * /</code>, <code>&amp;</code> pour joindre du texte, <code>= &lt;&gt; &lt; &gt; &lt;= &gt;=</code>, <code>ET OU NON</code>, fonctions SI, ARRONDI, ENTIER, ABS, MIN, MAX, CONCAT, MAJ, MINUS, LONGUEUR, GAUCHE, DROITE, STXT, CONTIENT, TEXTE, VIDE, AUJOURDHUI, DATE, JOURS, AJOUTERJOURS, AJOUTERMOIS, ANNEE, MOIS, JOUR ; résultat Texte, Nombre, Décimal, Montant, Date ou Oui/Non), <b>vérifiée</b> à l'enregistrement du champ (champs inconnus, fonctions, nombre d'arguments, syntaxe, avec la position de l'erreur) et <b>recalculée</b> à chaque enregistrement, après les flux de travail et les commandes, à la publication et quand la formule change ; champ <b>Cumul</b> : SOMME, COMPTE, MIN, MAX ou MOYENNE d'un champ des enregistrements liés (entité du Studio ou standard, par son champ de liaison), recalculé quand un enfant est enregistré ou supprimé et à l'affichage de la fiche. Les valeurs sont enregistrées dans la table : les listes, vues, filtres et tris s'en servent. Un champ cité par une formule ou un cumul ne peut pas être retiré ; renommé, les formules suivent.</li>
	<li><b>Environnements</b> (Studio → Environnements), dans l'esprit de ceux de Dynamics : plusieurs environnements au nom de son choix (PROD, DEV, QA, PRATIQUE…), chacun avec <b>sa propre base Btrieve</b> (<code>ENVS\&lt;NOM&gt;</code>), ses ressources Web (<code>/RES/&lt;NOM&gt;/</code>) et son thème (<code>THEME_&lt;NOM&gt;.CSS</code>) ; un type (Production, Bac à sable, Développement, Test, Formation) et une couleur pour la pastille du bandeau des pages. Création : <b>vide</b> (base neuve, utilisateurs et rôles repris, données d'exemple au choix), <b>copie complète</b> ou <b>personnalisation seulement</b> (sans les données) d'un autre environnement ; modification, suppression. On passe d'un environnement à l'autre depuis le bandeau (<i>Environnement</i>) ou la page de connexion : la session est fermée et on se reconnecte dans sa base. <b>Déployer la personnalisation</b> de l'environnement courant vers un autre (DEV → QA → PROD) : entités et champs ajoutés ou mis à jour par leur nom puis tables républiées (données de la cible conservées et converties), relations fusionnées (liens conservés), vues, formulaires, flux de travail, commandes, composants, applications, ressources Web et thème recopiés ; les entités propres à la cible restent. La sauvegarde d'UniPascal Administration copie aussi les bases des environnements.</li>
	<li><b>DB\</b>, <b>LOG\</b>, <b>BIN\</b>, <b>CONFIG\</b>, <b>TEMP\</b>, <b>BACKUP\</b>.</li>
</ul>
Règles d'affaires : la qualification d'une piste crée ou reprend le compte, puis le contact et l'opportunité ; la confirmation d'une commande vérifie la limite de crédit du compte et réserve le stock (tout ou rien) ; la livraison sort le stock, la facturation crée la facture (TPS, TVQ) ; une facture passe en retard après son échéance et se solde par paiements partiels ; chaque mouvement de stock est écrit ; le dernier administrateur ne peut pas être retiré. Sécurité : mots de passe en 500 tours de SHA-256 salés, verrouillage après 5 échecs, jeton CSRF dans chaque formulaire, privilèges par module (lecture ou écriture), journal d'audit.

<b>UniPascal Administration</b> (bureau → Outils réseau, <b>APPS/UPADMIN.PAS</b>) est une application de Presentation Manager (menus <i>Fichier</i>, <i>Serveur</i>, <i>Base de données</i>, <i>Aide</i> ; boutons ; état de l'installation, de la base, du site et du serveur ; barre de progression ; journal). <i>Fichier → Tout installer</i> demande le port du site et l'administrateur, puis : extrait <code>UNIPASCL.PAK</code> (fait par <b>TOOLS/MKPAK.PAS</b> pendant la construction : MAKEISO ne place des fichiers qu'à la racine du CD-ROM et dans un seul niveau de répertoires) dans <code>C:\SERVER\UNIPASCAL</code> (<code>D:\SERVER\UNIPASCAL</code>, le disque virtuel, quand OS/2-0 tourne depuis le CD-ROM : la couche en mémoire de C: n'y suffirait pas) ; ajoute le site au Serveur Web (<code>WEBSRV /SITE UniPascal ...\WEB 8080 ...\UNIT /STUDIO ...\STUDIO</code>) ; crée la base (<code>WEBSRV /PSPOUT ...\LOG\SETUP.LOG ...\WEB\ADMIN\SETUP.PSP</code>) ; démarre le serveur. <i>Sauvegarde</i> arrête le serveur, copie la base dans <code>BACKUP\AAAAMMJJ-HHMM</code> et le redémarre ; <i>Ouvrir</i> affiche UniPascal dans le Navigateur Web ; les adresses du site et du Studio, soulignées dans la fenêtre, s'ouvrent aussi d'un clic dans le Navigateur Web (menu <i>Serveur → Ouvrir le Studio dans le navigateur</i>). Rien ne fige le bureau : WEBSRV tourne à part (DosExecPgm asynchrone, DosWaitChild sans attente à chaque tic de la minuterie) et l'extraction ou la copie avancent par morceaux entre deux messages. En ligne de commande : <code>UPADMIN /INSTALL</code>, <code>/SETUP admin motdepasse /SAMPLE</code>, <code>/SITE 8080</code>, <code>/BACKUP</code>, <code>/DEPLOY DEV PROD [/PREVIEW]</code>.

<b>Performances</b> : mesurées dans OS/2-0 sous QEMU, en émulation sans accélération matérielle : 60 ms par page en moyenne (tableau de bord 120 ms), environ 12 pages PSP par seconde ; pendant que 8 ou 32 connexions demandent des pages sans arrêt, le pointeur de la souris et le menu contextuel du bureau répondent en <b>50 ms au plus</b> (le serveur exécute les pages par tranches, en classe de priorité « temps libre »). Les unités restent donc compilées vers la machine du serveur ; la compilation en code 80386 par OS2PC n'est pas nécessaire à ce débit.

<b>Déployer un environnement</b> (UniPascal Administration, menu <i>Base de données → Déployer un environnement…</i>) : la personnalisation d'un environnement passe dans un autre, par exemple de <b>DEV</b> à <b>PROD</b>, sans ouvrir le Studio :
<ul>
	<li>Une <b>image</b> en tête de la boîte montre la source et la cible comme deux serveurs, avec la couleur de leur type (Production en rouge, Développement en vert, Test en orange, Formation, Bac à sable…), et le paquet de personnalisation qui passe de l'un à l'autre ; elle suit les listes, et signale « Source = cible ! ».</li>
	<li>Deux listes : <b>Source</b> et <b>Cible</b> (la base principale <code>DB</code>, PROD, et chaque <code>ENVS\&lt;NOM&gt;</code> qui a une base) ; par défaut, DEV vers PROD.</li>
	<li><b>Analyser…</b> : rapport des différences, sans rien modifier : entités ajoutées à la cible, mises à jour, propres à la cible (conservées), champs ajoutés, nombre de vues, formulaires, flux de travail, commandes, relations, composants, applications et ressources Web de part et d'autre ; le rapport s'affiche dans le journal (<code>LOG\DEPLOY.LOG</code>).</li>
	<li><b>Déployer</b> : il faut <b>taper le nom de la cible</b> pour confirmer (comme dans les consoles des nuages), puis une dernière question, avec un avertissement si la cible est la production. Case <b>Sauvegarder toutes les bases avant le déploiement</b> (cochée) : copie dans <code>BACKUP\AAAAMMJJ-HHMM</code>. Le Serveur Web est arrêté pendant l'opération puis redémarré ; les données de la cible sont conservées (tables républiées et converties).</li>
	<li>Le travail est fait par <code>WEB\ADMIN\DEPLOY.PSP</code> (<code>WEBSRV /PSPOUT</code>), avec la même fonction que le Studio (<code>UPENV.EnvDeploy</code>) ; en ligne de commande : <code>UPADMIN /DEPLOY DEV PROD [/PREVIEW] [/NOBACKUP]</code>.</li>
</ul>

<b>Aide → Architecture</b> : un diagramme d'UniPascal : le Navigateur Web (utilisateurs, Studio) parle en HTTP ou HTTPS au <b>Serveur Web d'OS/2-0</b> (WEBSRV.EXE : pages PSP de <code>WEB\</code>, moteur PSP, Studio) ; UniPascal Administration le pilote (<code>/SITE</code>, <code>/START</code>, <code>/STOP</code>, <code>/PSPOUT</code>) ; les pages appellent les <b>unités Pascal</b> de <code>UNIT\</code> (CORE, DB, SECURITY, CRM, STUDIO : les règles d'affaires), qui ouvrent les <b>bases Btrieve</b> : une par environnement (<code>DB</code> pour PROD, <code>ENVS\DEV</code>, <code>ENVS\QA</code>…), avec les sauvegardes (<code>BACKUP\</code>) et les journaux (<code>LOG\</code>).

<img width="640" height="480" alt="OS/2-0 : UniPascal Administration, Déployer un environnement (DEV vers PROD) avec son image" src="IMAGE/UNIPASCAL_DEPLOIEMENT.png" />
<img width="640" height="480" alt="OS/2-0 : UniPascal Administration, Aide > Architecture (diagramme d'UniPascal)" src="IMAGE/UNIPASCAL_ARCHITECTURE.png" />

<img width="640" height="480" alt="OS/2-0 : UniPascal Administration après Tout installer" src="IMAGE/UNIPASCAL_ADMIN.png" />

<b>Base de données → Ouvrir avec SQL Developer</b> : au bout de la ligne « Base de données » d'UniPascal Administration, le bouton <b>Ouvrir avec SQL Developer</b> (aussi dans le menu Base de données, actif quand la base est initialisée) lance SQL Developer sur le dossier de la base (<code>SQLDEV /DIR C:\SERVER\UNIPASCAL\DB</code>) : on voit tout de suite où elle se trouve, ses tables et leur contenu. SQL Developer lit le dictionnaire de la base (FILE.DDF, FIELD.DDF) : chaque fichier .DAT porte le nom de sa table (« CRMACCT.DAT (CrmAccount) ») et ses vraies colonnes avec leur type (Id AUTOINC, Login VARCHAR(30), Created CHAR(19)...), comme dans les pages PSP, au lieu de tranches de 16 octets en hexadécimal ; ces tables restent en lecture seule dans SQL Developer, car leurs index Btrieve ne seraient pas mis à jour (les modifications passent par le Serveur Web). Au passage, les menus d'UniPascal Administration montrent de nouveau leur dernier article (Console du Serveur Web, Journal d'initialisation, À propos), que le nombre d'articles mal compté du gabarit de menu cachait. Essai dans QEMU : <code>UPADMIN /INSTALL</code>, <code>/SITE 8080</code>, <code>/SETUP</code>, puis le bouton ; <code>SELECT * FROM SECUSER.DAT</code> rend l'administrateur avec ses 12 colonnes.

<img width="640" height="480" alt="OS2-Zero : UniPascal Administration, bouton Ouvrir avec SQL Developer au bout de la ligne Base de données" src="IMAGE/UPADMIN_SQLDEV.png" />
<img width="640" height="480" alt="OS2-Zero : SQL Developer ouvert sur la base d'UniPascal, colonnes de SECUSER.DAT lues dans le dictionnaire et résultat de SELECT" src="IMAGE/SQLDEV_UNIPASCAL.png" />
<img width="640" height="480" alt="OS/2-0 : UniPascal Administration, sauvegarde de la base" src="IMAGE/UNIPASCAL_SAUVEGARDE.png" />
<img width="640" height="480" alt="OS/2-0 : UniPascal dans le Navigateur Web d'OS/2-0" src="IMAGE/UNIPASCAL_CONNEXION.png" />
<img width="640" height="480" alt="OS/2-0 : tableau de bord d'UniPascal dans le Navigateur Web d'OS/2-0, après la connexion" src="IMAGE/UNIPASCAL_TABLEAU.png" />
<img width="640" height="480" alt="OS/2-0 : UniPascal avec un thème (logo, couleurs, police Verdana) dans le Navigateur Web d'OS/2-0" src="IMAGE/UNIPASCAL_THEME.png" />
<img width="640" height="480" alt="OS/2-0 : Studio, Ressources Web, après l'envoi d'une image par le Navigateur Web d'OS/2-0" src="IMAGE/UNIPASCAL_RESSOURCES.png" />

Pour UniPascal, le Serveur Web a reçu :
<ul>
	<li><code>WEBSRV /SITE</code>, <code>/DELSITE</code> et <code>/RELOAD</code> (configuration d'un site depuis l'invite ; codes de sortie : 2 port déjà pris, 3 WEBSRV.CFG non écrit, 4 trop de sites) ;</li>
	<li>la variable du serveur <code>PSP_CLI</code> (1 pour une page lancée par <code>WEBSRV /PSP</code> ou <code>/PSPOUT</code>, jamais par le réseau) : <code>SETUP.PSP</code> s'en sert ; <code>/PSPOUT</code> tourne en classe « temps libre ».</li>
	<li><code>COPYFILE(source, destination)</code> (copie par blocs, pour les bases des environnements) ; <code>LISTFILES</code> sans limite de longueur ;</li>
	<li>les formulaires <code>multipart/form-data</code> : les champs texte se lisent comme d'habitude (<code>Request.Form</code>), les fichiers par <code>UploadName(champ)</code>, <code>UploadSize</code>, <code>UploadType</code> et <code>UploadSave(champ, chemin)</code> (8 fichiers par envoi) ; fichiers du site : <code>ReadTextFile</code>, <code>WriteTextFile</code>, <code>ListFiles</code>, <code>FileSize</code>, <code>DeleteFile</code>, <code>MakeDir</code> (un chemin qui commence par <code>/</code> part de la racine du site).</li>
</ul>

<h3>Paint (APPS/PAINT.PAS) : dessin bitmap</h3>

<b>Paint</b> est le programme de dessin d'OS/2-0, dans le dossier <b>Productivité</b> (bureau → Productivité → Paint ; <code>PAINT [fichier]</code> à l'invite). Une image (<code>.BMP</code>, <code>.PCX</code>, <code>.GIF</code>, <code>.PNG</code>, <code>.JPG</code>…) ouverte depuis un dossier du bureau ou depuis l'Explorateur OS2-Zero s'ouvre aussi dans Paint. C'est le <code>PAINT.PAS</code> de Pasdows 95 (lui-même issu de CloneDRAW, pour MS-DOS) : tous les outils (sélection, gomme, remplissage, pipette, loupe, crayon, pinceau, aérographe, texte, ligne, courbe, rectangle, polygone, ellipse, rectangle arrondi), les menus Fichier, Modifier, Affichage, Image, Couleurs, Outils et ?, Annuler/Rétablir, une trentaine de formats d'image en lecture et en écriture.

<img width="800" height="600" alt="OS/2-0 : Paint sur un bureau de 800 x 600, avec PAYSAGE.BMP" src="IMAGE/PAINT.png" />
<img width="800" height="600" alt="OS/2-0 : Paint, menu Image de Presentation Manager" src="IMAGE/PAINT_MENU.png" />

<table>
	<tr><th>Partie</th><th>Version Pasdows 95 (Win32)</th><th>OS/2-0 (Presentation Manager)</th></tr>
	<tr><td>Fenêtre</td><td>Fenêtre Win32 (CreateWindowEx), image de 256 couleurs montrée par SetDIBitsToDevice</td><td>Fenêtre de PM (WinCreateStdWindow : barre de titre, menu système, bouton de réduction, liste des fenêtres), image en mémoire (DosAllocMem) montrée par <code>GpiDrawBits</code>, zones modifiées seulement</td></tr>
	<tr><td>Menus</td><td>Barre de menus dessinée par PAINT</td><td>Barre de menus de PM construite à partir des menus de PAINT : lettres soulignées, raccourcis à droite, éléments grisés ou cochés ; une commande appelle <code>HandleMenuClick</code></td></tr>
	<tr><td>Souris et clavier</td><td>WM_MOUSEMOVE, WM_LBUTTONDOWN, WM_KEYDOWN, WM_CHAR</td><td>WM_MOUSEMOVE, WM_BUTTON1DOWN…, WM_CHAR de PM (codes de <code>ReadKey</code>) ; fermer la fenêtre ou Alt+F4 : Quitter avec confirmation ; F10 active la barre de menus, comme dans OS/2</td></tr>
	<tr><td>Fichiers</td><td colspan="2">Boîtes Ouvrir et Enregistrer sous de PAINT (dossiers et fichiers par DosFindFirst) ; le dossier racine vide d'un lecteur (disque virtuel D:) est maintenant accepté comme destination</td></tr>
</table>

PAINT est dessiné pour un écran de 640 × 480, sa barre de menus comprise. Sur un bureau d'au moins 800 × 600, Paint a une fenêtre complète de 640 × 480 (captures ci-dessus) ; sur un bureau de 640 × 480, comme la version Pasdows 95 qui passait alors en plein écran sans cadre, la fenêtre n'a que la barre de menus de PM, qui prend la place de celle de PAINT, et les boîtes de dialogue sont centrées au-dessus de la ligne d'état. L'exemple <b>PAYSAGE.BMP</b> (<code>IMAGE/EXEMPLES</code>) est copié sur le CD-ROM.

PAINT.PAS (45 000 lignes) est écrit pour Free Pascal : AnsiString, Int64, PByte, l'arithmétique des pointeurs, tableaux dynamiques, Try/Except. Il est compilé par OS2PC comme les autres programmes (fonctions <code>External 'PMWIN'</code> et <code>'PMGPI'</code>) : le compilateur de Pasdows 95, qui descend d'OS2PC et avait ajouté cette syntaxe, a été fusionné dans OS2PC (voir plus haut). Seule la couche de PAINT qui remplaçait Graph, Crt et la souris par Win32 est remplacée, par une couche qui utilise l'API d'OS/2 ; le reste du programme est celui de Pasdows 95. Le noyau fournit maintenant <code>sprintf</code> et <code>strtod</code>, que le runtime d'OS2PC appelle pour écrire et lire les réels (<code>Str</code>, <code>Write</code>, <code>Val</code>) : elles étaient listées dans DOSCALLS.DLL mais absentes, et tout programme qui affichait un réel s'arrêtait (SYS1804).

<h3>WorDium (WORDIUM.PAS) : traitement de texte</h3>

<b>WorDium</b> est le traitement de texte d'OS/2-0, dans le dossier <b>Productivité</b> (bureau → Productivité → WorDium ; <code>WORDIUM [/CLASSICMENU | /RUBANMENU] [document]</code> à l'invite, <code>WORDIUM /?</code> : aide). Un document (<code>.DOCX</code>, <code>.DOC</code>, <code>.PDF</code>, <code>.GAT</code>, <code>.GPX</code>, <code>.WPD</code>) ouvert depuis un dossier du bureau ou depuis l'Explorateur OS2-Zero s'ouvre aussi dans WorDium. C'est le <code>WORD.PAS</code> du dépôt OFFICE-0, écrit pour MS-DOS (BGI en 640 × 480, souris de l'interruption 33h), porté vers Presentation Manager avec toutes ses fonctions :

<ul>
	<li>saisie et mise en forme : gras, italique, souligné, tailles de 6 à 72 points, 16 couleurs, alignements (gauche, centré, droite, justifié), retraits, filets, sauts de page ; affichage Normal ou Mise en page, règle, zoom ;</li>
	<li>tableaux (insertion, lignes et colonnes, menu contextuel du bouton droit), images (BMP, PCX, GIF, JPEG, TIFF, XBM, BGX, GPX), symboles ;</li>
	<li>boîtes Police, Paragraphe, Zoom, Rechercher, Remplacer, Statistiques, Options, Sommaire de l'aide, À propos ; Annuler et Rétablir ;</li>
	<li>formats : <b>WPD</b> (format natif), <b>DOCX</b> (lecture et écriture : ZIP et Deflate écrits en Pascal, styles, numérotation, en-têtes et pieds de page, images), <b>DOC</b> de Word 97 (lecture), <b>PDF</b> (lecture : texte placé, flux FlateDecode, graphiques), <b>GAT</b> du MonsterBook (lecture et écriture : attributs gras, souligné, italique, double largeur, images <code>[DC:</code>), <b>GPX</b> ;</li>
	<li><b>correcteur d'orthographe</b> (F7) : français, anglais, allemand, espagnol et italien, suggestions, Remplacer, Ignorer ;</li>
	<li>cinq langues de l'interface, comme la version DOS : la variable <code>LANGUAGE</code> (réglée par Configuration du système) choisit le français, l'anglais (EN), l'espagnol (ES ou SP), l'italien (IT) ou l'allemand (DE ou GR) ;</li>
	<li>menus classiques (style Word 2003, par défaut) ou ruban (<code>/RUBANMENU</code>, style Word 2007).</li>
</ul>

<img width="800" height="600" alt="OS/2-0 : WorDium sur un bureau de 800 x 600, avec le document MONSTER.GAT du MonsterBook" src="IMAGE/WORDIUM.png" />
<img width="800" height="600" alt="OS/2-0 : WorDium, correcteur d'orthographe en français" src="IMAGE/WORDIUM_ORTHO.png" />

<table>
	<tr><th>Partie</th><th>Version DOS (OFFICE-0)</th><th>OS/2-0 (Presentation Manager)</th></tr>
	<tr><td>Fenêtre</td><td>Plein écran BGI 640 × 480, barre de menus dessinée par WorDium</td><td>Fenêtre de PM (barre de titre avec le nom du document, menu système, bouton de réduction, liste des fenêtres) ; l'image de 640 × 480 est gardée en mémoire et montrée par <code>GpiDrawBits</code>, zones modifiées seulement</td></tr>
	<tr><td>Menus</td><td>Menus déroulants de WorDium, F10, Alt+lettre</td><td>Barre de menus de PM construite à partir des menus de WorDium (lettres soulignées, raccourcis à droite, coches de l'Affichage) ; avec le ruban, les titres de la barre de menus de PM sont les onglets</td></tr>
	<tr><td>Boîtes</td><td>Cadres gris, barre de titre bleue</td><td>Barre de titre d'OS/2 (case du menu système, titre centré) ; messages et questions par <code>WinMessageBox</code></td></tr>
	<tr><td>Clavier et souris</td><td><code>ReadKey</code>, interruption 33h ou PtcMouse avec flèche dessinée par WorDium</td><td>WM_CHAR (codes de <code>ReadKey</code>, lettres accentuées de la page de codes 850 acceptées), WM_BUTTON*, pointeur de PM ; fermer la fenêtre : Fichier → Quitter</td></tr>
	<tr><td>Impression</td><td>Absente (« Impression disponible sous Windows »)</td><td>Tampon d'impression d'OS/2 : chaque page est dessinée par la GPI (<code>DevOpenDC</code> OD_QUEUED, PM_Q_STD) et imprimée par PMSPL et PicPrint en graphique ESC/P, page de 8 × 10,5 pouces</td></tr>
</table>

<img width="480" height="633" alt="OS/2-0 : page imprimée par WorDium (MONSTER.GAT), sortie ESC/P du port LPT1 décodée" src="IMAGE/WORDIUM_IMPRESSION.png" />

Les exemples <b>MONSTER.GAT</b> (MonsterBook) et <b>LETTRE.PDF</b> (<code>IMAGE/EXEMPLES</code>) sont copiés sur le CD-ROM. WORDIUM.PAS (18 000 lignes) est compilé par OS2PC ; le portage a été vérifié en comparant, fichier par fichier, ce que lisent et écrivent WorDium compilé par Free Pascal sous Linux et WorDium compilé par OS2PC sous OS/2-0 (quatre PDF, un GAT, un DOCX, les enregistrements DOCX, GAT et WPD, les suggestions du correcteur dans les cinq langues) : les résultats sont identiques, et LibreOffice ouvre les DOCX écrits par WorDium. Ce travail a corrigé OS2PC : <code>Assign</code>, <code>Reset</code>, <code>Rewrite</code>, <code>Close</code>… sur une variable fichier qui est un champ d'enregistrement (<code>Z.F</code>), <code>Byte('&lt;')</code> (code du caractère), paramètres <code>Const</code> chaîne recopiés à l'entrée (une chaîne temporaire pouvait être recouverte), types du programme qui masquent les types prédéfinis du même nom (<code>PWord</code>), champs d'un <code>With</code> prioritaires sur les variables, <code>ClrEol</code> qui applique la couleur courante (la ligne de titre de CMD est bleue sur toute la largeur). Le noyau sert les <code>GetMem</code> de 64 Ko et plus par de grands blocs de mémoire physique (le tas du noyau ne compte que quelques Mo) ; PMSPL transmet la taille de page <code>/W:</code> <code>/H:</code> à PicPrint.

<h3>Excelsior (EXCELSIO.PAS) : tableur</h3>

<b>Excelsior</b> est le tableur d'OS/2-0, dans le dossier <b>Productivité</b> (bureau → Productivité → Excelsior ; <code>EXCELSIO [/CLASSICMENU | /RUBANMENU] [classeur]</code> à l'invite, <code>EXCELSIO /?</code> : aide). Un classeur (<code>.XLC</code>, <code>.XLS</code>, <code>.XLSX</code>) ouvert depuis un dossier du bureau ou depuis l'Explorateur OS2-Zero s'ouvre aussi dans Excelsior. C'est le <code>EXCEL.PAS</code> du dépôt OFFICE-0, écrit pour MS-DOS (BGI en 640 × 480, souris de l'interruption 33h), porté vers Presentation Manager avec toutes ses fonctions :

<ul>
	<li>les mêmes dimensions que la version DOS : <b>16 feuilles de 4096 lignes sur 256 colonnes</b> (A à IV), lignes allouées à la demande ; onglets des feuilles (insérer, renommer, supprimer), largeurs des colonnes et hauteurs des lignes ;</li>
	<li>saisie et barre de formule ; <b>formules</b> avec opérateurs (+ − × ÷ ^ &amp; comparaisons), plages et références, recalcul automatique, erreurs (#DIV/0!, #VALUE!, #NAME?, #CIRC!) et une cinquantaine de fonctions en anglais ou en français (SUM, AVERAGE/MOYENNE, MIN, MAX, COUNT, PRODUCT/PRODUIT, IF/SI, ROUND/ARRONDI, SQRT/RACINE, POWER/PUISSANCE, LEFT/GAUCHE, MID/STXT, LEN/NBCAR, UPPER/MAJUSCULE, AND/ET, OR/OU, MOD, INT/ENT, PI, TODAY/AUJOURDHUI…) ;</li>
	<li>sélection (souris, F8), Couper, Copier, Coller, Annuler et Rétablir (30 niveaux), menus contextuels des cellules et des onglets ;</li>
	<li>mise en forme des cellules : gras, italique, souligné, alignements, formats Nombre, Pourcentage, Monétaire, Date et Texte, couleurs du texte et du fond ;</li>
	<li><b>graphiques</b> (barres, lignes, secteurs) et images BMP ancrés aux cellules ;</li>
	<li>formats : <b>XLC</b> (format natif), <b>XLS</b> d'Excel 97 à 2003 (BIFF8 dans un conteneur OLE2, lecture et écriture) et <b>XLSX</b> (ZIP et Deflate écrits en Pascal, lecture et écriture) ; boîtes Ouvrir et Enregistrer sous avec les lecteurs et les dossiers ;</li>
	<li>menus classiques (style Excel 2003, par défaut) ou ruban (<code>/RUBANMENU</code>, style Excel 2007).</li>
</ul>

<img width="800" height="600" alt="OS/2-0 : Excelsior sur un bureau de 800 x 600, avec le classeur BUDGET.XLC et un graphique en secteurs" src="IMAGE/EXCELSIOR.png" />
<img width="800" height="600" alt="OS/2-0 : Excelsior avec le ruban (/RUBANMENU)" src="IMAGE/EXCELSIOR_RUBAN.png" />

<table>
	<tr><th>Partie</th><th>Version DOS (OFFICE-0)</th><th>OS/2-0 (Presentation Manager)</th></tr>
	<tr><td>Fenêtre</td><td>Plein écran BGI 640 × 480, barre de menus dessinée par Excelsior</td><td>Fenêtre de PM (barre de titre avec le nom du classeur, menu système, bouton de réduction, liste des fenêtres) ; l'image de 640 × 480 est gardée en mémoire et montrée par <code>GpiDrawBits</code>, zones modifiées seulement</td></tr>
	<tr><td>Menus</td><td>Menus déroulants d'Excelsior, F10, Alt+lettre</td><td>Barre de menus de PM construite à partir des menus d'Excelsior (lettres soulignées, raccourcis à droite ; les commandes que la version DOS n'a pas sont grisées, comme dans son ruban) ; avec le ruban, les titres de la barre de menus de PM sont les onglets</td></tr>
	<tr><td>Boîtes</td><td>Cadres gris, barre de titre bleue</td><td>Barre de titre d'OS/2 (case du menu système, titre centré) ; messages et confirmations par <code>WinMessageBox</code></td></tr>
	<tr><td>Clavier et souris</td><td><code>ReadKey</code>, interruption 33h ou PtcMouse</td><td>WM_CHAR (codes de <code>ReadKey</code>), WM_BUTTON*, pointeur de PM ; Alt+F4 ou fermer la fenêtre : Quitter ; la boucle principale rend la main à OS/2 quand il n'y a rien à faire</td></tr>
</table>

L'exemple <b>BUDGET.XLC</b> (<code>IMAGE/EXEMPLES</code> : deux feuilles, une trentaine de formules, formats et couleurs) est copié sur le CD-ROM. EXCELSIO.PAS (9 400 lignes) est compilé par OS2PC ; le portage a été vérifié en comparant ce que lisent et écrivent Excelsior compilé par Free Pascal sous Linux et Excelsior compilé par OS2PC sous OS/2-0 (un XLC avec formules, un XLSX et un XLS écrits par LibreOffice ; pour chacun, les cellules calculées, puis les enregistrements XLC, XLS et XLSX relus) : les résultats sont identiques (les fichiers XLC d'OS/2 ont des fins de ligne CR-LF). Des défauts de la version DOS sont corrigés : le flux XLS de moins de 4096 octets (qui doit aller dans le mini-flux d'OLE2) est complété comme le fait Excel et la longueur de l'enregistrement FONT est la bonne (ni Excel, ni LibreOffice, ni Excelsior lui-même ne relisaient les XLS d'Excelsior ; LibreOffice les ouvre maintenant) ; la lecture XLS prend les nombres RK et MULRK et les résultats des formules (FORMULA, STRING) qu'écrivent Excel et LibreOffice ; une formule dont le résultat est un texte (<code>=SI(…;"grand";"petit")</code>, <code>=A2&amp;" et "&amp;A3</code>) est enregistrée en XLS et en XLSX avec ce texte, et non comme le nombre 0. Ce travail a corrigé OS2PC : un <code>Break</code> ou un <code>Continue</code> placé dans un <code>Case</code> laissait le sélecteur du <code>Case</code> sur la pile (la boucle <code>For</code> qui l'entourait relisait sa borne au mauvais endroit). Le noyau honore la réserve de pile de l'en-tête PE quand un programme demande plus de 1 Mo (<code>{$M}</code> d'OS2PC ; Excelsior prend 2 Mo pour l'évaluation récursive des formules) et sert jusqu'à 2048 grands blocs de mémoire par processus (une ligne d'Excelsior en est un).

<h3>Outlink (OUTLINK.PAS) : courrier IMAP, POP3 et SMTP</h3>

<b>Outlink</b> est le client de messagerie d'OS/2-0, dans le dossier <b>Productivité</b> (bureau → Productivité → Outlink ; <code>OUTLINK [/ACCOUNTS:fichier]</code> à l'invite). C'est un portage de <code>OUTLOOK.PAS</code>, le clone d'Outlook du dépôt OFFICE-0, écrit pour MS-DOS : la version d'origine dessine avec l'unité Graph du BGI, lit la souris par l'interruption 33h et passe par un pilote de paquets pour le réseau. Sous OS/2-0, Outlink est une vraie fenêtre de Presentation Manager, avec la barre de titre et la barre de menus d'OS/2 (Fichier, Édition, Affichage, Outils, Message, ?, avec leurs lettres soulignées et leurs raccourcis), et ses communications passent par l'API réseau d'OS/2 : les sockets de <b>TCPIP32.DLL</b> (<code>gethostbyname</code>, <code>socket</code>, <code>connect</code>, <code>send</code>, <code>recv</code>, <code>soclose</code>) et le chiffrement de <b>TLS32.DLL</b> (TLS 1.3 et 1.2).

Outlink figure aussi dans le dossier <b>Outils réseau</b> (bureau → Outils réseau → Outlink), à côté du Client IRC et du Client Usenet : c'est le même programme, sous une seconde icône.

<img width="640" height="480" alt="OS/2-0 : Outlink, boîte de réception IMAP et prévisualisation d'un message" src="IMAGE/OUTLINK.png" />
<img width="640" height="480" alt="OS/2-0 : Outlink, nouveau message" src="IMAGE/OUTLINK_MESSAGE.png" />

<table>
	<tr><th>Partie</th><th>Description</th></tr>
	<tr><td>Fenêtre</td><td>Barre d'outils (Nouveau, Répondre, Répondre à tous, Transférer, Envoyer/Recevoir, Supprimer, Imprimer, Adresses), dossiers des comptes, liste des messages (priorité, pièce jointe, indicateur, De, Objet, Date JJ/MM/AA, Taille ; tri par colonne), volet de prévisualisation avec défilement, barre d'état. L'image est dessinée en mémoire et seules les zones changées sont recopiées (<code>GpiDrawBits</code>).</td></tr>
	<tr><td>Comptes</td><td>Outils → Comptes (fichier <code>OUTLINK.ACC</code> à côté du programme, ou <code>/ACCOUNTS:</code>) : réception IMAP ou POP3, envoi SMTP (AUTH PLAIN) ; pour chaque serveur, sans chiffrement, TLS implicite (993, 995, 465) ou STARTTLS (IMAP, SMTP) / STLS (POP3).</td></tr>
	<tr><td>Envoyer/Recevoir (F5)</td><td>Relève la boîte de réception du compte choisi (les 100 messages les plus récents) ; au démarrage, relève du compte par défaut. Une fenêtre d'attente montre l'avancement.</td></tr>
	<tr><td>Lecture</td><td>Clic ou flèches, Pg préc./Pg suiv., Début, Fin (la liste défile ; la version DOS ne montrait que les premiers messages). En-têtes MIME (<code>=?UTF-8?Q?…?=</code>, <code>=?ISO-8859-1?B?…?=</code>), corps <i>quoted-printable</i> ou base64, parties <code>multipart</code> (le texte est choisi, les pièces jointes signalées), HTML ramené à du texte (paragraphes, listes, entités <code>&amp;eacute;</code> et <code>&amp;#233;</code>, style et script omis) ; UTF-8, ISO-8859-1 et Windows-1252 convertis en page de codes 850 : les accents sont conservés (la version DOS les retirait). Messages complets gardés dans de grands tampons (la version DOS se limitait à des chaînes de 255 caractères).</td></tr>
	<tr><td>Écriture</td><td>Nouveau message (Ctrl+N), Répondre (Ctrl+R), Transférer (Ctrl+F) : A, Cc, Cci (plusieurs adresses séparées par des virgules), Objet, texte ; envoi en Windows-1252 8 bits, transparence des points (<i>dot-stuffing</i>). Fichier → Ouvrir (.eml) et Enregistrer sous.</td></tr>
</table>

Les raccourcis affichés dans les menus (F1, F5, Ctrl+lettre, Suppr) sont maintenant tous traités ; Échap ferme les menus et les boîtes mais ne quitte plus le programme (Fichier → Quitter ou Alt+F4). Limites : les pièces jointes ne sont pas envoyées, et comme pour le Navigateur Web et WGET, le certificat du serveur n'est pas vérifié. Il faut le composant <b>Réseau TCP/IP</b> de l'installation (TCPIP32.DLL, TLS32.DLL et un pilote de carte).

Le portage a mis au jour quelques défauts corrigés au passage : <b>OS2PC</b> comparait mal deux chaînes calculées (<code>Copy(S,1,6) = T + ' '</code> était toujours vrai : l'opérande de gauche est maintenant copié dans un tampon avant la comparaison), <code>Delete(S, I, N)</code> lisait au-delà de la fin de la chaîne quand <code>N</code> dépassait la longueur (le nombre est maintenant borné), <code>GetFAttr</code> et <code>SetFAttr</code> lisaient le nom à la mauvaise place dans la variable fichier et réutilisaient les mêmes étiquettes à chaque appel (deux <code>GetFAttr</code> dans un programme faisaient boucler le second), et les zéros de fin du segment de données n'étaient pas écrits dans le .EXE (les données initialisées sont placées avant les tableaux à zéro, que le chargeur du noyau remplit déjà de zéros ; OUTLINK.EXE fait ainsi 1 Mo). <b>PMGPI.DLL</b> convertissait la couleur de chaque point dans <code>GpiDrawBits</code> ; une copie simple (SRCCOPY, sans étirement, image de 1, 4 ou 8 bits par point) convertit maintenant la palette une seule fois, ce qui accélère tous les programmes qui dessinent dans une image en mémoire (Outlink, Notator, les jeux).

<h3>Multimédia : Audio numérique (DIGAUDIO.PAS), MDM.DLL et pilotes des cartes son</h3>

Le dossier <b>Multimédia</b> du bureau contient <b>Audio numérique</b>, l'application « Digital Audio » de MMPM/2 (le multimédia d'OS/2 Warp), et les sons du système ; un fichier <code>.WAV</code> ouvert depuis un dossier du bureau s'ouvre aussi dans Audio numérique. Tout est écrit en Pascal et compilé par OS2PC, avec trois nouveaux pilotes pour les cartes son les plus répandues.

<img width="640" height="480" alt="OS/2-0 : Audio numérique (lecture de DEMARRE.WAV) ouvert depuis le dossier Multimédia" src="IMAGE/AUDIONUM.png" />

<table>
	<tr><th>Élément</th><th>Rôle</th></tr>
	<tr><td><b>Audio numérique</b> (DIGAUDIO.PAS → DIGAUDIO.EXE)</td><td>Fenêtre de Warp : informations d'édition (partie affichée, sélection avec champs à flèches), boutons début, arrêt, pause, lecture, fin, enregistrement, position du média (position, longueur, temps d'enregistrement disponible), bouton du volume, forme d'onde (clic : position ; glisser ou Maj+clic : sélection ; curseur de lecture ; barre de défilement). Menus Fichier (nouveau, ouvrir, enregistrer, enregistrer sous : boîte avec unités, répertoires et fichiers WAV), Édition (annuler, couper, copier, coller, supprimer, tout sélectionner), Affichage (zoom), Options (effets sur la sélection ou tout le son : inverser, amplifier, atténuer, fondus entrant et sortant, écho, silence), Contrôle, Type (11 025, 22 050, 44 100 Hz ; 8 ou 16 bits ; mono ou stéréo : le son est converti), Aide. Clavier : Espace lecture/arrêt, Début, Fin, flèches (Maj : sélection), Suppr, Ctrl+X, C, V, Z, R. L'enregistrement remplace la sélection ou s'insère à la position. Fichiers WAV PCM 8 ou 16 bits, mono ou stéréo, jusqu'à 3 Mo de son.</td></tr>
	<tr><td><b>MDM.DLL</b> (DLL/MDM.PAS)</td><td>Le « Media Device Manager » de MMPM/2 : choix du pilote (variable <code>AUDIODRIVER</code> de CONFIG.SYS : SBAUDIO, ICHAUDIO, ESAUDIO ou NONE ; sans elle, détection), fil de flux qui remplit le tampon circulaire de la carte en convertissant le son au format de la carte (8/16 bits, mono/stéréo, changement de fréquence) avec le volume ; interface de chaînes MCI <code>mciSendString</code> pour l'appareil <code>waveaudio</code> (open, play, record, stop, pause, resume, seek, status, set, save, close, info, capability, sysinfo ; positions en millisecondes, échantillons ou octets ; <code>notify</code> poste MM_MCINOTIFY) et <code>mciGetErrorString</code> ; points d'entrée internes MDMPLAY, MDMRECORD, MDMSTOP, MDMPAUSE, MDMPOSITION, MDMSTATE, MDMVOLUME, MDMAUDIOINFO, MDMCARDFORMAT, et MDMSTREAM, MDMFEED pour jouer en flux un son produit au fur et à mesure (Lecteur MP3).</td></tr>
	<tr><td><b>SBAUDIO.DLL</b> (DLL/SBAUDIO.PAS)</td><td>Creative Sound Blaster 1.x, 2.0, Pro, 16 (et AWE32/64, compatibles) : DSP aux ports 220h à 280h (ou variable <code>BLASTER</code>), version du DSP, DMA ISA 8 bits et 16 bits du 8237 en mode auto-initialisé, mélangeur ; SB16 : 8/16 bits, mono/stéréo, 5 000 à 44 100 Hz.</td></tr>
	<tr><td><b>ICHAUDIO.DLL</b> (DLL/ICHAUDIO.PAS)</td><td>AC'97 des jeux de composants Intel (ICH à ICH7, 440MX) et compatibles (nVidia nForce, AMD-8111) : recherche sur le bus PCI, remise à zéro du lien AC'97, codec (volumes, fréquence variable VRA), bus maître avec une liste de 32 descripteurs parcourue en boucle ; lecture et enregistrement.</td></tr>
	<tr><td><b>ESAUDIO.DLL</b> (DLL/ESAUDIO.PAS)</td><td>Ensoniq AudioPCI ES1370 (Sound Blaster PCI 64) : bus maître PCI, canaux DAC2 (lecture) et ADC (enregistrement) en boucle, diviseur de fréquence, codec AK4531 ; lecture et enregistrement.</td></tr>
</table>

Un pilote de carte son est une DLL à un seul point d'entrée, <code>AUDIOSTRATEGY</code> (ordinal 1), qui reçoit un paquet de requête comme un pilote de périphérique d'OS/2 : détecter, ouvrir (format demandé → format de la carte, tampon circulaire de 64 Ko pris dans le tas du noyau, en mémoire basse : convient au DMA ISA et au bus maître PCI), démarrer, position, arrêter, volume, fermer. La position est lue dans la carte (compteur du 8237, CIV/PICB de l'AC'97, compteur de trame de l'ES1370) : les pilotes n'ont pas besoin des interruptions. Un programme de Presentation Manager n'étant pas préempté, MDM.DLL alimente aussi le tampon quand le programme demande la position du flux.

<img width="640" height="480" alt="OS/2-0 : le dossier Multimédia du bureau (Audio numérique, Lecteur MP3, Notator for OS2-Zero, sons)" src="IMAGE/MULTIMEDIA.png" />

Le noyau donne maintenant aux processus de grands blocs de mémoire (KrnTaskCtl 15 à 17 : mémoire physique au-delà de 16 Mo, vue à la même adresse, rendue à la fin du processus) : DOSCALLS.DLL les utilise pour DosAllocMem à partir de 64 Ko, au lieu du petit tas du noyau. Le programme <b>DLL/TESTMDM.PAS</b> vérifie MDM.DLL et le pilote (41 vérifications : lecture à 11 025, 22 050 et 44 100 Hz en 8 et 16 bits, mono et stéréo, pause, reprise, arrêt, chaînes MCI, enregistrement, sauvegarde et relecture d'un WAV) ; avec QEMU, <code>-audiodev wav</code> recueille le son produit :

<pre>qemu-system-i386 -m 64 -cdrom IMAGE/OS2CD.ISO -boot d -audiodev wav,id=son,path=sortie.wav -device sb16,audiodev=son
qemu-system-i386 -m 64 -cdrom IMAGE/OS2CD.ISO -boot d -audiodev pa,id=son -device AC97,audiodev=son
qemu-system-i386 -m 64 -cdrom IMAGE/OS2CD.ISO -boot d -audiodev pa,id=son -device ES1370,audiodev=son</pre>

Les sons <b>DEMARRE.WAV</b> (carillon, 22 050 Hz, 16 bits, mono) et <b>CLOCHE.WAV</b> (11 025 Hz, 8 bits, stéréo) de <b>IMAGE/SONS</b> sont des sons originaux synthétisés. Écrire ces programmes a fait apparaître d'autres pièges d'OS2PC : <code>Detect</code> (constante de l'unité Graph) et <code>Mem</code> (tableau de Turbo Pascal) sont des noms réservés qui ne peuvent pas nommer une fonction ou une variable.

<h3>Carte son : détection, Gestionnaire de périphériques et installation</h3>

Sous VirtualBox (Sound Blaster 16 configurée), le Gestionnaire de périphériques ne montrait aucune carte son, l'installation ne proposait pas de choisir la Sound Blaster et le son pouvait manquer sans explication. Quatre causes ont été corrigées :

<ul>
	<li><b>DEVMGR.EXE</b> appelait <code>MDMAUDIOINFO</code> de MDM.DLL (chargée par DosLoadModule) en empilant les deux paramètres dans le mauvais ordre : les exportations d'une DLL d'OS2PC suivent la convention _System (premier paramètre au sommet de la pile, pile nettoyée par l'appelant). MDM.DLL écrivait donc le nom de la carte dans un tampon de longueur nulle, et la catégorie Multimédia restait vide même quand la carte jouait. La carte détectée s'affiche maintenant (« Carte son Sound Blaster », SBAUDIO.DLL) ; sans carte, une ligne rouge « Carte son : aucune detectee » donne les ressources attendues (ISA 220h, IRQ 5, DMA 1/5, ou PCI AC'97 et AudioPCI) et la raison donnée par chaque pilote. Le menu <b>Périphériques → Rechercher une carte son</b> relance la détection sans redémarrer.</li>
	<li><b>MDM.DLL</b> ne cherchait la carte qu'une fois : un échec restait définitif jusqu'au redémarrage. Elle note maintenant la raison de chaque pilote essayé (DLL non chargée, point d'entrée absent, carte absente, message du pilote), réessaie seule toutes les 10 s (six fois au plus) tant qu'aucune carte n'est trouvée, et retombe sur les autres pilotes si celui de <code>AUDIODRIVER</code> échoue. Nouveau point d'entrée <code>MDMDETECT</code> (ordinal 111) : relance la détection et rend le même texte que <code>MDMAUDIOINFO</code>, avec la raison quand il n'y a pas de carte.</li>
	<li><b>SBAUDIO.DLL</b> remet le DSP à zéro de façon plus tolérante : trois essais, attente de l'octet AAh pendant 20 000 lectures puis jusqu'à 60 ms (DosSleep), octets parasites ignorés ; un port qui lit FFh est abandonné tout de suite (aucune carte). En cas d'échec, la raison est précise : DSP muet (avec les octets lus aux ports 22Eh et 22Ah), tas du noyau plein pour le tampon DMA de 128 Ko, tampon au-delà de 16 Mo.</li>
	<li><b>INSTALL.EXE</b> : la page Configuration du système proposait seulement « Aucun » ou « Sound Blaster » pour le Multimédia, et le choix n'était pas écrit dans CONFIG.SYS (seules les lignes <code>REM</code> l'étaient). Le choix est maintenant : Détection automatique (par défaut), Sound Blaster 16, Intel AC'97 (ICH), Ensoniq AudioPCI ou Aucun ; il écrit <code>SET AUDIODRIVER=SBAUDIO</code> et <code>SET BLASTER=A220 I5 D1 H5 T6</code> (Sound Blaster), <code>SET AUDIODRIVER=ICHAUDIO</code>, <code>ESAUDIO</code> ou <code>NONE</code>. Sur un système déjà installé, il suffit d'ajouter ces deux lignes à <code>C:\CONFIG.SYS</code> (ou de retirer le <code>REM</code>).</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : le Gestionnaire de périphériques montre la carte Sound Blaster 16 et son pilote SBAUDIO.DLL" src="IMAGE/DEVMGR_SB16.png" />

<img width="640" height="480" alt="OS2-Zero : sans carte son, le Gestionnaire de périphériques donne la raison de chaque pilote" src="IMAGE/DEVMGR_SANS_SON.png" />

<img width="640" height="480" alt="OS2-Zero : Périphériques, Rechercher une carte son" src="IMAGE/DEVMGR_RECHERCHE_SON.png" />

<h3>Lecteur MP3 (MP3PLAY.PAS)</h3>

Le <b>Lecteur MP3</b> du dossier <b>Multimédia</b> joue les fichiers MP3 (MPEG-1, 2 et 2.5 Layer III, débit fixe ou variable, mono ou stéréo, 8 000 à 48 000 Hz) dans l'apparence des appareils multimédias de Warp, avec les menus déroulants habituels : afficheur noir (temps en chiffres à sept segments, titre défilant, débit, fréquence, stéréo, numéro du morceau, analyseur de spectre, voyants ÉGAL, ALÉA, RÉP), barre de position, boutons début, recul, lecture, pause, arrêt, avance, fin et éjection (ouvrir), volume, balance, aléatoire et répéter, et un carnet à deux onglets : <b>Liste de lecture</b> et <b>Égaliseur</b>. Tout est dans un seul fichier source, <b>MP3PLAY.PAS</b>, compilé par OS2PC : le décodeur vient de <code>PLAYMP3.PAS</code> (dépôt MP3-Player-0 : décodeur procédural sans bibliothèque externe ; tables Huffman et fenêtre de synthèse de PDMP3, domaine public ; tables de bandes et facteurs LSF de minimp3, CC0), accéléré pour le temps réel (table |x|^(4/3), synthèse polyphase et IMDCT par symétrie, anneau de synthèse, sous-bandes nulles sautées). Le son passe par MDM.DLL et le pilote de la carte son.

<img width="640" height="480" alt="Lecteur MP3 : lecture d'AURORE.MP3, liste de lecture et analyseur de spectre" src="IMAGE/MP3PLAY.png" />

<table>
	<tr><th>Fonction</th><th>Détails</th></tr>
	<tr><td>Liste de lecture</td><td>Ajouter des fichiers ou un dossier entier, retirer, effacer, monter, descendre, trier (titre ou nom de fichier), mélanger ; double clic ou Entrée : jouer ; durée de chaque morceau (en-tête Xing/Info ou débit) et durée totale. Titre et artiste des étiquettes ID3 v1 et v2.2 à v2.4 (Latin-1, UTF-16, UTF-8). Listes M3U (ouvrir, enregistrer). La liste n'a pas de taille maximale. Elle est gardée d'une fois à l'autre (MP3PLAY.M3U dans le dossier du programme) avec le volume, la balance, l'égaliseur et les options (MP3PLAY.INI) ; au premier lancement, elle contient les MP3 du dossier du programme.</td></tr>
	<tr><td>Égaliseur</td><td>10 bandes (60 Hz à 16 kHz) et préamplification, de −12 à +12 dB, et 12 préréglages (Normal, Classique, Club, Danse, Basses, Aigus, Basses et aigus, Rock, Pop, Jazz, Voix, Salle de concert). Il agit sur les 576 raies de fréquence de chaque granule avant la synthèse ; le spectre affiché est celui du son en train d'être joué.</td></tr>
	<tr><td>Menus</td><td>Fichier (ouvrir, ajouter des fichiers ou un dossier, ouvrir et enregistrer une liste M3U, informations sur le morceau, quitter), Lecture (lecture/pause, arrêt, précédent, suivant, reculer et avancer de 5 s, aléatoire, répéter la liste ou le morceau), Liste (jouer la sélection, retirer, effacer, monter, descendre, trier, mélanger), Égaliseur (actif, préréglages), Affichage (onglet, temps écoulé ou restant, spectre), Aide.</td></tr>
	<tr><td>Clavier</td><td>Espace lecture/pause, S arrêt, ← et → (5 s), Pg préc. et Pg suiv. (morceau), + et − (volume), ↑ et ↓ (sélection), Entrée (jouer la sélection), Suppr (retirer), Ctrl+O (ouvrir), Ctrl+A (ajouter), F1 (aide).</td></tr>
	<tr><td>Ligne de commande</td><td><code>MP3PLAY [fichier.MP3 ... | liste.M3U] [/NOSAVE]</code> : les morceaux donnés sont joués tout de suite ; sans paramètre, la liste de la dernière fois. Un <code>.MP3</code> ou un <code>.M3U</code> ouvert depuis un dossier du bureau s'ouvre dans le Lecteur MP3.</td></tr>
</table>

<img width="640" height="480" alt="Lecteur MP3 : page Égaliseur (préréglage Rock)" src="IMAGE/MP3PLAYEQ.png" />

Un fil d'exécution décode le MP3 en avance dans un anneau de 3 secondes que MDM.DLL joue en flux : <code>MDMSTREAM</code> (ordinal 109) donne l'anneau et le format, <code>MDMFEED</code> (ordinal 110) annonce le nombre d'octets écrits et rend la position jouée ; si le décodeur prend du retard, MDM joue du silence sans avancer. Un programme de Presentation Manager n'étant pas préempté, le fil du décodeur cède le processeur après chaque trame par <code>DosSleep(0)</code>, qui passe maintenant la main aux autres fils (KDelay(0) du noyau) : la fenêtre reste active pendant la lecture. Le morceau d'exemple <b>AURORE.MP3</b> de <b>IMAGE/MUSIQUE</b> (« Aurore sur Warp », 28 s, 128 kbit/s) est une composition originale synthétisée.

<h3>OpenGL (OPENGL.DLL) et Essai OpenGL (APPS/GLTEST.PAS)</h3>

OS/2-0 a maintenant <b>OpenGL 1.1</b> : <b>OPENGL.DLL</b> (DLL/OPENGL.PAS) est un rendu logiciel porté de l'OPENGL32.DLL de <a href="https://github.com/gladir/Pasdows95">Pasdows 95</a> (moteur de rastérisation et couche GL de son noyau VMM32), avec l'interface de Presentation Manager de l'OpenGL d'OS/2 Warp (<b>PGL</b>) à la place de WGL : <code>pglChooseConfig</code> (attributs PGL_RGBA, PGL_DOUBLEBUFFER, PGL_DEPTH_SIZE…), <code>pglQueryConfigs</code>, <code>pglCreateContext</code>, <code>pglMakeCurrent(hab, hgc, hwnd)</code>, <code>pglSwapBuffers(hab, hwnd)</code> (tampon arrière recopié dans la zone client par <code>GpiDrawBits</code> en 24 bits), <code>pglDestroyContext</code>, <code>pglGetCurrentContext</code>, <code>pglQueryVersion</code>… : 389 fonctions exportées (371 <code>gl*</code>, 18 <code>pgl*</code>).

<ul>
	<li>Sommets par glBegin/glEnd et tableaux de sommets (glDrawArrays, glDrawElements, glInterleavedArrays), piles de matrices, 8 lumières et matériaux, brouillard, découpage, textures 2D corrigées en perspective (deux unités), tampon Z de 24 bits, test et mélange alpha, glScissor, glPushAttrib, glGet*, glReadPixels et glDrawPixels.</li>
	<li>Les tampons suivent la taille de la fenêtre (agrandir la fenêtre les recrée).</li>
	<li>Comme dans Pasdows, les listes d'affichage, l'accumulation, le stencil, les évaluateurs, le mode sélection et <code>pglUseFont</code> sont acceptés sans effet ; seul le mode RVB existe (pas d'index de couleur).</li>
	<li>Les paramètres flottants suivent la convention de Pasdows : un <code>float</code> est passé par ses 32 bits IEEE (LongInt), un <code>double</code> en deux LongInt (bas, haut).</li>
	<li>PMGPI.DLL a un chemin rapide pour <code>GpiDrawBits</code> d'une image de 24 bits par pel (sans étirement) : la recopie de chaque image est environ trois fois plus rapide.</li>
</ul>

L'objet <b>Essai OpenGL</b> du dossier <b>Multimédia</b> (GLTEST.EXE, l'exemple de Pasdows réécrit pour Presentation Manager) dessine un cube texturé et éclairé (glBegin/glEnd), une pyramide en tableaux de sommets (glDrawElements), un sol dans le brouillard et un carré translucide (mélange alpha), en double tampon ; Échap ou la fermeture de la fenêtre pour quitter. Il écrit dans le journal le nom du rendu et, après 30 images, l'erreur GL (0).

<img width="640" height="480" alt="OS/2-0 : Essai OpenGL (cube texturé et éclairé, pyramide, sol dans le brouillard, carré translucide)" src="IMAGE/OPENGL_GLTEST.png" />

<h3>Notator for OS2-Zero (NOTATOR.PAS)</h3>

<b>Notator for OS2-Zero</b> est le portage pour Presentation Manager de <code>NOTATOR.PAS</code> du dépôt OFFICE-0, un clone du séquenceur MIDI et éditeur de partition <i>Notator SL</i> (Turbo Pascal 7 et Free Pascal : BGI en 640 × 480, souris de l'interruption 33h, haut-parleur, MPU-401 ou synthétiseur de Windows). On le lance par l'objet <b>Notator for OS2-Zero</b> du dossier <b>Multimédia</b>, ou à l'invite : <code>NOTATOR [fichier.SON | fichier.MID] [/PLAY]</code> ; il s'ouvre (seul ou avec un morceau) sur l'édition de partition (F1 : page d'arrangement). Les exemples d'OFFICE-0 (<code>SAMPLES/NOTATOR</code>) sont fournis dans <b>IMAGE/NOTATOR</b> et copiés à la racine du CD-ROM et du disque : <code>BLUES_C</code>, <code>CANON_RE</code>, <code>FREREJAC</code> (<code>FRERE_JACQUES</code>, nom 8.3), <code>GROOVES</code>, <code>ODE_JOIE</code> et <code>TWINKLE</code>, chacun en <code>.SON</code> et en <code>.MID</code>, avec <code>NOTATOR.TXT</code>.

<img width="640" height="480" alt="Notator for OS2-Zero : page d'arrangement de BLUES_C.SON pendant la lecture" src="IMAGE/NOTATOR.png" />

Toutes les fonctions de la version DOS sont conservées : page d'arrangement (4 chaînes de 99 patterns de 16 pistes, paramètres de piste, boutons DROP, PUNCH, SOLO, MUTE, CYCLE…), partition (clés, armures, ligatures, triolets, silences, paroles, palette de 14 symboles, hyper-éditeur de vélocité ou de contrôleurs), matrice (piano roll), liste d'événements avec filtres, quantification et groove adaptatif, transposition, vélocité, longueurs, copie de pistes, de patterns et de mesures, insertion et suppression de mesures, annulation, presse-papiers, enregistrement au clavier d'ordinateur (Z..M et Q..P), métronome, décompte, boucle entre locators, punch, morceau de démonstration, fichiers <code>.SON</code> et MIDI standard (lecture et écriture), impression de la partition et copie d'écran PBM, options dans <code>NOTATOR.OPT</code>, trois langues (<code>LANGUAGE=EN</code>, FR ou GR).

<img width="640" height="480" alt="Notator for OS2-Zero : partition d'ODE_JOIE.SON avec les paroles (F2)" src="IMAGE/NOTATOR_PARTITION.png" />

<table>
	<tr><th>Version DOS</th><th>Notator for OS2-Zero</th></tr>
	<tr><td>Écran BGI de 640 × 480 en 16 couleurs</td><td>Image de 640 × 480 en mémoire (un octet par point, couleurs du BGI) montrée dans la zone client par <code>GpiDrawBits</code>, seulement pour les zones modifiées ; les routines de Graph utilisées (Line, Rectangle, Bar, FillPoly, Ellipse, FillEllipse, Arc, PutPixel, GetPixel, OutTextXY avec la police 8 × 8, styles de trait et de remplissage, SetWriteMode) sont écrites dans le programme.</td></tr>
	<tr><td>Barre de menus et barre de titre GEM dessinées (lignes 0 à 33)</td><td>Barre de titre (nom du morceau, <code>*</code> s'il est modifié) et barre de menus de PM construites à partir des tables de menus d'origine (mêmes commandes, raccourcis affichés, coches et éléments grisés mis à jour par WM_INITMENU) ; F12 ouvre la barre de menus, F10 reste la touche de NOTATOR (valeur de note) ; la fermeture de la fenêtre passe par Quitter.</td></tr>
	<tr><td>Boîtes de dialogue noir et blanc</td><td>Style d'OS/2 : fond gris, barre de titre bleue avec menu système, boutons et champs en relief ; les confirmations sont des <code>WinMessageBox</code>. L'aide (F11) n'est plus tronquée à 255 caractères.</td></tr>
	<tr><td>KeyPressed, ReadKey, souris de l'Int 33h</td><td>File d'événements remplie par la procédure de fenêtre (WM_CHAR traduit en codes du BIOS, boutons et déplacements de la souris, commandes des menus) ; quand rien n'attend, le moteur avance (lecture, enregistrement, métronome) et le programme rend la main quelques millisecondes.</td></tr>
	<tr><td>Haut-parleur, MPU-401, synthétiseur waveOut de Windows</td><td>Le synthétiseur logiciel (ondes, enveloppes, sons de batterie) est joué par <b>MDM.DLL</b> sur la carte son (Sound Blaster 16, AC'97, ES1370) : un flux de 20 s (44 100 Hz, 16 bits, stéréo) rempli juste devant la position de lecture ; menu MIDI → Sortie MIDI : carte son, MPU-401 (réservé à la version DOS) ou aucune.</td></tr>
	<tr><td>Fichiers <code>.SON</code> écrits avec BlockWrite des enregistrements</td><td>Même disposition, octet par octet (OS2PC range les <code>String[n]</code> sur 256 octets) : un morceau enregistré par OS/2-0 est identique à celui de la version DOS.</td></tr>
	<tr><td>Cellule FREE : MemAvail</td><td>Mémoire libre du système en Ko (DosQuerySysInfo).</td></tr>
</table>

<img width="640" height="480" alt="Notator for OS2-Zero : vue Matrice (F3) et menu Fonctions de la barre de menus de PM" src="IMAGE/NOTATOR_MENU.png" />

Le portage a aussi fait apparaître deux pièges d'OS2PC : une variable locale qui porte le nom d'une procédure (<code>Info</code>) donne, avec <code>@</code>, l'adresse de la procédure (MDM.DLL écrivait alors le nom de la carte son par-dessus son code) ; et les fonctions locales qui lisent les variables de la procédure englobante (<code>SlotOf</code> de LoadMidi, <code>Sc</code> de CmdResolution, <code>Fl</code> de LoadOptions) sont sorties au niveau du programme.

Les fichiers <code>.SON</code> et <code>.MID</code> s'ouvrent dans Notator depuis l'Explorateur OS2-Zero et depuis les dossiers du bureau (icône de Notator). Sous VirtualBox, Notator pouvait s'arrêter (SYS3175) pendant la lecture : <b>MDM.DLL</b> alimentait le flux depuis deux fils à la fois, son propre fil et celui du programme qui demande la position (<code>MdmPosition</code>), sans exclusion ; deux remplissages simultanés de l'anneau de la carte pouvaient écrire au-delà de sa fin. Un verrou (<code>XCHG</code> atomique) les sépare maintenant. L'assembleur intégré d'OS2PC ne codait <code>XCHG</code> qu'entre deux registres et omettait sans message <code>XCHG reg,[mem]</code> : il produit maintenant l'instruction (87h /r) dans les deux sens. Notator s'ouvre maintenant sur l'édition de partition ; pendant la lecture dans cette vue, les cases de position (en haut) et la tête de lecture étaient recopiées à l'écran en un seul rectangle, presque tout l'écran à chaque double croche, et le son se hachait : elles sont envoyées séparément, le synthétiseur est aussi alimenté pendant les longs dessins, et il calcule 200 ms d'avance au lieu de 50.

<h3>VirtualBox : Additions d'OS/2-0, réseau TCP/IP et Gestionnaire de périphériques</h3>

OS/2-0 reconnaît maintenant le matériel des machines virtuelles de <b>VirtualBox</b> et en a les pilotes, comme les « Additions invitées » :

<table>
	<tr><th>Élément</th><th>Rôle</th></tr>
	<tr><td><b>VBOXGST.DLL</b> (DLL/VBOXGST.PAS)</td><td>Pilote du « VirtualBox Guest Service » (VMMDev, PCI 80EE:CAFE) : il se présente à l'hôte (ReportGuestInfo, ReportGuestInfo2 avec la version de l'hôte, ReportGuestStatus), annonce qu'il sait changer la taille de l'écran (SetGuestCapabilities : graphisme) et la souris absolue, cache le pointeur de l'hôte au-dessus de la machine (un seul pointeur : celui d'OS/2-0) et lit les demandes de l'hôte (AcknowledgeEvents, GetDisplayChangeRequest2), sans interruption.</td></tr>
	<tr><td>Souris intégrée</td><td>MOUCALLS.DLL lit la position absolue (GetMouseStatus) à chaque paquet de la souris PS/2 que VirtualBox envoie : le pointeur d'OS/2-0 suit exactement celui de l'hôte, sans capture de la souris ni pointeur en double ; si l'hôte ne veut plus de souris absolue (souris capturée), les déplacements relatifs reprennent.</td></tr>
	<tr><td>Taille de l'écran</td><td>VIOCALLS.DLL sait programmer l'adaptateur graphique de VirtualBox (VBoxVGA, VMSVGA) par l'interface VBE DISPI (ports 1CEh/1CFh) à <b>n'importe quelle</b> résolution (mémoire linéaire des modes VESA, taille de la mémoire vidéo vérifiée) ; PMWIN.DLL lit toutes les 300 ms les demandes de l'hôte (fenêtre de la machine redimensionnée, « Ajuster automatiquement la taille de l'écran », menu Écran virtuel → Redimensionner) et passe l'écran à cette taille (WINSETSCREENMODE) ; le bureau (WM_SYSVALUECHANGED) et le LaunchPad se réorganisent. La même interface DISPI existe dans QEMU et Bochs (<code>SET PMRESOLUTION=</code> accepte alors toute taille).</td></tr>
	<tr><td><b>E1000.DLL</b> (DLL/E1000.PAS)</td><td>Intel PRO/1000 : 82540EM (« Intel PRO/1000 MT Desktop », la carte par défaut de VirtualBox ; QEMU <code>e1000</code>), 82543GC, 82545EM, 82544, 82574L : registres en mémoire, anneaux de descripteurs (bus maître), adresse MAC de l'EEPROM.</td></tr>
	<tr><td><b>PCNET.DLL</b> (DLL/PCNET.PAS)</td><td>AMD PCnet-PCI II (Am79C970A) et PCnet-FAST III (Am79C973), les autres cartes de VirtualBox (QEMU <code>pcnet</code>) : mode 32 bits, structures de style 2, bloc d'initialisation, anneaux de descripteurs.</td></tr>
	<tr><td><b>ENA.DLL</b> (DLL/ENA.PAS)</td><td>Amazon <b>Elastic Network Adapter</b>, la carte des instances <b>Nitro</b> d'AWS EC2 (t3, t3a, m5, c5… ; PCI 1D0F:EC20, EC21, 0EC2, 1EC2) : registres lus par la carte elle-même quand la révision PCI l'exige (« readless » : MMIO_REG_READ, réponse en mémoire), remise à zéro (DEV_CTL/DEV_STS), file d'administration AQ/ACQ de 64 octets par entrée avec bits de phase, événements AENQ (changement de lien, maintien en vie), GET_FEATURE attributs (adresse MAC, MTU maximal), SET_FEATURE (événements, MTU 1500), CREATE_CQ puis CREATE_SQ pour l'émission et la réception en mémoire de l'ordinateur (sans LLQ, repli prévu par la carte), files de complétion par interrogation (mode interruption demandé, jamais démasqué, si la carte l'exige), un descripteur par trame, tampons de réception de 2 Ko rendus aussitôt, trame sur plusieurs tampons jetée.</td></tr>
	<tr><td><b>XENNET.DLL</b> (DLL/XENNET.PAS)</td><td>Carte paravirtuelle de <b>Xen</b> (« netfront ») des invites HVM (AWS EC2 t2, m4…) : le noyau détecte Xen (CPUID « XenVMMXenVMM ») et installe la page d'hypercalls par le MSR annoncé (<code>KrnVirt</code> 20 ; les hypercalls passent par <code>KrnVirt</code> 21, en anneau 0) ; paramètres HVM (page et canal du xenstore), table d'autorisations v1 placée par <code>XENMEM_add_to_physmap</code> dans l'espace de la carte PCI de la plate-forme Xen (5853:0001), xenstore (READ, WRITE, DIRECTORY sur l'anneau de 1 Ko), canal d'événements vers le dorsal (<code>EVTCHNOP_alloc_unbound</code>, <code>EVTCHNOP_send</code>), anneaux d'émission et de réception de 256 entrées, clés <code>tx-ring-ref</code>, <code>rx-ring-ref</code>, <code>event-channel</code>, <code>request-rx-copy=1</code>, état Connected ; réception par copie dans 32 pages autorisées au dorsal, émission depuis 16 pages en lecture seule.</td></tr>
	<tr><td><b>GAMEPAD.DLL</b> (DLL/GAMEPAD.PAS)</td><td>Manettes de jeu <b>USB</b> : première pile USB d'OS2-Zero, scrutée (sans IRQ), sur les contrôleurs UHCI, OHCI, EHCI (et ses compagnons) et xHCI, ports racine ; protocoles GIP (Xbox One et Series, ASUS ROG Raikiri Pro), XInput (Xbox 360) et HID. Voir « Manettes de jeu USB ».</td></tr>
	<tr><td><b>CAMERA.DLL</b> (DLL/CAMERA.PAS)</td><td>Caméras <b>USB</b> de la classe vidéo (<b>UVC</b> 1.0, 1.1 et 1.5) : descripteurs, formats MJPEG, YUY2 et NV12, négociation du flux (PROBE / COMMIT), réglage de bande passante, images réassemblées, commandes de l'image. Ne touche pas au matériel : s'appuie sur la couche USB générique de GAMEPAD.DLL (<code>UsbCtl</code>, flux isochrones et en bloc sur EHCI et xHCI). Voir « Caméras USB ».</td></tr>
	<tr><td><b>GAMERS.DLL</b> (DLL/GAMERS.PAS)</td><td>Statistiques de jeu du joueur courant, <b>résidente</b> : lancements, parties jouées, gagnées et perdues, meilleur et dernier pointage, temps de jeu, trophées d'or, d'argent et de bronze avec le jeu où ils ont été gagnés ; plusieurs joueurs ; fichier C:\GAMERS.DAT (D:\ sur le CD en direct) ; exportation et importation en texte. Chargée par les jeux, par le bureau à l'ouverture du dossier Jeux et par Statistiques de jeu. Voir « Globule blanc, GAMERS.DLL et Statistiques de jeu ».</td></tr>
	<tr><td><b>GAMENET.DLL</b> (DLL/GAMENET.PAS)</td><td>API cliente du <b>Serveur de jeux</b> (GAMESRV, protocole GNP/1) : boîte « Jouer en ligne » (GnLobby), connexion (GnOpen), salons (GnQuick, GnCreate, GnJoin, GnGo), paquets de jeu (GnSend, GnNext), messages (GnChat), résultats (GnResult), classement (GnTop), envoi des statistiques et trophées de GAMERS.DLL (GnSyncStats). Chargée par DosLoadModule par les jeux qui se jouent en ligne (Blox). Voir « Outils réseau : Serveur de jeux ».</td></tr>
	<tr><td><b>TLS32.DLL</b> (DLL/TLS32.PAS)</td><td>Connexions chiffrées <b>TLS 1.3</b> (TLS_AES_128_GCM_SHA256) et <b>TLS 1.2</b> (ECDHE-RSA et ECDHE-ECDSA-AES128-GCM-SHA256) sur une socket de TCPIP32.DLL, échange de clés <b>X25519</b> ; SHA-256, HMAC, HKDF, PRF, AES-128, GCM et X25519 écrits en Pascal. Points d'entrée <code>TLSOPEN</code>, <code>TLSSEND</code>, <code>TLSRECV</code>, <code>TLSCLOSE</code>, <code>TLSERROR</code>, <code>TLSINFO</code> ; utilisée par le Navigateur Web et WGET pour <code>https://</code>. Les certificats du serveur ne sont pas vérifiés (pas de magasin d'autorités) : la connexion est chiffrée, pas authentifiée.</td></tr>
	<tr><td><b>TCPIP32.DLL</b> (DLL/TCPIP32.PAS)</td><td>Pile TCP/IP : ARP, IPv4, ICMP (réponse aux échos, sockets bruts), UDP, DHCP (au premier usage ; sinon <code>SET IP_ADDRESS=</code>, <code>IP_NETMASK</code>, <code>IP_GATEWAY</code>, <code>IP_DNS</code>), DNS, TCP client (ouverture en trois temps, MSS, accusés de réception et réémission, fenêtre, FIN, RST) ; interface des sockets d'OS/2 : <code>sock_init</code>, <code>socket</code>, <code>bind</code>, <code>connect</code>, <code>send</code>, <code>recv</code>, <code>sendto</code>, <code>recvfrom</code>, <code>soclose</code>, <code>shutdown</code>, <code>sock_errno</code>, <code>gethostbyname</code>, <code>gethostid</code>, <code>inet_addr</code>. Pilote : <code>SET NETDRIVER=E1000</code>, <code>PCNET</code> ou <code>NONE</code>, sinon détection.</td></tr>
	<tr><td>Commandes</td><td><b>IFCONFIG</b> (interface lan0 : carte, MAC, adresse, masque, passerelle, DNS, DHCP et bail ; <code>/RENEW</code>), <b>PING</b> hôte [nombre], <b>HOST</b> nom (DNS), <b>WGET</b> http[s]://hôte[:port]/chemin [fichier] (HTTP/1.0 ; https:// par TLS32.DLL), <b>NET USE</b> (lecteurs réseau Windows et Samba par SMB.IFS, voir <i>Lecteurs réseau</i>), <b>IPCONFIG</b> [/ALL] [/RENEW] et <b>CURL</b> [options] url, portées de Pasdows 95 (voir ci-dessous).</td></tr>
	<tr><td><b>Gestionnaire de périphériques</b> (DEVMGR.PAS)</td><td>Système OS2-Zero → Configuration du système : le matériel par catégorie (affichage, réseau, multimédia, stockage, entrée, ports, système, ponts, USB) lu sur le bus PCI, dans la zone du BIOS et auprès du noyau, avec ses ressources, son pilote d'OS/2-0 et son état (en rouge : aucun pilote). Sous VirtualBox : VirtualBox Guest Service (VBOXGST.DLL), adaptateur graphique VirtualBox (DISPI), souris VirtualBox intégrée, carte réseau (E1000.DLL ou PCNET.DLL, avec son adresse MAC). Sur AWS EC2 : Amazon ENA (ENA.DLL), carte de la plate-forme Xen (XENNET.DLL), contrôleur NVMe d'EBS (lu par l'INT 13h du BIOS).</td></tr>
	<tr><td>Carte son dans le Gestionnaire</td><td>Catégorie Multimédia : la carte trouvée par MDM.DLL (Sound Blaster, AC'97, AudioPCI) et son pilote, ou « Carte son : aucune detectee » en rouge avec la raison de chaque pilote ; menu Périphériques → Rechercher une carte son (point d'entrée <code>MDMDETECT</code> de MDM.DLL).</td></tr>
</table>

<b>IPCONFIG</b> et <b>CURL</b> sont les commandes de <a href="https://github.com/gladir/Pasdows95">Pasdows 95</a>, portées des API Win32 vers celles d'OS/2. IPCONFIG lisait IPHLPAPI.DLL (GetAdaptersInfo, GetNetworkParams) ; il lit maintenant la pile elle-même (TCPIP32.DLL, point d'entrée TCPIPINFO, qui donne aussi le serveur DHCP). CURL passait par WININET.DLL ; il parle maintenant HTTP/1.1 sur les sockets de TCPIP32.DLL et chiffre les adresses https:// par TLS32.DLL (TLS 1.3 et 1.2, certificat non vérifié). Il décode les corps « chunked », suit les redirections (-L, au plus 10) et passe par un proxy : requête absolue en http://, tunnel CONNECT en https://. Il rend les codes de sortie de curl : 6 hôte inconnu, 7 connexion, 22 erreur HTTP avec -f, 35 TLS, 47 trop de redirections. IPCONFIG suit la variable LANGUAGE (EN : anglais).

<b>IPCONFIG /RENEW</b> affiche maintenant chaque étape pendant qu'elle se déroule (la demande DHCP tourne dans un fil et IPCONFIG lit le journal de TCPIP32.DLL, point d'entrée <code>TCPIPDHCPLOG</code>) : ancienne adresse libérée, attente du lien de la carte, DHCPDISCOVER (essai et attente), DHCPOFFER (serveur et adresse proposée), DHCPREQUEST, DHCPACK (bail) ou DHCPNAK, puis masque, passerelle et DNS. Le client DHCP garde le même identifiant (xid) pendant toute la demande et renvoie DHCPDISCOVER après 2, 4, 8, 8 puis 8 s : un routeur domestique qui vérifie d'abord que l'adresse est libre (ARP ou ping) répond souvent après plus de 2 s, et sa réponse était jetée (nouvel identifiant à chaque essai de 2 s) ; c'est ce qui laissait OS/2-0 sans adresse après le passage de VirtualBox de NAT à « Accès par pont ». DHCPREQUEST est renvoyé une fois, un DHCPNAK fait recommencer, le lien de la carte est attendu 6 s, et la demande porte l'identifiant du client (option 61). En cas d'échec, le nombre de trames reçues pendant l'attente donne le diagnostic : aucune trame (câble, ou carte de l'hôte choisie dans « Accès par pont ») ou des trames mais aucun serveur DHCP (routeur, ou adresse fixe par <code>SET IP_ADDRESS</code>).

<pre>
[C:\]IPCONFIG /RENEW

Renouvellement de l'adresse IP de lan0 (DHCP)...
  [0,0 s] Ancienne adresse 10.0.2.15 libérée.
  [0,0 s] DHCPDISCOVER envoyé en diffusion (essai 1/5, attente 2 s)...
  [2,0 s] Aucune offre (essai 1) ; 0 trame(s) reçue(s) pendant l'attente.
  [2,0 s] DHCPDISCOVER envoyé en diffusion (essai 2/5, attente 4 s)...
  [2,6 s] DHCPOFFER du serveur 192.168.1.1 : adresse proposée 192.168.1.50.
  [2,6 s] DHCPREQUEST : demande de l'adresse 192.168.1.50 au serveur 192.168.1.1...
  [2,7 s] DHCPACK : adresse 192.168.1.50 attribuée, bail de 86400 s.
  [2,7 s] Masque 255.255.255.0, passerelle 192.168.1.1.
  [2,7 s] Serveur DNS 192.168.1.1.
</pre>

<pre>
[C:\]IPCONFIG /ALL
   Description. . . . . . . . . . . . : Intel PRO/1000 MT Desktop (82540EM) (E1000.DLL)
   Adresse physique . . . . . . . . . : 52-54-00-12-34-56
   DHCP activé. . . . . . . . . . . . : Oui
   Adresse IP . . . . . . . . . . . . : 10.0.2.15
   Serveur DHCP . . . . . . . . . . . : 10.0.2.2
[C:\]CURL -o D:\LIC.TXT https://raw.githubusercontent.com/gladir/OS2-0/main/LICENSE
1072 octets recus dans D:\LIC.TXT (HTTP 200)
</pre>

<img width="640" height="480" alt="OS/2-0 : le Gestionnaire de périphériques" src="IMAGE/PERIPHERIQUES.png" />

Réglages conseillés de la machine virtuelle : type « OS/2 Warp 3 » (ou « Autre »), contrôleur graphique VBoxVGA ou VMSVGA, carte réseau Intel PRO/1000 MT Desktop ou PCnet-FAST III en NAT, souris PS/2. Les Additions ne demandent aucune installation : VBOXGST.DLL est chargé dès qu'il trouve le VMMDev.

<img width="804" height="671" alt="OS/2-0 dans VirtualBox 7 sous Windows : le bureau et le dossier Système OS2-Zero" src="IMAGE/VIRTUALBOX.png" />

<i>OS/2-0 dans <b>VirtualBox 7.0</b> sous Windows (VirtualBox au-dessus de Hyper-V) : le bureau, le dossier Système OS2-Zero (encore appelé « Système OS/2 » sur cette capture, prise avant le changement de nom) et le LaunchPad.</i>

<b>Installation depuis VirtualBox.</b> Le CD-ROM d'installation s'arrêtait dès le démarrage du noyau : « OS/2-0 OS2LDR...... » restait affiché et plus rien ne se passait. Trois causes ont été trouvées et corrigées :

<table>
	<tr><th>Réglage de VirtualBox</th><th>Problème</th><th>Correction</th></tr>
	<tr><td>Tous (la panne principale), surtout quand VirtualBox tourne au-dessus de Hyper-V (mode « NEM », journal : <code>HM: ... fall back to NEM</code>)</td><td>OS2LDR copie le noyau en mémoire étendue par INT 15h AH=87h ; le BIOS de VirtualBox laisse la <b>ligne A20 coupée</b> à la sortie de ces copies. Le noyau démarrait donc avec A20 coupée : sous Hyper-V, VirtualBox retire alors de la machine la zone 1 Mo – 1 Mo + 64 Ko et exécute ce qui s'y trouve (les gestionnaires d'interruptions et la console du noyau) en repliant les adresses sur la mémoire basse. Journal : <code>A20 disabled (changed 221 times)</code>, des millions d'instructions émulées (<code>/IEM/CPU0/cPotentialExits</code>), processeur arrêté dans le noyau avec une pile perdue.</td><td>OS2LDR réactive la ligne A20 après le chargement, juste avant le passage en mode protégé, et vérifie qu'elle l'est (0000:0500 et FFFF:0510 ne doivent pas désigner la même case) ; sinon il passe par le contrôleur du clavier (commande D1h). La régression reproduit la panne (OS2LDR d'essai qui coupe A20 : QEMU replie alors toute la mémoire) et vérifie que le bureau s'affiche.</td></tr>
	<tr><td>Plus de 2 Go de mémoire (les types Windows proposent 2 à 4 Go)</td><td>Le noyau calcule les adresses en entiers signés de 32 bits : la taille de la mémoire devenait négative, et l'appel au BIOS vidéo qui suit partait dans le vide (écran figé après « Mémoire : … Ko »).</td><td>La mémoire gérée est plafonnée à 1792 Mo (OS/2-0 n'en demande pas plus) ; la vraie taille reste affichée.</td></tr>
	<tr><td>Disque et CD-ROM sur un contrôleur <b>SATA</b> (AHCI), le choix par défaut de nombreux types, et le seul du chipset ICH9</td><td>Le noyau ne connaissait que l'IDE : « lecteur de CD-ROM ATAPI introuvable », puis aucun disque où installer.</td><td>Nouveau pilote AHCI dans le noyau : contrôleur cherché sur le bus PCI (classe 01h, sous-classe 06h), ports SATA, lecteur ATAPI (PACKET, READ(10)) et disques ATA (IDENTIFY, lecture et écriture DMA 48 bits, vidage du cache). Installation, démarrage du disque dur SATA et fichiers sur C: fonctionnent comme en IDE.</td></tr>
	<tr><td>Tous : lancement d'un programme (.EXE) depuis le CD-ROM</td><td>Le noyau lisait le CD-ROM un secteur de 2 Ko par commande ATAPI ; sous VirtualBox chaque commande coûte cher et la souris restait figée quelques secondes pendant le chargement d'un gros programme.</td><td>Lecture anticipée : une commande READ(10) lit 16 secteurs (32 Ko, IDE ou AHCI) et les secteurs suivants passent dans le cache du CD-ROM ; le chargement d'un programme demande seize fois moins de commandes.</td></tr>
</table>

Ces cas sont reproduits dans la régression avec QEMU (<code>-m 3584</code> ; <code>-M q35</code>, dont le disque et le lecteur de CD-ROM sont en SATA) ; le CD d'installation démarre aussi sous Bochs, dont le BIOS est l'ancêtre de celui de VirtualBox. Il faut enfin laisser <b>EFI désactivé</b> (Système → Carte mère) : le CD-ROM d'OS/2-0 démarre par le BIOS (El Torito), comme celui d'OS/2 Warp 3.

<pre>qemu-system-i386 -m 3584 -cdrom IMAGE/OS2INST.ISO -boot d -drive file=disque.img,format=raw,if=ide
qemu-system-i386 -M q35 -m 512 -cdrom IMAGE/OS2INST.ISO -boot d -drive file=disque.img,format=raw,if=ide</pre>

<pre>qemu-system-i386 -m 64 -cdrom IMAGE/OS2CD.ISO -boot d -nic user,model=e1000
qemu-system-i386 -m 64 -cdrom IMAGE/OS2CD.ISO -boot d -nic user,model=pcnet</pre>

<h3>VMware Workstation : VMware Tools d'OS/2-0</h3>

Sous <b>VMware Workstation</b> (et VMware Player, Fusion, ESXi), OS/2-0 a aussi ses pilotes, comme les « VMware Tools » :

<table>
	<tr><th>Élément</th><th>Rôle</th></tr>
	<tr><td><b>VMWTOOLS.DLL</b> (DLL/VMWTOOLS.PAS)</td><td>VMware Tools d'OS/2-0 : porte dérobée de VMware (port 5658h, nombre magique 564D5868h ; GETVERSION), souris <b>vmmouse</b> (ABSPOINTER : READ_ID, REQUEST_ABSOLUTE, file des paquets) et canal <b>GuestRPC</b> (RPCI pour parler à l'hôte, TCLO pour en recevoir les ordres) : version des Tools (<code>tools.set.version</code>), capacités (<code>tools.capability.resolution_set</code>, <code>resolution_server toolbox</code>, <code>resolution_min</code>), réponses à <code>reset</code>, <code>ping</code>, <code>Capabilities_Register</code>, <code>Set_Option</code> et <b><code>Resolution_Set</code></b> (taille de l'écran voulue par l'hôte). Chargé par MOUCALLS.DLL et PMWIN.DLL seulement si la porte dérobée répond <b>et</b> que la carte VMware SVGA II est sur le bus PCI (QEMU répond aussi à la porte dérobée).</td></tr>
	<tr><td>Souris</td><td>MOUCALLS.DLL lit la position absolue de la vmmouse (0..65535) et ses boutons à chaque paquet PS/2 : le pointeur d'OS/2-0 suit exactement celui de l'hôte, qui le masque au-dessus de la machine — un seul pointeur, sans capture (Ctrl+Alt) ni pointeur en double.</td></tr>
	<tr><td>Carte graphique <b>VMware SVGA II</b></td><td>VIOCALLS.DLL programme la carte (PCI 15AD:0405) par ses registres (ports BAR0 : index et valeur ; identification SVGA_ID_2) : n'importe quelle résolution jusqu'au maximum de la carte, en 32 bits par pel, mémoire linéaire (FB_START + FB_OFFSET, BYTES_PER_LINE), file de commandes (FIFO : MIN, MAX, NEXT_CMD, STOP) ; PMWIN.DLL envoie au plus toutes les 30 ms la commande UPDATE pour que l'hôte recopie l'écran, et un curseur matériel transparent (DEFINE_CURSOR) est défini si la carte en a. Sous VMware, le bureau passe en 32 bits dès le démarrage, puis prend la taille que VMware Workstation demande (fenêtre redimensionnée, « Ajuster l'invité maintenant », plein écran, menu Affichage → Taille automatique) : le bureau et le LaunchPad se réorganisent.</td></tr>
	<tr><td>Carte réseau</td><td>Les cartes de VMware Workstation : <b>vlance</b> (AMD PCnet-PCI II : PCNET.DLL), <b>e1000</b> (Intel 82545EM : E1000.DLL) et <b>e1000e</b> (Intel 82574L : E1000.DLL), avec la pile TCP/IP (DHCP du NAT de VMware). La carte paravirtuelle VMXNET3 n'a pas de pilote : choisir e1000 ou vlance (<code>ethernet0.virtualDev = "e1000"</code> dans le fichier .vmx).</td></tr>
	<tr><td>Gestionnaire de périphériques</td><td>Sous VMware : « VMware Tools d'OS/2-0 » (VMWTOOLS.DLL : version de la machine virtuelle, souris absolue, canal des Tools et nombre d'ordres reçus de l'hôte), « Souris VMware (PS/2 + vmmouse absolue) », « Adaptateur graphique VMware SVGA II » (pilote SVGA II de VIOCALLS.DLL), carte réseau VMware (vlance ou e1000), et le reste du matériel de VMware (VMCI, ponts PCI Express, USB, SATA, VMXNET3).</td></tr>
</table>

<img width="800" height="600" alt="OS/2-0 sous VMware : le Gestionnaire de périphériques" src="IMAGE/VMWARE.png" />

Réglages conseillés de la machine virtuelle : système invité « OS/2 » (ou « Autre »), carte réseau e1000 ou vlance (NAT), mémoire 64 Mo ou plus. Rien à installer : VMWTOOLS.DLL est chargé dès qu'il trouve VMware. Dans QEMU, <code>-vga vmware</code> donne la même carte SVGA II et la même souris vmmouse (QEMU n'a pas le canal GuestRPC : pas de Resolution_Set) :

<pre>qemu-system-i386 -m 64 -cdrom IMAGE/OS2CD.ISO -boot d -vga vmware -nic user,model=pcnet</pre>

<h3>Sessions DOS : machine virtuelle 8086 (Turbo Pascal, DPMI, EMS, XMS)</h3>

Comme OS/2 2.0, OS/2-0 exécute les programmes <b>MS-DOS</b> (fichiers <b>.COM</b>, et <b>.EXE</b> sans en-tête PE ni NE) dans une <b>machine virtuelle DOS</b> en <b>mode virtuel 8086</b>. Le moniteur, le BIOS, le DOS, la souris, XMS, EMS et le serveur DPMI viennent de la machine virtuelle de <a href="https://github.com/gladir/Pasdows95">Pasdows 95</a> (KERNEL/VMM32.PAS, partie 17), adaptés au noyau d'OS/2-0 (partie 13b de KERNEL/OS2KRNL.PAS). On lance un programme DOS depuis l'invite de commandes OS/2 (CMD.EXE l'attend, comme un programme OS/2), depuis un dossier du bureau, ou on ouvre <b>Fenêtre DOS</b> ou <b>DOS plein écran</b> (dossier Système OS2-Zero) : l'interpréteur de commandes intégré de la machine (COMMAND.COM : DIR, CD, COPY, DEL, MD, RD, REN, TYPE, SET, VER, EXIT, programmes...).

<table>
	<tr><th>Élément</th><th>Rôle</th></tr>
	<tr><td>Mode virtuel 8086</td><td>Une tâche du noyau exécute le code 16 bits (EFLAGS.VM, IOPL 0). Le processeur a maintenant une <b>TSS</b> (pile de l'anneau 0 de chaque tâche, ESP0 changé avec la tâche) et une <b>LDT</b> (sélecteurs des clients DPMI) ; les procédures <i>Interrupt</i> du noyau rechargent DS et ES (compilateur OS2PC), car une interruption peut survenir en mode V86 ou en anneau 3. L'horloge partage le temps entre la machine et les autres tâches.</td></tr>
	<tr><td>Mémoire</td><td>Le premier mégaoctet de la machine est projeté par la <b>table de pages de sa session</b> (entrée 0 du répertoire de pages, qui suit la session) : 0 à 9FFFFh, B0000h à B7FFFh et C0000h à FFFFFh sont 1 Mo de mémoire physique de la machine ; A0000h à AFFFFh et B8000h à BFFFFh sont l'écran de la session (la carte au premier plan, le tampon de la session sinon). Les tâches du noyau gardent les pages d'identité (CtxSwitch change l'entrée 0 après le changement de pile).</td></tr>
	<tr><td>Moniteur</td><td>INT, IRET, PUSHF, POPF, CLI, STI, HLT, IN, OUT provoquent une faute de protection générale émulée ; IF virtuel ; horloge (INT 08h, 1Ch, minuterie reprogrammable), clavier (INT 09h, port 60h : les codes de balayage de la session au premier plan) et souris PS/2 sont des interruptions virtuelles.</td></tr>
	<tr><td>BIOS et DOS 5.00</td><td>BIOS écrit en Pascal (INT 10h, 11h, 12h, 13h, 15h, 16h, 1Ah, zone de données), DOS (INT 21h : mémoire MCB, PSP, chargement des .COM et .EXE, EXEC, fichiers du noyau sur toutes les unités, recherche, répertoire courant par unité, pays...), INT 2Fh, souris INT 33h (pointeur en mode texte).</td></tr>
	<tr><td><b>Fenêtre DOS</b></td><td>Comme sous OS/2, la session DOS s'exécute dans une <b>fenêtre de Presentation Manager</b>, à côté des programmes OS/2 : PMVIOP.DLL (bouclier VIO) relit l'écran de la session et y dessine les lignes changées et le curseur ; les touches de la fenêtre vont au clavier de la machine (le code « traduit » de PM, Ctrl+F9 = 66h par exemple, redevient le code matériel de la touche, avec Maj, Ctrl et Alt du message WM_CHAR) et la souris va au pilote INT 33h de la machine (position en cellules, boutons ; KrnSesCtl 21). Un programme qui passe en <b>mode graphique</b> fait passer la session en plein écran ; elle revient dans sa fenêtre quand il retourne au mode texte. Les raccourcis du système (Alt+F4, Alt+F5, Alt+F9, Alt+F10, F10) restent à PM, comme sous OS/2 : on utilise alors les menus du programme.</td></tr>
	<tr><td>Écran plein écran</td><td>Au premier plan, la session utilise directement la carte VGA : mode texte dans B8000h, <b>modes graphiques par le vrai BIOS</b> (appel en mode réel, BDA vidéo et tampons recopiés) et ports de la carte (3B0h à 3DFh) ; le haut-parleur (port 61h, canal 2 de la minuterie) aussi. À l'arrière-plan (Ctrl+Échap, Alt+Échap), un programme en mode texte continue dans le tampon de la session ; un programme en mode graphique est suspendu, ses plans, son mode et sa palette sont sauvés et rendus à son retour.</td></tr>
	<tr><td>XMS 3.0, EMS 4.0, DPMI 0.9</td><td>Mémoire étendue XMS (INT 2Fh 4300h/4310h, blocs pris dans la mémoire physique), mémoire paginée EMS (INT 67h, cadre en E000h projeté par la table de pages de la session), serveur <b>DPMI</b> (INT 2Fh 1687h, client 16 ou 32 bits en anneau 3, services de l'INT 31h, extensions MS-DOS) : les programmes de Borland Pascal en mode protégé (RTM.EXE, DPMI16BI.OVL) comme <b>TPX.EXE</b> fonctionnent.</td></tr>
	<tr><td>Disquette A:</td><td>Lecteur A: (contrôleur 765, DMA, IRQ 6) en <b>FAT12</b> (et FAT16), en lecture, vu par toutes les API de fichiers du noyau (CMD et sessions DOS) ; un changement de disquette est détecté (DSKCHG).</td></tr>
	<tr><td><b>TESTVDM.EXE</b> (DLL/TESTVDM.PAS)</td><td>Programme MS-DOS 16 bits compilé par <b>OS2PC -CD</b> : 36 vérifications (version, fichiers, recherche, mémoire, BIOS, souris, XMS, EMS, DPMI).</td></tr>
</table>

<b>Turbo Pascal 7</b> s'installe depuis ses quatre disquettes : <i>qemu-system-i386 ... -fda Disk01.img</i>, puis <b>A:</b> et <b>INSTALL</b> dans une fenêtre DOS ou l'invite de commandes ; on change de disquette dans le moniteur de QEMU (<i>change floppy0 Disk02.img</i>) quand l'installateur la demande. L'EDI (<b>TURBO</b>) fonctionne entièrement, dans sa fenêtre du bureau comme en plein écran : édition, menus au clavier et à la souris, compilation et exécution (Ctrl+F9), écran utilisateur (Alt+F5 en plein écran, menu Debug - User screen dans une fenêtre) ; le compilateur <b>TPC</b>, les programmes graphiques comme <b>BGIDEMO</b> (VGA 640 x 480, pilote EGAVGA.BGI) et l'EDI en mode protégé <b>TPX</b> (DPMI, plus de 34 Mo de mémoire protégée libre).

<table>
	<tr>
		<td align="center"><img src="IMAGE/DOS_TURBO.png" width="400" alt="EDI de Turbo Pascal 7 dans une fenêtre DOS"><br><i>L'EDI de Turbo Pascal 7 dans une fenêtre DOS du bureau</i></td>
		<td align="center"><img src="IMAGE/DOS_SORTIE.png" width="400" alt="Programme compilé et exécuté"><br><i>Le programme compilé et exécuté (Ctrl+F9) : écran utilisateur</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/DOS_SOURIS.png" width="400" alt="Souris dans la fenêtre DOS"><br><i>Menu Edit ouvert à la souris, dans la fenêtre</i></td>
		<td align="center"><img src="IMAGE/DOS_TPX.png" width="400" alt="TPX.EXE dans une fenêtre DOS"><br><i>TPX.EXE (DPMI) dans une fenêtre : 34 Mo de mémoire protégée libre</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/DOS_INSTALL.png" width="400" alt="Installation de Turbo Pascal 7"><br><i>INSTALL.EXE depuis la disquette A:, dans une fenêtre</i></td>
		<td align="center"><img src="IMAGE/DOS_BGIDEMO.png" width="400" alt="BGIDEMO"><br><i>BGIDEMO (VGA 640x480 16 couleurs) : le mode graphique passe en plein écran</i></td>
	</tr>
</table>

Limites : une seule session DOS à la fois ; les modes graphiques s'affichent en plein écran seulement (pas dans une fenêtre) ; la disquette est en lecture seule ; pas de carte son émulée pour la machine (le haut-parleur seulement) ; pas de modes VESA pour les programmes DOS ; la zone haute (HMA) n'est pas disponible ; seuls des clients DPMI 16 bits (Borland Pascal) ont été essayés.

<b>.EXE sans en-tête MZ et clavier après une bascule.</b> Comme MS-DOS, la machine charge comme un .COM un fichier .EXE qui ne commence pas par <b>MZ</b> : des jeux des années 1980 sont des images .COM renommées en .EXE (un module OS/2 nu, LX, LE, NE ou PE, n'en est pas un ; <b>DosQueryAppType</b> rend alors « programme DOS »). Les jeux CGA de cette époque (mode 4, 320 x 200 en 4 couleurs, palette par le port 3D9h, haut-parleur par les ports 42h, 43h et 61h, cadence par INT 1Ah) fonctionnent dans la session plein écran. Le noyau vide en outre le contrôleur 8042 après chaque appel du BIOS en mode réel : KERNEL/BIOSCALL.ASM réinitialise les 8259 autour de l'appel, et une touche relâchée pendant ce temps (Alt+Échap vers une session DOS graphique, dont le mode est remis par le BIOS) perdait son interruption, ce qui bloquait le clavier et la souris.

<h3>Programmes d'OS/2 2.x (LX) et d'OS/2 1.x (NE 16 bits)</h3>

Pour exécuter les vrais programmes d'OS/2 (pas seulement ceux compilés par OS2PC), le noyau charge aussi les deux formats d'exécutables d'IBM :

<table>
	<tr><th>Format</th><th>Chargement</th></tr>
	<tr><td><b>LX</b> (OS/2 2.x, 32 bits ; partie 13c du noyau)</td><td>Objets et pages (normales, itérées EXEPACK 1 et EXEPACK 2), corrections internes et importations (par ordinal ou par nom), table des points d'entrée, ressources ; programme dans la fenêtre du processus (00400000h), DLL dans la région des DLL (_DLL_InitTerm appelée). Le HMODULE est un en-tête PE synthétique (exportations et ressources), si bien que DosQueryProcAddr, DosGetResource et WinLoadString fonctionnent tels quels ; TIB et PIB par FS, convention _System. Une importation inconnue reçoit une souche qui l'écrit dans le journal du noyau.</td></tr>
	<tr><td><b>NE</b> (OS/2 1.x, 16 bits ; partie 13d du noyau et <b>DLL/API16.PAS</b>)</td><td>Comme OS/2 2.x, OS/2-0 exécute les programmes 16 bits d'OS/2 1.x : segments (normaux et itérés) dans la fenêtre du processus, un sélecteur de la LDT (16 bits, anneau 3) par segment, corrections internes et importations (DOSHUGEINCR et DOSHUGESHIFT sont des constantes). Le programme s'exécute à l'<b>anneau 3</b> (pile de l'anneau 0 par fil dans la TSS) ; chaque fonction du système qu'il importe reçoit une souche 16 bits (<code>mov ax,n ; call far porte:0 ; retf taille</code>) et une <b>porte d'appel</b> de la LDT mène au noyau, qui appelle la fonction de <b>API16.DLL</b> : arguments lus sur la pile 16 bits (convention Pascal), pointeurs 16:16 convertis (KrnTaskCtl 30), structures de 16 bits traduites (FILESTATUS, FILEFINDBUF...), puis appel des fonctions 32 bits de DOSCALLS, VIOCALLS, KBDCALLS, NLS et MSG. DosAllocSeg, DosReallocSeg, DosFreeSeg, DosCreateThread (fils 16 bits, DS et ES du créateur) et DosExit sont faits par le noyau ; sémaphores en mémoire (DosSemSet, DosSemClear, DosSemWait), fichiers (DosOpen2, DosRead, DosWrite, DosChgFilePtr, DosFindFirst2, DosQPathInfo, DosSetFileInfo...), messages liés au programme (DosGetMessage avec segment de messages), écran et clavier VIO. Environ 50 fonctions sont fournies ; une fonction absente est signalée dans le journal du noyau.</td></tr>
</table>

<h3>IBM Works sous OS/2-0</h3>

<b>IBM Works</b> (Footprint Works, disquettes WORKS01 à WORKS05), la suite bureautique livrée avec OS/2 Warp 3, sert d'essai grandeur nature pour les vrais programmes d'OS/2. Ses archives <code>.@</code> se décompressent sous OS/2-0 avec son propre décompresseur <b>FPWTUPCK.EXE</b> — un programme <b>16 bits</b> d'OS/2 1.x avec trois fils et des sémaphores — puis son gestionnaire d'informations personnelles <b>FPWPIM.EXE</b> (LX, Presentation Manager, avec ses DLL FEN20PDE, FPWPIMR...) s'exécute sur le bureau d'OS/2-0, dans ses cinq modes : carnet de rendez-vous (<code>-M</code>), bottin (<code>-P</code>), bloc-notes (<code>-N</code>), agenda (<code>-G</code>) et liste des tâches (<code>-T</code>).

<table>
	<tr>
		<td align="center"><img src="IMAGE/IBMWORKS_RDV.png" width="400" alt="IBM Works : carnet de rendez-vous"><br><i>FPWPIM -M : carnet de rendez-vous de la semaine</i></td>
		<td align="center"><img src="IMAGE/IBMWORKS_AGENDA.png" width="400" alt="IBM Works : agenda"><br><i>FPWPIM -G : agenda du mois (alarmes, tâches, lancements)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/IBMWORKS_TACHES.png" width="400" alt="IBM Works : liste des tâches"><br><i>FPWPIM -T : liste des tâches</i></td>
		<td align="center"><img src="IMAGE/IBMWORKS_BOTTIN.png" width="400" alt="IBM Works : bottin"><br><i>FPWPIM -P : bottin (carnet d'adresses)</i></td>
	</tr>
</table>

Pour y arriver, OS/2-0 a reçu : les programmes NE 16 bits (ci-dessus) et <b>API16.DLL</b> (dont DosGetMessage avec les segments de messages MSGBIND), les tables d'aide à 8 octets de <b>HELPMGR.DLL</b>, les tables de couleurs logiques (GpiCreateLogColorTable) dans PMWIN, <b>PMWP.DLL</b> (objets du Workplace Shell : WinCreateObject, WinSetObjectData, WinQueryObject, WinOpenObject, WinLoadFileIcon..., objets conservés dans OS2.INI), <b>PMCTLS.DLL</b> (dialogues standard WinFileDlg et WinFontDlg), SplQueryQueue et SplEnumQueue dans PMSPL, <code>LIBPATH=.;C:\;</code> dans CONFIG.SYS, les fichiers de commandes de CMD.EXE et la copie avec * et ?. L'installation (<b>INSTALL.EXE</b>) démarre depuis la disquette A:, décompresse ses fichiers et lance <b>FPWIDLDS.EXE</b>, qui demande encore les objets <b>16:16</b> des programmes LX (DosFlatToSel, DosSelToFlat) ; le traitement de texte et le tableur d'IBM Works (FPWWP, FPWSS) demandent en plus les classes SOM du Workplace Shell. Le travail continue ; chaque étape franchie est vérifiée par la régression.

<h3>Virtualisation (APPS/VIRTUAL.PAS) : machines de VirtualBox par AMD-V, Intel VT-x ou mode V86</h3>

Le dossier <b>Système OS2-Zero</b> contient <b>Virtualisation</b> (VIRTUAL.EXE, icône de deux écrans : la machine invitée dans l'hôte), un gestionnaire de machines virtuelles à la façon de <b>VirtualBox</b>, avec la barre de menus, les boutons et l'apparence d'OS/2 Warp 3, écrit en un seul fichier source compilé par OS2PC. Il exécute les machines au <b>format de VirtualBox</b> : le fichier de machine <b>.vbox</b> (XML de VirtualBox 1.16 : nom, type de système, mémoire vive, ordre d'amorçage, contrôleur IDE et disquette, registre des supports), les disques <b>VHD</b> fixes ou dynamiques (allocation des blocs de 2 Mo à l'écriture, pied de page et table des blocs tenus à jour, image tronquée lue par la copie du pied de page), <b>VDI</b> fixes ou dynamiques, <b>VMDK</b> plats et images brutes (.IMG), et les disquettes de 360 Ko à 2,88 Mo.

<table>
	<tr>
		<td align="center"><img src="IMAGE/VIRTUALISATION.png" width="400" alt="Virtualisation : gestionnaire des machines"><br><i>Le gestionnaire : liste des machines, détails par sections (Général, Système, Stockage, Fichier) et boutons, comme VirtualBox</i></td>
		<td align="center"><img src="IMAGE/VIRTUALISATION_DOS.png" width="400" alt="Virtualisation : MS-DOS 6.22"><br><i>Le VHD de MS-DOS 6.22 de VirtualBox démarré dans une fenêtre d'OS/2 : VER et DIR (ici en mode virtuel 8086 sous QEMU, F5 au démarrage)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/VIRTUALISATION_INFO.png" width="400" alt="Information de virtualisation"><br><i>Machine &gt; Information de virtualisation : méthode, processeur, structures et compteurs des sorties de l'invité</i></td>
		<td align="center"><img src="IMAGE/VIRTUALISATION_CONFIG.png" width="400" alt="Configuration d'une machine"><br><i>Configuration d'une machine : nom, type, mémoire, disques (création d'un VHD dynamique), disquette, CD-ROM, ordre d'amorçage (ici MSDOS-0 choisi : nom, disque neuf et amorçage par le CD-ROM remplis)</i></td>
	</tr>
</table>

<h4>Supports amovibles : menu Périphériques et barre d'état</h4>

Comme dans VirtualBox, la fenêtre de la machine a un menu <b>Périphériques</b> (Alt+P) et sa barre d'état montre à droite trois icônes : le disque dur (témoin vert après une lecture ou une écriture), le <b>CD-ROM</b> (disque argenté, ou contour gris s'il est vide) et la <b>disquette</b>. Un clic (bouton 1 ou 2) sur la partie « disque » de la barre d'état ou sur ces icônes ouvre le menu des supports : le CD-ROM inséré, <b>Choisir une image de CD-ROM...</b>, <b>Éjecter le CD-ROM</b>, la disquette, <b>Choisir une image de disquette...</b>, <b>Éjecter la disquette</b> et <b>Informations sur les disques...</b> (pour chaque unité : fichier, format, taille, géométrie CHS, lectures et écritures, lecture seule ; pour le CD-ROM : secteurs de 2048 octets, amorce El Torito et émulation active). La boîte de choix liste les images trouvées (.ISO ; .IMG, .IMA, .VFD) dans le dossier des machines et à la racine de C: et D:, avec un champ pour un autre fichier. Le changement est fait par la tâche de la machine entre deux sorties de l'invité, noté dans le .vbox ; le lecteur de CD-ROM ATAPI reste présent sans disque (NOT READY, MEDIUM NOT PRESENT) et signale le changement (UNIT ATTENTION), la disquette le signale par INT 13h AH=16h.

<table>
	<tr>
		<td align="center"><img src="IMAGE/VIRTUALISATION_SUPPORTS.png" width="400" alt="Menu des supports"><br><i>Clic sur la partie disque de la barre d'état : menu des supports (CD-ROM inséré, disquette vide)</i></td>
		<td align="center"><img src="IMAGE/VIRTUALISATION_CHOIX_CD.png" width="400" alt="Choisir une image de CD-ROM"><br><i>Choisir une image de CD-ROM : images trouvées et fichier</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/VIRTUALISATION_DISQUES.png" width="400" alt="Informations sur les disques"><br><i>Informations sur les disques de la machine en fonction</i></td>
		<td></td>
	</tr>
</table>

<h4>Installer un système à partir de GitHub</h4>

Dans <b>Nouvelle machine virtuelle</b>, le champ <b>Type (OSType)</b> est une liste déroulante :

<table>
	<tr><th>Type</th><th>Image d'installation</th><th>Machine proposée</th></tr>
	<tr><td><b>MSDOS-0</b> (télécharger à partir de GitHub)</td><td><code>gladir/MSDOS-0</code>, <code>IMAGE/INSTALLCD.ISO</code> (5 Mo, El Torito : disquette de 2,88 Mo émulée)</td><td>32 Mo, VHD de 64 Mo, OSType DOS</td></tr>
	<tr><td><b>UNIX-0</b> (télécharger à partir de GitHub)</td><td><code>gladir/UNIX-0</code>, <code>IMAGES/UNIX0-CD.ISO</code> (8 Mo, El Torito : disque dur émulé)</td><td>16 Mo, VHD de 64 Mo, OSType Other</td></tr>
	<tr><td><b>OS2-Zero</b> (télécharger à partir de GitHub)</td><td><code>gladir/OS2-0</code>, <code>IMAGE/OS2INST.ISO</code> (46 Mo, El Torito sans émulation)</td><td>64 Mo, VHD de 512 Mo, OSType OS2Warp3</td></tr>
	<tr><td><b>Pasdows95</b> (télécharger à partir de GitHub)</td><td><code>gladir/Pasdows95</code>, <code>IMAGE/INSTALL.ISO</code> (22 Mo, El Torito sans émulation)</td><td>64 Mo, VHD de 512 Mo, OSType Windows95</td></tr>
	<tr><td><b>DOS</b>, <b>Windows</b>, <b>Linux</b>, <b>Autre</b> (fourni par vous localement)</td><td>disques et image de CD-ROM choisis par vous (champs Disque dur 0 et 1, Disquette, CD-ROM)</td><td>OSType DOS, Windows95, Linux ou Other</td></tr>
</table>

Choisir un système de GitHub remplit le nom, la mémoire, la case <b>Nouveau disque dynamique (VHD)</b> et sa taille, et coche <b>Amorcer d'abord le CD-ROM</b>. Avec OK, le VHD neuf est créé dans le dossier de la machine (C:\VMS\nom), puis l'image ISO est <b>téléchargée</b> de <code>https://raw.githubusercontent.com/gladir/<i>dépôt</i>/main/<i>chemin</i></code> dans ce même dossier : fenêtre de progression (Mo reçus sur la taille annoncée, pourcentage, vitesse, bouton Annuler), en https:// par TLS32.DLL et TCPIP32.DLL dans un fil d'exécution à part (le gestionnaire reste actif), avec le proxy de <code>SET HTTP_PROXY=hôte:port</code> (tunnel CONNECT), les redirections et les réponses « chunked » ; le fichier est écrit en .TMP puis renommé, et l'espace libre est vérifié avant. Quand l'image est complète, la machine est enregistrée (.vbox avec le lecteur DVD sur le port IDE secondaire et l'ordre d'amorçage DVD, disque dur, disquette ; un attribut <code>distribution</code> que VirtualBox ignore garde le nom du système) et <b>démarre aussitôt sur le CD-ROM</b> : l'installateur du système s'ouvre dans la fenêtre de la machine. Une image déjà présente dans le dossier n'est pas retéléchargée ; en cas d'échec ou d'annulation, le message donne la cause (hôte introuvable, proxy, TLS, erreur HTTP, disque plein, coupure) et le VHD neuf est effacé.

<table>
	<tr>
		<td align="center"><img src="IMAGE/VIRTUALISATION_NOUVELLE.png" width="400" alt="Nouvelle machine : type"><br><i>Nouvelle machine virtuelle : la liste des types, systèmes de GitHub et systèmes fournis localement</i></td>
		<td align="center"><img src="IMAGE/VIRTUALISATION_TELECHARGEMENT.png" width="400" alt="Téléchargement de l'image"><br><i>Téléchargement de l'image d'installation de MSDOS-0 à partir de GitHub</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/VIRTUALISATION_MSDOS0.png" width="400" alt="Installation de MSDOS-0"><br><i>La machine démarre sur le CD-ROM téléchargé : installation de MSDOS-0 (mode virtuel 8086)</i></td>
		<td align="center"><img src="IMAGE/VIRTUALISATION_PASDOWS.png" width="400" alt="Installation de Pasdows 95"><br><i>L'installateur de Pasdows 95 en VGA 640 × 480 en 16 couleurs (modes planaires émulés) dans la fenêtre de la machine</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/VIRTUALISATION_PASDOWS_FIN.png" width="400" alt="Installation de Pasdows 95 terminée"><br><i>Écran de l'invité : installation de Pasdows 95 terminée sur le VHD (mode virtuel 8086)</i></td>
		<td align="center"><img src="IMAGE/VIRTUALISATION_PASDOWS_BUREAU.png" width="400" alt="Bureau de Pasdows 95"><br><i>La machine démarre du VHD installé : bureau de Pasdows 95 dans Virtualisation</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/VIRTUALISATION_OS2ZERO_BOCHS.png" width="400" alt="OS2-Zero dans la machine"><br><i>Sous Bochs avec AMD-V : l'installation d'OS2-Zero commence à se dessiner dans la machine (Presentation Manager en VGA planaire émulé, chaque accès passant par une sortie NPF ; les textes n'étaient pas encore dessinés à la fin de l'essai, Bochs étant très lent)</i></td>
		<td></td>
	</tr>
</table>

Ce qui a été vérifié sous QEMU (mode virtuel 8086) : les quatre images téléchargées de GitHub par le proxy du conteneur (tailles et CRC32 identiques à ceux des dépôts) ; <b>MSDOS-0</b> s'installe entièrement sur un VHD neuf (partition, formatage, copie des fichiers) puis la machine démarre de ce disque dur jusqu'à <code>C:\&gt;</code> ; <b>UNIX-0</b> démarre de son CD-ROM (connexion <code>install</code>), s'installe sur un VHD neuf (UFS1 et zone de va-et-vient, 165 fichiers) puis démarre de ce disque dur jusqu'à <code>login:</code> ; l'installateur graphique de <b>Pasdows 95</b> (VGA planaire émulé : plus de deux millions d'instructions émulées) va jusqu'au bout (partition, formatage, copie des fichiers) puis la machine démarre de son VHD jusqu'au bureau de Pasdows 95 (interface VGA 16 couleurs d'IO.SYS, le noyau VMM32 en mode protégé demandant AMD-V ou VT-x). <b>OS2-Zero</b> passe en mode protégé dès son chargeur : sous Bochs avec AMD-V (SVM et NPT), son noyau démarre dans la machine, lit le CD-ROM par l'<b>ATAPI émulé</b> (INS/OUTS en adresses 32 bits) et charge DOSCALLS, HPFS.IFS, NTFS.IFS et Presentation Manager, dont la fenêtre d'installation commence à se dessiner en VGA planaire émulé (mode protégé 32 bits, sorties NPF) ; en mode V86, Virtualisation dit que le système exige AMD-V ou VT-x au lieu de s'arrêter sur une sortie inconnue.

L'invité s'exécute <b>directement sur le processeur</b> : c'est de la <b>virtualisation</b> et non de l'émulation (comme l'émulateur DOS de DEVENV.PAS) ; les instructions de l'invité ne sont pas interprétées, seules les entrées et sorties et quelques instructions privilégiées reviennent à l'application. Le noyau choisit, dans cet ordre :

<table>
	<tr><th>Méthode</th><th>Matériel</th><th>Fonctionnement</th></tr>
	<tr><td><b>AMD-V (SVM)</b></td><td>Athlon 64, Phenom, Opteron, Ryzen, EPYC (CPUID 8000_0001h ECX bit 2, tables imbriquées NPT, VM_CR.SVMDIS à 0)</td><td>EFER.SVME, zone de sauvegarde de l'hôte (VM_HSAVE_PA), bloc de contrôle <b>VMCB</b> de 4 Ko (interceptions : INTR, NMI, CPUID, INVD, HLT, toutes les E/S par l'IOPM, les MSR par le MSRPM, arrêt, VMRUN à SKINIT), <b>tables NPT</b> à deux niveaux qui projettent l'adresse physique 0 de l'invité sur sa mémoire, ASID 1 ; VMSAVE/VMLOAD autour de <b>VMRUN</b> (FS, GS, TR et LDTR de l'hôte), GIF fermé pendant les échanges ; interruptions injectées par EVENTINJ, sortie VINTR quand l'invité masque les interruptions.</td></tr>
	<tr><td><b>Intel VT-x (VMX)</b></td><td>Core 2 et suivants avec <b>EPT</b> et <b>invité sans restriction</b> (Westmere et suivants ; IA32_FEATURE_CONTROL non verrouillé à 0)</td><td>CR4.VMXE, CR0 et CR4 aux bits fixés par les MSR 486h à 489h, région <b>VMXON</b>, structure <b>VMCS</b> (VMCLEAR, VMPTRLD, VMREAD, VMWRITE), contrôles ajustés par les MSR « true » 48Dh à 490h, <b>tables EPT</b> à quatre niveaux (pages de 4 Ko en écriture différée), état de l'hôte (GDTR, IDTR, TR, CR3), VMLAUNCH puis VMRESUME ; sorties : interruptions externes, NMI, HLT, E/S, MSR, CPUID, MOV CR3/CR4 ; injection par le champ d'entrée et la fenêtre d'interruption ; INVEPT quand les tables changent.</td></tr>
	<tr><td><b>Mode virtuel 8086</b> (plan B)</td><td>tout 80386 et suivant</td><td>comme les sessions DOS d'OS/2 2.x : l'invité s'exécute en mode V86 à l'anneau 3 dans la tâche de l'application, ses 256 premières pages sont sa mémoire ; les instructions sensibles (IN, OUT, INT, IRET, PUSHF, POPF, CLI, STI, HLT) provoquent une faute de protection générale que le moniteur du noyau traite, IF est virtuel ; la minuterie de l'hôte détourne l'invité vers un HLT en F000:FF00 pour rendre la main à l'application. Pas de mode protégé dans l'invité ni de zone haute (HMA) : HIMEM.SYS et DOS=HIGH exigent AMD-V ou VT-x (au démarrage de MS-DOS, F5 saute CONFIG.SYS). Un invité qui passe en mode protégé (LGDT, LIDT, LMSW, MOV CR0) ou qui touche la mémoire au-dessus de 1 Mo est arrêté avec ce message. La fenêtre VGA est retirée par les pages de l'invité : les modes planaires sont émulés aussi en V86.</td></tr>
</table>

Sans aucune méthode, Virtualisation refuse de démarrer. Le menu <b>Machine &gt; Information de virtualisation</b> (et le bouton du même nom) ouvre une boîte qui donne la méthode utilisée et tous les détails techniques : fabricant et nom du processeur (CPUID), famille, modèle et révision ; AMD-V : présence, révision SVM, nombre d'ASID, NPT, NRIP, verrou, désactivation par le BIOS ; Intel VT-x : révision de la VMCS, EPT (écriture différée ou non), invité sans restriction, VPID ; pour la machine en fonction : mémoire de l'invité et son adresse physique, VMCB ou VMCS, racine des tables NPT ou EPT, IOPM et MSRPM, interceptions, mode d'injection, compteurs des sorties de l'invité (E/S, HLT, interruptions de l'hôte, CPUID, MSR), services du BIOS, interruptions injectées, géométrie et activité du disque.

Comme KVM, le noyau ne fait que le processeur (<b>KrnVirt</b>, partie 13e d'OS2KRNL, exportée par DOSCALLS) : <code>KrnVirt(0)</code> information, <code>(1, taille, méthode)</code> création de la machine (bloc contigu au-delà de 16 Mo, vu par l'application à la même adresse), <code>(2, cadre)</code> exécution jusqu'à la sortie suivante (cadre de 160 octets : registres, segments et leurs bases, CR0, CR3, CR4, interruption à injecter, raison et détails de la sortie), <code>(3)</code> destruction, <code>(4)</code> police 8 × 16 du VGA, <code>(5)</code> compteurs, <code>(6, état)</code> <b>ligne A20</b> (les 16 pages de la zone HMA retombent sur 0-FFFFh quand elle est fermée, comme sur un PC), <code>(7, état)</code> <b>fenêtre VGA</b> A0000h-AFFFFh absente ou présente (pages de l'invité en mode V86, entrées NPT ou EPT, TLB vidé ou INVEPT) pour émuler les modes planaires ; le cadre donne aussi le bit D du segment de code (offset 136 : code 16 ou 32 bits, lu dans le VMCB ou la VMCS). CPUID (sans SVM ni VMX pour l'invité), RDMSR/WRMSR et les instructions de virtualisation de l'invité (#UD) sont traités dans le noyau. Un programme de PM n'étant pas préempté, la tâche de la machine cède le processeur aux autres tâches à la fin de sa tranche de 30 ms (après une sortie due à la minuterie de l'hôte). Le reste de la machine est dans VIRTUAL.EXE, en Pascal :

<table>
	<tr><th>Partie</th><th>Contenu</th></tr>
	<tr><td><b>BIOS</b></td><td>Talons des vecteurs en F000:1000h (STI, OUT 0EEh, RETF 2) servis par l'application à chaque sortie d'E/S ; gestionnaires INT 08h (compteur de 0040:006Ch, INT 1Ch, fin d'interruption) et INT 09h (INT 15h AH=4Fh pour KEYB, puis traduction des codes de balayage) en code 16 bits ; POST : vecteurs, données du BIOS, tables (configuration, disquette, disque dur), polices 8 × 8, 8 × 14 et 8 × 16, F000:FFF0h, date et modèle (AT) ; amorçage de la disquette ou du disque dur (ordre de la machine) ou du <b>CD-ROM</b> (<b>El Torito</b> : descripteur d'amorce au secteur 17, catalogue, entrée initiale ; sans émulation, les secteurs de l'image en segment:0000 avec DL = E0h ; émulation d'une disquette de 1,2, 1,44 ou 2,88 Mo, lecteur 00h, la vraie disquette passant en 01h ; émulation d'un disque dur, lecteur 80h, les disques passant en 81h et 82h, taille tirée de sa table des partitions).</td></tr>
	<tr><td><b>INT 10h</b></td><td>Modes texte 40 et 80 colonnes de 25 à 50 lignes, CGA 04h, 05h et 06h, VGA 13h (320 × 200 en 256 couleurs) ; curseur, pages, défilement, caractères, télétype, points, palette et DAC, polices utilisateur (11h : <b>DISPLAY.SYS</b> et pages de codes 863), informations (11h 30h, 12h, 1Ah) ; écritures directes de la police dans le plan 2 reprises au retour au mode texte ; <b>modes planaires 16 couleurs 0Dh, 0Eh, 10h et 12h</b> (tables de registres d'IBM, points, texte du BIOS et défilement dans les plans).</td></tr>
	<tr><td><b>VGA planaire</b></td><td>Dans les modes 16 couleurs, A0000h-AFFFFh n'est pas de la mémoire ordinaire : 4 plans de 64 Ko, verrous, modes d'écriture 0 à 3 (rotation, fonction logique, set/reset, masques de bits et de plans) et de lecture 0 et 1 (comparaison de couleur). Dès que les registres du séquenceur et du contrôleur graphique de l'invité désignent un mode planaire (par le BIOS ou directement par 3C4h/3CEh), la fenêtre est retirée à l'invité (KrnVirt 7) : chaque accès sort vers l'application, qui <b>émule l'instruction</b> fautive (préfixes de segment, 66h, 67h, REP ; MOV, MOVS de plan à plan par les verrous, STOS, LODS, CMPS, SCAS, opérations arithmétiques et logiques avec les drapeaux, TEST, XCHG, MOVZX/MOVSX, INC/DEC, NOT/NEG, décalages et rotations ; adresses 16 et 32 bits) puis reprend l'invité ; une répétition REP est traitée en une seule sortie. L'image est rendue selon le CRTC (largeur, hauteur affichée, départ, largeur de ligne, division d'écran), les registres de palette et le DAC, y compris le 256 couleurs non chaîné (mode X) ; la fenêtre de la machine passe à 350, 400 ou 480 lignes selon l'invité.</td></tr>
	<tr><td><b>INT 13h</b></td><td>Lecture, écriture, vérification en CHS (géométrie de la table des partitions : 128 têtes et 63 secteurs pour le VHD de MS-DOS 6.22 de VirtualBox), paramètres (08h, 15h), extensions LBA 41h, 42h, 43h, 44h et 48h ; disques 80h et 81h, disquette 00h ; <b>CD-ROM</b> E0h (extensions 41h, 42h en secteurs de 2048 octets, 48h ; 4Bh : état et fin de l'émulation El Torito) et lecteurs émulés par le CD-ROM.</td></tr>
	<tr><td><b>INT 11h à 1Ah</b></td><td>Équipement, mémoire (640 Ko), INT 15h (88h, 87h, E801h, E820h, C0h, 24xxh pour A20, 4Fh, 86h, <b>APM 1.2</b> 53xxh : installation, connexion du mode réel, version, activation, état de l'alimentation, et 5307h « hors tension » qui éteint la machine et ferme sa fenêtre, comme <code>POWER ADV:OFF</code> de MSDOS-0), clavier INT 16h (tampon de 0040:001Eh, attente d'une touche sans occuper le processeur), imprimante et ports série absents, horloge INT 1Ah (tops, heure et date de l'hôte).</td></tr>
	<tr><td><b>Périphériques</b></td><td>8259A maître et esclave (initialisation, masques, IRR/ISR, fin d'interruption simple et spécifique), 8254 (canaux 0 et 2, verrou, port 61h), 8042 (port 60h et 64h, octet de commande, A20, remise à zéro, commandes du clavier ED, F2, F4, FF...), horloge CMOS (70h, 71h : heure, date, mémoire, disquettes), VGA (CRTC, séquenceur, contrôleur graphique, attributs, DAC, 3DAh), port 92h, PCI absent, port E9h (journal de l'invité) ; <b>contrôleurs IDE</b> en PIO pour les invités en mode protégé : canal primaire 1F0h-1F7h/3F6h (disques 0 et 1 en <b>ATA</b> : IDENTIFY, READ/WRITE SECTORS et MULTIPLE, SET MULTIPLE, LBA 28 bits et CHS, READ NATIVE MAX, IRQ 14), canal secondaire 170h-177h/376h (<b>CD-ROM ATAPI</b> : IDENTIFY PACKET, paquets de 12 octets, READ(10) et READ(12) par blocs dans la limite d'octets de l'hôte, READ CAPACITY, READ TOC, INQUIRY, REQUEST SENSE, MODE SENSE, GET CONFIGURATION, TEST UNIT READY, IRQ 15), signature ATAPI, remise à zéro logicielle, nIEN.</td></tr>
	<tr><td><b>Fenêtres</b></td><td>Gestionnaire : liste des machines (C:\VMS et OS2.INI, application PM_Virtualisation), détails par sections (Général, Système, Stockage, Fichier), boutons Nouvelle, Configuration, Retirer, Démarrer, Information de virtualisation ; menus Fichier, Machine, Aide. Configuration : nom, type (liste déroulante : systèmes de GitHub ou fournis localement, enregistré comme OSType de VirtualBox), mémoire, disques 0 et 1, création d'un <b>VHD dynamique</b>, disquette, <b>CD-ROM (image ISO)</b>, amorcer d'abord la disquette ou le CD-ROM ; le .vbox est écrit dans C:\VMS\nom (D:\VMS si C: est en lecture seule). Téléchargement : fenêtre de progression, puis démarrage de la machine sur le CD-ROM. Fenêtre de la machine : écran de l'invité (image de 8 bits par point montrée par GpiDrawBits, seulement quand il change), clavier remis à l'invité en codes de balayage (KEYB CF de l'invité garde sa disposition ; Alt+M, Alt+P et Alt+A ouvrent les menus de la fenêtre), barre d'état (méthode, sorties, disque, icônes du disque dur, du CD-ROM et de la disquette ; clic : menu des supports) ; menu Périphériques (choisir ou éjecter le CD-ROM et la disquette, informations sur les disques) ; menu Machine (Pause, Réinitialiser, Envoyer Ctrl+Alt+Suppr, Information de virtualisation, Éteindre la machine). La machine tourne dans sa propre tâche (DosCreateThread).</td></tr>
</table>

Pour démarrer une machine de VirtualBox, copier son dossier (fichier .vbox et disques) ou seulement son disque (.vhd, .vdi) dans <b>C:\VMS</b> : Virtualisation la trouve au démarrage (ou par Machine &gt; Actualiser) et écrit un .vbox à côté d'un disque seul. Dans VirtualBox, OS/2-0 profite d'AMD-V ou de VT-x si la case <b>Activer VT-x/AMD-V imbriqué</b> de la machine d'OS/2-0 est cochée (Système &gt; Processeur) ; sinon le plan B (V86) s'applique. Sous QEMU, le mode réel de l'invité avec NPT n'est pas traduit par la version 8.2 (les essais d'AMD-V et de VT-x se font sous Bochs).

<code>VIRTUAL /TEST</code> fait les essais sans fenêtre (résultat sur COM1) : création d'un VHD dynamique et écriture d'un secteur d'amorce (allocation d'un bloc), .vbox écrit puis relu, amorçage d'un invité d'essai (INT 10h, lecture CHS et écriture LBA par INT 13h, minuterie avec HLT, touche par le 8042, mode 13h, INT 15h 88h), Information de virtualisation, secteur écrit par l'invité relu dans le VHD. <code>VIRTUAL /BOOTTEST:disque /WAIT:n /KEYS:texte</code> démarre un disque sans fenêtre, tape le texte (| : Entrée) après n secondes et écrit l'écran sur COM1 ; <code>/TRACE</code> journalise chaque sortie ; <code>/ADD:fichier</code> ajoute une machine (.vbox) ou un disque ; <code>/START:nom</code> démarre une machine et <code>/KEYS:texte</code> tape ce texte à son démarrage (<code>#</code> : F5, qui fait sauter CONFIG.SYS et AUTOEXEC.BAT à MS-DOS). <code>/BOOTTEST:image.ISO</code> amorce un CD-ROM, avec <code>/HD:disque.vhd</code> (créé par <code>/HDMB:n</code> s'il n'existe pas), <code>/MEM:n</code> (Mo), <code>/RUN:n</code> (secondes après les touches) ; dans <code>/KEYS:</code>, <code>^</code> est aussi Entrée (la barre verticale est un tube pour CMD.EXE). <code>/ADD:image.ISO</code> crée une machine amorcée par ce CD-ROM, <code>/NEW</code> ouvre Nouvelle machine virtuelle et <code>/VMS:dossier</code> choisit le dossier des machines ; <code>/SHOT:COM</code> (avec /BOOTTEST) écrit l'image de l'invité sur COM1 à la fin de l'essai, <code>/SHOT:fichier.BMP</code> dans un fichier BMP.

<h3>North Commander (APPS/NC.PAS) : gestionnaire de fichiers à deux panneaux</h3>

Le dossier <b>Système OS2-Zero</b> contient <b>North Commander</b> (NC.EXE, icône d'une fenêtre à deux panneaux bleus et à la barre des touches de fonction), le gestionnaire de fichiers à deux panneaux de <b>NC.PAS</b> du dépôt NORTONCOMMANDER-0, refait pour le Presentation Manager : fenêtre à bordure de taille, barre de menus d'OS/2 (<b>Gauche</b>, <b>Fichiers</b>, <b>Disque</b>, <b>Commandes</b>, <b>Options</b>, <b>Droite</b>, <b>?</b>), boîtes de dialogue d'OS/2 et cadres en relief de Warp 3. Il respecte les touches et le fonctionnement de Norton Commander. Un seul fichier source, APPS/NC.PAS, compilé par OS2PC, sans dépendance externe.

<img width="1024" height="768" alt="OS/2-0 : North Commander, panneau complet à gauche avec trois fichiers sélectionnés et panneau Info à droite" src="IMAGE/NC_PANNEAUX.png" />

<ul>
	<li><b>Barre des touches de fonction</b> en bas de la fenêtre, comme Norton Commander : <b>F1</b> Aide, <b>F2</b> Menu utilisateur, <b>F3</b> Voir, <b>F4</b> Éditer, <b>F5</b> Copier, <b>F6</b> Renommer ou déplacer, <b>F7</b> Créer un répertoire, <b>F8</b> Supprimer, <b>F9</b> Menu déroulant, <b>F10</b> Quitter. Les libellés changent quand on tient <b>Maj</b> (nouveau fichier, copier ou renommer ici, enregistrer la configuration), <b>Ctrl</b> (panneaux gauche et droit, tris) ou <b>Alt</b> (lecteurs, recherche, historique, agrandir, arbre NCD), et selon le mode (visualiseur, éditeur). Un clic sur un bouton de la barre appuie la touche.</li>
	<li><b>Panneaux</b> : bref (trois colonnes), complet (nom, taille, date, heure ; un clic sur l'en-tête trie), <b>Info</b> (mémoire, disque et volume avec la barre d'occupation, statistiques du répertoire, fichier DIRINFO), <b>Arbre</b> (l'autre panneau suit le curseur), <b>Vue rapide</b> du fichier sous le curseur, désactivé ; tri par nom, extension, heure, taille ou non trié, répertoires d'abord ; filtre (tous, programmes, masques) ; mini-statut ; choix du lecteur (Alt+F1, Alt+F2).</li>
	<li><b>Fichiers</b> : copie et déplacement de fichiers et de répertoires entiers (boîte de confirmation de l'écrasement : Écraser, Tous, Sauter, Annuler), suppression (répertoires non vides et fichiers en lecture seule confirmés), création de répertoires imbriqués, attributs, taille des répertoires ; sélection par Ins, bouton 2 de la souris, <b>Gris +</b>, <b>Gris -</b>, <b>Gris *</b> et restauration de la sélection ; comparaison des répertoires ; recherche rapide (Ctrl+S, Alt+lettre).</li>
	<li><b>Visualiseur (F3)</b> en <b>ASCII</b> ou en <b>hexadécimal (F4)</b> : coupure des lignes (F2), atteindre une ligne, une position $hexa ou un pourcentage (F5), recherche de texte ou d'octets en hexadécimal (F7, Maj+F7), fichiers jusqu'à 16 Mo. <b>Éditeur interne (F4)</b> : insertion ou remplacement, retrait automatique, recherche, suppression de ligne (Ctrl+Y), enregistrement (F2) ; éditeur et visualiseur externes au choix.</li>
	<li><b>Ligne de commande</b> sous les panneaux (horloge à droite) : commandes internes CD, lecteur:, CLS et EXIT ; les commandes de CMD.EXE (DIR, TYPE, COPY…) affichent leur sortie dans l'<b>écran de sortie</b> (Ctrl+O, comme l'écran sous les panneaux de NC) ; les programmes de PM sont lancés directement, les programmes en mode texte dans une <b>fenêtre OS/2</b> (Maj+Entrée pour toute commande) ; historique (Ctrl+E, Ctrl+X, Alt+F8), Ctrl+Entrée et Ctrl+[ ] copient le nom ou le chemin. Entrée sur un fichier lance le programme ou l'application associée à son extension (<b>NC.EXT</b>).</li>
	<li><b>Commandes</b> : menu utilisateur <b>NC.MNU</b> (touche, titre et commandes avec les substitutions !.!, !, !: et !\ de Norton Commander ; un menu d'exemple est proposé), recherche de fichiers (Alt+F7 : masques, texte contenu, casse, disque, répertoire ou tous les disques ; la liste mène au fichier ou au visualiseur), <b>arbre NCD</b> (Alt+F10, recherche rapide, F7 crée un répertoire), permutation des panneaux (Ctrl+U), disquettes (DISKCOPY, FORMAT dans une fenêtre OS/2), nom du volume.</li>
	<li><b>Options</b> : configuration (fichiers cachés, confirmations, Ins qui descend, barre des touches, mini-statut, horloge, exécution dans une fenêtre OS/2, menu au démarrage), trois jeux de couleurs (Norton bleu, OS/2 à listes blanches, noir et blanc) ; tout est enregistré dans <b>NC.INI</b> avec les répertoires, modes, tris, filtres et l'historique. Paramètres : <code>NC [répertoire_gauche] [répertoire_droit]</code>.</li>
</ul>

<table>
	<tr>
		<td align="center"><img src="IMAGE/NC_HEXA.png" width="400" alt="North Commander : visualiseur hexadécimal"><br><i>F3 puis F4 : le visualiseur en hexadécimal (adresse, 16 octets, ASCII)</i></td>
		<td align="center"><img src="IMAGE/NC_MENU.png" width="400" alt="North Commander : menu Gauche"><br><i>F9 : la barre de menus d'OS/2, menu Gauche (modes, tris, filtre, lecteur)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/NC_SORTIE.png" width="400" alt="North Commander : écran de sortie"><br><i>DIR dans la ligne de commande : l'écran de sortie (Ctrl+O : retour aux panneaux)</i></td>
		<td align="center"><img src="IMAGE/NC_ARBRE.png" width="400" alt="North Commander : panneau Arbre"><br><i>Panneau Arbre à gauche : le panneau de droite suit le répertoire choisi</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/NC_NCD.png" width="400" alt="North Commander : arbre NCD"><br><i>Alt+F10 : l'arbre NCD des répertoires</i></td>
		<td align="center"><img src="IMAGE/NC_RECHERCHE.png" width="400" alt="North Commander : recherche de fichiers"><br><i>Alt+F7 : recherche de fichiers (masques, texte, casse, étendue)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/NC_SUPPRESSION.png" width="400" alt="North Commander : suppression d'un répertoire non vide"><br><i>F8 sur un répertoire non vide : Supprimer, Tous, Sauter, Annuler</i></td>
		<td align="center"><img src="IMAGE/NC_OS2.png" width="400" alt="North Commander : couleurs OS/2"><br><i>Options &gt; Couleurs &gt; OS/2 : listes blanches, programmes en vert</i></td>
	</tr>
	<tr>
		<td align="center" colspan="2"><img src="IMAGE/NC_DOSSIER.png" width="400" alt="Le dossier Système OS2-Zero avec North Commander"><br><i>Le dossier Système OS2-Zero du bureau, avec North Commander</i></td>
	</tr>
</table>

<h3>Traducteur de langue (APPS/TRANSLAT.PAS) : ARGOS-TRANSLATE pour le Presentation Manager</h3>

Le dossier <b>Productivité</b> contient le <b>Traducteur de langue</b> (TRANSLAT.EXE, icône de deux bulles, un A et un é), l'interface graphique d'<b>ARGOS-TRANSLATE.PAS</b> du dépôt VIE : le moteur de traduction à règles d'ARGOS-TRANSLATE (analyse, accords, conjugaisons, lexiques) est repris tel quel, avec les menus, les boîtes de dialogue et l'apparence d'OS/2 Warp 3. Un seul fichier source, APPS/TRANSLAT.PAS, compilé par OS2PC, sans dépendance externe.

<img width="1024" height="768" alt="OS/2-0 : Traducteur de langue, texte polonais à gauche et sa traduction française à droite, phrase courante surlignée des deux côtés" src="IMAGE/TRANSLAT_POLONAIS.png" />

<ul>
	<li><b>Deux volets</b> : à gauche l'<b>éditeur du texte à traduire</b>, à droite la <b>traduction</b> (une ligne pour chaque ligne du texte d'origine, coupure des lignes à la largeur du volet, séparateur déplaçable). En haut à gauche la <b>langue d'origine</b>, en haut à droite la <b>langue cible</b> (listes déroulantes), et entre les deux le bouton <b>Inverser</b> (la traduction devient le texte d'origine).</li>
	<li><b>22 langues d'origine</b> : anglais, français, allemand, japonais (romaji), espagnol, albanais, portugais, suédois, danois, italien, latin, gallois, afrikaans, maltais, islandais, néerlandais, norvégien (bokmål), polonais, roumain, catalan, ancien français (roman) et innu-aimun ; langues cibles : français, anglais et allemand, selon les paires du moteur (41 paires).</li>
	<li><b>Unicode</b> : les accents comptent pour la traduction (polonais, maltais, roumain…). L'éditeur garde les points de code ; les lettres que la police de l'écran n'a pas (ą, ł, ż, ș, ħ, ŵ, ā, œ, ð…) sont dessinées à partir de la lettre de base et du signe diacritique. La <b>barre des caractères spéciaux</b> propose les lettres de la langue d'origine ; Ctrl+K insère tout point de code.</li>
	<li><b>Barre d'outils</b> : nouveau, ouvrir, enregistrer, couper, copier, coller, rechercher, <b>Traduire</b> (régénérer la traduction, F5), inverser les langues, <b>Solution</b> (correspondance des phrases, F9 : la phrase du curseur est surlignée dans les deux volets, qui défilent ensemble), copier et enregistrer la traduction, page Web, paires de langues, aide.</li>
	<li><b>Traduction automatique</b> pendant la frappe (délai réglable) ; les phrases déjà traduites viennent d'un cache ; le découpage en phrases est celui d'ARGOS-TRANSLATE, une ligne plus longue que les 255 octets du moteur est traduite phrase par phrase. Les lexiques se chargent par étapes au démarrage (barre de progression), la fenêtre reste active.</li>
	<li><b>Fichiers</b> : ouverture en UTF-8 (avec ou sans BOM), UTF-16 ou page 850 ; enregistrement du texte d'origine et de la traduction en UTF-8 (comme ARGOS-TRANSLATE), UTF-8 avec BOM ou page 850 ; <b>page Web</b> à deux colonnes, une phrase par rangée. Les réglages (langues, options, barres) sont gardés dans TRANSLAT.INI.</li>
	<li><b>Options d'ARGOS-TRANSLATE</b> : <code>-f</code> / <code>--from-lang</code> et <code>-t</code> / <code>--to-lang</code> (menu Traduction, F6), <code>-l</code> / <code>--list</code> (boîte des paires de langues, F7), <code>-V</code> / <code>--version</code> (Aide - Version), <code>-h</code> / <code>--help</code> / <code>/?</code> (Aide - Options de la ligne de commande) ; le texte peut suivre. Avec <code>/O:fichier</code> (et <code>/I:fichier</code> ou le texte), la traduction est écrite <b>sans fenêtre</b>, comme la commande d'origine : <code>TRANSLAT -f la -t fr /I:C:\TEXTE.TXT /O:C:\TRAD.TXT</code>.</li>
</ul>

<table>
	<tr>
		<td align="center"><img src="IMAGE/TRANSLAT_LATIN.png" width="400" alt="Traducteur de langue : latin vers français"><br><i>TRANSLAT -f la -t fr : deux phrases latines, la première surlignée des deux côtés</i></td>
		<td align="center"><img src="IMAGE/TRANSLAT_LANGUES.png" width="400" alt="Traducteur de langue : liste des langues cibles"><br><i>La liste de la langue cible : seules les paires du moteur sont proposées</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/TRANSLAT_PAIRES.png" width="400" alt="Traducteur de langue : paires de langues"><br><i>F7 (option -l) : les 41 paires de langues ; double-clic pour en changer</i></td>
		<td align="center"><img src="IMAGE/TRANSLAT_DOSSIER.png" width="400" alt="Le dossier Productivité avec le Traducteur de langue"><br><i>Le dossier Productivité du bureau, avec le Traducteur de langue</i></td>
	</tr>
</table>

<h3>CorailDRAW (APPS/CORELDRW.PAS) : dessin vectoriel de CloneDRAW pour le Presentation Manager</h3>

Le dossier <b>Productivité</b> contient <b>CorailDRAW</b> (CORELDRW.EXE, icône d'une branche de corail et d'une poignée de courbe de Bézier), le logiciel de dessin vectoriel <b>CORELDRW.PAS</b> du dépôt <b>CloneDRAW</b> (clone de CorelDRAW), porté vers l'API d'OS/2 et compilé par OS2PC en un seul fichier source, <code>APPS/CORELDRW.PAS</code>. Tout le dessin de la version d'origine est conservé : outils Pointeur, Forme (noeuds), Zoom, Main, Ligne, Polyligne, Courbe, Bézier, Rectangle, Ellipse, Polygone, Étoile, Texte artistique et Dégradé interactif ; remplissages unis, dégradés (vertical, horizontal, radial, conique, carré), motifs et couleurs CMJN ; contours (couleur, épaisseur, style), ombre portée et extrusion ; ordre, groupes, alignement, répartition, rotation, inclinaison, miroirs, conversion en courbes ; soudure, intersection, découpe, couteau, combiner, séparer, mélange, contour, perspective et enveloppes ; cotes et connecteurs ; calques, pages, page maîtresse, repères, grille et magnétisme ; annuler et rétablir. Les fichiers sont ceux de CloneDRAW : CDR natif (lecture et écriture), CorelDRAW 5 à 9 (lecture, écriture en CDR 9), WPG, et l'importation DXF, EPS, PDF, AI, WMF, EMF, BMP, PCX, PNG, GIF, TIFF et JPEG ; exportation SVG, PDF, EPS, DXF, WMF, BMP et PNG.

<img width="640" height="480" alt="OS2-Zero : CorailDRAW, le dessin LOGO.CDR, ellipse sélectionnée" src="IMAGE/CORELDRW.png" />

L'interface que la version DOS dessinait elle-même (unités Graph, Crt et PtcMouse) est remplacée par les composants de Presentation Manager :

<table>
	<tr><th>Élément</th><th>Version DOS (CloneDRAW)</th><th>OS2-Zero (Presentation Manager)</th></tr>
	<tr><td>Fenêtre</td><td>Plein écran graphique</td><td>WinCreateStdWindow : titre (nom du dessin, * s'il est modifié), menu système, bordure de taille, réduction, agrandissement, liste des fenêtres</td></tr>
	<tr><td>Menus</td><td>Barre et menus déroulants dessinés</td><td>Barre de menus de PM construite à partir des tables de menus d'origine (Fichier, Édition, Vue, Page, Organiser, Effets, Texte, Outils, Formes, Aide) : lettres soulignées, raccourcis, coches et choix grisés mis à jour à l'ouverture (WM_INITMENU) ; menu contextuel de PM (WinPopupMenu) au clic droit sur la page</td></tr>
	<tr><td>Barre d'icônes, boîte à outils</td><td>Boutons dessinés</td><td>Boutons poussoirs de PM (WC_BUTTON) ; leurs icônes sont dessinées par les routines d'origine et posées sur le bouton par une sous-classe ; l'outil courant reste enfoncé (BM_SETHILITE), les commandes inactives sont grisées</td></tr>
	<tr><td>Barre de propriétés</td><td>Texte et boutons dessinés</td><td>Champs de saisie de PM (WC_ENTRYFIELD) pour X, Y, la largeur et la hauteur de la sélection en mm (sans sélection : la taille de la page), Entrée applique la valeur (déplacement, mise à l'échelle) ; boutons d'épaisseur du contour, de remplissage, Ombre, Extrusion ; nombre de côtés du polygone ou de l'étoile (ou taille du texte) avec ses boutons - et +</td></tr>
	<tr><td>Défilement</td><td>Barres dessinées</td><td>Barres de défilement de PM (WC_SCROLLBAR) : flèches, pages, curseur</td></tr>
	<tr><td>Boîtes de dialogue</td><td>Boîtes dessinées, boucle de la souris</td><td>Fenêtres de PM modales : WinMessageBox (messages ; Oui, Non, Annuler), saisie (champ de saisie, OK, Annuler), listes de choix (WC_LISTBOX), couleurs (les 48 couleurs, Aucune, OK, Annuler), fichiers (nom, répertoire, liste des répertoires et des fichiers, liste des types de fichier, Ouvrir/Enregistrer/Importer/Exporter), gestionnaire de calques (liste et boutons), raccourcis clavier, À propos avec l'illustration du corail</td></tr>
	<tr><td>Page et règles</td><td>Unité Graph</td><td>Fenêtre de dessin : le moteur de rendu d'origine dessine dans une image de 256 couleurs en mémoire (Line, Bar, Ellipse, FillPoly, texte, mode XOR des aperçus... récrits pour cette image), montrée par GpiDrawBits ; seules les zones modifiées sont recopiées</td></tr>
	<tr><td>Palette, barre d'état</td><td>Dessinées</td><td>Palette de couleurs (clic : remplissage, clic droit : contour, X : aucune) ; barre d'état en creux : message, position du curseur en mm, zoom, couleurs courantes</td></tr>
	<tr><td>Souris et clavier</td><td>Pilote de souris, Crt</td><td>Messages de PM de la fenêtre de dessin (WM_MOUSEMOVE, WM_BUTTON*, WM_CHAR traduit en codes de Crt) ; raccourcis de la version d'origine (Ctrl+N/O/S, Ctrl+Z/Y, Ctrl+X/C/V, flèches, F1 à F9, lettres des outils)</td></tr>
</table>

<table>
	<tr>
		<td align="center"><img src="IMAGE/CORELDRW_MENU.png" width="400" alt="CorailDRAW : menu Effets de PM"><br><i>Le menu Effets de PM (Ombre portée cochée)</i></td>
		<td align="center"><img src="IMAGE/CORELDRW_COULEURS.png" width="400" alt="CorailDRAW : choix de la couleur"><br><i>Remplissage uniforme : les 48 couleurs de la palette</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/CORELDRW_CALQUES.png" width="400" alt="CorailDRAW : gestionnaire de calques"><br><i>Gestionnaire de calques : liste et boutons de PM</i></td>
		<td align="center"><img src="IMAGE/CORELDRW_FICHIER.png" width="400" alt="CorailDRAW : importer un fichier"><br><i>Importer un fichier : répertoires, fichiers et types</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/CORELDRW_APROPOS.png" width="400" alt="CorailDRAW : À propos"><br><i>À propos de CorailDRAW</i></td>
		<td align="center"><img src="IMAGE/CORELDRW_DOSSIER.png" width="400" alt="Le dossier Productivité avec CorailDRAW"><br><i>Le dossier Productivité du bureau</i></td>
	</tr>
</table>

<code>CORELDRW fichier</code> ouvre un dessin (CDR, WPG...), <code>CORELDRW /CONVERT entrée sortie</code> convertit sans fenêtre (CDR, WPG et les formats importés vers CDR, CDR 9, SVG, PDF, EPS, DXF, WMF, BMP ou PNG), <code>CORELDRW /SAMPLES</code> écrit les exemples de CloneDRAW. <code>CORELDRW /TEST</code> fait cinq essais, résultats sur le port série COM1 : les quatre exemples enregistrés en CDR puis relus, les exportations (SVG, PDF, EPS, DXF, WMF, BMP, PNG) et CorelDRAW 9 relu, les outils de formes (soudure, intersection, mélange, contour, rotation, annuler), le rendu de la page dans l'image avec les aperçus en XOR effacés, les sept remplissages et les 120 commandes des dix menus.

<h3>PhotoEditor (APPS/PSP.PAS) : retouche d'images de CloneDRAW pour le Presentation Manager</h3>

Le dossier <b>Productivité</b> contient aussi <b>PhotoEditor</b> (PSP.EXE, icône d'une photo encadrée et d'un pinceau), le logiciel de retouche d'images <b>PSP.PAS</b> du dépôt <b>CloneDRAW</b> (clone simplifié d'Adobe Photoshop), porté vers l'API d'OS/2 et compilé par OS2PC en un seul fichier source, <code>APPS/PSP.PAS</code>. Tout le traitement d'image de la version d'origine est conservé : 24 outils (déplacement, sélection rectangulaire, lasso, baguette, recadrage, pipette, pinceau, tampon, gomme, dégradé, pot de peinture, flou, densité, plume, texte, sélection de tracé, forme, main, loupe, crayon, ligne, rectangle, ellipse), huit calques (visibilité, dupliquer, supprimer, aplatir), annuler, sélection, tracé vectoriel, filtres (inverser, niveaux de gris, lumière +/-, flou directionnel, netteté), rotation à l'angle près et taille de l'image (rééchantillonnage, résolution, taille d'impression), et toutes les fonctions 3D : calques 3D importés (OBJ, STL), extrusion du calque, du tracé ou de la sélection, maillage depuis un calque, groupes, mise au sol, peinture mosaïque, UV, atténuation et système de peinture, zones peignables, division, coupe, union pour l'impression, simplification, masque de polygones, tracé depuis un calque 3D, rendu vers fichier, esquisse au pinceau, impression 3D (STL) et panorama sphérique. Les fichiers sont ceux de CloneDRAW : lecture BMP, DIB, GIF, JPEG, PNG/APNG, PCX, PSD, BGX (MonsterBook), ARW et CR2 (Bayer), CUR ; écriture BMP, PSD, TGA et PPM ; information sur le fichier (IPTC, GPS...) dans un fichier compagnon.

<img width="640" height="480" alt="OS2-Zero : PhotoEditor, l'image PAYSAGE.BMP" src="IMAGE/PSP.png" />

L'interface que la version DOS dessinait elle-même (unités Graph, Crt et PtcMouse) est remplacée par les composants de Presentation Manager :

<table>
	<tr><th>Élément</th><th>Version DOS (CloneDRAW)</th><th>OS2-Zero (Presentation Manager)</th></tr>
	<tr><td>Fenêtre</td><td>Plein écran graphique</td><td>WinCreateStdWindow : titre (nom de l'image, * si elle est modifiée), menu système, bordure de taille, réduction, agrandissement, liste des fenêtres</td></tr>
	<tr><td>Menus</td><td>Barre et menus déroulants dessinés</td><td>Barre de menus de PM construite à partir des tables de menus d'origine (Fichier, Édition, Image, Calque, Sélection, Filtre, 3D, Affichage, Fenêtre, Aide) : lettres soulignées, raccourcis, choix sans effet grisés, panneaux du menu Fenêtre cochés (WM_INITMENU) ; menu contextuel de PM (WinPopupMenu) au clic droit sur l'image</td></tr>
	<tr><td>Barre d'outils</td><td>24 boutons dessinés</td><td>24 boutons poussoirs de PM (WC_BUTTON) ; leurs icônes sont dessinées par la routine d'origine (DrawToolButton) et posées sur le bouton par une sous-classe ; l'outil courant reste enfoncé (BM_SETHILITE) ; couleurs de premier plan et d'arrière-plan, boutons X (permuter) et D (défaut)</td></tr>
	<tr><td>Barre d'options</td><td>Texte dessiné</td><td>Outil courant et son aide ; champs de saisie de PM (WC_ENTRYFIELD) pour la taille du pinceau et le zoom (Entrée applique), boutons - et +, bouton 100 %</td></tr>
	<tr><td>Calques, nuancier</td><td>Panneau dessiné</td><td>Liste de PM (WC_LISTBOX : [x] visible, nom ; double clic : afficher ou masquer), case à cocher « Calque visible », boutons Nouveau, Dupliquer, Supprimer, Aplatir, Renommer... ; nuancier de 16 couleurs (clic : premier plan, clic droit : arrière-plan)</td></tr>
	<tr><td>Boîtes communes</td><td>Boîtes dessinées, boucle de la souris</td><td>Fenêtres de PM modales : WinMessageBox (messages, Oui/Non), saisie (champ de saisie, OK, Annuler), information sur le fichier (liste des catégories et un champ de saisie par donnée), ouvrir et enregistrer sous (nom, répertoire, liste des répertoires et des fichiers avec taille et date, liste des types de fichier), À propos (avec l'illustration d'origine)</td></tr>
	<tr><td>Boîtes spécialisées (rotation, taille de l'image, flou, netteté, 23 boîtes 3D)</td><td>Boîtes dessinées avec aperçus, boucle de la souris et du clavier</td><td>« Boîte hôte » : chaque boîte s'ouvre dans un cadre de PM (titre, menu système) et garde sa logique et ses aperçus ; ses boutons deviennent des boutons poussoirs de PM, ses options des cases à cocher de PM, ses champs des champs de saisie de PM, créés à la place exacte où la version DOS les dessinait ; un clic sur l'un d'eux, ou la frappe dans un champ, est transmis à la boîte comme le clic ou la touche qu'elle attend</td></tr>
	<tr><td>Image</td><td>Unité Graph</td><td>Fenêtre de la zone de travail : l'image (et le damier de transparence) est écrite dans une image en mémoire montrée par GpiDrawBits ; les aperçus en XOR des outils, le tracé et les dessins des boîtes passent par les routines de Graph récrites pour ces images</td></tr>
	<tr><td>Souris et clavier</td><td>Pilote de souris, Crt</td><td>Messages de PM (WM_MOUSEMOVE, WM_BUTTON*, WM_CHAR traduit en codes de Crt) ; raccourcis d'origine (Ctrl+N/O/S/W/Z, Ctrl+A/D, lettres des outils, [ et ] pour le pinceau, + et - pour le zoom, F1, F12)</td></tr>
</table>

<table>
	<tr>
		<td align="center"><img src="IMAGE/PSP_ROTATION.png" width="400" alt="PhotoEditor : rotation de l'image"><br><i>Rotation de l'image : boîte hôte avec boutons, cases et champ de saisie de PM</i></td>
		<td align="center"><img src="IMAGE/PSP_TAILLE.png" width="400" alt="PhotoEditor : taille de l'image"><br><i>Taille de l'image : dimensions, résolution et taille d'impression</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/PSP_FLOU.png" width="400" alt="PhotoEditor : flou directionnel"><br><i>Flou directionnel : angle, distance, force et passes</i></td>
		<td align="center"><img src="IMAGE/PSP_3D.png" width="400" alt="PhotoEditor : extrusion 3D"><br><i>Extrusion 3D du calque</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/PSP_MENU.png" width="400" alt="PhotoEditor : menu 3D de PM"><br><i>Le menu 3D de PM</i></td>
		<td align="center"><img src="IMAGE/PSP_OUVRIR.png" width="400" alt="PhotoEditor : ouvrir un fichier"><br><i>Ouvrir un fichier : répertoires, fichiers et types</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/PSP_APROPOS.png" width="400" alt="PhotoEditor : À propos"><br><i>À propos de PhotoEditor</i></td>
		<td align="center"><img src="IMAGE/PSP_DOSSIER.png" width="400" alt="Le dossier Productivité avec PhotoEditor"><br><i>Le dossier Productivité du bureau</i></td>
	</tr>
</table>

<code>PSP image</code> ouvre une image au démarrage, <code>PSP /?</code> affiche l'aide. <code>PSP /TEST</code> fait sept essais, résultats sur le port série COM1 : les outils de dessin (rectangle, ligne, ellipse, pot de peinture), les calques (nouveau, dupliquer, composition, aplatir, supprimer), les fichiers (BMP, PSD, TGA, PPM écrits, BMP et PSD relus), la rotation, la taille de l'image, les symétries et les filtres, le flou directionnel et la netteté, l'extrusion 3D avec l'export OBJ et le rendu de la zone de travail, puis une grande image (560 x 370). <code>PSP /TEST2</code> ouvre chacune des boîtes spécialisées dans sa boîte hôte de PM, sur une image d'essai avec un calque 3D, et l'annule (Échap) puis l'applique (Entrée).

Remarque sur le compilateur : OS2PC suit Turbo Pascal, où le nom d'une fonction sans paramètre employé dans son propre corps est un appel récursif ; Free Pascal y lit le résultat. La seule fonction de PSP.PAS écrite ainsi (ValidAngle de la boîte Rotation) est récrite dans le portage.

<h3>Outils IA : Python 3, Résumé automatique (Sumy) et Agent conversationnel</h3>

Le dossier <b>Outils IA</b> du bureau (créé s'il contient au moins un des trois programmes) regroupe trois outils d'intelligence artificielle et de traitement de la langue, chacun en un seul fichier source compilé par OS2PC :

<img width="640" height="480" alt="OS2-Zero : le dossier Outils IA du bureau" src="IMAGE/OUTILSIA.png" />

<ul>
	<li><b>Python 3</b> (PYTHON3.EXE, icône bleue et jaune) : <code>PYTHON3.PAS</code> du dépôt <b>DEV-COOLS</b> (compilateur Python vers le bytecode de CPython 3.8, machine virtuelle, invite interactive, bibliothèque standard figée), porté vers OS/2 et compilé par <code>OS2PC -COS2LX</code> : un exécutable <b>LX</b> d'OS/2 2.x/Warp qui n'importe que DOSCALLS.DLL, par ordinal, et tourne donc aussi sur un OS/2 d'origine. Un double-clic sur son icône ouvre l'invite interactive (<code>&gt;&gt;&gt;</code>) dans une <b>fenêtre OS/2</b> titrée « Python 3 » (texte gris sur fond noir, bouclier VIO), comme le fait le Workplace Shell d'OS/2 pour un programme en mode texte ; le clavier va à cette fenêtre et non plus aux autres programmes du bureau.</li>
	<li><b>Résumé automatique (Sumy)</b> (SUMY.EXE, icône d'une page surlignée et de sa fiche) : <code>SUMY.PAS</code> du dépôt <b>OCR-0</b> (clone de la commande sumy) devenu une vraie application du Presentation Manager : un petit traitement de texte en mode Mise en page dans l'esprit de WorDium (WYSIWYG : pages A4 avec ombre et marges, règle en centimètres, titres détectés, zoom de 75 à 200 %), qui ouvre les fichiers texte (UTF-8, UTF-16 ou page 850) et en produit le résumé dans un volet (en bas ou à droite), avec les phrases retenues surlignées dans le document ; enregistrement du résumé et export HTML. Les algorithmes de la commande d'origine sont repris tels quels (LexRank, TextRank, LSA, Luhn, Edmundson, SumBasic, KL-Sum, Réduction, hasard), avec la langue détectée ou choisie (anglais, français, allemand, espagnol, italien, portugais, néerlandais, tchèque, slovaque), la longueur du résumé en phrases ou en pourcentage, et les mêmes phrases que la commande sumy.</li>
	<li><b>Agent conversationnel</b> (AGENTIA.EXE, icône de deux bulles de dialogue) : un grand modèle de langage (LLM) au format <b>GGUF</b> exécuté dans OS2-Zero, sans serveur ni carte graphique, avec le téléchargement des modèles depuis <b>Hugging Face</b>. Il est décrit ci-dessous.</li>
</ul>

<table>
	<tr>
		<td align="center"><img src="IMAGE/SUMY1.png" width="400" alt="Sumy : document et résumé"><br><i>Sumy : le document, les phrases retenues surlignées et le volet du résumé</i></td>
		<td align="center"><img src="IMAGE/SUMY2.png" width="400" alt="Sumy : menu Résumé"><br><i>Menu Résumé : les neuf algorithmes de sumy</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/SUMY3.png" width="400" alt="Sumy : ouvrir un fichier"><br><i>Ouvrir un fichier texte</i></td>
		<td align="center"><img src="IMAGE/SUMY4.png" width="400" alt="Sumy : résumé à droite"><br><i>Résumé à droite ; un clic sur une phrase la retrouve dans le document</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/PYTHON3.png" width="400" alt="Python 3 dans une fenêtre OS/2"><br><i>Python 3 dans une fenêtre OS/2</i></td>
		<td></td>
	</tr>
</table>

<b>L'Agent conversationnel (APPS/AGENTIA.PAS)</b> reprend le moteur de <b>LLAMA-CLI.PAS</b> du dépôt <b>VIE</b> (clone Pascal de la commande llama-cli de llama.cpp) : lecture des fichiers GGUF, quantifications Q4_0 à Q8_0 et K-quants (Q2_K à Q6_K), IQ4, vocabulaires SPM, BPE et WPM, architectures Llama, Qwen2, Phi-3, Gemma, SmolLM..., passe avant avec cache KV, RoPE et YaRN, échantillonnage (pénalités, DRY, Top-K, Top-P, Min-P, XTC, température, Mirostat) et modèles de conversation (chatml, llama3, phi3, gemma...). Le moteur est gardé tel quel, après la résolution des branches conditionnelles ; la console et la ligne de commande sont remplacées par une fenêtre du Presentation Manager à l'apparence de Warp 3 :

<img width="640" height="480" alt="OS2-Zero : l'Agent conversationnel répond avec SmolLM2 135M" src="IMAGE/AGENTIA.png" />

<ul>
	<li>menus déroulants <b>Fichier</b> (Nouvelle conversation, Enregistrer la conversation, Quitter), <b>Édition</b> (Copier la dernière réponse, Copier toute la conversation, Coller dans le message, Effacer le message), <b>Modèle</b> (Ouvrir un modèle, Télécharger depuis Hugging Face, Décharger le modèle, Informations sur le modèle), <b>Options</b> (Paramètres de génération, Invite système, Date et heure automatiques, Journal du moteur) et <b>Aide</b>, avec mnémoniques, raccourcis et choix grisés ;</li>
	<li>en haut, le modèle chargé (nom, architecture, taille des poids, contexte) ;</li>
	<li>la conversation (Vous / Agent), écrite jeton par jeton pendant la génération, avec le gras (<code>**...**</code>), le code (<code>`...`</code>) et les titres du Markdown produit par les modèles, et une barre de défilement ;</li>
	<li>la zone de saisie de plusieurs lignes (Entrée envoie, Maj+Entrée ajoute une ligne, flèche haut rappelle le dernier message), les boutons <b>Envoyer</b> et <b>Arrêter</b> (ou Échap) ;</li>
	<li>la ligne d'état : étape en cours, barre de progression (chargement, lecture de la question, téléchargement), occupation du contexte, vitesse en jetons par seconde.</li>
</ul>

<b>Modèle → Télécharger depuis Hugging Face</b> propose des modèles adaptés (SmolLM2 135M et 360M Instruct, Qwen2.5 0.5B Instruct) ou n'importe quel dépôt <code>utilisateur/modèle</code> ; <b>Lister les fichiers</b> interroge l'API de Hugging Face (<code>api/models/.../tree/main</code>) et donne les fichiers GGUF du dépôt avec leur taille (Q4_K_M est proposé) ; <b>Télécharger</b> copie le fichier dans <code>C:\MODELES</code> (avec ses parties s'il est fractionné) en montrant la progression, puis le charge. Le client HTTPS est écrit sur TCPIP32.DLL et TLS32.DLL : proxy (<code>SET HTTPS_PROXY=hôte:port</code>, tunnel CONNECT), redirections vers le CDN, transfert par morceaux, reprise d'un téléchargement coupé (<code>Range</code>) ; un dépôt privé se lit avec <code>SET HF_TOKEN=jeton</code>, envoyé à huggingface.co seulement.

<table>
	<tr>
		<td align="center"><img src="IMAGE/AGENTIA_HF.png" width="400" alt="Agent conversationnel : Télécharger depuis Hugging Face"><br><i>Télécharger depuis Hugging Face : modèles suggérés et fichiers GGUF du dépôt</i></td>
		<td align="center"><img src="IMAGE/AGENTIA_DL.png" width="400" alt="Agent conversationnel : téléchargement en cours"><br><i>Le téléchargement en cours dans la ligne d'état</i></td>
	</tr>
</table>

Le calcul se fait dans un fil d'exécution à part (DosCreateThread) : les programmes du Presentation Manager ne sont pas préemptés, ce fil rend donc la main au bureau toutes les 20 ms environ (dans les produits matriciels et la lecture du fichier GGUF) et l'interface reste utilisable pendant qu'un jeton est calculé. Les deux fils se parlent par des variables simples (commande, état, anneau du texte de la réponse déjà converti d'UTF-8 en page de code 850) ; seul le fil de calcul utilise les AnsiString, dont les temporaires sont communs à tout le programme dans le runtime d'OS2PC. Les erreurs du moteur (<code>Fatal</code>) lèvent une exception rattrapée par ce fil au lieu de terminer le programme. Les réglages (dernier modèle, dossier, paramètres, invite système) sont gardés dans <code>C:\AGENTIA.INI</code> et le dernier modèle est rechargé au démarrage ; <code>AGENTIA fichier.gguf</code> charge un modèle donné.

Pour le portage, OS2PC suit maintenant la sémantique de Free Pascal dans les sources en <code>{$MODE OBJFPC}</code> : commentaires entre accolades imbriqués, nom de la fonction lu comme son résultat, copie des champs gérés (AnsiString, tableaux dynamiques) des enregistrements et des tableaux, <code>CompareByte</code> et conversions <code>Single(...)</code> ; DOSCALLS.DLL garde jusqu'à 2 048 objets de mémoire (les modèles en demandent beaucoup).

<h3>Technologie : Soufflerie (AVIONIX) et VCCTL (CIMENT-0)</h3>

Le dossier <b>Technologie</b> du bureau, placé juste après le dossier <b>Science</b> (créé s'il contient au moins un de ses programmes), regroupe des simulateurs d'ingénierie venus d'autres dépôts de l'auteur, chacun porté en un seul fichier source compilé par OS2PC, avec les menus, les boîtes de dialogue et l'apparence d'OS/2 Warp 3 :

<img width="640" height="480" alt="OS2-Zero : le dossier Technologie du bureau" src="IMAGE/TECHNOLOGIE.png" />

<ul>
	<li><b>Soufflerie</b> (SOUFFLE.EXE, icône d'un profil d'aile dans des lignes de courant) : soufflerie aérodynamique en deux dimensions.</li>
	<li><b>VCCTL - Ciment et béton</b> (VCCTL.EXE, icône d'un cube de voxels) : laboratoire virtuel d'essais du ciment et du béton.</li>
</ul>

<b>La Soufflerie (APPS/SOUFFLE.PAS)</b> reprend SOUFFLE.PAS du dépôt <b>AVIONIX</b> (Turbo Pascal 7 et Free Pascal, unités Graph et Crt, menus dessinés par le programme). Un profil d'aile est lu dans un fichier <b>.PRO</b> (sections <code>$nom</code>, <code>$coord</code>, <code>$endcoord</code>) ou calculé (NACA 0012 par défaut) ; il est tourné de l'angle d'attaque et placé dans la veine d'air, où 220 particules avancent à la vitesse du vent et sont déviées le long du contour, avec une traînée de 10 positions. Les calculs et toutes les fonctions de l'original sont gardés ; pour OS/2 :

<ul>
	<li>barre de menus d'OS/2 : <b>Fichier</b> (Ouvrir un profil .PRO, Profil par défaut, Recharger, Quitter), <b>Profil</b> (Information, AoA +1°, AoA -1°, AoA = 0), <b>Simulation</b> (Démarrer, Arrêter, Réinitialiser, Vent +, Vent -), <b>Affichage</b> (Profil, Corde, Grille, Particules, Traînées, Indicateur de pression, cochés) et <b>Aide</b> (Touches, À propos), avec des choix grisés quand ils sont sans effet ;</li>
	<li>veine d'air dessinée dans une image en mémoire recopiée par GpiDrawBits, simulation à la minuterie (40 ms) suspendue pendant les menus et les boîtes, ligne d'état (profil, angle d'attaque, vent, état) ;</li>
	<li>boîte grise <b>Ouvrir un profil .PRO</b> (répertoires, fichiers avec leur taille), boîtes Information, Touches et À propos ; les six profils Eppler du dépôt (EPP168 à EPP180) sont copiés sur le disque, dans le répertoire <code>C:\SOUFFLE</code> ;</li>
	<li>les touches de la version DOS (F1, F2, F3, F5, F6, Espace, + et -, 0, Pg.préc. et Pg.suiv.) et Ctrl+O ; <code>SOUFFLE fichier.PRO</code> ouvre un profil, <code>SOUFFLE /TEST</code> fait dix essais (lecture des .PRO, polygone, particules, angles extrêmes) et écrit le résultat sur COM1 ;</li>
	<li>le profil par défaut est un vrai NACA 0012 (12 % d'épaisseur) : l'original multipliait par 50 au lieu de 500.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : la Soufflerie avec le profil Eppler 174" src="IMAGE/SOUFFLE.png" />

<table>
	<tr>
		<td align="center"><img src="IMAGE/SOUFFLE_MENU.png" width="400" alt="Soufflerie : menu Affichage"><br><i>Le menu Affichage et ses coches</i></td>
		<td align="center"><img src="IMAGE/SOUFFLE_OUVRIR.png" width="400" alt="Soufflerie : Ouvrir un profil .PRO"><br><i>La boîte Ouvrir un profil .PRO avec les profils Eppler</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/SOUFFLE_GRILLE.png" width="400" alt="Soufflerie : grille et indicateur de pression"><br><i>Grille et indicateur de pression, angle d'attaque de 6°</i></td>
		<td align="center"><img src="IMAGE/SOUFFLE_INFO.png" width="400" alt="Soufflerie : Information du profil"><br><i>La boîte Information du profil NACA 0012</i></td>
	</tr>
</table>

<b>VCCTL (APPS/VCCTL.PAS)</b> reprend VCCTL.PAS du dépôt <b>CIMENT-0</b>, clone du <i>Virtual Cement and Concrete Testing Laboratory</i> : choix des matériaux (ciment Portland, cendres volantes, laitier, calcaire, fumée de silice, granulats), calcul de Bogue, formulation (rapport E/L, proportions du béton), génération d'une microstructure 3D en voxels, hydratation par automate cellulaire (cinétique des phases, température, calibrage), puis propriétés : porosité, percolation, distribution des pores, modules élastiques, résistance à la compression, conductivité et diffusivité, zone de transition autour des granulats. Toutes les fonctions sont gardées, ainsi que les fichiers VCT, MIC, CSV et BMP ; pour OS/2 :

<ul>
	<li>barre de menus d'OS/2 construite par WinCreateMenu : <b>Fichier</b>, <b>Matériaux</b>, <b>Mélange</b>, <b>Hydratation</b>, <b>Propriétés</b>, <b>Vue</b> (coupes XY, XZ, YZ, vue 3D), <b>Outils</b> (Calculateur de Bogue...) et <b>Aide</b>, avec mnémoniques, coches et choix grisés ; barre d'outils, vue de la microstructure et panneau Informations (état, temps, degré d'hydratation, chaleur, porosité, phases en % du volume) ;</li>
	<li>messages, confirmations et saisies dans des boîtes natives de PM, boîtes de paramètres, listes et graphiques dessinés dans le style d'OS/2 ;</li>
	<li>les longs calculs (génération, hydratation, percolation, pores, conductivité) rendent la main au bureau toutes les 50 ms : on peut réduire VCCTL et travailler ailleurs pendant qu'il calcule ; Échap interrompt le calcul ;</li>
	<li>les grilles de voxels (jusqu'à 100 × 100 × 100) sont allouées par DosAllocMem ; les calculs de virgule flottante sont protégés contre les débordements (mot de contrôle x87 d'OS2PC) ;</li>
	<li>cinq projets d'exemple (EXEMPLE, CENDRES, LAITIER, SCELLE, ZTI .VCT) sont copiés sur le disque, dans le répertoire <code>C:\VCCTL</code> ; <code>VCCTL /B projet.VCT resultats.CSV</code> calcule sans fenêtre (mode lot) et <code>VCCTL /TEST</code> écrit sur COM1 un essai complet, aux mêmes valeurs que l'original compilé par Free Pascal.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : VCCTL, coupe XY de la pâte hydratée à 28 jours" src="IMAGE/VCCTL.png" />

<table>
	<tr>
		<td align="center"><img src="IMAGE/VCCTL_MENU.png" width="400" alt="VCCTL : menu Matériaux"><br><i>Le menu Matériaux</i></td>
		<td align="center"><img src="IMAGE/VCCTL_3D.png" width="400" alt="VCCTL : vue 3D"><br><i>Vue 3D du cube de pâte hydratée</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/VCCTL_COURBE.png" width="400" alt="VCCTL : degré d'hydratation"><br><i>Degré d'hydratation en fonction du temps (échelle logarithmique)</i></td>
		<td align="center"><img src="IMAGE/VCCTL_DIALOGUE.png" width="400" alt="VCCTL : Conductivité et diffusivité"><br><i>Les paramètres de Conductivité et diffusivité</i></td>
	</tr>
</table>

<h3>Technologie (suite) : CHAIRGUN, COMSOL, OpenVSP et CEMGEMS</h3>

Quatre programmes de plus rejoignent le dossier <b>Technologie</b>, à la suite de la Soufflerie et de VCCTL. Comme eux, chacun est le portage en un seul fichier source, compilé par OS2PC, d'un programme d'un autre dépôt de l'auteur : la barre de menus d'OS/2 (mnémoniques, coches, articles grisés), des boîtes de dialogue grises, un dessin fait dans une image en mémoire recopiée par GpiDrawBits, et une fenêtre qui tient dans 640 × 480 en 16 couleurs. Les calculs et les formats de fichiers sont ceux des originaux : le mode <code>/TEST</code> de chacun donne sur COM1 les mêmes résultats que l'original compilé par Free Pascal sous Linux.

<ul>
	<li><b>CHAIRGUN</b> (CHAIRGUN.EXE, icône d'une lunette de visée sous une trajectoire) : balistique extérieure des carabines à air ;</li>
	<li><b>COMSOL</b> (COMSOL.EXE, icône d'une carte de couleurs sur un maillage) : simulation par éléments finis en deux dimensions ;</li>
	<li><b>OpenVSP</b> (OPENVSP.EXE, icône d'un avion en fil de fer) : modeleur d'avions paramétriques ;</li>
	<li><b>CEMGEMS</b> (CEMGEMS.EXE, icône d'aires empilées) : thermodynamique de l'hydratation du ciment.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : le dossier Technologie avec ses six programmes" src="IMAGE/TECHNOLOGIE6.png" />

<b>CHAIRGUN (APPS/CHAIRGUN.PAS)</b> reprend CHAIRGUN.PAS du dépôt <b>BALLISTICS-0</b>. Seize champs (calibre, masse, coefficient balistique, vitesse, zéro, hauteur de la lunette, portée, pas du tableau, inclinaison, vent et son angle, grossissement, clic MOA, zone utile, température, pression) décrivent le tir ; le programme dessine les trajectoires des quatre distances de zéro (10, 20, 30 et 50 m), la table de tir (point d'impact, clics, mils, vitesse) et le réticule avec ses repères de distance. Menus <b>Fichier</b> (profils .CHG, export CSV), <b>Affichage</b>, <b>Graphiques</b> (trajectoire, vitesse, énergie, dérive au vent, temps de vol), <b>Réticule</b> (Mil-Dot, Demi Mil-Dot, Duplex), <b>Outils</b> (zéro optimal, mesure du BC, estimation de la distance) et <b>Aide</b> ; les touches de l'original (F1, Pg.préc./Pg.suiv., Tab, Entrée, 1 à 4) restent. Les profils <code>CHAIRGUN.CHG</code> et <code>CAL55.CHG</code> sont copiés sur le disque, dans le répertoire <code>C:\CHAIRGUN</code>.

<img width="640" height="480" alt="OS2-Zero : CHAIRGUN après le calcul du zéro optimal" src="IMAGE/CHAIRGUN.png" />

<table>
	<tr>
		<td align="center"><img src="IMAGE/CHAIRGUN_MENU.png" width="400" alt="CHAIRGUN : menu Graphiques"><br><i>Le menu Graphiques et sa coche</i></td>
		<td align="center"><img src="IMAGE/CHAIRGUN_RETICULE.png" width="400" alt="CHAIRGUN : réticule Duplex"><br><i>Réticule Duplex et graphique du temps de vol</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/CHAIRGUN_BC.png" width="400" alt="CHAIRGUN : Mesurer le BC"><br><i>Outils : la boîte Mesurer le BC</i></td>
		<td></td>
	</tr>
</table>

<b>COMSOL (APPS/COMSOL.PAS)</b> reprend COMSOL.PAS du dépôt <b>BALLISTICS-0</b>, un petit simulateur par éléments finis dans l'esprit du logiciel du même nom : un rectangle 2D, un matériau homogène, une physique (<b>transfert thermique</b> ou <b>potentiel électrique</b>), des conditions aux quatre bords, un maillage structuré et une étude stationnaire résolue par itérations. La fenêtre montre la barre d'outils (Nouveau, Ouvrir, Enregistrer, Mailler, Calculer F5), l'<b>arbre du modèle</b> cliquable, les <b>réglages</b> du nœud choisi, la <b>carte de couleurs</b> (ou les flux, le maillage, la géométrie) et le panneau <b>Messages / Progression</b>. Menus Fichier, Modèle, Physique, Maillage, Étude, Résultats et Aide ; modèles <b>.CSM</b>, export CSV. Le calcul est découpé à la minuterie : le bureau reste utilisable, le bouton Calculer devient Annuler et Échap interrompt. Le <b>mode lot</b> de l'original (options de comsolbatch : <code>-inputfile</code>, <code>-paramfile</code>, <code>-pindex</code>, <code>-batchlog</code>, <code>-study</code>...) est gardé. <code>CHALEUR.CSM</code>, <code>ELECTRO.CSM</code> et <code>PARAMS.TXT</code> sont copiés sur le disque, dans le répertoire <code>C:\COMSOL</code>.

<img width="640" height="480" alt="OS2-Zero : COMSOL, solution convergée du transfert thermique" src="IMAGE/COMSOL.png" />

<table>
	<tr>
		<td align="center"><img src="IMAGE/COMSOL_MENU.png" width="400" alt="COMSOL : menu Résultats"><br><i>Le menu Résultats</i></td>
		<td align="center"><img src="IMAGE/COMSOL_CALCUL.png" width="400" alt="COMSOL : calcul en cours"><br><i>Calcul en cours sur une grille 40 × 40 : bouton Annuler, itérations en direct</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/COMSOL_ELECTRO.png" width="400" alt="COMSOL : potentiel électrique"><br><i>ELECTRO.CSM : potentiel électrique résolu</i></td>
		<td></td>
	</tr>
</table>

<b>OpenVSP (APPS/OPENVSP.PAS)</b> reprend OPENVSP.PAS du dépôt <b>AVIONIX</b>, modeleur d'avions paramétriques dans l'esprit d'OpenVSP de la NASA : un avion est une liste de géométries (fuselage, aile, nacelle, hélice...) aux paramètres modifiables par des curseurs (onglets Gén, Pos, Forme, Sect), affichée en 3D en fil de fer, lignes cachées ou ombré, tournée et zoomée à la souris. Menus <b>Fichier</b> (modèles .VSP, profils .PRO, exports STL, OBJ et CSV dégénéré, rapport complet), <b>Édition</b> (annuler, dupliquer, symétrie, visibilité), <b>Géométrie</b>, <b>Vue</b>, <b>Analyse</b> (CompGeom, planforme, masse et inerties, traînée parasite, ligne portante, polaires, conditions de vol) et <b>Aide</b>. Les 338 avions d'exemple du dépôt (fichiers .VSP, huit noms raccourcis en 8.3 : ALBATROS, BALTIMOR, BLERIO11, HURRICAN, MYSTER4A, PLANESPL, PLANETPL, TORNAIDS) sont copiés sur le disque, dans le répertoire <code>C:\OPENVSP</code> ; <code>OPENVSP fichier.VSP</code> en ouvre un.

<img width="640" height="480" alt="OS2-Zero : OpenVSP, B-17G en rendu ombré" src="IMAGE/OPENVSP.png" />

<table>
	<tr>
		<td align="center"><img src="IMAGE/OPENVSP_MENU.png" width="400" alt="OpenVSP : menu Vue"><br><i>Le menu Vue et ses coches</i></td>
		<td align="center"><img src="IMAGE/OPENVSP_OMBRE.png" width="400" alt="OpenVSP : DC-3 ombré"><br><i>DC3.VSP ombré, tourné et zoomé à la souris</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/OPENVSP_POLAIRES.png" width="400" alt="OpenVSP : polaires"><br><i>Analyse : polaires aérodynamiques (ligne portante)</i></td>
		<td></td>
	</tr>
</table>

<b>CEMGEMS (APPS/CEMGEMS.PAS)</b> reprend CEMGEMS.PAS du dépôt <b>CIMENT-0</b>, calculateur thermodynamique de l'hydratation du ciment dans l'esprit de GEMS : base Cemdata18 simplifiée, <b>solveur de Gibbs</b> (points intérieurs, puis polissage de Newton), cinétique de <b>Parrot-Killoh</b>, et six processus : équilibre, hydratation, mélange, lixiviation, carbonatation et sels (chlorures). La fenêtre montre la recette, le processus et la solution interstitielle (pH, force ionique, porosité, concentrations), le graphique des phases par étape et l'assemblage de phases de l'étape choisie. Menus Fichier, Recette, Processus, Résultats, Vue, Base de données, Outils (calculateur de Bogue, vérification du moteur) et Aide ; graphiques et aires empilées dans une fenêtre à part ; export CSV et BMP. Les calculs rendent la main au bureau toutes les 50 ms et Échap les interrompt. Neuf recettes d'exemple (.CGM : CEMI, CENDRES, LAITIER, LC3, BALAYAGE, SULFATES, CARBONAT, LIXIVIAT, CHLORURE) sont copiées sur le disque, dans le répertoire <code>C:\CEMGEMS</code> ; <code>CEMGEMS /B recette.CGM resultats.CSV</code> calcule sans fenêtre.

<img width="640" height="480" alt="OS2-Zero : CEMGEMS, hydratation d'un CEM I sur 365 jours" src="IMAGE/CEMGEMS.png" />

<table>
	<tr>
		<td align="center"><img src="IMAGE/CEMGEMS_MENU.png" width="400" alt="CEMGEMS : menu Recette"><br><i>Le menu Recette</i></td>
		<td align="center"><img src="IMAGE/CEMGEMS_CIMENT.png" width="400" alt="CEMGEMS : boîte Ciment"><br><i>La boîte de recette Ciment (composition minéralogique)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/CEMGEMS_AIRES.png" width="400" alt="CEMGEMS : aires empilées"><br><i>Aires empilées : volumes des phases pendant l'hydratation</i></td>
		<td></td>
	</tr>
</table>

Limites connues : OS2PC calcule en précision étendue x87 (Free Pascal en double SSE), d'où quelques écarts à la 12ᵉ décimale dans le mode lot de COMSOL et un arrondi d'affichage différent dans OpenVSP (281,6 K au lieu de 281,7 K) ; les gros avions d'OpenVSP affichent « Maillage tronqué » à la résolution 0, comme l'original ; les libellés coupés de l'arbre de COMSOL et du panneau de CEMGEMS viennent des originaux.

<h3>Exemples dans le répertoire de chaque application</h3>

Les fichiers d'exemple des applications ne sont plus à la racine du CD-ROM et du disque (les 338 avions <code>.VSP</code> d'OpenVSP y côtoyaient les programmes) : chacun est dans le répertoire de son application, sur le CD-ROM en direct comme sur le disque installé.

<table>
	<tr><th>Répertoire</th><th>Application</th><th>Exemples</th></tr>
	<tr><td><code>C:\OPENVSP</code></td><td>OpenVSP</td><td>338 avions <code>.VSP</code></td></tr>
	<tr><td><code>C:\SOUFFLE</code></td><td>Soufflerie</td><td>profils Eppler <code>EPP168.PRO</code> à <code>EPP180.PRO</code></td></tr>
	<tr><td><code>C:\VCCTL</code></td><td>VCCTL</td><td>projets <code>.VCT</code> (EXEMPLE, CENDRES, LAITIER, SCELLE, ZTI)</td></tr>
	<tr><td><code>C:\CHAIRGUN</code></td><td>CHAIRGUN</td><td><code>CHAIRGUN.CHG</code>, <code>CAL55.CHG</code></td></tr>
	<tr><td><code>C:\COMSOL</code></td><td>COMSOL</td><td><code>CHALEUR.CSM</code>, <code>ELECTRO.CSM</code>, <code>PARAMS.TXT</code></td></tr>
	<tr><td><code>C:\CEMGEMS</code></td><td>CEMGEMS</td><td>neuf recettes <code>.CGM</code></td></tr>
	<tr><td><code>C:\MATH</code></td><td>Math</td><td><code>CALCUL.M</code>, <code>ALGEBRE.M</code>, <code>GRAPHES.NB</code></td></tr>
</table>

<ul>
	<li><b>Ouvrir directement dans le bon répertoire</b> : lancée sans fichier (depuis le bureau ou l'invite), l'application se place dans son répertoire ; sa boîte <b>Ouvrir</b> montre donc tout de suite ses exemples (<i>Répertoire : C:\OPENVSP\*.VSP</i>), et on peut toujours remonter avec <code>[..]</code>.</li>
	<li><b>Ligne de commande</b> : <code>OPENVSP C172.VSP</code>, <code>VCCTL /B LAITIER.VCT</code>, <code>CEMGEMS /B CEMI.CGM</code>, <code>COMSOL -inputfile CHALEUR.CSM -paramfile PARAMS.TXT</code>, <code>MATH CALCUL.M</code>... : un nom sans chemin absent du répertoire courant est cherché dans le répertoire de l'application. Les modes <code>/TEST</code> trouvent ainsi leurs exemples (<code>OPENVSP /TEST /TOUS</code> relit les 338 avions de <code>C:\OPENVSP</code>) et donnent les mêmes résultats qu'avant.</li>
	<li><b>MAKEISO</b> (TOOLS/MAKEISO.PAS) fait maintenant un répertoire du CD-ROM de chaque sous-répertoire rencontré par un joker (un niveau, entrées « . » et « .. », tables des chemins L et M) ; les fichiers restent en 8.3.</li>
	<li><b>INSTALL</b> recopie ces répertoires sur le disque dur (créés par DosCreateDir), avec tous leurs fichiers.</li>
	<li><b>BUILD.sh</b> et <b>BUILD.BAT</b> copient les exemples dans <code>CD\OPENVSP</code>, <code>CD\SOUFFLE</code>... et retirent les copies laissées à la racine par une construction précédente.</li>
</ul>

<table>
	<tr>
		<td align="center"><img src="IMAGE/OPENVSP_OUVRIR.png" width="400" alt="OpenVSP : la boîte Ouvrir dans C:\OPENVSP"><br><i>OpenVSP lancé sans fichier : Ouvrir montre C:\OPENVSP</i></td>
		<td align="center"><img src="IMAGE/OPENVSP_A10.png" width="400" alt="OpenVSP : A10.VSP ouvert depuis C:\OPENVSP"><br><i>A10.VSP ouvert depuis C:\OPENVSP</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/MATH_REP.png" width="400" alt="Math : la boîte Ouvrir dans C:\MATH"><br><i>Math : Ouvrir un carnet dans C:\MATH</i></td>
		<td></td>
	</tr>
</table>

<h3>Gestionnaire des tâches (TASKMGR.PAS)</h3>

L'OS/2 d'origine n'avait <b>pas de gestionnaire des tâches</b> : la Liste des fenêtres (Ctrl+Échap) permettait seulement de passer d'un programme à l'autre ou d'en fermer un, sans rien dire de l'occupation du processeur ni de la mémoire. OS/2-0 en ajoute un : <b>TASKMGR.PAS</b> (TASKMGR.EXE) reprend la présentation et les fonctions du Gestionnaire des tâches de Windows XP, avec l'apparence d'OS/2 Warp 3 (fond gris, reliefs, onglets de carnet, cadres de groupe gravés, boutons de PM). On l'ouvre par le menu contextuel du bureau (<b>Gestionnaire des tâches</b>) ou par son objet du dossier <b>Système OS2-Zero</b> (icône d'un moniteur avec sa courbe).

<table>
	<tr>
		<td align="center"><img src="IMAGE/TASKMGR_PERF.png" width="400" alt="Gestionnaire des tâches : Performances"><br><i>Performances : utilisation du processeur (temps du noyau en rouge) et de la mémoire, pendant le lancement de Klondike puis de Mahjongg</i></td>
		<td align="center"><img src="IMAGE/TASKMGR_PROC.png" width="400" alt="Gestionnaire des tâches : Processus"><br><i>Processus : nom, PID, processeur, mémoire, fils et session de chaque processus, triés par colonne</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/TASKMGR_RESEAU.png" width="400" alt="Gestionnaire des tâches : Réseau"><br><i>Réseau : trames par seconde de l'interface lan0 (carte Intel PRO/1000, adresse obtenue par DHCP)</i></td>
		<td></td>
	</tr>
</table>

<table>
	<tr><th>Onglet</th><th>Contenu</th></tr>
	<tr><td><b>Applications</b></td><td>Fenêtres principales des programmes (cadres de PMWIN avec un titre) et sessions plein écran. <b>Fin de tâche</b> (WM_CLOSE à la fenêtre, ou arrêt des processus de la session), <b>Basculer vers</b> (double clic, Entrée), <b>Nouvelle tâche...</b> (dialogue « Créer une nouvelle tâche » : le programme est cherché dans le répertoire courant, le PATH et C:\ ; un programme de PM démarre dans la session de PM, les autres dans une nouvelle session ; .CMD et .BAT par CMD.EXE).</td></tr>
	<tr><td><b>Processus</b></td><td>Nom de l'image et type (PM, VIO, LX, DOS), PID, utilisation du processeur (%), mémoire (fenêtre du processus, blocs du tas du noyau, grands blocs), nombre de fils, session ; le <b>Processus inactif</b> et le noyau (<b>OS2KRNL</b>) ; tri en cliquant les titres des colonnes. <b>Terminer le processus</b> (Suppr), après confirmation : DosKillProcess.</td></tr>
	<tr><td><b>Performances</b></td><td>Jauge et historique de l'utilisation du processeur (vert vif sur grille vert sombre qui défile ; temps du noyau en rouge : menu Affichage), jauge et historique de la mémoire utilisée (jaune) ; <b>Totaux</b> (handles, fils, processus), <b>Mémoire physique</b> (totale, disponible, disque virtuel), <b>Charge dédiée</b> (totale, limite, maximale), <b>Mémoire du noyau</b> (totale, tas des processus, noyau).</td></tr>
	<tr><td><b>Réseau</b></td><td>Historique des trames par seconde de l'interface lan0 (échelle automatique), carte et pilote, adresse MAC, état de la liaison et adresse IP, trames reçues et envoyées (TCPIP32.DLL).</td></tr>
	<tr><td><b>Utilisateurs</b></td><td>Sessions de l'utilisateur : numéro, état (actif au premier plan, arrière-plan, inactif) et titre ; <b>Basculer vers</b>, <b>Fermer la session</b> (arrête ses programmes).</td></tr>
	<tr><td>Menus et barre d'état</td><td>Fichier (Nouvelle tâche, Quitter), Affichage (Actualiser maintenant F5, fréquence d'actualisation haute 0,5 s, normale 1 s, basse 4 s ou suspendue, temps du noyau), Aide ; barre d'état : processus, utilisation du processeur, charge dédiée. Ctrl+Tab change d'onglet.</td></tr>
</table>

Le multitâche du noyau existait (tâches, ordonnanceur préemptif, sessions) ; pour le Gestionnaire des tâches, le noyau compte maintenant le temps du processeur à chaque interruption de la minuterie (100 Hz) : temps <b>inactif</b> (processeur arrêté par hlt dans la boucle d'attente), temps de chaque <b>processus</b>, temps du <b>noyau</b> (code interrompu hors du programme : noyau et DLL du système). Deux nouvelles fonctions le donnent aux programmes : <b>KrnTaskCtl 34</b> (état du système : tops, temps inactif et du noyau, mémoire physique et disponible, tas du noyau, fils, processus, handles, disque virtuel) et <b>KrnTaskCtl 35</b> (un processus : PID, parent, fils, temps du processeur, mémoire, session, type, nom et chemin). PMWIN détruit maintenant les fenêtres d'un processus terminé de force (au plus une fois par seconde, pendant l'attente des messages) et efface le curseur d'une fenêtre détruite. Les graphiques utilisent des couleurs RGB (GpiCreateLogColorTable, LCOLF_RGB) quand l'écran a plus de 16 couleurs.

<h3>Navigateur Web (BROWSER.PAS)</h3>

On a beaucoup reproché à OS/2 Warp 3 sa faiblesse sur le <b>Web</b> : à l'heure où Internet arrivait chez tout le monde, il n'offrait qu'un navigateur à part, le WebExplorer de l'Internet Access Kit, vite dépassé (ni JavaScript, ni outils pour les développeurs) et mal intégré au reste du système. OS/2-0 en a un, intégré au bureau : <b>BROWSER.PAS</b> (BROWSER.EXE). On l'ouvre par le menu contextuel du bureau (<b>Navigateur Web</b>), par son icône du bureau (un globe devant une page) ou par son objet du dossier <b>Système OS2-Zero</b> ; depuis CMD, <code>BROWSER adresse</code> l'ouvre sur une page.

<table>
	<tr>
		<td align="center"><img src="IMAGE/WEB_BUREAU.png" width="400" alt="Bureau : icône et menu contextuel du Navigateur Web"><br><i>Le Navigateur Web sur le bureau et dans son menu contextuel</i></td>
		<td align="center"><img src="IMAGE/WEB_GLADIR.png" width="400" alt="Navigateur Web : page de type Gladir.com"><br><i>Page reproduisant la structure de www.gladir.com : bandeau, colonne de rubriques, tableaux imbriqués, images</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/WEB_GOOGLE.png" width="400" alt="Navigateur Web : page de type Google"><br><i>Page reproduisant celle de www.google.ca : logo PNG, formulaire de recherche, scripts</i></td>
		<td align="center"><img src="IMAGE/WEB_JS.png" width="400" alt="Navigateur Web : démonstration JavaScript"><br><i>JavaScript : document.write, DOM modifié par un clic, horloge (setInterval), feuille CSS externe</i></td>
	</tr>
</table>

<h4>Le concept : le navigateur de DEV-COOLS, refait pour Presentation Manager</h4>

Le point de départ est le navigateur graphique <b>BROWSER.PAS</b> du dépôt <b>DEV-COOLS</b> (Turbo Pascal / Free Pascal, unité Graph, WinInet). Son architecture est gardée : lecture de la source HTML, analyseur qui construit un arbre de nœuds, moteur de rendu par balises, décodeurs d'images GIF, PNG, JPEG et BMP, historique, favoris, barre d'adresse et boutons Précédent / Suivant / Actualiser. Tout le reste est refait pour qu'il soit un vrai programme d'OS/2, qui ne pourrait pas tourner ailleurs :

<table>
	<tr><th>Élément</th><th>Avec l'apparence d'OS/2 Warp 3</th></tr>
	<tr><td>Fenêtre</td><td>Cadre de PM redimensionnable (titre, menu système, bordure), vrai menu de PM (Fichier, Affichage, Aller, Signets, Options, Aide), raccourcis (Alt+Gauche, F5, Ctrl+U, F12...), barre d'état gravée, boîtes de message et dialogues de PM.</td></tr>
	<tr><td>Barre d'outils</td><td>Boutons en relief portant des <b>icônes d'OS/2</b> créées par l'API des pointeurs et icônes (WinCreatePointerIndirect, WinDrawPointer) : Précédent, Suivant, Arrêter, Actualiser, Accueil, Signets, Code source ; grisées (DP_HALFTONED) quand l'action est impossible ; globe d'OS/2 allumé pendant le chargement, grisé ensuite.</td></tr>
	<tr><td>Contrôles</td><td>Champ d'adresse WC_ENTRYFIELD (tout sélectionné à l'activation : la frappe remplace l'adresse), barre de défilement WC_SCROLLBAR, menu contextuel par WinCreateMenu et WinPopupMenu, presse-papiers de PM.</td></tr>
	<tr><td>Dessin</td><td>GPI : couleurs RGB, polices mises à l'échelle (GpiSetCharBox), images par GpiDrawBits, à partir d'une liste d'affichage ; le défilement et les scripts ne redessinent que ce qui change. En 16 couleurs, les couleurs des pages sont ramenées à celles de la palette.</td></tr>
	<tr><td>Réseau</td><td>TCPIP32.DLL d'OS/2-0 (HTTP/1.1 : redirections, transfert « chunked », proxy HTTP), dans un fil d'exécution à part : la fenêtre reste vivante pendant le chargement (bouton Arrêter).</td></tr>
	<tr><td>Réglages</td><td>Signets, page d'accueil, proxy et options dans <b>OS2.INI</b> (application BROWSER).</td></tr>
</table>

<h4>Les problèmes corrigés</h4>

Le navigateur d'origine plantait sur <b>www.google.ca</b> et sur <b>www.gladir.com</b>. Les causes, et celles trouvées en chemin dans OS/2-0 lui-même, sont corrigées :

<table>
	<tr><th>Problème</th><th>Correction</th></tr>
	<tr><td>Le contenu des &lt;script&gt; et &lt;style&gt; était analysé comme du HTML (un <code>a&lt;b</code> d'un script ouvrait des balises sans fin)</td><td>Contenu de &lt;script&gt;, &lt;style&gt; et &lt;textarea&gt; lu comme texte brut, jusqu'à sa balise de fin.</td></tr>
	<tr><td>Pages très imbriquées (tableaux dans des tableaux), pages énormes</td><td>Profondeur de l'arbre et de la récursion bornées, tableaux aux colonnes et lignes bornées (au-delà de 12 niveaux, cellules mesurées simplement), corps des réponses et images de taille bornée, mémoire épuisée gérée (page tronquée au lieu d'un plantage).</td></tr>
	<tr><td>Accents illisibles</td><td>UTF-8 reconnu par validation des séquences complètes, converti en page de codes 850 ; entités inconnues gardées telles quelles.</td></tr>
	<tr><td>Attributs sans valeur ou mal fermés, images tronquées ou corrompues</td><td>Analyseur tolérant ; décodeurs d'images vérifiés à chaque lecture (image ignorée au lieu d'un plantage).</td></tr>
	<tr><td>Boucle sans fin dans un script</td><td>Budget d'instructions et mémoire bornée pour le JavaScript : le script est arrêté, avec un message dans la Console.</td></tr>
	<tr><td>Débordement de pile (« runtime error 216 ») sur certaines pages</td><td>Défaut du compilateur <b>OS2PC</b> : ses routines de chaînes écrivaient un octet nul <i>après</i> le 255<sup>e</sup> caractère, une case trop loin. Elles sont maintenant limitées à 254 caractères.</td></tr>
	<tr><td><code>Break</code> compilé comme un appel de procédure, appels à des procédures inexistantes acceptés sans rien dire</td><td>OS2PC : un littéral d'un caractère comme <code>')'</code> était confondu avec la ponctuation, ce qui faussait la suite de l'instruction. Il avertit aussi maintenant des procédures et fonctions non définies (et, avec -w, des variables implicites).</td></tr>
	<tr><td>Fonction qui s'appelait elle-même sans fin (plantage TRAP 6)</td><td>OS2PC compile le nom d'une fonction lu dans son propre corps comme un appel récursif : le navigateur utilise une variable locale pour le résultat.</td></tr>
	<tr><td>Calculs en virgule flottante faux quand plusieurs programmes tournent</td><td>Noyau : l'état du coprocesseur x87 est sauvé et rendu à chaque changement de tâche (FNSAVE, FRSTOR).</td></tr>
	<tr><td>F12 agissait comme F5</td><td>PMWIN : codes de balayage de F11 et F12 (0x57 et 0x58) traduits en VK_F11 et VK_F12.</td></tr>
	<tr><td>Page qui clignotait chaque seconde avec une horloge en JavaScript</td><td>Redessin partiel : après chaque mise en page, seules les opérations de dessin qui ont changé sont invalidées.</td></tr>
</table>

Pour s'en assurer, le moteur (analyseur, CSS, mise en page, JavaScript) est aussi compilé par Free Pascal sur l'hôte, avec vérification des bornes, et passé au <b>test aléatoire</b> : 400 pages HTML et 600 scripts déformés au hasard, sans aucun plantage ; puis 40 pages dans OS/2-0 sous QEMU. Remarque : l'environnement des essais n'avait pas accès aux vrais sites ; www.google.ca et www.gladir.com ont donc été <b>reproduits</b> sur un petit serveur HTTP local (même structure, mêmes pièges : scripts, tableaux imbriqués, UTF-8, images), que QEMU voit à l'adresse 10.0.2.2.

<h4>Les possibilités</h4>

<table>
	<tr>
		<td align="center"><img src="IMAGE/WEB_MENU.png" width="400" alt="Navigateur Web : menu contextuel d'un lien"><br><i>Bouton 2 sur un lien : menu contextuel de PM</i></td>
		<td align="center"><img src="IMAGE/WEB_QR.png" width="400" alt="Navigateur Web : code QR de la page"><br><i>Créer un code QR pour cette page : à lire avec un téléphone</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/WEB_SOURCE.png" width="400" alt="Navigateur Web : code source"><br><i>Code source (view-source:, Ctrl+U) numéroté et coloré</i></td>
		<td align="center"><img src="IMAGE/WEB_INSPECTEUR.png" width="400" alt="Outils de développement : Inspecteur"><br><i>F12, Inspecteur : élément choisi à la souris, encadré en orange dans la page</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/WEB_CONSOLE.png" width="400" alt="Outils de développement : Console"><br><i>Console : expressions évaluées, erreurs, DOM modifié en direct</i></td>
		<td align="center"><img src="IMAGE/WEB_RESEAU.png" width="400" alt="Outils de développement : Réseau"><br><i>Réseau : chaque requête de la page (état, type, taille, durée)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/WEB_STYLE.png" width="400" alt="Outils de développement : Éditeur de style"><br><i>Éditeur de style : la couleur du titre changée en direct dans demo.css</i></td>
		<td align="center"><img src="IMAGE/WEB_DEBOGUEUR.png" width="400" alt="Outils de développement : Débogueur"><br><i>Débogueur : scripts de la page, internes et externes</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/WEB_HTTPS.png" width="400" alt="Navigateur Web : https://www.gladir.com/ en TLS 1.3"><br><i>https://www.gladir.com/ (le vrai site) en TLS 1.3 par TLS32.DLL : la barre d'état indique la connexion chiffrée</i></td>
		<td></td>
	</tr>
</table>

<h4>HTTPS : TLS32.DLL</h4>

Les adresses <b>https://</b> sont chiffrées par <b>TLS32.DLL</b> (DLL/TLS32.PAS), entièrement écrite en Pascal pour OS/2-0 : <b>TLS 1.3</b> (RFC 8446, suite TLS_AES_128_GCM_SHA256) et, pour les serveurs qui ne le connaissent pas, <b>TLS 1.2</b> (ECDHE-RSA et ECDHE-ECDSA avec AES-128-GCM et SHA-256). L'échange de clés se fait en <b>X25519</b> (RFC 7748). SHA-256, HMAC, HKDF, la PRF de TLS 1.2, AES-128 et GCM sont aussi écrits en Pascal, sans entiers de 64 bits (OS2PC n'en a pas). Le chiffrement a été vérifié avec les vecteurs d'essai des normes, puis en connexion avec OpenSSL (TLS 1.3, TLS 1.2 RSA et ECDSA, demande de certificat client) et avec de vrais sites. Le Navigateur Web et <code>WGET https://...</code> s'en servent ; avec un proxy, la connexion passe par un tunnel <code>CONNECT</code>.
Le navigateur masque les exceptions du coprocesseur (arithmétique IEEE du JavaScript : <code>1/0</code> donne <code>Infinity</code>) : le runtime d'OS2PC les démasque comme Free Pascal, et sous VirtualBox (virtualisation matérielle, CR0.NE) le calcul de <code>Infinity</code> arrêtait le navigateur (SYS3175, TRAP 0010) dès qu'une page comme https://www.gladir.com/ exécutait son JavaScript ; QEMU, en émulation, ne lève pas cette exception.
<b>Limite :</b> la chaîne de certificats du serveur n'est <b>pas vérifiée</b> (OS/2-0 n'a pas de magasin d'autorités de certification). La connexion est chiffrée et le message Finished du serveur est vérifié, mais un intermédiaire actif pourrait se faire passer pour le serveur ; la barre d'état le rappelle (« certificat non vérifié »). Un serveur qui n'accepte que la courbe P-256 pour l'échange de clés refuse la connexion.

<table>
	<tr><th>Fonction</th><th>Détails</th></tr>
	<tr><td><b>Pages</b></td><td>HTML (titres, paragraphes, listes, tableaux, formulaires, liens, ancres, &lt;meta refresh&gt;), CSS (feuilles &lt;link&gt; et &lt;style&gt;, attribut style ; couleurs, fonds, polices, alignement, marges et espacements), images GIF, PNG, JPEG et BMP, pages text/plain, adresses http://, file:///C:/... et about:home. Enregistrer sous : les octets reçus tels quels, avec confirmation avant de remplacer un fichier.</td></tr>
	<tr><td><b>JavaScript</b></td><td>Moteur Jx (ECMAScript 2025, voir « Le moteur de Pasdows95 » plus bas), qui remplace le sous-ensemble d'ECMAScript 5 et 6 d'origine : var, let, const, fonctions et fonctions fléchées, objets, tableaux (map, filter, reduce, forEach...), chaînes, décomposition (...), switch, try/catch, for-in/for-of, Math, Date, JSON ; document.write, DOM (getElementById, querySelector, innerHTML, textContent, style, classList, createElement, appendChild...), événements (onclick, addEventListener, onload, DOMContentLoaded, onsubmit, onchange, survol), setTimeout et setInterval, location, history, alert.</td></tr>
	<tr><td><b>Code source</b></td><td>view-source:adresse, Ctrl+U ou menu Affichage : lignes numérotées ; balises, attributs, valeurs, commentaires, scripts et styles en couleurs.</td></tr>
	<tr><td><b>Menu contextuel</b></td><td>Bouton 2 dans la page : Ouvrir le lien, Code QR du lien, Copier l'adresse du lien (presse-papiers de PM), Précédent, Suivant, Actualiser, Voir le code source, Enregistrer sous..., Créer un code QR pour cette page, Inspecter (F12). Les actions impossibles sont grisées.</td></tr>
	<tr><td><b>Code QR</b></td><td>Générateur écrit pour OS/2-0 : versions 1 à 10 (jusqu'à 271 octets), niveau de correction L, blocs Reed-Solomon entrelacés, choix du meilleur des 8 masques. Vérifié par un vérificateur indépendant (format BCH, syndromes Reed-Solomon) et, module par module, sur la capture d'écran.</td></tr>
	<tr><td><b>Outils de développement (F12)</b></td><td>Panneau ancré sous la page, à la manière de <b>Firebug</b> : <b>Inspecteur</b> (arbre du DOM repliable, attributs, style calculé ; bouton de sélection puis clic dans la page, ou Inspecter du menu contextuel), <b>Débogueur</b> (scripts internes et externes), <b>Éditeur de style</b> (double clic sur une ligne d'une feuille : la page est restylée aussitôt), <b>Console</b> (messages de console.log, warn et error, erreurs des scripts ; Entrée évalue une expression dans la page, flèches haut et bas pour l'historique), <b>Réseau</b> (état, méthode, domaine, fichier, type, taille et durée de chaque requête ; clic : détails dans la barre d'état).</td></tr>
	<tr><td><b>Presse-papiers</b></td><td>Ajouté pour l'occasion aux champs de saisie de PMWIN, avec les touches CUA d'OS/2 : Maj+Inser (coller), Ctrl+Inser (copier), Maj+Suppr (couper), et aussi Ctrl+V, Ctrl+C et Ctrl+X.</td></tr>
	<tr><td><b>Cookies</b></td><td>Cookies HTTP (RFC 6265) : <code>Set-Cookie</code> des réponses, redirections comprises (connexion à un site : 302 vers la page suivante), et en-tête <code>Cookie</code> des requêtes selon l'hôte et le chemin ; attributs Domain, Path, Max-Age, Expires, Secure et HttpOnly ; 96 cookies au plus, gardés pendant la session du navigateur ; <code>document.cookie</code> lit et écrit le même magasin (sauf les cookies HttpOnly) ; <i>Options → Effacer les cookies</i>. Les sessions des sites (PSP, ASP, PHP, UniPascal) fonctionnent donc dans le navigateur. Tableaux : sans <code>cellpadding</code>, l'espacement des cellules suit le <code>padding</code> de la feuille de style (td, th).</td></tr>
	<tr><td><b>Envoi de formulaires</b></td><td>Le corps d'un POST n'est plus limité à 255 caractères : il est construit dans un tampon de 1 Mo et envoyé par tranches de 8 Ko. <code>&lt;input type="file"&gt;</code> : bouton <i>Parcourir...</i> qui ouvre la boîte <i>Joindre un fichier</i> (chemin du fichier local, vérifié) ; un formulaire <code>enctype="multipart/form-data"</code> envoie ses champs et le contenu des fichiers (type d'après l'extension), texte en UTF-8. Les boîtes de saisie du navigateur sélectionnent le texte proposé : la frappe le remplace. Une zone de texte (<code>&lt;textarea&gt;</code>) longue ou sur plusieurs lignes part entière avec le formulaire, fins de ligne comprises (elle n'est pas modifiable dans le navigateur, dont l'édition se fait sur une ligne).</td></tr>
	<tr><td><b>Diagnostic</b></td><td><code>SET BROWSER_TRACE=1</code> dans CONFIG.SYS recopie la console et les étapes du chargement sur la sortie standard (le port série sous QEMU).</td></tr>
</table>

Pour l'essayer sous QEMU, il faut une carte réseau : <code>qemu-system-i386 -m 64 -cdrom IMAGE/OS2CD.ISO -boot d -nic user,model=e1000</code>. Les sites en <b>https://</b> passent par <b>TLS32.DLL</b> (voir plus bas) ; un proxy HTTP reste possible (menu Options - Proxy, ou <code>SET HTTP_PROXY=hôte:port</code> : tunnel CONNECT). Du navigateur d'origine, ne sont pas encore repris : les flux RSS/Atom, les cadres &lt;iframe&gt; affichés dans la page (ils sont remplacés par un lien), la liste des répertoires ftp://, le texte des PDF et les images SVG.

<h4>Le moteur de Pasdows95 : CSS 2, JavaScript Jx et fluidité</h4>

Le navigateur était devenu le maillon faible : <b>www.gladir.com</b> y était à peine reconnaissable à côté de Chrome ou de Firefox. Entre-temps, le BROWSER.PAS de <b>Pasdows95</b> (porté au départ de cette version d'OS/2-0) avait beaucoup progressé. Ses apports sont ramenés dans OS/2-0, toujours en un seul fichier source et adaptés à Presentation Manager :

<table>
	<tr><th>Apport</th><th>Détails</th></tr>
	<tr><td><b>Rendu CSS 2</b></td><td>Modèle de boîtes (marges, bordures, rembourrage, largeurs en % et <code>calc()</code>), <code>float</code> et <code>clear</code>, <code>position</code> relative, absolue et fixe, <code>display</code> (block, inline-block, table-cell, none), <code>overflow</code> (découpage par une région de PM, <code>GpiSetClipRegion</code>), images de fond (<code>background-image</code>, <code>-repeat</code>, <code>-position</code>), cascade, héritage et requêtes <code>@media</code>.</td></tr>
	<tr><td><b>JavaScript Jx</b></td><td>Moteur complet <b>ECMAScript 2025</b> : analyseur, compilateur en code octet, machine virtuelle, ramasse-miettes ; classes (champs privés), générateurs, promesses, <code>async</code>/<code>await</code>, modules, expressions régulières Unicode, <code>Map</code>/<code>Set</code>, méthodes récentes (<code>toSorted</code>, <code>Object.groupBy</code>...). Liaison avec le DOM : document, éléments, événements, minuteries, <code>localStorage</code>, <code>fetch</code> et <code>XMLHttpRequest</code>, <code>document.cookie</code>.</td></tr>
	<tr><td><b>Cookies</b></td><td>Magasin conforme à la RFC 6265 et aux préfixes <code>__Secure-</code> / <code>__Host-</code> et à <code>SameSite</code> de la RFC 6265bis.</td></tr>
	<tr><td><b>Mémoire</b></td><td>Les grandes tables (expressions régulières, cookies) sont allouées par <code>DosAllocMem</code> au démarrage : l'image de BROWSER.EXE (3 Mo) tient dans la fenêtre de 4 Mo d'un processus d'OS/2-0 (une image plus grande était refusée par le chargeur, erreur 8).</td></tr>
</table>

<b>Fluidité.</b> Un programme de Presentation Manager n'est pas préempté, et PMWIN ne lit la souris et le clavier que dans <code>WinGetMsg</code> / <code>WinPeekMsg</code> : tant que le navigateur calcule dans le fil de sa fenêtre, le pointeur et tout le bureau sont figés. C'était le « monopole » du navigateur. Toutes ses boucles longues (analyse HTML, feuilles de style, mise en page, décodage des images et <i>inflate</i>, analyse, compilation et exécution du JavaScript, ramasse-miettes) passent maintenant par <code>BwPulse</code> : au plus toutes les 40 ms, le navigateur regarde si <b>Échap</b> a été tapée (arrêt du script), puis cède le processeur par <code>DosSleep(0)</code> ; les autres programmes de PM lisent alors leurs messages et le pointeur bouge. Rien n'est distribué pendant la cession (les procédures de fenêtre du navigateur passent la main à <code>WinDefWindowProc</code>), si bien que le moteur n'est jamais réentré. La fluidité se mesure : compilé avec <code>os2pc -DBWTRACE</code>, le navigateur écrit sur COM1 tout intervalle de plus de 120 ms sans cession. Sous QEMU sans accélération matérielle (environ vingt fois plus lent qu'un vrai processeur), le pire intervalle sur gladir.com est passé de 2 040 ms (le prélude JavaScript du DOM, du code sans boucle, échappait au compteur des sauts arrière) à environ 300 ms, celui du dessin de la page la plus chargée en images ; une boucle <code>while(true){}</code> n'empêche plus de déplacer la souris, et Échap l'arrête.

<table>
	<tr>
		<td align="center"><img src="IMAGE/WEB_GLADIR_CSS2.png" width="400" alt="Navigateur Web : page d'accueil de gladir.com avec le rendu CSS 2"><br><i>Copie locale de www.gladir.com : bandeau dégradé (image de fond), logo, cases Nouvelles et Recherches flottantes, date de mise à jour écrite par le JavaScript de la page</i></td>
		<td align="center"><img src="IMAGE/WEB_GLADIR_CSS2_BAS.png" width="400" alt="Navigateur Web : bas de la page d'accueil de gladir.com"><br><i>Plus bas : colonne des rubriques avec icônes, image JPEG, statistiques</i></td>
	</tr>
	<tr>
		<td align="center"><img src="IMAGE/WEB_JX.png" width="400" alt="Navigateur Web : essai du moteur Jx et du CSS 2"><br><i>Boîtes flottantes, classe à champ privé, Map, gabarits, toSorted, Object.groupBy, événement et document.cookie</i></td>
		<td align="center"><img src="IMAGE/WEB_ECHAP.png" width="400" alt="Navigateur Web : boucle sans fin arrêtée par Échap"><br><i>Boucle <code>while(true){}</code> : la souris reste libre, Échap l'arrête (« Chargement arrete »)</i></td>
	</tr>
</table>

Comparée dans Chromium, la même page a la même structure (bandeau, logo, cases, rubriques, image, statistiques) ; les différences tiennent à la police unique de PM (8 × 16, sans les polices proportionnelles du Web) et à la palette de 16 couleurs. Le cadre <code>&lt;iframe&gt;</code> des nouvelles est remplacé par un lien <code>[Cadre : ...]</code>.

<h4>Formulaires et recherche sur Google</h4>

Essayés après la fusion, les formulaires ne fonctionnaient plus : un clic dans un champ ne lui donnait pas la saisie (la barre d'espace faisait défiler la page) et ni Entrée ni le bouton d'envoi ne partaient. La fonction <code>JsFire</code> du moteur Jx rend <b>vrai si l'événement n'est pas annulé</b> (comme <code>dispatchEvent</code>), alors que le clic, l'envoi d'un formulaire et <code>element.click()</code>, hérités de l'ancien navigateur, la lisaient à l'envers : tout clic sur un élément passait pour annulé par un script. Les autres défauts trouvés en cherchant sur Google :

<ul>
	<li><b>Champs cachés tronqués</b> : après l'exécution des scripts, les contrôles sont relevés de nouveau et les valeurs déjà saisies restaurées ; la longueur était lue dans le premier caractère de la copie (<code>ArStr</code> n'a pas d'octet de longueur). Les valeurs perdaient leurs premiers caractères : <code>hl=fr</code>, <code>source=hp</code> et <code>gbv=1</code> de Google partaient vides.</li>
	<li><b>&lt;noscript&gt;</b> est maintenant du texte brut non affiché, comme dans un navigateur dont les scripts sont actifs (norme HTML) : le <code>&lt;meta http-equiv="refresh"&gt;</code> qu'il contient (page « Activez JavaScript pour continuer à rechercher » de Google) était suivi avant l'exécution des scripts de la page.</li>
	<li><b>User-Agent</b> <code>Mozilla/5.0 (OS/2; Warp 3) OS2-Zero/1.0</code>, le même dans l'en-tête HTTP et dans <code>navigator.userAgent</code> : Google répondait « Mettez à jour votre navigateur » à l'ancien <code>Mozilla/4.0</code>.</li>
	<li><b>Libellé de bouton</b> plus large que le bouton : coupé à droite au lieu de déborder à gauche (« erche Google »). Un <code>&lt;input type="button"&gt;</code> ne dit plus que JavaScript n'est pas pris en charge.</li>
	<li><b>Alt+Flèche gauche / droite</b> (Précédent, Suivant) : PMWIN ne traduisait pas les codes étendus d'Alt+touches de déplacement (97h-A3h) ni ceux de Ctrl+Haut, Bas, Inser, Suppr en touches virtuelles.</li>
</ul>

Vérifié dans QEMU avec un petit serveur d'écho : un formulaire GET (<code>/search?q=os2+warp</code>, par Entrée ou par le bouton) et un formulaire POST (texte, case à cocher, liste, zone de texte : <code>nom=GladirXY&amp;ok=on&amp;lang=en&amp;txt=abc</code>) partent correctement, et le formulaire d'une copie locale de la page d'accueil de Google envoie tous ses champs (<code>hl=fr&amp;source=hp&amp;q=...&amp;btnG=Recherche+Google&amp;iflsig=...&amp;gbv=2</code>, <code>gbv=2</code> étant écrit par le script de la page ; <code>biw</code> et <code>bih</code>, la taille de la fenêtre, restent vides). Sur le vrai Google, la recherche part, mais le serveur de Google répond depuis l'environnement d'essai (adresse d'un centre de données) par sa page « Nos systèmes ont détecté un trafic exceptionnel » (erreur 429) : c'est un blocage de l'adresse IP par Google, pas un défaut du navigateur, et le défi JavaScript de la page de résultats n'a donc pas pu être essayé.

<table>
	<tr>
		<td align="center"><img src="IMAGE/WEB_FORMULAIRE.png" width="400" alt="Navigateur Web : formulaire rempli"><br><i>Formulaire d'essai : champ Nom modifié au clavier, case cochée, liste, zone de texte</i></td>
		<td align="center"><img src="IMAGE/WEB_FORMULAIRE_POST.png" width="400" alt="Navigateur Web : réponse du serveur au formulaire POST"><br><i>Réponse du serveur d'écho : le corps POST reçu</i></td>
	</tr>
</table>

<h3>Pascal Developer (PASDEV.PAS) et dossier Developer Kit</h3>

Le bureau a maintenant un dossier <b>Developer Kit</b> qui contient <b>Pascal Developer</b> (PASDEV.EXE), un environnement de développement intégré Pascal dans l'esprit de Borland Pascal, mais avec l'apparence d'OS/2 :

<img width="800" height="600" alt="OS/2-0 : le dossier Developer Kit du bureau et l'objet Pascal Developer" src="IMAGE/DEVKIT.png" />

<img width="800" height="600" alt="OS/2-0 : Pascal Developer, source coloré et fenêtre Messages après la compilation" src="IMAGE/PASDEV.png" />

<table>
	<tr><th>Fonction</th><th>Description</th></tr>
	<tr><td>Fenêtres MDI</td><td>Les sources s'ouvrent dans des fenêtres d'édition dessinées dans la zone de travail : barre de titre aux couleurs du système (glisser pour déplacer, double clic ou case de droite pour agrandir, case de gauche pour fermer), barres de défilement, coin de redimensionnement ; menu Fenêtre : Mosaïque, Cascade, Suivante (F6), Messages, Liste (Alt+0), Fermer tout.</td></tr>
	<tr><td>Coloration syntaxique</td><td>Mots réservés, directives <code>{$...}</code>, commentaires <code>{ }</code>, <code>(* *)</code> et <code>//</code> (même sur plusieurs lignes), chaînes et caractères <code>#nn</code>, nombres décimaux et hexadécimaux.</td></tr>
	<tr><td>Fichier, Édition, Recherche</td><td>Nouveau (Ctrl+N), Ouvrir (F3 : liste des répertoires et des sources), Enregistrer (F2), Enregistrer sous, Enregistrer tout, Fermer (Alt+F3), Quitter (Alt+X) ; Couper, Copier, Coller (presse-papiers de PM, touches CUA et Borland), Effacer, Tout sélectionner ; Rechercher (Ctrl+F), Occurrence suivante (Ctrl+L), Aller à la ligne (Ctrl+G), Ouvrir le fichier au curseur (Ctrl+Entrée, pour un <code>Uses</code> ou un <code>{$I}</code>).</td></tr>
	<tr><td>Compiler (F9)</td><td>Le source est enregistré puis compilé par <b>OS2PC.EXE</b>, le compilateur OS2PC compilé par lui-même pour OS/2-0 ; sa sortie standard est redirigée vers un fichier et ses messages (erreurs, avertissements avec leur numéro de ligne) vont dans la fenêtre <b>Messages</b> : un double clic va à la ligne en cause. Le compilateur tourne en arrière-plan (DosExecPgm asynchrone, fin attendue par un minuteur et DosWaitChild) : l'EDI et le bureau restent utilisables pendant la compilation. Une boîte <b>Compilation</b>, comme celle de Borland Pascal, montre le fichier principal, la destination, l'étape (lecture du source, déclarations, procédures et instructions, génération du code, écriture du .EXE), la ligne en cours sur le nombre de lignes, les erreurs, les avertissements, la durée et une barre de progression ; elle se ferme à la fin. Son bouton <b>Annuler</b> (ou Échap) arrête le compilateur (DosKillProcess) : la sortie déjà produite reste dans la fenêtre Messages et l'EDI est aussitôt prêt pour une nouvelle compilation. OS2PC publie sa progression avec l'option <code>-PRG</code> dans la mémoire partagée <code>\SHAREMEM\OS2PC.PRG</code> créée par Pascal Developer (aucune écriture sur disque).</td></tr>
	<tr><td>Destination</td><td>Menu Compiler : <b>OS/2 Presentation Manager</b> (par défaut, symbole <code>OS2PM</code>) ou <b>OS/2 Console</b> (symbole <code>OS2CONSOLE</code>).</td></tr>
	<tr><td>Exécuter (Ctrl+F9)</td><td>Compile si le source a changé, puis lance le programme : directement pour PM, dans une fenêtre OS/2 (pause à la fin) pour une console ; un programme compilé pour PM qui n'ouvre aucune fenêtre (ni WinInitialize ni WinCreateStdWindow : un simple WriteLn) est lui aussi lancé dans une fenêtre OS/2, sinon sa sortie ne serait visible nulle part ; Paramètres : arguments du programme.</td></tr>
	<tr><td>Information</td><td>Taille du code, des données, de la pile et du fichier .EXE, importations, lignes compilées, durée, avertissements et erreurs de la dernière compilation.</td></tr>
	<tr><td>Barre d'état et menu contextuel</td><td>Ligne et colonne du curseur, Insertion ou Refrappe (touche Ins), fichier modifié, destination ; bouton 2 de la souris (ou Maj+F10) : Couper, Copier, Coller, Effacer, Tout sélectionner, Ouvrir le fichier au curseur, Aller à la ligne, Compiler, Exécuter, Information.</td></tr>
</table>

Alt+F9 (réduire) et F10 (menu) sont des touches du système d'OS/2 : la compilation est sur F9 (le « Make » de Borland). Deux exemples sont copiés sur le CD-ROM : <b>BONJOUR.PAS</b> (fenêtre de PM) et <b>HELLO.PAS</b> (console).

<h3>Télécharger le code source d'OS2-Zero (GETSRC.PAS)</h3>

Le dossier <b>Developer Kit</b> contient aussi <b>Télécharger le code source d'OS2-Zero</b> (GETSRC.EXE) : une boîte de dialogue qui copie le code source actuel d'OS/2-0 depuis GitHub (dépôt <code>gladir/OS2-0</code>, branche par défaut) dans le dossier <b>C:\SOURCE\OS2-0\</b>. Seuls les fichiers du projet sont copiés : ni l'historique ni les données de Git (pas de dossier <code>.git</code>). À la fin, l'<b>Explorateur OS2-Zero</b> s'ouvre sur le dossier.

<img width="640" height="480" alt="OS/2-0 : Télécharger le code source d'OS2-Zero, téléchargement en cours (fichier, pourcentage, vitesse, temps restant)" src="IMAGE/GETSRC.png" />
<img width="640" height="480" alt="OS/2-0 : le code source copié, ouvert dans l'Explorateur OS2-Zero" src="IMAGE/GETSRC_FIN.png" />

<table>
	<tr><th>Fonction</th><th>Description</th></tr>
	<tr><td>Télécharger</td><td>La liste des fichiers vient de l'API de GitHub (arbre complet de la branche, <code>api.github.com</code>) ; chaque fichier est ensuite téléchargé de <code>raw.githubusercontent.com</code> en <b>https://</b> par TLS32.DLL, sur une seule connexion gardée ouverte d'un fichier à l'autre (HTTP/1.1), et les dossiers sont créés au besoin. Les noms et chemins sont ceux du dépôt.</td></tr>
	<tr><td>Mettre à jour</td><td>La liste <code>C:\SOURCE\OS2-0.LST</code> garde l'empreinte SHA-1 de Git et la taille de chaque fichier copié : seuls les fichiers nouveaux ou modifiés sont téléchargés, ceux qui ont été retirés du dépôt sont effacés. La liste est enregistrée en cours de route : après une coupure, Mettre à jour reprend où le téléchargement s'est arrêté.</td></tr>
	<tr><td>Annuler</td><td>Interrompt le téléchargement (le fichier en cours est effacé) ; une fois terminé, le bouton devient Fermer.</td></tr>
	<tr><td>Progression</td><td>Barre de progression avec pourcentage, nom du fichier en cours, nombre de fichiers et d'octets copiés, vitesse et temps restant ; le travail se fait dans un fil d'exécution à part, la fenêtre reste active.</td></tr>
	<tr><td>Images du CD-ROM</td><td>Les fichiers <code>IMAGE\*.ISO</code> (une soixantaine de Mo) ne sont copiés que si la case est cochée.</td></tr>
	<tr><td>Contrôles</td><td>Espace libre vérifié avant de commencer ; erreurs expliquées (réseau, disque, message de GitHub). L'API de GitHub permet 60 demandes par heure et par adresse sans jeton (deux par téléchargement) ; <code>SET GITHUB_TOKEN=...</code> permet d'en faire davantage. Proxy : <code>SET HTTP_PROXY=hôte:port</code>.</td></tr>
</table>

Essayé sous QEMU avec le vrai dépôt : 343 fichiers (25 Mo) copiés de raw.githubusercontent.com, puis Mettre à jour (aucun fichier à copier). La régression utilise un faux GitHub local en https:// (liste, fichiers, puis un fichier modifié, un ajouté et un retiré). Paramètres d'essai : <code>/DEST:dossier</code>, <code>/API:</code> et <code>/RAW:</code> (serveurs), <code>/AUTO</code>, <code>/UPDATE</code>, <code>/ISO</code>, <code>/NOEXPLORER</code>.

<img width="800" height="600" alt="OS/2-0 : Pascal Developer, boîte Information (taille du code et des données du programme compilé)" src="IMAGE/PASDEV_INFO.png" />

La boîte <b>À propos</b> montre Blaise Pascal écrivant OS/2 à la plume (image de 144 x 176 pels en 16 couleurs, tramée, rangée par rangée dans le source) :

<img width="800" height="600" alt="OS/2-0 : Pascal Developer, boîte À propos (Blaise Pascal écrivant OS/2)" src="IMAGE/PASDEV_APROPOS.png" />

<b>Constantes chaîne jointes</b> : <code>Const C = 'abc' + 'def';</code> ne gardait que le premier morceau (<code>'abc'</code>) ; le reste de l'expression était sauté jusqu'au point-virgule. OS2PC joint maintenant, comme Turbo Pascal, les littéraux, les caractères (<code>#13#10</code>, <code>^M</code>) et les constantes chaîne ou caractère déjà déclarées (<code>B = A + '-' + #13#10;</code>, <code>'P' + 'Q'</code>) ; un nom de constante chaîne seul (<code>B = A;</code>) garde sa valeur chaîne (il valait 0). Compilés avec l'ancien et le nouveau compilateur, 209 des 211 programmes du dépôt donnent des fichiers identiques octet pour octet ; les deux autres avaient ce défaut : la coloration de Pascal Developer ne voyait pas la seconde moitié des mots-clés (<code>FOR</code>, <code>FUNCTION</code>, <code>IF</code>, <code>THEN</code>, <code>WHILE</code>…) et Acrodoc ne reconnaissait pas la seconde ligne des opérateurs PostScript (<code>and</code>, <code>eq</code>, <code>dup</code>, <code>exch</code>…).

Pour que OS2PC se compile lui-même et produise un OS2PC.EXE qui fonctionne sous OS/2-0, le compilateur a été corrigé : grandes tables allouées au démarrage (DosAllocMem), variables globales d'un type alias de <code>String</code>, <code>Pos</code> sur des chaînes Pascal (<code>Pos(#0, S)</code>), procédures imbriquées appelées par une procédure sœur (lien statique), variables portant le nom d'une fonction prédéfinie (<code>Mem</code>), <code>Move</code> avec recouvrement, procédure du programme prioritaire sur une prédéfinie du même nom (<code>InsLine</code> de Crt), caractère <code>#0</code> conservé par le lexeur. OS2PC.EXE produit les mêmes fichiers, octet pour octet, que le compilateur construit par Free Pascal (HELLO, TREE, KLONDIKE, BONJOUR, et PASDEV lui-même). OS2PC écrit le fichier .EXE par un tampon de 64 Ko : il l'écrivait octet par octet, et sous OS/2-0 chaque écriture devenait un DosWrite puis une écriture de secteur du disque (HPFS.IFS) ; compiler BONJOUR.PAS sur le disque dur faisait plus de 60 millions d'accès au contrôleur IDE et 817 000 lectures de l'horloge (sous VirtualBox au-dessus de Hyper-V, autant de sorties de la machine virtuelle : la compilation semblait figée), contre 2,2 millions (surtout le chargement d'OS2PC.EXE) et 45 maintenant ; les fichiers produits sont identiques octet pour octet. Ses tables n'ont <b>aucune taille maximale</b> : elles commencent petites et grandissent à la demande, tant qu'il reste de la mémoire (jetons, symboles, types, champs de record, procédures, données, constantes typées, commutateurs <code>{$I}</code> et <code>{$R}</code>, code machine, étiquettes, adresses à corriger, importations, exportations, relocalisations). Les tables d'enregistrements sont des tableaux de pointeurs vers des fiches allouées par blocs et jamais déplacées : seul le tableau des pointeurs grandit, si bien qu'une affectation comme <code>TypeTab^[T]^.Base := ParseType(...)</code> reste juste même si la fonction appelée ajoute des types (le code produit par OS2PC calcule l'adresse de gauche avant l'appel), et qu'aucun grand bloc contigu n'est nécessaire. Avant, OS2PC.EXE réservait environ 40 Mo au départ et avait des limites fixes (4 096 symboles, 384 types, 64 champs par record, 512 Ko de code, 8 192 étiquettes, 16 384 adresses à corriger…), au-delà desquelles certaines entrées étaient ignorées sans erreur. Maintenant, 64 Mo suffisent pour compiler PASDEV.PAS (4 000 lignes) dans OS/2-0, et un programme d'essai de 15 700 lignes (337 000 jetons, 6 600 symboles, plus de 700 types, un record de 100 champs, 1,6 Mo de code) se compile avec 256 Mo ; le compilateur construit par Free Pascal produit, pour tous les programmes du système, les mêmes fichiers octet pour octet qu'avant. Deux défauts faisaient échouer la compilation, dans OS/2-0, de programmes ordinaires (dès que la table des procédures dépassait 64 entrées, ou dès la 17e fonction externe), par exemple 421.PAS téléchargé par « Télécharger le code source d'OS2-Zero » : la compilation semblait ne jamais finir, ou finissait sur une fausse erreur « identificateur déjà déclaré ». D'abord, les petits blocs de <code>GetMem</code> et <code>New</code> de tous les programmes venaient du tas du noyau (quelques Mo partagés par tout le système), qu'OS2PC.EXE épuisait : <code>GetMem</code> rendait alors <code>Nil</code> sans erreur. Chaque processus prend maintenant au plus 256 Ko du tas du noyau ; ses autres petits blocs viennent de ses propres arènes, de la mémoire physique au-delà de 16 Mo (comme les grands blocs), découpées comme le tas du noyau et rendues à la fin du processus. Ensuite, OS2PC agrandissait ses tables de chaînes (<code>String[63]</code>, 64 octets avec Free Pascal) avec une taille d'élément écrite en dur (64), alors que le code produit par OS2PC donne 256 octets à toute chaîne courte : OS2PC.EXE écrivait au-delà de ces tables à partir de la 17e fonction externe. Les tailles s'écrivent maintenant <code>SizeOf(TProcStr)</code>, et OS2PC.EXE compile 421.PAS et FREECELL.PAS en des fichiers identiques, octet pour octet, à ceux du compilateur construit par Free Pascal.

<h3>OS2-Zero Debugger (APPS/OS2DBG.PAS)</h3>

Le dossier <b>Developer Kit</b> contient <b>OS2-Zero Debugger</b> (OS2DBG.EXE), un débogueur des programmes d'OS/2-0 dans l'esprit de la fenêtre CPU de Turbo Debugger, mais avec l'interface graphique d'OS/2 : fenêtre de Presentation Manager à bordure de taille, barre de menus (Fichier, Exécution, Points d'arrêt, Données, Aide), barre d'outils de boutons de PM, barre d'état, boîtes Ouvrir et Aller à l'adresse de PM, et quatre volets à barre de défilement de PM dont l'en-tête actif prend la couleur d'une barre de titre.

<img width="640" height="480" alt="OS/2-0 : le dossier Developer Kit et l'objet OS2-Zero Debugger" src="IMAGE/DEVKIT_DEBUGGER.png" />

<img width="640" height="480" alt="OS2-Zero Debugger : point d'arrêt sur CLIENTPROC du Bloc-notes (désassemblage coloré, registres, mémoire, pile)" src="IMAGE/OS2DBG.png" />

<table>
	<tr>
		<td align="center"><img src="IMAGE/OS2DBG_RETOUR.png" width="400" alt="OS2-Zero Debugger : jusqu'au retour dans PMWIN"><br><i>Alt+F8 : retour de CLIENTPROC dans PMWIN.DLL (point d'arrêt matériel)</i></td>
		<td align="center"><img src="IMAGE/OS2DBG_EXCEPTION.png" width="400" alt="OS2-Zero Debugger : exception"><br><i>Exception (division par zéro) vue avant la fin du programme</i></td>
	</tr>
</table>

<table>
	<tr><th>Volet</th><th>Contenu</th></tr>
	<tr><td>Code</td><td>Désassemblage x86 32 bits en syntaxe Intel (instructions générales, système et du coprocesseur), colonnes adresse, octets et instruction ; <b>coloration syntaxique</b> : instructions en bleu, sauts, appels et retours en rouge foncé, registres en magenta, nombres en vert, symboles en brun, mots clés (<code>dword ptr</code>, <code>rep</code>, <code>offset</code>) en gris ; étiquettes des procédures ; ligne d'EIP surlignée en jaune avec une flèche ; points d'arrêt en rouge avec une pastille ; à la ligne d'EIP, un saut conditionnel indique « saut effectué ↑/↓ » ou « pas de saut » d'après EFLAGS ; destination d'un saut ou d'un appel nommée en commentaire.</td></tr>
	<tr><td>Registres</td><td>EAX à EIP, EFLAGS, CS, DS, ES, FS (et CR2 après un défaut de page), drapeaux c z s o p a i d t ; une valeur changée par le dernier pas ou la dernière exécution est en rouge. Entrée ou double clic : modifier le registre (boîte de saisie de PM) ; Espace ou double clic sur un drapeau : l'inverser.</td></tr>
	<tr><td>Mémoire</td><td>16 octets par ligne (8 dans une fenêtre étroite) en hexadécimal et en ASCII, à partir de la section de données du programme ; les octets changés depuis la dernière reprise sont en rouge.</td></tr>
	<tr><td>Pile</td><td>Doubles mots à partir d'ESP (ligne jaune), ESP et EBP marqués ; une adresse de retour est nommée (<code>CLIENTPROC+1Ah</code>, ou le nom d'une fonction exportée d'une DLL). Entrée ou double clic : montrer la valeur dans le volet Code ou Mémoire.</td></tr>
</table>

<table>
	<tr><th>Commande</th><th>Touche</th><th>Effet</th></tr>
	<tr><td>Ouvrir un programme</td><td>Ctrl+O</td><td>Lance le programme sous le débogueur (DosExecPgm, EXEC_TRACE) ; il s'arrête à son point d'entrée. <code>OS2DBG programme [arguments]</code> le fait au démarrage ; Fichier → Arguments change les arguments.</td></tr>
	<tr><td>Exécuter</td><td>F9</td><td>Jusqu'au prochain point d'arrêt, à une exception ou à la fin du programme</td></tr>
	<tr><td>Pas à pas (entrer)</td><td>F7</td><td>Une instruction (drapeau TF), en entrant dans les appels, y compris dans les DLL</td></tr>
	<tr><td>Pas (sauter les appels)</td><td>F8</td><td>Saute <code>call</code>, <code>int</code>, <code>loop</code> et les instructions <code>rep</code></td></tr>
	<tr><td>Jusqu'au curseur</td><td>F4</td><td>Jusqu'à la ligne choisie</td></tr>
	<tr><td>Jusqu'au retour</td><td>Alt+F8</td><td>Jusqu'à l'adresse de retour de la procédure (cadre EBP)</td></tr>
	<tr><td>Pause</td><td>F12</td><td>Arrête le programme qui s'exécute</td></tr>
	<tr><td>Point d'arrêt</td><td>F2, clic dans la marge, double clic</td><td>Pose ou retire un point d'arrêt (INT 3) ; liste et suppression de tous par le menu Points d'arrêt</td></tr>
	<tr><td>Redémarrer, Terminer</td><td>Ctrl+F2, Alt+F2</td><td>Relance le programme (les points d'arrêt sont gardés) ou le termine</td></tr>
	<tr><td>Aller à l'adresse</td><td>Ctrl+G</td><td>Dans le volet actif : adresse hexadécimale, registre, symbole (<code>CLIENTPROC</code>, <code>WinGetMsg</code>), avec + et -</td></tr>
	<tr><td>Origine</td><td>Ctrl+E</td><td>Revient à EIP</td></tr>
	<tr><td>Volet suivant</td><td>Tab, Maj+Tab</td><td>Code, Registres, Mémoire, Pile</td></tr>
</table>

Les <b>symboles</b> viennent de la table des importations du programme (les appels <code>call dword ptr [PMWIN.WinGetMsg]</code> et les fonctions des DLL où l'on entre en pas à pas), de la table des exportations de chaque DLL utilisée (lue en mémoire) et de la carte <code>.MAP</code> du programme, si elle est à côté de lui : <code>OS2PC -GD PROG.PAS</code> la produit (procédures et fonctions). Une exception du programme (division par zéro, protection générale, défaut de page…) est montrée avant la fin du programme, avec son nom et l'instruction fautive ; reprendre l'exécution le termine.

Le <b>noyau</b> donne au débogueur ce qu'il faut (<code>KrnTaskCtl</code> 60 à 70, que DOSCALLS appelle pour <code>DosExecPgm</code> avec <code>EXEC_TRACE</code> ou <code>EXEC_ASYNCRESULTDB</code>) : le programme lancé est suivi en pas à pas (drapeau TF) jusqu'à son point d'entrée, où sa tâche est mise à l'arrêt (nouvel état de tâche que l'ordonnanceur saute) ; INT 1 et INT 3 d'un programme débogué arrêtent sa tâche au lieu de le terminer, et une exception le garde arrêté jusqu'à ce que le débogueur le laisse finir. Le débogueur lit l'état, les registres du cadre d'interruption (avec ou sans code d'erreur), lit et écrit la mémoire du programme (sa fenêtre de 4 Mo est projetée le temps de la copie), le modifie, le reprend en pas à pas ou non, l'arrête (TF posé dans les drapeaux sauvés de ses tâches) et le termine ; le programme débogué meurt avec son débogueur. Les DLL étant partagées par tous les processus, un arrêt temporaire dans une DLL (F4, F8 ou Alt+F8 vers PMWIN) n'écrit pas INT 3 dans leur code, ce qui tuerait les autres programmes : c'est un <b>point d'arrêt matériel</b> (DR0, DR7) que le noyau charge seulement quand il passe au programme débogué, et qu'il retire quand il est atteint (DR6).

Écrire le débogueur a montré qu'un nom de variable identique à une constante prédéfinie d'OS2PC (<code>MONO</code> de l'unité Graph) est pris pour la constante : la variable s'appelle autrement.

<h3>Web Developer (APPS/WEBDEV.PAS)</h3>

Le dossier <b>Developer Kit</b> contient aussi <b>Web Developer</b> (WEBDEV.EXE, icône d'une page de code et d'un globe), l'éditeur des pages Web d'OS/2-0, dans le genre de HomeSite mais avec l'apparence d'OS/2 : fenêtre de Presentation Manager à bordure de taille, menus déroulants d'OS/2 (<b>Fichier</b>, <b>Edition</b>, <b>Recherche</b>, <b>Affichage</b>, <b>Balises</b>, <b>Outils</b>, <b>?</b>), menus contextuels du bouton 2, boîtes de dialogue faites de contrôles de PM, reliefs gris et blanc de Warp. Un seul fichier source compilé par OS2PC, sans dépendance externe.

<img width="1024" height="768" alt="OS/2-0 : Web Developer, page PSP du site Web par défaut (arbre des dossiers, liste des fichiers, coloration syntaxique)" src="IMAGE/WEB_DEVELOPER.png" />

<ul>
	<li><b>Panneau des ressources</b> (à gauche, F9 pour le cacher) : en haut l'<b>arbre des dossiers</b> (les lecteurs, puis les sous-dossiers lus à la demande par DosFindFirst, signe + ou double clic pour déplier, flèches et Entrée au clavier), en dessous la <b>liste des fichiers</b> du dossier choisi (icône selon le type, taille ; double clic ou Entrée : ouvrir ; option <i>Fichiers Web seulement</i>). Au départ, Web Developer s'ouvre sur la racine du Site Web par défaut du Serveur Web (C:\WWW\ROOT, ou D:\WWW\ROOT). Les deux bords se déplacent à la souris.</li>
	<li><b>Éditeur</b> (à droite) : numéros de ligne, lignes de longueur quelconque, tabulations tous les 4 caractères, barres de défilement, molette, <b>onglets des documents</b> en bas (comme HomeSite, Ctrl+Tab pour passer au suivant), barre d'état (ligne et colonne, INS ou RFP, langage, encodage, fins de ligne, Modifié).</li>
	<li><b>Coloration syntaxique selon l'extension</b>, ligne par ligne avec l'état de la fin de la ligne précédente (un commentaire, une chaîne ou un bloc qui continue) :
	<ul>
		<li><b>.htm, .html</b> (et .xml, .svg) : balises en bleu marine, balises des tableaux en sarcelle, liens en vert foncé, images en rose foncé, formulaires en brun, <code>&lt;script&gt;</code> et <code>&lt;style&gt;</code> en marron, valeurs des attributs en bleu, entités (<code>&amp;amp;</code>) en rouge, commentaires en gris ; le contenu de <code>&lt;script&gt;</code> est coloré en JavaScript, celui de <code>&lt;style&gt;</code> en CSS ;</li>
		<li><b>.asp</b> : le HTML et le VBScript entre <code>&lt;% %&gt;</code> ; <b>.psp</b> : le HTML et le Pascal des Pascal Server Pages ; <b>.php</b> : le HTML et le PHP entre <code>&lt;?php ?&gt;</code> (variables <code>$nom</code> en rose foncé). Le code serveur a un fond gris pâle (option <i>Fond des blocs serveur</i>), ses délimiteurs sont en rouge, ses mots-clés en bleu marine, ses chaînes en marron, ses commentaires en vert foncé et ses nombres en sarcelle ;</li>
		<li><b>.css</b> (sélecteurs, propriétés, valeurs, <code>.classe</code> et <code>#id</code>) et <b>.js</b> ; menu Affichage → Coloration pour choisir un autre langage.</li>
	</ul></li>
	<li><b>Barre de balises</b> (onglets <i>Commun</i>, <i>Polices</i>, <i>Tableaux</i>, <i>Formulaires</i>, <i>Listes</i>, <i>Script</i>) : un bouton entoure la sélection de la balise choisie (B, I, P, H1, Lien, Image, Div...), insère une page complète, un tableau, un formulaire et ses champs, une liste, ou un bloc <code>&lt;% %&gt;</code>, <code>&lt;?php ?&gt;</code>, <code>&lt;script&gt;</code>, <code>&lt;style&gt;</code>, et les squelettes d'accès aux bases de données PSP (<code>DatabaseConnection</code>, <code>RecordSet</code>) et ASP (<code>ADODB.Connection</code>) ; le curseur se place là où il faut écrire.</li>
	<li><b>Édition</b> : annuler et rétablir sur plusieurs niveaux (la frappe d'une même ligne est regroupée), couper, copier, coller par le presse-papiers de PM (une copie interne garde les textes de plus de 16 Ko), sélection à la souris (marge : lignes entières, double clic : un mot) et au clavier (Maj + flèches, Ctrl + flèches), retrait automatique, Tab et Maj+Tab sur les lignes choisies, majuscules et minuscules, commentaire selon le langage à l'endroit du curseur (Ctrl+Maj+C : <code>&lt;!-- --&gt;</code>, <code>/* */</code>, <code>{ }</code> ou <code>'</code>), Rechercher (F3 : suivant), Remplacer tout, Aller à la ligne, balise ou parenthèse associée (Ctrl+M).</li>
	<li><b>Fichiers</b> : Nouveau (page HTML, ASP, PSP, PHP, feuille CSS ou script JavaScript, à partir d'un gabarit), Ouvrir, Recharger, Enregistrer, Enregistrer sous, Enregistrer tout, Fermer ; <code>WEBDEV fichier...</code> ouvre des fichiers. Un fichier <b>UTF-8</b> est affiché en CP850 et réenregistré en UTF-8 ; s'il contient des caractères absents de CP850, ses octets sont gardés tels quels ; les fins de ligne CR LF ou LF sont conservées (menu Affichage → Encodage pour les changer).</li>
	<li><b>Parcourir</b> (F12) : enregistre la page et l'ouvre dans le <b>Navigateur Web</b> d'OS/2-0. Si elle est dans un site du <b>Serveur Web</b> en marche (racines et liaisons lues dans WEBSRV.CFG), l'adresse est <code>http://localhost/...</code> : les pages PSP, ASP et PHP sont alors exécutées par le serveur ; sinon c'est <code>file:///...</code>.</li>
	<li><b>Exécuter la page</b> (Ctrl+F9, pages PSP, ASP et PHP) : demande une requête (<code>nom=valeur&amp;...</code>), lance <code>WEBSRV /PSPOUT</code> et montre le HTML produit (ou l'erreur de compilation ou d'exécution, avec son numéro de ligne) dans un nouvel onglet, coloré.</li>
</ul>

<img width="1024" height="768" alt="OS/2-0 : Web Developer, Parcourir (F12) ouvre http://localhost/DEMO.PSP dans le Navigateur Web" src="IMAGE/WEB_DEVELOPER_PARCOURIR.png" />

API d'OS/2 utilisées : WinCreateStdWindow, gabarits de menus (WinCreateMenu, WinPopupMenu, MM_SETITEMATTR pour les coches), WinCreateWindow (champs de saisie, boutons et cases des boîtes de dialogue), WinBeginPaint (zone à repeindre), WinFillRect, WinDrawText, WinSetCapture, WinStartTimer (curseur clignotant), WinOpenClipbrd, WinSetClipbrdData, WinQueryClipbrdData, WinSetPointer, WinMessageBox ; DosFindFirst, DosFindNext, DosQueryCurrentDisk, DosOpen, DosRead, DosWrite, DosCreateDir, DosExecPgm (Navigateur Web, Serveur Web), DosGetNamedSharedMem (état du Serveur Web), DosScanEnv.

Écrire Web Developer a rappelé que OS2PC ne distingue pas les majuscules des minuscules entre une constante et une procédure : les constantes des opérations d'annulation s'appellent <code>opSet</code>, <code>opIns</code> et <code>opDel</code>, et non <code>uSet</code> comme la procédure <code>USet</code>. PMWIN dessine le texte avec la palette de 16 couleurs (une valeur RVB passée à WinDrawText ou WinFillRect est ignorée) : le fond des blocs serveur est le gris pâle d'OS/2.

<h3>SQL Developer (APPS/SQLDEV.PAS)</h3>

Le dossier <b>Developer Kit</b> contient aussi <b>SQL Developer</b> (SQLDEV.EXE, icône d'une base de données et d'une grille), l'outil des bases de données d'OS/2-0, dans l'esprit de SQL Server Management Studio (SSMS) mais avec l'apparence d'OS/2 : fenêtre de Presentation Manager à bordure de taille, menus déroulants d'OS/2 (<b>Fichier</b>, <b>Edition</b>, <b>Affichage</b>, <b>Requête</b>, <b>Outils</b>, <b>Fenêtre</b>, <b>?</b>), menus contextuels du bouton 2, boîtes de dialogue faites de contrôles de PM, barre d'outils et barre d'état. Il reprend l'idée du prototype de DEVENV (l'Explorateur SQL Server de DEVENV.PAS du dépôt DEV-COOLS) : l'explorateur en arbre à gauche, l'éditeur SQL coloré en haut à droite, les données en grille en dessous. Un seul fichier source compilé par OS2PC, sans dépendance externe ; tout ce qu'il faut est dans OS2-0.

<img width="1024" height="768" alt="OS/2-0 : SQL Developer, Explorateur d'objets d'une base PostgreSQL (schéma public, table clientsdemo, colonnes) et ses 1000 premières lignes" src="IMAGE/SQL_DEVELOPER.png" />

<ul>
	<li><b>Explorateur d'objets</b> (à gauche, F8 pour le cacher, bord déplaçable) : les connexions, dépliées à la demande comme dans SSMS : serveur, <i>Bases de données</i>, schémas, <i>Tables</i>, <i>Vues</i>, <i>Colonnes</i> (avec leur type), <i>Index</i>, <i>Déclencheurs</i>, procédures, fonctions, séquences, <i>Sécurité</i> (rôles et utilisateurs). Le catalogue est lu par des requêtes envoyées au serveur (information_schema, pg_catalog, SHOW, sys.* de SQLCMD) pendant que l'interface reste vivante. Double clic sur une table ou une vue : <i>Sélectionner les 1000 premières lignes</i> (SELECT TOP 1000 ou LIMIT 1000) dans une nouvelle requête ; bouton 2 : Nouvelle requête, Générer le script de la table (CREATE TABLE, SELECT, INSERT, UPDATE, DELETE), Actualiser, Copier le nom, Déconnecter, Propriétés de la connexion, Supprimer la connexion.</li>
	<li><b>Éditeur SQL</b> (en haut à droite) : une requête par onglet (en haut, comme SSMS), coloration syntaxique (mots-clés, types, fonctions, chaînes, nombres, commentaires -- et /* */, identificateurs [..], `..` et "..", variables @x), numéros de ligne, annuler et rétablir, rechercher et remplacer, aller à la ligne, mise en commentaire (Ctrl+Maj+C), majuscules et minuscules, indentation. La liste <b>Base :</b> de la barre d'outils choisit la base de la requête.</li>
	<li><b>Exécuter</b> (F5, ou la sélection seule) : chaque instruction (séparées par ; ou GO) donne un onglet <b>Résultats</b> : une grille avec les numéros de ligne, les colonnes redimensionnables à la souris, NULL en gris, défilement ; l'onglet <b>Messages</b> donne les lignes touchées, les erreurs du serveur (avec leur ligne) et l'heure d'achèvement. Échap arrête une requête. Copier une cellule ou tout le résultat (avec ou sans les en-têtes), enregistrer les résultats en CSV.</li>
	<li><b>PostgreSQL</b> et <b>MariaDB/MySQL</b> : <i>Outils → Se connecter</i> (ou le bouton de la prise) : hôte, port, utilisateur, mot de passe, base ; protocole v3 de PostgreSQL (SCRAM-SHA-256, md5) et protocole 4.1 de MySQL (mysql_native_password, caching_sha2_password), les mêmes clients que le Serveur Web, non bloquants (la minuterie de la fenêtre fait avancer les échanges). Les textes UTF-8 sont affichés en CP850.</li>
	<li><b>SQL Server</b> : une base <b>.MDF</b> est ouverte par <b>SQLCMD.EXE</b> (SQLCMD.PAS, le clone de SQL Server en ligne de commande, copié de DEV-COOLS), qui reste un <b>programme séparé</b> : SQL Developer le lance pour chaque instruction (<code>SQLCMD -S base.mdf -s 0x1F -W -i requête -o résultat</code>) et lit ses résultats.</li>
	<li><b>Tables en fichiers</b> : un <i>dossier de tables</i> montre ses fichiers dBASE III (.DBF avec les mémos .DBT), CSV, Clarion et Btrieve (.DAT) et MyISAM de MySQL (.MYD, lecture seule). Le moteur SQL local de SQL Developer y exécute SELECT (DISTINCT, TOP, WHERE, GROUP BY, HAVING, ORDER BY, LIMIT et OFFSET, COUNT, SUM, AVG, MIN, MAX, CASE, LIKE, IN, BETWEEN, fonctions de chaînes), UPDATE, INSERT et DELETE ; une table lue par SELECT * se <b>modifie dans la grille</b> (F2 ou double clic, Entrée enregistre dans le fichier, Échap annule), comme dans DEVENV.</li>
	<li><b>Connexions</b> mémorisées dans SQLDEV.INI (le mot de passe seulement si la case est cochée). Paramètres : fichiers .SQL, une table (.DBF, .CSV, .DAT, .MYD) ou une base .MDF ; <code>/DIR dossier</code>, <code>/PG</code> et <code>/MY hôte:port:utilisateur:mot de passe:base</code> ; <code>/RUN</code> exécute la requête ouverte et <code>/OUT fichier</code> y écrit les résultats et les messages puis ferme le programme (essais automatiques).</li>
</ul>

<img width="1024" height="768" alt="OS/2-0 : SQL Developer, table Clients d'une base SQL Server TEST.MDF (par SQLCMD.EXE) et menu Outils, Se connecter" src="IMAGE/SQL_DEVELOPER_MDF.png" />

<img width="1024" height="768" alt="OS/2-0 : SQL Developer, table dBASE CLIENTS.DBF modifiée dans la grille puis relue" src="IMAGE/SQL_DEVELOPER_DBF.png" />

Écrire SQL Developer a montré trois pièges d'OS2PC : chaque <code>String</code> occupe 256 octets, même déclarée <code>String[20]</code> (les noms des colonnes, des nœuds de l'arbre et des jetons sont donc rangés dans des tampons, sinon l'image dépasse les 4 Mo que le chargeur accepte) ; une constante chaîne de plus de 255 caractères est acceptée sans erreur mais corrompt les données qui la suivent (les listes de mots-clés de la coloration sont coupées en morceaux) ; et le nom d'une fonction lu dans son propre corps (<code>If NodeDb = ''</code>) est un appel récursif, même sans ses paramètres, ce qui vide la pile.

<h3>PascalFlow (PF.PAS)</h3>

Le dossier <b>Developer Kit</b> contient aussi <b>PascalFlow</b> (PF.EXE, icône de cartes reliées et d'un crochet vert), un outil de flux d'automatisation dans l'esprit de Power Automate, avec l'apparence d'OS/2 : fenêtre de Presentation Manager à bordure de taille, menus déroulants d'OS/2 (<b>Fichier</b>, <b>Edition</b>, <b>Affichage</b>, <b>Flux</b>, <b>Exécuter</b>, <b>?</b>), menus contextuels du bouton 2, barre d'outils et barre d'état. Un seul fichier source, PF.PAS, compilé par OS2PC, sans dépendance externe.

<img width="1024" height="768" alt="OS/2-0 : PascalFlow, le flux Compter exécuté (Faire jusqu'à, variables) : un crochet vert sur chaque action" src="IMAGE/PASCALFLOW.png" />

<ul>
	<li><b>Le flux</b> (au centre) : un déclencheur (<i>Déclencher manuellement un flux</i>, avec jusqu'à trois entrées demandées au lancement) puis des actions, des cartes reliées par des flèches. Une <b>Condition</b> se partage en deux branches, <b>Vrai</b> et <b>Faux</b>, qui se rejoignent ensuite ; <b>Appliquer à chacun</b> (une liste séparée par ;) et <b>Faire jusqu'à</b> (une condition et un nombre maximal de tours) contiennent les actions répétées. Un bouton <b>+</b> sur chaque flèche insère une action à cet endroit (ou colle le presse-papiers).</li>
	<li><b>À gauche</b>, la barre verticale des actions qu'on greffe au flux : Variables (Initialiser, Définir, Incrémenter, Décrémenter, Ajouter à une variable, Composer), Contrôle (Condition, Appliquer à chacun, Faire jusqu'à, Attendre, Terminer), Fichiers (Lire, Écrire, Copier, Supprimer, Créer un dossier, Lister les fichiers), Interaction (Afficher un message, Demander une valeur, Écrire dans le journal), Système (Lancer un programme, Date et heure). Un clic ajoute l'action après celle qui est choisie ; on peut aussi la glisser sur un +.</li>
	<li><b>À droite</b>, les propriétés de l'action courante : le titre de sa carte, ses paramètres (champs de saisie, ou liste de choix pour l'opérateur, le type ou le statut) et le résultat de sa dernière exécution ; sans action choisie, le nom du flux.</li>
	<li><b>Menus contextuels</b> (bouton 2, ou le bouton … de la carte) : Copier, Couper, Coller après, Dupliquer, Supprimer, Monter, Descendre, Désactiver (l'action est alors ignorée), Renommer, Ajouter une action après. Une carte se déplace aussi en la glissant sur un +. Annuler et Rétablir (Ctrl+Z, Ctrl+Y) gardent quarante états.</li>
	<li><b>Valeurs</b> : <code>@{Compteur}</code> est remplacé par la valeur d'une variable, <code>@{Total + Compteur}</code>, <code>@{Compteur mod 2}</code> ou <code>@{toUpper(Nom) &amp; '!'}</code> par celle d'une expression (opérateurs + - * / mod &amp; = &lt;&gt; &lt; &gt; and or not ; fonctions concat, length, toUpper, toLower, trim, substring, replace, indexOf, contains, startsWith, endsWith, add, sub, mul, div, min, max, int, if, equals, empty, utcNow, count, item, first, last, rand, variables).</li>
	<li><b>Tester</b> (F5) exécute le flux pas à pas, en suivant l'action en cours ; <b>Exécuter manuellement</b> (Ctrl+F5) d'un trait. Un <b>crochet vert</b> marque chaque action par laquelle le flux est passé ; un <b>X rouge</b> marque l'action qui a échoué (fichier introuvable, variable inconnue, expression fausse...) ou qui a arrêté le flux en faute (Terminer avec Échec ou Annulé, Arrêter), ainsi que les conditions et boucles qui la contiennent. La barre d'état donne le résultat et la durée ; le journal de l'exécution et les variables se consultent par le menu.</li>
	<li><b>PascalFlow n'est pas un service</b> : un flux ne s'exécute qu'à la main, et tout s'arrête quand on ferme le programme.</li>
</ul>

<img width="1024" height="768" alt="OS/2-0 : PascalFlow, un flux en échec : X rouge sur la condition qui contient l'action fautive" src="IMAGE/PASCALFLOW_ECHEC.png" />

Le fichier d'un flux (<b>.pf</b>) est un <b>programme Pascal</b> : chaque action est une instruction (<code>InitialiserVariable('Compteur', 'Entier', '0');</code>), une Condition est un <code>If Condition(...) Then ... Else ...</code>, Appliquer à chacun un <code>For Element In Liste(...) Do</code>, Faire jusqu'à un <code>Repeat ... Until Condition(...) Or Limite(...)</code> ; le titre de chaque carte est dans le commentaire <code>{ @ ... }</code> qui la précède (<code>{ @- ... }</code> : action désactivée). <b>Affichage → Code Pascal</b> (F12) montre ce texte, coloré, tel qu'il sera enregistré. Le presse-papiers échange aussi les actions sous forme de Pascal. <b>Fichier → Exemples</b> charge trois flux (Bonjour, Compter jusqu'à 10, Inventaire d'un dossier) ; <code>PF fichier.pf /RUN /OUT journal</code> exécute un flux sans intervention et écrit son journal (essais automatiques).

<img width="1024" height="768" alt="OS/2-0 : PascalFlow, menu contextuel d'une action" src="IMAGE/PASCALFLOW_MENU.png" />

<img width="1024" height="768" alt="OS/2-0 : PascalFlow, le flux en Pascal (Affichage, Code Pascal)" src="IMAGE/PASCALFLOW_CODE.png" />

Écrire PascalFlow a rappelé que, dans un commentaire entre accolades, une accolade fermante (par exemple celle de <code>@{...}</code>) termine le commentaire : la documentation du source est donc entre <code>(*</code> et <code>*)</code>.

<h3>Visual Pascal (VP.PAS)</h3>

Le dossier <b>Developer Kit</b> contient aussi <b>Visual Pascal</b> (VP.EXE, icône d'une feuille en conception à côté d'une boîte à outils), un environnement de développement visuel dans l'esprit de Visual Basic 6, où le langage est le <b>Pascal</b> et le compilateur est <b>OS2PC.EXE</b>, celui d'OS/2-0. L'apparence est celle d'OS/2 : fenêtre de Presentation Manager à bordure de taille, menus déroulants d'OS/2 (<b>Fichier</b>, <b>Edition</b>, <b>Affichage</b>, <b>Projet</b>, <b>Format</b>, <b>Exécution</b>, <b>?</b>), menus contextuels du bouton 2 et barre d'état. Un seul fichier source, VP.PAS, compilé par OS2PC, sans dépendance externe.

<img width="1024" height="768" alt="OS/2-0 : Visual Pascal, la feuille de l'exemple Calculatrice en conception, le bouton = choisi et ses propriétés" src="IMAGE/VISUALPASCAL.png" />

<ul>
	<li><b>En haut</b>, la barre d'icônes horizontale : nouveau projet, ajouter une feuille, ouvrir, enregistrer, couper, copier, coller, annuler, rétablir, exécuter (F5), arrêter, afficher le code (F7), afficher l'objet (Maj+F7), créer l'EXE, aide.</li>
	<li><b>À gauche</b>, la boîte à outils verticale des contrôles : pointeur, <b>Label</b>, <b>TextBox</b>, <b>CommandButton</b>, <b>Frame</b>, <b>CheckBox</b>, <b>OptionButton</b>, <b>ListBox</b>, <b>ComboBox</b> et <b>Timer</b>. On choisit un outil et on trace le contrôle sur la feuille (ou on double-clique l'outil).</li>
	<li><b>Au centre</b>, la feuille en conception, dessinée comme une fenêtre d'OS/2 sur une grille de points de 8 pixels : poignées pour déplacer et redimensionner (souris, ou flèches et Maj+flèches), Suppr, couper, copier et coller des contrôles, premier et arrière-plan, alignement sur la grille et centrage (menu Format), annulation des modifications.</li>
	<li><b>À droite</b>, l'explorateur de projet (le projet et ses feuilles) et la fenêtre des <b>Propriétés</b> du contrôle choisi, en ordre alphabétique avec (Name) en tête : Name, Caption, Text, Left, Top, Width, Height, Enabled, Visible, Alignment, Locked, Value, List, Interval ; un clic sur la valeur l'édite (Entrée valide), les valeurs à choix (True/False, alignement) s'ouvrent en liste ou changent au double clic ; la description de la propriété s'affiche dessous.</li>
	<li><b>Le code</b> : un double clic sur un contrôle crée et ouvre la procédure de son événement (Command1_Click, Text1_Change, Form1_Load, Timer1_Timer, List1_DblClick...). Les listes <b>Objet</b> et <b>Procédure</b> en haut de la fenêtre de code mènent aux événements de chaque contrôle ; l'éditeur colore le Pascal (mots réservés, chaînes, commentaires, propriétés et méthodes des contrôles), garde l'annulation, cherche (Ctrl+F, F3) et renomme les procédures d'événements quand on renomme un contrôle.</li>
</ul>

<img width="1024" height="768" alt="OS/2-0 : Visual Pascal, la fenêtre de code de la feuille (procédure CmdEgal_Click, listes Objet et Procédure)" src="IMAGE/VISUALPASCAL_CODE.png" />

Comme en Visual Basic, le code accède aux contrôles par leurs propriétés et méthodes : <code>Text1.Text := Text1.Text + '7';</code>, <code>List1.AddItem('Ligne');</code>, <code>If Check1.Value = 1 Then ...</code>, <code>Me.Caption := 'Titre';</code>, <code>Form2.Show;</code>. Visual Pascal réécrit ces accès en appels de sa bibliothèque d'exécution (<code>VPSetText(Text1, VPText(Text1) + '7');</code>), ajoute cette bibliothèque (création des fenêtres et des contrôles de PM, aiguillage des événements) et le code des feuilles dans un programme Pascal complet (<b>Affichage → Programme généré</b> le montre), puis <b>Exécution → Exécuter</b> (F5) le compile avec OS2PC.EXE en arrière-plan et lance le programme ; <b>Arrêter</b> le termine. Les erreurs d'OS2PC s'affichent dans la fenêtre <b>Messages</b>, ramenées à la feuille et à la ligne du code de l'utilisateur ; un clic y conduit. Un identificateur non déclaré, qu'OS2PC accepte comme variable implicite, est traité comme une erreur. <b>Fichier → Créer l'EXE</b> produit un exécutable autonome.

<img width="1024" height="768" alt="OS/2-0 : Visual Pascal, la Calculatrice compilée par OS2PC et exécutée (7 + 8 = 15, puis 1 - 4 = -3, ruban)" src="IMAGE/VISUALPASCAL_EXEC.png" />

<b>Fichier → Exemples</b> charge la <b>Calculatrice</b> (pavé numérique, quatre opérations, changement de signe, racine carrée, ruban des calculs dans une ListBox qu'une CheckBox active) et la <b>Démonstration</b> des contrôles (TextBox dont l'événement Change modifie le titre de la feuille, boutons d'option groupés par un Frame, ComboBox, ListBox, Timer qui affiche l'heure, MsgBox et MsgBoxOuiNon). Les fonctions IntToStr, StrToInt, StrToFloat, FloatToStr, Heure, DateDuJour, MsgBox, MsgBoxOuiNon et Quitter sont fournies. Le projet s'enregistre dans un fichier texte <b>.VPP</b> (les feuilles, leurs contrôles et leurs propriétés, puis le code de chaque feuille). <code>VP /EXEMPLE CALCULATRICE /MAKE D:\CALC.EXE /LOG D:\VP.LOG</code> génère et compile un projet sans intervention (essais automatiques) ; <code>/RUN</code> le compile et l'exécute.

<img width="1024" height="768" alt="OS/2-0 : Visual Pascal, l'exemple Démonstration exécuté (boutons d'option dans un cadre, heure par un Timer, MsgBox)" src="IMAGE/VISUALPASCAL_DEMO.png" />

Écrire Visual Pascal a montré un autre piège d'OS2PC : le résultat d'une fonction de type <code>String</code> affecté en tête de la fonction (<code>LoadFromBuf := '';</code>) est écrasé par les appels de fonctions de chaînes qui suivent ; le résultat est donc gardé dans une variable locale et affecté à la fin. Et <code>SetStdHandle</code>, qui redirige la sortie d'OS2PC vers un fichier, n'accepte que les descripteurs ouverts par l'unité d'exécution Pascal (<code>Rewrite</code>), pas ceux de <code>DosOpen</code>.

<h3>GW-BASIC (APPS/GWBASIC.PAS)</h3>

Le dossier <b>Developer Kit</b> contient <b>GW-BASIC</b> (GWBASIC.EXE, icône d'un moniteur d'ordinateur personnel avec l'invite Ok), l'interpréteur GW-BASIC du dépôt <b>GWBASIC-0</b> (GWBASIC.PAS, version 0.83) porté sur Presentation Manager. Le programme d'origine, écrit pour Turbo Pascal et Free Pascal, s'appuyait sur les unités Crt, Graph et Printer ; dans OS2-Zero, une couche placée dans le même fichier les remplace :

<ul>
	<li><b>Écran</b> : une image en mémoire de 640 × 400 points en 16 couleurs (palette EGA modifiable par PALETTE et COLOR), recopiée dans la fenêtre par GpiDrawBits ; le mode texte de 80 ou 40 colonnes sur 25 lignes avec la police de la carte VGA (VioGetFont), la ligne des touches de fonction en bas et le curseur clignotant ; les graphiques SCREEN 1 et 7 (320 × 200), 2 et 8 (640 × 200) et 9 (640 × 350) avec PSET, LINE, CIRCLE, PAINT, DRAW, GET, PUT, VIEW et WINDOW.</li>
	<li><b>Menus d'OS/2</b> : <b>Fichier</b> (Nouveau, Ouvrir..., Enregistrer, Enregistrer sous..., Quitter), <b>Édition</b> (Copier l'écran dans le presse-papiers, Coller le texte tapé à l'invite), <b>Programme</b> (Lister, Exécuter, Continuer, Interrompre, Trace, Effacer l'écran), <b>Options</b> (Touches de fonction, 80 ou 40 colonnes, Mode texte) et <b>Aide</b> (Utilisation, Mots réservés, À propos). Les commandes des menus sont tapées à l'invite Ok, comme si l'utilisateur les avait écrites (LOAD, SAVE, LIST, RUN, CONT, TRON...).</li>
	<li><b>Fichiers</b> : la boîte Ouvrir ou Enregistrer d'OS2-Zero choisit le programme .BAS ; fermer la fenêtre (ou SYSTEM) propose d'enregistrer un programme modifié. Lancé sans programme, GW-BASIC se place dans <b>C:\GWBASIC</b>, où sont rangés les exemples : TABLE.BAS (tables de multiplication, PRINT USING), DEVINE.BAS (devinez le nombre, INPUT et RND), FONCTION.BAS (DEF FN, GOSUB, DATA, chaînes), DEMOEGA.BAS (SCREEN 9 en 16 couleurs), SPIRALE.BAS (SCREEN 2) et MUSIQUE.BAS (PLAY et SOUND). Avec un nom de fichier, <code>GWBASIC TABLE.BAS</code> exécute le programme.</li>
	<li><b>Son</b> : BEEP, SOUND et PLAY passent par la carte son (MdmPlay de MDM.DLL, onde carrée) ou, à défaut, par le haut-parleur (DosBeep). <b>SHELL</b> ouvre une session OS/2 (CMD.EXE) dans une fenêtre. LPRINT et LLIST écrivent dans GWBASIC.PRN.</li>
	<li><b>Clavier</b> : Ctrl+C, Ctrl+Pause et le menu Programme → Interrompre arrêtent le programme (« Interrompu à la ligne n ») ; ON KEY, ON TIMER et INKEY$ restent possibles : un programme en marche laisse PM traiter ses messages à intervalles réguliers, sans fil séparé, et ne bloque donc pas le bureau.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : GW-BASIC, programme FONCTION.BAS listé puis exécuté" src="IMAGE/GWBASIC.png" />

<img width="640" height="480" alt="OS2-Zero : GW-BASIC, graphiques EGA de DEMOEGA.BAS (SCREEN 9, LINE, CIRCLE, PSET)" src="IMAGE/GWBASIC_EGA.png" />

<img width="640" height="480" alt="OS2-Zero : dossier Developer Kit avec l'icône de GW-BASIC" src="IMAGE/GWBASIC_DEVKIT.png" />

Porter GW-BASIC a montré un défaut d'OS2PC : dans un <code>With</code>, un champ portant le nom d'une fonction prédéfinie (<code>Pos</code>, <code>Pred</code>, <code>Sin</code>...) était lu comme la fonction et non comme le champ (<code>With ForStk[I] Do CurrPos := Pos</code> donnait l'adresse de la routine POS, si bien que NEXT finissait en « Erreur de syntaxe »). Le champ masque maintenant la fonction, comme en Pascal. La même correction répare deux programmes déjà livrés : la fiche d'un employé de Sample Accounting (le champ SIN, numéro d'assurance sociale) et l'écriture des images compressées par Acrodoc (le champ Pred, prédicteur PNG d'un flux FlateDecode).

<h3>Macro Assembler (MASM.PAS)</h3>

<b>MASM.EXE</b> est le macro assembleur 8086 du dépôt <b>DEV-COOLS</b> (MASM.PAS), un clone de Microsoft Macro Assembler 5.x, porté sur OS2-Zero. C'est une commande en mode texte (fenêtre OS/2 ou plein écran) : un exécutable 32 bits produit par OS2PC qui assemble du code 8086 (16 bits). Elle n'a pas d'icône sur le bureau : on la tape à l'invite de CMD.EXE.
<ul>
	<li><b>Syntaxe</b> : <code>MASM [options] source[.ASM] [obj[.OBJ] [lst[.LST] [crf]]]</code> ; <code>MASM /?</code> affiche toutes les options (listage, références croisées, majuscules et minuscules, symboles /Dnom=valeur, niveau d'avertissement /W0 à /W2, mode silencieux /T...).</li>
	<li><b>Langage</b> : deux passes (références avant), segments et groupes, ASSUME, PROC et ENDP, EQU, = et TEXTEQU, macros avec paramètres et étiquettes LOCAL, REPT, IRP et IRPC, STRUC, blocs IF/IFDEF/IFB imbriqués, INCLUDE, PUBLIC et EXTRN ; le .OBJ est au format OMF d'Intel (LINK, TLINK, WLINK).</li>
	<li><b>/EXE</b> : en plus du .OBJ, MASM écrit un exécutable MS-DOS (MZ) d'un seul module ; il n'y a pas d'éditeur de liens sur le CD, /EXE en tient lieu. <code>MASM /EXE FIBO</code> puis <code>FIBO</code> : le programme s'exécute dans la machine virtuelle DOS d'OS2-Zero, dans la même fenêtre.</li>
	<li><b>Exemples</b> dans <b>C:\MASM</b> : HELLO.ASM (INT 21h, fonction 09h), ARITH.ASM (addition, soustraction, multiplication et division, affichage décimal), FIBO.ASM (les 20 premiers nombres de Fibonacci), MACRO.ASM (macros AFFICHE, ABS_AX avec LOCAL et CHIFFRE) et CALLSUB.ASM (sous-programme et paramètres passés par la pile). Tous terminent par INT 21h fonction 4Ch, qui convient à un .EXE.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : MASM /EXE ARITH puis ARITH dans une fenêtre OS/2" src="IMAGE/MASM.png" />

Le port a demandé quelques corrections :
<ul>
	<li><b>OS2PC</b> : <code>Assign</code>, <code>Reset</code>, <code>Eof</code> et <code>ReadLn</code> sur un fichier qui est un champ d'un <code>With</code> (<code>With IncStack[Top] Do Reset(F)</code>), ainsi que <code>Read</code> et <code>Write</code> sur un fichier désigné par un élément de tableau ou un champ (<code>WriteLn(St[2].F, ...)</code>), visaient une mauvaise adresse (MASM finissait en « Runtime error 103 » dès la première passe). La même correction répare les fichiers de <b>GW-BASIC</b> : PRINT#, WRITE#, INPUT# et LINE INPUT# (<code>Write(FT[N], ...)</code> dans GWBASIC.PAS) écrivent et relisent maintenant leurs données.</li>
	<li><b>MASM.PAS</b> : les étiquettes LOCAL d'une macro écrites en minuscules n'étaient pas remplacées, et leur compteur n'était pas remis à zéro entre les deux passes (« Erreur de phase ») ; une variable désignée sans <code>PTR</code> prenait toujours la taille d'un octet (<code>MUL val_b</code>, avec <code>val_b DW 56</code>, multipliait par l'octet bas : F6 au lieu de F7), elle prend maintenant la taille de sa déclaration (DB, DW, DD).</li>
	<li><b>Noyau</b> : les millisecondes de GetLocalTime n'étaient pas alignées sur la seconde de l'horloge CMOS (MASM affichait parfois une durée de 86399,9 s) ; un programme DOS lancé à l'invite d'une fenêtre OS/2 commence maintenant à la ligne du curseur de CMD.EXE au lieu d'écrire sur les premières lignes, et l'invite revient sous ce qu'il a affiché.</li>
</ul>

<h3>Compilateur Pascal/4 (PASCAL4.PAS)</h3>

<b>PASCAL4.EXE</b> est le compilateur de <b>Pascal/4</b> : Pascal/4 est au Pascal ce qu'ABAP/4 est au langage de quatrième génération de SAP. C'est le Pascal d'OS2PC (Turbo Pascal 7 avec Try/Except) auquel s'ajoutent les instructions d'un langage de gestion d'entreprise. PASCAL4 traduit un programme Pascal/4 (.P4) en un programme Pascal complet qui contient son environnement d'exécution, puis appelle <b>OS2PC.EXE</b> pour produire l'exécutable OS/2. Tout le compilateur et tout l'environnement d'exécution sont dans le seul fichier PASCAL4.PAS. C'est une commande de CMD.EXE (fenêtre OS/2 ou plein écran), dans le dossier Developer Kit pour l'installation.

<ul>
	<li><b>Syntaxe</b> : <code>PASCAL4 [options] source[.P4] [sortie.EXE]</code> ; <code>PASCAL4 /?</code> affiche les options : /P traduire seulement, /K garder le .PAS traduit, /S vérifier la syntaxe seulement, /C:chemin d'OS2PC, /LX exécutable LX (pour un OS/2 d'origine, SQLite seulement), /D:symbole, /RT:fichier et /RTOUT:fichier (environnement d'exécution externe), /U identificateurs inconnus en avertissement, /Q silencieux, /V détails. Les erreurs ont la forme <code>SOURCE.P4(ligne) Erreur : texte</code> ; code de sortie 0, 1 (erreurs du programme) ou 2 (fichier ou option).</li>
	<li><b>Types de gestion</b> : DECIMAL[p, s] et NUMERIC (nombres exacts arrondis à chaque affectation), CURRENCY[p, s, 'CAD'], QUANTITY[p, s, 'KG'], DATE, TIME, DATETIME, TIMESTAMP.</li>
	<li><b>Dictionnaire de données</b> : DOMAIN (type, DESCRIPTION, valeurs permises), TABLE persistante (KEY, NAME, REFERENCES) dont le programme lancé avec /DDL écrit les CREATE TABLE, et les clauses de validation REQUIRED, RANGE, MINIMUM, MAXIMUM, PATTERN, VALUES, DEFAULT, UNIQUE, READONLY, LABEL ; VALIDATE x et les blocs VALIDATE Type.Champ.</li>
	<li><b>Tables internes</b> : STANDARD, SORTED et HASHED TABLE OF avec leur clé ; APPEND, INSERT, COLLECT, SORT, READ TABLE (BINARY SEARCH), LOOP AT ... ENDLOOP avec AT FIRST, AT LAST, AT NEW, AT END OF, MODIFY, DELETE (ADJACENT DUPLICATES), FILTER, DESCRIBE TABLE, CLEAR, FREE, MOVE-CORRESPONDING et FIELD-SYMBOLS.</li>
	<li><b>SQL intégré</b> : SELECT (INTO, INTO TABLE, SELECT SINGLE, boucle SELECT ... ENDSELECT), INSERT, UPDATE, DELETE, MODIFY, curseurs (OPEN CURSOR, FETCH, CLOSE CURSOR), EXEC SQL ... ENDEXEC, COMMIT WORK et ROLLBACK WORK, CONNECT TO et DISCONNECT ; Sys.SubRC et Sys.DBCount comme SY-SUBRC et SY-DBCNT.</li>
	<li><b>Pilotes de bases de données</b> : <b>SQLite</b> (moteur intégré qui lit et écrit lui-même le format de fichier SQLite 3), <b>PostgreSQL</b> (protocole v3, SCRAM-SHA-256), <b>MariaDB</b>/MySQL, <b>SQL Server</b> (TDS 7.4), <b>Oracle</b> (par ORDS, le service REST d'Oracle) et <b>ODBC</b> (DSN du fichier ODBC.INI, qui désigne un des pilotes précédents). Les pilotes réseau passent par TCPIP32.DLL, sans TLS.</li>
	<li><b>Écran de sélection, formulaires, rapports</b> : PARAMETERS et SELECTOPTIONS donnent un écran de sélection généré (F8 exécute, F1 aide ; NOM=valeur et /BATCH sur la ligne de commande) ; SCREEN (écran en mode texte à la Dynpro) et FORM (disposition automatique, règles vérifiées à la saisie), CALL SCREEN ; REPORT avec TITLE, HEADER, DETAIL, SUBTOTAL BY, FOOTER, PAGEFOOTER, Sum, Count, Avg, NEWPAGE, puis PRINT : la liste s'affiche dans une liste interactive (ON LINESELECT).</li>
	<li><b>Événements et entreprise</b> : ON INITIALIZATION, ON VALIDATE, ON START, ON FINISH, ON PAGEHEADER, ON COMMAND... ; TRANSACTION ... EXCEPT ... END (annulation automatique), AUTHORITY CHECK, ENQUEUE et DEQUEUE, MESSAGE de type I, S, W ou E ; FUNCTION MODULE et CALL FUNCTION, appels distants (RFC : le programme lancé avec /RFC:port sert ses modules REMOTE, CALL FUNCTION ... DESTINATION 'hôte:port'), SUBMIT ... IN BACKGROUND (travaux d'arrière-plan) ; champs système Sys.Date, Sys.Time, Sys.UserName, Sys.TabIndex, Sys.PageNumber...</li>
	<li><b>Exemples</b> dans <b>C:\PASCAL4</b> : BONJOUR.P4 (tables internes et DECIMAL), VENTES.P4 (domaines, table persistante SQLite, écran de sélection, transaction, COLLECT, module fonction et rapport à sous-totaux), ARTICLES.P4 (validation, FORM et SCREEN, curseur, droits et verrous), BDRESEAU.P4 (le même programme sur chaque pilote : SQLite par défaut, ou PDrv=PostgreSQL PInfo='...'), TAXESRV.P4 et TAXECLI.P4 (RFC sur le port 3300), et ODBC.INI.</li>
</ul>

Compilation de BONJOUR.P4 puis exécution dans une fenêtre OS/2 :

<img width="640" height="480" alt="OS2-Zero : PASCAL4 /V BONJOUR.P4 puis BONJOUR dans une fenêtre OS/2" src="IMAGE/PASCAL4.png" />

L'écran de sélection généré pour les PARAMETERS et SELECTOPTIONS de VENTES.P4 :

<img width="640" height="480" alt="OS2-Zero : écran de sélection de VENTES.P4 (F8 = Exécuter)" src="IMAGE/PASCAL4_SEL.png" />

VENTES.P4 compilé dans OS2-Zero, après F8 : la fin de la liste et le rapport à sous-totaux (REPORT, SUBTOTAL BY Region, FOOTER) :

<img width="640" height="480" alt="OS2-Zero : rapport des ventes de VENTES.P4 avec sous-totaux par région" src="IMAGE/PASCAL4_RAP.png" />

Essais : les exemples ont été compilés par PASCAL4 et OS2PC dans OS2-Zero sous QEMU, et exécutés (SQLite) ; le compilateur et les exemples ont aussi été essayés sous Linux (Free Pascal), le pilote PostgreSQL contre PostgreSQL 16 et le pilote MariaDB contre MariaDB, la RFC entre deux programmes et ODBC par un DSN. Le pilote Oracle (ORDS) n'a été essayé que contre une simulation du service REST, et le pilote SQL Server (TDS) n'a pas encore été essayé contre un vrai serveur.

Le travail sur Pascal/4 a fait trouver une erreur d'<b>OS2PC</b> : compilé par lui-même (OS2PC.EXE dans OS2-Zero), il traduisait le caractère <code>#0</code> par une chaîne vide, car la concaténation <code>S + Chr(0)</code> de son runtime passe par une chaîne ASCIIZ et perdait le NUL. Les programmes compilés dans OS2-Zero ne reconnaissaient donc pas les touches de fonction (<code>If C = #0</code>) : F8 dans l'écran de sélection écrivait « B ». Le lexique d'OS2PC ajoute maintenant les caractères par AddCh ; un programme compilé dans OS2-Zero est identique, octet pour octet, à celui que produit OS2PC sous Linux.

<h3>Pascal/4 Developer (APPS/P4DEV.PAS)</h3>

Le dossier <b>Developer Kit</b> contient <b>Pascal/4 Developer</b> (P4DEV.EXE, icône d'une fenêtre de programme marquée d'un 4 jaune), l'environnement de développement intégré du langage <b>Pascal/4</b>. Toute l'application est dans le seul fichier <b>APPS/P4DEV.PAS</b> ; le compilateur reste un programme à part, <b>PASCAL4.EXE</b> (PASCAL4.PAS), que l'environnement lance pour chaque compilation. L'éditeur reprend celui de Pascal Developer (fenêtres multiples dans la zone de travail, barres de titre, défilement, redimensionnement), avec les menus et l'apparence d'OS/2 Warp.

<img width="640" height="480" alt="OS2-Zero : le dossier Developer Kit avec l'icône de Pascal/4 Developer" src="IMAGE/P4DEV_DEVKIT.png" />

<ul>
	<li><b>Menus</b> : Fichier (Nouveau, Nouveau à partir d'un modèle, Ouvrir, Importer ABAP/4, Enregistrer, Enregistrer sous, Enregistrer tout, Fermer, Quitter), Édition, Recherche (Rechercher, Occurrence suivante, Aller à la ligne, Ouvrir le fichier au curseur), Exécuter (Exécuter, Paramètres), Compiler (Compiler, Vérifier la syntaxe, Traduire en Pascal, Ouvrir le Pascal traduit, Information, exécutable PE pour OS2-Zero ou LX pour un OS/2 d'origine, Options du compilateur), Outils (Concepteur d'écrans et de formulaires, Importer ABAP/4), Fenêtre (Mosaïque, Cascade, Suivante, Messages, Fermer tout), Aide (Touches, Langage Pascal/4, À propos). Le bouton 2 de la souris ouvre un menu contextuel dans l'éditeur.</li>
	<li><b>Coloration</b> : les mots réservés du Pascal en bleu foncé et ceux de Pascal/4 (DECIMAL, TABLE, SELECT, REPORT, SCREEN, FORM, TRANSACTION...) en brun ; commentaires, chaînes et nombres comme dans Pascal Developer.</li>
	<li><b>Compiler</b> (F9) : l'environnement enregistre le source et lance PASCAL4.EXE en asynchrone, sa sortie redirigée vers un fichier ; la boîte <b>Compilation</b> suit la traduction puis les étapes d'OS2PC (option /PRG de PASCAL4, qui transmet la progression d'OS2PC) et peut l'annuler. Les messages des deux étapes vont dans la fenêtre <b>Messages</b> : un double clic ou Entrée sur une erreur ouvre la ligne du source .P4, ou celle du Pascal traduit pour une erreur d'OS2PC. <b>Vérifier la syntaxe</b> (Maj+F9) appelle PASCAL4 /S ; <b>Traduire en Pascal</b> garde le .PAS traduit et l'ouvre.</li>
	<li><b>Exécuter</b> (Ctrl+F9) : compile au besoin, puis lance le programme dans une nouvelle session, dans une fenêtre OS/2, par un petit fichier de commandes P4RUN.CMD écrit à côté de l'exécutable (le programme, puis PAUSE) ; quand la session se termine, Pascal/4 Developer reprend le clavier et affiche « Programme terminé. ». Si le répertoire du source est en lecture seule (CD-ROM), le source est enregistré et compilé dans le répertoire de travail.</li>
	<li><b>Importer ABAP/4</b> : un convertisseur intégré transforme un programme ABAP/4 (.ABAP, .ABP, .TXT) en Pascal/4 : DATA, TYPES, CONSTANTS, PARAMETERS, SELECT-OPTIONS, TABLES, tables internes (APPEND, READ TABLE, LOOP AT, SORT, COLLECT, DELETE...), Open SQL, WRITE et listes, FORM et PERFORM, FUNCTION et CALL FUNCTION, événements (INITIALIZATION, START-OF-SELECTION, TOP-OF-PAGE...), chaînes (CONCATENATE, SPLIT, REPLACE...) et structures de contrôle. Ce qui n'a pas d'équivalent (ABAP Objets, Dynpro, macros) devient un commentaire et un avertissement dans la fenêtre Messages (double clic : la ligne du source ABAP). Le résultat s'ouvre dans une nouvelle fenêtre (NOM.P4). Exemple : <b>C:\PASCAL4\ZVENTES.ABP</b>.</li>
	<li><b>Concepteur d'écrans et de formulaires</b> : une fenêtre avec ses propres menus (Écran, Élément, Type) où l'on place des textes, des champs de saisie, des boutons et des cadres sur une grille de 72 colonnes et 20 lignes ; on glisse un élément pour le déplacer, un double clic ouvre ses propriétés (libellé, variable, type Pascal/4, position, largeur, lecture seule). Deux genres : SCREEN (disposition libre : TEXT, FIELD AT, BUTTON AT, BOX) et FORM (disposition automatique, champs typés avec leurs règles REQUIRED, READONLY, RANGE, PATTERN...). Le concepteur lit l'écran ou le formulaire sous le curseur du source, puis l'y remplace (Appliquer), l'insère au curseur, crée un nouveau programme qui l'affiche (CALL SCREEN) ou montre son code Pascal/4.</li>
	<li><b>Modèles</b> (Fichier, Nouveau à partir d'un modèle) : programme simple, rapport à sous-totaux, table persistante et SQL, domaines et règles de validation, écran de sélection et événements, transaction, module fonction, écran et formulaire de saisie. <b>Aide, Langage Pascal/4</b> ouvre la référence du langage dans une fenêtre de l'éditeur.</li>
	<li><b>Touches</b> : F2 enregistrer, F3 ouvrir, Alt+F3 fermer, F6 fenêtre suivante, F9 compiler, Maj+F9 vérifier la syntaxe, Ctrl+F9 exécuter, Alt+X quitter, plus celles de l'éditeur de Pascal Developer. Alt+F9 n'est pas utilisé : dans OS/2, c'est le raccourci « Réduire » de la fenêtre.</li>
</ul>

ZVENTES.ABP importé : 75 instructions converties, aucun avertissement ; la fenêtre du Pascal/4 produit, marquée modifiée :

<img width="640" height="480" alt="OS2-Zero : Pascal/4 Developer, programme ABAP/4 ZVENTES importé et converti en Pascal/4" src="IMAGE/P4DEV.png" />

Compilation (Ctrl+F9) : la boîte Compilation suit la génération du code par OS2PC :

<img width="640" height="480" alt="OS2-Zero : Pascal/4 Developer, boîte Compilation pendant la génération du code" src="IMAGE/P4DEV_COMP.png" />

Le programme converti s'exécute dans une fenêtre OS/2 ; après F8 dans son écran de sélection, le rapport reste affiché jusqu'à une touche (PAUSE) :

<img width="640" height="480" alt="OS2-Zero : rapport de ZVENTES exécuté depuis Pascal/4 Developer dans une fenêtre OS/2" src="IMAGE/P4DEV_RUN.png" />

Le concepteur d'écrans : un texte, un champ glissé à la ligne 5 et un bouton, puis Nouveau prog. ; le programme produit (CLIENT.P4) compilé et exécuté :

<img width="640" height="480" alt="OS2-Zero : concepteur d'écrans et de formulaires de Pascal/4 Developer" src="IMAGE/P4DEV_FORM.png" />

<img width="640" height="480" alt="OS2-Zero : l'écran dessiné dans le concepteur, exécuté dans une fenêtre OS/2" src="IMAGE/P4DEV_ECRAN.png" />

Corrections faites pour Pascal/4 Developer :
<ul>
	<li><b>PASCAL4.PAS</b> : option <b>/PRG</b> (progression d'OS2PC pour l'environnement) ; instruction <b>NEWLINE</b> (termine la ligne commencée, comme NEW-LINE d'ABAP) ; <code>VALIDATE Type.Champ;</code> n'est plus pris pour la clause VALIDATE d'une déclaration ; la longueur d'un <code>String[n]</code> était lue après le « ] » et valait toujours 255 : un champ d'écran String[20] s'affichait sur 50 colonnes, et la taille transmise à l'environnement d'exécution était fausse.</li>
	<li>Le convertisseur ABAP/4 a été essayé sous Linux (Free Pascal) sur 28 programmes ABAP/4 d'essai ; l'importation, la compilation, l'exécution et le concepteur ont été essayés dans OS2-Zero sous QEMU.</li>
	<li><b>Gel du système pendant une compilation (corrigé)</b> : pendant la compilation d'un programme Pascal/4 depuis le disque dur, la souris ne bougeait plus et même le Gestionnaire des tâches ne répondait plus, pendant 20 à 40 secondes. PASCAL4 écrit le Pascal traduit ligne par ligne, et le runtime d'OS2PC envoie chaque morceau au système sans tampon : plus de 20 000 petites écritures pour ARTICLES.P4. Pour chacune, HPFS.IFS relisait le secteur de fin du fichier, le réécrivait, puis le pilote de disque du noyau envoyait la commande <b>CACHE FLUSH</b> (E7h en IDE, EAh en SATA) et attendait la fin du vidage. Mesuré dans QEMU pour une traduction : 22 682 écritures, 20 834 vidages et 20 718 lectures, environ 18 s passées dans le noyau, qui n'est pas préempté. Corrections :
	<ul>
		<li><b>OS2KRNL</b> : le vidage du cache des disques ATA et AHCI est <b>différé</b>. Les disques écrits sont notés, puis vidés quand le système attend (2 s après la dernière écriture), par KrnDiskCtl (vidage des tampons) et avant le redémarrage ou l'arrêt (<code>FlushAllVolumes</code>).</li>
		<li><b>HPFS.IFS</b> : le dernier secteur incomplet d'un fichier en cours d'écriture reste en mémoire (<code>TailBuf</code>) et n'est écrit qu'au changement de secteur, à la lecture de ce secteur, au changement de taille et à la fermeture ou au vidage du fichier (<code>ObjSync</code>).</li>
		<li><b>FAT32.IFS</b> : même comportement, sans changer sa logique : ses petites écritures (moins de 8 Ko) et ses secteurs partiels passent déjà par son antémémoire à écriture différée (256 secteurs), un secteur au-delà de la fin du fichier n'est pas relu (<code>SecNew</code>), et les secteurs modifiés sont écrits par groupes consécutifs à la fermeture, à FS_COMMIT ou à FS_FLUSHBUF ; il profite du vidage différé du noyau comme HPFS.IFS. Les commentaires de <code>DLL/FAT32.PAS</code> qui parlaient d'un vidage après chaque écriture ont été corrigés.</li>
		<li>Résultat pour la même traduction : 3 694 écritures, 1 vidage et 1 731 lectures (2 s au lieu de 20 à 40 s) ; compilation complète d'ARTICLES.P4 : 4 721 écritures et 1 vidage. Le pointeur bouge et la boîte de progression avance pendant toute la compilation. Le fichier traduit est identique (COPY puis COMP), et il est toujours là après le redémarrage de la machine virtuelle.</li>
		<li><b>Démarrage depuis un disque SATA (corrigé)</b> : pendant ces essais, un disque installé sur un contrôleur SATA (AHCI) s'arrêtait sur « la partition d'amorçage (secteur 8192) ne peut pas être montée en C: ». Le noyau cherche aussi les disques que seul le BIOS connaît (clé USB). Le pilote AHCI du noyau avait déjà déplacé la liste de commandes du port, et la lecture du secteur 0 par le BIOS rendait des zéros. Le disque du BIOS 80h paraissait donc différent du disque SATA, devenait le disque d'amorçage, et la partition SATA était montée en D:. Un disque du BIOS dont le secteur 0 n'a pas la signature 55AAh est maintenant ignoré. Essai : démarrage, traduction et compilation d'ARTICLES.P4 sur le même disque en SATA (QEMU, <code>-device ahci</code>) puis en IDE.</li>
	</ul></li>
</ul>


<h3>SolderRun-BPM (APPS/SOLDERUN.PAS)</h3>

Le dossier <b>Developer Kit</b> contient <b>SolderRun-BPM</b> (SOLDERUN.EXE, icône d'une entité externe reliée par des flèches à un processus et à un magasin de données), un éditeur de <b>diagrammes de flux de données</b> (DFD) hiérarchiques pour l'analyse des systèmes et des processus d'affaires. C'est le portage sur Presentation Manager de <b>SR.PAS</b> du dépôt <b>CloneDRAW</b>, dans un seul fichier, <b>APPS/SOLDERUN.PAS</b>. Le moteur d'origine est conservé : le modèle, les dictionnaires, les rapports, la vérification, les formats de fichiers et les cinq langues (variable <code>LANGUAGE</code> de CONFIG.SYS : français par défaut, EN, GR, SP, IT). L'interface dessinée par la version DOS est remplacée par celle d'OS/2 Warp.

<img width="640" height="480" alt="OS2-Zero : le dossier Developer Kit avec l'icône de SolderRun-BPM" src="IMAGE/SOLDERUN_DEVKIT.png" />

<ul>
	<li><b>Modèle</b> : processus (numérotés 1, 2... puis 1.1, 1.2... dans leur décomposition), magasins de données (S-1, S-2...), entités externes, flux nommés (droits ou pliés), textes et cartouche du modèle (nom, créateur, version, dates). Un processus se <b>décompose</b> en un diagramme enfant, ouvert dans sa propre fenêtre ; <b>Diagramme parent</b> remonte d'un niveau.</li>
	<li><b>Menus de PM</b> : la barre de menus (Fichier, Édition, Affichage, Modèle, Projet, Outils, Fenêtre, Aide) est construite à partir des tables de menus de la version d'origine, avec les mnémoniques, les raccourcis (Ctrl+N, Ctrl+O, Ctrl+S, Ctrl+P...), les coches et les choix grisés quand ils ne s'appliquent pas. Elle est refaite quand la liste des fenêtres ou des fichiers récents change (menu Fenêtre : Cascade, Mosaïque horizontale et verticale, Fermer tout, Réorganiser les icônes, puis la liste des fenêtres, la fenêtre active cochée).</li>
	<li><b>Menu contextuel</b> (bouton 2 de la souris) : un menu surgissant de PM (Propriétés, Décomposer, Diagramme parent, Couper, Copier, Dupliquer, Effacer, Cadrer, Cacher, Mettre en évidence, Premier plan, Arrière-plan...).</li>
	<li><b>Fenêtres de diagramme</b> dans le style d'OS/2 : cadre gris en relief, barre de titre bleu marine (grise pour une fenêtre inactive) au titre centré, menu système à gauche (Restaurer, Réduire, Agrandir, Fermer Ctrl+F4 ; Agrandir est grisé quand la fenêtre l'est déjà), boutons Réduire et Agrandir/Restaurer à droite ; double clic sur la barre de titre : agrandir ou restaurer.</li>
	<li><b>Palette d'outils</b> flottante (barre de titre bleu marine, bouton de masquage) et barre d'outils en relief d'OS/2 ; barre d'état (message, zoom, nombre d'objets sélectionnés).</li>
	<li><b>Boîtes de dialogue de PM</b> : messages et questions (WinMessageBox), saisies, formulaires (Propriétés : étiquettes, champs de saisie, cases à cocher, boutons de choix) et listes (Ouvrir : liste de PM avec sa barre de défilement).</li>
	<li><b>Fichiers</b> : format natif .SRD, lecture des .DFD de SolderRun 3.1 et 2.2.4, export SVG et CSV, rapports. <code>SOLDERUN fichier.SRD</code> ouvre un modèle ; <code>SOLDERUN /EXEMPLE</code> construit un modèle d'exemple (traitement des commandes : un client, un fournisseur, un processus et sa décomposition en trois processus et deux magasins).</li>
	<li>Le diagramme est dessiné par le moteur de la version DOS dans une image en mémoire de 640 × 480, montrée dans la zone client par GpiDrawBits ; les glisser (déplacer, redimensionner, plier un flux, défiler) gardent leur boucle d'origine, alimentée par la file de messages de PM. Maj + clic étend la sélection.</li>
</ul>

Le modèle d'exemple (<code>SOLDERUN /EXEMPLE</code>) : le diagramme de contexte :

<img width="640" height="480" alt="OS2-Zero : SolderRun-BPM, diagramme de contexte du modèle d'exemple" src="IMAGE/SOLDERUN.png" />

Le menu Fichier, un menu de PM construit à partir des tables de la version d'origine :

<img width="640" height="480" alt="OS2-Zero : SolderRun-BPM, menu Fichier" src="IMAGE/SOLDERUN_MENU.png" />

Le menu contextuel d'un processus (bouton 2) et la boîte Propriétés :

<img width="640" height="480" alt="OS2-Zero : SolderRun-BPM, menu contextuel d'un processus" src="IMAGE/SOLDERUN_CONTEXTE.png" />

<img width="640" height="480" alt="OS2-Zero : SolderRun-BPM, boîte Propriétés d'un processus" src="IMAGE/SOLDERUN_PROPS.png" />

Le menu système d'une fenêtre de diagramme (Agrandir grisé : la fenêtre est déjà agrandie) :

<img width="640" height="480" alt="OS2-Zero : SolderRun-BPM, menu système d'une fenêtre de diagramme" src="IMAGE/SOLDERUN_SYSMENU.png" />

La décomposition du processus « Traiter les commandes » (1.1, 1.2, 1.3, magasins S-1 et S-2), puis les deux fenêtres en mosaïque verticale (fenêtre active en bleu marine, l'autre en gris) :

<img width="640" height="480" alt="OS2-Zero : SolderRun-BPM, décomposition du processus Traiter les commandes" src="IMAGE/SOLDERUN_DECOMP.png" />

<img width="640" height="480" alt="OS2-Zero : SolderRun-BPM, deux fenêtres de diagramme en mosaïque verticale" src="IMAGE/SOLDERUN_MOSAIQUE.png" />

Essais dans OS2-Zero sous QEMU : lancement depuis le dossier Developer Kit, modèle d'exemple, menus de la barre (Fichier, Fenêtre, Aide), menu contextuel, boîtes Propriétés et Ouvrir, menu système (Restaurer), décomposition, Fenêtre -> Mosaïque verticale, Nouveau (Ctrl+N), Fichier -> Quitter.

<h3>SolderRun-BPM : boîte de fichiers, licence MIT</h3>

<b>Fichier -> Ouvrir...</b> (Ctrl+O) ouvre une vraie boîte de fichiers de Presentation Manager, sur le modèle de celle d'OS/2 Warp (procédure <code>FileDlg</code> de APPS/SOLDERUN.PAS) :

<ul>
	<li><b>Nom du fichier</b> : un nom, un chemin complet, une unité (<code>D:</code>), un répertoire (on y entre) ou un masque comme <code>*.SRD</code> (la liste est filtrée) ;</li>
	<li><b>Type de fichier</b> : liste déroulante des types (Modèles SolderRun *.SRD;*.DFD, SolderRun *.SRD, Diagrammes DFD *.DFD, Tous les fichiers *.*) ; en enregistrement, le nom reçoit l'extension du type choisi ;</li>
	<li><b>Unité</b> : liste déroulante des unités du système (DosQueryCurrentDisk) ;</li>
	<li><b>Répertoire</b> : les sous-répertoires du répertoire courant, triés ; « .. » remonte ; double clic ou Entrée pour y entrer ;</li>
	<li><b>Fichier</b> : les fichiers du type choisi, triés ; un clic copie le nom dans le champ, un double clic ouvre le fichier ;</li>
	<li>le <b>répertoire courant</b> est affiché en entier ; les boutons <b>Ouvrir</b> (ou <b>Enregistrer</b>), <b>Annuler</b> et <b>Aide</b> ; Tab et Maj+Tab passent d'un contrôle à l'autre, Échap annule ; un fichier absent est refusé à l'ouverture ; le dernier répertoire visité est gardé.</li>
</ul>

La même boîte sert à Enregistrer sous, Fusionner, Scinder, Importer-Exporter (SVG, CSV, texte), Fichiers HTML, Imprimer (dans un fichier) et à l'enregistrement des rapports.

<img width="640" height="480" alt="OS2-Zero : SolderRun-BPM, boîte Ouvrir, liste déroulante Type de fichier" src="IMAGE/SOLDERUN_TYPES.png" />

<img width="640" height="480" alt="OS2-Zero : SolderRun-BPM, boîte Ouvrir, tous les fichiers du répertoire C:\" src="IMAGE/SOLDERUN_OUVRIR.png" />

<img width="640" height="480" alt="OS2-Zero : SolderRun-BPM, boîte Enregistrer sous" src="IMAGE/SOLDERUN_ENREG.png" />

<b>Aide -> Licences</b> : SolderRun-BPM est un logiciel libre sous <b>licence MIT</b> (Copyright (c) 2026 Sylvain Maltais) ; l'aide donne le texte officiel de la licence, l'origine (SR.PAS du dépôt CloneDRAW), le courriel et le site Web ; la boîte <b>À propos</b> les rappelle.

<img width="640" height="480" alt="OS2-Zero : SolderRun-BPM, Aide -> Licences (licence MIT)" src="IMAGE/SOLDERUN_LICENCES.png" />

Essais dans OS2-Zero sous QEMU : Ouvrir (navigation dans les répertoires, liste déroulante des types, Tous les fichiers, choix d'un fichier dans la liste, Échap), Enregistrer sous, Aide -> Licences (début et fin du texte), À propos.

<h3>LaunchPad (LAUNCHPAD.PAS)</h3>

Le fichier <b>LAUNCHPAD.PAS</b> est le <b>LaunchPad</b> d'OS/2 Warp 3 (<b>LAUNCHPD.EXE</b> sur le CD-ROM, nom 8.3 de l'ISO 9660) : PMSHELL le lance au démarrage du bureau (sauf si OS2.INI contient PMSHELL, LAUNCHPAD = 0), dans la session de Presentation Manager, et les deux programmes s'exécutent en même temps. C'est une petite barre toujours visible, en bas au centre de l'écran (déplaçable en glissant son fond ; position gardée dans OS2.INI).

<img width="640" height="480" alt="OS/2-0 : le LaunchPad (tiroir du lecteur C: ouvert) et la fenêtre Rechercher des objets" src="IMAGE/LAUNCHPAD.png" />

<table>
	<tr><th>Élément</th><th>Rôle</th></tr>
	<tr><td>Actions (petits boutons)</td><td><b>Verrouiller</b> : écran de verrouillage (fenêtre système modale qui capture la souris et le clavier ; mot de passe facultatif, OS2.INI LAUNCHPAD MOTDEPASSE) ; <b>Rechercher</b> : recherche de fichiers sur toutes les unités (masque avec * et ?), faite en arrière-plan quelques répertoires à la fois, un double clic ou Entrée ouvre le résultat ; <b>Arrêt</b> ; <b>Liste des fenêtres</b>.</td></tr>
	<tr><td>Objets (grands boutons)</td><td>Lecteur C:, Invite de commandes OS/2, Aide, Imprimante (file d'attente du spouleur PMSPL.DLL : travaux, annulation, « Imprimer... » un fichier par SplQmWriteFile).</td></tr>
	<tr><td>Tiroirs</td><td>La flèche au-dessus d'un objet ouvre son tiroir : Lecteurs et les autres unités ; Système OS2-Zero et Modèles ; Informations sur le système ; Imprimer un fichier...</td></tr>
	<tr><td>Ajouter, retirer</td><td>Sans limite : on dépose un objet du bureau ou d'un dossier sur la barre (sur un bouton : dans son tiroir), ou menu contextuel (bouton 2) : Ajouter un programme ou un dossier..., Retirer cet objet, Mot de passe de verrouillage..., Fermer le LaunchPad. Les objets sont gardés dans OS2.INI (application LAUNCHPAD).</td></tr>
	<tr><td>Aide et clavier</td><td>La souris immobile sur un bouton affiche son nom (bulle d'aide). Barre active : flèches gauche et droite, Entrée ou espace, flèche haut (tiroir), Échap.</td></tr>
</table>

Les dossiers, les programmes et les fichiers sont ouverts par le bureau : le LaunchPad écrit la demande dans OS2.INI (PMSHELL, REQ<i>n</i> : OPEN, DRIVES, SYS, TEMPL, CMD, RUN, BATCH, VIEW, WINLIST, HELP, INFO, SHUTDOWN) et poste WM_USER + 1 à la fenêtre du bureau (PMSHELL, HWND) ; un objet déposé par PMSHELL arrive par LAUNCHPAD, DEPOT et WM_USER + 1 à la barre.

Pour que deux programmes de PM partagent l'écran, PMWIN.DLL remet maintenant la souris et le clavier à la file de la fenêtre visée, même quand c'est un autre processus qui a lu l'événement (une touche pour un autre processus lui est mise en attente : ses crochets, accélérateurs et procédures sont appelés par lui), et une fenêtre qui se dessine fait redessiner les fenêtres des autres processus placées au-dessus d'elle. Deux corrections d'OS2PC ont aussi été nécessaires : l'instruction <code>F(x)^.champ := valeur</code> (fonction qui rend un pointeur) était compilée comme un simple appel, et <code>GetMem(Pointer(v), n)</code> rangeait le pointeur ailleurs que dans <code>v</code>.

<h3>Installation sur un disque dur (INSTALL.PAS, CD-ROM IMAGE/OS2INST.ISO)</h3>

Le fichier <b>INSTALL.PAS</b> est le programme OS/2 <b>INSTALL.EXE</b>, le programme d'installation graphique d'OS/2-0, à l'apparence de l'installation d'OS/2 Warp 3 (fenêtres de Presentation Manager sur fond turquoise). Le nouveau CD-ROM <b>IMAGE/OS2INST.ISO</b> contient les mêmes fichiers que <b>IMAGE/OS2CD.ISO</b>, avec le CONFIG.SYS de <b>IMAGE/INSTALL</b> (<code>PROTSHELL=C:\INSTALL.EXE</code>) : il démarre directement dans l'installation. Une fois OS/2-0 installé, l'ordinateur démarre du disque dur, sans CD-ROM, et la partition HPFS devient l'unité C:.

<img width="640" height="480" alt="OS/2-0 : installation, page Bienvenue" src="IMAGE/INSTALL_BIENVENUE.png" />
<img width="640" height="480" alt="OS/2-0 : installation, page Configuration du système (avec le choix de la langue)" src="IMAGE/INSTALL_CONFIG.png" />

<b>Fichiers oubliés (corrigé)</b> : INSTALL.EXE ne retenait que les 200 premiers fichiers de la racine du CD-ROM, qui en compte maintenant plus de 230 ; les derniers dans l'ordre alphabétique (WEBDEV.EXE, <b>WEBSRV.EXE</b>, WGET.EXE, WORDIUM.EXE, XCOPY.EXE, XIANGQI.EXE, YATHZEE.EXE…) n'étaient pas copiés, sans message (UniPascal Administration disait alors « Serveur Web introuvable (WEBSRV.EXE) »). La liste en garde maintenant 1 024 ; l'essai de régression vérifie ces fichiers sur le disque installé.

<table>
	<tr><th>Étape</th><th>Rôle</th></tr>
	<tr><td>Bienvenue</td><td>Installation facile (premier disque dur : partition HPFS existante, ou tout l'espace libre ; choix par défaut) ou avancée ; Quitter redémarre l'ordinateur.</td></tr>
	<tr><td>Configuration du système</td><td>Le tableau de bord de Warp 3 : pays, clavier, <b>langue</b> (nouveau, français par défaut), souris, ports série, affichage principal (VGA 640 x 480 ou un mode VESA : <code>SET PMRESOLUTION=</code>), affichage secondaire, gestion de l'alimentation, PCMCIA, CD-ROM, imprimante, multimédia, SCSI. Un clic sur l'icône (ou le titre) d'un choix ouvre la liste de ses valeurs ; les champs à flèches changent de valeur. L'assistant change aussitôt de langue (français, anglais, allemand, espagnol, italien, albanais ; le portugais, le suédois, le danois et le japonais sont affichés en anglais), le pays et le clavier suivent.</td></tr>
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

<h3>Écran de démarrage graphique</h3>

Au démarrage du disque dur, les messages du noyau ne défilent plus à la console : OS2KRNL passe aussitôt en 640 × 480 × 16 couleurs (mode 12h du BIOS) et montre la boîte <b>Démarrage d'OS/2-0</b>, avec le logo d'OS/2 Zero, la liste des étapes et une progression faite de cercles. Chaque étape terminée est cochée en vert, une flèche et le gras désignent l'étape en cours, et les cercles se remplissent d'une étape à l'autre, ainsi qu'à chaque module (DLL, pilote IFS) chargé. La boîte reste à l'écran jusqu'à ce que Presentation Manager le prenne.

<img width="640" height="480" alt="OS/2-0 : l'écran de démarrage (logo, étapes cochées, progression en cercles)" src="IMAGE/DEMARRAGE.png" />

<table>
	<tr><th>Étape</th><th>Travail du noyau</th></tr>
	<tr><td>Mémoire, processeur et vidéo</td><td>Relevé des modes VESA (INT 10h, 4F00h/4F01h).</td></tr>
	<tr><td>Disques durs et lecteur de CD-ROM</td><td>Contrôleurs IDE et lecteur ATAPI.</td></tr>
	<tr><td>Partition d'amorçage (HPFS ou NTFS)</td><td>Pilote IFS chargé par OS2LDR, partitions, montage de C:.</td></tr>
	<tr><td>Configuration (CONFIG.SYS)</td><td>Lecture de C:\CONFIG.SYS.</td></tr>
	<tr><td>Bibliothèques du système</td><td>DOSCALLS.DLL.</td></tr>
	<tr><td>Systèmes de fichiers installés</td><td>Lignes <code>IFS=</code>, autres volumes, disque virtuel.</td></tr>
	<tr><td>Presentation Manager</td><td>Chargement du processeur de commandes (PMSHELL.EXE) et de ses DLL : un cercle par module.</td></tr>
	<tr><td>Bureau (Workplace Shell)</td><td>Démarrage du bureau, jusqu'à la première file de messages de PM.</td></tr>
</table>

Le journal reste complet : les messages vont toujours au port série et dans l'écran texte de la session 0, dont les pages B8000h sont redirigées vers son tampon pendant que la carte est en mode graphique. <b>Échap</b> ramène la console texte avec tout le journal ; une erreur du noyau (<code>SYS…</code>, <code>OS2KRNL:</code>), une exception, un programme en mode texte qui lit le clavier (PROTSHELL=C:\CMD.EXE) ou un processeur de commandes qui se termine avant PM font de même. <code>SET BOOTSCREEN=TEXTE</code> dans CONFIG.SYS garde la console. Le dessin se fait dans un tampon d'un octet par point, recopié plan par plan dans la mémoire de la carte VGA, zones modifiées seulement. Le logo (128 × 172 points, palette de 16 couleurs programmée dans le DAC) est écrit directement dans <b>KERNEL/OS2KRNL.PAS</b> (tableaux <code>SplPal</code> et <code>SplLogo</code>, entre les lignes « Logo : début » et « Logo : fin »), par <b>TOOLS/MKLOGO.PY</b> à partir de <b>IMAGE/LOGO_OS2ZERO.png</b> ; il n'y a pas de fichier inclus. VIOCALLS.DLL, chargée pendant l'écran de démarrage, ne lit plus l'état d'origine du VGA (police, palette, registres) sur la carte, alors en mode graphique, mais dans l'état du mode texte que le noyau a relevé juste avant (<code>KrnVideo</code> 6) : le bureau garde sa police et les sessions plein écran leurs couleurs.

Langue : la variable <code>LANGUAGE</code> de CONFIG.SYS (convention commune avec MSDOS-0, Pasdows95...) vaut <code>FR</code> (français, par défaut), <code>EN</code> (anglais), <code>GR</code> (allemand), <code>SP</code> (espagnol), <code>IT</code> (italien), <code>ALB</code> ou <code>SQ</code> (albanais, shqip), <code>PT</code> ou <code>PRT</code> (portugais), <code>SE</code> ou <code>SWE</code> (suédois), <code>DK</code> ou <code>DNK</code> (danois), <code>JP</code> ou <code>JPN</code> (japonais en romaji) ; <code>ES</code> est aussi accepté pour l'espagnol. Après l'installation, elle se change dans <b>Système OS2-Zero → Configuration du système → Langue</b> (onglet Langue du carnet Système - Paramètres) : la ligne <code>SET LANGUAGE=</code> de C:\CONFIG.SYS est modifiée et l'environnement du système aussi (les programmes lancés ensuite, comme CMD.EXE et les commandes, utilisent la nouvelle langue).

<img width="640" height="480" alt="OS/2-0 : onglet Langue du carnet Système - Paramètres" src="IMAGE/LANGUE.png" />

Le CD-ROM amorçable <b>IMAGE/OS2CD.ISO</b> contient OS2BOOT, OS2LDR, OS2KRNL, CONFIG.SYS, DOSCALLS.DLL, FKA.DLL, HPFS.IFS, VIOCALLS.DLL, MOUCALLS.DLL, NLS.DLL, KBDCALLS.DLL, MONCALLS.DLL, MSG.DLL, NAMPIPES.DLL, SESMGR.DLL, QUECALLS.DLL, SPOOLCP.DLL, RMINFO.DLL, OS2SM.DLL, HELPMGR.DLL, LIBUNI.DLL, PMDRAG.DLL, PMWIN.DLL, PMGPI.DLL, PMMERGE.DLL, PMPIC.DLL, PMSHAPI.DLL, PMSPL.DLL, PMVIOP.DLL, API16.DLL, PMWP.DLL, PMCTLS.DLL, MDM.DLL, SBAUDIO.DLL, ICHAUDIO.DLL, ESAUDIO.DLL, VBOXGST.DLL, VMWTOOLS.DLL, TCPIP32.DLL, TLS32.DLL, NTFS.IFS, FAT32.IFS, E1000.DLL, PCNET.DLL, ENA.DLL, XENNET.DLL, GAMEPAD.DLL, CMD.EXE, MANETTE.EXE, PMSHELL.EXE, LAUNCHPD.EXE, INSTALL.EXE, KLONDIKE.EXE, ECHECS.EXE, MAHJONGG.EXE, DIGAUDIO.EXE, MP3PLAY.EXE, ASTROMAN.EXE, REVES.EXE, REVE.TXT, ASTRO.EXE, SIMUPLAN.EXE, CS3DA.EXE, HUMAN.C3D, PHYSIO.CFG, ELEMENTS.EXE, CHEMDRAW.EXE, DEVMGR.EXE, TASKMGR.EXE, BROWSER.EXE, IFCONFIG.EXE, IPCONFIG.EXE, PING.EXE, HOST.EXE, WGET.EXE, CURL.EXE, DEMARRE.WAV, CLOCHE.WAV, AURORE.MP3, TESTDOS.EXE, TESTFKA.EXE, TESTHPFS.EXE, TESTVIO.EXE, TESTMOU.EXE, TESTNLS.EXE, TESTKBD.EXE, TESTMON.EXE, TESTMSG.EXE, TESTNMP.EXE, TESTSES.EXE, TESTQUE.EXE, TESTPFS.EXE, TESTRM.EXE, TESTSM.EXE, TESTHLP.EXE, TESTUNI.EXE, TESTDRG.EXE, TESTWIN.EXE, TESTGPI.EXE, TESTMRG.EXE, TESTPIC.EXE, TESTSHA.EXE, TESTSPL.EXE, TESTVIOP.EXE, TESTMDM.EXE, TESTVDM.EXE et les commandes du dépôt compilées avec OS2PC. Il se fabrique avec <b>TOOLS/MAKEISO.PAS</b> (ISO 9660 + El Torito) ; le script <b>KERNEL/BUILD.sh</b> (ou <b>KERNEL/BUILD.BAT</b>) reconstruit le tout :

<pre>KERNEL/BUILD.sh
qemu-system-i386 -m 64 -cdrom IMAGE/OS2CD.ISO -boot d</pre>

Le même script fabrique aussi le CD-ROM d'installation <b>IMAGE/OS2INST.ISO</b>.

Pour essayer HPFS sur un disque dur, ajouter une image disque dont une partition est de type 07h (<code>-hda disque.img</code>) : formatée HPFS, elle devient l'unité D: (le disque virtuel passe à E:).

Voir <a href="IMAGE/LISEZMOI.TXT">IMAGE/LISEZMOI.TXT</a> pour les détails (carte mémoire, CONFIG.SYS, limites).

<h2>Compilation</h2>
	
Les fichiers Pascal n'ont aucune dépendances, il suffit de télécharger le fichier désiré et de le compiler avec Free Pascal avec la syntaxe de commande  :

<pre><b>fpc</b> <i>LEFICHIER.PAS</i></pre>
	
Sinon, vous pouvez également le compiler avec le Turbo Pascal à l'aide de la syntaxe de commande suivante :	

<pre><b>tpc</b> <i>LEFICHIER.PAS</i></pre>
	
Par exemple, si vous voulez compiler CMD.PAS, vous devrez tapez la commande suivante :

<pre><b>fpc</b> CMD.PAS</pre>

<h2>Licence</h2>
<ul>
 <li>Le code source est publié sous la licence <a href="https://github.com/gladir/OS2-0/blob/main/LICENSE">MIT</a>.</li>
 <li>Le paquet original est publié sous la licence <a href="https://github.com/gladir/OS2-0/blob/main/LICENSE">MIT</a>.</li>
</ul>
