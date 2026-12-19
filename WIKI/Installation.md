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


Le fichier <b>INSTALL.PAS</b> est le programme OS/2 <b>INSTALL.EXE</b>, le programme d'installation graphique d'OS/2-0, à l'apparence de l'installation d'OS/2 Warp 3 (fenêtres de Presentation Manager sur fond turquoise). Le nouveau CD-ROM <b>IMAGE/OS2INST.ISO</b> contient les mêmes fichiers que <b>IMAGE/OS2CD.ISO</b>, avec le CONFIG.SYS de <b>IMAGE/INSTALL</b> (<code>PROTSHELL=C:\INSTALL.EXE</code>) : il démarre directement dans l'installation. Une fois OS/2-0 installé, l'ordinateur démarre du disque dur, sans CD-ROM, et la partition HPFS devient l'unité C:.

<img width="640" height="480" alt="OS/2-0 : installation, page Bienvenue" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/INSTALL_BIENVENUE.png" />
<img width="640" height="480" alt="OS/2-0 : installation, page Configuration du système (avec le choix de la langue)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/INSTALL_CONFIG.png" />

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

<img width="640" height="480" alt="OS/2-0 : installation, partitionnement du disque dur" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/INSTALL_DISQUE.png" />
<img width="640" height="480" alt="OS/2-0 : installation, transfert des fichiers" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/INSTALL_COPIE.png" />

Démarrage du disque dur : le secteur d'amorce principal (<b>KERNEL/HDBOOT.ASM</b>, assemblé une fois et recopié dans le tableau MbrCode de INSTALL.PAS) cherche la partition active, lit le répertoire de la <b>zone d'amorçage</b> (secteur 1 du disque : <code>OS20BOOT</code>, puis des entrées nom, LBA, taille) et charge OS2LDR en 2000:0000 ; la zone d'amorçage (secteurs 1 à 8191, avant la première partition) contient OS2LDR, OS2KRNL et HPFS.IFS. OS2LDR lit alors des secteurs de 512 octets au lieu de 2048, charge le noyau et recopie HPFS.IFS en 00600000h ; le bloc d'information d'amorçage reçoit <code>'HD'</code> (+34h), le début de la partition active (+38h) et l'adresse de HPFS.IFS (+40h). Le noyau charge ce pilote depuis la mémoire, monte la partition active en <b>C:</b> (HPFS), puis lit C:\CONFIG.SYS et les DLL sur le disque ; le lecteur de CD-ROM n'est plus nécessaire. Nouvelle API du noyau <b>KrnDiskCtl</b> (disques IDE : description, lecture et écriture de secteurs, formatage et montage d'une partition, démontage, vidage des tampons, redémarrage) et <b>SetEnvironmentVariableA</b> (environnement du système).

<pre>qemu-img create -f raw disque.img 300M
qemu-system-i386 -m 64 -cdrom IMAGE/OS2INST.ISO -hda disque.img -boot d
qemu-system-i386 -m 64 -hda disque.img</pre>

<b>Formatage des disques de plus de 256 Mo (corrigé)</b> : sur un disque de 300 Mo ou plus, l'installation s'arrêtait sur « Le formatage a échoué (erreur 31) » ; le noyau écrivait dans son journal « SYS1719: formatage de E: impossible (erreur 29) ». La cause n'était pas une limite de taille de HPFS.IFS : après chaque écriture, le pilote IDE du noyau envoie au disque la commande <b>CACHE FLUSH</b> (E7h). Il attendait la fin de ce vidage pendant au plus un million de lectures du registre d'état, une durée qui n'était pas mesurée. Un vidage peut durer plusieurs secondes (jusqu'à 30 s selon la norme ATA ; dans QEMU, c'est un <code>fsync</code> du fichier image). L'écriture était alors comptée comme ratée (erreur 29, « write fault »). Le formatage écrit la bitmap de chaque bande de 8 Mo : plus le disque est gros, plus il y a de vidages et plus l'échec devient probable (ici, la bitmap de la bande 7). Le noyau attend maintenant à la minuterie (<code>HdWaitMs</code> : 5 s pour la fin de l'écriture, 30 s pour le vidage) ; le pilote AHCI a la même garde de 30 s pour ses commandes. Essai : installation complète (<code>INSTALL /AUTO</code>) sur un disque de 400 Mo dans QEMU, puis démarrage du disque.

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

Le programme d'installation parle maintenant aussi **russe** et **arabe**, dans leur écriture ; la liste des langues de la page Configuration du système compte quatorze langues :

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
