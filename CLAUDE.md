# CLAUDE.md — OS2-Zero (OS2-0)

Ce fichier s'adresse à tout agent (IA ou humain) qui reprend le travail sur ce
dépôt. OS2-Zero a été construit d'une façon précise ; ces règles existent pour
qu'on ne parte pas dans une direction contraire au projet. En cas de doute,
**imiter ce que fait déjà le dépôt** et demander à l'utilisateur plutôt
qu'inventer une nouvelle façon de faire.

## 1. Ce qu'est le projet

- OS2-Zero est un **système d'exploitation compatible OS/2 (Warp 3, avec des
  apports de Warp 4) écrit entièrement en Pascal** : amorce, chargeur, noyau
  32 bits, DLL du système (DOSCALLS, PMWIN, PMGPI...), systèmes de fichiers
  (HPFS, NTFS...), bureau (Workplace Shell), applications et jeux.
- **Tout est compilé par OS2PC** (`TOOLS/OS2PC.PAS`, compilateur Pascal dérivé
  de TPCW32). Free Pascal (`fpc`) ne sert qu'à construire les outils hôtes
  (OS2PC, MAKEISO, MKPAK) et, pour quelques programmes, à des essais sous Linux.
  **Pas de C, pas d'assembleur externe** (sauf `KERNEL/*.ASM` déjà en place,
  inclus sous forme d'octets), pas de bibliothèque tierce, pas de Python dans le
  système livré.
- Le résultat est deux images ISO amorçables : `IMAGE/OS2CD.ISO` (système en
  direct) et `IMAGE/OS2INST.ISO` (installation sur disque dur).
- Le nom visible du produit est **OS2-Zero** (on trouve aussi « OS/2-0 » et
  « OS2-0 » dans les textes plus anciens). Les nouveaux noms visibles utilisent
  « OS2-Zero » (ex. « Explorateur OS2-Zero », dossier « Système OS2-Zero »). Ne
  renommer en masse que si l'utilisateur le demande.
- L'apparence est celle d'**OS/2 Warp 3** : menus déroulants à l'OS/2 (Fichier,
  ..., Aide avec mnémoniques `~`), boîtes de dialogue grises, carnets à reliure,
  icônes dessinées en GPI. Une nouvelle application doit avoir ce « look & feel ».

## 2. Travailler avec l'utilisateur

- **Répondre en français.** Le code, les commentaires, les messages des
  programmes, la documentation et les messages de commit sont en français.
- **Le wiki (`WIKI/`) se met à jour à chaque demande**, sans que l'utilisateur
  ait à le rappeler : nouveau programme, nouvelle fonction, option ou commande,
  correction de défaut, changement de nom visible, changement d'architecture.
  Une tâche n'est pas terminée tant que la page du wiki concernée (et, s'il y a
  lieu, `Liste-des-fichiers.md`, le sommaire de la page, `Home.md` et
  `_Sidebar.md`) ne décrit pas l'état réel du code. Le wiki ne doit jamais
  prendre de retard sur le dépôt. Voir sections 7 et 8.
- Ne pas créer de pull request sans demande explicite. Travailler sur la branche
  indiquée par la session ; committer et pousser à la fin de chaque tâche.
- Messages de commit : en français, sans accents, sous la forme
  `Composant : ce qui change` (ex. `WEBSRV : Outils -> Analyse de la securite`).
  Les images ISO reconstruites vont dans un **commit séparé**
  (`ISO reconstruites : ...` ou `Images ISO : ...`). Ajouter les lignes
  d'attribution demandées par l'environnement. Aucun identifiant de modèle dans
  les commits ni dans le code.
- Les données personnelles de l'utilisateur (adresse courriel, fichiers privés
  comme une image de disque MS-DOS fournie pour des essais) ne vont **jamais**
  dans le dépôt.
- Sécurité : aucun secret dans le dépôt ; les serveurs créent leurs clés au
  premier démarrage ; ne jamais afficher de clé privée dans un journal.

## 3. Disposition du dépôt

