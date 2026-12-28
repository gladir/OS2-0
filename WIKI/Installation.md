OS2-Zero se livre en deux images de CD-ROM amorçables, construites par `KERNEL/BUILD.sh` (voir [Construction](Construction)) : **IMAGE/OS2CD.ISO** démarre le système en direct, sans rien écrire sur le disque ; **IMAGE/OS2INST.ISO** lance le programme d'installation graphique, qui installe OS2-Zero sur une partition HPFS, NTFS ou FAT32 d'un disque dur. Il démarre dans QEMU, VirtualBox (y compris au-dessus de Hyper-V), VMware ou sur un PC réel ; il peut aussi être écrit sur une clé USB.

**Sur cette page :**

- [Essayer OS2-0](#essayer-os2-0)
- [Installation sur un disque dur (INSTALL.PAS, CD-ROM IMAGE/OS2INST.ISO)](#installation-sur-un-disque-dur-installpas-cd-rom-imageos2instiso)
- [Japonais, chinois et coréen (nouveau)](#japonais-chinois-et-coréen-nouveau)
- [Russe et arabe (nouveau)](#russe-et-arabe-nouveau)
- [Roumain (nouveau)](#roumain-nouveau)
- [Portugais, suédois et danois (corrigé)](#portugais-suédois-et-danois-corrigé)
- [Canada : clavier canadien français (nouveau)](#canada--clavier-canadien-français-nouveau)
- [Drapeaux dans la liste des pays (nouveau)](#drapeaux-dans-la-liste-des-pays-nouveau)
- [Trente-deux nouvelles langues (nouveau)](#trente-deux-nouvelles-langues-nouveau)
- [Irlandais et maltais (nouveau, demande 162)](#irlandais-et-maltais-nouveau-demande-162)
- [Fichiers des exemples au-delà de 1 024 (corrigé)](#fichiers-des-exemples-au-delà-de-1-024-corrigé)
- [Affichage plus rapide en 16 couleurs (nouveau)](#affichage-plus-rapide-en-16-couleurs-nouveau)
- [Cartes de Cartographium dans CARTOGRA.PAK (nouveau)](#cartes-de-cartographium-dans-cartograpak-nouveau)
- [Imprimantes (nouveau, demande 321)](#imprimantes-nouveau-demande-321)

## Essayer OS2-0


Construire les images (Free Pascal) puis démarrer le CD-ROM dans QEMU :

<pre>KERNEL/BUILD.sh
qemu-system-i386 -m 64 -cdrom IMAGE/OS2CD.ISO -boot d</pre>

Installer sur un disque dur, puis démarrer depuis le disque :

<pre>qemu-img create -f raw disque.img 300M
qemu-system-i386 -m 64 -cdrom IMAGE/OS2INST.ISO -hda disque.img -boot d
qemu-system-i386 -m 64 -hda disque.img</pre>

Sous Windows, <code>KERNEL\BUILD.BAT</code> fait la même construction. Un résumé en texte de cette documentation, <a href="https://github.com/gladir/OS2-0/blob/main/IMAGE/LISEZMOI.TXT">IMAGE/LISEZMOI.TXT</a>, est copié sur le CD-ROM.

Les conventions du projet (langue, un programme par fichier Pascal, OS2PC, intégration au bureau et à l'installation, documentation toujours complétée, essais dans QEMU) sont décrites dans <a href="https://github.com/gladir/OS2-0/blob/main/CLAUDE.md">CLAUDE.md</a>, à lire avant de contribuer.

## Installation sur un disque dur (INSTALL.PAS, CD-ROM IMAGE/OS2INST.ISO)


Le fichier <b>INSTALL.PAS</b> est le programme OS/2 <b>INSTALL.EXE</b>, le programme d'installation graphique d'OS/2-0, à l'apparence de l'installation d'OS/2 Warp 3 (fenêtres de Presentation Manager sur fond turquoise). Le nouveau CD-ROM <b>IMAGE/OS2INST.ISO</b> contient les mêmes fichiers que <b>IMAGE/OS2CD.ISO</b>, avec le CONFIG.SYS de <b>IMAGE/INSTALL</b> (<code>PROTSHELL=C:\INSTALL.EXE</code>) : il démarre directement dans l'installation. Il a en plus <b>CARTOGRA.PAK</b>, les cartes d'exemple de Cartographium, que seul ce CD contient (voir [Cartes de Cartographium dans CARTOGRA.PAK](#cartes-de-cartographium-dans-cartograpak-nouveau)). Une fois OS/2-0 installé, l'ordinateur démarre du disque dur, sans CD-ROM, et la partition HPFS devient l'unité C:.

<img width="640" height="480" alt="OS/2-0 : installation, page Bienvenue" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/INSTALL_BIENVENUE.png" />
<img width="640" height="480" alt="OS/2-0 : installation, page Configuration du système (avec le choix de la langue)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/INSTALL_CONFIG.png" />

<b>Fichiers oubliés (corrigé)</b> : INSTALL.EXE ne retenait que les 200 premiers fichiers de la racine du CD-ROM, qui en compte maintenant plus de 230 ; les derniers dans l'ordre alphabétique (WEBDEV.EXE, <b>WEBSRV.EXE</b>, WGET.EXE, WORDIUM.EXE, XCOPY.EXE, XIANGQI.EXE, YATHZEE.EXE…) n'étaient pas copiés, sans message (UniPascal Administration disait alors « Serveur Web introuvable (WEBSRV.EXE) »). La liste en garde maintenant 1 024 ; l'essai de régression vérifie ces fichiers sur le disque installé.

<table>
	<tr><th>Étape</th><th>Rôle</th></tr>
	<tr><td>Bienvenue</td><td>Installation facile (premier disque dur : partition HPFS existante, ou tout l'espace libre ; choix par défaut) ou avancée ; Quitter redémarre l'ordinateur.</td></tr>
	<tr><td>Configuration du système</td><td>Le tableau de bord de Warp 3 : pays, clavier, <b>langue</b> (nouveau, français par défaut), souris, ports série, affichage principal (VGA 640 x 480 ou un mode VESA : <code>SET PMRESOLUTION=</code>), affichage secondaire, gestion de l'alimentation, PCMCIA, CD-ROM, imprimante, multimédia, SCSI. Un clic sur l'icône (ou le titre) d'un choix ouvre la liste de ses valeurs ; les champs à flèches changent de valeur. L'assistant change aussitôt de langue (français, anglais, allemand, espagnol, italien, albanais, portugais, suédois, danois, japonais, chinois, coréen, russe, arabe, roumain, et les trente-deux langues ajoutées ensuite : voir <a href="#trente-deux-nouvelles-langues-nouveau">Trente-deux nouvelles langues</a>), le pays et le clavier suivent.</td></tr>
	<tr><td>Partitionnement du disque dur</td><td>Comme FDISK : disques IDE (modèle, taille), partitions principales et espaces libres ; création d'une partition HPFS (07h) dont on donne la taille en Mo (alignée sur 1 Mo, après les 4 premiers Mo du disque), suppression (après confirmation), choix de la partition. La table est écrite au secteur 0 du disque.</td></tr>
	<tr><td>Formatage</td><td><b>HPFS</b> (choix par défaut, le système de fichiers d'OS/2, par HPFS.IFS : FS_FSCTL 8000h) ou <b>NTFS</b> (par NTFS.IFS : KrnDiskCtl 11 ; les fichiers se partagent alors facilement avec Windows et Linux) ou <b>FAT32</b> (par FAT32.IFS : KrnDiskCtl 11 ; partition de type 0Ch, lisible par DOS, Windows et Linux ; <code>INSTALL /FAT32</code> ou <code>SET INSTALL_FS=FAT32</code>), avec le nom du volume ; « Ne pas formater » garde les fichiers d'une partition HPFS, NTFS ou FAT32 existante (réinstallation). <code>SET INSTALL_FS=NTFS</code> dans le CONFIG.SYS du CD-ROM d'installation fait de NTFS le choix initial (et le choix de l'installation facile).</td></tr>
	<tr><td>Composants</td><td>Système de base et Presentation Manager (obligatoire), bureau et LaunchPad (sinon <code>PROTSHELL=C:\CMD.EXE</code>), utilitaires, programmes d'essai TEST*.EXE, disque virtuel de 4 Mo (les applications, dont celles des dossiers Science et Productivité, sont toujours installées), jeux (Solitaire - Klondike, Échecs, Mahjongg, Sudoku, Othello, TileMan, Hex 2048, Backgammon, Poker, Billard, Dames, Yahtzee, Bataille navale, Puissance 4, Soko-Ban, Baccarat, Tours de Hanoï, Baby, 421, Mille-pattes, Astéroïde, Badugi, Tic-Tac-Toe, Baseball, Excavateur, Machine à boule, Barbu, Casse-Brique, Bataille, Invasion de l'espace, FreeCell, Commandement des missiles, L25, Bubble Shooter, BlackJack, Blox, Golf, Grenouille, Bonhomme pendu, Lights, Alunissage, Boston, Cannonball, Bingo, Craps, Roulette, Xiangqi, Le Plombier, Tic-Tac-Toe 3D, Patience, Soccer, Loto 7/47, Anagramme, Aviation de 1942, Keno, Coureur de filons, Casse-tête de flèches, Les bulles du marsien) et loisirs (Astromancie, Onirologie et son récit d'exemple REVE.TXT), multimédia (Audio numérique, Lecteur MP3 et son morceau d'exemple, Notator for OS2-Zero et ses exemples, MDM.DLL, Manette de jeu, pilotes des cartes son, sons), réseau TCP/IP (TCPIP32.DLL, E1000.DLL, PCNET.DLL, ENA.DLL, XENNET.DLL, IFCONFIG, IPCONFIG, PING, HOST, WGET, CURL, Outlink) ; espace nécessaire et espace disponible.</td></tr>
	<tr><td>Transfert des fichiers</td><td>Barre de progression aux logos OS/2, fichier courant ; copie des fichiers du CD-ROM, création de C:\DESKTOP et C:\AIDE, de <code>C:\MPTN\ETC\HOSTS</code> (ligne de localhost, demande 327 : voir [Réseau](Réseau#fichier-hosts--cmptnetchosts-nouveau-demande-327)), CONFIG.SYS du disque dur (<code>SET ETC=C:\MPTN\ETC</code>, <code>IFS=C:\HPFS.IFS /CACHE:64 /AUTOCHECK:C</code>, <code>SET LANGUAGE=</code>, <code>COUNTRY=</code>, <code>DEVINFO=KBD,...</code>, <code>SET PMRESOLUTION=</code>...), zone d'amorçage et secteur d'amorce principal.</td></tr>
	<tr><td>Fin</td><td>Retirer le CD-ROM puis Redémarrer (les tampons des volumes sont vidés, puis remise à zéro par le contrôleur du clavier).</td></tr>
</table>

<img width="640" height="480" alt="OS/2-0 : installation, partitionnement du disque dur" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/INSTALL_DISQUE.png" />
<img width="640" height="480" alt="OS/2-0 : installation, transfert des fichiers" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/INSTALL_COPIE.png" />

Démarrage du disque dur : le secteur d'amorce principal (<b>KERNEL/HDBOOT.ASM</b>, assemblé une fois et recopié dans le tableau MbrCode de INSTALL.PAS) cherche la partition active, lit le répertoire de la <b>zone d'amorçage</b> (secteur 1 du disque : <code>OS20BOOT</code>, puis des entrées nom, LBA, taille) et charge OS2LDR en 2000:0000 ; la zone d'amorçage (secteurs 1 à 8191, avant la première partition) contient OS2LDR, OS2KRNL et HPFS.IFS. OS2LDR lit alors des secteurs de 512 octets au lieu de 2048, charge le noyau et recopie HPFS.IFS en 00600000h ; le bloc d'information d'amorçage reçoit <code>'HD'</code> (+34h), le début de la partition active (+38h) et l'adresse de HPFS.IFS (+40h). Le noyau charge ce pilote depuis la mémoire, monte la partition active en <b>C:</b> (HPFS), puis lit C:\CONFIG.SYS et les DLL sur le disque ; le lecteur de CD-ROM n'est plus nécessaire. Nouvelle API du noyau <b>KrnDiskCtl</b> (disques IDE : description, lecture et écriture de secteurs, formatage et montage d'une partition, démontage, vidage des tampons, redémarrage) et <b>SetEnvironmentVariableA</b> (environnement du système).

<pre>qemu-img create -f raw disque.img 300M
qemu-system-i386 -m 64 -cdrom IMAGE/OS2INST.ISO -hda disque.img -boot d
qemu-system-i386 -m 64 -hda disque.img</pre>

<b>Formatage des disques de plus de 256 Mo (corrigé)</b> : sur un disque de 300 Mo ou plus, l'installation s'arrêtait sur « Le formatage a échoué (erreur 31) » ; le noyau écrivait dans son journal « SYS1719: formatage de E: impossible (erreur 29) ». La cause n'était pas une limite de taille de HPFS.IFS : après chaque écriture, le pilote IDE du noyau envoie au disque la commande <b>CACHE FLUSH</b> (E7h). Il attendait la fin de ce vidage pendant au plus un million de lectures du registre d'état, une durée qui n'était pas mesurée. Un vidage peut durer plusieurs secondes (jusqu'à 30 s selon la norme ATA ; dans QEMU, c'est un <code>fsync</code> du fichier image). L'écriture était alors comptée comme ratée (erreur 29, « write fault »). Le formatage écrit la bitmap de chaque bande de 8 Mo : plus le disque est gros, plus il y a de vidages et plus l'échec devient probable (ici, la bitmap de la bande 7). Le noyau attend maintenant à la minuterie (<code>HdWaitMs</code> : 5 s pour la fin de l'écriture, 30 s pour le vidage) ; le pilote AHCI a la même garde de 30 s pour ses commandes. Essai : installation complète (<code>INSTALL /AUTO</code>) sur un disque de 400 Mo dans QEMU, puis démarrage du disque.

<b>Corrigé (répertoires d'exemples).</b> L'installation copie sur le disque dur les répertoires d'exemples du CD (<code>C:\PASCAL</code>, <code>C:\TCPP</code>, <code>C:\PISCINE</code>...). Sa liste en retenait 64 au plus et le CD en compte maintenant 60 : au-delà, les répertoires en trop n'auraient plus été copiés, sans message. La limite passe à 128.

## Japonais, chinois et coréen (nouveau)

Le programme d'installation parle maintenant **japonais**, **chinois** (simplifié) et **coréen**, dans leur écriture : kanji et kana, hanzi, hangeul. La liste des langues de la page Configuration du système compte douze langues (quatorze avec le russe et l'arabe, voir [Russe et arabe](#russe-et-arabe-nouveau)) ; chacune donne sa valeur à `SET LANGUAGE=` dans CONFIG.SYS :

<table>
	<tr><th>Langue</th><th>SET LANGUAGE=</th><th>Aussi reconnus</th><th>Page de codes</th><th>Pays (COUNTRY=)</th><th>Clavier</th></tr>
	<tr><td>Japonais (日本語)</td><td><code>JP</code></td><td>JPN, JA</td><td>932 (Shift-JIS, JIS X 0208)</td><td>081 Japon</td><td>Nihongo (106)</td></tr>
	<tr><td>Chinois simplifié (中文)</td><td><code>CN</code></td><td>ZH, CHN, ZHO</td><td>1381 (GB 2312)</td><td>086 Chine</td><td>US English (103)</td></tr>
	<tr><td>Coréen (한국어)</td><td><code>KR</code></td><td>KO, KOR</td><td>949 (KS X 1001)</td><td>082 Corée du Sud</td><td>US English (103)</td></tr>
</table>

On choisit la langue dans la liste (icône Langue), ou au démarrage : `INSTALL /LANG:JP` (CN, KR), ou par la variable `LANGUAGE` de l'environnement. L'assistant passe alors à la page de codes de la langue (`DosSetProcessCp` et `WinSetCp`) ; Presentation Manager dessine chaque caractère de deux octets en 16 x 16 points, soit deux cellules de la police de 8 points (voir [Caractères à double octet](Presentation-Manager#caractères-à-double-octet-japonais-chinois-coréen-nouveau)). Les lignes se coupent entre deux caractères (le japonais et le chinois n'ont pas d'espaces), jamais devant une ponctuation fermante comme « 。 » ou « 、 » (règle du *kinsoku*) ; le coréen, qui sépare ses mots par des espaces, se coupe à une espace. Les noms latins des listes (pays, claviers, langues) s'affichent alors sans accents, parce qu'une lettre accentuée de la page 850 serait prise pour un premier octet ; les trois langues asiatiques sont nommées dans l'écriture affichée (日本語, 中国語, 韓国語 en japonais…). En choisissant de nouveau le français, l'assistant revient à la page 850 et retrouve ses accents.

<img width="640" height="480" alt="OS2-Zero : installation en japonais, page Bienvenue" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/INSTALL_JP_BIENVENUE.png" />
<img width="640" height="480" alt="OS2-Zero : installation en japonais, page Configuration du système" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/INSTALL_JP_CONFIG.png" />
<img width="640" height="480" alt="OS2-Zero : installation en japonais, transfert des fichiers" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/INSTALL_JP_COPIE.png" />
<img width="640" height="480" alt="OS2-Zero : installation en japonais terminée" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/INSTALL_JP_FIN.png" />
<img width="640" height="480" alt="OS2-Zero : installation en chinois, page Bienvenue" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/INSTALL_CN_BIENVENUE.png" />
<img width="640" height="480" alt="OS2-Zero : installation en chinois, page Configuration du système" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/INSTALL_CN_CONFIG.png" />
<img width="640" height="480" alt="OS2-Zero : installation en chinois, partitionnement du disque dur" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/INSTALL_CN_DISQUE.png" />
<img width="640" height="480" alt="OS2-Zero : installation en coréen, page Bienvenue" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/INSTALL_KR_BIENVENUE.png" />
<img width="640" height="480" alt="OS2-Zero : installation en coréen, liste des langues" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/INSTALL_KR_LANGUE.png" />

CONFIG.SYS du disque dur : `SET LANGUAGE=JP` (CN, KR), `COUNTRY=081` (086, 082) et `CODEPAGE=850,932` (`850,1381`, `850,949`). La page à double octet est *préparée* en seconde position : le bureau, encore en français, garde la page 850 et ses accents, et un programme qui parle la langue passe à la page asiatique (`DosSetProcessCp` accepte toujours 932, 1381 et 949). Les trois polices (DBCSJPN.DLL, DBCSCHS.DLL, DBCSKOR.DLL) sont copiées avec le système de base.

Les textes japonais, chinois et coréens de l'assistant sont écrits en UTF-8 dans l'outil hôte [TOOLS/MKCJKTX.PY](https://github.com/gladir/OS2-0/blob/main/TOOLS/MKCJKTX.PY), qui les recopie dans INSTALL.PAS (fonction `CjkText`, entre les lignes `{ --- debut des textes CJK ... }` et `{ --- fin des textes CJK --- }`), en octets de leur page de codes (`#$xx`) : le source reste en ASCII et la construction n'a pas besoin de Python. La fonction `L` de l'assistant cherche le texte anglais dans `CjkText` ; un texte sans traduction s'affiche en anglais (l'outil signale ceux qui manquent). Le carnet **Système - Paramètres** du bureau (onglet Langue, voir [Workplace Shell](Workplace-Shell)) propose aussi le chinois et le coréen.

Essai (QEMU, disque vierge de 300 Mo) : installation facile en japonais jusqu'au bout (992 fichiers copiés) ; le disque dur démarre, son CONFIG.SYS contient `SET LANGUAGE=JP`, `COUNTRY=081,C:\COUNTRY.SYS`, `CODEPAGE=850,932` et `DEVINFO=KBD,JP,C:\KEYBOARD.DCP`, et le bureau s'affiche en français avec ses accents. En chinois et en coréen : pages Bienvenue, Configuration du système, partitionnement et liste des langues ; retour au français depuis le coréen.

Pas encore fait (seconde étape) : les méthodes de saisie (kana-kanji, hangeul, pinyin) ; les autres programmes restent en français ou en anglais (le bureau, lui, parle maintenant les quatorze langues : voir [Bureau en quatorze langues](Workplace-Shell#bureau-en-quatorze-langues-nouveau)).

## Russe et arabe (nouveau)

Le programme d'installation parle maintenant aussi **russe** et **arabe**, dans leur écriture ; la liste des langues de la page Configuration du système comptait alors quatorze langues (quarante-neuf aujourd'hui, voir [Trente-deux nouvelles langues](#trente-deux-nouvelles-langues-nouveau) et [Irlandais et maltais](#irlandais-et-maltais-nouveau-demande-162)) :

<table>
	<tr><th>Langue</th><th>SET LANGUAGE=</th><th>Aussi reconnus</th><th>Page de codes</th><th>Pays (COUNTRY=)</th><th>Clavier</th></tr>
	<tr><td>Russe (Русский)</td><td><code>RU</code></td><td>RUS</td><td>866 (cyrillique)</td><td>007 Russie (Rossiya)</td><td>US English (103)</td></tr>
	<tr><td>Arabe (العربية)</td><td><code>AR</code></td><td>ARA</td><td>864 (arabe)</td><td>785 Pays arabes (Al-Arabiya)</td><td>US English (103)</td></tr>
</table>

On choisit la langue dans la liste (icône Langue), ou au démarrage : `INSTALL /LANG:RU` (AR), ou par la variable `LANGUAGE` de l'environnement. L'assistant passe à la page de codes de la langue (`DosSetProcessCp` et `WinSetCp`) ; ces deux pages ont un octet par caractère : leurs polices de 8 x 16 points sont dans PMWIN.DLL et PMGPI.DLL (voir [Pages de codes 866 et 864](Presentation-Manager#pages-de-codes-866-cyrillique-et-864-arabe-nouveau)).

L'arabe s'écrit de droite à gauche : ses textes sont rangés en **ordre visuel**, avec les formes de présentation de la page 864 (lettre isolée, initiale, médiane ou finale selon ses voisines, ligatures lam-alef) ; l'assistant coupe ses lignes en prenant les mots par la droite et les aligne à droite. Les chiffres et les mots latins (OS2-Zero, HPFS...) gardent leur sens de lecture.

<img width="640" height="480" alt="OS2-Zero : installation en russe, page Bienvenue" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/INSTALL_RU.png" />
<img width="640" height="480" alt="OS2-Zero : installation en arabe, page Bienvenue" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/INSTALL_AR.png" />
<img width="640" height="480" alt="OS2-Zero : installation en arabe, page Configuration du système" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/INSTALL_AR_CONFIG.png" />

CONFIG.SYS du disque dur : `SET LANGUAGE=RU` (AR), `COUNTRY=007` (785) et `CODEPAGE=850,866` (`850,864`). DOSCALLS connaît les deux pays (rouble, riyal) et les deux pages (`DosSetProcessCp`, `DosMapCase` : majuscules du cyrillique ; l'arabe n'a pas de casse).

Les textes russes et arabes de l'assistant sont ajoutés à [TOOLS/MKCJKTX.PY](https://github.com/gladir/OS2-0/blob/main/TOOLS/MKCJKTX.PY), à côté des textes japonais, chinois et coréens : la fonction `CjkPick` reçoit maintenant cinq traductions. Le russe est écrit en page 866 ; l'arabe passe par [TOOLS/CP864.PY](https://github.com/gladir/OS2-0/blob/main/TOOLS/CP864.PY), qui choisit les formes de présentation et met le texte en ordre visuel (paragraphe de droite à gauche, suites latines gardées dans l'ordre, parenthèses retournées). Le source reste en ASCII.

Essai (QEMU) : `INSTALL /LANG:RU` (page Bienvenue en russe ; sans disque dur, « Жесткий диск ... не найден ») ; `INSTALL /LANG:AR` avec un disque vierge de 300 Mo : page Bienvenue en arabe, lignes coupées et alignées à droite, puis Avancée -> Configuration du système (pays Al-Arabiya 785, clavier US English 103, nom de la langue en arabe). Pas encore essayé : une installation complète en russe ou en arabe.

Limites : pas encore de disposition de clavier russe ni arabe (KEYB garde le clavier US) ; dans les menus et les boîtes de dialogue, le texte arabe reste aligné à gauche.

## Roumain (nouveau)

Le programme d'installation parle aussi **roumain** (quinzième langue de la liste) :

<table>
	<tr><th>Langue</th><th>SET LANGUAGE=</th><th>Aussi reconnus</th><th>Page de codes</th><th>Pays (COUNTRY=)</th><th>Clavier</th></tr>
	<tr><td>Roumain (Română)</td><td><code>RO</code></td><td>ROU, RUM</td><td>852 (Europe centrale)</td><td>040 Roumanie (Romania)</td><td>US English (103)</td></tr>
</table>

`INSTALL /LANG:RO`, ou la liste Langue de la page Configuration du système. Le roumain a besoin de lettres (ă, ș, ț) que la page 850 n'a pas : l'assistant passe à la page **852**, celle qu'OS/2 utilise pour le roumain. Cette page n'a pas le s et le t avec une virgule (ș, ț) mais leurs anciennes formes avec une cédille (ş, ţ), comme sous OS/2 et DOS. CONFIG.SYS du disque dur : `SET LANGUAGE=RO`, `COUNTRY=040` et `CODEPAGE=850,852`. DOSCALLS connaît le pays 040 (lei) et les majuscules de la page 852.

Les 111 textes roumains de l'assistant sont dans [TOOLS/MKCJKTX.PY](https://github.com/gladir/OS2-0/blob/main/TOOLS/MKCJKTX.PY) (table `RO`, sixième traduction de `CjkPick`).

<img width="640" height="480" alt="OS2-Zero : installation en roumain, page Bienvenue" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/INSTALL_RO.png" />
<img width="640" height="480" alt="OS2-Zero : installation en roumain, page Configuration du système" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/INSTALL_RO_CONFIG.png" />

Essai (QEMU) : `INSTALL /LANG:RO` avec un disque vierge de 300 Mo : page Bienvenue, puis Avancée -> Configuration du système (pays Romania 040, clavier US English 103, langue « Română (RO) »). Pas encore essayé : une installation complète en roumain. Limite : pas encore de disposition de clavier roumaine dans KEYB.

## Portugais, suédois et danois (corrigé)

<b>Corrigé.</b> Le portugais, le suédois et le danois étaient proposés dans la liste Langue de l'assistant, mais ses textes restaient en anglais (seul le bureau était traduit). Les 111 textes de l'assistant sont maintenant traduits dans ces trois langues, comme pour les douze autres :

<table>
	<tr><th>Langue</th><th>SET LANGUAGE=</th><th>Page de codes</th><th>Pays (COUNTRY=)</th><th>Clavier</th></tr>
	<tr><td>Portugais (Português)</td><td><code>PT</code> (PRT)</td><td>850</td><td>351 Portugal</td><td>Português (163)</td></tr>
	<tr><td>Suédois (Svenska)</td><td><code>SE</code> (SWE)</td><td>850</td><td>046 Sverige</td><td>Svenska (153)</td></tr>
	<tr><td>Danois (Dansk)</td><td><code>DK</code> (DNK)</td><td>850</td><td>045 Danmark</td><td>Dansk (159)</td></tr>
</table>

Les traductions sont dans [TOOLS/MKCJKTX.PY](https://github.com/gladir/OS2-0/blob/main/TOOLS/MKCJKTX.PY) (table `PSD`, septième à neuvième textes de `CjkPick`) ; la fonction `L` d'INSTALL.PAS les cherche par le texte anglais, comme pour le japonais ou le roumain. Les libellés trop longs pour leur colonne ont été raccourcis (« Suporte multimédia », « Multimedieenheder », « Hitta automatiskt »...).

Il fallait aussi corriger l'affichage : la police de Presentation Manager est celle du VGA, en page 437, où manquent des lettres de la page 850 (ã et õ du portugais, ø et Ø du danois, Á de l'espagnol « Área »...). Elles sortaient en caractères de cadre ; PMWIN les dessine maintenant avec les vrais glyphes de la page 850 (voir [Page de codes 850](Presentation-Manager#page-de-codes-850--vrais-glyphes-corrigé)).

<img width="640" height="480" alt="OS2-Zero : installation en portugais, page Bienvenue" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/INSTALL_PT.png" />
<img width="640" height="480" alt="OS2-Zero : installation en suédois, page Configuration du système" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/INSTALL_SE_CONFIG.png" />
<img width="640" height="480" alt="OS2-Zero : installation en danois, page Bienvenue" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/INSTALL_DK.png" />

Essai (QEMU) : `INSTALL /LANG:PT`, `/LANG:SE` et `/LANG:DK` avec un disque vierge de 300 Mo : page Bienvenue (ã, õ, ø, æ, å corrects), Avancée -> Configuration du système (pays, clavier et langue de chaque pays, libellés dans leurs colonnes), et en suédois la page de partitionnement. Pas encore essayé : une installation complète dans ces langues.

## Canada : clavier canadien français (nouveau)

Dans la page **Configuration du système**, le clavier suit maintenant le pays choisi (liste du pays ou flèches) : chaque pays donne son clavier (France -> Français 189, Belgique -> Belge 120, Suisse -> Suisse romand 150f...). Pour le **Canada (002)**, le clavier dépend de la langue de l'installation : en français, c'est le clavier **Canadien français (058)** (`DEVINFO=KBD,CF` dans le `CONFIG.SYS` du disque) ; dans les autres langues, US English (103). Avant, choisir Canada laissait le clavier de France.

Le clavier reste un choix à part : on peut le changer ensuite (icône Clavier), par exemple pour garder un clavier US English avec le pays Canada ; ce choix n'est remplacé que si l'on change de nouveau de pays. Changer de langue remet, comme avant, le pays et le clavier de cette langue.

<img width="640" height="480" alt="OS2-Zero : installation, pays Canada et clavier Canadien français" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/INSTALL_CLAVIER_CF.png" />

Essai (QEMU, disque vierge de 200 Mo) : Configuration du système en français, pays Canada choisi dans la liste -> clavier « Canadien français (058) » ; puis clavier US English choisi à la main -> « US English (103) » reste affiché avec le pays Canada. Pas encore essayé : une installation complète avec ce clavier.

## Drapeaux dans la liste des pays (nouveau)

Dans la page **Configuration du système**, la liste qu'ouvre l'icône **Pays** montre maintenant un petit drapeau (16 x 11 points) devant le nom de chacun des 19 pays, comme la liste du carnet [Pays - Paramètres](Workplace-Shell) du bureau. Les drapeaux sont dessinés en GPI par `INSTALL.PAS` (tableau `FlagPix`, mêmes dessins que PMSHELL, plus ceux de la Chine, de la Corée, de la Russie, des pays arabes et de la Roumanie) dans une liste **dessinée par son propriétaire** : la liste est créée avec `LS_OWNERDRAW`, PMWIN envoie `WM_DRAWITEM` pour chaque ligne, INSTALL y dessine le drapeau puis avance `rclItem.xLeft` et laisse PMWIN écrire le nom (voir [Listes dessinées par leur propriétaire](Presentation-Manager#listes-dessinées-par-leur-propriétaire-ls_ownerdraw-cbs_ownerdraw-nouveau)). Les autres listes (langue, clavier...) restent en texte seul.

<img width="640" height="480" alt="OS2-Zero : installation, liste des pays avec leurs drapeaux" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/INSTALL_DRAPEAUX.png" />
<img width="640" height="480" alt="OS2-Zero : installation, fin de la liste des pays (Chine, Corée, Russie, pays arabes, Roumanie)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/INSTALL_DRAPEAUX2.png" />

Essai (QEMU, disque vierge de 200 Mo) : Configuration du système -> Pays : drapeaux de France à Portugal, puis Fin : Suisse à Romania ; Entrée sur Romania choisit ce pays ; la liste Langue reste sans drapeau.

## Trente-deux nouvelles langues (nouveau)

Le programme d'installation parle maintenant **quarante-sept langues** : aux quinze premières s'ajoutent le bengali, le bulgare, le catalan, le croate, le finnois, le grec, le gujarati, l'hébreu, le hindi, le hongrois, l'indonésien, le kannada, le kazakh, le lituanien, le malais, le malayalam, le marathi, le néerlandais, le norvégien, l'odia (oriya), l'ourdou, le pendjabi, le polonais, le slovaque, le slovène, le tamoul, le tchèque, le télougou, le thaï, le turc, l'ukrainien et le vietnamien. Les 111 textes de l'assistant sont traduits dans chacune, et chaque langue s'affiche dans sa propre écriture : latine, grecque, cyrillique, hébraïque, arabe (ourdou), thaïe, et les neuf écritures de l'Inde (devanagari, bengali, gurmukhi, gujarati, odia, tamoul, télougou, kannada, malayalam).

<table>
	<tr><th>Langue</th><th>SET LANGUAGE=</th><th>Aussi reconnus</th><th>Page de codes</th><th>Pays (COUNTRY=)</th><th>Clavier</th></tr>
	<tr><td>Bengali (বাংলা)</td><td><code>BN</code></td><td>BEN</td><td>57003 (ISCII bengali)</td><td>880 Bangladesh</td><td>US English (103)</td></tr>
	<tr><td>Bulgare (Български)</td><td><code>BG</code></td><td>BUL</td><td>866 (cyrillique)</td><td>359 Balgariya</td><td>US English (103)</td></tr>
	<tr><td>Catalan (Català)</td><td><code>CA</code></td><td>CAT</td><td>850 (Europe de l'Ouest)</td><td>034 España</td><td>Español (172)</td></tr>
	<tr><td>Croate (Hrvatski)</td><td><code>HR</code></td><td>HRV, CRO</td><td>852 (Europe centrale)</td><td>385 Hrvatska</td><td>Hrvatski, KEYB YU (234)</td></tr>
	<tr><td>Finnois (Suomi)</td><td><code>FI</code></td><td>FIN</td><td>850 (Europe de l'Ouest)</td><td>358 Suomi</td><td>Suomi, KEYB SU (153)</td></tr>
	<tr><td>Grec (Ελληνικά)</td><td><code>EL</code></td><td>ELL, GRE</td><td>869 (grec)</td><td>030 Ellada</td><td>US English (103)</td></tr>
	<tr><td>Gujarati (ગુજરાતી)</td><td><code>GU</code></td><td>GUJ</td><td>57010 (ISCII gujarati)</td><td>091 Bharat (India)</td><td>US English (103)</td></tr>
	<tr><td>Hébreu (עברית)</td><td><code>HE</code></td><td>HEB, IW</td><td>862 (hébreu, ordre visuel)</td><td>972 Israel</td><td>US English (103)</td></tr>
	<tr><td>Hindi (हिन्दी)</td><td><code>HI</code></td><td>HIN</td><td>57002 (ISCII devanagari)</td><td>091 Bharat (India)</td><td>US English (103)</td></tr>
	<tr><td>Hongrois (Magyar)</td><td><code>HU</code></td><td>HUN</td><td>852 (Europe centrale)</td><td>036 Magyarorszag</td><td>Magyar (208)</td></tr>
	<tr><td>Indonésien (Bahasa Indonesia)</td><td><code>ID</code></td><td>IND</td><td>850 (Europe de l'Ouest)</td><td>062 Indonesia</td><td>US English (103)</td></tr>
	<tr><td>Kannada (ಕನ್ನಡ)</td><td><code>KN</code></td><td>KAN</td><td>57008 (ISCII kannada)</td><td>091 Bharat (India)</td><td>US English (103)</td></tr>
	<tr><td>Kazakh (Қазақ тілі)</td><td><code>KK</code></td><td>KAZ, KZ</td><td>1048 (kazakh)</td><td>997 Qazaqstan</td><td>US English (103)</td></tr>
	<tr><td>Lituanien (Lietuvių)</td><td><code>LT</code></td><td>LIT</td><td>921 (balte)</td><td>370 Lietuva</td><td>US English (103)</td></tr>
	<tr><td>Malais (Bahasa Melayu)</td><td><code>MS</code></td><td>MSA, MAY</td><td>850 (Europe de l'Ouest)</td><td>060 Malaysia</td><td>US English (103)</td></tr>
	<tr><td>Malayalam (മലയാളം)</td><td><code>ML</code></td><td>MAL</td><td>57009 (ISCII malayalam)</td><td>091 Bharat (India)</td><td>US English (103)</td></tr>
	<tr><td>Marathi (मराठी)</td><td><code>MR</code></td><td>MAR</td><td>57002 (ISCII devanagari)</td><td>091 Bharat (India)</td><td>US English (103)</td></tr>
	<tr><td>Néerlandais (Nederlands)</td><td><code>NL</code></td><td>NLD, DUT</td><td>850 (Europe de l'Ouest)</td><td>031 Nederland</td><td>Nederlands (143)</td></tr>
	<tr><td>Norvégien (Norsk)</td><td><code>NO</code></td><td>NOR, NB</td><td>850 (Europe de l'Ouest)</td><td>047 Norge</td><td>Norsk (155)</td></tr>
	<tr><td>Odia ou oriya (ଓଡ଼ିଆ)</td><td><code>OR</code></td><td>ORI, ORY</td><td>57007 (ISCII odia)</td><td>091 Bharat (India)</td><td>US English (103)</td></tr>
	<tr><td>Ourdou (اردو)</td><td><code>UR</code></td><td>URD</td><td>1006 (ourdou, ordre visuel)</td><td>092 Pakistan</td><td>US English (103)</td></tr>
	<tr><td>Pendjabi (ਪੰਜਾਬੀ)</td><td><code>PA</code></td><td>PAN, PUN</td><td>57011 (ISCII gurmukhi)</td><td>091 Bharat (India)</td><td>US English (103)</td></tr>
	<tr><td>Polonais (Polski)</td><td><code>PL</code></td><td>POL</td><td>852 (Europe centrale)</td><td>048 Polska</td><td>Polski (214)</td></tr>
	<tr><td>Slovaque (Slovenčina)</td><td><code>SK</code></td><td>SLK, SLO</td><td>852 (Europe centrale)</td><td>422 Slovensko</td><td>Cesky, KEYB CZ (243)</td></tr>
	<tr><td>Slovène (Slovenščina)</td><td><code>SL</code></td><td>SLV</td><td>852 (Europe centrale)</td><td>386 Slovenija</td><td>Slovenski (234)</td></tr>
	<tr><td>Tamoul (தமிழ்)</td><td><code>TA</code></td><td>TAM</td><td>57004 (ISCII tamoul)</td><td>091 Bharat (India)</td><td>US English (103)</td></tr>
	<tr><td>Tchèque (Čeština)</td><td><code>CS</code></td><td>CZ, CES, CZE</td><td>852 (Europe centrale)</td><td>421 Cesko</td><td>Cesky (243)</td></tr>
	<tr><td>Télougou (తెలుగు)</td><td><code>TE</code></td><td>TEL</td><td>57005 (ISCII télougou)</td><td>091 Bharat (India)</td><td>US English (103)</td></tr>
	<tr><td>Thaï (ไทย)</td><td><code>TH</code></td><td>THA</td><td>874 (thaï)</td><td>066 Prathet Thai</td><td>US English (103)</td></tr>
	<tr><td>Turc (Türkçe)</td><td><code>TR</code></td><td>TUR</td><td>857 (turc)</td><td>090 Turkiye</td><td>US English (103)</td></tr>
	<tr><td>Ukrainien (Українська)</td><td><code>UA</code></td><td>UKR</td><td>1125 (ukrainien)</td><td>380 Ukraina</td><td>US English (103)</td></tr>
	<tr><td>Vietnamien (Tiếng Việt)</td><td><code>VI</code></td><td>VIE, VN</td><td>1258 (vietnamien)</td><td>084 Viet Nam</td><td>US English (103)</td></tr>
</table>

<b>Choisir la langue</b> : `INSTALL /LANG:TR` (ou un code « aussi reconnu » : `/LANG:TUR`), la variable `LANGUAGE` de l'environnement, ou la liste de l'icône Langue de la page Configuration du système. Cette liste est maintenant <b>dessinée par l'assistant</b> (`LS_OWNERDRAW`) : chaque langue y est écrite dans sa propre écriture (Ελληνικά, Українська, עברית, اردو, हिन्दी, தமிழ், ไทย, 日本語...), précédée de son code entre parenthèses (« (HI) हिन्दी ») ; elle a une barre de défilement et suit un ordre fixe : écritures latines (par ordre alphabétique), grec, cyrillique, hébreu, arabe et ourdou, écritures de l'Inde, thaï, puis japonais, chinois et coréen. Le pays et le clavier de la langue sont choisis en même temps.

<b>CONFIG.SYS du disque dur</b> : `SET LANGUAGE=` (le code de la langue), `COUNTRY=` (le pays de la langue, nouveau dans la liste des pays pour vingt-trois d'entre eux, avec son drapeau), `CODEPAGE=850,<page>` (`850,852` pour le polonais, `850,57002` pour le hindi...) et `DEVINFO=KBD,<clavier>,C:\KEYBOARD.DCP`. Le clavier est celui du pays quand KEYB a sa disposition (croate et slovène : YU et SL, finnois : SU, hongrois, néerlandais, norvégien, polonais, tchèque ; slovaque : disposition tchèque) ; sinon le clavier reste <b>US English (103)</b> : KEYB n'a pas encore de disposition bulgare, grecque, hébraïque, kazakhe, lituanienne, ourdoue, thaïe, turque, ukrainienne, vietnamienne ni des langues de l'Inde (on tape alors en lettres latines).

<b>Pages de codes</b> : l'assistant passe à la page de la langue (`DosSetProcessCp`, `WinSetCp`) ; Presentation Manager a maintenant les polices de neuf pages à un octet de plus (857 turc, 869 grec, 862 hébreu, 874 thaï, 921 balte, 1125 ukrainien, 1048 kazakh, 1258 vietnamien, 1006 ourdou) et des neuf pages ISCII des écritures de l'Inde, dans la nouvelle bibliothèque **ISCII.DLL** (voir [Écritures de l'Inde, thaï et vietnamien](Presentation-Manager#écritures-de-linde-thaï-et-vietnamien-nouveau)). DOSCALLS connaît les nouveaux pays (formats de date, monnaie, séparateurs) et les majuscules des nouvelles pages (`DosMapCase`) ; `CHCP` accepte ces pages.

<b>Sens de l'écriture</b> : l'hébreu et l'ourdou s'écrivent de droite à gauche. Comme pour l'arabe, leurs textes sont rangés en <b>ordre visuel</b> (les nombres et les mots latins gardent leur sens) et l'assistant aligne leurs lignes à droite ; l'ourdou est écrit avec les formes de présentation de la page 1006 (lettre isolée, initiale, médiane ou finale).

<b>Écritures de l'Inde</b> : le texte reste en ISCII, dans l'ordre où il se tape ; PMWIN le met en forme en le dessinant (voir Limites). <b>Thaï</b> : le thaï n'a pas d'espaces entre les mots ; les traductions en mettent aux limites des groupes de mots pour que l'assistant puisse couper ses lignes, et une ligne n'est jamais coupée avant une voyelle ou un ton posé sur une lettre. <b>Vietnamien</b> : page 1258 ; les lettres avec un ton sont dessinées d'un seul glyphe (lettre et ton composés).

<b>Traductions</b> : les textes sont dans `TOOLS/TRAD/<code>.TXT` (un fichier UTF-8 par langue, sections `[INSTALL]`, `[BUREAU]` et `[LAUNCHPAD]`, chaque ligne : une clef de 6 chiffres hexadécimaux, une tabulation, la traduction). L'outil hôte [TOOLS/MKLANGS.PY](https://github.com/gladir/OS2-0/blob/main/TOOLS/MKLANGS.PY) les convertit dans la page de codes de chaque langue (ordre visuel pour l'hébreu et l'ourdou, ISCII pour l'Inde) et les écrit dans INSTALL.PAS (fonction `NxText`), PMSHELL.PAS et LAUNCHPAD.PAS (fonction `NtText`), entre les lignes `{ --- debut des trente-deux langues (TOOLS/MKLANGS.PY) --- }` et `{ --- fin des trente-deux langues --- }` : le source reste en ASCII et la construction n'a pas besoin de Python. La clef est le CRC-32 du texte français (bureau) ou anglais (installation), sur 24 bits ; MKLANGS refuse une clef inconnue, une traduction de plus de 254 octets dans sa page ou un `%` oublié, et compte les textes restés sans traduction (ils s'affichent en anglais). `python3 TOOLS/MKLANGS.PY --ref` écrit la liste des clefs avec leurs textes, pour traduire une nouvelle langue.

<b>Textes de plus de 254 octets (corrigé en cours de route)</b> : les traductions sont mises bout à bout dans des tableaux de chaînes ; le runtime d'OS2PC ne copie que 254 caractères d'une chaîne, et le 255e octet de chaque morceau se perdait (« geldniz » au lieu de « geldiniz » en turc). Les morceaux font maintenant 254 octets.

Captures (QEMU, sans disque dur : « disque dur introuvable » en rouge) :

<img width="640" height="480" alt="OS2-Zero : installation en turc, page Bienvenue" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/INSTALL_TR.png" />
<img width="640" height="480" alt="OS2-Zero : installation en hindi, page Bienvenue" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/INSTALL_HI.png" />
<img width="640" height="480" alt="OS2-Zero : installation en hébreu, page Bienvenue (lignes alignées à droite)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/INSTALL_HE.png" />
<img width="640" height="480" alt="OS2-Zero : installation en thaï, page Bienvenue" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/INSTALL_TH.png" />
<img width="640" height="480" alt="OS2-Zero : installation en vietnamien, page Bienvenue" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/INSTALL_VI.png" />
<img width="640" height="480" alt="OS2-Zero : installation en grec, page Bienvenue" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/INSTALL_EL.png" />
<img width="640" height="480" alt="OS2-Zero : installation en ourdou, page Bienvenue" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/INSTALL_UR.png" />
<img width="640" height="480" alt="OS2-Zero : installation, liste des quarante-sept langues" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/LANGUES_47.png" />

La planche ci-dessous réunit les pages Bienvenue des trente-deux nouvelles langues (captures de 640 x 480 réduites de moitié, dans l'ordre du tableau) :

<img width="1280" height="1920" alt="OS2-Zero : page Bienvenue de l'installation dans les trente-deux nouvelles langues" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/INSTALL_LANGUES_32.png" />

<b>Essais (QEMU)</b> :

<ul>
	<li><b>Page Bienvenue</b> : `INSTALL /LANG:xx` pour chacune des trente-deux langues, puis le français, le japonais, l'arabe et l'anglais (les quinze premières langues n'ont pas changé) ; chaque capture a été relue (écriture, alignement à droite de l'hébreu et de l'ourdou, coupure des lignes).</li>
	<li><b>Installation complète en polonais</b> sur un disque de 300 Mo (`INSTALL /LANG:PL /AUTO`) : page de fin en polonais ; au démarrage du disque, bureau et menus en polonais ; CONFIG.SYS (lu par la console série) : `SET LANGUAGE=PL`, `COUNTRY=048`, `CODEPAGE=850,852`, `DEVINFO=KBD,PL,C:\KEYBOARD.DCP`.</li>
	<li><b>Installation complète en hindi, à la souris, avec l'image OS2INST.ISO construite</b> : Installation avancée, liste des langues (défilement par la piste et les flèches jusqu'au chinois), choix du hindi : l'assistant passe aussitôt en devanagari, le pays devient <b>Bharat (India) (091)</b> et le clavier <b>US English (103)</b> ; création d'une partition de 296 Mo, formatage HPFS, composants, transfert (les exemples de `C:\OPENVSP`, au-delà du 1 024e fichier du CD, sont copiés), page de fin « 1005 फ़ाइलें कॉपी हुईं ». Au démarrage du disque, le bureau est en hindi ; CONFIG.SYS : `SET LANGUAGE=HI`, `COUNTRY=091,C:\COUNTRY.SYS`, `CODEPAGE=850,57002`, `DEVINFO=KBD,US,C:\KEYBOARD.DCP` ; `C:\ISCII.DLL` est installé.</li>
	<li><b>CHCP</b> (console série) : les pages 852, 857, 862, 869, 874, 921, 1006, 1048, 1125, 1258, 57002 et 57011 sont acceptées ; `CHCP 999` est refusée (SYS1023).</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : installation en hindi, page Configuration du système (pays Bharat (India), clavier US)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/INSTALL_CONFIG_HI.png" />
<img width="640" height="480" alt="OS2-Zero : installation en hindi terminée (1005 fichiers copiés)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/INSTALL_FIN_HI.png" />

<b>Limites</b> :

<ul>
	<li><b>Écritures de l'Inde : mise en forme minimale.</b> Chaque lettre occupe deux cellules (glyphes de 16 x 16) ; les signes des voyelles sont posés au-dessus, au-dessous ou après la consonne, et la voyelle i (et e, ai des écritures du sud et de l'est) est dessinée avant la première consonne du groupe, comme il se doit. Mais il n'y a <b>pas de ligatures ni de conjointes</b> : une consonne sans voyelle garde son virama visible (क्ष s'écrit « क् ष ») et le reph (र् au-dessus) n'est pas remonté ; les deux parties des voyelles en deux morceaux (ொ, ো...) sont placées de part et d'autre de la consonne sans ajustement ; quelques espaces apparaissent entre les morceaux d'un même groupe. Le texte reste lisible, mais il n'a pas l'allure d'un texte composé.</li>
	<li><b>Thaï</b> : pas de coupure des mots par dictionnaire (seulement aux espaces mis dans les traductions, ou entre deux groupes de lettres) ; les tons et les voyelles hautes sont posés à une hauteur fixe (pas de remontée quand une voyelle haute et un ton se suivent).</li>
	<li><b>Hébreu et ourdou</b> : ordre visuel préparé par MKLANGS, pas d'algorithme bidirectionnel dans PM ; dans les menus et les boîtes de dialogue, le texte reste aligné à gauche ; l'ourdou n'a pas les ligatures du nastaliq (formes de la page 1006 seulement).</li>
	<li>Les textes du bureau qui sont des noms propres de jeux (Klondike, Smilings, Astromancie...) ou composés à l'exécution restent en anglais ou en français.</li>
	<li>Clavier : US English pour les langues sans disposition dans KEYB (voir plus haut) ; pas de méthode de saisie pour les écritures de l'Inde.</li>
	<li>Les boutons des boîtes de message de PMWIN (`WinMessageBox`) restent « Oui » et « Non » dans toutes les langues, et un texte de message trop long pour la boîte est coupé (cas du hindi : « Formater la partition ? ») ; sur la page Partitionnement, le long libellé hindi du bouton « Installer sur cette partition » déborde sur le bouton voisin ; les unités « Mo » et « Ko » ne sont pas traduites.</li>
	<li>PMGPI (`GpiCharString`) dessine les nouvelles pages à un octet, le thaï et le vietnamien (tons posés), mais pas encore la mise en forme des écritures de l'Inde : un programme qui écrit de l'ISCII par GPI voit les lettres une à une.</li>
</ul>

## Irlandais et maltais (nouveau, demande 162)

<b>Nouveau.</b> Le programme d'installation, le bureau et le LaunchPad parlent maintenant **quarante-neuf langues** : l'**irlandais** (Gaeilge) et le **maltais** (Malti) s'ajoutent aux quarante-sept langues. Les 111 textes de l'assistant, les textes du bureau (dossiers, objets, menus, carnets des paramètres, Configuration du système) et les 36 textes du LaunchPad sont traduits dans les deux langues ; seuls les noms propres des programmes et des jeux (Klondike, Sudoku, Othello, Developer Kit...) restent tels quels (23 textes du bureau en irlandais, 27 en maltais).

<table>
	<tr><th>Langue</th><th>SET LANGUAGE=</th><th>Aussi reconnu</th><th>Page de codes</th><th>Pays (COUNTRY=)</th><th>Clavier</th></tr>
	<tr><td>Irlandais (Gaeilge)</td><td><code>GA</code></td><td>GLE</td><td>850 (Europe de l'Ouest : á é í ó ú)</td><td>353 Eire (Ireland)</td><td>UK English (166)</td></tr>
	<tr><td>Maltais (Malti)</td><td><code>MT</code></td><td>MLT</td><td>853 (Latin-3 d'IBM : ċ Ċ ġ Ġ ħ Ħ ż Ż, à è ì ò ù)</td><td>356 Malta</td><td>UK English (166)</td></tr>
</table>

<ul>
	<li><b>Choisir la langue</b> : `INSTALL /LANG:GA` ou `/LANG:MT` (aussi `/LANG:GLE`, `/LANG:MLT`), la variable `LANGUAGE`, ou la liste de l'icône Langue de la page Configuration du système ; les deux langues y sont rangées parmi les écritures latines, par ordre alphabétique : « (GA) Gaeilge » après « (FR) Français », « (MT) Malti » après « (HU) Magyar ». Le pays (avec son drapeau : vert-blanc-orange pour l'Irlande, blanc et rouge pour Malte) et le clavier sont choisis en même temps.</li>
	<li><b>CONFIG.SYS du disque dur</b> : en maltais, `SET LANGUAGE=MT`, `COUNTRY=356,C:\COUNTRY.SYS`, `CODEPAGE=850,853`, `DEVINFO=KBD,UK,C:\KEYBOARD.DCP` ; en irlandais, `SET LANGUAGE=GA`, `COUNTRY=353,...`, `CODEPAGE=850,437` (l'irlandais s'écrit en page 850) et le clavier UK.</li>
	<li><b>Page de codes 853</b> (nouvelle) : c'est la page Latin-3 d'IBM, celle de l'ISO 8859-3 (maltais, espéranto, turc ancien). Le nouvel outil hôte [TOOLS/CP853.PY](https://github.com/gladir/OS2-0/blob/main/TOOLS/CP853.PY) déclare son codec (Python n'en a pas) pour MKLANGS et MKSBCS ; PMWIN et PMGPI en ont la police (voir [Page de codes 853](Presentation-Manager#page-de-codes-853-maltais-nouveau-demande-162)) ; DOSCALLS l'accepte (`DosSetProcessCp`, `CHCP 853`) et en met les lettres en majuscules (`DosMapCase` : ċ -> Ċ, ġ -> Ġ, ħ -> Ħ, ż -> Ż).</li>
	<li><b>Pays 353 et 356</b> : DOSCALLS donne leur format (date jour/mois/année, séparateur `/`, monnaie EUR, heure sur 24 heures, milliers `,`, décimales `.`) ; la liste des pays de l'installation a deux lignes de plus, « Eire (Ireland) » et « Malta ».</li>
	<li><b>Traductions</b> : `TOOLS/TRAD/GA.TXT` et `TOOLS/TRAD/MT.TXT`, écrites dans INSTALL.PAS, PMSHELL.PAS et LAUNCHPAD.PAS par [TOOLS/MKLANGS.PY](https://github.com/gladir/OS2-0/blob/main/TOOLS/MKLANGS.PY) comme celles des trente-deux langues (table `LANGS` de `TOOLS/LANGUES.PY`, langues 47 et 48).</li>
</ul>

<b>Corrigé (noyau, ligne CODEPAGE=).</b> Le noyau n'acceptait dans `CODEPAGE=` que les pages 437, 850, 852, 860 à 865, 936, 942, 944 et 948 : la ligne `CODEPAGE=850,853` écrite par l'installation était refusée au démarrage (« SYS1721: CODEPAGE=850,853 : page de codes non valable (ligne ignoree) », vu sur la console série), et il en allait de même, depuis les trente-deux langues, de `850,869`, `850,57002`... (fonction `CpListOk` de KERNEL/OS2KRNL.PAS). Le noyau accepte maintenant toutes les pages que DOSCALLS connaît : 853, 857, 866, 869, 874, 921, 932, 949, 1006, 1048, 1125, 1258, 1381 et les pages ISCII 57002 à 57011.

Captures (QEMU, CD-ROM d'installation construit comme dans BUILD.sh, disque de 300 Mo) :

<img width="640" height="480" alt="OS2-Zero : installation, liste des langues avec Gaeilge et Malti" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/INSTALL_LANGUES_GA_MT.png" />
<img width="640" height="480" alt="OS2-Zero : installation en maltais, page Configuration du système (Malta 356, UK English 166)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/INSTALL_CONFIG_MT.png" />
<img width="640" height="480" alt="OS2-Zero : installation en irlandais, page Configuration du système (Eire 353, UK English 166)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/INSTALL_CONFIG_GA.png" />
<img width="640" height="480" alt="OS2-Zero : installation en maltais terminée (2387 fichiers copiés)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/INSTALL_FIN_MT.png" />

<b>Essais (QEMU)</b> :

<ul>
	<li><b>Installation complète en maltais, à la souris</b> : Installation avancée, liste des langues (défilement jusqu'à Malti), choix du maltais : l'assistant passe aussitôt en maltais (« Konfigurazzjoni tas-Sistema », « Ġestjoni tal-enerġija », « Appoġġ għall-adattaturi SCSI ») ; pays <b>Malta (356)</b>, clavier <b>UK English (166)</b> ; création d'une partition de 296 Mo, formatage HPFS, composants (« Logħob u divertiment (Klondike, Ċess...) »), transfert, page de fin « 2387 fajls ikkupjati ». Au démarrage du disque, le bureau est en maltais ; CONFIG.SYS (lu par `FIND` dans une session OS/2 plein écran, tapé avec le clavier UK installé) : `SET LANGUAGE=MT`, `COUNTRY=356,C:\COUNTRY.SYS`, `CODEPAGE=850,853`, `DEVINFO=KBD,UK,C:\KEYBOARD.DCP`.</li>
	<li><b>Installation complète en irlandais</b> : mêmes étapes (« Cumraíocht an Chórais », « Deighilt an Diosca Chrua », « Formáidiú », page de fin « 2387 comhad cóipeáilte ») ; au démarrage du disque, bureau en irlandais, et plus de message SYS1721 sur la console série.</li>
	<li><b>CODEPAGE=850,853</b> sur le CD en direct, avec le noyau corrigé : pas de SYS1721 ; dans une session OS/2, `CHCP` affiche 853, `CHCP 853` est acceptée.</li>
</ul>

<b>Limites</b> :

<ul>
	<li><b>Sessions texte</b> (fenêtres OS/2 et sessions plein écran) : VIOCALLS et PMVIOP ne connaissent pas la page 853 (`VioSetCp` la refuse) ; le texte y est dessiné avec la police du VGA, et les lettres propres au maltais (ċ ġ ħ ż) n'y ont pas leur glyphe. Seuls Presentation Manager (PMWIN, PMGPI) et l'installation les dessinent.</li>
	<li><b>Clavier</b> : KEYB n'a ni disposition maltaise (MT 47) ni irlandaise ; l'installation choisit le clavier UK, qui ne permet pas de taper ċ, ġ, ħ, ż ni les voyelles accentuées de l'irlandais.</li>
	<li>Les glyphes du maltais propres à la page 853 viennent de GNU Unifont (mis en gras) : ils descendent d'environ un point plus bas que les lettres de la police du VGA (même écart que pour les pages 852, 857...).</li>
	<li>Comme dans les autres langues, les boutons des boîtes de message de PMWIN restent « Oui » et « Non », et les unités « Mo » et « Ko » ne sont pas traduites.</li>
</ul>

## Fichiers des exemples au-delà de 1 024 (corrigé)

<b>Corrigé.</b> L'assistant retenait au plus 1 024 fichiers du CD-ROM (racine et répertoires des exemples, comme `C:\OPENVSP` ou `C:\MATH`) ; le CD-ROM en compte maintenant plus de 1 060, et les derniers exemples n'étaient pas copiés, sans message (« 1024 fichiers copiés »). La liste en garde maintenant 2 048.

## Affichage plus rapide en 16 couleurs (nouveau)

<b>Nouveau.</b> En 640 x 480 x 16 couleurs (plans du VGA), les pages de l'assistant s'affichaient lentement sous VirtualBox : chaque mot écrit dans la mémoire du VGA y est une sortie de la machine virtuelle. PMWIN recopie maintenant son écran fantôme au VGA par plages, une instruction <code>REP MOVSD</code> par plage et par plan : la page Configuration du système demande 100 instructions au lieu de 4168 à 16672 écritures séparées, pour une image identique au pel près. Essayé sous VirtualBox : les pages s'affichent plus vite. Détails dans [Presentation Manager](Presentation-Manager#bibliothèque-pmwindll).

Le choix « VGA 640 x 480 (16 couleurs) » de la ligne <b>Affichage principal</b> n'écrit pas de ligne <code>SET PMRESOLUTION=</code> dans CONFIG.SYS : le système installé prend alors, comme le CD-ROM, le mode VESA 640 x 480 à mémoire linéaire quand la carte en a un, et le VGA 16 couleurs seulement sinon.

## Cartes de Cartographium dans CARTOGRA.PAK (nouveau)

<b>Nouveau.</b> Les cartes d'exemple de <a href="Programmes-Science#cartographium-appscartograpas-et-appscartprocpas-dossier-science">Cartographium</a> (205 couches GeoJSON <code>.GJS</code>, 48 projets <code>.QGS</code>, <code>SEPTILES.CSV</code> et <code>SOURCES.TXT</code> : 255 fichiers, 10 886 511 octets) ne sont plus un répertoire <code>CARTOGRA</code> des CD-ROM. La construction les emballe dans une archive compressée, <b>CARTOGRA.PAK</b> (2 636 440 octets, 24 % de la taille d'origine ; <code>MKPAK /Z</code>, voir [Construction](Construction#archives-compressées--mkpak-z-et-cartograpak-nouveau)), placée à la racine du <b>CD-ROM d'installation seulement</b> (IMAGE/OS2INST.ISO). Le CD-ROM en direct (IMAGE/OS2CD.ISO) ne contient plus du tout ces cartes.

<ul>
	<li><b>Pendant le transfert des fichiers</b>, après les autres fichiers, INSTALL.EXE ouvre <code>C:\CARTOGRA.PAK</code> et le <b>déplie dans le répertoire CARTOGRA</b> de la partition cible (<code>C:\CARTOGRA</code> une fois le disque démarré) : un fichier à chaque tic de la minuterie, avec le nom courant (« C:\CARTOGRA.PAK -&gt; E:\CARTOGRA\METROM06.GJS ») et la barre de progression qui avance avec la taille dépliée. L'archive elle-même n'est pas recopiée sur le disque dur.</li>
	<li>L'<b>espace nécessaire</b> de la page Composants compte la taille dépliée des cartes (lue dans l'archive sans la décompresser) ; le nombre de fichiers copiés de la page de fin les compte aussi.</li>
	<li>Chaque fichier est déplié par l'<i>inflate</i> du noyau (ZxInflate, partie 13f de KERNEL/OS2KRNL.PAS, recopié dans INSTALL.PAS) et sa <b>somme Adler-32</b> est vérifiée avant l'écriture. Une archive tronquée ou endommagée arrête l'installation avec un message clair (« CARTOGRA.PAK est endommagé (archive tronquée ou entrée inconnue). », « NOM : données endommagées dans CARTOGRA.PAK (deflate, Adler-32) »), comme une copie qui échoue.</li>
	<li>Un CD-ROM qui n'a pas CARTOGRA.PAK s'installe comme avant, sans les cartes.</li>
	<li>Gain (même contenu, MAKEISO) : IMAGE/OS2CD.ISO perd <b>11 173 888 octets</b> (94 337 024 → 83 163 136) ; IMAGE/OS2INST.ISO perd <b>8 536 064 octets</b> (94 337 024 → 85 800 960).</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : installation, CARTOGRA.PAK déplié dans le répertoire CARTOGRA du disque dur" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/INSTALL_CARTOPAK.png" />

Essai dans QEMU : installation facile sur un disque vierge de 600 Mo (HPFS) à partir d'un CD-ROM d'installation sans répertoire CARTOGRA, avec CARTOGRA.PAK : « 1962 fichiers copiés (89834 Ko) ». Démarré du disque dur, <code>C:\CARTOGRA</code> contient les <b>255 fichiers</b>, identiques aux originaux (taille et somme Adler-32 de chacun, calculées dans OS2-Zero par un petit programme d'essai et comparées à celles de <code>IMAGE/CARTOGRA</code>) ; <code>C:\CARTOGRA.PAK</code> n'existe pas ; <code>CARTOGRA.EXE C:\CARTOGRA\CANADA.QGS</code> ouvre la carte du Canada (4 couches).

## Imprimantes (nouveau, demande 321)

<b>Nouveau (demande 321).</b> Le choix <b>Imprimante</b> de la page Configuration du système ne proposait que « Aucune imprimante » et « IBM Null (LPT1) ». Il propose maintenant douze imprimantes de l'époque de Warp 3, chacune avec son pilote (famille entre parenthèses) : IBM Null (texte brut, IBMNULL), Epson FX-80 et Star NL-10 (ESC/P 9 aiguilles, EPSON), Epson LQ-570 et Epson LQ-850 (ESC/P 24 aiguilles, EPSONLQ), IBM Proprinter II et Okidata ML-320 (IBM 9 aiguilles, IBM42XX), HP LaserJet III et HP LaserJet 4 (PCL 5, LASERJET), HP DeskJet 500 (PCL 3, DESKJET), IBM 4019 PostScript et Apple LaserWriter II NT (PostScript, PSCRIPT). « Aucune imprimante » reste le premier choix.

<ul>
	<li><b>Choix</b> : un clic sur l'icône ou le titre Imprimante ouvre une fenêtre à deux listes : à gauche le modèle et la famille de son pilote, à droite le <b>port</b> (LPT1, LPT2, LPT3, COM1, COM2, ou le fichier <code>C:\IMPRIM.PRN</code>, où les travaux sont ajoutés à la suite). Les flèches du champ font défiler les modèles ; le champ montre le modèle et le port (« Epson LQ-570 (LPT1) »). Les libellés suivent la langue de l'installation (français, anglais, allemand, espagnol, italien, albanais ; les autres langues reçoivent le texte anglais), les noms de modèles restent tels quels.</li>
	<li><b>Système installé</b> : INSTALL écrit l'imprimante dans le profil du système du disque (<code>OS2SYS.INI</code>, par PrfOpenProfile de PMMERGE) : imprimante <code>PRINTER1</code> (« port;pilote;file;; », par exemple <code>LPT1;EPSONLQ.Epson LQ-570;LPT1Q;;</code>), sa description (le modèle), la file <code>LPT1Q</code> (<code>LPT2Q</code>, <code>COM1Q</code>... ou <code>FILEQ</code> pour le fichier ; processeur PMPRINT, priorité 5, même pilote), la file et l'imprimante par défaut et le répertoire <code>C:\SPOOL</code>. PMSPL.DLL les lit au premier travail. CONFIG.SYS reçoit une ligne REM qui rappelle le choix. Avec « Aucune imprimante », rien n'est écrit : PMSPL crée comme avant PRINTER1 (IBMNULL sur LPT1).</li>
	<li><b>Changer d'imprimante ensuite</b> : LaunchPad, Imprimante, bouton <b>Pilote...</b> (voir <a href="Presentation-Manager#pilotes-dimprimante-nouveau-demande-321">Pilotes d'imprimante</a>, où sont aussi décrits les langages produits par chaque pilote).</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : installation, Configuration du système, choix Imprimante (modèle et port)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/INSTALL_IMPRIMANTES.png" />

Essai dans QEMU : installation facile sur un disque vierge de 1 Go avec « Epson LQ-570 (LPT1) » (2650 fichiers copiés) ; au démarrage du disque dur, OS2SYS.INI contient <code>LPT1;EPSONLQ.Epson LQ-570;LPT1Q;;</code>, CONFIG.SYS la ligne REM, le spouleur rend PRINTER1 sur LPT1 avec ce pilote (SplQmQueryPInfo), et <code>PICVIEW /P C:\PICVIEW\MAISON.PIF</code> envoie sur le port parallèle de l'ESC/P 24 aiguilles (ESC * 39, 80 704 octets), décodé sur l'hôte : la maison de l'exemple. La capture montre la version finale des libellés (« IBM 9 aiguilles » pour la famille IBM Proprinter) ; l'installation complète a été faite avec la version précédente, qui n'en diffère que par ce libellé.
