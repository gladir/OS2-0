OS2-Zero suit l'organisation d'OS/2 Warp : un noyau 32 bits, des bibliothèques dynamiques (DLL) qui offrent l'API d'OS/2, Presentation Manager et le bureau Workplace Shell. Cette page en donne la vue d'ensemble ; chaque partie a ensuite sa propre page.

## Les couches du système

```
+---------------------------------------------------------------------------+
|  Programmes : CMD.EXE et les commandes, PMSHELL.EXE (bureau), applications |
|  et jeux de Presentation Manager, serveurs ; programmes LX, NE et DOS      |
|  (fenêtre de 4 Mo par processus, liés à 00400000h)                         |
+---------------------------------------------------------------------------+
|  DLL partagées (00800000h à 00FFFFFFh)                                     |
|  DOSCALLS  VIOCALLS  KBDCALLS  MOUCALLS  SESMGR  NLS  MSG  NAMPIPES ...    |
|  PMWIN  PMGPI  PMMERGE  PMDRAG  PMSPL  PMVIOP  HELPMGR ...                 |
|  TCPIP32  TLS32  MDM  GAMEPAD  CAMERA  OPENGL  API16 ...                   |
|  FSD (IFS=) : HPFS.IFS  NTFS.IFS  FAT32.IFS  SMB.IFS  VBOXSF.IFS           |
+---------------------------------------------------------------------------+
|  Noyau OS2KRNL (anneau 0), exporté sous le nom DOSCALLS.DLL :              |
|  mémoire et pagination, tâches et sessions (100 Hz), chargeurs PE, LX, NE, |
|  machine virtuelle DOS (V86), routeur IFS, disques, console, COM1,         |
|  virtualisation (AMD-V, Intel VT-x)                                        |
+---------------------------------------------------------------------------+
|  Amorçage : BIOS -> OS2BOOT (CD-ROM, El Torito) ou HDBOOT (MBR)            |
|             -> OS2LDR (16 -> 32 bits) -> OS2KRNL                           |
+---------------------------------------------------------------------------+
|  Matériel : processeur 80386 et plus, IDE/ATAPI, disquette, clavier,       |
|  souris PS/2, VGA/VESA, cartes son, cartes réseau, USB par le BIOS         |
+---------------------------------------------------------------------------+
```

## Points essentiels

