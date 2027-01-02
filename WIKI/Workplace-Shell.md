Le **Workplace Shell** est le bureau d'OS/2 : des dossiers d'objets, des icônes, des menus contextuels et des carnets de paramètres. Dans OS2-Zero, c'est le programme `PMSHELL.EXE` (`PMSHELL.PAS`), lancé par `PROTSHELL=C:\PMSHELL.EXE` dans `CONFIG.SYS`, avec le **LaunchPad** (`LAUNCHPD.EXE`). Les dossiers du bureau sont : Système OS2-Zero, Productivité, Jeux, Multimédia, Loisirs, Urgence, Science, Technologie, Developer Kit, Outils réseau et Outils IA ; leur contenu est décrit dans [Programmes](Programmes).

**Sur cette page :**

- [Bureau PMSHELL.EXE (Workplace Shell)](#bureau-pmshellexe-workplace-shell)
- [Modes VESA et carnet « Système - Paramètres »](#modes-vesa-et-carnet--système---paramètres-)
- [Carnet « Souris - Paramètres »](#carnet--souris---paramètres-)
- [Carnet « Pays - Paramètres »](#carnet--pays---paramètres-)
- [Bureau : menu Nouveau et fenêtres redimensionnables](#bureau--menu-nouveau-et-fenêtres-redimensionnables)
- [Bureau et dossiers : Couper, Copier, Coller, Sélectionner tout, Renommer](#bureau-et-dossiers--couper-copier-coller-sélectionner-tout-renommer)
- [LaunchPad (LAUNCHPAD.PAS)](#launchpad-launchpadpas)
- [Bureau en quatorze langues (nouveau)](#bureau-en-quatorze-langues-nouveau)
- [Bureau en roumain (nouveau)](#bureau-en-roumain-nouveau)
- [Bureau en quarante-sept langues (nouveau)](#bureau-en-quarante-sept-langues-nouveau)
- [Bureau en irlandais et en maltais (nouveau, demande 162)](#bureau-en-irlandais-et-en-maltais-nouveau-demande-162)
- [Accents des noms français du bureau (corrigé)](#accents-des-noms-français-du-bureau-corrigé)
- [Nouveau : arrière-plan du bureau](#nouveau--arrière-plan-du-bureau)
- [Nouveau : Aide du bureau (livre illustré)](#nouveau--aide-du-bureau-livre-illustré)
- [Nouveau : objet Clavier (disposition et minutage)](#nouveau--objet-clavier-disposition-et-minutage)
  - [Nouveau : essai du clavier (touches en vert)](#nouveau--essai-du-clavier-touches-en-vert)
- [Dossiers plus rapides (corrigé)](#dossiers-plus-rapides-corrigé)
- [Nouveau : objet Température et voltage](#nouveau--objet-température-et-voltage)
- [Nouveau (demande 165) : objets Date et heure et Configuration des unités](#nouveau-demande-165--objets-date-et-heure-et-configuration-des-unités)
- [PMSHELL /? : aide en texte (corrigé, demande 211)](#pmshell---aide-en-texte-corrigé-demande-211)
- [Dossiers : programmes Linux (ELF) (nouveau, demande 230)](#dossiers--programmes-linux-elf-nouveau-demande-230)
- [Dossiers : programmes macOS (Mach-O) (nouveau, demande 240)](#dossiers--programmes-macos-mach-o-nouveau-demande-240)
- [Configuration du système : objet Imprimante (nouveau, demande 336)](#configuration-du-système--objet-imprimante-nouveau-demande-336)
- [Configuration du système : objet Apparence / thème (nouveau, demande 397)](#configuration-du-système--objet-apparence--thème-nouveau-demande-397)

## Bureau PMSHELL.EXE (Workplace Shell)


Le fichier <b>PMSHELL.PAS</b> est le programme OS/2 <b>PMSHELL.EXE</b>, l'interpréteur de Presentation Manager : le CONFIG.SYS du CD-ROM contient <code>PROTSHELL=C:\PMSHELL.EXE</code> (et <code>SET RUNWORKPLACE=C:\PMSHELL.EXE</code>), le noyau le lance donc au démarrage à la place de CMD.EXE (et le relance s'il se termine), et OS/2-0 démarre sur son bureau, en 640 x 480 (mémoire linéaire VESA, sinon VGA 16 couleurs), prêt à être utilisé à la souris et au clavier. <code>COMSPEC</code> reste <code>C:\CMD.EXE</code> (le noyau ne le remplace plus quand CONFIG.SYS le fixe).

<img width="640" height="480" alt="OS/2-0 : le bureau PMSHELL.EXE (dossiers Lecteurs et C:\, menu contextuel)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PMSHELL.png" />

<table>
	<tr><th>Élément</th><th>Rôle</th></tr>
	<tr><td>Bureau</td><td>Fenêtre de tout l'écran, toujours sous les autres ; objets Système OS2-Zero, Lecteurs, Invite de commandes OS/2, Liste des fenêtres, Modèles, Broyeur, Arrêt et Fenêtre OS/2, Navigateur Web, les dossiers Developer Kit, Productivité, Jeux, Multimédia, Loisirs et Science, puis le contenu du répertoire du bureau (<code>C:\DESKTOP</code>, ou <code>D:\DESKTOP</code> si C: est en lecture seule) et les raccourcis du bureau. Les icônes se déplacent à la souris ; leur position est gardée dans OS2.INI (application PMSHELL).</td></tr>
	<tr><td>Dossiers</td><td>Système OS2-Zero (invite de commandes, lecteurs, liste des fenêtres, configuration du système, informations sur le système, gestionnaire des tâches, aide, arrêt, fenêtres OS/2 et DOS), Productivité, Jeux, Multimédia, Loisirs et Science (directement sur le bureau), Lecteurs (une icône par unité : C: CD-ROM, D: disque virtuel HPFS...) et les répertoires : sous-répertoires, programmes (.EXE, .COM), fichiers de commandes (.CMD, .BAT) et fichiers de données, triés, avec barre de défilement. Un dossier déjà ouvert est activé au lieu d'être rouvert. Une archive compressée (.ZIP, .ARJ, .LZH, .ARC, .ZOO, .GZ, .TAR, .TGZ, .BZ2, .XZ...) a l'icône d'une boîte sanglée et s'ouvre dans l'<a href="Programmes-Système#archive-compressé-appsarchivepas">Archive compressé</a>.</td></tr>
	<tr><td>Glisser-déposer</td><td>Avec le bouton 2 (ou le bouton 1 dans un dossier), entre le bureau et les dossiers : un objet déposé sur un dossier ou dans la fenêtre d'un dossier y est déplacé (copié avec Ctrl, ou d'une unité à une autre) ; sur le <b>Broyeur</b>, il est supprimé après confirmation ; sur le <b>LaunchPad</b>, il y est ajouté. Comme dans le Workplace Shell, un objet programme d'un dossier du système (Jeux, Productivité, Loisirs, Système OS2-Zero…) ou un programme posé sur le bureau n'est pas un fichier du dossier : le déposer ailleurs crée un raccourci, son exécutable reste en place, et il ne peut pas être supprimé. Un glisser ne commence qu'au-delà de 10 pixels (un double clic un peu tremblé, ou la souris absolue de VirtualBox, ne déplace rien).</td></tr>
	<tr><td>Raccourcis (shadows)</td><td>Menu contextuel « Créer un raccourci » (sur le bureau), ou dépôt avec Ctrl+Maj : le raccourci (étiquette en couleur) ouvre l'objet d'origine ; le supprimer ne supprime que le raccourci. Ils sont gardés dans OS2.INI (application PMSHELL_RACCOURCIS).</td></tr>
	<tr><td>Modèles</td><td>Dossier Modèles : Dossier, Fichier de données, Fichier de commandes ; ouvrir un modèle (ou le déposer sur un dossier) crée un nouvel objet (DOSSIER, NOUVEAU.TXT, NOUVEAU.CMD, numérotés au besoin).</td></tr>
	<tr><td>Souris</td><td>Clic : sélection ; Ctrl+clic : ajouter un objet au choix ou l'en retirer ; double clic : ouvrir ; bouton 2 : menu contextuel de l'objet (Ouvrir, Ouvrir dans l'Explorateur, Modifier, Couper, Copier, Coller, Créer un raccourci ou Créer un autre, Supprimer, Renommer, Propriétés) ou du fond (Nouveau, Coller, Coller le raccourci, Sélectionner tout, Actualiser, Réorganiser, Trier, Liste des fenêtres, Informations système, Aide, Arrêt ; dans un dossier : Inverser la sélection, Dossier parent, Ouvrir dans l'Explorateur, Invite de commandes ici, Propriétés, Fermer). Clavier : Ctrl+A, Ctrl+X, Ctrl+C, Ctrl+V, Suppr, F2.</td></tr>
	<tr><td>Clavier</td><td>Flèches, Début, Fin, lettre : sélection ; Entrée : ouvrir ; Maj+F10 : menu contextuel ; Ctrl+Échap : liste des fenêtres ; F5 : actualiser ; Retour arrière : dossier parent ; Suppr : supprimer le fichier (après confirmation) ; F1 : aide ; Alt+F4 : fermer la fenêtre (sur le bureau : arrêt) ; Échap : fermer la visionneuse ou la liste des fenêtres.</td></tr>
	<tr><td>Programmes</td><td>Un programme, un fichier de commandes (COMSPEC /C) ou l'invite de commandes (COMSPEC) est lancé dans une nouvelle session plein écran (ou, pour les objets Fenêtre OS/2 et Fenêtre DOS, dans une fenêtre du bureau par PMVIOP.DLL), dans le répertoire de son dossier, et le bureau continue de s'exécuter : Ctrl+Échap y revient, la liste des fenêtres montre les sessions en cours et permet d'y retourner. Un programme de PM quitte sa session pour celle de Presentation Manager : ses fenêtres apparaissent sur le bureau, à côté des autres. Quand un programme en mode texte autre que l'invite de commandes se termine, le noyau attend une touche avant de revenir au bureau (pour lire ce qu'il a affiché).</td></tr>
	<tr><td>Visionneuse</td><td>Un fichier de données s'ouvre dans une fenêtre qui en montre les lignes (2000 au plus).</td></tr>
	<tr><td>Arrêt</td><td>Après confirmation, les fenêtres sont fermées, les fichiers écrits (DosShutdown) puis l'ordinateur est <b>mis hors tension</b> par l'ACPI (état S5) : la fenêtre de VirtualBox, de VMware ou de QEMU se ferme comme un PC qui s'éteint. Le noyau (<code>KrnDiskCtl</code> 16) trouve la table RSDP (zone EBDA ou E0000h-FFFFFh), la RSDT ou la XSDT, la FADT (registres PM1a_CNT et PM1b_CNT, SMI_CMD et ACPI_ENABLE) et l'objet <code>\_S5_</code> de la DSDT (SLP_TYPa, SLP_TYPb), passe en mode ACPI au besoin et écrit SLP_TYP et SLP_EN dans PM1a_CNT. Sur un ordinateur sans ACPI, l'écran indique que l'ordinateur peut être éteint ; <b>Ctrl+Alt+Suppr</b> redémarre l'ordinateur (le bureau le rend au noyau après l'arrêt).</td></tr>
	<tr><td>STARTUP.CMD</td><td>C:\STARTUP.CMD ou D:\STARTUP.CMD est exécuté au démarrage, avant l'affichage du bureau.</td></tr>
</table>

Pour cela, PMWIN.DLL a trois points d'entrée internes : WINSUSPENDSCREEN (1004) prête l'écran au programme lancé, WINRESUMESCREEN (1005) le rend à PM (tout est redessiné, les événements de la souris reçus entre-temps sont oubliés) et WINQUERYSCREENTAKEN (1006) dit si un programme de PM l'a pris. Les icônes sont dessinées par PMGPI.DLL sur l'espace de présentation des fenêtres ; les dossiers, menus, boîtes de message et listes sont ceux de PMWIN. Il n'y a pas de limite au nombre de fenêtres ni au nombre d'objets d'un dossier : les tables de PMSHELL grandissent à la demande (GetMem), et PMWIN.DLL gère jusqu'à 1024 fenêtres, 64 files de messages, 128 espaces de présentation et 128 minuteries. Avec <code>SET PMMODE=TEXTE</code>, le bureau s'affiche en mode texte. Pour démarrer sur la ligne de commande comme avant, mettre <code>PROTSHELL=C:\CMD.EXE</code> dans CONFIG.SYS.

<b>Nouveau : carnet Paramètres d'un objet programme.</b> Menu contextuel -&gt; <b>Propriétés</b> d'un programme, de Fenêtre DOS, DOS plein écran ou DOS à partir de A: ouvre, comme OS/2 Warp 3, un carnet à trois onglets (Programme : chemin, paramètres, répertoire de travail ; Session : genre de session, fermeture de la fenêtre à la fin, bouton <b>Paramètres DOS...</b> ; Général : titre). Les 52 paramètres DOS de Warp 3 (DOS_RMSIZE, EMS_MEMORY_LIMIT, XMS_MEMORY_LIMIT, DPMI_MEMORY_LIMIT, DOS_STARTUP_DRIVE...) sont décrits dans <a href="Compatibilité-et-virtualisation#paramètres-dos-dun-objet-programme-comme-os2-warp-3">Compatibilité et virtualisation</a>, avec l'objet <b>DOS à partir de A:</b> du dossier Système OS2-Zero. <b>Nouveau (demande 221)</b> : un 53<sup>e</sup> paramètre, <b>DOS_LFN</b> (noms longs de Windows 95, INT 21h fonction 71h, défaut ON), propre à OS2-Zero, est décrit dans <a href="Compatibilité-et-virtualisation#noms-longs-dans-les-sessions-dos--dos_lfn-int-21h-fonction-71h">Compatibilité et virtualisation</a>.

Quand un programme s'arrête sur une exception (TRAP) ou, s'il est de Presentation Manager, sur une erreur d'exécution Pascal (Runtime error 200 à 217), le noyau garde le détail (KrnTaskCtl 21) et le bureau l'affiche dans une boîte <b>SYS3175</b>, comme OS/2 : programme, numéro et nom de l'exception, adresse (EIP, CR2). Sans elle, un programme de PM disparaissait sans message : l'écran texte du noyau est caché par PM, et la sortie standard d'un programme de PM n'est vue de personne.

<b>Nouveau : Informations système.</b> L'objet <b>Informations système</b> du dossier Système OS2-Zero (et l'article Informations système du menu du bureau) lance maintenant <code>C:\SYSINFO.EXE</code>, une fenêtre à huit catégories (système, processeur, mémoire, disques, affichage, périphériques, pilotes, réseau) décrite dans [Programmes Système](Programmes-Système#informations-système-sysinfopas). Si SYSINFO.EXE est absent, l'ancienne boîte d'une ligne s'affiche encore.

## Modes VESA et carnet « Système - Paramètres »


L'écran de Presentation Manager n'est plus limité au VGA 640 x 480 x 16 couleurs : OS/2-0 utilise le <b>BIOS VESA</b> (VBE) de la carte vidéo.

<table>
	<tr><th>Couche</th><th>Rôle</th></tr>
	<tr><td>Noyau (OS2KRNL)</td><td>Appel d'une interruption du BIOS en mode réel depuis le mode protégé : le petit programme <b>KERNEL/BIOSCALL.ASM</b> (assemblé une fois, recopié en 0000:7000) sauve CR0/CR3/CR4, la GDT et l'IDT, repasse en mode réel (pagination coupée, IVT du BIOS, PIC en 08h/70h avec les IRQ masquées), exécute INT 10h puis revient. Au démarrage, le noyau relève les modes du VBE (4F00h, 4F01h) : modes graphiques à mémoire linéaire de 640 x 480 au moins, 8 bits (palette) ou 15, 16, 24, 32 bits (couleurs directes) ; QEMU en propose 67 (VBE 3.0, 16 Mo). API <b>KrnVideo</b> : liste des modes, passage à un mode VESA (4F02h avec mémoire linéaire) ou à un mode du BIOS (retour au texte).</td></tr>
	<tr><td>VIOCALLS.DLL</td><td>VioSetMode accepte toute résolution VESA (hres, vres, bits par pel) ; VioGetMode donne l'adresse de la mémoire linéaire (buf_addr) et les octets par ligne (partial_length) ; le retour au mode texte, une fenêtre surgissante et la bascule des sessions quittent proprement le mode VESA.</td></tr>
	<tr><td>PMWIN.DLL, PMGPI.DLL</td><td>Dessin dans la mémoire linéaire en 8, 15, 16, 24 ou 32 bits par pel (remplissages par REP STOS, défilement par REP MOVS, pointeur, curseur, texte) ; les bitmaps gardent leurs couleurs RVB ; PMGPI dessine sur l'écran VESA (cible TG_LFB). La résolution se choisit par <code>SET PMRESOLUTION=1024x768x32</code> dans CONFIG.SYS, par OS2.INI (PM_Display, RESOLUTION) ou à chaud par WINSETSCREENMODE (ordinal interne 1007) : les fenêtres sont ramenées dans l'écran et tout est redessiné ; le LaunchPad se replace.</td></tr>
	<tr><td>PMSHELL.EXE</td><td>Carnet <b>Système - Paramètres</b> (Système OS2-Zero → Configuration du système → Système, Souris, Couleurs du bureau, Langue ou Pays ; ou le menu du bureau « Paramètres du système... ») : reliure à spirale et onglets comme sous Warp 3.</td></tr>
</table>

<table>
	<tr><th>Onglet</th><th>Réglages</th></tr>
	<tr><td>Écran</td><td>Écran choisi (VESA, version du VBE, mémoire) ; liste des résolutions « largeur x hauteur x nombre de couleurs » (VGA 640 x 480 x 16 et tous les modes VESA de la carte, jusqu'à 16 777 216 couleurs) ; fréquence de balayage ; Appliquer (changement immédiat, puis « La conserver ? »), Annuler, Par défaut (640 x 480 en mémoire linéaire), Capacités.</td></tr>
	<tr><td>Confirmations</td><td>Demander une confirmation avant de supprimer un dossier, un fichier ou un raccourci, avant l'arrêt du système.</td></tr>
	<tr><td>Titre</td><td>Objet de même nom : ajouter un numéro ou avertir sans créer l'objet.</td></tr>
	<tr><td>Fenêtre</td><td>Objet déjà ouvert : afficher la fenêtre existante ou en ouvrir une nouvelle.</td></tr>
	<tr><td>Entrée</td><td>Délai du double clic, boutons de la souris inversés (gaucher : SV_SWAPBUTTON, géré par PMWIN).</td></tr>
	<tr><td>Logo</td><td>Logo au démarrage du bureau : aucun, 3 ou 5 secondes, jusqu'à un clic.</td></tr>
	<tr><td>Général</td><td>Couleur du fond du bureau (16 couleurs).</td></tr>
	<tr><td>Langue</td><td>Langue des programmes (<code>SET LANGUAGE=</code> de CONFIG.SYS et environnement du système) : français, anglais, allemand, espagnol, italien, albanais, portugais, suédois, danois, japonais (romaji), chinois (CN, nouveau), coréen (KR, nouveau), russe (RU, nouveau), arabe (AR, nouveau), roumain (RO, nouveau), et trente-deux langues de plus, du bengali au vietnamien (nouveau, voir <a href="#bureau-en-quarante-sept-langues-nouveau">Bureau en quarante-sept langues</a>), puis l'irlandais (GA) et le maltais (MT) (nouveau, voir <a href="#bureau-en-irlandais-et-en-maltais-nouveau-demande-162">Bureau en irlandais et en maltais</a>). Le bureau et le LaunchPad changent aussitôt de langue (voir <a href="#bureau-en-quatorze-langues-nouveau">Bureau en quatorze langues</a>). Aussi par l'objet Langue de Configuration du système. Pour le japonais, le chinois et le coréen, la ligne <code>CODEPAGE=</code> de CONFIG.SYS devient <code>850,932</code>, <code>850,1381</code> ou <code>850,949</code> (page à double octet préparée, voir <a href="Presentation-Manager#caractères-à-double-octet-japonais-chinois-coréen-nouveau">Caractères à double octet</a>) ; pour le russe, l'arabe et le roumain, <code>850,866</code>, <code>850,864</code> ou <code>850,852</code> ; elle revient à <code>850,437</code> pour une langue latine ; pour les trente-deux nouvelles langues, <code>850,&lt;page de la langue&gt;</code> (<code>850,852</code>, <code>850,874</code>, <code>850,57002</code>...), ou <code>850,437</code> si la langue s'écrit en page 850 (catalan, finnois, indonésien, malais, néerlandais, norvégien, irlandais) ; <code>850,853</code> pour le maltais.</td></tr>
	<tr><td>Arrière-plan</td><td>Nouveau : image BMP du fond du bureau (Normal, Mosaïque, Étirée, Ajustée), avec miniature ; aussi par le menu du bureau « Arrière-plan du bureau... ». Voir <a href="#nouveau--arrière-plan-du-bureau">Nouveau : arrière-plan du bureau</a>.</td></tr>
</table>

Les réglages sont gardés dans OS2.INI (application PMSHELL). Le programme <b>DLL/TESTVIO.PAS</b> vérifie les modes VESA (800 x 600 x 256 et 1024 x 768 x 32 bits : pels de la mémoire linéaire, retour au texte) ; TESTGPI et TESTWIN passent aussi en 1024 x 768 x 32 bits. Une correction d'OS2PC a accompagné ce travail : dans les blocs asm, STOSW, MOVSW, LODSW, SCASW et CMPSW (avec ou sans REP) sont maintenant de vraies instructions sur des mots de 16 bits (préfixe 66h) au lieu de devenir STOSD, MOVSD...

<img width="640" height="480" alt="OS/2-0 en 1024 x 768 x 16 millions de couleurs : carnet Système - Paramètres, onglet Écran (résolutions VESA)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PARAMETRES.png" />

<img width="640" height="480" alt="OS2-Zero : carnet Système - Paramètres, onglet Langue avec Zhongwen (CN) et Hangugeo (KR) (nouveau)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PMSHELL_LANGUE_CJK.png" />

## Carnet « Souris - Paramètres »


L'objet <b>Souris</b> (Système OS2-Zero → Configuration du système) ouvre le carnet de la souris de Warp 3, dont chaque réglage agit tout de suite et est gardé dans OS2.INI (application PMSHELL) :

<img width="640" height="480" alt="OS/2-0 : carnet Souris - Paramètres, onglet Minutage (zone d'essai du double clic réussie)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SOURIS.png" />

<table>
	<tr><th>Onglet</th><th>Réglages</th></tr>
	<tr><td>Minutage</td><td>Double clic : curseur de Lent à Rapide (1000 à 200 ms, SV_DBLCLKTIME) et <b>zone d'essai</b> qui change de couleur quand le double clic est reconnu ; vitesse de déplacement : curseur de Lent à Rapide (facteurs d'échelle et seuils d'accélération de MOUCALLS.DLL : MouSetScaleFact, MouSetThreshold) ; Annuler, Par défaut, Aide. Les curseurs se glissent à la souris ou s'avancent par leurs flèches.</td></tr>
	<tr><td>Configuration</td><td>Droitier ou gaucher (boutons 1 et 2 inversés par PMWIN : SV_SWAPBUTTON), avec le dessin de la souris.</td></tr>
	<tr><td>Affectations</td><td>Liste des fenêtres : clic du bouton 3 (milieu), double clic du bouton 1 sur le fond du bureau, ou aucun ; menus contextuels : clic du bouton 2 ou Maj + clic du bouton 1 ; glisser-déposer : bouton 2 (et 1) ou bouton 1 seulement.</td></tr>
	<tr><td>Pointeurs</td><td>Taille normale (16 x 16) ou grande (32 x 32), blanc à bord noir ou noir à bord blanc, avec un aperçu (PMWIN : WINSETPOINTERSTYLE, ordinal interne 1009).</td></tr>
	<tr><td>Comète</td><td>Pointeur comète : une traînée d'images grises suit le pointeur et s'efface quand la souris s'arrête ; longueur de la traînée (1 à 6).</td></tr>
	<tr><td>Général</td><td>Titre de l'objet (renomme l'objet et le carnet) ; souris détectée (nombre de boutons) et réglages courants.</td></tr>
</table>

Le pointeur de PMWIN est maintenant fait de « lutins » : les pels qu'ils couvrent sont gardés (valeur du périphérique en mémoire linéaire, couleur sur les plans du VGA) et rendus dans l'ordre inverse du dessin, ce qui permet la grande taille et la traînée.

## Carnet « Pays - Paramètres »


L'objet <b>Pays</b> de Configuration du système (Système OS2-Zero → Configuration du système → Pays) ouvre le carnet « Pays - Paramètres » de Warp 3 : reliure à spirale, onglets, boutons Annuler (valeurs à l'ouverture du carnet), Par défaut (valeurs du pays) et Aide, et un exemple mis à jour à chaque changement.

<img width="640" height="480" alt="OS/2-0 : carnet Pays - Paramètres, onglet Pays" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PAYS.png" />

<table>
	<tr><th>Onglet</th><th>Réglages</th></tr>
	<tr><td>Pays</td><td>Pays (liste déroulante : États-Unis, Canada, Amérique latine, Pays-Bas, Belgique, France, Espagne, Italie, Suisse, Royaume-Uni, Danemark, Suède, Norvège, Allemagne, Brésil, Australie, Japon, Portugal, Albanie, Finlande) : tous les formats prennent les valeurs du pays (DosQueryCtryInfo), la ligne <code>COUNTRY=</code> de CONFIG.SYS et la variable <code>COUNTRY</code> de l'environnement changent ; mesures (métriques ou anglo-saxonnes) ; séparateur de liste.</td></tr>
	<tr><td>Heure</td><td>12 ou 24 heures, textes avant midi et après midi (AM, PM), séparateur.</td></tr>
	<tr><td>Date</td><td>Ordre (mois-jour-année, jour-mois-année, année-mois-jour), séparateur.</td></tr>
	<tr><td>Nombres</td><td>Séparateurs des milliers et des décimales, nombre de décimales, zéro avant la virgule, symbole monétaire et sa position (avant ou après le montant, avec ou sans espace).</td></tr>
	<tr><td>Général</td><td>Titre de l'objet.</td></tr>
</table>

Les valeurs sont gardées dans OS2.INI, application <code>PM_National</code>, sous les clés d'OS/2 (<code>iCountry</code>, <code>iMeasurement</code>, <code>sList</code>, <code>iTime</code>, <code>s1159</code>, <code>s2359</code>, <code>sTime</code>, <code>iDate</code>, <code>sDate</code>, <code>sThousand</code>, <code>sDecimal</code>, <code>iDigits</code>, <code>iLzero</code>, <code>sCurrency</code>, <code>iCurrency</code>), que les programmes de Presentation Manager lisent par PrfQueryProfileString. Le noyau met la ligne <code>COUNTRY=</code> de CONFIG.SYS dans la variable <code>COUNTRY</code> ; DOSCALLS.DLL la relit à chaque DosQueryCtryInfo (le changement de pays vaut tout de suite) et connaît maintenant les 20 pays de la liste (NLS.DLL : Albanie ajoutée). Les champs combinés de PMWIN (classe <code>WC_COMBOBOX</code>) déroulent maintenant leur liste au clic : choix au clic ou par Entrée, fermeture par un clic ailleurs.

<b>Nouveau : un drapeau devant chaque pays.</b> La liste déroulante des pays montre le petit drapeau de chacun des 20 pays, dans la liste ouverte comme dans le champ qui affiche le pays choisi. L'Amérique latine, qui n'a pas de drapeau commun, a un petit globe montrant les Amériques. Les drapeaux font 16 × 11 points dans un cadre gris, et restent lisibles en 16 couleurs. Ils sont décrits dans <code>PMSHELL.PAS</code> (tableau <code>FlagPix</code>, une chaîne par ligne de points, une lettre par couleur) et dessinés par segments horizontaux de même couleur (<code>DrawFlag</code>). Le champ est créé avec le style <code>CBS_OWNERDRAW</code> de PMWIN : à chaque article à dessiner, PMWIN envoie <code>WM_DRAWITEM</code> au carnet, qui dessine le drapeau puis avance <code>rclItem.xLeft</code> ; PMWIN écrit ensuite le nom du pays à droite (voir [Presentation Manager](Presentation-Manager#listes-dessinées-par-leur-propriétaire-ls_ownerdraw-cbs_ownerdraw-nouveau)). Quand le champ a le focus, un cadre pointillé entoure le pays au lieu du curseur de saisie. Essayé dans QEMU : liste ouverte, défilement jusqu'à la Finlande, choix à la souris (Japon) et par les flèches (Belgique, France).

<img width="640" height="480" alt="OS2-Zero : carnet Pays - Paramètres, liste des pays avec leurs drapeaux" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PAYS_DRAPEAUX.png" />

<img width="640" height="480" alt="OS2-Zero : liste des pays avec leurs drapeaux, de la Suisse à l'Australie" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PAYS_DRAPEAUX2.png" />

## Bureau : menu Nouveau et fenêtres redimensionnables


Le menu contextuel du bureau (clic droit sur le fond, ou Maj+F10) et celui d'un dossier ont un sous-menu <b>Nouveau</b> : <b>Dossier</b> (« Nouveau dossier »), <b>Document texte</b> (« Nouveau document.TXT », ouvert par le Bloc-notes), <b>Image bitmap</b> (« Nouvelle image.BMP », une image BMP 24 bits blanche de 320 x 240, ouverte par Paint), <b>Document HTML</b> (« Nouvelle page.HTML », une page HTML minimale, ouverte par le Navigateur Web) et <b>Fichier de commandes</b> (« Nouveau fichier de commandes.CMD »). Un numéro est ajouté si le nom existe déjà.

<img width="640" height="480" alt="OS/2-0 : menu contextuel du bureau, sous-menu Nouveau" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BUREAU_NOUVEAU.png" />

## Bureau et dossiers : Couper, Copier, Coller, Sélectionner tout, Renommer


Le menu contextuel d'un objet (bouton 2 sur une icône du bureau ou d'un dossier) a maintenant les commandes d'un explorateur de fichiers :

<table>
	<tr><th>Commande</th><th>Effet</th></tr>
	<tr><td>Ouvrir</td><td>Ouvre l'objet, ou tous les objets choisis.</td></tr>
	<tr><td>Ouvrir dans l'Explorateur</td><td>Sur un dossier : l'Explorateur OS2-Zero sur ce dossier. Aussi « Invite de commandes ici ».</td></tr>
	<tr><td>Modifier (Bloc-notes)</td><td>Sur un fichier de commandes, une page HTML ou un fichier de données : l'ouvre dans le Bloc-notes au lieu de l'exécuter ou de l'afficher.</td></tr>
	<tr><td>Couper (Ctrl+X), Copier (Ctrl+C)</td><td>Met les objets choisis dans le presse-papiers, celui de l'Explorateur OS2-Zero (mémoire partagée <code>\SHAREMEM\EXPLORER.CLP</code> et texte CF_TEXT) : on copie sur le bureau et on colle dans l'Explorateur, ou l'inverse. Un programme ou un objet du système (dossier Jeux, Fenêtre OS/2…) se copie mais ne se coupe pas : Coller en fait un raccourci, comme le Workplace Shell.</td></tr>
	<tr><td>Coller (Ctrl+V)</td><td>Sur le fond : dans le bureau ou le dossier ; sur un dossier : dans ce dossier. Copie d'un lecteur à l'autre, déplacement (DosMove) sur le même lecteur pour Couper, « Copie de nom » si l'objet est collé dans son propre dossier, confirmation avant de remplacer un objet du même nom, refus de coller un dossier dans lui-même.</td></tr>
	<tr><td>Coller le raccourci</td><td>Crée des raccourcis vers les objets copiés.</td></tr>
	<tr><td>Sélectionner tout (Ctrl+A), Inverser la sélection</td><td>Choix de plusieurs objets ; Ctrl+clic ajoute un objet au choix ou l'en retire. Couper, Copier, Supprimer, Ouvrir et Propriétés agissent sur tout le choix.</td></tr>
	<tr><td>Supprimer… (Suppr)</td><td>Une seule confirmation pour plusieurs objets (« Supprimer ces 2 objets ? ») ; les objets du système ne sont jamais supprimés.</td></tr>
	<tr><td>Renommer… (F2)</td><td>Boîte Renommer (le nom sans l'extension est choisi) pour un fichier, un dossier ou un raccourci ; la position de l'icône sur le bureau suit le nouveau nom.</td></tr>
	<tr><td>Propriétés</td><td>Pour les fichiers et dossiers, la boîte Propriétés de l'Explorateur OS2-Zero (<code>EXPLORER /FPROPS fichier…</code>) : type, emplacement, taille, contenu, dates de création, de modification et de dernier accès, attributs modifiables ; pour plusieurs objets, leur taille totale. Sur le fond d'un dossier : les propriétés du dossier.</td></tr>
</table>

Les commandes qui ne s'appliquent pas sont grisées (MIA_DISABLED) : Couper, Supprimer et Renommer sur un objet du système, Coller quand le presse-papiers ne contient pas d'objets.

Le menu du fond du bureau et de chaque dossier a aussi un sous-menu <b>Trier</b>, avec une coche (MIA_CHECKED) sur le choix en cours : <b>Non trié</b> (par défaut : l'ordre d'origine), <b>Par ordre alphabétique</b> et <b>Par catégorie</b> : les dossiers d'abord, puis, dans le dossier Jeux, les jeux par genre (cartes, plateau, réflexion, arcade, dés et sport), les programmes, les documents par type (texte, HTML, WorDium et Excelsior, images, sons) et les raccourcis, chaque catégorie en ordre alphabétique. Le choix est gardé pour chaque dossier dans OS2.INI (application PMSHELL, clé <code>TRI</code>) ; sur le bureau, il remet les icônes en colonnes comme Réorganiser.

<img width="640" height="480" alt="OS/2-0 : dossier Jeux trié par catégorie, sous-menu Trier" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/JEUX_TRI.png" />

<img width="640" height="480" alt="OS/2-0 : menu contextuel d'un objet du bureau" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BUREAU_MENU_OBJET.png" />

<img width="640" height="480" alt="OS/2-0 : boîte Renommer du bureau" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BUREAU_RENOMMER.png" />

<img width="640" height="480" alt="OS/2-0 : Propriétés d'un fichier du bureau" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BUREAU_PROPRIETES.png" />

<img width="640" height="480" alt="OS/2-0 : Supprimer plusieurs objets choisis par Ctrl+A" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BUREAU_SUPPRIMER.png" />

Les fenêtres à bordure de taille (FCF_SIZEBORDER), dont les dossiers du bureau, se redimensionnent maintenant à la souris : <b>PMWIN</b> reconnaît le bord gauche, droit, haut ou bas et les quatre coins (16 pels) d'un cadre, même quand la souris est sur un contrôle du cadre (les coins du bas débordent sur le bouton de la barre de défilement), capture la souris et suit le glissement par WinSetWindowPos (taille d'au moins 100 x 60 pels) ; la fenêtre cliente reçoit WM_SIZE et se redessine. Le pointeur prend la forme des flèches de taille d'OS/2 (horizontale, verticale ou diagonale, comme SPTR_SIZEWE, SPTR_SIZENS, SPTR_SIZENWSE et SPTR_SIZENESW) dès qu'il survole un bord ou un coin.

<b>Pointeur bloqué en redimensionnement (corrigé)</b> : agrandir l'assistant de l'Outil de migration pouvait laisser la souris « coincée » dans l'état de redimensionnement, sans que même Ctrl+Alt+Suppr en sorte. Le bord saisi était celui de la fenêtre principale, désactivée sous l'assistant : PMWIN commençait le redimensionnement et lui donnait la souris, mais ne remet aucun message de souris à une fenêtre désactivée ; elle ne recevait donc jamais le relâchement du bouton et gardait la souris pour toujours. Maintenant un cadre désactivé ne se redimensionne pas (pas de flèches de taille sur ses bords), le relâchement du bouton 1 termine toujours un redimensionnement, une fenêtre qui tient la souris et qui disparaît ou devient désactivée la rend, et <b>Échap</b> pendant un redimensionnement le défait (taille et position de départ).

<b>Fenêtres recouvertes (clignotement corrigé)</b> : PMWIN dessine les fenêtres de bas en haut, sans découper le dessin d'une fenêtre par celles qui la recouvrent ; une fenêtre du dessous qui se redessine à chaque battement de sa minuterie peint donc par-dessus celles du dessus, qui doivent se redessiner aussitôt : elles clignotaient au-dessus de l'Outil de migration (deux fois par seconde) et d'UniPascal Administration (chaque seconde). Ces deux programmes ne se redessinent plus que si ce qu'ils affichent a changé. Essai : dossier ouvert par-dessus l'Outil de migration en 1024 x 768, quinze captures en trois secondes identiques au pel près (avec l'ancien MIGTOOLS.EXE, deux d'entre elles montraient l'Outil de migration à moitié redessiné). Un découpage général dans PMWIN a été essayé puis retiré : il perdait parfois un dessin.

<b>Tabulation hors des boîtes de dialogue</b> : dans une fenêtre faite d'un cadre et d'une fenêtre cliente (les boîtes d'UniPascal Administration, par exemple), Tab ne changeait pas de champ : seules les vraies boîtes de dialogue de PM le faisaient. <code>WinDefWindowProc</code> traite maintenant Tab et Maj+Tab que la fenêtre ne traite pas : le focus passe au contrôle suivant ou précédent qui a WS_TABSTOP parmi ses enfants, dans l'ordre visuel (de haut en bas, puis de gauche à droite, car des contrôles créés avec HWND_TOP sont empilés à l'envers de leur création), et le texte d'une zone de saisie est choisi en entier.

<b>Menu contextuel des listes</b> : le bouton 2 sur une liste (WC_LISTBOX) choisit la ligne sous le pointeur, puis envoie <code>WM_CONTEXTMENU</code> (position dans la liste) au propriétaire, comme dans PM, qui ouvre son menu par <code>WinPopupMenu</code>. Le presse-papiers garde jusqu'à 32 Ko de texte (16 Ko avant).

<b>Lecteurs</b> : au démarrage du CD-ROM, C: est le CD-ROM ; au démarrage du disque dur où OS/2-0 est installé, C: est sa partition et le CD-ROM reçoit maintenant la première lettre libre après les partitions (D: le plus souvent) : le noyau lit son volume ISO 9660 par l'ATAPI (IDE ou AHCI) avec le même code que le C: d'un démarrage du CD-ROM. Le dossier Lecteurs montre « Lecteur C » et « Lecteur D (CD-ROM) » ; avant, le CD-ROM n'avait pas de lettre et C: était toujours appelé CD-ROM.

## LaunchPad (LAUNCHPAD.PAS)


Le fichier <b>LAUNCHPAD.PAS</b> est le <b>LaunchPad</b> d'OS/2 Warp 3 (<b>LAUNCHPD.EXE</b> sur le CD-ROM, nom 8.3 de l'ISO 9660) : PMSHELL le lance au démarrage du bureau (sauf si OS2.INI contient PMSHELL, LAUNCHPAD = 0), dans la session de Presentation Manager, et les deux programmes s'exécutent en même temps. C'est une petite barre toujours visible, en bas au centre de l'écran (déplaçable en glissant son fond ; position gardée dans OS2.INI).

<img width="640" height="480" alt="OS/2-0 : le LaunchPad (tiroir du lecteur C: ouvert) et la fenêtre Rechercher des objets" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/LAUNCHPAD.png" />

<table>
	<tr><th>Élément</th><th>Rôle</th></tr>
	<tr><td>Actions (petits boutons)</td><td><b>Verrouiller</b> : écran de verrouillage (fenêtre système modale qui capture la souris et le clavier ; mot de passe facultatif, OS2.INI LAUNCHPAD MOTDEPASSE) ; <b>Rechercher</b> : recherche de fichiers sur toutes les unités (masque avec * et ?), faite en arrière-plan quelques répertoires à la fois, un double clic ou Entrée ouvre le résultat ; <b>Arrêt</b> ; <b>Liste des fenêtres</b>.</td></tr>
	<tr><td>Objets (grands boutons)</td><td>Lecteur C:, Invite de commandes OS/2, Aide, Imprimante (file d'attente du spouleur PMSPL.DLL : travaux, annulation, « Imprimer... » un fichier par SplQmWriteFile).</td></tr>
	<tr><td>Tiroirs</td><td>La flèche au-dessus d'un objet ouvre son tiroir : Lecteurs et les autres unités ; Système OS2-Zero et Modèles ; Informations sur le système ; Imprimer un fichier...</td></tr>
	<tr><td>Ajouter, retirer</td><td>Sans limite : on dépose un objet du bureau ou d'un dossier sur la barre (sur un bouton : dans son tiroir), ou menu contextuel (bouton 2) : Ajouter un programme ou un dossier..., Retirer cet objet, Mot de passe de verrouillage..., Fermer le LaunchPad. Les objets sont gardés dans OS2.INI (application LAUNCHPAD).</td></tr>
	<tr><td>Aide et clavier</td><td>La souris immobile sur un bouton affiche son nom (bulle d'aide). Barre active : flèches gauche et droite, Entrée ou espace, flèche haut (tiroir), Échap.</td></tr>
</table>

Les dossiers, les programmes et les fichiers sont ouverts par le bureau : le LaunchPad écrit la demande dans OS2.INI (PMSHELL, REQ<i>n</i> : OPEN, DRIVES, SYS, TEMPL, CMD, RUN, BATCH, VIEW, WINLIST, HELP, INFO, SHUTDOWN) et poste WM_USER + 1 à la fenêtre du bureau (PMSHELL, HWND) ; un objet déposé par PMSHELL arrive par LAUNCHPAD, DEPOT et WM_USER + 1 à la barre.

Pour que deux programmes de PM partagent l'écran, PMWIN.DLL remet maintenant la souris et le clavier à la file de la fenêtre visée, même quand c'est un autre processus qui a lu l'événement (une touche pour un autre processus lui est mise en attente : ses crochets, accélérateurs et procédures sont appelés par lui), et une fenêtre qui se dessine fait redessiner les fenêtres des autres processus placées au-dessus d'elle. Deux corrections d'OS2PC ont aussi été nécessaires : l'instruction <code>F(x)^.champ := valeur</code> (fonction qui rend un pointeur) était compilée comme un simple appel, et <code>GetMem(Pointer(v), n)</code> rangeait le pointeur ailleurs que dans <code>v</code>.

<b>Nouveau (demande 321) : pilote et port de l'imprimante.</b> La fenêtre Imprimante - file d'attente a un bouton <b>Pilote...</b> : il ouvre « Imprimante - pilote et port », avec la liste des douze modèles (IBM Null, Epson FX-80, Star NL-10, Epson LQ-570, Epson LQ-850, IBM Proprinter II, Okidata ML-320, HP LaserJet III, HP LaserJet 4, HP DeskJet 500, IBM 4019 PostScript, Apple LaserWriter II NT, chacun avec la famille de son pilote) et celle des ports (LPT1, LPT2, LPT3, COM1, COM2, <code>C:\IMPRIM.PRN</code>) ; le modèle et le port actuels sont choisis à l'ouverture. OK change l'imprimante par défaut par SplSetDevice de PMSPL.DLL (OS2SYS.INI est écrit) ; la ligne d'état de la file d'attente montre ensuite le modèle et le port (« Epson FX-80 (LPT1) - Aucun travail en attente. »). Les nouveaux textes sont en français, et en anglais pour les autres langues. Voir <a href="Presentation-Manager#pilotes-dimprimante-nouveau-demande-321">Pilotes d'imprimante</a>.

<img width="640" height="480" alt="OS2-Zero : LaunchPad, Imprimante - pilote et port" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/LAUNCHPAD_PILOTE.png" />

<b>Nouveau (demande 336).</b> La même fenêtre s'ouvre aussi par l'objet <b>Imprimante</b> du dossier Configuration du système (voir <a href="#configuration-du-système--objet-imprimante-nouveau-demande-336">Configuration du système : objet Imprimante</a>) et par la commande <code>LAUNCHPD /IMPRIMANTE</code>.

## Bureau en quatorze langues (nouveau)

Le bureau (PMSHELL.EXE) et le LaunchPad parlent maintenant toutes les langues du programme d'installation : français, anglais, allemand, espagnol, italien, albanais, portugais, suédois, danois, japonais, chinois, coréen, russe et arabe. Les noms des dossiers et des objets, les menus (contextuels et barres de menus), les titres des fenêtres, les carnets de paramètres (onglets, boutons, cases), les boîtes de message et les tiroirs du LaunchPad sont traduits ; les noms des fichiers et les noms propres des programmes restent tels quels.

**Rechargement automatique** : un changement de langue dans l'onglet Langue du carnet Système - Paramètres s'applique aussitôt, sans redémarrer : le bureau redessine ses icônes et ses dossiers ouverts dans la nouvelle langue, retitre ses fenêtres, refait le carnet ouvert et avertit le LaunchPad (message `WM_USER + 3`, la fenêtre du LaunchPad est lue dans OS2.INI, LAUNCHPAD, HWND), qui redessine sa barre et ses tiroirs. La ligne « Le bureau change de langue aussitôt. » de l'onglet le rappelle. `SET LANGUAGE=` est aussi écrit dans CONFIG.SYS, pour les autres programmes et le démarrage suivant.

Fonctionnement : les textes français du source restent les clefs ; à l'affichage, `Tr` cherche le texte dans une table (hachage de 512 entrées) et rend sa traduction dans la langue choisie (`LangTr`), ou le texte français s'il n'en a pas. Les tables sont écrites dans PMSHELL.PAS et LAUNCHPAD.PAS par l'outil hôte [TOOLS/MKSHELTX.PY](https://github.com/gladir/OS2-0/blob/main/TOOLS/MKSHELTX.PY) (entre les lignes `{ --- debut des traductions du bureau (TOOLS/MKSHELTX.PY) --- }` et `{ --- fin des traductions du bureau --- }`), en octets de la page de codes de chaque langue : 850 pour les langues latines, 932, 1381 et 949 pour le japonais, le chinois et le coréen, 866 pour le russe et 864 pour l'arabe (formes de présentation en ordre visuel, par [TOOLS/CP864.PY](https://github.com/gladir/OS2-0/blob/main/TOOLS/CP864.PY)). Environ 435 textes pour le bureau et 30 de plus pour le LaunchPad ; le source reste en ASCII. Chaque programme change la page de codes de sa file de messages (`WinSetCp`) selon la langue.

Le libellé d'une icône est coupé en lignes selon l'écriture : aux espaces pour les langues latines et le russe, entre deux caractères à double octet pour le japonais, le chinois et le coréen, et en prenant les mots par la droite pour l'arabe.

<img width="640" height="480" alt="OS2-Zero : bureau en anglais" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PMSHELL_BUREAU_EN.png" />
<img width="640" height="480" alt="OS2-Zero : onglet Langue en anglais, aussitôt après le choix de l'anglais" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PMSHELL_LANGUE_EN.png" />
<img width="640" height="480" alt="OS2-Zero : onglet Langue en japonais" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PMSHELL_LANGUE_JP.png" />
<img width="640" height="480" alt="OS2-Zero : menu du LaunchPad en japonais" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PMSHELL_LAUNCHPAD_JP.png" />
<img width="640" height="480" alt="OS2-Zero : bureau et menu en albanais" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PMSHELL_MENU_SQ.png" />
<img width="640" height="480" alt="OS2-Zero : onglet Langue en russe" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PMSHELL_LANGUE_RU.png" />
<img width="640" height="480" alt="OS2-Zero : bureau en russe" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PMSHELL_BUREAU_RU.png" />
<img width="640" height="480" alt="OS2-Zero : bureau en arabe" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PMSHELL_BUREAU_AR.png" />
<img width="640" height="480" alt="OS2-Zero : menu contextuel du bureau en arabe" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PMSHELL_MENU_AR.png" />
<img width="640" height="480" alt="OS2-Zero : onglet Langue en arabe" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PMSHELL_LANGUE_AR.png" />

Essai (QEMU) : démarrage en français, onglet Langue -> English : le carnet, son titre, le bureau et le pied de page passent aussitôt à l'anglais ; puis arabe, russe, japonais (bureau et menu du LaunchPad) et albanais.

Limites : les autres programmes (Explorateur, applications, jeux) ne sont pas encore traduits ; quelques textes composés à l'exécution restent en français ; dans les menus de l'arabe, le texte reste aligné à gauche ; le portugais, le suédois et le danois ont leurs propres traductions sur le bureau (et maintenant aussi dans l'installation).

## Bureau en roumain (nouveau)

Le bureau et le LaunchPad parlent aussi **roumain** (`SET LANGUAGE=RO`, quinzième langue de l'onglet Langue, affichée « Română (RO) ») ; le changement est immédiat, comme pour les autres langues. Les 465 textes roumains sont la quatorzième traduction des tables de [TOOLS/MKSHELTX.PY](https://github.com/gladir/OS2-0/blob/main/TOOLS/MKSHELTX.PY). Le bureau dessine alors en page de codes **852** (`WinSetCp`) ; le s et le t avec une virgule y sont écrits avec une cédille (ş, ţ), seules formes de cette page.

<img width="640" height="480" alt="OS2-Zero : bureau en roumain" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PMSHELL_BUREAU_RO.png" />
<img width="640" height="480" alt="OS2-Zero : menu contextuel du bureau en roumain" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PMSHELL_MENU_RO.png" />
<img width="640" height="480" alt="OS2-Zero : onglet Langue (Limbă) en roumain" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PMSHELL_LANGUE_RO.png" />

Essai (QEMU) : `SET LANGUAGE=RO` dans CONFIG.SYS : bureau, menu contextuel et carnet Sistem - Setări en roumain. Limite : un texte français resté sans traduction (comme « Ecran choisi : ... ») perd ses lettres accentuées absentes de la page 852 (à, è...).

## Accents des noms français du bureau (corrigé)

<b>Corrigé.</b> Beaucoup de textes français du bureau et du LaunchPad avaient été écrits sans accents : dossiers « Productivite », « Multimedia », « Modeles », objets « Arret », « Fenetre OS/2 », « Liste des fenetres », « Configuration du systeme », « Systeme », « Gestionnaire de peripheriques », menus « Proprietes », « Parametres du systeme... », onglets « Ecran », « Fenetre », « Entree », « General », messages (« Voulez-vous arreter le systeme ? », « existe deja »...). Ils ont maintenant leurs accents : <b>Productivité</b>, <b>Multimédia</b>, <b>Modèles</b>, <b>Arrêt</b>, <b>Fenêtre OS/2</b>, <b>Liste des fenêtres</b>, <b>Configuration du système</b>, <b>Système - Paramètres</b>, <b>Gestionnaire de périphériques</b>, <b>Propriétés</b>, etc. (112 textes de la table de traduction et 36 messages).

<ul>
	<li>Les textes sont écrits en page 850 dans PMSHELL.PAS et LAUNCHPAD.PAS (<code>'Productivit'#130</code>) et dans la table de [TOOLS/MKSHELTX.PY](https://github.com/gladir/OS2-0/blob/main/TOOLS/MKSHELTX.PY), qui retrouve chaque traduction par le texte français : les quatorze autres langues ne changent pas. Un doublon (« Gestionnaire des tâches » écrit des deux façons) a été retiré.</li>
	<li>La position d'une icône déplacée est gardée dans OS2.INI sous le nom de l'objet (<code>POS Nom</code>) : sur un système déjà installé, une icône renommée (Arrêt, Modèles...) revient une fois à sa place par défaut.</li>
	<li>Les titres de PMWP.DLL (objets <code>&lt;WP_...&gt;</code> de <code>WinCreateObject</code>) servent aussi à former des chemins (<code>C:\DESKTOP\...</code>) et n'ont pas été changés.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : bureau en français avec les accents (Productivité, Arrêt, Fenêtre OS/2, Multimédia, Modèles)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PMSHELL_BUREAU_ACCENTS.png" />
<img width="640" height="480" alt="OS2-Zero : dossier Configuration du système (Système, Gestionnaire de périphériques)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PMSHELL_CONFIG_ACCENTS.png" />
<img width="640" height="480" alt="OS2-Zero : carnet Système - Paramètres (Écran choisi, Résolution de l'écran, Par défaut, Capacités)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PMSHELL_SYSTEME_PARAMETRES.png" />

Essai (QEMU) : démarrage en français : bureau, dossier Système OS2-Zero, dossier Configuration du système et carnet Système - Paramètres avec leurs accents ; bureau en portugais (Ciência, Multimédia, Produtividade) inchangé.

## Bureau en quarante-sept langues (nouveau)

Le bureau et le LaunchPad parlent les **trente-deux langues** ajoutées au [programme d'installation](Installation#trente-deux-nouvelles-langues-nouveau) : bengali, bulgare, catalan, croate, finnois, grec, gujarati, hébreu, hindi, hongrois, indonésien, kannada, kazakh, lituanien, malais, malayalam, marathi, néerlandais, norvégien, odia, ourdou, pendjabi, polonais, slovaque, slovène, tamoul, tchèque, télougou, thaï, turc, ukrainien et vietnamien. Tous les textes déjà traduits pour les quatorze premières langues le sont aussi pour celles-ci (439 textes du bureau et 36 du LaunchPad : dossiers, objets, menus, carnets, boîtes de message, tiroirs, écran de verrouillage), sauf une trentaine de noms propres de jeux et de programmes (Klondike, Smilings, Astromancie...), qui restent en anglais. On choisit la langue par `SET LANGUAGE=` dans CONFIG.SYS ou dans l'onglet **Langue** du carnet Système - Paramètres ; le changement est immédiat, comme avant (rechargement du bureau et du LaunchPad).

<ul>
	<li><b>Onglet Langue</b> : la liste des quarante-sept langues est dessinée par le bureau (`LS_OWNERDRAW`, fonction `LangItem`) : le code de la langue entre parenthèses, puis son nom <b>dans sa propre écriture</b> ; le temps de dessiner ce nom, la file de messages passe à la page de codes de la langue (`WinSetCp`), puis revient à celle du bureau. L'ordre (`LxOrder`) est celui de l'installation : langues en écriture latine par ordre alphabétique, grec, cyrillique, hébreu, arabe et ourdou, écritures de l'Inde, thaï, japonais, chinois et coréen ; la liste a une barre de défilement.</li>
	<li><b>CONFIG.SYS</b> : `SET LANGUAGE=` reçoit le code, et `CODEPAGE=` la page de la langue (`850,852` pour le polonais, `850,874` pour le thaï, `850,57002` pour le hindi...).</li>
	<li><b>Textes</b> : `Tr` cherche d'abord le texte dans les tables des quatorze premières langues ([TOOLS/MKSHELTX.PY](https://github.com/gladir/OS2-0/blob/main/TOOLS/MKSHELTX.PY)) ; pour les langues 15 à 46, `NtText` rend la traduction tirée de `TOOLS/TRAD/<code>.TXT` par [TOOLS/MKLANGS.PY](https://github.com/gladir/OS2-0/blob/main/TOOLS/MKLANGS.PY), écrite dans PMSHELL.PAS et LAUNCHPAD.PAS en octets de la page de la langue (ordre visuel pour l'hébreu et l'ourdou, ISCII pour l'Inde). Un texte sans traduction s'affiche en anglais.</li>
	<li><b>Mnémoniques</b> : dans les écritures latines, grecque et cyrillique, le `~` souligne une lettre du mot traduit ; en hébreu, en ourdou, en thaï et dans les langues de l'Inde, la lettre anglaise est ajoutée entre parenthèses, comme en arabe et en japonais (`खोलें(~O)`).</li>
	<li><b>Libellés des icônes</b> : en hébreu et en ourdou, les mots sont pris par la droite, comme en arabe ; en thaï, en vietnamien et dans les langues de l'Inde, le bureau demande à PMWIN de couper et de mesurer le libellé (`WinCxCut`, `WinCxWidth`) : une ligne n'est jamais coupée au milieu d'un groupe (consonne et ses voyelles ou ses tons) et le libellé est centré sur sa vraie largeur. Les traductions thaïes ont des espaces aux limites des groupes de mots pour que la coupure tombe bien.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : bureau en thaï, après le choix du thaï dans l'onglet Langue" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BUREAU_TH.png" />
<img width="640" height="480" alt="OS2-Zero : onglet Langue en polonais, liste des langues (écritures grecque, cyrillique, hébraïque, arabe, de l'Inde)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/LANGUES_BUREAU.png" />
<img width="640" height="480" alt="OS2-Zero : onglet Langue en thaï, aussitôt après le choix du thaï" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/LANGUE_TH.png" />
<img width="640" height="480" alt="OS2-Zero : menu du bureau en polonais (disque dur installé en polonais)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MENU_PL.png" />
<img width="640" height="480" alt="OS2-Zero : bureau en hindi" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BUREAU_HI.png" />
<img width="640" height="480" alt="OS2-Zero : bureau en hébreu" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BUREAU_HE.png" />
<img width="640" height="480" alt="OS2-Zero : bureau en vietnamien" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BUREAU_VI.png" />

<b>Corrigé : dernière lettre des libellés dans les écritures de l'Inde.</b> Le bureau dessinait chaque libellé dans un rectangle de 8 points par octet ; or les lettres de l'Inde sont dessinées en glyphes de 16 points : la dernière lettre tombait hors du rectangle (« खेल » s'affichait « खे », « सिस्टम » « सिस्ट »). `GTextRaw` et `GText` (PMSHELL) et `GText` (LaunchPad) prennent maintenant la largeur que PMWIN calcule pour le texte (`WinCxWidth`) quand elle dépasse 8 points par octet.

<b>Essais (QEMU)</b> : le bureau a été démarré dans chacune des trente-deux langues (`SET LANGUAGE=` dans CONFIG.SYS), avec le menu du bureau (bouton 2), puis en français, en japonais et en arabe pour vérifier que rien n'a changé ; les captures des écritures de l'Inde, du thaï et du vietnamien ont été refaites après la correction ci-dessus. Sur un disque installé en polonais : bureau, menu, carnet Système - Paramètres, onglet Langue (liste complète, défilement), choix du thaï : le bureau et le LaunchPad passent aussitôt au thaï. Sur un disque installé en hindi depuis l'image OS2INST.ISO : le bureau démarre en hindi (`SET LANGUAGE=HI`, `CODEPAGE=850,57002`).

Limites : celles des [écritures de l'Inde, du thaï et du vietnamien](Presentation-Manager#écritures-de-linde-thaï-et-vietnamien-nouveau) (pas de ligatures) ; le carnet Pays du bureau garde sa liste de pays (les nouveaux pays sont dans l'installation et dans DOSCALLS) ; les autres programmes (Explorateur, applications, jeux) restent en français ou en anglais ; quelques textes composés à l'exécution (« Écran choisi : ... ») restent en français.

<b>Corrigé (LaunchPad et nouveaux objets).</b>
<ul>
<li><b>LaunchPad</b> : dans <code>LAUNCHPAD.PAS</code>, la table des numéros de textes (écrite par <code>TOOLS/MKSHELTX.PY</code>) n'avait pas été refaite après l'ajout des trente-deux langues. Elle ne suivait plus l'ordre des textes écrits par <code>TOOLS/MKLANGS.PY</code> : un même numéro y désignait un autre texte. Les deux outils ont été relancés l'un après l'autre et leurs tables concordent de nouveau. Il faut toujours les lancer dans cet ordre : MKSHELTX, puis MKLANGS.</li>
<li><b>Nouveaux objets traduits</b> : les objets du dossier Système OS2-Zero Bash, WIN-OS/2 et Zero PowerSheller (plein écran et en fenêtre) sont traduits dans les trente-deux langues, sur le modèle de « DOS plein écran » et « Fenêtre DOS ». WIN-OS/2 et Zero PowerSheller le sont aussi dans les quinze premières langues.</li>
<li><b>« DOS à partir de A: »</b> n'avait de traduction dans aucune langue : il restait en français, et le « à » s'affichait en « ů » en page 852 (polonais, tchèque, roumain...). Il est maintenant traduit dans les 49 langues (par exemple <i>DOS z dyskietki A:</i>, <i>A: से DOS</i>).</li>
</ul>
Essais (QEMU) :
<ul>
<li>en polonais : le bureau, le menu du LaunchPad (bouton 2 : <i>Dodaj do szuflady...</i>, <i>Usuń ten obiekt</i>, <i>Hasło blokady...</i>, <i>Zamknij LaunchPad</i>) et le dossier Système OS2-Zero ;</li>
<li>en hindi : le dossier Système OS2-Zero.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : dossier Système OS2-Zero en hindi : objets DOS, Bash, WIN-OS/2 et Zero PowerSheller traduits" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SYSTEME_HI.png" />

## Bureau en irlandais et en maltais (nouveau, demande 162)

<b>Nouveau.</b> Le bureau et le LaunchPad parlent aussi l'**irlandais** (`SET LANGUAGE=GA`, Gaeilge) et le **maltais** (`SET LANGUAGE=MT`, Malti), comme le [programme d'installation](Installation#irlandais-et-maltais-nouveau-demande-162) : quarante-neuf langues en tout.

<ul>
	<li><b>Onglet Langue</b> (carnet Système, objet Langue de Configuration du système) : « (GA) Gaeilge » et « (MT) Malti » sont dans la liste, parmi les écritures latines ; le bureau change aussitôt de langue, sans redémarrer.</li>
	<li><b>Maltais</b> : le bureau passe la file de messages à la page <b>853</b> (`WinSetCp`) et PMWIN dessine les lettres ċ ġ ħ ż (voir [Page de codes 853](Presentation-Manager#page-de-codes-853-maltais-nouveau-demande-162)) ; `CODEPAGE=850,853` est écrit dans CONFIG.SYS. <b>Irlandais</b> : page 850 (á é í ó ú), `CODEPAGE=850,437`.</li>
	<li><b>Textes</b> : dossiers (« Córas OS2-Zero », « Cluichí », « Uirlisí Líonra » ; « Sistema OS2-Zero », « Logħob », « Għodod tan-Netwerk »), objets, menus du bureau et du LaunchPad, carnets des paramètres, Carnet d'adresses (« Leabhar Seoltaí », « Ktieb tal-Indirizzi »), « DOS à partir de A: » (« DOS ó A: », « DOS minn A: »)... tirés de `TOOLS/TRAD/GA.TXT` et `TOOLS/TRAD/MT.TXT` par [TOOLS/MKLANGS.PY](https://github.com/gladir/OS2-0/blob/main/TOOLS/MKLANGS.PY) (fonction `NtText`, langues 47 et 48). Les noms propres des programmes et des jeux restent tels quels.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : bureau en irlandais (disque dur installé en irlandais)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BUREAU_GA.png" />
<img width="640" height="480" alt="OS2-Zero : bureau en maltais, dossier Logħob (Ċess, Ċentopiedi)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BUREAU_MT.png" />
<img width="640" height="480" alt="OS2-Zero : onglet Langue en maltais, liste avec Gaeilge et Malti" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/LANGUE_GA_MT.png" />

<b>Essais (QEMU)</b> : CD en direct avec `SET LANGUAGE=MT` puis `SET LANGUAGE=GA` dans CONFIG.SYS (bureau, dossiers Logħob, Sistema OS2-Zero et Konfigurazzjoni tas-Sistema, menu du LaunchPad « Żid programm jew folder... ») ; dans l'onglet Langue, passage du maltais à l'irlandais puis retour au maltais : le carnet et le bureau changent aussitôt de langue ; disques durs installés en maltais et en irlandais : le bureau démarre dans la langue choisie.

Limites : le carnet Pays du bureau garde sa liste de pays (Irlande 353 et Malte 356 sont dans l'installation et dans DOSCALLS) ; pas de clavier maltais ni irlandais dans KEYB ; les fenêtres OS/2 (sessions texte) n'ont pas la page 853 (voir [Irlandais et maltais](Installation#irlandais-et-maltais-nouveau-demande-162)).

## Nouveau : arrière-plan du bureau


Le fond du bureau n'était qu'une couleur unie (onglet Général). Comme sous OS/2 Warp, il peut maintenant être une **image** : le carnet **Système - Paramètres** a un onglet **Arrière-plan**, qu'on ouvre aussi directement par le menu du bureau (bouton 2 sur le fond) → **Arrière-plan du bureau...**.

<img width="640" height="480" alt="OS2-Zero : carnet Système - Paramètres, onglet Arrière-plan (FONDOS2.BMP, Étirée) avec sa miniature" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BUREAU_ARRIEREPLAN_PAGE.png" />

<table>
	<tr><th>Réglage</th><th>Rôle</th></tr>
	<tr><td>(o) Couleur unie / (o) Image</td><td>Fond d'une seule couleur (celle de l'onglet Général, que le bouton <b>Couleur...</b> ouvre) ou image BMP.</td></tr>
	<tr><td>Fichier image (.BMP)</td><td>Chemin de l'image, tapé dans la zone d'entrée ou choisi dans la liste, triée, des fichiers <code>*.BMP</code> de <code>C:\</code> et du répertoire de l'image choisie. Choisir un fichier coche « Image ».</td></tr>
	<tr><td>Affichage de l'image</td><td><b>Normal (centrée)</b> : taille d'origine, au centre, la couleur du bureau autour ; <b>Mosaïque</b> : l'image répétée à partir du coin en haut à gauche ; <b>Étirée</b> : l'image remplit tout l'écran (proportions non gardées) ; <b>Ajustée</b> : la plus grande taille qui tient dans l'écran en gardant les proportions, bandes de la couleur du bureau sur les côtés.</td></tr>
	<tr><td>Miniature</td><td>Un petit moniteur montre le résultat avec les réglages en cours (avant Appliquer), et la taille de l'image (« 400 x 300 ») ; « Image illisible » en rouge si le fichier n'est pas un BMP reconnu.</td></tr>
	<tr><td>Appliquer / Annuler / Par défaut</td><td><b>Appliquer</b> redessine le bureau et garde les réglages ; <b>Annuler</b> revient aux réglages en vigueur à l'ouverture du carnet ; <b>Par défaut</b> revient à la couleur unie.</td></tr>
</table>

<img width="640" height="480" alt="OS2-Zero : bureau avec FONDOS2.BMP en mode Normal (centrée)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BUREAU_ARRIEREPLAN_NORMAL.png" />

<img width="640" height="480" alt="OS2-Zero : bureau avec TUILE.BMP en mode Mosaïque" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BUREAU_ARRIEREPLAN_MOSAIQUE.png" />

<img width="640" height="480" alt="OS2-Zero : bureau avec FONDOS2.BMP en mode Étirée" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BUREAU_ARRIEREPLAN_ETIREE.png" />

<img width="640" height="480" alt="OS2-Zero : bureau avec PAYSAGE.BMP en mode Ajustée (proportions gardées)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BUREAU_ARRIEREPLAN_AJUSTEE.png" />

**Fonctionnement.** Tout est dans `PMSHELL.PAS` (procédures `BgLoad`, `BgRender`, `BgBlit`, `BgPaintDesk`, `BgPageBuild`), sans bibliothèque :

<ul>
<li><b>Lecteur BMP</b> (<code>BgLoad</code>) : en-têtes Windows (40 à 124 octets), OS/2 1.x (12 octets) et OS/2 2.x (64 octets), tableau d'images OS/2 (« BA », première image) ; 1, 4, 8, 16, 24 et 32 bits par pel ; non compressé, RLE8, RLE4 et champs de bits (16 et 32 bits) ; images de haut en bas (hauteur négative). Limites : 4096 x 4096 et 4 millions de pels, fichier de 32 Mo au plus. Le fichier est lu en une fois dans une mémoire obtenue par <code>DosAllocMem</code>, converti en 24 bits.</li>
<li><b>Mise à l'échelle et conversion</b> (<code>BgRender</code>) : l'image est réduite ou agrandie (plus proche voisin) à la taille de l'écran ou de la miniature, puis convertie pour l'écran : 24 bits sur un écran de 15, 16, 24 ou 32 bits par pel ; sur l'écran VGA 16 couleurs, <b>diffusion d'erreur de Floyd-Steinberg</b> vers les 16 couleurs du VGA (table de 32 x 32 x 32 couleurs les plus proches) ; en 256 couleurs, diffusion vers un cube de 6 x 6 x 6 couleurs et des gris. Le résultat est dessiné par <code>GpiDrawBits</code> (chemins rapides de PMGPI) ; seuls les bords hors de l'image sont remplis de la couleur du bureau.</li>
<li><b>Cache</b> : l'image convertie est gardée en mémoire (une pour le bureau, une pour la miniature) avec sa clef (fichier, mode, taille, résolution et couleurs de l'écran) ; un WM_PAINT ne fait que la recopier. Un changement de résolution (onglet Écran) la refait une fois. Le fichier source est libéré après la conversion ; un fichier illisible n'est pas relu à chaque dessin.</li>
<li><b>Texte des icônes</b> : le nom des objets du bureau est écrit sur un rectangle de la couleur du bureau (onglet Général) : il reste lisible sur n'importe quelle image.</li>
<li><b>OS2.INI</b> (application PMSHELL) : <code>FOND_IMAGE</code> (0 couleur unie, 1 image), <code>FOND_FICHIER</code> (chemin), <code>FOND_MODE</code> (0 Normal, 1 Mosaïque, 2 Étirée, 3 Ajustée), relus au démarrage du bureau comme la couleur du fond.</li>
<li><b>Images d'exemple</b> (originales, <code>IMAGE/EXEMPLES</code>, copiées à la racine du CD-ROM avec les autres BMP) : <b>FONDOS2.BMP</b> (paysage au crépuscule, 400 x 300, 24 bits) et <b>TUILE.BMP</b> (motif bleu de 64 x 64, 256 couleurs, qui se raccorde en mosaïque). PAYSAGE.BMP de PAINT convient aussi.</li>
<li>Les textes de l'onglet sont traduits dans les 49 langues du bureau (<code>TOOLS/MKSHELTX.PY</code> et <code>TOOLS/TRAD/*.TXT</code>).</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : FONDOS2.BMP étirée sur l'écran VGA 640 x 480 en 16 couleurs (diffusion d'erreur)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BUREAU_ARRIEREPLAN_16COULEURS.png" />

Essais (QEMU) : les quatre modes en 640 x 480 x 16 millions de couleurs (captures ci-dessus) ; FONDOS2.BMP étirée en 640 x 480 x 16 couleurs (VGA, capture ci-dessus), en 256 et en 65 536 couleurs, et en 800 x 600 x 256 couleurs ; dans la miniature, des BMP de 1, 4 (aussi RLE4), 8 (aussi RLE8 et en-tête OS/2 1.x), 16, 24 (aussi de haut en bas) et 32 bits ; Annuler, Par défaut, Couleur... ; l'onglet en anglais ; sur un disque dur, Mosaïque gardée après un arrêt et un redémarrage.

Limites : seulement le format BMP (pas de JPEG, de PNG ni de GIF, pas de BMP compressé en Huffman ou RLE24) ; mise à l'échelle au plus proche voisin, sans lissage ; les noms des icônes sont sur un rectangle de couleur et non transparents ; au-delà de 2048 pels de large, le bureau reste en couleur unie ; les fenêtres des dossiers et l'écran de verrouillage gardent leur couleur ; le message d'erreur d'une image illisible reste en français ; sur le CD-ROM en direct, le choix n'est pas gardé après un redémarrage (OS2.INI n'est pas écrit sur le CD).

## Nouveau : Aide du bureau (livre illustré)

Le grand bouton <b>Aide</b> (? blanc sur fond violet) du LaunchPad, la touche <b>F1</b> sur le bureau, l'article <b>Aide</b> du menu du bureau et l'objet <b>Aide du bureau</b> du dossier Système OS2-Zero n'affichent plus une boîte « Aide du bureau » d'une seule ligne : ils ouvrent, comme l'aide du Workplace Shell d'OS/2, un vrai livre d'aide, <code>C:\BUREAU.INF</code>, dans <a href="Commandes#commandes-prompt-qbasic-setver-share-subst-threads-timeslice-trace-tracebuf-tracefmt-trapdump-undelete-unpack-view-vmdisk-et-xdfcopy">VIEW</a> (procédure <code>Help</code> de PMSHELL.PAS : <code>VIEW C:\BUREAU.INF</code> ; sans VIEW.EXE ou sans le livre, l'ancien résumé s'affiche encore).

<img width="640" height="480" alt="OS2-Zero : Aide du bureau, sujet Bienvenue avec la vue d'ensemble du bureau et ses repères numérotés" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/AIDE_BUREAU.png" />

Le livre a 35 sujets, rangés dans une table des matières à deux niveaux, avec un index de 88 entrées, la recherche plein texte de VIEW (Ctrl+S) et des liens entre les sujets :

<table>
	<tr><th>Chapitre</th><th>Sujets</th></tr>
	<tr><td>Bienvenue</td><td>Vue d'ensemble du bureau (capture avec 8 repères : Système OS2-Zero, Lecteurs, Invite de commandes, Broyeur, Arrêt, dossiers d'applications, petits et grands boutons du LaunchPad) et liens « Pour commencer ».</td></tr>
	<tr><td>Premiers pas</td><td>Utiliser la souris (tableau des gestes : clic, Ctrl+clic, double clic, bouton 2, glisser) ; Utiliser le clavier (deux tableaux : touches du bureau et des dossiers, touches de toutes les fenêtres et du système).</td></tr>
	<tr><td>Les objets du bureau</td><td>Sortes d'objets ; Les dossiers (tableau des onze dossiers du bureau et de leur contenu) ; Lecteurs, fichiers ; Les modèles ; Le Broyeur.</td></tr>
	<tr><td>Les menus contextuels</td><td>Le menu du bureau, Le menu Nouveau, Le menu d'un objet : chaque article expliqué, avec la capture du menu.</td></tr>
	<tr><td>Copier et déplacer</td><td>Choisir des objets ; Copier et coller ; Glisser-déposer (tableau : dépôt sur un dossier, une autre unité, le Broyeur, le LaunchPad ; Ctrl, Ctrl+Maj) ; Les raccourcis ; Nom et propriétés.</td></tr>
	<tr><td>Les fenêtres</td><td>Anatomie d'une fenêtre (7 repères : menu système, barre de titre, Réduire, Agrandir, barre de défilement, bord, objet choisi) ; Liste des fenêtres.</td></tr>
	<tr><td>Le LaunchPad</td><td>Les 9 boutons et les flèches de tiroir, le clavier ; Les tiroirs ; Rechercher ; Ajouter, retirer.</td></tr>
	<tr><td>Lancer un programme</td><td>Fenêtre du bureau, plein écran ou Fenêtre OS/2 ; Fenêtre OS/2 (HELP, /?, VIEW CMDREF) ; Plein écran (Ctrl+Échap, Alt+Échap) ; DOS et Windows.</td></tr>
	<tr><td>Personnaliser</td><td>Configuration du système (six carnets) ; Paramètres système (anatomie d'un carnet : onglets, page, boutons, reliure ; changer la résolution).</td></tr>
	<tr><td>Arrêter l'ordinateur, Dépannage, Pour en savoir plus, Glossaire</td><td>Arrêt et Ctrl+Alt+Suppr ; programme qui ne répond plus, SYS3175, fenêtre disparue, écran illisible, C: en lecture seule ; autres sources d'aide ; dix termes du Workplace Shell.</td></tr>
</table>

<img width="640" height="480" alt="OS2-Zero : Aide du bureau, sujet Le LaunchPad (capture du LaunchPad avec 9 repères et leur légende)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/AIDE_BUREAU_LAUNCHPAD.png" />

<img width="640" height="480" alt="OS2-Zero : Aide du bureau, sujet Les fenêtres (anatomie d'une fenêtre de dossier)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/AIDE_BUREAU_FENETRES.png" />

<img width="640" height="480" alt="OS2-Zero : Aide du bureau, sujet Le menu du bureau (capture du menu contextuel)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/AIDE_BUREAU_MENU.png" />

Les 15 illustrations sont de vraies captures d'OS2-Zero (bureau, LaunchPad, tiroir, fenêtre d'un dossier, menus du bureau et d'un objet, sous-menu Nouveau, Liste des fenêtres, Système - Paramètres, Configuration du système, Lecteurs, Modèles, Rechercher des objets, boîte Arrêt, Fenêtre OS/2), découpées, réduites à 360 points de large au plus et ramenées aux 16 couleurs de la VGA, avec des repères numérotés (cercles rouges) qui renvoient aux listes numérotées du texte. Elles sont rangées en BMP de 4 bits dans <code>IMAGE/VIEW/BUREAU/</code> ; le source du livre est <code>IMAGE/VIEW/BUREAU.IPF</code> (ASCII, accents en symboles IPF), compilé en <code>BUREAU.INF</code> (environ 520 Ko) par IPFC dans <code>KERNEL/BUILD.sh</code> et <code>BUILD.BAT</code>.

Pour cela, <b>IPFC</b> et <b>VIEW</b> comprennent maintenant la balise <code>:artwork name='image.bmp' [align=left|center|right].</code> des documents d'IBM (voir [Commandes](Commandes#commandes-prompt-qbasic-setver-share-subst-threads-timeslice-trace-tracebuf-tracefmt-trapdump-undelete-unpack-view-vmdisk-et-xdfcopy)). Les listes numérotées (<code>:ol.</code>) ont aussi une espace entre le numéro et le texte (« 1. Verrouiller » au lieu de « 1.Verrouiller »), dans tous les documents.

Essais (QEMU) : clic sur le bouton ? du LaunchPad, F1 sur le bureau et menu du bureau -&gt; Aide ouvrent le livre ; défilement d'un sujet illustré (Pg.Suiv, Ctrl+Fin), liens « Pour commencer », table des matières (branches développées), Index (Ctrl+I) et Rechercher « tiroir » (5 sujets trouvés) ; captures ci-dessus.

## Nouveau : objet Clavier (disposition et minutage)

Le dossier <b>Configuration du système</b> (Système OS2-Zero → Configuration du système) a maintenant un objet <b>Clavier</b>, à côté de Souris, avec son icône dessinée en GPI (un clavier gris à touches blanches et son fil). Il ouvre le carnet « Clavier - Paramètres » de Warp 3 (reliure, onglets, boutons Annuler, Par défaut et Aide), plus large que les autres carnets pour le dessin du clavier :

<img width="640" height="480" alt="OS2-Zero : dossier Configuration du système avec le nouvel objet Clavier" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CLAVIER_OBJET.png" />

<img width="640" height="480" alt="OS2-Zero : carnet Clavier - Paramètres, page Disposition, clavier français (AZERTY) dessiné" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CLAVIER_DISPOSITION.png" />

<table>
	<tr><th>Onglet</th><th>Réglages</th></tr>
	<tr><td>Disposition</td><td>Liste des <b>23 dispositions</b> que connaît KEYB (BE Belgique, BR Brésil, CF Canada français, CZ Tchéquie, DK Danemark, FR France, GR Allemagne, HU Hongrie, IT Italie, LA Amérique latine, NL Pays-Bas, NO Norvège, PL Pologne, PO Portugal, SF Suisse romande, SG Suisse alémanique, SL Slovénie, SP Espagne, SU Finlande, SV Suède, UK Royaume-Uni, US États-Unis, YU Yougoslavie) ; disposition actuelle, sa page de codes et son identificateur ; <b>dessin du clavier</b> à 102 touches de la disposition active : chaque touche porte son caractère Maj (en haut), normal (en bas) et Alt Gr (à droite, en bleu), une lettre sa majuscule seule, une touche morte est en rouge ; Retour arrière, Tab, Verr maj, Entrée en L, Maj, Ctrl, Alt et Alt Gr sont dessinées. Annuler : la disposition à l'ouverture du carnet ; Par défaut : celle du pays (page Pays).</td></tr>
	<tr><td>Minutage</td><td>Délai avant répétition (curseur de Court à Long : 250 à 1000 ms) et vitesse de répétition (curseur de Lent à Rapide : 2 à 30 caractères par seconde), avec une zone d'essai ; Annuler, Par défaut (500 ms, 10,9 car./s, ceux du noyau), Aide.</td></tr>
</table>

Choisir une disposition (clic ou flèches dans la liste) l'applique <b>tout de suite</b> : PMSHELL construit le même bloc que KEYB.EXE (plans normal, Maj et Alt Gr dans la page de codes du clavier, lettres pour Verr maj, touches mortes et leurs 101 combinaisons) et le donne au noyau (<code>KrnKbdCtl 6</code>), qui traduit alors les touches de toutes les sessions : Presentation Manager, fenêtres et plein écran OS/2, sessions DOS. Le dessin et la ligne « Disposition actuelle » suivent aussitôt.

La disposition est aussi écrite dans <code>C:\CONFIG.SYS</code>, sur la ligne <code>DEVINFO=KBD,xx,C:\KEYBOARD.DCP</code> (celle qu'écrit l'installation) ; au démarrage, le bureau relit cette ligne et recharge la disposition (le noyau démarre avec le clavier américain). <b>Corrigé</b> du même coup : la ligne <code>DEVINFO=KBD</code> écrite par l'installation (clavier du pays choisi) n'était lue par personne et le clavier restait américain après l'installation ; elle sert maintenant. Une disposition chargée par <code>KEYB</code> (par exemple dans STARTUP.CMD) n'est pas remplacée. Le carnet dit sous le dessin ce qu'il en est : « Changée tout de suite, gardée dans CONFIG.SYS. » sur un disque dur, ou « Pour cette session seulement (CONFIG.SYS non gardé). » au démarrage du CD-ROM (le C: du CD garde ses fichiers changés en mémoire seulement) ou si CONFIG.SYS ne peut pas être écrit. Le minutage est gardé dans OS2.INI (application PMSHELL, clef <code>CLAVIER_CADENCE</code>) et remis au démarrage du bureau ; c'est le même réglage que <code>MODE CON RATE= DELAY=</code> (<code>KrnKbdCtl 9</code>).

Les caractères d'une touche sont ceux que le noyau peut vraiment donner dans la page de codes du clavier (437, 850, 852, 860, 863 ou 865 ; le signe € n'existe dans aucune et n'est pas dessiné) ; ils sont dessinés avec la police de PM en page 850, ou 852 pour les lettres d'Europe centrale (ě, š, č, ř, ž, ů, ő, ł...). Les tables sont celles de KEYB : <b>TOOLS/MKKEYB.PY</b> les écrit maintenant dans <code>KEYB.PAS</code> et dans <code>PMSHELL.PAS</code> (chaque programme reste autonome). Les textes du carnet sont traduits dans les 49 langues du bureau (TOOLS/MKSHELTX.PY et TOOLS/TRAD/*.TXT) ; l'onglet Minutage, mal traduit par « météo » dans 27 des trente-deux langues ajoutées (aussi dans le carnet Souris), est corrigé.

<img width="640" height="480" alt="OS2-Zero : carnet Clavier, disposition canadienne française (page 863), Alt Gr en bleu et touches mortes en rouge" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CLAVIER_CANADA.png" />

<img width="640" height="480" alt="OS2-Zero : carnet Clavier, disposition tchèque (page 852) avec ses lettres accentuées" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CLAVIER_TCHEQUE.png" />

<img width="640" height="480" alt="OS2-Zero : carnet Clavier, page Minutage (délai et vitesse de répétition, zone d'essai)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CLAVIER_MINUTAGE.png" />

<img width="640" height="480" alt="OS2-Zero : Fenêtre OS/2 après le choix du clavier français : les touches q w e r t y donnent azerty, ^ puis e donne ê, Alt Gr+0 donne @" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CLAVIER_CMD.png" />

Essais (QEMU, CD en direct) : ouverture de Configuration du système et de l'objet Clavier ; choix du clavier français par les flèches : <code>KEYB</code> (console COM1) répond « Code du clavier actuel : FR, page 850, identificateur 189 » et la ligne <code>DEVINFO=KBD,FR,C:\KEYBOARD.DCP</code> est dans CONFIG.SYS ; dans une Fenêtre OS/2, les touches q, w, e, r, t, y donnent « azerty », ^ puis e donne « ê », 2, 7, 0, 9 donnent « éèàç », Alt Gr+0 et Alt Gr+3 donnent « @ » et « # » ; avec l'allemand, z et y sont échangés ; disposition canadienne française (863) et tchèque (852) dessinées ; Annuler rend la disposition de départ (US), Par défaut celle du pays ; un CONFIG.SYS avec <code>DEVINFO=KBD,CF,...</code> donne au démarrage « Code du clavier actuel : CF, page 863 » ; page Minutage : curseurs au plus long délai et à 15 car./s, <code>MODE CON</code> affiche « RATE = 24 (15,0 car./s) DELAY = 4 (1000 ms) » ; carnet en tchèque (Klávesnice - Nastavení, Rozložení, Časování). Pas essayé sur un disque dur installé (le redémarrage avec la ligne écrite par le carnet a été essayé avec une ligne écrite à la main dans le CONFIG.SYS du CD).

### Nouveau : essai du clavier (touches en vert)

Dans le carnet **Clavier - Paramètres**, page **Disposition**, une touche de caractère enfoncée (lettre, chiffre, ponctuation, touche accentuée ou touche morte) devient **verte** sur le dessin du clavier tant qu'on la tient, puis redevient blanche au relâchement. On vérifie ainsi soi-même que la disposition choisie est la bonne : avec « CF - Canada français », la touche Q s'allume à la deuxième rangée, deuxième colonne ; la touche à droite du P (accent circonflexe, touche morte en rouge) s'allume à sa place.

<img width="640" height="480" alt="OS2-Zero : carnet Clavier, disposition canadienne française, la touche Q tenue enfoncée est dessinée en vert" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CLAVIER_ESSAI.png" />

Le carnet ne détourne pas la frappe : toutes les 50 ms (minuterie du carnet), il demande au noyau si chacune des 48 touches de caractères dessinées est enfoncée (<code>KrnKbdCtl 10</code>, nouvelle opération : table <code>KbdDown</code> tenue par le gestionnaire du clavier à chaque code d'enfoncement ou de relâchement) et redessine seulement celles qui changent. Le relâchement n'arrive pas jusqu'à Presentation Manager (<code>WM_CHAR</code> n'y signale que les enfoncements), d'où la lecture dans le noyau. Les touches qui ont déjà un rôle dans le carnet ou dans PM (flèches, Tab, Entrée, Échap, Pg préc./Pg suiv., espace, Maj, Ctrl, Alt, Alt Gr) ne s'allument pas et gardent leur rôle : les flèches choisissent toujours la disposition dans la liste.

Essais (QEMU, CD en direct) : clavier américain, Q tenue 3 s : verte pendant l'appui, blanche après ; passage à CF par la flèche haut (la liste suit toujours les flèches), puis <code>^</code> (touche morte) et 5 tenues : vertes ; passage à CZ par la flèche bas, W tenue : verte.

## Dossiers plus rapides (corrigé)

Les dossiers pleins d'icônes (Developer Kit, Jeux...) étaient devenus lents à dessiner. Depuis la demande 122, ils s'ouvrent environ deux fois plus vite et défilent trois fois plus vite. Ouvrir un dossier ne redessine plus tout le bureau. Changer la sélection ne redessine plus que l'objet qui la perd et celui qui la reçoit. Les causes, dans PMWIN, et les mesures sont décrites dans [Presentation Manager](Presentation-Manager#bibliothèque-pmwindll).

## Nouveau : objet Température et voltage

Le dossier <b>Configuration du système</b> a un objet <b>Température et voltage</b> (<code>C:\CAPTEURS.EXE</code>, affiché seulement si le fichier existe), placé avant Pays, avec son icône dessinée en GPI (un thermomètre au bulbe rouge et un éclair jaune). Son nom est traduit dans les langues du bureau comme les autres objets (table de <code>TOOLS/MKSHELTX.PY</code> et section [BUREAU] de <code>TOOLS/TRAD/*.TXT</code>). L'application est décrite dans [Programmes du dossier Système](Programmes-Système#température-et-voltage-appscapteurspas-nouveau).

<img width="640" height="480" alt="OS2-Zero : dossier Configuration du système avec l'objet Température et voltage" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CAPTEURS_DOSSIER.png" />

## Nouveau (demande 165) : objets Date et heure et Configuration des unités

Le dossier <b>Configuration du système</b> n'avait ni l'objet « Date et heure » (l'horloge système de Warp) ni « Configuration des unités » (Device Driver Install). Il a maintenant les deux, avec leurs icônes dessinées en GPI : <b>Date et heure</b> (une page de calendrier à bandeau rouge et une petite horloge ronde), placé après Langue, et <b>Configuration des unités</b> (une disquette, une flèche rouge et une carte verte, <code>C:\DDINSTAL.EXE</code>, affiché seulement si le fichier existe), placé après le Gestionnaire de périphériques. Pays reste le dernier objet. Leurs noms, les onglets et les textes du carnet sont traduits dans les quatorze langues de <code>TOOLS/MKSHELTX.PY</code> (les trente-deux autres langues les montrent en anglais tant que <code>TOOLS/TRAD/*.TXT</code> ne les a pas).

<img width="640" height="480" alt="OS2-Zero : dossier Configuration du système avec les objets Date et heure et Configuration des unités" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CONFIG_SYSTEME_165.png" />

<b>Date et heure</b> ouvre le carnet « Date et heure - Paramètres » de PMSHELL (reliure à spirale et onglets, comme Souris, Clavier et Pays). C'est un carnet du bureau et non un programme à part : c'est un objet de réglage du système comme les autres carnets de Configuration du système, il n'ajoute pas d'EXE, garde exactement la même apparence (pages, boutons Annuler, Par défaut, Aide) et profite de la minuterie du carnet pour suivre l'heure. Deux pages :

<ul>
	<li><b>Date/Heure</b> : cases Heures, Minutes, Secondes et Jour, Mois, Année, chacune avec ses flèches (clic sur une flèche, ou clic sur une case puis Haut et Bas ; Gauche et Droite changent de case), et la date en toutes lettres (« jeudi 24 décembre 2026 », jour de la semaine calculé). Tant qu'on n'a rien changé, les cases suivent l'horloge du système ; dès qu'une valeur change, les cases s'arrêtent et passent en rouge (« Modifiée : Appliquer pour changer l'heure »). <b>Appliquer</b> donne la date et l'heure au système (<code>DosSetDateTime</code> de DOSCALLS.DLL, puis <code>SetLocalTime</code> du noyau, qui les écrit dans l'horloge CMOS : elles restent après un redémarrage) ; <b>Annuler</b> abandonne les changements et, si l'heure a déjà été appliquée, remet celle d'avant l'ouverture du carnet plus le temps écoulé (« Date et heure d'avant remises. ») ; <b>Par défaut</b> revient à l'heure du système ; <b>Aide</b>. Les années permises sont celles de <code>DosSetDateTime</code> (1980 à 2079).</li>
	<li><b>Affichage</b> : les réglages de l'Horloge du dossier Productivité (fichier <code>C:\HORLOGE.INI</code>) : cadran à aiguilles ou affichage numérique, trotteuse, date, chiffres sur le cadran, secondes, 12 ou 24 heures ; ils sont écrits aussitôt et pris en compte à l'ouverture suivante de l'Horloge (bouton <b>Ouvrir l'Horloge</b>) ; Annuler remet les réglages trouvés à l'ouverture du carnet, Par défaut ceux de l'Horloge.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : carnet Date et heure - Paramètres, page Date/Heure" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DATEHEURE.png" />

<img width="640" height="480" alt="OS2-Zero : carnet Date et heure - Paramètres, page Affichage (réglages de l'Horloge)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DATEHEURE_AFF.png" />

<b>Noyau</b> : <code>SetLocalTime</code> (<code>KERNEL/OS2KRNL.PAS</code>) écrit maintenant aussi le jour de la semaine dans le registre 06h de l'horloge CMOS (calculé par la méthode de Sakamoto), pour que le BIOS et les autres systèmes qui le lisent restent d'accord avec la date donnée.

L'objet Configuration des unités et son programme sont décrits dans [Programmes du dossier Système](Programmes-Système#configuration-des-unités-ddinstalpas-nouveau-demande-165).

Essais (QEMU, CD en direct) : dossier Configuration du système avec les deux nouveaux objets (en français et en anglais : « Date and Time », « Device Driver Install », carnet « Date and Time - Settings », onglets Date/Time et Display, « Thursday 24 December 2026 ») ; carnet Date et heure : heure +2, minute -1, jour +1, année -1 par les flèches, Appliquer (« Date et heure du système changées. ») ; dans une session OS/2 plein écran, <code>DATE</code> et <code>TIME</code> donnent la nouvelle date et la nouvelle heure ; après <code>system_reset</code> de QEMU, elles sont toujours là (horloge CMOS) ; Annuler avant Appliquer (retour à l'heure du système), Appliquer puis Annuler (heure d'avant remise) ; page Affichage : affichage numérique et 12 heures choisis, Ouvrir l'Horloge l'ouvre en affichage numérique « 02:12 PM », Par défaut et Annuler remettent les cases. Il n'y a pas d'horloge dans une barre du bureau d'OS2-Zero (seul le LaunchPad est en bas de l'écran) : la vérification s'est faite par <code>DATE</code>, <code>TIME</code> et l'Horloge.

## PMSHELL /? : aide en texte (corrigé, demande 211)

<b>Corrigé (demande 211).</b> Tapé à l'invite de commandes, <code>PMSHELL /?</code> ouvrait le bureau au lieu de donner les paramètres de la commande. PMSHELL lit maintenant sa ligne de commande avant d'ouvrir Presentation Manager : <code>/?</code> (ou <code>-?</code>, <code>/H</code>, <code>/AIDE</code>, <code>/HELP</code>) affiche l'aide en texte dans la session qui l'a lancé, puis rend l'invite. L'aide donne la syntaxe (<code>PMSHELL [/?]</code> : sans paramètre, le bureau s'ouvre), les lignes de CONFIG.SYS qui lancent le bureau (<code>PROTSHELL=C:\PMSHELL.EXE</code>, relancé à sa fin par le noyau, et <code>SET RUNWORKPLACE=C:\PMSHELL.EXE</code>), les réglages lus au démarrage (<code>SET LANGUAGE=</code>, <code>SET PMRESOLUTION=</code> si OS2.INI n'a pas de résolution, <code>STARTUP.CMD</code>, le dossier <code>C:\DESKTOP</code> ou <code>D:\DESKTOP</code>) et rappelle que Ctrl+Alt+Suppr ouvre la boîte Sécurité. Un paramètre inconnu est refusé de la même façon (<code>PMSHELL : paramètre inconnu : /x (PMSHELL /? pour l'aide).</code>, code de retour 1), sans ouvrir le bureau. Le bureau du démarrage n'est pas touché : le noyau lance le PROTSHELL sans paramètre.

PMSHELL entre aussi dans la liste des commandes externes de <code>HELP</code> (CMD.EXE : « Bureau de Presentation Manager (Workplace Shell) ») et <code>HELP PMSHELL</code> donne la même aide que <code>PMSHELL /?</code>.

Essais (QEMU, CD en direct, invite de commandes plein écran) : <code>pmshell /?</code> affiche l'aide et l'invite <code>[C:\]</code> revient, en mode texte ; <code>pmshell /x</code> affiche le refus ; <code>help pmshell</code> affiche l'aide ; le bureau démarre normalement.

<img width="720" height="400" alt="PMSHELL /? dans une session OS/2 plein écran" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PMSHELL_AIDE.png" />

## Dossiers : programmes Linux (ELF) (nouveau, demande 230)

Dans un dossier du bureau qui montre un répertoire (Lecteurs → Lecteur C → un répertoire), un fichier sans extension dont les premiers octets sont <code>7Fh 'ELF'</code> (programme Linux, ex. les commandes BINLINUX de DEV-COOLS) a maintenant l'icône d'un programme (objet <code>OB_ELFPRG</code>, rangé avec les programmes) au lieu de celle d'un fichier de données. Un double clic l'exécute dans une <b>fenêtre OS/2</b> (<code>CMD /C programme &amp; PAUSE</code> : la fenêtre reste ouverte à la fin), dans son répertoire. Le chargeur du noyau le confie à la couche Linux ELFRUN.EXE (voir <a href="Compatibilité-et-virtualisation#programmes-linux-elf--couche-elfrun-nouveau">Programmes Linux (ELF)</a>).

<img width="640" height="480" alt="Dossier C:\LINUX du bureau : programmes Linux avec l'icône de programme" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ELF_DOSSIER.png" />

Essai (QEMU) : Lecteurs → Lecteur C → LINUX, double clic sur ARGS (programme Free Pascal qui affiche ses arguments) : fenêtre « ARGS », <code>0 [/LINUX/ARGS]</code>, « Presse une touche pour continuer... ».

## Dossiers : programmes macOS (Mach-O) (nouveau, demande 240)

Dans un dossier du bureau qui montre un répertoire, un fichier sans extension qui est un programme macOS (Mach-O 64 bits x86-64 ou arm64, ou fichier universel) a aussi l'icône d'un programme (même objet que les programmes Linux, <code>OB_ELFPRG</code>). Un double clic ou Entrée l'exécute dans une fenêtre OS/2 à son nom (la couche macOS MACHORUN est lancée par le noyau ; voir <a href="Compatibilité-et-virtualisation#programmes-macos-mach-o-64-bits-x86-64-et-arm64--couche-machorun-nouveau">Programmes macOS (Mach-O)</a>), qui reste ouverte à la fin (« Presse une touche pour continuer... »).

<img width="640" height="480" alt="Dossier C:\MACTEST du bureau : programmes macOS avec l'icône de programme" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MACHO_DOSSIER.png" />

<img width="640" height="480" alt="BONJOURA, programme macOS arm64 lancé du dossier" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MACHO_ARM64_DOSSIER.png" />

Essai (QEMU) : Lecteurs → Lecteur C → MACTEST (touche M), Entrée sur BONJOURA (programme arm64) : fenêtre « BONJOURA », « Processeur : MACHORUN arm64 (interprete) », « Presse une touche pour continuer... ».

## Configuration du système : objet Imprimante (nouveau, demande 336)

Le dossier <b>Configuration du système</b> (Système OS2-Zero → Configuration du système) n'avait pas d'objet pour l'imprimante : la file d'attente n'était accessible que par le grand bouton Imprimante du LaunchPad. Il a maintenant un objet <b>Imprimante</b>, placé avant Pays (qui reste le dernier objet), avec son icône dessinée en GPI : une imprimante grise vue de face, une feuille blanche lignée qui entre par le haut, une fente noire, un voyant vert et une feuille imprimée (lignes bleues) qui sort devant. Il n'est affiché que si <code>C:\LAUNCHPD.EXE</code> existe. Son nom est traduit comme les autres objets (table de <code>TOOLS/MKSHELTX.PY</code> : Printer, Drucker, Impresora...).

<img width="640" height="480" alt="OS2-Zero : dossier Configuration du système avec l'objet Imprimante" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SETUP_IMPRIMANTE.png" />

Un double clic ouvre la fenêtre <b>Imprimante - file d'attente</b> du LaunchPad (travaux du spouleur PMSPL.DLL, boutons Imprimer..., Annuler le travail, Actualiser et Pilote... pour le modèle et le port, voir <a href="#launchpad-launchpadpas">LaunchPad</a>) :

<img width="640" height="480" alt="OS2-Zero : fenêtre Imprimante - file d'attente ouverte par l'objet Imprimante de Configuration du système" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SETUP_IMPRIMANTE_FILE.png" />

Fonctionnement : l'objet (<code>OB_PRINTER</code>, icône <code>IC_PRINTER</code> de <code>PMSHELL.PAS</code>) lance <code>LAUNCHPD.EXE /IMPRIMANTE</code>. Ce mode du LaunchPad ne crée pas de deuxième barre : s'il trouve la barre déjà ouverte (fenêtre de classe <code>LPBar</code> dont le numéro est gardé dans OS2.INI, application LAUNCHPAD, clef HWND), il lui envoie le message <code>WM_USER + 4</code> (la barre ouvre sa fenêtre Imprimante, ou la ramène au premier plan si elle est déjà ouverte) et se termine aussitôt ; sinon, il ouvre seul la fenêtre Imprimante et se termine quand elle est fermée.

Essai (QEMU, CD en direct, bureau en français) : Système OS2-Zero → Configuration du système : l'objet Imprimante et son icône sont entre Gestion de l'alimentation et Pays ; double clic sur Imprimante : la fenêtre « Imprimante - file d'attente » s'ouvre (« IBM Null (LPT1) - Aucun travail en attente. »), avec la barre du LaunchPad ouverte (message envoyé à la barre). Le cas sans barre du LaunchPad (fenêtre ouverte par <code>LAUNCHPD /IMPRIMANTE</code> lui-même) n'a pas été essayé dans QEMU.

## Configuration du système : objet Apparence / thème (nouveau, demande 397)

Le dossier <b>Configuration du système</b> (Système OS2-Zero → Configuration du système) a un nouvel objet, <b>Apparence / thème</b>, placé après Couleurs du bureau, avec son icône dessinée en GPI : une petite fenêtre partagée en quatre bandes (titre bleu foncé et fond gris du mode classique, noir du mode sombre, bleu et blanc de Luna, rouge de Diablo) et un pinceau à la touffe rouge. Il choisit l'apparence de <b>tout le système</b> : cadres, barres de titre actives et inactives, menus, boutons, cases à cocher, boutons radio, champs de saisie, listes, barres de défilement et fonds des dialogues de tous les programmes.

<table>
	<tr><th>Thème</th><th>Apparence</th></tr>
	<tr><td><b>Mode classique</b> (par défaut)</td><td>L'apparence d'OS/2 Warp : boîtes de dialogue grises, reliefs gris, titre actif bleu foncé. C'est le dessin d'avant la demande, <b>au pel près</b>.</td></tr>
	<tr><td><b>Mode sombre</b> (Dark Mode)</td><td>Fonds noirs et gris très foncés, texte clair, reliefs gris foncé, choix en bleu ; bureau noir.</td></tr>
	<tr><td><b>Mode Luna</b> (façon Windows XP)</td><td>Barre de titre bleue en dégradé, titre à gauche en gras, coins arrondis, boutons de réduction et d'agrandissement bleus arrondis et bouton de fermeture rouge (ajouté aux cadres qui ont des boutons de réduction), boutons en dégradé blanc et beige à bord bleu, menus et dialogues beige clair ; bureau bleu.</td></tr>
	<tr><td><b>Mode Diablo</b></td><td>Rouge et noir : titres rouges en dégradé, menus rouge sombre au texte jaune, champs et listes noirs, choix en rouge ; bureau rouge foncé.</td></tr>
</table>

Le carnet <b>Apparence / thème - Paramètres</b> (une page, Thème) a les quatre boutons radio, un <b>aperçu</b> dessiné (une petite fenêtre sur le bureau avec sa barre de titre et ses boutons, un menu, une étiquette, un champ, une sélection et un bouton, aux couleurs du thème choisi, redessiné à chaque clic) et les boutons <b>Appliquer</b>, <b>Annuler</b> (rend le thème d'avant l'ouverture du carnet), <b>Par défaut</b> (mode classique) et <b>Aide</b>. Une ligne dit si l'écran montre les nuances du thème (256 couleurs ou plus) ou les couleurs proches du VGA (16 couleurs).

<img width="640" height="480" alt="OS2-Zero : carnet Apparence / thème, aperçu du mode Luna, fenêtres encore en mode classique" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/THEME_CARNET.png" />

Appliquer change le thème <b>tout de suite</b>, sans redémarrer : PMWIN redessine tout l'écran et envoie WM_SYSCOLORCHANGE à toutes les fenêtres. Le choix est gardé dans OS2.INI (application PMSHELL, clé <code>THEME</code> : 0 classique, 1 sombre, 2 Luna, 3 Diablo) et rétabli par le bureau à chaque démarrage, juste après la création de sa file de messages. Le bureau prend la couleur du thème (noir, bleu, rouge foncé) ; la couleur choisie dans Couleurs du bureau pour le mode classique est gardée (clé <code>COULEUR_CLASSIQUE</code>) et revient avec le mode classique.

<img width="640" height="480" alt="OS2-Zero en mode sombre : Bloc-notes et son menu Fichier sur le bureau noir" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/THEME_SOMBRE.png" />

<img width="640" height="480" alt="OS2-Zero en mode Luna : Bloc-notes, titre bleu en dégradé, boutons arrondis et bouton de fermeture rouge" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/THEME_LUNA.png" />

<img width="640" height="480" alt="OS2-Zero en mode Diablo : Bloc-notes et son menu Fichier en rouge et noir" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/THEME_DIABLO.png" />

<img width="640" height="480" alt="OS2-Zero en mode classique : Bloc-notes et son menu Fichier, dessin identique à celui d'avant les thèmes" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/THEME_CLASSIQUE.png" />

<img width="640" height="480" alt="OS2-Zero en mode Diablo : bureau rouge foncé, dossiers Système OS2-Zero et Configuration du système avec l'objet Apparence / thème" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/THEME_DIABLO_BUREAU.png" />

Essais (QEMU) : sur le CD en direct, chaque thème appliqué par le carnet (un démarrage par thème : aperçu redessiné à chaque bouton radio, bureau et fenêtres ouvertes redessinés aussitôt) ; sur un disque dur (image faite par MIGTOOLS) : mode Diablo appliqué, redémarrage de la machine, le bureau revient en mode Diablo (bureau rouge foncé, dossiers rouges) ; puis Luna et Appliquer, Annuler (retour à Diablo), Par défaut (retour au mode classique et au bureau cyan) et Aide.

Le thème est fait dans PMWIN (voir [Thèmes de l'apparence](Presentation-Manager#thèmes-de-lapparence--classique-sombre-luna-diablo-nouveau-demande-397)) : le bureau appelle seulement <code>WinSetTheme</code> et <code>WinQueryTheme</code>. Le contenu des fenêtres que les programmes dessinent eux-mêmes (zone cliente du Bloc-notes, pages grises des carnets du bureau, dessin des jeux) n'est pas touché ; les contrôles d'un programme qui en a fixé le fond (PP_BACKGROUNDCOLOR) gardent ce fond, comme les étiquettes grises du dialogue Ouvrir du Bloc-notes.

<b>Corrigé en passant</b> : une couleur du bureau dont la valeur RVB va de 0 à 255 était prise par WinFillRect pour un index de couleur : Noir donnait un bureau gris clair (index 0, CLR_BACKGROUND) et Bleu un bureau noir (valeur 255 prise pour un index de la table logique des couleurs), vus dans QEMU ; Bleu foncé (valeur 128) passait par le même chemin. Ces couleurs sont maintenant marquées comme RVB directes (<code>DeskRgb</code> de PMSHELL.PAS).

Limites : le nom de l'objet n'est pas encore traduit dans les autres langues du bureau ; les pages des carnets du bureau restent grises, et les cases à cocher et boutons radio posés dessus prennent les couleurs du thème ; le fond du bureau reste une des 16 couleurs du VGA.