| Emplacement | Contenu |
|---|---|
| `KERNEL/` | `OS2BOOT.PAS` (El Torito), `OS2LDR.PAS` (16 -> 32 bits), `OS2KRNL.PAS` (noyau, ~23 000 lignes, en « Parties » numérotées), `HDBOOT.ASM` (MBR), `BIOSCALL.ASM`, `BUILD.sh`, `BUILD.BAT` |
| `DLL/` | Bibliothèques (`Library`) et pilotes : DOSCALLS, PMWIN, PMGPI, PMMERGE, VIOCALLS, KBDCALLS, MOUCALLS, SESMGR, TCPIP32, TLS32, MDM, HPFS.IFS, NTFS.IFS, SMB.IFS, VBOXSF.IFS, pilotes réseau et son... ; `TEST*.PAS` = programmes d'essai d'une DLL |
| racine (`*.PAS`) | Commandes (CMD, XCOPY, FORMAT...), bureau (`PMSHELL.PAS`, `LAUNCHPAD.PAS`), `INSTALL.PAS`, les 50 jeux, quelques applications (EXPLORER, CALC, WORDIUM, EXCELSIO, OUTLINK...) |
| `APPS/` | Applications plus grosses : serveurs (WEBSRV, SSHSRV, RDPSRV), MIGTOOLS, VIRTUAL, NC, ARCHITEC, Science, Productivité, Developer Kit... |
| `TOOLS/` | `OS2PC.PAS` (compilateur), `MAKEISO.PAS`, `MKPAK.PAS`, `MKLOGO.PY` (outil hôte) |
| `UNIPASCAL/` | CRM en pages PSP, emballé dans `UNIPASCL.PAK` par MKPAK |
| `IMAGE/` | ISO, `LISEZMOI.TXT` (documentation copiée sur le CD), captures `*.png`, `SYSTEM/` (copie des fichiers système), `INSTALL/CONFIG.SYS`, exemples, sons, musique |
| `README.md` | Page d'accueil du dépôt : présentation, une dizaine de captures clefs, essai, installation, construction, liens vers le wiki |
| `WIKI/` | **Documentation complète** (wiki) : une page `.md` par partie du système, `Home.md` (introduction et sommaire), `_Sidebar.md` (table des matières), `_Footer.md` |
| `.github/workflows/publish-wiki.yml` | Publie `WIKI/` dans le wiki GitHub à chaque mise à jour de `main` |

## 4. Construire

```bash
W=/chemin/de/travail bash KERNEL/BUILD.sh
```

- `W` (répertoire de travail, par défaut `BUILD/`) reçoit les outils et le
  contenu du CD (`$W/cd`). Le script compile tout, puis écrit
  `IMAGE/OS2CD.ISO`, `IMAGE/OS2INST.ISO` et `IMAGE/SYSTEM/*`.
- Chaque `*.PAS` de la racine est compilé automatiquement ; les programmes de
  `APPS/` et `DLL/` ont **chacun une ligne explicite** dans `BUILD.sh` **et**
  dans `BUILD.BAT` (les deux scripts sont tenus en parallèle).
- Avant MAKEISO, `TOOLS/MKZEXE.PAS` compresse les `.EXE` de plus de
  100 Ko (102400 octets) de `$W/cd` (sauf `SQLCMD.EXE`, option `/SAUF:`) (format **OS2Z**, décompressé par le noyau au
  chargement, partie 13f) ; jamais les DLL, le noyau, OS2LDR ni OS2BOOT.
  Pour comparer ou essayer un tel programme hors d'OS2-Zero :
  `mkzexe /D fichier` le remet dans son état d'origine.
- Compiler un seul programme : `$W/os2pc -Q FICHIER.PAS $W/cd/NOM.EXE`
  (`-COS2KRNL`, `-COS2LDR`, `-COS2BOOT` pour le noyau et l'amorce ; `-CD` pour
  un programme MS-DOS 16 bits).
