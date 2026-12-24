Le démarrage d'OS2-Zero se fait en trois fichiers, comme sous OS/2 : **OS2BOOT** (secteur d'amorce du CD-ROM) ou **HDBOOT** (secteur d'amorce principal du disque dur), puis **OS2LDR** (chargeur 16 bits qui passe en mode protégé), puis **OS2KRNL** (le noyau 32 bits). Les trois sont écrits en Pascal dans le dossier `KERNEL` et compilés par OS2PC. Voir aussi la [vue d'ensemble de l'architecture](Architecture).

**Sur cette page :**

- [Noyau OS/2 32 bits et CD-ROM amorçable](#noyau-os2-32-bits-et-cd-rom-amorçable)
- [Multitâche et sessions](#multitâche-et-sessions)
- [Console série (COM1) : console série d'AWS EC2](#console-série-com1--console-série-daws-ec2)
- [Sécurité d'OS/2 (Ctrl+Alt+Suppr)](#sécurité-dos2-ctrlaltsuppr)
- [Écran de démarrage graphique](#écran-de-démarrage-graphique)
- [Éditeur de ligne : complétion des noms par Tab (nouveau)](#éditeur-de-ligne--complétion-des-noms-par-tab-nouveau)
- [Initialisation des DLL et virgule flottante (corrigé)](#initialisation-des-dll-et-virgule-flottante-corrigé)
- [Débogage des programmes : KrnTaskCtl 60 à 72 (nouveau)](#débogage-des-programmes--krntaskctl-60-à-72-nouveau)
- [Débogage : état du coprocesseur d'un programme arrêté (nouveau)](#débogage--état-du-coprocesseur-dun-programme-arrêté-nouveau)

## Noyau OS/2 32 bits et CD-ROM amorçable


OS2-0 possède son propre noyau OS/2 32 bits écrit en Pascal. Comme sous OS/2, le démarrage se fait en trois fichiers, chacun écrit dans un seul fichier source Pascal (dossier <b>KERNEL</b>) :

<table>
	<tr><th>Fichier</th><th>Source</th><th>Description</th></tr>
	<tr><td><b>OS2BOOT</b></td><td>KERNEL/OS2BOOT.PAS</td><td>Secteur d'amorce du CD-ROM (El Torito sans émulation, mode réel 8086) : lit le système de fichiers ISO 9660 par l'INT 13h étendue et charge OS2LDR en 2000:0000.</td></tr>
	<tr><td><b>OS2LDR</b></td><td>KERNEL/OS2LDR.PAS</td><td>Chargeur 16 bits : charge l'image PE du noyau à 1 Mo (INT 15h/87h), relève la carte mémoire (E820h), active la ligne A20, installe une GDT plate et passe en mode protégé.</td></tr>
	<tr><td><b>OS2KRNL</b></td><td>KERNEL/OS2KRNL.PAS</td><td>Noyau 32 bits (80386, mode protégé) : console VGA, IDT, exceptions (écran TRAP), PIC, minuterie, clavier, souris PS/2, tas, pagination, pilote ATAPI, disques durs IDE, ISO 9660 et disque virtuel en mémoire, systèmes de fichiers installables (IFS=), couche API DOSCALLS, chargeur de programmes PE et processus, lecture de CONFIG.SYS et lancement du PROTSHELL (<b>PMSHELL.EXE</b>, le bureau ; CMD.EXE par défaut), Ctrl+Alt+Suppr (signalé au bureau, sinon redémarrage), appel du BIOS en mode réel (KERNEL/BIOSCALL.ASM), modes VESA (KrnVideo), lecteur de disquettes A: (FAT12) et machine virtuelle DOS (mode V86, TSS, LDT : sessions DOS).</td></tr>
</table>

<img width="720" height="400" alt="OS/2-0 : CMD.EXE sous le noyau OS2KRNL" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OS2-0.png" />

<b>Nouveau : commandes ATAPI (MMC) des programmes.</b> <code>KrnDiskCtl</code> <b>23</b> décrit les lecteurs ATAPI de CD/DVD (IDE en PIO et SATA AHCI ; <code>p1 = -1</code> rend 4D4D4300h + leur nombre) et <b>24</b> envoie une commande ATAPI de 12 octets à l'un d'eux, avec ses données (lecture ou écriture) et l'état de détection (clé, ASC, ASCQ) : c'est ce qu'utilise le [Graveur CD/DVD](Programmes-Multimédia#graveur-cddvd-graveurpas) pour lire, graver, copier et effacer les disques (fonctions <code>MmcInfo</code> et <code>MmcPass</code> du noyau).

## Multitâche et sessions


Le noyau <b>OS2KRNL</b> est multitâche : chaque fil d'exécution est une tâche (la tâche 0 est le noyau lui-même), avec sa propre pile ; <code>CtxSwitch</code> passe de l'une à l'autre en sauvant les registres et les drapeaux. Une attente (clavier, <code>DosSleep</code>, sémaphore, fin d'un processus...) cède le processeur aux autres tâches, et le processeur s'arrête (<code>HLT</code>) quand toutes attendent. La minuterie (100 Hz) interrompt toutes les 30 ms une tâche qui exécute le code de son programme (fenêtre 00400000h-007FFFFFh) ; le noyau et les DLL, dont les données sont globales et partagées, ne sont jamais interrompus au milieu d'un appel, et un programme de Presentation Manager (dont PMWIN.DLL appelle les procédures de fenêtre) cède la main en attendant ses messages. <code>CreateProcessA</code> est asynchrone ; <code>DosExecPgm</code> attend la fin de l'enfant en <code>EXEC_SYNC</code>, la laisse à <code>DosWaitChild</code> en <code>EXEC_ASYNC</code> ou le détache (<code>EXEC_BACKGROUND</code>) ; <code>DosCreateThread</code> crée un vrai fil. La mémoire physique des processus est allouée par blocs et rendue à leur fin, quel que soit l'ordre ; le noyau gère 64 processus et 128 tâches.

Chaque <b>session</b> a son écran (tampon vidéo logique de 32 Ko), sa console (curseur, attribut, lignes réservées) et sa file du clavier. La table des pages des 4 premiers Mo est propre à chaque session : la session au premier plan voit le VGA en 000A0000h et 000B8000h, les autres écrivent dans leur tampon (les programmes, VIOCALLS et la console du noyau n'ont pas à le savoir). Les ports du VGA ne sont programmés que pour la session au premier plan (VIOCALLS, PMWIN et PMGPI le vérifient). <b>Alt+Échap</b> passe à la session suivante, <b>Ctrl+Échap</b> revient à Presentation Manager (puis, sur le bureau, ouvre la liste des fenêtres) et <b>Ctrl+Alt+Suppr</b> ouvre la boîte <a href="#sécurité-dos2-ctrlaltsuppr">Sécurité d'OS/2</a> du bureau (sans bureau, il redémarre l'ordinateur). Les programmes de Presentation Manager partagent la session de PM (écran graphique, créée par le premier) ; un programme de PM lancé depuis une invite de commandes rejoint cette session, mais sa sortie standard reste dans la console de l'invite. Quand le dernier processus d'une session se termine, la session disparaît et l'écran revient à la session d'où elle a été lancée. <code>KrnTaskCtl</code> et <code>KrnSesCtl</code> (exportés par le noyau) servent DOSCALLS, PMWIN, VIOCALLS et le bureau.

<b>Nouveau (presse-papiers du système, partie 6a).</b> Le noyau garde un texte de 32 Ko commun à tout le système (<code>KrnTaskCtl</code> 140 : remplacer, 141 : lire, 142 : version), que PMWIN tient égal au presse-papiers de Presentation Manager et à celui de l'hôte VirtualBox. Dans une session plein écran en mode texte, <b>Maj+Inser</b> colle ce texte comme s'il était tapé, et <b>Ctrl+Inser</b> passe en mode de marquage (rectangle en vidéo inverse, Entrée copie, Échap abandonne). Pour dessiner dans l'écran de la session au premier plan depuis l'interruption du clavier, le noyau met sa propre table de pages dans le répertoire le temps du dessin, parce que la tâche interrompue peut être d'une autre session. Détails : [Presse-papiers du système](Compatibilité-et-virtualisation#presse-papiers-du-système--plein-écran-fenêtre-os2-bash-bloc-notes).

<b>Nouveau (hôtes 16 bits de WIN-OS/2, partie 13g).</b> Un exécutable NE de Windows 3.x est reconnu par <code>LoadProgram</code> (<code>W16IsWin</code>) et confié à <code>WINOS2.EXE</code> (<code>W16Launch</code>) ; la fin d'une tâche NE passe par <code>W16Kill</code>. <code>KrnTaskCtl</code> 220 à 227 donnent à WIN-OS/2 le mécanisme des programmes Windows 16 bits : 220 portes d'appel et souches, 221/222/223 sélecteurs de la LDT (allouer, libérer, régler), 224 appel de code 16 bits à l'anneau 3, 225/226 marque et déroulement (rappels imbriqués), 227 session WIN-OS/2 commune (1 inscrire, 2 confier, 3 prendre). Une faute de l'anneau 3 est renvoyée au processus WINOS2, qui n'arrête que la tâche fautive. <b>Corrigé</b> en même temps : les souches construites par <code>W16BuildStubs</code> (1 096 octets) dépassaient le bloc réservé (1 024) et écrasaient l'en-tête du bloc suivant du tas du noyau ; le bloc fait maintenant 4 096 octets (<code>W16StubMax</code>), avec un message au journal s'il devenait trop petit. Détails : [Programmes Windows 3.x](Compatibilité-et-virtualisation#programmes-windows-3x-ne--win-os2).

<b>Corrigé (relâchements des touches en plein écran).</b> Une session plein écran peut demander au noyau les relâchements des touches et les changements d'état des touches Maj, Ctrl et Alt (<code>KrnKbdCtl</code> 2 : c'est le cas de l'Atari ST et de l'Amiga plein écran). L'interruption du clavier (<code>KbdScanIn</code>) lisait ce réglage dans <code>KbdMode</code>, celui de la session de la tâche interrompue. Si la frappe tombait pendant qu'une tâche d'une autre session s'exécutait (Presentation Manager, une invite de commandes), le relâchement était jeté, alors que l'appui allait bien à la session au premier plan. La touche restait donc enfoncée pour l'émulateur. Le noyau lit maintenant le mode de la session au premier plan (<code>FgKbdMode</code> : <code>SKbdMode[FgSess]</code> quand elle n'est pas la session courante). Détails et essai : [Atari ST](Programmes-Système#atari-st-appsataristpas).

<b>Nouveau (Ctrl+C et Ctrl+Break, <code>KrnKbdCtl 11</code>).</b> L'interruption du clavier (<code>KbdScanIn</code>) note un appui sur Ctrl+C ou sur Ctrl+Break (Ctrl+Pause, E0h 46h), sans Alt, pour la session au premier plan (<code>KbdBrk[FgSess]</code>). La touche suit ensuite son chemin habituel : Ctrl+C reste disponible pour les programmes. <code>KrnKbdCtl(11, 0)</code> rend 1 si la session de l'appelant a reçu un tel appui depuis le dernier appel, et remet l'indicateur à 0 ; <code>KrnKbdCtl(11, 1)</code> le remet seulement à 0. CMD.EXE s'en sert pour interrompre DIR et TYPE ([Commandes](Commandes#cmdexe-en-plein-écran--défilement-scintillement-et-ctrlc-corrigé)).

<b>Corrigé (défilement sans écran vide).</b> <code>ScrollConsoleScreenBufferA</code> effaçait tout le rectangle source dans la mémoire vidéo avant d'y recopier les lignes déplacées : l'écran plein écran se vidait un instant à chaque ligne qui défilait (DIR dans CMD.EXE, surtout sous VirtualBox). Seules les cellules que la destination ne recouvre pas sont maintenant effacées, et chaque ligne entière est recopiée d'un seul <code>MoveMem</code>.

## Console série (COM1) : console série d'AWS EC2


Pour faire fonctionner OS2-Zero dans une instance <b>EC2 d'Amazon</b> sans ouvrir aucun port réseau, le noyau contient un <b>pilote du port série</b> COM1 (3F8h, IRQ 4, 115200 bauds, 8N1) qui sert de console : on se connecte par la <b>console série EC2</b> (EC2 Serial Console : console dans le navigateur, ou <code>ssh</code> vers <code>serial-console.ec2-instance-connect.&lt;région&gt;.aws</code>), ou par n'importe quel terminal VT100, xterm ou PuTTY relié à COM1 (sous QEMU : <code>-serial tcp:127.0.0.1:4555,server=on,wait=off</code> puis <code>telnet 127.0.0.1 4555</code>, ou <code>-serial stdio</code>).

<ul>
	<li><b>Seulement si le port est utilisé</b> : rien ne démarre tant que personne n'écrit sur le port. À la <b>première touche reçue</b> (cette touche n'est pas transmise), le noyau ouvre une session « Console série (COM1) » avec <b>CMD.EXE</b> et écrit un message d'accueil ; <code>EXIT</code> ferme la console (« Console série fermée »), une autre touche en rouvre une. La session tourne en arrière-plan : le bureau de Presentation Manager reste à l'écran et n'est pas dérangé.</li>
	<li><b>Aucun ralentissement</b> : l'ancien journal série attendait le port à chaque caractère (87 µs par caractère à 115200 bauds : un DIR de 2000 caractères bloquait le système 0,17 s, et un port qui ne suivait plus pouvait le figer). L'émission passe maintenant par un tampon circulaire de 16 Ko que l'interruption « registre d'émission vide » du 16550 vide par paquets de 16 octets (FIFO) ; la réception range les octets dans un tampon de 1 Ko et ne fait rien d'autre. La tâche du noyau ne regarde que deux variables tant que rien n'arrive. Un terminal qui ne lit plus (port bloqué) ne bloque pas le système : quand le tampon est plein, les octets sont perdus sans attente jusqu'à ce que le port reprenne. Si l'IRQ 4 n'arrive jamais (port sans interruption), le noyau revient tout seul à l'écriture directe.</li>
	<li><b>Terminal</b> : la sortie de la session (et les messages du noyau) part en <b>UTF-8</b> (page de code 850 convertie : é, è, à, ç...) ; l'édition de ligne de CMD est renvoyée au terminal (seule la partie changée de la ligne, retour arrière, Suppr, Début, Fin, flèches gauche et droite, historique par flèches haut et bas) ; les touches reçues sont décodées : Entrée (CR, LF ou CR LF), Retour arrière (BS ou DEL), Tab, Échap, Ctrl+lettre, flèches, Début, Fin, Inser, Suppr, Pg préc, Pg suiv (séquences VT100/xterm <code>ESC [ ...</code> et <code>ESC O ...</code>), F1 à F12, caractères accentués en UTF-8. Couleurs de SetConsoleTextAttribute en séquences ANSI, effacement de l'écran (CLS) et de la fin de ligne, déplacements du curseur.</li>
	<li><b>CONFIG.SYS</b> : <code>SET SERIALCONSOLE=NON</code> (ou OFF) : le port ne sert qu'au journal, la réception est ignorée.</li>
	<li>Essais (QEMU, sans fenêtre) : ouverture à la première touche, <code>VER</code>, flèches (<code>echo abc</code>, deux fois gauche, <code>X</code> → <code>aXbc</code>), Retour arrière, UTF-8 (<code>echo été</code>), <code>DIR C:\</code> (11 Ko), <code>EXIT</code> puis réouverture ; terminal qui ne lit plus pendant 12 DIR (tube de 64 Ko plein) : le système continue et répond aussitôt à la reprise.</li>
</ul>

Limite : les programmes plein écran qui écrivent directement dans la mémoire vidéo (Crt, VIOCALLS) ne sont pas recopiés sur le terminal ; la console série est faite pour l'invite de commandes et les commandes en mode ligne.

## Sécurité d'OS/2 (Ctrl+Alt+Suppr)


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

<img width="640" height="480" alt="OS/2-0 : Ctrl+Alt+Suppr, Sécurité d'OS/2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SECURITE.png" />
<img width="640" height="480" alt="OS/2-0 : ordinateur verrouillé" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VERROUILLE.png" />

## Écran de démarrage graphique


Au démarrage du disque dur, les messages du noyau ne défilent plus à la console : OS2KRNL passe aussitôt en 640 × 480 × 16 couleurs (mode 12h du BIOS) et montre la boîte <b>Démarrage d'OS/2-0</b>, avec le logo d'OS/2 Zero, la liste des étapes et une progression faite de cercles. Chaque étape terminée est cochée en vert, une flèche et le gras désignent l'étape en cours, et les cercles se remplissent d'une étape à l'autre, ainsi qu'à chaque module (DLL, pilote IFS) chargé. La boîte reste à l'écran jusqu'à ce que Presentation Manager le prenne.

<img width="640" height="480" alt="OS/2-0 : l'écran de démarrage (logo, étapes cochées, progression en cercles)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DEMARRAGE.png" />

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

<img width="640" height="480" alt="OS/2-0 : onglet Langue du carnet Système - Paramètres" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/LANGUE.png" />

Le CD-ROM amorçable <b>IMAGE/OS2CD.ISO</b> contient OS2BOOT, OS2LDR, OS2KRNL, CONFIG.SYS, DOSCALLS.DLL, FKA.DLL, HPFS.IFS, VIOCALLS.DLL, MOUCALLS.DLL, NLS.DLL, KBDCALLS.DLL, MONCALLS.DLL, MSG.DLL, NAMPIPES.DLL, SESMGR.DLL, QUECALLS.DLL, SPOOLCP.DLL, RMINFO.DLL, OS2SM.DLL, HELPMGR.DLL, LIBUNI.DLL, PMDRAG.DLL, PMWIN.DLL, PMGPI.DLL, PMMERGE.DLL, PMPIC.DLL, PMSHAPI.DLL, PMSPL.DLL, PMVIOP.DLL, API16.DLL, PMWP.DLL, PMCTLS.DLL, MDM.DLL, SBAUDIO.DLL, ICHAUDIO.DLL, ESAUDIO.DLL, VBOXGST.DLL, VMWTOOLS.DLL, TCPIP32.DLL, TLS32.DLL, NTFS.IFS, FAT32.IFS, E1000.DLL, PCNET.DLL, ENA.DLL, XENNET.DLL, GAMEPAD.DLL, CMD.EXE, MANETTE.EXE, PMSHELL.EXE, LAUNCHPD.EXE, INSTALL.EXE, KLONDIKE.EXE, ECHECS.EXE, MAHJONGG.EXE, DIGAUDIO.EXE, MP3PLAY.EXE, ASTROMAN.EXE, REVES.EXE, REVE.TXT, ASTRO.EXE, SIMUPLAN.EXE, CS3DA.EXE, HUMAN.C3D, PHYSIO.CFG, ELEMENTS.EXE, CHEMDRAW.EXE, DEVMGR.EXE, TASKMGR.EXE, BROWSER.EXE, IFCONFIG.EXE, IPCONFIG.EXE, PING.EXE, HOST.EXE, WGET.EXE, CURL.EXE, DEMARRE.WAV, CLOCHE.WAV, AURORE.MP3, TESTDOS.EXE, TESTFKA.EXE, TESTHPFS.EXE, TESTVIO.EXE, TESTMOU.EXE, TESTNLS.EXE, TESTKBD.EXE, TESTMON.EXE, TESTMSG.EXE, TESTNMP.EXE, TESTSES.EXE, TESTQUE.EXE, TESTPFS.EXE, TESTRM.EXE, TESTSM.EXE, TESTHLP.EXE, TESTUNI.EXE, TESTDRG.EXE, TESTWIN.EXE, TESTGPI.EXE, TESTMRG.EXE, TESTPIC.EXE, TESTSHA.EXE, TESTSPL.EXE, TESTVIOP.EXE, TESTMDM.EXE, TESTVDM.EXE et les commandes du dépôt compilées avec OS2PC. Il se fabrique avec <b>TOOLS/MAKEISO.PAS</b> (ISO 9660 + El Torito) ; le script <b>KERNEL/BUILD.sh</b> (ou <b>KERNEL/BUILD.BAT</b>) reconstruit le tout :

<pre>KERNEL/BUILD.sh
qemu-system-i386 -m 64 -cdrom IMAGE/OS2CD.ISO -boot d</pre>

Le même script fabrique aussi le CD-ROM d'installation <b>IMAGE/OS2INST.ISO</b>.

Pour essayer HPFS sur un disque dur, ajouter une image disque dont une partition est de type 07h (<code>-hda disque.img</code>) : formatée HPFS, elle devient l'unité D: (le disque virtuel passe à E:).

Voir <a href="https://github.com/gladir/OS2-0/blob/main/IMAGE/LISEZMOI.TXT">IMAGE/LISEZMOI.TXT</a> pour les détails (carte mémoire, CONFIG.SYS, limites).

## Éditeur de ligne : complétion des noms par Tab (nouveau)

<b>Nouveau (partie 6).</b> L'éditeur de ligne du noyau (<code>ReadLine</code>) lit les lignes tapées au clavier en plein écran, dans une fenêtre OS/2 et sur la console série. Il gère l'édition, l'historique (KEYS) et F3. Il complète maintenant les noms de fichiers et de répertoires par <b>Tab</b> et <b>Maj+Tab</b>, mais seulement pour un processus qui l'a demandé par <b>KrnTaskCtl 124</b> (P1 = 1 oui, 0 non, autre valeur : lire ; le réglage est le champ <code>TabComp</code> du processus, faux à sa création). CMD.EXE le demande pour son invite ; les autres programmes gardent l'ancien comportement (Tab ignoré).

Les candidats viennent de <code>TabNext</code> (partie 11), qui passe par FindFirstFileA, FindNextFileA et FindClose ; ils viennent donc aussi bien du CD-ROM et du disque virtuel que des FSD. L'ordre est alphabétique, sans tenir compte de la casse. Le noyau ne garde pas de liste : il refait la recherche à chaque Tab et prend le nom qui suit le précédent. Maj+Tab est reconnu par le code 0Fh sans caractère (fenêtre OS/2) ou par Tab avec Maj enfoncé (plein écran : <code>KbdLastXt</code>, état des touches de la dernière frappe rendue par <code>GetKey</code>). Description complète : [Complétion des noms par Tab](Commandes#complétion-des-noms-par-tab-dans-cmdexe-nouveau).

## Initialisation des DLL et virgule flottante (corrigé)

<b>Corrigé (partie 13, <code>CallEntry</code>).</b> ZeroCode s'arrêtait sur <b>SYS3175 ... TRAP 0010</b> (erreur de virgule flottante, EIP dans la zone des DLL) quand on téléchargeait un modèle local, sur un vrai processeur ou sous VirtualBox. La pile d'appels (<code>_TPF_CALLENTRY</code>, puis <code>_TPF_LOADMODULE</code> juste après l'appel de <code>CallEntry</code>) montrait que la faute se produisait dans le <b>code d'initialisation d'une DLL</b> : celle du pilote réseau (E1000.DLL, PCNET.DLL...), chargée au premier accès au réseau par le fil de travail de ZeroCode.

Cause : un fil créé par <code>DosCreateThread</code> commence avec l'état x87 de <code>FNINIT</code> (mot de contrôle 037Fh, toutes les exceptions masquées). Ses calculs laissent donc des indicateurs d'exception <b>en attente</b> sans faute (division par zéro, débordement...). Or le code d'entrée d'une DLL produite par OS2PC charge le mot de contrôle 1332h, qui démasque les exceptions IE, ZE et OE. L'indicateur en attente devient alors une faute #MF à l'instruction x87 suivante, dans la DLL. De plus, le fil gardait ensuite ce mot de contrôle.

Correction : <code>CallEntry</code> garde l'environnement x87 du fil (<code>FNSTENV</code>, sur la pile), efface les indicateurs (<code>FNCLEX</code>) avant d'appeler l'entrée de la DLL, puis rend l'environnement (<code>FNCLEX</code>, <code>FLDENV</code>). L'initialisation d'une DLL ne dépend plus des calculs du fil qui la charge, et elle ne change plus son mot de contrôle. Cela vaut pour les DLL importées au chargement d'un programme comme pour <code>DosLoadModule</code>.

Essais : QEMU sans KVM ne lève pas ces exceptions x87 ; la faute ne s'y reproduit donc pas. Le mécanisme a été vérifié sur le processeur de la machine de construction, avec un petit programme de Free Pascal qui fait la même suite d'instructions : sans la correction, erreur 208 ; avec la correction (FNSTENV, FNCLEX, FLDENV), pas de faute et le mot de contrôle du fil est rendu. Avec le noyau corrigé, OS2-Zero démarre dans QEMU, et ZeroCode charge E1000.DLL, liste les fichiers d'un dépôt Hugging Face, télécharge le modèle de 100 Mo et le charge (voir [ZeroCode](Programmes-Developer-Kit#zerocode-appszerocodepas)).

## Débogage des programmes : KrnTaskCtl 60 à 72 (nouveau)


Les débogueurs d'OS2-Zero, <a href="Programmes-Developer-Kit#os2-zero-debugger-appsos2dbgpas">OS2-Zero Debugger</a> (OS2DBG) et <a href="Programmes-Developer-Kit#zero-codeview-cvpas">Zero CodeView</a> (CV), passent par la fonction <code>KrnDebug</code> du noyau, appelée par <code>KrnTaskCtl</code> 60 à 71 (DOSCALLS s'en sert pour <code>DosExecPgm</code> avec <code>EXEC_TRACE</code>) : 60 armer (le prochain processus lancé par l'appelant est débogué), 61 état (s'exécute, arrêté avec l'événement : point d'entrée, pas, point d'arrêt, exception ; terminé avec le code de sortie), 62 et 63 lire et changer les registres, 64 et 65 lire et écrire la mémoire du programme, 66 reprendre (en pas à pas ou non), 67 arrêter, 68 terminer, 69 informations (entrée, base, taille, LX), 70 point d'arrêt matériel temporaire (DR0, DR7) pour une DLL partagée.

<b>Nouveau : <code>KrnTaskCtl</code> 71</b> (P1 : processus débogué, P2 : tampon de 108 octets) copie l'<b>état du coprocesseur</b> du fil arrêté : les 108 octets de <code>FNSAVE</code> (mots de commande, d'état et des étiquettes, pointeurs d'instruction et d'opérande, ST(0) à ST(7)) que le changement de tâche (<code>CtxSwitch</code>) a rangés en haut de la pile du fil (<code>TkEsp</code>) quand il a cédé le processeur. Le fil doit être arrêté par le débogueur (état 3) ; sinon le résultat est -1. La fenêtre 8087 de Zero CodeView s'en sert ; essai (QEMU) : sur l'instruction <code>FSQRT</code> de l'exemple CVDEMO, ST(0) vaut 285, puis 16.8819 après un pas.

## Débogage : état du coprocesseur d'un programme arrêté (nouveau)

<b>Note</b> : Zero CodeView et Zero Turbo Debugger ont été écrits en même temps et ont tous deux ajouté l'opération 71 ; le noyau n'en garde qu'une, commune aux deux (lecture de la zone <code>FNSAVE</code> du fil arrêté, refusée tant que ce fil n'a pas cédé le processeur), et 72 (écriture) vient de Zero Turbo Debugger. Les deux débogueurs ont été essayés avec ce noyau dans QEMU : <code>CV /TEST</code> 44 essais réussis, <code>TD /TEST</code> 35 essais réussis, aucun échec.

Le débogage du noyau (<code>KrnDebug</code>, appelé par <code>KrnTaskCtl</code> 60 à 72) a deux opérations de plus, ajoutées pour la fenêtre Coprocesseur de [Zero Turbo Debugger](Programmes-Developer-Kit#zero-turbo-debugger-tdpas) : <b>71</b> lit et <b>72</b> écrit l'état x87 (zone <code>FNSAVE</code> de 108 octets : mots de contrôle, d'état et d'étiquettes, adresses de l'instruction et de la donnée, ST(0) à ST(7)) du fil arrêté du programme débogué. <code>CtxSwitch</code> sauve cette zone sur la pile du fil quand il le quitte (à l'adresse <code>TkEsp</code>, sous les registres de <code>PUSHAD</code> et les drapeaux) : le noyau la copie depuis ou vers la fenêtre de 4 Mo du programme (<code>DbgCopy</code>), seulement si le fil est arrêté (état 3), et rend 108. Les opérations 60 à 70 ne changent pas. Essai : <code>TD /TEST</code> lit par 71 le mot de contrôle 1332h que le runtime d'OS2PC charge dans le programme.
