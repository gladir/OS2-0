L'interpréteur de commandes d'OS2-Zero est **CMD.EXE** (`CMD.PAS`). Il s'ouvre dans une session plein écran, dans une fenêtre OS/2 du bureau ou sur la console série (COM1). Il a ses commandes internes (`CD`, `CLS`, `COPY`, `DATE`, `DEL`, `DIR`, `ECHO`, `EXIT`, `HELP`, `MD`, `PATH`, `PAUSE`, `RD`, `REN`, `SET`, `SETLOCAL`, `TIME`, `TYPE`, `VER`, `VOL`...), les fichiers de commandes (`.CMD`, avec `CALL`, `FOR`, `GOTO`, `IF`), les **tubes** (`A | B | C`) et les **redirections** (`>`, `>>`, `<`). **Bash** (`BASH.EXE`) offre en plus un interpréteur à la Unix. Chaque commande externe est un programme `.EXE` écrit dans un seul fichier Pascal ; la plupart affichent leur aide avec `/?`.

## Liste des commandes

<table>
	<tr><th>Commande</th><th>Rôle</th></tr>
	<tr><td><b>APPEND</b></td><td>Cette commande permet d'ouvrir des fichiers quelconque se trouvant dans les répertoires spécifiés comme s'il s'agissait du répertoire courant.</td></tr>
	<tr><td><b>ARJ</b></td><td>Cette commande (portée du dépôt corail) crée et lit des archives ARJ : <code>ARJ a|e|x|l|v|t|d|f|u|m [-switches] archive.arj [fichiers]</code> (ajout compressé par les méthodes 1 à 4, ou stocké quand le fichier ne se compresse pas, extraction avec ou sans les chemins, liste, test des CRC-32, suppression, mise à jour).</td></tr>
	<tr><td><b>ASSIGN</b></td><td>Cette commande permet de créer un disque virtuel à partir d'un autre disque.</td></tr>
	<tr><td><b>ATTRIB</b></td><td>Cette commande permet de demander ou de changer les attributs d'un fichier.</td></tr>
	<tr><td><b>BACKUP</b></td><td>Cette commande permet de sauvegarder des fichiers sur disquettes (A:, plusieurs disquettes au besoin, un fichier trop gros est coupé) ou dans le répertoire \BACKUP d'une unité de disque dur, au format BACKUP.nnn / CONTROL.nnn de DOS 3.3 et d'OS/2 (/S, /M, /A, /D:, /T:, /F:, /L).</td></tr>
	<tr><td><b>BASH</b></td><td>Interpréteur de commandes <code>bash</code> d'Unix pour OS2-Zero (compatible avec bash 5.2) : portage de <code>/bin/sh</code> de Linux-0 (<code>KERNEL32/USR/SH.PAS</code>, mode bash) ; variables, tableaux, <code>$(( ))</code>, <code>$( )</code>, fonctions, <code>[[ ]]</code>, tubes, redirections, <code>&lt;( )</code>, éditeur de ligne avec historique et complétion. Objets « Bash plein écran » et « Bash en fenêtre » du dossier Système OS2-Zero.</td></tr>
	<tr><td><b>CACHE</b></td><td>Cette commande permet de régler l'antémémoire du système de fichiers HPFS : écriture différée (<code>/LAZY:ON|OFF</code>), âge maximal des tampons (<code>/MAXAGE:</code>), délais d'inactivité du disque et des tampons (<code>/DISKIDLE:</code>, <code>/BUFFERIDLE:</code>, 500 ms par défaut) ; sans paramètre, elle affiche les réglages et les statistiques (lectures trouvées, secteurs à écrire, démon d'écriture).</td></tr>
	<tr><td><b>CHKDSK</b></td><td>Cette commande permet de vérifier le disque : analyse des unités FAT12, FAT16, FAT32, HPFS et NTFS (moteur de ScanDisk de Pasdows 95) et correction des erreurs par le pilote du volume avec /F.</td></tr>
	<tr><td><b>CMD</b></td><td>Cette commande permet de lancer l'interpréteur de commande OS/2. Il s'agit d'un équivalent du CMD de OS/2.</td></tr>
	<tr><td><b>COMMAND</b></td><td>Logiciel clone d'un <i>COMMAND.COM</i> du système d'exploitation <a href="https://www.gladir.com/OS/DOS/intro.htm"><i>DOS</i></a>.</td></tr>
	<tr><td><b>COMP</b></td><td>Cette commande permet de comparer deux fichiers. Cette commande est un equivalent du <a href="https://www.gladir.com/OS/PCDOS/intro.htm">PC-DOS</a> ou <a href="https://www.gladir.com/OS/MSDOS/intro.htm">MS-DOS</a>.</td></tr>
	<tr><td><b>CREATEDD</b></td><td>Cette commande permet de préparer une disquette de vidage (<code>CREATEDD A:</code>) : étiquette DUMP DISK 1 et fichier DUMPDATA.001 qui occupe tout l'espace libre en amas consécutifs, avec un en-tête signé 'OS2ZDUMP'.</td></tr>
	<tr><td><b>CSC</b></td><td>Zero C# (commande CSC, dossier Developer Kit) : compilateur compatible C# écrit en un seul fichier Pascal, compilé par OS2PC ; il produit lui-même, sans outil externe, des exécutables LX 32 bits pour OS/2 (cible par défaut, OS/2 Warp et OS2-Zero), PE 32 bits pour Windows et MZ 8086 pour MS-DOS ; bibliothèque intégrée (Console, Math, String, StringBuilder, List, Dictionary, LINQ, fichiers, DateTime...) ; fonctions et variables hors des classes (extension de Zero C#) ; ligne de commande complète (<code>CSC /?</code>) ; exemples dans C:\CSHARP.</td></tr>
	<tr><td><b>CURL</b></td><td>Cette commande transfère une URL (<b>http://</b> et <b>https://</b>), comme la commande curl de Windows 10 : -o, -O, -I, -i, -X, -d, -H, -A, -L, -s, -v, -f, -x (proxy, ou <code>SET HTTPS_PROXY</code>/<code>HTTP_PROXY</code>). Elle est portée de Pasdows 95 : WININET y est remplacé par TCPIP32.DLL et TLS32.DLL (HTTP/1.1, corps « chunked », tunnel CONNECT).</td></tr>
	<tr><td><b>DEBUG</b></td><td>Cette commande permet de deboguer un programme.</td></tr>
	<tr><td><b>DISKCOMP</b></td><td>Cette commande permet de comparer des disquettes ou des images.</td></tr>
	<tr><td><b>DISKCOPY</b></td><td>Cette commande permet de copier des disquettes ou des images.</td></tr>
	<tr><td><b>DISKPC</b></td><td>Cette commande (portée du dépôt corail) copie des fichiers dans une image de disquette ou de disque FAT12/FAT16 (fichier .IMG brut, format lu dans le secteur d'amorce) : <code>DISKPC image.img fichier1 [fichier2 ...] [/SYS:fichier]</code>.</td></tr>
	<tr><td><b>DOSKEY</b></td><td>Cette commande permet de charger le programme DOSKEY.</td></tr>
	<tr><td><b>EDLIN</b></td><td>Cette commande permet de lancer l'éditeur en ligne de commande.</td></tr>
	<tr><td><b>EXE2BIN</b></td><td>Cette commande permet de convertir un fichier EXE en binaire (COM).</td></tr>
	<tr><td><b>FDISK</b></td><td>Cette commande permet de gérer les partitions d'un disque dur ou d'un fichier image de disque (créer, supprimer, activer, afficher, effacer la table), en menu interactif ou en ligne de commande (<code>list</code>, <code>create</code>, <code>delete</code>, <code>activate</code>, <code>init</code>, <code>image</code>, <code>/DISK:n</code>). Importée de MSDOS-0, elle passe par le noyau (<code>KrnDiskCtl</code>) au lieu de l'INT 13h du BIOS.</td></tr>
	<tr><td><b>FIND</b></td><td>Cette commande permet de rechercher une chaine de caractères dans des fichiers. Cette commande est un équivalent du DOS.</td></tr>
	<tr><td><b>FORMAT</b></td><td>Cette commande permet de formater une disquette, une partition de disque dur ou de clé USB, le disque virtuel ou un fichier image de disquette, en FAT12, FAT16, FAT32, HPFS ou NTFS (/FS:, /V:, /Q, /F:, /Y).</td></tr>
	<tr><td><b>FSACCESS</b></td><td>Cette commande permet de choisir les unités d'OS/2 que voient les sessions DOS : <code>FSACCESS [!] E:</code> (cacher ou montrer une lettre), <code>FSACCESS [!] D-G</code> (une plage), <code>FSACCESS E = C:</code> ou <code>FSACCESS F = C:\JEUX</code> (une lettre DOS associée à une unité d'OS/2 ou à un répertoire : des unités virtuelles faites de répertoires). Table du noyau (KrnTaskCtl 96/97), aussi commande interne de COMMAND.COM.</td></tr>
	<tr><td><b>GRAFTABL</b></td><td>Cette commande permet d'effectuer le chargement en mémoire conventionnelle d'une table de police de caractères pour les modes graphiques.</td></tr>
	<tr><td><b>GREP</b></td><td>Cette commande cherche des motifs (expressions régulières de base ou étendues, chaînes fixes) dans des fichiers ou dans l'entrée standard, comme <code>grep</code> d'Unix : portage de la commande GREP de Linux-0 (<code>-i -v -w -x -n -c -l -L -o -r -E -F -e -f -A -B -C -m</code>, <code>--include</code>, <code>--exclude</code>, et <code>/I /V /N /C</code>) ; jokers développés par GREP lui-même, à droite d'un tube (<code>DIR | GREP -i "\.exe$"</code>) ou après <code>&lt;</code>.</td></tr>
	<tr><td><b>HOST</b></td><td>Adresse IP d'un nom (DNS, TCPIP32.DLL).</td></tr>
	<tr><td><b>IFCONFIG</b></td><td>État et configuration de l'interface réseau lan0 (TCPIP32.DLL).</td></tr>
	<tr><td><b>IPCONFIG</b></td><td>Cette commande affiche la configuration IP de l'ordinateur, comme IPCONFIG de Windows : adresse, masque et passerelle de lan0 ; <code>/ALL</code> ajoute le nom de l'hôte, la carte, l'adresse physique, le DHCP (serveur, bail) et le DNS ; <code>/RENEW</code> refait la demande DHCP. Elle est portée de Pasdows 95 : IPHLPAPI y est remplacé par TCPIP32.DLL (TCPIPINFO). <code>/RENEW</code> affiche chaque étape du DHCP pendant la demande (TCPIPDHCPLOG) et un diagnostic en cas d'échec.</td></tr>
	<tr><td><b>JOIN</b></td><td>Cette commande permet de créer une unité de disque virtuelle dont la racine est un répertoire (<code>JOIN X: C:\JEUX</code>) et de la retirer (<code>JOIN X: /D</code>) ; sans paramètre, elle affiche les unités virtuelles. Le noyau traduit les chemins (KrnTaskCtl 94/95) pour tous les programmes OS/2 et les sessions DOS.</td></tr>
	<tr><td><b>KEYB</b></td><td>Cette commande permet de choisir la disposition du clavier : <code>KEYB xx[,yyy[,fichier]] [/E] [/ID:nnn]</code>, 23 pays (BE BR CF CZ DK FR GR HU IT LA NL NO PL PO SF SG SL SP SU SV UK US YU), pages de codes 437, 850, 852, 860, 863 et 865 ; plans normal, Maj et Alt Gr, touches mortes. Les dispositions sont écrites dans KEYB.PAS par <b>TOOLS/MKKEYB.PY</b> ; le noyau les applique (KrnKbdCtl 6) aux programmes en mode texte, aux sessions DOS et à Presentation Manager.</td></tr>
	<tr><td><b>KEYS</b></td><td>Cette commande permet de rappeler les commandes déjà tapées : <code>KEYS ON</code> (flèches haut et bas), <code>KEYS OFF</code>, <code>KEYS LIST</code> (les commandes gardées) ; sans paramètre, l'état actuel. L'historique est celui de l'éditeur de ligne du noyau (KrnTaskCtl 98/99).</td></tr>
	<tr><td><b>LABEL</b></td><td>Cette commande permet d'afficher, de créer, de changer ou de supprimer le nom d'un volume (<code>LABEL [lecteur:][nom]</code>), comme LABEL d'OS/2 : numéro de série et nom par DosQueryFSInfo, nouveau nom par DosSetFSInfo (niveau 2) sur le système de fichiers de l'unité (HPFS, FAT32, NTFS...).</td></tr>
	<tr><td><b>LHICE</b></td><td>Cette commande (portée du dépôt corail) crée et lit des archives LHarc/ICE (.ICE, méthodes -lh0- et -lh1-) : <code>LHICE a|u|m|f|d|e|x|p|l|v|t [/switches] archive[.ICE] [fichiers]</code>.</td></tr>
	<tr><td><b>LINK</b></td><td>Éditeur de liens OMF, porté de LINK.PAS du dépôt DEV-COOLS (commande de CMD.EXE) : lie les .OBJ de MASM et les bibliothèques .LIB en programme <b>MS-DOS</b> (MZ ou .COM avec /TINY), <b>OS/2 1.x</b> (NE 16 bits), <b>OS/2 2.x/Warp</b> (LX 32 bits) ou <b>Windows</b> (PE 32 bits, console ou fenêtre) ; syntaxe de LINK de Microsoft et de LINK386 (<code>LINK objs,exe,map,libs,def;</code>), fichier .DEF (NAME, EXETYPE, IMPORTS, STACKSIZE...), /FORMAT, /MAP, /API, fichiers de réponse.</td></tr>
	<tr><td><b>MAKEINI</b></td><td>Cette commande permet de recréer les fichiers d'initialisation du système (OS2.INI et OS2SYS.INI) avec les valeurs par défaut : <code>MAKEINI fichier.INI fichier.RC</code> (INI.RC pour OS2.INI, INISYS.RC pour OS2SYS.INI) ou <code>MAKEINI utilisateur.INI système.INI</code> (les deux) ; le fichier endommagé est renommé en .BAK, les clés d'un fichier sain sont gardées ou remplacées selon le .RC (REPLACEMODE, KEEPDATA).</td></tr>
	<tr><td><b>MASM</b></td><td>Macro assembleur 8086 compatible MASM 5.x, porté de MASM.PAS du dépôt DEV-COOLS (commande de CMD.EXE) : assemblage en deux passes, fichiers .OBJ (OMF) et .LST, macros, STRUC, blocs IF ; l'option /EXE écrit un exécutable MS-DOS que la machine virtuelle DOS lance directement ; exemples dans C:\MASM.</td></tr>
	<tr><td><b>MEM</b></td><td>Cette commande permet d'afficher les informations sur la mémoire, comme MEM d'OS/2 : résumé (mémoire physique, zone des processus, tas du noyau, images des DLL), <code>/CLASSIFY</code> (programmes et DLL), <code>/DEBUG</code> (chaque bloc de mémoire physique et son propriétaire), <code>/FREE</code> (zones libres), <code>/MODULE nom</code>, <code>/PAGE</code> (pause à chaque écran) ; valeurs de MEMMAN= et MAXWAIT= de CONFIG.SYS ; blocs (MCB) d'une session DOS ouverte. Aussi commande interne de COMMAND.COM.</td></tr>
	<tr><td><b>MODE</b></td><td>Cette commande permet d'effectuer la gestion des paramètres d'un périphérique, comme MODE d'OS/2 : état de tous les périphériques (<code>/STATUS</code>), ports série (<code>MODE COM2 9600,E,7,2</code> ou <code>BAUD= PARITY= DATA= STOP= RETRY=</code>, programmation de l'UART), imprimantes (<code>MODE LPT1 132,8,P</code>, <code>COLS= LINES= RETRY=</code>, redirection <code>MODE LPT1=COM2</code>), clavier (<code>MODE CON RATE= DELAY=</code>), écran (<code>MODE CO80</code>, <code>MODE CON COLS= LINES=</code>) et pages de codes (<code>CODEPAGE PREPARE / SELECT / REFRESH / STATUS</code>).</td></tr>
	<tr><td><b>MORE</b></td><td>Cette commande permet de recevoir l'entrée puis l'affichage sur un périphérique un écran à la fois.</td></tr>
	<tr><td><b>MOVE</b></td><td>Déplacer des fichiers.</td></tr>
	<tr><td><b>NET</b></td><td>Lecteurs réseau (NET USE, SMB.IFS).</td></tr>
	<tr><td><b>PASCAL4</b></td><td>Pascal/4 : compilateur d'un Pascal étendu aux instructions de gestion d'ABAP/4 (tables internes, SQL intégré pour SQLite, PostgreSQL, MariaDB, Oracle, SQL Server et ODBC, domaines, tables persistantes, types DECIMAL/DATE/QUANTITY, écrans de sélection, formulaires, rapports, événements, transactions, droits, verrous, modules fonction, RFC, travaux d'arrière-plan) ; traduit le .P4 en Pascal et appelle OS2PC.EXE ; exemples dans C:\PASCAL4.</td></tr>
	<tr><td><b>PATCH</b></td><td>Cette commande permet d'appliquer des correctifs (octets) à un fichier : <code>PATCH fichier</code> (mode interactif : position, 16 octets affichés, nouvelles valeurs, confirmation avant l'écriture) ou <code>PATCH fichier.PAT /A</code> (fichier de correctifs à lignes FILE, VER, CHA : toutes les vérifications avant le premier changement ; code de sortie 2 si une vérification échoue).</td></tr>
	<tr><td><b>PING</b></td><td>Écho ICMP vers un hôte (TCPIP32.DLL).</td></tr>
	<tr><td><b>REPLACE</b></td><td>Cette commande permet de remplacer un fichier. Cette commande est un équivalent du DOS.</td></tr>
	<tr><td><b>RESTORE</b></td><td>Cette commande permet de restaurer les fichiers sauvegardés par BACKUP, à leur chemin d'origine, depuis des disquettes (demandées une par une, parties recollées) ou une unité de disque dur (/S, /P, /M, /N, /B:, /A:, /E:, /L:).</td></tr>
	<tr><td><b>SETVER</b></td><td>Cette commande permet de gérer la table des versions de DOS (C:\SETVER.DAT) : <code>SETVER [lecteur:chemin]</code> liste la table, <code>SETVER fichier n.nn</code> ajoute une entrée, <code>SETVER fichier /DELETE [/QUIET]</code> l'enlève ; le noyau relit la table et la session DOS rend cette version (INT 21h fonction 30h) au programme nommé.</td></tr>
	<tr><td><b>SHARE</b></td><td>Cette commande permet d'activer le contrôle du partage des fichiers dans le noyau : <code>SHARE [/F:espace] [/L:verrous]</code> (modes de partage d'OS/2 pour tous les systèmes de fichiers, espace des noms et nombre de verrous limités) ; sans paramètre, elle affiche l'état et les fichiers ouverts.</td></tr>
	<tr><td><b>SORT</b></td><td>Cette commande permet de trier une fichier texte ASCII et de retourner le résultat. Cette commande est un équivalent de la commande du DOS.</td></tr>
	<tr><td><b>SQLCMD</b></td><td>SQLCMD : clone de SQL Server en ligne de commande (copie de SQLCMD.PAS de DEV-COOLS) qui lit et écrit directement les fichiers .MDF ; programme séparé, lancé par SQL Developer pour les bases .MDF.</td></tr>
	<tr><td><b>SUBST</b></td><td>Cette commande permet d'associer une lettre d'unité à un répertoire : <code>SUBST X: C:\CHEMIN</code>, <code>SUBST X: /D</code> pour l'enlever, <code>SUBST</code> seul pour la liste (même table du noyau que JOIN), d'après SUBST.PAS de MSDOS-0.</td></tr>
	<tr><td><b>SYS</b></td><td>Transférer les fichiers système sur un disque ou une image de disque, et en vérifier l'état.</td></tr>
	<tr><td><b>TREE</b></td><td>Cette commande permet d'afficher un arbre de répertoire.</td></tr>
	<tr><td><b>UNDELETE</b></td><td>Cette commande permet de récupérer les fichiers effacés gardés dans le répertoire de DELDIR (<code>SET DELDIR=C:\DELETE,512;</code>) : <code>UNDELETE [[unité:]chemin]nomfich [/L] [/S] [/A] [/F]</code> (/L liste, /S sous-répertoires, /A sans question, /F efface définitivement).</td></tr>
	<tr><td><b>UNDISKPC</b></td><td>Cette commande (portée du dépôt corail) extrait tous les fichiers et les répertoires d'une image de disquette ou de disque FAT12/FAT16 : <code>UNDISKPC image.img [destination] [/V]</code> (/V affiche chaque fichier).</td></tr>
	<tr><td><b>UNPACK</b></td><td>Cette commande permet d'extraire les fichiers d'une archive PAK d'OS2-Zero (comme UNIPASCL.PAK) : <code>UNPACK [unité:[chemin]]nomfich [unité:[chemin]] [/V] [/F] [/N:nomfich]</code> ou <code>UNPACK nomfich /SHOW</code> pour lister le contenu.</td></tr>
	<tr><td><b>UNZIP</b></td><td>Cette commande (portée du dépôt corail) liste, teste et extrait les archives ZIP : <code>UNZIP [-l|-v|-t] [-d rép] [-o|-n] [-j] [-x motif] [-P mot] archive.ZIP</code> (<code>UNZIP -?</code> : toutes les options) ; méthodes store, shrink, reduce, implode, deflate, Deflate64, DCL Implode, BZIP2, LZMA, IBM TERSE et Zstandard, chiffrement ZipCrypto.</td></tr>
	<tr><td><b>VMDISK</b></td><td>Cette commande permet de copier une disquette dans un fichier image brut : <code>VMDISK A: C:\VMB\DOS.IMG</code> ou <code>VMDISK A: C: \VMB DOS.IMG</code> (360 Ko à 2,88 Mo, format reconnu tout seul).</td></tr>
	<tr><td><b>WC</b></td><td>Cette commande (portée du dépôt corail) compte les lignes, les mots et les octets de fichiers, comme <code>wc</code> d'Unix : <code>WC [-l] [-w] [-c] [-m] [-L] [fichiers...]</code> (jokers, total pour plusieurs fichiers, entrée standard sans fichier).</td></tr>
	<tr><td><b>WGET</b></td><td>Télécharger une page ou un fichier par HTTP ou HTTPS (TCPIP32.DLL, TLS32.DLL).</td></tr>
	<tr><td><b>XCOPY</b></td><td>Cette commande permet d'effectuer la copie étendue avec sous-répertoire de fichier(s) vers un nouvel emplacement.</td></tr>
	<tr><td><b>XDFCOPY</b></td><td>Cette commande permet de copier une disquette par un fichier image : <code>XDFCOPY A: fichier</code> (disquette vers image), <code>XDFCOPY fichier A:</code> (image vers disquette, vérifiée piste par piste) ou <code>XDFCOPY A: fichier A:</code> (les deux : copie de disquette par une image). Les disquettes XDF de 1,86 Mo d'IBM ne sont pas lisibles (secteurs de 512 octets seulement).</td></tr>
