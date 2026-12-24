Tout OS2-Zero est compilé par **OS2PC** (`TOOLS/OS2PC.PAS`), le compilateur Pascal du projet. Free Pascal ne sert qu'à construire les outils de l'ordinateur hôte (OS2PC, MAKEISO, MKPAK, IPFC, MKZEXE) et, pour quelques serveurs et outils, à des essais sous Linux.

## Construire les images

Sous Linux (Free Pascal installé) :

```bash
W=/chemin/de/travail bash KERNEL/BUILD.sh
```

Sous Windows, `KERNEL\BUILD.BAT` fait la même construction. Le répertoire de travail `W` (par défaut `BUILD/`) reçoit les outils et le contenu du CD-ROM (`$W/cd`). Le script :

1. compile les outils hôtes avec Free Pascal (OS2PC, MAKEISO, MKPAK, IPFC, MKZEXE) ;
2. compile par OS2PC l'amorce, le chargeur, le noyau, chaque DLL et chaque programme (chaque `*.PAS` de la racine automatiquement ; ceux de `APPS/` et `DLL/` ont chacun leur ligne dans `BUILD.sh` et `BUILD.BAT`) ;
3. compresse les `.EXE` de plus de 300 000 octets, sauf `SQLCMD.EXE` (format OS2Z, voir plus bas) ;
4. écrit `IMAGE/OS2CD.ISO` (système en direct), `IMAGE/OS2INST.ISO` (installation) et la copie des fichiers système dans `IMAGE/SYSTEM/`.

Un programme de la racine qui ne se compile pas est signalé (« NOM : echec ») sans arrêter la construction ; une DLL qui ne se compile pas l'arrête.

