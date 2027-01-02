Les fichiers sources du dépôt et leur rôle. La disposition générale du dépôt est décrite dans [CLAUDE.md](https://github.com/gladir/OS2-0/blob/main/CLAUDE.md) ; les commandes sont aussi résumées dans [Commandes](Commandes).

## Liste des fichiers


Voici la liste des différents fichiers proposés dans OS2-0 :

<table>
		<tr>
			<th>Nom</th>
			<th>Description</th>	
		</tr>
		<tr>
			<td><b>123.PAS</b></td>
			<td>Commande 123 (objet Zero 1-2-3 du dossier Productivité) : tableur en mode texte à la manière de Lotus 1-2-3 version 2 pour MS-DOS, achèvement du prototype 123.PAS du dépôt Corail (menus français par la barre oblique, formules et fonctions @, recalcul naturel, noms, macros, graphiques en mode texte, impression, aide) ; plein écran ou fenêtre OS/2 ; lit et écrit les fichiers .WK1, .WKS, .WK3 et .WK4 de Lotus 1-2-3 ; feuilles d'exemple <code>IMAGE/123/*.WK1</code> dans <code>C:\123</code> ; options <code>/TEST</code>, <code>/DUMP</code>, <code>/CONV</code>, <code>/EXEMPLES</code>. Voir <a href="Programmes-Productivité#zero-1-2-3-123pas--tableur-en-mode-texte-façon-lotus-1-2-3">Zero 1-2-3</a>.</td>
		</tr>
		<tr>
		 	<td><b>APPEND.PAS</b></td>
			<td>Cette commande permet d'ouvrir des fichiers quelconque se trouvant dans les répertoires spécifiés comme s'il s'agissait du répertoire courant.</td>
		</tr>
		<tr>
			<td><b>ARC.PAS</b></td>
			<td>Cette commande (portée du dépôt corail, demande 377) crée, lit, teste et extrait les archives .ARC de SEA (ARC 5.x, PKPAK) : <code>ARC a|m|u|f|d|x|e|p|l|v|t|c archive[.ARC] [fichiers] [/M:2|3|8|9]</code> ; lit les méthodes 1 à 9 (stocké, Packed, Squeezed, ancien Crunched, Crunched, Squashed), écrit les méthodes 2, 3, 8 et 9 avec les mêmes données qu'ARC 5.21 ; optimisée pour les registres d'OS2PC. Voir <a href="Commandes#commande-arc--archives-arc-de-sea-demande-377">Commande ARC</a>.</td>
		</tr>
		<tr>
			<td><b>ARJ.PAS</b></td>
			<td>Cette commande (portée du dépôt corail) crée et lit des archives ARJ : <code>ARJ a|e|x|l|v|t|d|f|u|m [-switches] archive.arj [fichiers]</code> (ajout compressé par les méthodes 1 à 4, ou stocké quand le fichier ne se compresse pas, extraction avec ou sans les chemins, liste, test des CRC-32, suppression, mise à jour).</td>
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
			<td><b>BASH.PAS</b></td>
			<td>Interpréteur de commandes <code>bash</code> d'Unix pour OS2-Zero (compatible avec bash 5.2) : portage de <code>/bin/sh</code> de Linux-0 (<code>KERNEL32/USR/SH.PAS</code>, mode bash) ; variables, tableaux, <code>$(( ))</code>, <code>$( )</code>, fonctions, <code>[[ ]]</code>, tubes, redirections, <code>&lt;( )</code>, éditeur de ligne avec historique et complétion ; 172 commandes de Linux intégrées, portées des programmes de LINUX-0 (<code>ls</code>, <code>cat</code>, <code>sort</code>, <code>grep</code>, <code>sed</code>, <code>awk</code>, <code>vi</code>, <code>nano</code>, <code>make</code>, <code>perl</code>, <code>gzip</code>, <code>dd</code>, <code>ifconfig</code>...). Objets « Bash plein écran » et « Bash en fenêtre » du dossier Système OS2-Zero.</td>
		</tr>
		<tr>
			<td><b>BROWSER.PAS</b></td>
			<td>Navigateur Web de Presentation Manager avec l'apparence d'OS/2 Warp 3 (adapté du BROWSER.PAS de DEV-COOLS) : HTML, CSS, JavaScript, images GIF, PNG, JPEG et BMP, code source, codes QR, menu contextuel et outils de développement F12 (Inspecteur, Débogueur, Éditeur de style, Console, Réseau). Depuis 2026 : rendu CSS 2, moteur JavaScript Jx (ECMAScript 2025) et cookies RFC 6265 repris du BROWSER.PAS de Pasdows95, sans jamais geler le bureau. Demande 326 : fond des éléments en ligne, boutons image et champs cachés de plus de 254 caractères (<code>__VIEWSTATE</code> d'ASP.NET) : les sites ASP.NET comme boso s'y utilisent.</td>
		</tr>
		<tr>
			<td><b>CACHE.PAS</b></td>
			<td>Cette commande permet de régler l'antémémoire du système de fichiers HPFS : écriture différée (<code>/LAZY:ON|OFF</code>), âge maximal des tampons (<code>/MAXAGE:</code>), délais d'inactivité du disque et des tampons (<code>/DISKIDLE:</code>, <code>/BUFFERIDLE:</code>, 500 ms par défaut) ; sans paramètre, elle affiche les réglages et les statistiques (lectures trouvées, secteurs à écrire, démon d'écriture).</td>
		</tr>
		<tr>
			<td><b>CALC.PAS</b></td>
			<td>Calculatrice de Presentation Manager (bureau → Productivité), portée de celle de Pasdows 95 vers l'API d'OS/2 (PMWIN, PMGPI) et l'apparence de Warp 3 : modes Standard, Scientifique (priorité des opérateurs, parenthèses, trigonométrie en degrés, radians et grades), Financier (valeur temporelle de l'argent, amortissement, taxes) Programmeur (entiers de 8 à 64 bits, bases 16, 10, 8 et 2, opérations logiques) et Romain (demande 232 : calcul en chiffres romains, saisie canonique, nulla, reste de la division, vinculum jusqu'à 3 999 999), mémoire, presse-papiers de PM.</td>
		</tr>
		<tr>
			<td><b>CALENDAR.PAS</b></td>
			<td>Calendrier (dossier Productivité du bureau) : vues Mois, Semaine et Année, numéros de semaine ISO, jours fériés du Québec, du Canada ou de France, phases de la lune ; Rechercher une date (jour de la semaine, semaine, jour de l'année, écart avec aujourd'hui), années bissextiles (avec la règle et la liste d'un intervalle), écart entre deux dates, ajout de jours (ouvrables ou non), recherche d'un jour de semaine (vendredis 13), événements répétés gardés dans C:\CALENDAR.DAT ; menus et apparence d'OS/2.</td>
		</tr>
		<tr>
			<td><b>CALAGRIC.PAS</b></td>
			<td>Calendrier agricole (dossier Technologie du bureau, demande 337) : portage de CALAGRIC.PAS du dépôt AlimBase ; 20 cultures potagères (semis, germination, maturité, hauteur, espacements, profondeur, sol, ensoleillement), fenêtre de PM à l'allure d'OS/2 (liste des cultures, fiche, vues Mois et Saison, frise du cycle, Date de semis, Exporter en texte) et ligne de commande de l'original conservée : <code>CALAGRIC legume [jour] [mois] [annee]</code>, <code>/LISTE</code>, <code>/PM</code>, <code>/?</code>.</td>
		</tr>
		<tr>
			<td><b>CHKDSK.PAS</b></td>
			<td>Cette commande permet de vérifier le disque : analyse des unités FAT12, FAT16, FAT32, HPFS et NTFS (moteur de ScanDisk de Pasdows 95) et correction des erreurs par le pilote du volume avec /F.</td>
		</tr>		
		<tr>
			<td><b>CMD.PAS</b></td>
			<td>Cette commande permet de lancer l'interpréteur de commande OS/2. Il s'agit d'un équivalent du CMD de OS/2. Nouveau : complétion des noms par Tab et Maj+Tab, DEL et ERASE avec masques, paramètres entre guillemets ; voir <a href="Commandes#complétion-des-noms-par-tab-dans-cmdexe-nouveau">Complétion par Tab</a>. Nouveau (demandes 233 et 234) : commandes ALIAS, UNALIAS (alias prédéfinis EXCEL, WORD, .., ...) et HISTORY, comme 4DOS ; voir <a href="Commandes#commandes-alias-unalias-et-history-de-cmdexe-nouveau-demandes-233-et-234">ALIAS, UNALIAS et HISTORY</a>. Nouveau (demandes 294 à 297) : commandes DESCRIBE (descriptions des fichiers dans DESCRIPT.ION, affichées par DIR), COLOR, BEEP et CTTY (COM1 / CON), comme 4DOS ; voir <a href="Commandes#commandes-de-4dos--describe-color-beep-ctty-nouveau-demandes-294-à-297">Commandes de 4DOS</a>. Nouveau (demandes 307 à 311) : <code>HISTORY EDIT</code> (l'historique dans l'éditeur EDIT), commandes REBOOT (redémarrage à chaud ou à froid, toujours après confirmation), PUSHD, POPD, DIRS et FREE, comme 4DOS ; voir <a href="Commandes#commandes-de-4dos--history-edit-reboot-pushd-popd-free-nouveau-demandes-307-à-311">Commandes de 4DOS (307 à 311)</a>. Nouveau (demande 387) : alias prédéfini <code>TPC=OS2PC -tp7 -CD</code> (le compilateur Turbo Pascal 7 en ligne de commande, programme MS-DOS ; un vrai TPC du PATH passe avant) ; voir <a href="Commandes#nouveau-demande-387--alias-tpc">alias TPC</a>.</td>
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
			<td><b>CONDA.PAS</b></td>
			<td>Commande CONDA (demande 169) : clone de la commande conda 24 d'Anaconda, en un seul fichier Pascal : environnements Python (<code>create</code>, <code>activate</code>, <code>deactivate</code>, <code>env list|export|create|remove</code>, <code>run</code>), paquets conda <code>.tar.bz2</code> (bzip2, tar et SHA-256 écrits dans le programme), <code>repodata.json</code>, résolution des dépendances et des contraintes de version, <code>install</code>, <code>remove</code>, <code>update</code>, <code>list</code>, <code>search</code>, <code>info</code>, <code>config</code> (.condarc), <code>clean</code>, <code>-y</code>, <code>--json</code> ; racine C:\CONDA (D:\CONDA sur le CD en direct), canal local C:\CONDAPKG, canaux distants en HTTPS. Se compile aussi avec Free Pascal pour Linux. Voir <a href="Commandes#commande-conda--clone-de-conda-condapas">CONDA</a>.</td>
		</tr>
		<tr>
			<td><b>IMAGE/CONDAPKG/*.*</b></td>
			<td>Canal local « zero » de CONDA, copié dans C:\CONDAPKG : <code>REPODATA.JSN</code> (repodata.json du canal, noms 8.3 dans <code>zero_fn</code>) et 13 paquets <code>.TB2</code> (.tar.bz2) : paquets Python purs de conda-forge (appdirs, colorama, idna, jmespath, packaging, ply, pyparsing, toml, tomli ; licences MIT, BSD, Apache, fichiers de licence inclus) et le paquet python 3.8.20 d'OS2-Zero (sous-répertoire os2-32) qui représente C:\PYTHON3.EXE.</td>
		</tr>
		<tr>
			<td><b>PIP.PAS</b></td>
			<td>Commande PIP (demande 317) : clone de la commande pip 24.3.1 de Python, en un seul fichier Pascal (environ 9 300 lignes, compilé par OS2PC, aussi par Free Pascal pour des essais sous Linux) : <code>install</code> (exigences PEP 508, <code>-r</code>, <code>-c</code>, <code>-U</code>, <code>--no-deps</code>, <code>--force-reinstall</code>, <code>-t</code>, <code>--user</code>, <code>--index-url</code>, <code>--extra-index-url</code>, <code>--no-index</code>, <code>--find-links</code>, <code>--pre</code>, <code>--dry-run</code>, <code>--report</code>, <code>--require-hashes</code>, fichier <code>.whl</code>), <code>uninstall</code>, <code>list</code>, <code>freeze</code>, <code>show</code>, <code>check</code>, <code>download</code>, <code>wheel</code>, <code>search</code>, <code>index versions</code>, <code>cache</code>, <code>config</code> (pip.ini), <code>hash</code>, <code>inspect</code>, <code>debug</code>, <code>/TEST</code> ; wheels en Python pur seulement (ZIP et inflate en Pascal), versions PEP 440, marqueurs PEP 508, résolution des dépendances, RECORD identique à celui de pip ; PyPI en HTTPS (API simple PEP 691/503), index local C:\PIPPKG sans réseau ; installe dans le <code>site-packages</code> lu par PYTHON3.EXE (D:\PYTHON38 sur le CD en direct). Voir <a href="Commandes#commande-pip--clone-de-pip-pippas">PIP</a>.</td>
		</tr>
		<tr>
			<td><b>IMAGE/PIPPKG/*.*</b></td>
			<td>Index local de PIP, copié dans C:\PIPPKG : <code>INDEX.JSN</code> (format de l'API simple JSON de PyPI, avec le nom 8.3 de chaque fichier dans <code>zero-fn</code>, l'empreinte sha256, Requires-Python et les dépendances) et 18 wheels pures copiées de PyPI octet pour octet (1,26 Mo) : six 1.16.0 et 1.17.0, idna 3.7 et 3.10, packaging 24.2, pyparsing 3.1.4, colorama 0.4.6, attrs 24.2.0, tabulate 0.9.0, python-dateutil 2.9.0.post0, tomli 2.2.1, toml 0.10.2, certifi 2024.8.30, urllib3 2.2.3, charset-normalizer 3.4.0, requests 2.32.3, typing_extensions 4.12.2, click 8.1.7 (licences MIT, BSD, Apache 2.0, MPL 2.0 et PSF ; la licence est dans le <code>.dist-info</code> de chaque wheel).</td>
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
			<td><b>GIT.PAS</b></td>
			<td>Zero Git (nouveau) : la commande <code>git</code> d'OS2-Zero, compatible avec git 2.47 (init, clone, add, commit, branch, merge, rebase, log, diff, blame, bisect, stash, tag, worktree, submodule, fetch, pull, push en HTTP et HTTPS, archive, format-patch, am, gc, fsck et la plomberie) ; même dépôt <code>.git</code> que le git d'origine ; aide en français ; <code>git gui</code> ouvre le Client GitHub. Moteur repris de APPS/GITCLI.PAS.</td>
		</tr>
		<tr>
			<td><b>LAZYGIT.PAS</b></td>
			<td>Zero Lazygit (nouveau, demande 274 ; dossier Developer Kit du bureau, commande <code>LAZYGIT [chemin] [-p chemin] [-h] [-v] [/TEST [/KEYS:touches]]</code>) : interface texte de git en panneaux dans l'esprit de lazygit de Jesse Duffield (réalisation propre, en français) : panneaux Statut, Fichiers (arbres de travail, sous-modules), Branches (distants, étiquettes), Commits (reflog) et Remise à gauche, différences en couleurs (non indexées et indexées) et journal des commandes git à droite ; indexation par fichier, par bloc ou par ligne, commit, amend, remise, branches (extraire, créer, fusionner, rebaser, renommer, supprimer), cherry-pick, squash, fixup, reformuler, supprimer ou déplacer un commit (git rebase -i avec Zero Lazygit comme éditeur), remise à zéro, étiquettes, pull, push, fetch, annuler par le reflog, filtre, menus ? et x ; plein écran, fenêtre OS/2 et session SSH (séquences ANSI). Lance GIT.EXE avec l'option <code>--stderr-to-stdout</code>.</td>
		</tr>
		<tr>
			<td><b>CURL.PAS</b></td>
			<td>Cette commande transfère une URL (<b>http://</b> et <b>https://</b>), comme la commande curl de Windows 10 : -o, -O, -I, -i, -X, -d, -H, -A, -L, -s, -v, -f, -x (proxy, ou <code>SET HTTPS_PROXY</code>/<code>HTTP_PROXY</code>). Elle est portée de Pasdows 95 : WININET y est remplacé par TCPIP32.DLL et TLS32.DLL (HTTP/1.1, corps « chunked », tunnel CONNECT).</td>
		</tr>
		<tr>
			<td><b>CV.PAS</b></td>
			<td>Zero CodeView (dossier Developer Kit du bureau, commande CV) : débogueur en mode texte dans l'esprit de CodeView, porté et complété du prototype CV.PAS du dépôt DEV-COOLS ; il tourne en session plein écran ou dans une fenêtre OS/2 (souris dans les deux) ; menus Fichier, Edition, Vue, Recherche, Exécute, Surveille, Options, Appels, Aide ; fenêtres Source (source, mixte, assembleur 386), Mémoire, Registres, 8087, Locale, Surveille, Commande et Aide ; vrai débogage par le noyau (DosExecPgm EXEC_TRACE, KrnTaskCtl 60 à 71) ; symboles de la carte .MAP d'OS2PC (<code>-GD</code>) ; exemple IMAGE/CV/CVDEMO.PAS dans C:\CV ; mode <code>/TEST</code> sur COM1.</td>
		</tr>
		<tr>
			<td><b>CVS.PAS</b></td>
			<td>Zero CVS (nouveau, demande 301 ; commande <code>cvs</code>) : clone de CVS 1.12 (init, import, checkout, update avec fusion, commit, add, remove, status, log, rlog, diff, annotate, tag, rtag, export, history, release, version, login et logout) ; dépôt local de fichiers RCS <code>,v</code> (Attic, CVSROOT) compatible avec le cvs d'origine, copie de travail avec ses répertoires CVS ; client <b>pserver</b> (port 2401, <code>.cvspass</code> brouillé, mot de passe jamais écrit en clair) ; sorties et codes de retour de cvs, aide en français. Voir <a href="Commandes#commande-cvs--zero-cvs-cvspas-nouveau-demande-301">Commandes</a>.</td>
		</tr>
		<tr>
			<td><b>DBASE.PAS</b></td>
			<td>Commande DBASE (objet Zero dBASE du dossier Productivité) : gestionnaire de bases de données en mode texte à la manière de dBASE III Plus pour MS-DOS, achèvement du prototype DBASE.PAS du dépôt Corail (Assistant et ses menus en français ou en anglais, point d'invite, langage de commandes et programmes .PRG, écrans de saisie, BROWSE, peintres d'écran, de rapport et d'étiquettes, impression) ; plein écran ou fenêtre OS/2 ; lit et écrit les fichiers .DBF, .DBT, .NDX, .FRM, .LBL, .MEM et .CAT de dBASE III ; exemples <code>IMAGE/DBASE/*</code> dans <code>C:\DBASE</code> ; options <code>/INVITE</code>, <code>/TEST</code>, <code>/EXEMPLES</code>. Voir <a href="Programmes-Productivité#zero-dbase-dbasepas--bases-de-données-en-mode-texte-façon-dbase-iii-plus">Zero dBASE</a>.</td>
		</tr>
		<tr>
			<td><b>DDINSTAL.PAS</b></td>
			<td>Cette application, Configuration des unités (dossier Configuration du système, DDINSTAL.EXE, nouveau, demande 165), installe des pilotes de périphériques décrits par un profil <b>.DDP</b>, à la façon de Device Driver Install d'OS/2 Warp : répertoire source (A:\ par défaut) et de destination (C:\), boutons Parcourir..., Installer, Annuler et Aide ; lecture des balises <code>:TITLE.</code>, <code>:KEY.</code>, <code>:FILES.</code> et <code>:CONFIG.SYS.</code> (macro <code>$PATH$</code>), liste des pilotes à cocher, copie des fichiers, copie de sauvegarde de CONFIG.SYS (CONFIG.001, CONFIG.002...) puis mise à jour des lignes (SET, IFS=, DEVICE=, BASEDEV=, RUN=... remplacées ou ajoutées, jamais en double) ; option <code>/TEST</code> (30 essais sur COM1). Voir <a href="Programmes-Système#configuration-des-unités-ddinstalpas-nouveau-demande-165">Configuration des unités</a>.</td>
		</tr>
		<tr>
			 <td><b>DEBUG.PAS</b></td>
			 <td>Cette commande permet de deboguer un programme.</td>
		</tr>
		<tr>
			<td><b>DIS6502.PAS</b></td>
			<td>Désassembleur MOS 6502 : listing, ou source réassemblable par ASM6502 avec -S (ORG, étiquettes Lxxxx, DB). -A origine, -D zone de données, -O fichier de sortie ; nombres 512, $0200, 0x0200 ou 0200H. Les opcodes non documentés sont écrits en DB en mode -S. Porté de DEV-COOLS (commande de CMD.EXE, demande 164) ; voir <a href="Programmes-Developer-Kit#désassembleurs-de-dev-cools-14-commandes">Désassembleurs de DEV-COOLS</a>.</td>
		</tr>
		<tr>
			<td><b>DIS6809.PAS</b></td>
			<td>Désassembleur Motorola 6809 : reconnaît les modules OS-9 (en-tête, nom, point d'entrée, CRC) ; source réassemblable par OS9ASM avec -S (OPT M, ORG, PCR, FCB pour les encodages que l'assembleur ne reproduit pas). Porté de DEV-COOLS (commande de CMD.EXE, demande 164) ; voir <a href="Programmes-Developer-Kit#désassembleurs-de-dev-cools-14-commandes">Désassembleurs de DEV-COOLS</a>.</td>
		</tr>
		<tr>
			<td><b>DIS8080.PAS</b></td>
			<td>Désassembleur Intel 8080/8085 (RIM, SIM) : listing ou source réassemblable par ASM8080 (-S) ; un .COM prend l'origine 0100H ; -d ADDR COUNT est aussi admis. Porté de DEV-COOLS (commande de CMD.EXE, demande 164) ; voir <a href="Programmes-Developer-Kit#désassembleurs-de-dev-cools-14-commandes">Désassembleurs de DEV-COOLS</a>.</td>
		</tr>
		<tr>
			<td><b>DISCRAY1.PAS</b></td>
			<td>Désassembleur du supercalculateur Cray-1 (parcelles de 16 bits, adresses en octal) : -LE parcelles petit-boutistes, -NC sans les parcelles en octal ; codes vectoriels 160 à 177 décodés ; code de retour 4 si des instructions sont tronquées. Porté de DEV-COOLS (commande de CMD.EXE, demande 164) ; voir <a href="Programmes-Developer-Kit#désassembleurs-de-dev-cools-14-commandes">Désassembleurs de DEV-COOLS</a>.</td>
		</tr>
		<tr>
			<td><b>DISDCU.PAS</b></td>
			<td>Décompile une unité Delphi compilée (.DCU Win32, Delphi 2 à 11 environ) en source .PAS : uses, types simples, variables, constantes, classes et procédures, avec le code 80386 désassemblé dans un bloc asm et les appels nommés par les correctifs. Code de retour 0 (complet), 1 (erreur) ou 2 (partiel). Porté de DEV-COOLS (commande de CMD.EXE, demande 164) ; voir <a href="Programmes-Developer-Kit#désassembleurs-de-dev-cools-14-commandes">Désassembleurs de DEV-COOLS</a>.</td>
		</tr>
		<tr>
			<td><b>DISEXE.PAS</b></td>
			<td>Désassembleur de programmes .EXE MZ (DOS 16 bits) et PE 32 bits : source .ASM (syntaxe MASM) avec étiquettes sub_/loc_, importations, données et chaînes, puis un rapport. Nouveau décodeur x86 (8086 à P6, x87, préfixes, ModR/M, SIB), vérifié contre objdump. Porté de DEV-COOLS (commande de CMD.EXE, demande 164) ; voir <a href="Programmes-Developer-Kit#désassembleurs-de-dev-cools-14-commandes">Désassembleurs de DEV-COOLS</a>.</td>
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
			<td><b>DISKPC.PAS</b></td>
			<td>Cette commande (portée du dépôt corail) copie des fichiers dans une image de disquette ou de disque FAT12/FAT16 (fichier .IMG brut, format lu dans le secteur d'amorce) : <code>DISKPC image.img fichier1 [fichier2 ...] [/SYS:fichier]</code>.</td>
		</tr>
		<tr>
			<td><b>DISNT.PAS</b></td>
			<td>Analyseur et désassembleur d'images PE/COFF de Windows NT (programmes, DLL, pilotes .SYS ; les EXE et DLL d'OS2-Zero sont aussi des PE32) : en-têtes, sections, importations (DLL!fonction), exportations, relogements, chaînes, et code 32 bits avec appels nommés par l'IAT. /O: /IMPORTS /EXPORTS /RELOC /STRINGS /ENTRY /XREF /DEMANGLE /SYSCALL /ASM:NASM... (DISNT /?). Porté de DEV-COOLS (commande de CMD.EXE, demande 164) ; voir <a href="Programmes-Developer-Kit#désassembleurs-de-dev-cools-14-commandes">Désassembleurs de DEV-COOLS</a>.</td>
		</tr>
		<tr>
			<td><b>DISOBJ.PAS</b></td>
			<td>Analyse et désassemble un fichier objet .OBJ, OMF (MASM, TASM, Turbo Pascal, NASM, 16 et 32 bits) ou COFF i386 : chaque enregistrement (LNAMES, SEGDEF, PUBDEF, EXTDEF, LEDATA, FIXUPP...) ou les sections et symboles COFF, et le code annoté par les corrections. Sans fichier, il le demande ; sans sortie, le résultat va à l'écran. Porté de DEV-COOLS (commande de CMD.EXE, demande 164) ; voir <a href="Programmes-Developer-Kit#désassembleurs-de-dev-cools-14-commandes">Désassembleurs de DEV-COOLS</a>.</td>
		</tr>
		<tr>
			<td><b>DISOVL.PAS</b></td>
			<td>Désassemble un overlay DOS (.OVL, en-tête MZ) en .ASM 8086/80286/80386 : suit le flux d'exécution, nomme les sous-programmes et les étiquettes, applique les relogements MZ, annote les interruptions DOS et les ports, signale les instructions du mode protégé et finit par un rapport. Porté de DEV-COOLS (commande de CMD.EXE, demande 164) ; voir <a href="Programmes-Developer-Kit#désassembleurs-de-dev-cools-14-commandes">Désassembleurs de DEV-COOLS</a>.</td>
		</tr>
		<tr>
			<td><b>DISPAK.PAS</b></td>
			<td>Désassemble une cartouche .PAK du TRS-80 Color Computer 3 (6809E ou HD6309 avec -cpu 6309 ; en-tête PAK reconnu, ou ROM brute) en .ASM, liste .LST ou texte : étiquettes, octets, cycles, registres GIME/SAM/PIA, EQU, références croisées, chaînes, symboles (-symbols). DISPAK -h pour toutes les options. Porté de DEV-COOLS (commande de CMD.EXE, demande 164) ; voir <a href="Programmes-Developer-Kit#désassembleurs-de-dev-cools-14-commandes">Désassembleurs de DEV-COOLS</a>.</td>
		</tr>
		<tr>
			<td><b>DISPCODE.PAS</b></td>
			<td>Désassembleur de p-code UCSD p-System II ; la sortie est relue telle quelle par ASMPCODE. Porté de DEV-COOLS (commande de CMD.EXE, demande 164) ; voir <a href="Programmes-Developer-Kit#désassembleurs-de-dev-cools-14-commandes">Désassembleurs de DEV-COOLS</a>.</td>
		</tr>
		<tr>
			<td><b>DISPRG.PAS</b></td>
			<td>Désassembleur des programmes Atari ST (.PRG, .TOS, .TTP, .APP, .GTP, .ACC, 68000) en source .S : sections TEXT, DATA et BSS, table des symboles, relogements ; les modes d'adressage interdits sur le 68000 deviennent des DC.W. Porté de DEV-COOLS (commande de CMD.EXE, demande 164) ; voir <a href="Programmes-Developer-Kit#désassembleurs-de-dev-cools-14-commandes">Désassembleurs de DEV-COOLS</a>.</td>
		</tr>
		<tr>
			<td><b>DISSYS.PAS</b></td>
			<td>Désassembleur récursif de noyaux et pilotes DOS 16 bits (MSDOS.SYS, IO.SYS, pilotes DEVICE=, .COM, .EXE MZ, image brute comme OS2LDR) : suit les CALL et JMP, annote l'en-tête de pilote (Strategy, Interrupt), les appels INT 21h/2Fh/13h/10h et les structures DOS (DPB, SFT, MCB, InDOS). Exemple : DISSYS C:\OS2LDR /FMT:RAW /SEG:2000 /O:D:\LDR.ASM. Porté de DEV-COOLS (commande de CMD.EXE, demande 164) ; voir <a href="Programmes-Developer-Kit#désassembleurs-de-dev-cools-14-commandes">Désassembleurs de DEV-COOLS</a>.</td>
		</tr>
		<tr>
			<td><b>DISZ80.PAS</b></td>
			<td>Désassembleur Zilog Z80 complet (CB, ED, DD/FD, DDCB, IXH/IXL, SLL) : listing ou source réassemblable par ASMZ80 (-S). Porté de DEV-COOLS (commande de CMD.EXE, demande 164) ; voir <a href="Programmes-Developer-Kit#désassembleurs-de-dev-cools-14-commandes">Désassembleurs de DEV-COOLS</a>.</td>
		</tr>
		<tr>
			<td><b>EDIT.PAS</b></td>
			<td>Commande EDIT (objet Edit (mode texte) du dossier Productivité) : éditeur de texte plein écran en mode texte, portage d'EDIT.PAS du dépôt Pasdows95 (clone de l'éditeur de MS-DOS) avec ses menus Fichier, Edition, Recherche, Vue, Options et Aide ; en session plein écran ou dans une fenêtre OS/2, avec la souris dans les deux cas (menus, texte, barres de défilement, boîtes : demande 207) ; sélection, presse-papiers du système, recherche et remplacement, fenêtre fragmentée, impression ; <code>EDIT /TEST</code> (essais sur COM1). Sélection en bloc Alt+Maj+flèches (demande 280), menus à la souris en cascade (290), outils du menu Edition du Bloc-notes et Annuler (291), optimisations d'OS2PC et <code>EDIT /BENCH</code> (292), <code>HISTORY | EDIT</code> (293).</td>
		</tr>
		<tr>
			<td><b>EDLIN.PAS</b></td>
			<td>Cette commande permet de lancer l'éditeur en ligne de commande.</td>
		</tr>
		<tr>
			<td><b>ELFRUN.PAS</b></td>
			<td>Couche Linux (demande 230) : exécute un programme Linux lié statiquement (ELF 64 bits x86-64 ou ELF 32 bits i386, ex. les commandes <code>BINLINUX</code> de DEV-COOLS) en interprétant son code (processeur x86-64 écrit en Pascal : entiers, SSE, SSE2, x87) et en traduisant ses appels système de Linux vers OS2-Zero. Le chargeur du noyau la lance tout seul pour un fichier ELF : il suffit de taper le nom du programme dans CMD.EXE ou Bash, d'appuyer sur Entrée dans North Commander ou de cliquer deux fois dans l'Explorateur ou un dossier du bureau. <code>ELFRUN /INFO</code>, <code>/TRACE</code>, <code>/TEST</code> ; voir <a href="Compatibilité-et-virtualisation#programmes-linux-elf--couche-elfrun-nouveau">Programmes Linux (ELF)</a>. Demande 238 : mode caractère du terminal (ReadKey de Crt : touches lues une à une, touches spéciales en séquences d'échappement) et PUSHAD/POPAD en 32 bits, pour les programmes <code>-CLINUX32</code>/<code>-CLINUX64</code> d'OS2PC.</td>
		</tr>
		<tr>
			<td><b>MACHORUN.PAS</b></td>
			<td>Couche macOS (nouveau, demande 240) : exécute un programme macOS en mode console, Mach-O 64 bits pour <b>x86-64</b> ou pour <b>arm64</b> (Apple Silicon), ou fichier universel, en interprétant son code (processeur x86-64 d'ELFRUN avec SSE3 à SSE4.1 ; processeur AArch64 avec virgule flottante et NEON, écrits en Pascal), en tenant lieu de dyld et de la libSystem (liaisons classiques et pointeurs chaînés, 421 fonctions de la bibliothèque C) et en traduisant ses appels système BSD de XNU vers OS2-Zero. Le chargeur du noyau la lance tout seul pour un fichier Mach-O. <code>MACHORUN /INFO</code>, <code>/TRACE</code>, <code>/TEST</code>, <code>/ARCH:ARM64</code>, <code>/ARCH:X86_64</code> ; voir <a href="Compatibilité-et-virtualisation#programmes-macos-mach-o-64-bits-x86-64-et-arm64--couche-machorun-nouveau">Programmes macOS (Mach-O)</a>. Nouveau (demande 262) : exécute aussi les programmes <b>ELF 64 bits aarch64</b> statiques de Linux et d'Android (PIE compris, appels système de Linux aarch64), comme ceux de <code>CPPC /T:ANDROID64</code> : <code>MACHORUN programme</code>.</td>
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
			<td><b>APPS/ZGREP.PAS</b></td>
			<td>Grep pour OS2Zero (dossier Système OS2-Zero du bureau) : recherche de texte ou d'expressions régulières dans les fichiers d'un ou de plusieurs dossiers, dans le genre de grepWin, avec les menus et l'apparence d'OS/2 : boutons Rechercher (sans rien modifier) et Remplacer (avec confirmation et copies .BAK) séparés, limites de taille, de noms et de dossiers, vue Fichiers ou Contenu, encodages ANSI, UTF-8 et UTF-16, recherche dans un fil séparé qui laisse le bureau libre ; le menu contextuel d'un dossier ou d'un lecteur de l'Explorateur OS2-Zero l'ouvre sur ce dossier. Moteur d'expressions régulières repris de GREP.PAS du dépôt LINUX-0.</td>
		</tr>
		<tr>
			<td><b>APPS/HEXEDIT.PAS</b></td>
			<td>Éditeur Hex (dossier Système OS2-Zero du bureau) : un fichier en hexadécimal (offset, 16 octets par ligne) et en caractères, barre de défilement qui montre où est la vue dans le fichier, recherche et remplacement de texte ou d'octets hexadécimaux, Aller à l'offset, modification en mode édition (refrappe ou insertion, annulation, octets modifiés en rouge), blocs, presse-papiers, comparaison, interprétation des données ; menus et apparence d'OS/2. Le menu contextuel d'un fichier dans l'Explorateur OS2-Zero l'ouvre sur ce fichier.</td>
		</tr>
		<tr>
			<td><b>APPS/ARCHIVE.PAS</b></td>
			<td>Archive compressé (dossier Système OS2-Zero du bureau) : gestionnaire d'archives dans le genre de WinZip ou 7-Zip, avec les menus d'OS/2 Warp 3 ; lit et écrit ZIP, ARJ, LZH, ARC, ZOO, GZIP, TAR, TAR.GZ, TAR.BZ2, BZIP2, COMPRESS (.Z), XZ et PAK, lit CPIO et LZMA ; ouvre une archive comme un dossier, ajoute, extrait, teste, supprime, dans un fil de travail avec une boîte de progression ; menu contextuel des archives dans l'Explorateur OS2-Zero (Visualiser, Décompresser ici, Décompresser..., Tester, Ajouter à l'archive) ; ligne de commande <code>/L /X /T /A /D</code> et essai automatique <code>/TEST</code>. Se compile aussi avec Free Pascal pour les essais sous Linux. Nouveau : lit les PAK compressés (version 2, entrées « Deflate », comme CARTOGRA.PAK).</td>
		</tr>
		<tr>
			<td><b>CLEORIUM.PAS</b></td>
			<td>Cléorium (dossier Système OS2-Zero du bureau) : gestionnaire de mots de passe dans le genre de KeePass, avec les menus d'OS/2 ; lit et écrit les bases KeePass KDBX 4.x et 3.1, lit KeePass 1.x (.kdb) ; AES-256, ChaCha20, Twofish, Argon2d/id, AES-KDF, fichiers clés ; groupes, entrées, historique, pièces jointes, générateur de mots de passe, verrouillage, import et export CSV ; exemple <code>C:\CLEORIUM\EXEMPLE.KDB</code> (données fictives, mot de passe demo, IMAGE/CLEORIUM). Se compile aussi avec Free Pascal pour les essais sous Linux.</td>
		</tr>
		<tr>
			<td><b>NES.PAS</b></td>
			<td>Émulateur NES (dossier Système OS2-Zero du bureau) : portage pour Presentation Manager du NES.PAS de DEV-COOLS ; 6502, PPU, APU, mappers 0, 1, 2, 3, 4, 7, 11, 34, 66 et 71, sauvegardes rapides, manette de jeu et son, menus d'OS/2 ; ROM de démonstration originale <code>C:\NES\OS2DEMO.NES</code> (IMAGE/NES) ; <code>/TEST</code> et <code>/BENCH</code> (mesure, demande 374) sur COM1.</td>
		</tr>
		<tr>
			<td><b>CSCRIPT.PAS</b></td>
			<td>Commande CSCRIPT : hôte de script VBScript en mode console (compatible Windows Script Host 5.812 : scripts .VBS, objets WScript et Err), porté de DEV-COOLS ; exemples IMAGE/CSCRIPT (C:\CSCRIPT).</td>
		</tr>
		<tr>
			<td><b>POWER.PAS</b></td>
			<td>Commande POWER (nouveau, demande 223), portée de POWER.PAS de MSDOS-0 avec les mêmes paramètres : <code>ADV:MAX</code> (processeur jamais arrêté au repos), <code>ADV:REG</code> (défaut) et <code>ADV:STD</code> (HLT au repos), <code>ADV:MIN</code> (HLT et écran éteint après 5 minutes sans entrée), <code>ADV:OFF</code> (mise hors tension ACPI) ; sans paramètre, l'état réel (temps de repos, écran, APM absent, tables ACPI). Réglage gardé par le noyau (KrnDiskCtl 40).</td>
		</tr>
		<tr>
			<td><b>PSCRIPT.PAS</b></td>
			<td>Commande PSCRIPT : interpréteur de PascalScript en mode console (scripts .PSC, objet WScript), porté de DEV-COOLS ; exemples IMAGE/PSCRIPT (C:\PSCRIPT).</td>
		</tr>
		<tr>
			<td><b>PS1.PAS</b></td>
			<td>Émulateur PS1 (dossier Système OS2-Zero du bureau, nouveau) : console PlayStation ; R3000A, GTE, GPU, SPU, CD-ROM (XA, CD audio), MDEC, manettes et cartes mémoire, BIOS simulé en Pascal ou BIOS de l'utilisateur, images .CUE/.BIN/.ISO, lecteur de CD-ROM, EXE PS-X, sauvegardes rapides, menus d'OS/2 ; démonstration originale <code>C:\PS1\OS2DEMO.EXE</code> et <code>.ISO</code> (IMAGE/PS1) ; <code>/TEST</code> sur COM1. Se compile aussi avec Free Pascal (banc d'essai sous Linux).</td>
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
			<td><b>FTP.PAS</b></td>
			<td>Commande FTP (nouveau, demande 400) : clone de la commande ftp d'OS/2 Warp, de Windows et de BSD, d'après FTP.PAS du dépôt NETWORKKIT-P ; invite <code>ftp&gt;</code> (open, ls, dir, get, put, mget, mput, reget, append, rename, delete, mkdir, passive, active, macdef, !...), options <code>-v -n -i -d -g -p -A -s:fichier -w:taille</code>, scripts par <code>-s:</code>, <code>&lt;</code> ou tube, NETRC, adresses ftp://, noms UTF-8 ; sockets de TCPIP32.DLL ; se compile aussi avec Free Pascal. Voir <a href="Commandes#commande-ftp--clone-de-la-commande-ftp-ftppas-nouveau-demande-400">Commande FTP</a>.</td>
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
			<td><b>GREP.PAS</b></td>
			<td>Cette commande cherche des motifs (expressions régulières de base ou étendues, chaînes fixes) dans des fichiers ou dans l'entrée standard, comme <code>grep</code> d'Unix : portage de la commande GREP de Linux-0 (<code>-i -v -w -x -n -c -l -L -o -r -E -F -e -f -A -B -C -m</code>, <code>--include</code>, <code>--exclude</code>, et <code>/I /V /N /C</code>) ; jokers développés par GREP lui-même, à droite d'un tube (<code>DIR | GREP -i "\.exe$"</code>) ou après <code>&lt;</code>.</td>
		</tr>
		<tr>
			<td><b>HC.PAS</b></td>
			<td>Commande HC (nouveau, demande 272) : compilateur d'aide WinHelp 3.x porté de HC.PAS du dépôt DEV-COOLS (projet .HPJ et sources .RTF → fichier .HLP ; <code>HC /DUMP</code> vérifie un .HLP) ; exemples IMAGE/HC dans C:\HC. Demande 277 : index des mots-clés (|KWBTREE, |KWDATA, |KWMAP, arbres B à plusieurs pages), WinHelp 3.0, 3.1 et 4 (Windows 95, <code>/W4</code>, fichier de contenu .CNT) ; nouveaux exemples IMAGE/HC/CMDINDEX.HPJ et CMDINDEX.RTF (index de 286 mots-clés) et IMAGE/HC/AIDE95.HPJ et AIDE95.RTF (projet WinHelp 4). Voir <a href="Commandes#commandes-hc-et-rc--aide-winhelp-et-ressources-dos2-et-de-windows-hcpas-et-rcpas">Commandes</a>.</td>
		</tr>
		<tr>
			<td><b>HG.PAS</b></td>
			<td>Zero Hg (nouveau, demande 301 ; commande <code>hg</code>) : clone de Mercurial (init, clone, add, addremove, forget, remove, status, commit, log et log -G, diff, update, merge, resolve, revert, cat, manifest, files, annotate, branch, branches, tag, tags, heads, parents, identify, summary, root, paths, pull, push, incoming, outgoing, serve, version, help) ; dépôt <code>.hg</code> de Mercurial (revlog v1, store avec fncache et dotencode, dirstate v1), vérifié par <code>hg verify</code> du Mercurial d'origine ; clone et pull par http://, <code>hg serve</code> (serveur HTTP en lecture) ; aide en français. Voir <a href="Commandes#commande-hg--zero-hg-clone-de-mercurial-hgpas-nouveau-demande-301">Commandes</a>.</td>
		</tr>
		<tr>
			<td><b>HORLOGE.PAS</b></td>
			<td>Horloge (dossier Productivité du bureau) : cadran à aiguilles par défaut (trotteuse, date, chiffres arabes ou romains), affichage numérique à 7 segments, chronomètre à tours, minuterie, alarme avec rappel, carillon, format 12 ou 24 heures, réglage de la date et de l'heure ; menus et apparence d'OS/2, fenêtre redimensionnable, réglages dans C:\HORLOGE.INI.</td>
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
			<td><b>JVM.PAS</b></td>
			<td>Machine virtuelle Java (commandes JVM et JAVA, dossier Developer Kit ; demande 406) : portage de JVM.PAS du dépôt DEV-COOLS, en un seul fichier compilé par OS2PC (et toujours par Free Pascal) : fichiers .class de Java 21 et archives .jar (<code>JAVA Classe</code>, <code>JAVA -cp</code>, <code>JAVA -jar</code>), bibliothèque du JDK (java.lang, java.util, flux, java.util.concurrent, java.io, java.nio.file, java.time, réflexion...), fils Java en coroutines, conversions exactes des <code>double</code>, console en page 850 ; les applications AWT et Swing s'ouvrent dans une fenêtre de Presentation Manager (image en mémoire et <code>GpiDrawBits</code>). JAVA.EXE est une copie de JVM.EXE faite par BUILD.sh et BUILD.BAT.</td>
		</tr>
		<tr>
			<td><b>KEYB.PAS</b></td>
			<td>Cette commande permet de choisir la disposition du clavier : <code>KEYB xx[,yyy[,fichier]] [/E] [/ID:nnn]</code>, 23 pays (BE BR CF CZ DK FR GR HU IT LA NL NO PL PO SF SG SL SP SU SV UK US YU), pages de codes 437, 850, 852, 860, 863 et 865 ; plans normal, Maj et Alt Gr, touches mortes. Les dispositions sont écrites dans KEYB.PAS par <b>TOOLS/MKKEYB.PY</b> ; le noyau les applique (KrnKbdCtl 6) aux programmes en mode texte, aux sessions DOS et à Presentation Manager. Les mêmes tables sont dans PMSHELL.PAS (objet Clavier de Configuration du système, nouveau).</td>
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
			<td><b>LHICE.PAS</b></td>
			<td>Cette commande (portée du dépôt corail) crée et lit des archives LHarc/ICE (.ICE, méthodes -lh0- et -lh1-) : <code>LHICE a|u|m|f|d|e|x|p|l|v|t [/switches] archive[.ICE] [fichiers]</code>.</td>
		</tr>
		<tr>
			<td><b>LINK.PAS</b></td>
			<td>Éditeur de liens OMF, porté de LINK.PAS du dépôt DEV-COOLS (commande de CMD.EXE) : lie les .OBJ de MASM et les bibliothèques .LIB en programme <b>MS-DOS</b> (MZ ou .COM avec /TINY), <b>OS/2 1.x</b> (NE 16 bits), <b>OS/2 2.x/Warp</b> (LX 32 bits) ou <b>Windows</b> (PE 32 bits, console ou fenêtre) ; syntaxe de LINK de Microsoft et de LINK386 (<code>LINK objs,exe,map,libs,def;</code>), fichier .DEF (NAME, EXETYPE, IMPORTS, STACKSIZE...), /FORMAT, /MAP, /API, fichiers de réponse.</td>
		</tr>
		<tr>
			<td><b>ML.PAS</b></td>
			<td>Assembleur 80386 (Win32), compatible MASM 6, porté de ML.PAS du dépôt DEV-COOLS (commande de CMD.EXE) : .386, .MODEL FLAT, PROC USES, LOCAL, INVOKE ; exécutable <b>PE32</b> console (qui s'exécute dans OS2-Zero), objet COFF (/c), listing (/Fl) ; erreurs <code>FICHIER(ligne) : erreur : texte</code>, code de retour 0, 1 ou 2 ; exemples dans <code>C:\ASMDEV</code>. Voir <a href="Programmes-Developer-Kit#assembleurs-de-dev-cools-11-processeurs">Assembleurs de DEV-COOLS</a>.</td>
		</tr>
		<tr>
			<td><b>ASM68.PAS</b></td>
			<td>Assembleur Motorola 68000, porté de ASM68.PAS du dépôt DEV-COOLS (commande de CMD.EXE) : macros, étiquettes locales ; S-Record (.S68) et listing paginé ; erreurs <code>FICHIER(ligne) : erreur : texte</code>, code de retour 0, 1 ou 2 ; exemples dans <code>C:\ASMDEV</code>. Voir <a href="Programmes-Developer-Kit#assembleurs-de-dev-cools-11-processeurs">Assembleurs de DEV-COOLS</a>.</td>
		</tr>
		<tr>
			<td><b>ASM8080.PAS</b></td>
			<td>Assembleur Intel 8080, porté de ASM8080.PAS du dépôt DEV-COOLS (commande de CMD.EXE) : binaire .BIN, listing .LIS, objet texte .DAT ; exemples CP/M (.COM en 0100h, BDOS) ; erreurs <code>FICHIER(ligne) : erreur : texte</code>, code de retour 0, 1 ou 2 ; exemples dans <code>C:\ASMDEV</code>. Voir <a href="Programmes-Developer-Kit#assembleurs-de-dev-cools-11-processeurs">Assembleurs de DEV-COOLS</a>.</td>
		</tr>
		<tr>
			<td><b>ASMZ80.PAS</b></td>
			<td>Assembleur Zilog Z80, porté de ASMZ80.PAS du dépôt DEV-COOLS (commande de CMD.EXE) : comme ASM8080, jeu complet du Z80 (IX, IY, DJNZ...) ; erreurs <code>FICHIER(ligne) : erreur : texte</code>, code de retour 0, 1 ou 2 ; exemples dans <code>C:\ASMDEV</code>. Voir <a href="Programmes-Developer-Kit#assembleurs-de-dev-cools-11-processeurs">Assembleurs de DEV-COOLS</a>.</td>
		</tr>
		<tr>
			<td><b>ASM6502.PAS</b></td>
			<td>Assembleur MOS 6502, porté de ASM6502.PAS du dépôt DEV-COOLS (commande de CMD.EXE) : macros, page zéro ; binaire avec -B, listing ; erreurs <code>FICHIER(ligne) : erreur : texte</code>, code de retour 0, 1 ou 2 ; exemples dans <code>C:\ASMDEV</code>. Voir <a href="Programmes-Developer-Kit#assembleurs-de-dev-cools-11-processeurs">Assembleurs de DEV-COOLS</a>.</td>
		</tr>
		<tr>
			<td><b>ASMZ8000.PAS</b></td>
			<td>Assembleur Zilog Z8000 (Z8002), porté de ASMZ8000.PAS du dépôt DEV-COOLS (commande de CMD.EXE) : binaire et listing ; IN/OUT ajoutés ; erreurs <code>FICHIER(ligne) : erreur : texte</code>, code de retour 0, 1 ou 2 ; exemples dans <code>C:\ASMDEV</code>. Voir <a href="Programmes-Developer-Kit#assembleurs-de-dev-cools-11-processeurs">Assembleurs de DEV-COOLS</a>.</td>
		</tr>
		<tr>
			<td><b>OS9ASM.PAS</b></td>
			<td>Assembleur Motorola 6809, OS-9 de Microware, porté de ASM.PAS du dépôt DEV-COOLS (commande de CMD.EXE) : module OS-9 (.obj), listing sur la sortie standard ; appels F$Exit et I$WritLn ; erreurs <code>FICHIER(ligne) : erreur : texte</code>, code de retour 0, 1 ou 2 ; exemples dans <code>C:\ASMDEV</code>. Voir <a href="Programmes-Developer-Kit#assembleurs-de-dev-cools-11-processeurs">Assembleurs de DEV-COOLS</a>.</td>
		</tr>
		<tr>
			<td><b>ASM430.PAS</b></td>
			<td>Assembleur TI MSP430, porté de ASM430.PAS du dépôt DEV-COOLS (commande de CMD.EXE) : image de 2 Ko (F800h à FFFFh, vecteur de reset) et listing ; erreurs <code>FICHIER(ligne) : erreur : texte</code>, code de retour 0, 1 ou 2 ; exemples dans <code>C:\ASMDEV</code>. Voir <a href="Programmes-Developer-Kit#assembleurs-de-dev-cools-11-processeurs">Assembleurs de DEV-COOLS</a>.</td>
		</tr>
		<tr>
			<td><b>ASM89.PAS</b></td>
			<td>Assembleur Intel 8089 (processeur d'entrées-sorties), porté de ASM89.PAS du dépôt DEV-COOLS (commande de CMD.EXE) : binaire et listing ; erreurs <code>FICHIER(ligne) : erreur : texte</code>, code de retour 0, 1 ou 2 ; exemples dans <code>C:\ASMDEV</code>. Voir <a href="Programmes-Developer-Kit#assembleurs-de-dev-cools-11-processeurs">Assembleurs de DEV-COOLS</a>.</td>
		</tr>
		<tr>
			<td><b>ASMPCODE.PAS</b></td>
			<td>Assembleur p-code UCSD Pascal, porté de ASMPCODE.PAS du dépôt DEV-COOLS (commande de CMD.EXE) : p-code brut (.COD) ; erreurs <code>FICHIER(ligne) : erreur : texte</code>, code de retour 0, 1 ou 2 ; exemples dans <code>C:\ASMDEV</code>. Voir <a href="Programmes-Developer-Kit#assembleurs-de-dev-cools-11-processeurs">Assembleurs de DEV-COOLS</a>.</td>
		</tr>
		<tr>
			<td><b>ASMARM.PAS</b></td>
			<td>Assembleur ARM 32 bits (ARMv4T, ARMv5TE) et Thumb, nouveau (commande de CMD.EXE) : syntaxe GNU as et armasm, LDR Rx,=valeur, ADR, étiquettes locales 1b/1f, .include ; binaire (8000h), exécutable <b>ELF32</b>, listing ; <code>/TEST</code> : 102 encodages vérifiés ; erreurs <code>FICHIER(ligne) : erreur : texte</code>, code de retour 0, 1 ou 2 ; exemples dans <code>C:\ASMDEV</code>. Voir <a href="Programmes-Developer-Kit#assembleurs-de-dev-cools-11-processeurs">Assembleurs de DEV-COOLS</a>.</td>
		</tr>
		<tr>
			<td><b>APPS/ASMDEV.PAS</b></td>
			<td>Assembler Developer (dossier Developer Kit du bureau) : EDI multifenêtre des onze assembleurs de DEV-COOLS et de MASM (8086, MS-DOS), aux menus d'OS/2 ; choix du processeur dans le menu Assembleur (ligne <code>; ASMDEV:</code>, ASMDEV.INI, contenu, extension), coloration propre à chaque processeur, F9 assemble sans bloquer le bureau (erreurs dans la fenêtre Messages), Ctrl+F9 exécute dans un simulateur intégré (Z80, 8080, 6502, 68000, ARM, MSP430, 6809/OS-9, Z8000, p-code, 8089 ; 80386 et 8086 de MASM dans une fenêtre OS/2) ; mode <code>/TEST</code> (66 essais sur COM1). Voir <a href="Programmes-Developer-Kit#assembler-developer-appsasmdevpas">Assembler Developer</a>.</td>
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
			<td><b>APPS/ANYMP4.PAS</b></td>
			<td>Cette application, Convertisseur de format vidéo (dossier Multimédia, ANYMP4.EXE), est le portage pour Presentation Manager d'ANYMP4.PAS du dépôt FFMPEG-0 : conversion de fichiers vidéo, audio et image (MP4, MOV, MKV, WebM, AVI, FLV, TS, MXF, WMV, MPG, OGV, MP3, AAC, FLAC, WMA, AC-3, WAV, GIF, BMP...), moteurs H.264, HEVC, VP8, VP9, AV1, ProRes et DNxHD écrits en Pascal ; onglets Convertisseur, Ripper (DVD, Blu-ray), MV (diaporama), Collage et Boîte à outils (16 outils) ; exemples dans C:\ANYMP4.</td>
		</tr>
		<tr>
			<td><b>APPS/VIDPLAY.PAS</b></td>
			<td>Cette application, Visionneuse vidéo (dossier Multimédia, VIDPLAY.EXE), lit les vidéos MP4, M4V, MOV, 3GP, 3G2, F4V, FLV, AVI, DivX, WMV, ASF et MKV avec le son, synchronisé sur l'horloge de MDM.DLL ; décodeurs H.264, HEVC, MPEG-4 part 2 (XviD, DivX), H.263/Sorenson, WMV1/2, Motion JPEG et VP8, son AAC, MP3, MP2, AC-3, WMA, PCM et ADPCM, repris du Convertisseur de format vidéo ; barre de commande à la MMPM/2, liste de lecture, vues 1x, 2x et ajustée ; exemples dans C:\VIDPLAY. Compilée avec l'optimiseur d'OS2PC (REGVAR, PEEPHOLE, 42 routines Register) ; <code>VIDPLAY /BENCH</code> mesure chaque étape sur COM1 (demande 304).</td>
		</tr>
		<tr>
			<td><b>DBMETER.PAS</b></td>
			<td>Cette application, Compteur de décibels (dossier Multimédia, DBMETER.EXE), montre tout de suite le niveau sonore reçu au micro ou à l'entrée ligne de la carte son, ou contenu dans un fichier son (WAV, AIFF, AU, VOC, FLAC, MP3, RAW), et le situe dans un tableau de comparaison de 0 à 180 dB illustré à gauche ; crête, RMS, crête vraie, sonie LUFS (EBU R128), plage LRA, pondérations A, C et Z, temps Rapide, Lent et Impulsion, dB SPL estimé avec étalonnage, historique, calculateur de décibels, signaux d'essai, rapport.</td>
		</tr>
		<tr>
			<td><b>GRAVEUR.PAS</b></td>
			<td>Cette application, Graveur CD/DVD (dossier Multimédia, GRAVEUR.EXE), fabrique des disques de données (ISO 9660 niveau 1, noms longs Joliet, amorçables El Torito) et des CD audio à partir de fichiers WAV, crée et grave des images ISO et BIN/CUE, copie et efface des disques, et décrit le disque et le graveur ; commandes MMC envoyées au lecteur ATAPI (IDE ou SATA AHCI) par KrnDiskCtl 23 et 24 du noyau.</td>
		</tr>
		<tr>
			<td><b>TV.PAS</b></td>
			<td>Cette application, Téléviseur (dossier Multimédia, TV.EXE), est un syntoniseur TV aux menus d'OS/2 : modes Antenne (ATSC), Air (NTSC) et Câble (QAM et NTSC), recherche et changement de canal, horaire télé (tables PSIP), enregistrement en .TS maintenant ou programmé, relecture ; pilote de la clé USB Mygica A681B (MaxLinear MxL692) par GAMEPAD.DLL, démultiplexeur MPEG-TS, décodeurs MPEG-2 et AC-3 ; démonstration avec IMAGE/TV/DEMO.TS (C:\TV) sans clé ; mode <code>/TEST</code> sur COM1 ; canal local 0.1 « Feu de cheminée » (image et son du feu calculés en direct, toujours en tête de la liste), fenêtre agrandissable et plein écran (F11, Alt+Entrée) ; canal local 0.2 « Météo » (émission météo en continu d'après Open-Meteo, pays courant et grandes villes du monde, présentatrice en dessin animé aux cheveux blonds, « Nous éprouvons des difficultés techniques » sans Internet).</td>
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
			<td>Ce jeu, Mon Zoo (dossier Jeux), est un jeu original de gestion de zoo en vue isométrique 3D : enclos, terrains, clôtures, allées, plantes, installations pour les visiteurs, 42 espèces modélisées en 3D (animaux terrestres et marins, dinosaures dont le Parasaurolophus, licorne et monstre du loch Ness), visiteurs et personnel en dessin animé, bassins, tunnel sous-marin, baignade avec les dauphins, mode visiteur, fenêtre agrandissable. Nouveau (demande 312) : mode Démonstration dans le menu Partie (le zoo se construit tout seul sur une carte à part ; une touche, un clic ou la manette rend la main et la partie du joueur reprend telle quelle).</td>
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
			<td>Ce jeu, Les jeux d'hiver (dossier Jeux), est une compétition de sports d'hiver de 1 à 8 joueurs en 12 épreuves (patinage de vitesse 500 m et 1500 m, saut à ski au grand tremplin, biathlon, bobsleigh à deux, luge, patinage artistique, ski acrobatique, slalom géant, combiné nordique, curling, snowboard en half-pipe), avec cérémonies d'ouverture et de clôture, choix du pays parmi 25 drapeaux, notes des juges, podiums, tableau des médailles et records du monde enregistrés dans <code>WINTER.INI</code>. Mode Démonstration (Partie → Démonstration, <code>/AUTO</code>, demande 313) : l'ordinateur enchaîne les épreuves en boucle ; la compétition du joueur est mise de côté puis reprise, records et statistiques intacts.</td>
		</tr>
		<tr>
			<td><b>VIVEO.PAS</b></td>
			<td>Ce jeu, Vivéo (dossier Jeux), est un simulateur de vie original : on crée une famille de Vivéos, on choisit ou construit sa maison dans le quartier des Érables, on la meuble, puis on guide les Vivéos dans leurs besoins, leurs relations, leurs compétences et leur carrière. Les personnages sont calculés en relief par un petit moteur de rendu écrit en Pascal ; la monnaie est le Vivor (V$).</td>
		</tr>
		<tr>
			<td><b>LORENZO.PAS</b></td>
			<td>Ce jeu, Lorenzo (dossier Jeux), est un jeu de plateformes à défilement horizontal aux règles du genre (course avec élan, saut plus haut quand on tient la touche, ennemis écrasés, carapaces qu'on pousse, blocs à surprise, tuyaux, mât d'arrivée, château et pont qui tombe) : Lorenzo, le plombier du Plombier, traverse 8 mondes de 4 niveaux originaux, au soleil, sous l'orage avec pluie et éclairs, dans les égouts, sous la mer, la nuit, en automne, sous la neige et dans les châteaux sur la lave. Tuyaux gris, crocodiles, rats, clés de plombier, champignon empoisonné ; démonstration qui finit le jeu, manette par GAMEPAD.DLL, mode <code>/TEST</code> (46 essais sur COM1). Au monde 1-1, le premier tuyau mène à un grand souterrain de 4 écrans de profondeur (défilement vertical), plein de pièces et sans aucun danger, dont le tuyau du fond ramène au deuxième tuyau (demande 314). Compilé avec les optimisations d'OS2PC (REGVAR, <code>Register</code> sur 59 petites routines, dessin des personnages refait) : une image se dessine 1,9 fois plus vite ; <code>/BENCH</code> donne la mesure sur COM1 (demande 315).</td>
		</tr>
		<tr>
			<td><b>LORENZOK.PAS</b></td>
			<td>Ce jeu, Lorenzo Kart, le Grand Prix de la Pompe (dossier Jeux, LORENZOK.EXE), est une course de karts en pseudo-3D (sol projeté en perspective, karts modélisés en volumes) aux règles des jeux de karts du genre, dans l'univers de Lorenzo : 8 pilotes, 16 circuits originaux en 4 coupes et 4 arènes ; Grand Prix en 50, 100 ou 150 cc, contre-la-montre avec fantôme, course libre et bataille à bulles ; départ aux feux, pièces, blocs à surprise et 10 objets originaux, dérapage et mini-turbo, tremplins, chutes. Démonstration sans fin, son et musique en option (MDM.DLL), manette par GAMEPAD.DLL avec vibrations, mode <code>/TEST</code> (41 essais sur COM1). Course en réseau de 2 à 8 joueurs par le Serveur de jeux (demande 231 : l'hôte simule la course, les invités envoient leurs commandes ; salle d'attente, messages, classement commun).</td>
		</tr>
		<tr>
			<td><b>SPACE.PAS</b></td>
			<td>Ce jeu, ZeroSpace (dossier Jeux, SPACE.EXE), est un combat de vaisseaux vu de dessus dans une arène sans friction, dans le genre des combats spatiaux multijoueurs des années 1990 : huit vaisseaux (Falcon, Interceptor, Spectre, Titan, Guardian, Phantom, Destroyer, Sentinel), l'énergie qui sert à la fois de vie et de munitions, armes, équipements, capsules, sept modes de jeu, robots de cinq niveaux, et l'Étoile OS2-Zero de la mort au centre de la carte. Se joue seul contre les robots, ou en ligne par le Serveur de jeux d'OS2-Zero (2 à 6 joueurs par salon) ; manette par GAMEPAD.DLL, mode <code>/TEST</code> (61 essais sur COM1).</td>
		</tr>
		<tr>
			<td><b>APOCAL.PAS</b></td>
			<td>Ce jeu, L'Apocalypse des Smilings (dossier Jeux, APOCAL.EXE), est un jeu de tir à la première personne dans la tradition des années 1990 : le père Noël bleu, armé de jouets à peinture, affronte les Smilings dans 27 niveaux répartis en 3 épisodes, jusqu'au Roi des Smilings et à sa machine à sourires. Moteur par lancer de rayons, 7 armes à peinture, 6 sortes de Smilings plus le Roi et deux chefs, clés, portes, interrupteurs, secrets et ascenseurs, 4 modes, 5 difficultés, sauvegardes, musique de Noël, manette par GAMEPAD.DLL, mode <code>/TEST</code> (139 essais sur COM1).</td>
		</tr>
		<tr>
			<td><b>ZEROXDER.PAS</b></td>
			<td>Ce jeu, Zeroxder (dossier Jeux, ZEROXDER.EXE), est un jeu d'action à défilement : le véhicule d'assaut ZX-1, robot qui se transforme en avion à réaction, explore les 16 régions du Monde interdit (cavernes, cales de chargement, fonderie, réacteur... jusqu'au Noyau et son Gardien). Laser à recherche de chaleur, énergie, bouclier, ENMAX, une seule vie ; dessins, police « ordinateur », ennemis et régions originaux ; manette par GAMEPAD.DLL, meilleurs scores dans ZEROXDER.INI, mode <code>/TEST</code> (16 régions traversées par le pilote automatique, sur COM1).</td>
		</tr>
		<tr>
			<td><b>BOMBE.PAS</b></td>
			<td>Ce jeu, L'homme à la bombe (dossier Jeux, BOMBE.EXE, demande 407), est un jeu de poseur de bombes dans une grille de 15 × 13 cases, avec les règles des jeux du genre (Bomberman) mais des dessins, des ennemis et des sons originaux : bombes en croix qui éclatent au bout de 3 secondes et en chaîne, briques à casser, bonus cachés (Bombe, Flamme, Vitesse, Détonateur, Passe-muraille, Passe-bombe, Ignifugé, Invincibilité, Vie), sortie cachée qui s'ouvre quand tous les ennemis sont vaincus, huit sortes d'ennemis, temps limité, vies et niveaux sans fin ; Bataille à deux joueurs au clavier partagé ou contre l'ordinateur (mort subite après 2 minutes), démonstration, sons (MDM.DLL), manette (GAMEPAD.DLL), Statistiques de jeu (GAMERS.DLL), meilleurs scores dans BOMBE.INI, essais <code>/TEST</code> sur COM1.</td>
		</tr>
		<tr>
			<td><b>HOCKEY.PAS</b></td>
			<td>Ce jeu, Hockey - La ligne nationale de l'Arctique (dossier Jeux, HOCKEY.EXE), est un match de hockey sur glace vu de dessus selon les règles de la LNH (un gardien et cinq joueurs, lignes bleues, hors-jeu, dégagement refusé, pénalités et avantage numérique, arbitres et juges de lignes) : dix équipes avec logo, mascotte et aréna, cérémonie d'avant-match, saison, séries de la Coupe de l'Arctique, meilleurs pointeurs et records de la ligue, manette (GAMEPAD.DLL) et jeu en ligne par le Serveur de jeux (GAMENET.DLL).</td>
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
			<td><b>APPS/CUISINE.PAS</b></td>
			<td>Cette application, Cuisiner (dossier Loisirs), est le livre de recettes de la section Cuisine de gladir.com : les 21 repas avec la vignette de leur photo, la sauce à spaghetti et la sauce aux champignons (quantités x½ à x4 recalculées, lien vers la minuterie), les 946 ingrédients (recherche en tapant, sans accents ni casse ; fiche en français, anglais, espagnol et latin), les six pages de l'annexe, la recette du pâté à la viande (recette de l'auteur, sept photos des étapes, page 13), les recettes personnelles (CUISINER.DAT : ajouter, modifier, supprimer), la liste d'épicerie (fichier .TXT), le convertisseur de mesures et la minuterie ; texte et vignettes dans le source, tramées en 16 couleurs.</td>
		</tr>
		<tr>
			<td><b>APPS/MARIAGE.PAS</b></td>
			<td>Cette application, Mariage (dossier Loisirs), planifie un mariage : plus de cent étapes types en dix périodes, chacune avec son échéance et son statut (non commencée, en cours, complétée, sans objet ; pastilles de couleur dans la liste et le sommaire, progression, retards), les mariés et les témoins, la cérémonie (religieuse, civile, laïque ; documents requis, déroulement), les faire-part composés à partir du plan (cinq modèles dessinés, date en toutes lettres), les tenues, le repas et le plan de tables, les invités et leurs réponses, le budget au cent près, les prestataires, le jour J, la lune de miel ; fichier texte .MAR, export du plan, mode <code>/TEST</code> (23 essais sur COM1).</td>
		</tr>
		<tr>
			<td><b>APPS/CADBLOC.PAS</b></td>
			<td>Cette application, Cadre de Bloc (dossier Loisirs), est le portage sur Presentation Manager de LEOCAD.PAS du dépôt CloneDRAW : conception de modèles de briques de construction en 3D (fichiers LDraw .LDR, .MPD, pièces .DAT), rendu 3D logiciel en une ou quatre vues, aimantation sur les tenons, groupes, étapes de montage, sous-modèles, caméras, animation, exports (PNG, BMP, GIF, HTML, POV-Ray, OBJ, 3DS, BrickLink) ; pièces et plans d'exemple dans <code>C:\CADBLOC</code>, mode <code>/TEST</code>.</td>
		</tr>
		<tr>
			<td><b>APPS/PISCINE.PAS</b></td>
			<td>Cette application, Piscine (dossier Loisirs), montre une piscine en vue aérienne dessinée d'après ses propriétés (creusée, hors-terre ou semi-creusée ; ronde, ovale, rectangulaire, en L, en U ou haricot ; diamètre ou longueur et largeur, profondeur, fond incliné), la liste de ses propriétés (température extérieure, pompe de filtration, thermopompe, toile solaire, tarif) et de ses volumes calculés, un arbre des entretiens (chlore, pH, alcalinité, choc, filtre...) avec échéances, analyses de l'eau et doses théoriques, et la consommation électrique théorique en barre d'état (fichier .PSC) ; exemples dans <code>C:\PISCINE</code>, mode <code>/TEST</code>.</td>
		</tr>
		<tr>
			<td><b>APPS/GEIGER.PAS</b></td>
			<td>Cette application, Compteur Geiger (dossier Urgence), lit les compteurs de rayonnement GQ GMC (300E, 320, 500+, 600 PRO, 800...) par USB (CH340, FTDI, CP210x, sur la couche USB de GAMEPAD.DLL) ou par un port série (protocole GQ-RFC1201/1801) et montre le débit de dose sur un cadran gradué en échelle des dangers, avec l'échelle des repères (fond naturel, AIEA, CIPR), les moyennes, la dose cumulée, l'historique, les alarmes, le journal CSV et une démonstration sans appareil ; mode <code>/TEST</code>.</td>
		</tr>
		<tr>
			<td><b>TCPCFG.PAS</b></td>
			<td>Cette application, TCP/IP (dossier Outils réseau), est le carnet Configuration TCP/IP : adresse fixe ou DHCP, masque, passerelle et routes, nom d'hôte, domaine, DNS principal et secondaire, fichier HOSTS, pilote de la carte, serveurs lancés au démarrage (RUN= : Web, SSH, Bureau à distance, DNS), état de l'interface ; Appliquer écrit CONFIG.SYS et met la configuration en service sans redémarrer.</td>
		</tr>
		<tr>
			<td><b>MASM.PAS</b></td>
			<td>Macro assembleur 8086 compatible MASM 5.x, porté de MASM.PAS du dépôt DEV-COOLS (commande de CMD.EXE) : assemblage en deux passes, fichiers .OBJ (OMF) et .LST, macros, STRUC, blocs IF ; l'option /EXE écrit un exécutable MS-DOS que la machine virtuelle DOS lance directement ; exemples dans C:\MASM. Version 1.2 (demande 168) : corrections des EXTRN et des données relogeables ; exemple de deux modules EXTMAIN.ASM + EXTLIB.ASM (IMAGE/MASM).</td>
		</tr>
		<tr>
			<td><b>HTOP.PAS</b></td>
			<td>Cette commande (demande 273) est un visualiseur interactif des processus à la manière de <code>htop</code> : jauges du processeur, de la mémoire et de l'échange, tâches, charge moyenne, durée de marche, liste triable des processus (15 colonnes), arbre, recherche, filtre, signal (arrêt), priorité (F7/F8), marques, configuration gardée dans C:\HTOP.CFG ; en plein écran, dans une fenêtre OS/2 et dans un terminal SSH (séquences ANSI) ; options <code>-d -s -u -p -t -C -F --readonly -h -v /TEST</code>. Voir <a href="Commandes#commande-htop--processus-en-direct-façon-htop-htoppas-nouveau-demande-273">Commande HTOP</a>.</td>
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
			<td>Pascal Developer : environnement de développement intégré Pascal de Presentation Manager (dossier Developer Kit du bureau), dans l'esprit de Borland Pascal mais avec l'apparence d'OS/2 : fenêtres d'édition MDI à coloration syntaxique, compilation par OS2PC.EXE, exécution, boîte Information. Menu Aide : Index, Sommaire, Aide sur le mot (Ctrl+F1) et Mots réservés ouvrent la référence du langage (PASCAL.INF) dans VIEW. Menus Exécuter (pas à pas, tracer, aller au curseur, jusqu'au retour par OS2-Zero Debugger, répertoire d'exécution, réinitialiser le programme) et Compiler (Make, Construire, fichier principal, messages du compilateur) comme l'EDI de Free Pascal. Fichier → Exemples (et Aide → Exemples de programmes) : les 58 programmes d'exemple de C:\PASCAL, avec leur description, à ouvrir, compiler et exécuter. Demande 243 : Compiler → Cible... choisit le programme produit par OS2PC (OS/2 PE, OS/2 LX, Windows 32 bits, MS-DOS 16 bits, Linux ARM, Linux 32 et 64 bits, macOS 64 bits), gardé dans PASDEV.INI et montré dans la barre d'état ; Ctrl+F9 exécute le programme selon sa cible (console OS/2, machine virtuelle DOS, ELFRUN, MACHORUN), le débogueur reste réservé à OS/2 PE. Demande 253 : Compiler → Cible propose aussi macOS 64 bits ARM (<code>-CMACOSARM64</code>, Mach-O arm64 signé ad hoc, exécuté par MACHORUN). Demande 259 : et Android ARM64 (<code>-CANDROID64</code>, ELF aarch64 statique et PIE, exécuté par MACHORUN). Sources UTF-8 : un source UTF-8 est montré en page 850 et réenregistré sans perte (encodage dans la ligne d'état, Fichier → Encodage), comme dans C++ Developer.</td>
		</tr>
		<tr>
			<td><b>TURBO.PAS</b></td>
			<td>Zero Turbo Pascal (dossier Developer Kit du bureau, commande <code>TURBO [fichier...] [/TEST]</code>) : environnement de développement intégré en mode texte (80 × 25, plein écran ou fenêtre OS/2) qui reprend les menus, les boîtes de dialogue et les touches de l'EDI de Turbo Pascal 7, en français, et compile avec OS2PC.EXE : éditeur à fenêtres multiples et coloration syntaxique (touches WordStar et CUA, blocs, annulation multiple, recherche et remplacement avec expressions régulières), compilation avec boîte de progression et positionnement sur l'erreur, Make et Build, exécution et écran utilisateur, débogage par OS2-Zero Debugger, Grep, aide intégrée à liens, configuration TURBO.TP. Programme OS/2 PE 32 bits, sans la limite de mémoire de l'EDI d'origine sous DOS. Demande 238 : Compiler → Cible propose aussi Linux 32 bits et Linux 64 bits (ELF sans extension, exécuté par ELFRUN). Demande 242 : et macOS 64 bits (<code>-CMACOS64</code>, Mach-O x86-64 sans extension, exécuté par MACHORUN.EXE). Demande 253 : et macOS ARM (<code>-CMACOSARM64</code>, Mach-O arm64 signé ad hoc, exécuté par MACHORUN.EXE). Demande 259 : et Android ARM64 (<code>-CANDROID64</code>, ELF aarch64 PIE, exécuté par MACHORUN.EXE).</td>
		</tr>
		<tr>
			<td><b>TC.PAS</b></td>
			<td>Zero Turbo C++ (nouveau, demande 228 ; dossier Developer Kit du bureau, commande <code>TC [fichier...|projet.PRJ] [/TEST] [/?]</code>) : environnement de développement intégré C/C++ en mode texte (80 × 25, plein écran ou fenêtre OS/2) dans l'esprit de l'EDI de Turbo C++ 3.0, en français, qui compile avec <code>CPPC --turbocpp</code> pour les cibles DOS (MZ 8086, avec pseudo-registres, <code>geninterrupt</code>, assembleur en ligne et fonctions <code>interrupt</code>), Windows (PE 32 bits) et OS/2 (LX 32 bits) : éditeur à coloration du C/C++, boîte Compilation, fenêtre Messages, Make et Build all, projets .PRJ, options de Turbo C++ (celles que CPPC ne suit pas sont grisées « sans effet »), exécution et écran utilisateur, Zero Turbo Debugger pour les cibles 32 bits, évaluateur d'expressions du C, aide intégrée à liens, configuration TCCONFIG.TC. Voir <a href="Programmes-Developer-Kit#zero-turbo-c-tcpas">Zero Turbo C++</a>. Nouveau (demande 229) : la cible DLL Windows produit NOM.DLL (exemples MADLL.CPP et UTILDLL.CPP). Nouveau (demande 237) : cibles Linux 32 bits (ELF i386) et Linux 64 bits (ELF x86-64), programmes lancés par ELFRUN (exemples LINUX.CPP et LINUXARG.CPP). Nouveau (demande 241) : cible macOS 64 bits (Mach-O x86-64, <code>CPPC /T:MACOS64</code>), programme lancé par MACHORUN (exemple MACOS.CPP). Nouveau (demande 254) : cible macOS 64 bits ARM (Mach-O arm64 signé ad hoc, <code>CPPC /T:MACOSARM64</code>), programme lancé par MACHORUN (exemple MACARM.CPP). Nouveau (demande 262) : cible Android ARM64 (ELF aarch64 PIE statique, <code>CPPC /T:ANDROID64</code>), programme lancé par MACHORUN (exemple ANDROID.CPP).</td>
		</tr>
		<tr>
			<td><b>IMAGE/TCPP/*.*</b></td>
			<td>Exemples de Zero Turbo C++ installés dans C:\TCPP (demande 228) : BONJOUR.CPP, CIBLE.CPP (même source pour DOS, Windows et OS/2), REGISTRE.CPP (pseudo-registres, INT 21h, INT 10h, <code>asm</code>), HORLOGE.CPP (fonction <code>interrupt</code> sur l'INT 1Ch), COULEURS.CPP (<code>conio.h</code>), et le projet DEMO.PRJ (FORMES.CPP, AIRES.CPP, AIRES.H). Nouveau (demande 229) : MADLL.CPP (DLL Windows : fonctions <code>_export</code>, <code>DllMain</code>), MADLL.DEF et le projet MADLL.PRJ, UTILDLL.CPP (programme Windows qui appelle MADLL.DLL). Nouveau (demande 237) : LINUX.CPP (programme Linux 32 ou 64 bits : <code>sizeof(long)</code>, STL, <code>getenv</code>) et LINUXARG.CPP (arguments et fichiers ; code de sortie = nombre de lignes) ; CIBLE.CPP reconnaît aussi les cibles Linux. MACOS.CPP (demande 241, macOS 64 bits) et MACARM.CPP (demande 254, macOS 64 bits ARM : arguments, calculs, fichier ; code de sortie = nombre d'arguments) ; CIBLE.CPP reconnaît aussi les deux cibles macOS. ANDROID.CPP (demande 262, Android ARM64 : arguments, calculs, 4 Mo de <code>malloc</code>, fichier écrit, renommé, relu et supprimé ; code de sortie = nombre d'arguments) ; CIBLE.CPP reconnaît aussi Android.</td>
		</tr>
		<tr>
			<td><b>BP.PAS</b></td>
			<td>Boréal Pascal 7.0 (dossier Developer Kit du bureau, commande <code>BP [fichier...] [/TEST] [/NAVTEST:fichier]</code>) : environnement de développement intégré en mode texte dans l'esprit de BP.EXE de Borland Pascal 7, en français, qui compile avec OS2PC.EXE ; tout Zero Turbo Pascal, plus le menu système ≡, le <b>navigateur d'objets</b> (Chercher → Objets, Unités, Globaux, Symbole : arbre de l'héritage, unités et dépendances, portée, références croisées complètes avec saut au source, navigateur précédent, Options → Navigateur ; données tirées d'un analyseur Pascal écrit dans BP.PAS, qui tient un projet comme MonsterBook), les cibles OS/2 PE, OS/2 LX, MS-DOS mode réel (OS2PC hôte seulement), mode protégé, Windows 3.0 et Win32, la compilation des programmes à unités (réunies en un seul source pour OS2PC), l'ouverture du fichier sous le curseur, les outils MASM et Zero Turbo Debugger, la configuration BP.TP et le bureau BP.DSK (navigateurs compris). Demande 238 : Compiler → Cible propose aussi Linux 32 bits (<code>-CLINUX32</code>) et Linux 64 bits (<code>-CLINUX64</code>) ; Ctrl+F9 exécute l'ELF par ELFRUN. Demande 239 : Fichier → Télécharger des projets (MonsterBook prédéfini, copié dans <code>C:\SOURCE\CHANTAL\</code>, et Corail, copié dans <code>C:\SOURCE\CORAIL\</code>, demande 239B ; projets ajoutés dans <code>C:\SOURCE\&lt;nom&gt;\</code>, archive GitHub décompressée au fil de la réception ou <code>GIT.EXE clone</code> ; liste gardée dans <code>BPPROJET.LST</code>). Demande 242 : macOS 64 bits (<code>-CMACOS64</code>, Mach-O x86-64) ; Ctrl+F9 le fait exécuter par MACHORUN.EXE. Demande 253 : macOS 64 bits ARM (<code>-CMACOSARM64</code>, Mach-O arm64 signé ad hoc) ; Ctrl+F9 le fait aussi exécuter par MACHORUN.EXE. Demande 259 : Android ARM64 (<code>-CANDROID64</code>, ELF aarch64 statique et PIE) ; Ctrl+F9 le fait exécuter par MACHORUN.EXE (sans lui : message « adb push »). Optimisé (demande 351) : registres d'OS2PC (<code>{$OPTIMIZATION REGVAR,PEEPHOLE}</code>, 54 routines <code>Register</code>), dessin de l'éditeur, coloration et recherche sans copie de ligne, nouveau mode <code>BP /BENCH[:fichier]</code> (durée et empreinte de chaque étape sur COM1) ; banc d'essai 28,7 → 6,9 s à résultats identiques.</td>
		</tr>
		<tr>
			<td><b>TD.PAS</b></td>
			<td>Zero Turbo Debugger (dossier Developer Kit du bureau, commande <code>TD [options] [programme [arguments]]</code>, <code>TD /TEST</code>) : débogueur en mode texte (80 × 25, plein écran ou fenêtre OS/2, souris) dans l'esprit de Turbo Debugger : menus ≡, Fichier, Édition, Vue, Exécuter, Arrêts, Données, Options, Fenêtre, Aide, menus locaux, fenêtres CPU (code désassemblé, registres, drapeaux, mémoire, pile), Module, Espions, Points d'arrêt, Pile, Journal, Variables, Coprocesseur, Historique, Inspecteurs, assembleur intégré ; débogage réel par le noyau (<code>DosExecPgm</code> en mode traçage, <code>KrnTaskCtl</code> 60 à 72), symboles des DLL et de la carte .MAP d'OS2PC (alias : <code>Main</code>) ; aide intégrée ; configuration <code>TD.CFG</code>. Voir <a href="Programmes-Developer-Kit#zero-turbo-debugger-tdpas">Zero Turbo Debugger</a>.</td>
		</tr>
		<tr>
			<td><b>TM.PAS</b></td>
			<td>Zero TeleMate (dossier Outils réseau du bureau, commande <code>TM [/T] [/O] [/N] [/D] [/F] [/=NOM] [/COMn] [/LOG] [/ASCII128] [/E] [script]</code>, <code>TM /?</code>, <code>TM /TEST</code>, demande 214) : logiciel de communication par <b>modem</b> (UART COM1 à COM4, COM2 par défaut, commandes Hayes) et par <b>Telnet</b> (TCPIP32) en mode texte, dans l'esprit de TeleMate 4.21, parti de l'ébauche TM.PAS du dépôt Corail : répertoire de numérotation TM.FON avec rappel, terminal ANSI-BBS, VT102, VT52, AVATAR, transferts <b>ZMODEM</b> (reprise, téléchargement automatique), YMODEM, YMODEM-G, XMODEM, XMODEM-1K, Telink, Modem7, <b>Kermit</b>, ASCII et protocoles externes, éditeur, visionneuse, tampon arrière, macros, scripts .SCR (TMScript), options TM.CFG ; le transfert tourne dans un fil, et la fenêtre de commandes (Alt+R : DIR et toute commande de CMD.EXE) reste utilisable pendant ce temps. Exemples TM.FON et .SCR dans C:\TM (<b>IMAGE/TM/</b>). Voir <a href="Programmes-Outils-réseau#outils-réseau--zero-telemate-tmpas-nouveau">Zero TeleMate</a>.</td>
		</tr>
		<tr>
			<td><b>IMAGE/PASCAL/*.PAS</b></td>
			<td>Les 60 exemples de Pascal Developer installés dans C:\PASCAL (01BONJOU.PAS à 60ANDROI.PAS ; 56LINUX et 57LNXCRT, demande 238 : programmes pour Linux, cibles <code>-CLINUX32</code>/<code>-CLINUX64</code> ; 58MACOS, demande 242 : programme pour macOS, cible <code>-CMACOS64</code> ; 59MACARM, demande 253 : programme pour macOS sur processeur Apple, cible <code>-CMACOSARM64</code> ; 60ANDROI, demandes 259 et 264 : programme pour Android ARM64, cible <code>-CANDROID64</code>) : bases du langage, algorithmes (tris, recherche, crible, récursivité, listes, arbres), fichiers, unités Dos, Crt, Strings, Graph et SANE, appels à l'API d'OS/2 et programmes Presentation Manager ; chacun commence par un commentaire qui explique ce qu'il montre, et se compile par OS2PC. Menu Fichier → Exemples de PASDEV.</td>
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
			<td><b>APPS/WORKSHOP.PAS</b></td>
			<td>Atelier de ressources (dossier Developer Kit du bureau) : portage sur Presentation Manager de WORKSHOP.PAS du dépôt DEV-COOLS, éditeur de ressources Windows dans l'esprit de Resource Workshop (<code>WORKSHOP [fichier] [/TEST]</code>) : arbre du projet, éditeurs de dialogues (boîte à outils, essai avec de vrais contrôles de PM), de menus, de chaînes, d'accélérateurs, de VERSIONINFO, de données et d'images (bitmaps, icônes, curseurs, .ANI) ; scripts .RC et .H, .RES 16 et 32 bits, importation Macintosh et GEM (.RSC), exportation d'un script de ressources d'OS/2 ; exemples dans C:\WORKSHOP (<code>IMAGE/WORKSHOP</code>).</td>
		</tr>
		<tr>
			<td><b>GETSRC.PAS</b></td>
			<td>Télécharger le code source d'OS2-Zero (dossier Developer Kit du bureau) : copie le code source actuel d'OS/2-0 depuis GitHub dans C:\SOURCE\OS2-0\ (sans les données de Git), avec barre de progression ; Mettre à jour ne copie que les fichiers modifiés.</td>
		</tr>
		<tr>
			<td><b>APPS/OS2DBG.PAS</b></td>
			<td>OS2-Zero Debugger (dossier Developer Kit du bureau) : débogueur des programmes d'OS/2-0 dans l'esprit de Turbo Debugger, avec l'apparence de Presentation Manager : désassembleur x86 32 bits coloré, registres, mémoire, pile, points d'arrêt, pas à pas, exceptions. Options /ARRET:NOM et /RETOUR (utilisées par Pascal Developer).</td>
		</tr>
		<tr>
			<td><b>IMAGE/DDINSTAL/*.DDP</b></td>
			<td>Profils de pilote d'exemple de Configuration des unités (DDINSTAL.PAS, nouveau, demande 165), copiés avec les pilotes qu'ils installent dans <code>C:\DDINSTAL</code> : <code>SBLASTER.DDP</code> (carte son Sound Blaster 16 : SBAUDIO.DLL, <code>SET AUDIODRIVER=SBAUDIO</code> et <code>SET BLASTER=A220 I5 D1 H5 T6</code>) et <code>PCNET.DDP</code> (carte réseau AMD PCnet : PCNET.DLL, <code>SET NETDRIVER=PCNET</code>).</td>
		</tr>
		<tr>
			<td><b>IMAGE/CV/CVDEMO.PAS</b></td>
			<td>Programme d'exemple de Zero CodeView (procédures CARRE, REMPLIR, SOMME, racine carrée par le 8087), compilé par BUILD avec <code>OS2PC -GD</code> dans C:\CV (CVDEMO.EXE, sa carte CVDEMO.MAP et son source) ; le mode <code>CV /TEST</code> s'en sert.</td>
		</tr>
		<tr>
			<td><b>IMAGE/CV/CVEXC.PAS</b></td>
			<td>Second exemple de Zero CodeView (demande 148) : une division par zéro (IDIV EBX), compilée par BUILD avec <code>OS2PC -GD</code> dans C:\CV (CVEXC.EXE, CVEXC.MAP, source) ; on y essaie l'arrêt sur l'exception, la correction (<code>R EBX 4</code>) et la reprise de l'instruction ; <code>CV /TEST</code> s'en sert.</td>
		</tr>
		<tr>
			<td><b>APPS/WEBDEV.PAS</b></td>
			<td>Web Developer (dossier Developer Kit du bureau) : éditeur des pages Web dans le genre de HomeSite, avec l'apparence de Presentation Manager : arbre des dossiers et liste des fichiers à gauche, éditeur à coloration syntaxique selon l'extension (HTML, ASP, PSP, PHP, CSS, JavaScript) à droite, barre de balises, onglets des documents, Parcourir dans le Navigateur Web (par le Serveur Web s'il est en marche) et Exécuter la page (PSP, ASP, PHP).</td>
		</tr>
		<tr>
			<td><b>APPS/SQLDEV.PAS</b></td>
			<td>SQL Developer (dossier Developer Kit du bureau) : outil des bases de données dans l'esprit de SQL Server Management Studio, avec les menus et l'apparence d'OS/2 : Explorateur d'objets en arbre à gauche, éditeur SQL à coloration syntaxique en haut à droite, grille des résultats et messages en bas à droite ; PostgreSQL et MariaDB/MySQL par le réseau, bases SQL Server en fichiers .MDF par SQLCMD.EXE, tables en fichiers dBASE, CSV, Clarion, Btrieve et MyISAM par son moteur SQL local (cellules modifiables dans la grille) ; tunnel SSH intégré vers les serveurs MariaDB, MySQL et PostgreSQL joignables seulement par SSH (mot de passe ou clé privée OpenSSH ou .pem, Ed25519 ou RSA) ; menu contextuel de la grille : Supprimer l'enregistrement (DELETE d'une seule ligne sur le serveur, ou enregistrement dBASE marqué supprimé).</td>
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
			<td>Zero GW-BASIC (dossier Developer Kit du bureau) : interpréteur GW-BASIC porté du dépôt GWBASIC-0 sur Presentation Manager : écran texte de 80 ou 40 colonnes et graphiques SCREEN 1, 2, 7, 8 et 9 dans une image en mémoire, menus d'OS/2 (Fichier, Édition, Programme, Options, Aide), boîtes Ouvrir et Enregistrer, SOUND et PLAY par MDM.DLL, SHELL dans une session OS/2 ; programmes d'exemple dans C:\GWBASIC.<br><b>Nouveau</b> : lancé depuis une session OS/2 plein écran, il reste dans cette session (mode texte 80 × 25, graphiques en VGA, SHELL dans la même session) ; <code>/PM</code> force la fenêtre.</td>
		</tr>
		<tr>
			<td><b>APPS/QBASIC.PAS</b></td>
			<td>Zero QBasic (dossier Developer Kit du bureau, commande QBASIC) : environnement compatible avec QBasic sur Presentation Manager (ce n'est pas le QBasic original de Microsoft), bâti sur l'interpréteur de GWBASIC.PAS : éditeur plein écran bleu sans numéros de ligne (menus Fichier, Édition, Affichage, Recherche, Exécution, Débogage, Options, Aide, fenêtre Immédiate), SUB et FUNCTION récursives, SELECT CASE, DO/LOOP, IF en bloc, TYPE, CONST, SCREEN 12 et 13, coloration syntaxique dans l'éditeur ; <code>QBASIC [/B] [/EDITOR] [/G] [/H] [/MBF] [/NOHI] [[/RUN]fichier]</code> ; programmes d'exemple dans C:\QBASIC ; tapé dans une session OS/2 plein écran, il reste en mode texte dans cette session (<code>/PM</code> force la fenêtre).</td>
		</tr>
		<tr>
			<td><b>QP.PAS</b></td>
			<td>Zero QuickPascal (dossier Developer Kit du bureau, commande QP) : environnement de développement en mode texte à la façon de QuickPascal (ce n'est pas le QuickPascal original), plein écran ou fenêtre OS/2, souris : menus Fichier, Edition, Vue, Recherche, Compiler, Exécuter, Débogage, Options, Aide, fenêtres d'édition numérotées avec coloration, presse-papiers du système, compilation par <code>OS2PC --quickpascal</code> (curseur sur l'erreur), écran de sortie, débogueur (points d'arrêt, pas à pas, espions) par une copie instrumentée du programme, aide en ligne de 300 rubriques ; <code>QP [fichier.PAS] [/TEST] [/?]</code> ; programmes d'exemple dans C:\QP.</td>
		</tr>
		<tr>
			<td><b>APPS/P4DEV.PAS</b></td>
			<td>Pascal/4 Developer (dossier Developer Kit du bureau) : environnement de développement du langage Pascal/4 avec les menus et l'apparence d'OS/2 : éditeur à fenêtres multiples avec la coloration de Pascal et de Pascal/4, compilation par PASCAL4.EXE (fichier externe) suivie dans une boîte de progression, fenêtre Messages, exécution dans une fenêtre OS/2, modèles de programmes, concepteur d'écrans et de formulaires (SCREEN et FORM) et importation d'un programme ABAP/4 converti automatiquement en Pascal/4.</td>
		</tr>
		<tr>
			<td><b>CSC.PAS</b></td>
			<td>Zero C# (commande CSC, dossier Developer Kit) : compilateur compatible C# écrit en un seul fichier Pascal, compilé par OS2PC ; il produit lui-même, sans outil externe, des exécutables LX 32 bits pour OS/2 (cible par défaut, OS/2 Warp et OS2-Zero), PE 32 bits pour Windows et MZ 8086 pour MS-DOS ; bibliothèque intégrée (Console, Math, String, StringBuilder, List, Dictionary, LINQ, fichiers, DateTime...) ; fonctions et variables hors des classes (extension de Zero C#) ; ligne de commande complète (<code>CSC /?</code>) ; exemples dans C:\CSHARP. Depuis la demande 325 : <code>/target:library</code> (DLL), modules de bibliothèque chargés à la demande (System.Xml, Regex, Cryptography ; System.Data, Configuration ; System.Web, WebControls, HtmlControls, Security, Net.Mail, Drawing), lecture des pages ASP.NET <code>.aspx</code>, <code>.ascx</code>, <code>.master</code> (champs des contrôles, arbre des contrôles, Page_Load) : le site ASP.NET Web Forms boso se compile (0 erreur) ; SQL Server et SMTP lèvent NotSupportedException. Les sources C# sont déclarées avant les pages : l'ordre des fichiers n'a plus d'importance (boso échouait sur des CS0246 quand chaque page précédait son code, comme dans Vitrine Studio). Demande 326 : <code>/target:aspnet</code> fait d'un site ASP.NET un programme CGI (table des pages, <code>/approot</code>, <code>/codepage</code>, <code>/msgfile</code>), exécuté par ASPNET.EXE ; corrigé : champ statique d'une structure de son propre type (Unit.Empty), adresse des exceptions du code produit, <code>Convert.ToInt32</code> d'une énumération. Serveur Kestrel (phase 1) : un programme ASP.NET Core compilé pour OS/2 sert vraiment HTTP (<code>app.Run()</code>, sockets de TCPIP32, API minimales, contrôleurs, fichiers statiques ; vues Razor montrées sans être compilées) ; <code>[DllImport]</code> accepte <code>CallingConvention.StdCall</code>. Kestrel (phase 2) : les vues Razor (<code>.cshtml</code>) et les Razor Pages sont compilées en C# avec le programme (mises en page, vues partielles, <code>_ViewImports</code> hiérarchiques, tag helpers, HTML helpers, ViewData, ViewBag, TempData, <code>@model</code>, PageModel, <code>[BindProperty]</code>, <code>RedirectToPage</code>, zones) ; une erreur désigne le <code>.cshtml</code> et sa ligne. Kestrel (phase 3) : derrière le Serveur Web en mandataire inverse : <code>UseForwardedHeaders</code>, <code>ForwardedHeadersOptions</code>, <code>UsePathBase</code>, mode IIS (programme lancé par WEBSRV), liens et témoins sous le préfixe (<code>/crm/...</code>), <code>System.Net.IPAddress</code>. Kestrel (phase 4) : HTTPS par TLS32.DLL (certificat de développement créé au premier démarrage), EF Core dans un vrai fichier SQLite 3 (<code>app.db</code>, migrations appliquées), Data Protection, témoins d'authentification, <code>[Authorize]</code>, Identity (PBKDF2 au format d'Identity v3, utilisateurs dans <code>app.db</code>), <code>RandomNumberGenerator</code> cryptographique.</td>
		</tr>
		<tr>
			<td><b>APPS/CSDEV.PAS</b></td>
			<td>Zero C# Developer (dossier Developer Kit du bureau) : environnement de développement de Zero C# avec les menus et l'apparence d'OS/2 : éditeur à fenêtres multiples avec la coloration de C#, projets, modèles, choix de la cible (OS/2, Windows, DOS), compilation par CSC.EXE seulement, en arrière-plan, suivie dans une boîte de progression qui laisse la souris et le bureau libres, fenêtre Messages (double-clic : aller à l'erreur), exécution dans une fenêtre OS/2. Sources UTF-8 : un source UTF-8 est montré en page 850 et réenregistré sans perte (encodage dans la ligne d'état, Fichier → Encodage), comme dans C++ Developer.</td>
		</tr>
		<tr>
			<td><b>ASPNET.PAS</b></td>
			<td>Zero ASP.NET (ASPNET.EXE, composant Developer Kit, demande 326) : gestionnaire CGI des pages ASP.NET Web Forms (.aspx, .ashx) pour le Serveur Web ou l'invite : trouve la racine du site (Web.config), compile le site par <code>CSC /target:aspnet</code> dans <code>&lt;racine&gt;\obj\ZeroAspNet\SITE.EXE</code> seulement quand un source a changé (verrou de compilation), montre une erreur de compilation en page « Erreur de compilation » d'ASP.NET, puis lance SITE.EXE (sessions dans <code>obj\ZeroAspNet\Sessions</code>). Le site boso s'y exécute avec sa base .MDF.</td>
		</tr>
		<tr>
			<td><b>ACALC.PAS</b></td>
			<td>Cette commande (portée du dépôt corail, demande 365) calcule une expression arithmétique avec des nombres entiers ou réels : <code>ACALC [/T:D|B|O|X|A] expression</code> (fonctions mathématiques, bases 2, 8, 16, une expression par ligne sans paramètre). Voir <a href="Commandes#commande-acalc--calculatrice-arithmétique-demande-365">Commandes</a>.</td>
		</tr>
		<tr>
			<td><b>ADAC.PAS</b></td>
			<td>ADAC (commande ADAC, dossier Developer Kit) : compilateur Ada écrit en un seul fichier Pascal, compilé par OS2PC ; il produit lui-même des exécutables LX 32 bits pour OS/2 (par défaut), PE 32 bits pour Windows et MZ 8086 pour MS-DOS ; bibliothèque Ada de base intégrée ; appelé par Ada Developer (APPS/ADADEV.PAS) ; exemples dans IMAGE/ADA (C:\ADA). Demande 386 : compile gwbasic.adb de corail-RoyalBlue sans modification (ASCII, Interfaces.C.Strings, Ada.Directories, (Indefinite_)Ordered_Maps, fonctions C de l'unité Z_Libc reliées aux pragma Import (C, ...)).</td>
		</tr>
		<tr>
			<td><b>APPS/ADADEV.PAS</b></td>
			<td>Ada Developer (dossier Developer Kit du bureau) : EDI multifenêtre d'Ada (coloration Ada 2012, spécification/corps par F12, modèles, projets .ADP) aux menus d'OS/2, qui appelle ADAC.EXE sans bloquer le bureau ; explorateur de dossier (Fichier → Ouvrir un dossier..., Fermer le dossier, Dossiers récents) et Fichier → Télécharger un projet... (boîte Télécharger des projets : projet prédéfini corail-RoyalBlue dans C:\SOURCE\corail-RoyalBlue, téléchargé par GIT.EXE, liste dans ADADEV.INI ; demande 385).</td>
		</tr>
		<tr>
			<td><b>MODULA2C.PAS</b></td>
			<td>MODULA2C (commande MODULA2C, dossier Developer Kit) : compilateur Modula-2 (PIM3/PIM4, apports d'ISO) écrit en un seul fichier Pascal, compilé par OS2PC, d'après les compilateurs Modula-2 du dépôt DEV-COOLS ; il produit lui-même des exécutables LX 32 bits pour OS/2 (par défaut), PE 32 bits pour Windows et MZ 8086 pour MS-DOS ; bibliothèques PIM et ISO intégrées ; appelé par Modula-2 Developer (APPS/M2DEV.PAS) ; exemples dans IMAGE/MODULA2 (C:\MODULA2).</td>
		</tr>
		<tr>
			<td><b>APPS/M2DEV.PAS</b></td>
			<td>Modula-2 Developer (dossier Developer Kit du bureau) : EDI multifenêtre du Modula-2 (coloration sensible à la casse, commentaires imbriqués, retrait automatique, F12 de la définition à l'implémentation et création de celle-ci, projets .M2P, modèles, aide) ; compile par MODULA2C.EXE en arrière-plan (cibles OS/2, Windows, DOS), erreurs dans la fenêtre Messages, Ctrl+F9 exécute ; mode <code>/TEST</code> (57 essais sur COM1).</td>
		</tr>
		<tr>
			<td><b>OBERONC.PAS</b></td>
			<td>OBERONC (commande OBERONC, dossier Developer Kit) : compilateur Oberon (Oberon, Oberon-2, Oberon-07) écrit en un seul fichier Pascal, compilé par OS2PC, d'après les compilateurs Oberon du dépôt DEV-COOLS (OBERCW32, OBERON86, OBERON2C) ; il produit lui-même des exécutables LX (OS/2), PE (Windows) et MZ (DOS), avec les modules Oakwood et de DEV-COOLS intégrés. Exemples IMAGE/OBERON (C:\OBERON).</td>
		</tr>
		<tr>
			<td><b>APPS/OBERDEV.PAS</b></td>
			<td>Oberon Developer (dossier Developer Kit du bureau) : EDI multifenêtre de l'Oberon (coloration sensible à la casse, commentaires imbriqués, retrait automatique, F12 vers le module importé, liste des procédures, exemples, modèles, projets .OBP) aux menus d'OS/2, qui appelle OBERONC.EXE sans bloquer le bureau ; explorateur de dossier (Fichier → Ouvrir un dossier..., Fermer le dossier, Dossiers récents) et Fichier → Télécharger un projet... (boîte Télécharger des projets : projet prédéfini corail-DarkOliveGreen dans C:\SOURCE\corail-DarkOliveGreen, téléchargé par GIT.EXE, liste dans OBERDEV.INI ; demande 383).</td>
		</tr>
		<tr>
			<td><b>F77C.PAS</b></td>
			<td>F77C (commande F77C, dossier Developer Kit) : compilateur Fortran 77 écrit en un seul fichier Pascal, compilé par OS2PC, d'après F77C86 et F77CW32 du dépôt DEV-COOLS (arrière de MODULA2C, bibliothèque F77RT intégrée) ; il produit lui-même des exécutables LX (OS/2), PE (Windows) et MZ (DOS). Exemples IMAGE/F77 (C:\F77).</td>
		</tr>
		<tr>
			<td><b>APPS/F77DEV.PAS</b></td>
			<td>Fortran 77 Developer (dossier Developer Kit du bureau) : EDI multifenêtre du Fortran 77 (colonnes du format fixe, coloration, retrait automatique, renumérotation des étiquettes, unités de programme, F12, exemples, modèles, projets .F7P) aux menus d'OS/2, qui appelle F77C.EXE sans bloquer le bureau.</td>
		</tr>
		<tr>
			<td><b>COBOLC.PAS</b></td>
			<td>COBOLC (commande COBOLC, dossier Developer Kit) : compilateur COBOL (COBOL-85 et COBOL 2002 en bonne partie) écrit en un seul fichier Pascal, compilé par OS2PC, d'après les compilateurs COBOL du dépôt DEV-COOLS : le COBOL est traduit en un module intermédiaire compilé par l'arrière de MODULA2C avec la bibliothèque COBLIB intégrée ; exécutables LX (OS/2), PE (Windows) et MZ (DOS). Exemples IMAGE/COBOL (C:\COBOL).</td>
		</tr>
		<tr>
			<td><b>APPS/COBOLDEV.PAS</b></td>
			<td>Cobol Developer (dossier Developer Kit du bureau) : EDI multifenêtre du COBOL (règle des colonnes, format fixe ou libre, coloration, retrait automatique, plan du programme, paragraphes, F12, livres de copie, numérotation, exemples, modèles, projets .CBP) aux menus d'OS/2, qui appelle COBOLC.EXE sans bloquer le bureau.</td>
		</tr>
		<tr>
			<td><b>CPPC.PAS</b></td>
			<td>CPPC (commande CPPC, dossier Developer Kit) : compilateur C++ (C++98/03 et une bonne partie de C++11, aussi le C) écrit en un seul fichier Pascal, compilé par OS2PC, d'après les compilateurs C et C++ du dépôt DEV-COOLS, avec les bibliothèques C et C++ intégrées ; exécutables LX (OS/2), PE (Windows) et MZ (DOS). Exemples IMAGE/CPP (C:\CPP). Nouveau (demande 228) : option <code>--turbocpp</code> (extensions de Turbo C++ 3.0, utilisée par Zero Turbo C++ : mots réservés, en-têtes conio.h, dos.h, bios.h..., et pour la cible DOS pseudo-registres, <code>geninterrupt</code>, assembleur en ligne et fonctions <code>interrupt</code>). Nouveau (demande 229) : DLL Windows (<code>/T:WINDLL</code> ou <code>/DLL</code> : exportations triées, ordinaux, fichier .DEF, relocalisations, DllMain ; client par NOM.DLL, <code>#pragma comment(lib)</code> ou <code>__declspec(dllimport)</code> ; en-tête <code>windows.h</code>). Nouveau (demande 237) : exécutables Linux ELF liés statiquement, <code>/T:LINUX32</code> (i386, INT 80h) et <code>/T:LINUX64</code> (x86-64, SYSCALL ; code 80386 traduit en x86-64, <code>long</code> de 64 bits, pointeurs de 32 bits), qui tournent sur un vrai Linux et sous OS2-Zero par ELFRUN. Nouveau (demande 241) : exécutables macOS Mach-O 64 bits en mode console, <code>/T:MACOS64</code> (MH_EXECUTE x86-64, même code et même modèle que <code>/T:LINUX64</code>, appels système BSD de macOS faits par la bibliothèque, dyld et libSystem seulement nommés ; tas dans le programme, <code>/HEAP:</code>), exécutés sous OS2-Zero par MACHORUN. Nouveau (demande 254) : <code>/T:MACOSARM64</code>, exécutables Mach-O arm64 pour les Mac à processeur Apple, signés ad hoc (code 80386 traduit en AArch64 par le compilateur, même bibliothèque que <code>/T:MACOS64</code>, fonctions mathématiques en C++), exécutés sous OS2-Zero par MACHORUN. Nouveau (demande 263) : <code>/T:ANDROID64</code>, exécutables Android ARM64 (ELF 64 bits aarch64, PIE statique, Android 5.0 et plus ; code AArch64 de <code>/T:MACOSARM64</code>, appels système de Linux aarch64), exécutés sous OS2-Zero par MACHORUN. Corrigé (demande 375) : un source <code>.c</code> est compilé en C (<code>/TC</code>, <code>/TP</code> ; <code>void*</code> vers tout pointeur, mots de C++ libres, <code>__STDC_VERSION__</code> 199901L) ; en-têtes POSIX et Windows ajoutés avec leur mise en œuvre pour OS/2, Windows, DOS et Linux (<code>unistd.h</code>, <code>dirent.h</code>, <code>sys/stat.h</code>, <code>sys/time.h</code>, <code>termios.h</code>, <code>sys/ioctl.h</code>, <code>sys/select.h</code>, <code>sys/statvfs.h</code>, <code>fcntl.h</code>, <code>poll.h</code>, <code>io.h</code>, <code>direct.h</code>, <code>conio.h</code> de Visual C++, <code>windows.h</code> complété) ; sortie d'un source UTF-8 traduite en page 850 sur la console : <code>gwbasic.c</code> (corail-Purple) se compile et tourne dans OS2-Zero.</td>
		</tr>
		<tr>
			<td><b>APPS/CPPDEV.PAS</b></td>
			<td>C++ Developer (dossier Developer Kit du bureau) : EDI multifenêtre du C++ (coloration, retrait automatique, classes et fonctions, aller à la déclaration, en-têtes, .CPP créé depuis l'en-tête, préprocesseur, projets .CPJ, modèles, exemples) aux menus d'OS/2, qui appelle CPPC.EXE sans bloquer le bureau. Cibles : OS/2, Windows, DOS, DLL Windows, Linux 32 et 64 bits (demande 237) et, nouveau (demande 241), macOS 64 bits (Mach-O, lancé par MACHORUN). Demande 254 : et macOS 64 bits ARM (Mach-O arm64, <code>Cible=MACOSARM64</code>). Demande 262 : et Android ARM64 (ELF aarch64, <code>Cible=ANDROID64</code>). Demande 371 : explorateur de dossier et Fichier → Télécharger un projet... (dépôts Git par GIT.EXE, projet prédéfini corail-Purple dans C:\SOURCE\corail-Purple). Demande 381 : sources UTF-8 montrés en page 850 dans l'éditeur et réenregistrés sans perte (encodage dans la ligne d'état, Fichier → Encodage).</td>
		</tr>
		<tr>
			<td><b>RUSTC.PAS</b></td>
			<td>RUSTC (commande RUSTC, dossier Developer Kit) : compilateur Rust (édition 2021) écrit en un seul fichier Pascal, compilé par OS2PC, d'après les essais Rust du dépôt DEV-COOLS : vérificateur d'emprunts, traits et génériques, bibliothèque std de base intégrée ; exécutables LX (OS/2), PE (Windows) et MZ (DOS). Exemples IMAGE/RUST (C:\RUST). Compile gwbasic.rs, l'interprète GW-BASIC de corail-Brown (demande 379).</td>
		</tr>
		<tr>
			<td><b>APPS/RUSTDEV.PAS</b></td>
			<td>Rust Developer (dossier Developer Kit du bureau) : EDI multifenêtre du Rust (coloration, retrait automatique, structure du fichier, aller à la définition, modules, projets Cargo.toml et .RSP, modèles, exemples) aux menus d'OS/2, qui appelle RUSTC.EXE sans bloquer le bureau ; explorateur de dossier (Fichier → Ouvrir un dossier..., Fermer le dossier, Dossiers récents) et Fichier → Télécharger un projet... (boîte Télécharger des projets : projet prédéfini corail-Brown dans C:\SOURCE\corail-Brown, téléchargé par GIT.EXE, liste dans RUSTDEV.INI ; demande 378). Sources UTF-8 : un source UTF-8 est montré en page 850 et réenregistré sans perte (encodage dans la ligne d'état, Fichier → Encodage), comme dans C++ Developer.</td>
		</tr>
		<tr>
			<td><b>TSC.PAS</b></td>
			<td>TSC (commande TSC, dossier Developer Kit) : compilateur TypeScript « Zero TypeScript » écrit en un seul fichier Pascal, compilé par OS2PC, compatible avec tsc 5.9 (options --target, --outDir, --noEmit, --noCheck, --watch, --init, --declaration, --sourceMap, --version, -p, tsconfig.json) : analyse, liaison et vérification des types (TS2322, TS2345...), JavaScript ES3 à ESNext (CommonJS ou modules ES), .d.ts et .js.map ; avec --platform os2|win|dos, traduction en code natif (exécutables LX, PE ou MZ, par l'arrière du compilateur Modula-2 de COBOLC/MODULA2C et une bibliothèque d'exécution JavaScript intégrée). Exemples IMAGE/TS (C:\TS). Sa bibliothèque déclare BigInt.asIntN/asUintN, les tableaux typés, ArrayBuffer, SharedArrayBuffer, DataView et Atomics : gwbasic.ts de corail-TypeBlue se compile sans erreur (demande 384).</td>
		</tr>
		<tr>
			<td><b>APPS/TSDEV.PAS</b></td>
			<td>TypeScript Developer (dossier Developer Kit du bureau) : EDI multifenêtre du TypeScript (coloration TypeScript, JavaScript, JSON et Markdown, retrait automatique, modèles, projets tsconfig.json et package.json) aux menus d'OS/2, qui appelle TSC.EXE (cible JavaScript ES5 à ESNext, OS/2, Windows ou DOS ; options --declaration, --sourceMap, --strict, --noEmit, --noCheck, --outDir), NODE.EXE et NPM.EXE dans un pseudo-terminal sans bloquer le bureau ; messages de tsc cliquables, compiler et exécuter (Ctrl+F9), tsc --init, tsc --watch ; Fichier → Ouvrir un dossier..., Fermer le dossier et Télécharger un projet... (boîte Télécharger des projets : projet prédéfini corail-TypeBlue dans C:\SOURCE\corail-TypeBlue, téléchargé par GIT.EXE, liste dans OS2.INI ; demande 382).</td>
		</tr>
		<tr>
			<td><b>PL1C.PAS</b></td>
			<td>PL1C (commande PL1C, dossier Developer Kit ; demande 270) : compilateur PL/I (PL/1) écrit en un seul fichier Pascal, compilé par OS2PC, d'après les compilateurs PL/I du dépôt DEV-COOLS (PLI86, PL1CW32) : DECLARE, structures, PICTURE, PUT/GET LIST, EDIT et DATA, fichiers STREAM et RECORD, ON-units, BASED, %INCLUDE, plus de 90 fonctions prédéfinies, bibliothèque PL1LIB intégrée ; exécutables LX (OS/2), PE (Windows) et MZ (DOS). Exemples IMAGE/PL1 (C:\PL1).</td>
		</tr>
		<tr>
			<td><b>APPS/PL1DEV.PAS</b></td>
			<td>PL/1 Developer (dossier Developer Kit du bureau ; demande 271) : EDI multifenêtre du PL/I (coloration, retrait automatique, procédures du fichier, aller à la définition, fichiers %INCLUDE, projets .PLP, modèles, exemples) aux menus d'OS/2, qui appelle PL1C.EXE sans bloquer le bureau.</td>
		</tr>
		<tr>
			<td><b>IMAGE/PL1/</b></td>
			<td>Exemples PL/I de PL1C et de PL/1 Developer (13 sources .PLI et CONST.INC), copiés dans C:\PL1.</td>
		</tr>
		<tr>
			<td><b>JOVIALC.PAS</b></td>
			<td>JOVIALC (commande JOVIALC, dossier Developer Kit ; demande 386) : compilateur Jovial 73 (MIL-STD-1589C) écrit en un seul fichier Pascal, compilé par OS2PC, d'après les compilateurs Jovial du dépôt DEV-COOLS (JOVIAL86.PAS, JOVCW32.PAS) : ITEM (S, U, F, A, B, C, P, STATUS), TABLE, TYPE, CONSTANT, DEFINE, BLOCK, PROC, IF, CASE, WHILE, FOR, GOTO, COMPOOL, OUTPUT et INPUT, dialecte MODULE de DEV-COOLS, bibliothèque JOVLIB intégrée ; exécutables LX (OS/2), PE (Windows) et MZ (DOS). Exemples IMAGE/JOVIAL (C:\JOVIAL).</td>
		</tr>
		<tr>
			<td><b>IMAGE/JOVIAL/</b></td>
			<td>Exemples Jovial 73 de JOVIALC et de Jovial Developer (14 sources .JOV et le COMPOOL NAVCONST.CPL), copiés dans C:\JOVIAL.</td>
		</tr>
		<tr>
			<td><b>APPS/JOVDEV.PAS</b></td>
			<td>Jovial Developer (dossier Developer Kit du bureau ; demande 404) : EDI multifenêtre (MDI) du Jovial 73 aux menus d'OS/2 (coloration : mots réservés, lettres de type, commentaires " " et % %, DEFINE, !COMPOOL ; retrait automatique ; procédures du fichier, aller à la définition, ouverture des COMPOOL ; projets .JVP, modèles, exemples, aide du langage ; sources UTF-8), qui appelle JOVIALC.EXE sans bloquer le bureau et exécute le programme produit.</td>
		</tr>
		<tr>
			<td><b>RUBYC.PAS</b></td>
			<td>RUBYC (commande RUBYC, dossier Developer Kit, demandes 266 et 266B) : compilateur Ruby en code natif écrit en un seul fichier Pascal, compilé par OS2PC : classes, modules, blocs et fermetures, exceptions, entiers illimités, String, Array, Hash, Regexp, Struct, Set, avec sa bibliothèque intégrée ; exécutables LX (OS/2), PE (Windows) et MZ (DOS). Exemples IMAGE/RUBY (C:\RUBY).</td>
		</tr>
		<tr>
			<td><b>APPS/RUBYDEV.PAS</b></td>
			<td>Ruby Developer (dossier Developer Kit du bureau, demande 267) : EDI multifenêtre (MDI) du Ruby aux menus d'OS/2 (coloration, retrait automatique, structure du fichier, aller à la définition, require_relative, projets .RBP, choix de la cible OS/2, Windows ou DOS, modèles, exemples), qui appelle RUBYC.EXE sans bloquer le bureau ; explorateur de dossier et Fichier → Télécharger un projet... (dépôts Git par GIT.EXE, projet prédéfini corail-Red dans C:\SOURCE\corail-Red, demande 370).</td>
		</tr>
		<tr>
			<td><b>JAVAC.PAS</b></td>
			<td>JAVAC (commande JAVAC, dossier Developer Kit ; demande 406) : compilateur Java (langage de Java 21) écrit en un seul fichier Pascal, compilé par OS2PC, portage de JAVAC.PAS, JAVACW32.PAS et JAVAC86.PAS du dépôt DEV-COOLS ; par défaut, il écrit des fichiers <code>.class</code> comme le javac du JDK ; avec <code>/T:OS2</code>, <code>/T:WIN</code> ou <code>/T:DOS</code>, il traduit le bytecode en code 80386 et écrit lui-même un exécutable LX (DOSCALLS par ordinal), PE (KERNEL32) ou MZ, avec une petite bibliothèque Java intégrée (java.lang, java.util, java.util.function, console) ; exemples <code>.JAV</code> dans <code>C:\JAVA</code>. Voir <a href="Programmes-Developer-Kit#javac-compilateur-java-javacpas-nouveau-demande-406">JAVAC</a>.</td>
		</tr>
		<tr>
			<td><b>SASS.PAS</b></td>
			<td>Commande SASS (nouveau, demande 272) : compilateur de feuilles de style SCSS vers CSS porté de SASS.PAS du dépôt DEV-COOLS, compilé par OS2PC (aussi par Free Pascal pour les essais sous Linux) : variables, imbrication et <code>&amp;</code>, mixins et <code>@content</code>, fonctions, <code>@extend</code> et substituts <code>%</code>, <code>@if</code>, <code>@for</code>, <code>@each</code>, <code>@while</code>, <code>@import</code>, <code>@media</code> remontés, fonctions de couleur ; sortie lisible ou compacte (<code>/C</code>). Voir <a href="Commandes#commande-sass--compilateur-scss-vers-css-sasspas">SASS</a>.</td>
		</tr>
		<tr>
			<td><b>IMAGE/SASS/</b></td>
			<td>Exemples de SASS (VARIABLE.SCS, MIXINS.SCS, BOUCLES.SCS, COULEURS.SCS, THEME.SCS et le partiel _BASE.SCS), copiés dans C:\SASS.</td>
		</tr>
		<tr>
			<td><b>APPS/DEVENV.PAS</b></td>
			<td>Vitrine Studio (dossier Developer Kit du bureau) : environnement de développement dans l'esprit de Visual Studio 2022, aux menus d'OS/2 : vraies solutions .SLN et projets .CSPROJ / .VCXPROJ, Explorateur de solutions, éditeur à onglets, Liste d'erreurs, génération par Zero C# (CSC.EXE) et CPPC.EXE sans bloquer le bureau, Git par GIT.EXE. Solution d'exemple IMAGE/VITRINE (C:\VITRINE). Télécharger un projet (demande 319) : bouton de la fenêtre de démarrage et Fichier → Télécharger un projet..., liste de dépôts Git à cloner (boso et CRM-DarkSlateBlue prédéfinis, dans \SOURCE ; Ajouter, Modifier, Supprimer), enregistrée dans DEVENV.INI. Coloration des pages Web (demande 322) : HTML, ASP.NET (<code>&lt;% %&gt;</code> et directives, code en C#), ASP classique (VBScript), Razor, CSS et JavaScript, avec <code>&lt;script&gt;</code>, <code>&lt;style&gt;</code>, <code>style=</code> et <code>on...=</code> ; langage du document dans la barre d'état. Coloration PHP (demande 324) : <code>.php</code>, <code>.phtml</code>, <code>.inc</code> qui commence par <code>&lt;?php</code> ; HTML hors de <code>&lt;?php ?&gt;</code>, variables, chaînes avec <code>$var</code>, heredoc et nowdoc. Dossier sans solution (demande 323) : Démarrer ou Générer propose de créer <code>NOM.sln</code> et un projet (<code>.csproj</code> SDK, Library ou Exe, pages ASP.NET en Content ; ou <code>.vcxproj</code>) d'après les sources du dossier, puis génère. Sites ASP.NET (demande 325) : un projet Library devient une vraie DLL par Zero C# (<code>/target:library</code>, <code>bin\Debug\NOM.dll</code>), les pages <code>.aspx</code>/<code>.ascx</code>/<code>.master</code> sont passées à Zero C#, et un second site du dossier (son propre <code>Web.config</code>, comme <code>TesteDLL</code> de boso) est écarté du projet créé ; boso se génère sans erreur. Demande 326 : Démarrer d'un site ASP.NET génère, lance <code>WEBSRV /EXPRESS</code> puis ouvre le Navigateur Web sur la page de démarrage. Kestrel : Démarrer d'un projet ASP.NET Core (SDK Web) lance le programme dans le répertoire du projet, puis ouvre le Navigateur Web sur l'<code>applicationUrl</code> de <code>launchSettings.json</code> (<code>launchBrowser</code>).</td>
		</tr>
		<tr>
			<td><b>APPS/CODE.PAS</b></td>
			<td>Vitrine Studio Code (dossier Developer Kit du bureau) : éditeur de code dans l'esprit de Visual Studio Code, aux menus d'OS/2 : Explorateur, Rechercher, Contrôle de code source (GIT.EXE), Exécuter (tasks.json, launch.json, compilateurs d'OS2-Zero), terminal intégré, palette des commandes ; même ligne de commande que <code>code</code> (<code>CODE .</code>) ; menu Chat : panneau de clavardage à trois onglets (ZeroCode, OpenAI, Anthropic) qui lance ZEROCODE.EXE en arrière-plan. Projet d'exemple IMAGE/VSCODE (C:\VSCODE). Pages .aspx, .ascx, .master, .asp, .cshtml et .razor colorées en HTML (demande 322).</td>
		</tr>
		<tr>
			<td><b>APPS/LOGO.PAS</b></td>
			<td>Logo (dossier Developer Kit du bureau) : langage Logo et tortue graphique, porté de LOGO.PAS du dépôt DEV-COOLS, aux menus d'OS/2 : éditeur coloré, zone de dessin, ligne de commande, procédures, récursivité, primitives en français et en anglais ; fichiers .LGO ; exemples IMAGE/LOGO (C:\LOGO). Voir <a href="Programmes-Developer-Kit#logo-appslogopas">Logo</a>.</td>
		</tr>
		<tr>
			<td><b>APPS/ZEROCODE.PAS</b></td>
			<td>ZeroCode (dossier Developer Kit du bureau) : agent de programmation dans l'esprit d'OpenCode, aux menus d'OS/2 : conversations enregistrées (sessions), outils du modèle (lire, lister, chercher, modifier et écrire des fichiers, commandes de CMD.EXE, compilation par OS2PC et les autres compilateurs) avec autorisation ; fournisseurs Anthropic, OpenAI, Google Gemini, serveur compatible OpenAI (Ollama, llama.cpp...) ou modèle GGUF local (Qwen, DeepSeek, Llama, téléchargés de Hugging Face) ; ligne de commande (<code>/P</code>, <code>/JSON</code>) et protocole JSON (<code>/STDIO</code>, tube nommé <code>/SERVEUR</code>) pour l'intégrer à un autre programme ; <code>/LISTE /JSON</code>, <code>/MODELES /JSON</code> et <code>/REJOUER</code> pour le menu Chat de Vitrine Studio Code. Exemples IMAGE/ZEROCODE (C:\ZEROCODE). Voir <a href="Programmes-Developer-Kit#zerocode-appszerocodepas">ZeroCode</a>.</td>
		</tr>
		<tr>
			<td><b>APPS/ZCONDA.PAS</b></td>
			<td>ZeroConda (demande 170, dossier Developer Kit du bureau) : interface de gestion des environnements et des paquets Python dans l'esprit d'Anaconda Navigator, aux menus d'OS/2 : pages Accueil (applications à lancer dans l'environnement choisi : invite CMD.EXE et Python 3 avec l'environnement activé, Vitrine Studio Code, Vitrine Studio, ZeroCode, Bloc-notes), Environnements (Créer, Cloner, Importer, Exporter, Supprimer ; paquets avec filtre Installés, Non installés, Mises à jour, Tous, recherche, marques d'installation, de mise à jour et de suppression, Appliquer) et Canaux (.condarc, index) ; travaille en lançant CONDA.EXE avec <code>--json</code>, sans bloquer le bureau. Voir <a href="Programmes-Developer-Kit#zeroconda-appszcondapas">ZeroConda</a>.</td>
		</tr>
		<tr>
			<td><b>NODE.PAS</b></td>
			<td>Zero Node.js (commande NODE, dossier Developer Kit) : clone de la commande node, écrit en un seul fichier Pascal (environ 40 600 lignes) : moteur JavaScript ES2023 (lexeur, analyseur, bytecode, machine virtuelle à pile, ramasse-miettes) et environnement de Node.js v22 (boucle d'événements, CommonJS et modules ES, node_modules, modules de Node écrits en JavaScript et rangés en constantes dans le source, REPL, node:test) ; se compile aussi avec Free Pascal pour la comparaison avec le vrai Node sous Linux.</td>
		</tr>
		<tr>
			<td><b>NPM.PAS</b></td>
			<td>NPM de Zero Node.js (commande NPM, dossier Developer Kit) : gestionnaire de paquets compatible avec npm 10, écrit en un seul fichier Pascal (environ 18 600 lignes) : registre registry.npmjs.org en HTTPS, package.json, package-lock.json version 3, node_modules, semver, arbre de dépendances à la façon d'arborist, archives .tgz, cache dans C:\NPM\CACHE ; se compile aussi avec Free Pascal pour la comparaison avec le vrai npm sous Linux. Demande 366 : banc d'essai <code>NPM /BENCH</code>, registres d'OS2PC (directive <code>{$OPTIMIZATION REGVAR,PEEPHOLE}</code>, <code>Register</code>), SHA-512 sur 32 bits, deflate et console plus rapides.</td>
		</tr>
		<tr>
			<td><b>NPX.PAS</b></td>
			<td>NPX de Zero Node.js (commande NPX) : exécuteur de paquets compatible avec npx ; traduit ses arguments vers <code>npm exec</code> et lance NPM.EXE, comme le vrai npx depuis npm 7.</td>
		</tr>
		<tr>
			<td><b>APPS/NODEDEV.PAS</b></td>
			<td>Zero Node.js Developer (dossier Developer Kit du bureau) : environnement de développement de Zero Node.js avec les menus et l'apparence d'OS/2 : éditeur à fenêtres multiples avec la coloration de JavaScript, TypeScript, JSON et Markdown, projets (package.json dans un carnet), scripts et dépendances npm, exécution de NODE.EXE, NPM.EXE et NPX.EXE dans un pseudo-terminal du noyau (sans geler le bureau), fenêtre Sortie avec couleurs ANSI et liens vers les lignes des piles d'erreur ; exemples dans C:\NODEJS.</td>
		</tr>
		<tr>
			<td><b>APPS/PERLDEV.PAS</b></td>
			<td>Perl Developer (dossier Developer Kit du bureau, demande 220) : environnement de développement Perl avec les menus et l'apparence d'OS/2 : éditeur à fenêtres multiples (MDI) avec la coloration du Perl (variables, chaînes interpolées, here-docs, POD, expressions régulières), exécution de PERL.EXE (perl -c, perl -w, perl -e, arguments, fichier d'entrée standard) dans un pseudo-terminal du noyau, fenêtre Sortie avec zone d'entrée (STDIN), liens « at fichier.pl line N » et code de sortie, CPAN.EXE dans une fenêtre OS/2, aide F1 sur les fonctions Perl ; exemples dans C:\PERL.</td>
		</tr>
		<tr>
			<td><b>PERL.PAS</b></td>
			<td>Zero Perl (commande PERL, dossier Developer Kit, demande 219) : interpréteur Perl 5 écrit en un seul fichier Pascal (environ 25 000 lignes) : analyseur vers un arbre, évaluation en contexte scalaire, liste ou vide, ramasse-miettes, moteur d'expressions régulières, sprintf, pack, sort, local, eval, références, objets et overload, une soixantaine de modules de base intégrés (strict, warnings, Data::Dumper, List::Util, POSIX, File::Spec, Getopt::Long, Test::More, JSON::PP...) ; modules en Perl pur dans C:\PERL\LIB et C:\PERL\SITE\LIB. Se compile aussi avec Free Pascal pour des essais sous Linux.</td>
		</tr>
		<tr>
			<td><b>CPAN.PAS</b></td>
			<td>Zero CPAN (commande CPAN, demande 219) : clone de cpan(1) et du shell de CPAN.pm en un seul fichier Pascal (environ 7 500 lignes) : index 02packages lu en continu (inflate en Pascal), HTTP et HTTPS par TCPIP32.DLL et TLS32.DLL, tar et gzip en Pascal, META.json, META.yml et Makefile.PL lus sans les exécuter, prérequis, tests par PERL.EXE, installation dans C:\PERL\SITE\LIB avec .packlist et perllocal.pod, refus des modules XS, dépôt intégré zero: (six petites distributions écrites pour OS2-Zero). Se compile aussi avec Free Pascal.</td>
		</tr>
		<tr>
			<td><b>IMAGE/PERL/*.PL</b></td>
			<td>Exemples de Zero Perl et de Perl Developer installés dans C:\PERL (BONJOUR, ENTREE, REGEX, HACHAGES, OBJETS, FICHIERS, TRI, JSON, CPANDEMO, ERREUR).</td>
		</tr>
		<tr>
			<td><b>APPS/PHPDEV.PAS</b></td>
			<td>PHP Developer (dossier Developer Kit du bureau, demande 251) : environnement de développement PHP avec les menus et l'apparence d'OS/2 : éditeur à fenêtres multiples (MDI) avec la coloration du PHP (mots réservés, fonctions du Serveur Web, variables, chaînes interpolées, heredoc et nowdoc, <code>&lt;?php ?&gt;</code>), du HTML autour (balises, attributs, entités, <code>&lt;script&gt;</code>, <code>&lt;style&gt;</code>) et des gabarits Smarty (.tpl) et Twig (.twig) ; exécution des scripts par le PHP du Serveur Web (<code>WEBSRV /PSP fichier [requête]</code>) dans un pseudo-terminal du noyau, résultat HTML dans une fenêtre (<code>WEBSRV /PSPOUT</code>), requête <code>$_GET</code>, évaluation d'une ligne, liens vers la ligne des erreurs ; exemples dans C:\PHP ; Fichier → Télécharger un projet (boîte Télécharger des projets : dépôts Git clonés par GIT.EXE, Corail-DarkSlateBlue prédéfini dans C:\SOURCE, demande 333).</td>
		</tr>
		<tr>
			<td><b>IMAGE/PHP/*</b></td>
			<td>Exemples de PHP Developer installés dans C:\PHP : scripts PHP (BONJOUR, PAGE, FORMUL, TABLEAUX, CHAINES, FONCTION, ERREUR, CLASSES : classes, demande 355), un gabarit Smarty (ARTICLES.TPL) et un gabarit Twig (ARTICLES.TWI, forme 8.3 de .twig sur le CD-ROM).</td>
		</tr>
		<tr>
			<td><b>APPS/PYDEV.PAS</b></td>
			<td>Python Developer (dossier Developer Kit du bureau, demande 226) : environnement de développement Python avec les menus et l'apparence d'OS/2 : fenêtres multiples (MDI : sources, Sortie, Console Python, Explorateur), coloration de Python (f-strings, chaînes triples, décorateurs), retrait automatique, exécution de PYTHON3.EXE (F5, arguments, <code>-m</code>, <code>py_compile</code>) dans un pseudo-terminal du noyau, zone Entrée pour <code>input()</code>, tracebacks cliquables, console <code>python -i</code>, aide F1 sur les mots, ZeroConda dans Outils ; exemples dans C:\PYTHON.</td>
		</tr>
		<tr>
			<td><b>IMAGE/PYTHON/*.PY</b></td>
			<td>Exemples de Python Developer installés dans C:\PYTHON (BONJOUR, FIBO, CLASSES, ERREUR, QUESTION, FICHIERS, MOTS, PREMIERS, TRI, TESTS, PAS).</td>
		</tr>
		<tr>
			<td><b>IMAGE/NODEJS/*.JS</b></td>
			<td>Exemples de Zero Node.js installés dans C:\NODEJS (BONJOUR, ASYNC, CLASSES, ERREUR, EVENEMNT, LIREFICH, MATH, QUESTION, SERVEUR, TESTS).</td>
		</tr>
		<tr>
			<td><b>IMAGE/TS/*</b></td>
			<td>Exemples de TSC et de TypeScript Developer installés dans C:\TS : BONJOUR, CLASSES, GENERIQ, ENUMS, INTERFAC, EXCEPT, CALCUL (avec le module OUTILS), ERREURS (erreurs de types volontaires) et TSCONFIG.JSON (projet des sept programmes).</td>
		</tr>
		<tr>
			<td><b>IMAGE/JAVADEMO/*</b></td>
			<td>Exemples de la machine virtuelle Java installés dans C:\JAVADEMO : DEMOS.JAR (classes compilées par JAVAC.PAS, Main-Class Bonjour) et les sources BONJOUR, CALCUL, COLLEC, EXCEPT, FILS et FENETRE (application Swing) en .JAV (noms 8.3 du CD).</td>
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
			<td>SQLCMD : clone de SQL Server en ligne de commande (copie de SQLCMD.PAS de DEV-COOLS) qui lit et écrit directement les fichiers .MDF ; programme séparé, lancé par SQL Developer pour les bases .MDF. Demande 326 : moteur du SqlClient de Zero C# (<code>--client</code>, <code>--lastid=n</code>), IDENTITY, SCOPE_IDENTITY, DEFAULT, variables typées, <code>-f i:1252</code>, <code>--alias=serveur/base=fichier.mdf</code> (SQLALIAS.INI). Voir <a href="Commandes#commande-sqlcmd--clone-de-sql-server-pour-les-fichiers-mdf-sqlcmdpas">Commandes</a>.</td>
		</tr>
		<tr>
			<td><b>IMAGE/SQLDATA/*.*</b></td>
			<td>Exemples SQL (demande 326), copiés dans C:\SQLDATA : <code>BOSODB.CMD</code> crée la base de démonstration du site ASP.NET boso (<code>&lt;dépôt boso&gt;\Sources\App_Data\boso.mdf</code> par SQLCMD, <code>Script\boso.sql</code> de boso puis <code>BOSODEMO.SQL</code>) et écrit l'alias <code>mssql.gladir.com/boso</code> dans SQLALIAS.INI ; <code>BOSODEMO.SQL</code> : client 001, utilisateur demo, compteur ObjectId. Voir <a href="Programmes-Developer-Kit#nouveau-demande-326--sqlclient-sur-les-bases-mdf-sqlcmd">SqlClient</a>.</td>
		</tr>
		<tr>
			<td><b>ST.PAS</b></td>
			<td>Commande ST (objet Zero Scream Tracker du dossier Multimédia, nouveau) : lecteur et éditeur de modules de musique .STM (Scream Tracker 2) et .MOD (M.K., FLT4/FLT8, 2CHN à 8CHN, 15 instruments) en mode texte, à la façon de Scream Tracker 2.2 ; plein écran ou fenêtre OS/2 ; éditeur de patterns, ordres, samples (.WAV, .SMP, brut), bibliothèque, écran de lecture à vumètres ; mixage dans un fil séparé (interpolation, stéréo de l'Amiga) joué par MDM.DLL ; enregistre en .STM et en .MOD ; modules d'exemple originaux <code>IMAGE/ST</code> dans <code>C:\ST</code> ; options <code>/PLAY</code>, <code>/WAV</code>, <code>/TEST</code>. Voir <a href="Programmes-Multimédia#zero-scream-tracker-stpas">Zero Scream Tracker</a>.</td>
		</tr>
		<tr>
			<td><b>TOOLS/MKMODS.PY</b></td>
			<td>Outil hôte (nouveau) : écrit les modules d'exemple originaux de Zero Scream Tracker dans <code>IMAGE/ST</code> (ETOILES.MOD, CASCADE.STM, HORIZON.MOD, RETRO.MOD : samples synthétisés, compositions faites par programme) avec <code>python3 TOOLS/MKMODS.PY</code> ; la construction n'en a pas besoin.</td>
		</tr>
		<tr>
			<td><b>APPS/VIRTUAL.PAS</b></td>
			<td>Virtualisation (dossier Système OS2-Zero du bureau) : gestionnaire de machines virtuelles à la façon de VirtualBox, avec les menus et l'apparence d'OS/2 ; machines au format de VirtualBox (.vbox, disques VHD, VDI, IMG) exécutées directement sur le processeur par AMD-V, Intel VT-x ou le mode virtuel 8086 du 80386 (KrnVirt du noyau), menu Information de virtualisation ; type de système en liste déroulante, image ISO d'installation de MSDOS-0, UNIX-0, OS2-Zero ou Pasdows95 téléchargée de GitHub puis installée, CD-ROM El Torito, contrôleurs IDE ATA/ATAPI, modes VGA planaires émulés.</td>
		</tr>
		<tr>
			<td><b>APPS/EMULPC.PAS</b></td>
			<td>Émulateur PC (dossier Système OS2-Zero du bureau, EMULPC.EXE) : identique à Virtualisation (menus OS/2, gestionnaire de machines, .vbox, disques VHD/VDI/IMG, CD-ROM ISO, BIOS, téléchargement des images MSDOS-0, UNIX-0, OS2-Zero et Pasdows95), mais le processeur de la machine est <b>émulé</b> en Pascal (moteur de la Virtualisation de Pasdows95) au lieu d'être virtualisé : Intel 8086 (1 Mo, codes du 80186 traités comme sur le vrai 8086), Intel 80386 (mode protégé, V86, pagination, x87) ou Intel Pentium Pro, choisi pour chaque machine ; ni AMD-V ni VT-x ; machines dans C:\EMULPC ; <code>/TEST</code> (6 essais sur COM1), <code>/CPU:8086|80386|686</code>.</td>
		</tr>
		<tr>
			<td><b>APPS/NC.PAS</b></td>
			<td>North Commander (dossier Système OS2-Zero du bureau) : gestionnaire de fichiers à deux panneaux d'après NC.PAS du dépôt NORTONCOMMANDER-0, avec les menus et l'apparence d'OS/2 ; panneaux bref, complet, info, arbre et vue rapide, tris, filtres, sélection par groupe ; barre des touches de fonction en bas (F1 à F10, avec Maj, Ctrl et Alt) ; visualiseur ASCII et hexadécimal, éditeur interne, ligne de commande avec historique et écran de sortie, menu utilisateur NC.MNU, extensions NC.EXT (avec en repli les associations intégrées des programmes d'OS2-Zero : NES, vidéos, SVR, P4, M...), recherche de fichiers, arbre NCD, comparaison des répertoires, configuration NC.INI. Nouveau (demande 156) : <b>mode texte</b> complet (VIOCALLS, KBDCALLS, MOUCALLS ; séquences ANSI dans un terminal SSH ou sur la console série) quand il est lancé d'une session OS/2 plein écran ou de SSH, fenêtre du Presentation Manager inchangée du bureau ou d'une fenêtre OS/2 ; paramètres <code>/TEXT</code>, <code>/GUI</code> (<code>/GRAPHICS</code>), <code>/?</code>.</td>
		</tr>
		<tr>
			<td><b>APPS/WINOS2.PAS</b></td>
			<td>WIN-OS/2 (dossier Système OS2-Zero du bureau, objets « WIN-OS/2 plein écran » et « WIN-OS/2 en fenêtre ») : Windows 3.1 écrit en Pascal pour les programmes Windows 16 bits (NE) ; modules KERNEL, USER, GDI, KEYBOARD, COMMDLG, SHELL, TOOLHELP, MMSYSTEM... en Pascal ; sessions isolées (un processus par session) en fenêtre de PM ou plein écran, session commune ou distincte (<code>/SEP</code>) ; Gestionnaire de programmes, Bloc-notes, Horloge, Calculatrice, Taquin, Gestionnaire de fichiers, Liste des tâches, et (nouveau) Panneau de configuration (WIN.INI, CONTROL.INI, SYSTEM.INI), Gestionnaire d'impression (PMSPL), Presse-papiers (.CLP, suit celui d'OS2-Zero), Invite MS-DOS, Installation de Windows, Éditeur de PIF (format de 545 octets, réglages transmis à la session DOS), groupe Démarrage, et (nouveau) les accessoires Traitement de texte (.TTX), Dessin (.BMP), Terminal (VT100/ANSI, telnet, COM2 à COM4), Enregistreur (.REC), Fiches (.CRD), Agenda (.CAL), Empaqueteur d'objets (.PKG) et les jeux originaux Sept colonnes et Terrain miné ; aucun fichier de Microsoft. Le noyau (partie 13g) lui confie les programmes Windows lancés de CMD ou du bureau.</td>
		</tr>
		<tr>
			<td><b>APPS/ATARIST.PAS</b></td>
			<td>Atari ST (dossier Système OS2-Zero, objets « Fenêtre Atari ST » et « Atari ST plein écran ») : émulateur du 68000 et de l'électronique du ST (Shifter, MFP, IKBD, YM2149) ; TOS, GEM (AES, VDI, bureau en français) et OSS Personal Pascal (compilateur d'OSSPAS.PAS de DEV-COOLS) réécrits en Pascal, sans ROM d'Atari. Programmes du ST en Personal Pascal (sources et binaires) dans <code>C:\ATARIST</code>, le disque C: du ST. ST BASIC intégré (interpréteur de STBASIC.PAS de DEV-COOLS, icône « ST BASIC » du bureau GEM, <code>C:\BASIC.PRG</code>, service 401 du TRAP #6) avec ses exemples <code>.BAS</code> dans <code>C:\ATARIST</code>.</td>
		</tr>
		<tr>
			<td><b>APPS/AMIGA.PAS</b></td>
			<td>Amiga (dossier Système OS2-Zero, objets « Fenêtre Amiga » et « Amiga plein écran ») : émulateur du 68000/68020 et de l'électronique de l'Amiga (Agnus, Denise, Paula, CIA) ; AmigaOS, AmigaDOS, Workbench (en français) et programmes intégrés (Prefs, Shell, MultiView, NotePad, Asm...) réécrits en Pascal, sans ROM Kickstart. Programmes HUNK de démonstration, leurs sources, images et sons IFF dans <code>C:\AMIGA</code>, le disque Workbench.</td>
		</tr>
		<tr>
			<td><b>APPS/C64.PAS</b></td>
			<td>Émulateur C64 (dossier Système OS2-Zero, objets « Fenêtre C64 » et « C64 plein écran ») : 6510 (instructions officielles et non documentées, mode décimal, cycles), VIC-II (texte, bitmap, multicolore, sprites, interruption de ligne), SID (trois voix, ADSR, son par MDM.DLL), deux CIA ; lecteur 8 = <code>C:\C64</code> ou une image <code>.D64</code> (lue et écrite : SAVE, fichiers SEQ, canal 15 S:, R:, C:, N:, V ; Nouvelle image .D64, protection en écriture) ; ouvre les <code>.PRG</code>, <code>.D64</code>, <code>.T64</code> et <code>.BAS</code> ; démarre sur la ROM maison <code>C:\C64ROM.BIN</code> (une autre ROM peut être chargée). <code>C64 /TEST</code> : essais sur COM1. Voir <a href="Programmes-Système#émulateur-c64-appsc64pas">Émulateur C64</a>.</td>
		</tr>
		<tr>
			<td><b>APPS/C64ROM.PAS</b></td>
			<td>ROM maison de l'émulateur C64 (<code>C64ROM.BIN</code>, 45 056 octets) : KERNAL (table de sauts, vecteurs et variables aux adresses du C64, éditeur plein écran, clavier, fichiers, lecteur et imprimante par l'interface de l'hôte <code>$DF00</code>), BASIC compatible avec le BASIC V2 (en quatre banques de 8 Ko) et jeu de caractères, écrits en Pascal et compilés en code 6502 natif par <code>OS2PC -CC64ROM</code> ; aucun octet de la ROM d'origine. Voir <a href="Construction#os2pc--cible-6502-native--cc64rom-et-rom-maison-du-c64-nouveau">Construction</a>.</td>
		</tr>
		<tr>
			<td><b>IMAGE/C64</b></td>
			<td>Exemples de l'émulateur C64, copiés dans <code>C:\C64</code> (le lecteur 8) : BONJOUR.PAS (compilé par <code>OS2PC -CC64</code> en BONJOUR.PRG, lancé par <code>C64 /TEST</code>), DEMO.PAS (compilé par <code>OS2PC -CC64ROM</code> en DEMO.PRG : bandes de couleur dans la bordure et une balle en sprite), PREMIERS.BAS, COULEURS.BAS et GAMME.BAS (listings BASIC tapés par l'émulateur).</td>

			<td><b>APPS/APPLE2.PAS</b></td>
			<td>Apple II (dossier Système OS2-Zero, objets « Fenêtre Apple II » et « Apple II plein écran ») : émulateur de l'Apple II+ (6502 au cycle près, 48 Ko et carte langage, clavier, texte, basse et haute résolution en couleur ou monochrome, haut-parleur par MDM.DLL, manettes par GAMEPAD.DLL ou la souris, Disk II dans le connecteur 6 : images .DSK, .DO et .PO de 140 Ko en lecture et en écriture ; depuis la demande 153 aussi .NIB, .WOZ (lecture seule) et .2MG, et un disque dur ProDOS .HDV dans le connecteur 5 ; DOS 3.3 et ProDOS avec BASIC.SYSTEM démarrent et marchent). Charge les binaires .BIN (en-tête de 4 octets) et les programmes BASIC en texte (.BAS), colle le presse-papiers au clavier ; <code>/FS</code> (plein écran), <code>/ROM:</code>, <code>/TEST</code> (essais sur COM1), <code>/?</code>. Aucune ROM d'Apple : il démarre sur la ROM maison <code>C:\APPLE2\OS2ZERO.ROM</code> (ou sur <code>C:\APPLE2\APPLE2.ROM</code>, une ROM d'origine que l'utilisateur fournit).</td>
		</tr>
		<tr>
			<td><b>APPS/APPLEROM.PAS</b></td>
			<td>ROM maison de l'Apple II, écrite en Pascal et compilée par <code>OS2PC -CAPPLEIIROM</code> (compilateur Pascal → 6502 R65) en une image de 14 Ko ($C800-$FFFF depuis la demande 153 ; 12 Ko de $D000 à $FFFF avant) : moniteur compatible (points d'entrée officiels COUT, RDKEY, GETLN, HOME, PLOT..., page zéro et page 3, moniteur interactif) et BASIC compatible Applesoft (jetons, page zéro, format des lignes et des variables, nombres de 5 octets, messages d'erreur, texte, GR et HGR, ONERR, LOAD et SAVE vers C:\APPLE2). Message de démarrage « OS2-ZERO ][ ». Depuis la demande 153 : les points d'entrée d'Applesoft appelés par DOS 3.3 et BASIC.SYSTEM de ProDOS ($D43C, $D4F2, $D61A, $D665, $D7D2, $D820, $D865, $ED24, $F88E...).</td>
		</tr>
		<tr>
			<td><b>IMAGE/APPLE2/*.*</b></td>
			<td>Exemples de l'Apple II installés dans <code>C:\APPLE2</code> : BONJOUR.PAS, GAMME.PAS et BARRES.PAS (Pascal compilé en BONJOUR.BIN, GAMME.BIN et BARRES.BIN par <code>OS2PC -CAPPLEIIBIN</code> pendant la construction), BIENVENU.BAS, TABLES.BAS, SPIRALE.BAS, COULEURS.BAS et DEVINE.BAS (BASIC en texte).</td>
		</tr>
		<tr>
			<td><b>APPS/OS9.PAS</b></td>
			<td>OS-9 Level I (dossier Système OS2-Zero, objets « OS-9 Level I en fenêtre » et « OS-9 Level I plein écran ») : terminal OS-9 Level I du Color Computer d'après celui de DEVENV.PAS (DEV-COOLS) ; émulateur du 68B09E (6809), noyau OS-9 (appels SWI2, processus, tubes), shell, utilitaires et disques RBF réécrits en Pascal, sans module de Microware. Disque /D0 (<code>C:\OS9\D0.OS9</code>) créé au premier lancement avec des programmes 6809 d'exemple et leurs sources ; disquettes OS-9 (.OS9, .DSK, .VDK) montées en /D1 à /D3. Option <code>/L2</code> : OS-9 Level II du CoCo 3 (objets « OS-9 Level II en fenêtre » et « OS-9 Level II plein écran »), <code>control -e</code> et <code>gshell</code> lancés d'office, Multi-Vue réécrit en Pascal (lecteurs, fenêtre de répertoire à icônes, programmes lancés par un double clic), invite <code>OS9:</code> de 80 colonnes ; disque <code>C:\OS9\D0L2.OS9</code>. Menu Édition en fenêtre : copier (sélection à la souris) et coller un bloc de commandes avec le presse-papiers de PM. Voir <a href="Programmes-Système#os-9-level-ii-et-multi-vue-appsos9pas-l2">OS-9 Level II</a>.</td>
		</tr>
		<tr>
			<td><b>APPS/COS.PAS</b></td>
			<td>COS (Cray-1) (dossier Système OS2-Zero, objets « COS (Cray-1) en fenêtre » et « COS (Cray-1) plein écran ») : station du COS 1.x (Cray Operating System) du Cray-1 réécrite en Pascal ; jobs interactifs ou par lots (JOB, ACCOUNT, instructions de contrôle, IF/LOOP/PROC, journal du job et bilan comptable), jeux de données locaux et permanents (<code>C:\COS\PDS</code>, gardés d'une session à l'autre), FETCH/DISPOSE avec les fichiers d'OS2-Zero, UPDATE, DUMPJOB/DUMP/DEBUG ; assembleur CAL (d'après CAL.PAS de DEV-COOLS), sous-ensemble de CFT (Fortran, boucles DO vectorisées) et émulateur du CPU du Cray-1 (d'après CRAYRUN.PAS de DEV-COOLS) qui exécute aussi les images .ABS d'<code>OS2PC -CCRAY1</code>. Fenêtre de PM à menus (Fichier, Édition avec le presse-papiers, Job, Affichage, Aide) ou session texte plein écran. Voir <a href="Programmes-Système#cos-cray-1-appscospas-nouveau-demande-399">COS (Cray-1)</a>.</td>
		</tr>
		<tr>
			<td><b>IMAGE/COS/*.*</b></td>
			<td>Exemples de COS (Cray-1) installés dans <code>C:\COS</code> : BONJOUR.JOB (image BONJOUR.ABS compilée de BONJOUR.PAS par <code>OS2PC -CCRAY1</code> pendant la construction), CALDEMO.JOB (CAL), VECTEUR.JOB (CFT, vectorisation), PDS.JOB (jeux permanents), PROC.JOB (procédures et blocs), UPDATE.JOB (bibliothèque de programmes), ERREUR.JOB (fin anormale, DUMP), DONNEES.JOB (lecture de $IN).</td>
		</tr>
		<tr>
			<td><b>APPS/ARCHITEC.PAS</b></td>
			<td>Architecture (dossier Système OS2-Zero du bureau) : schémas techniques de l'architecture d'OS2-Zero dans une fenêtre à menus déroulants d'OS/2 ; vue d'ensemble au démarrage, puis 29 schémas choisis par les menus Noyau (dont Multiprocesseur, demande 398), DLL, Systèmes de fichiers (FAT16, HPFS, NTFS, FAT32, routeur IFS), Applications (DOS, OS/2 32 bits, OS/2 1.x, programmes compressés, Windows 3.x), Serveur et Jeux ; dessin dans une image en mémoire recopiée par GpiDrawBits ; ARCHITEC /VUE:n</td>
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
			<td><b>APPS/CARNET.PAS</b></td>
			<td>Carnet d'adresses (dossier Productivité du bureau) : portage du Carnet d'adresses de Pasdows 95 (WAB.PAS) pour le Presentation Manager : liste des contacts triée par colonne, fiche du contact, recherche, importation et exportation CSV et vCard, menu contextuel, impression ; carnet <code>CARNET.WAB</code> au format de Pasdows 95 (%HOME%\CARNET.WAB, sinon C:\CARNET.WAB).</td>
		</tr>
		<tr>
			<td><b>APPS/DAVIDSON.PAS</b></td>
			<td>Davidson Project (dossier Productivité du bureau) : gestion de projets portée de PROJECT.PAS du dépôt OFFICE-0 (Gantt, réseau PERT, ressources, utilisation, calendrier, nivellement, rapports, mesures COSMIC et IFPUG ; fichiers .MPP, .MPX, .XML, .CSV, .COS) avec la barre de menus, les boîtes de dialogue, les boîtes de fichiers et le presse-papiers de PM. Projets d'exemple IMAGE/DAVIDSON (C:\DAVIDSON).</td>
		</tr>
		<tr>
			<td><b>APPS/ACCES.PAS</b></td>
			<td>Accès (dossier Productivité du bureau) : gestionnaire de bases de données porté de ACCESS.PAS du dépôt OFFICE-0 (fenêtre Base de données, feuille de données, mode Création, requêtes SQL, formulaires, états, relations ; fichiers .MDB, .SQL et .CSV) avec la barre de menus, les boîtes de dialogue, les boîtes de fichiers et le presse-papiers de PM. Bases d'exemple IMAGE/ACCES (C:\ACCES).</td>
		</tr>
		<tr>
			<td><b>APPS/AUTRACAD.PAS</b></td>
			<td>AutraCAD (dossier Productivité du bureau) : dessin assisté par ordinateur en 2D porté d'AUTOCAD.PAS du dépôt CloneDRAW (dessin, modification, sélection et poignées, calques, cotations, blocs, XREF, interpréteur AutoLISP, scripts ; fichiers DWG, DXF, SVG et Visio) avec la barre de menus, les menus surgissants, les boîtes de dialogue et les boîtes de fichiers de PM. Dessins d'exemple IMAGE/AUTRACAD (C:\AUTRACAD) ; <code>AUTRACAD /TEST</code> (27 essais sur COM1).</td>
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
			<td><b>APPS/CARTOGRA.PAS</b></td>
			<td>Cartographium (dossier Science du bureau) : QGIS.PAS du dépôt GEO-COMMANDER porté sur le Presentation Manager avec les menus et l'apparence d'OS/2 : système d'information géographique (couches GeoJSON, Shapefile, CSV, grilles ASCII, projets .QGS ; carte, table d'attributs, identification, sélection, mesure ; exports GeoJSON, QGS, DXF, PNG, BMP ; menus Vecteur, Raster et Traitement par CARTPROC.EXE) ; 48 cartes d'exemple dans <code>C:\CARTOGRA</code>, mode <code>/TEST</code>. Nouveau : les cartes sont dans CARTOGRA.PAK, sur le CD d'installation seulement, déplié par INSTALL dans <code>C:\CARTOGRA</code> ; sur le CD en direct, Projet → Cartes d'exemple explique où les trouver.</td>
		</tr>
		<tr>
			<td><b>APPS/CARTPROC.PAS</b></td>
			<td>CARTPROC.EXE (« Cartographium - traitements ») : QGIS_PROCESS.PAS du dépôt GEO-COMMANDER, moteur de traitement en console compatible avec qgis_process 3.34 : 169 algorithmes natifs, GDAL et QGIS (<code>list</code>, <code>help</code>, <code>run</code>, <code>--json</code>, paramètres JSON sur l'entrée standard) ; aide en français (<code>CARTPROC /?</code>).</td>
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
			<td><b>APPS/WATCHIUM.PAS</b></td>
			<td>Watchium (dossier Outils réseau) : <b>caméras de surveillance</b> en un seul fichier source (PMWIN, PMGPI, DOSCALLS, TCPIP32, TLS32) : comptes <b>Amazon Blink</b> (API non officielle, d'après BlinkPy : connexion <b>OAuth 2.0 avec PKCE</b> S256 et code de vérification, jetons renouvelés, systèmes armés ou désarmés, vignettes, nouvel aperçu, détection de mouvement, clips MP4), caméras IP <b>Reolink</b> (api.cgi), <b>TP-Link Tapo</b> (RTSP, ONVIF), <b>Amcrest/Dahua</b> et <b>Axis</b> (Digest, JPEG, MJPEG) et génériques (JPEG, MJPEG, RTSP, ONVIF) ; arbre des comptes, systèmes, sites et caméras, mosaïque, vue en direct (instantanés ou MJPEG), extraits RTSP H.264 écrits en MP4, clips lus par la Visionneuse vidéo (VIDPLAY.EXE) ; mots de passe Blink jamais gardés, jetons et mots de passe des caméras chiffrés dans <code>X:\RESEAU\WATCHIUM.INI</code> ; mode démonstration ; essais <code>WATCHIUM /TEST</code> sur COM1.</td>
		</tr>
		<tr>
			<td><b>APPS/TORRENT.PAS</b></td>
			<td>Client Torrent (dossier Outils réseau) : client <b>BitTorrent</b> en un seul fichier source (PMWIN, PMGPI, DOSCALLS, TCPIP32, TLS32) : fichiers .torrent et liens magnet (ut_metadata), trackers HTTP, HTTPS et UDP, protocole entre pairs avec contrôle SHA-1 des pièces, partage et ratio, limites de débit, reprise, création de torrents ; un fil réseau à part (le bureau n'est jamais bloqué) ; aussi compilable avec Free Pascal pour des essais sous Linux.</td>
		</tr>
		<tr>
			<td><b>APPS/SFCLIENT.PAS</b></td>
			<td>Client SourceForge (dossier Outils réseau, SFCLIENT.EXE) : gère dans le style d'un client SVN les projets Subversion hébergés par SourceForge (arbre des projets et du dépôt, copie de travail à cases à cocher, différences en couleurs, validation, branches, historique, annotation, API REST du site et fichiers publiés), avec le moteur de la commande SVN dans un fil de travail ; mot de passe gardé en mémoire seulement ; réglages dans C:\SFORGE\SFCLIENT.INI.</td>
		</tr>
		<tr>
			<td><b>APPS/BLUETOOT.PAS</b></td>
			<td>Cette application, Bluetooth (dossier Outils réseau, BLUETOOT.EXE), détecte les périphériques Bluetooth classiques (BR/EDR) et basse consommation (LE) par un adaptateur USB (classe E0h/01h/01h) ou la partie Bluetooth d'une carte PCIe combinée Wi-Fi + Bluetooth (USB interne) : commandes HCI par la couche USB de GAMEPAD.DLL (Inquiry avec RSSI et EIR, Remote_Name_Request, balayage LE), liste (nom, adresse, type, genre, signal), détails (classe décodée, apparence, fabricant, données EIR), graphique de la force du signal sur 60 s ou 5 min, page Adaptateur et journal HCI, enregistrement de la liste dans C:\BLUETOOT.TXT, mode démonstration (données simulées, indiqué dans le titre), <code>/TEST</code> sur COM1.</td>
		</tr>
		<tr>
			<td><b>APPS/WIFI.PAS</b></td>
			<td>Cette application, WiFi (dossier Outils réseau, WIFI.EXE), reconnaît les adaptateurs WiFi du bus PCI (classes 02h/80h et 0Dh, table de 176 puces Intel, Atheros/Qualcomm, Broadcom, Realtek, MediaTek, Ralink, Marvell) et les clés USB (table de 88 VID:PID ; recherche USB par GAMEPAD.DLL seulement sur demande), avec la norme, le pilote de référence et le micrologiciel exigé (OS2-Zero n'a pas encore de pilote 802.11) ; connexion filaire actuelle lue par <code>TCPIPINFO</code> dans un fil de travail ; mode démonstration (réseaux simulés, indiqué dans le titre et la barre d'état) : liste triable, signal dans le temps, occupation des canaux 2,4/5 GHz et canal conseillé, détails, boîte Se connecter (clé masquée, jamais enregistrée), connexion simulée, profils C:\WIFI.INI sans mot de passe ; liste dans C:\WIFI.TXT, <code>/TEST</code> sur COM1.</td>
		</tr>
		<tr>
			<td><b>APPS/SUPPORT.PAS</b></td>
			<td>Cette application, Support 24x7 (dossier Outils réseau, SUPPORT.EXE), <b>surveille des sites Web</b> et envoie un <b>courriel d'alerte</b> quand l'un d'eux ne répond plus correctement : requête GET http ou https (TCPIP32, TLS32) chaque minute par défaut, code 2xx bon, redirections 3xx suivies (5 au plus), 4xx, 5xx, délai dépassé, connexion refusée, nom introuvable, erreur TLS ou texte attendu absent comptés comme échecs ; après N échecs de suite le site passe EN PANNE et un courriel part (SMTP, STARTTLS ou TLS direct, AUTH LOGIN ou PLAIN, plusieurs destinataires, texte en UTF-8), un second au retour avec la durée de la panne ; fil de travail (le bureau ne gèle pas) et chien de garde, tableau à voyants, temps de réponse, disponibilité, historique des 60 dernières vérifications, journal ; configuration <code>C:\SUPPORT.CFG</code> (mot de passe masqué, jamais affiché ni journalisé), journal <code>C:\SUPPORT.LOG</code> ; <code>SUPPORT /TEST</code>, <code>/CHECK</code>, <code>/ROUND</code>, <code>/MAIL</code> sur COM1.</td>
		</tr>
		<tr>
			<td><b>APPS/UPS.PAS</b></td>
			<td>Cette application, UPS (dossier Système OS2-Zero, UPS.EXE), surveille les alimentations sans interruption (onduleurs) : UPS USB de la classe HID Power Device (CyberPower, APC, Eaton, Tripp Lite... : descripteur de rapport analysé, rapports de caractéristique et d'entrée par la couche USB de GAMEPAD.DLL, usages de NUT, corrections CyberPower) et UPS série de COM2 à COM4 (Megatec Q1, APC smart ; COM1 sur option) ; liste, état, jauges, mesures, graphique sur 10 min ou 1 h, journal (C:\UPS.LOG), détails (champs HID), options (C:\UPS.INI), alerte de coupure et de batterie faible, arrêt propre du système après un compte à rebours annulable (si coché), essai de la batterie et alarme coupée (après confirmation), mode démonstration (données simulées, indiqué partout), <code>/TEST</code> sur COM1.</td>
		</tr>
		<tr>
			<td><b>APPS/CAPTEURS.PAS</b></td>
			<td>Cette application, Température et voltage (dossier Configuration du système, CAPTEURS.EXE), lit les capteurs du matériel : températures des cœurs et du boîtier des processeurs Intel (MSR 19Ch, 1B1h, TjMax du MSR 1A2h, seulement si CPUID 06h annonce le capteur numérique) et AMD (familles 10h à 16h : registre A4h de PCI 00:18.3 ; Ryzen, Threadripper et EPYC, familles 17h à 1Ah : SMN 00059800h, Tctl, Tdie et CCD), tension du cœur Intel (MSR 198h), puces Super I/O de la carte mère (ITE IT87xx, Winbond W836xx, Nuvoton NCT67xx, Fintek F718xx/F818xx : températures, tensions, ventilateurs) ; liste groupée avec actuel, minimum, maximum et jauge, historique de 5 minutes, Celsius ou Fahrenheit, rapport C:\CAPTEURS.TXT, mode démonstration (valeurs simulées, indiqué partout) ; tapée dans une invite (commande CAPTEURS), elle écrit le rapport sur la console ; <code>/TEST</code> sur COM1.</td>
		</tr>
		<tr>
			<td><b>APPS/ALIMENT.PAS</b></td>
			<td>Cette application, Gestion de l'alimentation (dossier Configuration du système, ALIMENT.EXE ; nouveau, demande 225), montre la situation réelle de l'alimentation relevée dans le noyau (<code>KrnDiskCtl 40</code>) : source (secteur, batterie déclarée par l'ACPI, inconnue), économie d'énergie active ou non, réglage de POWER, temps de repos du processeur, écran allumé ou éteint, APM, ACPI, mise hors tension, bouton d'alimentation et mise en veille (non disponibles) ; carnet à trois pages (Situation, Économie, Arrêt) pour choisir le réglage (ADV:REG, STD, MIN, MAX, partagé avec la commande POWER), l'extinction de l'écran après n minutes, éteindre l'écran tout de suite, arrêter ou redémarrer l'ordinateur comme SHUTDOWN.</td>
		</tr>
		<tr>
			<td><b>APPS/WEBSRV.PAS</b></td>
			<td>Serveur Web (dossier Outils réseau du bureau) : un seul fichier source pour le serveur (<code>WEBSRV /SERVICE</code> : HTTP/1.1, HTTPS en TLS 1.3, hôtes virtuels, pages <b>.psp</b> (Pascal Server Pages), <b>.asp</b> (VBScript) et <b>.php</b> (PHP) compilées et exécutées dans le serveur) et sa console de Presentation Manager dans le style d'IIS (arbre des sites et des fonctionnalités, panneau qui suit l'arbre, volet Actions, menus déroulants) ; démarrage avec OS/2 par une ligne <code>RUN=</code> de CONFIG.SYS, désactivé par défaut. Gestionnaires externes (demande 326) : programmes CGI (EXE) et extensions ISAPI (DLL) associés à une extension (<code>.aspx</code> → <code>C:\ASPNET.EXE</code> par défaut), chargés seulement à la première requête ; <code>WEBSRV /EXPRESS:dossier /PORT:n</code> comme IIS Express. PHP en ligne de commande (<code>WEBSRV /PSP script.php</code>, demande 334) ; classes PHP définies par le script et <code>match</code> (demande 355 : l'interpréteur GW-BASIC <code>gwbasic.php</code> de Corail-DarkSlateBlue y tourne). Mandataire inverse (phase 3 de Kestrel) : <code>Mandataire=</code> relaie un chemin ou tout un site vers Kestrel (<code>X-Forwarded-*</code>, chunked, <code>Location</code>, 502 et 504), <code>MandataireApp=</code> lance et relance l'application (comme ANCM), panneau Mandataire inverse de la console.</td>
		</tr>
		<tr>
			<td><b>DLL/TESTCGI.PAS</b></td>
			<td>Programme d'essai des gestionnaires externes du Serveur Web (TESTCGI.EXE, demande 326) : programme CGI/1.1 qui rend les variables reçues, le corps du POST lu sur l'entrée standard, des cookies et un en-tête ; paramètres <code>texte=1</code>, <code>redirige=1</code>, <code>taille=N</code>, <code>attente=N</code> (délai du serveur), <code>erreur=1</code>. Se compile aussi avec Free Pascal.</td>
		</tr>
		<tr>
			<td><b>DLL/TESTISAP.PAS</b></td>
			<td>Extension ISAPI d'essai du Serveur Web (TESTISAP.DLL, demande 326) : <code>GetExtensionVersion</code>, <code>HttpExtensionProc</code>, <code>TerminateExtension</code> ; montre les champs de l'EXTENSION_CONTROL_BLOCK et des variables du serveur, lit le corps par <code>lpbData</code> et <code>ReadClient</code>, envoie ses en-têtes par <code>ServerSupportFunction</code> (aussi <code>_EX</code>), redirige, compte ses appels (le compteur repart de 1 quand le serveur l'a déchargée).</td>
		</tr>
		<tr>
			<td><b>APPS/MIGTOOLS.PAS</b></td>
			<td>Outil de migration (dossier Système OS2-Zero du bureau) : assistant de sept étapes (destination, taille du disque, contenu, Bureau à distance, Serveur SSH, connexion au nuage, fabrication et téléversement) dans une fenêtre de Presentation Manager à menus déroulants ; images de disque RAW/IMG, VHD fixe ou dynamique, VDI, VMDK et QCOW2 ; contenu : tout le disque, le système et les composants de base, ou le Serveur Web seulement (disque neuf construit avec son volume HPFS) ; Amazon Web Services (instantané EBS direct puis AMI) et Oracle Cloud Infrastructure (Object Storage puis image personnalisée en mode émulé), Alibaba Cloud (QCOW2 dans OSS puis ImportImage d'ECS, nouveau) en HTTPS avec vérification des certificats ; clé USB amorçable (écrite par l'INT 13h du BIOS). Se compile aussi avec Free Pascal pour les essais sous Linux.</td>
		</tr>
		<tr>
			<td><b>APPS/RDPSRV.PAS</b></td>
			<td>Serveur Bureau à distance (dossier Outils réseau du bureau) : serveur RDP (port 3389) toujours chiffré (TLS 1.3 ou 1.2) et authentifié avant la session (NLA : CredSSP, NTLMv2), comptes et mots de passe obligatoires, fenêtre de Presentation Manager à menus déroulants (Paramètres, Utilisateurs), paramètres <code>/?</code>, <code>/START</code>, <code>/PORT:n</code> ; démarrage avec OS/2 par une ligne <code>RUN=</code> de CONFIG.SYS, désactivé par défaut. Se compile aussi avec Free Pascal pour les essais sous Linux. Presse-papiers texte partagé avec le client (canal <code>cliprdr</code>, demande 391). Lecteurs du client partagés (canal <code>rdpdr</code>, MS-RDPEFS, demande 392) : chaque lecteur devient une unité d'OS2-Zero (R:, S:... par RDPDR.IFS), en lecture seule au choix. Coller chez un client Windows corrigé (demande 401) ; fichiers copiés par le presse-papiers dans les deux sens, avec l'Explorateur OS2-Zero (demande 402).</td>
		</tr>
		<tr>
			<td><b>DLL/RDPDR.PAS</b></td>
			<td>RDPDR.IFS (demande 392) : système de fichiers installable distant (<code>FS_NAME</code> = <code>RDPDR</code>) des lecteurs du client du Bureau à distance ; attaché par RDPSRV (<code>DosFSAttach</code>) pour chaque lecteur que le client partage (unités R:, S:..., volume = nom du partage) ; chaque opération devient des requêtes élémentaires (ouvrir, lire, écrire, lister, informations, espace) déposées dans une boîte aux lettres (<code>RDPDRNEXT</code>, <code>RDPDRDONE</code>) que RDPSRV traduit en IRP du canal <code>rdpdr</code> ; lecture anticipée et écriture différée de 60 Ko, casse des noms du client retrouvée, lecture seule au choix ; unité détachée à la fin de la session.</td>
		</tr>
		<tr>
			<td><b>APPS/SSHSRV.PAS</b></td>
			<td>Serveur SSH (dossier Outils réseau du bureau) : serveur SSH-2 (port 22) toujours chiffré (curve25519-sha256, clé d'hôte ecdsa-sha2-nistp256, aes128-gcm@openssh.com ou aes128-ctr avec hmac-sha2-256, échange de clés strict contre l'attaque Terrapin), compte et mot de passe obligatoires (PBKDF2-HMAC-SHA-256 salé), clés d'accès Ed25519, ECDSA P-256 et RSA (Fichier → <b>Exporter</b> une clé .pem/.ppk pour OpenSSH, PuTTY ou MobaXterm, ou <b>Importer</b> une clé .pem/.ppk/.pub existante), session CMD.EXE ou Bash (Options → Interpréteur de commandes : BASH.EXE -l) dans un pseudo-terminal du noyau (<code>ssh hôte commande</code> : CMD.EXE /C ou BASH.EXE -c), fenêtre de Presentation Manager à menus déroulants (Paramètres, Utilisateurs), paramètres <code>/?</code>, <code>/START</code>, <code>/PORT:n</code>, <code>/STATUS</code> (un SSHSRV tourne-t-il et sert-il SSH ? PID, port, sessions, empreinte ; code de sortie 0, 1 ou 2) ; démarrage avec OS/2 par une ligne <code>RUN=</code> de CONFIG.SYS ; sous-système <b>SFTP v3</b> (demande 393 : sftp et scp, fichiers d'OS/2 en chemins <code>/C/OS2/...</code>, lecture seule et dossier de départ réglables). Se compile aussi avec Free Pascal pour les essais sous Linux.</td>
		</tr>
		<tr>
			<td><b>APPS/FTPSRV.PAS</b></td>
			<td>Serveur FTP (dossier Outils réseau du bureau) : serveur FTP (RFC 959, port 21) avec FEAT, OPTS UTF8, MLSD, MLST, SIZE, MDTM et REST STREAM (RFC 2389, 2640, 3659), modes passif (PASV, EPSV, plage de ports réglable) et actif (PORT, EPRT, vers l'adresse du client seulement), plusieurs clients à la fois (un fil d'exécution, sockets non bloquants) ; comptes avec dossier racine en lecture seule ou en lecture et écriture, mots de passe en PBKDF2-HMAC-SHA-256 salé (FTPSRV.USR), chemins confinés à la racine, verrouillage après échecs ; accès anonyme en lecture seule désactivé par défaut ; AUTH TLS refusé (FTP non chiffré) ; fenêtre de Presentation Manager à menus déroulants (Serveur, Comptes, Affichage : connexions, transferts, journal, statistiques ; Options ; Aide → Protocole FTP et Architecture en trois pages) ; paramètres <code>/?</code>, <code>/START</code>, <code>/MIN</code>, <code>/PORT:n</code>, <code>/ADDUSER</code>, <code>/DELUSER</code>, <code>/ANONYMOUS</code>, <code>/PASV</code>, <code>/SELFTEST</code> ; le serveur n'existe que tant que le programme tourne, ligne <code>RUN=</code> de CONFIG.SYS pour l'avoir au démarrage. Se compile aussi avec Free Pascal pour les essais sous Linux.</td>
		</tr>
		<tr>
			<td><b>APPS/MAILSRV.PAS</b></td>
			<td>Serveur de courriel (dossier Outils réseau du bureau, demande 395) : SMTP (RFC 5321, port 25 ; soumission RFC 6409, port 587) avec AUTH PLAIN et LOGIN, SIZE, 8BITMIME, PIPELINING, ENHANCEDSTATUSCODES, sans relais ouvert ; POP2 (RFC 937, port 109) ; POP3 (RFC 1939, port 110, CAPA, UIDL, TOP, AUTH PLAIN) ; IMAP4rev1 (RFC 3501, port 143, LITERAL+, IDLE, NAMESPACE, UIDPLUS, SEARCH, FETCH des parties MIME, APPEND, COPY) ; plusieurs clients à la fois (un fil d'exécution, sockets non bloquants) ; comptes et domaines locaux, mots de passe en PBKDF2-HMAC-SHA-256 salé (MAILSRV.USR), quota, verrouillage après échecs ; boîtes sur disque (un fichier .EML par message, INDEX.DAT) ; relais sortant facultatif par un smarthost, avec file d'attente, nouveaux essais et avis de non-remise ; ni STARTTLS ni APOP ; fenêtre de Presentation Manager à menus déroulants (Fichier, Serveur, Comptes, Affichage : connexions, journal, file d'attente, statistiques ; Options : paramètres, services et ports, relais sortant, démarrage avec OS/2 ; Aide → Protocoles et Architecture en trois pages) ; paramètres <code>/?</code>, <code>/START</code>, <code>/MIN</code>, <code>/SMTP:n</code>, <code>/SUBMISSION:n</code>, <code>/POP2:n</code>, <code>/POP3:n</code>, <code>/IMAP:n</code>, <code>/ADDUSER</code>, <code>/DELUSER</code>, <code>/DOMAINS</code>, <code>/HOST</code>, <code>/SMARTHOST</code>, <code>/SELFTEST</code>. Se compile aussi avec Free Pascal pour les essais sous Linux.</td>
		</tr>
		<tr>
			<td><b>APPS/ZEROSMB.PAS</b></td>
			<td>ZeroSMB (dossier Outils réseau du bureau) : serveur de fichiers SMB2/SMB3 compatible Windows (SMB 2.0.2 à 3.1.1, TCP 445 et 139 en option, SMB1 toujours refusé), NTLMv2 dans SPNEGO seulement, signature exigée (HMAC-SHA256, AES-CMAC), chiffrement AES-128-CCM/GCM, verrouillage après échecs, IPC$ et srvsvc ; aucun partage tant qu'aucun compte n'est créé ; comptes gardés en hachage NT masqué par AES et scellé (ZEROSMB.USR, clé ZEROSMB.KEY créée au premier démarrage) ; partages en lecture seule ou lecture et écriture, droit par compte ; fenêtre de Presentation Manager à menus déroulants (Serveur, Partages, Comptes, Sessions, Options, Aide → Architecture en cinq pages, Vérifier la sécurité avec Corriger) ; paramètres <code>/?</code>, <code>/START</code>, <code>/ADDUSER</code>, <code>/SHARE</code>, <code>/RIGHT</code>, <code>/SET</code>, <code>/AUDIT</code>, <code>/TEST</code> ; démarrage avec OS/2 seulement par une ligne <code>RUN=</code> de CONFIG.SYS (absente par défaut) ; le serveur s'arrête quand on quitte le programme. Se compile aussi avec Free Pascal pour les essais sous Linux.</td>
		</tr>
		<tr>
			<td><b>APPS/GAMESRV.PAS</b></td>
			<td>Serveur de jeux (dossier Outils réseau du bureau) : protocole GNP/1 sur TCP 7700, comptes des joueurs (mot de passe jamais transmis ni enregistré, ou clef d'accès .GSK ; invités facultatifs), salons de 2 à 8 joueurs (partie rapide, nouveau salon, rejoindre, liste des salons ouverts), relais en temps réel des paquets des jeux à plusieurs (Blox, Bataille de chars, Bataille navale, Échecs, Dames, Puissance 4, Billard, Soccer, Tic-Tac-Toe, Backgammon, Immopolis, Lorenzo Kart…), statistiques et trophées cumulés des postes OS2-Zero (GAMERS.DLL), classements Elo, ressources utilisées ; fenêtre de Presentation Manager à l'arbre (dans le genre du Serveur Web) ; démarrage avec OS2-Zero par une ligne <code>RUN=</code> de CONFIG.SYS ; le serveur s'arrête quand on ferme l'application. Se compile aussi avec Free Pascal pour les essais sous Linux.</td>
		</tr>
		<tr>
			<td><b>DLL/GAMENET.PAS</b></td>
			<td>GAMENET.DLL : API cliente du Serveur de jeux pour les jeux (boîte « Jouer en ligne » avec la liste des salons ouverts, GnLobbyEx pour nommer le salon, connexion par mot de passe, clef ou en invité, salons, envoi et réception des paquets de jeu sans jamais bloquer la minuterie du jeu, résultats, classement, envoi des statistiques de GAMERS.DLL). Facultative : sans elle, les jeux se jouent seuls comme avant.</td>
		</tr>
		<tr>
			<td><b>APPS/GOPHSRV.PAS</b></td>
			<td>Serveur Gopher (dossier Outils réseau du bureau) : Gopher (RFC 1436) sur TCP 70, menus par fichier gophermap à la manière de Gophernicus et de Bucktooth ou listes automatiques, textes (page 850 envoyée en UTF-8), binaires, liens Web (URL:), recherche plein texte de type 7, Gopher+ minimal ; sélecteurs confinés au dossier publié C:\GOPHER, créé avec un site d'exemple ; fenêtre de Presentation Manager à l'arbre (aperçu du menu comme dans le Client Gopher, dossiers publiés, éditeur de gophermap, connexions, statistiques, journal, paramètres) ; démarrage avec OS2-Zero par une ligne <code>RUN=</code> de CONFIG.SYS ; le serveur s'arrête quand on ferme l'application. Se compile aussi avec Free Pascal pour les essais sous Linux.</td>
		</tr>
		<tr>
			<td><b>APPS/DNSSRV.PAS</b></td>
			<td>Serveur DNS (dossier Outils réseau du bureau, demande 330) : DNS (RFC 1034, 1035) sur UDP et TCP 53, compression des noms, EDNS0 ; réponses qui font autorité pour les zones du fichier <code>DNSZONE.TXT</code> du répertoire ETC (A, NS, CNAME, SOA fabriqué, PTR, MX, TXT, nom générique), zone inverse <code>in-addr.arpa</code> fabriquée d'après les adresses, noms du fichier HOSTS ; NXDOMAIN avec SOA, NOTIMP, FORMERR, REFUSED ; relais avec cache vers les serveurs DNS amont (IP_DNS), réservé au réseau local ; fenêtre de PM (enregistrements à ajouter, modifier, supprimer ; zones ; requêtes récentes, journal, statistiques) ; le serveur n'existe que tant que le programme tourne, <code>RUN=C:\DNSSRV.EXE /START /MIN</code> dans CONFIG.SYS pour l'avoir au démarrage ; <code>/TEST</code> sur COM1. Se compile aussi avec Free Pascal pour les essais sous Linux.</td>
		</tr>
		<tr>
			<td><b>APPS/VPNSRV.PAS</b></td>
			<td>Serveur VPN (dossier Outils réseau du bureau, demande 396) : serveur WireGuard (UDP 51820) compatible avec les clients officiels : poignée de main Noise_IKpsk2 (X25519, BLAKE2s, HKDF, horodatage TAI64N contre le rejeu), données ChaCha20-Poly1305 avec fenêtre anti-rejeu, keepalive, renégociation des clés, mac1 et cookies (XChaCha20-Poly1305) sous charge, clé pré-partagée par pair ; pile IP en espace utilisateur qui relaie par TCPIP32 le ping, l'UDP et le TCP des clients vers les services d'OS2-Zero (10.8.0.1 → 127.0.0.1), le DNS, les autres clients et, par NAT, le réseau et Internet ; fenêtre de PM (Serveur, Pairs, Journal ; Paramètres, Gérer les pairs, <b>Exporter la configuration du client</b> en fichier <code>.conf</code> à clé privée masquée, Informations de connexion, Architecture en trois schémas) ; paramètres <code>/?</code>, <code>/START</code>, <code>/ADDPEER</code>, <code>/EXPORT</code>, <code>/DELPEER</code>, <code>/LIST</code>, <code>/SELFTEST</code> (21 essais : vecteurs des RFC et poignée de main complète) ; clé du serveur créée au premier démarrage ; <code>RUN=C:\VPNSRV.EXE /START /MIN</code> dans CONFIG.SYS pour le démarrage avec OS/2. Se compile aussi avec Free Pascal pour les essais sous Linux.</td>
		</tr>
		<tr>
			<td><b>APPS/GITSRV.PAS</b></td>
			<td>Serveur Git (dossier Outils réseau du bureau, nouveau) : héberge des dépôts Git nus dans <code>C:\GIT</code> pour n'importe quel client <code>git</code> (clone, fetch, pull, ls-remote, push) par le protocole git:// (TCP 9418, lecture) et le « smart HTTP » de Git (TCP 8080, lecture et envoi) ; négociation multi_ack_detailed, packs faits à la volée (zlib, side-band-64k), packs reçus vérifiés (deltas OFS/REF, index v2, report-status) ; envoi avec compte et mot de passe (PBKDF2-HMAC-SHA-256 salé, jamais enregistré en clair, verrouillage après 5 échecs) ; lecture anonyme réglable ; fenêtre de Presentation Manager à menus déroulants (Fichier, Serveur, Utilisateurs, Options, Aide → Architecture en trois schémas) ; paramètres <code>/?</code>, <code>/START</code>, <code>/MIN</code>, <code>/NEWREPO</code>, <code>/ADDUSER</code>, <code>/LIST</code>, <code>/SELFTEST</code>, <code>/STATUS</code> (état du serveur, sondes git:// et HTTP, code de sortie 0, 1 ou 2 ; demande 299), <code>/STOP</code>... ; le serveur n'existe que pendant que le programme est chargé ; démarrage avec OS/2 par la ligne <code>RUN=C:\GITSRV.EXE /START /MIN</code> de CONFIG.SYS (Options → Démarrer avec OS/2). Se compile aussi avec Free Pascal pour les essais sous Linux.</td>
		</tr>
		<tr>
			<td><b>APPS/VCSMIG.PAS</b></td>
			<td>Migration de VCS (dossier Outils réseau du bureau, nouveau, demande 300) : migre un dépôt GitHub, GitLab, du Serveur Git d'OS2-Zero, Git, SVN (svn://), Mercurial (revlog v1, zlib ou zstd) ou CVS (fichiers <code>,v</code>) vers Git, SVN ou le Serveur Git d'OS2-Zero, <b>fichiers et historique</b> (auteurs, dates, messages, branches, étiquettes, fusions vers Git) ; correspondance des auteurs, migration des fichiers seulement, projets <code>.VCM</code> sans mot de passe ; fenêtre de Presentation Manager à deux panneaux (source à gauche, destination à droite) et menus d'OS/2, travail dans un fil séparé ; <code>VCSMIG /SRC:type:adresse /DST:type:adresse</code> sans fenêtre, <code>/DEMO</code> crée un dépôt Git de démonstration. Se compile aussi avec Free Pascal pour les essais sous Linux. Voir <a href="Programmes-Outils-réseau#outils-réseau--migration-de-vcs-appsvcsmigpas-nouveau">Outils réseau</a>.</td>
		</tr>
		<tr>
			<td><b>DLL/W32GUI.PAS</b></td>
			<td>W32GUI.DLL (nouveau) : les fonctions graphiques de Win32 (RegisterClassA, CreateWindowExA, GetDC, MoveToEx, LineTo, Rectangle, Ellipse, Arc, Pie, FloodFill, TextOutA, PeekMessageA...) dont a besoin le runtime d'OS2PC pour les unités <b>Graph</b>, <b>Graph3</b>, <b>MSGraph</b> et WinGraph : une fenêtre de Presentation Manager de 640 x 480 en 16 couleurs, dessinée dans une image en mémoire recopiée par GpiDrawBits, avec son clavier pour ReadKey. Voir <a href="Bibliothèques-du-système#bibliothèque-w32guidll">Bibliothèques du système</a>.</td>
		</tr>
		<tr>
			<td><b>DLL/DBCSJPN.PAS</b></td>
			<td>DBCSJPN.DLL (nouveau) : police à double octet du japonais, page de codes 932 (Shift-JIS, JIS X 0208) : 6 962 glyphes de 16 x 16 et les katakana à demi-chasse, de GNU Unifont (OFL 1.1), chargée par PMWIN et PMGPI (voir <a href="Presentation-Manager#caractères-à-double-octet-japonais-chinois-coréen-nouveau">Caractères à double octet</a>). Écrite par TOOLS/MKDBCS.PY.</td>
		</tr>
		<tr>
			<td><b>DLL/DBCSCHS.PAS</b></td>
			<td>DBCSCHS.DLL (nouveau) : police à double octet du chinois simplifié, page de codes 1381 (GB 2312) : 7 445 glyphes de 16 x 16 de GNU Unifont (OFL 1.1). Écrite par TOOLS/MKDBCS.PY.</td>
		</tr>
		<tr>
			<td><b>DLL/DBCSKOR.PAS</b></td>
			<td>DBCSKOR.DLL (nouveau) : police à double octet du coréen, page de codes 949 (KS X 1001 : hangeul et hanja) : 8 225 glyphes de 16 x 16 de GNU Unifont (OFL 1.1). Écrite par TOOLS/MKDBCS.PY.</td>
		</tr>
		<tr>
			<td><b>TOOLS/MKDBCS.PY</b></td>
			<td>Outil hôte (nouveau) : écrit DLL/DBCSJPN.PAS, DLL/DBCSCHS.PAS et DLL/DBCSKOR.PAS à partir de <code>unifont.hex</code> et <code>unifont_jp.hex</code> de GNU Unifont (<code>python3 TOOLS/MKDBCS.PY /usr/share/unifont DLL</code>) ; la construction n'en a pas besoin.</td>
		</tr>
		<tr>
			<td><b>TOOLS/MKCJKTX.PY</b></td>
			<td>Outil hôte (nouveau) : textes japonais, chinois et coréens du programme d'installation (UTF-8), recopiés dans INSTALL.PAS (fonction <code>CjkText</code>) en octets des pages 932, 1381 et 949 ; aussi les textes russes (page 866), arabes (page 864, par TOOLS/CP864.PY) et roumains (page 852), et (corrigé) portugais, suédois et danois (page 850, table <code>PSD</code>) ; signale les textes anglais sans traduction.</td>
		</tr>
		<tr>
			<td><b>TOOLS/MKPS1DEM.PAS</b></td>
			<td>Outil hôte (Free Pascal, nouveau) : produit la démonstration PS-X originale de l'Émulateur PS1, <code>IMAGE/PS1/OS2DEMO.EXE</code> et <code>OS2DEMO.ISO</code> (assembleur MIPS intégré, aucune donnée de Sony) : <code>fpc -Mtp -O1 -omkps1dem TOOLS/MKPS1DEM.PAS</code> puis <code>mkps1dem IMAGE/PS1</code> ; la construction n'en a pas besoin.</td>
		</tr>
		<tr>
			<td><b>TOOLS/MKSBCS.PY</b></td>
			<td>Outil hôte (nouveau) : écrit les polices des pages de codes 866 (cyrillique), 864 (arabe), 852 (roumain) et 850 (lettres absentes de la police du VGA, page 437 : ã, õ, ø...), 4 x 128 caractères de 8 x 16 points de GNU Unifont, dans DLL/PMWIN.PAS et DLL/PMGPI.PAS (tableau <code>SbFontL</code>) ; <code>python3 TOOLS/MKSBCS.PY /usr/share/unifont .</code> ; la construction n'en a pas besoin. Nouveau : aussi les pages 857, 869, 862, 874, 921, 1125, 1048, 1258 et 1006 des trente-deux langues (<code>SbNewMap</code>, <code>SbZwMap</code>, glyphes précomposés du vietnamien <code>VnKey</code>, <code>VnFontL</code>) et les majuscules de ces pages dans DLL/DOSCALLS.PAS (<code>UpNewTab</code>). Nouveau (demande 162) : aussi la page 853 (Latin-3, maltais : ċ ġ ħ ż), avec le codec de TOOLS/CP853.PY.</td>
		</tr>
		<tr>
			<td><b>TOOLS/CP864.PY</b></td>
			<td>Module hôte (nouveau) : met un texte arabe en forme pour la page 864 (formes isolée, initiale, médiane et finale, ligatures lam-alef) et en ordre visuel (droite à gauche, suites latines gardées dans l'ordre) ; utilisé par MKCJKTX.PY et MKSHELTX.PY.</td>
		</tr>
		<tr>
			<td><b>TOOLS/MKSHELTX.PY</b></td>
			<td>Outil hôte (nouveau) : traductions du bureau en 14 langues (anglais, allemand, espagnol, italien, albanais, portugais, suédois, danois, japonais, chinois, coréen, russe, arabe, roumain), écrites en octets de leur page de codes dans PMSHELL.PAS et LAUNCHPAD.PAS (fonctions <code>TrIdx</code> et <code>TrGet</code>) ; signale les textes affichés qui n'ont pas de traduction.</td>
		</tr>
		<tr>
			<td><b>TOOLS/MKSONS.PY</b></td>
			<td>Outil hôte (nouveau, demande 174) : écrit les sons du système originaux de <code>IMAGE/SONS</code> (22 050 Hz, 16 bits, mono, 128 Ko au plus) : SYSDEMAR (démarrage), SYSARRET (arrêt), SYSAVERT, SYSINFO, SYSERREU, SYSQUEST (boîtes de message), SYSOUVRE, SYSFERME, SYSREDUI, SYSAGRAN (fenêtres), SYSGLISS, SYSDEPOS, SYSSUPPR (glisser, déposer, supprimer). Lancé une fois ; les WAV sont dans le dépôt et copiés à la racine du CD.</td>
		</tr>
		<tr>
			<td><b>IMAGE/SONS/SYS*.WAV</b></td>
			<td>Sons du système (nouveau, demande 174) écrits par <code>TOOLS/MKSONS.PY</code>, joués par MDM.DLL (MDMSYSSOUND) pour PMWIN et PMSHELL et choisis dans l'objet Son ; installés avec le composant Multimédia.</td>
		</tr>
		<tr>
			<td><b>TOOLS/MKCUISIN.PY</b></td>
			<td>Outil hôte (nouveau) : écrit dans APPS/CUISINE.PAS (entre les lignes « Données : début » et « Données : fin ») le texte des pages de la section Cuisine de gladir.com et les vignettes de leurs photos (palette commune de 92 couleurs, un caractère par point) ; la page du pâté à la viande y est intégrée (<code>EXTRA</code>) et ses six photos brutes sont recadrées par la table <code>PREP</code> ; Python et Pillow, pas nécessaire à la construction.</td>
		</tr>
		<tr>
			<td><b>DLL/ISCII.PAS</b></td>
			<td>ISCII.DLL (nouveau) : écritures de l'Inde, pages de codes ISCII 57002 à 57011 (devanagari, bengali, tamoul, télougou, odia, kannada, malayalam, gujarati, gurmukhi) : 689 glyphes de 16 x 16 de GNU Unifont (OFL 1.1) et classes des octets pour la mise en forme ; fonctions IsciiGlyph, IsciiTable et IsciiScript, chargée par PMWIN (voir <a href="Presentation-Manager#écritures-de-linde-thaï-et-vietnamien-nouveau">Écritures de l'Inde, thaï et vietnamien</a>). Écrite par TOOLS/MKISCII.PY.</td>
		</tr>
		<tr>
			<td><b>TOOLS/MKISCII.PY</b></td>
			<td>Outil hôte (nouveau) : écrit DLL/ISCII.PAS (glyphes de GNU Unifont et classes des caractères des neuf écritures ISCII) ; la construction n'en a pas besoin.</td>
		</tr>
		<tr>
			<td><b>DLL/PMPIC.PAS</b></td>
			<td>PMPIC.DLL : images de Presentation Manager (PicPrint, PicIchg, pif2met : impression des métafichiers et des fichiers PIF de GDDM, conversion PIF -> métafichier). Nouveau (demande 321) : PicPrint a sept pilotes d'imprimante (option <code>/DRV:</code>, sinon le pilote de l'imprimante par défaut d'OS2SYS.INI) : IBMNULL (graphique ESC/P d'origine), EPSON (ESC/P 9 aiguilles, ESC L), EPSONLQ (ESC/P 24 aiguilles, ESC * 39, 180 ppp), IBM42XX (IBM Proprinter), LASERJET (PCL 5), DESKJET (PCL 3) et PSCRIPT (PostScript niveau 1). Voir <a href="Presentation-Manager#pilotes-dimprimante-nouveau-demande-321">Pilotes d'imprimante</a>.</td>
		</tr>
		<tr>
			<td><b>DLL/PMSPL.PAS</b></td>
			<td>PMSPL.DLL : tampon d'impression (spouleur) de Presentation Manager (files, travaux, imprimantes, PM_Q_STD et PM_Q_RAW, Prt*). Nouveau (demande 321) : pilote « PILOTE.Modele » de chaque imprimante transmis à PicPrint (relu dans OS2SYS.INI avant chaque travail), texte mis en page en PostScript pour une imprimante PSCRIPT, SplQueryDevice et SplSetDevice (391, 392) ; l'imprimante est choisie à l'installation (INSTALL.PAS, page Configuration du système) et changée par le LaunchPad (Imprimante, Pilote..., LAUNCHPAD.PAS).</td>
		</tr>
		<tr>
			<td><b>TOOLS/LANGUES.PY</b></td>
			<td>Module hôte (nouveau) : description des trente-deux nouvelles langues (code, codes aussi reconnus, page de codes, pays, clavier, nom dans son écriture), conversion d'un texte dans la page de la langue (857, 869, 862 et 1006 en ordre visuel, 874, 921, 1048, 1125, 1258 décomposée, ISCII), formes de l'ourdou, clefs des textes ; utilisé par MKLANGS.PY et MKISCII.PY. Nouveau (demande 162) : aussi l'irlandais (GA, page 850, pays 353) et le maltais (MT, page 853, pays 356), langues 47 et 48.</td>
		</tr>
		<tr>
			<td><b>TOOLS/CP853.PY</b></td>
			<td>Module hôte (nouveau, demande 162) : codec <code>cp853</code> (page de codes Latin-3 d'IBM, ISO 8859-3 : maltais ċ Ċ ġ Ġ ħ Ħ ż Ż), que Python n'a pas ; table des 128 caractères du haut de la page (octets AAh, D0h, D1h, DDh, EEh, F1h, FBh sans caractère) ; utilisé par LANGUES.PY, MKLANGS.PY et MKSBCS.PY.</td>
		</tr>
		<tr>
			<td><b>TOOLS/MKLANGS.PY</b></td>
			<td>Outil hôte (nouveau) : lit les traductions de <code>TOOLS/TRAD/*.TXT</code> et les écrit, en octets de la page de chaque langue, dans INSTALL.PAS (<code>NxText</code>, liste des langues), PMSHELL.PAS et LAUNCHPAD.PAS (<code>NtText</code>) ; refuse une clef inconnue ou un texte trop long, compte les textes sans traduction ; <code>--ref</code> écrit la liste des textes à traduire. La construction n'en a pas besoin.</td>
		</tr>
		<tr>
			<td><b>TOOLS/TRAD/</b></td>
			<td>Traductions (nouveau) : un fichier UTF-8 par langue (<code>BN.TXT</code> ... <code>VI.TXT</code>, 32 fichiers ; nouveau, demande 162 : <code>GA.TXT</code> irlandais et <code>MT.TXT</code> maltais), sections <code>[INSTALL]</code> (111 textes de l'installation), <code>[BUREAU]</code> (434 textes du bureau) et <code>[LAUNCHPAD]</code> (36 textes), une ligne par texte : clef hexadécimale, tabulation, traduction. Lues par TOOLS/MKLANGS.PY.</td>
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
			<td><b>APPS/CMSADMIN.PAS</b></td>
			<td>CMS Administration (nouveau, dossier Outils réseau du bureau) : installe le CMS d'OS2-Zero (archive CMS.PAK) dans <code>C:\SERVER\CMS</code> (<code>D:\SERVER\CMS</code> depuis le CD-ROM), ajoute son site au Serveur Web (page 404 <code>/INDEX.PSP</code> : adresses lisibles), crée sa base Btrieve et son administrateur, démarre et arrête le serveur, ouvre le site et l'administration, sauvegarde et restaure la base, montre les chiffres du site, aide et diagramme de l'architecture ; menus et apparence d'OS/2.</td>
		</tr>
		<tr>
			<td><b>CMS/</b></td>
			<td>CMS d'OS2-Zero (nouveau) : blogue et site Web à la manière de WordPress, en pages PSP (<code>WEB/</code> : site public, contrôleur frontal <code>INDEX.PSP</code>, flux RSS, plan du site ; <code>WEB/ADMIN/</code> : tableau de bord, articles, pages, éditeur, catégories, étiquettes, médiathèque, commentaires, thèmes, menus, widgets, extensions, utilisateurs, réglages, outils ; thèmes Aurore, Océan et Warp ; extension Annonce) dont les règles sont dans des unités Pascal (<code>UNIT/</code> : CMSCORE, CMSDB, CMSSCHEM, CMSSEC, CMSPOST, CMSTHEME, CMSPLUG...), sur une base Btrieve (<code>DB/</code>, 12 tables). Documentation : <code>CMS/LISEZMOI.TXT</code>. Empaqueté par <b>TOOLS/MKPAK.PAS</b> en CMS.PAK.</td>
		</tr>
		<tr>
			<td><b>APPS/JURADMIN.PAS</b></td>
			<td>JURON Administration (nouveau, dossier Outils réseau du bureau) : installe JURON (archive JURON.PAK) dans <code>C:\SERVER\JURON</code> (<code>D:\SERVER\JURON</code> depuis le CD-ROM), ajoute son site au Serveur Web (port 8082, page 404 <code>/INDEX.PSP</code> : <code>/browse/CLE-12</code>, <code>/projects/CLE</code>), crée sa base Btrieve, son administrateur et le projet DEMO, démarre et arrête le serveur, ouvre JURON dans le Navigateur Web, sauvegarde et restaure la base, montre les chiffres (projets, tickets, sprints), aide et diagramme de l'architecture ; menus et apparence d'OS/2.</td>
		</tr>
		<tr>
			<td><b>JURON/</b></td>
			<td>JURON (nouveau) : gestion de projets agile dans l'esprit de Jira, en pages PSP (<code>WEB/</code> : contrôleur frontal <code>INDEX.PSP</code>, tableau de bord, projets, backlog, sprints, tableau Scrum ou Kanban, tickets et sous-tâches, recherche et filtres, rapports, profil ; <code>WEB/ADMIN/</code> : utilisateurs, réglages et outils, <code>SETUP.PSP</code>, <code>STATS.PSP</code>) dont les règles sont dans des unités Pascal (<code>UNIT/</code> : JRCORE, JRDB, JRSCHEM, JRSEC, JRUSER, JRPROJ, JRISSUE, JRCMT, JRSPRINT, JRFILTER, JRREPORT, JRBACK, JRLAY...), sur une base Btrieve (<code>DB/</code>, 12 tables). Documentation : <code>JURON/LISEZMOI.TXT</code>. Empaqueté par <b>TOOLS/MKPAK.PAS</b> en JURON.PAK.</td>
		</tr>
		<tr>
			<td><b>APPS/NOTEPAD.PAS</b></td>
			<td>Bloc-notes (dossier Productivité du bureau) : le Bloc-notes de Pasdows 95 porté de l'API Win32 vers celle d'OS/2 (PMWIN, DOSCALLS).</td>
		</tr>
		<tr>
			<td><b>RAR.PAS</b></td>
			<td>Commande RAR (nouveau, demande 389) : clone de la commande RAR 6.02 en mode console, en un seul fichier Pascal (se compile aussi avec Free Pascal pour les essais sous Linux) : archives RAR 5.0 lisibles par RAR, UnRAR et 7-Zip (compression LZ et Huffman <code>-m0</code> à <code>-m5</code>, archives solides, filtre E8E9 des programmes, chiffrement AES-256 <code>-p</code>/<code>-hp</code>, BLAKE2sp <code>-htb</code>, commentaire, verrouillage, auto-extractible), décompression des archives RAR 5.0 du vrai RAR, lecture des fichiers stockés des archives RAR 4.x. Voir <a href="Commandes#commande-rar--clone-de-rar-602-pour-les-archives-rar-50-rarpas-nouveau-demande-389">RAR</a>.</td>
		</tr>
		<tr>
			<td><b>RC.PAS</b></td>
			<td>Commande RC (nouveau, demande 272) : compilateur de ressources d'OS/2 (.RES de Presentation Manager, liaison dans un .EXE d'OS2PC) et de Windows (.RES 16 et 32 bits), porté de RC.PAS du dépôt DEV-COOLS ; cible par /OS2, /WIN ou détectée ; <code>RC /DUMP</code> ; exemples IMAGE/RC dans C:\RC (RCDEMO.RC, RCDEMO.PAS, WINDEMO.RC). Voir <a href="Commandes#commandes-hc-et-rc--aide-winhelp-et-ressources-dos2-et-de-windows-hcpas-et-rcpas">Commandes</a>. Nouveau (demande 276) : ASSOCTABLE, macros <code>#define</code> à paramètres, conversion des BMP et des polices .FNT de Windows au format d'OS/2 (avec FONTDIR), liaison dans un exécutable LX ; exemple LXDEMO (<code>IMAGE/RC/LXDEMO.RC</code>, <code>LXDEMO.H</code>, <code>LXDEMO.PAS</code> compilé par <code>OS2PC -COS2LX</code>, <code>LXDEMO.BMP</code>, <code>LXDEMO.FNT</code>) ; voir <a href="Commandes#rc--assoctable-macros-bitmap-et-font-de-windows-liaison-lx-nouveau-demande-276">Commandes</a>.</td>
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
			<td><b>SHUTDOWN.PAS</b></td>
			<td>Commande SHUTDOWN (nouveau, demande 222) : fermer l'ordinateur ; sans paramètre, demande « Voulez-vous fermer l'ordinateur (O/N) ? » ; <code>/S</code> arrêt, <code>/R</code> redémarrage, <code>/L</code> fermeture de la session, <code>/T:n</code> (ou <code>now</code>, <code>+m</code>, <code>hh:mm</code>) délai avec compte à rebours annulable par Échap, <code>/A</code> annulation d'un arrêt programmé (mémoire partagée <code>\SHAREMEM\SHUTDOWN</code>), <code>/W</code> écriture des fichiers seulement, <code>/F</code>, <code>/Y</code>, <code>/C "texte"</code> ; même chemin que l'objet Arrêt (DosShutdown, KrnDiskCtl 16 ACPI S5, KrnDiskCtl 9).</td>
		</tr>
		<tr>
			<td><b>SMPTEST.PAS</b></td>
			<td>Commande SMPTEST (nouveau, demande 398) : processeurs détectés et en service (ACPI ou table MP, <code>QSV_NUMPROCESSORS</code>), mode multiprocesseur et occupation de chaque processeur ; <code>/CALCUL[:n]</code> mesure le gain d'un même calcul sur un fil puis sur un fil par processeur et compare les résultats ; <code>/CHARGE[:s]</code> occupe un processeur ; <code>/MODE:SMP</code> et <code>/MODE:PARK</code> changent le mode en marche. Voir <a href="Commandes#commande-smptest--processeurs-et-calcul-en-parallèle-smptestpas-nouveau-demande-398">Commande SMPTEST</a>.</td>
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
			<td><b>SYSINFO.PAS</b></td>
			<td>Ce programme Presentation Manager permet d'afficher les informations du système (objet Informations système du dossier Système OS2-Zero) : système, processeur (CPUID, fréquence estimée), mémoire, disques, affichage, périphériques, pilotes et réseau, avec des barres d'occupation ; il enregistre un rapport en texte (<code>/TEST</code> : rapport sur COM1).</td>
		</tr>
		<tr>
			<td><b>SOUND.PAS</b></td>
			<td>Objet Son (dossier Configuration du système, SOUND.EXE, nouveau, demande 174) : carnet de quatre pages à la Warp 3. <b>Volume</b> (général, balance, couper le son, son numérique, synthé, CD, ligne, micro), <b>Égaliseur</b> (10 bandes de 31 Hz à 16 kHz, ±12 dB, préamplification, préréglages Plat, Rock, Pop, Jazz, Classique, Voix, Graves +, Aigus +, charge du processeur mesurée), <b>Sons</b> (sons du système : 13 événements, Écouter, Parcourir..., Aucun, Par défaut, volume) et <b>Matériel</b> (carte, pilote, format, AUDIOLEAD, son d'essai, nouvelle détection). Réglages de tout le système, tenus par MDM.DLL (MDMMIXER) et gardés dans OS2.INI ; <code>/VOLUME</code> (petite fenêtre Volume, objet Volume du LaunchPad), <code>/PAGE:n</code>, <code>/TEST</code> (COM1) ; réglages sans fenêtre en ligne de commande (<code>/GENERAL:n</code>, <code>/BALANCE:n</code>, <code>/MUET</code>, <code>/EQ:...</code>, <code>/BANDE:f:n</code>, <code>/PREREGLAGE:nom</code>, <code>/ETAT</code>, <code>/?</code>, nouveau, demande 189) ; onglets à la souris et Pg.Suiv. / Pg.Préc. corrigés (demande 188). Voir <a href="Programmes-Système#son-soundpas-nouveau-demande-174">Son</a> et <a href="Commandes#commande-sound--régler-le-son-et-légaliseur-soundpas">Commande SOUND</a>.</td>
		</tr>
		<tr>
			<td><b>TAR.PAS</b></td>
			<td>Commande TAR (nouveau, demande 390) : clone de la commande tar de GNU tar 1.35 en mode console, en un seul fichier Pascal (se compile aussi avec Free Pascal pour les essais d'échange avec GNU tar sous Linux) : modes -c, -t, -x, -d, -r, -u, -A, --delete, --test-label, trois styles d'options, formats gnu, oldgnu, pax, ustar et v7 (archives identiques à celles de GNU tar), compression gzip, bzip2, xz, lzma, lzip et compress intégrée (moteur de l'Archiveur). Voir <a href="Commandes#commande-tar--clone-de-gnu-tar-tarpas-nouveau-demande-390">TAR</a>.</td>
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
			<td><b>UNDISKPC.PAS</b></td>
			<td>Cette commande (portée du dépôt corail) extrait tous les fichiers et les répertoires d'une image de disquette ou de disque FAT12/FAT16 : <code>UNDISKPC image.img [destination] [/V]</code> (/V affiche chaque fichier).</td>
		</tr>
		<tr>
			<td><b>UNPACK.PAS</b></td>
			<td>Cette commande permet d'extraire les fichiers d'une archive PAK d'OS2-Zero (comme UNIPASCL.PAK) : <code>UNPACK [unité:[chemin]]nomfich [unité:[chemin]] [/V] [/F] [/N:nomfich]</code> ou <code>UNPACK nomfich /SHOW</code> pour lister le contenu. Nouveau : lit aussi les archives compressées (version 2 de MKPAK <code>/Z</code>, comme CARTOGRA.PAK du CD d'installation : inflate et Adler-32).</td>
		</tr>
		<tr>
			<td><b>UNZIP.PAS</b></td>
			<td>Cette commande (portée du dépôt corail) liste, teste et extrait les archives ZIP : <code>UNZIP [-l|-v|-t] [-d rép] [-o|-n] [-j] [-x motif] [-P mot] archive.ZIP</code> (<code>UNZIP -?</code> : toutes les options) ; méthodes store, shrink, reduce, implode, deflate, Deflate64, DCL Implode, BZIP2, LZMA, IBM TERSE et Zstandard, chiffrement ZipCrypto.</td>
		</tr>
		<tr>
			<td><b>UPTIME.PAS</b></td>
			<td>Cette commande (demande 388) affiche le temps écoulé depuis le dernier démarrage du système, comme <code>uptime</code> d'Unix : <code>UPTIME [-p|--pretty] [-s|--since] [-h|--help] [-V|--version]</code> (aussi <code>/?</code>) ; heure par DosGetDateTime, temps écoulé par le compteur de la minuterie du noyau (100 Hz, KrnTaskCtl 34, 497 jours avant de reboucler), utilisateurs = console + sessions SSH, pas de charge moyenne (le noyau ne la calcule pas). Voir <a href="Commandes#commande-uptime--temps-écoulé-depuis-le-démarrage-demande-388">Commande UPTIME</a>.</td>
		</tr>
		<tr>
			<td><b>APPS/VIEW.PAS</b></td>
			<td>VIEW (Référence des commandes, dossier Système OS2-Zero) : visualiseur des documents en ligne .INF et des aides .HLP de l'IPF (table des matières, index, recherche, liens, historique) ; <code>VIEW [unité:chemin]nomfich [sujet]</code> ou <code>VIEW /sujet</code> (livres de SET BOOKSHELF). TOOLS/IPFC.PAS compile les sources IMAGE/VIEW/*.IPF en CMDREF.INF, VIEW.INF, BUREAU.INF (Aide du bureau, ouverte par le bouton ? du LaunchPad et F1, illustrée par les images BMP de IMAGE/VIEW/BUREAU/ : balise :artwork.) et PASCAL.INF (référence du langage Pascal d'OS2-Zero, ouverte par Pascal Developer : mots réservés, unités, procédures et fonctions, types, constantes, directives, erreurs, API d'OS/2), et APIREF.INF (Référence des API d'OS2-Zero, objet du dossier Developer Kit). Option <code>/INDEX</code> : le volet de gauche s'ouvre sur l'index. CMDREF.INF a aussi les parties Commandes de Bash, Commandes de Zero PowerSheller et Commandes d'OS-9 (une page par commande).</td>
		</tr>
		<tr>
			<td><b>IMAGE/VIEW/APIREF.IPF</b></td>
			<td>Référence des API d'OS2-Zero (APIREF.INF, objet <b>Référence des API</b> du dossier Developer Kit, <code>VIEW APIREF [fonction]</code>) : chacune des 59 bibliothèques, familles de pilotes et systèmes de fichiers (DOSCALLS, noyau, PMWIN, PMGPI, PMMERGE, VIOCALLS, TCPIP32, TLS32, HPFS.IFS...) et chacune des 3 007 fonctions qu'ils exportent, d'après leur code source : déclaration Pascal pour OS2PC, paramètres, valeur rendue, ce que fait vraiment OS2-Zero (bouchons signalés), exemples, liens ; pages générales (appeler une API, types et handles, codes d'erreur, programme PM minimal). Compilée par TOOLS/IPFC.PAS.</td>
		</tr>
		<tr>
			<td><b>VMDISK.PAS</b></td>
			<td>Cette commande permet de copier une disquette dans un fichier image brut : <code>VMDISK A: C:\VMB\DOS.IMG</code> ou <code>VMDISK A: C: \VMB DOS.IMG</code> (360 Ko à 2,88 Mo, format reconnu tout seul).</td>
		</tr>
		<tr>
			<td><b>WC.PAS</b></td>
			<td>Cette commande (portée du dépôt corail) compte les lignes, les mots et les octets de fichiers, comme <code>wc</code> d'Unix : <code>WC [-l] [-w] [-c] [-m] [-L] [fichiers...]</code> (jokers, total pour plusieurs fichiers, entrée standard sans fichier).</td>
		</tr>
		<tr>
			<td><b>XCOPY.PAS</b></td>
			<td>Cette commande permet d'effectuer la copie étendue avec sous-répertoire de fichier(s) vers un nouvel emplacement.</td>
		</tr>
		<tr>
			<td><b>XDFCOPY.PAS</b></td>
			<td>Cette commande permet de copier une disquette par un fichier image : <code>XDFCOPY A: fichier</code> (disquette vers image), <code>XDFCOPY fichier A:</code> (image vers disquette, vérifiée piste par piste) ou <code>XDFCOPY A: fichier A:</code> (les deux : copie de disquette par une image). Les disquettes XDF de 1,86 Mo d'IBM ne sont pas lisibles (secteurs de 512 octets seulement).</td>
		</tr>
		<tr>
			<td><b>ZPSHELL.PAS</b></td>
			<td>Zero PowerSheller : interpréteur de commandes à objets (langage et applets de PowerShell), écrit en Pascal : tubes d'objets, 136 applets et 107 alias, Invoke-WebRequest et Invoke-RestMethod (HTTP, HTTPS), JSON, CSV, ZIP, Get-FileHash, aide en français. Objets « Zero PowerSheller plein écran » et « Zero PowerSheller en fenêtre » du dossier Système OS2-Zero ; essais <code>ZPSHELL /TEST</code> (<code>C:\ZPSHELL\TESTS.PS1</code>).</td>
		</tr>
	</table>