</table>

**Sur cette page :**

- [Commande CHKDSK : vérification et correction des disques (CHKDSK.PAS)](#commande-chkdsk--vérification-et-correction-des-disques-chkdskpas)
- [Commande FORMAT : disques durs, clés USB et disque virtuel (FORMAT.PAS)](#commande-format--disques-durs-clés-usb-et-disque-virtuel-formatpas)
- [Commande FDISK : partitions des disques durs (FDISK.PAS)](#commande-fdisk--partitions-des-disques-durs-fdiskpas)
- [Commandes d'OS/2 : APPEND, CACHE, CALL, CODEPAGE, DETACH, DPATH, DUMPPROCESS, ENDLOCAL, EXIT_VDM, EXTPROC](#commandes-dos2--append-cache-call-codepage-detach-dpath-dumpprocess-endlocal-exit_vdm-extproc)
- [Commandes BACKUP, RESTORE et CREATEDD](#commandes-backup-restore-et-createdd)
- [Commandes FOR, GOTO, IF, LIBPATH, LOADHIGH, KEYS, LABEL, JOIN, FSACCESS et KEYB](#commandes-for-goto-if-libpath-loadhigh-keys-label-join-fsaccess-et-keyb)
- [Commandes MAKEINI, MAXWAIT, MEM, MEMMAN, MODE, PATCH, PICVIEW et PMREXX](#commandes-makeini-maxwait-mem-memman-mode-patch-picview-et-pmrexx)
- [Commandes PROMPT, QBASIC, SETVER, SHARE, SUBST, THREADS, TIMESLICE, TRACE, TRACEBUF, TRACEFMT, TRAPDUMP, UNDELETE, UNPACK, VIEW, VMDISK et XDFCOPY](#commandes-prompt-qbasic-setver-share-subst-threads-timeslice-trace-tracebuf-tracefmt-trapdump-undelete-unpack-view-vmdisk-et-xdfcopy)
- [Commandes du dépôt corail : ARJ, LHICE, UNZIP, DISKPC, UNDISKPC et WC](#commandes-du-dépôt-corail--arj-lhice-unzip-diskpc-undiskpc-et-wc)
- [Tubes de CMD.EXE (A | B | C)](#tubes-de-cmdexe-a--b--c)
- [Redirection d'entrée de CMD.EXE (&lt; fichier)](#redirection-dentrée-de-cmdexe--fichier)
- [Bash (BASH.PAS)](#bash-bashpas)
- [Commande GREP (GREP.PAS)](#commande-grep-greppas)
- [Corrections : fenêtres OS/2, clavier, SORT, FIND et OS2PC](#corrections--fenêtres-os2-clavier-sort-find-et-os2pc)
- [Commande HELP de CMD.EXE : toutes les commandes](#commande-help-de-cmdexe--toutes-les-commandes)

## Commande CHKDSK : vérification et correction des disques (CHKDSK.PAS)


<b>CHKDSK</b> vérifie vraiment le système de fichiers d'une unité et, avec <b>/F</b>, corrige les erreurs. Syntaxe : <code>CHKDSK [unité:] [/F] [/V] [/?]</code> (<b>/V</b> : détail de la vérification, répertoires parcourus et remarques). Le moteur de vérification est celui de <b>ScanDisk</b> de <a href="https://github.com/gladir/pasdows95">Pasdows 95</a> (<code>DOS/SCANDISK.PAS</code>, vérification 32 bits de FAT12, FAT16, FAT32, HPFS et NTFS) et la présentation du rapport reprend celle de <code>DOS/CHKDSK.PAS</code> du même projet ; les deux sont réunis dans le seul fichier CHKDSK.PAS.
<ul>
	<li><b>Lecture</b> : l'unité doit être montée par un pilote de systèmes de fichiers (HPFS.IFS, NTFS.IFS, FAT32.IFS ; le disque virtuel compris). Les tampons des pilotes sont d'abord écrits, puis CHKDSK lit les secteurs du volume tels quels, sans rien écrire, par trois nouvelles opérations du noyau : <code>KrnDiskCtl</code> <b>17</b> (description de l'unité : périphérique, premier secteur, taille, nom du pilote), <b>18</b> (lecture de secteurs relatifs au volume) et <b>19</b> (appel du <code>FS_FSCTL</code> du pilote).</li>
	<li><b>Cinq phases</b> selon le système de fichiers : FAT (secteur d'amorce, copies de la FAT, arborescence et chaînes de clusters, clusters croisés, chaînes perdues), HPFS (superbloc et bloc de réserve, bitmaps, arbre des dnodes et fnodes, bande des répertoires, espace libre), NTFS (secteur d'amorce, MFT et ses correctifs, index des répertoires, bitmap de la MFT, <code>$Bitmap</code>). La progression s'affiche sur une ligne par phase.</li>
	<li><b>Rapport</b> à la façon de CHKDSK : type du système de fichiers, nom et numéro de série du volume, liste des erreurs, Ko d'espace total, dans les répertoires, dans les fichiers, réservés au système, dans des secteurs défectueux et disponibles, taille et nombre des unités d'allocation. Un volume qui n'a pas été fermé proprement est signalé (<code>DosFSCtl</code> 8002h).</li>
	<li><b>Sans /F</b>, rien n'est écrit : « Des erreurs ont été trouvées ; le paramètre F n'est pas spécifié. Les corrections ne seront pas écrites sur le disque. » <b>Avec /F</b>, la correction est faite par le pilote du volume lui-même, le seul qui puisse écrire un volume en service sans contredire ses tampons : <code>DosFSCtl</code> 8001h avec l'option « corriger » (DOSCALLS la transmet maintenant au pilote de l'unité) ; HPFS.IFS remet les bitmaps d'accord avec l'arborescence, FAT32.IFS libère les chaînes perdues et coupe les chaînes invalides, NTFS.IFS corrige les bitmaps. CHKDSK affiche le nombre d'erreurs corrigées et d'unités libérées, puis refait toute la vérification.</li>
	<li>Pour une unité qu'aucun pilote local ne porte (CD-ROM, disquette A:, dossier partagé), CHKDSK dit qu'il ne peut pas en lire les secteurs et donne l'espace total et libre ; une unité réseau est refusée. Codes de sortie : 0 aucune erreur, 1 erreurs (sans /F), 2 erreurs restantes après /F, 3 vérification impossible. Messages en français, ou en anglais avec <code>SET LANGUAGE=EN</code>.</li>
	<li><b>Essais</b> (QEMU, disque HPFS de 64 Mo construit par MIGTOOLS, disques FAT32 et NTFS formatés sous Linux) : volumes sains sans fausse erreur (HPFS, FAT32, NTFS écrit par NTFS.IFS, disque virtuel) ; HPFS abîmé à la main (fnode de la racine marqué libre, quatre secteurs libres marqués occupés) : deux erreurs trouvées, corrigées par <code>CHKDSK D: /F</code>, bitmaps vérifiés ensuite depuis Linux ; FAT32 avec une chaîne perdue de trois clusters : trouvée, libérée par /F, puis <code>fsck.fat</code> de Linux ne trouve plus rien.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : CHKDSK D: trouve deux erreurs dans les bitmaps d'un volume HPFS, dans une fenêtre OS/2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CHKDSK.png" />
<img width="640" height="480" alt="OS2-Zero : CHKDSK D: /F fait corriger les erreurs par HPFS.IFS puis vérifie de nouveau le disque" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CHKDSK_F.png" />

## Commande FORMAT : disques durs, clés USB et disque virtuel (FORMAT.PAS)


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

## Commande FDISK : partitions des disques durs (FDISK.PAS)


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

<img width="720" height="400" alt="OS2-Zero : menu Options de FDISK sur le disque dur 2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/FDISK.png" />
<img width="720" height="400" alt="OS2-Zero : FDISK affiche la partition HPFS active du disque 2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/FDISK_LISTE.png" />

## Commandes d'OS/2 : APPEND, CACHE, CALL, CODEPAGE, DETACH, DPATH, DUMPPROCESS, ENDLOCAL, EXIT_VDM, EXTPROC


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

<img width="720" height="400" alt="OS2-Zero : session DOS avec COMMAND imbriqués avant EXIT_VDM" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EXITVDM.png" />

## Commandes BACKUP, RESTORE et CREATEDD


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

## Commandes FOR, GOTO, IF, LIBPATH, LOADHIGH, KEYS, LABEL, JOIN, FSACCESS et KEYB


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

<img width="720" height="400" alt="OS2-Zero : session DOS avec FSACCESS, JOIN et le clavier FR" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/KEYBDOS.png" />

Le même clavier FR dans le Bloc-notes (Presentation Manager) :

<img width="640" height="480" alt="OS2-Zero : Bloc-notes avec le clavier FR (KEYB FR)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/KEYBPM.png" />

## Commandes MAKEINI, MAXWAIT, MEM, MEMMAN, MODE, PATCH, PICVIEW et PMREXX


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

<img width="720" height="400" alt="OS2-Zero : MEM /C dans une session DOS" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MEMDOS.png" />

La Visionneuse d'images (PICVIEW) avec l'exemple MAISON.PIF, et l'objet du dossier Productivité :

<img width="640" height="480" alt="OS2-Zero : PICVIEW, Visionneuse d'images" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PICVIEW1.png" />

<img width="640" height="480" alt="OS2-Zero : dossier Productivité avec la Visionneuse d'images" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PICVIEW2.png" />

<code>PICVIEW C:\PICVIEW\GRAPHE.PIF /P</code> imprime sans ouvrir de fenêtre : 38 883 octets d'ESC/P en mode graphique sont sortis sur le port parallèle (relevé dans un fichier par QEMU, image décodée conforme au graphique).

PMREXX avec l'exemple CALCUL.CMD (procédures récursives, puis PULL : <code>12 * 4</code>, <code>100 / 8</code> et <code>FIN</code> tapés dans la zone Entrée), et l'objet du dossier Developer Kit :

<img width="640" height="480" alt="OS2-Zero : PMREXX exécutant CALCUL.CMD" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PMREXX1.png" />

<img width="640" height="480" alt="OS2-Zero : dossier Developer Kit avec PMREXX" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PMREXX2.png" />

## Commandes PROMPT, QBASIC, SETVER, SHARE, SUBST, THREADS, TIMESLICE, TRACE, TRACEBUF, TRACEFMT, TRAPDUMP, UNDELETE, UNPACK, VIEW, VMDISK et XDFCOPY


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
	<li><b>QBASIC</b> (objet <b>Zero QBasic</b> du dossier Developer Kit) ouvre Zero QBasic, un environnement compatible avec QBasic écrit pour OS2-Zero (ce n'est pas le QBasic original de Microsoft) : un éditeur plein écran (lignes sans numéros, étiquettes, F1 aide sur le mot, F2 liste des SUB, F5 exécuter, F8 pas à pas, F9 point d'arrêt) et l'interpréteur de GW-BASIC enrichi des structures de QBasic (SUB, FUNCTION, SELECT CASE, DO/LOOP, IF ... ELSEIF ... END IF, TYPE, CONST, DIM ... AS, REDIM, SCREEN 12 et 13). <code>/RUN fichier</code> exécute le programme puis revient à l'éditeur ; <code>/EDITOR</code> ne garde que l'éditeur (sans les menus Exécution et Débogage) ; <code>/B</code> passe en noir et blanc ; <code>/H</code> montre 50 lignes ; <code>/MBF</code> fait lire et écrire les nombres au format binaire de Microsoft par MKS$, MKD$, CVS et CVD ; <code>/NOHI</code> se limite à 8 couleurs ; <code>/G</code> est accepté sans effet. Exemples dans C:\QBASIC (RECURS, NOMBRES, GRAPHE, MUSIQUE, DEVINE). QBASIC.EXE se sert de MDM.DLL (SOUND et PLAY), comme GW-BASIC.</li>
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

<img width="640" height="480" alt="OS2-Zero : Zero QBasic (QBASIC), l'éditeur avec NOMBRES.BAS" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/QBASIC1.png" />

<img width="640" height="480" alt="OS2-Zero : Zero QBasic, QBASIC /RUN NOMBRES.BAS, sortie du programme" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/QBASIC2.png" />

Le nom visible de l'environnement est <b>Zero QBasic</b> (objet du dossier Developer Kit, titre de la fenêtre, menu Aide → À propos de Zero QBasic, boîte <code>QBASIC /?</code>), pour qu'on ne le confonde pas avec le QBasic original de Microsoft ; la commande reste <code>QBASIC</code> et le programme <code>QBASIC.EXE</code>. La boîte À propos le dit en toutes lettres.

<img width="640" height="480" alt="OS2-Zero : le dossier Developer Kit avec l'objet Zero QBasic" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/QBASIC_DEVKIT.png" />

<img width="640" height="480" alt="OS2-Zero : la boîte À propos de Zero QBasic" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/QBASIC_APROPOS.png" />

<b>Coloration syntaxique</b> : c'est une amélioration de Zero QBasic par rapport au QBasic d'origine, dont l'éditeur est d'une seule couleur. Sur le fond bleu, les mots-clefs sont en blanc brillant, les chaînes en jaune, les nombres (décimaux, exposants, <code>&amp;H</code> et <code>&amp;O</code>, suffixes <code>% &amp; ! #</code>) en magenta, les commentaires (<code>'</code> et <code>REM</code>) en vert, les numéros de ligne et les étiquettes (<code>Debut:</code>) en cyan, les valeurs d'une ligne <code>DATA</code> comme des chaînes, et le reste (variables, opérateurs) en gris. Une ligne de QBasic ne continue jamais sur la suivante, si bien que chaque ligne se colore seule, à chaque affichage. La sélection, un point d'arrêt (rouge) et la prochaine instruction gardent leur couleur unie. L'option est cochée au départ dans le menu <b>Options → Coloration syntaxique</b> ; en noir et blanc (<code>/B</code>), l'éditeur reste d'une seule couleur.

<img width="640" height="480" alt="OS2-Zero : Zero QBasic, coloration syntaxique de GRAPHE.BAS et menu Options" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/QBASIC_COULEURS.png" />

<img width="640" height="480" alt="OS2-Zero : TRACEFMT, Tampon de traçage" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TRACEFMT.png" />

VIEW avec la Référence des commandes (CMDREF.INF) :

<img width="640" height="480" alt="OS2-Zero : VIEW, Référence des commandes" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VIEW1.png" />

<img width="640" height="480" alt="OS2-Zero : VIEW, recherche dans la Référence des commandes" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VIEW2.png" />

## Commandes du dépôt corail : ARJ, LHICE, UNZIP, DISKPC, UNDISKPC et WC


Six commandes du dépôt <a href="https://www.gladir.com/corail">corail</a> de l'auteur sont portées pour OS2-Zero. Chacune reste un seul fichier Pascal à la racine du dépôt (compilé automatiquement par OS2PC, comme les autres commandes de CMD.EXE) ; le programme d'installation les copie avec le système de base.
<ul>
	<li><b>ARJ</b> : archives ARJ ; <code>ARJ a</code> ajoute (méthodes 1 à 4 ; un fichier qui ne se compresse pas est stocké tel quel, comme le fait ARJ), <code>l</code> et <code>v</code> listent, <code>t</code> vérifie les CRC-32, <code>e</code> et <code>x</code> extraient (sans ou avec les chemins, date et heure d'origine remises), <code>d</code>, <code>f</code>, <code>u</code> et <code>m</code> suppriment, rafraîchissent, mettent à jour et déplacent.</li>
	<li><b>LHICE</b> : archives LHarc/ICE (.ICE, méthodes -lh0- et -lh1-) : <code>a</code>, <code>u</code>, <code>m</code>, <code>f</code>, <code>d</code>, <code>e</code>/<code>x</code>, <code>p</code> (vers la sortie standard), <code>l</code>, <code>v</code> et <code>t</code>.</li>
	<li><b>UNZIP</b> : liste (<code>-l</code>, <code>-v</code>), test (<code>-t</code>) et extraction des archives ZIP (<code>-d</code> répertoire de destination, sous-répertoires créés) ; méthodes store, shrink, reduce, implode, deflate, Deflate64, DCL Implode, BZIP2, LZMA, IBM TERSE et Zstandard ; chiffrement ZipCrypto (<code>-P</code>).</li>
	<li><b>DISKPC</b> copie des fichiers dans une image de disquette ou de disque FAT12/FAT16 (fichier .IMG brut ; le format est lu dans le secteur d'amorce : 360 Ko, 1,44 Mo...) ; <b>UNDISKPC</b> en extrait tous les fichiers et les répertoires (<code>/V</code> les affiche).</li>
	<li><b>WC</b> compte les lignes, les mots et les octets, comme <code>wc</code> d'Unix : <code>-l</code>, <code>-w</code>, <code>-c</code>, <code>-m</code> (caractères), <code>-L</code> (ligne la plus longue), jokers avec le chemin, ligne <code>total</code> pour plusieurs fichiers. Le WC de corail a été récrit : celui d'origine n'ouvrait que le nom trouvé dans le répertoire courant et comptait mal les octets.</li>
</ul>

Corrections faites en portant (les entiers de 16 bits de Turbo Pascal) : dans UNZIP, un bloc deflate stocké de plus de 32 767 octets (données incompressibles) et un bloc BZIP2 de plus de 65 535 octets étaient mal lus (« Flux compressé trop court », « Index BZIP2 invalide ») ; la création d'un répertoire de destination qui existe déjà (ou de <code>C:</code>) affichait une erreur ; ARJ s'arrêtait sur l'erreur 201 sous OS2PC (contrôle des intervalles, maintenant désactivé comme dans les autres commandes) et affichait dans la colonne « Compressé » la taille avec l'en-tête ; WC comptait 0 octet dans un fichier de plus de 32 Ko. Les messages de LHICE sont en français.

<img width="640" height="480" alt="OS2-Zero : ARJ dans une fenêtre OS/2 (ajout, liste, test)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CORAIL_ARJ.png" />

<img width="640" height="480" alt="OS2-Zero : LHICE dans une fenêtre OS/2 (ajout, liste détaillée, test)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CORAIL_LHICE.png" />

<img width="640" height="480" alt="OS2-Zero : UNZIP dans une fenêtre OS/2 (BZIP2, LZMA, extraction avec sous-répertoire)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CORAIL_UNZIP.png" />

<img width="640" height="480" alt="OS2-Zero : DISKPC et UNDISKPC dans une fenêtre OS/2 (image de disquette de 360 Ko)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CORAIL_DISQUETTE.png" />

<img width="640" height="480" alt="OS2-Zero : WC dans une fenêtre OS/2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CORAIL_WC.png" />

Essais faits dans OS2-Zero (QEMU) :
<ul>
	<li>UNZIP : <code>-t</code> sur des archives faites par Python (store, deflate, BZIP2, LZMA ; fichiers de 41 octets à 200 000 octets, texte et données aléatoires, sous-répertoires) ; extraction avec <code>-d</code>, fichiers comparés par COMP aux originaux.</li>
	<li>ARJ et LHICE : archive de quatre fichiers (31 835, 200 000 aléatoires, 150 000 et 41 octets) créée, listée, testée puis extraite dans un autre répertoire ; fichiers comparés par COMP.</li>
	<li>DISKPC puis UNDISKPC sur une image FAT12 de 360 Ko ; UNDISKPC sur une image de 1,44 Mo faite sous Linux ; fichiers comparés par COMP.</li>
	<li>WC : mêmes nombres que <code>wc</code> de Linux pour les lignes, les octets et la ligne la plus longue des fichiers texte.</li>
	<li>Tube : <code>DIR | WC -l</code> et <code>TYPE fichier | WC</code> comptent la sortie de la commande de gauche (voir « Tubes de CMD.EXE » plus bas ; au début, le tube ne servait qu'à MORE).</li>
</ul>

## Tubes de CMD.EXE (A | B | C)


Le tube <code>|</code> de CMD.EXE envoie la sortie d'une commande à <b>n'importe quel programme</b>, plus seulement à MORE : <code>DIR | SORT</code>, <code>TYPE LISEZMOI.TXT | FIND "OS/2"</code>, <code>DIR *.PAS | WC -l</code>, et les chaînes de plusieurs commandes (<code>DIR | SORT | FIND "EXE" | WC</code>).
<ul>
	<li><b>CMD.EXE</b> : la sortie de la commande de gauche va dans un fichier temporaire (<code>COMMAND.TMP</code>, puis <code>COMMAND2.TMP</code> pour la commande suivante d'une chaîne ; dans le dossier de <code>TEMP</code> ou <code>TMP</code> s'ils sont définis, sinon à la racine de C:) ; la commande de droite reçoit ce fichier comme <b>entrée standard</b>, puis il est effacé. Les commandes internes, les programmes, les fichiers de commandes (<code>TYPE T.TXT | LOT.CMD</code>) et les redirections (<code>TYPE T.TXT | SORT &gt; TRIE.TXT</code>) se combinent ; MORE reste une commande interne qui affiche le fichier page par page.</li>
	<li><b>Noyau</b> : <code>SetStdHandle(-10, fichier)</code> redirige l'entrée standard d'un processus, et les processus qu'il lance en héritent (comme la sortie par <code>SetStdHandle(-11)</code>). <code>ReadFile</code> sur l'entrée standard lit alors ce fichier <b>ligne par ligne</b>, comme le clavier : une lecture rend au plus une ligne, saut de ligne compris, et 0 octet à la fin. DosRead (handle 0), le runtime d'OS2PC et les programmes LX passent par là. <code>SetFilePointer</code> et <code>GetFileSize</code> sur l'entrée standard s'appliquent au fichier redirigé.</li>
	<li><b>OS2PC</b> : <code>Eof(Input)</code> (et <code>Eof</code> sans paramètre) n'attend plus une lecture vide : quand l'entrée standard est un fichier, il compare la position à la taille. <code>While Not Eof do ReadLn(S)</code> ne lit donc pas de ligne vide de trop (SORT, FIND).</li>
	<li><b>Clavier</b> : sans tube, SORT, FIND ou WC lisent le clavier ; <b>Ctrl+Z</b> puis Entrée en début de ligne termine la saisie (0 octet lu, fin de fichier), comme sous OS/2.</li>
	<li>WC lit l'entrée standard par DosRead (blocs) et compte exactement les octets du tube ; une ligne vide tapée à l'invite ne fait plus rien (elle affichait « Programme introuvable »).</li>
	<li><b>SORT</b> trie aussi l'entrée standard avec ses options : <code>DIR | SORT /R</code> (ordre inverse), <code>DIR *.EXE | SORT /+40</code> (à partir de la colonne 40) ; avant, une option seule lui faisait attendre un nom de fichier et il n'écrivait rien.</li>
	<li><b>Tas du noyau</b> : <code>HeapAlloc</code> (GetMem des programmes) réserve un octet de plus. Une chaîne d'OS2PC finit par un NUL après ses caractères, et l'idiome <code>GetMem(P, Length(S) + 1); P^ := S</code> de Turbo Pascal (SORT, FIND...) écrivait un octet au-delà du bloc ; quand la longueur plus un tombait sur un multiple de 16, ce NUL écrasait l'en-tête du bloc suivant et le reste du tas était perdu : <code>DIR *.EXE | SORT | WC -l</code> donnait 0, l'unité C: se retrouvait pleine et les programmes suivants ne se chargeaient plus (erreur 8). Essayé dans QEMU : <code>DIR *.EXE | SORT | WC -l</code> = 272, <code>DIR *.EXE | SORT | FIND "HORLOGE"</code>, <code>TYPE CONFIG.SYS | SORT /R | FIND "SET"</code>, <code>SORT CONFIG.SYS &gt; B.TXT</code> (602 octets), l'espace libre de C: reste le même.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : tubes de CMD.EXE dans une fenêtre OS/2 (TYPE | SORT, TYPE | SORT | FIND, DIR | WC, DIR | SORT | FIND | WC)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CMD_TUBES.png" />

Essais faits dans OS2-Zero (QEMU, console série et fenêtre OS/2) : <code>TYPE T3.TXT | SORT</code> (4 lignes triées, sans ligne vide), <code>TYPE T3.TXT | FIND "an"</code>, <code>TYPE T3.TXT | SORT | FIND "e"</code>, <code>TYPE T3.TXT | WC</code> (4 lignes, 4 mots, 32 octets, comme le fichier), <code>DIR | SORT | FIND "TXT" | WC -l</code>, <code>TYPE T3.TXT | SORT | MORE</code>, <code>TYPE T3.TXT | SORT &gt; S.TXT</code>, tube dans un fichier de commandes et vers un fichier de commandes ; aucun <code>COMMAND*.TMP</code> ne reste ; SORT au clavier terminé par Ctrl+Z.

## Redirection d'entrée de CMD.EXE (&lt; fichier)


CMD.EXE accepte la <b>redirection d'entrée</b> <code>&lt;</code> : la commande lit son entrée standard dans un fichier au lieu du clavier, comme sous OS/2.
<ul>
	<li><code>SORT &lt; A.TXT</code>, <code>FIND "mot" &lt; A.TXT</code>, <code>WC -l &lt; A.TXT</code>, <code>MORE &lt; A.TXT</code> (MORE interne, page par page), et aussi sans espace (<code>SORT&lt;A.TXT</code>).</li>
	<li>Avec <code>&gt;</code> et <code>&gt;&gt;</code>, dans un ordre ou dans l'autre : <code>SORT &lt; A.TXT &gt; B.TXT</code>, <code>SORT /R &gt; B.TXT &lt; A.TXT</code>.</li>
	<li>Avec un tube : <code>SORT &lt; A.TXT | FIND "o"</code> ; dans <code>A | B &lt; F</code>, le fichier <code>F</code> remplace le tube pour B, comme sous OS/2.</li>
	<li>Le fichier de l'utilisateur n'est jamais effacé (seuls les fichiers temporaires des tubes le sont). S'il n'existe pas, CMD affiche « Fichier introuvable » et ne lance pas la commande. <code>&lt; NUL</code> donne une entrée vide, <code>&lt; CON</code> le clavier ; un nom qui contient des espaces s'écrit entre guillemets. Un <code>&lt;</code> entre guillemets (<code>FIND "a&lt;b"</code>) n'est pas une redirection.</li>
	<li>Même mécanisme que les tubes : CMD ouvre le fichier et le donne comme entrée standard (<code>SetStdHandle(-10)</code> du noyau), dont héritent les programmes lancés, qui le lisent ligne par ligne.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : redirection d'entrée de CMD.EXE dans une fenêtre OS/2 (SORT &lt; F.TXT, SORT /R &lt; F.TXT &gt; G.TXT, FIND &lt;, WC -l &lt;, SORT &lt; F.TXT | FIND, fichier introuvable)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CMD_ENTREE.png" />

Essais faits dans OS2-Zero (QEMU, console série et fenêtre OS/2) : <code>SORT &lt; F.TXT</code>, <code>SORT&lt;F.TXT</code>, <code>SORT &lt; F.TXT &gt; G.TXT</code>, <code>SORT /R &gt; H.TXT &lt; F.TXT</code>, <code>FIND "de terre" &lt; F.TXT</code>, <code>WC -l &lt; F.TXT</code> (3), <code>SORT &lt; F.TXT | FIND "o"</code>, <code>TYPE H.TXT | SORT &lt; F.TXT</code>, <code>SORT &lt; ABSENT.TXT</code> (Fichier introuvable), <code>SORT &lt; NUL</code>, <code>MORE &lt; F.TXT</code>, <code>FIND "a&lt;b" &lt; X.TXT</code> et <code>FIND " &lt; " &lt; X.TXT | WC -l</code> (le <code>&lt;</code> entre guillemets est cherché), <code>ECHO a&lt;b&gt;&gt; F.TXT</code> (« Fichier introuvable : b » à l'écran, F.TXT inchangé) ; F.TXT reste intact et aucun <code>COMMAND*.TMP</code> ne reste ; les tubes donnent toujours les mêmes résultats (<code>DIR *.EXE | SORT | WC -l</code> = 272).

## Bash (BASH.PAS)


<b>Bash</b> (<code>BASH.EXE</code>) est l'interpréteur de commandes <code>bash</code> d'Unix pour OS2-Zero (compatible avec bash 5.2 : <code>BASH_VERSION</code>, syntaxe, commandes internes). C'est le portage de <code>/bin/sh</code> du dépôt <b>LINUX-0</b> (<code>KERNEL32/USR/SH.PAS</code>, en mode bash), qui remplaçait lui-même le petit <code>BASH.PAS</code> de Linux-0 ; les appels système de Linux-0 (<code>fork</code>, <code>pipe</code>, <code>dup2</code>, <code>execve</code>, <code>waitpid</code>) sont remplacés par une couche sur le noyau d'OS2-Zero (<code>CreateProcessA</code>, <code>SetStdHandle</code>, <code>WaitForSingleObject</code>, <code>GetExitCodeProcess</code>, fichiers temporaires). Un seul fichier source, compilé par OS2PC.
<ul>
	<li><b>Bureau</b> : deux objets à la fin du dossier <b>Système OS2-Zero</b>, affichés si <code>C:\BASH.EXE</code> existe : <b>Bash plein écran</b> (session plein écran nommée « Bash ») et <b>Bash en fenêtre</b> (fenêtre de Presentation Manager « Bash »). On le lance aussi depuis CMD.EXE : <code>BASH</code>, <code>BASH -c "commande"</code>, <code>BASH script.sh arguments</code>, <code>BASH --login</code>, <code>BASH --version</code>, <code>BASH /?</code> ; <code>exit</code> quitte et rend le code de sortie à CMD.EXE (<code>ERRORLEVEL</code>).</li>
	<li><b>Langage</b> : variables, paramètres <code>$1 $# $@ $? $! $$</code>, tableaux indexés et associatifs (<code>declare -A</code>), <code>declare -n</code>, développements <code>${v:-x} ${v#p} ${v//a/b} ${v^^} ${#v} ${v:1:3}</code>, accolades <code>{1..5}</code>, <code>$(( ))</code> et <code>(( ))</code>, <code>$( )</code> et <code>` `</code>, fonctions avec <code>local</code>, <code>if</code>, <code>while</code>, <code>until</code>, <code>for</code>, <code>for (( ; ; ))</code>, <code>case</code> (avec <code>;&amp;</code> et <code>;;&amp;</code>), <code>select</code>, <code>[[ ]]</code> avec <code>=~</code> et <code>BASH_REMATCH</code>, <code>test</code>, jokers, alias, <code>set -e -u -x</code>, <code>trap ... EXIT</code>, <code>PIPESTATUS</code>, et 60 commandes internes (<code>echo printf read mapfile declare export getopts pushd popd type command history jobs wait kill help</code>...).</li>
	<li><b>Tubes et redirections</b> : <code>|</code>, <code>&lt; &gt; &gt;&gt; 2&gt; 2&gt;&amp;1 &amp;&gt;</code>, <code>exec 3&gt;&amp;1</code>, documents <code>&lt;&lt;FIN</code> et <code>&lt;&lt;&lt; "texte"</code>, substitutions <code>&lt;( )</code> et <code>&gt;( )</code>, sous-interpréteurs <code>( )</code> qui n'ont pas d'effet sur l'interpréteur (variables, répertoire, <code>exit</code>). <code>/dev/null</code> est <code>NUL</code>. Un programme seul suivi de <code>&amp;</code> est lancé sans attendre (<code>jobs</code>, <code>wait</code>, <code>$!</code>).</li>
	<li><b>Programmes d'OS2-Zero</b> : cherchés dans le répertoire courant puis dans <code>PATH</code> (séparé par <code>;</code>), avec les extensions <code>.EXE .COM .CMD .BAT .SH</code> ; <code>DIR</code>, <code>COPY</code>, <code>DEL</code>, <code>MD</code>... et les fichiers <code>.CMD</code> passent par CMD.EXE (<code>COMSPEC</code>) ; un script <code>.SH</code>, sans extension ou commençant par <code>#!/bin/sh</code> ou <code>#!/bin/bash</code> est lu par BASH lui-même. Chemins avec <code>/</code> ou <code>\</code>, <code>cd D:/</code>, lignes CR LF (le CR est retiré à la lecture, ajouté à l'écriture).</li>
	<li><b>Éditeur de ligne</b> (plein écran, fenêtre et console COM1) : invite <code>[bash C:\]$ </code> (<code>PS1</code> avec <code>\w \u \h \t \d</code>...), flèches, Origine, Fin, Suppr, Ctrl+A, Ctrl+E, Ctrl+K, Ctrl+U, Ctrl+W, Ctrl+L, Échap (efface la ligne), Ctrl+flèches (mot par mot), Haut et Bas (historique, gardé dans <code>HOME\BASHHIST.TXT</code>), Tab (complète les noms de fichiers et de commandes ; deux fois : la liste), Ctrl+C (abandonne la ligne), Ctrl+D (quitte sur une ligne vide). Une longue ligne passe à la ligne suivante de l'écran et se corrige sur plusieurs lignes.</li>
	<li><b>Démarrage</b> : <code>C:\PROFILE.SH</code> puis <code>HOME\PROFILE.SH</code> (avec <code>--login</code>), puis <code>HOME\BASHRC.SH</code> et <code>$ENV</code> (interpréteur interactif) ; <code>HOME</code> vaut <code>C:\</code> par défaut ; <code>BASH_VERSION</code> = 5.2.0(1)-release, <code>OSTYPE</code> = os2, <code>SHLVL</code>. Messages en français (et dans les langues de <code>LANGUAGE</code>).</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : les objets Bash plein écran et Bash en fenêtre du dossier Système OS2-Zero" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BASH_DOSSIER.png" />

<img width="720" height="400" alt="OS2-Zero : Bash plein écran (tableau trié par un tube, fonction, $(( )), [[ =~ ]], tableau associatif, complétion par Tab, historique)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BASH_PLEINECRAN.png" />

<img width="640" height="480" alt="OS2-Zero : Bash en fenêtre (tube vers une boucle while read, fonction, case, printf, [[ -f ]])" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BASH_FENETRE.png" />

Limites : OS2-Zero n'a ni <code>fork</code> ni signaux ; les commandes d'un tube s'exécutent l'une après l'autre (la sortie de chacune passe par un fichier temporaire), un sous-interpréteur est une copie de l'état de BASH, restaurée ensuite ; <code>&amp;</code> ne met en arrière-plan qu'un programme seul (une commande interne, une fonction, un tube ou une liste s'exécutent au premier plan) ; Ctrl+C n'interrompt pas un programme lancé ; la ligne de commande d'un programme fait au plus 255 caractères ; la sortie d'erreur d'un programme d'OS2-Zero ne se redirige pas (le noyau ne le permet que pour l'entrée et la sortie standard) ; l'environnement d'OS2-Zero est commun à tout le système et ses noms sont en majuscules : <code>export</code> y écrit la variable et BASH remet en sortant l'environnement qu'il a trouvé ; <code>set -e</code> n'arrête pas l'interpréteur interactif (comme dans Linux-0). Les outils d'Unix (<code>cat</code>, <code>ls</code>, <code>head</code>, <code>tr</code>, <code>diff</code>, <code>env</code>, <code>sleep</code>) n'existent pas sur OS2-Zero : on utilise <code>TYPE</code> (par <code>cmd /c type</code>, car <code>type</code> est la commande interne de bash), <code>DIR</code>, <code>SORT</code>, <code>FIND</code>, <code>WC</code>, <code>GREP</code>. Dans une fenêtre, les 80 colonnes sont visibles (cellules de 7 points sur un écran de 640 points, voir plus bas).

Essais faits dans OS2-Zero (QEMU, console série COM1, plein écran et fenêtre) : les tests de Linux-0 (<code>KERNEL32/TESTS/U/bash</code>) <code>b01_arith</code> et <code>b02_arrays</code> donnent exactement le résultat attendu ; <code>b03_expand</code>, <code>b04_cond</code>, <code>b05_control</code> et <code>b06_misc</code> aussi, sauf les lignes qui demandent <code>cat</code>, <code>head</code>, <code>tr</code>, <code>diff</code>, <code>env</code>, <code>sleep</code>, <code>/etc/passwd</code>, <code>/tmp</code> ou <code>~root</code>, absents d'OS2-Zero. Un script propre à OS2-Zero : <code>sort &lt; F2.TXT</code>, <code>sort &lt; F2.TXT | find "e" | wc -l</code>, <code>n=$(wc -l &lt; F1.TXT)</code>, <code>while read -r a b ... done &lt; F1.TXT</code>, un tube vers une fonction, <code>( x=2; cd C:/ )</code> sans effet sur l'interpréteur, <code>$(exit 7)</code>, <code>( exit 3 )</code>, <code>exit</code> dans une fonction d'un sous-interpréteur, <code>&lt;&lt;FIN</code>, <code>&lt;&lt;&lt;</code>, <code>&lt;(sort F2.TXT)</code>, <code>&gt;(fonction)</code>, <code>2&gt;/dev/null</code>, <code>command -v sort</code> (<code>C:\SORT.EXE</code>), <code>PIPESTATUS</code> (<code>1 0 1</code>), <code>mkdir</code> et <code>rmdir</code> par CMD.EXE, <code>D:/*.TXT</code>, <code>[[ -f ... &amp;&amp; -d C:/ ]]</code>, <code>dir &gt; LISTE.TXT</code>, <code>del</code> ; un fichier <code>.CMD</code> avec paramètre ; <code>./S.SH a b</code> et <code>bash S.SH x</code> (code de sortie 9) ; <code>sort G.TXT &gt; H.TXT &amp;</code> puis <code>jobs</code> et <code>wait $!</code> ; <code>bash -c "..."</code> (<code>SHLVL</code> 2, code de sortie 6) ; <code>export</code> vu par un BASH fils et retiré de l'environnement après <code>exit</code> ; <code>read -p</code> et <code>sort</code> au clavier (Ctrl+Z puis Entrée) ; <code>exit 4</code>. Au clavier, en plein écran et en fenêtre : correction d'une ligne (flèches, Origine, Fin, Suppr, Ctrl+A/E/K/U/W/L, Échap), longue ligne de deux lignes rappelée par l'historique puis corrigée au début, Haut et Bas, Tab (un candidat, puis la liste de <code>BAS</code> : <code>BASEBALL.EXE BASH.EXE</code>), <code>exit</code> qui ferme la session ou la fenêtre et rend la main au bureau ; ensuite « Fenêtre OS/2 » s'ouvre toujours. Ctrl+flèches fonctionne en fenêtre et en plein écran (voir plus bas : <code>ReadKey</code> rend les codes du BIOS).

<b>Nouveau (presse-papiers).</b> Commandes internes <code>xclip</code> (<code>commande | xclip</code>, <code>xclip fichier</code>, <code>xclip -o</code>) et <code>xsel</code> (<code>-i</code>, <code>-o</code>, <code>-c</code>) : elles copient vers le presse-papiers du système et en collent, c'est-à-dire celui de Presentation Manager et de l'hôte VirtualBox (les LF deviennent CR LF à la copie, et l'inverse au collage). Dans Bash plein écran, Maj+Inser colle et Ctrl+Inser marque un rectangle de l'écran ; dans Bash en fenêtre, Maj+Inser et Ctrl+Inser passent par la fenêtre. Voir [Presse-papiers du système](Compatibilité-et-virtualisation#presse-papiers-du-système--plein-écran-fenêtre-os2-bash-bloc-notes).

## Commande GREP (GREP.PAS)


La commande <b>GREP</b> (<code>GREP.EXE</code>, invite de commandes) cherche des motifs dans des fichiers ou dans son entrée standard. C'est le portage de <code>/bin/grep</code> du dépôt <b>LINUX-0</b> (<code>KERNEL32/USR/GREP.PAS</code>) ; Grep pour OS2Zero (<code>ZGREP.EXE</code>, fenêtre de Presentation Manager) avait déjà repris son moteur d'expressions régulières, mais il manquait la commande elle-même.
<ul>
	<li><b>Motifs</b> : expressions régulières de base (par défaut) ou étendues (<code>-E</code> : <code>| + ? {n,m} ()</code>), chaînes fixes (<code>-F</code>), plusieurs motifs (<code>-e</code>, <code>-f fichier</code>), sans égard à la casse (<code>-i</code>), mot entier (<code>-w</code>), ligne entière (<code>-x</code>), lignes sans le motif (<code>-v</code>).</li>
	<li><b>Sortie</b> : numéros de ligne (<code>-n</code>), décalage en octets (<code>-b</code>), nombre de lignes (<code>-c</code>), noms des fichiers trouvés ou non (<code>-l</code>, <code>-L</code>), seulement la partie trouvée (<code>-o</code>), contexte (<code>-A</code>, <code>-B</code>, <code>-C</code>), au plus N lignes (<code>-m</code>), silencieux (<code>-q</code>) ; un fichier binaire donne « Fichier binaire X : motif trouvé » (<code>-a</code> pour le lire comme du texte). Les options à la DOS de l'ancien GREP (<code>/I /V /N /C /L /W /X</code>) restent acceptées ; <code>GREP /?</code> affiche l'aide.</li>
	<li><b>Fichiers</b> : CMD.EXE ne développe pas les jokers, GREP le fait (<code>GREP -n Begin *.PAS</code>, <code>GREP mot C:\DOC\*.TXT</code>) et écrit alors le nom du fichier devant chaque ligne ; <code>-r</code> parcourt un dossier et ses sous-dossiers, et <code>GREP -r mot *.PAS</code> n'y lit que les fichiers <code>.PAS</code> (<code>--include</code>, <code>--exclude</code>, <code>--exclude-dir</code> aussi).</li>
	<li><b>Entrée standard</b> : sans fichier, GREP se place à droite d'un tube (<code>DIR *.EXE | SORT | GREP -i "^z"</code>, <code>TYPE A.TXT | GREP -B 1 revoir</code>) ou après une redirection (<code>GREP Paris &lt; A.TXT</code>) ; au clavier, Ctrl+Z puis Entrée termine la saisie.</li>
	<li><b>OS/2</b> : le CR des lignes CR LF n'appartient pas à la ligne (<code>$</code> et <code>-x</code> fonctionnent), les lignes écrites finissent par CR LF, noms de fichiers sans égard à la casse, chemins avec <code>\</code> ; code de retour 0 (trouvé), 1 (rien) ou 2 (erreur), pour <code>IF ERRORLEVEL</code>. Messages en français.</li>
	<li><b>Portage</b> : les appels système de Linux-0 (<code>SysOpen</code>, <code>SysRead</code>, <code>SysOpenDir</code>...) sont remplacés par une petite couche sur le noyau (<code>CreateFileA</code>, <code>ReadFile</code>, <code>WriteFile</code>, <code>GetFileAttributesA</code>, <code>FindFirst</code>) ; le moteur lit la ligne par un pointeur au lieu de <code>Mem[0:x]</code>. Un seul fichier source, compilé par OS2PC.</li>
	<li><b>CMD.EXE</b> : un <code>|</code> ou un <code>&gt;</code> entre guillemets fait maintenant partie du paramètre (<code>GREP -E "^(Begin|End)" B.PAS</code>) ; avant, CMD y voyait un tube.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : la commande GREP dans une fenêtre OS/2 (joker, expression étendue, -r -l, après un tube, contexte -B)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GREP_EXEMPLES.png" />

<img width="640" height="480" alt="OS2-Zero : aide de la commande GREP (GREP /?)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GREP_AIDE.png" />

Essais faits dans OS2-Zero (QEMU, console série et fenêtre OS/2) : <code>-i</code>, <code>-n</code> avec <code>TG\*.TXT</code>, <code>-c -v</code>, <code>-E "^(Begin|End)"</code>, <code>-x "y = 7"</code>, <code>-w -o -E "[0-9]+"</code>, <code>-r -l -i</code>, <code>-r -n monde *.TXT</code>, <code>DIR *.EXE | GREP -i -c "\.exe"</code>, <code>DIR *.EXE | SORT | GREP -i "^z" | WC -l</code>, <code>-B 1</code> et <code>-A 1</code>, <code>GREP Paris &lt; A.TXT</code>, <code>"fichier$"</code> sur un fichier CR LF, code de retour avec <code>IF ERRORLEVEL 1</code>, fichier absent, dossier sans <code>-r</code>, expression invalide (<code>"(ab"</code>), fichier binaire, saisie au clavier terminée par Ctrl+Z, <code>GREP /?</code>.

## Corrections : fenêtres OS/2, clavier, SORT, FIND et OS2PC


Défauts relevés pendant le portage de Bash, corrigés ensuite :
<ul>
	<li><b>Fenêtre OS/2 (PMVIOP.DLL)</b> : les 80 colonnes de l'écran d'une session sont visibles. Sur un écran de 640 points, 80 cellules de 8 points plus le cadre et la barre de défilement ne tenaient pas : la fenêtre cachait les dernières colonnes (77 visibles dans la fenêtre de Bash, 78 dans celle de CMD.EXE), parce que le <code>WM_SIZE</code> de la première mise en place recalculait le nombre de colonnes avant que la largeur de la barre de défilement soit rajoutée. Les cellules font maintenant 7 points quand les colonnes ne tiennent pas en 8 points : le glyphe 8 × 16 perd sa dernière colonne, presque toujours vide (les caractères semi-graphiques restent jointifs) ; la sélection à la souris, le curseur et le menu suivent la nouvelle largeur. Sur un écran plus large (800 × 600 et plus), les cellules restent de 8 points.</li>
	<li><b>Focus du clavier (PMWIN.DLL)</b> : quand la fenêtre active est détruite (fin de Bash en fenêtre, <code>EXIT</code> dans une fenêtre OS/2...), <code>WinDestroyWindow</code> active la fenêtre de premier niveau qui était dessous (message <code>WM_ACTIVATE</code>, barre de titre) et lui rend le focus (sa zone client, ou le contrôle qui l'avait) : le dossier du bureau obéit de nouveau aux flèches et à Entrée sans clic.</li>
	<li><b>Ctrl+flèches (runtime d'OS2PC)</b> : <code>ReadKey</code> rend les codes du BIOS pour Ctrl et une touche de déplacement, comme Turbo Pascal sous DOS : Ctrl+← 115, Ctrl+→ 116, Ctrl+Origine 119, Ctrl+Fin 117, Ctrl+Pg.préc. 132, Ctrl+Pg.suiv. 118, Ctrl+↑ 141, Ctrl+↓ 145, Ctrl+Inser 146, Ctrl+Suppr 147. Avant, il rendait le code de balayage de la touche seule : en plein écran, Ctrl+← déplaçait d'un caractère dans Bash au lieu d'un mot. Les programmes compilés par OS2PC en profitent après une nouvelle compilation (c'est le cas de tout le CD).</li>
	<li><b>SORT</b> : un fichier absent donne « Fichier introuvable : NOM » et le code de retour 2, au lieu de « Runtime error 2 ».</li>
	<li><b>FIND</b> : option <code>/C</code> (nombre de lignes trouvées, par fichier : <code>-------- A.TXT : 3</code> ; seul le nombre pour l'entrée standard : <code>DIR | FIND /C "EXE"</code>), plusieurs fichiers et jokers avec leur répertoire (<code>FIND "Begin" C:\SRC\*.PAS</code>), fichier absent signalé, entrée standard vide sans ligne fantôme, code de retour 0 (trouvé), 1 (rien) ou 2 (erreur) pour <code>IF ERRORLEVEL</code>. L'aide (<code>FIND /?</code>) décrit <code>/C</code>.</li>
	<li><b>OS2PC, appel d'une procédure inconnue</b> : <code>Inconnue(3);</code> ne donnait qu'un avertissement (l'appel partait n'importe où) et <code>Inconnue;</code> seul ne donnait rien (l'instruction était ignorée). Les deux sont refusés comme un identificateur non déclaré, avec le numéro de ligne : « identificateur(s) non declare(s) (ligne) : INCONNUE(6) », puis « erreur 3 ».</li>
	<li><b>OS2PC, accolade dans un commentaire</b> : en Turbo Pascal, les commentaires <code>{ }</code> ne s'imbriquent pas ; un commentaire qui contient <code>${nom}</code> (bash) ou <code>{a,b}</code> se termine à la première <code>}</code>, et la suite du commentaire était lue comme du code, sans message clair (fausses « erreur 3 » sur des constantes déclarées plus loin). Une <code>}</code> hors d'un commentaire est maintenant une erreur, qui nomme le commentaire en cause : « le commentaire { } ouvert ligne 3 contient une '{' (ligne 3) : il se termine a la premiere '}' (ligne 3) ; les commentaires { } ne s'imbriquent pas (ecrire (* *) ou retirer l'accolade) », puis « '}' sans '{' ligne 4 ». Les modes <code>{$MODE FPC}</code> et <code>{$MODE OBJFPC}</code> imbriquent toujours les commentaires, comme Free Pascal.</li>
	<li><b>OS2PC, caractère <code>^Z</code></b> : après <code>=</code> et devant <code>;</code> ou <code>)</code>, <code>^Z</code> était toujours pris pour un type pointeur (<code>Type P = ^T;</code>) : <code>Until S = ^Z;</code> (EDLIN), <code>If (C = ^C) Then</code> ou <code>Const Fin = ^Z;</code> comparaient à autre chose que le caractère 26. Ce n'est plus un type que dans une section <code>Type</code>.</li>
	<li><b>Ce que ces contrôles ont trouvé dans le dépôt</b> : BROWSER appelait une procédure <code>FpuQuiet</code> qui n'existe pas (appel retiré : le mot de contrôle x87 est déjà chargé juste avant) ; COMP appelait <code>CursorOff</code> et <code>CursorOn</code>, propres à l'unité Crt de Free Pascal (déclarées vides pour OS2PC) ; des commentaires de CSDEV, ZGREP, WEBDEV, IRCCLI et PMWIN contenaient des accolades (<code>{expr}</code>, <code>{m,n}</code>, <code>{id, cb, ab}</code>...) et se terminaient trop tôt (réécrits sans accolades). Tous les programmes du CD se compilent avec ces contrôles.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : fenêtre OS/2 qui montre les 80 colonnes (ligne de 79 chiffres, FIND /C sur un tube et sur plusieurs fichiers)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/FENETRE_80COL.png" />

Essais faits dans OS2-Zero (QEMU, console série, plein écran et fenêtre) : une fenêtre OS/2 montre les 80 colonnes (<code>ECHO</code> de 79 chiffres, invite comprise) ; après <code>exit</code> dans Bash en fenêtre ou en plein écran, le dossier Système OS2-Zero reprend le clavier (flèches sans clic) ; dans Bash plein écran, <code>echo abc def</code> corrigé par Ctrl+← et Ctrl+→ donne <code>YabcZ Xdef</code> (déplacements d'un mot) ; <code>FIND /C "e" F1.TXT</code> (4), <code>FIND /C /I "BEGIN" F*.PAS F1.TXT</code> (2 et 0), <code>DIR *.EXE | FIND /C "EXE"</code> (272), <code>FIND /N "an" &lt; F1.TXT</code>, <code>IF ERRORLEVEL</code> après FIND sans résultat (1) et sur un fichier absent (2), <code>SORT ABSENT.TXT</code> (« Fichier introuvable », code 2) ; un programme d'essai compilé par OS2PC : <code>If S = ^Z</code>, <code>C := ^A</code> (1), <code>Repeat ... Until S = ^Z</code> (3 tours), <code>Type P = ^T</code> et <code>Const K = ^Z</code> (26).

## Commande HELP de CMD.EXE : toutes les commandes

<b>Corrigé.</b> <code>HELP</code> ne montrait que les commandes internes de CMD.EXE : GREP, IPCONFIG, XCOPY, FORMAT et les autres programmes en mode texte n'y étaient pas. HELP affiche maintenant deux listes :
<ul>
	<li>« Commandes internes de CMD.EXE » ;</li>
	<li>« Commandes externes » : les 66 commandes en mode texte livrées sur le CD (APPEND, ARJ, ATTRIB, BACKUP, BASH, CHKDSK, CURL, FDISK, FORMAT, GREP, IPCONFIG, MEM, MODE, PING, SORT, UNZIP, WGET, XCOPY...), une ligne chacune. Une commande n'est montrée que si son programme est présent (C:\NOM.EXE, ou dans le répertoire de CMD.EXE).</li>
</ul>
Quand la sortie n'est pas redirigée, la liste s'arrête à chaque écran plein (« Presse une touche pour continuer (Echap : fin)... » ; Échap ou Q arrête la liste). Les descriptions trop longues sont coupées entre deux mots, la suite étant placée sous la description. <code>HELP commande</code> donne l'aide d'une commande interne, comme avant, et maintenant aussi celle d'une commande externe : <code>HELP GREP</code> lance <code>GREP /?</code>. <code>HELP | MORE</code> et <code>HELP &gt; AIDE.TXT</code> donnent la liste sans pause.

<img width="640" height="480" alt="OS2-Zero : HELP dans une fenêtre OS/2, page des commandes externes (GREP, IPCONFIG...)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CMD_HELP.png" />

<img width="640" height="480" alt="OS2-Zero : HELP GREP affiche l'aide de la commande GREP" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CMD_HELP_GREP.png" />

<b>Corrigé (OS2PC, FindFirst).</b> En faisant cette liste, on a trouvé un défaut du runtime d'OS2PC. <code>FindFirst</code> (unité Dos) n'avait qu'un handle de recherche et ne fermait pas la recherche précédente quand elle n'avait pas été menée jusqu'au bout, et <code>FindClose</code> ne faisait rien. Chaque test d'existence d'un fichier par FindFirst (comme la fonction FileExist de CMD.EXE) gardait donc une recherche ouverte dans le noyau. Après une soixantaine de recherches, FindFirst échouait : HELP s'arrêtait à VMDISK, et une session de CMD.EXE ouverte longtemps finissait par ne plus trouver ses fichiers. Maintenant, FindFirst ferme d'abord la recherche précédente, et FindClose la ferme vraiment. Tous les programmes sont recompilés avec ce runtime.

Essayé dans OS2-Zero (QEMU, fenêtre OS/2) : HELP montre les deux listes page par page jusqu'à XDFCOPY ; HELP GREP et HELP IPCONFIG affichent l'aide de ces commandes.