- `-COS2LX` : exécutable **LX** (format d'OS/2 2.x/Warp) qui n'importe que
  `DOSCALLS.DLL`, par ordinal, avec la couche LXRT d'OS2PC (sous-ensemble de
  Win32 sur les `Dos*`) : pour un programme qui doit aussi tourner sur un OS/2
  d'origine (ex. `APPS/PYTHON3.PAS`). Un message « [asm] instruction non
  assemblee » d'OS2PC signale un défaut du compilateur, pas du programme.
- OS2PC refuse un identificateur non déclaré (« erreur 3 », avec la liste
  `NOM(ligne)`) : déclarer la constante, la variable ou l'`External` manquant ;
  pour une routine propre à Turbo Pascal ou Free Pascal, l'entourer de
  `{$IFNDEF OS2PC}` ... `{$ENDIF}`. Les lignes du source peuvent dépasser
  255 caractères (OS2PC hôte), mais pas les chaînes.
- Les noms de fichiers livrés sont en **8.3** (ex. `ARCHITEC.EXE`,
  `LAUNCHPD.EXE`) : l'ISO est en ISO 9660 niveau 1, tous les fichiers à la racine,
  sauf les exemples d'une application, rangés dans un répertoire à son nom
  (`C:\OPENVSP`, `C:\MATH`... : un seul niveau, voir `Exemples` dans
  `BUILD.sh`) ; l'application lancée sans fichier s'y place (`SmpGo`).

## 5. Conventions du code Pascal

- **Un programme = un seul fichier `.PAS`, autonome.** Pas d'unités partagées
  entre programmes : chaque programme déclare lui-même ses constantes (`WM_*`,
  `FCF_*`...) et ses `External`. Pour en écrire un nouveau, copier la charpente
  d'un programme semblable (ex. `APPS/ARCHITEC.PAS`, `LUNAR.PAS`,
  `APPS/SSHSRV.PAS`).
- **Pas d'inclusions `{$I fichier}` / `{$INCLUDE fichier}`** : l'auteur ne les
  veut pas. Tout le code et toutes les données d'un programme sont dans son
  `.PAS` (tables, images, sons en constantes ou en tableaux dans le source).
  Ne pas découper un gros fichier en morceaux inclus, ne pas créer de `.INC`.
  Il n'en reste aucune dans le dépôt : le logo de l'écran de démarrage est
  écrit directement dans `KERNEL/OS2KRNL.PAS` (tableaux `SplPal` et
  `SplLogo`) par `TOOLS/MKLOGO.PY`. (`{$I-}` / `{$I+}`, le contrôle des E/S, n'est pas
  concerné.)
- En-tête de fichier, comme partout :
  ```pascal
  { @author: Sylvain Maltais (support@gladir.com)
    @created: 2026
    @website(https://www.gladir.com/os2-0)
    @abstract(Target: OS2PC -COS2)
    @description: NOM - ce que fait le programme.
  }
  ```
  suivi d'un long commentaire qui explique le fonctionnement, puis
  `Program Nom;` et `{$R-,S-,I-}`.
- **Fichiers source en ASCII**, commentaires sans accents. Dans les chaînes
  affichées, les accents s'écrivent en page de code 850 : `#130` é, `#138` è,
  `#136` ê, `#133` à, `#135` ç, `#147` ô, `#139` ï (ex. `'Syst'#138'me'`).
  La police de PM n'a pas toutes les majuscules accentuées (le « À » manque) :
  les éviter.
- Une chaîne Pascal fait au plus **255 caractères** : découper les longs textes.
- Appels aux DLL : `Function X(A, B : LongInt) : LongInt; External 'PMWIN';`
  (ou `... External 'DOSCALLS' Name 'KrnSesCtl';`). Les paramètres doivent être
  des valeurs 32 bits (passer les adresses en `LongInt(@Var)`). Les importations
  se font **par nom** (une importation PE par ordinal échoue : SYS0191).
