Les fichiers passent par le **routeur IFS** du noyau (Partie 11b), qui confie chaque lecteur à un pilote de système de fichiers (FSD). Les FSD sont des DLL chargées par la ligne `IFS=` de `CONFIG.SYS` (8 au plus), comme sous OS/2 : `HPFS.IFS` (le système de fichiers par défaut d'OS2-Zero), `NTFS.IFS`, `FAT32.IFS` (FAT12, FAT16 et FAT32 du disque dur, noms longs VFAT, formatage et démarrage), `SMB.IFS` (lecteurs réseau), `VBOXSF.IFS` (dossiers partagés de VirtualBox) et `RDPDR.IFS` (lecteurs du client du Bureau à distance, attaché par RDPSRV pendant une session, demande 392). Le noyau lit lui-même l'ISO 9660 du CD-ROM, le disque virtuel en mémoire et la disquette A: (FAT12/16, sans écriture).

Les commandes qui préparent les disques (FDISK, FORMAT, CHKDSK) sont décrites dans [Commandes](Commandes), et leurs versions graphiques (Partitionnement, Formatage, ScanDisk, Copie de disque) dans [Système OS2-Zero](Programmes-Système).

**Sur cette page :**

- [CD-ROM après un démarrage du disque dur](#cd-rom-après-un-démarrage-du-disque-dur)
- [Système de fichiers HPFS.IFS](#système-de-fichiers-hpfsifs)
- [Système de fichiers NTFS.IFS](#système-de-fichiers-ntfsifs)
- [Système de fichiers FAT32.IFS](#système-de-fichiers-fat32ifs)
- [Lecteurs réseau : Connecter un lecteur réseau (SMB.IFS, Windows Server, Samba)](#lecteurs-réseau--connecter-un-lecteur-réseau-smbifs-windows-server-samba)
- [Dossiers partagés de VirtualBox (VBOXSF.IFS)](#dossiers-partagés-de-virtualbox-vboxsfifs)
- [Lecteurs du client du Bureau à distance (RDPDR.IFS)](#lecteurs-du-client-du-bureau-à-distance-rdpdrifs)
- [CD en direct : fichiers du CD modifiables (copie sur écriture)](#cd-en-direct--fichiers-du-cd-modifiables-copie-sur-écriture)
- [Masques de recherche des FSD : règles d'OS/2 (corrigé)](#masques-de-recherche-des-fsd--règles-dos2-corrigé)

## CD-ROM après un démarrage du disque dur


Après une installation, OS2-Zero démarré du disque dur ne montrait plus le lecteur de CD-ROM sous VirtualBox. Aucun pilote ne manquait : le lecteur ATAPI (IDE ou SATA/AHCI) est piloté par le noyau lui-même. Trois défauts du noyau sont corrigés :

<ul>
	<li><b>UNIT ATTENTION</b> : VirtualBox rend « support peut-être changé » (6/28h) aux premières commandes qui suivent la mise sous tension ; au démarrage du CD-ROM, le BIOS les a déjà consommées, mais pas au démarrage du disque dur, et la lecture du descripteur de volume échouait. Le noyau envoie maintenant TEST UNIT READY et REQUEST SENSE (IDE et AHCI) : les UNIT ATTENTION sont consommées, un disque qui tourne encore (2/04h) est attendu jusqu'à 5 s, un lecteur vide (2/3Ah) est reconnu.</li>
	<li><b>Lecteur encore muet</b> : un lecteur ATAPI qui n'a reçu aucune commande peut rendre un état 0 ; il est maintenant reconnu à sa signature (14h/EBh).</li>
	<li><b>Lecteur vide au démarrage</b> : comme sous OS/2, le lecteur reçoit toujours sa lettre (D: après les partitions) et apparaît dans le dossier Lecteurs ; un disque inséré ou changé plus tard est lu au premier accès (vérification au plus toutes les 2 s).</li>
</ul>

Essais (QEMU, démarrage du disque dur) : CD présent (IDE) ; lecteur vide en IDE et en AHCI (q35), puis insertion de <code>OS2CD.ISO</code> par le moniteur (<code>DIR D:\CMD.EXE</code> le trouve), éjection, puis insertion de <code>OS2INST.ISO</code> (<code>INSTALL.EXE</code> trouvé).

<img width="640" height="480" alt="OS2-Zero démarré du disque dur : le dossier Lecteurs montre le lecteur de CD-ROM D:" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/LECTEURS_CDROM.png" />

## Système de fichiers HPFS.IFS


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

## Système de fichiers NTFS.IFS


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

<img width="640" height="480" alt="OS/2-0 démarré d'un disque dur en NTFS" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NTFS_BUREAU.png" />

## Système de fichiers FAT32.IFS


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

<img width="640" height="480" alt="Installation : choix du système de fichiers FAT32" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/FAT32_FORMAT.png" />

<img width="640" height="480" alt="Installation terminée sur une partition FAT32" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/FAT32_INSTALL.png" />

<img width="640" height="480" alt="OS2-Zero démarré d'un disque dur en FAT32" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/FAT32_BUREAU.png" />

<b>Corrigé : noms longs accentués.</b> Un nom comme <code>été.txt</code> tient en 8 + 3 caractères. FAT32.IFS l'écrivait donc <b>sans nom long</b> : seulement l'entrée 8.3 <code>ÉTÉ     TXT</code>, avec le É de la page de codes 850 et l'indicateur « nom en minuscules » de Windows NT. Cet indicateur ne vaut que pour les lettres A à Z, et le nom relu devenait <code>ÉtÉ.txt</code>, dans OS2-Zero comme ailleurs. Sous Linux et sous Windows, l'octet du É dépend en outre de la page de codes du système qui lit le disque : le nom s'y lisait autrement (<code>_t_.txt</code>, par exemple, quand le caractère n'existe pas dans cette page). Ce défaut avait été trouvé pendant les essais de <a href="Commandes">TAR</a> (demande 390).

Maintenant :

<ul>
	<li>un nom qui contient un caractère hors ASCII (lettre accentuée, €, etc.) reçoit <b>toujours un nom long</b> (UTF-16), qui garde le nom exact ;</li>
	<li>son <b>nom court</b> n'a que des caractères ASCII : les lettres accentuées y perdent leur accent, comme le fait Windows (<code>été.txt</code> → <code>ETE~1.TXT</code>, <code>Répertoire numéro 1</code> → <code>REPERT~1</code>, <code>Ça marche.sys</code> → <code>CAMARC~1.SYS</code>, <code>crème brûlée.txt</code> → <code>CREMEB~1.TXT</code>) ; les autres caractères deviennent <code>_</code> ;</li>
	<li>à la lecture, un nom 8.3 sans nom long écrit par un autre système avec l'indicateur de minuscules (mtools écrit ainsi <code>café.txt</code>) est mis en minuscules, lettres accentuées comprises : il se lit <code>café.txt</code> et non plus <code>cafÉ.txt</code>.</li>
</ul>

Essais dans QEMU (CD d'OS2-Zero, disque FAT32 de 100 Mo créé sous Linux par mkfs.fat, avec <code>café.txt</code> et <code>Noël.doc</code> copiés par mtools) :

<ul>
	<li>DIR liste les deux fichiers sous leur vrai nom ;</li>
	<li><code>ECHO Bonjour &gt; D:\été.txt</code>, <code>MD "D:\Répertoire numéro 1"</code>, COPY vers <code>Ça marche.sys</code> dans ce dossier, <code>ECHO x &gt; D:\ÉCOLE.TXT</code>, REN vers <code>crème brûlée.txt</code> et DEL donnent les noms attendus dans DIR et dans l'Explorateur ;</li>
	<li><code>TYPE D:\ÉTÉ.TXT</code> trouve <code>été.txt</code> : la comparaison ne tient pas compte de la casse, accents compris ;</li>
	<li>sous Linux, mtools relit tous ces noms longs correctement, avec les noms courts ASCII ci-dessus, et <code>fsck.fat</code> trouve le volume sans erreur.</li>
</ul>

<img width="640" height="480" alt="Explorateur : noms accentués sur une partition FAT32" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/FAT32_ACCENTS.png" />

## Lecteurs réseau : Connecter un lecteur réseau (SMB.IFS, Windows Server, Samba)


L'Explorateur OS2-Zero monte maintenant un dossier partagé d'un serveur Windows (Windows Server 2019, 2016, 2022, Windows 10 et 11) ou Samba comme une unité d'OS/2-0 : menu <b>Outils → Connecter un lecteur réseau…</b>, ou bouton 2 sur le <b>Poste de travail</b> (dans l'arbre ou dans le contenu). C'est la boîte de Pasdows 95, faite ici des contrôles de Presentation Manager (liste déroulante, champs de saisie, case à cocher, boutons) :

<img width="640" height="480" alt="OS/2-0 : la boîte Connecter un lecteur réseau de l'Explorateur OS2-Zero (lecteur, chemin \\serveur\partage, nom d'utilisateur, mot de passe, Se reconnecter à l'ouverture de session)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EXPLORATEUR_RESEAU.png" />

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

<img width="800" height="600" alt="OS/2-0 : la boîte Connexion du lecteur réseau de l'Explorateur OS2-Zero pendant l'attente d'un serveur muet (étapes cochées, indicateur sur Négociation du protocole SMB 2, barre de progression, paquets envoyés et reçus, graphique, Le serveur ne répond pas encore : 7,0 s, bouton Annuler)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/RESEAU_PROGRESSION.png" />
<img width="800" height="600" alt="OS/2-0 : la boîte Connexion du lecteur réseau après un mauvais mot de passe (Authentification NTLMv2 en rouge, Nom d'utilisateur ou mot de passe incorrect, boutons Réessayer et Fermer)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/RESEAU_PROGRESSION_ECHEC.png" />
<img width="800" height="600" alt="OS/2-0 : la boîte Connexion du lecteur réseau une fois le partage Samba connecté (huit étapes cochées, barre verte à 100 %, Le lecteur E: est connecté)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/RESEAU_PROGRESSION_OK.png" />

<img width="640" height="480" alt="OS/2-0 : un partage Samba monté en E: et ouvert dans l'Explorateur OS2-Zero (dossiers, fichiers, 18,29 Go libres)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EXPLORATEUR_RESEAU_LECTEUR.png" />
<img width="640" height="480" alt="OS/2-0 : le Poste de travail de l'Explorateur OS2-Zero avec le lecteur réseau et son menu contextuel Ouvrir, Déconnecter, Propriétés" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EXPLORATEUR_RESEAU_POSTE.png" />

<table>
	<tr><th>Élément</th><th>Rôle</th></tr>
	<tr><td><b>SMB.IFS</b> (DLL/SMB.PAS)</td><td>Système de fichiers installable <b>distant</b> (<code>FS_NAME</code> = <code>SMB</code>), comme le Requester de LAN Server : client <b>SMB2</b> (dialectes 2.0.2 et 2.1 ; Windows Server 2019 les accepte toujours, SMB1 n'est pas utilisé), session <b>NTLMv2</b> dans SPNEGO, messages <b>signés</b> (HMAC-SHA256, exigé par les contrôleurs de domaine et par <code>server signing = mandatory</code> de Samba), MD4, MD5, HMAC-MD5 et SHA-256 écrits en Pascal. Il porte le client SMB de Pasdows 95 vers les points d'entrée FS_* d'OS/2 : FS_ATTACH (attacher, détacher, informations), FS_OPENCREATE, FS_READ, FS_WRITE, FS_CHGFILEPTR, FS_CLOSE, FS_FINDFIRST/FINDNEXT/FINDCLOSE (QUERY_DIRECTORY, FILEFINDBUF3 avec dates et attributs), FS_PATHINFO et FS_FILEINFO, FS_MKDIR, FS_RMDIR, FS_DELETE, FS_MOVE (renommage), FS_NEWSIZE, FS_FILEATTRIBUTE, FS_FSINFO (espace libre : FileFsSizeInformation) ; FS_COPY laisse la copie au noyau. Lectures et écritures par blocs de la taille négociée avec le serveur ; une connexion perdue (serveur redémarré, réseau coupé) est rouverte à l'accès suivant. Le transport passe par les sockets de TCPIP32.DLL (port 445). Le point d'entrée <code>SMBLASTERROR</code> donne le texte de la dernière erreur (statut NT du serveur).</td></tr>
	<tr><td><b>DosFSAttach</b>, <b>DosQueryFSAttach</b> (DOSCALLS.DLL)</td><td>L'API d'OS/2 des unités distantes : <code>DosFSAttach("Z:", "SMB", "\\serveur\partage" 0 utilisateur 0 mot de passe 0, cb, FS_ATTACH)</code> attache l'unité, <code>FS_DETACH</code> la détache ; <code>DosQueryFSAttach</code> rend <code>FSAT_REMOTEDRV</code> (4), le nom du FSD (<code>SMB</code>) et le chemin réseau. Le noyau charge <code>C:\SMB.IFS</code> à la première demande (pas de ligne <code>IFS=</code> à ajouter) et lui envoie toutes les opérations de l'unité (<code>KrnDiskCtl</code> 13, 14 et 15).</td></tr>
	<tr><td><b>NET.EXE</b> (NET.PAS)</td><td>La commande <code>NET USE</code> du Requester d'OS/2 à l'invite : <code>NET USE</code> (liste), <code>NET USE Z: \\serveur\partage [motdepasse | *] [/USER:[domaine\]nom]</code>, <code>NET USE * …</code> (première lettre libre en partant de Z:), <code>NET USE Z: /DELETE</code>. <code>*</code> demande le mot de passe sans l'afficher.</td></tr>
</table>

Pour un serveur Windows Server 2019 : partager le dossier (Propriétés → Partage → Partage avancé, et les droits NTFS du compte), vérifier que le pare-feu laisse passer le « Partage de fichiers et d'imprimantes (SMB-Entrée) », port TCP 445. Le nom NetBIOS seul d'un serveur n'est pas résolu (pas de diffusion NetBIOS) : utiliser son nom DNS ou son adresse IP. Sous VirtualBox, la carte en NAT atteint un serveur du réseau local par son adresse IP ; en « accès par pont », OS/2-0 est sur le même réseau que le serveur. Essais : Samba 4 (signature obligatoire, NTLMv2 seulement) depuis QEMU, avec copie de fichiers de 165 Ko et 1,1 Mo dans les deux sens (identiques), MD, REN, RD, DEL, DIR avec les dates, connexion permanente rétablie au redémarrage d'une installation sur disque dur.

## Dossiers partagés de VirtualBox (VBOXSF.IFS)


Dans une machine virtuelle VirtualBox, les dossiers de <b>Configuration → Dossiers partagés</b> (par exemple <code>BACKUP</code>, un dossier de l'hôte) se connectent maintenant comme une unité d'OS/2-0. Windows les montre sous le nom <code>\\VBOXSVR\BACKUP</code>, mais <code>VBOXSVR</code> n'est pas un serveur SMB : ils passent par le périphérique d'intégration de VirtualBox (VMMDev), sans réseau. La boîte <b>Connecter un lecteur réseau</b> de l'Explorateur OS2-Zero a deux boutons radio, <b>(•) Réseau</b> et <b>( ) VirtualBox</b> : avec VirtualBox, le champ devient <i>Dossier partagé</i> et l'on tape seulement le nom (<code>BACKUP</code>) ; le nom d'utilisateur et le mot de passe sont grisés. Un chemin <code>\\VBOXSVR\nom</code> tapé en mode Réseau passe aussi par VirtualBox (c'est ce chemin, envoyé à SMB.IFS, qui échouait). « Se reconnecter à l'ouverture de session » fonctionne comme pour un partage SMB. À l'invite : <code>NET USE Z: \\VBOXSVR\BACKUP</code>.

<img width="640" height="480" alt="OS/2-0 : la boîte Connecter un lecteur réseau de l'Explorateur OS2-Zero en mode VirtualBox (dossier partagé BACKUP)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EXPLORATEUR_VIRTUALBOX.png" />
<img width="640" height="480" alt="OS/2-0 : l'Explorateur OS2-Zero après la connexion : unité E: « BACKUP sur 'VBOXSVR' » avec le contenu du dossier partagé de l'hôte" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EXPLORATEUR_VIRTUALBOX2.png" />

<table>
	<tr><th>Élément</th><th>Rôle</th></tr>
	<tr><td><b>VBOXSF.IFS</b> (DLL/VBOXSF.PAS)</td><td>Système de fichiers installable distant (<code>FS_NAME</code> = <code>VBOXSF</code>) qui remplace le pilote VBoxSF des Additions invité de VirtualBox. Il programme le VMMDev (PCI 80EE:CAFE) comme VBOXGST.DLL : requêtes HGCM <i>Connect</i> (service <code>VBoxSharedFolders</code> de l'hôte), <i>Call32</i> et <i>Disconnect</i> dont l'adresse est écrite dans le port du périphérique, réponses différées (<code>VINF_HGCM_ASYNC_EXECUTE</code>) attendues sur le drapeau <code>VBOX_HGCM_REQ_DONE</code>, tampons <i>LinAddr</i> dans la région des DLL (adresse linéaire = adresse physique). Fonctions du service (shflsvc.h) : MAP_FOLDER, CREATE (ouvrir, créer, remplacer, consulter), READ, WRITE, CLOSE, LIST, INFORMATION (taille, heures, attributs, espace du volume), REMOVE, RENAME, FLUSH, UNMAP_FOLDER ; noms en UTF-16 convertis depuis et vers la page de codes 850, heures RTTIMESPEC converties en date et heure DOS. Points d'entrée FS_* comme SMB.IFS (DIR, TYPE, COPY, MD, RD, DEL, REN, ATTRIB, espace libre). <code>VBOXSFLASTERROR</code> donne le texte de la dernière erreur : « Ce PC n'est pas une machine virtuelle VirtualBox », « Le dossier partagé BACKUP n'existe pas dans les paramètres de la machine VirtualBox »…</td></tr>
	<tr><td><b>DosFSAttach</b></td><td><code>DosFSAttach("Z:", "VBOXSF", "BACKUP" 0 "" 0 "" 0, cb, FS_ATTACH)</code> ; le noyau charge <code>C:\VBOXSF.IFS</code> à la première demande. NET USE, l'Explorateur et le bureau (connexions permanentes) choisissent VBOXSF pour <code>\\VBOXSVR\…</code>.</td></tr>
</table>

Essais : QEMU n'a pas de VMMDev ; un transport d'essai de VBOXSF.IFS (<code>VBOXSFTEST</code>, appelé seulement par le programme d'essai) envoie les mêmes requêtes HGCM, avec le contenu de leurs tampons, à un simulateur de l'hôte écrit d'après shflsvc.h (un dossier Linux partagé sous le nom BACKUP). Depuis OS/2-0 dans QEMU : NET USE, DIR (racine, sous-dossiers, nom accentué), TYPE, COPY dans les deux sens (fichier de 200 Ko identique), MD, RD, REN, DEL, ATTRIB +R, refus d'effacer un fichier en lecture seule, dossier inconnu, et la boîte de l'Explorateur. Le chemin du vrai VMMDev (port d'entrée-sortie) est celui de VBOXGST.DLL ; il n'a pas pu être essayé ici, faute de VirtualBox.

## Lecteurs du client du Bureau à distance (RDPDR.IFS)


Nouveau (demande 392) : quand un client du Bureau à distance (Connexion Bureau à distance de Windows, case <b>Lecteurs</b> ; FreeRDP, <code>/drive:nom,chemin</code>) partage ses lecteurs avec le <a href="Serveurs#nouveau-demande-392--lecteurs-du-client-partagés">Serveur Bureau à distance</a> (RDPSRV), chacun devient une unité d'OS2-Zero le temps de la session : la première lettre libre à partir de <b>R:</b> (réglable dans RDPSRV), nom de volume = nom du partage, « partage sur 'poste' (R:) » dans l'Explorateur. CMD.EXE, l'Explorateur, le Bloc-notes, North Commander et tous les programmes y lisent et y écrivent comme sur un disque local. L'unité est détachée à la fin de la session ou quand le client retire le lecteur.

<img width="640" height="480" alt="OS2-Zero : Explorateur OS2-Zero, unité R: « partage sur 'vm' » : fichiers du poste client du Bureau à distance" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/RDPSRV_LECTEURS_EXPLORATEUR.png" />

<table>
	<tr><th>Élément</th><th>Rôle</th></tr>
	<tr><td><b>RDPDR.IFS</b> (<a href="https://github.com/gladir/OS2-0/blob/main/DLL/RDPDR.PAS">DLL/RDPDR.PAS</a>)</td><td>Système de fichiers installable distant (<code>FS_NAME</code> = <code>RDPDR</code>), sans matériel : il ne parle à personne lui-même. Chaque appel du routeur IFS (FS_OPENCREATE, FS_READ, FS_WRITE, FS_FINDFIRST, FS_PATHINFO, FS_FILEATTRIBUTE, FS_MOVE, FS_DELETE, FS_MKDIR, FS_RMDIR, FS_NEWSIZE, FS_FSINFO...) devient une ou plusieurs <b>requêtes élémentaires</b> (ouvrir/créer, fermer, lire, écrire, lire ou changer des informations, espace du volume, lister un dossier) déposées dans une boîte aux lettres, puis le FSD attend la réponse (<code>DosSleep</code>, 30 s au plus ; le client est loin). Les variables d'une DLL étant communes à tous les processus, la boîte aux lettres est une simple zone de la DLL. Exports propres : <code>RDPDRNEXT</code> (RDPSRV prend la requête en attente), <code>RDPDRDONE</code> (RDPSRV rend la réponse), <code>RDPDRONLINE</code>, <code>RDPDRDRIVES</code>, <code>RDPDRLASTERROR</code>.</td></tr>
	<tr><td><b>RDPSRV</b></td><td>Charge <code>C:\RDPDR.IFS</code> (<code>DosLoadModule</code>, <code>DosQueryProcAddr</code>), attache chaque lecteur annoncé par <code>DosFSAttach("R:", "RDPDR", "\\poste\partage" 0 "" 0, cb, FS_ATTACH)</code> (<code>"R"</code> à la place de la chaîne vide en lecture seule) (le noyau charge lui aussi <code>C:\RDPDR.IFS</code> à la première demande, comme SMB.IFS et VBOXSF.IFS), vide la boîte aux lettres à chaque tour de sa boucle et traduit chaque requête en IRP du canal <code>rdpdr</code> (MS-RDPEFS), vérifie les réponses du client et les rend au FSD ; <code>FS_DETACH</code> à la fin.</td></tr>
	<tr><td><b>Noms</b></td><td>Page 850 ↔ UTF-16 (noms longs, espaces, accents ; un caractère absent de la page 850 devient « _ ») ; masques de recherche d'OS/2 (même <code>MatchMask</code> que les autres FSD, voir plus bas), appliqués par le FSD ; <code>.</code> et <code>..</code> ajoutés par le FSD, à l'heure du dossier. Un client sous Linux ou macOS distingue les majuscules : si le client ne trouve pas un nom, le FSD relit chaque dossier du chemin et reprend la casse exacte du client (<code>R:\sous\dedans.txt</code> → <code>Sous/dedans.txt</code>), aussi pour supprimer ou renommer un dossier.</td></tr>
	<tr><td><b>Débit</b></td><td>Une requête à la fois ; lecture anticipée (une lecture courte demande 60 Ko au client, gardés pour les lectures suivantes) et écriture différée (les écritures qui se suivent sont réunies jusqu'à 60 Ko ; une erreur d'écriture est rendue à la fermeture ou au DosResetBuffer). Espace libre : les unités d'allocation du client sont ramenées à des secteurs de 512 octets (FreeRDP sous Linux annonce 4 096 secteurs d'un octet) ; gardé 5 s.</td></tr>
	<tr><td><b>Lecture seule</b></td><td>Case « Lecteurs en lecture seule » de RDPSRV (<code>DrivesReadOnly=1</code>) : l'unité est attachée en lecture seule (FS_ATTACH reçoit <code>"R"</code> après le nom du partage) ; le FSD rend « disque protégé en écriture » pour toute écriture, création, suppression, renommage ou changement d'attributs, et RDPSRV refuse aussi, de son côté, toute requête de ce genre.</td></tr>
</table>

Limites : pas d'attributs étendus ni de verrous partagés avec le client ; heure en temps universel (celle que rend le client) ; un fichier encore ouvert quand la session se ferme rend une erreur. Essais (QEMU et Linux, xfreerdp) : voir la section du <a href="Serveurs#nouveau-demande-392--lecteurs-du-client-partagés">Serveur Bureau à distance</a>.

## CD en direct : fichiers du CD modifiables (copie sur écriture)

<b>Nouveau.</b> Sur le CD en direct, un fichier de C: venu du CD-ROM peut maintenant être modifié, remplacé, effacé, renommé ou changé d'attributs. Le noyau le recopie dans le disque virtuel à la première écriture (ouvrir en écriture ne copie rien) ; la copie masque celle du CD. Un fichier effacé reste caché par une entrée « supprimée ». Tout est perdu à l'arrêt ; le disque virtuel a 128 entrées. Les répertoires du CD restent en lecture seule. COPY de CMD.EXE signale maintenant les erreurs (« Impossible de créer … », « Erreur d'écriture dans … ») au lieu d'annoncer « 1 fichier copié ». Essais : COPY, DEL, REN, ECHO >, ECHO >>, Bloc-notes et Personal Pascal d'ATARIST (C:\ATARIST\BONJOUR.PAS modifié, recompilé et exécuté).

<img width="640" height="480" alt="Bloc-notes : fichier du CD modifié" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CDDIRECT_BLOCNOTES.png" />
<img width="640" height="480" alt="Personal Pascal : source du CD recompilé" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CDDIRECT_PERSPASCAL.png" />

Limites : une autre poignée déjà ouverte en lecture continue de lire le CD ; les répertoires du CD ne se suppriment ni ne se renomment ; chaque copie, masque ou fichier en mémoire prend une des 128 entrées du disque virtuel. Le schéma 14 de l'application Architecture (Systèmes de fichiers → Routeur IFS) le mentionne dans la boîte « Lecteurs spéciaux ».

<img width="640" height="480" alt="Architecture : routeur IFS, C: du CD en copie sur écriture" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ARCHITEC_VUE14_IFS.png" />

## Masques de recherche des FSD : règles d'OS/2 (corrigé)

<b>Corrigé.</b> HPFS.IFS, FAT32.IFS et NTFS.IFS comparaient le nom entier au masque de FS_FINDFIRST. Un masque terminé par un point ne trouvait donc rien : <code>DIR A*.</code> ne donnait pas le répertoire ADA, alors que sous OS/2 ce masque désigne les noms sans extension. SMB.IFS et VBOXSF.IFS, eux, rendaient au contraire tous les noms en A, extensions comprises. Les cinq FSD (<code>MatchMask</code>, et <code>Glob</code> pour les trois premiers) suivent maintenant les règles d'OS/2, qui sont aussi celles du noyau pour le CD-ROM et le disque virtuel :
<ul>
<li><code>*</code> et <code>*.*</code> : tout ;</li>
<li><code>*.</code> et <code>A*.</code> : seulement les noms sans point ;</li>
<li><code>NOM.*</code> : accepte aussi <code>NOM</code> ;</li>
<li><code>?</code> : un caractère, ou aucun en fin de nom ou devant le point (<code>A?.TXT</code> trouve <code>A.TXT</code>).</li>
</ul>
Le même <code>MatchMask</code> sert aux notifications de changement (DosFindNotify). FAT32.IFS compare toujours aussi le nom court 8.3. Détails et essais : [Masques sans extension](Commandes#masques-sans-extension--dir-a-et-dir--corrigé).