- **Un seul langage.** Tout est écrit en Pascal et compilé par [OS2PC](Construction) : l'amorce (`-COS2BOOT`), le chargeur (`-COS2LDR`), le noyau (`-COS2KRNL`), les DLL (`Library`) et les programmes (`-COS2`, `-COS2LX`, `-CD` pour MS-DOS).
- **Anneau 0 et appels directs.** Les programmes et les DLL s'exécutent en anneau 0 ; il n'y a pas d'interruption pour les appels système : le chargeur écrit dans la table d'importation (IAT) l'adresse des fonctions exportées. Le noyau exporte ses fonctions (noms Win32, `Krn*` et `FSH_*`) sous le nom `DOSCALLS.DLL` ; les fonctions `Dos*` d'OS/2 sont dans `DLL/DOSCALLS.PAS`.
- **Mémoire.** Les exécutables sont des PE produits par OS2PC, liés à `00400000h` (fenêtre de 4 Mo par processus, PDE 1) ; les DLL sont placées entre `00800000h` et `00FFFFFFh` (base préférée par `{$IMAGEBASE}`, sinon relogées).
- **Tâches.** Préemption à 100 Hz, tranches de 30 ms, jusqu'à 64 processus, 128 tâches (fils d'exécution) et 16 sessions (écran et clavier). Les programmes de Presentation Manager, eux, partagent la session PM de façon coopérative.
- **Multiprocesseur.** Le noyau trouve jusqu'à 16 processeurs (ACPI MADT, sinon table MP) et démarre les autres cœurs ; il reste lui-même sur le processeur 0, et un programme interrompu dans son propre code continue sur un processeur libre jusqu'à son prochain appel du système (`SMP=`, `CPUS=` ; voir [Multiprocesseur (SMP)](Amorce-et-noyau#multiprocesseur-smp--détection-des-processeurs-démarrage-des-ap-et-calcul-en-parallèle-nouveau-demande-398)).
- **Formats de programmes.** Le noyau charge les PE d'OS2PC, les LX d'OS/2 2.x et Warp, les NE 16 bits d'OS/2 1.x (par `API16.DLL`), les NE de Windows 3.x (confiés à `WINOS2.EXE`, WIN-OS/2), les programmes MS-DOS (machine virtuelle 8086) et les programmes compressés OS2Z.
- **Fichiers.** Un routeur IFS dans le noyau et jusqu'à 8 FSD chargés par `IFS=` dans `CONFIG.SYS` : HPFS (par défaut), NTFS, FAT12/16/32, SMB (lecteurs réseau), VBOXSF (dossiers partagés de VirtualBox) ; ISO 9660 et la disquette sont lus par le noyau.
- **Réseau.** `TCPIP32.DLL` (TCP, UDP, DHCP, DNS, sockets) ; les pilotes de cartes réseau sont **scrutés** (sans IRQ) par une seule entrée `NETREQUEST` ; `TLS32.DLL` pour TLS 1.3.

## Le noyau en parties

Le noyau (`KERNEL/OS2KRNL.PAS`, un seul fichier de près de 28 000 lignes) est découpé en « Parties » numérotées :

| Partie | Contenu |
|---|---|
| 1 à 3 | Constantes et variables, utilitaires, console VGA texte et port série COM1 |
| 4 à 6c | GDT, IDT, exceptions, PIC ; minuterie et horloge ; clavier et éditeur de ligne ; souris PS/2 ; imprimante |
| 4b | Multiprocesseur (SMP) : détection des processeurs (ACPI MADT, table MP), démarrage des AP (INIT-SIPI-SIPI), programmes confiés aux AP et repris par le processeur 0 (demande 398) |
| 7 et 8 | Tas du noyau, mémoire physique et pagination |
| 9 à 10b | Pilote ATAPI, disques durs IDE et disque virtuel, ISO 9660, lecteur de disquettes |
| 11 et 11b | Handles, chemins, répertoire courant ; routeur des systèmes de fichiers installables (IFS) |
| 12 | Couche API exportée sous le nom DOSCALLS.DLL |
| 13 à 13h | Chargeur PE et processus ; machine virtuelle DOS ; chargeur LX ; programmes NE 16 bits ; virtualisation matérielle ; programmes compressés ; hôtes 16 bits de WIN-OS/2 (programmes Windows 3.x) ; programmes Linux (ELF, confiés à ELFRUN.EXE) ; programmes macOS (Mach-O x86-64 et arm64, confiés à MACHORUN.EXE) |
| 14 | Démarrage du système (lecture de CONFIG.SYS, pages de codes, pilotes, IFS, lancement du shell) |
| 25 | Écran de démarrage graphique |

## Les pages de l'architecture

- [Amorce et noyau](Amorce-et-noyau)
- [Systèmes de fichiers](Systèmes-de-fichiers)
- [Bibliothèques du système](Bibliothèques-du-système)
- [Presentation Manager](Presentation-Manager)
- [Workplace Shell](Workplace-Shell)
- [Réseau](Réseau)
- [Matériel et multimédia](Matériel-et-multimédia)
- [Compatibilité et virtualisation](Compatibilité-et-virtualisation)

L'application **Architecture** (`APPS/ARCHITEC.PAS`, dossier Système OS2-Zero) dessine 29 schémas relevés dans le code source ; elle est décrite ci-dessous.

## Système OS2-Zero : Architecture (APPS/ARCHITEC.PAS)


Le dossier du bureau autrefois appelé « Système OS/2 » s'appelle maintenant <b>Système OS2-Zero</b> (icône du bureau, titre du dossier, LaunchPad, objet <code>&lt;WP_OS2SYS&gt;</code> de PMWP.DLL). Il contient <b>Architecture</b> (ARCHITEC.EXE, icône d'un plan bleu à quatre couches), une application Presentation Manager écrite dans un seul fichier Pascal qui explique comment OS2-Zero est construit et par où passent les données. Les faits des schémas sont relevés dans le code source (noyau, DLL, INSTALL.PAS, OS2PC) : numéros d'interruption, adresses, structures sur disque, noms de fonctions, limites.
<ul>
	<li><b>Fenêtre</b> à menus déroulants d'OS/2, avec une coche devant le schéma montré et une ligne d'état (menu, nom du schéma, numéro sur 29). Au démarrage, la <b>vue d'ensemble</b> : programmes, DLL partagées (00800000h à 00FFFFFFh), noyau OS2KRNL en anneau 0 (chargeurs, tâches, mémoire, disques et IFS, VDM), amorçage et matériel.</li>
	<li><b>Noyau</b> : Amorçage (BIOS, OS2BOOT ou MBR HDBOOT, OS2LDR, puis l'initialisation du noyau en treize étapes, dans l'ordre du code) ; Mémoire et protection (carte de la mémoire, GDT, IDT, pagination PSE, PDE 0 et PDE 1, allocateurs) ; Tâches et sessions (limites, préemption à 100 Hz, CtxSwitch, sessions, sémaphores) ; Appels système (liens directs de l'IAT sans interruption, KrnTaskCtl, KrnSesCtl, KrnDiskCtl, KrnVideo...) ; Pilotes et BIOS (IRQ, stockage, BIOSCALL en mode réel, VBE) ; Exceptions et SYS3175.</li>
	<li><b>DLL</b> : Couches des DLL (bases, nombres d'exportations, dépendances) ; Chargement d'un module (LoadModule en treize étapes, talons d'OS2PC) ; Presentation Manager (de l'IRQ du clavier ou de la souris au WM_CHAR, de WinBeginPaint à l'écran) ; Son (MDM.DLL : mélangeur, égaliseur, sons du système, schéma 27).</li>
	<li><b>Systèmes de fichiers</b> : FAT16 (la FAT12/FAT16 de la disquette A:, lue par le noyau seulement, sans écriture ; les partitions FAT du disque dur passent par FAT32.IFS), HPFS (secteurs 0 à 52+, fnode, dnode, chemin d'une lecture jusqu'à FSH_DoVolIO), NTFS (secteur d'amorce, enregistrements FILE, listes de segments, formatage NTFS 3.1), Routeur IFS (IFS= de CONFIG.SYS, tables du noyau, FSD locaux et distants).</li>
	<li><b>Applications</b> : Application DOS (machine virtuelle 8086, moniteur V86, BIOS, DOS, XMS, EMS, DPMI) ; Application OS/2 32 bits (de DosExecPgm à la boucle de messages) ; Application OS/2 1.x (NE 16 bits, porte d'appel LDT, API16.DLL) ; Programmes compressés (format OS2Z de MKZEXE, décompression par le noyau, voir plus bas) ; Application Windows 3.x (WIN-OS/2, schéma 26) ; Application Linux (ELF, couche ELFRUN.EXE) et macOS (Mach-O x86-64 et arm64, couche MACHORUN.EXE), schéma 28.</li>
	<li><b>Serveur</b> : Pile TCP/IP (TCPIP32.DLL, sockets, TCP, pilotes réseau scrutés) et Services réseau (WEBSRV, SSHSRV, RDPSRV et ZeroSMB vus par le système : RUN=, mémoire partagée, pseudo-terminaux, capture de l'écran, partages). Les protocoles de ces quatre serveurs restent dans leur propre menu Aide → Architecture. Nouveau : le schéma 19 a quatre colonnes ; la quatrième montre ZeroSMB (fil serveur, ports 445 et 139, SMB 2.0.2 à 3.1.1, partage → dossier par DOSCALLS et le routeur IFS, aucun partage sans compte) ; la boîte Serveurs de la vue d'ensemble cite aussi ZEROSMB.</li>
	<li><b>Jeux</b> : Architecture d'un jeu (minuterie, double tampon GpiDrawBits, sons par MDM.DLL) et Catalogue des 58 jeux avec leur origine ; <b>Aide</b> : Légende des schémas, À propos.</li>
	<li><b>Touches</b> : Pg préc et Pg suiv (ou les flèches gauche et droite) pour le schéma voisin, Début pour la vue d'ensemble, Fin pour le dernier schéma, F3 pour quitter. <code>ARCHITEC /VUE:n</code> ouvre directement le schéma n.</li>
	<li><b>Dessin</b> : chaque schéma est une suite de commandes texte (boîtes, zones, flèches, étapes numérotées) tracée dans une image de 632 × 420 points en mémoire, avec la police VGA 8 × 16 de VioGetFont, puis recopiée par GpiDrawBits : le changement de schéma est immédiat, même en VGA 16 couleurs.</li>
</ul>

Essai dans QEMU (disque construit par MIGTOOLS) : les 22 vues affichées l'une après l'autre (Pg suiv), les touches Début, Fin et flèches, <code>ARCHITEC /VUE:12</code> et <code>/VUE:15</code>, les menus avec la coche.

<b>Nouveau (schéma 5, demande 156).</b> Menu Noyau → <b>Appels système</b> : la case <code>KrnSesCtl</code> se termine par « 25-29 pseudo-terminaux, 30 terminal » : l'opération 30 rend 1 si la session de l'appelant a un terminal (pseudo-terminal de SSHSRV ou console série COM1), ce que North Commander demande pour choisir son mode texte en séquences ANSI.

<b>Nouveau (schémas 5 et serveurs, demande 249).</b> La case <code>KrnSesCtl</code> se termine maintenant par « 25-29 pty, 30 terminal, 31/32 VIO » : VIOCALLS signale au noyau chaque zone de l'écran écrite directement (31) et le curseur caché ou visible (32) ; le noyau les recopie sur le terminal de la session (SSH, console série) dans son écran secondaire. La case SSH (SSHSRV) du schéma des serveurs le dit aussi (« CMD.EXE ; VIO : KrnSesCtl 31/32 »). Voir [Amorce et noyau](Amorce-et-noyau#terminaux--écran-des-programmes-vio-et-touches-alt-krnsesctl-31-et-32-nouveau-demande-249).

<b>Nouveau (schémas 5 et serveurs, demande 258).</b> La case <code>KrnSesCtl</code> se termine maintenant par « 25-29 pty, 30-36 terminal VIO/souris » : 33 taille du terminal (donnée par SSHSRV), 34 taille de l'écran de la session (lue par VIOCALLS et MOUCALLS), 35 suivi de la souris du terminal, 36 événement de cette souris. La case SSH (SSHSRV) du schéma des serveurs dit « CMD.EXE ; VIO : KrnSesCtl 31-36 / taille, souris ». Voir [Amorce et noyau](Amorce-et-noyau#terminaux--taille-de-lécran-souris----et-curseur-krnsesctl-33-à-36-nouveau-demande-258).

<b>Nouveau (schéma 28, demande 230).</b> Menu Applications → <b>Application Linux (ELF)</b> : un programme Linux lié statiquement (ELF x86-64 ou i386, ex. DEV-COOLS\BINLINUX) lancé de CMD, de Bash, de North Commander, de l'Explorateur ou du bureau passe par <code>LoadProgram</code> (signature <code>7Fh 'ELF'</code>) → <code>ElfLaunch</code> (partie 13h) vers <code>ELFRUN.EXE</code> ; ELFRUN interprète le code x86-64 (segments sous 4 Go, brk, mmap, pile, pages à la demande, SSE, SSE2, x87) et traduit les appels système de Linux vers les fonctions du noyau (fichiers, mémoire, temps ; fork et execve imités à la manière de vfork vers DosExecPgm) ; signaux SIGFPE, SIGSEGV et SIGABRT avec une trame de Linux, code de sortie de exit_group, programme dynamique refusé (126). <code>KrnTaskCtl</code> 133 dit si l'entrée ou la sortie est redirigée (isatty). La vue d'ensemble (case Chargeurs : « NE, ELF Linux ») et le schéma 16 (étape 6 : « ELF -> ELFRUN ») le mentionnent aussi.

<img width="640" height="480" alt="OS2-Zero : Architecture, Applications → Application Linux (ELF) (schéma 28)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ARCHITEC_ELF.png" />

<b>Nouveau (schéma 28 complété, demande 240).</b> Le schéma 28 s'appelle maintenant <b>Applications Linux (ELF) et macOS (Mach-O)</b> : un programme macOS (Mach-O 64 bits x86-64 ou arm64, fichier universel) passe par <code>LoadProgram</code> (signature <code>CFFAEDFEh</code> ou <code>CAFEBABEh</code>) puis <code>MachoLaunch</code> (partie 13h), qui lance <code>MACHORUN.EXE</code> ; MACHORUN interprète le code (x86-64 comme ELFRUN, ou AArch64), traduit les appels système BSD de XNU (<code>SYSCALL 2000000h+n</code>, <code>SVC #80h</code>) et fournit lui-même la libSystem (cases en 7FFF0000h). Fautes avec les messages du shell de macOS.

<img width="640" height="480" alt="Architecture : schéma 28, applications Linux et macOS" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MACHO_ARCHITEC.png" />

<b>Complété (demande 262).</b> Dans le schéma 28, la boîte des appels système nomme aussi <code>SVC #0</code> (appels de Linux aarch64) et la dernière ligne rappelle que MACHORUN exécute les ELF aarch64 de Linux et d'Android (<code>MACHORUN programme</code> ; le chargeur du noyau confie toujours un ELF à ELFRUN).

<b>Nouveau (schéma 27, demande 174).</b> Menu DLL → <b>Son (MDM.DLL)</b> : les programmes qui jouent du son (MDMPLAY, MDMSTREAM, MCI), l'objet Son (SOUND.EXE : MDMMIXER, MDMSOUNDFILE, fenêtre /VOLUME du LaunchPad) et OS2.INI (<code>MMPM2_Son</code>, <code>MMPM2_AlarmSounds</code>) mènent aux données globales de MDM.DLL ; à chaque trame, PutDev applique le volume général, le son numérique, la balance et le volume du programme, superpose le son du système, passe l'égaliseur (dix cloches RBJ et la préamplification, Q28, EqRun) et écrit dans l'anneau de la carte ; en dessous, les sons du système (événements venus de PMWIN et de PMSHELL), l'hôte PMSHELL (<code>MDMMIXER</code> 11, <code>WM_SYSSOUND</code>) et la commande 9 MELANGEUR des pilotes. La case « Réseau et multimédia » du schéma 8 compte maintenant 18 exportations pour MDM.

<img width="640" height="480" alt="OS2-Zero : Architecture, DLL → Son (MDM.DLL) (schéma 27)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ARCHITEC_SON.png" />

<b>Nouveau (schéma 26).</b> Menu Applications → <b>Application Windows 3.x</b> : un programme Windows (NE, système cible 2) lancé de CMD, du bureau ou de l'Explorateur passe par <code>LoadProgram</code> → <code>W16IsWin</code> → <code>W16Launch</code> (partie 13g) vers <code>WINOS2.EXE</code> ; une session WIN-OS/2 est un processus (fenêtre 00400000h) qui contient les modules KERNEL, USER, GDI... en Pascal, une tâche Windows par fil avec un verrou (multitâche coopératif de Windows 3.1), l'affichage en fenêtre (GpiDrawBits) ou plein écran (VGA 12h) ; le code 16 bits à l'anneau 3 appelle les API par une porte d'appel de la LDT, et une faute n'arrête que la tâche fautive (<code>KrnTaskCtl</code> 220 à 227). Dans le schéma des appels système, la ligne KrnTaskCtl indique aussi « 220-227 WIN-OS/2 ».

<img width="640" height="480" alt="OS2-Zero : Architecture, Applications → Application Windows 3.x (schéma 26)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WINOS2_ARCHITEC.png" />

<b>Nouveau (schéma 19, ZeroSMB).</b> Menu Serveur → <b>Services réseau</b> : le schéma a maintenant quatre colonnes de même largeur, Web (WEBSRV), SSH (SSHSRV), Bureau à distance (RDPSRV) et <b>Fichiers (ZeroSMB)</b>. La colonne de ZeroSMB montre la fenêtre PM et son fil serveur (<code>DosCreateThread</code>), <code>/START</code> qui attend le bureau (<code>KrnSesCtl 10</code>), les ports 445 et 139, les dialectes SMB 2.0.2 à 3.1.1, NTLMv2, la signature et le chiffrement AES-CCM/GCM, les 16 connexions servies par <code>select</code>, le partage qui mène à un dossier par DOSCALLS et le routeur IFS, la règle « aucun compte : aucun partage » et les fichiers de <code>C:\ZEROSMB</code>. La boîte Démarrage cite la ligne <code>RUN=ZEROSMB /START</code>. Voir [ZeroSMB](Serveurs#outils-réseau--zerosmb-serveur-de-fichiers-smb2smb3-appszerosmbpas).

<img width="640" height="480" alt="OS2-Zero : Architecture, Serveur → Services réseau (schéma 19) : WEBSRV, SSHSRV, RDPSRV et ZeroSMB" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ARCHITEC_ZEROSMB.png" />

<b>Nouveau (schémas 1 et 19, serveurs FTP, Git et Gopher).</b> Dans la vue d'ensemble, la case <b>Serveurs</b> énumère maintenant Web, SSH, Bureau à distance (RDP), SMB, FTP, Git, Gopher et le Serveur de jeux. Dans Serveur → <b>Services réseau</b>, la case Démarrage rappelle que FTPSRV, GITSRV et GOPHSRV se lancent comme ZeroSMB par une ligne <code>RUN=... /START /MIN</code> de CONFIG.SYS ; leurs protocoles sont décrits dans leur menu Aide → Architecture. JURON Administration et ses pages PSP passent par le Serveur Web, déjà dans le schéma.

<img width="640" height="480" alt="OS2-Zero : Architecture, vue d'ensemble avec la case Serveurs (Web, SSH, RDP, SMB, FTP, Git, Gopher, jeux)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ARCHITEC_SERVEURS.png" />
<img width="640" height="480" alt="OS2-Zero : Architecture, Serveur → Services réseau (schéma 19), démarrage de FTPSRV, GITSRV et GOPHSRV" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ARCHITEC_SERVEURS19.png" />

<b>Nouveau (schémas 1 et 19, Serveur DNS, demande 330).</b> La case <b>Serveurs</b> de la vue d'ensemble énumère aussi DNS (<code>GOPH DNS JEUX</code>), et la case Démarrage de Serveur → <b>Services réseau</b> montre <code>RUN=WEBSRV /SERVICE ; SSHSRV, DNSSRV /START /MIN ; RDPSRV /START</code> : le [Serveur DNS](Serveurs#outils-réseau--serveur-dns-appsdnssrvpas-nouveau-demande-330) (DNSSRV) est, comme FTPSRV ou GOPHSRV, une fenêtre PM avec un fil serveur, lancée au démarrage par une ligne <code>RUN=</code> de CONFIG.SYS.

<img width="640" height="480" alt="OS2-Zero : Architecture, vue d'ensemble (schéma 1) : case Serveurs avec DNS" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ARCHITEC_DNSSRV1.png" />
<img width="640" height="480" alt="OS2-Zero : Architecture, Serveur → Services réseau (schéma 19) : démarrage de DNSSRV par RUN=" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ARCHITEC_DNSSRV19.png" />

<b>Nouveau (schéma 19, phase 3 de Kestrel).</b> La colonne <b>Web (WEBSRV)</b> de Serveur → <b>Services réseau</b> finit par <code>CGI/ISAPI/Kestrel</code> : le Serveur Web relaie aussi des chemins vers un serveur Kestrel de Zero C# (mandataire inverse, voir [Serveurs](Serveurs#nouveau-phase-3-de-kestrel--mandataire-inverse)). <b>Corrigé</b> : la ligne des gestionnaires CGI et ISAPI dépassait le bas de la case et n'était pas affichée ; la liste des DLL tient maintenant sur deux lignes. Le détail du mandataire est dans la page <b>5. Kestrel</b> de ? → Architecture du Serveur Web.

<img width="640" height="480" alt="OS2-Zero : Architecture, Serveur → Services réseau (schéma 19) : colonne Web avec CGI/ISAPI/Kestrel" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ARCHITEC_KESTREL19.png" />

<b>Nouveau (schéma 19, demande 393).</b> La colonne <b>SSH (SSHSRV)</b> de Serveur → <b>Services réseau</b> finit par <code>SFTP v3 : fichiers</code> : le Serveur SSH a maintenant un sous-système SFTP (voir <a href="Serveurs#nouveau-demande-393--sous-système-sftp">Serveurs</a>). <b>Corrigé</b> : la colonne avait 16 lignes et n'en montrait que 14 (« crypto en Pascal » était coupé) ; <code>/START /MIN</code> (déjà dans le cadre Démarrage), « (4 de 16 Ko) » et « taille, souris » en sont retirés pour que toutes les lignes se voient.

<img width="640" height="480" alt="OS2-Zero : Architecture, Serveur → Services réseau (schéma 19) : colonne SSH avec SFTP v3 : fichiers" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ARCHITEC_SFTP19.png" />

<b>Nouveau (schéma 19, demande 405).</b> Dans Serveur → <b>Services réseau</b>, la colonne du Bureau à distance (RDPSRV) montre aussi <code>plein écran : KrnSesCtl 41</code> : quand une session plein écran (texte ou graphique) est au premier plan, RDPSRV ne lit plus la mémoire d'image de PM mais demande au noyau ce que la carte montre, et dessine lui-même l'écran de texte. Voir [Serveur Bureau à distance](Serveurs#corrigé-demande-405--sessions-plein-écran-dans-le-bureau-à-distance) et [KrnSesCtl 41](Amorce-et-noyau#écran-de-la-session-au-premier-plan--krnsesctl-41-nouveau-demande-405).

<img width="640" height="480" alt="OS2-Zero : le dossier Système OS2-Zero avec l'objet Architecture" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ARCHITECTURE_DOSSIER.png" />
<img width="640" height="480" alt="OS2-Zero : Architecture, vue d'ensemble (programmes, DLL, noyau, amorçage, matériel)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ARCHITECTURE.png" />
<img width="640" height="480" alt="OS2-Zero : Architecture, Noyau → Mémoire et protection" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ARCHITECTURE_MEMOIRE.png" />
<img width="640" height="480" alt="OS2-Zero : Architecture, Systèmes de fichiers → HPFS" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ARCHITECTURE_HPFS.png" />
<img width="640" height="480" alt="OS2-Zero : Architecture, Applications → Application DOS (machine virtuelle 8086)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ARCHITECTURE_DOS.png" />

Schéma 24, <b>Jeux → Jeux en ligne</b> : deux postes (le jeu et GAMENET.DLL de chacun) reliés en TCP 7700 au Serveur de jeux (GAMESRV : tâche du serveur, select, salons, relais, limite de débit, RUN=), le déroulement d'une partie en GNP/1 (HELLO, CHALLENGE, AUTH, WELCOME, QUICK, JOINED, START, DATA relayées, RESULT), l'authentification dans l'esprit de SCRAM et les fichiers de C:\GAMESRV. La vue d'ensemble compte aussi GAMESRV parmi les serveurs. <b>Nouveau (demande 231)</b> : le schéma indique les salons de 2 à 8 places (Lorenzo Kart) et GnLobby(Ex), la boîte qui montre la liste des salons ouverts.

<img width="640" height="480" alt="OS2-Zero : Architecture, Jeux → Jeux en ligne (Serveur de jeux et GAMENET.DLL)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ARCHJEUX.PNG" />

<b>Mis à jour (demande 326)</b> : le schéma 9 (<b>DLL : LoadModule</b>) dit maintenant, à l'étape 13, « DLL partagée ; DosLoadModule : déchargeable » (une DLL chargée seulement par <code>LoadLibraryA</code> / <code>DosLoadModule</code> est retirée de la mémoire au dernier <code>DosFreeModule</code>, voir [Amorce et noyau](Amorce-et-noyau#dll-et-environnement--déchargement-par-dosfreemodule-et-environnement-propre-de-chaque-processus-nouveau-demande-326)) ; le schéma des serveurs ajoute à la boîte Web (WEBSRV) « CGI EXE, ISAPI DLL à la demande » (gestionnaires externes, voir [Serveurs](Serveurs#nouveau-demande-326--gestionnaires-externes-cgi-isapi-et-express)). Le Serveur Web a sa propre page 4 « CGI, ISAPI » dans son menu ? → Architecture.

<b>Nouveau (schéma 19, demandes 401 et 402).</b> La colonne du Bureau à distance (RDPSRV) indique aussi <code>presse-papiers : texte, fichiers</code> : le canal <code>cliprdr</code> transporte le texte dans les deux sens et, maintenant, les fichiers et les dossiers copiés dans l'Explorateur (ou chez le client). La colonne est faite de deux commandes <code>ArCmd</code> (une commande n'a que 16 champs), ce qui remet à leur place ses dernières lignes. Voir [Serveur Bureau à distance](Serveurs#nouveau-demande-402--fichiers-copiés-par-le-presse-papiers).

<b>Nouveau (schémas 1, 8 et 10, thèmes de l'apparence, demande 397).</b> Dans le schéma 10 (DLL → <b>Presentation Manager</b>), une boîte <b>Thème (1016, 1017)</b> montre les deux nouveaux points d'entrée internes de PMWIN, <code>WINSETTHEME</code> et <code>WINQUERYTHEME</code>, les quatre thèmes (classique, sombre, Luna, Diablo) et les tables <code>ThClr</code> (couleurs du système du thème) et <code>GPixT</code> (nuances des 16 couleurs) employées pendant le dessin des contrôles du système. Les cases de PMWIN des schémas 1 et 8 comptent maintenant 666 exportations. Voir [Thèmes de l'apparence](Presentation-Manager#thèmes-de-lapparence--classique-sombre-luna-diablo-nouveau-demande-397).

<b>Nouveau (schéma 29, demande 398)</b> : <b>Noyau → Multiprocesseur (SMP)</b> montre la partie 4b du noyau : détection des processeurs (MADT de l'ACPI, table MP d'Intel, <code>SMP=</code> et <code>CPUS=</code>), démarrage des AP (APIC local, trampoline en 9000h, INIT-SIPI-SIPI, TSS et pile de chaque AP), AP au repos (HLT, minuterie de l'APIC local, IPI de rappel), puis la migration d'une tâche vers un AP (anneau 3, répertoire de pages où seules les pages du processus sont ouvertes), son retour au processeur 0 à la première faute (<code>ApLeave</code>, <code>SmpAdopt</code>) et la fin d'un processus. Dans la vue d'ensemble, la case du noyau s'appelle « Tâches (SMP) » et celle du matériel cite l'APIC. Voir [Multiprocesseur (SMP)](Amorce-et-noyau#multiprocesseur-smp--détection-des-processeurs-démarrage-des-ap-et-calcul-en-parallèle-nouveau-demande-398).

<img width="640" height="480" alt="OS2-Zero : Architecture, Noyau → Multiprocesseur (SMP)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ARCHITEC_SMP.png" />