- Virgule flottante : le runtime d'OS2PC charge le mot de contrôle x87 `1332h`
  (exceptions de débordement, division par zéro et opération invalide **non
  masquées**) ; une conversion ou un calcul qui peut déborder doit être protégé
  (voir `FpuQuiet` / `FpuRestore` dans le noyau, et les gardes du style
  `(R < 1.0E308) And (R > -1.0E308)`).
- Quelques serveurs et outils se compilent **aussi avec Free Pascal** pour des
  essais sous Linux (`{$IFDEF OS2PC}` sépare les deux cibles : WEBSRV, SSHSRV,
  RDPSRV, MIGTOOLS, ENA, XENNET...). Garder cette double cible quand elle existe.
- Sources en `{$MODE OBJFPC}` (portages de Free Pascal, ex. `APPS/AGENTIA.PAS`) :
  OS2PC y suit Free Pascal (commentaires `{ }` imbriqués, nom de la fonction lu
  comme son résultat, `{$H+}` : `String` = AnsiString). Les temporaires
  d'AnsiString du runtime sont communs à tout le programme : dans un programme
  PM à deux fils, un seul fil (celui du calcul) utilise les AnsiString, l'autre
  se limite aux chaînes courtes (`{$H-}` ou `String[n]`).
- Les portages venant d'autres dépôts de l'auteur (Pasdows95, OFFICE-0,
  DEV-COOLS, 7iles, VIE, NORTONCOMMANDER-0, MSDOS-0...) restent en un seul
  fichier, adaptés à Presentation Manager, et citent leur origine dans l'en-tête.

## 6. Presentation Manager : règles pratiques

- Les programmes PM ne sont **pas préemptés** (ordonnancement coopératif dans la
  session PM) et le code des DLL ne l'est jamais : une longue boucle bloque le
  bureau. Découper le travail (minuterie `WM_TIMER`, fil séparé avec
  `DosCreateThread`, ou `DosSleep`).
- Texte : police 8 × 16 ; prévoir la largeur à 8 points par caractère. L'écran
  de base est 640 × 480 en 16 couleurs (VGA) : une fenêtre principale doit tenir
  dans 640 × 480 et rester lisible en 16 couleurs.
- Menus : gabarit construit en mémoire puis `WinCreateMenu` (procédures
  `MSubBegin` / `MAdd` / `MSubEnd` dans les programmes existants) ; coche par
  `MM_SETITEMATTR`.
- Un dessin lourd se fait dans une image en mémoire recopiée par `GpiDrawBits`
  (comme les jeux et `ARCHITEC.PAS`) plutôt que par des centaines d'appels GPI.
- Une fenêtre modale ouverte par-dessus une fenêtre qui se rafraîchit à la
  minuterie : suspendre les minuteries tant qu'elle est ouverte, sinon PM
  redessine sans arrêt.

## 7. Ajouter un programme (liste de contrôle)

1. Le source (un seul `.PAS`) au bon endroit (racine ou `APPS/`).
2. `KERNEL/BUILD.sh` **et** `KERNEL/BUILD.BAT` : la ligne de compilation (avec
   un commentaire qui explique le programme) — sauf pour la racine, compilée
   automatiquement.
3. `INSTALL.PAS`, fonction `Wanted` : le bon composant (Base, Jeux,
   Multimédia, Réseau...).
4. `PMSHELL.PAS` : l'objet dans le bon dossier (`VK_SYS`, `VK_GAMES`,
   `VK_PRODUCT`, `VK_NETTOOLS`, `VK_DEVKIT`, `VK_MM`, `VK_LEISURE`,
   `VK_SCIENCE`, `VK_TECHNO`, `VK_AITOOLS`, `VK_URGENCE`...), affiché seulement si
   `FileExists('C:\NOM.EXE')`, avec une
   icône dessinée (constante `IC_*` + son dessin dans la procédure des icônes).
   Dossiers du bureau : Système OS2-Zero, Productivité, Jeux, Multimédia,
   Loisirs, Urgence, Science, Technologie, Developer Kit, Outils réseau, Outils IA.
