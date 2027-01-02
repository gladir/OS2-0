Le dossier **Système OS2-Zero** du bureau regroupe les outils du système : Architecture, Outil de migration, Virtualisation, Émulateur PC, North Commander, ScanDisk, Formatage, Copie de disque, Partitionnement des disques, Grep pour OS2Zero, Éditeur Hex, Archive compressé, Cléorium, Émulateur NES, Émulateur PS1, Bash, WIN-OS/2, Zero PowerSheller, Atari ST, Amiga, OS-9 Level I et OS-9 Level II (plein écran et en fenêtre), Informations système et UPS ; son dossier Configuration du système contient aussi Température et voltage et Configuration des unités (nouveau, demande 165), ainsi que [Gestion de l'alimentation](#gestion-de-lalimentation-appsalimentpas-nouveau-demande-225) (nouveau, demande 225). Bash est décrit avec les [Commandes](Commandes), Virtualisation et l'Émulateur PC dans [Compatibilité et virtualisation](Compatibilité-et-virtualisation) et Architecture dans [Architecture](Architecture).

Le dossier **Système OS2-Zero** du bureau regroupe les outils du système : Architecture, Outil de migration, Virtualisation, Émulateur PC, North Commander, ScanDisk, Formatage, Copie de disque, Partitionnement des disques, Grep pour OS2Zero, Éditeur Hex, Archive compressé, Cléorium, Émulateur NES, Émulateur PS1, Bash, WIN-OS/2, Zero PowerSheller, Atari ST, Amiga, Émulateur C64, OS-9 Level I et OS-9 Level II (plein écran et en fenêtre), Informations système et UPS. Bash est décrit avec les [Commandes](Commandes), Virtualisation et l'Émulateur PC dans [Compatibilité et virtualisation](Compatibilité-et-virtualisation) et Architecture dans [Architecture](Architecture).

Le dossier **Système OS2-Zero** du bureau regroupe les outils du système : Architecture, Outil de migration, Virtualisation, Émulateur PC, North Commander, ScanDisk, Formatage, Copie de disque, Partitionnement des disques, Grep pour OS2Zero, Éditeur Hex, Archive compressé, Cléorium, Émulateur NES, Émulateur PS1, Bash, WIN-OS/2, Zero PowerSheller, Atari ST, Amiga, Apple II, OS-9 Level I et OS-9 Level II (plein écran et en fenêtre), Informations système et UPS. Bash est décrit avec les [Commandes](Commandes), Virtualisation et l'Émulateur PC dans [Compatibilité et virtualisation](Compatibilité-et-virtualisation) et Architecture dans [Architecture](Architecture).

**Sur cette page :**

- [Système OS2-Zero : ScanDisk (SCANDISK.PAS)](#système-os2-zero--scandisk-scandiskpas)
- [Système OS2-Zero : Formatage (FORMATER.PAS)](#système-os2-zero--formatage-formaterpas)
- [Système OS2-Zero : Copie de disque (COPYDISK.PAS)](#système-os2-zero--copie-de-disque-copydiskpas)
- [Menus contextuels des lecteurs : Analyser/Réparer, Formater, Copier le disque](#menus-contextuels-des-lecteurs--analyserréparer-formater-copier-le-disque)
- [Partitionnement des disques (FDISKPM.PAS)](#partitionnement-des-disques-fdiskpmpas)
- [Système OS2-Zero : Outil de migration (APPS/MIGTOOLS.PAS)](#système-os2-zero--outil-de-migration-appsmigtoolspas)
- [Alibaba Cloud (ECS) (nouveau)](#alibaba-cloud-ecs-nouveau)
- [North Commander (APPS/NC.PAS) : gestionnaire de fichiers à deux panneaux](#north-commander-appsncpas--gestionnaire-de-fichiers-à-deux-panneaux)
- [North Commander : associations des extensions (nouveau)](#north-commander--associations-des-extensions-nouveau)
- [North Commander : mode texte (plein écran, SSH) (nouveau, demande 156)](#north-commander--mode-texte-plein-écran-ssh-nouveau-demande-156)
- [North Commander : éditeur interne, lignes de plus de 255 caractères (corrigé, demande 326)](#north-commander--éditeur-interne-lignes-de-plus-de-255-caractères-corrigé-demande-326)
- [North Commander : coloration syntaxique dans l'éditeur, F6 (nouveau, demande 328)](#north-commander--coloration-syntaxique-dans-léditeur-f6-nouveau-demande-328)
- [North Commander : répertoire parent par Ctrl+PgUp ou Retour arrière (demande 329)](#north-commander--répertoire-parent-par-ctrlpgup-ou-retour-arrière-demande-329)
- [Grep pour OS2Zero (APPS/ZGREP.PAS)](#grep-pour-os2zero-appszgreppas)
- [Éditeur Hex (APPS/HEXEDIT.PAS)](#éditeur-hex-appshexeditpas)
- [Archive compressé (APPS/ARCHIVE.PAS)](#archive-compressé-appsarchivepas)
- [Cléorium (CLEORIUM.PAS) : gestionnaire de mots de passe](#cléorium-cleoriumpas--gestionnaire-de-mots-de-passe)
- [Émulateur NES (NES.PAS)](#émulateur-nes-nespas)
- [Émulateur PS1 (PS1.PAS)](#émulateur-ps1-ps1pas)
- [Système OS2-Zero : WIN-OS/2 (APPS/WINOS2.PAS)](#système-os2-zero--win-os2-appswinos2pas)
- [Zero PowerSheller (ZPSHELL.PAS)](#zero-powersheller-zpshellpas)
- [Atari ST (APPS/ATARIST.PAS)](#atari-st-appsataristpas)
- [Amiga (APPS/AMIGA.PAS)](#amiga-appsamigapas)
- [Émulateur C64 (APPS/C64.PAS)](#émulateur-c64-appsc64pas)
- [Apple II (APPS/APPLE2.PAS)](#apple-ii-appsapple2pas)
  - [Nouveau (demande 153) : DOS 3.3 et ProDOS](#nouveau-demande-153--dos-33-et-prodos)
- [OS-9 Level I (APPS/OS9.PAS)](#os-9-level-i-appsos9pas)
- [OS-9 Level II et Multi-Vue (APPS/OS9.PAS /L2)](#os-9-level-ii-et-multi-vue-appsos9pas-l2)
- [Informations système (SYSINFO.PAS)](#informations-système-sysinfopas)
- [Système OS2-Zero : UPS (APPS/UPS.PAS) (nouveau)](#système-os2-zero--ups-appsupspas-nouveau)
- [Température et voltage (APPS/CAPTEURS.PAS) (nouveau)](#température-et-voltage-appscapteurspas-nouveau)
- [Configuration des unités (DDINSTAL.PAS) (nouveau, demande 165)](#configuration-des-unités-ddinstalpas-nouveau-demande-165)
- [Son (SOUND.PAS) (nouveau, demande 174)](#son-soundpas-nouveau-demande-174)
- [Gestion de l'alimentation (APPS/ALIMENT.PAS) (nouveau, demande 225)](#gestion-de-lalimentation-appsalimentpas-nouveau-demande-225)
- [COS (Cray-1) (APPS/COS.PAS) (nouveau, demande 399)](#cos-cray-1-appscospas-nouveau-demande-399)

## Système OS2-Zero : ScanDisk (SCANDISK.PAS)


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

<img width="640" height="480" alt="OS2-Zero : ScanDisk a vérifié l'unité D: (HPFS) : étapes cochées et carte du disque" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SCANDISK.png" />
<img width="640" height="480" alt="OS2-Zero : ScanDisk pendant le balayage de surface d'une unité FAT32" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SCANDISK_S.png" />
<img width="640" height="480" alt="OS2-Zero : ScanDisk a trouvé deux erreurs et propose de faire corriger le volume par HPFS.IFS" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SCANDISK_Q.png" />
<img width="640" height="480" alt="OS2-Zero : rapport de ScanDisk après la correction du volume HPFS" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SCANDISK_F.png" />
<img width="640" height="480" alt="OS2-Zero : rapport de ScanDisk d'une unité HPFS sans erreur" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SCANDISK_R.png" />

## Système OS2-Zero : Formatage (FORMATER.PAS)


<b>Formatage</b> (dossier <b>Système OS2-Zero</b> du bureau, <code>C:\FORMATER.EXE</code>) formate une disquette, une partition d'un disque dur ou d'une clé USB, l'espace libre d'un disque, un disque entier ou le disque virtuel, dans une fenêtre de Presentation Manager à l'apparence de Warp 3 (menus Fichier, Options et Aide, cadres gravés, boutons de PM). <code>FORMATER [unité:]</code> choisit l'unité au démarrage : c'est ainsi que le menu « Formater le disque... » d'un lecteur le lance.

<ul>
	<li><b>Disque cible</b> : la disquette (type du lecteur d'après le CMOS), les partitions principales des disques durs et des clés USB avec leur système de fichiers, leur taille et leur nom, une partition qu'aucun pilote ne monte (<b>--</b>), l'<b>espace libre</b> d'un disque (une partition principale y est créée, alignée sur 1 Mo), un <b>disque entier</b> sans table de partitions (clé USB neuve : un nouveau MBR est écrit) et le disque virtuel. L'unité C: d'un système démarré du disque dur est affichée mais protégée ; le CD-ROM n'est pas proposé.</li>
	<li><b>Options</b> : système de fichiers HPFS, FAT (FAT12, FAT16 ou FAT32 selon la taille) ou NTFS ; pour une disquette, sa capacité ; nom de volume ; <b>Formatage rapide</b> (sans effacer la surface) et <b>Vérifier la surface</b> (relecture de tous les secteurs).</li>
	<li><b>Aperçu du disque cible</b> : le disque entier en une barre, ses partitions à l'échelle et en couleur selon leur système de fichiers, l'espace libre en blanc ; la cible est encadrée et désignée par une flèche. Dessous : le disque, la position de la cible en secteurs, son contenu actuel et ce qu'elle deviendra (« HPFS -> HPFS », « libre -> FAT »...).</li>
	<li><b>Traitement</b> : les étapes qui seront faites pour cette cible et ces options (création de la partition, démontage, effacement, vérification de la surface, écriture du système de fichiers, type de partition dans le MBR, montage ; les étapes sautées sont grisées), cochées au fur et à mesure ; la <b>carte de la surface</b> (cases effacées, vérifiées, structures écrites, défectueuses) ; la barre de progression, l'étape en cours, la quantité traitée et le débit. Une confirmation résume ce qui sera fait, un bilan donne l'unité montée, le système de fichiers et l'espace disponible.</li>
	<li><b>Pas de souris figée</b> : le travail se fait dans un fil séparé (<code>DosCreateThread</code>) ; les structures sont écrites par le même moteur que la commande FORMAT, par blocs de 64 secteurs au plus (une piste au plus sur une disquette), et le fil cède le processeur toutes les 20 ms ; la fenêtre lit l'état du fil à la minuterie (150 ms) et ne redessine que ce qui a changé. Aucun appel au noyau ne dure plus de quelques millisecondes : la souris, les fenêtres et le bureau restent fluides pendant tout le formatage. <b>Arrêter</b> interrompt le travail après le bloc en cours (le volume est alors incomplet).</li>
	<li><b>Essais</b> (QEMU) : partition HPFS de 60 Mo avec vérification de la surface ; partition FAT32 de 63 Mo sans formatage rapide (effacement, vérification), puis arrêt en cours de route ; espace libre de 3 Mo (partition FAT16 créée et montée sur G:) ; disquette de 1,44 Mo (FAT12) ; NTFS sur D: ; partition de type 0Ch non montée formatée en HPFS ; disque entier sans table de partitions (nouveau MBR, FAT32) ; disque virtuel (FAT32 par son pilote).</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : Formatage de l'unité D: (HPFS) pendant la vérification de la surface : aperçu du disque, étapes cochées et carte de la surface" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/FORMATER.png" />
<img width="640" height="480" alt="OS2-Zero : Formatage complet de l'unité E: (FAT32) pendant l'effacement de la surface" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/FORMATER_E.png" />
<img width="640" height="480" alt="OS2-Zero : Formatage de l'espace libre d'un disque : une partition principale de 3072 Ko sera créée puis formatée" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/FORMATER_LIBRE.png" />
<img width="640" height="480" alt="OS2-Zero : Formatage d'une disquette de 1,44 Mo : confirmation" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/FORMATER_A.png" />

## Système OS2-Zero : Copie de disque (COPYDISK.PAS)


<b>Copie de disque</b> (dossier <b>Système OS2-Zero</b> du bureau, <code>C:\COPYDISK.EXE</code>) est l'équivalent de la boîte « Copy Disk » de Warp : un lecteur source, un lecteur cible et un message (« Insérez la disquette source dans le lecteur A: »), avec les boutons Copier, Annuler et Aide. Elle copie secteur par secteur :

<ul>
	<li><b>Sources et cibles</b> : la disquette A: (format détecté parmi ceux que le lecteur accepte, de 360 Ko à 2,88 Mo), les partitions principales des disques durs et des clés USB (montées ou non), et un <b>fichier image</b> (.IMG, nom dans la zone « Fichier image »). Disquette vers disquette avec un seul lecteur : la source est lue en mémoire, puis le programme demande la disquette cible (bouton <b>Continuer</b>) ; une piste qui ne s'écrit pas est formatée puis écrite de nouveau. Disquette ou partition vers une image, image vers une disquette ou une partition, partition vers partition (la cible doit être au moins aussi grande).</li>
	<li><b>Vérifier la copie</b> (menu Options ou case à cocher) : relecture de toute la cible et comparaison avec la source. Les secteurs illisibles de la source sont copiés à zéro et comptés.</li>
	<li><b>Après la copie</b> : une disquette est relue par le noyau ; une partition cible reçoit le type du système de fichiers copié dans le MBR (07h HPFS et NTFS, 0Ch FAT32, 06h/04h FAT16, 01h FAT12) et est remontée (<code>KrnDiskCtl</code> 21), sur sa lettre ou sur une nouvelle. La copie refuse une même unité comme source et cible (sauf la disquette), l'unité du système, une cible trop petite et une image de partition de 2 Go ou plus.</li>
	<li>Comme Formatage, le travail se fait dans un fil séparé par blocs de 64 secteurs (une piste pour une disquette), en cédant le processeur toutes les 20 ms : la souris et le bureau ne figent pas. Étapes cochées, carte (lu, écrit, vérifié, illisible), barre de progression et bilan. Ligne de commande : <code>COPYDISK source: [cible:]</code>.</li>
	<li><b>Essais</b> (QEMU) : disquette vers disquette avec un seul lecteur (changement de disquette par le moniteur de QEMU) ; disquette vers <code>D:\DISQUE.IMG</code> avec vérification ; image vers une partition sans lettre (montée ensuite sur G:, FAT12) ; partition G: vers la partition E: d'un autre disque avec vérification ; refus de G: vers G:. Sous Linux, les images et les partitions obtenues sont identiques octet pour octet à la source (<code>cmp</code>).</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : Copie de disque A: vers A: : la source est lue en mémoire, le programme attend la disquette cible" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/COPYDISK.png" />
<img width="640" height="480" alt="OS2-Zero : Copie de disque d'une disquette vers le fichier image D:\DISQUE.IMG, vérification réussie" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/COPYDISK_IMG.png" />
<img width="640" height="480" alt="OS2-Zero : Copie de disque de l'unité G: vers l'unité E:, unité montée et vérification réussie" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/COPYDISK_FIN.png" />

## Menus contextuels des lecteurs : Analyser/Réparer, Formater, Copier le disque


Comme dans le dossier Drives de Warp (« Check disk... », « Format disk... », « Copy disk... »), le menu contextuel d'un lecteur a trois nouvelles commandes, dans le dossier <b>Lecteurs</b> du bureau et dans l'<b>Explorateur OS2-Zero</b> (arbre des dossiers et Poste de travail) :

<ul>
	<li><b>Analyser/Réparer le disque...</b> lance ScanDisk sur ce lecteur (<code>SCANDISK X:</code>) ;</li>
	<li><b>Formater le disque...</b> lance Formatage avec ce lecteur comme cible par défaut (<code>FORMATER X:</code>) ;</li>
	<li><b>Copier le disque...</b> lance Copie de disque avec ce lecteur comme source (<code>COPYDISK X:</code>).</li>
</ul>

Elles ne sont pas proposées pour le CD-ROM ni pour une unité réseau ou un dossier partagé ; une commande dont le programme n'est pas installé est grisée. Le dossier Lecteurs montre aussi le lecteur de disquettes (<b>Lecteur A</b>, icône de disquette 3½ pouces) quand il existe. Les messages de l'Explorateur sont traduits dans ses cinq langues.

<img width="640" height="480" alt="OS2-Zero : menu contextuel du lecteur D dans le dossier Lecteurs : Analyser/Réparer, Formater et Copier le disque" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/LECTEURS_MENU.png" />
<img width="640" height="480" alt="OS2-Zero : menu contextuel de l'unité E: dans l'arbre de l'Explorateur OS2-Zero" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EXPLORATEUR_MENU_DISQUE.png" />

## Partitionnement des disques (FDISKPM.PAS)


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

<img width="640" height="480" alt="OS2-Zero : Partitionnement des disques, barre du disque 2 et table des partitions" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/FDISKPM.png" />
<img width="640" height="480" alt="OS2-Zero : menu Partition de Partitionnement des disques" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/FDISKPM_MENU.png" />
<img width="640" height="480" alt="OS2-Zero : boîte Créer une partition dans l'espace libre" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/FDISKPM_CREER.png" />
<img width="640" height="480" alt="OS2-Zero : menu contextuel d'une partition (bouton 2 sur la barre du disque)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/FDISKPM_CONTEXTE.png" />
<img width="640" height="480" alt="OS2-Zero : boîte Monter une partition et attribuer une lettre" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/FDISKPM_MONTER.png" />
<img width="640" height="480" alt="OS2-Zero : boîte Changer le type de la partition" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/FDISKPM_TYPE.png" />

## Système OS2-Zero : Outil de migration (APPS/MIGTOOLS.PAS)


<b>MIGTOOLS.EXE</b> (dossier <b>Système OS2-Zero</b> du bureau, objet « Outil de migration ») copie OS/2-0 dans un <b>fichier d'image de disque</b> ou dans le <b>nuage</b> (Amazon Web Services, Oracle Cloud Infrastructure, Alibaba Cloud). Tout le code est dans <code>APPS/MIGTOOLS.PAS</code> (environ 9 000 lignes, compilé par OS2PC) : construction du disque, formats d'image, TLS, HTTP, signatures AWS et OCI et la fenêtre de Presentation Manager.
<ul>
	<li><b>Fenêtre</b> à menus déroulants d'OS/2 : Fichier (journal, Quitter), Migration (Assistant de migration, Démarrer avec les derniers réglages, Annuler, Tester la connexion au nuage), Options (vérifier les algorithmes de chiffrement), Aide ; état du système, progression et journal.</li>
	<li><b>Assistant</b> en sept étapes (colonne des étapes à gauche, comme l'installation) : 1. destination : fichier (RAW/IMG, VHD fixe, VHD dynamique, VDI de VirtualBox, VMDK de VMware, QCOW2 de QEMU), AWS ou Oracle OCI ; 2. taille du disque dur à créer (64 Mo à 64 Go) ; 3. contenu : a) tout le disque, secteur par secteur, sans exception, b) le système et les composants de base comme l'installation (noyau, pilotes, bibliothèques, bureau, utilitaires, réseau ; ni jeux, ni multimédia, ni documents), c) le Serveur Web seulement (système minimal sans bureau, réseau, <code>WEBSRV.EXE</code>, <code>C:\WWW</code> et les dossiers des sites, démarré par <code>RUN=C:\WEBSRV.EXE /SERVICE</code>) ; 4. <b>Bureau à distance</b> (RDPSRV) : activé, nom d'utilisateur, mot de passe et port ; 5. <b>Serveur SSH</b> (SSHSRV) : activé, nom d'utilisateur, mot de passe et port ; 6. identifiants du nuage et informations de connexion, avec un bouton <b>Tester la connexion</b> ; 7. fabrication de l'image et téléversement, avec progression, journal et annulation.</li>
	<li><b>Disque construit</b> (contenus b et c) : rien n'est écrit sur le disque d'OS/2-0 ; le disque neuf est fabriqué à la volée : secteur d'amorce principal d'INSTALL, zone d'amorçage (OS2LDR, OS2KRNL, HPFS.IFS), partition HPFS (2 Go au plus) formatée comme le fait HPFS.IFS, répertoires en arbres B de dnodes construits d'un coup, fichiers en extensions contiguës (anodes au besoin), CONFIG.SYS adapté (langue, pays, clavier, réseau repris de l'actuel).</li>
	<li><b>Amazon Web Services</b> : API <b>EBS direct</b> (StartSnapshot, PutSnapshotBlock par blocs de 512 Ko avec somme SHA-256 - les blocs vides ne sont pas envoyés -, CompleteSnapshot), attente de l'instantané (DescribeSnapshots) puis <b>RegisterImage</b> : AMI amorçable par le BIOS (HVM, x86_64, <code>/dev/sda1</code>) ; ni seau S3 ni rôle vmimport ; « Tester la connexion » appelle STS GetCallerIdentity ; signature <b>AWS Signature Version 4</b>.</li>
	<li><b>Oracle Cloud Infrastructure</b> : image QCOW2 produite en flux (relevé des grappes non vides, puis émission dans l'ordre), envoyée dans <b>Object Storage</b> en parties de 16 Mo, puis <b>CreateImage</b> en mode émulé (disque IDE et carte e1000 qu'OS/2-0 connaît) et attente de l'état AVAILABLE ; requêtes signées par la <b>clé d'API</b> (RSA-SHA256, empreinte vérifiée contre la clé) ; avec un utilisateur et un <b>jeton d'authentification</b>, l'image est déposée par l'API Swift et s'importe depuis la console.</li>
	<li><b>Sécurité</b> : HTTPS en TLS 1.3 ou 1.2 (AES-128-GCM ; échange de clés X25519 ou P-256, le second étant exigé par les points d'accès d'AWS, et P-384 quand le serveur le demande par un HelloRetryRequest : voir « Corrigé » plus bas) écrit en Pascal, avec <b>vérification des certificats</b> : chaîne jusqu'aux racines incluses (Amazon Root CA 1 et 2, Starfield Services Root G2, DigiCert Global Root G2, DigiCert TLS RSA4096 Root G5), signatures RSA PKCS #1 (SHA-256/384/512) et PSS, dates, nom du serveur (joker sur une étiquette) ; protection contre le déclassement de version ; une autorité de plus (mandataire d'entreprise) par <code>SET MIGTOOLS_CA=fichier.pem</code> ; mandataire HTTPS par <code>SET HTTPS_PROXY=hôte:port</code> ; la clé secrète AWS et le jeton OCI ne sont jamais enregistrés ni envoyés (seules les signatures partent) et sont effacés de la mémoire après la migration ; <code>MIGTOOLS.INI</code> ne garde que les réglages (région, seau, identifiants publics).</li>
	<li><b>Paramètres</b> : <code>MIGTOOLS /?</code>, <code>/DEST:FILE|AWS|OCI|VIRT|USB</code>, <code>/CONTENT:ALL|SYSTEM|WEB</code>, <code>/SIZE:n[M|G]</code>, <code>/FILE:</code>, <code>/FORMAT:RAW|VHD|VHDD|VDI|VMDK|QCOW2</code>, <code>/NAME:</code>, <code>/FORCLOUD:AWS|OCI</code> (fichier d'image préparé pour le nuage : carte détectée et DHCP, comme pour AWS ou OCI, à téléverser soi-même), <code>/REGION:</code>, <code>/KEY:</code>, <code>/TENANCY:</code>, <code>/USER:</code>, <code>/KEYFILE:</code>, <code>/BUCKET:</code>, <code>/TEST</code> (connexion seulement), <code>/SELFTEST</code> (vecteurs de référence) ; la clé secrète AWS se donne de préférence par <code>SET AWS_SECRET_ACCESS_KEY</code> et le jeton OCI par <code>SET OCI_AUTH_TOKEN</code> (pas sur la ligne de commande).</li>
	<li><b>Limites</b> : un fichier d'OS/2-0 fait 2 Go au plus (images RAW et VHD fixe de 2 047 Mo au plus ; les formats dynamiques décrivent des disques plus grands) ; sur EC2, le réseau passe par <b>ENA.DLL</b> (instances Nitro) ou <b>XENNET.DLL</b> (instances Xen, t2), copiés avec le système (voir « Pilotes réseau d'AWS EC2 ») ; écrits d'après les interfaces publiques et essayés devant des simulateurs, ils n'ont pas encore été essayés sur une vraie instance ; la <b>console série d'EC2</b> reste le recours ; sur OCI, le mode émulé donne disque et réseau (e1000).</li>
	<li><b>Console série d'EC2 : écran noir</b> : la console série d'EC2 ne montre que ce qui arrive après la connexion ; le démarrage est déjà passé, d'où un écran noir : <b>appuyez sur Entrée</b>, CMD.EXE s'ouvre (le noyau écrit à la fin du démarrage « console série (COM1) prête : appuyez sur Entrée », visible dans <i>Actions → Surveiller → Obtenir le journal système</i> ; <i>Obtenir une capture d'écran de l'instance</i> montre le bureau). Le noyau recevait les touches seulement par l'IRQ 4 du port série ; quand elle n'arrive pas (plate-forme qui ne la livre pas au contrôleur 8259), l'émission repassait en écriture directe mais la console ne lisait plus rien : écran noir même en tapant. Le port est maintenant aussi lu par scrutation à chaque tick (100 Hz) : essai dans QEMU avec COM1 branché sur l'IRQ 5 (l'IRQ 4 n'arrive jamais) : la console s'ouvre et <code>VER</code> répond. Avec <b>Tout le disque</b>, le système part tel quel : MIGTOOLS vérifie avant l'envoi et dit dans le journal ce qui manque pour le nuage (ENA.DLL ou XENNET.DLL absents, noyau sans ce correctif, pilote réseau imposé ou adresse fixe dans CONFIG.SYS, console série désactivée) ; pour AWS, le contenu <b>b) Système et composants de base</b> prépare tout (pilotes, DHCP, comptes RDP et SSH).</li>
	<li><b>Console série d'EC2 : type d'instance Nitro</b> : la console série d'EC2 n'existe que sur les instances <b>Nitro</b> (t3, t3a, m5, c5…), pas sur t2 (Xen) : AWS répond alors « instance type not supported ». Or une AMI enregistrée sans ENA ne pouvait pas être lancée sur un type Nitro (« Enhanced networking with ENA is required »). L'AMI est maintenant enregistrée avec <code>EnaSupport=true</code> : on la lance sur <code>t3.micro</code>, par exemple. Sur Nitro, le disque EBS est un contrôleur <b>NVMe</b> qu'OS/2-0 ne connaît pas, mais le BIOS d'EC2 le présente par l'INT 13h : le noyau monte alors C: sur le « disque du BIOS 80h » (même chemin que la clé USB). Essayé dans QEMU avec un seul disque NVMe (<code>-device nvme</code>, aucun disque IDE) : amorçage, C: monté par l'INT 13h, bureau. Activer une fois la console série pour le compte (EC2 → Paramètres du compte → Accès à la console série EC2) ; droit IAM <code>ec2-instance-connect:SendSerialConsoleSSHPublicKey</code>. Le contrôle d'accessibilité de l'instance d'EC2 passe quand le pilote ENA a obtenu son adresse par DHCP.</li>
	<li><b>Fichier d'image disque pour Virtualisation</b> (quatrième destination de l'étape 1) : l'image (RAW/IMG, VHD fixe ou dynamique, ou VDI, les formats que lit Virtualisation ; VDI dynamique par défaut) est écrite dans <code>C:\VMS</code> (<code>D:\VMS</code> si C: est en lecture seule, comme Virtualisation) ; l'étape 6 donne le nom de la machine et sa mémoire (16 à 128 Mo, 64 Mo par défaut) ; à la fin, la machine est décrite dans un fichier <code>.VBOX</code> (format de VirtualBox : type OS/2 Warp 3, distribution OS2-Zero, amorçage par le disque dur) écrit à côté du disque, inscrite dans le registre de Virtualisation (<code>OS2.INI</code>, application <code>PM_Virtualisation</code>) et Virtualisation s'ouvre avec elle (case « Ouvrir Virtualisation à la fin »). En ligne de commande : <code>MIGTOOLS /DEST:VIRT [/FILE:C:\VMS\OS2-0.VDI] [/VMNAME:nom] [/VMMEM:64]</code>.</li>
	<li><b>Taille du disque</b> (étape 2) : un nombre en Mo ou en Go selon le bouton coché, ou avec son unité (<code>512M</code>, <code>512 Mo</code>, <code>2G</code>, <code>2 Go</code>) ; avec Go coché, un nombre qui dépasse 64 Go (par exemple 100) fait demander « Vouliez-vous dire 100 Mo ? » ; un message dit si la taille est trop petite ou trop grande.</li>
	<li><b>La tâche et la fenêtre</b> : la migration tourne dans le fil de la fenêtre, qui traite ses messages pendant le travail (au plus toutes les 40 ms, et entre deux tranches de 50 ms des attentes du réseau) : la fenêtre se redessine, la progression et le journal avancent et le bouton <b>Annuler la migration</b> répond ; fermer la fenêtre annule la tâche puis quitte. Un second fil n'est pas utilisé : les chaînes temporaires des programmes d'OS2PC sont dans des tampons communs à tout le processus.</li>
</ul>

<img width="640" height="480" alt="OS/2-0 : Outil de migration, assistant, étape 1 (destination et format de l'image)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MIGTOOLS_DESTINATION.png" />
<img width="640" height="480" alt="OS/2-0 : Outil de migration, assistant, étape 3 (contenu de la migration)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MIGTOOLS_CONTENU.png" />
<img width="640" height="480" alt="OS/2-0 : Outil de migration, assistant, étape 5 (image VDI du Serveur Web fabriquée)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MIGTOOLS_FABRICATION.png" />
<img width="640" height="480" alt="OS/2-0 : Virtualisation ouverte par l'Outil de migration, avec la machine OS2-0 (migration) et son disque C:\VMS\OS2-0.VDI" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MIGTOOLS_VIRTUALISATION.png" />

<b>Essais</b> (aucun compte AWS ou OCI réel : un simulateur des deux nuages, écrit à part en Python, vérifie de son côté chaque signature SigV4 et RSA, présente un certificat d'une autorité d'essai et garde les données reçues ; la signature SigV4 est aussi vérifiée contre le vecteur publié par AWS) :
<ul>
	<li><b>Sous Linux</b> (Free Pascal) : vecteurs de référence 9/9 ; disque construit du système (122 fichiers et dossiers) ; images VHD fixe et dynamique, VDI, VMDK et QCOW2 identiques à l'image brute selon <code>qemu-img compare</code>, et sans erreur selon <code>qemu-img check</code> ; tout le disque copié secteur par secteur, taille trop petite refusée ; AWS (instantané EBS + AMI), OCI (clé d'API, image QCOW2) et OCI Swift : les données reçues par le simulateur sont identiques à l'image de référence.</li>
	<li><b>Dans OS/2-0</b> (QEMU, commandes par la console série) : vecteurs 9/9 ; image VDI du système ; « Tester la connexion » AWS (TLS, chaîne de certificats vérifiée, STS) ; migration du Serveur Web vers AWS (AMI créée) et vers OCI (image prête) ; l'image reçue par le simulateur AWS démarre dans QEMU et WEBSRV y répond en HTTP cinq secondes après l'amorçage. Dans la fenêtre : assistant parcouru à la souris, migration vers un fichier VDI menée à terme, puis une autre annulée en cours de route.</li>
	<li><b>Tester la connexion vers le vrai AWS</b> : le client ne proposait que l'échange de clés X25519 ; les points d'accès d'AWS (STS, EBS, EC2) le refusent, en TLS 1.3 comme en TLS 1.2 ECDHE, et n'acceptent que P-256 : le serveur répondait par une alerte (« alerte du serveur ») avant toute vérification de la clé. MIGTOOLS propose maintenant X25519 et P-256, avec une part de clé pour chacun en TLS 1.3 (pas d'aller-retour HelloRetryRequest), et vérifie que le point P-256 du serveur est sur la courbe. Essayé depuis OS/2-0 dans QEMU, avec une fausse clé, contre <code>sts.us-east-1.amazonaws.com</code> et <code>sts.ca-central-1.amazonaws.com</code> : TLS 1.3, AES-128-GCM, P-256, chaîne de certificats d'Amazon vérifiée, puis réponse d'IAM <code>InvalidClientTokenId</code> (la clé est fausse : la négociation, la requête signée et la réponse passent). Un refus de la négociation s'affiche maintenant « négociation TLS refusée par le serveur », pour le distinguer d'un refus d'IAM (réponse HTTP 403 avec le code d'erreur d'AWS). Vecteur de référence P-256 (RFC 5903) dans <code>MIGTOOLS /SELFTEST</code> (10 vecteurs).</li>
	<li><b>Droits IAM</b> : « Tester la connexion » vérifie la clé (STS GetCallerIdentity) puis, si l'utilisateur a <code>iam:SimulatePrincipalPolicy</code>, les droits de la migration (IAM SimulatePrincipalPolicy sur <code>iam.amazonaws.com</code>) ; la migration fait de même avant de lire le disque et s'arrête, sans rien envoyer, s'il en manque. Une boîte <b>« Droits AWS (IAM) insuffisants »</b> nomme alors les droits manquants et donne la marche à suivre (console AWS : IAM → Utilisateurs → l'utilisateur → Autorisations → Ajouter des autorisations → Créer une stratégie en ligne → JSON), puis propose d'afficher la stratégie JSON, aussi écrite dans <code>C:\MIGTOOLS\AWS-IAM.JSON</code> et dans le menu <i>Aide → Droits AWS (IAM)</i>. Sans <code>iam:SimulatePrincipalPolicy</code>, un refus d'AWS en cours de route (HTTP 403 AccessDenied) est reconnu : le journal et la même boîte nomment le droit refusé, d'après le message d'AWS. Droits nécessaires : <code>ebs:StartSnapshot</code>, <code>ebs:PutSnapshotBlock</code>, <code>ebs:CompleteSnapshot</code>, <code>ec2:DescribeSnapshots</code>, <code>ec2:RegisterImage</code> ; <code>ec2:CreateTags</code> (nom de l'instantané) est facultatif. Les lignes longues du journal sont coupées aux espaces : l'assistant les montre en entier ; l'aide (F1) n'est plus tronquée à 255 caractères.</li>
	<li><b>Fichier des clés AWS</b> : la page AWS de l'assistant a une ligne <b>Fichier des clés</b> et un bouton <b>…</b> qui change la page de l'assistant en <i>Choisir un fichier</i> (unités, dossiers et fichiers .csv, ou tous les fichiers ; Ouvrir, Annuler) ; le fichier téléchargé de la console IAM (par exemple <code>os2migrationtools_accessKeys.csv</code> : <code>Access key ID,Secret access key</code>, ou <code>credentials.csv</code>) remplit la clé d'accès et la clé secrète, au lieu de les taper. À la ligne de commande : <code>MIGTOOLS /DEST:AWS /AWSKEYS:C:\CLES\accessKeys.csv</code>. La clé secrète n'est ni enregistrée ni affichée.</li>
</ul>

<img width="640" height="480" alt="OS/2-0 : Outil de migration, choisir le fichier des clés d'accès AWS (.csv)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MIGTOOLS_CLES.png" />
<img width="640" height="480" alt="OS/2-0 : Outil de migration, page AWS avec les clés lues du fichier .csv (clé secrète masquée)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MIGTOOLS_CLES2.png" />

<ul>
	<li><b>Lecture des droits IAM corrigée</b> : dans la réponse de <code>SimulatePrincipalPolicy</code>, AWS place <code>&lt;EvalDecision&gt;</code> <i>avant</i> <code>&lt;EvalActionName&gt;</code> dans chaque résultat (avec des <code>&lt;member&gt;</code> imbriqués : MatchedStatements, ResourceSpecificResults) ; MIGTOOLS cherchait la décision <i>après</i> le nom de l'action et lisait donc celle du résultat suivant : une clé qui avait tous les droits pouvait être annoncée « droits IAM manquants : ebs:StartSnapshot » (le simulateur des essais écrivait les balises dans l'ordre inverse d'AWS et ne voyait rien). Chaque <code>&lt;member&gt;</code> de premier niveau est maintenant lu en entier, sans supposer d'ordre ; le journal donne la décision d'IAM pour chaque droit (<code>ebs:StartSnapshot=allowed, …</code>) ; un refus <b>explicite</b> (<code>explicitDeny</code> : instruction Deny, limite d'autorisations ou SCP d'AWS Organizations, qu'un Allow ne corrige pas) est nommé comme tel. Le simulateur répond maintenant dans l'ordre d'AWS, résultats dans un ordre quelconque.</li>
	<li><b>Signature des blocs EBS corrigée</b> : PutSnapshotBlock est une opération à corps non signé (<code>v4-unsigned-body</code> dans les kits d'AWS) : la signature SigV4 doit porter <code>UNSIGNED-PAYLOAD</code>, aussi envoyé dans l'en-tête <code>x-amz-content-sha256</code> ; MIGTOOLS signait le SHA-256 du bloc et AWS répondait <code>InvalidSignatureException</code> au premier bloc (l'intégrité du bloc reste vérifiée par <code>x-amz-checksum</code>). Si AWS refusait encore la signature d'un bloc, MIGTOOLS essaie une fois l'autre façon (corps signé) et garde celle qui est acceptée. Le simulateur exige maintenant UNSIGNED-PAYLOAD pour PutSnapshotBlock, comme AWS. Le journal enregistré garde ses fins de ligne même pour une ligne de 255 caractères.</li>
	<li><b>Un 403 n'est pas toujours IAM</b> : seuls AccessDenied, UnauthorizedOperation et « not authorized » sont présentés comme un refus des droits ; une signature refusée (clé secrète erronée, heure décalée), une clé inconnue ou désactivée, un jeton expiré ou un service non activé sont nommés tels quels, et la boîte « Droits AWS (IAM) » montre le message exact d'AWS.</li>
	<li><b>Journal : copier et enregistrer</b> : le bouton 2 sur le journal (fenêtre principale, ou liste de la page 7 de l'assistant) ouvre un menu <i>Copier la ligne</i> (l'entrée entière, même coupée sur plusieurs lignes à l'écran), <i>Copier tout le journal</i>, <i>Enregistrer le journal sous…</i> ; aussi dans le menu <i>Fichier</i> et par les boutons <b>Copier le journal</b> et <b>Enregistrer le journal…</b> de la page 6. L'enregistrement passe par la page <i>Choisir un fichier</i> (unités, dossiers, fichiers .txt et .log ; <code>MIGTOOLS-JOURNAL.TXT</code> par défaut ; confirmation avant de remplacer un fichier) et écrit tout le journal de la session, lignes entières avec l'heure ; le presse-papiers en reçoit les 32 derniers Ko s'il est plus long. <i>Afficher le journal</i> ouvre toujours <code>C:\MIGTOOLS\MIGTOOLS.LOG</code> (toutes les sessions) dans le Bloc-notes.</li>
	<li><b>Fichiers de droits</b> (menu <i>Fichier</i>) : <i>Écrire le fichier de droits JSON d'AWS…</i> écrit, à l'endroit choisi (page <i>Choisir un fichier</i>, <code>OS2MIGRATION-AWS-IAM.JSON</code> par défaut), la stratégie IAM de l'utilisateur de la clé d'accès : les droits de la migration (<code>ebs:StartSnapshot</code>, <code>ebs:PutSnapshotBlock</code>, <code>ebs:CompleteSnapshot</code>, <code>ec2:DescribeSnapshots</code>, <code>ec2:RegisterImage</code>, <code>ec2:CreateTags</code>) et <code>iam:SimulatePrincipalPolicy</code> sur lui-même (<code>arn:aws:iam::*:user/${aws:username}</code>), pour que « Tester la connexion » vérifie ces droits d'avance. <i>Écrire la stratégie d'Oracle Cloud (OCI)…</i> écrit les instructions <code>Allow group OS2-0-Migration to …</code> (espace de noms, seaux, objets du seau choisi, images personnalisées ; compartiment de l'étape 4, sinon le locataire), en tableau JSON pour <code>oci iam policy create --statements file://…</code> ou, avec l'extension <code>.txt</code>, une instruction par ligne pour l'éditeur manuel de la console. Une boîte donne ensuite la marche à suivre dans la console (et la commande de la CLI).</li>
</ul>

<img width="640" height="480" alt="OS/2-0 : Outil de migration, menu Fichier : écrire le fichier de droits JSON d'AWS, écrire la stratégie d'Oracle Cloud" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MIGTOOLS_DROITS.png" />

<img width="640" height="480" alt="OS/2-0 : Outil de migration, menu contextuel du journal (Copier la ligne, Copier tout le journal, Enregistrer le journal sous...)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MIGTOOLS_JOURNAL.png" />
<img width="640" height="480" alt="OS/2-0 : Outil de migration, page Fabrication de l'assistant pendant l'écriture d'une clé USB : barre de progression, état, boutons Copier le journal et Enregistrer le journal, liste du journal" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MIGTOOLS_JOURNAL2.png" />

<b>Corrigé : TLS, HelloRetryRequest et P-384.</b> Le client TLS de l'Outil de migration envoie d'emblée deux parts de clé (X25519 et P-256). Un serveur qui en veut une autre répond, en TLS 1.3, par un <b>HelloRetryRequest</b>. C'est le cas d'une passerelle de sortie d'entreprise qui termine TLS et n'accepte que P-384, ou d'un serveur réglé sur P-384 seulement. Avant, MIGTOOLS lisait ce message comme un ServerHello ordinaire et abandonnait (« négociation TLS refusée »). Il suit maintenant la RFC 8446 (§ 4.1.4) comme TLS32.DLL depuis la demande 375 :

<ul>
	<li><b>HelloRetryRequest reconnu</b> par son aléa fixe (SHA-256 de « HelloRetryRequest »). MIGTOOLS lit le groupe demandé et le <b>cookie</b> (extension 44, renvoyé tel quel). Un second HelloRetryRequest est refusé, de même qu'un groupe déjà offert. Un groupe inconnu donne un message clair : « le serveur demande le groupe X (HelloRetryRequest) : MIGTOOLS ne connaît que X25519, P-256 et P-384 ».</li>
	<li><b>Transcription</b> : le premier ClientHello est remplacé par <code>message_hash</code> (254, 00 00 20, SHA-256 du ClientHello), suivi du HelloRetryRequest. Le <b>second ClientHello</b> garde le même aléa et le même identifiant de session ; il ne porte que la part du groupe demandé, ou les deux mêmes parts si le serveur n'a envoyé qu'un cookie.</li>
	<li><b>ECDHE P-384</b> (secp384r1, groupe 0018h) en TLS 1.3 et en TLS 1.2 (ServerKeyExchange de 97 octets). La même arithmétique sert à P-256 : chiffres de 15 bits, 18 chiffres pour P-256 et 26 pour P-384, multiplication de Montgomery et inverse par Fermat. Le point du serveur est vérifié (coordonnées inférieures à p, y² = x³ − 3x + b) avant le calcul du secret.</li>
	<li><b>Journal</b> (avec <code>/DEBUG</code>) : « TLS : hôte : HelloRetryRequest (P-384) », puis « TLS 1.3, AES-128-GCM, P-384 » ; le nom du groupe négocié (X25519, P-256, P-384) figure désormais sur la ligne TLS.</li>
	<li><b>/SELFTEST</b> : 18 vecteurs au lieu de 15, avec ceux de P-384 de la RFC 5903 (§ 8.2) : clé publique, secret partagé, refus d'un point hors de la courbe.</li>
</ul>

Essais : sous Linux (Free Pascal), avec <code>openssl s_server</code> et une autorité d'essai (<code>SET MIGTOOLS_CA</code>, <code>MIGTOOLS_CONNECT</code>), STS GetCallerIdentity a donné ceci :

<ul>
	<li><code>-tls1_3 -groups P-384</code> : HelloRetryRequest puis TLS 1.3 P-384. La trace du serveur montre le ClientHello de 280 octets, le HelloRetryRequest, le second ClientHello de 276 octets (une part P-384 de 97 octets), le ServerHello, puis le Finished du client accepté.</li>
	<li><code>-tls1_3 -groups P-256</code> et <code>X25519</code> : sans HelloRetryRequest.</li>
	<li><code>-tls1_2 -groups P-384</code>, <code>P-256</code> et <code>X25519</code> : ECDHE-RSA-AES128-GCM avec le groupe annoncé.</li>
	<li><code>-groups P-521</code> : refus clair (alerte handshake_failure).</li>
	<li>Le certificat reste vérifié après un HelloRetryRequest : un nom d'hôte qui ne correspond pas, ou une autorité inconnue, est refusé.</li>
</ul>

L'ancienne version échouait sur P-384 (« aucun paramètre commun »). Dans OS2-Zero (QEMU, carte e1000, serveur sur l'hôte 10.0.2.2), la même commande, tapée dans une Fenêtre OS/2, négocie P-384 après le HelloRetryRequest :

<img width="640" height="480" alt="OS2-Zero : MIGTOOLS /DEST:AWS /TEST /DEBUG dans une Fenêtre OS/2 : HelloRetryRequest (P-384) puis TLS 1.3, AES-128-GCM, P-384" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MIGTOOLS_TLS_P384.png" />

### Alibaba Cloud (ECS) (nouveau)

<b>Nouveau : Alibaba Cloud.</b> L'étape 1 « Où migrer OS2-Zero ? » a une sixième destination, <b>Alibaba Cloud (ECS)</b>, entre Oracle Cloud et Virtualisation. La migration se fait en trois temps, comme pour OCI :

<ul>
	<li><b>Image QCOW2 en flux</b> : seules les grappes non vides partent (environ 61 Mo pour un disque de 1 Go), produites à la volée sans fichier temporaire (pas de limite de 2 Go).</li>
	<li><b>Envoi dans OSS</b> (Object Storage Service) : le seau est vérifié (<code>GET ?bucketInfo</code> : région et point d'accès) et créé s'il manque (PutBucket, classe Standard ; un nom déjà pris donne un message clair) ; envoi en plusieurs parties de 8 Mo (InitiateMultipartUpload, UploadPart, CompleteMultipartUpload) avec Content-MD5, ETag et <b>CRC-64</b> (<code>x-oss-hash-crc64ecma</code>) contrôlés pour chaque partie et pour l'objet entier, quatre essais par partie, AbortMultipartUpload en cas d'échec.</li>
	<li><b>Rôle de service</b> <code>AliyunECSImageImportDefaultRole</code> : vérifié par RAM GetRole et, si la case « Créer ... s'il manque » est cochée (ou sans <code>/NOROLE</code>), créé (confiance <code>ecs.aliyuncs.com</code>) avec la stratégie système <code>AliyunECSImageImportRolePolicy</code>.</li>
	<li><b>Import ECS</b> : ImportImage (Others Linux, amorce BIOS, x86_64 ou i386, format QCOW2), puis suivi par DescribeImages toutes les 10 secondes (état et pourcentage dans la barre de progression) ; en cas d'échec, DescribeTasks donne la raison. Le nom de l'image est corrigé pour suivre les règles d'Alibaba (lettre en tête, 2 à 128 caractères, <code>[A-Za-z0-9._:-]</code>).</li>
	<li><b>Instance facultative</b> : si un type d'instance est donné (ex. <code>ecs.t6-c1m1.large</code>), RunInstances la crée (groupe de sécurité et vSwitch trouvés d'eux-mêmes s'ils ne sont pas donnés ; disque système d'au moins 20 Go, paiement à l'usage).</li>
</ul>

<b>Étape 6</b> : région (26 régions), fichier <code>.csv</code> des clés d'accès (bouton « ... »), AccessKey ID, AccessKey Secret (masqué), seau OSS, nom de l'image, type d'instance, architecture et case du rôle ; boutons <b>Tester la connexion</b> (STS GetCallerIdentity, DescribeRegions, seau, rôle) et <b>Droits RAM...</b>. Les requêtes sont signées en <b>ACS3-HMAC-SHA256</b> (ECS, RAM, STS, VPC) et <b>OSS4-HMAC-SHA256</b> (OSS) ; un jeton STS est accepté ; si l'horloge est décalée, la requête est refaite une fois à l'heure donnée par le serveur. Trois racines GlobalSign (R3, R46, R6) s'ajoutent aux autorités incluses (8 en tout). ECS n'offre que des cartes virtio, que OS2-Zero ne connaît pas encore : le Bureau à distance et SSH ne sont donc pas cochés par défaut, et la console VNC d'ECS sert à voir le système.

<b>Droits</b> : menu Fichier → « Écrire la stratégie RAM d'Alibaba Cloud... » (avec les commandes de la CLI <code>aliyun</code>) et Aide → « Droits Alibaba Cloud (RAM)... » (droits manquants, stratégie minimale, rôle de service ; écrit aussi <code>ALIBABA-RAM.JSON</code>) ; ces boîtes s'ouvrent d'elles-mêmes si RAM refuse une action. Stratégie minimale : <code>oss:GetBucketInfo</code>, <code>oss:PutBucket</code>, <code>oss:PutObject</code>, <code>oss:GetObject</code>, <code>oss:AbortMultipartUpload</code>, <code>oss:ListParts</code>, les actions <code>ecs:</code> utilisées, <code>vpc:DescribeVSwitches</code>, <code>ram:GetRole</code>, <code>ram:ListPoliciesForRole</code>, <code>ram:CreateRole</code>, <code>ram:AttachPolicyToRole</code>, <code>ram:PassRole</code>.

<b>Ligne de commande</b> : <code>/DEST:ALIBABA</code> (ou <code>ALIYUN</code>, <code>ALI</code>), <code>/FORCLOUD:ALIBABA</code>, <code>/ALIKEYS:fichier.csv</code>, <code>/ARCH:X86_64|I386</code>, <code>/NOROLE</code>, <code>/INSTANCE:</code>, <code>/VSWITCH:</code>, <code>/SECGROUP:</code>, <code>/DISKCAT:</code>, avec <code>/KEY:</code>, <code>/REGION:</code>, <code>/BUCKET:</code>, <code>/NAME:</code> ; le secret se donne de préférence par <code>SET ALIBABA_CLOUD_ACCESS_KEY_SECRET</code> (et <code>ALIBABA_CLOUD_ACCESS_KEY_ID</code>, <code>ALIBABA_CLOUD_SECURITY_TOKEN</code>). Le secret et le jeton ne sont jamais écrits dans <code>MIGTOOLS.INI</code> ni dans le journal (l'ID y est masqué : <code>LTAI...ck01</code>) et sont effacés de la mémoire après le travail.

<img width="640" height="480" alt="OS2-Zero : Outil de migration, étape 1 avec la destination Alibaba Cloud (ECS)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MIGTOOLS_ALIBABA.png" />
<img width="640" height="480" alt="OS2-Zero : étape 6 Alibaba Cloud, Tester la connexion réussi" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MIGTOOLS_ALIBABA_CONNEXION.png" />
<img width="640" height="480" alt="OS2-Zero : stratégie RAM minimale d Alibaba Cloud" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MIGTOOLS_ALIBABA_RAM.png" />
<img width="640" height="480" alt="OS2-Zero : explication du rôle de service AliyunECSImageImportDefaultRole" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MIGTOOLS_ALIBABA_ROLE.png" />
<img width="640" height="480" alt="OS2-Zero : importation de l image dans ECS (Creating 60 %)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MIGTOOLS_ALIBABA_IMPORT.png" />
<img width="640" height="480" alt="OS2-Zero : fin de la migration vers Alibaba Cloud et journal" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MIGTOOLS_ALIBABA_FIN.png" />
<img width="640" height="480" alt="OS2-Zero : menu Fichier de l Outil de migration (stratégie RAM d Alibaba Cloud)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MIGTOOLS_ALIBABA_MENU.png" />
<img width="640" height="480" alt="OS2-Zero : l image QCOW2 reçue par le simulateur OSS démarre OS2-Zero dans QEMU" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MIGTOOLS_ALIBABA_BOOT.png" />

<b>Essais</b> (aucun compte Alibaba Cloud réel, et les hôtes d'Alibaba ne sont pas joignables depuis l'environnement d'essai) : un simulateur d'Alibaba Cloud écrit à part en Python, en TLS avec une autorité d'essai, recalcule chaque signature avec les kits officiels (<code>alibabacloud_openapi_util</code> pour ACS3, <code>oss2</code> pour OSS4) et refuse toute requête mal signée. Sous Linux (Free Pascal) : <code>/SELFTEST</code> 15/15 (dont l'exemple officiel ACS3, un vecteur OSS4 calculé par <code>oss2</code> et le CRC-64 de « 123456789 ») ; migration complète avec une partie en panne et un CRC faux simulés (rattrapés au nouvel essai), clés lues dans le .csv, jeton STS, mandataire CONNECT ; aucune signature refusée ; mauvais secret, seau déjà pris, seau d'une autre région et refus RAM donnent un message clair ; <code>qemu-img check</code> sans erreur sur l'objet reçu. Dans OS2-Zero (QEMU, carte e1000) : assistant parcouru, Tester la connexion, migration réelle par le réseau (8 parties, import à 15 %, 60 %, terminé) ; l'image reçue démarre OS2-Zero jusqu'au bureau. Pas encore vérifiés : l'import réel par ECS d'un système « Others Linux », l'amorce sur une vraie instance (disque lu par l'INT 13h du BIOS) et la chaîne réelle des certificats d'Alibaba.

### Bureau à distance : étape 4 de l'assistant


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

<img width="640" height="480" alt="OS/2-0 : Outil de migration, assistant, étape 4 : Bureau à distance (compte, mot de passe, port)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MIGTOOLS_RDP.png" />

### Serveur SSH : étape 5 de l'assistant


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

<img width="640" height="480" alt="OS/2-0 : Outil de migration, assistant, étape 5 : Serveur SSH (activé pour AWS, compte, mot de passe, port)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MIGTOOLS_SSH.png" />

### Clé USB : OS/2-0 amorçable sur une clé


La cinquième destination de l'étape 1, <b>Clé USB (OS/2-0 amorçable)</b>, écrit OS/2-0 directement sur une clé USB qui démarre ensuite seule, sur un PC ou une machine virtuelle dont le BIOS sait démarrer d'une clé (mode « Legacy » ou CSM).

<ul>
	<li><b>Sans pilote USB</b> : OS/2-0 n'a pas de pilote USB ; le BIOS, lui, présente la clé comme un disque dur (c'est ce qui permet de démarrer d'une clé) et offre l'INT 13h étendue pour la lire et l'écrire. Le noyau s'en sert : il relève les disques durs du BIOS (80h, 81h…, nombre en <code>0:0475</code>), écarte ceux que ses pilotes IDE et AHCI voient déjà (interface « ATA » ou « SATA » des paramètres EDD 3.0 de l'AH = 48h, sinon même taille et même secteur 0) et ajoute les autres à sa table des disques comme <b>disques du BIOS</b> (base <code>20000h</code> + unité). Lecture et écriture : AH = 42h / 43h par paquets de 32 Ko, tampon en mémoire basse (<code>60000h</code>), par le retour en mode réel de BIOSCALL (celui des modes VESA), trois essais avec remise à zéro du disque.</li>
	<li><b>Écriture de la clé</b> : le disque construit (système, ou Serveur Web) ou tout le disque d'OS/2-0 est écrit secteur par secteur sur la clé (mégaoctets non vides) ; le secteur 0 (table des partitions et amorce d'OS/2-0) est effacé d'abord et écrit en dernier, puis relu et comparé : une clé interrompue ne démarre pas à moitié écrite. L'étape 4 liste les disques du BIOS (taille, unité) ; la taille est ramenée à celle de la clé au besoin ; une boîte demande de confirmer l'effacement. Le disque dont OS/2-0 a démarré n'est jamais proposé. En ligne de commande : <code>MIGTOOLS /DEST:USB [/DISK:n] /CONTENT:SYSTEM /SIZE:1G /YES</code> (<code>/YES</code> obligatoire).</li>
	<li><b>Démarrer de la clé</b> : le MBR d'OS/2-0 et OS2LDR lisent déjà par l'INT 13h ; le noyau monte maintenant C: sur le disque du BIOS d'où il a démarré (unité en <code>0:0502</code>), même si un disque IDE porte aussi une partition d'OS/2-0 au même endroit. Le journal du noyau dit alors « Unité C: HPFS (disque du BIOS 80h) ». INSTALL.EXE voit aussi les disques du BIOS (installer OS/2-0 sur une clé par l'installation) et le Gestionnaire de périphériques les montre (« INT 13h, unité 81h »).</li>
	<li><b>Limites</b> : la clé doit être branchée <b>avant</b> le démarrage (le BIOS ne voit que les clés présentes à l'allumage) ; pendant un accès à la clé, les interruptions attendent (mode réel). Le BIOS de VirtualBox ne présente pas les clés USB : sous VirtualBox, faites une image RAW (.IMG) avec la première destination et copiez-la sur la clé avec Rufus, balenaEtcher ou <code>dd</code>.</li>
	<li><b>Essais</b> (QEMU, BIOS SeaBIOS, clé en <code>usb-storage</code>) : une image d'OS/2-0 branchée comme clé USB, sans aucun disque IDE, démarre jusqu'au bureau ; OS/2-0 démarré de son disque IDE avec une clé vierge (vieilles données au début) branchée voit « Disque du BIOS 81h » (le disque IDE n'est pas compté deux fois), MIGTOOLS y écrit OS/2-0 (ligne de commande et assistant), puis la clé seule démarre jusqu'au bureau avec C: sur le disque du BIOS 80h. La version Linux écrit la « clé » dans un fichier (<code>SET MIG_USB=image</code>) ; l'essai de régression l'amorce ensuite dans QEMU comme clé USB.</li>
</ul>

<img width="640" height="480" alt="OS/2-0 : Outil de migration, étape 1 : destination Clé USB (OS/2-0 amorçable)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MIGTOOLS_USB.png" />
<img width="640" height="480" alt="OS/2-0 : Outil de migration, étape 4 : choix de la clé USB vue par le BIOS (disque du BIOS 81h)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MIGTOOLS_USB2.png" />

<ul>
	<li>Boutons radio de l'assistant : les contrôles sont créés en dessous des précédents (<code>HWND_BOTTOM</code>), comme ceux d'une boîte de dialogue de PM ; créés au-dessus (<code>HWND_TOP</code>), leur ordre était inversé et deux boutons d'un même groupe pouvaient rester cochés (a et c de l'étape 3 ; Mo et Go de l'étape 2, d'où « 100 » lu comme 100 Go).</li>
	<li>Ces essais ont fait adapter le source à OS2PC : une chaîne construite par <code>S[0] := Chr(N)</code> et <code>Move</code> doit aussi se terminer par un octet nul ; une constante faite de deux chaînes jointes par <code>+</code> ne garde que la première ; la vérification de la chaîne de certificats est écrite avec une boucle <code>While</code>.</li>
</ul>

<b>Nouveau (demande 327) : fichier HOSTS.</b> Le disque construit (système ou Serveur Web) reçoit <code>C:\MPTN\ETC\HOSTS</code> (ligne <code>127.0.0.1 localhost</code>) et son CONFIG.SYS la ligne <code>SET ETC=C:\MPTN\ETC</code>, comme OS/2 Warp ; un dossier <code>MPTN</code> du système d'origine est copié tel quel à la place. Essai : image construite par MIGTOOLS compilé pour Linux (<code>/CONTENT:SYSTEM /FORMAT:RAW</code>), démarrée dans QEMU : le fichier est là et <code>PING localhost</code> répond. Voir [Réseau](Réseau#fichier-hosts--cmptnetchosts-nouveau-demande-327).

## North Commander (APPS/NC.PAS) : gestionnaire de fichiers à deux panneaux


Le dossier <b>Système OS2-Zero</b> contient <b>North Commander</b> (NC.EXE, icône d'une fenêtre à deux panneaux bleus et à la barre des touches de fonction), le gestionnaire de fichiers à deux panneaux de <b>NC.PAS</b> du dépôt NORTONCOMMANDER-0, refait pour le Presentation Manager : fenêtre à bordure de taille, barre de menus d'OS/2 (<b>Gauche</b>, <b>Fichiers</b>, <b>Disque</b>, <b>Commandes</b>, <b>Options</b>, <b>Droite</b>, <b>?</b>), boîtes de dialogue d'OS/2 et cadres en relief de Warp 3. Il respecte les touches et le fonctionnement de Norton Commander. Un seul fichier source, APPS/NC.PAS, compilé par OS2PC, sans dépendance externe.

<img width="1024" height="768" alt="OS/2-0 : North Commander, panneau complet à gauche avec trois fichiers sélectionnés et panneau Info à droite" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NC_PANNEAUX.png" />

<ul>
	<li><b>Barre des touches de fonction</b> en bas de la fenêtre, comme Norton Commander : <b>F1</b> Aide, <b>F2</b> Menu utilisateur, <b>F3</b> Voir, <b>F4</b> Éditer, <b>F5</b> Copier, <b>F6</b> Renommer ou déplacer, <b>F7</b> Créer un répertoire, <b>F8</b> Supprimer, <b>F9</b> Menu déroulant, <b>F10</b> Quitter. Les libellés changent quand on tient <b>Maj</b> (nouveau fichier, copier ou renommer ici, enregistrer la configuration), <b>Ctrl</b> (panneaux gauche et droit, tris) ou <b>Alt</b> (lecteurs, recherche, historique, agrandir, arbre NCD), et selon le mode (visualiseur, éditeur). Un clic sur un bouton de la barre appuie la touche.</li>
	<li><b>Panneaux</b> : bref (trois colonnes), complet (nom, taille, date, heure ; un clic sur l'en-tête trie), <b>Info</b> (mémoire, disque et volume avec la barre d'occupation, statistiques du répertoire, fichier DIRINFO), <b>Arbre</b> (l'autre panneau suit le curseur), <b>Vue rapide</b> du fichier sous le curseur, désactivé ; tri par nom, extension, heure, taille ou non trié, répertoires d'abord ; filtre (tous, programmes, masques) ; mini-statut ; choix du lecteur (Alt+F1, Alt+F2).</li>
	<li><b>Fichiers</b> : copie et déplacement de fichiers et de répertoires entiers (boîte de confirmation de l'écrasement : Écraser, Tous, Sauter, Annuler), suppression (répertoires non vides et fichiers en lecture seule confirmés), création de répertoires imbriqués, attributs, taille des répertoires ; sélection par Ins, bouton 2 de la souris, <b>Gris +</b>, <b>Gris -</b>, <b>Gris *</b> et restauration de la sélection ; comparaison des répertoires ; recherche rapide (Ctrl+S, Alt+lettre).</li>
	<li><b>Visualiseur (F3)</b> en <b>ASCII</b> ou en <b>hexadécimal (F4)</b> : coupure des lignes (F2), atteindre une ligne, une position $hexa ou un pourcentage (F5), recherche de texte ou d'octets en hexadécimal (F7, Maj+F7), fichiers jusqu'à 16 Mo. <b>Éditeur interne (F4)</b> : insertion ou remplacement, retrait automatique, recherche, suppression de ligne (Ctrl+Y), enregistrement (F2), coloration syntaxique (F6, nouveau, demande 328 : voir <a href="#north-commander--coloration-syntaxique-dans-léditeur-f6-nouveau-demande-328">plus bas</a>) ; éditeur et visualiseur externes au choix.</li>
	<li><b>Ligne de commande</b> sous les panneaux (horloge à droite) : commandes internes CD, lecteur:, CLS et EXIT ; les commandes de CMD.EXE (DIR, TYPE, COPY…) affichent leur sortie dans l'<b>écran de sortie</b> (Ctrl+O, comme l'écran sous les panneaux de NC) ; les programmes de PM sont lancés directement, les programmes en mode texte dans une <b>fenêtre OS/2</b> (Maj+Entrée pour toute commande) ; historique (Ctrl+E, Ctrl+X, Alt+F8), Ctrl+Entrée et Ctrl+[ ] copient le nom ou le chemin. Entrée sur un fichier lance le programme ou l'application associée à son extension (<b>NC.EXT</b>, sinon les <a href="#north-commander--associations-des-extensions-nouveau">associations intégrées</a>).</li>
	<li><b>Commandes</b> : menu utilisateur <b>NC.MNU</b> (touche, titre et commandes avec les substitutions !.!, !, !: et !\ de Norton Commander ; un menu d'exemple est proposé), recherche de fichiers (Alt+F7 : masques, texte contenu, casse, disque, répertoire ou tous les disques ; la liste mène au fichier ou au visualiseur), <b>arbre NCD</b> (Alt+F10, recherche rapide, F7 crée un répertoire), permutation des panneaux (Ctrl+U), disquettes (DISKCOPY, FORMAT dans une fenêtre OS/2), nom du volume.</li>
	<li><b>Options</b> : configuration (fichiers cachés, confirmations, Ins qui descend, barre des touches, mini-statut, horloge, exécution dans une fenêtre OS/2, menu au démarrage), trois jeux de couleurs (Norton bleu, OS/2 à listes blanches, noir et blanc) ; tout est enregistré dans <b>NC.INI</b> avec les répertoires, modes, tris, filtres et l'historique. Paramètres : <code>NC [répertoire_gauche] [répertoire_droit]</code>.</li>
</ul>

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NC_HEXA.png" width="400" alt="North Commander : visualiseur hexadécimal"><br><i>F3 puis F4 : le visualiseur en hexadécimal (adresse, 16 octets, ASCII)</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NC_MENU.png" width="400" alt="North Commander : menu Gauche"><br><i>F9 : la barre de menus d'OS/2, menu Gauche (modes, tris, filtre, lecteur)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NC_SORTIE.png" width="400" alt="North Commander : écran de sortie"><br><i>DIR dans la ligne de commande : l'écran de sortie (Ctrl+O : retour aux panneaux)</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NC_ARBRE.png" width="400" alt="North Commander : panneau Arbre"><br><i>Panneau Arbre à gauche : le panneau de droite suit le répertoire choisi</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NC_NCD.png" width="400" alt="North Commander : arbre NCD"><br><i>Alt+F10 : l'arbre NCD des répertoires</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NC_RECHERCHE.png" width="400" alt="North Commander : recherche de fichiers"><br><i>Alt+F7 : recherche de fichiers (masques, texte, casse, étendue)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NC_SUPPRESSION.png" width="400" alt="North Commander : suppression d'un répertoire non vide"><br><i>F8 sur un répertoire non vide : Supprimer, Tous, Sauter, Annuler</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NC_OS2.png" width="400" alt="North Commander : couleurs OS/2"><br><i>Options &gt; Couleurs &gt; OS/2 : listes blanches, programmes en vert</i></td>
	</tr>
	<tr>
		<td align="center" colspan="2"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NC_DOSSIER.png" width="400" alt="Le dossier Système OS2-Zero avec North Commander"><br><i>Le dossier Système OS2-Zero du bureau, avec North Commander</i></td>
	</tr>
</table>

### North Commander : associations des extensions (nouveau)

<b>Nouveau : associations intégrées (NC.EXT complété).</b> Jusqu'ici, Entrée sur un fichier ne connaissait que les neuf lignes de NC.EXT par défaut (texte, Pascal, BMP, HTML, MP3, WAV, PDF, XLC, SON/MID) : un <code>.NES</code>, un <code>.MOV</code>, un <code>.SVR</code>, un <code>.P4</code> ou un <code>.M</code> donnait « Aucune association ». North Commander a maintenant une table d'<b>associations intégrées</b> (procédure <code>BuiltinExt</code> de <code>APPS/NC.PAS</code>) : chaque programme d'OS2-Zero avec les extensions qu'il ouvre <b>vraiment</b> quand on lui passe le fichier (relevé dans l'analyse de sa ligne de commande et dans ses fonctions de chargement). Fonctionnement :

<ul>
	<li><b>NC.EXT garde la priorité</b> : ses lignes sont lues d'abord. Une extension <b>absente</b> de NC.EXT prend l'association intégrée. Un NC.EXT écrit par une version précédente (les neuf lignes) n'empêche donc plus les nouvelles associations : il suffit de ne pas y mettre l'extension.</li>
	<li><b>Seulement les programmes présents</b> : une association intégrée n'est prise que si son programme existe dans <code>C:\</code> (installation sans le composant Jeux ou Multimédia, par exemple). Une extension peut avoir plusieurs lignes : la première dont le programme est présent est prise (Paint, puis PhotoEditor pour les images ; Bloc-notes, puis Pascal Developer pour le texte ; Zero QBasic, puis GW-BASIC ; Acrodoc, puis WorDium pour le PDF). Sans association, le message reste « Aucune association pour .X (NC.EXT) : F3 pour voir ».</li>
	<li>Le fichier est passé par son <b>chemin complet entre guillemets</b> (<code>"!:!\!.!"</code>) : plusieurs programmes ne cherchent pas un nom sans chemin dans le répertoire courant (le Lecteur MP3 le cherche à côté de MP3PLAY.EXE, Math et StormView dans leur dossier d'exemples), et les noms longs avec des espaces passent.</li>
	<li><b>Commandes &gt; Éditer le fichier des extensions (NC.EXT)</b>, quand NC.EXT n'existe pas, l'écrit avec les associations intégrées des programmes présents (avec un en-tête qui rappelle les substitutions et le repli) ; on le modifie ensuite à la main. L'aide (F1) le rappelle aussi.</li>
</ul>

<table>
	<tr><th>Extensions</th><th>Programme</th><th>Preuve dans le source</th></tr>
	<tr><td>TXT INI LOG ME 1ST CFG DIZ MD XML JSON</td><td>Bloc-notes (NOTEPAD.EXE), sinon Pascal Developer</td><td>APPS/NOTEPAD.PAS : « [/N] fichier »</td></tr>
	<tr><td>PAS INC PP ASM</td><td>Pascal Developer (PASDEV.EXE)</td><td>PASDEV.PAS : OpenDoc de chaque paramètre</td></tr>
	<tr><td>P4 ABP ABAP</td><td>Pascal/4 Developer (P4DEV.EXE)</td><td>APPS/P4DEV.PAS : OpenDoc, ImportAbap pour .ABP/.ABAP</td></tr>
	<tr><td>MOD DEF M2P</td><td>Modula-2 Developer (M2DEV.EXE)</td><td>APPS/M2DEV.PAS : OpenAny, projet .M2P</td></tr>
	<tr><td>ADB ADS ADA ADP</td><td>Ada Developer (ADADEV.EXE)</td><td>APPS/ADADEV.PAS : OpenAny, projet .ADP</td></tr>
	<tr><td>OBN OB OBR OBP</td><td>Oberon Developer (OBERDEV.EXE)</td><td>APPS/OBERDEV.PAS : OpenAny, projet .OBP</td></tr>
	<tr><td>F FOR F77 F7P</td><td>Fortran 77 Developer (F77DEV.EXE)</td><td>APPS/F77DEV.PAS : OpenAny, projet .F7P</td></tr>
	<tr><td>CBL COB CPY CBP</td><td>Cobol Developer (COBOLDEV.EXE)</td><td>APPS/COBOLDEV.PAS : OpenAny, projet .CBP</td></tr>
	<tr><td>CPP CXX CC C HPP HXX HH H CPJ</td><td>C++ Developer (CPPDEV.EXE)</td><td>APPS/CPPDEV.PAS : OpenAny, projet .CPJ</td></tr>
	<tr><td>RS RSP</td><td>Rust Developer (RUSTDEV.EXE)</td><td>APPS/RUSTDEV.PAS : fichier Rust, projet .RSP (un Cargo.toml s'ouvre depuis Rust Developer)</td></tr>
	<tr><td>RB RBW RBP</td><td>Ruby Developer (RUBYDEV.EXE ; nouveau, demande 267)</td><td>APPS/RUBYDEV.PAS : OpenAny, fichier Ruby, projet .RBP</td></tr>
	<tr><td>CS ZCP</td><td>Zero C# Developer (CSDEV.EXE)</td><td>APPS/CSDEV.PAS : OpenAny, projet .ZCP</td></tr>
	<tr><td>JS</td><td>Zero Node.js Developer (NODEDEV.EXE)</td><td>APPS/NODEDEV.PAS : OpenAny</td></tr>
	<tr><td>BAS</td><td>Zero QBasic (QBASIC.EXE), sinon GW-BASIC</td><td>APPS/QBASIC.PAS : « [[/RUN]fichier] » ; APPS/GWBASIC.PAS : « [fichier[.BAS]] »</td></tr>
	<tr><td>PY</td><td>Python 3 (PYTHON3.EXE, fenêtre OS/2)</td><td>APPS/PYTHON3.PAS : « [file] »</td></tr>
	<tr><td>PSC</td><td>PSCRIPT (PSCRIPT.EXE, interpréteur PascalScript, fenêtre OS/2 ; nouveau)</td><td>PSCRIPT.PAS : « script.psc [arguments] »</td></tr>
	<tr><td>VBS</td><td>CSCRIPT (CSCRIPT.EXE, hôte de script VBScript, fenêtre OS/2 ; nouveau)</td><td>CSCRIPT.PAS : « [options] script.vbs [arguments] »</td></tr>
	<tr><td>PS1</td><td>Zero PowerSheller (ZPSHELL.EXE, fenêtre OS/2)</td><td>ZPSHELL.PAS : premier paramètre = script (-File)</td></tr>
	<tr><td>VPP</td><td>Visual Pascal (VP.EXE)</td><td>VP.PAS : « un fichier .VPP »</td></tr>
	<tr><td>PHP ASP PSP CSS</td><td>Web Developer (WEBDEV.EXE)</td><td>APPS/WEBDEV.PAS : OpenFile de chaque paramètre</td></tr>
	<tr><td>SQL DBF CSV MYD MDF</td><td>SQL Developer (SQLDEV.EXE)</td><td>APPS/SQLDEV.PAS : FmtOfExt, base .MDF, sinon fichier .SQL</td></tr>
	<tr><td>DOC DOCX WPD GAT GPX</td><td>WorDium (WORDIUM.EXE)</td><td>WORDIUM.PAS : LoadAnyDocument</td></tr>
	<tr><td>XLC XLS XLSX</td><td>Excelsior (EXCELSIO.EXE)</td><td>EXCELSIO.PAS : IsXLSXExt, IsXLSExt, sinon XLC</td></tr>
	<tr><td>MPP MPT MPX</td><td>Davidson Project (DAVIDSON.EXE ; nouveau)</td><td>APPS/DAVIDSON.PAS : CommandLineFile, LoadProjectByExt</td></tr>
	<tr><td>PPT PPTX</td><td>PowerPoint (POWERPNT.EXE)</td><td>APPS/POWERPNT.PAS : LoadPPTX, LoadPresentationFile</td></tr>
	<tr><td>PDF</td><td>Acrodoc (ACROBAT.EXE), sinon WorDium</td><td>APPS/ACROBAT.PAS : « [fichier.pdf] »</td></tr>
	<tr><td>HTM HTML</td><td>Navigateur Web (BROWSER.EXE)</td><td>BROWSER.PAS : un chemin C:\ devient file:///</td></tr>
	<tr><td>INF HLP</td><td>VIEW, livres d'aide (VIEW.EXE)</td><td>APPS/VIEW.PAS : « VIEW [unité:][chemin]nomfich »</td></tr>
	<tr><td>WAB</td><td>Carnet d'adresses (CARNET.EXE)</td><td>APPS/CARNET.PAS : « CARNET D:\AMIS.WAB »</td></tr>
	<tr><td>SDB</td><td>Simply (SIMPLY.EXE)</td><td>APPS/SIMPLY.PAS : AddExt(ParamStr(1), 'SDB')</td></tr>
	<tr><td>KDBX KDB</td><td>Cléorium (CLEORIUM.EXE)</td><td>CLEORIUM.PAS : « CLEORIUM [base.kdbx] »</td></tr>
	<tr><td>BMP DIB GIF PNG JPG JPEG APNG PCX TIF TIFF TGA TARGA ICO CUR XBM LBM ILBM HDR RGBE FAX EXR DNG BGX DDS DCM ARW CR2 PPM MSP MAC PNTG</td><td>Paint (PAINT.EXE)</td><td>APPS/PAINT.PAS : liste des extensions de LoadImage</td></tr>
	<tr><td>PSD (et les images, sans Paint)</td><td>PhotoEditor (PSP.EXE)</td><td>APPS/PSP.PAS : LoadFileByExt</td></tr>
	<tr><td>MET PIF SPL</td><td>Visionneuse d'images (PICVIEW.EXE)</td><td>PICVIEW.PAS : KindOf</td></tr>
	<tr><td>CDR WPG</td><td>CorailDRAW (CORELDRW.EXE)</td><td>APPS/CORELDRW.PAS : LoadAny</td></tr>
	<tr><td>CDT MOL SDF SMI</td><td>ChemDraw (CHEMDRAW.EXE)</td><td>APPS/CHEMDRAW.PAS : LoadAnyFile</td></tr>
	<tr><td>MP3 M3U</td><td>Lecteur MP3 (MP3PLAY.EXE)</td><td>MP3PLAY.PAS : AddPath (liste .M3U)</td></tr>
	<tr><td>WAV</td><td>Audio numérique (DIGAUDIO.EXE)</td><td>DIGAUDIO.PAS : LoadWav</td></tr>
	<tr><td>MID SON</td><td>Notator (NOTATOR.EXE)</td><td>NOTATOR.PAS : LoadCommandLine</td></tr>
	<tr><td>MP4 M4V MOV 3GP 3G2 F4V FLV AVI DIVX WMV ASF MKV WEBM</td><td>Visionneuse vidéo (VIDPLAY.EXE)</td><td>APPS/VIDPLAY.PAS : DoOpen (conteneur reconnu par le contenu)</td></tr>
	<tr><td>TS</td><td>Téléviseur (TV.EXE)</td><td>TV.PAS : « [fichier.TS] »</td></tr>
	<tr><td>NES</td><td>Émulateur NES (NES.EXE)</td><td>NES.PAS : « NES [unité:][chemin]jeu.nes »</td></tr>
	<tr><td>CUE</td><td>Émulateur PS1 (PS1.EXE)</td><td>PS1.PAS : images .CUE</td></tr>
	<tr><td>ADF</td><td>Amiga (AMIGA.EXE)</td><td>APPS/AMIGA.PAS : disquette .ADF</td></tr>
	<tr><td>ST MSA</td><td>Atari ST (ATARIST.EXE)</td><td>APPS/ATARIST.PAS : disquette .ST ou .MSA</td></tr>
	<tr><td>DSK DO PO</td><td>Apple II (APPLE2.EXE)</td><td>APPS/APPLE2.PAS : disquette de 140 Ko (ordre DOS 3.3 ou ProDOS)</td></tr>
	<tr><td>NIB WOZ 2MG HDV</td><td>Apple II (APPLE2.EXE)</td><td>APPS/APPLE2.PAS (demande 153) : disquette en quartets (.NIB), en bits (.WOZ, lecture seule), .2MG ; disque dur ProDOS (.HDV, connecteur 5)</td></tr>
	<tr><td>ZIP ARJ LZH LHA ARC ZOO GZ TGZ TAR BZ2 TBZ Z XZ LZM PAK CPI CPIO</td><td>Archive compressé (ARCHIVE.EXE)</td><td>APPS/ARCHIVE.PAS : « ARCHIVE [nom] » (IsArcExt de l'Explorateur)</td></tr>
	<tr><td>ISO GRV</td><td>Graveur CD/DVD (GRAVEUR.EXE)</td><td>GRAVEUR.PAS : « [projet.GRV | image.ISO] »</td></tr>
	<tr><td>TORRENT TOR</td><td>Client Torrent (TORRENT.EXE)</td><td>APPS/TORRENT.PAS : « TORRENT fichier.torrent »</td></tr>
	<tr><td>BIN</td><td>Éditeur Hex (HEXEDIT.EXE)</td><td>APPS/HEXEDIT.PAS : « HEXEDIT [fichier] »</td></tr>
	<tr><td>M NB WL MX CDF WXF NBP WDX</td><td>Math (MATH.EXE)</td><td>APPS/MATH.PAS : LoadNotebook</td></tr>
	<tr><td>SVR</td><td>StormView (STORMVW.EXE)</td><td>APPS/STORMVW.PAS : LoadAny (ParseSVR)</td></tr>
	<tr><td>VSP</td><td>OpenVSP (OPENVSP.EXE)</td><td>APPS/OPENVSP.PAS : « OPENVSP [fichier.VSP] »</td></tr>
	<tr><td>PRO</td><td>Soufflerie (SOUFFLE.EXE)</td><td>APPS/SOUFFLE.PAS : « SOUFFLE [fichier.PRO] »</td></tr>
	<tr><td>VCT</td><td>VCCTL (VCCTL.EXE)</td><td>APPS/VCCTL.PAS : « VCCTL [projet.VCT] »</td></tr>
	<tr><td>CGM</td><td>CEMGEMS (CEMGEMS.EXE)</td><td>APPS/CEMGEMS.PAS : « CEMGEMS [recette.CGM] »</td></tr>
	<tr><td>CSM</td><td>COMSOL (COMSOL.EXE <code>-inputfile … -graphics -nosave</code>)</td><td>APPS/COMSOL.PAS : exemple de la ligne de commande</td></tr>
	<tr><td>SRD DFD</td><td>SolderRun-BPM (SOLDERUN.EXE)</td><td>APPS/SOLDERUN.PAS : « SOLDERUN [fichier.SRD|fichier.DFD] »</td></tr>
	<tr><td>FRC</td><td>Générateur de Fractal (FRACTAL.EXE)</td><td>APPS/FRACTAL.PAS : « [fichier.FRC] »</td></tr>
	<tr><td>SDK</td><td>Générateur de Sodoku (GSODOKU.EXE)</td><td>APPS/GSODOKU.PAS : « [fichier.SDK] »</td></tr>
	<tr><td>GGUF</td><td>Agent conversationnel (AGENTIA.EXE)</td><td>APPS/AGENTIA.PAS : « AGENTIA fichier.gguf »</td></tr>
</table>

Les fichiers .EXE, .COM, .CMD et .BAT restent lancés directement, comme avant. Les programmes en mode texte (Python 3, Zero PowerSheller) s'ouvrent dans une fenêtre OS/2, comme les autres commandes de North Commander.

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NC_EXT_ANCIEN.png" width="400" alt="North Commander : un ancien NC.EXT de neuf lignes"><br><i>Un NC.EXT ancien (les neuf lignes par défaut) dans l'éditeur de North Commander</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NC_EXT_SVR.png" width="400" alt="North Commander : Entrée sur FLORIDE.SVR ouvre StormView"><br><i>Avec cet ancien NC.EXT, Entrée sur C:\STORMVW\FLORIDE.SVR ouvre StormView (association intégrée)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NC_EXT_P4.png" width="400" alt="North Commander : Entrée sur BONJOUR.P4 ouvre Pascal/4 Developer"><br><i>Entrée sur C:\PASCAL4\BONJOUR.P4 : Pascal/4 Developer</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NC_EXT_MOV.png" width="400" alt="North Commander : Entrée sur BARRES.MOV ouvre la Visionneuse vidéo"><br><i>Entrée sur C:\VIDPLAY\BARRES.MOV : la Visionneuse vidéo</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NC_EXT_NES.png" width="400" alt="North Commander : Entrée sur OS2DEMO.NES ouvre l'Émulateur NES"><br><i>Entrée sur C:\NES\OS2DEMO.NES : l'Émulateur NES</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NC_EXT_MATH.png" width="400" alt="North Commander : Entrée sur ALGEBRE.M ouvre Math"><br><i>Entrée sur C:\MATH\ALGEBRE.M : Math</i></td>
	</tr>
	<tr>
		<td align="center" colspan="2"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NC_EXT_DEFAUT.png" width="400" alt="North Commander : NC.EXT écrit avec les associations intégrées"><br><i>Sans NC.EXT, Commandes &gt; Éditer le fichier des extensions l'écrit avec les associations intégrées (59 lignes)</i></td>
	</tr>
</table>


<b>Corrigé</b> : une commande lancée dans une fenêtre OS/2 (programme externe, ou option d'exécution en fenêtre) s'arrête maintenant sur « Presse une touche pour continuer... » avant que la fenêtre se ferme. North Commander demandait <code>CMD /C commande /C PAUSE</code>, et CMD.EXE passait « /C PAUSE » à la commande comme paramètre ; il demande maintenant <code>CMD /C commande &amp; PAUSE</code> (voir <a href="Commandes#commandes-enchaînées-de-cmdexe----et--nouveau">Commandes enchaînées de CMD.EXE</a>). Essayé dans QEMU avec <code>tree</code> : la fenêtre attend une touche.

<b>Corrigé (programmes de l'Atari ST)</b> : Entrée sur un fichier <b>.PRG</b>, <b>.TOS</b> ou <b>.TTP</b> ne faisait rien (« Aucune association pour .PRG »). Ces extensions, avec <b>.APP</b>, sont maintenant dans les associations intégrées de North Commander, avec les images de disquette .ST et .MSA : Entrée ouvre l'émulateur <a href="#atari-st-appsataristpas">Atari ST</a> en fenêtre, qui démarre le bureau GEM puis lance le programme. Un <code>NC.EXT</code> déjà écrit n'a pas besoin d'être modifié : une extension qui n'y figure pas prend l'association intégrée, et un <code>NC.EXT</code> créé par Commandes → Éditer le fichier des extensions contient la ligne <code>st msa prg app tos ttp: C:\ATARIST.EXE "!:!\!.!"</code>. Essayé dans OS2-Zero (QEMU) : North Commander ouvert dans <code>C:\ATARIST</code>, Entrée sur BONJOUR.PRG lance le programme dans l'émulateur.

<img width="640" height="480" alt="North Commander : Entrée sur BONJOUR.PRG ouvre l'émulateur Atari ST qui lance le programme" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NC_PRG.png" />

<b>Corrigé (double-clic sous VirtualBox)</b> : un double-clic sur un fichier dont le programme associé est un programme de PM (par exemple <b>PASCAL.INF</b>, ouvert par VIEW) gelait tout le système dans VirtualBox : le pointeur disparaissait et Ctrl+Alt+Suppr ne répondait plus. Entrée sur le même fichier, ou <code>VIEW PASCAL.INF</code> tapé dans une invite de commandes, fonctionnait. North Commander lançait le programme pendant le message du double-clic, bouton encore enfoncé ; avec la souris intégrée de VirtualBox, ce lancement en plein clic bloquait le système. Il attend maintenant le relâchement du bouton (message posté à la réception de WM_BUTTON1UP, ou au plus tard 600 ms après le double-clic) avant de lancer le programme, d'entrer dans un dossier ou de suivre l'arbre. Essayé dans QEMU : le bouton tenu après le double-clic, rien n'est lancé ; au relâchement, VIEW s'ouvre sur PASCAL.INF ; un double-clic sur un dossier y entre toujours. QEMU n'a jamais montré le gel : l'essai dans VirtualBox reste à faire avec les nouvelles images ISO.

<img width="640" height="480" alt="North Commander : VIEW ouvert sur PASCAL.INF après un double-clic, au relâchement du bouton" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NC_DBLCLIC_INF.png" />

### North Commander : mode texte (plein écran, SSH) (nouveau, demande 156)

<b>Nouveau (demande 156) : deux North Commander dans le même programme.</b> NC.EXE a maintenant, en plus de sa fenêtre du Presentation Manager (inchangée), un <b>mode texte complet</b> dans l'esprit du Norton Commander d'origine. Lancé d'une session <b>OS/2 plein écran</b>, d'un terminal <b>SSH</b> (Serveur SSH, SSHSRV) ou de la console série (COM1), North Commander s'affiche en caractères dans l'écran de la session ; lancé du bureau, d'un dossier, de l'Explorateur ou d'une <b>fenêtre OS/2</b>, il reste l'application du Presentation Manager, avec son apparence d'OS/2, exactement comme avant. Les associations du bureau et de l'Explorateur ouvrent donc toujours la version PM.

<b>Paramètres de la ligne de commande</b> : <code>NC [/TEXT | /GUI | /GRAPHICS] [répertoire_gauche] [répertoire_droit]</code>.
<ul>
	<li><code>/TEXT</code> (ou <code>/TEXTE</code>) : mode texte, même dans une fenêtre OS/2 ;</li>
	<li><code>/GUI</code> ou <code>/GRAPHICS</code> (aussi <code>/PM</code>) : fenêtre du Presentation Manager, même d'une session plein écran ;</li>
	<li><code>/?</code> : l'aide de la ligne de commande, écrite dans la session (dans une boîte de message si NC est lancé du bureau) ;</li>
	<li>sans <code>/TEXT</code> ni <code>/GUI</code> : mode texte si la session de l'appelant est un terminal (SSH, console série), s'il n'y a pas de Presentation Manager, ou si elle est au premier plan sans être la session de PM (session plein écran, même test que Zero QBasic) ; sinon le Presentation Manager. Les options ne comptent plus parmi les deux répertoires des panneaux.</li>
</ul>

<b>Ce que fait le mode texte</b> : les deux panneaux à cadre double (bref, complet, Info, Arbre, Vue rapide, mini-statut, panneau actif en surbrillance), la ligne de commande avec l'horloge, la barre des touches F1 à F10, la <b>barre de menus</b> (F9, Alt+G, F, D, C, O, R, ou un clic sur la ligne du haut : Gauche, Fichiers, Disque, Commandes, Options, Droite, ?, avec les coches et les raccourcis), le visualiseur F3 (texte, coupure, hexadécimal, recherche), l'éditeur F4, Copier F5, Renommer ou déplacer F6, Créer un répertoire F7, Supprimer F8, le menu utilisateur NC.MNU (F2), les associations NC.EXT et intégrées (Entrée), la recherche rapide (Ctrl+S), Alt+F1/Alt+F2 (lecteur), Alt+F7 (recherche de fichiers), Alt+F8 (historique), Alt+F10 (arbre NCD), Ctrl+O (écran de sortie), Ctrl+L, Ctrl+Q, Ctrl+U… Les boîtes de dialogue et de message (Oui/Non/Annuler, cases à cocher, listes, champs) sont des boîtes grises à cadre double avec une ombre. En plein écran, la <b>souris</b> marche aussi : clic sur un fichier, double clic pour Entrée, bouton droit pour sélectionner, clic sur l'en-tête d'une colonne pour trier, sur la barre des touches, dans les menus et les boîtes, molette.

<b>Comment c'est fait</b> : le code des panneaux, des opérations sur les fichiers, de NC.EXT, du visualiseur et de l'éditeur est <b>commun</b> aux deux modes (une seule copie dans APPS/NC.PAS) ; le mode texte ajoute seulement le dessin en caractères (tableau de cellules, procédures <code>TxRender</code>, <code>TxPaint*</code>), ses boîtes (<code>TxAsk</code>, <code>TxDlgRun</code>), sa barre de menus (relevée dans <code>BuildMenu</code>, <code>TxMenuRun</code>) et sa boucle (<code>TxMain</code>). Les touches de <code>KbdCharIn</code> sont traduites en messages WM_CHAR et passent par la même fonction <code>Key</code> que la fenêtre de PM. L'écran est écrit par <b>VIOCALLS</b> (<code>VioWrtCellStr</code>, seulement les lignes qui ont changé ; curseur par <code>VioSetCurPos</code>, fond intense par <code>VioSetState</code>), la souris par <b>MOUCALLS</b>. Dans un <b>terminal</b> (SSH, console série), l'écran de la session n'est vu qu'à travers la console du noyau : North Commander écrit alors des <b>séquences ANSI</b> (position, couleurs, curseur) sur la sortie standard, seulement pour les cellules qui ont changé ; le noyau les applique à l'écran de la session et les transmet au client en UTF-8. Les traits des cadres sont ceux de la page de code 850 (╔ ═ ╦ ╩ ╠ ╣ ║ │ ─), qu'affichent aussi la fenêtre OS/2 et le terminal. Les commandes tapées (et les programmes en mode texte lancés par Entrée) s'exécutent dans la session de North Commander, comme sous le DOS : les panneaux s'effacent, <code>CMD.EXE /C</code> exécute la commande, puis les panneaux reviennent ; Ctrl+O montre l'écran de sortie. Un programme du Presentation Manager s'ouvre sur le bureau. Le noyau a une nouvelle opération <code>KrnSesCtl 30</code> (la session de l'appelant a-t-elle un terminal ?) ; avec un noyau plus ancien, North Commander reconnaît la session de SSHSRV par son titre.

<b>Essais (QEMU)</b> : session « Invite de commandes OS/2 » plein écran, <code>nc C:\ C:\ASMDEV</code> : panneaux, sélection (Ins), F9 et les menus, F3 (texte et hexadécimal), F4, F5 (copie vers D:), F7, F8 (suppression confirmée), Alt+F1, Ctrl+L, Ctrl+Q, panneau Arbre, F1, DIR dans la ligne de commande puis Ctrl+O, F10 : l'écran de la session revient comme avant. Souris : clic, bouton droit, double clic, molette, clic sur la ligne du haut (menu Disque) puis sur un article, sur le bouton OK d'une boîte et sur F1 de la barre des touches. <code>nc /?</code> ; <code>nc /text</code> dans une fenêtre OS/2 ; <code>nc</code> dans une fenêtre OS/2 et l'objet North Commander du dossier Système OS2-Zero : la fenêtre de PM, inchangée. <b>SSH</b> : Serveur SSH lancé par STARTUP.CMD (<code>SSHSRV /ADDUSER:… /PASSWORD:…</code>, <code>SSHSRV /START</code>), client OpenSSH de Linux (<code>ssh -tt</code>, réseau de QEMU redirigé vers le port 22) : <code>nc</code> affiche les deux panneaux dans le terminal (rendu vérifié par un émulateur de terminal) ; F9 et les menus (dont Commandes → Arbre NCD), F3, F5, F7 (création de C:\SSHTEST), F2, F1, Tab, Fin, Échap, une commande (VER, DIR) puis Ctrl+O, F10 et Oui fonctionnent ; même essai avec l'ancien noyau (repli par le titre de la session) et sur la console série COM1.

<b>Limites</b> : en SSH, pas de souris ; les terminaux n'envoient pas toujours Alt+lettre ni Maj, Ctrl ou Alt avec F1 à F10 (le noyau ne les reçoit pas) : F9 ouvre les menus, qui donnent toutes ces commandes. Un programme lancé de North Commander en SSH qui écrit directement dans l'écran par VIOCALLS (sans la console) n'est pas vu par le client. Le mode texte se règle sur la taille de la session (80 × 25 ou plus, jusqu'à 132 × 60).

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NC_TEXTE.png" width="400" alt="North Commander en mode texte dans une session OS/2 plein écran"><br><i>Session OS/2 plein écran : <code>nc C:\ C:\ASMDEV</code>, deux fichiers sélectionnés à droite</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NC_TEXTE_MENU.png" width="400" alt="North Commander en mode texte : menu Fichiers"><br><i>F9 : la barre de menus en mode texte, menu Fichiers</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NC_TEXTE_COPIE.png" width="400" alt="North Commander en mode texte : boîte Copier"><br><i>F5 : la boîte Copier (champ, case à cocher, boutons)</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NC_TEXTE_INFO.png" width="400" alt="North Commander en mode texte : panneau Information"><br><i>Ctrl+L : le panneau Information</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NC_TEXTE_SORTIE.png" width="400" alt="North Commander en mode texte : écran de sortie"><br><i>DIR dans la ligne de commande : la commande s'exécute dans la session, l'écran de sortie garde la barre des touches</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NC_TEXTE_AIDE.png" width="400" alt="North Commander : NC /?"><br><i><code>nc /?</code> : l'aide de la ligne de commande</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NC_TEXTE_FENETRE.png" width="400" alt="North Commander /TEXT dans une fenêtre OS/2"><br><i><code>nc /text</code> dans une fenêtre OS/2</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NC_GUI.png" width="400" alt="North Commander dans le Presentation Manager, inchangé"><br><i><code>nc</code> dans une fenêtre OS/2 : la fenêtre du Presentation Manager, inchangée</i></td>
	</tr>
</table>

<b>Corrigé :</b> l'aide et la boîte « À propos » de North Commander écrivaient « dépÖt » au lieu de « dépôt ».

<b>Nouveau (demande 230) : programmes Linux.</b> North Commander reconnaît les programmes Linux (fichiers ELF sans extension, signature <code>7Fh 'ELF'</code> lue à la lecture du panneau) : ils s'affichent dans la couleur des programmes, et <b>Entrée</b> les exécute dans une fenêtre OS/2 (<code>CMD /C programme &amp; PAUSE</code>, la fenêtre reste ouverte à la fin ; en mode texte, dans la session de North Commander), comme un <code>.EXE</code>. Un programme Linux tapé sur la ligne de commande de North Commander (<code>T32 depuis NC</code>) s'exécute de même. Le chargeur du noyau le confie à la couche Linux ELFRUN.EXE (voir <a href="Compatibilité-et-virtualisation#programmes-linux-elf--couche-elfrun-nouveau">Programmes Linux (ELF)</a>).

<img width="640" height="480" alt="North Commander : Entrée sur ASM68, programme Linux de DEV-COOLS, exécuté dans une fenêtre OS/2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ELF_NC.png" />

Essai (QEMU) : dossier <code>C:\LINUX</code> (commandes BINLINUX de DEV-COOLS), Entrée sur ASM68 (aide d'ASM68 puis « Presse une touche pour continuer... »), puis <code>T32 depuis NC</code> sur la ligne de commande.

<b>Nouveau (demande 240) : programmes macOS.</b> North Commander reconnaît de la même façon les programmes macOS (Mach-O 64 bits x86-64 ou arm64, signature <code>CFh FAh EDh FEh</code>, et fichiers universels <code>CAh FEh BAh BEh</code>) : couleur des programmes, et <b>Entrée</b> les exécute dans une fenêtre OS/2 par la couche macOS MACHORUN (voir <a href="Compatibilité-et-virtualisation#programmes-macos-mach-o-64-bits-x86-64-et-arm64--couche-machorun-nouveau">Programmes macOS (Mach-O)</a>).

<img width="640" height="480" alt="North Commander : Entrée sur BONJOURA, programme macOS arm64, exécuté dans une fenêtre OS/2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MACHO_ARM64_NC.png" />

Essai (QEMU) : dossier <code>C:\MACTEST</code>, Entrée sur BONJOURX (x86-64) puis sur BONJOURA (arm64).

<b>Corrigé (demande 257) : un fichier .ASM s'ouvre dans Assembler Developer.</b> Dans les associations intégrées, .ASM figurait sur la ligne de Pascal Developer, avant celle d'Assembler Developer : Entrée ou un double-clic sur un source 8086 / 80386 (MASM, ML) ouvrait Pascal Developer. Assembler Developer passe maintenant en premier pour .ASM ; Pascal Developer reste le second choix s'il est absent. Un NC.EXT déjà écrit qui associe <code>asm:</code> à PASDEV garde la priorité : il suffit d'y retirer la ligne (Commandes → Éditer le fichier des extensions). Essayé dans OS2-Zero (QEMU) : <code>NC /GUI</code> dans C:\ASMT, Entrée sur ESSAI.ASM ouvre Assembler Developer (Intel 8086 (MS-DOS)).

## North Commander : éditeur interne, lignes de plus de 255 caractères (corrigé, demande 326)

<b>Corrigé (demande 326).</b> L'éditeur interne de North Commander (F4, fenêtre bleue « Insertion ») coupait chaque ligne à 255 caractères, la taille d'une chaîne Pascal. Un fichier qui avait une ligne plus longue perdait sa fin à l'enregistrement (F2), sans avertissement. C'est ce qui a abîmé le <code>Web.config</code> de boso : sa ligne 6 (<code>&lt;add key="DBConnection" value="..."/&gt;</code>) fait 273 caractères ; après une modification dans North Commander, le guillemet fermant avait disparu et le site répondait « Fichier de configuration incorrect : '=' attendu après l'attribut... ».
<ul>
	<li>Une ligne de plus de 200 caractères est maintenant gardée en <b>segments</b> qui se suivent dans l'éditeur ; un segment qui continue sur le suivant se termine par le signe <b>»</b>. À l'enregistrement, les segments d'une même ligne sont réécrits bout à bout, sans retour à la ligne entre eux : la ligne d'origine revient entière.</li>
	<li>La frappe, Retour arrière, Suppr, Entrée, Ctrl+Y et F8 suivent les segments : un caractère tapé dans un segment plein en crée un nouveau ; Retour arrière au début d'un segment efface le dernier caractère du segment précédent ; Ctrl+Y et F8 suppriment la ligne entière, tous ses segments.</li>
	<li>La fin de ligne du fichier est gardée (CR LF ou LF seul, d'après la première ligne), et un fichier sans retour à la ligne final reste sans.</li>
	<li>Limite connue : les tabulations sont toujours remplacées par des espaces (colonnes de 8) à la lecture.</li>
	<li>Le message de troncature ne s'affiche plus que si le fichier dépasse le nombre de lignes de l'éditeur (16 000).</li>
</ul>

<img width="640" height="480" alt="North Commander : éditeur interne sur le Web.config de boso, ligne longue gardée en segments marqués par »" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NC_EDITEUR_LIGNES_LONGUES.png" />

Essai (QEMU, CD en direct, disque HPFS en D:) : le <code>Web.config</code> de boso (94 lignes, la plus longue de 308 caractères avec les tabulations développées) ouvert par F4 : 107 segments, aucun message de troncature ; ligne 4 : Fin, Z tapé à la colonne 202, Retour arrière ; ligne suivante : Retour arrière au début du segment, puis le caractère retapé ; F2. Le fichier enregistré, relu par <code>TYPE</code> sur le port série, est identique à l'original ligne pour ligne (94 sur 94, tabulations développées). Avec ce <code>Web.config</code> (<code>server=localhost</code>), Démarrer de Vitrine Studio ouvre la page d'accueil de boso dans le Navigateur Web.

## North Commander : coloration syntaxique dans l'éditeur, F6 (nouveau, demande 328)

<b>Nouveau (demande 328).</b> Dans l'éditeur interne de North Commander (F4), la touche <b>F6 (Couleur)</b> active la <b>coloration syntaxique</b> ; un second F6 la retire. Le mode par défaut, à chaque ouverture d'un fichier, reste sans couleur. Quand la coloration est active, le titre de l'éditeur indique le langage reconnu entre crochets (<code>[Pascal]</code>, <code>[XML/HTML]</code>...). La barre des touches de l'éditeur montre maintenant « 6 Couleur », et l'aide (F1) le dit.

Le langage vient de l'extension du fichier :

<table>
<tr><th>Langage</th><th>Extensions</th><th>Ce qui est coloré</th></tr>
<tr><td>Pascal</td><td>PAS, PP, INC, DPR, LPR, DPK</td><td>mots réservés (sans tenir compte de la casse), commentaires <code>{ }</code>, <code>(* *)</code> et <code>//</code>, directives <code>{$...}</code>, chaînes <code>'...'</code> et caractères <code>#13</code>, nombres (aussi <code>$FF</code>)</td></tr>
<tr><td>C, C++, C#, Java, JavaScript</td><td>C, H, CPP, HPP, CC, CXX, HXX, CS, JAVA, JS, TS, JSON, M, RS, GO, KT, SWIFT</td><td>mots réservés de ces langages (casse respectée), commentaires <code>/* */</code> et <code>//</code>, lignes <code>#include</code>, <code>#define</code>..., chaînes <code>"..."</code> et <code>'...'</code> (avec <code>\</code>), nombres</td></tr>
<tr><td>INI</td><td>INI, CFG, CNF, CONF, REG, TOML, PRO, EXT, MNU, et CONFIG.SYS</td><td>commentaires <code>;</code>, <code>#</code> et <code>REM</code>, sections <code>[...]</code>, clés et valeurs de <code>clé=valeur</code></td></tr>
<tr><td>XML, HTML</td><td>XML, HTM, HTML, XHTML, XSL, XSLT, XSD, SVG, CONFIG (Web.config), CSPROJ, VBPROJ, VCXPROJ, PROPS, TARGETS, RESX, XAML, ASPX, ASCX, ASP, MASTER, PSP, PHP, NUSPEC, PLIST, MANIFEST, WSDL, RSS</td><td>balises, attributs, valeurs entre guillemets ou apostrophes, commentaires <code>&lt;!-- --&gt;</code>, entités <code>&amp;amp;</code>...</td></tr>
<tr><td>CMD, BAT</td><td>CMD, BAT, BTM</td><td>commandes (ECHO, SET, IF, GOTO, CALL, FOR...), <code>REM</code> et <code>::</code>, étiquettes <code>:NOM</code>, variables <code>%NOM%</code></td></tr>
</table>

Sur un autre type de fichier, F6 affiche « Coloration syntaxique : type de fichier non reconnu » et la liste des extensions reconnues. Les commentaires de plusieurs lignes (<code>{ }</code>, <code>(* *)</code>, <code>/* */</code>, <code>&lt;!-- --&gt;</code>) et les balises XML écrites sur plusieurs lignes sont suivis d'une ligne à l'autre. Les segments d'une ligne de plus de 200 caractères (demande 326) gardent la couleur d'une chaîne ou d'un commentaire commencé dans le segment précédent. Les couleurs suivent le style choisi dans Options (Norton bleu, OS/2 blanc, noir) : en style Norton, mots réservés en blanc, commentaires en gris clair, chaînes en jaune, nombres en rose, directives et noms d'attributs ou de clés en vert. La coloration marche dans les deux affichages de North Commander : la fenêtre de Presentation Manager et le mode texte (plein écran, Fenêtre OS/2, SSH).

<img width="640" height="480" alt="North Commander : éditeur interne, DEMO.PAS avec la coloration syntaxique Pascal (F6)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NC_EDITEUR_COULEUR.png" />

<img width="640" height="480" alt="North Commander : éditeur interne, DEMO.XML avec la coloration syntaxique XML/HTML (F6)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NC_EDITEUR_COULEUR_XML.png" />

Essai (QEMU, CD en direct) : des fichiers DEMO.PAS, DEMO.C, DEMO.CS, DEMO.INI, DEMO.XML et DEMO.CMD ouverts par F4 dans <code>NC /GUI</code> s'affichent sans couleur. F6 colore chacun selon son langage, avec le titre <code>[Pascal]</code>, <code>[C/C++/C#]</code>, <code>[INI]</code>, <code>[XML/HTML]</code> ou <code>[CMD/BAT]</code> ; un second F6 rend l'affichage d'origine. En mode texte (<code>NC /TEXT</code> par la console série), F6 sur DEMO.PAS produit les attributs attendus : blanc vif pour les mots réservés, vert pour <code>{$R-,S-}</code>, jaune pour les chaînes, magenta pour les nombres, gris pour les commentaires.

## North Commander : répertoire parent par Ctrl+PgUp ou Retour arrière (demande 329)

<b>Demande 329.</b> Dans un panneau de fichiers, <b>Ctrl+PgUp</b> (Ctrl+Pg. préc.) remonte au répertoire parent, comme <code>CD ..</code>, et le curseur se place sur le répertoire d'où l'on vient ; Ctrl+PgDn entre dans le répertoire sous le curseur. North Commander le faisait déjà ; essai dans QEMU, avec la touche grise et avec celle du pavé numérique : de C:\PASCAL, Ctrl+PgUp mène à C:\ avec PASCAL sous le curseur.

Sous <b>VirtualBox</b>, la touche <b>Ctrl de droite</b> est par défaut la <b>touche hôte</b> : VirtualBox la garde pour lui et ne l'envoie pas à OS2-Zero, si bien que Ctrl droit + PgUp n'arrive que comme PgUp (page précédente). Il faut utiliser le <b>Ctrl de gauche</b>, ou changer la touche hôte dans VirtualBox (Fichier → Paramètres → Entrée → Machine virtuelle → Combinaison hôte).

<b>Nouveau (demande 329)</b> :
<ul>
	<li><b>Retour arrière</b>, quand la ligne de commande est vide (et hors de la recherche rapide), remonte aussi au répertoire parent, sans Ctrl. Avec du texte dans la ligne de commande, Retour arrière efface comme avant.</li>
	<li>Pour Ctrl+PgUp et Ctrl+PgDn, si le message de la touche arrive sans l'indicateur Ctrl, North Commander lit l'état réel des touches dans le noyau (<code>KrnKbdCtl</code>) : la touche Ctrl tenue suffit.</li>
	<li>L'aide (F1) le dit : « Retour arrière (ligne de commande vide) : répertoire parent, comme Ctrl+Pg préc ».</li>
</ul>

Essai (QEMU, CD en direct, <code>NC /GUI C:\SYN C:\</code>) : curseur sur DEMO.PAS dans C:\SYN, Retour arrière : le panneau passe à C:\ avec SYN sous le curseur. Le mode texte traduit déjà Ctrl+PgUp (code de balayage 84h) et Ctrl+PgDn (76h) de la même façon.

## Grep pour OS2Zero (APPS/ZGREP.PAS)


<b>Grep pour OS2Zero</b> (objet du dossier <b>Système OS2-Zero</b>, <code>ZGREP.EXE</code>) cherche un texte ou une expression régulière dans les fichiers d'un dossier, dans le genre de grepWin, mais avec les menus (Fichier, Édition, Recherche, Affichage, Options, Aide) et l'apparence d'OS/2 Warp 3. C'est un seul fichier Pascal compilé par OS2PC ; son moteur d'expressions régulières vient de la commande GREP.PAS du dépôt LINUX-0.
<ul>
	<li><b>Rechercher dans</b> : un dossier (bouton « ... » pour le choisir) ou plusieurs, séparés par <code>|</code>.</li>
	<li><b>Recherche</b> : expression régulière ou texte, Chercher, Remplacer, Respecter la casse, « . » inclut le saut de ligne, copies de sauvegarde (.BAK), fichiers lus en UTF-8. Les expressions comprennent les classes, <code>{m,n}</code>, <code>\b \&lt; \d \w</code>, les groupes, <code>(?:)</code> et les rappels ; le remplacement accepte <code>\1</code> ou <code>$1</code>.</li>
	<li><b>Limiter la recherche</b> : taille (toute, moins de, plus de n Ko), sous-dossiers, fichiers cachés, système, binaires, dossiers exclus (expression régulière), noms par masques (<code>*.PAS|*.TXT</code>, <code>-*.BAK</code> pour exclure) ou par expression régulière.</li>
	<li>Deux boutons séparés : <b>Rechercher</b> (bouton par défaut, touche Entrée) liste les fichiers et les occurrences sans rien demander dans « Remplacer » et sans rien modifier ; <b>Remplacer</b> cherche puis remplace, après confirmation. Pendant le travail, seul <b>Arrêter</b> reste actif ; la barre d'état montre la progression. <b>Tester...</b> (Ctrl+T) essaie l'expression sur un texte pendant la frappe ; <b>Présélections</b> garde des réglages (ZGREP.INI).</li>
	<li>Résultats : vue <b>Fichiers</b> (nom, taille, nombre d'occurrences, chemin, encodage, date) ou <b>Contenu</b> (fichier, ligne, colonne, texte trouvé avec l'occurrence en rouge) ; un clic sur un en-tête trie ; double-clic ou Entrée ouvre le fichier dans Pascal Developer ; bouton 2 : Ouvrir, Ouvrir avec le Bloc-notes, Ouvrir le dossier (Explorateur), Copier le chemin, le nom ou les résultats.</li>
	<li>Encodages ANSI (CP850), UTF-8 avec ou sans BOM, UTF-16 avec BOM ; le remplacement réécrit le fichier dans son encodage ; un fichier binaire n'est jamais modifié. La recherche tourne dans un fil séparé (<code>DosCreateThread</code>) : la souris et le bureau restent libres.</li>
	<li>Ligne de commande : <code>ZGREP [dossier] [/SEARCH:texte] [/REPLACE:texte] [/REGEX] [/TEXT] [/CASE] [/MASK:masques] [/CONTENT] [/RUN] [/TEST]</code>.</li>
	<li><b>Explorateur OS2-Zero</b> : le menu contextuel (bouton 2) d'un dossier, d'un lecteur de l'arbre ou de Poste de travail, ou du fond du dossier ouvert a l'entrée <b>Rechercher avec Grep pour OS2Zero...</b>, qui ouvre ZGREP avec ce dossier dans « Rechercher dans ».</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : l'objet Grep pour OS2Zero dans le dossier Système OS2-Zero" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ZGREP_BUREAU.png" />

<img width="640" height="480" alt="OS2-Zero : Grep pour OS2Zero, résultats en vue Fichiers" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ZGREP_PRINCIPAL.png" />

<img width="640" height="480" alt="OS2-Zero : Grep pour OS2Zero, résultats en vue Contenu" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ZGREP_CONTENU.png" />

<img width="640" height="480" alt="OS2-Zero : Grep pour OS2Zero, essai d'une expression régulière" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ZGREP_REGEX.png" />

<img width="640" height="480" alt="OS2-Zero : Grep pour OS2Zero, remplacement" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ZGREP_REMPLACER.png" />

<img width="640" height="480" alt="OS2-Zero : Grep pour OS2Zero, menu des résultats" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ZGREP_MENU.png" />

<img width="640" height="480" alt="OS2-Zero : Explorateur OS2-Zero, menu contextuel d'un dossier avec Rechercher avec Grep pour OS2Zero" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ZGREP_EXPLORATEUR.png" />

<img width="640" height="480" alt="OS2-Zero : Grep pour OS2Zero ouvert depuis l'Explorateur sur le dossier choisi" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ZGREP_DEPUIS_EXPLORATEUR.png" />

<img width="640" height="480" alt="OS2-Zero : Grep pour OS2Zero en VGA 16 couleurs" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ZGREP_16COUL.png" />

Essais dans OS2-Zero (QEMU) : <code>ZGREP /TEST</code> fait 81 vérifications, toutes réussies (42 du moteur d'expressions régulières, 8 de masques, 6 d'encodages, 25 sur un arbre de fichiers créé sur D: : sous-dossiers, exclusions, binaires, UTF-8 et UTF-16, filtre de taille, lecture par morceaux, remplacement avec .BAK, réencodage, groupes). À l'écran : recherche sur C:\ avec sous-dossiers (651 fichiers) avec le pointeur libre, Arrêter, vue Contenu et tri, ouverture d'un fichier, remplacement sur des copies dans D:\ESSAI, menu de l'Explorateur sur un dossier et sur un lecteur. Limites : sur le CD en direct, les fichiers venus du CD ne peuvent pas être réécrits (ils sont comptés en erreurs) ; le remplacement se limite aux fichiers de 2 Mo au plus ; l'éditeur ouvre le fichier au début, pas à la ligne trouvée ; pas de regards avant ou arrière ni de quantificateurs non gourmands.

## Éditeur Hex (APPS/HEXEDIT.PAS)


L'<b>Éditeur Hex</b> (objet du dossier <b>Système OS2-Zero</b>, <code>HEXEDIT.EXE</code>) montre n'importe quel fichier sous sa forme brute : colonne d'offset (8 chiffres hexadécimaux), 16 octets par ligne en hexadécimal et les mêmes octets en caractères. Il a les menus <b>Fichier</b>, <b>Edition</b>, <b>Rechercher</b>, <b>Affichage</b> et <b>Aide</b> et l'apparence d'OS/2 Warp 3. <code>HEXEDIT [fichier] [/EDIT] [/TEST]</code>.
<ul>
	<li><b>Explorateur OS2-Zero</b> : le menu contextuel d'un fichier a un élément <b>Editeur Hex</b> (s'il est installé) qui ouvre ce fichier dans l'Éditeur Hex.</li>
	<li><b>Vue</b> : curseur surligné dans les deux colonnes (Tab passe de l'une à l'autre), caractères en ASCII 7 bits ou en page de code 850, 16 ou 8 octets par ligne ; ligne d'état avec l'offset (hexadécimal et décimal), l'octet en hexadécimal, décimal, binaire et caractère, la taille, le pourcentage et les cases Lecture seule / Edition, Refrappe / Insertion, Modifié.</li>
	<li><b>Barre de défilement</b> : sa position et la taille de son curseur montrent où est la vue dans le fichier (mise à l'échelle pour les gros fichiers) ; flèches, pages, Ctrl+Origine/Fin, clic et glisser.</li>
	<li><b>Mode édition</b> (Ctrl+E ; lecture seule par défaut) : chiffres hexadécimaux ou caractères tapés, refrappe ou insertion (Inser), Suppr et Retour arrière, annulation sur plusieurs niveaux (Ctrl+Z), octets modifiés en rouge ; Enregistrer, Enregistrer sous, confirmation à la fermeture.</li>
	<li><b>Recherche</b> : texte (avec ou sans respect de la casse) ou suite hexadécimale (<code>4D 5A 90</code>), vers le bas ou vers le haut, F3 / Maj+F3 ; Remplacer (un à un ou tout, annulé d'un seul Ctrl+Z) ; <b>Aller à l'offset</b> (hexadécimal, <code>#</code> décimal, <code>+n</code> / <code>-n</code>). Un long travail rend la main à PM et s'arrête par Échap.</li>
	<li><b>Blocs</b> (Maj+flèches ou glisser) : copier en hexadécimal ou en texte (presse-papiers de PM), couper, coller, remplir avec un motif, enregistrer le bloc ; <b>Comparer</b> avec un autre fichier ; <b>interprétation des données</b> à l'offset (octet, mot, double mot, signés ou non, petit- ou gros-boutiste) ; propriétés du fichier.</li>
	<li>Fichiers jusqu'à 16 Mo en mémoire ; au-delà, lecture seule par blocs (cache de 64 Ko). Presse-papiers texte de 32 Ko au plus ; annulation de 400 niveaux ou 2 Mo.</li>
	<li><code>HEXEDIT /TEST</code> : 75 vérifications sur COM1 (conversions, analyse d'une suite hexadécimale, recherches, insertion, suppression, refrappe, annulation, enregistrement puis relecture, mode par blocs) : 75 réussies dans QEMU.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : l'Éditeur Hex, vue principale" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/HEXEDIT_PRINCIPALE.png" />

<img width="640" height="480" alt="OS2-Zero : l'Éditeur Hex, menu Fichier" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/HEXEDIT_MENU.png" />

<img width="640" height="480" alt="OS2-Zero : l'Éditeur Hex, recherche d'une suite hexadécimale" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/HEXEDIT_RECHERCHE.png" />

<img width="640" height="480" alt="OS2-Zero : l'Éditeur Hex, motif trouvé" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/HEXEDIT_TROUVE.png" />

<img width="640" height="480" alt="OS2-Zero : l'Éditeur Hex en mode édition, octets modifiés en rouge" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/HEXEDIT_EDITION.png" />

<img width="640" height="480" alt="OS2-Zero : le menu contextuel d'un fichier dans l'Explorateur, élément Editeur Hex" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/HEXEDIT_EXPLORER.png" />

Essais faits dans OS2-Zero (QEMU) : PMSHELL.EXE (500 736 octets) parcouru par la barre de défilement et par Aller à ; « Workplace », « PE » et <code>4C 01 03</code> trouvés ; CONFIG.SYS modifié, enregistré sous un autre nom puis rouvert ; remplacement de toutes les suites <code>DE AD</code> d'un fichier de 665 600 octets (nombre vérifié sous Linux) puis annulation ; comparaison avec un autre fichier ; ouverture depuis le menu contextuel de l'Explorateur. Non vérifié : la molette de la souris (le moniteur de QEMU n'a rien fait défiler).

## Archive compressé (APPS/ARCHIVE.PAS)

L'<b>Archive compressé</b> (objet du dossier <b>Système OS2-Zero</b>, <code>ARCHIVE.EXE</code>) est un gestionnaire d'archives dans le genre de WinZip ou de 7-Zip, avec les menus et l'apparence d'OS/2 Warp 3 : on parcourt les disques, on ouvre une archive comme un dossier, on y ajoute des fichiers, on les extrait, on teste l'archive, on la modifie. Il lit et écrit les formats de l'époque du DOS et d'OS/2 (ZIP, ARJ, LZH, ARC, ZOO) et ceux d'Unix (GZIP, TAR, TAR.GZ, BZIP2, COMPRESS, XZ). Tout est dans un seul source Pascal, sans bibliothèque : le moteur de compression, la ligne de commande et l'interface de Presentation Manager.

<table>
<tr><th>Format</th><th>Extensions</th><th>Lecture (décompression)</th><th>Écriture (compression)</th></tr>
<tr><td>ZIP</td><td>.ZIP</td><td>stocké, Shrink, Reduce 1-4, Implode, Deflate, Deflate64, BZip2, LZMA ; chiffrement ZIP traditionnel ; ZIP64 ; ZIP auto-extractibles</td><td>stocké, Deflate (niveaux 1, 6 et 9), chiffrement ZIP par mot de passe</td></tr>
<tr><td>ARJ</td><td>.ARJ</td><td>méthodes 0 à 4</td><td>0, 1 et 4</td></tr>
<tr><td>LZH / LHA</td><td>.LZH, .LHA</td><td>lh0, lh1, lh4 à lh7, lzs, lz4, lz5 ; en-têtes de niveau 0, 1 et 2</td><td>lh0, lh5, lh7 (en-tête de niveau 2)</td></tr>
<tr><td>ARC</td><td>.ARC</td><td>méthodes 1 à 9 (stocké, RLE, squeeze, crunch, squash)</td><td>stocké, RLE, crunch (la plus petite)</td></tr>
<tr><td>ZOO</td><td>.ZOO</td><td>méthodes 0, 1 (LZW) et 2 (LZH)</td><td>0, 1 et 2</td></tr>
<tr><td>GZIP</td><td>.GZ</td><td>oui (plusieurs membres)</td><td>oui</td></tr>
<tr><td>TAR</td><td>.TAR</td><td>ustar, v7, noms longs GNU et pax</td><td>ustar (noms en UTF-8)</td></tr>
<tr><td>TAR.GZ, TAR.BZ2</td><td>.TGZ, .TBZ</td><td>oui</td><td>oui</td></tr>
<tr><td>BZIP2</td><td>.BZ2</td><td>oui</td><td>oui (blocs de 100 à 900 Ko)</td></tr>
<tr><td>COMPRESS</td><td>.Z</td><td>LZW 9 à 16 bits</td><td>oui</td></tr>
<tr><td>XZ / LZMA</td><td>.XZ, .LZM</td><td>XZ (LZMA2, CRC-32 ou CRC-64) et .LZMA</td><td>XZ</td></tr>
<tr><td>PAK</td><td>.PAK</td><td>format d'OS2-Zero (MKPAK)</td><td>oui</td></tr>
<tr><td>CPIO</td><td>.CPI</td><td>newc, crc, odc</td><td>non</td></tr>
</table>

<ul>
	<li><b>Fenêtre</b> : menus <b>Fichier</b>, <b>Édition</b>, <b>Affichage</b>, <b>Commandes</b>, <b>Options</b> et <b>Aide</b> (mnémoniques et raccourcis) ; barre d'outils <b>Ajouter</b>, <b>Extraire</b>, <b>Tester</b>, <b>Copier</b>, <b>Déplacer</b>, <b>Supprimer</b>, <b>Informations</b> (boutons grisés quand l'action est impossible) ; barre d'adresse avec le bouton du dossier parent (on peut y taper <code>C:\DOCS\SOURCES.ZIP\SRC</code>) ; barre d'état (sélection, taille, total, date).</li>
	<li><b>Liste</b> : vue des lecteurs, d'un dossier ou d'une archive (colonnes Nom, Taille, Compressé, Taux, Modifié le, Méthode, CRC) ; un clic sur un en-tête trie (second clic : ordre inverse) ; sélection multiple (clic, Maj+clic, Ctrl+clic, Espace, Inser, Ctrl+A, <code>+</code>, <code>*</code>) ; double-clic ou Entrée : entrer dans un dossier, ouvrir une archive comme un dossier, ou ouvrir un fichier de l'archive avec son programme (extrait dans <code>C:\TEMP\ARCVIEW</code>) ; bouton 2 : menu contextuel.</li>
	<li><b>Ajouter</b> : nom de l'archive, format (liste des 13 formats qu'il sait écrire), niveau (Sans compression, Rapide, Normal, Maximal) et mot de passe pour le ZIP ; une archive existante reçoit les nouveaux fichiers. <b>Extraire</b> : dossier de destination (proposé au nom de l'archive), chemins complets ou aucun chemin, remplacer ou non les fichiers existants (sinon question Oui / Non / Annuler). <b>Tester</b> : relit tout et vérifie les CRC. <b>Copier vers</b>, <b>Déplacer vers</b>, <b>Supprimer</b>, <b>Informations</b> (format, nombre de fichiers, tailles, taux, commentaire), <b>Propriétés</b>.</li>
	<li><b>Sans figer la souris</b> : l'ouverture d'une grosse archive, la compression, l'extraction, l'essai et la suppression tournent dans un fil de travail ; une boîte <b>Progression</b> (élément en cours, barre, fichiers <i>n</i> / <i>total</i>, bouton <b>Annuler</b>) suit le travail. Une archive modifiée est écrite dans un fichier temporaire qui remplace l'original à la fin : une erreur ou une annulation ne l'abîme jamais.</li>
	<li><b>Options</b> gardées dans <code>C:\ARCHIVE.INI</code> : format et niveau par défaut, demander avant de remplacer, tri, barres affichées.</li>
	<li><b>Bureau</b> : un double-clic sur une archive (ZIP, ARJ, LZH, LHA, ARC, ZOO, GZ, TGZ, TAR, BZ2, TBZ, Z, XZ, LZM, PAK, CPI) dans un dossier du Workplace Shell l'ouvre dans l'Archive compressé.</li>
	<li><b>Explorateur OS2-Zero</b> : le menu contextuel d'une archive a les éléments <b>Visualiser l'archive</b>, <b>Décompresser ici</b> (dans le dossier de l'archive, sans boîte), <b>Décompresser...</b> (boîte Extraire), <b>Tester l'archive</b> ; celui de tout fichier ou dossier a <b>Ajouter à l'archive...</b> (boîte Ajouter, archive proposée au nom du premier élément). Ces commandes ouvrent seulement les boîtes, la progression et le message de fin ; l'Explorateur actualise la vue tout seul quand le dossier change (archive créée, fichiers extraits).</li>
	<li><b>Noms de fichiers</b> : OS2-Zero est en page de code 850 ; les noms UTF-8 (ZIP faits sous Unix, TAR, CPIO) sont convertis à la lecture.</li>
</ul>

Syntaxe :

<pre>
ARCHIVE [archive | dossier]                  fenêtre (archive ouverte comme un dossier)
ARCHIVE /ADD élément... | /ADD @liste        boîte Ajouter à l'archive
ARCHIVE /EXTRACT archive                     boîte Extraire
ARCHIVE /HERE archive                        extraire dans le dossier de l'archive
ARCHIVE /CHECK archive                       tester l'archive
ARCHIVE /L archive                           catalogue (sur COM1 et dans C:\ARCHIVE.LOG)
ARCHIVE /X archive [dest] [/E] [/O]          extraction (/E : sans les chemins, /O : remplacer)
ARCHIVE /T archive                           essai (CRC)
ARCHIVE /A archive [/F:fmt] [/N:0..3] [/P:mdp] fichiers...   ajout
ARCHIVE /D archive noms...                   suppression
ARCHIVE /TEST                                essai automatique de tous les formats
</pre>

<img width="640" height="480" alt="OS2-Zero : l'Archive compressé, un dossier d'une archive ZIP" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ARCHIVE.png" />

<img width="640" height="480" alt="OS2-Zero : l'Archive compressé, une archive LZH (méthode lh5)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ARCHIVE_LZH.png" />

<img width="640" height="480" alt="OS2-Zero : l'Archive compressé, menu Commandes" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ARCHIVE_MENU.png" />

<img width="640" height="480" alt="OS2-Zero : l'Archive compressé, boîte Extraire" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ARCHIVE_EXTRAIRE.png" />

<img width="640" height="480" alt="OS2-Zero : l'Archive compressé, progression d'une extraction" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ARCHIVE_PROGRESSION.png" />

<img width="640" height="480" alt="OS2-Zero : l'objet Archive compressé dans le dossier Système OS2-Zero" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ARCHIVE_DOSSIER.png" />

<img width="640" height="480" alt="OS2-Zero : le menu contextuel d'une archive dans l'Explorateur OS2-Zero" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ARCHIVE_EXPLORATEUR.png" />

<img width="640" height="480" alt="OS2-Zero : Tester l'archive depuis l'Explorateur OS2-Zero" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ARCHIVE_TEST.png" />

<img width="640" height="480" alt="OS2-Zero : Ajouter à l'archive depuis l'Explorateur OS2-Zero, choix du format" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ARCHIVE_AJOUTER.png" />

Origine du code : la lecture des ZIP (Shrink, Reduce, Implode) vient d'UNZIP.PAS d'OS2-Zero, la compression Deflate de la zlib portée en Pascal de TOOLS/MKZEXE.PAS, les méthodes ARJ d'ARJ.PAS, lh1 de LHICE.PAS ; GZIP, TAR, BZIP2, XZ et CPIO suivent GZIP.PAS, TAR.PAS, BZIP2.PAS, XZ.PAS et CPIO.PAS du dépôt LINUX-0 de l'auteur ; ZOO, ARC, COMPRESS et lh4 à lh7 sont écrits d'après les descriptions publiques des formats. Le moteur et la ligne de commande se compilent aussi avec Free Pascal (<code>fpc -Mtp -O1 APPS/ARCHIVE.PAS</code>) pour les essais sous Linux.

Essais : <code>ARCHIVE /TEST</code> (137 étapes : création, ouverture, essai des CRC, extraction et comparaison, ajout à une archive existante et suppression dans chaque format, puis les niveaux, les méthodes et les mots de passe bons ou mauvais) réussit dans OS2-Zero (QEMU) en 19 s ; 98 essais d'interopérabilité sous Linux avec zip, 7z, arj, jlha, arc, zoo, gzip, tar, bzip2, compress et xz (archives faites par ces outils lues par ARCHIVE, et l'inverse) ; 25 archives faites sous Linux testées sans erreur dans OS2-Zero ; environ 1 300 archives abîmées au hasard ouvertes sans plantage. Dans QEMU : ouverture et parcours de ZIP, LZH et TGZ, extraction avec progression, Décompresser ici, Tester l'archive et Ajouter à l'archive (en ARJ) depuis l'Explorateur, lancement depuis le dossier Système OS2-Zero. Non vérifié : Ctrl+clic (le moniteur de QEMU n'envoie pas une touche tenue pendant un clic).

<b>Nouveau (PAK compressés).</b> L'Archive compressé lit maintenant les archives PAK <b>compressées</b> de <code>MKPAK /Z</code> (version 2 du format, entrées <code>'Z'</code> : flux zlib), comme <b>CARTOGRA.PAK</b>, les cartes de Cartographium du CD-ROM d'installation (voir [Construction](Construction#archives-compressées--mkpak-z-et-cartograpak-nouveau)). Ces entrées sont décompressées comme une entrée Deflate d'un ZIP (colonne Méthode : « Deflate ») et leur taille d'origine est vérifiée ; une archive modifiée (ajout, suppression) qui garde des entrées compressées reste en version 2, une archive PAK ordinaire reste en version 1. Essais : <code>ARCHIVE /T D:\CARTOGRA.PAK</code> dans QEMU, « 255 fichier(s) essayé(s), 0 erreur(s) » ; sous Linux (Free Pascal), <code>/X</code> extrait les 255 fichiers identiques aux originaux, <code>/D</code> retire une entrée et l'archive reste lisible.

<img width="640" height="480" alt="OS2-Zero : l'Archive compressé ouvre CARTOGRA.PAK (entrées Deflate)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ARCHIVE_CARTOPAK.png" />

## Cléorium (CLEORIUM.PAS) : gestionnaire de mots de passe

<b>Cléorium</b> (objet « Cléorium » du dossier <b>Système OS2-Zero</b>, <code>CLEORIUM.EXE</code>) est un gestionnaire de mots de passe dans le genre de KeePass, avec les menus et l'apparence d'OS/2 Warp 3. Il <b>lit et écrit les bases de KeePass</b> : tout le code (cryptographie, XML, interface) est dans le seul fichier <code>CLEORIUM.PAS</code>, compilé par OS2PC.

<img width="640" height="480" alt="OS2-Zero : objets Cléorium et Émulateur NES dans le dossier Système OS2-Zero" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SYSTEME_CLEORIUM_NES.png" />

<ul>
	<li><b>Formats</b> : KDBX 4.x (lecture et écriture, format par défaut), KDBX 3.1 (lecture et écriture), KeePass 1.x <code>.kdb</code> (lecture, AES ou Twofish ; enregistrée ensuite en KDBX 4, avec un message).</li>
	<li><b>Cryptographie écrite en Pascal</b> : AES-256-CBC, ChaCha20, Twofish-256-CBC ; dérivation de la clé AES-KDF, Argon2d et Argon2id ; SHA-256, SHA-512, HMAC-SHA-256, BLAKE2b ; blocs HMAC (KDBX 4) ou hachés (KDBX 3.1) ; valeurs protégées par ChaCha20 ou Salsa20 ; compression gzip. Argon2 se calcule dans un fil séparé avec une boîte de progression (le bureau reste vivant) ; une base qui demande trop de mémoire est refusée proprement.</li>
	<li><b>Clé composée</b> : mot de passe et/ou fichier clé (XML 1.0 et 2.0, 32 octets, 64 chiffres hexadécimaux, ou tout fichier) ; <code>CLEORIUM /KEYFILE</code> crée un fichier clé <code>.keyx</code>.</li>
	<li><b>Contenu</b> : groupes (arbre), entrées (titre, utilisateur, mot de passe, URL, notes, champs personnalisés, pièces jointes, étiquettes, expiration, icône parmi les 69 icônes standard redessinées), historique des versions, corbeille ; les éléments XML inconnus sont gardés, un aller-retour ne perd rien.</li>
	<li><b>Fenêtre</b> : menus Fichier, Groupe, Entrée, Rechercher, Affichage, Outils, Aide ; barre d'outils et recherche (Ctrl+F) ; arbre des groupes, liste triable (mots de passe masqués), volet des détails, barre d'état. Le carnet d'une entrée a quatre onglets (Entrée, Avancé, Propriétés, Historique).</li>
	<li><b>Outils</b> : générateur de mots de passe et de phrases de passe (256 mots français) avec la qualité en bits ; copie dans le presse-papiers effacée après 12 secondes ; verrouillage manuel ou après inactivité ; glisser une entrée sur un groupe ; import et export CSV (l'export avertit que les mots de passe sont en clair) ; Paramètres de la base (chiffrement, dérivation, mémoire, itérations) ; options dans <code>CLEORIUM.INI</code>.</li>
	<li><b>Ligne de commande</b> : <code>CLEORIUM [base]</code>, <code>/TEST</code> (essais des algorithmes), <code>/DUMP</code>, <code>/NEW</code>, <code>/CONVERT</code>, <code>/KEYFILE</code>, <code>/BENCH</code> (banc d'essai, voir plus bas) (voir <code>CLEORIUM /?</code>).</li>
	<li><b>Exemple</b> : <code>C:\CLEORIUM\EXEMPLE.KDB</code> (KDBX 4, AES-256, Argon2d), mot de passe <code>demo</code>, données entièrement fictives (domaines <code>exemple.test</code>, adresse de documentation 192.0.2.1).</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : Cléorium, base d exemple ouverte (groupes, entrées, détails)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CLEORIUM.png" />
<img width="640" height="480" alt="OS2-Zero : Cléorium, boîte de la clé maître" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CLEORIUM_CLE.png" />
<img width="640" height="480" alt="OS2-Zero : Cléorium, carnet d une entrée" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CLEORIUM_ENTREE.png" />
<img width="640" height="480" alt="OS2-Zero : Cléorium, générateur de mots de passe" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CLEORIUM_GENERATEUR.png" />
<img width="640" height="480" alt="OS2-Zero : Cléorium, base verrouillée" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CLEORIUM_VERROU.png" />
<img width="640" height="480" alt="OS2-Zero : Cléorium, À propos" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CLEORIUM_APROPOS.png" />

<b>Limites</b> : pas d'écriture au format <code>.kdb</code> 1.x ; les champs de saisie de PM s'arrêtent à 255 caractères (des notes plus longues sont gardées intactes mais en lecture seule dans le carnet) ; une base verrouillée reste déchiffrée en mémoire (seuls l'affichage et l'accès sont bloqués) ; la saisie automatique (AutoType) et les icônes personnalisées sont gardées dans la base mais pas utilisées.

<b>Essais</b> : <code>CLEORIUM /TEST</code> dans QEMU : 18 réussis sur 18 (vecteurs officiels SHA-256, SHA-512, HMAC, AES, Twofish, ChaCha20, Salsa20, Argon2d/i/id, inflate/deflate, Base64 ; base d'exemple ouverte, enregistrée et relue en KDBX 4 et 3.1). Sous Linux (même source compilé par Free Pascal), les bases d'essai de pykeepass et de KeePassXC s'ouvrent ; après <code>/CONVERT</code>, pykeepass retrouve un contenu identique, et keepassxc-cli lit les bases écrites par Cléorium. Dans QEMU, la base d'exemple s'ouvre par l'objet du bureau avec le mot de passe <code>demo</code>.

<b>Optimisé (demande 352) : registres d'OS2PC.</b> <code>CLEORIUM.PAS</code> est compilé avec <code>{$OPTIMIZATION REGVAR,PEEPHOLE}</code> (voir [Construction](Construction#os2pc--optimiseur-optimization-regvar-et-directive-register-nouveau) ; entre <code>{$IFDEF OS2PC}</code>, car le source se compile aussi avec Free Pascal), sauf le banc d'essai : 86 routines gardent leurs variables les plus employées dans des registres (aucune avant). 28 petites routines reçoivent <code>Register</code> (entrée <code>NOM_R</code> vérifiée dans le listage <code>-asm</code>) : <code>Sr</code>, <code>Rol</code>, <code>Ror</code>, <code>ULess</code>, <code>MinI</code>, <code>MaxI</code>, <code>G16</code>, <code>G32</code>, <code>S32</code>, <code>BufAddB</code>, <code>BufAdd32</code>, <code>GMul</code>, <code>SubW</code>, <code>TfG</code>, <code>TfMdsCol</code>, <code>ArgBlk</code>, <code>IxBits</code>, <code>IxDecode</code>, <code>DfPut</code>, <code>DfLit</code>, <code>B64Val</code>... Améliorations, sans rien changer aux résultats :

<ul>
	<li>SHA-256, AES, Twofish, ChaCha20, Salsa20 et CRC-32 font leurs rotations et décalages en ligne, sans appel de routine ; SHA-256 lit ses mots gros-boutistes directement ;</li>
	<li>ChaCha20 et Salsa20 gardent leurs 16 mots d'état dans des variables locales, et <code>StreamXor</code> combine un bloc entier de 64 octets par mots de 32 bits ;</li>
	<li>Argon2 (la dérivation de clé par défaut de KeePass) : la fonction G et le mélange BlaMka sont faits en ligne dans <code>ArgFill</code>, qui passe les 128 appels de G d'un bloc dans une seule boucle (positions des mots dans la table <code>ArgIx</code>, faite une fois) ; la copie du bloc de travail se fait par une boucle, car la copie d'un enregistrement prend ESI et EDI et privait la routine de registres ;</li>
	<li>inflate ne remplit plus son tampon de bits à chaque lecture, CRC-32 décale en ligne ; Base64 écrit directement dans la place réservée.</li>
</ul>

<b>Nouveau : <code>CLEORIUM /BENCH [/CON]</code></b>, un banc d'essai sur COM1 (ou la console) : temps en millisecondes et empreinte (8 premiers octets du SHA-256 du résultat) de SHA-256 (4 Mo), SHA-512 (1 Mo), HMAC, AES-256 et Twofish en CBC (1 Mo, chiffrement et déchiffrement), ChaCha20 et Salsa20 (4 Mo), AES-KDF (60 000 tours), Argon2d (16 Mo, 2 passes, 2 voies), Argon2id (8 Mo, 3 passes), deflate et inflate (1 Mo), Base64, et une base de 400 entrées fictives écrite en XML, enregistrée en KDBX 4 puis relue (<code>D:\CLBENCH.KDB</code>) ; aucun vrai mot de passe ni clé. Dans QEMU (<code>-icount shift=1</code>) : total de <b>141 760 à 41 490 ms</b> (3,4 fois plus vite) ; SHA-256 de 9 850 à 2 420 ms, HMAC de 2 470 à 600, AES de 2 030 à 730, Twofish de 2 090 à 780, ChaCha20 de 7 190 à 1 310, Salsa20 de 6 320 à 1 400, AES-KDF de 3 520 à 1 170, <b>Argon2d de 36 520 à 9 690 ms</b>, Argon2id de 27 510 à 7 300, SHA-512 de 5 710 à 4 080, deflate de 960 à 530, Base64 de 420 à 90, enregistrement et relecture de la base de 1 000 et 980 à 490 et 510 ms. L'ouverture de la base d'exemple (Argon2d 8 Mo) passe de 9,2 à 2,5 s dans <code>CLEORIUM /TEST</code> ; une base à l'Argon2d par défaut de KeePass (64 Mo, 2 passes) s'ouvrirait en 39 s au lieu de 146 s environ. Toutes les empreintes sont identiques avant et après, <code>CLEORIUM /TEST</code> donne toujours 18 réussis sur 18, et la version compilée par Free Pascal donne les mêmes empreintes avec le source d'avant et celui d'après. <code>CLEORIUM.EXE</code> passe de 751 104 à 708 608 octets.

## Émulateur NES (NES.PAS)

<b>Émulateur NES</b> (objet du dossier <b>Système OS2-Zero</b>, <code>NES.EXE</code>) émule la console NES. C'est le portage pour Presentation Manager de l'émulateur <code>NES.PAS</code> du dépôt DEV-COOLS, en un seul fichier, avec les menus et l'apparence d'OS/2 Warp 3, la <b>manette de jeu</b> et le <b>son</b>.

<ul>
	<li><b>Émulation</b> : processeur 6502 complet (instructions non officielles comprises) ; PPU ligne par ligne (NMI, sprite 0, dépassement de sprites, défilement, palette de 64 couleurs et accentuation) ; APU (deux carrés, triangle, bruit, DMC, compteur de trames et IRQ) ; mappers 0, 1, 2, 3, 4 (MMC3 avec IRQ), 7, 11, 34, 66 et 71 ; formats iNES et NES 2.0 ; la mémoire sauvegardée par pile de la cartouche va dans un <code>.SAV</code> à côté de la ROM.</li>
	<li><b>Sauvegardes rapides</b> : F5 (sauver) et F7 (charger), dix emplacements (<code>.SS0</code> à <code>.SS9</code>, contrôlés par CRC).</li>
	<li><b>Fenêtre</b> : menus Fichier (Ouvrir une ROM, ROM récentes), Émulation (Pause, Réinitialiser, Mise sous tension, Vitesse, sauvegardes), Affichage (taille, plein écran par Alt+Entrée), Options (Manettes et clavier, Son, Répertoire des ROM), Aide ; ligne d'état (marche, ROM et mapper, son). L'image passe par <code>GpiDrawBits</code> en 24 bits, 8 bits ou tramée pour 16 couleurs.</li>
	<li><b>Manettes</b> : clavier redéfinissable pour les joueurs 1 et 2, et manettes de jeu USB (pilote GAMEPAD.DLL d'OS2-Zero).</li>
	<li><b>Son</b> : les canaux de l'APU (chacun peut être coupé) et le volume, joués par la carte son d'OS2-Zero.</li>
	<li><b>Démonstration</b> : <code>C:\NES\OS2DEMO.NES</code>, une ROM originale écrite pour OS2-Zero (logo, défilement scindé, vaisseau piloté à la manette, tir sonore, musique) ; aucune ROM commerciale n'est fournie.</li>
	<li><b>Ligne de commande</b> : <code>NES [rom.nes]</code>, <code>NES /?</code>, <code>NES /TEST rom [journal]</code> (essai sans fenêtre, sur COM1), <code>NES /BENCH [rom ou masque] [images] [agrandissements]</code> (mesure sur COM1, voir plus bas).</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : Émulateur NES, ROM de démonstration OS2DEMO.NES" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NES_DEMO.png" />
<img width="640" height="480" alt="OS2-Zero : Émulateur NES, menu Émulation" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NES_MENU.png" />
<img width="640" height="480" alt="OS2-Zero : Émulateur NES, menu Options" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NES_MENU_OPTIONS.png" />
<img width="640" height="480" alt="OS2-Zero : Émulateur NES, Manettes et clavier" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NES_MANETTES.png" />
<img width="640" height="480" alt="OS2-Zero : Émulateur NES, réglages du son" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NES_SON.png" />
<img width="640" height="480" alt="OS2-Zero : Émulateur NES, ouvrir une ROM" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NES_OUVRIR.png" />
<img width="640" height="480" alt="OS2-Zero : Émulateur NES, À propos" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NES_APROPOS.png" />

<b>Essais</b> : dans QEMU, <code>NES /TEST</code> donne 0 différence sur les 8 991 lignes du journal de référence nestest, « All 16 tests passed » pour les instructions officielles et « Passed » pour un essai du MMC3 ; sans affichage, environ 101 images par seconde ; dans la fenêtre, 59 images par seconde. Clavier, manette (essayée avec une tablette USB de QEMU) et son (Sound Blaster 16, enregistré par QEMU) vérifiés. Restent imparfaits : trois essais de précision (minutage des lignes du MMC3, cadences du DMC, instant exact du vblank) et de petits trous dans le son quand l'émulation tombe sous 60 images par seconde.

<b>Nouveau (demande 374)</b> : NES.PAS est compilé avec les optimisations de registres d'OS2PC (<code>{$OPTIMIZATION REGVAR,PEEPHOLE}</code>, 54 petites routines <code>Register</code>) et ses parties les plus chargées sont refaites sans changer l'émulation : fond dessiné quatre points à la fois par tables et directement dans l'image, listes des sprites de chaque ligne refaites seulement quand l'OAM change, boucle du 6502 plus directe, agrandissement et tramage en 16 couleurs par tables, rangées répétées par mots de 4 octets. Nouveau mode <code>NES /BENCH [rom.nes ou masque] [images] [agrandissements]</code> (sur COM1, sans fenêtre ; par défaut <code>C:\NES\*.NES</code>, 1 200 images, 200 agrandissements) : pour chaque ROM, le temps de N images avec la manette simulée de <code>/TEST</code>, puis la même suite avec le CRC de toutes les images, de tout le son et de la RAM, et le temps et le CRC de l'agrandissement de la dernière image en 24 bits ×1,5, en 16 couleurs ×1,5 et en 24 bits ×2 avec les lignes de balayage. Mesures dans QEMU (<code>-icount shift=1</code>, temps de l'invité, deux tours, <code>NES /BENCH C:\NESB\*.NES 600 50</code>) :

<table>
	<tr><th>ROM (mapper), 600 images</th><th>Avant</th><th>Directive seule</th><th>Après</th></tr>
	<tr><td>OS2DEMO.NES (0)</td><td>18 820 ms (31 im/s)</td><td>11 500 ms (52 im/s)</td><td>4 270 ms (140 im/s)</td></tr>
	<tr><td>Years behind (1)</td><td>18 130 ms (33 im/s)</td><td>11 140 ms (53 im/s)</td><td>4 470 ms (134 im/s)</td></tr>
	<tr><td>Quantum Disco Brothers (3)</td><td>18 230 ms (32 im/s)</td><td>11 270 ms (53 im/s)</td><td>4 470 ms (134 im/s)</td></tr>
	<tr><td>High Hopes (4)</td><td>20 750 ms (28 im/s)</td><td>12 340 ms (48 im/s)</td><td>4 140 ms (144 im/s)</td></tr>
	<tr><td>Blade Buster (4)</td><td>18 030 ms (33 im/s)</td><td>11 080 ms (54 im/s)</td><td>4 070 ms (147 im/s)</td></tr>
	<tr><td><b>Émulation, total</b></td><td>93 960 ms</td><td>57 330 ms</td><td><b>21 420 ms</b></td></tr>
	<tr><td>Agrandissement 24 bits ×1,5 (50 fois)</td><td>560 ms</td><td>430 ms</td><td>330 ms</td></tr>
	<tr><td>Agrandissement 16 couleurs ×1,5 (50 fois)</td><td>1 460 ms</td><td>1 080 ms</td><td>520 ms</td></tr>
	<tr><td>Agrandissement 24 bits ×2, lignes (50 fois)</td><td>1 450 ms</td><td>1 100 ms</td><td>860 ms</td></tr>
	<tr><td><b>Agrandissement, total</b></td><td>17 340 ms</td><td>13 020 ms</td><td><b>8 560 ms</b></td></tr>
</table>

Les quatre démos (mappers 1, 3 et 4) viennent du recueil libre nes-test-roms et ne sont pas livrées. Dans la fenêtre (×1,5, 24 bits, vitesse maximale, images par seconde affichées), la démonstration passe de 13 à 62 ou 63 images par seconde (captures ci-dessous, avant puis après). Émulation identique : les CRC des images, du son, de la RAM et des agrandissements sont les mêmes avant et après sur les 5 ROM du banc et sur 282 ROM d'essai ; <code>NES /TEST</code> donne toujours 0 différence sur nestest, « All 16 tests passed » et « Passed » pour le MMC3, et la même image, le même son et un rechargement identique pour OS2DEMO.NES (600 images en 4 280 ms au lieu de 18 840). NES.EXE passe de 185 344 à 165 888 octets, banc compris.

<img width="640" height="480" alt="OS2-Zero : Émulateur NES avant la demande 374, vitesse maximale : 13 images par seconde" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NES_BANC_AVANT.png" />
<img width="640" height="480" alt="OS2-Zero : Émulateur NES après la demande 374, vitesse maximale : 63 images par seconde" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NES_BANC.png" />

## Émulateur PS1 (PS1.PAS)

<b>Émulateur PS1</b> (objet du dossier <b>Système OS2-Zero</b>, <code>PS1.EXE</code>) émule la console PlayStation (PS1) de Sony. Il est écrit pour OS2-Zero dans l'esprit de l'[Émulateur NES](#émulateur-nes-nespas) : un seul fichier Pascal compilé par OS2PC (environ 11 000 lignes, <code>PS1.EXE</code> de 361 Ko), avec les menus et les boîtes grises d'OS/2 Warp 3. Il ouvre les images de CD (<code>.CUE</code> avec <code>.BIN</code>, <code>.BIN</code>, <code>.ISO</code>), le lecteur de CD-ROM de la machine (commandes MMC par <code>KrnDiskCtl</code>) et les exécutables PS-X (<code>.EXE</code>).

<ul>
	<li><b>Processeur et calcul 3D</b> : MIPS R3000A (instructions MIPS I, délais de chargement et de branchement, exceptions, COP0, bloc-notes de 1 Ko, isolement du cache ; minutage à la ligne près) ; GTE, le coprocesseur de géométrie (22 commandes, saturations et drapeaux, division par la table UNR, calculs entiers exacts).</li>
	<li><b>GPU logiciel</b> : VRAM de 1024 × 512 ; polygones plats, ombrés (Gouraud) et texturés 4, 8 et 15 bits avec CLUT et fenêtre de texture ; rectangles, sprites, lignes et lignes brisées ; quatre modes de transparence, bit de masque, tramage ; remplissages, copies et transferts de VRAM ; affichage 15 et 24 bits, entrelacé ou non, NTSC (60 Hz) et PAL (50 Hz).</li>
	<li><b>Autres circuits</b> : DMA (7 canaux, liste chaînée, OTC), compteurs, interruptions ; CD-ROM (commandes du contrôleur, XA-ADPCM, CD audio) ; SPU (24 voix ADPCM, ADSR, bruit, réverbération, son du CD ; sortie à 44 100 Hz par MDM.DLL) ; MDEC (vidéos).</li>
	<li><b>Manettes et cartes</b> : deux manettes (numérique, ou analogique de type DualShock) au clavier redéfinissable ou par manette de jeu USB (GAMEPAD.DLL) ; deux cartes mémoire de 128 Ko (<code>C:\PS1\CARTE1.MCR</code>, <code>CARTE2.MCR</code>, boîte <b>Cartes mémoire</b> pour les insérer et les formater).</li>
	<li><b>BIOS</b> : aucun BIOS de Sony n'est fourni. Le <b>BIOS simulé</b>, écrit en Pascal, répond aux fonctions des tables A0h, B0h et C0h (chaînes, mémoire, fichiers <code>cdrom:</code> et <code>bu00:</code>, événements, manettes, Exec) et démarre les disques par <code>SYSTEM.CNF</code>. <b>Options → BIOS…</b> permet d'utiliser le BIOS de sa propre console (fichier de 512 Ko) : la console démarre alors comme la vraie.</li>
	<li><b>Menus</b> : <b>Fichier</b> (Ouvrir une image CD Ctrl+O, Ouvrir un EXE PS-X Ctrl+E, Lecteur de CD-ROM, Fichiers récents, Informations, Fermer, Quitter F3) ; <b>Émulation</b> (Réinitialiser Ctrl+R, Pause, Sauvegarde rapide F5, Chargement rapide F7, Emplacement F6 parmi dix, <code>C:\PS1\NOM.SS0</code> à <code>.SS9</code> ; Vitesse 50 %, 100 %, 200 % ou maximale ; Région automatique, NTSC ou PAL) ; <b>Options</b> (Manettes et clavier, Cartes mémoire, BIOS, Son, Son activé Ctrl+S, Affichage × 1, × 1,5, × 2, lissage) ; <b>Aide</b> (Utilisation, Touches, À propos). Alt+Entrée : plein écran ; en VGA 16 couleurs, l'image est tramée.</li>
	<li><b>Touches par défaut</b> : joueur 1, flèches, X Croix, C Rond, Z Carré, S Triangle, Q L1, W R1, 1 L2, 3 R2, Maj droite Select, Entrée Start ; joueur 2, I J K L, G H F T, R O, 6 8, U Y.</li>
	<li>L'émulation tourne dans un <b>fil à part</b> (<code>DosCreateThread</code>) : le bureau reste disponible ; la fenêtre affiche les images prêtes (double tampon) et la ligne d'état donne l'état, le disque, les images par seconde, NTSC/PAL et HLE/BIOS.</li>
	<li><b>Démonstration</b> : <code>C:\PS1\OS2DEMO.EXE</code> et <code>OS2DEMO.ISO</code> (qui démarre comme un CD par <code>SYSTEM.CNF</code>) sont un programme PS-X original, produit par l'outil hôte <code>TOOLS/MKPS1DEM.PAS</code> (Free Pascal, assembleur MIPS intégré ; aucun octet ne vient de Sony) : cube en 3D calculé par le GTE, textures, transparence, texte et musique jouée par le SPU. Flèches : vitesse et distance ; Croix (X) : musique ; Rond (C) : transparence ; Start (Entrée) : pause. Aucun jeu commercial n'est fourni.</li>
	<li><b>Ligne de commande</b> : <code>PS1 [fichier]</code>, <code>PS1 /?</code>, <code>PS1 /TEST [fichier [journal]]</code> (essai sans fenêtre, sur COM1). Compilé par Free Pascal (<code>fpc -Mtp PS1.PAS</code>), le même source donne un banc d'essai sous Linux (image PPM, VRAM, son WAV).</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : objet Émulateur PS1 dans le dossier Système OS2-Zero" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PS1_DOSSIER.png" />
<img width="640" height="480" alt="OS2-Zero : Émulateur PS1 lancé du bureau, démonstration OS2DEMO.EXE" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PS1_BUREAU.png" />
<img width="640" height="480" alt="OS2-Zero : Émulateur PS1, démonstration OS2DEMO.ISO démarrée comme un CD" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PS1_DEMO.png" />
<img width="640" height="480" alt="OS2-Zero : Émulateur PS1, menu Fichier" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PS1_MENU_FICHIER.png" />
<img width="640" height="480" alt="OS2-Zero : Émulateur PS1, menu Émulation" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PS1_MENU_EMULATION.png" />
<img width="640" height="480" alt="OS2-Zero : Émulateur PS1, menu Options" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PS1_MENU_OPTIONS.png" />
<img width="640" height="480" alt="OS2-Zero : Émulateur PS1, menu Aide" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PS1_MENU_AIDE.png" />
<img width="640" height="480" alt="OS2-Zero : Émulateur PS1, Manettes et clavier" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PS1_MANETTES.png" />
<img width="640" height="480" alt="OS2-Zero : Émulateur PS1, Cartes mémoire" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PS1_CARTES.png" />
<img width="640" height="480" alt="OS2-Zero : Émulateur PS1, choix du BIOS" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PS1_BIOS.png" />
<img width="640" height="480" alt="OS2-Zero : Émulateur PS1, réglages du son" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PS1_SON.png" />
<img width="640" height="480" alt="OS2-Zero : Émulateur PS1, Informations sur le disque" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PS1_INFO.png" />
<img width="640" height="480" alt="OS2-Zero : Émulateur PS1, À propos" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PS1_APROPOS.png" />
<img width="640" height="480" alt="OS2-Zero : Émulateur PS1 en plein écran (Alt+Entrée)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PS1_PLEIN.png" />
<img width="640" height="480" alt="OS2-Zero : Émulateur PS1 en VGA 16 couleurs (image tramée)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PS1_16COUL.png" />

<b>Essais</b> : dans QEMU, les 1 150 vecteurs d'essai du GTE (tirés de la suite libre ps1-tests, licence MIT, gardés hors du dépôt) passent tous ; l'essai gpu/triangle donne une VRAM identique au point près à l'image de référence ; 600 images de la démonstration donnent les mêmes signatures d'image et de VRAM avec OS2PC et avec Free Pascal, en EXE comme en ISO ; une sauvegarde d'état rechargée redonne exactement la même suite d'images ; la musique sort avec les bonnes hauteurs (AC97 enregistré par QEMU) ; le lecteur de CD-ROM est lu (le CD d'OS2-Zero est refusé avec « Disque sans SYSTEM.CNF ni PSX.EXE »). L'objet du dossier Système OS2-Zero lance l'émulateur, et la démonstration s'ouvre par <b>Fichier → Ouvrir un EXE PS-X</b>.

<b>Limites</b> : le processeur est imité instruction par instruction. Dans QEMU sans KVM, la démonstration tourne à environ 40 images/s sans affichage, 25 à 29 dans la fenêtre, 21 en plein écran, environ 12 avec le son et 10 en VGA 16 couleurs, pour 60 sur la console ; une vraie machine ou une machine virtuelle accélérée va plus vite. Les jeux commerciaux et le BIOS d'une console n'ont pas été essayés ; MDEC, XA-ADPCM, CD audio et manette analogique n'ont pas été essayés avec du vrai contenu. Un jeu qui appelle une fonction absente du BIOS simulé s'arrête avec un message : il faut alors le BIOS de la console. Pas de multitap, de pistolet ni de souris.

## Système OS2-Zero : WIN-OS/2 (APPS/WINOS2.PAS)

<b>Nouveau.</b> Comme dans OS/2 Warp 3, le dossier <b>Système OS2-Zero</b> a deux objets <b>WIN-OS/2 plein écran</b> et <b>WIN-OS/2 en fenêtre</b> (<code>C:\WINOS2.EXE</code>). WIN-OS/2 est un Windows 3.1 écrit entièrement en Pascal, en un seul fichier : il exécute les programmes écrits pour <b>Windows 3.0 et 3.1</b> (exécutables 16 bits au format NE, système cible 2, et leurs DLL NE) dans des <b>sessions isolées</b>. Aucun fichier, aucune ressource ni aucun logo de Microsoft n'est fourni : les modules du système Windows sont des fonctions Pascal 32 bits de <code>WINOS2.EXE</code>.

<ul>
	<li><b>WIN-OS/2 en fenêtre</b> : le bureau Windows s'ouvre dans une fenêtre de Presentation Manager (image 8 bits recopiée par <code>GpiDrawBits</code>) ; c'est la <b>session commune</b>, qui reçoit les programmes Windows lancés ensuite. Le menu système de la fenêtre de PM ferme la session, après une confirmation ; <b>Alt+F4</b> est rendu au programme Windows actif.</li>
	<li><b>WIN-OS/2 plein écran</b> : <code>WINOS2 /FS</code> dans sa propre session du noyau, en 640 × 480 et 16 couleurs (mode VESA 256 couleurs à mémoire linéaire quand la carte en a un, sinon VGA en plans ; voir plus bas), avec la souris et le clavier de la session. <b>Ctrl+Échap</b> revient au bureau ; la session paraît dans la <b>Liste des fenêtres</b> sous le nom « WIN-OS/2 (plein écran) » (<b>Corrigé</b> : la liste ne montrait que les sessions plein écran en mode texte), et <b>Alt+Échap</b> fait le tour des sessions.</li>
	<li><b>Sessions isolées</b> : une session WIN-OS/2 est un processus <code>WINOS2.EXE</code>. Ses programmes partagent sa mémoire, comme sous Windows 3.1 (une tâche Windows est un fil, un verrou donne le multitâche coopératif de Windows 3.1), mais une autre session est un autre processus. Le code 16 bits tourne à l'anneau 3 ; une faute y fait paraître la boîte <b>Erreur d'application</b> et n'arrête que la tâche fautive : la session, les autres sessions et le bureau continuent.</li>
	<li><b>Lancement</b> : un programme Windows (un <code>.EXE</code> au format NE de Windows) lancé de CMD.EXE, de l'Explorateur ou du bureau est confié par le noyau à <code>WINOS2.EXE</code> (partie 13g). Ligne de commande : <code>WINOS2 [/FS] [/VGA] [/SEP] [/TEST] [PROG.EXE [arguments]]</code> ; sans <b>/SEP</b>, le programme va dans la session commune si elle existe ; <b>/SEP</b> ouvre toujours une <b>session distincte</b> (titre « WIN-OS/2 (session distincte) ») ; <b>/TEST</b> écrit un journal sur COM1.</li>
	<li><b>Fonctions de Windows</b> : modules KERNEL (≈ 157 fonctions), USER (≈ 297), GDI (≈ 169), KEYBOARD, SOUND, SYSTEM, WIN87EM, COMMDLG, SHELL, TOOLHELP, VER, LZEXPAND et MMSYSTEM (surtout des souches), appelés par module et ordinal : ressources NE, tas global et local, sélecteurs, rappels, messages, minuteries, presse-papiers, fichiers (INT 21h, DOS3Call), fichiers INI, MDI, boîtes de dialogue et contrôles BUTTON, EDIT, LISTBOX, COMBOBOX, STATIC et SCROLLBAR.</li>
	<li><b>Gestionnaire de programmes</b> (menus Fichier, Options, Fenêtre, Aide) : groupes <b>Principal</b> (Gestionnaire de fichiers, Panneau de configuration, Gestionnaire d'impression, Presse-papiers, Invite MS-DOS, Installation de Windows, Éditeur de PIF, Lisez-moi WIN-OS/2, Liste des tâches, Exécuter... ; voir plus bas), <b>Démarrage</b>, <b>Accessoires</b> (Traitement de texte, Dessin, Terminal, Bloc-notes, Enregistreur, Fiches, Agenda, Calculatrice, Horloge, Empaqueteur d'objets ; voir plus bas), <b>Jeux</b> (Sept colonnes, Terrain miné, Taquin) et <b>Applications</b> (programmes NE trouvés dans <code>C:\WINOS2</code> et <code>C:\</code>) ; les éléments ajoutés sont gardés dans <code>C:\WINOS2\PROGMAN.INI</code>. Ces programmes sont des fenêtres écrites en Pascal, à l'apparence de Windows 3.1 et en français.</li>
	<li><b>Liste des tâches</b> (double clic sur le fond du bureau Windows) : Basculer vers, Fin de tâche, Cascade, Mosaïque, Réorganiser.</li>
	<li><b>Limites</b> : pas d'aide WinHelp ; les programmes Windows ne peuvent pas encore imprimer (le Gestionnaire d'impression imprime des fichiers par le spouleur d'OS2-Zero) ; MMSYSTEM et le son sont surtout des souches ; pas d'OLE ni de DDE avancé ; 16 couleurs en plein écran ; une tâche 16 bits bloquée qui garde le verrou fige sa session (pas les autres) ; sur le CD en direct, C: n'a pas de place libre et l'enregistrement d'un fichier échoue (WIN-OS/2 le signale par une boîte de message).</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : objets WIN-OS/2 plein écran et WIN-OS/2 en fenêtre dans le dossier Système OS2-Zero" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WINOS2_OBJETS.png" />
<img width="640" height="480" alt="OS2-Zero : WIN-OS/2 en fenêtre : Gestionnaire de programmes, groupe Accessoires et Horloge" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WINOS2_FENETRE.png" />
<img width="640" height="480" alt="OS2-Zero : un programme Windows 3.x (NE) dans la session WIN-OS/2 en fenêtre" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WINOS2_DEMO.png" />
<img width="640" height="480" alt="OS2-Zero : boîte Erreur d'application de WIN-OS/2 : seule la tâche fautive est arrêtée" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WINOS2_ERREUR.png" />
<img width="640" height="480" alt="OS2-Zero : Liste des tâches de WIN-OS/2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WINOS2_TACHES.png" />
<img width="640" height="480" alt="OS2-Zero : Lisez-moi WIN-OS/2 dans le Bloc-notes" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WINOS2_LISEZMOI.png" />
<img width="640" height="480" alt="OS2-Zero : Gestionnaire de fichiers de WIN-OS/2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WINOS2_FICHIERS.png" />
<img width="640" height="480" alt="OS2-Zero : boîte Quitter Windows de WIN-OS/2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WINOS2_QUITTER.png" />
<img width="640" height="480" alt="OS2-Zero : session WIN-OS/2 distincte (WINOS2 /SEP)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WINOS2_DISTINCTE.png" />
<img width="640" height="480" alt="OS2-Zero : WIN-OS/2 plein écran : Calculatrice" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WINOS2_PLEINECRAN.png" />
<img width="640" height="480" alt="OS2-Zero : WIN-OS/2 plein écran : programme Windows 3.x" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WINOS2_PLEINECRAN_DEMO.png" />
<img width="640" height="480" alt="OS2-Zero : Liste des fenêtres du bureau avec la session WIN-OS/2 plein écran" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WINOS2_LISTE.png" />

<b>Essais</b> (QEMU, 128 Mo) : les deux objets du dossier ouvrent WIN-OS/2 en fenêtre et en plein écran, en même temps ; Ctrl+Échap, puis la Liste des fenêtres, ramène à la session plein écran. Un programme Windows d'essai, compilé pour Windows 3.1 et non livré, a été lancé en fenêtre, en plein écran, par la boîte Exécuter et depuis CMD (deux fois de suite, confié à la session commune) : fenêtre, menus, dessin GDI, minuterie ; sa faute volontaire (faute de page) donne la boîte Erreur d'application et la session continue. Liste des tâches (Fin de tâche), Bloc-notes, Horloge, Calculatrice (1/7 et 12*12 au clavier en plein écran), Gestionnaire de fichiers (394 fichiers de C:\), session distincte fermée sans toucher la session commune, Quitter Windows. Pas encore essayé : un disque dur installé (enregistrement de fichiers).

<b>Corrigé (souris de WIN-OS/2 plein écran sous VirtualBox).</b> Avec l'intégration de la souris de VirtualBox (et sous VMware avec les VMware Tools), le pointeur de l'hôte est caché et la souris PS/2 ne porte plus de déplacement : la position est absolue et se lit par VBOXGST.DLL (ou VMWTOOLS.DLL), comme le fait MOUCALLS pour les sessions en mode texte. WIN-OS/2 plein écran ne lisait que les déplacements relatifs : son pointeur restait immobile et semblait disparaître. Il lit maintenant la position absolue (et les paquets absolus du Serveur Bureau à distance) ; sans souris intégrée (machine réelle, QEMU), rien ne change. Essai : QEMU avec la carte VMware SVGA et la souris absolue « vmmouse » (le même chemin que VirtualBox, par VMWTOOLS.DLL), positions absolues envoyées par QMP : le pointeur suit (100,100 puis 500,400) et le double clic ouvre le groupe Accessoires ; avec la souris relative ordinaire, le pointeur suit toujours. Pas d'essai dans VirtualBox même.

<img width="640" height="480" alt="OS2-Zero : WIN-OS/2 plein écran avec la souris absolue (vmmouse) : groupe Accessoires ouvert par un double clic" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WINOS2_SOURIS.png" />

<b>Nouveau (affichage plein écran plus rapide).</b> WIN-OS/2 plein écran écrivait chaque ligne de l'écran octet par octet dans les quatre plans du VGA, avec huit écritures de ports par ligne ; sous VirtualBox, où chaque accès à la mémoire du VGA est émulé, l'écran se dessinait très lentement. Maintenant :

<ul>
	<li>s'il existe un mode <b>VESA 640 × 480 en 256 couleurs à mémoire linéaire</b> (VirtualBox, QEMU et la plupart des cartes ; <code>KrnVideo</code> 2 et 3, comme Presentation Manager), WIN-OS/2 l'utilise : chaque ligne est recopiée telle quelle, quatre pels à la fois, et la palette reçoit les 16 couleurs du VGA ;</li>
	<li>sinon (ou avec <code>WINOS2 /FS /VGA</code>), VGA 12h en plans, mais les pels sont convertis par une table (8 décalages pour 8 pels et les 4 plans à la fois), comparés à une copie de l'écran et seuls les mots de 32 bits changés sont écrits ; le registre du masque des plans n'est réécrit que s'il change.</li>
</ul>

Mesures dans QEMU (recopie de tout l'écran, journal sur COM1) : 70 ms avant ; 10 ms en VESA ; 30 ms en VGA (20 ms quand rien n'a changé, sans aucune écriture dans la mémoire du VGA). Sous VirtualBox, le gain doit être plus grand, puisque la mémoire linéaire n'y est pas émulée accès par accès et qu'il y a quatre fois moins d'écritures en VGA ; il n'a pas été mesuré, faute de VirtualBox ici.

<b>Nouveau (applications du groupe Principal).</b> Le Gestionnaire de programmes de WIN-OS/2 présente maintenant, dans l'ordre de Windows 3.1, le Gestionnaire de fichiers, le <b>Panneau de configuration</b>, le <b>Gestionnaire d'impression</b>, le <b>Presse-papiers</b>, l'<b>Invite MS-DOS</b>, l'<b>Installation de Windows</b>, l'<b>Éditeur de PIF</b>, le Lisez-moi, la Liste des tâches et Exécuter, ainsi qu'un groupe <b>Démarrage</b> dont les éléments sont lancés à l'ouverture de la session. Ce sont des fenêtres écrites en Pascal dans <code>WINOS2.EXE</code> (aucun fichier de Microsoft).

<ul>
	<li><b>Gestionnaire de programmes</b> : Fichier offre Nouveau (élément ou groupe), Ouvrir, Déplacer (F7), Copier (F8), Supprimer, Propriétés (Alt+Entrée), Exécuter et Quitter Windows ; Fenêtre offre Cascade, Mosaïque et Réorganiser. La boîte <b>Propriétés de l'élément de programme</b> règle la description, la ligne de commande, le répertoire de travail, la touche de raccourci (Ctrl+Alt+touche), l'icône (Changer d'icône) et « Réduire à l'utilisation » ; il y a aussi les Propriétés du groupe. Tout est gardé dans <code>C:\WINOS2\PROGMAN.INI</code> (l'ancien fichier est repris).</li>
	<li><b>Panneau de configuration</b> (12 icônes) : Couleurs (jeux de couleurs, aperçu, Enregistrer sous et Supprimer, appliqués tout de suite), International (formats de date, d'heure et de nombres, unités ; suivis par l'Horloge, le Bloc-notes et le Gestionnaire d'impression), Date/Heure (règle l'horloge du système), Bureau, Ports, Souris, Clavier et Son sont appliqués ; Polices, Imprimantes, Mode étendu 386 et Pilotes renseignent ou enregistrent seulement. La vitesse de la souris ne s'applique qu'en plein écran ; le Son passe par le haut-parleur du PC. Les réglages vont dans <code>C:\WINOS2\WIN.INI</code>, <code>CONTROL.INI</code> et <code>SYSTEM.INI</code>, relus au démarrage, et les programmes Windows les voient par <code>GetProfileString</code> et <code>GetSysColor</code>.</li>
	<li><b>Gestionnaire d'impression</b> : imprime réellement par le spouleur d'OS2-Zero (PMSPL) : files et travaux, Suspendre, Reprendre, Supprimer, trois priorités, « Imprimer un fichier ».</li>
	<li><b>Presse-papiers</b> : affiche le texte (CF_TEXT, CF_OEMTEXT) et les images, Édition → Supprimer, ouvre et enregistre les fichiers <code>.CLP</code>, et suit dans les deux sens le presse-papiers d'OS2-Zero (et donc celui de VirtualBox).</li>
	<li><b>Invite MS-DOS</b> : ouvre une vraie session DOS d'OS2-Zero dans une fenêtre (ou suit <code>DOSPRMPT.PIF</code> s'il existe) ; EXIT ramène à WIN-OS/2.</li>
	<li><b>Installation de Windows</b> : écran d'information (affichage, clavier, souris, réseau) ; Options → Modifier les paramètres du système (<code>SYSTEM.INI [boot]</code>), Installer des applications (cherche les programmes Windows d'un répertoire et les ajoute à un groupe), Ajouter/Supprimer des composants (retire ou rétablit les éléments d'origine).</li>
	<li><b>Éditeur de PIF</b> : lit et écrit le vrai format de 545 octets (somme de contrôle comprise ; un PIF relu puis enregistré sans changement est identique octet pour octet), en <b>Mode 386 étendu</b> et en <b>Mode Standard</b>, avec les Options avancées. Lancer un <code>.PIF</code>, ou un programme DOS qui a un PIF du même nom, transmet ses réglages à la session DOS par les paramètres DOS d'OS2-Zero (mémoire, EMS, XMS, plein écran ou fenêtre, arrière-plan, DOS_HIGH...).</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : WIN-OS/2 : groupe Principal du Gestionnaire de programmes" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WINOS2_PRINCIPAL.png" />
<img width="640" height="480" alt="OS2-Zero : WIN-OS/2 : Panneau de configuration" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WINOS2_CONFIG.png" />
<img width="640" height="480" alt="OS2-Zero : WIN-OS/2 : Couleurs, jeu Bordeaux" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WINOS2_COULEURS.png" />
<img width="640" height="480" alt="OS2-Zero : WIN-OS/2 : Gestionnaire d'impression, travail en attente dans une file suspendue" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WINOS2_IMPRESSION.png" />
<img width="640" height="480" alt="OS2-Zero : WIN-OS/2 : Presse-papiers montrant le texte du presse-papiers d'OS2-Zero" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WINOS2_PRESSEPAPIERS.png" />
<img width="640" height="480" alt="OS2-Zero : WIN-OS/2 : Invite MS-DOS (VER et MEM)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WINOS2_INVITEDOS.png" />
<img width="640" height="480" alt="OS2-Zero : WIN-OS/2 : Éditeur de PIF, Mode 386 étendu" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WINOS2_PIF.png" />
<img width="640" height="480" alt="OS2-Zero : WIN-OS/2 : Éditeur de PIF, Mode Standard" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WINOS2_PIF_STANDARD.png" />
<img width="640" height="480" alt="OS2-Zero : WIN-OS/2 : Installation de Windows" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WINOS2_SETUP.png" />
<img width="640" height="480" alt="OS2-Zero : WIN-OS/2 : Installer des applications (répertoire d'essai C:\WINAPPS)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WINOS2_INSTALL.png" />
<img width="640" height="480" alt="OS2-Zero : WIN-OS/2 : Propriétés de l'élément de programme" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WINOS2_PROPRIETES.png" />
<img width="640" height="480" alt="OS2-Zero : WIN-OS/2 : groupes en mosaïque (Fenêtre → Mosaïque)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WINOS2_MOSAIQUE.png" />
<img width="640" height="480" alt="OS2-Zero : WIN-OS/2 plein écran : groupe Principal" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WINOS2_PLEINECRAN_PRINCIPAL.png" />

<b>Essais</b> (QEMU) : les deux objets du dossier Système ouvrent WIN-OS/2 avec le nouveau groupe Principal, et le Panneau de configuration s'ouvre ; <code>WINOS2.EXE</code> (1 022 464 octets) est compressé par MKZEXE (275 280 octets) et démarre ainsi. Le Presse-papiers montre aussitôt un texte copié dans le système, un <code>.CLP</code> enregistré puis rouvert rétablit le texte d'origine ; le jeu Bordeaux change le bureau et s'écrit dans <code>WIN.INI</code> ; International (jour, mois, année et « / ») change la date du Gestionnaire d'impression ; un fichier imprimé dans une file suspendue reste « En attente », puis arrive sur LPT1 après Reprendre ; l'Invite MS-DOS exécute VER et MEM ; un PIF lancé donne au noyau « EMS_MEMORY_LIMIT=1024 XMS_MEMORY_LIMIT=1024 » ; Installer des applications trouve les programmes Windows d'un répertoire d'essai et les ajoute au groupe Applications ; un raccourci Ctrl+Alt+V réglé dans les Propriétés lance son programme ; un élément copié (F8) dans Démarrage est lancé au démarrage suivant. Pas essayés : Polices, Mode 386, Pilotes, Son et Ports en détail, les images dans le Presse-papiers, et la conservation des réglages après un redémarrage (sur le CD en direct, C: est en mémoire). Restent connus : un démarrage lent de WIN-OS/2 (environ 85 à 90 s après l'amorce dans QEMU, en partie pour la recherche des programmes sur C:) ; quelques bits secondaires des PIF ne sont pas compris (ils sont gardés tels quels).

<b>Nouveau (accessoires et jeux).</b> Les groupes <b>Accessoires</b> et <b>Jeux</b> sont complets, comme dans Windows 3.1, avec des programmes écrits en Pascal dans <code>WINOS2.EXE</code> (aucun fichier, texte ni logo de Microsoft ; les deux jeux sont des réalisations propres à OS2-Zero) :
<ul>
	<li><b>Traitement de texte</b> : gras, italique, souligné ; trois tailles de la police système (8 × 8, 8 × 16, 16 × 32) ; alignement à gauche, centré ou à droite, interligne simple ou double, règle ; fichiers <code>.TTX</code> (format propre, mise en forme gardée) et <code>.TXT</code> ; impression par le spouleur d'OS2-Zero.</li>
	<li><b>Dessin</b> : crayon, pinceau, aérographe, ligne, rectangle et ellipse (pleins ou contour), remplissage, gomme, texte, sélection déplaçable ; palette de 16 couleurs, épaisseurs ; ouvre et enregistre les <code>.BMP</code>.</li>
	<li><b>Terminal</b> : émulation VT100/ANSI (couleurs, graphismes DEC, région de défilement ; UTF-8, ISO-8859-1 ou 850), historique de 200 lignes (Maj+PgPréc) ; <b>Telnet</b> par TCPIP32 (négociation TTYPE, NAWS, ECHO, SGA) ou ports <b>COM2</b> à <b>COM4</b> (vitesse, parité ; le 16550 est scruté toutes les 5 ms, sans IRQ). COM1 est refusé : c'est la console du noyau. Capture de la session dans un fichier, envoi d'un fichier texte, réglages <code>.TRM</code>.</li>
	<li><b>Enregistreur</b> : enregistre et rejoue le clavier et la souris de la session, à la vitesse d'origine ou au plus vite ; une touche de raccourci par macro (Ctrl, Maj, Alt + F1 à F12, A à Z, 0 à 9) ; <b>Ctrl+Alt+Fin</b> arrête l'enregistrement (Presentation Manager ne transmet pas Ctrl+Pause à WIN-OS/2 en fenêtre), tout comme ramener la fenêtre de l'Enregistreur ; fichiers <code>.REC</code> (format propre).</li>
	<li><b>Fiches</b> : titre et texte ; vue fiches en cascade ou vue liste ; ajouter, supprimer, dupliquer, atteindre, rechercher, fusionner, imprimer ; fichiers <code>.CRD</code> (format propre).</li>
	<li><b>Agenda</b> : vue jour par tranches de 15, 30 ou 60 minutes, heures spéciales (F7), alarmes (F5) avec avance et son, notes du jour ; vue mois (F9) ; impression de la journée ; fichiers <code>.CAL</code> (format propre).</li>
	<li><b>Empaqueteur d'objets</b> : un fichier ou une ligne de commande avec une icône et une étiquette ; Activer le lance ; enregistrement en <code>.PKG</code> ou copie dans le Presse-papiers (image et texte). WIN-OS/2 n'a <b>pas d'OLE</b> : le paquet n'est pas un objet actif dans un document (la boîte qui suit la copie le dit).</li>
	<li><b>Sept colonnes</b> (jeu) : réussite aux règles du Klondike ; niveaux Facile (une carte), Normal (trois cartes) et Difficile (trois cartes, trois passes du talon) ; glisser-déposer, double clic vers les piles, clic droit pour tout ranger, annulation (Ctrl+Z), nouvelle donne (F2) ; points, temps, statistiques par niveau. Dos de carte sarcelle à croisillons et figures dessinées pour OS2-Zero.</li>
	<li><b>Terrain miné</b> (jeu) : déminage d'un terrain gazonné ; Facile (10 × 8, 10 mines), Moyen (16 × 12, 30), Difficile (24 × 16, 70) et Personnalisé (limité à ce qui tient à l'écran) ; le premier clic n'est jamais miné ; jalons et marques « ? » ; meilleurs temps avec le nom du joueur. Dessins originaux : gazon, jalon à fanion jaune, compteurs à diodes, démineur casqué.</li>
</ul>
Les statistiques des jeux sont gardées dans <code>C:\WINOS2\JEUX.INI</code>. Quand un <code>PROGMAN.INI</code> existe déjà, les nouveaux éléments sont ajoutés à la fin de leur groupe, sans toucher aux éléments de l'utilisateur. Les aides de ces programmes (menu Aide) s'affichent dans une boîte qui n'est plus coupée à 255 caractères.

<img width="640" height="480" alt="OS2-Zero : WIN-OS/2, groupe Accessoires du Gestionnaire de programmes" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WINOS2_ACCESSOIRES.png" />
<img width="640" height="480" alt="OS2-Zero : WIN-OS/2, groupe Jeux" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WINOS2_JEUX.png" />
<img width="640" height="480" alt="OS2-Zero : WIN-OS/2, Traitement de texte (gras, italique, souligné, grande police)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WINOS2_TEXTE.png" />
<img width="640" height="480" alt="OS2-Zero : WIN-OS/2, Dessin" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WINOS2_DESSIN.png" />
<img width="640" height="480" alt="OS2-Zero : WIN-OS/2, Terminal en telnet (VT100/ANSI)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WINOS2_TERMINAL.png" />
<img width="640" height="480" alt="OS2-Zero : WIN-OS/2, Terminal sur COM2 avec l'historique" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WINOS2_TERMINAL_COM2.png" />
<img width="640" height="480" alt="OS2-Zero : WIN-OS/2, Enregistreur : fin d'un enregistrement" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WINOS2_ENREGISTREUR.png" />
<img width="640" height="480" alt="OS2-Zero : WIN-OS/2, Enregistreur : enregistrer une macro" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WINOS2_ENREGISTREUR_MACRO.png" />
<img width="640" height="480" alt="OS2-Zero : WIN-OS/2, Fiches en cascade" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WINOS2_FICHES.png" />
<img width="640" height="480" alt="OS2-Zero : WIN-OS/2, Fiches en liste" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WINOS2_FICHES_LISTE.png" />
<img width="640" height="480" alt="OS2-Zero : WIN-OS/2, Agenda : vue jour" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WINOS2_AGENDA.png" />
<img width="640" height="480" alt="OS2-Zero : WIN-OS/2, Agenda : vue mois" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WINOS2_AGENDA_MOIS.png" />
<img width="640" height="480" alt="OS2-Zero : WIN-OS/2, Empaqueteur d'objets" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WINOS2_EMPAQUETEUR.png" />
<img width="640" height="480" alt="OS2-Zero : WIN-OS/2, jeu Sept colonnes" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WINOS2_COLONNES.png" />
<img width="640" height="480" alt="OS2-Zero : WIN-OS/2, jeu Terrain miné" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WINOS2_TERRAIN.png" />
<img width="640" height="480" alt="OS2-Zero : WIN-OS/2, Terrain miné : meilleurs temps" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WINOS2_TERRAIN_TEMPS.png" />
<img width="640" height="480" alt="OS2-Zero : WIN-OS/2, ancien PROGMAN.INI complété par les nouveaux éléments" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WINOS2_PROGMAN_INI.png" />

<b>Essais</b> (QEMU) : chaque programme a été lancé et essayé : mise en forme d'une lettre enregistrée puis rouverte ; dessin enregistré en BMP et rouvert ; Terminal en telnet vers l'hôte (négociation vue dans le journal du serveur) et sur COM2 dans les deux sens ; Fiches et Agenda enregistrés puis rouverts, alarme sonnée à l'heure ; macro de 24 événements enregistrée, arrêtée par Ctrl+Alt+Fin, enregistrée en <code>.REC</code>, rouverte et rejouée par sa touche ; paquet <code>*CLOCK</code> activé (l'Horloge s'ouvre) ; partie de Terrain miné gagnée et meilleur temps inscrit ; parties de Sept colonnes (la victoire a été essayée avec une donne arrangée dans une version d'essai, retirée ensuite) ; ancien <code>PROGMAN.INI</code> complété sans perte. WIN-OS/2 plein écran : groupe Accessoires et Dessin essayés. <code>WINOS2.EXE</code> fait 1 348 608 octets, 359 089 une fois compressé par MKZEXE. Pas essayés : fichier de capture et envoi d'un fichier du Terminal, Fusionner et Imprimer des Fiches, impression de l'Agenda, lecture « au plus vite » de l'Enregistreur.

<b>Limites</b> : copier et coller du texte se limitent à 255 caractères ; pas d'OLE ; COM1 n'est pas offert au Terminal ; le Traitement de texte n'a pas de polices TrueType. Défauts vus pendant les essais (non comparés avec la version précédente) : le libellé d'une fenêtre réduite reste dessiné après sa restauration ; choisir un groupe par le menu Fenêtre ne l'ouvre pas toujours (le double clic sur son icône, lui, l'ouvre) ; les lettres soulignées ne choisissent pas un élément d'un menu déroulant.

<b>Corrigé (menus qui restaient affichés).</b> Dans WIN-OS/2, surtout en plein écran, passer d'un menu à l'autre (cliquer sur Fichier, puis Edition, puis Recherche...) laissait les menus précédents dessinés par-dessus la fenêtre, jusqu'à la fermeture du dernier menu. Un menu déroulant fermé ne faisait qu'invalider la zone qu'il cachait ; or la fenêtre du dessous appartient à la tâche qui suit le menu et ne peut pas se redessiner avant la fin du suivi. Comme les menus de Windows 3.1 (« save bits »), chaque menu déroulant garde maintenant les points qu'il cache à son ouverture et les remet à sa fermeture ; la zone est ensuite redessinée normalement. Essai (QEMU) : WIN-OS/2 plein écran, Bloc-notes, menus Fichier, Edition, Recherche puis Aide ouverts l'un après l'autre : seul le menu Aide reste affiché ; la même suite dans le Gestionnaire de programmes et en fenêtre ; à la fermeture, la fenêtre est intacte.

<img width="640" height="480" alt="OS2-Zero : WIN-OS/2 plein écran avant la correction : les menus Fichier, Edition et Recherche restaient affichés" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WINOS2_MENUS_AVANT.png" />
<img width="640" height="480" alt="OS2-Zero : WIN-OS/2 plein écran après la correction : seul le menu Aide est affiché" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WINOS2_MENUS_PLEINECRAN.png" />

<b>Nouveau (aide de la commande).</b> <code>WINOS2 /?</code> (aussi <code>/H</code>, <code>-h</code>, <code>/HELP</code> et <code>--help</code>) affiche la syntaxe et les paramètres dans la fenêtre de commandes, comme <code>ATARIST /?</code> et <code>AMIGA /?</code> : session en fenêtre (sans paramètre), <code>/FS</code> (plein écran) et <code>/VGA</code>, programme Windows à lancer (session commune ou nouvelle) et ses arguments, <code>/SEP</code> (session distincte), <code>/TEST</code> (journal sur COM1). Avant, <code>/?</code> était pris pour le nom d'un programme : WIN-OS/2 s'ouvrait et répondait « Impossible de trouver le programme /?. ». Placé après le nom d'un programme (<code>WINOS2 PROG.EXE /?</code>), <code>/?</code> reste un argument de ce programme.

Essayé dans OS2-Zero (QEMU) : <code>winos2 /?</code> tapé dans une Fenêtre OS/2 affiche l'aide et rend l'invite, sans ouvrir de session WIN-OS/2.

<img width="640" height="480" alt="OS2-Zero : WINOS2 /? dans une Fenêtre OS/2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WINOS2_AIDE.png" />

## Zero PowerSheller (ZPSHELL.PAS)

<img width="640" height="480" alt="OS2-Zero : Zero PowerSheller en fenêtre : Get-Command -Verb, tube Get-ChildItem | Sort-Object | Select-Object et ConvertTo-Json" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ZPSHELL_FENETRE.png" />

**Zero PowerSheller** (`ZPSHELL.EXE`, source [`ZPSHELL.PAS`](https://github.com/gladir/OS2-0/blob/main/ZPSHELL.PAS)) est un interpréteur de commandes à objets dont le langage et les applets de commande sont ceux de PowerShell. Il est écrit en Pascal, dans un seul fichier, et compilé par OS2PC. Le nom « Zero PowerSheller » rappelle qu'il ne s'agit pas du produit de Microsoft : c'est une réalisation propre à OS2-Zero. Il reprend des idées de deux programmes de l'auteur : `PS.PAS` du dépôt corail (premier clone, ses commandes et son historique) et l'interpréteur intégré au terminal de `DEVENV.PAS` du dépôt DEV-COOLS (Format-Hex, conversions JSON, CSV et HTML, Compare-Object, Compress-Archive et Expand-Archive). L'analyseur, l'évaluateur, le tube d'objets et la mise en forme sont nouveaux.

Le dossier **Système OS2-Zero** a deux objets : **Zero PowerSheller plein écran** (nouvelle session plein écran) et **Zero PowerSheller en fenêtre** (fenêtre de Presentation Manager, par PMVIOP.DLL). On peut aussi taper `ZPSHELL` à l'invite de CMD.EXE. L'écran prend les couleurs habituelles de ce genre de console : fond bleu foncé, texte gris clair, erreurs en rouge, avertissements en jaune. L'invite est `PS C:\>` (ou la fonction `prompt` de l'utilisateur).

<img width="640" height="480" alt="OS2-Zero : objets Zero PowerSheller plein écran et Zero PowerSheller en fenêtre du dossier Système OS2-Zero" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ZPSHELL_DOSSIER.png" />

Les commandes produisent des **objets** que le tube `|` passe à la commande suivante. Le dernier résultat est mis en forme automatiquement : en tableau jusqu'à quatre propriétés, en liste au-delà, et en vue « Répertoire » pour les fichiers.

<ul>
<li><b>Langage</b> :
<ul>
<li>variables et portées (<code>$global:</code>, <code>$script:</code>, <code>$local:</code>, <code>$env:</code>) ;</li>
<li>types et conversions (<code>[int]</code>, <code>[pscustomobject]</code>, <code>[ordered]</code>) ;</li>
<li>chaînes développées <code>"$x $(...)"</code> et chaînes ici (here-strings) ;</li>
<li>tableaux, tables de hachage et intervalles <code>1..10</code> ;</li>
<li>opérateurs <code>-eq -like -match -replace -split -join -f</code>, opérateurs binaires, <code>??</code> et <code>?:</code> ;</li>
<li>if, switch (<code>-regex</code>, <code>-wildcard</code>), for, foreach, while, do, break et continue avec étiquettes ;</li>
<li>try/catch/finally, trap et throw ;</li>
<li>fonctions et filtres avec <code>param()</code> (types, valeurs par défaut, <code>[switch]</code>, <code>[CmdletBinding()]</code>), begin/process/end ;</li>
<li>scripts <code>.ps1</code> ;</li>
<li><code>$_</code>, <code>$args</code>, <code>$LASTEXITCODE</code>, <code>$?</code>, <code>$Error</code>, <code>$Matches</code> ;</li>
<li>membres .NET courants : String, Array, Hashtable, DateTime, TimeSpan, <code>[math]</code>, <code>[convert]</code>, <code>[regex]</code>, <code>[IO.Path]</code>, <code>[IO.File]</code>.</li>
</ul></li>
<li><b>136 applets et 107 alias</b> :
<ul>
<li>fichiers : Get-ChildItem (<code>dir</code>, <code>ls</code>), Get-Content (<code>cat</code>), Set-Content, Copy-Item, Move-Item, Remove-Item, Test-Path, Join-Path ;</li>
<li>objets : Where-Object, ForEach-Object, Select-Object, Sort-Object, Group-Object, Measure-Object, Compare-Object, Get-Member ;</li>
<li>mise en forme : Format-Table, Format-List, Format-Wide, Format-Hex, Out-File, Out-String ;</li>
<li>conversions : JSON, CSV, HTML et StringData ;</li>
<li>empreintes : Get-FileHash (SHA256, SHA1, MD5) ;</li>
<li>archives ZIP : Compress-Archive et Expand-Archive ;</li>
<li>presse-papiers : Get-Clipboard et Set-Clipboard ;</li>
<li>système : processus (Get-Process, Stop-Process, Start-Process), Get-ComputerInfo, Get-WmiObject et Get-CimInstance (quelques classes Win32_*), Get-PSDrive, Get-Volume.</li>
</ul></li>
<li><b>Réseau</b> :
<ul>
<li>Invoke-WebRequest (<code>iwr</code>, <code>curl</code>, <code>wget</code>) et Invoke-RestMethod (<code>irm</code>) en HTTP et en HTTPS, par TCPIP32.DLL et TLS32.DLL : redirections, transferts par blocs (chunked), <code>-OutFile</code>, <code>Links</code>, <code>Headers</code> ;</li>
<li>le JSON reçu par <code>irm</code> devient des objets ;</li>
<li>Test-Connection, Test-NetConnection, Resolve-DnsName, Get-NetIPAddress, Get-NetIPConfiguration, Get-NetAdapter.</li>
</ul></li>
<li><b>Programmes externes</b> (.EXE, .CMD, .BAT), tubes vers et depuis eux, redirections <code>&gt;</code>, <code>&gt;&gt;</code> et <code>2&gt;</code>.</li>
<li><b>Ligne de commande</b> :
<ul>
<li>historique par les flèches et F8, gardé dans <code>C:\ZPSHIST.TXT</code> ;</li>
<li>complétion par Tab et Maj+Tab : applets, paramètres <code>-xxx</code>, variables, <code>$env:</code> et fichiers ;</li>
<li>Échap ; Ctrl+C, pendant la saisie comme pendant l'exécution ; Ctrl+L ;</li>
<li>profil <code>C:\ZPROFILE.PS1</code>.</li>
</ul></li>
<li><b>Aide en français</b> : <code>Get-Help</code> (<code>help</code>, <code>man</code>), <code>Get-Help nom -Examples</code>, les rubriques <code>about_Langage</code>, <code>about_Tubes</code> et <code>about_Touches</code>, <code>Get-Command</code> (avec <code>-Verb</code>, <code>-Noun</code>, <code>-CommandType</code>), <code>Get-Member</code>.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : aide en français de Zero PowerSheller (help Get-ChildItem -Full)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ZPSHELL_AIDE.png" />

<img width="720" height="400" alt="OS2-Zero : Zero PowerSheller plein écran : Get-Process, Measure-Object, avertissement en jaune et erreur en rouge" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ZPSHELL_PLEIN.png" />

Options : `ZPSHELL [-NoLogo] [-NoProfile] [-NoExit] [-Command texte] [-File script.ps1 [arguments]]`, ou `ZPSHELL script.ps1 arguments`. Quand l'entrée standard est redirigée, les lignes sont lues comme un script. `ZPSHELL /TEST` exécute les essais `C:\ZPSHELL\TESTS.PS1` : le détail va sur COM1, l'écran n'en montre que le résumé, et le code de sortie est le nombre d'échecs. Quelques usages sont dans `C:\ZPSHELL\EXEMPLE.PS1`. Le programme se compile aussi avec Free Pascal (`fpc -O1 ZPSHELL.PAS`) pour des essais sous Linux.

**Essais (QEMU).** `ZPSHELL /TEST` réussit les 42 essais :
<ul>
<li>langage ;</li>
<li>le tube <code>Get-ChildItem C:\ -File | Where-Object | Sort-Object | Select-Object</code> ;</li>
<li>les empreintes SHA256, SHA1 et MD5 de « abc », comparées aux vecteurs officiels ;</li>
<li>un aller-retour ZIP, l'UTF-16, JSON et CSV ;</li>
<li>le tube <code>CMD.EXE /C TYPE ... | SORT.EXE</code> et une redirection ;</li>
<li>Get-Process, Get-PSDrive, Get-ComputerInfo ;</li>
<li>Invoke-WebRequest et Invoke-RestMethod vers un serveur HTTP de l'hôte (10.0.2.2), Test-NetConnection.</li>
</ul>
<ul>
<li><b>HTTPS</b> : un serveur à certificat auto-signé a répondu à Invoke-WebRequest et à Invoke-RestMethod.</li>
<li><b>Lancement par les deux objets du dossier</b> : en fenêtre, <code>Get-FileHash</code> d'un fichier du CD donne la même empreinte SHA256 que sous Linux, puis <code>exit</code> ferme la fenêtre. En plein écran : Get-PSDrive et Get-Command.</li>
</ul>

**Limites :**
<ul>
<li>Pas de classes ni d'énumérations, pas de <code>[xml]</code>, pas de travaux en arrière-plan ni de communication à distance.</li>
<li>Get-Service ne donne qu'un avertissement ; Out-GridView équivaut à Out-Host, et Write-Progress n'affiche rien.</li>
<li>Set-Date, Get-EventLog, Restart-Computer, Stop-Computer, les transcriptions, ConvertTo-Xml et Out-Printer répondent qu'ils ne sont pas pris en charge.</li>
<li>Les nombres s'affichent à la façon invariante (<code>3.14</code>).</li>
<li>TLS32.DLL ne vérifie pas encore les certificats des serveurs.</li>
<li>Non essayés sur OS2-Zero : Test-Connection (ping ICMP), Resolve-DnsName vers un vrai serveur DNS, et le presse-papiers.</li>
</ul>

<b>Nouveau (Référence des commandes).</b> La partie « Commandes de Zero PowerSheller » de la Référence des commandes (<code>VIEW CMDREF</code>, ou <code>VIEW CMDREF Get-ChildItem</code> pour une applet) décrit les 136 applets, une page chacune (syntaxe de <code>Get-Help</code>, alias, paramètres, exemples), avec les paramètres communs et la table des 107 alias ; voir <a href="Commandes#commandes-prompt-qbasic-setver-share-subst-threads-timeslice-trace-tracebuf-tracefmt-trapdump-undelete-unpack-view-vmdisk-et-xdfcopy">VIEW</a>.

<b>Corrigé.</b> <code>Get-CimInstance</code> répondait toujours « Classe non valide « » » : ses paramètres rangent la classe sous <code>ClassName</code> alors que l'applet lisait <code>Class</code> (le nom de Get-WmiObject). Elle lit maintenant les deux. Essai (QEMU, console COM1) : <code>Get-CimInstance Win32_OperatingSystem</code> et <code>Get-CimInstance -ClassName Win32_ComputerSystem</code> rendent leurs objets (Caption OS2-Zero, Name OS2-ZERO) ; une classe inconnue donne « Classe non valide « Win32_Nimporte » » avec la liste des classes connues.

<b>Corrigé (demande 338) : aide de <code>ZPSHELL /?</code>.</b> L'aide ne donnait que la syntaxe, sans dire ce qu'est le programme ni ce que fait chaque option. Elle décrit maintenant Zero PowerSheller, ses syntaxes et chacune de ses options, en lignes de moins de 80 colonnes :

<pre>
Zero PowerSheller pour OS2-Zero - version 1.0
Interpréteur de commandes à objets : langage et applets de commande
(cmdlets) façon PowerShell, variables $x, tubes d'objets, scripts .PS1,
en session plein écran, en fenêtre OS/2 et sur la console série COM1.

Syntaxe :
  ZPSHELL [-NoLogo] [-NoProfile] [-NoExit] [-Command texte]
  ZPSHELL [-NoLogo] [-NoProfile] [-NoExit] [-File script.ps1 [arguments]]
  ZPSHELL script.ps1 [arguments]
  ZPSHELL /TEST [script.ps1]

  -NoLogo             n'affiche pas la bannière de démarrage
  -NoProfile, -NoP    ne lit pas le profil C:\ZPROFILE.PS1
  -NoExit             reste dans l'interpréteur après -Command ou -File
  -Command, -C texte  exécute le texte (le reste de la ligne) puis quitte
  -File, -F script    exécute un script ; les arguments vont dans $args
  -NonInteractive, -ExecutionPolicy x
                      acceptés pour la compatibilité, sans effet
  /TEST [script.ps1]  essais automatiques : exécute C:\ZPSHELL\TESTS.PS1
                      (ou le script), sortie copiée sur COM1
  /?, -?, -Help       affiche cette aide

Sans paramètre, ZPSHELL ouvre une session interactive : Get-Help pour
l'aide, Get-Command pour la liste des commandes, exit pour quitter.
Historique : ZPSHIST.TXT (répertoire HOME, sinon C:\).
</pre>

<code>-?</code> et <code>-Help</code> donnent la même aide. Essai (QEMU, console COM1) : <code>ZPSHELL /?</code> affiche ce texte et rend l'invite ; la version Free Pascal pour Linux donne le même.

## Atari ST (APPS/ATARIST.PAS)

<img width="640" height="480" alt="OS2-Zero : bureau GEM de l'Atari ST en basse résolution (disquettes A et B, disque C, corbeille)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ATARIST_BUREAU.png" />

**ATARIST.EXE** (source [`APPS/ATARIST.PAS`](https://github.com/gladir/OS2-0/blob/main/APPS/ATARIST.PAS), un seul fichier) émule un Atari ST. Il ne sert qu'à lancer les programmes de l'Atari ST (.PRG, .TOS, .TTP et accessoires .ACC). Il émule l'électronique du ST :
<ul>
<li>le processeur 68000 complet ;</li>
<li>la mémoire, de 512 Ko à 4 Mo, et les variables système ;</li>
<li>le Shifter : basse résolution (320 × 200 en 16 couleurs), moyenne (640 × 200 en 4 couleurs) et haute (640 × 400 monochrome), avec la palette ;</li>
<li>le MFP 68901 (minuteries, interruptions) ;</li>
<li>l'ACIA et le clavier IKBD (souris, manette, horloge) ;</li>
<li>le son YM2149, synthétisé et joué par MDM.DLL.</li>
</ul>

Il n'utilise **aucune ROM d'Atari**. Le TOS (GEMDOS, BIOS, XBIOS, Line-A) et le GEM (AES, VDI et bureau, en français) sont réécrits en Pascal, avec des polices dessinées pour OS2-Zero. Il ne contient ni logo ni mention de droits d'Atari, de Digital Research ou d'OSS.

**Disques :**
<ul>
<li>le disque C: du ST est le répertoire <code>C:\ATARIST</code> d'OS2-Zero (noms 8.3) ;</li>
<li>A: et B: reçoivent des images de disquette .ST ou .MSA (menu Fichier : insérer, éjecter, nouvelle disquette vierge).</li>
</ul>

Le dossier **Système OS2-Zero** a deux objets :
<ul>
<li><b>Fenêtre Atari ST</b> : une fenêtre de Presentation Manager, avec les menus Fichier, Machine (réinitialiser, pause, résolution, mémoire, vitesse), Options (manette, pavé numérique comme manette, son) et Aide.</li>
<li><b>Atari ST plein écran</b> (<code>ATARIST /FS</code>) : sa propre session, en VESA 640 × 480 en 256 couleurs, ou en VGA avec <code>/VGA</code>. Ctrl+Échap revient au bureau d'OS2-Zero.</li>
</ul>
Un programme du ST lancé du bureau GEM s'exécute dans la même fenêtre ou le même écran.

<img width="640" height="480" alt="OS2-Zero : objets Fenêtre Atari ST et Atari ST plein écran du dossier Système OS2-Zero" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ATARIST_DOSSIER.png" />
<img width="640" height="480" alt="OS2-Zero : Fenêtre Atari ST : BONJOUR.PRG, programme GEM écrit en Personal Pascal, lancé depuis le disque C:" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ATARIST_FENETRE.png" />

**Le bureau GEM** reprend les fonctions du bureau d'origine :
<ul>
<li>fenêtres de répertoires et copie par glisser-déposer ;</li>
<li>Nouveau dossier, Montrer infos (renommer, lecture seule), Formater ;</li>
<li>Installer une application, Installer un lecteur ;</li>
<li>Préférences (dont la résolution) et Masque des fichiers ;</li>
<li>Enregistrer le Bureau (<code>DESKTOP.INF</code>) ;</li>
<li>la corbeille, et les accessoires du menu Bureau.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : bureau GEM : copie par glisser-déposer" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ATARIST_COPIE.png" />
<img width="640" height="480" alt="OS2-Zero : bureau GEM : Montrer infos" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ATARIST_INFOS.png" />
<img width="640" height="480" alt="OS2-Zero : bureau GEM : Installer une application" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ATARIST_INSTALL.png" />
<img width="640" height="480" alt="OS2-Zero : bureau GEM : Préférences" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ATARIST_PREFS.png" />
<img width="640" height="480" alt="OS2-Zero : bureau GEM : Supprimer les éléments (corbeille)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ATARIST_CORBEIL.png" />
<img width="640" height="480" alt="OS2-Zero : bureau GEM : nouvelle disquette vierge dans A: avec un fichier copié" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ATARIST_DISQUETTE.png" />
<img width="640" height="480" alt="OS2-Zero : menu Machine -> Résolution de la Fenêtre Atari ST" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ATARIST_MENU.png" />
<img width="640" height="480" alt="OS2-Zero : fenêtre du disque C: en moyenne résolution" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ATARIST_MOYENNE.png" />
<img width="640" height="480" alt="OS2-Zero : fenêtre du disque C: en haute résolution" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ATARIST_HAUTE.png" />
<img width="640" height="480" alt="OS2-Zero : Atari ST plein écran (VESA), Horloge ouverte" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ATARIST_PLEIN.png" />

### OSS Personal Pascal

Le compilateur de Personal Pascal d'`OSSPAS.PAS` (dépôt DEV-COOLS) est intégré à ATARIST, avec son éditeur de liens, sa bibliothèque d'exécution et GEMSUBS. **C:\PASCAL.PRG** ouvre l'environnement intégré :
<ul>
<li>édition ;</li>
<li>Compiler (F9), Compiler et lier (F10), Exécuter (F8), Tout faire et exécuter (Ctrl+R) ;</li>
<li>messages du compilateur ;</li>
<li>le type de programme (GEM, TOS ou accessoire) se choisit dans le menu Options.</li>
</ul>
L'environnement demande la moyenne ou la haute résolution, car son éditeur a 80 colonnes.

<img width="640" height="480" alt="OS2-Zero : OSS Personal Pascal : menu Compilateur" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ATARIST_PASCAL.png" />
<img width="640" height="480" alt="OS2-Zero : programme GEM compilé dans Personal Pascal, puis exécuté" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ATARIST_GEM.png" />
<img width="640" height="480" alt="OS2-Zero : programme TOS compilé et lancé depuis Personal Pascal" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ATARIST_TOS.png" />

Les programmes livrés dans `C:\ATARIST` sont écrits en Personal Pascal et compilés par ce compilateur ; leurs sources sont à côté. `ATARIST /COMPILE source destination` les reproduit à l'identique.
<ul>
<li><b>Accessoires</b> : Panneau de contrôle (heure, date, clic, sonnerie, répétition, palette), Horloge, Imprimante, Port série RS232, Terminal VT52.</li>
<li><b>Programmes</b> :
<ul>
<li>BONJOUR : premier programme GEM ;</li>
<li>DEMOGEM : lignes, Lissajous, cercles, motifs, texte, palette ;</li>
<li>DEMOTOS : console VT52, Mandelbrot, crible ;</li>
<li>SERPENT : jeu à la manette d'OS2-Zero ou au clavier.</li>
</ul></li>
</ul>

<img width="640" height="480" alt="OS2-Zero : accessoire Panneau de contrôle" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ATARIST_CONTROLE.png" />
<img width="640" height="480" alt="OS2-Zero : accessoire Horloge" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ATARIST_HORLOGE.png" />
<img width="640" height="480" alt="OS2-Zero : jeu SERPENT (manette ou pavé numérique)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ATARIST_SERPENT.png" />
<img width="640" height="480" alt="OS2-Zero : DEMOGEM en moyenne résolution" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ATARIST_DEMOGEM.png" />

**Essais (QEMU).**
<ul>
<li>Les trois résolutions et le changement de résolution.</li>
<li>Le bureau GEM :
<ul>
<li>ouverture de C:, masque <code>*.PRG</code>, Nouveau dossier ;</li>
<li>copie par glisser-déposer vers un dossier et vers la disquette A: ;</li>
<li>Montrer infos avec renommage, corbeille ;</li>
<li>Installer une application, Préférences, Enregistrer le Bureau ;</li>
<li>nouvelle disquette vierge, puis lancement de BONJOUR depuis A:.</li>
</ul></li>
<li>Les accessoires.</li>
<li>SERPENT au pavé numérique, et DEMOGEM.</li>
<li>Dans Personal Pascal, un programme TOS et un programme GEM écrits, compilés, liés et lancés.</li>
<li><code>ATARIST /COMPILE</code> des neuf programmes : <code>COMP</code> ne trouve aucune différence avec les binaires livrés.</li>
<li>Plein écran en VESA : souris, menus, Ctrl+Échap et retour.</li>
<li>Lancement par les deux objets du dossier : en fenêtre, ouverture de C: et de BONJOUR.PRG ; en plein écran, Ctrl+Échap revient au bureau d'OS2-Zero.</li>
</ul>
Non essayés : le son, une vraie manette, <code>/FS /VGA</code>, la souris absolue de VirtualBox et VMware, un disque dur installé.

**Limites :**
<ul>
<li>Les disquettes sont lues et écrites par l'hôte (FAT12) : le contrôleur WD1772 et le DMA ne sont pas émulés, et un programme qui pilote lui-même le lecteur ne fonctionne pas.</li>
<li>L'imprimante est recopiée dans <code>C:\ATARIST\IMPRIM.TXT</code>.</li>
<li>Le son n'est joué qu'à la vitesse normale.</li>
<li>Le pointeur du GEM est dessiné par l'hôte.</li>
<li>Sur le CD en direct, un fichier livré dans <code>C:\ATARIST</code> ne peut pas être remplacé : un source modifié s'enregistre sous un autre nom.</li>
<li>En moyenne résolution, le texte des menus déroulants touche le bord droit ; en basse résolution, la ligne d'information des fenêtres étroites est coupée (corrigé : voir « Corrigé (menus déroulants) » ci-dessous).</li>
<li>Deux défauts d'OS2PC sont contournés dans le source (<code>Round</code> et <code>Trunc</code> vers Int64 au-delà de 2<sup>31</sup>, et une fonction à résultat String suivie d'<code>Exit</code>).</li>
</ul>

**Corrigé (menus déroulants)** : dans les menus du GEM (bureau, Personal Pascal, programmes GEM), un article survolé restait affiché en noir une fois que le pointeur l'avait quitté ; après un parcours du menu, tous les articles étaient des blocs noirs. Un article de menu est une chaîne transparente : l'AES le redessinait sans repeindre le fond de sa mise en évidence. L'AES redessine maintenant la boîte du menu sous l'article, et `objc_change` inverse la zone d'un objet transparent (comme le GEM) quand seul son état sélectionné change. Le texte des menus ne touche plus le bord droit de la boîte (menus du bureau et menus créés par `Add_MItem`), et la ligne d'information des fenêtres étroites (basse résolution) se raccourcit au lieu d'être coupée au milieu d'un mot.

<img width="640" height="480" alt="Avant la correction : articles du menu Affichage restés noirs" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ATARIST_MENU_AVANT.png" />
<img width="640" height="480" alt="Après la correction : menu Affichage du bureau GEM après un aller-retour" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ATARIST_MENU_BUREAU.png" />
<img width="640" height="480" alt="Menu Fichier de Personal Pascal après un parcours complet" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ATARIST_MENU_IDE.png" />
<img width="640" height="480" alt="Menu Fichier du bureau GEM en plein écran" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ATARIST_MENU_PLEIN_ECRAN.png" />

**Nouveau (icône Personal Pascal)** : le bureau GEM porte une icône « PERS. PASCAL » (« PERSONAL PASCAL » dépasserait les 12 caractères d'un nom d'icône de DESKTOP.INF), à côté des disquettes, du disque C et de la corbeille. Un double-clic ouvre directement l'environnement de Personal Pascal (C:\PASCAL.PRG) ; un fichier source déposé sur l'icône s'ouvre dans l'éditeur. L'icône se déplace comme les autres et garde sa place dans DESKTOP.INF (Options → Enregistrer le Bureau) ; un DESKTOP.INF plus ancien la reçoit automatiquement. En basse résolution, Personal Pascal affiche toujours l'alerte qui demande la moyenne ou la haute résolution.

<img width="640" height="480" alt="Bureau GEM avec l'icône Personal Pascal" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ATARIST_ICONE_PASCAL.png" />
<img width="640" height="480" alt="Personal Pascal ouvert par son icône" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ATARIST_ICONE_IDE.png" />

**Nouveau (programmes du ST ouverts depuis OS2-Zero)** : un double clic sur un programme de l'Atari ST (<b>.PRG</b>, <b>.APP</b>, <b>.TOS</b> ou <b>.TTP</b>) dans l'<a href="Applications-principales#explorateur-os2-zero-explorerpas">Explorateur OS2-Zero</a>, dans un dossier de lecteur du bureau ou dans North Commander (Entrée) ouvre l'émulateur Atari ST en fenêtre : le bureau GEM démarre, puis le programme se lance tout seul, comme après un double clic sur son icône dans le bureau GEM (les paramètres d'un .TTP sont demandés). Quand le programme se termine, le bureau GEM reste ouvert. La commande <code>ATARIST programme.PRG</code> fait la même chose. Le disque C: du ST est le répertoire <code>C:\ATARIST</code> : un programme qui s'y trouve (ou dans un de ses sous-répertoires) est lancé sur place ; un programme rangé ailleurs y est d'abord copié, avec les fichiers de même nom (ressource .RSC, .INF...), car le ST ne voit pas les autres disques d'OS2-Zero. L'Explorateur affiche ces fichiers comme « Programme Atari ST ».

Essayé dans OS2-Zero (QEMU) : l'Explorateur ouvert dans <code>C:\ATARIST</code>, BONJOUR.PRG choisi puis ouvert (touche Entrée, qui suit le même chemin que le double clic) : l'émulateur démarre et affiche la fenêtre et l'alerte du programme ; <code>ATARIST C:\ATARIST\SERPENT.PRG</code> lance le jeu du serpent ; <code>ATARIST C:\SNAKE.PRG</code> (programme rangé hors de <code>C:\ATARIST</code>) le copie puis le lance. Le double clic n'a pas pu être essayé tel quel : les clics envoyés par le moniteur de QEMU arrivent trop espacés pour que PM les compte comme un double clic.

<img width="640" height="480" alt="Explorateur OS2-Zero : le dossier C:\ATARIST et ses programmes du ST (.PRG, .TOS)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ATARIST_EXPLORER.png" />
<img width="640" height="480" alt="BONJOUR.PRG ouvert depuis l'Explorateur : l'émulateur Atari ST démarre et lance le programme" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ATARIST_PRG.png" />

<b>Nouveau (ST BASIC).</b> Le bureau GEM porte une icône « ST BASIC » (dessin propre à OS2-Zero : une fenêtre de listing avec les numéros de ligne 10, 20, 30), placée sous Personal Pascal, ou en haut à droite quand la colonne de gauche n'a plus la place (basse et moyenne résolution), sans recouvrir les autres icônes ; un DESKTOP.INF plus ancien la reçoit automatiquement. Un double-clic ouvre <b>ST BASIC</b> : l'interpréteur de <code>STBASIC.PAS</code> (dépôt DEV-COOLS de l'auteur, clone d'Atari ST BASIC 1985) est intégré dans <code>APPS/ATARIST.PAS</code> (section ST BASIC, identificateurs préfixés par <code>Sb</code>), sur le modèle de Personal Pascal : <code>C:\BASIC.PRG</code>, un petit programme du ST que l'émulateur crée s'il manque, demande le service 401 du TRAP #6, et ST BASIC s'ouvre comme une application GEM de l'hôte.
<ul>
<li>Les quatre fenêtres de ST BASIC, <b>EDIT</b>, <b>LIST</b>, <b>OUTPUT</b> et <b>COMMAND</b>, sont de vraies fenêtres de l'AES (déplacer, agrandir, plein cadre, ascenseurs, fermeture) et ses menus (Bureau avec les accessoires, Fichier, Exécute, Edite, Debug) sont la barre de menus du GEM ; Charger, Sauver sous, Fusionner et Supprimer passent par le sélecteur de fichiers du GEM.</li>
<li>Tout le langage de DEV-COOLS est gardé : commandes du mode direct (LOAD, SAVE, MERGE, LIST, LLIST, RUN, CONT, NEW, DIR, EDIT, TRON, TRACE, BREAK, FOLLOW, STEP...), instructions et fonctions, graphismes de la fenêtre OUTPUT (LINEF, CIRCLE, PCIRCLE, ELLIPSE, FILL, COLOR, GOTOXY, CLEARW, FULLW, OPENW, CLOSEW), VDISYS et GEMSYS.</li>
<li>Les fichiers sont ceux du ST émulé : <code>.BAS</code> et fichiers de données (OPEN, INPUT #, PRINT #, FIELD, GET, PUT, LOF, EOF...) sur les disques A:, B: et C: (<code>C:\ATARIST</code>) ; KILL, NAME, DIR, BLOAD et BSAVE aussi. LPRINT et LLIST vont à l'imprimante de l'émulateur.</li>
<li>PEEK, POKE, BLOAD, BSAVE, VARPTR et les tables GB, CONTRL, INTIN, PTSIN, INTOUT, PTSOUT et SYSTAB sont dans la vraie mémoire du ST (le BSS de BASIC.PRG) ; <b>CALL</b> exécute la routine sur le 68000 émulé ; <code>RUN "PROG.PRG"</code> (ou .TOS, .TTP, .APP) lance un programme du ST par Pexec puis revient à ST BASIC.</li>
<li>SOUND et WAVE programment le YM2149 émulé ; le clavier, l'horloge (TIMER, TIME$, DATE$) et les attentes passent par la machine, ce qui laisse vivre la souris, les menus et les accessoires pendant l'exécution d'un programme.</li>
<li>Un fichier <code>.BAS</code> déposé sur l'icône, ou ouvert dans une fenêtre du bureau GEM (application installée pour l'extension BAS), est chargé. QUIT, SYSTEM ou Fichier → Quitter revient au bureau GEM.</li>
<li>ST BASIC demande la moyenne ou la haute résolution (une alerte le rappelle en basse résolution, comme Personal Pascal). En moyenne résolution, la fenêtre OUTPUT (640 × 400 points dans ST BASIC) est affichée à mi-hauteur, avec la police 8 × 8.</li>
</ul>
Exemples dans <code>C:\ATARIST</code> : DEMO.BAS (texte, cercles, motif, lignes, sinusoïde et gamme jouée), et ceux de DEV-COOLS : COLORS, COUNT, FILES, GUESS, HIRES, HOUSE, MOVPRINT et SALES.

Essayé dans OS2-Zero (QEMU) : en fenêtre, en basse résolution l'icône affiche l'alerte ; en haute résolution, double-clic sur l'icône, <code>LOAD "DEMO"</code>, LIST et RUN (texte et graphismes dans OUTPUT), un programme tapé puis <code>SAVE "ESSAI"</code>, NEW, <code>LOAD "ESSAI"</code> et RUN, <code>DIR *.BAS</code>, Fichier → Charger (sélecteur de fichiers) puis RUN de HOUSE.BAS, Fichier → Quitter (retour au bureau GEM), HIRES.BAS glissé d'une fenêtre du bureau sur l'icône puis exécuté. En moyenne résolution (en fenêtre) : DEMO.BAS, et l'accessoire Horloge ouvert par le menu Bureau par-dessus les fenêtres de ST BASIC. En plein écran (haute puis moyenne résolution) : l'icône, l'ouverture de ST BASIC, HOUSE.BAS puis SALES.BAS chargés par Fichier → Charger, exécutés par Exécute → Exécuter, HOUSE.BAS listé par Edite → Liste, et Fichier → Quitter qui revient au bureau GEM. Les commandes ont été tapées dans la fenêtre ; en plein écran, les touches envoyées par le moniteur de QEMU (<code>sendkey</code>, relâchées après 100 ms) se répètent dans tous les programmes du ST (bureau GEM, Personal Pascal, ST BASIC) : le relâchement n'arrive à l'émulateur que si la touche reste enfoncée environ 400 ms ; ces essais en plein écran ont donc été faits à la souris. (Ce défaut du noyau est corrigé depuis : voir « Corrigé (touches en plein écran) » plus bas.)

<img width="640" height="480" alt="Bureau GEM (haute résolution, en fenêtre) avec l'icône ST BASIC sous Personal Pascal" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ATARIST_STBASIC_ICONE.png" />
<img width="640" height="480" alt="ST BASIC dans la Fenêtre Atari ST : DEMO.BAS exécuté, texte et graphismes dans la fenêtre OUTPUT" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ATARIST_STBASIC.png" />
<img width="640" height="480" alt="ST BASIC : Fichier → Charger ouvre le sélecteur de fichiers du GEM sur les .BAS du disque C:" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ATARIST_STBASIC_CHARGER.png" />
<img width="640" height="480" alt="ST BASIC en plein écran (moyenne résolution) : SALES.BAS chargé par Fichier → Charger et exécuté dans OUTPUT" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ATARIST_STBASIC_FS.png" />

**Corrigé (touches en plein écran)** : en plein écran (<code>ATARIST /FS</code>), une touche pressée puis relâchée vite (une frappe ordinaire, ou une touche envoyée par le moniteur de QEMU) n'était souvent jamais relâchée pour le ST : elle se répétait sans fin dans le bureau GEM, Personal Pascal et ST BASIC. Le défaut était dans le noyau : l'interruption du clavier ne range les relâchements que pour une session qui les demande (<code>KrnKbdCtl</code> 2), mais elle lisait ce réglage dans la session de la tâche interrompue et non dans celle du premier plan. Quand la frappe tombait pendant que Presentation Manager ou une invite de commandes avait le processeur, l'appui arrivait à l'Atari ST, mais pas le relâchement. Le noyau lit maintenant le mode du clavier de la session au premier plan (<code>FgKbdMode</code>, KERNEL/OS2KRNL.PAS) : une frappe donne un appui et un relâchement. La correction vaut aussi pour l'Amiga plein écran et pour tout programme plein écran qui demande les relâchements.

Essayé dans OS2-Zero (QEMU) : Atari ST plein écran ouvert depuis le dossier Système, bureau GEM affiché, puis 8 fois « hello » envoyé par le moniteur de QEMU. Une version de l'émulateur qui note chaque touche reçue sur COM1 a reçu les 80 événements attendus (40 appuis et 40 relâchements), et aucune touche n'est restée enfoncée. Avant la correction, la même suite n'en donnait que 42 : tous les appuis, mais seulement une partie des relâchements.

**Nouveau (aide /?)** : <code>ATARIST /?</code> (aussi <code>/H</code>, <code>-h</code>, <code>-?</code>, <code>/HELP</code>, <code>--help</code>) affiche la syntaxe et les paramètres dans la fenêtre de commandes : <code>/FS</code>, <code>/VGA</code>, l'image de disquette (<code>.ST</code>, <code>.MSA</code>), un programme du ST (<code>.PRG</code>, <code>.APP</code>, <code>.TOS</code>, <code>.TTP</code>, copié au besoin dans <code>C:\ATARIST</code>), <code>/COMPILE source destination</code> (Personal Pascal) et <code>/TEST</code>. Avant, <code>/?</code> était ignoré et l'émulateur démarrait. Essayé dans une Fenêtre OS/2 (QEMU) :

<img width="640" height="480" alt="ATARIST /? dans une Fenêtre OS/2 : syntaxe et paramètres de l'émulateur Atari ST" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ATARIST_AIDE.png" />

**Nouveau (optimiseur d'OS2PC)** : ATARIST.PAS est compilé avec <code>{$OPTIMIZATION REGVAR,PEEPHOLE}</code> (voir [Construction](Construction#os2pc--optimiseur-optimization-regvar-et-directive-register-nouveau)) : les variables de 32 bits les plus employées des boucles vont dans ESI, EDI et EBX, et les routines appelées à chaque instruction du 68000 (accès à la mémoire <code>MRB</code>...<code>MWL</code>, adressage <code>CalcEA</code>/<code>LoadEA</code>/<code>StoreEA</code>, unité arithmétique <code>DoAdd</code>, <code>DoSub</code>, <code>DoCmp</code>, <code>DoAddX</code>, <code>DoSubX</code>...) sont déclarées <code>Register</code> (paramètres dans EAX, EDX, ECX). La lecture des instructions (<code>Fetch16</code>) lit directement un mot pair de la RAM, sans passer par <code>MRW</code>. Le programme passe de 1 222 144 à 1 032 192 octets (−16 %). Essayé dans OS2-Zero (QEMU) : <code>ATARIST /TEST</code> donne le même résultat qu'avant (<code>C:\DEMOTOS.TOS -> code 0, trames 253</code>) et le bureau GEM s'ouvre en fenêtre.

## Amiga (APPS/AMIGA.PAS)

<img width="640" height="480" alt="OS2-Zero : Fenêtre Amiga, Workbench ouvert (tiroirs Prefs, Utilities, Tools, System, Demos)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/AMIGA_WORKBENCH.png" />

**AMIGA.EXE** (source [`APPS/AMIGA.PAS`](https://github.com/gladir/OS2-0/blob/main/APPS/AMIGA.PAS), un seul fichier) fait tourner les programmes de l'Amiga (fichiers HUNK pour 68000) sans ROM Kickstart. Il émule l'électronique de l'Amiga : processeur 68000 (et les instructions du 68020 les plus courantes), Agnus (DMA, Copper, Blitter), Denise (basse et haute résolution, entrelacé, lutins, EHB, HAM), Paula (quatre voix de son, disquette) et les CIA (minuteries, horloge, clavier, manette). AmigaOS et AmigaDOS sont **réécrits en Pascal** : exec, dos, graphics, layers, intuition, gadtools, asl, icon, workbench, diskfont, utility, keymap, console, timer, audio, trackdisk... Quand un programme appelle une bibliothèque, l'appel passe à l'hôte, la fonction s'exécute en Pascal, puis le programme reprend.

<ul>
<li><b>Fenêtre Amiga</b> : une fenêtre de Presentation Manager, avec les menus Fichier (disquette DF0: : insérer une image .ADF, éjecter, nouvelle disquette vierge), Machine (réinitialiser, pause, résolution du Workbench, processeur 68000 ou 68020, mémoire Chip et Fast, PAL ou NTSC, vitesse), Options (manette, pavé numérique comme manette, son, filtre audio) et Aide. Sur un bureau de 640 × 480, l'image est réduite en hauteur pour que la barre de titre reste visible.</li>
<li><b>Amiga plein écran</b> (<code>AMIGA /FS</code>) : sa propre session, en VESA 640 × 480 en 256 couleurs, ou en VGA avec <code>/VGA</code>. Ctrl+Échap revient au bureau d'OS2-Zero.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : objets Fenêtre Amiga et Amiga plein écran du dossier Système OS2-Zero" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/AMIGA_DOSSIER.png" />

Le **Workbench** est en français : disques Workbench (DH0:, le répertoire <code>C:\AMIGA</code>), Ram Disk et DF0:, tiroirs, double clic, glisser-déposer, menus Workbench, Fenêtre, Icônes et Outils au bouton droit de la souris, Informations, corbeille. Un double clic sur un programme l'exécute **dans** la fenêtre ou dans le plein écran Amiga.

<img width="640" height="480" alt="OS2-Zero : tiroir Demos du Workbench de l'Amiga" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/AMIGA_TIROIR.png" />
<img width="640" height="480" alt="OS2-Zero : programme Bonjour (68000, assemblé par Asm) lancé par double clic" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/AMIGA_PROGRAMME.png" />

L'**AmigaShell** (System → Shell, ou Outils → AmigaShell) offre les commandes du tiroir C : Dir, List, Copy, Delete, Rename, MakeDir, Type, Echo, Info, Version, Assign, Path, Avail, Date, Protect, Search, Sort, Eval, Format, Run, NewShell, Execute, Alias, If/Else/EndIf dans les scripts, redirections, et **Asm**, un assembleur 68000 qui écrit de vrais fichiers HUNK (les programmes du tiroir Demos en sont faits).

<img width="640" height="480" alt="OS2-Zero : AmigaShell (List, Info, Version)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/AMIGA_SHELL.png" />
<img width="640" height="480" alt="OS2-Zero : menu Outils du Workbench (bouton droit de la souris)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/AMIGA_MENU.png" />

Programmes intégrés : les treize éditeurs de Prefs (Time, Palette, ScreenMode, Locale, Pointer, WBPattern, Input, Font, Sound, Serial, Printer, IControl, Overscan), Clock, Calculator, NotePad (et Ed), More, MultiView (texte, images IFF ILBM dont HAM, sons IFF 8SVX), IconEdit, Mémoire, KeyShow, Joystick, Format et DiskCopy.

<img width="640" height="480" alt="OS2-Zero : tiroir Prefs du Workbench (éditeurs de préférences)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/AMIGA_PREFS_TIROIR.png" />
<img width="640" height="480" alt="OS2-Zero : éditeur de préférences Heure de l'Amiga" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/AMIGA_PREFS.png" />
<img width="640" height="480" alt="OS2-Zero : MultiView affiche une image IFF en HAM" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/AMIGA_MULTIVIEW.png" />

La **manette** (GAMEPAD.DLL) sert de manette du port 2 de l'Amiga ; sans manette, le pavé numérique la remplace (Options → Pavé numérique comme manette : 8, 4, 6, 2 et 0 pour le tir). Le jeu Serpent du tiroir Demos s'y joue.

<img width="640" height="480" alt="OS2-Zero : jeu Serpent (68000) joué au pavé numérique" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/AMIGA_SERPENT.png" />
<img width="640" height="480" alt="OS2-Zero : Amiga plein écran (Utilities, Horloge, Calculatrice)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/AMIGA_PLEINECRAN.png" />

Ligne de commande : <code>AMIGA</code> (fenêtre), <code>AMIGA /FS</code> (plein écran, <code>/VGA</code> pour le VGA 16 couleurs), <code>AMIGA disque.adf</code> (image dans DF0:), <code>AMIGA /TEST commande</code> (exécute une commande de l'AmigaShell et écrit sa sortie sur COM1), <code>AMIGA /ASM source destination</code> (assembleur sans interface). Les exemples (Bonjour, Dessin, Serpent et leurs sources, Paysage.ilbm, Melodie.8svx) sont dans <code>C:\AMIGA</code> ; <code>AMIGA.IDX</code> donne leurs noms longs de l'Amiga. Aucune ROM, aucun logo ni texte protégé : polices, icônes et dessins sont des réalisations propres. Le programme reprend des idées des dépôts AMIGADOS-0 et AMIGA-TOOLS de l'auteur ; son frontal est adapté de l'Atari ST.

Limites connues : sur un bureau de 640 × 480, la fenêtre montre l'image un peu réduite en hauteur (environ 430 rangées au lieu de 480 ; en entrelacé et en Productivité, quelques rangées sont sautées) ; le plein écran n'est pas réduit. ARexx n'est pas fourni (RexxMast le signale). <code>If</code> / <code>EndIf</code> ne marchent que dans un script, pas tapés dans le Shell. Le pavé numérique comme manette est désactivé par défaut (menu Options).

**Corrigé (quitter l'Amiga)** : en plein écran, rien ne permettait de terminer l'Amiga (il fallait Ctrl+Alt+Suppr). Maintenant, trois moyens terminent l'Amiga, en fenêtre comme en plein écran : le menu **Workbench → Quitter...** (après la question « Voulez-vous vraiment quitter l'Amiga ? »), la commande **Quit** tapée dans l'AmigaShell (dans un script, Quit garde son rôle d'AmigaDOS : il termine le script avec son code de retour) et **Alt+F4**. En plein écran, la session se ferme et le bureau d'OS2-Zero revient ; Ctrl+Échap, lui, revient au bureau sans arrêter l'Amiga.

<img width="640" height="480" alt="OS2-Zero : Amiga plein écran, Workbench -> Quitter..." src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/AMIGA_QUITTER.png" />

**Nouveau (programmes de l'Amiga ouverts depuis OS2-Zero)** : un double clic sur un programme de l'Amiga (<b>.HNK</b>, exécutable « hunk ») dans l'<a href="Applications-principales#explorateur-os2-zero-explorerpas">Explorateur OS2-Zero</a>, dans un dossier de lecteur du bureau ou dans North Commander (Entrée) ouvre l'émulateur Amiga en fenêtre : le Workbench démarre, puis le programme se lance tout seul, comme après un double clic sur son icône dans le Workbench. Avant, l'Explorateur répondait « Aucune application n'est associée à ce fichier ». La commande <code>AMIGA programme.HNK</code> fait la même chose. Le disque Workbench est le répertoire <code>C:\AMIGA</code> : un programme qui s'y trouve est lancé sous son nom de l'Amiga (AMIGA.IDX : BONJOUR.HNK devient <code>Workbench:Demos/Bonjour</code>) ; un programme rangé ailleurs y est d'abord copié, avec les fichiers de même nom, car l'Amiga ne voit pas les autres disques d'OS2-Zero. L'Explorateur affiche ces fichiers comme « Programme Amiga ». Lancé du Workbench, Bonjour ouvre sa fenêtre CON: pendant trois secondes puis la referme, comme il le ferait sur un vrai Amiga ; Dessin et Serpent restent ouverts.

Essayé dans OS2-Zero (QEMU) : l'Explorateur ouvert dans <code>C:\AMIGA</code>, DESSIN.HNK choisi puis ouvert (Entrée, le même chemin que le double clic) : l'émulateur démarre et ouvre la fenêtre Dessin ; North Commander dans <code>C:\AMIGA</code>, Entrée sur SERPENT.HNK : le jeu du serpent démarre ; <code>AMIGA C:\AMIGA\BONJOUR.HNK</code> lance <code>Workbench:Demos/Bonjour</code> (trace sur la console série).

<img width="640" height="480" alt="DESSIN.HNK ouvert depuis l'Explorateur : l'émulateur Amiga démarre le Workbench et lance le programme" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/AMIGA_HNK.png" />
<img width="640" height="480" alt="North Commander : Entrée sur SERPENT.HNK lance le jeu dans l'émulateur Amiga" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NC_HNK.png" />

**Corrigé (touches en plein écran)** : en plein écran (<code>AMIGA /FS</code>), une touche pouvait rester enfoncée pour l'Amiga, comme dans l'Atari ST, parce que son relâchement se perdait dans le noyau. Le noyau range maintenant les relâchements selon le mode du clavier de la session au premier plan. Détails et essai : [Atari ST](#atari-st-appsataristpas), « Corrigé (touches en plein écran) ».

**Nouveau (aide /?)** : <code>AMIGA /?</code> (aussi <code>/H</code>, <code>-h</code>, <code>-?</code>, <code>/HELP</code>, <code>--help</code>) affiche la syntaxe et les paramètres : <code>/FS</code>, <code>/VGA</code>, l'image de disquette <code>.ADF</code> (DF0:), un programme <code>.HNK</code> (copié au besoin dans <code>C:\AMIGA</code>, le disque DH0:), <code>/ASM source destination</code> (assembleur 68000) et <code>/TEST</code>, ainsi que les trois façons de quitter. Avant, <code>/?</code> était ignoré et l'émulateur démarrait. Essayé dans une Fenêtre OS/2 (QEMU), avec <code>AMIGA -h</code> :

<img width="640" height="480" alt="AMIGA -h dans une Fenêtre OS/2 : syntaxe et paramètres de l'émulateur Amiga" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/AMIGA_AIDE.png" />

**Nouveau (optimiseur d'OS2PC, émulation plus rapide)** : l'émulateur Amiga était très lent. AMIGA.PAS est maintenant compilé avec <code>{$OPTIMIZATION REGVAR,PEEPHOLE}</code> (voir [Construction](Construction#os2pc--optimiseur-optimization-regvar-et-directive-register-nouveau)) : les variables de 32 bits les plus employées des boucles vont dans ESI, EDI et EBX ; les routines appelées à chaque instruction du 68000 (accès à la mémoire <code>MRB</code>...<code>MWL</code>, registres des puces <code>ChipW</code>, adressage <code>CalcEA</code>/<code>LoadEA</code>/<code>StoreEA</code>, unité arithmétique <code>DoAdd</code>, <code>DoSub</code>, <code>DoCmp</code>...) sont déclarées <code>Register</code> ; la lecture des instructions (<code>Fetch16</code>) lit directement un mot pair de la mémoire Chip ou Fast, sans appeler <code>MRW</code>. OS2PC a aussi reçu de nouvelles optimisations à lucarne (constantes et variables lues directement par l'opération, affectations sans <code>LEA</code>/<code>PUSH</code>/<code>POP</code>, <code>Inc</code>/<code>Dec</code> plus courts). Le programme passe de 1 270 272 à 1 059 840 octets (−17 %).

Mesuré dans OS2-Zero (QEMU en mode déterministe <code>-icount shift=1</code>, pour que la mesure ne dépende pas de la charge de l'ordinateur hôte) :

<ul>
<li>un programme 68000 de 3 000 000 de tours de boucle (845 trames) : <b>24 290 → 15 140 ms (−38 %, 1,6 fois plus rapide)</b> ;</li>
<li>le Workbench au repos (500 trames, <code>AMIGA /TEST</code>) : <b>135 → 200 trames par seconde (+48 %)</b>.</li>
</ul>

<code>AMIGA /TEST</code> affiche maintenant la durée sur COM1 (<code>AMIGA /TEST : 500 trames en N ms (X trames/s)</code>, et pour une commande lancée par <code>/TEST</code>, le nombre de trames et les millisecondes qu'elle a prises). La Fenêtre Amiga, réglée à la vitesse Maximale (Machine → Vitesse), affiche environ 250 images par seconde au Workbench :

<img width="640" height="480" alt="Fenêtre Amiga à la vitesse Maximale : 256 images par seconde au Workbench avec l'émulateur optimisé" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/AMIGA_RAPIDE.png" />

## Émulateur C64 (APPS/C64.PAS)

<img width="640" height="480" alt="OS2-Zero : Fenêtre C64, DEMO.PRG (compilé par OS2PC -CC64ROM) : bandes de couleur dans la bordure et une balle en sprite" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/C64_FENETRE.png" />

**C64.EXE** (source [`APPS/C64.PAS`](https://github.com/gladir/OS2-0/blob/main/APPS/C64.PAS), un seul fichier) émule le C64, l'ordinateur 8 bits de 1982. Il ne démarre pas sur la ROM d'origine, mais sur une **ROM maison écrite en Pascal** : [`APPS/C64ROM.PAS`](https://github.com/gladir/OS2-0/blob/main/APPS/C64ROM.PAS), compilée en code 6502 natif par la nouvelle option <code>-CC64ROM</code> d'OS2PC (voir [Construction](Construction#os2pc--cible-6502-native--cc64rom-et-rom-maison-du-c64-nouveau)) en <code>C:\C64ROM.BIN</code>. Au démarrage :

<pre>
    **** OS2-ZERO 64 BASIC V2 ****

 64K RAM  38911 OCTETS BASIC LIBRES

READY.
</pre>

Deux objets du dossier Système OS2-Zero :

<ul>
<li><b>Fenêtre C64</b> : une fenêtre de Presentation Manager (image en mémoire recopiée par <code>GpiDrawBits</code>, en 16 couleurs tramées sur un bureau VGA), avec une ligne d'état (marche ou pause, programme, son, lecteur 8) et les menus <b>Fichier</b> (Ouvrir un programme... Ctrl+O, Éjecter la disquette .D64, Nouvelle image .D64..., Protéger la disquette en écriture, Taper le texte du presse-papiers Maj+Inser, Charger une autre ROM..., ROM maison d'OS2-Zero, Réinitialiser, Quitter), <b>Machine</b> (Pause, Réinitialisation, Mise sous tension, Touche RESTORE, Vitesse : Normale, Double, Maximale ; Vidéo : PAL ou NTSC ; Plein écran Alt+Entrée), <b>Options</b> (Clavier positionnel ou symbolique ; Manette : aucune, pavé numérique sur le port 2 ou sur le port 1 ; Son ; Taille de l'image) et <b>Aide</b> (Utilisation, Touches, À propos).</li>
<li><b>C64 plein écran</b> (<code>C64 /FS</code>) : sa propre session, en VESA 640 × 480 en 256 couleurs (sinon VGA 320 × 200, la partie utile de l'écran). <b>F12</b> la termine ; Ctrl+Échap revient au bureau.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : objets Fenêtre C64 et C64 plein écran du dossier Système OS2-Zero" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/C64_DOSSIER.png" />
<img width="640" height="480" alt="OS2-Zero : menu Machine de la Fenêtre C64" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/C64_MENU.png" />

**La machine émulée.** Le processeur **6510** (les 151 instructions officielles, les instructions non documentées LAX, SAX, DCP, ISC, SLO, RLA, SRE, RRA, ANC, ALR, ARR, SBX, LAS, SHA, SHX, SHY, TAS..., le mode décimal, le nombre de cycles de chaque instruction, IRQ et NMI) et son port <code>$00</code>/<code>$01</code> qui choisit la mémoire vue (BASIC, KERNAL, caractères, entrées-sorties ou toute la RAM) ; le **VIC-II**, ligne par ligne (PAL : 312 lignes de 63 cycles, NTSC : 263 lignes de 65 cycles), avec le texte, le texte multicolore, la couleur de fond étendue, l'image haute résolution et multicolore, la bordure (24 ou 25 lignes, 38 ou 40 colonnes), le défilement fin, les banques du VIC, les lignes chargées (cycles volés au processeur), les huit sprites (agrandis, multicolores, priorité, collisions) et les interruptions de ligne et de collisions ; les deux **CIA** (clavier en matrice 8 × 8, manettes, minuteries A et B, horloge TOD, IRQ et NMI) ; le **SID** (trois voix, triangle, dent de scie, impulsion et bruit, synchronisation, modulation en anneau, enveloppes ADSR, volume, oscillateur 3 lisible), dont le son sort par MDM.DLL comme celui de l'émulateur NES. Le filtre du SID n'est pas imité.

**La ROM maison.** Le KERNAL garde la table de sauts officielle (<code>$FF81</code>-<code>$FFF3</code> : CHROUT, CHRIN, GETIN, OPEN, LOAD, SAVE, PLOT...), les vecteurs et les variables aux adresses du C64 : les programmes qui l'appellent ou qui lisent <code>$C5</code>, <code>$D3</code>, <code>$0277</code>... fonctionnent. L'éditeur d'écran est plein écran (lignes logiques de 80 caractères, mode guillemets, insertion, couleurs, vidéo inverse, majuscules et minuscules). Le BASIC est compatible avec le BASIC V2 : programme rangé à <code>$0801</code> au format du C64 (un programme BASIC du C64 s'y charge, s'y liste et s'y lance), END, FOR/NEXT/STEP, DATA, INPUT, INPUT#, DIM, READ, LET, GOTO, RUN, IF/THEN, RESTORE, GOSUB/RETURN, REM, STOP, ON, WAIT, LOAD, SAVE, VERIFY, DEF FN, POKE, PRINT, PRINT#, CONT, LIST, CLR, CMD, SYS, OPEN, CLOSE, GET, GET#, NEW ; variables réelles, entières (<code>%</code>) et chaînes (<code>$</code>), tableaux à plusieurs dimensions, TI, TI$, ST ; fonctions SGN, INT, ABS, USR, FRE, POS, SQR, RND, LOG, EXP, COS, SIN, TAN, ATN, PEEK, LEN, STR$, VAL, ASC, CHR$, LEFT$, RIGHT$, MID$, TAB(, SPC( ; messages d'erreur du BASIC V2 (<code>?SYNTAX  ERROR</code>, <code>?DIVISION BY ZERO  ERROR</code>...), BREAK IN, ramasse-miettes des chaînes.

<img width="640" height="480" alt="OS2-Zero : PREMIERS.BAS (nombres premiers) ouvert par Fichier -> Ouvrir et exécuté par la ROM maison" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/C64_BASIC.png" />

**Programmes et disquettes.** Fichier → Ouvrir un programme (Ctrl+O), la ligne de commande (<code>C64 fichier</code>), un double clic sur un fichier <b>.D64</b> ou <b>.T64</b> (bureau, [Explorateur](Applications-principales#explorateur-os2-zero-explorerpas), North Commander) ou un fichier déposé sur l'objet Fenêtre C64 (ou C64 plein écran) :

<ul>
<li><b>.PRG</b> : chargé à son adresse, puis RUN (programme BASIC) ou SYS (langage machine) ;</li>
<li><b>.D64</b> : image de disquette placée dans le lecteur 8 (lue et écrite, voir plus bas), puis <code>LOAD"*",8,1</code> et <code>RUN</code> ; Fichier → Éjecter la disquette rend le lecteur au répertoire (la ligne d'état affiche alors <code>8 : C:\C64</code> au lieu du nom de l'image) ;</li>
<li><b>.T64</b> : le premier programme de la bande ;</li>
<li><b>.BAS</b> : listing BASIC en texte, tapé au clavier (NEW, les lignes, RUN).</li>
</ul>

Les <b>.PRG</b> restent associés à l'Atari ST (même extension) : on les ouvre par le menu Fichier ou par un dépôt sur l'objet. Le **lecteur 8** (et 9 à 11) est le répertoire <code>C:\C64</code> : <code>LOAD"$",8</code> en donne le catalogue (avec les jokers <code>*</code> et <code>?</code>), <code>LOAD"NOM",8</code> lit <code>NOM.PRG</code> (ou <code>NOM.SEQ</code>), <code>SAVE"NOM",8</code> l'écrit, <code>OPEN 1,8,2,"NOM,S,W"</code> ouvre un fichier séquentiel, le canal 15 accepte <code>S:NOM</code> (effacer). L'imprimante (4) écrit <code>C:\C64\IMPRIM.TXT</code>.

<img width="640" height="480" alt="OS2-Zero : boîte Ouvrir un programme de l'émulateur C64 (.PRG, .D64, .T64, .BAS)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/C64_OUVRIR.png" />
<img width="640" height="480" alt="OS2-Zero : JEUX.D64 ouvert par un double clic dans le dossier du lecteur A: ; LOAD&quot;$&quot;,8 et LIST donnent le catalogue de la disquette" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/C64_D64.png" />
<img width="640" height="480" alt="OS2-Zero : C64 plein écran : LOAD&quot;$&quot;,8 puis LIST donne le catalogue du lecteur 8 (C:\C64)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/C64_PLEIN.png" />

**Clavier.** <b>Symbolique</b> (par défaut) : on tape les caractères du PC (Maj+lettre donne le caractère graphique, comme sur le C64) ; <b>positionnel</b> : chaque touche du PC prend la place de celle du C64 (lue par le moniteur du clavier du noyau, avec ses relâchements ; une touche frappée vite est tenue trois images pour que le KERNAL la voie). Échap = RUN/STOP, Origine = CLR/HOME, Retour arrière = DEL, Inser = INST, flèches = curseur, F1 à F8, Page préc. = RESTORE, Tab = CTRL, Ctrl = touche Commodore, Fin = £. <b>Manette</b> : pavé numérique (8 2 4 6, 7 9 1 3 en diagonale, 0 ou 5 = tir) sur le port 2 ou le port 1. <b>Maj+Inser</b> tape le texte du presse-papiers d'OS2-Zero dans le C64 (un listing copié d'ailleurs, par exemple).

**Une autre ROM.** Fichier → Charger une autre ROM... accepte une image de 20 480 octets (BASIC, KERNAL et caractères à la suite) ou de 16 384 octets (BASIC et KERNAL : la police de la ROM maison reste). Ces ROM ne sont pas fournies. Le choix est gardé dans OS2.INI (application <code>C64</code>, avec la vitesse, la vidéo, le clavier, la manette, le son, la taille et la position) ; Fichier → ROM maison d'OS2-Zero y revient. Avec une telle ROM, LOAD et SAVE sur les unités 8 à 11 sont pris au vol à l'entrée des routines LOAD et SAVE du KERNAL (<code>$F4A5</code>, <code>$F5ED</code>) et servis par le même lecteur ; faute de ROM d'origine, ce chemin n'a pas été essayé.

**L'interface de l'hôte.** La ROM maison parle à l'émulateur par des registres de la zone d'extension (vide sur un C64 sans cartouche) : <code>$DF00</code> commande (1 LOAD, 2 VERIFY, 3 SAVE, 4 OPEN, 5 CLOSE, 6 CHKIN, 7 CHKOUT, 8 CLRCHN), <code>$DF01</code> résultat, <code>$DF02</code>/<code>$DF03</code> adresse, <code>$DF04</code>/<code>$DF05</code> fin, <code>$DF06</code> adresse secondaire, <code>$DF07</code> unité, <code>$DF08</code> longueur du nom, <code>$DF09</code>/<code>$DF0A</code> adresse du nom, <code>$DF0B</code> fichier logique, <code>$DF0C</code> octet lu ou écrit, <code>$DF0D</code> état (ST), <code>$DF0E</code> banque du BASIC, <code>$DF0F</code> signature <code>'Z'</code>. Elle a aussi une mémoire privée en <code>$DE00</code>-<code>$DEFF</code> et <code>$DF10</code>-<code>$DFFC</code>.

**Exemples** (<code>IMAGE/C64</code>, copiés dans <code>C:\C64</code>) : <b>BONJOUR.PRG</b> (source BONJOUR.PAS, compilé par <code>OS2PC -CC64</code>), <b>DEMO.PRG</b> (source DEMO.PAS, compilé par <code>OS2PC -CC64ROM</code> : texte en couleurs par CHROUT, bandes de couleur qui suivent le balayage dans la bordure, une balle en sprite qui rebondit ; une touche revient au BASIC), <b>PREMIERS.BAS</b>, <b>COULEURS.BAS</b> (couleurs du texte et de la bordure) et <b>GAMME.BAS</b> (une gamme sur la voix 1 du SID).

<img width="640" height="480" alt="OS2-Zero : boîte À propos de l'émulateur C64" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/C64_APROPOS.png" />

**Nouveau (demande 151) : écriture des images .D64.** Une image .D64 mise dans le lecteur 8 (à 11) se lit et s'écrit comme une disquette du 1541 :

<ul>
<li><code>SAVE"NOM",8</code> (programme PRG ; <code>SAVE"@0:NOM",8</code> remplace), <code>OPEN 2,8,2,"NOM,S,W"</code> puis <code>PRINT#2</code> et <code>CLOSE 2</code> (fichier séquentiel ; <code>,P,W</code> et <code>,U,W</code> pour PRG et USR), <code>,A</code> pour ajouter à la fin d'un fichier ;</li>
<li>canal 15 (<code>OPEN 15,8,15,"commande"</code> ou <code>PRINT#15,"commande"</code>) : <code>S:NOM1,NOM2</code> efface (jokers <code>*</code> et <code>?</code> ; les blocs reviennent à la BAM ; message <code>01, FILES SCRATCHED,nn,00</code>), <code>R:NOUVEAU=ANCIEN</code> renomme, <code>C:COPIE=NOM</code> copie, <code>N:NOM,ID</code> formate (BAM et répertoire neufs ; <code>N:NOM</code> sans identificateur ne vide que le répertoire et la BAM, comme le 1541), <code>V</code> refait la BAM d'après le répertoire et efface les fichiers non fermés, <code>I</code>, <code>UJ</code> (message <code>73,OS2-ZERO DOS V2.6 1541</code>) ;</li>
<li>le message du lecteur se lit une fois sur le canal 15 (<code>INPUT#15,E,E$,T,S</code>), puis redevient <code>00, OK,00,00</code> : <b>26 WRITE PROTECT ON</b>, <b>62 FILE NOT FOUND</b>, <b>63 FILE EXISTS</b>, <b>72 DISK FULL</b> (plus assez de blocs, ou 144 fichiers), 25 WRITE ERROR, 30 à 34 SYNTAX ERROR. Comme sur le C64, ces erreurs n'arrêtent pas le programme : le BASIC continue, l'erreur se lit sur le canal 15 et la ligne d'état de la fenêtre l'affiche (à la place du voyant du lecteur qui clignote).</li>
</ul>

Le format est celui du DOS du 1541 : BAM en piste 18 secteur 0, répertoire en 18/1 puis de 3 en 3 sur la piste 18 (8 entrées par secteur), premier secteur d'un fichier sur la piste la plus proche du répertoire (17, 19, 16, 20...), les suivants à 10 secteurs d'écart, puis sur les pistes voisines en s'éloignant du répertoire ; chaînage piste/secteur, nombre de blocs dans le répertoire, 664 blocs libres sur une image vide. Images de 35 pistes (174 848 octets, ou 175 531 avec les octets d'erreur, gardés tels quels et remis à « pas d'erreur » par un formatage complet) et de 40 pistes (196 608 et 197 376 octets ; pistes 36 à 40 dans la BAM en <code>$C0</code>, comme SpeedDOS : 749 blocs libres après <code>N:</code>). Chaque fichier est écrit à sa fermeture (et chaque commande dès qu'elle est faite) ; l'image entière est alors recopiée dans le fichier de l'hôte, d'abord dans un fichier temporaire (<code>NOM.D6$</code>) qui remplace ensuite l'image : un arrêt d'OS2-Zero ne laisse pas d'image à moitié écrite.

Fichier → <b>Nouvelle image .D64...</b> crée une image vide de 35 pistes formatée (le nom du disque est celui du fichier, identificateur <code>01</code>) et la met dans le lecteur 8 ; <b>Protéger la disquette en écriture</b> (case à cocher) fait répondre <code>26,WRITE PROTECT ON</code> à toute écriture. Une image que l'hôte ne laisse pas modifier (CD-ROM, disquette A:, fichier en lecture seule) est protégée d'office : la case est cochée et grisée. Le dossier <code>C:\C64</code> (sans image) répond maintenant aussi <code>63 FILE EXISTS</code> à un <code>SAVE</code> sur un nom pris (<code>@0:</code> pour remplacer), et <code>R:</code> et <code>C:</code> y renomment et copient ; <code>N:</code> n'y efface rien.

La ROM maison remet ST à zéro à l'ouverture d'un fichier et au début de chaque échange avec le lecteur (CHKIN, CHKOUT), comme le KERNAL d'origine : une boucle <code>GET#</code> ... <code>IF ST=0</code> qui suit une lecture du canal 15 ne s'arrête plus au premier caractère.

<img width="640" height="480" alt="OS2-Zero : boîte Nouvelle image .D64 de l'émulateur C64 (bouton Créer)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/C64_D64NOUVELLE.png" />
<img width="640" height="480" alt="OS2-Zero : image MESDOCS.D64 neuve : SAVE d'un programme, fichier séquentiel écrit par OPEN ...,S,W, puis LOAD&quot;$&quot;,8 et LIST" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/C64_D64ECRITE.png" />
<img width="640" height="480" alt="OS2-Zero : image JEUX.D64 de la disquette A: (que l'hôte n'écrit pas) : SAVE répond WRITE PROTECT, la case Protéger la disquette en écriture est cochée et grisée" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/C64_D64PROTEGE.png" />

<b>Vérification.</b> <code>C64 /TEST</code> essaie maintenant aussi, sur une image de 35 pistes puis sur une de 40 pistes créées dans <code>C:\C64</code> : le formatage (<code>N:</code>), les blocs libres (664 ou 749), SAVE et LOAD, un fichier SEQ écrit, complété (<code>,A</code>) et relu, SAVE sur un nom pris (63), l'effacement (<code>S:</code>), le renommage (<code>R:</code>), la validation (<code>V</code>), le disque plein (72) et la protection en écriture (26, image inchangée) ; après chaque étape, l'analyseur de l'émulateur (<code>D64Check</code> : répertoire, chaînes de secteurs, nombre de blocs, BAM) contrôle l'image et la compare au fichier relu sur le disque. Dans QEMU : « 40 réussis, 0 échecs ». Hors d'OS2-Zero, les images écrites par le banc d'essai Free Pascal ont été relues par c1541 de VICE (catalogue, <code>validate</code> sans changement de la BAM, fichiers extraits identiques) et par un vérificateur indépendant ; pour les mêmes fichiers, les chaînes de secteurs et les secteurs de la BAM et du répertoire sont ceux que donne c1541. L'image MESDOCS.D64 écrite dans OS2-Zero a été retrouvée dans la mémoire de la machine QEMU (<code>pmemsave</code>) : c1541 la lit sans erreur et en extrait les deux fichiers.

**Ligne de commande** : <code>C64</code> (fenêtre), <code>C64 fichier</code> (.PRG, .D64, .T64, .BAS), <code>C64 /FS [fichier]</code> (plein écran), <code>C64 /?</code> (syntaxe), <code>C64 /TEST [programme.prg]</code> : sans fenêtre, sur COM1, démarre la ROM maison, vérifie l'écran d'accueil et READY., tape des programmes BASIC (calcul, chaînes, tableaux, GOSUB), lance <code>C:\C64\BONJOUR.PRG</code> et <code>C:\C64\DEMO.PRG</code> et vérifie ce qu'ils affichent, puis SAVE, <code>LOAD"$",8</code> et LOAD sur le lecteur 8, et (nouveau) l'écriture des images .D64 de 35 et 40 pistes (voir plus haut). Sous Linux, le même source se compile avec Free Pascal (<code>fpc -Mtp -O1 APPS/C64.PAS</code>) en un banc d'essai en mode texte (écran du C64 affiché en ASCII, image PPM, son brut).

Essayé dans OS2-Zero (QEMU, sans accélération) : <code>C64 /TEST</code> donne « 40 réussis, 0 échecs » (12 essais avant la demande 151) (100 images par seconde environ pour 50 attendues) ; la Fenêtre C64 et le plein écran ouverts depuis le dossier Système OS2-Zero ; DEMO.PRG, PREMIERS.BAS et une image .D64 (deux programmes) ouverts par la ligne de commande, par Fichier → Ouvrir et (pour la .D64) par un double clic dans le dossier du lecteur A: ; <code>C64 /?</code> ; <code>LOAD"$",8</code> et <code>LIST</code> sur le répertoire et sur la disquette ; clavier symbolique et positionnel, menus, boîte À propos, texte du presse-papiers tapé par Maj+Inser (<code>PRINT 99*3</code> donne 297) ; F12 termine le plein écran. Dans OS2-Zero, OS2PC.EXE compile aussi la ROM (<code>OS2PC -CC64ROM C64ROM.PAS</code>) et DEMO.PAS : fichiers identiques à ceux de la construction (COMP). Pas encore essayés : le dépôt d'un fichier sur l'objet, le double clic dans l'Explorateur et dans North Commander.

Limites connues : pas de filtre du SID ; pas de lecteur 1541 émulé au niveau du matériel (le lecteur est servi par l'hôte : les programmes qui chargent un code dans le lecteur ne marchent pas) ; pas de cartouches ni de .TAP ; le rendu du VIC est fait ligne par ligne (pas au cycle près) ; les ROM d'origine ne sont pas fournies et n'ont pas été essayées.

## Apple II (APPS/APPLE2.PAS)

<img width="640" height="480" alt="OS2-Zero : Fenêtre Apple II : programme BASIC (carrés et racines carrées) puis LIST" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/APPLE2_FENETRE.png" />

**APPLE2.EXE** (source [`APPS/APPLE2.PAS`](https://github.com/gladir/OS2-0/blob/main/APPS/APPLE2.PAS), un seul fichier) émule un Apple II+ de 48 Ko avec carte langage (64 Ko de RAM en tout). Il ne demande **aucune ROM d'Apple** : sa ROM, `C:\APPLE2\OS2ZERO.ROM`, est une **ROM maison écrite en Pascal** ([`APPS/APPLEROM.PAS`](https://github.com/gladir/OS2-0/blob/main/APPS/APPLEROM.PAS)) et compilée par OS2PC en code 6502 (option <code>-CAPPLEIIROM</code>, voir [Construction](Construction#os2pc--compilateur-pascal---6502-pour-lapple-ii-r65-nouveau)). À la mise sous tension, l'écran affiche « OS2-ZERO ][ » puis l'invite `]` du BASIC.

La ROM maison (14 Ko depuis la demande 153 : de $C800 à $FFFF, 12 482 octets utilisés ; 12 Ko de $D000 à $FFFF auparavant) est compatible avec celle de l'Apple II+ :
<ul>
<li><b>Moniteur</b> : les points d'entrée officiels sont à leur adresse (COUT $FDED, RDKEY $FD0C, GETLN $FD6A, HOME $FC58, VTAB $FC22, PLOT $F800, HLINE, VLINE, SCRN, PRBYTE, BELL, WAIT, SETTXT, SETGR, SETINV, SETNORM, RESET $FA62, MON $FF65, MONZ $FF69, vecteurs $FFFA-$FFFF...), avec la même page zéro (WNDLFT ... CV, BASL, INVFLG, CSWL, KSWL, A1L...) et la même page 3 ($3F0 BRK, $3F2 RESET, $3F5 &amp;, $3F8 Ctrl-Y, $3FB NMI, $3FE IRQ). Le moniteur interactif (`CALL -151`, invite `*`) connaît l'examen d'un octet ou d'une zone (`300`, `300.32F`, Retour seul pour la suite), le dépôt (`300:A9 C1 20 ED FD 60`), `G` (lancer), `M` (copier), Ctrl-E (registres), Ctrl-Y, Ctrl-C et Ctrl-B (retour au BASIC). Faute de place, il n'y a ni désassembleur (`L`), ni mini-assembleur, ni cassette.</li>
<li><b>BASIC compatible Applesoft</b> : mêmes jetons ($80-$EA), lignes rangées comme Applesoft à partir de $0801, mêmes pointeurs de la page zéro (TXTTAB $67, VARTAB $69, MEMSIZ $73, TXTPTR $B8 avec CHRGET en $B1...), variables au même format, nombres en virgule flottante de 5 octets (9 chiffres), mêmes messages d'erreur (`?SYNTAX ERROR`, `?DIVISION BY ZERO ERROR`...). Instructions : NEW, LIST, RUN, CONT, END, STOP, LET, PRINT (avec `;` `,` TAB( SPC(), INPUT, GET, IF ... THEN, GOTO, GOSUB, RETURN, POP, ON ... GOTO/GOSUB, FOR ... TO ... STEP, NEXT, DIM, DATA, READ, RESTORE, REM, DEF FN, CLEAR, DEL, HOME, HTAB, VTAB, TEXT, INVERSE, NORMAL, FLASH, GR, COLOR=, PLOT, HLIN, VLIN, HGR, HGR2, HCOLOR=, HPLOT ... TO, POKE, CALL, PR#, IN#, HIMEM:, LOMEM:, SPEED=, ONERR GOTO, RESUME, WAIT, &amp;, TRACE, NOTRACE, LOAD et SAVE ; fonctions ABS, SGN, INT, SQR, RND, LOG, EXP, SIN, COS, TAN, ATN, PEEK, FRE, POS, PDL, SCRN(, USR, LEN, ASC, VAL, STR$, CHR$, LEFT$, RIGHT$, MID$, FN. Ctrl-C interrompt un programme (`BREAK IN 10`, puis CONT). DRAW, XDRAW, ROT=, SCALE= (tables de formes), SHLOAD, STORE et RECALL (cassette) sont reconnus mais sans effet.</li>
<li><b>LOAD NOM</b> et <b>SAVE NOM</b> passent par une carte de service propre à OS2-Zero (connecteur 7) : le programme est écrit et relu en texte, dans <code>C:\APPLE2\NOM.BAS</code>.</li>
<li>Les sous-programmes internes d'Applesoft ne sont pas tous aux mêmes adresses, mais depuis la demande 153 ceux qu'appellent <b>DOS 3.3</b> et <b>BASIC.SYSTEM de ProDOS</b> y sont (voir plus bas) : leurs commandes marchent comme avec la ROM d'origine.</li>
</ul>

L'émulateur reproduit :
<ul>
<li>le <b>6502</b> NMOS (toutes les instructions documentées, mode décimal, nombre de cycles exact, 1 MHz, 17 030 cycles par trame de 60 Hz ; vitesse double ou maximale au menu Machine) ;</li>
<li>le <b>clavier</b> ($C000, $C010 ; minuscules changées en majuscules, flèches, Échap, Ctrl+lettre, <b>F12 = Ctrl+Reset</b>) et le collage du presse-papiers (Fichier → Coller le presse-papiers), tapé à la cadence où le programme lit le clavier ;</li>
<li>la <b>vidéo</b> : texte 40 × 24 (inverse et clignotant, police maison), basse résolution 40 × 48 en 16 couleurs, haute résolution 280 × 192 en couleur (paires de points et bit 7 de chaque octet) ou monochrome vert ou blanc (menu Options), modes mixtes et pages 1 et 2 ; l'image fait 560 × 384 ;</li>
<li>le <b>haut-parleur</b> ($C030, au cycle près) joué par MDM.DLL ;</li>
<li>les <b>manettes</b> PDL(0) et PDL(1) et les deux boutons, par GAMEPAD.DLL ou par la souris dans la fenêtre ;</li>
<li>le <b>Disk II</b> dans le connecteur 6, deux lecteurs, images de 140 Ko <b>.DSK</b> et <b>.DO</b> (ordre des secteurs de DOS 3.3) et <b>.PO</b> (ordre de ProDOS), en lecture et en écriture. La piste sous la tête est convertie en quartets (champs d'adresse D5 AA 96 et de données D5 AA AD, codage 6 et 2) que le programme du 6502 lit et écrit par le registre du contrôleur, comme avec une vraie carte ; le moteur pas à pas (demi-pistes), le moteur et le choix du lecteur sont émulés, et une piste écrite est décodée de nouveau en secteurs puis enregistrée dans le fichier de l'image (toutes les 5 secondes et à l'éjection). L'amorce suit celle de la carte d'origine (secteur 0 en $0800, saut en $0801, secteurs suivants par $C65C), qui est le chemin des secteurs d'amorce de DOS 3.3 et de ProDOS. <b>Niveau de compatibilité</b> : depuis la demande 153, DOS 3.3 et ProDOS 2.4 (avec BASIC.SYSTEM) ont été essayés et marchent, avec la ROM maison comme avec une ROM d'origine (voir « Nouveau (demande 153) » plus bas) ; s'y ajoutent la disquette maison et les contrôles de <code>APPLE2 /TEST</code>. Les protections contre la copie (pistes non standard, minutage fin) ne sont pas reproduites ;</li>
<li>les <b>programmes</b> : <b>.BIN</b> (en-tête de 4 octets, adresse et longueur, comme BSAVE), chargés puis lancés ; <b>.BAS</b> (texte), tapés puis lancés par RUN ;</li>
<li>(demande 153) les images <b>.NIB</b>, <b>.WOZ</b> et <b>.2MG</b> dans le Disk II, et un <b>disque dur ProDOS</b> (.HDV) dans le connecteur 5 : voir plus bas.</li>
</ul>

Deux objets du dossier Système OS2-Zero, affichés si <code>C:\APPLE2.EXE</code> existe, avec des icônes propres à OS2-Zero (moniteur à l'invite verte, boîtier-clavier et lecteurs ; pas de logo) :
<ul>
<li><b>Fenêtre Apple II</b> : une fenêtre de Presentation Manager, avec les menus Fichier (ouvrir un programme ou une disquette, insérer une disquette dans le lecteur 1 ou 2, éjecter, charger une autre ROM, Ctrl+Reset, coller le presse-papiers, quitter), Machine (pause, réinitialisation, mise sous tension, vitesse), Options (couleur, monochrome vert ou blanc, son, manette) et Aide (touches, utilisation, à propos).</li>
<li><b>Apple II plein écran</b> (<code>APPLE2 /FS</code>) : sa propre session, en VESA 640 × 480 en 256 couleurs, ou en VGA 16 couleurs avec <code>/VGA</code>. Ctrl+Échap revient au bureau d'OS2-Zero, Ctrl+Fin quitte.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : objets Fenêtre Apple II et Apple II plein écran du dossier Système OS2-Zero" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/APPLE2_DOSSIER.png" />
<img width="640" height="480" alt="OS2-Zero : menu Fichier de la Fenêtre Apple II" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/APPLE2_MENU.png" />
<img width="640" height="480" alt="OS2-Zero : boîte Ouvrir un programme ou une disquette de la Fenêtre Apple II, dans C:\APPLE2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/APPLE2_OUVRIR.png" />
<img width="640" height="480" alt="OS2-Zero : SPIRALE.BAS en haute résolution (HGR, HPLOT) dans la Fenêtre Apple II" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/APPLE2_HGR.png" />
<img width="640" height="480" alt="OS2-Zero : la même spirale en monochrome vert (Options)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/APPLE2_MONO.png" />
<img width="640" height="480" alt="OS2-Zero : Apple II plein écran : COULEURS.BAS, les 16 couleurs de la basse résolution" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/APPLE2_PLEINECRAN.png" />

La ligne de commande : <code>APPLE2 [/FS [/VGA]] [/ROM:fichier] [fichier]</code>, où <i>fichier</i> est une disquette (.DSK, .DO, .PO, et depuis la demande 153 .NIB, .WOZ, .2MG : lecteur 1, puis démarrage), un disque dur ProDOS (.HDV : connecteur 5, puis démarrage), un binaire .BIN ou un programme .BAS ; <code>/ROM:</code> charge une autre ROM de 12 Ko (ou la fin d'une image de 16 ou 20 Ko) à la place de la ROM maison ; <code>APPLE2 /?</code> affiche l'aide. Le double clic sur une image .DSK, .DO ou .PO (et .NIB, .WOZ, .2MG, .HDV) dans l'Explorateur OS2-Zero ou Entrée dans North Commander l'ouvre dans l'émulateur. Les réglages (vitesse, couleurs, son, manette, ROM, répertoire, position de la fenêtre) sont gardés dans OS2.INI (application APPLE2).

Les exemples sont dans <code>C:\APPLE2</code> :
<table>
	<tr><th>Fichier</th><th>Contenu</th></tr>
	<tr><td>BONJOUR.BIN (BONJOUR.PAS)</td><td>Programme Pascal compilé par <code>OS2PC -CAPPLEIIBIN</code> : message, carrés de 1 à 10, somme.</td></tr>
	<tr><td>GAMME.BIN (GAMME.PAS)</td><td>Gamme jouée sur le haut-parleur ($C030), en Pascal avec une procédure en assembleur 6502.</td></tr>
	<tr><td>BARRES.BIN (BARRES.PAS)</td><td>Les 16 couleurs de la basse résolution, écrites directement en mémoire vidéo par un programme Pascal.</td></tr>
	<tr><td>BIENVENU.BAS, TABLES.BAS</td><td>Programmes BASIC (texte) : présentation, tables de multiplication.</td></tr>
	<tr><td>SPIRALE.BAS, COULEURS.BAS</td><td>Haute résolution (HGR, HPLOT) et basse résolution (GR, COLOR=, HLIN, VLIN, PLOT, SCRN).</td></tr>
	<tr><td>DEVINE.BAS</td><td>Jeu du nombre mystérieux (INPUT, RND, IF).</td></tr>
</table>

Essais faits dans OS2-Zero (QEMU) : <code>APPLE2 /TEST</code> (sortie sur COM1) passe ses 14 contrôles : invite du BASIC, programme FOR/PRINT/^, LIST, chaînes, binaire BONJOUR.BIN, moniteur (CALL -151, dépôt, examen, G), retour au BASIC par Ctrl+C, amorce d'une disquette maison par le Disk II, lecture d'une piste (16 champs d'adresse) et réécriture d'une piste par le registre (0 différence). La Fenêtre Apple II a été ouverte par la commande <code>APPLE2</code> dans une Fenêtre OS/2, avec un programme tapé au clavier, LOAD SPIRALE et RUN, le monochrome vert, la boîte Ouvrir (un programme .BAS, puis une disquette .DSK maison qui démarre) et la boîte À propos ; Apple II plein écran a été ouvert depuis son objet du dossier Système (LOAD COULEURS et RUN), et Ctrl+Fin revient au bureau. Ces essais ont fait corriger GR, qui ne quittait pas la haute résolution après un HGR (corrigé dans la ROM maison et vérifié ensuite sur le banc d'essai sous Linux). Les captures ci-dessus viennent de ces essais. N'ont pas été essayés : le son (QEMU sans sortie audio), la manette, le collage du presse-papiers, les associations de l'Explorateur et de North Commander. (De vraies disquettes DOS 3.3 et ProDOS l'ont été depuis, voir ci-dessous.)

### Nouveau (demande 153) : DOS 3.3 et ProDOS

<img width="640" height="480" alt="OS2-Zero : Fenêtre Apple II, ROM maison : DOS 3.3 (System Master), SAVE BONJOUR, CATALOG puis RUN BONJOUR" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/APPLE2_DOS33.png" />
<img width="640" height="480" alt="OS2-Zero : Fenêtre Apple II, ROM maison : ProDOS 2.4.3 et BASIC.SYSTEM, SAVE BONJOUR, CREATE ESSAIS, CAT puis RUN BONJOUR" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/APPLE2_PRODOS.png" />
<img width="640" height="480" alt="OS2-Zero : Fenêtre Apple II : ProDOS démarré du disque dur DISQUE.HDV (connecteur 5, 2048 blocs), CAT" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/APPLE2_HDV.png" />

L'émulateur fait maintenant tourner **DOS 3.3** et **ProDOS** (avec BASIC.SYSTEM), avec la ROM maison comme avec une ROM d'origine :
<ul>
<li><b>Points d'entrée d'Applesoft</b> appelés par DOS 3.3 (sa table de vecteurs en $9D56) et par BASIC.SYSTEM, ajoutés à la ROM maison à leur adresse d'origine : RESTART $D43C et $D43F, FIX.LINKS $D4F2 (après LOAD), FNDLIN $D61A, SETPTRS $D665 et NEWSTT $D7D2 (RUN), la trace $D80E-$D812 et EXECUTE.STATEMENT $D820 (BASIC.SYSTEM y reprend la main après chaque instruction), l'erreur $D865 (X = numéro de l'erreur, attrapée par ONERR GOTO), LINPRT $ED24, NORMAL $F273 ; dans le moniteur INSDS2 $F88E (longueur d'une instruction, pour le relogeur de la disquette System Master), OLDBRK $FA59, INPORT $FE8B, OUTPORT $FE95, IORTS $FF58, $FE1F et l'octet $FBB3 = $EA (Apple II+). Les adresses de page zéro de l'Apple II+ servent comme sur la machine d'origine (REMSTK $F8, TRCFLG $F2, LOCK $D6, ERRFLG $D8, ERRNUM $DE). Les commandes de DOS passent par la sortie caractère (CSW, `PRINT CHR$(4);"CATALOG"`), celles de ProDOS par l'entrée (KSW) comme d'habitude. GETLN, sur un retour arrière en début de ligne, repart à la ligne avec l'invite, comme le moniteur d'origine (BASIC.SYSTEM s'en sert après chaque commande).</li>
<li><b>ROM de 14 Ko</b> : les 12 Ko de $D000-$FFFF étaient pleins ; la ROM maison a maintenant une banque de 2 Ko en <b>$C800-$CFFF</b> (la ROM d'extension des cartes, qu'aucune carte émulée n'utilise), toujours visible, où OS2PC range les plus gros sous-programmes. OS2ZERO.ROM fait 14 336 octets.</li>
<li><b>Disk II</b> : le moteur continue de tourner une seconde après son arrêt, et une lecture sur deux du registre rend 0 (registre vide entre deux quartets), comme le vrai contrôleur : la RWTS de DOS 3.3 reconnaît ainsi que le disque tourne. Le bloc d'amorce de ProDOS recopie et modifie le code de la carte ($C65C-$C6EA) : un service de l'émulateur (en $C663) y lit le secteur demandé.</li>
<li><b>Formats</b> : <b>.DSK</b>/<b>.DO</b> et <b>.PO</b> (140 Ko, lecture et écriture), <b>.NIB</b> (35 pistes de 6 656 quartets, lecture et écriture), <b>.WOZ</b> versions 1 et 2 (lecture seule : les bits de chaque piste passent par le registre à décalage, avec la longueur propre de la piste ; une protection qui dépend du minutage fin peut quand même échouer), <b>.2MG</b> (en-tête de 64 octets, image DOS, ProDOS ou NIB ; l'en-tête est gardé à l'écriture, une image verrouillée est protégée).</li>
<li><b>Disque dur ProDOS</b> dans le <b>connecteur 5</b> : une carte de blocs propre à OS2-Zero (sans ROM d'origine) avec l'empreinte que ProDOS reconnaît et son pilote en $C50A (état, lecture, écriture, formatage), pour une image <b>.HDV</b> ou <b>.PO</b> (blocs de 512 octets dans l'ordre de ProDOS, jusqu'à 32 Mo) ou <b>.2MG</b> au format ProDOS, lue et écrite bloc par bloc dans le fichier. Fichier → Disque dur ProDOS (connecteur 5)... la monte, Fichier → Retirer le disque dur l'enlève ; sans disquette dans le lecteur 1, l'Apple II démarre sur le disque dur. <code>APPLE2 fichier.HDV</code> le monte et démarre dessus. (Le connecteur 7 reste celui de la carte de service d'OS2-Zero, pour LOAD et SAVE du BASIC.)</li>
<li><b>ROM d'origine</b> : OS2-Zero n'en livre aucune. Si vous possédez celle de l'Apple II+ (12 Ko, $D000-$FFFF), copiez-la dans <code>C:\APPLE2\APPLE2.ROM</code> : l'émulateur la prend au démarrage (sauf <code>/ROM:</code>, qui a la priorité, et <code>/TEST</code>, qui garde la ROM maison).</li>
<li>L'Explorateur OS2-Zero et North Commander ouvrent aussi les .NIB, .WOZ, .2MG et .HDV dans l'émulateur.</li>
<li>Corrigé en passant : dans le BASIC de la ROM maison, un nom de variable de deux lettres (ex. <code>AB = 5</code>) donnait <code>?SYNTAX ERROR</code>.</li>
</ul>

<b>Essais</b> (banc d'essai sous Linux, puis dans OS2-Zero sous QEMU) avec des images de disquette d'origine — la disquette <i>System Master</i> de DOS 3.3, une disquette DOS 3.3 vierge et ProDOS 2.4.3 — et la ROM de l'Apple II+, gardées hors du dépôt (aucune n'est livrée avec OS2-Zero : leur licence ne permet pas de les redistribuer) :
<ul>
<li>DOS 3.3, ROM maison et ROM d'origine : amorce jusqu'à l'invite <code>]</code>, CATALOG, SAVE, LOAD, RUN, LIST d'un programme BASIC, BSAVE, BLOAD, BRUN, CALL, <code>LOAD</code> d'un fichier absent (FILE NOT FOUND) et la même erreur attrapée par ONERR GOTO (PEEK(222) = 6), INIT HELLO d'une disquette vierge dans le lecteur 2 puis RUN de son HELLO ; la disquette System Master démarre (son relogeur passe par INSDS2), et ses programmes FID, MUFFIN, COPYA et RENUMBER se lancent.</li>
<li>ProDOS 2.4.3 : Bitsy Bye, BASIC.SYSTEM, SAVE, LOAD, RUN, LIST, PREFIX, CREATE d'un répertoire, SAVE dedans, CAT, <code>-fichier</code>, BSAVE, BRUN, ONERR GOTO avec une commande de ProDOS en erreur ; l'affichage est le même qu'avec la ROM d'origine.</li>
<li>Disque dur : ProDOS démarre d'une image .HDV de 2 048 blocs (et de la même en .2MG), SAVE, RUN et CAT dessus.</li>
<li>.NIB et .WOZ faits à partir de la disquette System Master : amorce de DOS 3.3, CATALOG, SAVE et RUN sur le .NIB ; sur le .WOZ, SAVE répond WRITE PROTECTED et le fichier ne change pas. ProDOS démarre aussi d'un .WOZ.</li>
<li><code>APPLE2 /TEST</code> dans OS2-Zero (QEMU) passe ses 26 contrôles, dont les nouveaux : RUN par $D665 et $D7D2, FNDLIN et LINPRT, INSDS2, erreur du DOS par $D865 avec ONERR, LOAD par $D4F2, .NIB et .WOZ faits en mémoire (secteur décodé, amorce), disque dur <code>C:\APPLE2\ESSAI.HDV</code> (empreinte, amorce sans disquette, lecture et écriture de blocs par le pilote).</li>
<li>Dans la Fenêtre Apple II sous QEMU : les captures ci-dessus (DOS 3.3 et ProDOS avec la ROM maison, ProDOS sur le disque dur) ; avec une ROM d'origine copiée dans <code>C:\APPLE2\APPLE2.ROM</code>, l'émulateur l'a prise d'office (le moniteur montre « APPLE » en $FB09) et a démarré DOS 3.3 depuis le .WOZ.</li>
</ul>

<b>Limites</b> : une routine en langage machine lancée par BRUN qui appelle COUT pendant que DOS lit encore la commande au clavier bloque — c'est aussi le cas avec la ROM d'origine (comportement de DOS 3.3) ; le .WOZ est en lecture seule ; les protections contre la copie qui dépendent du minutage fin du registre ne sont pas reproduites ; les adresses internes d'Applesoft qui ne servent ni à DOS 3.3 ni à BASIC.SYSTEM (FOUT, FIN, sous-programmes de calcul...) ne sont pas aux adresses d'origine, si bien que des programmes en langage machine qui les appellent directement ne marchent pas avec la ROM maison (ils marchent avec une ROM d'origine).

## OS-9 Level I (APPS/OS9.PAS)

<img width="640" height="480" alt="OS2-Zero : OS-9 Level I en fenêtre (32 colonnes) : dir CMDS, bonjour, heure et un tube vers majus" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OS9_FENETRE.png" />

**OS9.EXE** (source [`APPS/OS9.PAS`](https://github.com/gladir/OS2-0/blob/main/APPS/OS9.PAS), un seul fichier) reproduit le terminal d'**OS-9 Level I**, le système d'exploitation en ligne de commande du Color Computer (CoCo) de Tandy/Radio Shack. Il reprend le terminal OS-9 que l'auteur avait écrit dans DEVENV.PAS (dépôt DEV-COOLS) et y ajoute un émulateur du processeur **68B09E** (6809) pour exécuter les vrais programmes OS-9. Le noyau OS-9, le shell, les utilitaires et le système de fichiers RBF sont **réécrits en Pascal** : aucun module de Microware n'est fourni ni nécessaire. Le dossier Système OS2-Zero reçoit deux objets :

<ul>
<li><b>OS-9 Level I en fenêtre</b> (<code>OS9</code>) : une fenêtre de Presentation Manager de 32 colonnes sur 16 lignes, comme l'écran du CoCo, avec les menus Fichier (monter une image disque, démonter /D1 à /D3, réinitialiser OS-9, quitter), Édition (Copier, Coller, Tout sélectionner : voir plus bas), Affichage (32 colonnes ou 80 colonnes, écran vert du VDG à caractères noirs ou texte blanc sur noir ; le choix est gardé dans <code>C:\OS9\OS9.CFG</code>) et Aide (commandes d'OS-9, À propos).</li>
<li><b>OS-9 Level I plein écran</b> (<code>OS9 /PLEIN</code>) : sa propre session texte de 80 colonnes sur 25 lignes, caractères noirs sur fond vert comme le VDG du CoCo (fond intense de la carte VGA au lieu du clignotement), curseur plein.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : objets OS-9 Level I en fenêtre et OS-9 Level I plein écran du dossier Système OS2-Zero" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OS9_DOSSIER.png" />

Ce qui est émulé :

<ul>
<li><b>Processeur 68B09E</b> : toutes les instructions du 6809 (pages 1, 2 et 3, tous les modes d'adressage indexé, indirect compris, DAA, MUL, SEX, CWAI, SWI, SWI2, SWI3), 64 Ko de mémoire pour l'ensemble des processus, comme sous Level I.</li>
<li><b>Noyau OS-9</b> : les appels système passent par <code>SWI2</code> (<code>os9 F$xxx</code>, <code>os9 I$xxx</code>) et s'exécutent en Pascal. Processus (F$Fork, F$Chain, F$Wait, F$Exit, F$Sleep, F$Send, F$Icpt, F$ID, F$SPrior...), modules (en-tête <code>$87CD</code>, parité et CRC sur 24 bits vérifiés, F$Link, F$Load, F$UnLink), mémoire (F$Mem, F$SRqMem, F$SRtMem), F$PrsNam, F$CmpNam, F$SchBit, F$Time, F$STime, et les entrées/sorties I$Open, I$Create, I$Read, I$ReadLn, I$Write, I$WritLn, I$Seek, I$Dup, I$Close, I$Delete, I$MakDir, I$ChgDir, I$GetStt, I$SetStt. Les processus se partagent le processeur par tranches ; les signaux (Ctrl+C, Ctrl+E) sont livrés au gestionnaire F$Icpt du programme, ou le terminent.</li>
<li><b>Descripteurs</b> : <code>/TERM</code> (SCF : écho, retour arrière, Ctrl+X, Ctrl+A, Ctrl+D, options de <code>tmode</code>), <code>/NIL</code>, tubes (<code>/PIPE</code>) et disques <code>/D0</code> à <code>/D3</code>.</li>
<li><b>Disques RBF</b> : le format des disquettes OS-9 (LSN 0, table d'allocation, descripteurs de fichiers, segments, répertoires), en lecture et en écriture, sur des images de 35 ou 40 pistes (.OS9, .DSK, .VDK). <code>/D0</code> est <code>C:\OS9\D0.OS9</code>, créé au premier lancement.</li>
<li><b>Shell</b> : invite <code>OS9:</code>, <code>chd</code>, <code>chx</code>, <code>pwd</code>, <code>pxd</code>, <code>w</code>, <code>kill</code>, <code>setpr</code>, <code>x</code>/<code>-x</code>, <code>t</code>/<code>-t</code>, <code>p</code>/<code>-p</code>, <code>ex</code>, séparateurs <code>;</code> et <code>&amp;</code> (arrière-plan), tubes <code>!</code>, redirections <code>&lt;</code>, <code>&gt;</code>, <code>&gt;&gt;</code> (erreurs), mémoire <code>#8K</code>, fichiers de procédure (<code>startup</code> au démarrage), messages <code>ERROR #nnn</code> (en clair après <code>printerr</code>).</li>
<li><b>Utilitaires</b> (dans OS9.EXE) : attr, build, cmp, copy, date, del, deldir, dir (<code>e</code>, <code>x</code>), display, dump, echo, free, ident (<code>-m</code>, <code>-s</code>), link, list, load, makdir, mdir (<code>e</code>), merge, printerr, procs, rename, setime, sleep, tmode, unlink ; propres à OS2-Zero : <code>mount</code>, <code>help</code>, <code>cls</code>, <code>bye</code>. Un module déjà en mémoire (chargé par <code>load</code>) passe avant eux ; un module du même nom sur le disque, après eux.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : OS-9 Level I en fenêtre de 80 colonnes : dir e CMDS, free, lanceur heure (F$Fork)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OS9_80COL.png" />

Le disque <code>/D0</code> contient des **programmes 6809 d'exemple** dans <code>/D0/CMDS</code>, assemblés avec l'assembleur OS-9 de DEV-COOLS, et leurs sources dans <code>/D0/SRC</code> : <b>bonjour</b> (message de bienvenue), <b>compte</b> [n], <b>table</b> [n] (table de multiplication), <b>heure</b> (F$Time), <b>devine</b> (deviner un nombre de 1 à 100), <b>majus</b> (recopie l'entrée en majuscules, pour les tubes : <code>list LisezMoi ! majus</code>) et <b>lanceur</b> [commande] (lance un processus fils par F$Fork et attend sa fin par F$Wait). <code>/D0/DEFS</code> contient les définitions utilisées, <code>/D0/SYS/errmsg</code> les messages d'erreur, et <code>/D0/LisezMoi</code> un résumé.

Une **disquette OS-9** se monte en <code>/D1</code> à <code>/D3</code> par le menu Fichier → Monter une image disque..., par <code>OS9 image.OS9</code> (montée en <code>/D1</code>, qui devient le répertoire courant) ou par la commande <code>mount /D1 C:\CHEMIN\IMAGE.OS9</code> ; <code>mount -n /D2 C:\NOUVEAU.OS9</code> crée une disquette vierge de 360 Ko et <code>mount -u /D1</code> la démonte. Les programmes de la disquette s'y exécutent (<code>chx /D1/CMDS</code>, ou leur chemin complet) ; les exemples de <code>/D0/CMDS</code> restent accessibles par leur nom.

<img width="720" height="400" alt="OS2-Zero : OS-9 Level I plein écran : disque créé par mount -n, copy, compte et procs" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OS9_PLEIN.png" />

Quitter OS-9 : la commande <code>bye</code> (ou <code>ex</code> au niveau du shell), **Alt+F4**, ou Fichier → Quitter en fenêtre. Ctrl+C interrompt et Ctrl+E arrête le programme en cours.

Ligne de commande : <code>OS9</code> (fenêtre), <code>OS9 /PLEIN</code> (plein écran), <code>OS9 image.OS9</code> (disquette en /D1), <code>OS9 module</code> (un module OS-9 chargé puis exécuté), <code>/32</code> ou <code>/80</code> (colonnes de la fenêtre), <code>/VERT</code> ou <code>/BLANC</code>, <code>OS9 /?</code> (syntaxe), <code>OS9 /IMG:image.OS9 /TEST "commande" "commande|commande"...</code> (exécute les commandes et écrit tout le terminal sur COM1, pour les essais).

Essayé dans OS2-Zero (QEMU) : les deux objets du dossier ; en fenêtre, <code>dir</code>, <code>free</code>, <code>mdir</code>, <code>procs</code>, les exemples (bonjour, table, compte, heure, lanceur, un tube vers majus), Ctrl+E pendant <code>compte 30000</code>, le passage en 80 colonnes, les menus Aide, Fichier → Quitter et Alt+F4 ; une disquette OS-9 réelle (image RBF de 360 Ko de l'utilisateur, non livrée) montée par le menu Fichier puis par <code>mount</code> : <code>dir</code>, <code>free</code> et deux vrais programmes 6809 de cette disquette, dont l'un a affiché son aide complète ; en plein écran, <code>mount -n</code>, <code>copy</code>, <code>dir</code>, <code>procs</code>, puis la sortie par <code>bye</code> et par Alt+F4. Sous Linux (Free Pascal, mode <code>/TEST</code>) : les utilitaires de fichiers (copy, cmp, attr, rename, del, makdir, deldir, dump, build, list), les redirections, l'arrière-plan avec <code>&amp;</code> et <code>w</code>, <code>setime</code>, <code>tmode</code>, <code>ident</code> (CRC « Good » des modules), une image .VDK (en-tête gardé à l'écriture), <code>OS9 /IMG:module</code>.

Limites connues : c'est OS-9 Level I, en texte seulement (pas de modes graphiques du VDG ni de son) ; le matériel du CoCo n'est pas émulé (lecteur de disquettes, port série, cartouche) : un programme qui l'adresse directement ne le trouve pas (un outil qui cherche une carte d'extension du CoCo répond qu'elle est absente). Les pilotes et descripteurs (OS9p1, IOMan, RBF, SCF, CC3Disk, Term...) apparaissent dans <code>mdir</code> mais sont réécrits en Pascal : on ne peut pas charger un autre pilote de périphérique. Pas de pagination de l'écran (option <code>pau</code> de <code>tmode</code>). Le premier lancement crée <code>C:\OS9\D0.OS9</code> ; pour revenir au disque d'origine, effacer ce fichier.

<b>Corrigé.</b> Les couleurs de Level I étaient inversées (texte vert sur fond noir). Comme sur l'écran du VDG du CoCo, OS-9 Level I affiche maintenant des **caractères noirs sur fond vert**, en fenêtre (32 et 80 colonnes ; en 80 colonnes, le curseur est un pavé noir où le caractère apparaît en vert ; en 32 colonnes, voir plus bas : un pavé de couleur qui change chaque seconde) et en plein écran (attribut noir sur vert clair, curseur plein) ; Affichage → Texte blanc sur noir (ou <code>/BLANC</code>) reste offert. L'écran de 80 colonnes de Level II (GIME du CoCo 3) garde son texte vert ou blanc sur noir. Le programme d'exemple <b>bonjour</b> affiche maintenant « Bonjour ! OS-9 tourne en Pascal / sur le 68B09E emule. » (il sert aussi en Level II). Captures refaites dans QEMU.

<b>Nouveau (Référence des commandes).</b> La partie « Commandes d'OS-9 » de la Référence des commandes (<code>VIEW CMDREF</code>) décrit les 51 commandes du shell d'OS9.EXE, une page chacune : commandes du shell, utilitaires, commandes propres à OS2-Zero, commandes de Level II (<code>gshell</code>, <code>control</code>) et programmes d'exemple du 6809 ; voir <a href="Commandes#commandes-prompt-qbasic-setver-share-subst-threads-timeslice-trace-tracebuf-tracefmt-trapdump-undelete-unpack-view-vmdisk-et-xdfcopy">VIEW</a>.

<b>Nouveau (copier-coller avec le reste d'OS2-Zero).</b> La fenêtre d'OS-9 a maintenant un menu <b>Édition</b>, comme les fenêtres OS/2, relié au presse-papiers de Presentation Manager (texte CF_TEXT, le même que celui du Bloc-notes, de la Fenêtre OS/2 et des autres programmes ; sous VirtualBox, il est aussi partagé avec l'hôte) :

<ul>
<li><b>Coller</b> (<b>Maj+Inser</b>) tape le texte du presse-papiers au clavier d'OS-9. On peut donc coller <b>un bloc de commandes</b> : elles sont tapées <b>une ligne à la fois</b>, et la ligne suivante n'est envoyée que lorsque la file du clavier est vide et qu'aucun processus du 6809 ne calcule ; chaque commande s'exécute donc jusqu'au bout avant la suivante, comme si on les tapait, et un programme qui lit le clavier (<code>build</code>, <code>devine</code>...) reçoit ses lignes. Les fins de ligne CR LF, LF ou CR deviennent un retour, une tabulation devient une espace, les autres caractères de contrôle sont ignorés ; un texte collé au milieu d'une ligne s'ajoute à ce qui est déjà tapé. <b>Échap</b> arrête un collage en cours. Jusqu'à 32 Ko de texte.</li>
<li><b>Copier</b> (<b>Ctrl+Inser</b>) met dans le presse-papiers la <b>sélection</b>, ou tout l'écran s'il n'y en a pas : les lignes, sans leurs espaces de fin, séparées par CR LF. On sélectionne à la souris en <b>glissant</b> (la sélection suit l'ordre de lecture, d'une ligne à l'autre, en vidéo inverse) ; un <b>double clic</b> choisit un mot ; Édition → <b>Tout sélectionner</b> prend l'écran entier. Un clic ou une touche efface la sélection.</li>
<li>Ctrl+C et Ctrl+E restent les signaux d'OS-9 (interruption, arrêt) : le copier-coller utilise les touches d'OS/2 Ctrl+Inser et Maj+Inser.</li>
<li>En OS-9 Level II, Coller fonctionne aussi à l'invite <code>OS9:</code> de 80 colonnes et dans Multi-Vue (boîtes de saisie) ; Copier et Tout sélectionner portent sur l'écran de texte de 80 colonnes et sont grisés pendant Multi-Vue (écran graphique). Les sessions plein écran n'ont pas le menu Édition.</li>
</ul>

<table>
<tr><td><img width="320" height="240" alt="OS2-Zero : OS-9 Level I en fenêtre : le menu Édition (Copier Ctrl+Inser, Coller Maj+Inser, Tout sélectionner)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OS9_EDITION.png" /></td>
<td><img width="320" height="240" alt="OS2-Zero : OS-9 Level I : quatre commandes copiées dans le Bloc-notes (echo, dir, free, date) collées d'un bloc et exécutées l'une après l'autre" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OS9_COLLER.png" /></td>
<td><img width="320" height="240" alt="OS2-Zero : OS-9 Level I : une ligne sélectionnée à la souris (vidéo inverse) avant Ctrl+Inser" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OS9_SELECTION.png" /></td></tr>
</table>

Essayé dans OS2-Zero (QEMU) : quatre lignes (<code>echo</code>, <code>dir</code>, <code>free</code>, <code>date</code>) sélectionnées et copiées dans le Bloc-notes, puis collées dans OS-9 Level I par Maj+Inser et par Édition → Coller : les quatre commandes se sont exécutées l'une après l'autre ; sélection d'une ligne en glissant et d'un mot par double clic, Ctrl+Inser, puis collage après <code>echo</code> sur la ligne en cours.

<b>Corrigé (demande 154 : curseur de 32 colonnes).</b> Dans la fenêtre d'OS-9 Level I en 32 colonnes (l'écran du VDG du CoCo), le curseur était un carré noir. Comme sur le Color Computer, c'est maintenant un <b>pavé de couleur qui change chaque seconde</b>, en suivant les couleurs du VDG : jaune, bleu, rouge, chamois, cyan, magenta et orange (le vert du fond est sauté) ; le caractère sous le curseur reste visible, en noir. Il ne clignote plus : c'est le changement de couleur qui le signale. L'écran de 80 colonnes, le plein écran (curseur matériel de la session texte) et Level II ne changent pas.

<img width="640" height="480" alt="OS2-Zero : OS-9 Level I en 32 colonnes, curseur jaune après la commande dir" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OS9_CURSEUR.png" />

Essayé dans OS2-Zero (QEMU) : sept captures à une seconde d'intervalle montrent la couleur du pavé qui change (orange, bleu, chamois, magenta, jaune, rouge, cyan) ; la frappe et la commande <code>dir</code> fonctionnent comme avant.

## OS-9 Level II et Multi-Vue (APPS/OS9.PAS /L2)

<img width="640" height="480" alt="OS2-Zero : OS-9 Level II en fenêtre : Multi-Vue, fenêtre /d0/cmds avec les icônes des programmes" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OS9L2_MULTIVUE.png" />

**OS-9 Level II** était la version d'OS-9 du Color Computer 3, avec l'écran de 80 colonnes du GIME et l'environnement graphique **Multi-Vue** (commande <code>gshell</code>). Le même **OS9.EXE**, avec l'option <code>/L2</code>, la reproduit : il réutilise l'émulateur du 68B09E, le noyau, le shell, les utilitaires et les disques RBF d'OS-9 Level I (un seul programme, une seule source), et y ajoute l'écran du CoCo 3 et un Multi-Vue **réécrit en Pascal** (aucun module de Microware ni de Tandy, ni le gshell d'origine). Le dossier Système OS2-Zero reçoit deux objets de plus :

<ul>
<li><b>OS-9 Level II en fenêtre</b> (<code>OS9 /L2</code>) : une fenêtre de Presentation Manager de 640 × 400 avec les menus d'OS/2 Fichier (monter une image disque, démonter /D1 à /D3, réinitialiser OS-9, quitter), Édition (Copier, Coller, Tout sélectionner), Affichage (Multi-Vue ou invite <code>OS9:</code> de 80 colonnes, texte vert ou blanc) et Aide.</li>
<li><b>OS-9 Level II plein écran</b> (<code>OS9 /L2 /PLEIN</code>) : sa propre session graphique (VESA 640 × 480 en 256 couleurs, sinon VGA 16 couleurs ; l'image de 640 × 400 est centrée), la flèche de la souris étant dessinée par le programme.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : objets OS-9 Level II en fenêtre et OS-9 Level II plein écran du dossier Système OS2-Zero" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OS9L2_DOSSIER.png" />

Au démarrage, le shell reçoit les lignes <code>control -e</code> puis <code>gshell</code>, comme si elles étaient tapées : OS-9 Level II est **tout de suite dans Multi-Vue**. Multi-Vue montre :

<ul>
<li>une <b>barre de menus</b> : le menu <b>OS9</b> (À propos de Multi-Vue, Horloge, Calendrier, couleurs bleues, grises ou vertes du bureau), la <b>case x</b> qui quitte Multi-Vue, <b>Fichiers</b> (Ouvrir, Exécuter avec paramètres..., Lister, Infos..., Copier..., Renommer..., Supprimer, Nouveau répertoire..., Quitter Multi-Vue, Quitter OS-9 Level II), <b>Disque</b> (Monter une image..., Nouvelle disquette..., Démonter, Espace libre, Modules, Processus), <b>Affichage</b> (Icônes, Liste détaillée, Trier par nom, Actualiser) et l'heure ;</li>
<li>les <b>lecteurs</b> <code>/d0</code> et <code>/d1</code> (et <code>/d2</code>, <code>/d3</code> quand une disquette y est montée) ; un double clic ouvre le lecteur ;</li>
<li>une <b>fenêtre de répertoire</b> (au départ <code>/d0/cmds</code>) : icônes de dossiers, de programmes (modules <code>$87CD</code>) et de fichiers, ou liste détaillée (taille, attributs, date) ; barre de défilement ; sa case de fermeture revient au répertoire précédent. Les icônes sont lues dans <code>/D0/CMDS/ICONS</code> (fichiers <code>icon.dir</code>, <code>icon.exe</code>, <code>icon.txt</code>, <code>icon.drv</code> écrits au premier lancement).</li>
</ul>

Un **double clic** (ou Entrée) ouvre un dossier, lance un programme par le shell ou liste un fichier texte (<code>list</code>). Le programme tourne dans une **fenêtre de texte** de 80 × 21 ; quand il a fini, la barre d'état l'indique et un clic ou une touche revient aux icônes. Les vrais programmes 6809 (exemples de <code>/D0/CMDS</code>, programmes d'une disquette montée) s'y exécutent comme à l'invite. Copier, Renommer, Supprimer, Nouveau répertoire, Monter et Nouvelle disquette passent par les commandes du shell (<code>copy</code>, <code>rename</code>, <code>del</code>, <code>makdir</code>, <code>mount</code>, <code>mount -n</code>) ; sans message, on reste dans les icônes. Les boîtes de dialogue (message, saisie, confirmation) sont dessinées par Multi-Vue.

<img width="640" height="480" alt="OS2-Zero : OS-9 Level II : le programme 6809 bonjour lancé par un double clic dans Multi-Vue" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OS9L2_PROGRAMME.png" />

**Quitter Multi-Vue** (case x, Fichiers → Quitter Multi-Vue ou Affichage → Invite OS9: de la fenêtre) rend l'invite <code>OS9:</code> en 80 colonnes sur 25 lignes, comme le CoCo 3 ; on y tape les commandes d'OS-9, et <code>gshell</code> (ou Affichage → Multi-Vue) revient dans Multi-Vue.

<img width="640" height="480" alt="OS2-Zero : OS-9 Level II : invite OS9: de 80 colonnes après avoir quitté Multi-Vue (mdir, procs, free)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OS9L2_TEXTE.png" />

**Quitter OS-9 Level II** : Fichiers → Quitter OS-9 Level II dans Multi-Vue (avec confirmation), la commande <code>bye</code> à l'invite, **Alt+F4**, et en fenêtre Fichier → Quitter ou la case de fermeture.

<img width="640" height="480" alt="OS2-Zero : OS-9 Level II plein écran : Multi-Vue, fenêtre /d0 et menu Affichage" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OS9L2_PLEIN.png" />

Le disque <code>/D0</code> de Level II est <code>C:\OS9\D0L2.OS9</code> (étiquette « OS2-Zero OS-9 Level II »), créé au premier lancement : les répertoires et les exemples de Level I, plus un petit module par utilitaire du shell dans <code>/D0/CMDS</code> (pour que Multi-Vue les montre ; tapé à l'invite, le nom exécute l'utilitaire du shell, et <code>ident</code> les reconnaît) et le répertoire <code>CMDS/ICONS</code>. <code>mdir</code> montre aussi les modules de Level II (CC3IO, WindInt, GrfDrv, W, W1, GShell...), réécrits en Pascal comme les autres. Au clavier, dans Multi-Vue : flèches (choix de l'icône), Entrée (ouvrir), Échap (répertoire précédent), Page préc./Page suiv., Suppr (supprimer) ; dans un menu : flèches, Entrée et Échap.

Essayé dans OS2-Zero (QEMU) : les deux objets du dossier ; en fenêtre et en plein écran (VESA), le démarrage direct dans Multi-Vue, le double clic sur <code>free</code>, <code>bonjour</code> et sur un dossier, la liste détaillée, Monter une image (une disquette OS-9 réelle de l'utilisateur, non livrée, dont un programme 6809 lancé par un double clic depuis <code>/d1/cmds</code>), Nouvelle disquette et Nouveau répertoire, Démonter, Quitter Multi-Vue puis <code>gshell</code>, la case x, Affichage → Multi-Vue et Invite OS9:, Fichier → Réinitialiser, et la sortie par Fichiers → Quitter OS-9 Level II, Fichier → Quitter, <code>bye</code> et Alt+F4. Sous Linux (mode <code>/TEST</code>) : <code>control</code>, <code>gshell</code> (sans écran graphique en mode essai), <code>dir CMDS/ICONS</code>, <code>ident</code> des modules des utilitaires.

<b>Corrigé (pointeur de souris de Level II plein écran sous VirtualBox).</b> Avec l'intégration de la souris de VirtualBox (et sous VMware avec les VMware Tools), le pointeur de l'hôte est caché et la souris PS/2 ne porte plus que les boutons : la position est absolue. OS-9 Level II plein écran ne lisait que les déplacements relatifs : sa flèche restait immobile au milieu de l'écran et semblait perdue. Il lit maintenant la position absolue par VBOXGST.DLL (ou VMWTOOLS.DLL), comme WIN-OS/2 plein écran et les sessions en mode texte (MOUCALLS), ainsi que les paquets absolus du Serveur Bureau à distance ; la flèche suit la souris et les clics ouvrent les menus de Multi-Vue. Sans souris intégrée (machine réelle, QEMU), rien ne change.

<img width="640" height="480" alt="OS2-Zero : OS-9 Level II plein écran avec la souris absolue : la flèche sur le menu Fichiers de Multi-Vue, ouvert par un clic" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OS9L2_SOURIS.png" />

Essai : QEMU avec la souris absolue « vmmouse » (le même chemin que VirtualBox, par VMWTOOLS.DLL ; positions et clics envoyés par QMP) : la flèche suit (100,120 puis 420,300) et un clic ouvre le menu Fichiers. La carte VMware SVGA de QEMU n'affichant pas le mode plein écran, cet essai a été fait avec la carte VGA ordinaire et une version d'essai d'OS9.EXE qui ne demande pas la carte VMware ; pas d'essai dans VirtualBox même.

Limites connues : Multi-Vue est une réécriture simplifiée (une seule fenêtre de répertoire ; pas de glisser-déposer ni de fenêtres graphiques pour les programmes : <code>WindInt</code> et <code>GrfDrv</code> ne dessinent rien, un programme qui ouvre ses propres fenêtres du CoCo 3 n'en obtient pas) ; un double clic doit être rapide quand OS-9 est occupé. Le matériel du CoCo 3 (GIME, MMU de 512 Ko) n'est pas émulé : le 6809 garde les 64 Ko de Level I.

## Informations système (SYSINFO.PAS)

<b>Nouveau.</b> L'objet <b>Informations système</b> du dossier <b>Système OS2-Zero</b> n'affichait qu'une boîte de message d'une ligne (version, mémoire, secondes depuis le démarrage). Il ouvre maintenant un vrai programme de Presentation Manager, <code>C:\SYSINFO.EXE</code> (<code>SYSINFO.PAS</code>, un seul fichier Pascal compilé par OS2PC), à l'apparence d'OS/2 Warp 3 : menus <b>Fichier</b> (Enregistrer le rapport..., Quitter), <b>Affichage</b> (Actualiser F5, puis les huit catégories, celle qui est affichée cochée) et <b>Aide</b> (Utilisation F1, À propos) ; à gauche la liste des catégories avec leur icône dessinée, à droite un bandeau en relief (icône, nom, description) et le panneau de détails (titres de section soulignés, propriété en gris et valeur en noir, barres d'occupation), une barre de défilement et une barre d'état (version, mémoire disponible, lignes affichées). La fenêtre fait 620 × 450 points et reste lisible en 16 couleurs.

Raccordement au bureau : <code>PMSHELL.EXE</code> lance <code>C:\SYSINFO.EXE</code> quand on ouvre l'objet (double clic, Entrée, menu du bureau) ; sans SYSINFO.EXE, il garde l'ancienne boîte d'une ligne. Vérifié dans QEMU : double clic sur l'objet du dossier Système OS2-Zero, la fenêtre s'ouvre sur la catégorie Système.

Seules des valeurs lues dans le système sont affichées ; « (inconnu) » sinon.

<ul>
	<li><b>Système</b> : nom et version (<code>DosQuerySysInfo</code>, QSV_VERSION_MAJOR, MINOR et REVISION), noyau (<code>OS2KRNL</code> de l'unité d'amorçage : taille et date du fichier), unité et support d'amorçage (CD-ROM, ou disque dur avec le secteur de la partition : <code>KrnDiskCtl</code> 10), bureau (<code>RUNWORKPLACE</code>), interpréteur (<code>COMSPEC</code>), <code>PATH</code> ; langue (<code>LANGUAGE</code>), pays et formats de date, d'heure, de nombres et de monnaie (<code>DosQueryCtryInfo</code>), page de codes active et pages préparées (<code>DosQueryCp</code>) ; date et heure, durée depuis le démarrage (jours, heures, minutes, secondes) ; processus, fils, sessions, handles, modules chargés (<code>KrnTaskCtl</code> 34 et 102, <code>KrnSesCtl</code> 7), processeurs et intervalle de la minuterie.</li>
	<li><b>Processeur</b> : instruction <code>CPUID</code> (assembleur en ligne d'OS2PC) : fabricant, nom de marque, famille, modèle, révision, signature, feuilles disponibles ; jeux d'instructions (x87, MMX, SSE à SSE4.2, AVX, AES...), adressage (x86-64, NX, PAE...), fonctions (TSC, MSR, APIC, CMOV, FXSR...), virtualisation (VT-x, AMD-V, hyperviseur annoncé et sa signature : « QEMU (TCG) », KVM, VirtualBox, VMware, Hyper-V, Xen) et antémémoire (feuilles 80000005h et 80000006h). La <b>fréquence</b> est estimée par le compteur <code>RDTSC</code> sur 200 ms de l'horloge du système, au démarrage et à chaque Actualiser.</li>
	<li><b>Mémoire</b> : installée, disponible, utilisée, zone des processus et son espace libre, tas du noyau (taille, utilisé, dont processus), fichiers gardés en mémoire (<code>KrnTaskCtl</code> 34), avec des barres d'occupation ; <b>répartition</b> de la zone des processus d'après ses blocs (<code>KrnTaskCtl</code> 103 : programmes, DLL, <code>DosAllocMem</code>, piles des fils, tables du noyau, machine DOS) en une barre de couleurs et sa légende ; taille de page, <code>MEMMAN=</code> (<code>KrnTaskCtl</code> 101), <code>MAXWAIT=</code> (<code>KrnTaskCtl</code> 100) et plus grands blocs.</li>
	<li><b>Disques</b> : chaque unité logique (<code>DosQueryCurrentDisk</code>) : type (disque dur, CD-ROM, disque virtuel, unité réseau), système de fichiers (<code>DosQueryFSAttach</code>), étiquette et numéro de série, capacité, utilisé, libre, unité d'allocation (<code>DosQueryFSInfo</code>) et barre d'occupation. La disquette est décrite d'après le CMOS (<code>KrnDiskCtl</code> 20) sans lire le support ; pour le CD-ROM d'amorçage, CDFS donne l'espace gardé en mémoire pour les fichiers qu'on y écrit (tas du noyau) et non une capacité. Puis les disques physiques (<code>KrnDiskCtl</code> 0 et 1 : modèle, taille, IDE, SATA ou BIOS), les lecteurs ATAPI (<code>KrnDiskCtl</code> 23) et la lettre du CD-ROM.</li>
	<li><b>Affichage</b> : résolution (<code>WinQuerySysValue</code>), couleurs (<code>DevQueryCaps</code>), pilotes chargés (VIOCALLS.DLL, PMWIN.DLL, PMGPI.DLL), adaptateur graphique PCI, constructeur, version VBE et mémoire de la carte (<code>KrnVideo</code> 5), modes VESA regroupés par résolution avec leurs profondeurs (<code>KrnVideo</code> 1 et 2).</li>
	<li><b>Périphériques</b> : les appareils du bus PCI (ports CF8h/CFCh, comme le Gestionnaire de périphériques) avec leur emplacement, leur nom, leurs identificateurs et leur IRQ ; les ports série et parallèle (zone de données du BIOS) ; la carte son d'après <code>MDMAUDIOINFO</code> de MDM.DLL (chargée à la première visite), ou la raison donnée par chaque pilote quand il n'y en a pas.</li>
	<li><b>Pilotes</b> : les lignes <code>IFS=</code>, <code>BASEDEV=</code>, <code>DEVICE=</code>, <code>PROTSHELL=</code>, <code>LIBPATH=</code>, <code>MEMMAN=</code>, <code>SET AUDIODRIVER</code>, <code>SET NETDRIVER</code>... de <code>CONFIG.SYS</code>, puis les modules (DLL et pilotes IFS) chargés par le noyau avec leur adresse, leur taille et leur chemin (<code>KrnTaskCtl</code> 102).</li>
	<li><b>Réseau</b> : état de l'interface lan0 d'après <code>TCPIPINFO</code> de TCPIP32.DLL (chargée à la première visite) : carte, pilote et adresse MAC, liaison, trames reçues et envoyées, adresse IP, masque, passerelle, serveurs DNS, DHCP (serveur et bail), nom de l'hôte.</li>
	<li><b>Rapport</b> : <b>Fichier → Enregistrer le rapport...</b> demande le nom du fichier (<code>C:\SYSINFO.TXT</code>, ou <code>D:\SYSINFO.TXT</code> quand C: est le CD-ROM) et y écrit les huit catégories en texte (page de codes 850), les barres en <code>[####....]</code>. <code>SYSINFO /TEST</code> écrit le même rapport sur le port série COM1 au démarrage (essais) ; <code>SYSINFO /CAT:n</code> ouvre la catégorie n (0 Système ... 7 Réseau).</li>
	<li>Clavier : flèches haut et bas (catégorie), Pg. préc., Pg. suiv., Début et Fin (détails), F5, F1 ; souris : liste des catégories, flèches et couloir de la barre de défilement.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : Informations système, catégorie Système (version, noyau, région et langue, date et durée)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SYSINFO.png" />
<img width="640" height="480" alt="OS2-Zero : Informations système, catégorie Processeur (CPUID, fréquence estimée, jeux d'instructions)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SYSINFO_CPU.png" />
<img width="640" height="480" alt="OS2-Zero : Informations système, catégorie Mémoire (barres d'occupation et répartition de la zone des processus)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SYSINFO_MEM.png" />
<img width="640" height="480" alt="OS2-Zero : Informations système, catégorie Disques (disquette, CD-ROM, disque dur FAT32)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SYSINFO_DISQUES.png" />
<img width="640" height="480" alt="OS2-Zero : Informations système, catégorie Affichage (résolution, couleurs, carte VESA, modes)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SYSINFO_AFFICHAGE.png" />
<img width="640" height="480" alt="OS2-Zero : Informations système, catégorie Périphériques (bus PCI, ports, carte son)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SYSINFO_PERIPH.png" />
<img width="640" height="480" alt="OS2-Zero : Informations système, catégorie Pilotes (CONFIG.SYS et modules chargés)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SYSINFO_PILOTES.png" />
<img width="640" height="480" alt="OS2-Zero : Informations système, catégorie Réseau (interface lan0 et TCP/IP)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SYSINFO_RESEAU.png" />
<img width="640" height="480" alt="OS2-Zero : Informations système, menu Affichage avec la catégorie cochée" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SYSINFO_MENU.png" />
<img width="640" height="480" alt="OS2-Zero : Informations système, Enregistrer le rapport" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SYSINFO_RAPPORT.png" />

<b>Essais</b> (QEMU, 256 Mo, carte e1000, disque dur IDE de 300 Mo avec une partition FAT32) : les huit catégories affichées et parcourues (clavier, souris, barre de défilement) ; valeurs comparées avec le journal du noyau sur COM1 (mémoire, VBE 3.0 et 16 Mo, 67 modes VESA, unités D: FAT32 et E: RAMDISK, adresse DHCP 10.0.2.15) et avec l'image de disque (espace libre de la partition FAT32) ; rapport enregistré dans <code>D:\SYSINFO.TXT</code> (10 608 octets) puis relu sous Linux ; <code>SYSINFO /TEST</code> avec et sans carte réseau (« aucune carte réseau reconnue »).

<b>Limites</b> : la fréquence est une estimation (sous QEMU sans KVM, elle suit le compteur de temps de l'hôte) ; la durée depuis le démarrage est celle de l'horloge du noyau, qui ne compte pas le temps passé avant l'activation de la minuterie ; les noms des appareils PCI viennent d'une table du programme (les autres sont nommés par leur classe et leur fabricant) ; la liste des pilotes ne décrit que ce que <code>CONFIG.SYS</code> et la table des modules du noyau contiennent ; pas de rafraîchissement automatique (F5).

<b>Nouveau (demande 398) : processeurs détectés et mode multiprocesseur.</b> Dans la catégorie <b>Processeur</b>, la ligne <b>Processeurs</b> (<code>QSV_NUMPROCESSORS</code> de <code>DosQuerySysInfo</code>) donne maintenant le nombre de processeurs en service : elle disait toujours 1. Deux lignes la suivent : <b>Détectés</b> (nombre de processeurs trouvés par le noyau, source — table MADT de l'ACPI ou table MP d'Intel — et nombre d'IOAPIC) et <b>Multiprocesseur</b> (« SMP : les programmes vont aussi sur les autres processeurs », « SMP=PARK : les autres processeurs attendent » ou « non (processeur 0 seul) »), lues par <code>KrnTaskCtl 240</code>. Voir [Multiprocesseur (SMP)](Amorce-et-noyau#multiprocesseur-smp--détection-des-processeurs-démarrage-des-ap-et-calcul-en-parallèle-nouveau-demande-398). Essai : QEMU <code>-smp 2</code>, « 2 utilisé(s) par OS2-Zero », « 2 (ACPI (table MADT), 1 IOAPIC) ».

<img width="640" height="480" alt="OS2-Zero : Informations système, catégorie Processeur avec deux processeurs (ACPI, SMP)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SYSINFO_SMP.png" />

## Système OS2-Zero : UPS (APPS/UPS.PAS) (nouveau)

<b>UPS</b> (dossier <b>Système OS2-Zero</b> du bureau, <code>C:\UPS.EXE</code>, source <a href="https://github.com/gladir/OS2-0/blob/main/APPS/UPS.PAS">APPS/UPS.PAS</a>) surveille les <b>alimentations sans interruption</b> (UPS, ou onduleurs) reliées à l'ordinateur : il les détecte, montre leur état (sur secteur, sur batterie, en charge), la charge de la batterie, l'autonomie restante, les tensions, la fréquence et la charge de l'UPS, garde un journal des événements et peut <b>arrêter proprement le système</b> quand la batterie devient faible pendant une coupure de courant, si on le lui a demandé. Fenêtre de 632 × 420 points à l'apparence d'OS/2 Warp 3 : menus <b>Fichier</b>, <b>UPS</b>, <b>Affichage</b>, <b>Options</b> et <b>Aide</b> (mnémoniques), cinq onglets, bouton <b>Détecter</b> et barre d'état.

<ul>
	<li><b>UPS USB</b> : classe HID « Power Device » (pages d'usages 84h Power Device et 85h Battery System), celle des UPS <b>CyberPower</b> (vendeur 0764h), APC (051Dh), Eaton/MGE (0463h), Tripp Lite (09AEh), Liebert (10AFh), Powerware, Phoenixtec, Powercom, Belkin, Delta... La pile USB est celle de <b>GAMEPAD.DLL</b> (UHCI, OHCI, EHCI, xHCI ; ports racine), chargée à la demande : GAMEPAD.DLL donne à l'UPS le genre 14 « Onduleur USB (HID Power Device) » (voir <a href="Matériel-et-multimédia#manettes-de-jeu-usb--gamepaddll-manette-de-jeu-et-casse-brique">Matériel et multimédia</a>), UPS.EXE lit le <b>descripteur de rapport</b> (GET_DESCRIPTOR 22h) et l'analyse lui-même (collections, Push/Pop, unités et exposants), puis lit les <b>rapports de caractéristique</b> (GET_REPORT) à chaque intervalle et les <b>rapports d'entrée</b> du point d'interruption (<code>UsbIntOpen</code> / <code>UsbIntRead</code>). Les usages retenus suivent ceux de NUT (Network UPS Tools, pilote usbhid-ups) : RemainingCapacity, RunTimeToEmpty, ACPresent, Charging, Discharging, BelowRemainingCapacityLimit, NeedReplacement, Overload, ShutdownImminent, Voltage (entrée, sortie ou batterie selon la collection), ConfigVoltage, Frequency, PercentLoad, Temperature, ActivePower, ConfigActivePower, Test, AudibleAlarmControl et les chaînes (fabricant, modèle, numéro de série, chimie de la batterie). Corrections propres à CyberPower, d'après NUT : valeurs lues sans être bornées par le maximum logique du descripteur, tension de batterie donnée 1,5 fois trop grande ramenée aux 2/3 (la page Détails le dit), indicateur Discharging ignoré sur secteur. Une valeur invraisemblable après l'exposant de l'unité (tension, fréquence, température hors des plages normales) fait essayer une autre échelle, gardée pour ce champ.</li>
	<li><b>UPS série</b> (COM2 à COM4, 2400 bauds 8N1, UART scruté sans interruption) : protocole <b>Megatec Q1</b> (nombreux UPS d'entrée de gamme : <code>Q1</code>, <code>F</code> valeurs nominales, <code>I</code> fabricant et modèle) et <b>APC smart</b> (Smart-UPS : <code>Y</code> puis une lettre par valeur). Q1 ne donne ni la charge ni l'autonomie : la charge est <b>estimée</b> d'après la tension par élément de la batterie (affichée « estimée ») et l'autonomie reste « non fournie ». <b>COM1</b>, console série du noyau, n'est examiné que si l'option est cochée (jamais en mode <code>/TEST</code>). Chaque essai dure au plus 700 ms et passe par la minuterie : le bureau n'est jamais bloqué.</li>
	<li><b>Onglet État</b> : liste des UPS (fabricant, modèle, numéro de série, bus) ; panneau d'état (prise ou batterie dessinée, état en clair, témoins secteur, en charge, batterie faible, surcharge, batterie à remplacer, régulation, essai, alarme sonore) ; <b>jauges</b> verticales (charge de la batterie, charge de l'UPS) et autonomie ; mesures (tensions d'entrée, de sortie et de la batterie, fréquence, puissance, température, valeurs nominales, seuil de l'UPS, commandes disponibles). Sans UPS, le panneau d'état résume la recherche (USB, COM1 à COM4).</li>
	<li><b>Onglet Graphique</b> : charge de la batterie, charge de l'UPS et tension d'entrée sur 10 minutes ou une heure (un échantillon toutes les 2 s, menu Affichage), les périodes sur batterie en jaune.</li>
	<li><b>Onglet Journal</b> : détection, coupure de courant, retour du secteur, batterie faible, surcharge, batterie à remplacer, liaison perdue ou retrouvée, essais de la batterie, compte à rebours, arrêt ; <b>Fichier → Enregistrer le journal</b> ajoute les nouvelles lignes à <code>C:\UPS.LOG</code> (aussi fait avant un arrêt du système).</li>
	<li><b>Onglet Détails</b> : identifiants USB, port et contrôleur, longueur du descripteur de rapport, point d'interruption, toutes les valeurs, et le tableau des <b>champs HID retenus</b> (rapport, type, taille, usage et collection, valeur brute, sens) ; contrôleurs et périphériques USB, état de chaque port série.</li>
	<li><b>Onglet Options</b> (aussi Options → Réglages...) : seuil de batterie faible (charge en %, autonomie en minutes, signal de batterie faible de l'UPS), action (message à l'écran toujours ; <b>Arrêter le système</b> : case à cocher, avec une confirmation, et délai du compte à rebours), fenêtre au premier plan, bip du PC, ports examinés (USB, COM1 à COM4) et intervalle de lecture. Les réglages sont gardés dans <code>C:\UPS.INI</code> dès qu'ils changent.</li>
	<li><b>Alerte</b> : à la coupure de courant, un bandeau jaune remplace la liste (autonomie et charge de l'UPS concerné) ; quand la batterie devient faible (sur batterie et charge ou autonomie sous le seuil, ou signal de l'UPS), il devient rouge. Aucune boîte modale : la surveillance continue. Si l'arrêt est coché, un <b>compte à rebours</b> (60 s par défaut) commence ; <b>Annuler l'arrêt</b> (bouton du bandeau, Échap ou menu Options) l'arrête jusqu'à la prochaine coupure, le retour du secteur aussi. À zéro, le journal est enregistré puis le système s'arrête proprement par l'API du noyau qu'utilise l'objet <b>Arrêt</b> du bureau (<code>DosShutdown</code>, puis <code>KrnDiskCtl</code> 16, mise hors tension ACPI).</li>
	<li><b>Commandes de l'UPS</b> (menu UPS, après confirmation, seulement si le protocole les donne) : <b>Essai de la batterie</b> (HID : Test ← 1 ; Megatec : <code>T</code> ; APC : <code>W</code>) et <b>Couper l'alarme sonore</b> (HID : AudibleAlarmControl ← 3 ; Megatec : <code>Q</code>, qui bascule). Le résultat de l'essai HID (réussi, avertissement, erreur, interrompu) va au journal.</li>
	<li><b>Mode démonstration</b> (UPS → Mode démonstration, ou <code>UPS /DEMO</code>) : un UPS <b>simulé</b>, ainsi nommé partout (titre « UPS - Démonstration (données simulées) », barre d'état jaune, liste, journal) ; UPS → Simuler une coupure de courant montre la décharge, la batterie faible et le compte à rebours, mais l'arrêt du système n'est jamais exécuté en démonstration.</li>
	<li>Clavier : F1 aide, F3 quitter, F5 détecter, Tab onglet suivant, flèches (UPS suivant ou défilement), Pg. préc., Pg. suiv., Début, Fin, Entrée (détails), Échap (annuler l'arrêt). <code>UPS /TEST</code> écrit sur COM1 (<code>/CON</code> : sortie standard) l'état de GAMEPAD.DLL, les périphériques USB, les ports série, les UPS trouvés avec leurs champs et trois lectures en 6 s ; <code>/PORT:n</code> n'examine que COMn ; <code>/TEST /DEMO</code> déroule une coupure simulée.</li>
	<li><b>Attention</b> : comme Manette de jeu et Bluetooth, la lecture USB fait prendre les contrôleurs USB au BIOS par GAMEPAD.DLL ; un clavier ou une souris USB que le BIOS émulait ne répond plus ensuite (le clavier et la souris PS/2 restent). Décocher USB dans les options évite de toucher aux contrôleurs.</li>
</ul>

Fenêtre principale avec deux <b>UPS imités pour l'essai</b> (captures faites dans QEMU avec des UPS émulés par des scripts de l'hôte, voir Essais) : un UPS USB HID Power Device au vendeur de CyberPower (0764h:0501h, « UPS imite (essai) ») et un UPS Megatec Q1 sur COM2 :

<img width="640" height="480" alt="OS2-Zero : UPS, onglet État, deux UPS imités (USB HID Power Device au vendeur CyberPower et Megatec Q1 sur COM2)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/UPS.png" />

UPS série Megatec Q1 (imité) choisi : charge estimée d'après la tension de la batterie, essai de la batterie en cours :

<img width="640" height="480" alt="OS2-Zero : UPS, UPS série Megatec Q1 imité sur COM2, charge estimée, essai en cours" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/UPS_SERIE.png" />

Coupure de courant (UPS USB imité) : le bandeau jaune remplace la liste :

<img width="640" height="480" alt="OS2-Zero : UPS, coupure de courant sur l'UPS USB imité, bandeau jaune" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/UPS_COUPURE.png" />

Batterie faible (UPS série imité, seuil réglé à 80 % pour l'essai) et compte à rebours de l'arrêt du système, puis arrêt annulé par Échap :

<img width="640" height="480" alt="OS2-Zero : UPS, batterie faible et compte à rebours de l'arrêt du système" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/UPS_ARRET.png" />
<img width="640" height="480" alt="OS2-Zero : UPS, arrêt du système annulé par l'utilisateur" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/UPS_ANNULE.png" />

Graphique (UPS USB imité : deux coupures, charge de l'UPS changée), journal, détails (champs HID retenus) et options :

<img width="640" height="480" alt="OS2-Zero : UPS, onglet Graphique : charge de la batterie, charge de l'UPS, tension d'entrée, périodes sur batterie en jaune" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/UPS_GRAPHIQUE.png" />
<img width="640" height="480" alt="OS2-Zero : UPS, onglet Journal des événements" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/UPS_JOURNAL.png" />
<img width="640" height="480" alt="OS2-Zero : UPS, onglet Détails, champs HID retenus de l'UPS USB imité" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/UPS_DETAILS.png" />
<img width="640" height="480" alt="OS2-Zero : UPS, onglet Options (seuils, arrêt du système, ports examinés)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/UPS_OPTIONS.png" />

Mode démonstration (données simulées), aucun UPS, À propos, l'objet UPS du dossier Système OS2-Zero et l'UPS USB imité dans le Gestionnaire de périphériques :

<img width="640" height="480" alt="OS2-Zero : UPS en mode démonstration (données simulées), coupure simulée et compte à rebours" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/UPS_DEMO.png" />
<img width="640" height="480" alt="OS2-Zero : UPS sans UPS : résumé de la recherche" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/UPS_AUCUN.png" />
<img width="640" height="480" alt="OS2-Zero : UPS, À propos de UPS" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/UPS_A_PROPOS.png" />
<img width="640" height="480" alt="OS2-Zero : objet UPS dans le dossier Système OS2-Zero" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/UPS_DOSSIER.png" />
<img width="640" height="480" alt="OS2-Zero : Gestionnaire de périphériques, UPS USB imité dans Périphériques USB, pilote UPS.EXE sur GAMEPAD.DLL" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/UPS_DEVMGR.png" />

<b>Essais</b> (QEMU 8.2, 128 Mo) : aucun vrai UPS n'était disponible ; deux UPS ont été <b>imités</b> par des scripts de l'hôte (hors du dépôt). (1) Un UPS USB HID Power Device branché par <code>usb-redir</code> sur un contrôleur UHCI (<code>-device piix3-usb-uhci -device usb-redir</code>) : vendeur 0764h (CyberPower), descripteur de rapport de 359 octets (collections PowerSummary, PresentStatus, Input, Output, Battery ; rapports de caractéristique et d'entrée), chaînes, point d'interruption, SET_REPORT ; coupure de courant commandée depuis l'hôte. (2) Un UPS série sur COM2 (<code>-serial</code> vers une socket) répondant en Megatec Q1, puis en APC smart. Vérifié : détection des deux UPS (genre 14 dans GAMEPAD.DLL, COM2 Megatec puis APC), valeurs lues et mises à l'échelle (120 V, 60 Hz, 27,3 V, 26,8 °C, 40 min), rapports d'entrée reçus, coupure et retour du secteur, journal enregistré et relu (<code>TYPE C:\UPS.LOG</code>), <code>C:\UPS.INI</code> écrit, essai de la batterie et alarme coupée (SET_REPORT reçus par l'UPS imité ; <code>T</code> reçu en Megatec), batterie faible, compte à rebours, annulation par Échap, puis <b>arrêt du système à zéro</b> : QEMU s'est éteint (deux fois) ; mode démonstration et <code>/TEST /DEMO</code> ; sans UPS ; souris USB de QEMU toujours reconnue comme souris par GAMEPAD.DLL.

<b>Limites</b> : pas encore essayé avec un vrai UPS (CyberPower ou autre) ; les rapports propres à un fabricant hors des pages 84h/85h ne sont pas lus ; les UPS USB qui ne sont pas de la classe HID (convertisseur USB-série Megatec « Cypress », protocoles propres) ne sont pas reconnus ; les concentrateurs USB ne sont pas gérés (ports racine seulement) ; un seul UPS USB à la fois reçoit les rapports d'entrée par le point d'interruption (les autres sont lus par GET_REPORT) ; pas d'arrêt de l'UPS lui-même après celui du système.

## Température et voltage (APPS/CAPTEURS.PAS) (nouveau)

<b>Température et voltage</b> (Système OS2-Zero → <b>Configuration du système</b>, <code>C:\CAPTEURS.EXE</code>, source <a href="https://github.com/gladir/OS2-0/blob/main/APPS/CAPTEURS.PAS">APPS/CAPTEURS.PAS</a>) donne les températures du processeur et de la carte mère, et, quand la carte les mesure, les tensions et la vitesse des ventilateurs. C'est un seul fichier Pascal compilé par OS2PC : la même application ouvre une fenêtre de Presentation Manager quand on la lance du bureau, et écrit un rapport en mode texte quand on tape <code>CAPTEURS</code> dans une invite de commandes plein écran ou une Fenêtre OS/2 (voir [Commandes](Commandes)).

<ul>
	<li><b>Processeurs Intel</b> (Core, Xeon, Atom...) : capteur thermique numérique (DTS) de chaque cœur (MSR 19Ch) et du boîtier (MSR 1B1h), lus <b>seulement si CPUID 06h les annonce</b> (un MSR absent ferait arrêter le programme, SYS3175) ; TjMax lu dans le MSR 1A2h pour les modèles qui l'ont sûrement (Nehalem et suivants), sinon 100 °C, dit « supposé » ; tension du cœur (MSR 198h) sur les Core de Sandy Bridge et suivants, gardée seulement si elle est vraisemblable (0,3 à 2 V). Dans une machine virtuelle, les MSR ne sont pas lus (l'hyperviseur les refuse souvent) sauf avec <code>/MSR</code>.</li>
	<li><b>Processeurs AMD</b> (et Hygon) : Phenom, Phenom II, Opteron, FX et APU (familles 10h à 16h, sauf 15h modèles 60h et plus) : registre « Reported Temperature Control » A4h de la fonction PCI 00:18.3, après vérification du vendeur 1022h et de l'identificateur ; Ryzen, Threadripper et EPYC (familles 17h à 1Ah) : SMN 00059800h par le pont racine PCI 00:00.0 (registres 60h et 64h), Tctl, Tdie (Tctl moins le décalage des modèles X) et la température de chaque CCD.</li>
	<li><b>Carte mère</b> : puces Super I/O aux ports 2Eh puis 4Eh : <b>ITE</b> IT87xx et IT8613 (entrée 87h 01h 55h 55h/AAh), <b>Winbond</b> W83627, W83637, W83667, W83687, W83697, <b>Nuvoton</b> NCT6775F à NCT6799D et <b>Fintek</b> F718xx/F818xx (entrée 87h 87h). Le programme lit l'adresse du moniteur matériel (unité logique 4 ou 0Bh) puis ses registres : températures (système, processeur, auxiliaire), tensions (Vcore, +3,3 V, +5 V, +12 V, veille, pile ; les diviseurs de la carte sont ceux de la fiche de la puce) et ventilateurs (tr/min). Il sort toujours du mode configuration et n'écrit que les registres d'index ; un moniteur désactivé n'est jamais activé.</li>
	<li><b>Fenêtre</b> (look Warp 3, 640 × 480 en 16 couleurs) : en-tête (processeur, puce trouvée, machine virtuelle), liste groupée (Processeur, Carte mère, Tensions, Ventilateurs) avec valeur actuelle, minimum, maximum et jauge colorée (vert, jaune, rouge selon le seuil), historique des 5 dernières minutes du capteur choisi (clic ou flèches), lecture toutes les 2 secondes, barre d'état.</li>
	<li><b>Menus</b> : Fichier → Enregistrer le rapport (<code>C:\CAPTEURS.TXT</code>), Quitter (F3) ; Affichage → Degrés Celsius, Degrés Fahrenheit (coche), Actualiser (F5), Remettre à zéro les minimums et maximums, Démonstration (valeurs simulées), Journal de la détection... ; Aide → Utilisation (F1), À propos.</li>
	<li><b>Aucun capteur</b> (cas des machines virtuelles) : la fenêtre et la commande le disent en clair, « Aucun capteur de température accessible sur cette machine (machine virtuelle ?) », avec la liste de ce qui a été examiné, et proposent la démonstration. Le programme ne donne <b>jamais</b> une valeur inventée pour une vraie.</li>
	<li><b>Démonstration</b> (Affichage → Démonstration, ou <code>CAPTEURS /DEMO</code>) : 16 capteurs <b>simulés</b> (4 cœurs et le boîtier, 3 températures de carte mère, 6 tensions, 2 ventilateurs), marqués partout : titre « Démonstration (valeurs simulées) », barre d'état en rouge, colonne Source « simulé » du rapport.</li>
	<li><b>Commande</b> : <code>CAPTEURS [/F] [/BOUCLE | /W] [/DEMO] [/PM] [/MSR] [/TEST [/CON]]</code>. Sans option, depuis une invite : le rapport (capteur, valeur, source) est écrit sur la console et l'invite revient. <code>/F</code> : Fahrenheit ; <code>/BOUCLE</code> (ou <code>/W</code>) : rapport compact sur deux colonnes, rafraîchi toutes les secondes jusqu'à une touche ; <code>/PM</code> : ouvrir la fenêtre même depuis une invite ; <code>/TEST</code> : détection, rapports et essai du dessin sur COM1 (<code>/CON</code> : sur l'écran) ; <code>/?</code> : l'aide.</li>
</ul>

L'objet <b>Température et voltage</b> dans le dossier Configuration du système (icône dessinée en GPI : un thermomètre et l'éclair de la tension), avant Pays :

<img width="640" height="480" alt="OS2-Zero : dossier Configuration du système avec l'objet Température et voltage" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CAPTEURS_DOSSIER.png" />

Dans QEMU, il n'y a aucun capteur : la fenêtre le dit et montre ce qui a été examiné :

<img width="640" height="480" alt="OS2-Zero : Température et voltage dans QEMU, aucun capteur accessible (machine virtuelle)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CAPTEURS_VIDE.png" />

Mode démonstration (valeurs simulées, ainsi nommées dans le titre et la barre d'état) : liste groupée, minimum, maximum, jauges et historique du cœur 0 :

<img width="640" height="480" alt="OS2-Zero : Température et voltage en mode démonstration (valeurs simulées)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CAPTEURS.png" />

La commande <code>CAPTEURS</code> dans l'invite de commandes plein écran, puis <code>CAPTEURS /DEMO /BOUCLE</code> (rapport compact rafraîchi chaque seconde) :

<img width="720" height="400" alt="OS2-Zero : commande CAPTEURS dans l'invite plein écran, aucun capteur dans QEMU" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CAPTEURS_TEXTE.png" />
<img width="720" height="400" alt="OS2-Zero : commande CAPTEURS /DEMO /BOUCLE, rapport compact rafraîchi chaque seconde" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CAPTEURS_BOUCLE.png" />

<b>Essais</b> (QEMU, CD en direct, sans KVM) : objet du dossier Configuration du système → fenêtre (aucun capteur, message et liste de ce qui a été examiné) ; Affichage → Démonstration, Degrés Fahrenheit (coche), défilement de la liste au clavier, Fichier → Enregistrer le rapport (25 lignes), Journal de la détection, retour à la détection réelle, F3. Invite plein écran : <code>capteurs</code> (rapport puis invite), <code>capteurs /demo</code>, <code>capteurs /?</code>, <code>capteurs /demo /boucle /f</code> (arrêt par une touche) ; Fenêtre OS/2 : <code>capteurs</code> (rapport dans la fenêtre), <code>capteurs /pm /demo /f</code> (fenêtre PM). <code>CAPTEURS /TEST</code> sur COM1 avec les processeurs imités <code>-cpu Skylake-Client</code> (Intel modèle 5Eh : QEMU n'annonce pas le DTS, MSR non lus), <code>-cpu EPYC</code> (AMD famille 17h : pont racine 8086:1237, SMN non lu) et <code>-cpu Opteron_G3</code> (AMD famille 10h : pas de fonction PCI 00:18.3) : détection sans arrêt du programme, « aucun capteur ».

<b>Limites</b> : <b>pas encore essayé sur une vraie machine</b> (QEMU n'imite aucun capteur) ; un seul cœur est lu par le MSR 19Ch (celui où tourne le programme) ; les diviseurs des tensions propres à une carte ne sont pas connus (valeurs de la fiche de la puce) ; les ventilateurs des NCT6775F/6776F, les NCT6106/6116 et les AMD famille 15h modèles 60h et suivants ne sont pas lus ; pas de température des disques (SMART), ni des cartes graphiques.

## Configuration des unités (DDINSTAL.PAS) (nouveau, demande 165)

<b>Configuration des unités</b> (Système OS2-Zero → <b>Configuration du système</b>, <code>C:\DDINSTAL.EXE</code>, source <a href="https://github.com/gladir/OS2-0/blob/main/DDINSTAL.PAS">DDINSTAL.PAS</a>) installe des pilotes de périphériques livrés avec leur <b>profil .DDP</b> (Device Driver Profile), comme l'objet Device Driver Install d'OS/2 Warp. C'est un seul fichier Pascal, compilé par OS2PC avec les autres programmes de la racine. L'objet (icône dessinée en GPI : une disquette, une flèche rouge et une carte verte) n'est affiché que si le fichier existe ; il est placé après le Gestionnaire de périphériques.

<img width="640" height="480" alt="OS2-Zero : dossier Configuration du système avec les objets Date et heure et Configuration des unités" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CONFIG_SYSTEME_165.png" />

La fenêtre est une boîte grise à la Warp 3 : <b>Répertoire source</b> (<code>A:\</code> par défaut, la disquette du fabricant), <b>Répertoire de destination</b> (<code>C:\</code>, où sont les pilotes d'OS2-Zero), chacun avec un bouton <b>Parcourir...</b>, le fichier de configuration modifié (le CONFIG.SYS du lecteur de démarrage, variable <code>OS2_BOOTDRIVE</code>) et les boutons <b>Installer</b>, <b>Annuler</b> (quitte) et <b>Aide</b> (aussi F1 ; F3 ou Échap quittent).

<img width="640" height="480" alt="OS2-Zero : Configuration des unités, répertoires source et destination" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DDINSTAL.png" />

<b>Parcourir...</b> ouvre une petite boîte de choix d'un répertoire : le chemin (modifiable), les sous-répertoires, <code>[..]</code> et les unités (<code>[-C-]</code>) ; Entrée ou un double clic entre dans un répertoire, et le nombre de profils .DDP du répertoire affiché est donné en vert.

<img width="640" height="480" alt="OS2-Zero : Configuration des unités, choix du répertoire source C:\DDINSTAL (2 profils)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DDINSTAL_PARCOURIR.png" />

<b>Installer</b> lit tous les profils .DDP du répertoire source (32 au plus) et ouvre la boîte <b>Sélection des pilotes</b> : une case à cocher devant chaque pilote (clic ou barre d'espacement ; bouton <b>Tout cocher</b>) et le détail du dernier pilote touché : nom du profil, clé, fichiers copiés, lignes mises dans CONFIG.SYS (macro <code>$PATH$</code> déjà remplacée), balises sans effet. Sans profil, un message invite à insérer la disquette ou à choisir un autre répertoire.

<img width="640" height="480" alt="OS2-Zero : Configuration des unités, sélection des pilotes (Sound Blaster 16 coché)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DDINSTAL_SEL.png" />

Après Installer, les fichiers sont copiés du répertoire source dans celui de destination (remplacés s'ils existent), CONFIG.SYS est d'abord copié sous le premier nom libre <code>CONFIG.001</code>, <code>CONFIG.002</code>... (chaque installation garde la version d'avant), puis mis à jour ; le message final donne le nombre de fichiers copiés, de lignes ajoutées, remplacées ou déjà présentes, le nom de la copie de sauvegarde et invite à redémarrer (sur le CD en direct, il rappelle que les fichiers écrits ne vivent qu'en mémoire jusqu'à l'arrêt).

<img width="640" height="480" alt="OS2-Zero : Configuration des unités, fin de l'installation (copie de sauvegarde C:\CONFIG.001)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DDINSTAL_FIN.png" />

<b>Le profil .DDP</b> (sous-ensemble du format d'OS/2) est un fichier texte : une balise seule sur sa ligne commence une section, les lignes non vides qui suivent en sont le contenu.

<table>
	<tr><th>Balise</th><th>Rôle</th></tr>
	<tr><td><code>:TITLE.</code></td><td>Nom du pilote montré dans la liste (plusieurs lignes mises bout à bout) ; sans titre, le nom du .DDP.</td></tr>
	<tr><td><code>:KEY.</code></td><td>Clé du pilote (montrée dans le détail).</td></tr>
	<tr><td><code>:FILES.</code></td><td>Un fichier par ligne (premier mot), cherché dans le répertoire source et copié dans le répertoire de destination.</td></tr>
	<tr><td><code>:CONFIG.SYS.</code> (ou <code>:CONFIG.</code>)</td><td>Lignes à mettre dans CONFIG.SYS ; <code>$PATH$</code> devient le répertoire de destination sans la barre finale (<code>DEVICE=$PATH$\X.SYS</code> → <code>DEVICE=C:\X.SYS</code>).</td></tr>
	<tr><td>autres (<code>:README.</code>, <code>:MODE.</code>, <code>:EXECUTE.</code>...)</td><td>Lues mais sans effet (signalées dans le détail). Une ligne qui commence par <code>;</code> est un commentaire (extension d'OS2-Zero). Un profil sans fichier ni ligne de CONFIG.SYS est ignoré.</td></tr>
</table>

<b>Mise à jour de CONFIG.SYS</b> : une ligne déjà présente (sans tenir compte des majuscules) ne change rien ; <code>SET NOM=</code> remplace la ligne <code>SET NOM=</code> existante à sa place ; <code>IFS=</code>, <code>DEVICE=</code>, <code>BASEDEV=</code>, <code>RUN=</code> et <code>CALL=</code> remplacent la ligne du même mot-clé qui charge un fichier du même nom (paramètres changés) ; <code>DEVINFO=xxx,</code> remplace celle du même périphérique ; un autre <code>MOT=</code> (LIBPATH, CODEPAGE...) remplace la ligne du même mot-clé ; sinon la ligne est ajoutée à la fin. Les lignes REM ne sont jamais touchées et les fins de ligne du fichier sont gardées (CR LF, ou LF seul comme le CONFIG.SYS du CD). Ce que le noyau d'OS2-Zero sait charger : <code>IFS=</code> (HPFS, NTFS, FAT32, SMB, VBOXSF...), <code>RUN=</code>, les variables <code>SET AUDIODRIVER=</code> (SBAUDIO, ICHAUDIO, ESAUDIO), <code>SET BLASTER=</code>, <code>SET NETDRIVER=</code> (E1000, PCNET, ENA, XENNET), <code>DEVINFO=KBD</code>, <code>COUNTRY=</code>, <code>CODEPAGE=</code>, <code>LIBPATH=</code>... ; <code>DEVICE=</code> et <code>BASEDEV=</code> sont acceptées sans effet (pilotes 16 bits d'OS/2).

<b>Exemples</b> : le répertoire <code>C:\DDINSTAL</code> (source <code>IMAGE/DDINSTAL/</code>, recopié par <code>KERNEL/BUILD.sh</code> et <code>BUILD.BAT</code>, et sur le disque dur par l'installation) contient <code>SBLASTER.DDP</code> (carte son Sound Blaster 16 : <code>SBAUDIO.DLL</code>, <code>SET AUDIODRIVER=SBAUDIO</code>, <code>SET BLASTER=A220 I5 D1 H5 T6</code>) et <code>PCNET.DDP</code> (carte réseau AMD PCnet : <code>PCNET.DLL</code>, <code>SET NETDRIVER=PCNET</code>), avec ces deux pilotes ; choisir <code>C:\DDINSTAL</code> comme répertoire source pour les essayer.

<b>Paramètres</b> : <code>/SOURCE:rép</code> et <code>/DEST:rép</code> (valeurs de départ), <code>/TEST</code> : 30 essais sans fenêtre, résultats sur COM1 (clés des lignes de CONFIG.SYS, macro <code>$PATH$</code>, lecture d'un profil d'essai sur deux lignes de titre, installation dans <code>C:\DDTEST</code> et <code>C:\DDDEST</code> avec copie de sauvegarde, seconde installation sans ligne en double, fichier ou CONFIG.SYS absent, profils de <code>C:\DDINSTAL</code> ; fichiers d'essai retirés à la fin).

<b>Essais</b> (QEMU, CD en direct) : <code>DDINSTAL /TEST</code> lancé par STARTUP.CMD : « 30 OK, 0 ECHEC ». Objet du dossier Configuration du système → fenêtre ; Installer avec <code>A:\</code> (aucune disquette) : message ; Parcourir... → <code>[-C-]</code> → <code>[DDINSTAL]</code> (« 2 profil(s) ») → OK ; Installer → les deux pilotes listés, Sound Blaster coché, détail affiché ; Installer : « 1 fichier(s) copié(s) dans C:\ ... 2 ligne(s) ajoutée(s) ... copie de sauvegarde : C:\CONFIG.001 ». Dans une session OS/2 plein écran, <code>TYPE C:\CONFIG.SYS</code> montre <code>SET AUDIODRIVER=SBAUDIO</code> et <code>SET BLASTER=A220 I5 D1 H5 T6</code> à la fin, <code>DIR C:\CONFIG.*</code> montre CONFIG.001 (593 octets, le fichier d'avant) et CONFIG.SYS. Après un redémarrage : Tout cocher puis Installer (2 fichiers, 3 lignes ajoutées), puis Sound Blaster seul à nouveau : « 0 ligne(s) ajoutée(s), 0 remplacée(s), 2 déjà présente(s) ; copie de sauvegarde : C:\CONFIG.002 » (CONFIG.SYS de 666 octets, fins de ligne LF gardées). Aide et Annuler essayés.

<b>Limites</b> : pas essayé sur un disque dur installé (sur le CD en direct, C: s'écrit dans le disque virtuel en mémoire : le redémarrage avec le nouveau CONFIG.SYS n'a pas été essayé) ; les profils d'OS/2 d'origine qui ajoutent des pilotes 16 bits (<code>DEVICE=</code>, <code>BASEDEV=</code>) s'installent, mais ces lignes restent sans effet dans OS2-Zero ; les balises <code>:EXECUTE.</code>, <code>:MODE.</code> et la demande de disquettes successives (<code>:DISKNAME.</code>) ne sont pas gérées ; les textes de l'application sont en français seulement (le nom de l'objet est traduit dans les langues du bureau).

## Son (SOUND.PAS) (nouveau, demande 174)

Le dossier <b>Configuration du système</b> n'avait aucun objet pour le son : pas de volume, pas d'égaliseur, pas de sons du système. L'objet <b>Son</b> (Système OS2-Zero → Configuration du système, <code>C:\SOUND.EXE</code>, source <a href="https://github.com/gladir/OS2-0/blob/main/SOUND.PAS">SOUND.PAS</a>) réunit ce que Warp répartit entre les objets Son, Contrôle du volume et Configuration multimédia (MMPM/2). C'est un seul fichier Pascal compilé par OS2PC avec les autres programmes de la racine ; l'objet (icône dessinée en GPI : un haut-parleur gris et trois ondes bleues) n'est affiché que si le fichier existe, après Configuration des unités. Il fait partie du composant Multimédia de l'installation (il importe MDM.DLL).

<img width="640" height="480" alt="OS2-Zero : dossier Configuration du système avec l'objet Son" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CONFIG_SYSTEME_SON.png" />

La fenêtre est un <b>carnet à reliure</b> à la Warp 3 (spirale à gauche, onglets à droite, « Volume - Page 1 sur 1 » en bas) de quatre pages. Un clic sur un onglet, ou Ctrl+Pg.Suiv. / Ctrl+Pg.Préc. (Alt aussi), change de page ; Tab et Maj+Tab passent d'un contrôle à l'autre, Alt + la lettre soulignée va au contrôle, F1 donne l'aide de la page, Échap ferme. Les curseurs sont une classe de fenêtre du programme (<code>SonCurseur</code>) : flèches (1 cran), Pg.Préc./Pg.Suiv. (10 crans, ou 3 dB), Début et Fin, glissement à la souris ; la valeur est écrite à côté.

<b>Volume</b> : volume général, balance (gauche - centre - droite), case <b>Couper le son</b>, et les volumes par source : <b>Son numérique</b> (tout ce que joue MDM.DLL : Audio numérique, Lecteur MP3, vidéo, jeux, émulateurs, sons du système), <b>Synthé (MIDI)</b>, <b>CD audio</b>, <b>Ligne</b> et <b>Micro (écoute)</b>. Le son numérique est réglé par MDM.DLL elle-même (même résultat sur toutes les cartes, loi en carré : 50 % = -12 dB) ; les sources analogiques par le mélangeur de la carte (nouvelle commande 9 <code>MELANGEUR</code> des pilotes ICHAUDIO, SBAUDIO et ESAUDIO) : une source que la carte n'a pas est grisée (l'AC'97 n'a pas de synthé).

<img width="640" height="480" alt="OS2-Zero : objet Son, page Volume" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SON_VOLUME.png" />

<b>Égaliseur</b> : case <b>Activer l'égaliseur</b>, préamplification et dix bandes d'une octave (31, 62, 125, 250, 500 Hz, 1, 2, 4, 8 et 16 kHz ; -12 à +12 dB) en curseurs verticaux, et les préréglages <b>Plat, Rock, Pop, Jazz, Classique, Voix, Graves +, Aigus +</b> (la préamplification est mise à la moitié du gain le plus fort, en négatif, pour ne pas écrêter). L'égaliseur est appliqué en temps réel par MDM.DLL à tout le son, au moment où chaque trame est écrite dans l'anneau de la carte : il n'ajoute aucun retard. Une bande à 0 dB ne coûte rien ; la ligne <b>Charge du processeur</b> donne la part mesurée (RDTSC) pendant qu'un son joue.

<img width="640" height="480" alt="OS2-Zero : objet Son, page Égaliseur, préréglage Rock" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SON_EGALISEUR.png" />

<b>Sons</b> : case <b>Activer les sons du système</b>, liste des événements et de leur fichier WAV, champ <b>Fichier</b> (modifiable, Entrée l'enregistre et le fait entendre), boutons <b>Écouter</b>, <b>Parcourir...</b> (choix d'un .WAV : répertoires, <code>[..]</code>, unités), <b>Aucun</b> et <b>Par défaut</b>, et le volume des sons du système. Les événements et leurs sons par défaut (fichiers WAV courts et originaux, 22 050 Hz, 16 bits, mono, fabriqués par <code>TOOLS/MKSONS.PY</code>) :

<table>
	<tr><th>Événement</th><th>Son par défaut</th><th>Joué par</th></tr>
	<tr><td>Démarrage du système</td><td>SYSDEMAR.WAV (accord montant)</td><td>PMSHELL, à l'ouverture du bureau</td></tr>
	<tr><td>Arrêt du système</td><td>SYSARRET.WAV (accord descendant)</td><td>PMSHELL, avant l'arrêt (attend la fin du son, 3 s au plus)</td></tr>
	<tr><td>Avertissement, Information, Erreur</td><td>SYSAVERT.WAV, SYSINFO.WAV, SYSERREU.WAV</td><td>PMWIN : <code>WinAlarm</code> (WA_WARNING, WA_NOTE, WA_ERROR) et les boîtes de message</td></tr>
	<tr><td>Question</td><td>SYSQUEST.WAV</td><td>PMWIN : boîte de message MB_QUERY</td></tr>
	<tr><td>Ouverture, fermeture, réduction, agrandissement d'une fenêtre</td><td>aucun (SYSOUVRE, SYSFERME, SYSREDUI, SYSAGRAN.WAV fournis)</td><td>PMWIN : fenêtre principale d'un programme (cadre enfant du bureau avec FCF_TASKLIST)</td></tr>
	<tr><td>Début d'un glisser</td><td>aucun (SYSGLISS.WAV fourni)</td><td>PMSHELL</td></tr>
	<tr><td>Dépôt, Suppression</td><td>SYSDEPOS.WAV, SYSSUPPR.WAV</td><td>PMSHELL (glisser-déposer, suppression d'un objet)</td></tr>
</table>

<img width="640" height="480" alt="OS2-Zero : objet Son, page Sons, SYSOUVRE.WAV choisi pour l'ouverture d'une fenêtre" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SON_SONS.png" />

Un son du système se mêle au son d'un programme qui joue (il est superposé dans le mélange, sans l'interrompre). Sinon il est joué par un fil de lecture du <b>bureau</b> : MDM.DLL envoie le message <code>WM_SYSSOUND</code> à PMSHELL (hôte des sons du système, <code>MDMMIXER</code> 11), pour qu'un programme qui se termine juste après sa boîte de message n'emporte pas le fil qui joue le son. Sans carte son, sans fichier ou avec les sons désactivés, <code>WinAlarm</code> fait le bip du haut-parleur comme avant (si l'alarme du système est active).

<b>Matériel</b> : carte détectée et pilote (MDMAUDIOINFO), possibilités, voies du mélangeur de la carte, <code>AUDIODRIVER</code>, avance des flux (<code>AUDIOLEAD</code>), format de la carte pendant le son d'essai (MDMCARDFORMAT), étages de l'égaliseur ; boutons <b>Son d'essai</b> (accord do-mi-sol produit par le programme, joué au volume 100 du programme) et <b>Détecter à nouveau</b> (MDMDETECT). Sans carte, un message rouge dit pourquoi (raison donnée par chaque pilote) et quoi faire (QEMU <code>-device AC97</code>, <code>ES1370</code> ou <code>SB16</code> ; VirtualBox ; <code>SET AUDIODRIVER</code>).

<img width="640" height="480" alt="OS2-Zero : objet Son, page Matériel (AC'97, format pendant le son d'essai)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SON_MATERIEL.png" />

<img width="640" height="480" alt="OS2-Zero : objet Son, page Matériel sans carte son" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SON_SANSCARTE.png" />

<b>Réglages du système</b> : les réglages sont ceux de MDM.DLL (nouveau point d'entrée <code>MDMMIXER</code>), dont les données sont globales : ils valent pour tout le système, programmes déjà lancés compris, dès que le curseur bouge. Ils sont écrits dans OS2.INI (application <code>MMPM2_Son</code>, clé <code>MELANGEUR</code> ; fichiers des événements : application <code>MMPM2_AlarmSounds</code>) une seconde après le dernier changement et à la fermeture, et relus par MDM.DLL à son premier appel (au démarrage du bureau). <b>Annuler</b> rend les valeurs de l'ouverture du carnet, <b>Par défaut</b> celles d'origine (général 80, balance au centre, son numérique 100, synthé et CD 80, ligne 60, micro 0, égaliseur arrêté, sons du système 80).

<b>Accès rapide</b> : un objet <b>Volume</b> (haut-parleur) est ajouté au LaunchPad : il ouvre <code>SOUND /VOLUME</code>, une petite fenêtre avec le volume général (curseur vertical, flèches et Pg.Préc./Pg.Suiv.) et la case Couper le son. Il fait partie des objets par défaut du LaunchPad (un LaunchPad déjà personnalisé, gardé dans OS2.INI, ne le reçoit pas : on peut y déposer l'objet Son). Warp 3 n'avait pas d'icône de volume permanente (elle est venue avec le WarpCenter de Warp 4) : le LaunchPad est l'endroit qui suit l'esprit de Warp 3.

<img width="640" height="480" alt="OS2-Zero : fenêtre Volume ouverte par l'objet Volume du LaunchPad" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SON_VOLUME_LP.png" />

<b>Paramètres</b> : <code>/VOLUME</code> (petite fenêtre Volume), <code>/PAGE:n</code> (page de départ, 1 à 4), <code>/TEST</code> : essai sans fenêtre, résultats sur COM1. Un son de 20 s à trois fréquences (62 Hz, 1 kHz, 8 kHz) est joué pendant que le programme change, toutes les 2 s (synchronisé sur MDMPOSITION), le volume général, la coupure, la balance, le son numérique et l'égaliseur, puis un son du système est superposé et joué seul ; les réglages d'OS2.INI sont remis à la fin.

<b>Essais</b> (QEMU, CD en direct, sans KVM, <code>-audiodev wav</code> : le son produit est mesuré dans le fichier WAV, niveaux par fréquence par transformée de Fourier) : <code>SOUND /TEST</code> avec l'AC'97, la Sound Blaster 16 et l'ES1370 donne les <b>mêmes résultats sur les trois cartes</b> :

<table>
	<tr><th>Réglage</th><th>Attendu</th><th>Mesuré (62 Hz / 1 kHz / 8 kHz)</th></tr>
	<tr><td>Général 50 %</td><td>-12 dB</td><td>-12,1 dB</td></tr>
	<tr><td>Couper le son 2 s</td><td>silence</td><td>un seul silence, de 2,00 s (aucun autre trou de plus de 3 ms dans les 20 s)</td></tr>
	<tr><td>Balance à gauche / à droite</td><td>une voie seule</td><td>gauche -11,6 dB et droite muette / l'inverse</td></tr>
	<tr><td>Son numérique 70 %</td><td>-6,2 dB</td><td>-6,2 dB</td></tr>
	<tr><td>Égaliseur : 1 kHz +12 dB</td><td>+12 dB à 1 kHz</td><td><b>+11,8 dB</b> à 1 kHz ; -0,5 à -0,8 dB ailleurs</td></tr>
	<tr><td>Graves + (préampli -5 dB)</td><td>graves relevées</td><td>+5,8 / -4,6 / -5,0 dB</td></tr>
	<tr><td>Rock (préampli -3 dB)</td><td>creux au milieu</td><td>+2,3 / -3,8 / +1,5 dB</td></tr>
</table>

Le réglage s'entend environ 0,37 s après le geste avec MDMPLAY (le son déjà écrit dans l'anneau de la carte). Il agit aussi sur un programme déjà lancé : pendant que le Lecteur MP3 joue AURORE.MP3, la fenêtre Volume du LaunchPad met le son à 0 (silence) puis à 100 (+3,2 dB par rapport à 80, 3,9 dB attendus : la musique elle-même varie). <b>Coût de l'égaliseur</b> (Rock, 10 étages et la préamplification, 44 100 Hz stéréo, QEMU sans KVM, donc bien plus lent qu'une vraie machine) : 6,9 % du processeur (AC'97), 5,9 % (SB16), 5,7 % (ES1370) ; tout le remplissage de la carte prend 9,6 à 12,1 % avec l'égaliseur et 3,0 à 3,4 % sans. Les sons du système ont été entendus dans le fichier WAV : démarrage (accord do-sol-do-mi), Information (boîte de l'aide de l'objet Son, jouée par le bureau), Question puis Arrêt (bouton Arrêt du LaunchPad), Ouverture et Fermeture d'une fenêtre (après avoir choisi SYSOUVRE et SYSFERME par Parcourir... : fermeture du carnet, ouverture et fermeture de la fenêtre Volume), SYSINFO superposé au son d'essai. La persistance a été vérifiée : volume général mis à 85 dans la fenêtre Volume, puis <code>SOUND /TEST</code> (qui remet les valeurs par défaut puis relit OS2.INI) : la fenêtre Volume montre de nouveau 85. Sans carte (QEMU sans carte son), la page Matériel donne le message et la raison de chaque pilote.

<b>Corrigé en passant</b> : MDM.DLL appelait les fonctions exportées d'autres DLL (WinPostMsg de PMWIN pour MM_MCINOTIFY) en empilant les paramètres dans l'ordre inverse de la convention des exportations d'OS2PC (premier paramètre au sommet de la pile) ; la notification MCI (<code>notify</code>) est maintenant postée à la bonne fenêtre.

<b>Limites</b> : pas essayé sur une vraie carte ni avec la Sound Blaster Pro (mélangeur à quartets) ; dans QEMU, les mélangeurs SB16 et ES1370 ne changent pas le son enregistré, et l'AC'97 de QEMU lit le registre PCM autrement que la norme : c'est pourquoi le son numérique est réglé par MDM.DLL et les voies générale et numérique de la carte restent à 0 dB ; les sources analogiques (synthé, CD, ligne, micro) n'ont donc pas pu être écoutées ; avec MDMPLAY, un réglage s'entend après le son déjà écrit dans l'anneau (0,37 s) ; un seul son du système à la fois (un nouveau remplace le précédent) ; la bande de 16 kHz est sautée quand la carte tourne à 32 kHz ou moins ; les textes de l'application sont en français seulement (le nom de l'objet est traduit dans les langues du bureau).

<b>Corrigé (demande 188) : onglets du carnet à la souris, Pg.Suiv. et Pg.Préc.</b> Un clic sur un onglet ne changeait pas de page, et Pg.Suiv. / Pg.Préc. ne faisaient rien. Pour la souris, la procédure de la fenêtre avait une variable locale <code>Ch</code> (le caractère reçu par WM_CHAR) ; Pascal ne distinguant pas les majuscules, elle cachait la constante <code>CH</code> (hauteur de la fenêtre, 420) qui sert à retourner la coordonnée verticale du clic : le calcul de l'onglet touché lisait la variable au lieu de la hauteur, et aucun onglet n'était trouvé. La variable est renommée. Pour le clavier, les touches allaient au contrôle qui a le focus (un curseur, une liste), qui gardait Pg.Suiv. / Pg.Préc. pour lui : la boucle des messages les prend maintenant avant tout contrôle du carnet (sauf dans la petite fenêtre Volume et dans une boîte ouverte) et passe à la page suivante ou précédente, en boucle. Sur un curseur, Ctrl+flèches fait le grand pas (10, ou 3 dB) que faisaient Pg.Suiv. / Pg.Préc. Essai dans QEMU : clic sur les onglets Égaliseur et Sons ; depuis Sons, Pg.Suiv. donne Matériel, deux Pg.Préc. donnent Égaliseur ; le focus sur le curseur Pré (deux Tab), Pg.Suiv. donne Sons.

<b>Nouveau (demande 189) : réglages en ligne de commande et aide.</b> <code>SOUND /?</code> affiche l'aide, et <code>SOUND</code> suivi de réglages (<code>/GENERAL:n</code>, <code>/BALANCE:n</code>, <code>/MUET</code>, <code>/NUMERIQUE:n</code>..., <code>/EGALISEUR:OUI</code>, <code>/PREAMPLI:n</code>, <code>/EQ:b1,...,b10</code>, <code>/BANDE:f:n</code>, <code>/PREREGLAGE:nom</code>, <code>/SONS:OUI</code>, <code>/VOLSONS:n</code>, <code>/DEFAUT</code>, <code>/ETAT</code>) les applique sans fenêtre par MDM.DLL, les garde dans OS2.INI et affiche l'état ; un paramètre faux ne change rien (code de retour 1). Le carnet ouvert ensuite montre les nouveaux réglages. Détails et tableau : [Commande SOUND](Commandes#commande-sound--régler-le-son-et-légaliseur-soundpas).

<img width="720" height="400" alt="SOUND /GENERAL:45 /BALANCE:30 /MUET /PREREGLAGE:JAZZ" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SOUND_REGLAGES.png" />

## Gestion de l'alimentation (APPS/ALIMENT.PAS) (nouveau, demande 225)

<b>Nouveau (demande 225).</b> L'objet <b>Gestion de l'alimentation</b> (Système OS2-Zero → <b>Configuration du système</b>, <code>C:\ALIMENT.EXE</code>, source <a href="https://github.com/gladir/OS2-0/blob/main/APPS/ALIMENT.PAS">APPS/ALIMENT.PAS</a>) dit ce que fait vraiment OS2-Zero de l'alimentation de l'ordinateur et permet d'en changer les réglages. Rien n'y est inventé : tout ce qui est affiché vient du noyau (opération <code>KrnDiskCtl 40</code>, procédure <code>PwrCtl</code> d'OS2KRNL.PAS, la même que celle de la commande [POWER](Commandes#commande-power--gestion-de-lalimentation-powerpas)), et ce qu'OS2-Zero ne sait pas faire est marqué « non disponible ». L'objet (icône dessinée en GPI : une fiche électrique grise, son cordon noir et un éclair jaune) n'est affiché que si le fichier existe ; il est placé avant Pays. Il fait partie du composant de base de l'installation.

<img width="640" height="480" alt="OS2-Zero : dossier Configuration du système avec l'objet Gestion de l'alimentation" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ALIMENTATION_DOSSIER.png" />

La fenêtre est un carnet à la façon d'OS/2 Warp (reliure à spirale, onglets à droite, flèches de page, comme Configuration TCP/IP), avec les menus Fichier (Appliquer, Annuler les modifications, Valeurs par défaut, Quitter), Alimentation (Éteindre l'écran maintenant, Arrêter l'ordinateur..., Redémarrer...), Affichage (les pages, Page suivante et précédente, Actualiser F5) et Aide (aide générale F1, aide sur la page, Informations sur le produit), et les boutons <b>Appliquer</b>, <b>Annuler</b>, <b>Par défaut</b> et <b>Aide</b> sous le carnet. <code>ALIMENT /PAGE:n</code> ouvre la page n (1 à 3).

<ul>
	<li><b>Situation</b> (mise à jour chaque seconde) : source d'alimentation (« secteur » quand les tables ACPI ne déclarent aucune batterie ; une batterie déclarée dans la DSDT, EISAID PNP0C0A, est signalée, mais sa charge n'est pas lue : il faudrait un interpréteur AML ; « inconnue » sans tables ACPI), économie d'énergie active ou non, réglage (celui de POWER), temps de repos du processeur pendant la dernière seconde (tops de la minuterie à 100 Hz passés processeur arrêté par HLT), écran allumé ou éteint et délai d'extinction appliqué, temps depuis la dernière touche ou le dernier mouvement de la souris, mise en veille (non disponible) ; matériel : APM (absent : le noyau 32 bits n'appelle jamais le BIOS APM), ACPI (révision de la RSDP, constructeur), mode ACPI activé ou non (bit SCI_EN), type de machine déclaré par la FADT, mise hors tension (ACPI, état S5, ou ports de QEMU, Bochs et VirtualBox), bouton d'alimentation (présent si la FADT le déclare, mais non géré : le noyau ne reçoit pas les interruptions SCI).</li>
	<li><b>Économie</b> : les quatre réglages de POWER (ADV:REG par défaut et ADV:STD : processeur arrêté au repos ; ADV:MIN : de plus, écran éteint au bout de 5 minutes si aucun délai n'est choisi ; ADV:MAX : aucune économie, processeur jamais arrêté, écran jamais éteint), « Éteindre après n minutes sans clavier ni souris » (1 à 240 ; une autre valeur est refusée par un message) et le bouton <b>Éteindre l'écran maintenant</b>. La première touche ou le premier mouvement de la souris rallume l'écran. Appliquer met les réglages en service tout de suite, jusqu'au redémarrage.</li>
	<li><b>Arrêt</b> : <b>Arrêter l'ordinateur...</b> et <b>Redémarrer...</b>, après confirmation, par le même chemin que la commande <code>SHUTDOWN</code> et l'objet Arrêt du bureau (<code>DosShutdown</code>, puis <code>KrnDiskCtl 16</code> : fichiers écrits et mise hors tension ACPI, ou <code>KrnDiskCtl 9</code> : redémarrage) ; la mise en veille et le bouton d'alimentation y sont marqués non disponibles.</li>
</ul>

<img width="640" height="480" alt="Gestion de l'alimentation : page Situation (secteur, économie d'énergie active, ADV:REG, temps de repos 99 %, ACPI révision 0)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ALIMENTATION.png" />

<img width="640" height="480" alt="Gestion de l'alimentation : page Économie, ADV:MIN et écran éteint après 3 minutes appliqués" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ALIMENTATION_ECO.png" />

Les réglages sont ceux du noyau : la commande POWER et cette fenêtre disent toujours la même chose. <code>POWER ADV:MAX</code> tapé dans une invite pendant que la fenêtre est ouverte coche ADV:MAX à la seconde suivante (barre d'état : « Réglage changé par la commande POWER ») et la page Situation montre alors l'économie d'énergie inactive et un temps de repos de 0 % :

<img width="640" height="480" alt="Gestion de l'alimentation après POWER ADV:MAX : économie d'énergie inactive, temps de repos 0 %" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ALIMENTATION_MAX.png" />

<img width="640" height="480" alt="Gestion de l'alimentation : page Arrêt (arrêter, redémarrer ; mise en veille et bouton d'alimentation non disponibles)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ALIMENTATION_ARRET.png" />

Pour cette fenêtre, l'extinction de l'écran du noyau a été revue : elle met à 0 le bit PAS du contrôleur d'attributs du VGA (seule la couleur du bord, noire, est affichée ; la mémoire de la carte n'est pas touchée) et, au rallumage, avance le compteur des bascules de session : PM redessine tout l'écran, comme au retour d'une session plein écran. (Sous QEMU en mode VESA, sans ce rafraîchissement, seules les lignes redessinées ensuite réapparaissaient.)

<b>Essais</b> (QEMU, CD en direct) : objet du dossier Configuration du système → fenêtre ; les trois pages, onglets et aides ; ADV:MIN avec extinction après 2 minutes appliqué, puis <code>POWER</code> dans la console série (ADV:MIN, « après 2 min sans clavier ni souris ») ; <code>POWER ADV:MAX</code> dans la console série → la fenêtre suit ; ADV:MIN avec 1 minute : écran noir au bout de 72 s, rallumé par une touche (Maj), image entière ; Éteindre l'écran maintenant puis Maj (le message de la barre d'état s'efface au rallumage) ; délai 999 refusé ; Par défaut ; Redémarrer → Oui (nouvel écran de démarrage du noyau sur COM1) ; Arrêter l'ordinateur → Non, puis → Oui (le processus QEMU se termine : mise hors tension ACPI).

## COS (Cray-1) (APPS/COS.PAS) (nouveau, demande 399)

<img width="640" height="480" alt="OS2-Zero : COS (Cray-1) en fenêtre : job interactif, CFT compile une boucle DO, LDR l'exécute, STATUS" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/COS_FENETRE.png" />

**COS.EXE** (source [`APPS/COS.PAS`](https://github.com/gladir/OS2-0/blob/main/APPS/COS.PAS), un seul fichier) est une station du **COS** (*Cray Operating System*, versions 1.x), le système d'exploitation par lots du superordinateur **Cray-1** de Cray Research. On y tape les instructions de contrôle (*control statements*) de COS une par une, comme à un terminal relié au Cray, ou l'on soumet un paquet de cartes (un fichier job) en traitement par lots. Tout est **réécrit en Pascal** : le processeur des instructions de contrôle, les jeux de données, le catalogue des jeux permanents, l'assembleur CAL, un sous-ensemble du compilateur Fortran CFT et l'émulateur du processeur du Cray-1. Le dossier **Système OS2-Zero** reçoit deux objets :

<ul>
<li><b>COS (Cray-1) en fenêtre</b> (<code>COS</code>) : une fenêtre de Presentation Manager de 80 colonnes sur 25 lignes (police 8 × 16 du VGA en cellules de 7 points : la fenêtre tient dans l'écran de 640 × 480), texte vert sur noir, avec les menus Fichier (Soumettre un job..., Soumettre un exemple, Quitter), Édition (Copier, Coller, Tout sélectionner, avec le presse-papiers de PM ; sélection à la souris, double clic sur un mot), Job (État du job, Journal du job, Liste des exemples, Fin du job, Interrompre le programme), Affichage (texte vert, blanc ou ambre, gardé dans <code>C:\COS\COS.CFG</code> ; effacer l'écran) et Aide (instructions de contrôle, utilisation de la station, À propos).</li>
<li><b>COS (Cray-1) plein écran</b> (<code>COS /PLEIN</code>) : sa propre session texte de 80 × 25 (Alt+F4 ou <code>BYE</code> pour quitter, Ctrl+Échap revient au bureau).</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : objets COS (Cray-1) en fenêtre et COS (Cray-1) plein écran du dossier Système OS2-Zero" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/COS_DOSSIER.png" />

L'icône de la fenêtre montre le Cray-1, la tour en C à panneaux rouges posée sur sa banquette, avec une petite fenêtre de la station ; celle du plein écran, le moniteur noir de la station où s'affiche COS en vert.

### Un job COS

Un job commence par <code>JOB,JN=nom.</code> puis <code>ACCOUNT,US=utilisateur.</code> ; viennent ensuite les instructions de la forme <code>VERBE,MOTCLE=valeur,MOTCLE=v1:v2.</code> (séparateur <code>,</code> ou <code>(</code>, fin <code>.</code> ou <code>)</code>, commentaire après la fin, lignes commençant par <code>*</code>). <code>EXIT.</code> termine le job : COS affiche alors sa sortie (<code>$OUT</code>), puis le **journal du job** (heure, temps UC, origine CSP, USER ou PDM, message) et le bilan comptable (temps UC, instructions et périodes d'horloge du Cray-1, instructions de contrôle, champ du job, secteurs, jeux permanents). La sortie complète est aussi écrite dans <code>C:\COS\OUT\nom.LST</code>. Dans un fichier job, une ligne <code>/EOF</code> sépare les instructions des fichiers de données suivants du jeu <code>$IN</code> (source lu par CAL ou CFT, données lues par le programme) ; en job interactif, une instruction qui lit <code>$IN</code> fait passer la station à l'invite <code>$IN&gt;</code> (<code>/EOF</code> termine la saisie). Après une fin anormale, COS saute jusqu'au <code>EXIT</code> suivant et reprend après lui, comme le vrai COS.

<ul>
<li><b>Jeux de données locaux</b> (en mémoire, faits d'enregistrements et de fins de fichier) : ASSIGN, RELEASE, REWIND, SKIPR, SKIPF, SKIPD, COPYR, COPYF, COPYD, COPYU, WRITEDS, COMPARE.</li>
<li><b>Jeux de données permanents</b> (PDN, ID, édition ED, rétention RT, propriétaire OWN, mots de passe R, W, M, accès public PAM) : ACCESS, SAVE, DELETE, ADJUST, MODIFY, PERMIT, AUDIT, ACQUIRE. Ils sont rangés dans <code>C:\COS\PDS</code> (catalogue <code>CATALOG.TXT</code> et un fichier par édition) et <b>gardés d'une session à l'autre</b> ; les utilisateurs (ACCOUNT, UPW, NUPW) sont dans <code>C:\COS\PDS\USERS.TXT</code>.</li>
<li><b>Échanges avec OS2-Zero</b> (le « frontal ») : <code>FETCH,DN=,TEXT='fichier'.</code> lit un fichier (relatif à <code>C:\COS</code>), <code>DISPOSE</code> l'imprime dans la sortie (DC=PR), l'écrit dans un fichier (DC=ST) ou le soumet comme job (DC=IN) ; <code>SUBMIT,DN=.</code>.</li>
<li><b>Structures de contrôle</b> : IF, ELSEIF, ELSE, ENDIF, LOOP, EXITLOOP, ENDLOOP, SET et les registres J0 à J7 (ABTCODE et FL en lecture ; opérateurs .EQ. .NE. .LT. .LE. .GT. .GE. .AND. .OR.), procédures PROC/ENDPROC avec paramètres (<code>&amp;DN</code>), CALL,DN= et RETURN.</li>
<li><b>Programmes</b> : <b>CAL</b> (assembleur du Cray-1, listage en octal), <b>CFT</b> (Fortran : PROGRAM, INTEGER, REAL, DIMENSION, PARAMETER, DATA, expressions, fonctions intrinsèques, IF logique, arithmétique et bloc, DO, GO TO, PRINT, WRITE, READ ; comme le vrai CFT, il <b>vectorise</b> les boucles DO simples : tranches de 64 éléments dans les registres V), <b>LDR</b> (charge et exécute une image absolue, AB= en garde une copie), un jeu local contenant une image qui s'exécute comme un verbe, <b>UPDATE</b> (bibliothèque de programmes : *DECK, *IDENT, *INSERT, *DELETE, *COMPILE), DUMPJOB, DUMP et DEBUG après une erreur.</li>
<li><b>Autres</b> : MEMORY, OPTION, SWITCH, ECHO, ROLLJOB, NORERUN, RERUN. Commandes de la station (propres à OS2-Zero) : HELP [verbe], STATUS, SUBMIT fichier, LOGFILE, EXEMPLES, CLS, BYE ; flèches haut et bas : lignes précédentes ; Ctrl+C interrompt le programme du job. Une longue sortie passe par une pagination (Entrée ou espace : page suivante, Q : fin).</li>
</ul>

<table>
<tr><td><img width="320" height="240" alt="COS (Cray-1) : le menu Fichier, Soumettre un exemple" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/COS_MENU.png" /></td>
<td><img width="320" height="240" alt="COS (Cray-1) : le menu Job" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/COS_JOB.png" /></td></tr>
<tr><td><img width="320" height="240" alt="COS (Cray-1) : Fichier, Soumettre un job... (choix d'un fichier .JOB)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/COS_SOUMETTRE.png" /></td>
<td><img width="320" height="240" alt="COS (Cray-1) : HELP, les instructions de contrôle, en texte ambre" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/COS_AIDE.png" /></td></tr>
</table>

### Le processeur du Cray-1, CAL et les images .ABS

L'assembleur **CAL** reprend **CAL.PAS** du dépôt DEV-COOLS de l'auteur (deux passes, encodages du *CRAY-1 Hardware Reference Manual*), complété : instructions mémoire, registres A, S, V, B et T, transferts en bloc, masques et décalages, toutes les opérations scalaires et vectorielles (flottantes, demi-précision, inverse, comptes de population), constantes <code>O'777</code>, <code>D'12</code>, <code>X'FF</code>, réels et chaînes dans CON et DATA, START, attribut « mot » des étiquettes de données. L'émulateur part de **CRAYRUN.PAS** du même dépôt et exécute les deux sortes d'images <code>.ABS</code> (« COS Absolute Binary » de CRAYRUN) :

<ul>
<li>celles de CAL et de CFT de COS.EXE (signature <code>CRAY-1CA</code>) : jeu d'instructions réel du Cray-1 (registres A, S, V, B, T, VL, VM, horloge RT ; tout sauf les canaux d'E/S), format flottant du Cray-1 (exposant de 15 bits, coefficient de 48 bits), temps compté en périodes de 12,5 ns ;</li>
<li>celles d'<code>OS2PC -CCRAY1</code> (et de TPCW32), dont les codes d'opération sont ceux de CRAYRUN et non ceux du vrai Cray-1 : elles passent par un décodeur à part, comme dans CRAYRUN. <code>IMAGE/COS/BONJOUR.PAS</code> est compilé par <code>OS2PC -CCRAY1</code> pendant la construction en <code>C:\COS\BONJOUR.ABS</code>, que BONJOUR.JOB lit par FETCH et exécute.</li>
</ul>

Les programmes parlent à COS par l'instruction <code>EX</code> (convention propre à OS2-Zero : S0 = code + 256 × i) : fin normale ou anormale, message au journal, écriture d'entiers, de réels et de texte dans <code>$OUT</code>, lecture de <code>$IN</code>, fonctions mathématiques, SECOND (temps UC).

### Exemples (C:\COS)

<table>
<tr><th>Job</th><th>Ce qu'il montre</th></tr>
<tr><td>BONJOUR.JOB</td><td>programme Pascal compilé par OS2PC -CCRAY1 : FETCH, exécution comme verbe, LDR,AB=</td></tr>
<tr><td>CALDEMO.JOB</td><td>CAL : boucle scalaire (somme de 1 à 100), registres vectoriels (somme des carrés), sorties par EX</td></tr>
<tr><td>VECTEUR.JOB</td><td>CFT : SAXPY sur 1000 éléments, boucle vectorisée puis scalaire, temps UC par SECOND (accélération d'environ 25)</td></tr>
<tr><td>PDS.JOB</td><td>jeux permanents : SAVE (une édition de plus à chaque passage), ACCESS, PERMIT, DELETE, NA, AUDIT, DISPOSE</td></tr>
<tr><td>PROC.JOB</td><td>PROC/ENDPROC avec paramètres, LOOP/EXITLOOP, IF/ELSEIF/ELSE, SET, CALL,DN=</td></tr>
<tr><td>UPDATE.JOB</td><td>bibliothèque de programmes : création, modification *IDENT/*INSERT/*DELETE, CFT du deck</td></tr>
<tr><td>ERREUR.JOB</td><td>division par zéro : fin anormale, saut à EXIT, DUMPJOB, DEBUG, DUMP</td></tr>
<tr><td>DONNEES.JOB</td><td>CFT : READ des données de $IN, moyenne et écart type</td></tr>
</table>

<img width="640" height="480" alt="COS (Cray-1) : AUDIT,LO=L après deux passages de PDS.JOB dans deux sessions de COS : éditions 1 et 2 du jeu permanent ESSAI" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/COS_PDS.png" />

<img width="720" height="400" alt="COS (Cray-1) plein écran : fin du listage de CALDEMO.JOB, résultats et journal du job" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/COS_PLEIN.png" />

Ligne de commande : <code>COS</code> (fenêtre), <code>COS /PLEIN</code> (plein écran), <code>COS fichier.JOB</code> (job soumis au démarrage), <code>/VERT</code>, <code>/BLANC</code>, <code>/AMBRE</code>, <code>COS /?</code> (syntaxe), <code>COS /TEST "ligne|ligne|..."</code> (les lignes sont tapées à la station et l'écran est écrit sur COM1, pour les essais). Sous Linux, le même source se compile avec Free Pascal (<code>fpc -Mtp -O1</code>) ou <code>os2pc -CLINUX32</code> : la station lit alors l'entrée standard (répertoire <code>./cosdir</code>).

<b>Corrigé en chemin</b> : dans CAL.PAS, une constante écrite comme une expression commençant par un symbole (<code>A1 TABLE+1</code>) était refusée, et sous <code>BASE H</code> la constante <code>0D12</code> était lue comme le décimal 12 ; dans CRAYRUN.PAS, l'adresse des chaînes était masquée sur 16 bits, le code limité à 4096 parcels, l'entrée lue en parcel 200h alors que le code commence en 0, et l'ERR final comptait comme une erreur. Dans OS2PC (<code>TOOLS/OS2PC.PAS</code>), le tampon des parcels de <code>-CCRAY1</code> de l'outil hôte passe de 32768 à 1048576 parcels : le runtime embarqué le remplissait à lui seul et tout programme échouait sur « buffer code parcels saturé ». Deux défauts d'OS2PC étaient contournés dans COS.PAS : une constante typée Int64 initialisée par <code>-9223372036854775807 - 1</code> valait 0, et <code>Copy(S, K, 1)[1]</code> rendait 0 ; et l'arrière-plan <code>-CCRAY1</code> ne savait pas compiler une boucle <code>For</code> ni une multiplication (BONJOUR.PAS n'utilisait que <code>While</code> et des additions). Ces défauts sont maintenant corrigés (paragraphe suivant).

<b>Corrigé (OS2PC, défauts trouvés par COS).</b> Les quatre défauts d'OS2PC relevés en écrivant COS sont corrigés dans <code>TOOLS/OS2PC.PAS</code> (détails dans [Construction](Construction#os2pc--constante-int64-calculée-copysk1-boucle-for-et-multiplication-de--ccray1-corrigé)) : la constante typée <code>MinI : Int64 = -9223372036854775807 - 1</code> vaut bien −9223372036854775808 ; <code>Copy(S, K, 1)[1]</code> rend le caractère K ; avec <code>-CCRAY1</code>, les boucles <code>For ... To</code> et <code>For ... DownTo</code> se terminent, <code>A * B</code> donne le produit (au lieu de 0) et <code>-X</code> change bien le signe (avant, <code>-7</code> valait 7). <code>IMAGE/COS/BONJOUR.PAS</code> reprend donc une boucle <code>For</code> et une multiplication : après la somme de 1 à 10 et le compte à rebours, il affiche <code>7! = 5040</code> (produit calculé par <code>For I := 1 To 7 Do F := F * I</code>) et <code>Carres : 25 16 9 4 1</code> (<code>For I := 5 DownTo 1</code>), puis « Resultat correct. » ; BONJOUR.JOB le lance comme verbe puis par LDR, avec la même sortie. Les contournements de COS.PAS (<code>FpInit</code>, <code>DoDumpJob</code>) restent en place : ils donnent le même résultat. Le Cray-1 n'a pas de multiplication entière sur les registres S (le vrai CFT multiplie en virgule flottante), et le jeu de CRAYRUN n'a ni décalage ni multiplication : OS2PC produit une boucle de 64 doublements et additions (bit de poids fort d'abord), juste modulo 2<sup>64</sup>, donc aussi pour les nombres négatifs. Limite qui reste : dans la convention de CRAYRUN que suivent <code>-CCRAY1</code> et le décodeur de COS, le chargement et le rangement d'une variable (<code>$40</code>, <code>$48</code>) ne transportent qu'une parcelle de 16 bits, et une constante chargée directement tient sur 22 bits. Les calculs se font sur 64 bits dans les registres S, mais toute variable (<code>LongInt</code> compris) garde 16 bits : 10! = 3628800 rangé dans une variable s'affiche 24320, et <code>F := 60000</code> donne −5536. L'exemple calcule donc 7! (5040).

<b>Essais</b> (QEMU, CD en direct) : les deux objets du dossier ; en fenêtre, un job interactif (JOB, ACCOUNT, CAL puis LDR ; CFT d'une boucle DO puis LDR ; SAVE ; AUDIT ; STATUS), Fichier → Soumettre un exemple (VECTEUR, PDS), Fichier → Soumettre un job... (UPDATE.JOB par la boîte de choix), Job → Fin du job, copier un mot et le coller à l'invite, texte ambre, HELP, la pagination, BYE puis une nouvelle session de COS où AUDIT retrouve les éditions 1 et 2 de ESSAI, Alt+F4 ; en plein écran, EXEMPLES, SUBMIT CALDEMO et sa pagination, Alt+F4. Par COM1 (<code>COS /TEST</code>) : CALDEMO, BONJOUR et VECTEUR. Sous Linux, les huit exemples donnent la même sortie avec Free Pascal et avec <code>os2pc -CLINUX32</code>, ainsi qu'un job interactif avec saisie des données et des erreurs (verbe inconnu, jeu absent, erreur de CAL et de CFT, limite de temps T=).

Limites connues : écrit de mémoire, sans les manuels de COS sous les yeux (les copies en ligne n'étaient pas accessibles) : la syntaxe et les mots-clés suivent COS 1.x dans les grandes lignes, et les messages, en français, ne reprennent pas les numéros de messages de COS. Pas de canaux d'E/S, de bandes, d'échange (*exchange package*) ni de multiprogrammation : les jobs soumis passent l'un après l'autre. BUILD (bibliothèques de modules relogeables) est ignoré et SEGLDR refusé ; les formats de blocs de COS (BCW/RCW) ne sont pas reproduits. Les services EX ne sont pas les vraies requêtes de COS ni la bibliothèque $FTLIB. CFT : un seul programme principal (pas de SUBROUTINE, FUNCTION, CALL, COMMON, COMPLEX, CHARACTER), FORMAT accepté mais ignoré (format libre). Le temps UC vient d'une table approchée des durées des instructions, pas du cadencement exact du Cray-1 ; les calculs flottants passent par le Double de l'hôte.