<b>Nouveau (cartes de Cartographium).</b> Les cartes d'exemple de Cartographium (`IMAGE/CARTOGRA`) ne sont plus copiées dans un répertoire de `$W/cd` : `mkpak /Z` les emballe dans `$W/CARTOGRA.PAK`, copié seulement dans `$W/cdinst`, le contenu du CD-ROM d'installation (voir [Archives compressées : MKPAK /Z et CARTOGRA.PAK](#archives-compressées--mkpak-z-et-cartograpak-nouveau)).

<b>Corrigé (MAKEISO, 2048 fichiers).</b> Le CD-ROM compte maintenant plus de 1000 fichiers (programmes, DLL, polices à double octet, exemples rangés dans leurs répertoires). La limite de `TOOLS/MAKEISO.PAS` passe de 1024 à 2048 fichiers ; au-delà, MAKEISO s'arrête avec le message « MAKEISO: plus de 2048 fichiers. » au lieu de perdre des fichiers en silence.

<b>Corrigé (BUILD.BAT, exemples sur le CD d'installation).</b> `BUILD.sh` copie tout le CD en direct (`$W/cd`, répertoires compris) dans le CD d'installation (`$W/cdinst`). `BUILD.BAT`, lui, copie les répertoires d'exemples un à un, et six n'étaient pas dans sa liste : `QBASIC` (Zero QBasic), `CSHARP` (Zero C#), `NODEJS` (Zero Node.js), `PMREXX`, `PICVIEW` et `FLIGHT`. Le CD d'installation construit sous Windows n'avait donc pas ces exemples à installer. Ces six répertoires sont maintenant copiés, et la liste de `BUILD.BAT` correspond de nouveau à tous les répertoires d'exemples qu'il crée sur le CD en direct.

## Compiler un seul programme

```bash
$W/os2pc -Q FICHIER.PAS $W/cd/NOM.EXE
```

Les options de destination les plus courantes sont `-COS2` (par défaut, programme 32 bits d'OS2-Zero), `-COS2LX` (exécutable LX qui tourne aussi sur un OS/2 d'origine), `-CD` (programme MS-DOS 16 bits), `-COS2KRNL`, `-COS2LDR` et `-COS2BOOT` (noyau et amorce). Les commandes autonomes plus anciennes, écrites pour Turbo Pascal et Free Pascal, se compilent aussi seules sous MS-DOS, Windows ou Linux (voir la dernière section). Les noms des fichiers livrés sont en 8.3 et tous placés à la racine du CD-ROM (ISO 9660 niveau 1), sauf les exemples d'une application, rangés dans un répertoire à son nom.

<b>Nouveau (Apple II).</b> `-CAPPLEIIROM` et `-CAPPLEIIBIN` compilent un source Pascal en code 6502 : la ROM de 12 Ko de l'émulateur Apple II (`APPS/APPLEROM.PAS` → `C:\APPLE2\OS2ZERO.ROM`) et des binaires de DOS 3.3 (`.BIN`). Voir [OS2PC : compilateur Pascal -> 6502 pour l'Apple II (R65)](#os2pc--compilateur-pascal---6502-pour-lapple-ii-r65-nouveau).

## Conventions

Un programme est un seul fichier `.PAS`, autonome, sans unité partagée ni fichier inclus ; le source est en ASCII, les chaînes accentuées en page de code 850. Les conventions complètes sont dans [CLAUDE.md](https://github.com/gladir/OS2-0/blob/main/CLAUDE.md).

**Sur cette page :**

- [Le compilateur OS2PC](#le-compilateur-os2pc)
- [OS2PC : identificateurs non déclarés et lignes de plus de 255 caractères](#os2pc--identificateurs-non-déclarés-et-lignes-de-plus-de-255-caractères)
- [OS2PC : des exécutables plus petits (ISO de 92,7 Mo à 71,5 Mo)](#os2pc--des-exécutables-plus-petits-iso-de-927-mo-à-715-mo)
- [Programmes compressés (TOOLS/MKZEXE.PAS et noyau)](#programmes-compressés-toolsmkzexepas-et-noyau)
- [Archives compressées : MKPAK /Z et CARTOGRA.PAK (nouveau)](#archives-compressées--mkpak-z-et-cartograpak-nouveau)
- [OS2PC : Delete sur une AnsiString qui contient des #0 (corrigé)](#os2pc--delete-sur-une-ansistring-qui-contient-des-0-corrigé)
- [OS2PC : constante chaîne indexée, NOM[i] (corrigé)](#os2pc--constante-chaîne-indexée-nomi-corrigé)
- [OS2PC : plage de Case calculée, Ord('0')..Ord('9') (corrigé)](#os2pc--plage-de-case-calculée-ord0ord9-corrigé)
- [OS2PC : Round et Trunc vers un Int64 (corrigé)](#os2pc--round-et-trunc-vers-un-int64-corrigé)
- [OS2PC : fonction String qui sort tard par Exit (corrigé)](#os2pc--fonction-string-qui-sort-tard-par-exit-corrigé)
- [OS2PC : Chr(0) en chaîne et Insert d'un caractère (corrigé)](#os2pc--chr0-en-chaîne-et-insert-dun-caractère-corrigé)
- [OS2PC : fichier d'inclusion introuvable, compilation sans fin (corrigé)](#os2pc--fichier-dinclusion-introuvable-compilation-sans-fin-corrigé)
- [OS2PC : valeur réelle perdue dans A + F(x) (corrigé)](#os2pc--valeur-réelle-perdue-dans-a--fx-corrigé)
- [OS2PC : constante qui porte le nom d'une routine prédéfinie, ImageSize (corrigé)](#os2pc--constante-qui-porte-le-nom-dune-routine-prédéfinie-imagesize-corrigé)
- [OS2PC : SANE, Exit(Valeur), routines en paramètre, {$H+}, NewStr et unités graphiques (corrigé)](#os2pc--sane-exitvaleur-routines-en-paramètre-h-newstr-et-unités-graphiques-corrigé)
- [OS2PC : StrCat/StrPos/StrScan, PChar = Nil, H['B'], Not 0, Window de Crt, SysUtils, StringOfChar et Random (corrigé)](#os2pc--strcatstrposstrscan-pchar--nil-hb-not-0-window-de-crt-sysutils-stringofchar-et-random-corrigé)
- [OS2PC : méthodes d'objet (nouveau)](#os2pc--méthodes-dobjet-nouveau)
- [OS2PC : optimiseur ({$OPTIMIZATION REGVAR}) et directive Register (nouveau)](#os2pc--optimiseur-optimization-regvar-et-directive-register-nouveau)
- [OS2PC : champ d'un With qui porte le nom d'une routine prédéfinie, Line (corrigé)](#os2pc--champ-dun-with-qui-porte-le-nom-dune-routine-prédéfinie-line-corrigé)
- [OS2PC : cible 6502 native -CC64ROM et ROM maison du C64 (nouveau)](#os2pc--cible-6502-native--cc64rom-et-rom-maison-du-c64-nouveau)
- [OS2PC : lignes du source dans la carte -GD (nouveau)](#os2pc--lignes-du-source-dans-la-carte--gd-nouveau)
- [OS2PC : affectation tronquée à la longueur d'un String[n] (corrigé)](#os2pc--affectation-tronquée-à-la-longueur-dun-stringn-corrigé)
- [Compiler une commande avec Free Pascal ou Turbo Pascal](#compiler-une-commande-avec-free-pascal-ou-turbo-pascal)

## Le compilateur OS2PC


Le compilateur <b>OS2PC.PAS</b> (« OS/2 Pascal Compiler », dossier <b>TOOLS</b>) est dérivé de <b>TPCW32.PAS</b> du dépôt <a href="https://github.com/gladir/DEV-COOLS">DEV-COOLS</a>. Il ajoute les destinations suivantes :

<table>
	<tr><th>Option</th><th>Description</th></tr>
	<tr><td><b>-COS2BOOT</b></td><td>Image binaire brute 8086 chargée en 07C0:0000, sans DOS (OS2BOOT).</td></tr>
	<tr><td><b>-COS2LDR</b></td><td>Image binaire brute 8086 chargée en 2000:0000, sans DOS (OS2LDR).</td></tr>
	<tr><td><b>-COS2KRNL</b></td><td>Noyau 32 bits : image PE liée à 1 Mo, assembleur 80386 natif (IN/OUT, INT, LGDT, LIDT, MOV CRn, IRETD...), procédures <i>Interrupt</i>, accès direct à Mem/MemW/MemL/Port/PortW ; les fonctions utilisées par le runtime (WriteFile, CreateFileA...) sont les procédures Pascal du noyau, exportées sous le nom DOSCALLS.DLL.</td></tr>
	<tr><td><b>-CC64ROM</b></td><td>Code 6502 natif (moteur M6, nouveau) : image de ROM faite de segments, ou programme <code>.PRG</code> du C64 ; sert à la ROM maison de l'<a href="Programmes-Système#émulateur-c64-appsc64pas">émulateur C64</a> (voir <a href="#os2pc--cible-6502-native--cc64rom-et-rom-maison-du-c64-nouveau">plus bas</a>). La cible <code>-CC64</code> de TPCW32 reste à côté, inchangée.</td></tr>
	<tr><td><b>-COS2</b></td><td>Destination par défaut : programme 32 bits pour OS/2-0 (CMD.EXE et les commandes), dont les importations sont liées par le noyau. Un source commençant par <code>Library</code> produit une DLL (clause <code>exports nom [Name 'externe'] [Index ordinal]</code>, jusqu'à 4095 exportations, base préférée fixée par <code>{$IMAGEBASE $00D00000}</code>, section <code>.reloc</code> produite pour que le noyau puisse la reloger ; une constante <code>Const NOM = 'texte';</code> ou entière peut aussi être exportée comme donnée) ; une fonction déclarée <code>External 'DLL' [Name 'nom']</code> est importée de cette DLL.</td></tr>
</table>

OS2PC accepte aussi la syntaxe de Free Pascal qu'utilisent les programmes écrits pour lui (comme <b>APPS/PAINT.PAS</b>, Paint) : <code>AnsiString</code> à compteur de références (<code>{$H+}</code>), <code>Int64</code> et <code>QWord</code>, <code>PByte</code>, <code>PtrUInt</code> et l'arithmétique des pointeurs, tableaux dynamiques (<code>SetLength</code>) et paramètres tableaux ouverts, types procéduraux, procédures imbriquées appelées par une procédure sœur (lien statique), <code>Try</code> ... <code>Except</code> / <code>Finally</code> et <code>Raise</code>. Ces ajouts viennent du compilateur de <a href="https://github.com/gladir/Pasdows95">Pasdows 95</a>, un descendant d'OS2PC, et y ont été réintégrés. Comme Turbo Pascal, OS2PC signale maintenant un identificateur inconnu (au lieu d'une adresse nulle) et un identificateur déclaré deux fois dans une même portée. Une procédure ou une fonction imbriquée n'est visible que dans la routine qui la contient : une variable globale du même nom déclarée plus loin (la variable <code>T</code> du Traducteur de langue après <code>LaMatchVerb.T</code>) ou un champ lu dans un <code>With</code> (<code>ID</code>, <code>Tag</code>, <code>W</code>, <code>B</code> des décodeurs d'images de Paint) ne prend plus l'adresse du sous-programme imbriqué. Dans un <code>With</code>, <code>SizeOf(Champ)</code> donne la taille du champ (il valait 4) : <code>FillChar(Progress, SizeOf(Progress), 255)</code> ne remplissait que 4 octets, et le décodeur JPEG de Paint refusait toutes les images (« Impossible de charger »), d'un lecteur réseau comme d'un disque.

## OS2PC : identificateurs non déclarés et lignes de plus de 255 caractères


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

## OS2PC : des exécutables plus petits (ISO de 92,7 Mo à 71,5 Mo)


Le runtime d'OS2PC réserve dans le segment de données de chaque programme et de chaque DLL des tampons remplis de zéros : <code>STRRING</code> (anneau des chaînes temporaires, 64 Ko), <code>ASTRLIST</code> (16 Ko), <code>OUTBUF</code> (4 Ko), les tampons des paramètres et des fichiers... Ils étaient placés <b>avant</b> les constantes et les variables initialisées du programme : comme le .EXE ne peut omettre que les zéros de <b>fin</b> du segment de données, environ 80 Ko de zéros étaient écrits dans chaque fichier, soit à peu près 21 Mo pour l'ensemble du CD-ROM.
<ul>
	<li>Pour les cibles d'OS2-Zero (<code>-COS2</code>, et <code>-COS2LX</code>), ces tampons sont maintenant placés à la toute fin du segment de données, après les données du programme. Les zéros de fin ne sont pas écrits dans le fichier (la taille virtuelle de la section reste la même) et le chargeur du noyau met l'image à zéro, comme avant. Les autres cibles (DOS, Win32, noyau) ne changent pas.</li>
	<li>Exemples : TTT.EXE passe de 133 120 à 55 808 octets, CALC.EXE de 129 024 à 51 712, DEVMGR.EXE de 143 360 à 66 048.</li>
	<li>Chacune des deux images ISO passe de 92 710 912 octets à <b>71 493 632</b> octets.</li>
	<li>Les exemples d'OpenVSP (<code>C:\OPENVSP</code>) ne font que 0,8 Mo : les ranger dans un .PAK décompressé à l'installation aurait peu changé la taille de l'ISO.</li>
</ul>
Essais dans QEMU avec le CD-ROM reconstruit : démarrage du bureau, <code>WEBCAM /TEST /CON</code> (caméra UVC émulée, MJPEG et YUY2), compilation d'un programme par OS2PC.EXE dans OS2-Zero puis exécution du programme produit, <code>PYTHON3 -c</code> (exécutable LX), <code>MEM</code>, ouverture de WorDium.

## Programmes compressés (TOOLS/MKZEXE.PAS et noyau)


Pour alléger le CD-ROM, les <b>programmes .EXE de plus de 300 000 octets</b> (755 000 à l'origine, voir « Nouveau (seuil de 300 000 octets) » plus bas ; <code>SQLCMD.EXE</code> excepté) sont maintenant compressés à la construction, et le <b>noyau les décompresse au chargement</b>, avec un décompresseur écrit en Pascal. Le noyau (OS2KRNL), son chargeur (OS2LDR), l'amorce (OS2BOOT), toutes les DLL et les petits programmes restent tels quels. Rien ne change pour l'utilisateur : on lance PAINT.EXE ou PYTHON3.EXE comme avant, du bureau, de CMD.EXE, de North Commander ou du débogueur.

<ul>
	<li><b>Gain</b> : 20 programmes sont compressés (ACROBAT, ANYMP4, ASTRO, ASTROMAN, BROWSER, CHEMDRAW, HISTORY, IMPERIUM, OS2PC, OUTLINK, PAINT, PASCAL4, PSP, PYTHON3, REVES, TRANSLAT, VIDPLAY, VIVEO, WEBSRV, WORDIUM) : <b>47 358 425 → 11 582 679 octets</b>, soit 35,8 Mo de moins sur chaque CD-ROM (de 13 % à 31 % de la taille d'origine selon le programme). <b>IMAGE/OS2CD.ISO</b> et <b>IMAGE/OS2INST.ISO</b> passent chacun de 97,1 Mo (97 142 784 octets) à <b>61,4 Mo</b> (61 374 464 octets).</li>
	<li><b>TOOLS/MKZEXE.PAS</b> (outil hôte, Free Pascal, comme MAKEISO et MKPAK) : <code>MKZEXE [/SEUIL:n] [/D] [/Q] dossier|fichier</code>. KERNEL/BUILD.sh et KERNEL/BUILD.BAT le lancent sur le contenu du CD-ROM juste avant MAKEISO. Le compresseur est le <i>deflate</i> de zlib (niveau 9) déjà porté en Pascal dans le Convertisseur de format vidéo (écriture des PNG). Chaque fichier est aussitôt décompressé par le même algorithme que le noyau et comparé à l'original avant d'être remplacé. Seuls les .EXE sont touchés ; un .EXE déjà compressé, ou que le format ne sait pas décrire, est laissé tel quel. <code>MKZEXE /D</code> remet les programmes dans leur état d'origine.</li>
	<li><b>Format OS2Z</b> : le fichier garde ses <b>4 096 premiers octets en clair</b> (talon MZ, en-tête PE ou LX, table des sections). Le descripteur occupe la zone réservée de l'en-tête MZ (1Ch à 3Bh, toujours nulle dans un EXE d'OS2PC) : signature <code>OS2Z</code>, taille d'origine, octets gardés en tête, table des zones, position et longueur du flux, somme Adler-32 du programme d'origine. Suivent les <b>zones claires</b> (copie non compressée des sections qui contiennent les tables d'importation et d'exportation), puis le flux zlib (RFC 1950/1951) du programme entier.</li>
	<li><b>Noyau</b> (partie 13f de KERNEL/OS2KRNL.PAS) : <code>LoadProgram</code> lit le fichier, puis <code>ExeUnpack</code> le décompresse (<code>ZxInflate</code> : tables de décodage de 10 bits, un accès par symbole, puis lecture bit à bit des codes plus longs) et vérifie la somme Adler-32. Le programme d'origine se charge ensuite exactement comme avant : PE à 00400000h, PE ou LX de plus de 4 Mo à leur adresse physique avec leurs relocalisations, LX d'OS/2 2.x. Un fichier endommagé est refusé (SYS0193 dans le journal).</li>
	<li><b>Programmes qui lisent l'en-tête d'un EXE</b> : DosQueryAppType et le test MS-DOS du noyau (IsDosFile) ne lisent que l'en-tête, gardé en clair : rien à changer. Le <b>Workplace Shell</b> (PMSHELL), l'<b>Explorateur</b> et <b>North Commander</b> lisent en plus la table d'importation pour savoir si un programme est de Presentation Manager (PMWIN, PMGPI, PMMERGE) : devant un fichier <code>OS2Z</code>, ils passent par le nouvel appel <code>KrnTaskCtl 130</code>, qui lit le programme d'origine à une position donnée (l'en-tête et la table d'importation sont lus en clair, sans rien décompresser ; ailleurs, une copie décompressée est gardée en mémoire jusqu'au chargement suivant ou <code>KrnTaskCtl 132</code>). <code>KrnTaskCtl 131</code> dit si un fichier est compressé et donne ses tailles.</li>
	<li><b>Developer Kit et débogueur</b> : le <b>OS2-Zero Debugger</b> lance le programme par <code>DosExecPgm</code> (le noyau le décompresse) et lit ses structures PE dans la mémoire du processus, plus la carte .MAP : il débogue un programme compressé comme un autre. Pascal Developer, Visual Pascal et Pascal/4 Developer lancent OS2PC.EXE et PASCAL4.EXE, eux-mêmes compressés, de la même façon. Les programmes compilés sur OS2-Zero ne sont pas compressés. L'installation (INSTALL) et les outils de migration (MIGTOOLS) copient les fichiers tels quels : le disque dur installé contient les mêmes programmes compressés.</li>
	<li><b>PYTHON3.EXE</b> est compressé lui aussi : il ne se lance donc plus que sur OS2-Zero. Pour l'utiliser sur un OS/2 d'origine, le remettre dans son état d'origine par <code>MKZEXE /D PYTHON3.EXE</code> (ou le compiler avec <code>OS2PC -COS2LX</code>).</li>
	<li><b>Architecture</b> : nouveau schéma 25, <b>Applications → Programmes compressés</b> (construction, format du fichier, chargement par le noyau, lecteurs d'en-tête, KrnTaskCtl 130 à 132, ce qui ne change pas) ; l'étape 3 du schéma Application OS/2 32 bits mentionne la décompression.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : Architecture, Applications → Programmes compressés (schéma 25 : construction, format OS2Z, chargement par le noyau, KrnTaskCtl 130 à 132)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ARCHITECTURE_COMPRESSES.png" />
<img width="640" height="480" alt="OS2-Zero : le OS2-Zero Debugger arrêté au point d'entrée de CHEMDRAW.EXE compressé" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OS2DBG_COMPRESSE.png" />

Essais dans QEMU, sur un CD-ROM aux programmes compressés :
<ul>
	<li>Un programme d'essai compare, par <code>KrnTaskCtl 130</code>, PAINT.EXE (1 806 848 octets, lu par blocs de 4 Ko) et PYTHON3.EXE (9 377 753 octets, blocs de 64 Ko) compressés aux originaux : 0 octet différent. Un fichier ordinaire (CMD.EXE) est lu tel quel.</li>
	<li>Temps de lancement : OS2PC.EXE compressé 370 ms (420 ms non compressé : moins de secteurs à lire sur le CD) ; <code>PYTHON3 -c print(6*7)</code> (LX) affiche 42 en 2,0 s (1,8 s non compressé).</li>
	<li>Le bureau ouvre Paint (dossier Productivité) comme programme de Presentation Manager ; OS2PC.EXE compressé compile un programme qui s'exécute ; PASCAL4.EXE, la Visionneuse vidéo et le Convertisseur de format vidéo (plus de 4 Mo, chargés à leur adresse physique) démarrent ; le débogueur s'arrête au point d'entrée de CHEMDRAW.EXE compressé (désassemblage, symboles des importations), puis le laisse s'exécuter.</li>
	<li><code>ANYMP4 /TEST</code> sur le Convertisseur de format vidéo compressé (5,5 Mo, chargé à son adresse physique) : 49 essais, 49 OK.</li>
	<li>Disque dur HPFS fait par MIGTOOLS à partir du CD-ROM d'installation : les programmes y sont copiés compressés (PAINT.EXE 464 767 octets, PYTHON3.EXE 2 910 944) ; <code>PYTHON3 -c print(6*7)</code> affiche 42, OS2PC.EXE y compile un programme qui s'exécute, et WorDium s'ouvre du dossier Productivité comme programme de Presentation Manager (lecture par HPFS.IFS).</li>
	<li>Construction complète : les 20 programmes compressés, remis dans leur état d'origine par <code>MKZEXE /D</code>, sont identiques octet pour octet à ceux de la construction précédente.</li>
</ul>

<b>Nouveau (seuil de 300 000 octets, SQLCMD.EXE excepté).</b> KERNEL/BUILD.sh et KERNEL/BUILD.BAT lancent maintenant <code>MKZEXE /SEUIL:300000 /SAUF:SQLCMD.EXE</code> : tout programme de plus de 300 000 octets est compressé (755 000 auparavant). La nouvelle option <code>/SAUF:NOM.EXE</code> (répétable) laisse un programme tel quel : <code>SQLCMD.EXE</code> (environ 750 Ko), l'outil en ligne de commande de SQL Developer, reste non compressé. Construction complète : <b>95 programmes</b> compressés, <b>97 650 664 → 24 928 599 octets</b> (72,7 Mo de moins sur chaque CD-ROM) ; <b>IMAGE/OS2CD.ISO</b> fait 64 940 032 octets et <b>IMAGE/OS2INST.ISO</b> 67 577 856 (94 337 024 chacun avant la demande 64). Le schéma 25 de l'Architecture (Programmes compressés) donne ces chiffres. Essais dans QEMU sur les ISO reconstruites : le bureau (PMSHELL compressé), Pascal Developer, Assembler Developer (<code>ASMDEV /TEST</code> : 66 essais réussis), ML, OS9ASM et MASM fonctionnent ; <code>SQLCMD.EXE</code> garde ses 748 544 octets.

## Archives compressées : MKPAK /Z et CARTOGRA.PAK (nouveau)

<b>Nouveau.</b> <b>TOOLS/MKPAK.PAS</b> (outil hôte, Free Pascal) fabriquait les archives <b>PAK</b> d'OS2-Zero (format UPAK, comme <code>UNIPASCL.PAK</code>), sans compression. Il a maintenant l'option <b>/Z</b>, qui écrit une archive <b>compressée</b> : <code>MKPAK [/Z] archive.pak dossier [dossier_vide ...]</code>. Elle sert aux cartes d'exemple de Cartographium : <b>CARTOGRA.PAK</b>, présent seulement sur le CD-ROM d'installation et déplié par INSTALL dans <code>C:\CARTOGRA</code> (voir [Installation](Installation#cartes-de-cartographium-dans-cartograpak-nouveau)) ; le CD-ROM en direct n'a plus du tout ces cartes.

<table>
	<tr><th>Version</th><th>Format (entiers petit-boutistes)</th></tr>
	<tr><td>1 (sans /Z)</td><td><code>'UPAK'</code>, octet de version <b>1</b>, puis des entrées <code>'D'</code> longueur nom (répertoire), <code>'F'</code> longueur nom taille(4) données (fichier stocké), <code>'E'</code> (fin). Noms relatifs, séparés par <code>\</code>, en majuscules. La sortie est inchangée : <code>UNIPASCL.PAK</code> refait par le nouveau MKPAK est identique octet pour octet à l'ancien.</td></tr>
	<tr><td>2 (/Z)</td><td><code>'UPAK'</code>, octet de version <b>2</b>, les mêmes entrées <code>'D'</code>, <code>'F'</code> et <code>'E'</code>, et une de plus : <code>'Z'</code> longueur nom, <b>taille d'origine</b>(4), <b>taille compressée</b>(4), puis le <b>flux zlib</b> complet (RFC 1950 : en-tête de 2 octets <code>78h DAh</code>, flux <i>deflate</i> RFC 1951, somme <b>Adler-32</b> du fichier d'origine sur 4 octets gros-boutistes). Un fichier que la compression n'allège pas reste une entrée <code>'F'</code>. Les noms d'un répertoire sont triés : l'archive est la même d'une construction à l'autre.</td></tr>
</table>

<ul>
	<li><b>Compresseur</b> : le <i>deflate</i> de zlib de niveau 9 déjà porté en Pascal dans TOOLS/MKZEXE.PAS (repris de l'écriture des PNG du Convertisseur de format vidéo), recopié dans MKPAK, qui reste un seul fichier autonome (passé en <code>{$MODE OBJFPC}</code>). Chaque fichier est aussitôt décompressé par l'<i>inflate</i> de MKZEXE (le même algorithme que le noyau) et comparé à l'original, somme Adler-32 comprise, avant d'être écrit. La limite de 64 entrées par répertoire passe à 1 024, avec un message d'erreur au-delà (elle tronquait la liste sans rien dire).</li>
	<li><b>CARTOGRA.PAK</b> : 255 fichiers (254 compressés), <b>10 886 511 → 2 636 440 octets</b> (24 %), en 1,9 s. Une lecture indépendante (module zlib de Python) redonne les 255 fichiers identiques aux originaux.</li>
	<li><b>Lecteurs de la version 2</b> : INSTALL.EXE (déplie CARTOGRA.PAK), <b>UNPACK</b> (inflate ajouté : <code>UNPACK CARTOGRA.PAK C:\CARTES /V</code>, <code>/SHOW</code> donne aussi la taille compressée), <b>Archive compressé</b> (méthode « Deflate », lue comme une entrée Deflate d'un ZIP ; une archive modifiée qui garde des entrées compressées reste en version 2). UniPascal Administration ne lit que la version 1 (<code>UNIPASCL.PAK</code>, qui n'est pas compressé). MIGTOOLS <code>/CONTENT:SYSTEM</code> ne copie pas CARTOGRA.PAK (les exemples n'en font pas partie).</li>
	<li><b>KERNEL/BUILD.sh</b> et <b>KERNEL/BUILD.BAT</b> : <code>mkpak /Z $W/CARTOGRA.PAK IMAGE/CARTOGRA</code> à la place de la copie du répertoire ; le répertoire <code>CARTOGRA</code> laissé dans <code>$W/cd</code> par une construction précédente est retiré ; <code>CARTOGRA.PAK</code> est copié à la racine de <code>$W/cdinst</code> (nom 8.3, ISO 9660 niveau 1).</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : Archive compressé ouvre CARTOGRA.PAK (entrées Deflate)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ARCHIVE_CARTOPAK.png" />

Essais dans QEMU (CD-ROM d'installation d'essai) : <code>ARCHIVE /T D:\CARTOGRA.PAK</code> : « 255 fichier(s) essayé(s), 0 erreur(s) » ; <code>UNPACK D:\CARTOGRA.PAK C:\TESTPAK /V</code> : « 255 fichier(s) extrait(s), 10886511 octets » ; Archive compressé ouvre l'archive (capture ci-dessus). Sous Linux, une copie d'UNPACK adaptée aux chemins de Linux et compilée par Free Pascal extrait les 255 fichiers identiques aux originaux et signale un flux abîmé (« données compressées endommagées (deflate ou Adler-32) »).

Essai complet de l'installation (QEMU, IMAGE/OS2INST.ISO reconstruite, disque vierge de 600 Mo, « Installation facile ») : 2005 fichiers copiés ; après le démarrage du disque dur, <code>C:\CARTOGRA</code> contient les 255 cartes (10 886 511 octets, dépliées de CARTOGRA.PAK) et <code>CARTOGRA.PAK</code> n'est pas recopié sur <code>C:</code>. IMAGE/OS2CD.ISO ne contient ni les cartes ni CARTOGRA.PAK.

## OS2PC : types et constantes locales d'une procédure (portée)


<b>Corrigé.</b> Un type, une constante ou une valeur d'énuméré déclarés dans une procédure (sections <code>Type</code> et <code>Const</code> locales) ne sont plus visibles que dans cette procédure et dans les procédures qu'elle contient, comme en Turbo Pascal ; celui de la procédure la plus proche l'emporte, puis le nom global. Deux défauts sont corrigés :
<ul>
	<li><b>Portée</b> : la première passe d'OS2PC enregistrait les types locaux comme des types globaux, et un type local déclaré dans une procédure prenait le nom pour tout le programme (le dernier déclaré l'emportait). Un nom local restait donc visible après sa procédure, et deux procédures qui déclaraient le même nom se confondaient : dans le corps de la première, <code>SizeOf(T)</code>, un transtypage ou un <code>^T</code> désignaient le type de la seconde. Une constante locale (<code>Const N = 7;</code> dans une procédure imbriquée) écrasait la valeur de la constante globale du même nom pour le reste du programme, et deux procédures ne pouvaient pas avoir les mêmes valeurs d'énuméré (« identificateur déjà déclaré »). OS2PC note maintenant la routine qui déclare chaque type local (champ <code>Owner</code> de la table des types) et la routine propriétaire de chaque constante locale (<code>NestParent</code>, comme pour les procédures imbriquées) ; la recherche d'un nom (<code>TypeFindByName</code>, <code>SymFind</code>) part de la routine en cours et remonte vers les routines qui l'englobent. La première passe (<code>ParseTypeDecls</code>) saute les routines, comme le faisait déjà celle des variables globales.</li>
	<li><b>Alias local d'un type nommé</b> : <code>Type TText = String[255];</code> ou <code>TLanguage = Integer;</code> dans une procédure donnait le nom au type d'origine lui-même : <code>String</code>, <code>LongInt</code> ou <code>Integer</code> n'existaient plus pour le reste du programme. Un <code>^LongInt</code> pointait alors sur un entier de 16 bits, un <code>^String</code> lisait n'importe quoi, et dans Bash la commande <code>make</code> plantait (« EXCEPTION 0E », la chaîne « cc » lue comme un pointeur) dès que la commande <code>format</code>, qui déclare <code>TText = String[...]</code>, était dans le même programme. OS2PC crée maintenant une copie nommée du type, comme pour un alias global.</li>
</ul>
Essais : un programme d'essai (types et constantes du même nom dans trois procédures, une procédure imbriquée, un <code>^LongInt</code>, un <code>^String</code>, une liste chaînée locale <code>PNode = ^TNode</code>, des énumérés du même nom) donne dans OS2-Zero les mêmes valeurs que Free Pascal (avant : <code>P^</code> = 34464 au lieu de 100000, la chaîne et le <code>TText</code> global illisibles, la constante globale remplacée). Bash reconstruit avec les commandes de LINUX-0 <b>sans</b> les renommages qui contournaient le défaut plante dans <code>make</code> avec l'ancien compilateur et passe tout le script d'intégration avec le nouveau. OS2PC.EXE, compilé par lui-même, compile ce programme d'essai dans OS2-Zero et le résultat est juste. Tout le CD a été recompilé : sur 1007 fichiers, seuls changent OS2PC.EXE et trois programmes qui avaient le défaut :
<ul>
	<li><b>ANYMP4</b> (Convertisseur de format vidéo) et <b>VIDPLAY</b> (Visionneuse vidéo) : le décodeur AAC remettait son canal à zéro avec <code>SizeOf(TChannel)</code>, qui donnait le <code>TChannel</code> du décodeur AC3, déclaré plus loin (20 153 octets au lieu de 20 184) : les 31 derniers octets du canal n'étaient pas remis à zéro ;</li>
	<li><b>BASH</b> : la commande <code>lex</code> allouait ses rangées avec <code>SizeOf(Integer)</code> = 4, parce que <code>TLanguage = Integer</code> de la commande <code>mkmanifest</code> avait renommé <code>Integer</code> ; c'est maintenant 2.</li>
</ul>

## OS2PC : Delete sur une AnsiString qui contient des #0 (corrigé)

<b>Corrigé.</b> La routine du runtime d'OS2PC qui fait <code>Delete</code> sur une AnsiString (<code>ASTRDELETE</code>, dans <code>TOOLS/OS2PC.PAS</code>) recopiait la fin de la chaîne octet par octet jusqu'au premier #0 et laissait les anciens octets derrière lui. Une AnsiString peut contenir des #0 (données binaires) : <code>Delete(S, 1, K)</code> sur une réponse gzip ou une archive la corrompait. La fin de la chaîne (nouvelle longueur moins l'indice plus un octet, et le #0 final) est maintenant déplacée d'un bloc par <code>REP MOVSB</code>. Le défaut a été trouvé avec NPM de Zero Node.js (lecture HTTP « chunked » puis décompression) ; essai : <code>Delete(S, 5, 2)</code> sur <code>'AB'#0'CDEF'#0'GH'</code> donne maintenant <code>'AB'#0'CF'#0'GH'</code>. OS2PC corrigé se compile toujours lui-même.

## OS2PC : constante chaîne indexée, NOM[i] (corrigé)

<b>Corrigé.</b> Une constante chaîne nommée (<code>Const Dig = '0123456789abcdef';</code>) est rangée par OS2PC en ASCIIZ, sans octet de longueur. Le littéral indexé (<code>'abc'[2]</code>) en tenait compte, mais pas la constante nommée : <code>Dig[I]</code> lisait le caractère <code>I + 1</code>, dans tous les modes (Turbo Pascal, <code>{$MODE OBJFPC}</code>, <code>{$H+}</code> ou <code>{$H-}</code>), et <code>Dig[Length(Dig)]</code> lisait le #0 final. L'adresse d'un caractère de la constante était fausse aussi : <code>Move(Sig[1], Buf, 6)</code> prenait le code du caractère pour une adresse et copiait n'importe quoi, et <code>Move</code> d'une constante dans le programme principal était refusé (« identificateur inconnu »). Maintenant :
<ul>
	<li><code>NOM[i]</code> (lecture, comparaison, <code>Case</code>, paramètre, concaténation) recule d'un octet comme le littéral (<code>ParsePostfix</code>, drapeau posé par <code>GenLoadVar</code>) ;</li>
	<li><code>@NOM[i]</code> et <code>Move(NOM[i], ...)</code> prennent l'adresse de la donnée de la constante (<code>GenLoadAddr</code>, <code>ParseVarArgAddr</code>) ;</li>
	<li>une constante qui contient un #0 est rangée au format Pascal (avec l'octet de longueur) et ne change pas ; les constantes typées (<code>Const T : String[16] = '...'</code>) et les constantes déclarées dans une procédure (rangées avec l'octet de longueur) n'avaient pas le défaut et ne changent pas.</li>
</ul>
Programmes corrigés du même coup en les recompilant : le Pendu (<code>HANGMAN.PAS</code> : la lettre choisie par fréquence sautait le E et finissait sur le #0, hors du tableau), Outlink (signature des sauvegardes), Paint (signature <code>GIF87a</code>/<code>GIF89a</code> des GIF enregistrés), Sumy (translittération des lettres accentuées de U+0100 à U+017F), L'Apocalypse des Smilings (signature des parties enregistrées). Les sauvegardes d'Outlink et les parties de L'Apocalypse des Smilings écrites avant la correction (signature décalée <code>EBACKUP</code>#0 ou <code>POCAL01</code>#0) restent lisibles. NPM.PAS recopiait déjà ces constantes dans une variable avant de les indexer ; ce contournement reste juste.

Essais dans OS2-Zero (QEMU) avec OS2PC hôte et avec OS2PC.EXE compilé par lui-même : <code>Dig[1]</code>, <code>Dig[I]</code>, <code>Dig[I + 1]</code>, <code>Dig[(I Shr 1) + 1]</code>, concaténation, <code>Ord</code>, <code>If</code>, <code>Case</code>, paramètre, dernier caractère, constante locale, constante avec #0, constante typée, littéral, <code>@Sig[3]</code> et <code>Move(Sig[1], Buf, 6)</code> (dans une procédure et dans le programme principal) donnent tous le bon caractère ; l'ancien compilateur donnait le suivant.

## OS2PC : plage de Case calculée, Ord('0')..Ord('9') (corrigé)

<b>Corrigé.</b> OS2PC ne calculait à la compilation une étiquette de <code>Case</code> que si elle commençait par un littéral (<code>5</code>, <code>'a'</code>, <code>#13</code>, <code>-1</code>) ou par une constante nommée. Une étiquette comme <code>Ord('0')</code>, <code>Chr(65)</code>, <code>Succ('k')</code>, <code>SizeOf(LongInt) * 4</code> ou <code>LongInt($C0000033)</code> passait par le chemin des expressions évaluées à l'exécution. Ce chemin ne comparait qu'à une seule valeur et ne connaissait pas les plages : avec <code>Ord('0')..Ord('9') :</code>, le <code>..</code> restait non lu et le sélecteur allait dans une mauvaise branche. L'ancien compilateur avait le même défaut, dans tous les modes.

Ce qui change dans <code>ParseCaseStmt</code> (<code>TOOLS/OS2PC.PAS</code>) :
<ul>
	<li><b>Étiquettes constantes</b> : la nouvelle fonction <code>CaseLblConst</code> reconnaît toute étiquette calculable, faite de littéraux, d'opérateurs, de parenthèses, de constantes nommées et des fonctions que le calcul des constantes connaît (<code>Ord</code>, <code>Chr</code>, <code>Succ</code>, <code>Pred</code>, <code>Lo</code>, <code>Hi</code>, <code>Abs</code>, <code>SizeOf</code>, <code>High</code>, <code>Low</code>, transtypages). Elle est calculée à la compilation, plages comprises, des deux côtés du <code>..</code>. Un nom de fonction intégrée ne compte que s'il est suivi de <code>(</code> : une variable peut s'appeler <code>Lo</code> ou <code>Hi</code>.</li>
	<li><b>Bornes variables</b> : une plage dont une borne n'est pas constante (<code>Lo..Hi</code> avec deux variables, que permet OS2PC) compare maintenant aux deux bornes calculées à l'exécution.</li>
</ul>

Free Pascal sert de référence. Dans OS2-Zero sous QEMU, avec l'OS2PC hôte et avec OS2PC.EXE compilé par lui-même, le programme d'essai donne la même sortie que Free Pascal pour : <code>Ord('0')..Ord('9')</code>, deux plages sur une même ligne, <code>Ord('_'), Ord('$')</code>, <code>N + 100..N * 20</code>, <code>-3..-1</code>, <code>SizeOf(LongInt) * 1000</code>, <code>Chr(65)..Chr(70)</code>, <code>Succ('k')..Pred('o')</code>, une énumération (<code>Rouge..Vert</code>, <code>Succ(Vert)</code>), les bornes variables (<code>Lo..Hi</code>, <code>Hi + 1..Hi + 1</code>) et <code>LongInt($C0000033)</code>. L'ancien compilateur se trompait sur les plages avec <code>Ord</code> et <code>Chr</code> et sur les bornes variables.

Les 328 programmes du dépôt ont été compilés avec l'ancien et le nouvel OS2PC. 24 binaires changent :
<ul>
	<li>presque tous parce que des étiquettes simples (<code>Ord('n') :</code>, <code>Chr(92)</code>, <code>LongInt($C0000033)</code> dans SMB.IFS) sont maintenant calculées à la compilation, avec le même résultat qu'avant ;</li>
	<li>un seul change de comportement : la <b>Caméra</b> (<code>WEBCAM.PAS</code>), dont les touches <b>1</b> à <b>4</b> ne choisissaient pas la caméra.</li>
</ul>
Les ensembles (<code>B In [Ord('A')..Ord('Z')]</code>, utilisés par Paint) n'avaient pas le défaut. Zero Node.js (<code>NODE.PAS</code>), où le défaut a été trouvé, garde ses bornes numériques.

## OS2PC : Round et Trunc vers un Int64 (corrigé)

<b>Corrigé.</b> Hors <code>{$MODE OBJFPC}</code>, <code>Round</code> et <code>Trunc</code> d'un réel passaient par un entier de 32 bits : au-delà de 2³¹, un Int64 recevait −2147483648 (12000000000.0 donnait FFFFFFFF80000000h). Les routines <code>_TPRT_FROUND64</code> et <code>_TPRT_FTRUNC64</code> calculent maintenant la valeur sur 64 bits ; le résultat 32 bits ne change pas (un LongInt reçoit toujours 80000000h hors limites), mais la valeur exacte est prise quand le résultat va dans un Int64 ou un LongWord, dans <code>Int64(...)</code>, un paramètre Int64, une opération avec un Int64 ou un réel, <code>-Round(x)</code>, <code>Write</code>, <code>Str</code> ou une comparaison avec un entier (<code>If Round(X) > 1000</code>). <code>Round(X) * 2</code> reste un calcul 32 bits, comme en Turbo Pascal : écrire <code>Int64(Round(X)) * 2</code>. Essais dans QEMU : 12e9, −12e9, 1e15, 9e18, paramètres, tableaux, pointeurs, résultats de fonction, LongWord (3000000000) et comparaisons justes ; arrondis 32 bits inchangés.

## OS2PC : fonction String qui sort tard par Exit (corrigé)

<b>Corrigé.</b> Le résultat d'une fonction String était copié dès <code>F := X</code> dans l'anneau des 256 chaînes temporaires : après 256 autres chaînes temporaires (puis <code>Exit</code>), la case était réutilisée et la fonction rendait une valeur abîmée (souvent vide). Le résultat est maintenant gardé dans un tampon de 260 octets du cadre de la fonction et recopié dans l'anneau seulement au retour. Le défaut a été trouvé avec <code>PasBuild</code> d'ATARIST.

## OS2PC : Chr(0) en chaîne et Insert d'un caractère (corrigé)

<b>Corrigé.</b> Un Char devenait une chaîne en passant par un tampon terminé par #0 : <code>S := Chr(0)</code>, <code>S + Chr(0)</code>, un Char #0 passé à un paramètre String donnaient une chaîne vide ou tronquée, et <code>Insert(Chr(K), S, P)</code> n'insérait rien pour K = 0. La conversion fait maintenant une chaîne Pascal d'un caractère, la concaténation de ShortString suit les longueurs (<code>PCONCAT</code>) et <code>Insert</code> a ses routines <code>PINSERT</code> (ShortString) et <code>ASTRINSERT</code> (AnsiString). Essais en <code>{$H-}</code> et en <code>{$MODE OBJFPC}</code> : mêmes résultats que Free Pascal. <code>Copy</code> et <code>Delete</code> d'une ShortString s'arrêtent encore au premier #0.

Essai de contrôle refait par le coordinateur dans QEMU (même programme compilé par l'ancien et le nouvel OS2PC) : <code>Round(12e9)</code> → −2147483648 / 12000000000, <code>Trunc(−12e9−0,75)</code> → −2147483648 / −12000000000, <code>Length(Chr(0))</code> → 0 / 1, <code>Insert(Chr(0), 'ab', 2)</code> → longueur 2 / 3, fonction String qui sort par <code>Exit</code> après 400 chaînes temporaires → <code>[W]</code> / <code>[Message initial]</code>. Les 342 sources du dépôt ont été recompilés avec l'ancien et le nouvel OS2PC : mêmes codes de retour ; le bureau, Bash, GIT, Soko-Ban, ZPSHELL <code>/TEST</code> (42 réussis) et <code>ATARIST /COMPILE</code> (sorties identiques) fonctionnent avec le nouveau compilateur. Les contournements déjà écrits dans ATARIST.PAS (<code>Round64</code>) et ZPSHELL.PAS (<code>ChrS</code>) restent en place, sans effet sur le fonctionnement.

## OS2PC : fichier d'inclusion introuvable, compilation sans fin (corrigé)

<b>Corrigé.</b> Un <code>{$I fichier}</code> (ou <code>{$INCLUDE fichier}</code>) dont le fichier n'existe pas faisait tourner la compilation sans fin : dans Pascal Developer, des milliers d'avertissements « impossible d'ouvrir le fichier include » et un numéro de ligne qui grandissait toujours (par exemple en compilant <code>C:\ATARIST\SERPENT.PAS</code>, un source de Personal Pascal pour l'Atari ST qui inclut <code>GEMCONST.PAS</code>). Après l'échec, <code>IncludePush</code> (dans <code>TOOLS/OS2PC.PAS</code>) rouvrait le fichier source à son début (<code>Reset</code>) au lieu de la ligne du <code>$I</code> : le lexeur relisait tout le source, retombait sur le même <code>$I</code>, et ainsi de suite. Sous Linux, OS2PC hôte s'arrêtait plutôt sur une erreur d'exécution 103 (fichier non ouvert), car <code>IOResult</code> était lu deux fois.

Maintenant :
<ul>
	<li>le fichier inclus est cherché tel quel, puis dans le répertoire du fichier qui l'inclut, sans fermer le fichier courant ;</li>
	<li>un fichier introuvable est une <b>erreur</b> qui arrête la compilation sur la ligne du <code>$I</code> : <code>OS2PC: FATAL: ligne 12 : fichier include introuvable : GEMCONST.PAS</code> (dans Pascal Developer : « SERPENT.PAS(12) Erreur : fichier include introuvable : GEMCONST.PAS », le curseur est placé sur la ligne) ;</li>
	<li>un fichier qui s'inclut lui-même, directement ou par un autre, donne « inclusion recursive : X est deja en cours de lecture » ;</li>
	<li>plus de 8 niveaux d'inclusion donnent aussi une erreur (« inclusion trop profonde ») au lieu d'un avertissement.</li>
</ul>

Essais : OS2PC hôte sous Linux (fichier absent, fichier qui s'inclut lui-même, inclusion normale dans le même répertoire et dans un sous-répertoire), puis dans OS2-Zero (QEMU) avec OS2PC.EXE recompilé : Pascal Developer, F9 sur <code>C:\ATARIST\SERPENT.PAS</code>, s'arrête aussitôt avec une seule erreur.

<img width="640" height="480" alt="Pascal Developer : la compilation de SERPENT.PAS s'arrête sur le $I d'un fichier introuvable (une seule erreur)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PASDEV_INCLUDE.png" />

## OS2PC : valeur réelle perdue dans A + F(x) (corrigé)

<b>Corrigé.</b> Dans une expression réelle comme <code>A + F(x)</code>, OS2PC gardait la valeur de gauche (<code>A</code>) dans le registre ST(0) du coprocesseur x87 pendant qu'il calculait la droite. Si la fonction <code>F</code> employait elle-même les 8 registres de la pile x87 (expression imbriquée, autre appel...), la valeur de gauche était écrasée et le résultat devenait faux, sans aucun message. Exemples : <code>L := L + EllPathLength(...)</code> donnait à Cartographium un périmètre ellipsoïdal de la Tunisie de 77,8 km au lieu de 2 357,8 km ; <code>A * Sqrt(B - N * Qq(...))</code> faussait la projection d'Albers. CARTPROC contournait ces cas par des variables intermédiaires ; d'autres programmes pouvaient avoir le même défaut.

Maintenant, quand l'opérande de droite d'un opérateur réel (<code>+ - * /</code> et comparaisons) contient un appel de fonction ou de méthode, la valeur de gauche est mise de côté sur la pile du processeur, sur 80 bits (<code>FSTP TBYTE PTR</code>, donc sans perte de précision), pendant le calcul de la droite, puis rechargée sous le résultat de droite. La fonction appelée trouve une pile x87 vide. Une droite sans appel (variable, constante, fonction en ligne comme <code>Sqrt</code>, <code>Sin</code>, <code>Abs</code>, <code>Round</code>, conversion de type) ne change pas : le code produit reste le même. Le choix est prudent : un identificateur suivi d'une parenthèse qui n'est pas une fonction en ligne, une fonction sans paramètre, ou un champ qui porte le nom d'une méthode compte comme un appel (fonction <code>RightHasCall</code> de <code>TOOLS/OS2PC.PAS</code>, appelée par <code>ParseExprPrec</code>).

Essais dans OS2-Zero (QEMU), avec un petit programme dont la fonction remplit les 8 registres x87 :
<table>
	<tr><th>Expression</th><th>Attendu</th><th>Ancien OS2PC</th><th>OS2PC corrigé</th></tr>
	<tr><td><code>A + F(5)</code></td><td>105</td><td>35</td><td>105</td></tr>
	<tr><td><code>2.0 * Sqrt(A - 3.0 * F(2))</code></td><td>19,391</td><td>NaN</td><td>19,391</td></tr>
	<tr><td><code>L := L + F(i)</code> (10 tours)</td><td>55</td><td>120</td><td>55</td></tr>
	<tr><td><code>A - F(1) * F(3) + F(4) / F(2)</code></td><td>99</td><td>11</td><td>99</td></tr>
</table>
Pas de recul ailleurs : la Calculatrice (<code>CALC /TEST</code>) réussit ses 101 essais, et les périmètres et superficies ellipsoïdaux des 30 polygones de <code>AFRIQU01.GJS</code> calculés par <code>CARTPROC run native:exportaddgeometrycolumns --CALC_METHOD=2</code> sont identiques avant et après. Tous les programmes d'OS2-Zero sont recompilés avec le compilateur corrigé à la construction suivante.

## OS2PC : constante qui porte le nom d'une routine prédéfinie, ImageSize (corrigé)

<b>Corrigé.</b> Un programme qui déclarait une constante du même nom qu'une routine prédéfinie d'OS2PC (par exemple <code>Const ImageSize = 65535;</code>, alors que <code>ImageSize</code> est aussi la fonction de l'unité Graph) recevait l'avertissement « symbole déjà défini », et la constante était ignorée : là où elle servait dans un type (<code>Array[0..ImageSize] Of Byte</code>), sa valeur devenait 0, et ailleurs le nom désignait la routine. Pour OS9ASM, l'assembleur 6809 de DEV-COOLS, <code>SizeOf(TBytes)</code> valait 1 au lieu de 65536 : <code>GetMem</code> ne réservait qu'un octet, la deuxième passe écrivait le code assemblé par-dessus le tas du noyau, et l'écriture du module échouait ensuite (« WRITE ERROR », erreur 8 du noyau, ou module vide).

Maintenant, une constante du programme remplace une routine prédéfinie du même nom (et seulement une routine prédéfinie : un sous-programme du programme lui-même reste une erreur). Trois endroits de <code>TOOLS/OS2PC.PAS</code> changent : <code>SymAdd</code> (la constante prend la place du symbole prédéfini), <code>ConstTokAtomAt</code> (une constante lue dans un type avant l'analyse des constantes reprend la valeur déclarée), <code>IsShadowGlobal</code> (une expression charge la constante).

Essais : un petit programme donne <code>SizeOf(Array[0..ImageSize] Of Byte)</code> = 65536 (1 avant) et <code>ImageSize + 1</code> = 65536 ; dans OS2-Zero (QEMU), <code>OS9ASM C:\ASMDEV\69HELLO.A69</code> écrit un module de 73 octets dans <code>C:\ASMDEV</code>, identique à celui de la version Free Pascal, et Assembler Developer l'exécute. Les 368 sources du dépôt (racine, APPS, DLL, KERNEL, UNIPASCAL, TOOLS) ont été compilés avec un OS2PC qui signale chaque constante concernée : seul OS9ASM est touché, les autres programmes ne changent pas.

## OS2PC : SANE, Exit(Valeur), routines en paramètre, {$H+}, NewStr et unités graphiques (corrigé)

<b>Corrigé.</b> En écrivant la référence du langage de Pascal Developer (PASCAL.INF), plusieurs limites d'OS2PC avaient été relevées et décrites telles quelles. Elles sont corrigées dans <code>TOOLS/OS2PC.PAS</code> :

<ul>
	<li><b>SANE</b> rendait des résultats faux : les fonctions de l'unité (Log2, Exp2, Tan, XpwrY, XpwrI, Compound, Annuity, Scalb, Logb, CopySign, ClassReal...) sont maintenant calculées par le coprocesseur x87 (<code>GenSaneFloat</code>) ; <code>Uses SANE</code> les active. Essais : <code>Log2(8)</code> = 3, <code>Tan(0.5)</code> = 0.5463, <code>XpwrY(2, 10)</code> = 1024.</li>
	<li><b><code>Exit(Valeur)</code></b> compilait, mais la fonction rendait 0 : c'est maintenant <code>Nom := Valeur; Exit</code>, comme en Free Pascal et en Delphi.</li>
	<li><b>Routine passée en paramètre</b> d'un type procédural (<code>Applique(@Double)</code> ou <code>Applique(Double)</code>) : l'adresse de la routine est passée (autrefois l'erreur 216).</li>
	<li><b><code>{$H+}</code></b> change <code>String</code> en AnsiString partout (variables globales et locales, résultats, champs, paramètres), comme en Free Pascal et en Delphi.</li>
	<li><b>NewStr</b> (Objects) convertit son argument et ne déséquilibre plus la pile (autrefois l'erreur 216) ; le type <b>PString</b> est prédéfini.</li>
	<li>L'assembleur intégré encode <code>TEST mémoire,valeur</code> (F6/F7 /0) ; une procédure <code>Stdcall</code> d'une <code>Library</code> est exportée par un renvoi.</li>
</ul>

<b>Unités graphiques.</b> Un programme <code>Uses Graph</code> s'arrêtait au chargement (« SYS1804: La fonction LoadCursorA de DOSCALLS.DLL n'est pas disponible ») : les fonctions graphiques de Win32 que le runtime d'OS2PC appelle n'existaient pas sous OS2-Zero. Elles sont maintenant dans une nouvelle bibliothèque, <b>W32GUI.DLL</b> (<code>DLL/W32GUI.PAS</code>, voir [Bibliothèques du système](Bibliothèques-du-système#bibliothèque-w32guidll)) : un programme qui utilise Graph, Graph3, MSGraph ou WinGraph (fonction <code>ProgUsesGraph</code> d'OS2PC) importe ces fonctions de W32GUI.DLL au lieu de DOSCALLS, et le noyau (<code>ResolveImport</code>) cherche une importation de W32GUI.DLL dans la DLL avant ses propres exportations. La fenêtre graphique de 640 × 480 en 16 couleurs est une fenêtre de Presentation Manager titrée « NOM.EXE - Graph », dessinée dans une image en mémoire ; ReadKey et KeyPressed lisent le clavier de cette fenêtre, CloseGraph la ferme et la console reprend. Défauts du runtime corrigés au passage :

<ul>
	<li><b>GetPixel</b> rendait la couleur RVB (d'où l'erreur 201 dans une variable Word) : il rend l'indice de la palette (0 à 15).</li>
	<li><b>Arc</b> lisait 8 valeurs alors que 5 sont empilées et ne dessinait rien ; <b>PieSlice</b> dessinait un cercle et <b>Sector</b> une ellipse pleine : les trois suivent maintenant Turbo Pascal (angles en degrés, sens trigonométrique, 0 à 3 heures), dans une nouvelle routine <code>GRARC</code> calculée au x87.</li>
	<li><b>FloodFill</b> remplissait en blanc : il prend la couleur de SetFillStyle.</li>
	<li><b>OutText</b> empilait le texte avant les coordonnées (le programme s'arrêtait) : il écrit à la position courante et l'avance, comme Turbo Pascal.</li>
	<li><b>Graph3</b> (Turbo Pascal 3) : GraphColorMode, GraphMode et HiRes ouvrent la fenêtre graphique (autrefois des ébauches vides), HiResColor choisit la couleur, TextMode revient au mode texte et ferme la fenêtre.</li>
	<li><b>MSGraph</b> (QuickPascal) : <code>_OutText</code>, <code>_SetTextPosition</code> et <code>_SetTextColor</code> n'étaient que des ébauches ; le texte s'écrit maintenant à la ligne et à la colonne demandées (cellules de 8 × 16), dans sa couleur. Les variables du runtime ajoutées pour cela sont aussi déclarées à l'assembleur binaire (<code>BcDefineDataLabel</code>) : une étiquette absente de cette liste y prend l'adresse 0 du segment de données, sans message.</li>
</ul>

Essais dans OS2-Zero (QEMU) : GRDEMO (Uses Graph, Crt) dessine les 16 couleurs de la palette EGA, Line, Circle, Ellipse, Arc, FillEllipse, FloodFill dans un rectangle, PieSlice, Sector, OutTextXY, OutText et PutPixel ; <code>GetPixel</code> rend 4 (rouge) dans la zone remplie, ReadKey rend la touche frappée dans la fenêtre et CloseGraph revient à CMD.EXE ; deux lancements de suite fonctionnent. Un programme MSGraph (compilé avec <code>--quickpascal</code>) dessine rectangles, lignes et texte (<code>_GetPixel</code> rend 14 et 12) ; un programme Graph3 dessine ses traits par Draw et Plot et TextMode rend la console. Les 390 sources du dépôt (racine, APPS, DLL, KERNEL) se compilent avec le compilateur corrigé.

<img width="640" height="480" alt="OS2-Zero : programme Uses Graph compilé par OS2PC, fenêtre W32GUI.DLL (palette, cercle, ellipse, arc, secteurs, FloodFill, OutText)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OS2PC_GRAPH.png" />
<img width="640" height="480" alt="OS2-Zero : programme MSGraph (QuickPascal) : rectangles, ligne et _OutText" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OS2PC_MSGRAPH.png" />
<img width="640" height="480" alt="OS2-Zero : programme Graph3 (Turbo Pascal 3) : GraphColorMode, Draw et Plot" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OS2PC_GRAPH3.png" />

## OS2PC : StrCat/StrPos/StrScan, PChar = Nil, H['B'], Not 0, Window de Crt, SysUtils, StringOfChar et Random (corrigé)

<b>Corrigé.</b> En écrivant les 50 exemples de Pascal Developer (<code>C:\PASCAL</code>), on a relevé plusieurs défauts d'OS2PC qui obligeaient à des contournements. Ils sont corrigés dans <code>TOOLS/OS2PC.PAS</code> (cibles 32 bits : OS/2-0, Win32, LX) :

<ul>
	<li><b>Unité Strings</b> : <code>StrCat</code>, <code>StrPos</code>, <code>StrScan</code>, <code>StrRScan</code>, <code>StrECopy</code>, <code>StrIComp</code>, <code>StrMove</code>, <code>StrLCopy</code>, <code>StrLCat</code> et <code>StrLIComp</code> empilaient leurs paramètres dans l'ordre du source alors que le runtime les lit dans l'ordre inverse : <code>StrCat(Dest, ' Pascal')</code> écrivait dans la constante. Les paramètres sont maintenant remis dans le bon ordre avant l'appel. <code>StrScan(P, 'j')</code> accepte un caractère littéral, et <code>StrPos</code> ne perd plus ECX (le calcul des longueurs ne passe plus par <code>lstrlenA</code>).</li>
	<li><b><code>P = Nil</code></b> (ou <code>&lt;&gt; Nil</code>) sur un <code>PChar</code> était compilé comme une comparaison de chaînes et plantait quand <code>P</code> valait Nil ; c'est maintenant une comparaison de pointeurs.</li>
	<li><b><code>H['B']</code></b> : un tableau indicé par <code>Char</code> avec un caractère littéral comme indice prenait l'adresse de la chaîne au lieu du code du caractère.</li>
	<li><b><code>WriteLn(A = B)</code></b> sur deux chaînes affichait un nombre au lieu de <code>TRUE</code>/<code>FALSE</code>.</li>
	<li><b><code>Not 0</code></b>, <code>Not 5</code> ou <code>Not M</code> (constante entière) étaient traités comme des booléens (<code>TRUE</code>) : ils donnent maintenant <code>-1</code> et <code>-6</code>, comme Turbo Pascal. Une constante non typée <code>Debug = True;</code> est un Boolean (<code>WriteLn(Debug)</code> affiche <code>TRUE</code>, et non 1).</li>
	<li><b><code>Window(X1, Y1, X2, Y2)</code></b> de l'unité Crt ne faisait que retenir la zone : <code>GotoXY</code> en tenait compte, mais <code>ClrScr</code> effaçait tout l'écran, <code>ClrEol</code> allait jusqu'au bord de l'écran et <code>WriteLn</code> débordait de la fenêtre. Maintenant <code>ClrScr</code> efface la fenêtre seule avec la couleur courante, <code>ClrEol</code> s'arrête à son bord droit, et le texte écrit revient à la ligne au bord droit de la fenêtre et la fait défiler seule (CR, LF, retour arrière comme Turbo Pascal). Sans <code>Window</code>, la sortie suit le chemin habituel, aussi rapide qu'avant.</li>
	<li><b>SysUtils</b> (nouveau) : avec <code>Uses SysUtils</code>, OS2PC fournit <code>IntToStr</code>, <code>IntToHex</code>, <code>StrToInt</code>, <code>StrToIntDef</code>, <code>FloatToStr</code>, <code>StrToFloat</code>, <code>Trim</code>, <code>TrimLeft</code>, <code>TrimRight</code>, <code>UpperCase</code>, <code>LowerCase</code>, <code>CompareStr</code>, <code>CompareText</code>, <code>SameText</code>, <code>QuotedStr</code>, <code>FileExists</code>, <code>DeleteFile</code>, <code>ExtractFileName</code>, <code>ExtractFilePath</code>, <code>ExtractFileExt</code>, <code>ChangeFileExt</code>, <code>IncludeTrailingPathDelimiter</code> et <code>ExcludeTrailingPathDelimiter</code>. <b>StringOfChar</b> (unité System de Free Pascal) est disponible sans <code>Uses</code>. Ces routines sont écrites en Pascal dans le compilateur (tableau <code>SU_RT_LINES</code>) ; <code>SuInjectPrelude</code> insère seulement celles que le programme appelle sans les déclarer lui-même, juste après <code>Program</code> et <code>Uses</code> (l'en-tête <code>Program</code> est facultatif, comme en Free Pascal). Un programme qui a déjà sa propre <code>Trim</code>, ou une variable nommée <code>IntToHex</code>, garde la sienne. Les chaînes sont des ShortString (255 caractères au plus) ; <code>Format</code> et les exceptions de SysUtils ne sont pas fournis (<code>StrToInt</code> d'un texte invalide affiche <code>EConvertError</code> et arrête le programme).</li>
	<li><b><code>Random(N)</code></b> ne rendait jamais plus de 32767 : <code>Random(100000)</code> restait sous 32768. Au-delà de 32768, le nombre est maintenant fait de trois tirages (32 bits) et ramené à l'intervalle <code>0..N-1</code>. Pour <code>N</code> jusqu'à 32768, la suite reste exactement la même qu'avant (mêmes niveaux et mêmes parties pour un <code>RandSeed</code> donné). <code>Random(0)</code> rend 0 au lieu de diviser par zéro.</li>
</ul>

Vérification : les 387 programmes du dépôt (<code>*.PAS</code>, <code>APPS/*.PAS</code>, <code>DLL/*.PAS</code>) ont été compilés avec l'ancien et le nouvel OS2PC et leurs listages comparés. Seuls PAINT (trois tests <code>D.Text &lt;&gt; Nil</code> sur un PChar, maintenant corrects), NPM, SVN et SFCLIENT (un <code>And</code> entre deux comparaisons de chaînes évalué en court-circuit, même résultat) changent, en plus des appels de <code>Random(N)</code>. Aucun programme du dépôt ne reçoit de routine SysUtils injectée.

Essais dans OS2-Zero (QEMU). Une fenêtre de Crt (<code>Window(10, 5, 40, 12)</code>, fond rouge) dans laquelle 15 lignes plus longues que la fenêtre reviennent à la ligne et défilent, puis <code>GotoXY(3, 2)</code>, <code>Write('XY')</code> et <code>ClrEol</code> ; le reste de l'écran n'est pas touché :

<img width="720" height="400" alt="OS2-Zero : Window de l'unite Crt compilee par OS2PC, texte limite a la fenetre rouge qui defile seule" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OS2PC_WINDOW.png" />

Les routines SysUtils, <code>StringOfChar</code>, <code>FileExists('C:\CMD.EXE')</code> et <code>Random(100000)</code> / <code>Random(2000000000)</code> :

<img width="720" height="400" alt="OS2-Zero : IntToStr, IntToHex, Trim, UpperCase, FloatToStr, ExtractFileName, FileExists et Random(100000) compiles par OS2PC" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OS2PC_SYSUTILS.png" />

<b>Corrigé (opérande manquant).</b> OS2PC acceptait sans message une expression à laquelle il manque un opérande, comme <code>X := A And ;</code> ou <code>(A * ) + 1</code>, et produisait un code faux. Il s'arrête maintenant avec « ligne N : expression attendue avant ';' ». Deux défauts de ce genre se cachaient dans le dépôt : <code>Gen := GenCtr And ;</code> dans GAMEPAD.DLL (corrigé avec l'application Bluetooth) et deux couleurs de <code>RtPut</code> dans OPENGL.DLL (voir [Matériel et multimédia](Matériel-et-multimédia)). Les 390 programmes du dépôt ont été recompilés avec l'ancien et le nouveau compilateur : seul OPENGL changeait, et il est corrigé.

Pas encore fait : les AnsiString de plus de 255 caractères dans une expression faite seulement de constantes. Les méthodes d'objet déclarées hors du type (<code>Procedure TPoint.Init</code>), l'héritage et les méthodes virtuelles sont maintenant pris en charge dans le code 32 bits : voir [OS2PC : méthodes d'objet](#os2pc--méthodes-dobjet-nouveau).

## OS2PC : méthodes d'objet (nouveau)

<b>Nouveau.</b> OS2PC acceptait la déclaration d'un type <code>Object</code>, mais pas ses méthodes : <code>Procedure TPoint.Init(...)</code> n'était pas compilée, l'héritage et les méthodes virtuelles n'existaient pas. Les programmes écrits pour Turbo Pascal 5.5 à 7 ou pour Free Pascal (<code>{$MODE TP}</code>, <code>{$MODE OBJFPC}</code>) avec des objets compilent maintenant pour les cibles 32 bits (OS/2-0 par défaut, Win32, <code>-COS2LX</code>), avec les règles de Turbo Pascal :

<ul>
	<li><b>Méthodes statiques</b> : <code>Procedure T.M(...)</code>, <code>Function T.M : X</code>, <code>Constructor</code> et <code>Destructor</code> reçoivent un paramètre caché <code>Self</code> (adresse de l'instance, passé en premier). Dans le corps, les champs et les méthodes de <code>T</code> et de ses ancêtres s'emploient sans préfixe, comme dans <code>With Self Do</code> ; <code>Self</code> s'écrit aussi en toutes lettres. Les paramètres et le type du résultat peuvent être omis dans l'en-tête de l'implémentation (ils sont repris de la déclaration). Appels : <code>V.M(...)</code>, <code>P^.M</code>, <code>A[I].M</code>, <code>R.Obj.M</code>, <code>With V Do M</code>, appel sans préfixe depuis une autre méthode (ou depuis une procédure imbriquée dans une méthode), <code>Inherited M</code> et <code>TAncetre.M</code>. Une méthode-fonction s'emploie dans une expression (<code>P^.Aire + 1</code>, <code>WriteLn(V.Desc)</code>), y compris pour un résultat <code>Real</code>, <code>String</code> ou <code>AnsiString</code>.</li>
	<li><b>Héritage</b> : <code>T2 = Object(T1)</code> reprend les champs et les méthodes de <code>T1</code> ; une instance de <code>T2</code> se passe à un paramètre <code>Var X : T1</code>.</li>
	<li><b>Méthodes virtuelles</b> (<code>Virtual</code>, aussi <code>Override</code> et <code>Abstract</code> en mode Free Pascal) : table des méthodes virtuelles (VMT) à la manière de Turbo Pascal, une par type (taille de l'instance, VMT de l'ancêtre, puis l'adresse de chaque méthode virtuelle). Le pointeur de VMT est placé dans l'instance après les champs du premier type qui a des méthodes virtuelles ; il est écrit par l'appel du constructeur (<code>V.Init(...)</code>). L'appel par <code>P^.M</code>, par un paramètre <code>Var</code>, par <code>Self</code> (dans une méthode) ou dans un <code>With</code> sur ces formes passe par la VMT ; l'appel sur une variable ordinaire (<code>V.M</code>) est lié à la compilation, comme dans Turbo Pascal : il marche même sans constructeur.</li>
	<li><b><code>New(P, Init(...))</code></b>, <b><code>P := New(PType, Init(...))</code></b> et <b><code>Dispose(P, Done)</code></b> : allocation puis constructeur, destructeur (appel par la VMT) puis libération.</li>
	<li><b>Classes</b> (<code>{$MODE OBJFPC}</code> ou <code>{$MODE DELPHI}</code>) : <code>TNom = Class(TParent) ... End</code> ; une variable de classe est une référence (pointeur) vers l'instance. <code>TNom.Create(...)</code> alloue l'instance (mise à zéro, VMT à l'offset 0) puis appelle le constructeur ; <code>X.Free</code> (rien si <code>X</code> vaut Nil) et <code>X.Destroy</code> appellent le destructeur puis libèrent l'instance. Une classe sans ancêtre descend de <code>TObject</code> (<code>Create</code>, <code>Destroy</code> virtuel, <code>Free</code>), fourni par OS2PC. <code>X.Champ</code>, <code>X.M</code>, <code>X.Suiv.Val</code>, <code>With X Do</code>, <code>Result := Self</code>, <code>Montre(Self)</code>, <code>TNoeud = Class;</code> (déclaration anticipée) et <code>Override</code> sont pris en charge. <code>Private</code>, <code>Protected</code>, <code>Public</code>, <code>Published</code> sont acceptés et sans effet. <code>Property P : T Read FChamp Write FChamp</code> est un autre nom du champ.</li>
</ul>

Ce qui est refusé, avec un message clair plutôt qu'un code faux : une méthode déclarée mais non implémentée (<code>methode TPOINT.SOMME declaree mais non implementee</code>), un champ ou une méthode inconnus (<code>champ ou methode inconnu : TPOINT.FOO</code>), <code>Inherited</code> hors d'une méthode ou sans nom de méthode, l'appel direct d'une méthode abstraite, une méthode virtuelle redéfinie sans <code>Virtual</code>, une propriété qui lit ou écrit par une méthode (<code>Read GetX</code>), les méthodes de classe (<code>Class Procedure</code>), <code>Is</code> et <code>As</code>, la surcharge (<code>Overload</code>) et les conventions d'appel (<code>CDecl</code>, <code>StdCall</code>...) sur une méthode, <code>Property</code> dans un <code>Object</code> de Turbo Pascal.

Fonctionnement : avant l'analyse, OS2PC récrit chaque implémentation <code>Procedure T.M(params)</code> en une routine ordinaire <code>T__M(Var Self : T; params)</code> dont le corps est entouré de <code>With Self Do</code> ; un constructeur ou un destructeur devient une procédure. La table des types objet (<code>ObjTI</code>, <code>ObjPar</code> : ancêtre, <code>ObjVmt</code> : position du pointeur de VMT, <code>ObjSlots</code> : nombre d'entrées) et celle des méthodes (<code>MethObj</code>, <code>MethKind</code>, <code>MethSlot</code> : entrée de la VMT) sont remplies avec les types (<code>ParseTypeDecls</code>) ; les VMT sont des données initialisées (<code>_TPVMT_NOM</code>) émises après les variables globales. Un appel virtuel lit la VMT dans l'instance : <code>MOV EAX,[ESP+Self] ; MOV EAX,[EAX+ofs] ; CALL [EAX+8+4*n]</code>. Les programmes sans méthode ne passent par aucun de ces chemins. Une limite : comme le reste d'OS2PC, les champs ne sont pas alignés et une <code>String</code> occupe toujours 256 octets, donc <code>SizeOf</code> d'un objet diffère de celui de Free Pascal ; les champs AnsiString d'une instance libérée ne sont pas finalisés.

Essais (sorties comparées à celles de Free Pascal, identiques ligne pour ligne) :

<ul>
	<li><b>TPoint / TPoint3</b> (méthodes statiques, <code>Inherited</code>, héritage) : <code>Point 1,2</code>, <code>Somme=3</code>, <code>Point3 3,4,5</code>.</li>
	<li><b>TFigure / TRect / TCarre</b> (méthodes virtuelles, constructeurs, destructeurs, <code>New</code> et <code>Dispose</code> sous leurs deux formes, paramètre <code>Var</code> polymorphe, <code>With</code>, tableau d'objets, objet dans un record, fonction récursive, résultat <code>Real</code> et <code>String</code>, paramètres omis dans l'implémentation, procédure imbriquée qui lit les champs) : 26 lignes identiques ; seul <code>SizeOf</code> diffère (264 et 268 au lieu de 40 et 48).</li>
	<li><b>Compteurs</b> (<code>Private</code>/<code>Public</code>, objet qui contient deux objets, <code>With P^ Do</code>, paramètre <code>Var</code> d'une méthode, méthode dans une condition et dans une expression) et <b>pile en <code>{$MODE OBJFPC}</code></b> (<code>Result</code>, AnsiString, <code>Double</code>, <code>inherited Decrit + ' (2)'</code>).</li>
	<li><b>Classes</b> : TAnimal / TChien / TChat (<code>Create</code> à paramètres, <code>Inherited Create</code>, <code>Destroy</code> qui appelle <code>Inherited Destroy</code>, <code>Override</code>, propriétés, tableau de classes, <code>Free</code> d'une référence Nil) ; liste chaînée TListe / TNoeud (déclaration anticipée, <code>TNoeud.Create</code> dans une méthode, <code>N.Proprio := Self</code>, <code>Assigned</code>, <code>L.Tete.Suiv.Val</code>, <code>With L Do</code>, <code>With L.Tete Do</code>, destructeur qui libère les nœuds) ; <code>Self.Double</code> virtuel, <code>Montre(Self)</code>, méthode qui rend une nouvelle instance, <code>With B.Copie Do ... Free</code>.</li>
</ul>

Dans OS2-Zero (QEMU), en ligne de commande, les programmes TPoint, TFigure, TAnimal et TListe compilés en exécutable PE (cible par défaut) et en exécutable LX (<code>-COS2LX</code>) affichent exactement ces sorties. Compilés en <code>-CW32</code>, ils donnent la même sortie, et OS2PC compilé par lui-même produit des exécutables identiques octet pour octet. Les 387 programmes du dépôt ont été compilés avec l'ancien et le nouvel OS2PC : 386 listages identiques ; DLL/TESTVDM.PAS est refusé de la même façon par les deux (<code>PrefixSeg</code> non déclaré). Aucun n'implémente de méthode ; les seuls types objet, les <code>Class(TObject) End</code> des exceptions de PAINT, NODE et ZPSHELL, sont traités comme avant.

## OS2PC : optimiseur ({$OPTIMIZATION REGVAR}) et directive Register (nouveau)

<b>Nouveau.</b> OS2PC sait maintenant produire du code plus rapide. Jusqu'ici, chaque emploi d'une variable la relisait en mémoire (<code>MOV EAX,[EBP-8]</code>) et chaque paramètre passait par la pile. Deux ajouts, à la manière de Free Pascal et de Delphi :

<ul>
	<li><b>Directive <code>{$OPTIMIZATION REGVAR,PEEPHOLE}</code></b> (aussi écrite <code>{$OPTIMISATION ...}</code>), valable pour les routines qui la suivent :
	<ul>
		<li><b>REGVAR</b> : dans une routine qui contient une boucle, les variables locales et les paramètres de 32 bits les plus employés (LongInt, Integer, pointeurs, Boolean, paramètres <code>Var</code>, résultat d'une fonction) restent dans les registres <b>ESI</b>, <b>EDI</b> et <b>EBX</b>. Une variable dont l'adresse est prise (<code>@X</code>, passage en <code>Var</code>), un réel, une chaîne ou un tableau restent en mémoire. Le registre est recopié en mémoire avant un appel qui pourrait le modifier, et rechargé aux étiquettes et aux sauts : le programme se comporte exactement comme sans optimisation.</li>
		<li><b>PEEPHOLE</b> (optimisations à lucarne) : accès direct à une variable au lieu de <code>LEA EAX,[EBP-n]</code> puis lecture par EAX, <code>PUSH</code>/<code>POP</code> inutiles supprimés, relecture d'une valeur qu'on vient d'écrire supprimée, et un <code>If A < B Then</code> saute directement selon la comparaison au lieu de passer par un booléen (0 ou 1) puis un test.</li>
		<li><code>NOREGVAR</code>, <code>NOPEEPHOLE</code>, <code>ON</code>, <code>OFF</code>, <code>DEFAULT</code>, <code>LEVEL1</code> (PEEPHOLE seul) à <code>LEVEL4</code> ; sur la ligne de commande : <code>-O1</code> à <code>-O4</code>, <code>-O-</code>, <code>-OoREGVAR</code>, <code>-OoNOPEEPHOLE</code>...</li>
	</ul></li>
	<li><b>Directive <code>Register</code></b> après l'en-tête d'une routine (<code>Function MinI(A, B : LongInt) : LongInt; Register;</code>) : les paramètres arrivent dans <b>EAX</b>, <b>EDX</b> et <b>ECX</b> au lieu d'être empilés. Elle s'applique aux routines de 1 à 3 paramètres de 32 bits, ni imbriquées, ni méthodes, ni exportées, ni External ; ailleurs elle est acceptée et sans effet (avant, elle était ignorée partout, et refusée sur une méthode). La routine garde son entrée ordinaire : <code>@MinI</code> s'emploie comme avant (variable procédurale, paramètre).</li>
</ul>

<b>Sans directive ni option <code>-O</code>, OS2PC produit exactement le même code qu'avant</b> : dans la construction complète, 388 programmes et DLL sont identiques octet pour octet à ceux de l'ancien OS2PC. Seuls changent, en plus des trois modules ci-dessous et d'OS2PC.EXE, <b>ANYMP4.EXE</b> et <b>VIDPLAY.EXE</b> : leur encodeur H.264 (repris de FFMPEG-0, écrit pour Free Pascal) portait déjà <code>{$OPTIMIZATION REGVAR}</code> ... <code>{$OPTIMIZATION NOREGVAR}</code>, que l'ancien OS2PC ignorait. Vérifié dans OS2-Zero : <code>ANYMP4 /TEST</code> donne les mêmes 49 résultats avec l'ancien et le nouveau programme (même MP4 de 30 229 octets, relu par le décodeur), et l'encodage H.264 de l'essai passe de 56,8 à 46,7 s (−18 %). VIDPLAY contient le même code d'encodeur, à la ligne près. La directive est activée dans les modules où le temps compte, ceux du Presentation Manager : <b>PMWIN.DLL</b>, <b>PMGPI.DLL</b> et <b>PMSHELL.EXE</b> (le bureau) ; leurs petites routines d'accès à la mémoire (RdL, WrL, RdW, WrW, RdB, WrB, MinI, MaxI, AbsI) sont déclarées <code>Register</code>. Une routine qui contient un bloc <code>Asm</code>, un <code>Try</code> ou la directive <code>Interrupt</code> n'est jamais touchée. Avec l'option <code>-asm</code>, la liste montre après chaque routine les variables placées dans les registres (<code>; REGVAR : [EBP-4]=ESI [EBP-12]=EDI</code>).

Fonctionnement : quand l'optimisation est active pour une routine, OS2PC ne l'assemble plus instruction par instruction : il garde tout son code dans un tampon (<code>RvAdd</code>), puis <code>RvFlush</code> le normalise (<code>RvNormalize</code>), applique les optimisations à lucarne (<code>RvPeephole</code>), compte les accès à chaque variable de 32 bits et choisit les trois plus employées pour les registres libres (<code>RvChoose</code>), et récrit le code en suivant pour chaque variable l'état « registre à jour / mémoire à jour » (<code>RvEmitAll</code>). Les appels entre routines du programme savent quels registres l'appelée préserve (<code>RvKeep</code>) : une variable n'est recopiée en mémoire que si l'appel peut la modifier. Une routine <code>Register</code> a deux entrées : <code>NOM</code> (lit les paramètres sur la pile, pour les appels indirects) et <code>NOM_R</code> (les reçoit dans EAX, EDX, ECX) ; l'appel direct dépile les arguments dans les registres puis appelle <code>NOM_R</code>.

Résultats :

<ul>
	<li>Tailles : PMWIN.DLL 543 744 → 452 608 octets (−17 %), PMGPI.DLL 366 080 → 320 512 octets (−12 %), PMSHELL.EXE 1 791 488 → 1 788 928 octets (avant compression).</li>
	<li>Vitesse, mesurée dans OS2-Zero (QEMU) par un programme d'essai qui dessine 100 fois une scène (rectangle plein, 24 GpiBox, 192 GpiLine, 24 WinDrawText) puis force 100 rafraîchissements complets de sa fenêtre : <b>dessin GPI 7 970 → 4 550 ms (−43 %)</b>, <b>rafraîchissement 5 170 → 3 610 ms (−30 %)</b>.</li>
	<li>Exactitude : un programme d'essai de 39 lignes de résultats (récursion, boucles For/While/Repeat, Break, Exit, Case, With, chaînes, procédures imbriquées, Byte/Word, réels, adresses, décalages, paramètres Var, routines Register avec Forward, imbriquées, appel par <code>@</code>) donne dans OS2-Zero la même sortie compilé sans optimisation, compilé en <code>-O2</code> et compilé par Free Pascal. OS2PC se compile encore lui-même. Le bureau, les dossiers, la Calculatrice fonctionnent avec les modules optimisés.</li>
</ul>

<b>Nouveau</b> : la directive est aussi active dans le Gestionnaire des tâches (TASKMGR.PAS), l'Explorateur (EXPLORER.PAS), la Caméra (WEBCAM.PAS et CAMERA.DLL) et le Téléviseur (TV.PAS), avec <code>Register</code> sur leurs petites routines d'accès à la mémoire ; le code de ces modules rétrécit de 8 à 13 %.

<b>Nouveau (optimisations à lucarne supplémentaires, émulateurs Amiga et Atari ST)</b> : la directive est active dans l'émulateur Amiga (APPS/AMIGA.PAS) et l'émulateur Atari ST (APPS/ATARIST.PAS), dont les routines appelées à chaque instruction du 68000 sont déclarées <code>Register</code>. <code>RvPeephole</code> a reçu de nouvelles règles, appliquées seulement quand le registre ou les indicateurs qu'elles suppriment ne servent plus ensuite (<code>RvDeadAfter</code>) :

<ul>
	<li><b>Opérande direct</b> : <code>MOV EBX,X</code> puis <code>ADD|SUB|AND|OR|XOR|CMP EAX,EBX</code> devient <code>op EAX,X</code> quand X est une constante ou une variable en mémoire ; un décalage par une constante (<code>MOV EBX,n</code>, <code>MOV ECX,EBX</code>, <code>SHL EAX,CL</code>) devient <code>SHL EAX,n</code>.</li>
	<li><b>Opérande gauche simple</b> : <code>MOV EAX,X</code>, <code>PUSH EAX</code>, <code>MOV EAX,Y</code>, <code>POP EBX</code>, <code>op EAX,EBX</code> devient <code>MOV EAX,Y</code>, <code>op EAX,X</code>.</li>
	<li><b>Inc / Dec</b> : la suite <code>LEA</code>/<code>PUSH</code>/<code>POP</code>/accès par EBX d'un <code>Inc(V, X)</code> devient une lecture, une addition et une écriture directes de V.</li>
	<li><b>Affectation</b> : <code>LEA EAX,[V]</code>, <code>PUSH EAX</code>, calcul de la valeur (au plus 40 instructions, sans saut, sans toucher à ESP, appels seulement vers des routines du programme), <code>POP EBX</code>, <code>MOV [EBX],EAX</code> devient le calcul suivi de <code>MOV [V],EAX</code>.</li>
	<li>Les indicateurs sont morts à un <code>RET</code> ; à un appel, EBX est mort pour un appel indirect (<code>CALL EAX</code>) et EAX pour l'appel d'une procédure du programme qui n'est ni <code>Register</code> ni imbriquée.</li>
</ul>

Résultats, mesurés dans OS2-Zero sous QEMU en mode déterministe (<code>-icount shift=1</code> : le temps de l'invité ne dépend plus de la charge de l'ordinateur hôte) : un programme 68000 de 3 000 000 de tours de boucle dans l'émulateur Amiga passe de <b>24 290 à 15 140 ms (−38 %)</b>, le Workbench au repos de <b>135 à 200 trames par seconde</b> ; AMIGA.EXE passe de 1 270 272 à 1 059 840 octets, ATARIST.EXE de 1 222 144 à 1 032 192 octets. Exactitude : le programme d'essai arithmétique (décalages, divisions, comparaisons, Inc/Dec, octets et mots) et un second programme (objets et méthodes virtuelles, procédures imbriquées, variables procédurales, enregistrements, tableaux de Word et de Byte) donnent dans OS2-Zero la même sortie compilés avec et sans optimisation, et la même que Free Pascal ; <code>ATARIST /TEST</code> donne le même résultat qu'avant ; recompilés avec le nouvel OS2PC, PMWIN.DLL, PMGPI.DLL, PMSHELL.EXE, l'Explorateur et le Gestionnaire des tâches fonctionnent, <code>TV /TEST</code> se termine normalement et <code>ANYMP4 /TEST</code> donne ses 49 essais OK. Un programme sans directive est toujours compilé octet pour octet comme avant (vérifié sur CALC.EXE et AUTRACAD.EXE).

<b>Nouveau (demande 163, Serveur Web)</b> : la directive est active dans le Serveur Web (APPS/WEBSRV.PAS, entourée de <code>{$IFDEF OS2PC}</code> pour que la version Free Pascal des essais sous Linux reste la même), avec <code>Register</code> sur 38 routines appelées sans arrêt (rotations et blocs de SHA-256, AES-GCM, X25519 et P-256, tampons, lecture des champs TLS, Btrieve et PostgreSQL, pile de la machine des pages). WEBSRV.EXE passe de 1 245 696 à 1 070 080 octets (−14 %). Dans QEMU en mode déterministe, temps relevé par le serveur : connexion HTTPS 2 170 → 1 650 ms (−24 %), 64 Ko en HTTPS 1 080 → 750 ms (−31 %), page PSP de calcul 820 → 700 ms (−15 %), page PHP 980 → 860 ms (−12 %) ; les fichiers servis en clair ne changent pas. Limite observée : seules 141 des 1 076 routines du serveur reçoivent des variables en registres. <code>RvChoose</code> ne prend un registre que si la routine ne s'en sert pas déjà ; dans une grande routine (la boucle <code>VmRun</code> de la machine des pages, 700 lignes), le générateur emploie EBX comme registre d'adresse et ESI/EDI pour copier les enregistrements, et il ne reste aucun registre libre : seules les optimisations à lucarne s'y appliquent. Voir <a href="Serveurs#outils-réseau--serveur-web-appswebsrvpas">Serveur Web</a> pour les mesures et les essais d'exactitude.

<b>Nouveau (demande 167, SQLCMD)</b> : la directive est active dans SQLCMD.PAS (entourée de <code>{$IFDEF OS2PC}</code> ; le binaire Free Pascal est identique à celui d'avant), avec <code>Register</code> sur quinze petites routines (types SQL, mise à NULL d'une valeur, écriture des mots d'une page, lecture et écriture des pages, jetons du parseur, arbre syntaxique, tris). SQLCMD.EXE passe de 749 568 à 672 768 octets (−10 %). Dans QEMU en mode déterministe : SELECT −3 %, lancement d'un <code>-q</code> −2 %, INSERT et boucle WHILE inchangés. Limites : <code>Integer</code> fait 16 bits en <code>{$MODE TP}</code> et REGVAR ne place que des variables de 32 bits (22 routines sur 353 gardent des variables dans les registres) ; le temps de SQLCMD est passé dans le noyau et dans la remise à zéro d'un jeu de résultats de plus de 9 Mo à chaque INSERT ou SET ; <code>Register</code> reste sans effet sur <code>ReadWord</code> et <code>ReadLong</code>, dont la page est un paramètre <code>Const</code> de type tableau (<code>RegProcOk</code> refuse les agrégats qui ne sont pas <code>Var</code>, même passés par adresse). Voir <a href="Commandes#commande-sqlcmd--clone-de-sql-server-pour-les-fichiers-mdf-sqlcmdpas">SQLCMD</a> pour les mesures et les essais d'exactitude.

<b>Corrigé (demande 167) : Inc d'une variable de 8 ou 16 bits avec la vérification des bornes.</b> Dans une routine optimisée d'un programme compilé avec la vérification des bornes (<code>{$R+}</code>, le réglage par défaut d'OS2PC quand le source n'a pas <code>{$R-}</code>), <code>Inc(I)</code> sur une variable de 8 ou 16 bits (Byte, Word, SmallInt, <code>Integer</code> en <code>{$MODE TP}</code>) était faux. Le code de départ est <code>LEA EAX,[EBP-4]</code>, <code>PUSH EAX</code>, <code>MOV ECX,1</code>, <code>POP EBX</code>, <code>MOVSX EAX,WORD PTR [EBX]</code>, <code>ADD EAX,ECX</code>, puis deux gardes des bornes (<code>CMP EAX,-32768</code>, <code>JGE L1</code>, <code>CALL _TPRT_RANGEERR</code>, <code>L1:</code>, et de même pour 32767) et enfin <code>MOV WORD PTR [EBX],AX</code>. <code>RvNormalize</code> s'arrêtait au premier saut, qu'il prenait pour la fin de l'instruction Pascal : la lecture devenait <code>MOVSX EAX,WORD PTR [EBP-4]</code> et <code>LEA</code>, <code>PUSH</code> et <code>POP EBX</code> étaient retirés, mais l'écriture restait <code>MOV WORD PTR [EBX],AX</code> avec la valeur qu'EBX avait par hasard : la variable ne changeait pas et deux octets étaient écrits n'importe où (en anneau 0). Cas minimal (sortie attendue : 15 ; le programme compilé par l'ancien OS2PC tourne sans fin dans OS2-Zero) :

<pre>
Program T;
{$OPTIMIZATION REGVAR,PEEPHOLE}
Procedure P;
Var I : SmallInt; N : LongInt;
Begin
  I := 1; N := 0;
  While I &lt;= 5 Do
  Begin
    N := N + I;
    Inc(I);
  End;
  WriteLn(N);
End;
Begin
  P;
End.
</pre>

Correction : la nouvelle fonction <code>RvRangeGuard</code> reconnaît une garde (<code>Jcc L</code>, <code>CALL _TPRT_RANGEERR</code>, <code>L:</code> ; l'appel ne revient pas) ; <code>RvNormalize</code> et <code>RvDeadAfter</code> la traversent au lieu de s'y arrêter, et l'écriture devient aussi <code>MOV WORD PTR [EBP-4],AX</code>. Vérifié : le cas minimal affiche 15 dans OS2-Zero (comme compilé sans optimisation) ; SQLCMD.EXE n'a plus aucune écriture fautive (41 avant) ; les treize autres modules optimisés (PMWIN, PMGPI, PMSHELL, TASKMGR, EXPLORER, WEBCAM, CAMERA, TV, AMIGA, ATARIST, ANYMP4, VIDPLAY, WEBSRV) sont identiques octet pour octet avec l'ancien et le nouveau compilateur (ils ont <code>{$R-}</code> ; dans EXPLORER, aucune garde des bornes ne tombe entre la lecture et l'écriture d'une variable) ; un programme sans la directive ne passe pas par l'optimiseur et ne change pas ; OS2PC se compile encore lui-même.

La directive est décrite dans la référence du langage (PASCAL.INF, menu Aide de Pascal Developer) : sections <b>$OPTIMIZATION</b> et <b>Register</b>.

## OS2PC : champ d'un With qui porte le nom d'une routine prédéfinie, Line (corrigé)

Dans <code>With R Do</code>, une instruction qui commence par un champ portant le nom d'une routine prédéfinie (<code>Line := 0</code>, <code>Circle := 3</code> : procédures de l'unité Graph intégrée) appelait la routine au lieu d'affecter le champ ; AutraCAD écrivait le champ en entier (<code>LispParser.Nodes[...].Line := 0</code>) pour l'éviter. Les expressions étaient déjà justes ; c'est l'analyse des instructions qui essayait les routines prédéfinies, et les procédures du programme lui-même, avant les champs du <code>With</code> actif.

Correction (<code>ParseStmtCore</code> de <code>TOOLS/OS2PC.PAS</code>) : comme en Pascal, un champ du <code>With</code> actif suivi de <code>:=</code>, <code>[</code>, <code>.</code> ou <code>^</code> masque la routine prédéfinie, la procédure du programme et la variable locale du même nom. AutraCAD écrit de nouveau <code>Line := 0</code>.

Essai dans OS2-Zero (QEMU) d'un programme qui affecte <code>Line</code>, <code>Col</code> et <code>Circle</code> dans <code>With R Do</code>, puis <code>Line</code> dans <code>With A[I] Do</code> : l'ancien OS2PC affiche <code>5 7 0 0</code> (deux champs jamais écrits), le nouveau <code>2 7 3 9</code>. PMSHELL, CMD, EXPLORER, PMWIN, PMGPI, OS9, WINOS2, ARCHITEC, WEBSRV, IMPERIUM et EMULPC sont compilés à l'octet près comme avant ; AutraCAD compilé par le nouvel OS2PC réussit ses 27 essais (<code>AUTRACAD /TEST</code>, dont l'AutoLISP, qui passe par ce <code>With</code>).

<img width="720" height="400" alt="OS2-Zero : le programme d'essai compilé par l'ancien OS2PC (5 7 0 0) puis par le nouveau (2 7 3 9)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OS2PC_WITH.png" />

## OS2PC : Inc Total sans parenthèses (corrigé)

<b>Corrigé.</b> OS2PC acceptait sans rien dire une procédure prédéfinie écrite sans ses parenthèses : <code>Inc Total;</code> se compilait, mais ne faisait rien. Le nom de la procédure était sauté, puis <code>Total</code> était lu comme une expression perdue. Le défaut touchait toutes les procédures prédéfinies à arguments obligatoires : <code>Inc</code>, <code>Dec</code>, <code>New</code>, <code>Dispose</code>, <code>GetMem</code>, <code>FreeMem</code>, <code>Move</code>, <code>FillChar</code>, <code>Mark</code>, <code>Release</code>, <code>SetTextBuf</code>, <code>ChDir</code>, <code>MkDir</code>, <code>RmDir</code>, <code>GetDir</code>, <code>Include</code>, <code>Exclude</code>, <code>Str</code>, <code>Val</code>, <code>Delete</code>, <code>Insert</code> et <code>SetLength</code>. Comme Free Pascal et Turbo Pascal, OS2PC s'arrête maintenant sur une erreur : « ligne 5 : "(" attendu apres Inc (procedure predefinie : Inc(...)) » (fonctions <code>StdProcNeedsArgs</code> et <code>CheckStdProcParen</code>, appelées par <code>ParseStmtCore</code>). Un nom suivi de <code>:=</code>, <code>.</code>, <code>[</code> ou <code>^</code> (une variable du même nom) passe toujours. Une procédure ou une méthode du programme qui porte le même nom passe aussi : <code>Insert;</code> ou <code>Close;</code> dans une méthode d'objet, <code>Delete;</code> d'une procédure déclarée par le programme. Les routines dont les arguments sont facultatifs ne changent pas (<code>Halt</code>, <code>Exit</code>, <code>WriteLn</code>...). La cible DOS 16 bits (<code>-CD</code>) refusait déjà <code>Inc Total</code>. Essai : les 402 sources du dépôt (racine, <code>APPS/</code>, <code>DLL/</code>) compilés par l'ancien et le nouvel OS2PC donnent le même résultat, succès ou échec, et des exécutables identiques octet pour octet. Le défaut avait été relevé en écrivant Zero QuickPascal.

## OS2PC : cible 6502 native -CC64ROM et ROM maison du C64 (nouveau)

<b>Nouveau.</b> L'option <code>-CC64ROM</code> d'OS2PC compile un sous-ensemble de Pascal en <b>vrai code 6502</b>. Elle a été ajoutée pour écrire en Pascal la ROM de l'<a href="Programmes-Système#émulateur-c64-appsc64pas">émulateur C64</a> : <code>APPS/C64ROM.PAS</code>, un seul fichier, donne <code>C64ROM.BIN</code> (45 056 octets), copié à la racine du CD-ROM (<code>C:\C64ROM.BIN</code>).

```bash
$W/os2pc -Q -CC64ROM APPS/C64ROM.PAS $W/cd/C64ROM.BIN          # la ROM maison
$W/os2pc -Q -CC64ROM -asm APPS/C64ROM.PAS C64ROM.BIN           # avec la liste C64ROM.LST
$W/os2pc -Q -CC64ROM IMAGE/C64/DEMO.PAS $W/cd/C64/DEMO.PRG     # un programme .PRG
```

La cible <code>-CC64</code> qui existait déjà (héritée de TPCW32) ne change pas : elle donne des programmes <code>.PRG</code> dont le code est produit par une interprétation à la compilation (BONJOUR.PRG des exemples en vient). <code>-CC64ROM</code> est un moteur à part (<b>M6</b>, entre les marques <code>{ >>> MOTEUR M6 >>> }</code> et <code>{ <<< MOTEUR M6 <<< }</code> de <code>TOOLS/OS2PC.PAS</code>) : il ne prend au compilateur que ses jetons (le lexeur), compile, écrit l'image puis arrête le programme, comme le moteur DOS 16 bits. Aucune autre cible ne passe par lui.

<b>Le langage.</b> Constantes, constantes typées et tableaux, types <code>Byte</code>, <code>Char</code>, <code>Boolean</code>, <code>Word</code>, <code>Integer</code>, <code>Pointer</code> et tableaux à une dimension, variables (<code>Absolute</code> pour une adresse fixe), procédures et fonctions, <code>If</code>, <code>While</code>, <code>Repeat</code>, <code>For</code>, <code>Case</code>, <code>Exit</code>, <code>Break</code>, <code>Continue</code>, <code>Mem[]</code>, <code>MemW[]</code>, <code>Lo</code>, <code>Hi</code>, <code>Addr</code>/<code>@</code>, <code>SizeOf</code>, transtypages, et l'<b>assembleur 6502</b> en ligne (<code>Asm</code> ... <code>End</code>, étiquettes <code>@L:</code>, <code>DB</code>, <code>DW</code>, variables Pascal par leur nom). Les ajouts propres à une ROM :

<ul>
	<li><code>Segment Kernal = $E000..$FFFF;</code> : une région de ROM ; <code>Segment Nom;</code> seul : les déclarations suivantes y vont. <code>Segment Basic2 = $A000..$BFFF Bank 1;</code> : une <b>banque</b> qui partage ses adresses avec d'autres ; l'image met les segments à la suite. Un appel d'une banque vers une autre passe par un relais de 5 octets (<code>_RELAIS_nom</code>) et un aiguillage commun (<code>_BANQUES</code>) placés dans un segment toujours visible ; ils changent de banque par le registre <code>BANKREG</code> (constante du programme), appellent la routine et remettent la banque de l'appelant.</li>
	<li><code>Pool ZA = $03..$13;</code> : de la mémoire vive. Il n'y a <b>pas de pile de données</b> : les paramètres, variables locales et temporaires de chaque routine sont dans un <b>cadre statique</b> en page zéro, et les cadres se recouvrent selon le graphe des appels (la récursion est refusée). Le premier paramètre arrive dans A (A et X pour 16 bits), le résultat revient dans A (et X).</li>
	<li>Directives : <code>Org $FFD2;</code> (routine à une adresse fixe : table de sauts du KERNAL), <code>Interrupt;</code> (cadres à part pour ce qui tourne sous interruption), <code>Assembler;</code>, <code>Forward;</code>, <code>Static;</code> (cadre hors de la page zéro, dans un <code>Pool</code> au-delà de <code>$FF</code> : la page zéro ne suffit pas à tout l'interpréteur BASIC) et <code>NoReturn;</code> (routine qui ne revient jamais, comme les erreurs du BASIC : ses appels ne comptent pas dans le graphe).</li>
	<li>Dans un bloc <code>Asm</code>, <code>CALLS P1, P2</code> n'émet rien et déclare les routines que le bloc atteint par un vecteur ou une table de sauts (<code>JSR $FFD2</code>) : sans cela, leurs cadres pouvaient recouvrir ceux de l'appelant.</li>
	<li><code>Segment Prg = $0801..$9FFF;</code> : un programme <code>.PRG</code> ; la ligne BASIC <code>10 SYS 2061</code> est mise en tête d'office (LOAD puis RUN le lancent).</li>
</ul>

<b>La ROM maison.</b> <code>APPS/C64ROM.PAS</code> (environ 6 300 lignes) contient le KERNAL (<code>$E000</code>-<code>$FFFF</code>), le BASIC en quatre banques de 8 Ko vues tour à tour en <code>$A000</code>-<code>$BFFF</code> (registre <code>$DF0E</code> de l'émulateur) et le jeu de caractères (4 Ko, dessiné pour OS2-Zero). Disposition de l'image : 0 KERNAL, 8192 BASIC banque 0, 16384 caractères, 20480, 28672 et 36864 BASIC banques 1 à 3. Le KERNAL garde la table de sauts officielle (<code>$FF81</code>-<code>$FFF3</code>), les vecteurs du 6510 et ceux de la mémoire vive (<code>$0314</code>-<code>$0333</code>), quelques points d'entrée très utilisés (<code>$E544</code>, <code>$EA31</code>, <code>$FCE2</code>...) et les variables de la page zéro et des pages 2 et 3 aux adresses du C64. Les nombres réels sont au format de 5 octets du BASIC V2 ; les quatre opérations sont en assembleur, les fonctions (SQR, LOG, EXP, SIN, COS, TAN, ATN, puissance, RND) en Pascal. Aucun octet de la ROM d'origine n'est repris. Le KERNAL utilise <b>l'interface de l'hôte</b> de l'émulateur en <code>$DF00</code>-<code>$DF0F</code> (LOAD, VERIFY, SAVE, OPEN, CLOSE, CHKIN, CHKOUT, CLRCHN ; voir la section de l'émulateur) et une mémoire privée en <code>$DE00</code>-<code>$DEFF</code> et <code>$DF10</code>-<code>$DFFC</code> (zone d'extension, vide sur un C64 sans cartouche).

Tailles (sortie de la compilation) : KERNAL 6 488 octets sur 8 192, BASIC 4 164 + 5 063 + 7 120 + 3 659 octets, caractères 4 096 ; cadres : 76 octets de page zéro pour le programme, 15 pour l'interruption, 58 octets de cadres <code>Static</code>.

<b>Construction.</b> <code>KERNEL/BUILD.sh</code> et <code>KERNEL/BUILD.BAT</code> compilent la ROM juste après les autres systèmes émulés, avant l'émulateur, puis les exemples <code>IMAGE/C64</code> (BONJOUR.PRG par <code>-CC64</code>, DEMO.PRG par <code>-CC64ROM</code>) dans <code>C:\C64</code> ; BUILD.sh vérifie que l'image fait 45 056 octets.

<b>Rien ne change pour les autres cibles.</b> Le moteur n'est appelé que par <code>-CC64ROM</code> ; le reste d'OS2PC n'a reçu que l'option, sa ligne dans <code>os2pc -?</code> et les commentaires (le diff de <code>TOOLS/OS2PC.PAS</code> ne contient que des ajouts). Vérifié en comparant octet pour octet les fichiers produits par l'OS2PC d'avant et celui d'après : CALC, CMD, XCOPY, LUNAR et NES (<code>-COS2</code>), le noyau et OS2LDR (<code>-COS2KRNL</code>, <code>-COS2LDR</code>), PYTHON3 (<code>-COS2LX</code>, 9,4 Mo) et BONJOUR.PRG (<code>-CC64</code>) sont identiques, et les 393 programmes du dépôt (racine, <code>APPS/</code>, <code>DLL/</code>, sauf C64 et C64ROM) compilés un par un par les deux : 392 fichiers identiques octet pour octet, DLL/TESTVDM.PAS refusé de la même façon par les deux (<code>PrefixSeg</code> non déclaré). OS2PC compilé par lui-même (OS2PC.EXE) compile toujours.

## OS2PC : lignes du source dans la carte -GD (nouveau)

Pour le pas à pas par ligne de [Zero CodeView](Programmes-Developer-Kit#corrigé-demande-148--les-limites-de-zero-codeview) (demande 148), la carte <code>.MAP</code> qu'écrit <code>-GD</code> (programmes PE <code>-COS2</code> et Win32) se termine maintenant par les <b>lignes du source</b> : une ligne <code>LINES NOM.PAS</code> (le nom du fichier seul, sans le répertoire de la construction), puis une ligne <code>LINE numéro adresse</code> (adresse hexadécimale sur 8 chiffres, comme les symboles) pour chaque début d'instruction Pascal du programme principal ; les adresses vont croissant, une même ligne peut revenir (le code d'une boucle <code>For</code> est coupé en deux). Les lignes du runtime incorporé ne sont pas écrites. Les lecteurs qui attendent une adresse en tête de ligne (OS2-Zero Debugger, Pascal Developer...) les sautent.

Le relevé se fait dans <code>ParseStmt</code> (<code>LnMark</code> note la ligne du jeton avec la longueur du code à cet instant) ; avec l'optimiseur (<code>{$OPTIMIZATION}</code>, <code>-O</code>), la ligne est attachée à la première instruction mise dans le tampon (<code>RvLn</code>) et notée quand le tampon est vidé, après les suppressions de l'optimiseur. <b>Le code produit ne change pas</b> : vérifié en compilant avec l'OS2PC d'avant et celui-ci, avec et sans <code>-GD</code>, PMSHELL, CMD, PASDEV, CV, TD, QP et TURBO (EXE identiques octet pour octet) ; OS2PC se compile toujours lui-même (Free Pascal, puis OS2PC par OS2PC). Exemple (CVDEMO) :

<pre>
LINES CVDEMO.PAS
LINE 30 0040100D
LINE 36 0040102A
LINE 36 00401044
LINE 42 0040108D
</pre>

## OS2PC : compilateur Pascal -> 6502 pour l'Apple II (R65) (nouveau)

L'émulateur [Apple II](Programmes-Système#apple-ii-appsapple2pas) n'utilise aucune ROM d'Apple : sa ROM (moniteur et BASIC compatible Applesoft) est écrite en Pascal, dans [`APPS/APPLEROM.PAS`](https://github.com/gladir/OS2-0/blob/main/APPS/APPLEROM.PAS), et compilée par OS2PC. La cible `-CAPPLEII` qui existait déjà ne fait qu'évaluer à la compilation les `Write`/`WriteLn` de littéraux ; OS2PC reçoit donc un vrai compilateur Pascal → 6502, **R65**, un bloc autonome de `TOOLS/OS2PC.PAS` (identificateurs préfixés par `R65`, placé avant le programme principal) :

```bash
$W/os2pc -Q -CAPPLEIIROM APPS/APPLEROM.PAS $W/cd/APPLE2/OS2ZERO.ROM
$W/os2pc -Q -CAPPLEIIBIN IMAGE/APPLE2/BONJOUR.PAS $W/cd/APPLE2/BONJOUR.BIN
$W/os2pc -CAPPLEIIROM -MAP source.pas sortie.rom     (carte : adresse et taille de chaque routine)
```

<ul>
<li><code>-CAPPLEIIROM</code> écrit l'image brute de la zone <code>{$IMAGE lo,hi}</code> (par défaut $D000-$FFFF, 12 288 octets : la ROM de l'Apple II) ; <code>-CAPPLEIIBIN</code> écrit un binaire de DOS 3.3 (adresse et longueur sur 4 octets, puis le code ; zone par défaut $0803-$95FF), le programme principal au début, terminé par RTS, que l'émulateur charge et lance (Fichier → Ouvrir, ou <code>APPLE2 BONJOUR.BIN</code>).</li>
<li>Langage : types <code>Byte</code>, <code>Char</code>, <code>Boolean</code> (8 bits), <code>Word</code>, <code>Integer</code>, <code>Pointer</code> (16 bits), tableaux d'une dimension ; constantes, constantes typées (tables en ROM ; <code>Array Of Byte</code> sans bornes, dont la taille vient de l'initialisation), variables <code>Absolute</code> ; procédures et fonctions <b>sans récursivité</b> (paramètres et variables locales statiques) ; <code>If</code>, <code>While</code>, <code>Repeat</code>, <code>For</code> (<code>To</code>, <code>DownTo</code>), <code>Case</code> (valeurs, intervalles, <code>Else</code>), <code>Exit</code>, <code>Break</code>, <code>Continue</code>, <code>Inc</code>, <code>Dec</code> ; opérateurs <code>+ - * Div Mod And Or Xor Not Shl Shr</code> et comparaisons ; <code>Mem[]</code>, <code>MemW[]</code>, <code>Hi</code>, <code>Lo</code>, <code>Ord</code>, <code>Chr</code>, transtypages, <code>@x</code>, <code>SizeOf</code>, <code>High</code>, <code>Low</code> ; chaînes littérales (adresse d'une copie terminée par 0).</li>
<li><code>Asm ... End</code> et <code>Assembler</code> : l'assembleur 6502 complet, avec étiquettes locales (<code>@1:</code>), <code>DB</code>/<code>DW</code>, <code>#&lt;Nom</code> et <code>#&gt;Nom</code>, et l'accès aux variables et aux paramètres par leur nom.</li>
<li>Convention d'appel : le premier paramètre arrive dans A (A et X sur 16 bits), les suivants sont écrits par l'appelant dans le cadre de l'appelé ; une fonction rend A (A/X). Une procédure Pascal peut ainsi servir de point d'entrée appelé par du code 6502 (COUT reçoit le caractère dans A).</li>
<li>Les cadres des procédures de la région 1 <b>se recouvrent selon le graphe des appels</b> (deux procédures qui ne peuvent pas être actives en même temps partagent la même mémoire, comme les compilateurs du 8051) ; ceux de la région 2 (<code>{$REGION 2}</code> : routines appelables de l'extérieur) sont disjoints.</li>
<li>Directives : <code>{$IMAGE lo,hi}</code>, <code>{$ORG adr}</code> (la routine ou la table suivante est placée à cette adresse : points d'entrée officiels du moniteur, $E000 et $E003 du BASIC, vecteurs $FFFA-$FFFF), <code>{$FRAME1 lo,hi}</code>, <code>{$FRAME2 lo,hi}</code>, <code>{$REGION 1|2}</code>, <code>{$RAM lo,hi}</code>, <code>{$TEMP t,p,u}</code> (temporaires du code produit). Le code est produit en instructions symboliques par routine, les branchements trop longs sont allongés (Bcc inversé + JMP), puis les routines à adresse fixe sont placées et les autres rangées dans les trous qui restent, la plus grande d'abord. Une image trop pleine est refusée (« image pleine : NOM (n octets) ne tient pas »).</li>
</ul>

La ROM maison faisait 12 277 octets sur 12 288 (283 routines). Depuis la demande 153 (points d'entrée d'Applesoft pour DOS 3.3 et ProDOS), elle déclare <code>{$IMAGE $C800,$FFFF}</code> : 14 336 octets, dont 12 482 utilisés ; OS2PC place d'abord les morceaux à adresse fixe (<code>{$ORG}</code>), puis range les autres routines, les plus grosses d'abord, à partir de $C800 (banque de ROM maison que l'émulateur montre toujours en $C800-$CFFF). `KERNEL/BUILD.sh` et `KERNEL/BUILD.BAT` la compilent juste après OS2PC, avec les exemples Pascal de `IMAGE/APPLE2` (`-CAPPLEIIBIN`), avant l'émulateur `APPS/APPLE2.PAS`. Aucune image de ROM n'est dans le dépôt : elle est refaite à chaque construction.

Le bloc R65 ne touche à rien du reste du compilateur : le programme principal d'OS2PC l'appelle seulement quand la ligne de commande contient `-CAPPLEIIROM` ou `-CAPPLEIIBIN`. Vérification : les 394 sources de la racine, de `APPS/` et de `DLL/` (sauf la ROM) compilés par l'ancien et le nouvel OS2PC donnent des fichiers identiques octet pour octet (393 ; DLL/TESTVDM.PAS est refusé de la même façon par les deux, `PrefixSeg` non déclaré), de même que le noyau (`-COS2KRNL`) et la cible `-CAPPLEII` ; OS2PC se compile lui-même.

## OS2PC : affectation tronquée à la longueur d'un String[n] (corrigé)

<b>Corrigé : troncature des String[n].</b> Dans les programmes 32 bits (<code>-COS2</code>, <code>-COS2KRNL</code>, DLL, <code>-COS2LX</code>), une chaîne affectée à un <code>String[n]</code> gardait tous ses caractères, alors que Turbo Pascal et Free Pascal la ramènent à n caractères. Cas minimal :

<pre>Type TRec = Record Desc : String[5]; End;
Var S : String[5]; R : TRec;
Begin
  S := 'ABCDEFGH'; R.Desc := 'abcdefgh';
  WriteLn('S=', S, ' Length=', Length(S));
  WriteLn('R.Desc=', R.Desc, ' Length=', Length(R.Desc));
End.</pre>

Free Pascal affiche <code>S=ABCDE Length=5</code> ; OS2-Zero affichait <code>S=ABCDEFGH Length=8</code> (et de même pour <code>R.Desc</code>).

Cause, dans <code>TOOLS/OS2PC.PAS</code> : la longueur <code>[n]</code> était sautée (<code>SkipBalancedAt</code>) et le type devenait <code>STRING</code> lui-même, dans <code>ParseTypeExprAt</code> (variables locales, champs, éléments de tableau, résultats de fonction, constantes typées), dans <code>ParseDataDecls</code> (variables globales <code>S : String[n]</code>) et pour un type global <code>TNom = String[n]</code>. Le compilateur ne connaissait donc plus n, et <code>GenStoreToAddr</code> copiait la source par <code>STRASSIGN</code> / <code>PSTRASSIGN</code> jusqu'à 254 caractères. Comme chaque chaîne courte occupe 256 octets dans le code produit par OS2PC (voir plus haut), les caractères en trop restaient dans la place de la variable : la mémoire voisine n'était pas écrasée (le programme d'essai le vérifie : le LongInt qui suit le champ garde sa valeur), mais la longueur et le contenu de la chaîne n'étaient pas ceux de Turbo Pascal et de Free Pascal. La cible DOS 16 bits (<code>-CD</code>) tronquait déjà (<code>D16StrAssignTo</code>, longueur maximale passée à <code>STRASSIGN</code>) et ne change pas.

Ce qui change :
<ul>
<li>Un <code>String[n]</code> (n de 1 à 254) est un type anonyme <code>TYK_STRING</code> dont le type de base est <code>STRING</code> et dont le nouveau champ <code>StrMax</code> vaut n (<code>StrNTypeIdx</code>, <code>StrBracketTypeAt</code>) ; un type nommé <code>TNom = String[n]</code> et ses alias gardent n (<code>StrMaxLenOf</code> suit la chaîne des alias). <code>TypeResolve</code> rend toujours <code>STRING</code> : le code produit pour lire ces chaînes ne change pas, et leur place reste de 256 octets (<code>SizeOf</code>, enregistrements écrits par <code>BlockWrite</code>).</li>
<li>Après la copie, <code>GenStrTruncN</code> ajoute 4 instructions (si la longueur dépasse n, elle devient n et un #0 suit le dernier caractère) : affectation à une variable globale ou locale, à un champ (y compris par <code>With</code> et <code>P^.Champ</code>), à un élément de tableau, au résultat d'une fonction de type <code>TNom</code>, copie d'un paramètre par valeur de type <code>TNom</code>, <code>Str(X, S)</code>, <code>Insert(..., S, ...)</code>, <code>ReadLn(S)</code> et <code>ReadLn(F, S)</code>. <code>Read(F, S)</code> sur un fichier texte s'arrête après n caractères (la suite de la ligne reste à lire, comme en Turbo Pascal). Une constante typée <code>String[n]</code> (ou un tableau de <code>String[n]</code>) est tronquée à n caractères.</li>
<li>Ne changent pas : <code>String</code> et <code>ShortString</code> (255), les AnsiString (<code>{$H+}</code>), les types <code>DirStr</code>, <code>PathStr</code>, <code>NameStr</code>, <code>ExtStr</code>, <code>ComStr</code> de l'unité Dos (toujours 255 dans OS2PC, pour ne pas couper les longs chemins de HPFS), <code>High(S)</code> d'un <code>String[n]</code> (255). Un paramètre <code>Var S : String</code> qui reçoit un <code>String[n]</code> (accepté sans message, comme Turbo Pascal en <code>{$V-}</code>) n'est pas tronqué : la routine appelée y écrit jusqu'à 255 caractères, sans déborder puisque la place fait 256 octets (Free Pascal en <code>{$V-}</code> écrit au-delà de la variable).</li>
</ul>

Essais : un programme d'essai (variable globale, locale, champ, élément de tableau, <code>With</code>, pointeur, tableau d'enregistrements imbriqués, constante, variable plus longue, concaténation, <code>Copy</code>, fonction String, Char, <code>Str</code> d'un entier et d'un réel, résultat de fonction de type <code>TNom</code>, alias de type, <code>String[Constante]</code>, constantes typées, type local, paramètre par valeur, <code>Insert</code>, <code>Read</code> et <code>ReadLn</code> d'un fichier texte, <code>String[255]</code> et <code>ShortString</code>, paramètre <code>Var S : String</code>) donne dans OS2-Zero (QEMU) les mêmes lignes que Free Pascal 3.2.2 (<code>fpc -Mtp</code>), en PE (<code>-COS2</code>) comme en LX (<code>-COS2LX</code>), sauf <code>Str(X:10:4, S)</code> d'un réel dans un <code>String[5]</code> : OS2PC donne <code>'    3'</code> comme Turbo Pascal, alors que Free Pascal 3.2.2 écrit les 10 caractères au-delà de la variable. Un second essai en <code>{$MODE OBJFPC}{$H+}</code> (AnsiString vers <code>String[6]</code> et <code>String[4]</code>, et retour) donne aussi les lignes de Free Pascal ; l'ancien OS2PC gardait les 37 caractères.

Régression : avant la correction, tous les programmes du dépôt (chaque <code>*.PAS</code> de la racine et toutes les lignes <code>os2pc</code> de <code>KERNEL/BUILD.sh</code> : noyau, DLL, <code>APPS/</code>) ont été compilés par l'ancien OS2PC, puis par le nouveau : aucun ne cesse de compiler. 249 fichiers produits changent (dont le noyau, DOSCALLS, PMWIN, PMGPI, PMSHELL, CMD, INSTALL, WEBSRV) ; les autres sont identiques octet pour octet. Pour chacun, l'assembleur produit par les deux compilateurs (<code>-asm</code>) a été comparé : la seule différence est l'ajout des blocs de troncature (83 dans le noyau), plus les données des constantes typées tronquées. Une version de diagnostic d'OS2PC (non livrée) a relevé les littéraux et les constantes typées plus longs que leur <code>String[n]</code> : ces programmes comptaient sans le savoir sur l'absence de troncature, et leur <code>String[n]</code> est agrandi pour garder leur comportement (Free Pascal les aurait tronqués aussi) : 123 (villes), ANYMP4 (étiquettes des balises), AUTRACAD (menu contextuel), CLEORIUM (liste de mots du générateur de phrases de passe : « grenouille », « hirondelle », « sauterelle »), COBOLC et MODULA2C (lignes de 249 caractères de la bibliothèque générée), CODE (catégorie « Programming Languages »), CORELDRW (texte d'aide sur l'import et l'export, choix « Séparations C, M, J, N »), CV, EDIT (aide), FTPCLI (colonne des droits : « Lecteur réseau »), HISTORY (adresses des sources), IMPERIUM, NODE (noms des prototypes WeakMap/WeakSet), OUTLINK (étiquettes du compte), PAINT (menu Outils), PMREXX (noms de fonctions REXX jusqu'à SYSDEREGISTEROBJECTCLASS), SSHSRV (commande <code>-NoLogo -Command %</code> de Zero PowerSheller, dont le <code>%</code> était perdu sous Free Pascal), TRANSLAT (« fuisteis »), VIVEO, WEBSRV (fonctions PHP <code>DATE_DEFAULT_TIMEZONE_SET</code>/<code>GET</code>), WINTER, ZOO et ZPSHELL (alias <code>compare</code>, <code>foreach</code>, <code>history</code>, <code>measure</code>). DISPAK avait déjà agrandi la description de ses registres (<code>String[64]</code>) pour contourner ce défaut : ce n'est plus nécessaire, la taille est gardée. Limite : une chaîne trop longue qui vient d'une variable ou d'un paramètre (et non d'un littéral) ne peut pas être relevée à la compilation ; elle est maintenant tronquée comme en Free Pascal.

## Compiler une commande avec Free Pascal ou Turbo Pascal

	
Les fichiers Pascal n'ont aucune dépendances, il suffit de télécharger le fichier désiré et de le compiler avec Free Pascal avec la syntaxe de commande  :

<pre><b>fpc</b> <i>LEFICHIER.PAS</i></pre>
	
Sinon, vous pouvez également le compiler avec le Turbo Pascal à l'aide de la syntaxe de commande suivante :	

<pre><b>tpc</b> <i>LEFICHIER.PAS</i></pre>
	
Par exemple, si vous voulez compiler CMD.PAS, vous devrez tapez la commande suivante :

<pre><b>fpc</b> CMD.PAS</pre>