5. `WIKI/` : une ligne dans le tableau de `Liste-des-fichiers.md`, une section
   avec des captures dans la page du dossier du bureau (`Programmes-Jeux.md`,
   `Programmes-Productivité.md`...) ou de la partie du système concernée
   (`Amorce-et-noyau.md`, `Systèmes-de-fichiers.md`, `Commandes.md`...), et le
   sommaire en tête de cette page ; `IMAGE/LISEZMOI.TXT` : un paragraphe (ASCII,
   sans accents). `README.md` ne reçoit plus de section par programme.
6. Essai dans QEMU, captures (rangées dans `IMAGE/`, montrées dans la page du
   wiki), commit et push ; BUILD complet ; commit des ISO.
7. Si le changement touche l'architecture (noyau, DLL, fichiers, chargeurs...),
   mettre à jour les schémas de `APPS/ARCHITEC.PAS` (voir section 10).

## 8. Documentation : toujours ajouter, ne jamais remplacer

- Toute demande, même une simple correction ou une option ajoutée à un
  programme existant, se reflète dans le wiki : on complète la section du
  programme dans sa page (un paragraphe « Corrigé » ou « Nouveau », une capture
  au besoin) et on corrige ce qui y est devenu faux. Avant de committer, se
  demander : « quelle page du wiki parle de ce que je viens de changer ? ».

- La documentation complète est le **wiki** (`WIKI/`), publié par
  `.github/workflows/publish-wiki.yml` dans l'onglet Wiki de GitHub quand
  `main` change. On ne modifie pas les pages directement dans le wiki de
  GitHub : elles seraient écrasées à la publication suivante.
  `README.md` reste court (GitHub n'en affiche qu'une partie quand il est trop
  gros) : présentation, une dizaine de captures clefs, essai, installation,
  construction et liens vers le wiki.
- `WIKI/*.md`, `IMAGE/LISEZMOI.TXT`, `KERNEL/BUILD.sh`, `KERNEL/BUILD.BAT` se
  mettent à jour **en ajoutant** (nouvelle ligne, nouveau paragraphe, nouvelle
  section). On ne supprime pas et on ne réécrit pas les sections existantes ;
  on corrige seulement ce qui est devenu faux (ex. un nom qui a changé).
- Pages du wiki : HTML dans le Markdown (`<ul>`, `<table>`, `<img ...>`),
  accents en UTF-8, titres de section en Markdown (`## Titre`, précédé et suivi
  d'une ligne vide). Le wiki est un dépôt à part : les images s'écrivent avec
  leur adresse absolue
  (`<img width="640" height="480" alt="..." src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NOM.png" />`),
  les liens vers une autre page sans `.md` (`[Commandes](Commandes)`,
  `[Jeux](Programmes-Jeux#ancre)`), les liens vers un fichier du dépôt en
  `https://github.com/gladir/OS2-0/blob/main/...`. Le nom du fichier donne le
  titre de la page (tirets = espaces). Une nouvelle page s'ajoute aussi à
  `_Sidebar.md` et au sommaire de `Home.md`. README : HTML dans le Markdown,
  images en `src="IMAGE/NOM.png"`. `LISEZMOI.TXT` : ASCII sans accents, titres soulignés de `-`.
- Les captures sont de **vraies captures d'OS2-Zero dans QEMU** (moniteur QEMU,
  `screendump`, 640 × 480 de préférence), rangées dans `IMAGE/` en majuscules.
  Quand un nom visible change, les captures qui le montrent sont refaites.

## 9. Essais

- Il n'y a pas de suite de tests dans le dépôt : on vérifie dans **QEMU**
  (`qemu-system-i386 -m 128 -cdrom IMAGE/OS2CD.ISO -boot d`, ou un disque dur
  installé).
- La **console série (COM1)** permet d'automatiser : `-serial` vers un fichier
  ou une socket ; une invite CMD.EXE s'ouvre à la première touche reçue ; plusieurs
  programmes ont un mode `/TEST` (sortie sur COM1) ; `STARTUP.CMD` lance un
  programme au démarrage du CD.
- Disque dur de test sans passer par l'installation : compiler MIGTOOLS pour
  Linux (`fpc -Mtp -O1 -omigtools APPS/MIGTOOLS.PAS`) puis
  `MIG_ROOT=<dossier du CD>/ migtools /DEST:FILE /CONTENT:SYSTEM /SIZE:300M
  /FORMAT:RAW /FILE:disque.img`.
- Le moniteur QEMU (`sendkey`, `mouse_move`, `mouse_button`, `screendump`) pilote
  l'interface pour les essais et les captures.
- Ne pas lancer deux constructions complètes en même temps ; ne pas modifier un
  script d'essai pendant qu'il tourne.

## 10. L'architecture en bref (détails : application Architecture)

`APPS/ARCHITEC.PAS` (dossier Système OS2-Zero) contient **28 schémas** de
l'architecture, relevés dans le code ; c'est la référence d'ensemble. Les
serveurs Web, SSH et Bureau à distance ont leurs propres schémas de protocole
(menu Aide -> Architecture de WEBSRV, SSHSRV, RDPSRV). Points à connaître :

- Programmes et DLL s'exécutent en **anneau 0** ; pas d'interruption pour les
  appels système : le chargeur écrit dans l'IAT l'adresse des exports. Le noyau
  exporte ses fonctions (noms Win32 + `Krn*` + `FSH_*`) sous le nom
  `DOSCALLS.DLL` ; les `Dos*` sont dans `DLL/DOSCALLS.PAS`.
- Exécutables : PE produits par OS2PC, liés à `00400000h` (fenêtre de 4 Mo par
  processus, PDE 1) ; DLL entre `00800000h` et `00FFFFFFh` (base préférée par
  `{$IMAGEBASE}`, sinon relogées) ; le noyau charge aussi les LX (OS/2 2.x), les
  NE 16 bits (OS/2 1.x, API16.DLL) et les programmes DOS (machine virtuelle V86).
- 100 Hz, tranches de 30 ms, 64 processus, 128 tâches, 16 sessions.
- Fichiers : routeur IFS du noyau + FSD chargés par `IFS=` (HPFS, NTFS,
  FAT32, SMB, VBOXSF ; 8 FSD au plus). **FAT32.IFS** (`DLL/FAT32.PAS`) lit et
  écrit les partitions FAT12/16/32 du disque dur (noms longs VFAT), les
  formate et sait démarrer OS2-Zero d'une partition FAT32 ; la disquette A:
  (FAT12/16) reste lue par le noyau seul, sans écriture.
- Programmes compressés (OS2Z) : `LoadProgram` les décompresse
  (`ExeUnpack`) ; un programme qui lit l'en-tête d'un EXE au-delà des
  4096 premiers octets doit passer par `KrnTaskCtl 130` (voir
  `IsPmProgram` dans PMSHELL, EXPLORER et NC, `LoadFile` de DISNT).
- Réseau : TCPIP32.DLL, pilotes **scrutés** (sans IRQ) par une seule entrée
  `NETREQUEST`.
- Quand un de ces faits change dans le code, corriger le schéma concerné dans
  `ARCHITEC.PAS` (chaque schéma est une procédure `VueN` faite de commandes
  `ArCmd`, décrites en tête du fichier).

## 11. À ne pas faire

- Réécrire une partie du système dans un autre langage, ajouter une dépendance
  externe, ou découper un programme en plusieurs unités ou en fichiers inclus
  par `{$I}`.
- Supprimer ou réécrire des sections de la documentation ou des scripts de
  construction.
- Changer l'apparence vers autre chose qu'OS/2 (pas de style Windows moderne,
  pas de thème sombre « inventé »).
- Recréer à l'identique un jeu ou un logiciel commercial (nom, graphismes,
  niveaux) : les jeux d'OS2-Zero sont des réalisations propres ou des portages
  des dépôts de l'auteur.
- Livrer une capture truquée, ou dire qu'un essai a réussi sans l'avoir fait.
- Committer des fichiers privés de l'utilisateur ou des secrets.
