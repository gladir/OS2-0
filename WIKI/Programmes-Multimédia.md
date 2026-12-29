Le dossier **Multimédia** regroupe les applications du son et de la vidéo. Les pilotes et bibliothèques (MDM.DLL, cartes son, OpenGL, manettes, caméras) sont décrits dans [Matériel et multimédia](Matériel-et-multimédia).

**Sur cette page :**

- [Lecteur MP3 (MP3PLAY.PAS)](#lecteur-mp3-mp3playpas)
- [Notator for OS2-Zero (NOTATOR.PAS)](#notator-for-os2-zero-notatorpas)
- [Zero Scream Tracker (ST.PAS)](#zero-scream-tracker-stpas)
- [Convertisseur de format vidéo (APPS/ANYMP4.PAS)](#convertisseur-de-format-vidéo-appsanymp4pas)
- [Visionneuse vidéo (APPS/VIDPLAY.PAS)](#visionneuse-vidéo-appsvidplaypas)
  - [Nouveau (demande 304) : optimisations d'OS2PC et mode /BENCH](#nouveau-demande-304--optimisations-dos2pc-et-mode-bench)
  - [Corrigé (demande 319) : taches de couleur sur les vidéos H.264](#corrigé-demande-319--taches-de-couleur-sur-les-vidéos-h264)
- [Compteur de décibels (DBMETER.PAS)](#compteur-de-décibels-dbmeterpas)
- [Graveur CD/DVD (GRAVEUR.PAS)](#graveur-cddvd-graveurpas)
- [Téléviseur (TV.PAS)](#téléviseur-tvpas)
  - [Nouveau (demande 306) : canal 0.2 Météo](#nouveau-demande-306--canal-02-météo)

## Lecteur MP3 (MP3PLAY.PAS)


Le <b>Lecteur MP3</b> du dossier <b>Multimédia</b> joue les fichiers MP3 (MPEG-1, 2 et 2.5 Layer III, débit fixe ou variable, mono ou stéréo, 8 000 à 48 000 Hz) dans l'apparence des appareils multimédias de Warp, avec les menus déroulants habituels : afficheur noir (temps en chiffres à sept segments, titre défilant, débit, fréquence, stéréo, numéro du morceau, analyseur de spectre, voyants ÉGAL, ALÉA, RÉP), barre de position, boutons début, recul, lecture, pause, arrêt, avance, fin et éjection (ouvrir), volume, balance, aléatoire et répéter, et un carnet à deux onglets : <b>Liste de lecture</b> et <b>Égaliseur</b>. Tout est dans un seul fichier source, <b>MP3PLAY.PAS</b>, compilé par OS2PC : le décodeur vient de <code>PLAYMP3.PAS</code> (dépôt MP3-Player-0 : décodeur procédural sans bibliothèque externe ; tables Huffman et fenêtre de synthèse de PDMP3, domaine public ; tables de bandes et facteurs LSF de minimp3, CC0), accéléré pour le temps réel (table |x|^(4/3), synthèse polyphase et IMDCT par symétrie, anneau de synthèse, sous-bandes nulles sautées). Le son passe par MDM.DLL et le pilote de la carte son.

<img width="640" height="480" alt="Lecteur MP3 : lecture d'AURORE.MP3, liste de lecture et analyseur de spectre" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MP3PLAY.png" />

<table>
	<tr><th>Fonction</th><th>Détails</th></tr>
	<tr><td>Liste de lecture</td><td>Ajouter des fichiers ou un dossier entier, retirer, effacer, monter, descendre, trier (titre ou nom de fichier), mélanger ; double clic ou Entrée : jouer ; durée de chaque morceau (en-tête Xing/Info ou débit) et durée totale. Titre et artiste des étiquettes ID3 v1 et v2.2 à v2.4 (Latin-1, UTF-16, UTF-8). Listes M3U (ouvrir, enregistrer). La liste n'a pas de taille maximale. Elle est gardée d'une fois à l'autre (MP3PLAY.M3U dans le dossier du programme) avec le volume, la balance, l'égaliseur et les options (MP3PLAY.INI) ; au premier lancement, elle contient les MP3 du dossier du programme.</td></tr>
	<tr><td>Égaliseur</td><td>10 bandes (60 Hz à 16 kHz) et préamplification, de −12 à +12 dB, et 12 préréglages (Normal, Classique, Club, Danse, Basses, Aigus, Basses et aigus, Rock, Pop, Jazz, Voix, Salle de concert). Il agit sur les 576 raies de fréquence de chaque granule avant la synthèse ; le spectre affiché est celui du son en train d'être joué.</td></tr>
	<tr><td>Menus</td><td>Fichier (ouvrir, ajouter des fichiers ou un dossier, ouvrir et enregistrer une liste M3U, informations sur le morceau, quitter), Lecture (lecture/pause, arrêt, précédent, suivant, reculer et avancer de 5 s, aléatoire, répéter la liste ou le morceau), Liste (jouer la sélection, retirer, effacer, monter, descendre, trier, mélanger), Égaliseur (actif, préréglages), Affichage (onglet, temps écoulé ou restant, spectre), Aide.</td></tr>
	<tr><td>Clavier</td><td>Espace lecture/pause, S arrêt, ← et → (5 s), Pg préc. et Pg suiv. (morceau), + et − (volume), ↑ et ↓ (sélection), Entrée (jouer la sélection), Suppr (retirer), Ctrl+O (ouvrir), Ctrl+A (ajouter), F1 (aide).</td></tr>
	<tr><td>Ligne de commande</td><td><code>MP3PLAY [fichier.MP3 ... | liste.M3U] [/NOSAVE]</code> : les morceaux donnés sont joués tout de suite ; sans paramètre, la liste de la dernière fois. Un <code>.MP3</code> ou un <code>.M3U</code> ouvert depuis un dossier du bureau s'ouvre dans le Lecteur MP3.</td></tr>
</table>

<img width="640" height="480" alt="Lecteur MP3 : page Égaliseur (préréglage Rock)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MP3PLAYEQ.png" />

Un fil d'exécution décode le MP3 en avance dans un anneau de 3 secondes que MDM.DLL joue en flux : <code>MDMSTREAM</code> (ordinal 109) donne l'anneau et le format, <code>MDMFEED</code> (ordinal 110) annonce le nombre d'octets écrits et rend la position jouée ; si le décodeur prend du retard, MDM joue du silence sans avancer. Un programme de Presentation Manager n'étant pas préempté, le fil du décodeur cède le processeur après chaque trame par <code>DosSleep(0)</code>, qui passe maintenant la main aux autres fils (KDelay(0) du noyau) : la fenêtre reste active pendant la lecture. Le morceau d'exemple <b>AURORE.MP3</b> de <b>IMAGE/MUSIQUE</b> (« Aurore sur Warp », 28 s, 128 kbit/s) est une composition originale synthétisée.

## Notator for OS2-Zero (NOTATOR.PAS)


<b>Notator for OS2-Zero</b> est le portage pour Presentation Manager de <code>NOTATOR.PAS</code> du dépôt OFFICE-0, un clone du séquenceur MIDI et éditeur de partition <i>Notator SL</i> (Turbo Pascal 7 et Free Pascal : BGI en 640 × 480, souris de l'interruption 33h, haut-parleur, MPU-401 ou synthétiseur de Windows). On le lance par l'objet <b>Notator for OS2-Zero</b> du dossier <b>Multimédia</b>, ou à l'invite : <code>NOTATOR [fichier.SON | fichier.MID] [/PLAY]</code> ; il s'ouvre (seul ou avec un morceau) sur l'édition de partition (F1 : page d'arrangement). Les exemples d'OFFICE-0 (<code>SAMPLES/NOTATOR</code>) sont fournis dans <b>IMAGE/NOTATOR</b> et copiés à la racine du CD-ROM et du disque : <code>BLUES_C</code>, <code>CANON_RE</code>, <code>FREREJAC</code> (<code>FRERE_JACQUES</code>, nom 8.3), <code>GROOVES</code>, <code>ODE_JOIE</code> et <code>TWINKLE</code>, chacun en <code>.SON</code> et en <code>.MID</code>, avec <code>NOTATOR.TXT</code>.

<img width="640" height="480" alt="Notator for OS2-Zero : page d'arrangement de BLUES_C.SON pendant la lecture" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NOTATOR.png" />

Toutes les fonctions de la version DOS sont conservées : page d'arrangement (4 chaînes de 99 patterns de 16 pistes, paramètres de piste, boutons DROP, PUNCH, SOLO, MUTE, CYCLE…), partition (clés, armures, ligatures, triolets, silences, paroles, palette de 14 symboles, hyper-éditeur de vélocité ou de contrôleurs), matrice (piano roll), liste d'événements avec filtres, quantification et groove adaptatif, transposition, vélocité, longueurs, copie de pistes, de patterns et de mesures, insertion et suppression de mesures, annulation, presse-papiers, enregistrement au clavier d'ordinateur (Z..M et Q..P), métronome, décompte, boucle entre locators, punch, morceau de démonstration, fichiers <code>.SON</code> et MIDI standard (lecture et écriture), impression de la partition et copie d'écran PBM, options dans <code>NOTATOR.OPT</code>, trois langues (<code>LANGUAGE=EN</code>, FR ou GR).

<img width="640" height="480" alt="Notator for OS2-Zero : partition d'ODE_JOIE.SON avec les paroles (F2)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NOTATOR_PARTITION.png" />

<table>
	<tr><th>Version DOS</th><th>Notator for OS2-Zero</th></tr>
	<tr><td>Écran BGI de 640 × 480 en 16 couleurs</td><td>Image de 640 × 480 en mémoire (un octet par point, couleurs du BGI) montrée dans la zone client par <code>GpiDrawBits</code>, seulement pour les zones modifiées ; les routines de Graph utilisées (Line, Rectangle, Bar, FillPoly, Ellipse, FillEllipse, Arc, PutPixel, GetPixel, OutTextXY avec la police 8 × 8, styles de trait et de remplissage, SetWriteMode) sont écrites dans le programme.</td></tr>
	<tr><td>Barre de menus et barre de titre GEM dessinées (lignes 0 à 33)</td><td>Barre de titre (nom du morceau, <code>*</code> s'il est modifié) et barre de menus de PM construites à partir des tables de menus d'origine (mêmes commandes, raccourcis affichés, coches et éléments grisés mis à jour par WM_INITMENU) ; F12 ouvre la barre de menus, F10 reste la touche de NOTATOR (valeur de note) ; la fermeture de la fenêtre passe par Quitter.</td></tr>
	<tr><td>Boîtes de dialogue noir et blanc</td><td>Style d'OS/2 : fond gris, barre de titre bleue avec menu système, boutons et champs en relief ; les confirmations sont des <code>WinMessageBox</code>. L'aide (F11) n'est plus tronquée à 255 caractères.</td></tr>
	<tr><td>KeyPressed, ReadKey, souris de l'Int 33h</td><td>File d'événements remplie par la procédure de fenêtre (WM_CHAR traduit en codes du BIOS, boutons et déplacements de la souris, commandes des menus) ; quand rien n'attend, le moteur avance (lecture, enregistrement, métronome) et le programme rend la main quelques millisecondes.</td></tr>
	<tr><td>Haut-parleur, MPU-401, synthétiseur waveOut de Windows</td><td>Le synthétiseur logiciel (ondes, enveloppes, sons de batterie) est joué par <b>MDM.DLL</b> sur la carte son (Sound Blaster 16, AC'97, ES1370) : un flux de 20 s (44 100 Hz, 16 bits, stéréo) rempli juste devant la position de lecture ; menu MIDI → Sortie MIDI : carte son, MPU-401 (réservé à la version DOS) ou aucune.</td></tr>
	<tr><td>Fichiers <code>.SON</code> écrits avec BlockWrite des enregistrements</td><td>Même disposition, octet par octet (OS2PC range les <code>String[n]</code> sur 256 octets) : un morceau enregistré par OS/2-0 est identique à celui de la version DOS.</td></tr>
	<tr><td>Cellule FREE : MemAvail</td><td>Mémoire libre du système en Ko (DosQuerySysInfo).</td></tr>
</table>

<img width="640" height="480" alt="Notator for OS2-Zero : vue Matrice (F3) et menu Fonctions de la barre de menus de PM" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NOTATOR_MENU.png" />

Le portage a aussi fait apparaître deux pièges d'OS2PC : une variable locale qui porte le nom d'une procédure (<code>Info</code>) donne, avec <code>@</code>, l'adresse de la procédure (MDM.DLL écrivait alors le nom de la carte son par-dessus son code) ; et les fonctions locales qui lisent les variables de la procédure englobante (<code>SlotOf</code> de LoadMidi, <code>Sc</code> de CmdResolution, <code>Fl</code> de LoadOptions) sont sorties au niveau du programme.

Les fichiers <code>.SON</code> et <code>.MID</code> s'ouvrent dans Notator depuis l'Explorateur OS2-Zero et depuis les dossiers du bureau (icône de Notator). Sous VirtualBox, Notator pouvait s'arrêter (SYS3175) pendant la lecture : <b>MDM.DLL</b> alimentait le flux depuis deux fils à la fois, son propre fil et celui du programme qui demande la position (<code>MdmPosition</code>), sans exclusion ; deux remplissages simultanés de l'anneau de la carte pouvaient écrire au-delà de sa fin. Un verrou (<code>XCHG</code> atomique) les sépare maintenant. L'assembleur intégré d'OS2PC ne codait <code>XCHG</code> qu'entre deux registres et omettait sans message <code>XCHG reg,[mem]</code> : il produit maintenant l'instruction (87h /r) dans les deux sens. Notator s'ouvre maintenant sur l'édition de partition ; pendant la lecture dans cette vue, les cases de position (en haut) et la tête de lecture étaient recopiées à l'écran en un seul rectangle, presque tout l'écran à chaque double croche, et le son se hachait : elles sont envoyées séparément, le synthétiseur est aussi alimenté pendant les longs dessins, et il calcule 200 ms d'avance au lieu de 50.

## Zero Scream Tracker (ST.PAS)


<b>Zero Scream Tracker</b> (demande 175) est un lecteur et un éditeur de modules de musique <b>.STM</b> et <b>.MOD</b> en mode texte (80 × 25), à la façon de <i>Scream Tracker 2.2</i>, le tracker de MS-DOS : bandeau rouge en haut (Octave, Sample, Volume, Tempo, Morceau ; Pattern, Ordre, Canal, GVolume, canaux actifs « Chan.on »), barre de menus bleue (<b>Fichier</b>, <b>Jouer</b>, <b>Edition</b>, <b>Autres</b>, <b>Patterns</b>, <b>Samples</b>, <b>Bibliothèque</b>, F10=AIDE) avec ses menus déroulants, éditeur de patterns, écran de lecture à vumètres et ligne d'état (Boucle, Ordre, Pattern, Ligne, Joué %). C'est une réalisation propre à OS2-Zero, en français : aucun texte, police, module ni échantillon ne vient du logiciel d'origine. Tout est dans un seul fichier, <b>ST.PAS</b> (à la racine, compilé avec les commandes). On le lance par l'objet <b>Zero Scream Tracker</b> du dossier <b>Multimédia</b> (dans une fenêtre OS/2, comme Zero 1-2-3 ou Edit) ou par la commande <code>ST</code> (plein écran depuis l'invite de commandes OS/2). Sans fichier, il se place dans <code>C:\ST</code>, où sont ses modules d'exemple.

<img width="640" height="480" alt="Dossier Multimédia : l'objet Zero Scream Tracker" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ST_MULTIMEDIA.png" />

<img width="640" height="480" alt="Zero Scream Tracker : éditeur de patterns d'ETOILES.MOD pendant la lecture, menu Edition ouvert" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ST_PATTERNS.png" />

<table>
	<tr><th>Partie</th><th>Détails</th></tr>
	<tr><td>Formats</td><td><b>.STM</b> (Scream Tracker 2 : 4 canaux, 31 instruments, effets A à J, colonne de volume, tempo de ST2 où le chiffre haut de <code>Axx</code> donne la vitesse) et <b>.MOD</b> (M.K., M!K!, FLT4, FLT8, 2CHN à 8CHN, CD81, OKTA, ancien format à 15 instruments sans signature). Le fichier est lu en entier (6 Mo au plus) et chaque lecture est vérifiée : un module tronqué, corrompu ou sans échantillon est chargé avec un message qui dit ce qui manque, un fichier quelconque est refusé, rien ne plante.</td></tr>
	<tr><td>Lecteur</td><td>Séquenceur à la ProTracker (vitesse et BPM, arpège, glissements, porte de ton, vibrato, trémolo, glissement de volume, décalage, saut, coupure de pattern, effets Exx : glissements fins, boucle de pattern, redéclenchement, coupure et retard de note, retard de pattern, finetune, formes d'onde) et à la Scream Tracker 2 pour un .STM (tremor, tempo ST2). Mixage en entiers, interpolation linéaire en mode haute qualité (touche <b>H</b>), stéréo de l'Amiga (canaux 1 et 4 à gauche, 2 et 3 à droite) avec séparation réglable (Autres → Séparation stéréo), 16 bits à 44,1 kHz ou 22 kHz.</td></tr>
	<tr><td>Son</td><td>Flux de <b>MDM.DLL</b> (<code>MDMSTREAM</code>, <code>MDMFEED</code>) : un fil d'exécution séparé mixe la musique 300 ms en avance (100 ms pour une note jouée au clavier) dans un anneau d'une seconde ; c'est le seul à parler à MDM.DLL, l'écran lui envoie ses demandes (jouer, arrêter, note). La musique continue pendant l'édition, les menus et les boîtes de dialogue. Sans carte son, la lecture est muette mais la position avance à l'horloge et l'affichage suit.</td></tr>
	<tr><td>Éditeur de patterns</td><td>64 lignes, 4 canaux visibles (jusqu'à 8 pour un .MOD), cellules <code>note instrument volume effet</code> (<code>C-2 01 64 A0F</code>) ; notes par la position des touches (rangées <code>Z S X D C V…</code> et <code>Q 2 W 3 E R…</code>, octave courante et suivante), <code>1</code> coupure de note, Suppr, Inser et Retour arrière (ligne du canal), Tab, Ctrl+flèches (sample et octave), + et − du pavé (pattern). Blocs : Alt+D début, Alt+T fin, Alt+L pattern, Alt+K canal, Alt+C copier, Alt+Z effacer, Alt+I coller, Alt+O coller par-dessus, Alt+Q / Alt+R demi-ton, Alt+N / Alt+V instrument et volume courants, Alt+U démarquer (lettres changées par la demande 204, voir plus bas). Liste des ordres à droite (▶ : ordre joué).</td></tr>
	<tr><td>Écrans</td><td>F2 patterns, F3 samples (nom, longueur, boucle, volume, C2SPD ou finetune ; Ctrl+L charge un <code>.WAV</code> 8 ou 16 bits mono ou stéréo, un <code>.SMP</code> ou un fichier brut ; les touches de notes font entendre le sample), F4 ordres, F9 bibliothèque (modules du répertoire avec leur titre, répertoires, unités), F1 aide. F5 joue le morceau, F6 le pattern, F7 depuis la ligne, F8 arrête ; Échap ou Alt seul ouvre la barre de menus (la musique continue) ; Alt + la lettre en surbrillance ouvre directement le menu (Alt+F Fichier, Alt+J Jouer, Alt+E Edition, Alt+A Autres, Alt+P Patterns, Alt+S Samples, Alt+B Bibliothèque).</td></tr>
	<tr><td>Fichiers</td><td>Enregistrer en .STM (2.21, 4 canaux, 64 patterns) ou en .MOD (M.K., 6CHN, 8CHN) : les effets sont convertis d'un format à l'autre, ceux qui n'ont pas d'équivalent sont comptés et signalés ; Autres → Convertir STM / MOD change le morceau en mémoire.</td></tr>
	<tr><td>Souris</td><td>En plein écran (MOUCALLS, flèche dessinée en inversant la cellule) et dans une fenêtre OS/2 (console de PMVIOP.DLL) : menus, cellule de l'éditeur, ordres, samples, bibliothèque (double clic), canaux actifs du bandeau, molette.</td></tr>
	<tr><td>Ligne de commande</td><td><code>ST [fichier.MOD | fichier.STM]</code> (le module est chargé et joué), <code>ST /PLAY fichier</code> (lecture en mode texte simple, jusqu'à la fin du morceau ou Échap), <code>ST /WAV fichier sortie.WAV</code> (rendu dans un fichier WAV), <code>ST /TEST</code> (essais sur COM1), <code>ST /?</code>.</td></tr>
</table>

<img width="640" height="480" alt="Zero Scream Tracker : écran de lecture de HORIZON.MOD (8 canaux), vumètres et samples joués" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ST_LECTURE.png" />

<img width="640" height="480" alt="Zero Scream Tracker : liste des samples d'ETOILES.MOD" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ST_SAMPLES.png" />

<img width="640" height="480" alt="Zero Scream Tracker : éditeur de patterns, bloc marqué dans le canal 4" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ST_EDITEUR.png" />

<img width="720" height="400" alt="Zero Scream Tracker en plein écran (CASCADE.STM), barre de menus ouverte par Alt" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ST_PLEINECRAN.png" />

Les modules d'exemple de <code>C:\ST</code> sont des compositions originales dont les samples sont synthétisés (dents de scie, carrés, orgue, cordes pincées de Karplus-Strong, grosse caisse, caisse claire, charleston, cloche), écrits par l'outil hôte <code>TOOLS/MKMODS.PY</code> (Python 3, sans bibliothèque) : <b>ETOILES.MOD</b> (M.K., 4 canaux, 67 s), <b>CASCADE.STM</b> (Scream Tracker 2, 36 s), <b>HORIZON.MOD</b> (8CHN, 47 s, boucle de pattern E6x) et <b>RETRO.MOD</b> (ancien format à 15 instruments, 26 s). Un <code>.STM</code>, ou un <code>.MOD</code> qui est un module de musique (et non un source Modula-2, reconnu à ses octets nuls), porte l'icône de Zero Scream Tracker dans les dossiers du bureau et s'y ouvre (le module est chargé et joué) ; l'Explorateur OS2-Zero fait de même ; Norton Commander ouvre les <code>.STM</code> (et les <code>.MOD</code> si Modula-2 Developer est absent).

<img width="640" height="480" alt="Module de musique ESSAI.MOD sur le disque virtuel D: avec l'icône de Zero Scream Tracker" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ST_MODULE.png" />

<b>Corrigé (demande 204) : Alt + lettre ouvre les menus.</b> Les raccourcis Alt+F (Fichier), Alt+J (Jouer), Alt+E (Edition), Alt+A (Autres), Alt+P (Patterns), Alt+S (Samples) et Alt+B (Bibliothèque) n'ouvraient pas leur menu : Alt+lettre ne servait qu'aux commandes de bloc de l'éditeur de patterns, et seulement dans cet écran. Maintenant, Alt + la lettre en surbrillance d'un titre ouvre ce menu depuis tous les écrans (patterns, ordres, samples, bibliothèque, lecture, aide), et passe d'un menu à l'autre quand la barre est déjà ouverte, comme dans les programmes d'OS/2 ; Alt+X quitte toujours. Les commandes de bloc qui prenaient ces lettres (à la façon de Scream Tracker 2) changent de touche : <b>Alt+D</b> début du bloc (au lieu d'Alt+B), <b>Alt+T</b> fin (au lieu d'Alt+E), <b>Alt+I</b> coller (au lieu d'Alt+P), <b>Alt+N</b> instrument courant (au lieu d'Alt+S), <b>Alt+R</b> retirer un demi-ton (au lieu d'Alt+A) ; Alt+L, Alt+K, Alt+C, Alt+Z, Alt+V, Alt+U, Alt+O et Alt+Q ne changent pas. Le menu Edition, l'aide (F1) et le commentaire de <code>ST.PAS</code> montrent les nouvelles touches. Essais dans QEMU : <code>ST /TEST</code> se termine sans aucun échec, avec un essai nouveau (Alt+F, Alt+B barre ouverte, Alt+S depuis l'écran des samples, Alt+E, Alt+A, Alt+P) ; en plein écran avec les vraies touches : Alt+F ouvre Fichier, Alt+B passe à Bibliothèque, Alt+S ouvre Samples, Alt+E ouvre Edition pendant la lecture (capture de l'éditeur de patterns ci-dessus, refaite).

<img width="640" height="480" alt="Zero Scream Tracker : Alt+B ouvre le menu Bibliothèque" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ST_ALT_BIBLIO.png" />

Essais (QEMU, carte AC97 enregistrée par <code>-audiodev wav</code>) : <code>ST /TEST</code> (chargement et durée des quatre exemples à 0,1 s près des durées de libopenmpt, rendu de 3 s sans écrêtage, enregistrement puis relecture identiques en .MOD et en .STM, conversion STM → MOD, modules tronqués, vides ou quelconques, saisie au clavier, blocs, menus, bibliothèque, lecture par le fil de mixage : 0 échec) ; <code>ST /PLAY</code> d'ETOILES.MOD puis de CASCADE.STM : 67,06 s et 36,14 s de son, sans aucun trou ; dans une fenêtre OS/2 et en plein écran : chargement par la bibliothèque, lecture, menus, édition, samples, aide et ordres pendant la lecture, captures d'écran : aucun trou dans le son ; notes saisies, sample <code>CLOCHE.WAV</code> chargé, module enregistré dans <code>D:\ESSAI.MOD</code>, puis relu identique ; ouverture du module depuis le dossier du lecteur D:.

## Convertisseur de format vidéo (APPS/ANYMP4.PAS)


Le dossier <b>Multimédia</b> contient le <b>Convertisseur de format vidéo</b> (ANYMP4.EXE, icône de deux pellicules reliées par une flèche jaune). C'est le portage pour Presentation Manager d'<b>ANYMP4.PAS</b> du dépôt <b>FFMPEG-0</b>, un convertisseur vidéo, audio et image complet écrit en Pascal, sans bibliothèque externe. <b>Tout</b> le programme d'origine est repris dans un seul fichier, <code>APPS/ANYMP4.PAS</code> (environ 134 000 lignes) : les moteurs (environ 125 000 lignes) sont recopiés tels quels, et l'interface est refaite pour PM avec l'apparence d'OS/2 Warp 3.

<img width="640" height="480" alt="OS2-Zero : le dossier Multimédia avec l'icône du Convertisseur de format vidéo" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ANYMP4_MULTIMEDIA.png" />

<img width="640" height="480" alt="OS2-Zero : le Convertisseur de format vidéo, onglet Convertisseur avec trois fichiers" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ANYMP4_PRINCIPAL.png" />

<ul>
	<li><b>Entrées</b> : MP4, MOV, M4V, 3GP, FLV, AVI, MKV, WebM, TS, M2TS, MTS, MXF, WMV, ASF, MPG, VOB, OGV et flux bruts ; vidéo H.264, HEVC, VP8, VP9, AV1, VP6, ProRes, MPEG-1/2/4, H.263 (Sorenson), VC-1, Theora, MJPEG ; audio MP3, AAC, AC-3, DTS, Vorbis, Opus, WMA, FLAC, WAV, AIFF, VOC, MOD ; images BMP et GIF.</li>
	<li><b>Sorties</b> : MP4, MOV, M4V, 3GP, FLV, AVI, MKV, WebM, TS, M2TS, MXF, WMV, MPG, OGV ; MP3, WAV, AIFF, AU, AAC, M4A, OGG, AC-3, FLAC, WMA ; GIF et BMP. Copie de flux sans perte quand c'est possible (avec découpe), sinon transcodage.</li>
	<li><b>Carnet à cinq onglets</b> (reliure à spirale, comme les carnets d'OS/2) :
	<ul>
		<li><b>Convertisseur</b> : liste des fichiers avec miniature, source, sortie, piste audio et sous-titre ; <b>Modifier</b> (rotation, rognage, effets, filigrane, audio, sous-titre), <b>Couper</b>, <b>Format de sortie</b> (vidéos, audio, appareils, images ; 81 profils, personnalisables), Convertir tout, fusion en un seul fichier ; aperçu vidéo animé en cliquant sur une miniature.</li>
		<li><b>Ripper</b> : DVD (dossier VIDEO_TS ou image ISO/UDF) et Blu-ray (dossier BDMV ou image), titres et chapitres, copie sans réencodage (MPEG-2 PS, M2TS).</li>
		<li><b>MV</b> : diaporama (GIF animé et musique MP3) avec thèmes et transitions.</li>
		<li><b>Collage</b> : 12 modèles, rapports 16:9, 4:3, 1:1 et 9:16, bordure, couleur, exportation BMP ou GIF.</li>
		<li><b>Boîte à outils</b> : 16 outils (compresseur, métadonnées ID3, créateur de GIF, anaglyphe 3D, amélioration, rogneur, fusion, vitesse, inverseur, rotateur, volume, synchronisation audio, couleurs, recadrage, filigrane, extraction de l'audio).</li>
	</ul></li>
	<li><b>Menus d'OS/2</b> : la barre de menus dessinée par l'original est remplacée par une vraie barre de menus de PM (<b>Fichier</b>, <b>Édition</b>, <b>Affichage</b>, <b>Outils</b>, <b>Aide</b>, avec mnémoniques et coches) ; les dialogues sont gris en relief, et la boîte de choix des fichiers est à l'OS/2 (Nom du fichier, Lecteur, Répertoires, Fichiers, Type de fichier).</li>
	<li><b>Le bureau reste réactif</b> pendant une conversion : la logique de l'application et les moteurs tournent dans un fil séparé (<code>DosCreateThread</code>), que le noyau préempte comme un programme ordinaire (nouvelle opération <code>KrnTaskCtl 37</code>), alors que le fil des fenêtres reste coopératif comme tout programme PM. Le fil de PM ne recopie par <code>GpiDrawBits</code> que la partie de l'image qui a changé.</li>
	<li><b>Fichiers</b> : options dans ANYMP4.INI à côté de l'exécutable ; sortie par défaut dans <code>X:\ANYMP4\SORTIE</code> (X : premier disque inscriptible). Exemples (vidéos et son synthétiques) dans <code>C:\ANYMP4</code> : IN264.MP4 (H.264 et AAC), INVP9.WEB (WebM VP9), IN.MP3, IN.BMP.</li>
	<li><b>Ligne de commande</b> : <code>ANYMP4 [fichier ...]</code> ajoute les fichiers à la liste ; <code>/ONGLET:n</code> ouvre l'onglet n ; <code>/TEST</code> fait les essais des moteurs et de l'interface (résultats sur COM1) ; <code>/LOT:fichier</code> fait des conversions en lot, et <code>/DUMP</code> ou <code>/DUMPF:fichier</code> recopient les sorties sur COM1 en hexadécimal pour les vérifier sur une autre machine ; <code>/?</code> donne l'aide.</li>
</ul>

Menu <b>Fichier</b> et menu <b>Outils</b> de la barre de menus de PM :

<img width="640" height="480" alt="OS2-Zero : Convertisseur de format vidéo, menu Fichier" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ANYMP4_MENU_FICHIER.png" />

<img width="640" height="480" alt="OS2-Zero : Convertisseur de format vidéo, menu Outils et onglet Boîte à outils" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ANYMP4_MENU_OUTILS_COCHE.png" />

Format de sortie (profils vidéo, audio, appareils et images) :

<img width="640" height="480" alt="OS2-Zero : Convertisseur de format vidéo, dialogue Format de sortie" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ANYMP4_FORMAT.png" />

Modifier (rotation et rognage, avec l'aperçu avant et après), puis Couper :

<img width="640" height="480" alt="OS2-Zero : Convertisseur de format vidéo, dialogue Modifier, rotation et rognage" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ANYMP4_MODIFIER_ROTATION.png" />

<img width="640" height="480" alt="OS2-Zero : Convertisseur de format vidéo, dialogue Couper d'une vidéo VP9" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ANYMP4_COUPER_VP9.png" />

Conversion en cours (progression dans la ligne de chaque fichier, bouton Arrêter) :

<img width="640" height="480" alt="OS2-Zero : Convertisseur de format vidéo, conversion en cours" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ANYMP4_PROGRESSION.png" />

Ripper (image ISO d'un DVD), MV (aperçu du diaporama), Collage et Boîte à outils :

<img width="640" height="480" alt="OS2-Zero : Convertisseur de format vidéo, onglet Ripper avec un DVD" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ANYMP4_RIPPER_DVD.png" />

<img width="640" height="480" alt="OS2-Zero : Convertisseur de format vidéo, aperçu d'un diaporama MV" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ANYMP4_MV_APERCU.png" />

<img width="640" height="480" alt="OS2-Zero : Convertisseur de format vidéo, onglet Collage" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ANYMP4_COLLAGE.png" />

<img width="640" height="480" alt="OS2-Zero : Convertisseur de format vidéo, onglet Boîte à outils" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ANYMP4_OUTILS.png" />

Boîte de choix des fichiers à l'OS/2, et la boîte À propos :

<img width="640" height="480" alt="OS2-Zero : Convertisseur de format vidéo, boîte de choix d'une image ISO" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ANYMP4_SELECTEUR.png" />

<img width="640" height="480" alt="OS2-Zero : Convertisseur de format vidéo, boîte À propos" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ANYMP4_APROPOS.png" />

<b>Changements du système</b> faits pour ce programme :
<ul>
	<li><b>Programmes de plus de 4 Mo</b> : ANYMP4.EXE fait 5,3 Mo, et son image en mémoire, variables globales comprises, fait environ 17 Mo, plus que la fenêtre de 4 Mo d'un processus (00400000h-007FFFFFh). OS2PC ajoute maintenant une section <code>.reloc</code> à un tel exécutable (et à lui seul : les autres restent identiques), et le noyau le charge à son adresse physique en appliquant les relocalisations, comme il le faisait déjà pour un LX de plus de 4 Mo (PYTHON3.EXE) ; 64 Mo au plus.</li>
	<li><b>KrnTaskCtl 37</b> : un fil de calcul d'un programme PM peut être préempté par la minuterie, alors que les autres fils de ce programme restent coopératifs.</li>
	<li><b>Corrections d'OS2PC</b> trouvées par ce portage : variables globales placées en double dans la zone des zéros ; constante typée initialisée par <code>@V</code> ; indexation d'un paramètre sans type (<code>TArr(B)[i]</code>, qui partait de la valeur du premier octet) ; <code>@P</code> d'une variable procédurale en mode TP ; constantes réelles définies par une expression (<code>1.0/32768.0</code> valait 1.0) ; constantes entières de 64 bits ; <code>ReallocMem</code> du runtime, qui appelait une fonction que le noyau n'exporte pas. Les 305 programmes du dépôt ont été compilés par l'ancien et le nouvel OS2PC puis comparés : 292 sont identiques ; les 13 autres ne changent que par ces corrections (par exemple <code>PiOver180</code> de Paint, qui valait Pi, ou <code>math.erf</code> de Python 3, maintenant juste).</li>
</ul>

<b>Essais</b> dans QEMU (256 Mo) :
<ul>
	<li><code>ANYMP4 /TEST</code> : 49 essais, 49 OK, 0 échec.</li>
	<li>Conversions en lot de fichiers d'essai courts (fabriqués par ffmpeg sur une autre machine) : 35 sur 37 réussissent. Les deux autres échouent à cause du banc d'essai : une sortie 1080p dont le fichier temporaire ne tient pas dans le disque en mémoire du CD-ROM en direct, et une extension de 4 lettres tronquée par le CD-ROM. Chaque sortie, recopiée sur COM1, a été relue par ffprobe et décodée par ffmpeg sans erreur.</li>
	<li>Comparés aux sorties du programme d'origine compilé par Free Pascal sous Linux, ces fichiers sont identiques octet pour octet en MP3, WAV, ADPCM, AIFF, AU, AAC, M4A, WMA, AC-3, FLAC, ProRes, DNxHD, MP4 5.1, MKV AC-3, TS, BMP, GIF et image vers MP4. Le Ripper donne exactement le VOB du DVD d'essai. Écarts restants : numéro de série Ogg (aléatoire), identifiant et date du MXF, décodage Vorbis (quelques échantillons à ±1), et H.264 avec perte (arrondis du x87 contre SSE, même qualité à 0,001 dB près).</li>
	<li>Interface : tous les onglets, menus et dialogues ; une vidéo tournée et éclaircie, et une vidéo VP9 coupée par l'interface, ont été relues et vérifiées. Le menu système de la fenêtre s'ouvre aussi vite pendant un transcodage qu'au repos.</li>
	<li>QEMU sans accélération est environ 30 fois plus lent que la machine hôte : transcodage d'une courte vidéo en VP9 en 682 s, en AV1 en 719 s, en AVI en 65 s. Non essayés : Blu-ray, DVD avec de vrais menus, sorties 1080p ; VirtualBox et une vraie machine.</li>
</ul>

<b>Ascenseurs (corrigé)</b> : un clic dans la piste d'un ascenseur, entre les deux flèches, ne faisait rien (liste des profils du dialogue Format de sortie, liste des fichiers, boîte de fichiers, Ripper, aide...). Il fait maintenant défiler la liste d'une page vers le haut ou vers le bas, et le curseur de l'ascenseur se glisse à la souris. Les dialogues reçoivent ces défilements comme des clics sur les flèches. Essai dans QEMU : dialogue Format de sortie (page suivante, page précédente, glissement du curseur, puis choix d'un profil) et boîte Ajouter des fichiers.

<b>Étiquettes et mémoire (corrigé)</b> : OS2PC donnait à chaque étiquette (<code>Label</code> / <code>Goto</code>) un nom global dans l'assembleur ; quand deux routines avaient la même étiquette (<code>Done</code>, <code>Fin</code>, <code>NotCoded</code>...), tous les <code>Goto</code> sautaient à la première, et une étiquette numérique pouvait rejoindre un label interne du générateur. Dans le Convertisseur, le décodeur WMV2 sautait ainsi au milieu d'un autre décodeur (division par zéro). Le nom porte maintenant la routine. Les programmes du dépôt qui utilisent <code>Goto</code>, compilés par l'ancien et le nouvel OS2PC, restent identiques, sauf ANYMP4 et DEBUG (le désassembleur de DEBUG avait <code>Goto 1</code>, qui sautait à un label interne). Les fuites de mémoire de quelques moteurs (images MJPEG, H.264 et MPEG-4 non libérées d'une lecture à l'autre, arbres WMV2 et WMA recréés) sont aussi corrigées dans ANYMP4 : elles vidaient la mémoire quand on traitait plusieurs fichiers.

<b>Décodeur AAC (corrigé, OS2PC)</b> : le décodeur AAC remettait chaque canal à zéro avec <code>FillChar(Ch[C]^, SizeOf(TChannel), 0)</code>, mais OS2PC prenait pour <code>TChannel</code> le type du même nom déclaré dans le décodeur AC3, plus loin dans le source (20 153 octets au lieu de 20 184) : les 31 derniers octets du canal (filtres TNS) n'étaient pas remis à zéro. Le défaut était dans le compilateur (portée des types locaux, voir [Construction](Construction#os2pc--types-et-constantes-locales-dune-procédure-portée)) ; il est corrigé et le programme a été recompilé.

<b>Corrigé (programmes PM de plus de 4 Mo)</b> : ANYMP4 enregistrait une seconde procédure de fenêtre, déclarée <code>CDecl</code> (<code>MainProcSys</code>), quand il était chargé hors de la fenêtre 00400000h-007FFFFFh, parce que PMWIN appelait alors ses procédures avec la convention des DLL. PMWIN reconnaît maintenant les procédures d'un programme d'OS2PC où qu'il soit chargé (<code>KrnTaskCtl</code> 134, voir [Amorce et noyau](Amorce-et-noyau#programmes-pm-de-plus-de-4-mo--krntaskctl-134-corrigé)) : ANYMP4 enregistre directement <code>MainProc</code> (et ses autres procédures), comme tout programme PM. Essai dans QEMU : la fenêtre, le carnet et ses onglets (Convertisseur, Ripper) se dessinent et répondent à la souris.

<img width="640" height="480" alt="OS2-Zero : Convertisseur de format vidéo, onglet Ripper, après la correction des programmes de plus de 4 Mo" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ANYMP4_4MO.png" />

## Visionneuse vidéo (APPS/VIDPLAY.PAS)


Le dossier <b>Multimédia</b> contient la <b>Visionneuse vidéo</b> (VIDPLAY.EXE, icône d'un moniteur dont l'écran porte le triangle de lecture). Elle lit les vidéos <b>MP4, M4V, MOV, 3GP, 3G2, F4V, FLV, AVI, DivX, WMV, ASF</b> et <b>MKV</b> avec le son. Tout le programme est dans un seul fichier, <code>APPS/VIDPLAY.PAS</code> (environ 127 000 lignes), compilé par OS2PC : les moteurs (démultiplexeurs, décodeurs vidéo et audio, conversion YUV) sont recopiés du Convertisseur de format vidéo (ANYMP4.PAS, portage du dépôt FFMPEG-0), et le reste (fils de décodage, synchronisation, interface) est propre à la visionneuse.

<img width="640" height="480" alt="OS2-Zero : le dossier Multimédia avec l'icône de la Visionneuse vidéo" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VIDPLAY_MULTIMEDIA.png" />

<img width="640" height="480" alt="OS2-Zero : Visionneuse vidéo, lecture de MANDEL.MP4 (H.264 et AAC)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VIDPLAY_MP4.png" />

<ul>
	<li><b>Formats</b> : le format est reconnu par le contenu du fichier, pas par l'extension (les noms 8.3 du CD-ROM tronquent les extensions). Image : H.264, HEVC, MPEG-4 part 2 (XviD, DivX, FMP4, mp4v), H.263 et Sorenson Spark, MS-MPEG4/WMV1/WMV2, Motion JPEG, VP8. Son : AAC LC, MP3, MP2, AC-3, WMA 1 et 2, PCM, ADPCM IMA et MS.</li>
	<li><b>Synchronisation</b> : le son est joué par MDM.DLL, et sa position sert d'horloge maîtresse ; chaque image porte son instant d'affichage, et une image en retard est sautée. Sans son, l'horloge du système prend le relais. Le décodage de l'image et celui du son se font dans deux fils préemptibles (KrnTaskCtl 37) : le bureau reste réactif pendant la lecture.</li>
	<li><b>Affichage</b> : image convertie de YUV en 24 bits, ou en 256 et 16 couleurs (tramage) selon l'écran ; taille d'origine, taille x2 ou ajustée à la fenêtre (proportions gardées, bandes noires).</li>
	<li><b>Menus</b> à l'OS/2 : <b>Fichier</b> (Ouvrir, Ouvrir plusieurs fichiers, Liste de lecture, Fichiers récents, Informations, Quitter), <b>Lecture</b> (lecture et pause, arrêt, image suivante, avancer et reculer de 5 s ou d'une minute, boucle, fichier suivant et précédent), <b>Affichage</b> (tailles, barre de commande), <b>Son</b> (volume, sourdine, piste audio), <b>Aide</b> (Touches, À propos).</li>
	<li><b>Barre de commande</b> grise à la MMPM/2 : curseur de position cliquable et déplaçable avec le temps écoulé et la durée, boutons début, reculer, lecture, pause, arrêt, avancer, fin, sourdine et volume.</li>
	<li><b>Fichiers</b> : réglages et fichiers récents dans VIDPLAY.INI à côté de l'exécutable. Exemples synthétiques dans <code>C:\VIDPLAY</code> : MANDEL.MP4 (H.264 et AAC), VIE.FLV (Sorenson et MP3), MIRE.AVI (XviD et MP3), DEGRADE.WMV (WMV2 et WMA2), BARRES.MOV (H.264 et AAC, mire avec code temporel). La boîte Ouvrir se place dans ce dossier à la première ouverture.</li>
	<li><b>Ligne de commande</b> : <code>VIDPLAY [fichier ...]</code> ; <code>/TEST[:dossier]</code> décode des fichiers d'essai sans affichage et compare chaque image à une référence (résultats sur COM1) ; <code>/PERF</code> mesure la lecture ; <code>/BENCH[:n]</code> mesure chaque étape du décodage et de la conversion, sans fenêtre (voir plus bas) ; <code>/?</code> montre ces options.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : Visionneuse vidéo, lecture de VIE.FLV (Sorenson Spark et MP3)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VIDPLAY_FLV.png" />

<img width="640" height="480" alt="OS2-Zero : Visionneuse vidéo, lecture de MIRE.AVI (XviD et MP3)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VIDPLAY_AVI.png" />

<img width="640" height="480" alt="OS2-Zero : Visionneuse vidéo, lecture de BARRES.MOV, mire avec code temporel" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VIDPLAY_MOV.png" />

<img width="640" height="480" alt="OS2-Zero : Visionneuse vidéo, lecture de DEGRADE.WMV (WMV2 et WMA2)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VIDPLAY_WMV.png" />

<img width="640" height="480" alt="OS2-Zero : Visionneuse vidéo, menu Fichier" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VIDPLAY_MENU_FICHIER.png" />

<img width="640" height="480" alt="OS2-Zero : Visionneuse vidéo, menu Lecture" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VIDPLAY_MENU_LECTURE.png" />

<img width="640" height="480" alt="OS2-Zero : Visionneuse vidéo, menu Affichage" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VIDPLAY_MENU_AFFICHAGE.png" />

<img width="640" height="480" alt="OS2-Zero : Visionneuse vidéo, menu Son" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VIDPLAY_MENU_SON.png" />

<img width="640" height="480" alt="OS2-Zero : Visionneuse vidéo, menu Aide" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VIDPLAY_MENU_AIDE.png" />

<img width="640" height="480" alt="OS2-Zero : Visionneuse vidéo, boîte Ouvrir une vidéo dans C:\VIDPLAY" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VIDPLAY_OUVRIR.png" />

<img width="640" height="480" alt="OS2-Zero : Visionneuse vidéo, liste de lecture" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VIDPLAY_LISTE.png" />

<img width="640" height="480" alt="OS2-Zero : Visionneuse vidéo, Informations sur le fichier" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VIDPLAY_INFO.png" />

<img width="640" height="480" alt="OS2-Zero : Visionneuse vidéo, lecture en pause" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VIDPLAY_PAUSE.png" />

<img width="640" height="480" alt="OS2-Zero : Visionneuse vidéo, fenêtre agrandie, image ajustée à la fenêtre" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VIDPLAY_AJUSTE.png" />

<img width="640" height="480" alt="OS2-Zero : Visionneuse vidéo, menu système ouvert pendant la lecture" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VIDPLAY_BUREAU.png" />

<img width="640" height="480" alt="OS2-Zero : Visionneuse vidéo, boîte Touches" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VIDPLAY_TOUCHES.png" />

<img width="640" height="480" alt="OS2-Zero : Visionneuse vidéo, boîte À propos" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VIDPLAY_APROPOS.png" />

<b>Essais</b> dans QEMU (256 Mo) :
<ul>
	<li><code>VIDPLAY /TEST</code> sur des fichiers d'essai synthétiques (176 × 144, 4 s, fabriqués par ffmpeg sur une autre machine) : 83 essais, 81 OK. Chaque image est comparée à une référence calculée par ffmpeg (écart 0) en MP4 (H.264 + AAC, H.264 + AC-3), M4V, MOV, F4V, 3GP (H.263), 3G2 (MPEG-4), FLV (H.264 + AAC, Sorenson + MP3), AVI (XviD + MP3, MJPEG + PCM, FMP4 + ADPCM IMA, MJPEG + ADPCM MS), DivX (MP2), WMV (WMV2 + WMA2), ASF (WMV1 + WMA1), MKV (H.264, VP8) et MP4 HEVC ; le son, une recherche à mi-fichier et la synchronisation sont vérifiés aussi. Les deux échecs sont le même fichier WebM VP9 (images fausses), format non demandé.</li>
	<li>Lecture avec le son des cinq exemples, liste de lecture, boîte Ouvrir, curseur de position, pause, image suivante, volume et sourdine, vues x2 et ajustée, tous les menus et dialogues. Les fichiers abîmés (coupés ou remplis de déchets) sont lus en partie ou refusés, sans plantage.</li>
	<li>QEMU sans accélération est lent : en 176 × 144, la moitié environ des images sont affichées (les autres sont sautées pour garder le son juste) ; en 320 × 240, la copie de l'image à l'écran (GpiDrawBits, point par point) prend 70 à 80 ms. Non essayés : l'affichage en 256 et 16 couleurs (seule la conversion est vérifiée), les vidéos plus grandes que 640 × 360, VirtualBox et une vraie machine.</li>
	<li>Non pris en charge : VP9 (défectueux), MPG et VOB, le son Vorbis, Opus, HE-AAC et WMA Pro ; VP6 et WMV3/VC-1 sont branchés mais n'ont pas pu être essayés (pas d'encodeur sur la machine hôte).</li>
</ul>

<b>Corrections de Presentation Manager</b> trouvées par la Visionneuse vidéo :
<ul>
	<li><b>GpiDrawBits plus rapide</b> (PMGPI.DLL) : une image de 24 bits par point copiée sans étirement (SRCCOPY) vers l'écran VESA en couleurs vraies (15, 16, 24 ou 32 bits) n'est plus copiée point par point (test de découpage et écriture à chaque point) : chaque rangée est découpée une fois par rectangle de découpage, puis recopiée directement en mémoire vidéo. Les couleurs par défaut de PM gardent leur conversion vers le gris du VGA. Mesure dans QEMU (<code>VIDPLAY /PERF</code>, écran 640 × 480 × 32) : 52 → 10 ms par image en 176 × 144, 115 → 22 ms en 320 × 240, 390 → 36 ms en 632 × 347.</li>
	<li><b>Dessin hors de WM_PAINT</b> (PMWIN.DLL) : <code>WinFillRect</code>, <code>WinDrawText</code> et les autres dessins de PMWIN sur un espace obtenu par <code>WinGetPS</code> (animation à la minuterie) passaient par-dessus les fenêtres placées au-dessus (une liste de lecture, un dialogue). Ils évitent maintenant ces fenêtres, comme PMGPI le faisait déjà. Essai : une fenêtre animée à la minuterie sous une fenêtre grise ; avant, l'animation recouvrait la fenêtre grise ; après, elle reste intacte.</li>
	<li><b>Bouton Agrandir</b> d'une fenêtre déjà agrandie : il est dessiné en « Restaurer » mais agrandissait de nouveau (sans effet). Il restaure maintenant la fenêtre, comme dans OS/2. Essayé dans QEMU, avant et après la correction.</li>
</ul>

<b>Décodeur AAC (corrigé, OS2PC)</b> : comme dans le Convertisseur de format vidéo, dont le décodeur est repris, <code>SizeOf(TChannel)</code> du décodeur AAC donnait le <code>TChannel</code> du décodeur AC3 et 31 octets de chaque canal n'étaient pas remis à zéro ; corrigé dans OS2PC (portée des types locaux), programme recompilé.


### Nouveau (demande 304) : optimisations d'OS2PC et mode /BENCH


La Visionneuse vidéo reçoit les optimisations d'OS2PC (voir <a href="Construction#os2pc--optimiseur-optimization-regvar-et-directive-register-nouveau">Construction</a>) : la directive <code>{$OPTIMIZATION REGVAR,PEEPHOLE}</code> est active dans tout VIDPLAY.PAS (l'ancien <code>{$OPTIMIZATION NOREGVAR}</code> placé après l'encodeur H.264 est retiré) et <b>42 petites routines</b> sont déclarées <code>Register</code> (paramètres dans EAX, EDX et ECX ; toutes vérifiées dans le listage <code>-asm</code> : entrée <code>NOM_R</code>) : <code>SarLongint</code>, <code>Max</code>, <code>Min</code>, <code>CB</code> ; H.264 : <code>H4Bits</code>, <code>H4Te</code>, <code>H4GetVlc</code>, <code>H4Sar</code>, <code>H4Clip</code>, <code>H4Clip3</code>, <code>H4CbDec</code>, <code>H4HasCoef</code>, <code>H4Ref8</code>, <code>H4MvX</code>, <code>H4MvY</code>, <code>H4SameBlk</code> ; H.263, Sorenson et MPEG-4 : <code>H3Show</code>, <code>H3Bits</code>, <code>H3Skip</code>, <code>H3SBits</code>, <code>H3Sar</code>, <code>H3Mid</code>, <code>H3Clip</code>, <code>H3GetVlc</code>, <code>M4Sar</code>, <code>M4Qcm</code>, <code>M4Mir</code>, <code>M4XvMult</code> ; VP8 : <code>V8Sc</code> ; HEVC : <code>HvSar</code>, <code>HvMin</code>, <code>HvMax</code>, <code>HvClip</code>, <code>HvAbs</code>, <code>HvBits</code>, <code>HvBin</code>, <code>HvBypN</code>, <code>HvClip16</code> ; Motion JPEG : <code>MJPeek</code>, <code>MJGet</code>, <code>MJXbits</code> ; son : <code>AudMs</code>.
<ul>
	<li><b>Conversion YUV vers l'écran</b> refaite par rangées (<code>CvRgb1</code>, <code>CvRgbN</code>, <code>CvCube</code>, <code>CvVga</code>) : la chrominance est calculée une fois par paire de points (ou une fois par colonne source à l'échelle 2x), une rangée identique à la précédente est recopiée par <code>Move</code>, et en 256 et 16 couleurs le tramage de Bayer passe par des tables par point de la matrice (<code>CubR</code>, <code>CubG</code>, <code>CubB</code>, <code>VgaR</code>, <code>VgaG</code>, <code>VgaB</code>, remplies une fois) au lieu de <code>Clamp</code>, <code>Q6</code> et d'un produit à chaque point.</li>
	<li><b>Lecteurs de bits</b> H.264, H.263/MPEG-4 et JPEG sur 32 bits (<code>H4PeekL</code>, chemins rapides de <code>H3Show</code> et <code>MJPeek</code>) au lieu d'entiers de 64 bits, dont chaque décalage appelait une routine du runtime.</li>
	<li><b>IDCT</b> : l'IDCT XviD calcule en LongInt (ses sommes Int64 étaient de toute façon ramenées à 32 bits par <code>M4W32</code> : même résultat modulo 2<sup>32</sup>) ; l'IDCT H.263/MPEG-4 (<code>H3Idct</code>) calcule en LongInt toute ligne ou colonne dont les valeurs sont entre −16384 et 16383 (aucune somme n'atteint alors 2<sup>31</sup>) et garde le calcul Int64 d'origine pour les autres.</li>
	<li><b>Compensation de mouvement</b> : <code>H4McLuma</code> (H.264) calcule les demi-points de tout le bloc dans des tableaux au lieu d'appels de fonctions imbriquées à chaque point, et lit directement l'image quand le bloc est dedans ; <code>H4McChroma</code> calcule poids et colonnes une fois par bloc ; <code>H4PutBlock</code> a une boucle par mode (copie, pondéré, moyenne) ; <code>M4Fetch</code> recopie une rangée entière par <code>Move</code>, <code>M4Hpel</code> et <code>H3Pel</code> choisissent le cas du demi-point une fois par rangée.</li>
	<li><b>Son</b> : en 16 bits mono ou stéréo, <code>AudPcm</code> recopie les trames par blocs (mêmes octets, mêmes envois à l'anneau).</li>
</ul>

<b>Mode <code>VIDPLAY /BENCH[:n] [fichier|dossier\ ...]</code></b> (sans fenêtre, sortie sur COM1) : pour chaque vidéo (par défaut les cinq exemples de C:\VIDPLAY), ouverture, décodage des <i>n</i> premières images (100 par défaut), conversion de ces images en 24 bits, 256 et 16 couleurs à trois tailles (1x, 2x et ajustée dans 480 × 270), puis décodage du son jusqu'à la même durée. Chaque ligne donne le temps et une <b>empreinte</b> des images décodées, des points convertis ou des échantillons ; la dernière ligne, le total et l'empreinte de l'ensemble. Le code du mode /BENCH lui-même est compilé sans optimisation, pour que les deux versions mesurées le partagent.

Mesures dans QEMU en mode déterministe (<code>-icount shift=1</code>, temps de l'invité), <code>VIDPLAY /BENCH</code> sur les cinq exemples, trois tours par version (médiane ; les tours diffèrent au plus de 20 ms), avant et après (même source, mêmes fonctions, sans puis avec les optimisations) :
<table>
	<tr><th>VIDPLAY /BENCH (100 images)</th><th>Avant</th><th>Après</th></tr>
	<tr><td>décodage MANDEL.MP4 (H.264)</td><td>9 960 ms</td><td>4 970 ms (−50 %)</td></tr>
	<tr><td>décodage BARRES.MOV (H.264)</td><td>5 910 ms</td><td>2 950 ms (−50 %)</td></tr>
	<tr><td>décodage MIRE.AVI (XviD)</td><td>3 410 ms</td><td>830 ms (−76 %)</td></tr>
	<tr><td>décodage VIE.FLV (Sorenson)</td><td>3 680 ms</td><td>960 ms (−74 %)</td></tr>
	<tr><td>décodage DEGRADE.WMV (WMV2)</td><td>2 210 ms</td><td>850 ms (−62 %)</td></tr>
	<tr><td>conversion 24 bits, 176 × 144</td><td>1 050 ms</td><td>500 ms (−52 %)</td></tr>
	<tr><td>conversion 24 bits, 352 × 288</td><td>4 200 ms</td><td>1 080 ms (−74 %)</td></tr>
	<tr><td>conversion 256 couleurs, 352 × 288</td><td>5 680 ms</td><td>2 300 ms (−60 %)</td></tr>
	<tr><td>conversion 16 couleurs, 352 × 288</td><td>6 090 ms</td><td>2 420 ms (−60 %)</td></tr>
	<tr><td>son AAC (MANDEL, 8 s)</td><td>2 490 ms</td><td>1 560 ms (−37 %)</td></tr>
	<tr><td>son MP3 (MIRE, 8 s)</td><td>2 840 ms</td><td>1 970 ms (−31 %)</td></tr>
	<tr><td>son WMA2 (DEGRADE, 8 s)</td><td>1 950 ms</td><td>1 320 ms (−32 %)</td></tr>
	<tr><td>total des 60 étapes</td><td>206 040 ms</td><td>81 890 ms (−60 %)</td></tr>
</table>
Les <b>62 empreintes sont les mêmes</b> dans les six tours (empreinte de l'ensemble <code>0403D9C9</code>) : les images, les conversions et le son sont identiques octet pour octet. Même vérification sur 14 fichiers d'essai de 2 s (fabriqués par ffmpeg sur une autre machine, 50 images) qui couvrent les autres décodeurs : H.264 en MP4, FLV et MKV (−50 %), HEVC (−41 %), VP8 (−40 %), MPEG-4 et H.263 en AVI, 3GP et 3G2 (−74 à −75 %), WMV1 (−74 %), Motion JPEG (−32 %), son AC-3, MP2, PCM et ADPCM ; 158 empreintes identiques, total 267,4 → 108,5 s (−59 %). VIDPLAY.EXE passe de 5 086 208 à 4 173 312 octets (−18 %, avant la compression OS2Z du CD).

<b>Lecture réelle</b> (bureau, écran 32 bits, carte AC97, toujours en <code>-icount shift=1</code>, où le processeur de QEMU est lent ; <code>VIDPLAY /PERF</code>, vidéos de 8 s et 200 images) : MIRE.AVI affiche 191 images au lieu de 33 (décodage 64 → 10 ms par image), VIE.FLV 196 au lieu de 20, MANDEL.MP4 31 au lieu de 9 (décodage 147 → 70 ms par image ; la lecture dure 8,6 s au lieu de 11,5 s). Le son est joué dans les deux versions (enregistré par QEMU dans un fichier WAV : niveau régulier d'une seconde à l'autre, sur toute la durée).

<img width="640" height="480" alt="Visionneuse vidéo optimisée : lecture de MANDEL.MP4 avec le son" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VIDPLAY_OPTIM.png" />

<img width="640" height="480" alt="Visionneuse vidéo : VIDPLAY /?, options de la ligne de commande" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VIDPLAY_LIGNECMD.png" />

<b>Défaut relevé (demande 304) : OS2PC accepte deux variables locales de même nom.</b> Pascal ne distingue pas les majuscules ; une première version de <code>H4McLuma</code> déclarait dans la même routine un tableau <code>Sa</code> et un LongInt <code>SA</code>. OS2PC n'a donné aucune erreur et les a placés à la même adresse (le listage montre <code>LEA EAX,[EBP-5508]</code> pour les deux) : le programme s'arrêtait d'abord sur une exception 0E, puis, la routine un peu changée, donnait des images H.264 fausses (empreintes différentes). Les noms ont été changés ; OS2PC devrait refuser un identificateur déclaré deux fois.

Limites : le temps restant est surtout dans le décodage H.264 (compensation de mouvement, CABAC, filtre de déblocage) et le son en virgule flottante (fenêtre et DCT de la synthèse MP3, AAC), laissé tel quel pour ne pas changer d'arrondi ; l'IDCT du WMV2 (<code>W2IdctBlk</code>) calcule encore en Int64. Non essayés : les 83 essais de <code>VIDPLAY /TEST</code> (leurs fichiers de référence ne sont pas sur le CD), VirtualBox et une vraie machine.

### Corrigé (demande 319) : taches de couleur sur les vidéos H.264


Des fichiers MP4 H.264 <b>Constrained Baseline</b> pourtant valides (extraits RTSP enregistrés par <a href="Programmes-Outils-réseau#outils-réseau--watchium-watchiumexe-nouveau">Watchium</a>, mires fabriquées par ffmpeg) montraient dans la Visionneuse vidéo des <b>blocs de mauvaise couleur</b>, des <b>traînées</b> qui suivaient le mouvement et des <b>morceaux de mire qui semblaient décalés</b>, visibles quelques secondes après le début ; ffmpeg décodait les mêmes fichiers sans erreur. Fichier d'essai : <code>ffmpeg -f lavfi -i testsrc2=size=320x240:rate=10 -t 14 -c:v libx264 -profile:v baseline -pix_fmt yuv420p -x264-params ref=3:keyint=20:min-keyint=20:scenecut=0 -movflags +faststart essai2.mp4</code> (et la variante <code>testsrc</code>, <code>ref=1</code>).

<img width="640" height="480" alt="Visionneuse vidéo, avant la correction : image 51 de la mire testsrc2, taches dans les aplats bleu, magenta et gris" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VIDPLAY_MIRE_AVANT.png" />

<i>Avant : image 51 de la mire (lecture mise en pause). Taches bleu foncé et bleu clair dans la barre bleue, taches dans la barre magenta, rectangle gris en partie gris foncé, ce qui donne l'air d'un morceau décalé.</i>

<img width="640" height="480" alt="Visionneuse vidéo, après la correction : la même image 51, aplats nets" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VIDPLAY_MIRE_APRES.png" />

<i>Après : la même image 51. À part les pels du pointeur de la souris, l'image à l'écran est celle de ffmpeg convertie en 24 bits, pel pour pel.</i>

<b>Recherche.</b> Les pistes du décodeur H.264 (prédiction intra aux bords, vecteurs de mouvement et P_Skip, filtre de déblocage, CAVLC) ont été écartées par des essais, pas par la lecture du code :
<ul>
	<li>le décodeur H.264 de VIDPLAY.PAS, recopié tel quel dans un banc d'essai et compilé par <b>Free Pascal</b> sous Linux, rend les 140 images des deux mires <b>identiques octet pour octet</b> à celles de ffmpeg ;</li>
	<li>le même banc compilé par <b>OS2PC</b> (mêmes directives <code>{$OPTIMIZATION REGVAR,PEEPHOLE}</code>) et lancé dans QEMU (flux Annex B, empreinte de chaque image sur COM1) : identiques aussi ;</li>
	<li><code>VIDPLAY /BENCH:140</code> sur les deux MP4 : empreintes du décodage <code>D528B2F9</code> et <code>958B57D2</code>, celles des images de ffmpeg ; l'empreinte de la conversion en 24 bits est aussi celle que donne le même calcul refait sur les images de ffmpeg ;</li>
	<li>pendant une <b>vraie lecture</b> (fenêtre de PM, fils de l'image et de l'affichage), une version d'essai qui écrit sur COM1 l'empreinte de chaque image décodée : les 140 images sont justes et aucune n'est sautée.</li>
</ul>
Le défaut était donc à l'<b>affichage</b>. Sur un écran VESA en couleurs vraies, <code>GpiDrawBits</code> de PMGPI.DLL (routine <code>FastDraw24</code>) remplace tout pel dont la couleur est <b>exactement</b> une des couleurs par défaut de PM par sa teinte du VGA, pour que les fonds et les cadres de PM aient partout le même gris : 0000FF (CLR_BLUE) devient 5555FF, FF0000 devient FF5555, FFFF00 devient FFFF55, 808080 (CLR_DARKGRAY) devient 555555, CCCCCC (CLR_PALEGRAY) devient AAAAAA, etc. Les barres d'une mire ont justement ces couleurs pures ; après la compression, un aplat 0000FF ressort en 0000FF par endroits et en 0000FE ailleurs, selon les blocs : PMGPI n'en remplaçait qu'une partie. Sur ces mires, 30 % des pels tombaient sur une de ces couleurs.

<b>Correction (APPS/VIDPLAY.PAS seulement).</b> Après la conversion d'une rangée en 24 bits, <code>ConvSlot</code> la passe par la nouvelle routine <code>PmAvoid</code> : un pel qui tombe sur une des 14 couleurs que PMGPI remplace voit son octet bleu changer d'une unité (FF devient FE, sinon +1), un écart invisible, et PMGPI l'affiche tel quel. Le test coûte une lecture de table par pel (classe de l'octet bleu : 00, 80, CC, FF ou autre) et, pour les pels concernés, une seconde (table de 125 cases des triplets à éviter). Le noir et le blanc, que PMGPI garde tels quels, ne sont pas touchés. Les entrées du cube 6 × 6 × 6 de la palette des images de 8 bits (écran en 256 couleurs) qui tombaient sur ces couleurs (0000FF, CCCCCC...) sont décalées de la même façon. PMGPI.DLL n'est pas changé : d'autres programmes comptent sur cette conversion des couleurs de PM.

<b>Essais (QEMU, demande 319).</b>
<ul>
	<li>Lecture de la mire testsrc2, pause à l'image 51 : avant, les taches ci-dessus ; après, la capture comparée pel pour pel à l'image de ffmpeg convertie en 24 bits (avec le décalage de PmAvoid) : seuls les 86 pels du pointeur de la souris diffèrent.</li>
	<li><code>VIDPLAY /BENCH:140</code> sur les deux mires : décodage inchangé ; conversion en 24 bits <code>E93D3160</code> et <code>6058A099</code>, les valeurs calculées à part.</li>
	<li><code>VIDPLAY /BENCH</code> (100 images) sur les cinq exemples de C:\VIDPLAY et la mire, en mode déterministe (<code>-icount shift=1</code>), ancienne puis nouvelle version : <b>mêmes empreintes</b> pour le décodage de l'image, le son et les conversions en 256 et 16 couleurs ; les empreintes de la conversion en 24 bits changent pour MANDEL.MP4, BARRES.MOV, MIRE.AVI, VIE.FLV et la mire (qui avaient de ces pels) et pas pour DEGRADE.WMV.</li>
</ul>
Coût, dans les mêmes mesures : la conversion en 24 bits prend de 25 à 55 % de temps de plus (352 × 288 : de 10,8 à 13,1 – 15,9 ms par image ; mire 320 × 240 : de 15,2 à 23,8 ms), le décodage et l'affichage n'ont pas changé. Sous QEMU sans accélération, c'est peu à côté du décodage (29 à 78 ms par image pour ces fichiers).

Limites : le décalage d'une unité change la valeur de ces pels (de 1 sur 255 dans le bleu), pas leur aspect. Le Convertisseur de format vidéo (aperçu) et les autres programmes qui dessinent des images de 24 bits par <code>GpiDrawBits</code> gardent la conversion de PMGPI. Non essayé : l'écran en 256 couleurs (palette du cube) ; l'extrait de Watchium d'origine n'était plus disponible, l'essai s'est fait sur les mires de ffmpeg qui montrent le même défaut.

<b>Corrigé (programmes PM de plus de 4 Mo)</b> : comme le Convertisseur de format vidéo, la Visionneuse remplaçait ses procédures de fenêtre par des variantes <code>CDecl</code> quand elle était chargée hors de la fenêtre de 4 Mo ; PMWIN appelle maintenant les procédures d'un programme d'OS2PC avec la convention Pascal où qu'il soit chargé (<code>KrnTaskCtl</code> 134), et ce contournement est retiré. Essai dans QEMU : la fenêtre se dessine, Fichier → Ouvrir... ouvre la boîte « Ouvrir une vidéo » avec la liste de C:\VIDPLAY.

<img width="640" height="480" alt="OS2-Zero : Visionneuse vidéo, boîte Ouvrir une vidéo, après la correction des programmes de plus de 4 Mo" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VIDPLAY_4MO.png" />

## Compteur de décibels (DBMETER.PAS)


Le dossier <b>Multimédia</b> contient le <b>Compteur de décibels</b> (DBMETER.EXE, icône d'un sonomètre : micro à boule et afficheur à barres vertes, jaunes et rouges). Il montre <b>tout de suite</b> le niveau sonore reçu au <b>micro</b> ou à l'<b>entrée ligne</b> (Line-In) de la carte son, ou contenu dans un <b>fichier son</b>, et le situe dans un <b>tableau de comparaison</b> affiché à gauche : 19 niveaux de la vie courante, de 0 dB (seuil de l'audition humaine) à 180 dB (lancement d'une fusée à proximité), chacun avec un petit dessin et la couleur de sa zone de risque pour l'ouïe (vert : moins de 70 dB, jaune : 70 à 84 dB, orange : 85 à 119 dB, rouge : 120 dB et plus). La ligne du niveau mesuré est surlignée et un triangle marque la position exacte entre deux lignes. Tout le programme est dans un seul fichier, <code>DBMETER.PAS</code> (environ 7 000 lignes), compilé par OS2PC, avec l'apparence d'OS/2 Warp 3 : menus Fichier, Mesure, Affichage, Outils et Aide, boîtes de dialogue grises.

<img width="640" height="480" alt="OS2-Zero : le dossier Multimédia avec l'icône du Compteur de décibels" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DBMETER_MULTIMEDIA.png" />

<img width="640" height="480" alt="OS2-Zero : Compteur de décibels, analyse d'AURORE.MP3 (Leq A -28,3 dBFS, sonie intégrée -17,8 LUFS, ligne 80 dB surlignée)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DBMETER_FICHIER.png" />

<ul>
	<li><b>dBFS et dB SPL</b> : un fichier ou un signal numérique se mesure en <b>dBFS</b> (décibels sous la pleine échelle : 0 dBFS est l'amplitude maximale, 32 768 en 16 bits). Le niveau de pression acoustique d'une pièce (<b>dB SPL</b>, référence 20 µPa) ne peut être qu'<b>estimé</b> à partir du micro : dB SPL ≈ dBFS + décalage d'étalonnage (110 dB par défaut). <b>Outils → Étalonnage du micro</b> règle ce décalage directement, ou d'après un sonomètre de référence (« le son actuel vaut N dB SPL ») ou un calibreur de 94 dB ; il est gardé dans DBMETER.INI. Le menu <b>Affichage</b> choisit l'unité de l'afficheur : dBFS, dB SPL estimé ou LUFS.</li>
	<li><b>Mesures</b> : crête maximale (20 log10 Amax), niveau RMS (20 log10 de la racine de la moyenne des carrés), <b>crête vraie</b> en dBTP (suréchantillonnage × 4), décalage continu, facteur de crête, échantillons écrêtés, <b>sonie</b> momentanée, à court terme et intégrée en LUFS et <b>plage de sonie LRA</b> (UIT-R BS.1770-4 et EBU R128 : pondération K, portes absolue et relative), pour chaque canal. Pondérations en fréquence <b>A</b>, <b>C</b> et <b>Z</b> (CEI 61672) et temps <b>Rapide</b> (125 ms), <b>Lent</b> (1 s) et <b>Impulsion</b> (35 ms), comme un sonomètre.</li>
	<li><b>Affichage</b> : afficheur noir à chiffres à sept segments, case de risque (« Sans risque », « Gêne, fatigue », « Risque selon durée », « Danger »), deux vu-mètres (gauche, droite) de -60 à 0 dBFS avec maintien de la crête, tableau des mesures et <b>historique du niveau sonore</b> (10 s, 60 s ou 5 min en direct ; tout le fichier pour un fichier). Le dessin se fait dans une image en mémoire recopiée par GpiDrawBits ; l'écran reste lisible en 16 couleurs.</li>
	<li><b>Mesure en direct</b> (menu Mesure, F5) : <b>Microphone</b> ou <b>Entrée ligne</b> ; MDM.DLL enregistre en 44 100 Hz, 16 bits, stéréo dans un tampon de 20 s que le programme analyse au fil de l'eau. Sans carte son, ou avec une carte qui n'enregistre pas, la fenêtre le dit et les fichiers restent analysables.</li>
	<li><b>Fichiers son</b> (Fichier → Ouvrir, Ctrl+O, ou <code>DBMETER fichier</code>) : <b>WAV</b> (PCM 8, 16, 24 et 32 bits, flottant, WAVE_FORMAT_EXTENSIBLE, µ-law, A-law, IMA ADPCM, MS ADPCM), <b>AIFF</b> et AIFF-C, <b>AU</b>, <b>VOC</b>, <b>FLAC</b>, <b>MP3</b> (décodeur du Lecteur MP3) et <b>RAW</b> (16 bits, 44 100 Hz, stéréo). L'analyse se fait dans un fil d'exécution qui ne bloque pas le bureau (progression dans la ligne d'état, Échap pour annuler). Ogg Vorbis, Opus, AAC/M4A et WMA sont reconnus et refusés avec un message : les convertir en WAV ou en FLAC (Convertisseur de format vidéo).</li>
	<li><b>Outils</b> : <b>Calculateur de décibels</b> (amplitude 16 bits ↔ dBFS, par exemple 8 192 → -12,04 dBFS ; dB SPL ↔ pascals ; rapports de puissance et de tension ; addition de deux niveaux, 60 + 60 dB → 63,01 dB), Étalonnage du micro, <b>Signal d'essai</b> (sinus 1 kHz à -20 ou 0 dBFS, sinus 100 Hz, bruit rose, bruit blanc, carré, silence numérique) et informations sur la carte son. Fichier → Enregistrer le rapport écrit toutes les mesures dans un fichier texte.</li>
	<li><b>Clavier</b> : F5 démarrer ou arrêter, Ctrl+O ouvrir, Ctrl+R remettre les crêtes à zéro, Ctrl+S rapport, F1 aide, F3 quitter. <b>Ligne de commande</b> : <code>DBMETER [fichier]</code> ; <code>DBMETER /TEST [fichiers...]</code> vérifie le moteur de mesure sur des valeurs connues et analyse les fichiers donnés (résultats sur COM1).</li>
	<li><b>MDM.DLL</b> : nouveau point d'entrée <code>MDMINPUT</code> (ordinal 112) qui choisit la source de l'enregistrement, micro (0) ou entrée ligne (1), et rend la source en service (-1 : la carte ne sait pas choisir). Il passe aux pilotes par la nouvelle commande 8 (ENTREE) d'AUDIOSTRATEGY : SBAUDIO.DLL (mélangeur de la Sound Blaster 16 et de la Sound Blaster Pro), ICHAUDIO.DLL (registres 0Eh et 1Ah du codec AC'97) et ESAUDIO.DLL (mélangeur AK4531 de l'ES1370). La source choisie est remise à chaque ouverture de la carte pour l'enregistrement.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : Compteur de décibels, menu Mesure (Microphone, Entrée ligne, pondérations, temps)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DBMETER_MESURE.png" />

<img width="640" height="480" alt="OS2-Zero : Compteur de décibels, signal d'essai bruit rose à -20 dBFS, ligne 85 dB surlignée" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DBMETER_SIGNAL.png" />

<img width="640" height="480" alt="OS2-Zero : Compteur de décibels, afficheur en dB SPL estimé (81,7 dB SPL, Gêne, fatigue)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DBMETER_SPL.png" />

<img width="640" height="480" alt="OS2-Zero : Compteur de décibels, calculateur de décibels (8 192 → -12,04 dBFS)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DBMETER_CALCUL.png" />

<img width="640" height="480" alt="OS2-Zero : Compteur de décibels, étalonnage du micro" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DBMETER_ETALON.png" />

<img width="640" height="480" alt="OS2-Zero : Compteur de décibels en 16 couleurs (SET PMRESOLUTION=640x480x4)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DBMETER_16COUL.png" />

Essais dans QEMU :
<ul>
	<li><code>DBMETER /TEST</code> : 46 essais réussis sur 46. Sinus à 0 dBFS : crête 0,000, RMS -3,010 ; sinus à -20 dBFS : -23,000 LUFS à 48 et 44,1 kHz ; carré : -6,021 ; pondération A à 100 Hz : -19,17 dB ; pondération C à 100 Hz : -0,32 dB ; crête vraie d'un sinus à fs/4 décalé de 45° : +0,09 dBTP pour -3,01 dBFS d'échantillons ; calculateur : 8 192 → -12,041 dBFS, 1 Pa → 93,98 dB SPL. Les fichiers d'essai en WAV (24 bits, flottant, IMA ADPCM, MS ADPCM, µ-law), AIFF, AU, VOC, FLAC, RAW et MP3 d'un même signal donnent tous -23,0 LUFS (MP3 : -23,5) ; OGG et M4A sont refusés.</li>
	<li>Fichiers du CD-ROM, comparés à ffmpeg (filtre ebur128) : AURORE.MP3 -17,8 LUFS, crête -1,46 dBFS, LRA 1,1 LU (ffmpeg : les mêmes valeurs) ; DEMARRE.WAV -19,6 LUFS (ffmpeg : -19,6), LRA 3,3 LU (ffmpeg : 3,6) ; CLOCHE.WAV, un son de 2 s, -15,2 LUFS (ffmpeg : -17,0 ; une reprise du calcul hors d'OS2-Zero donne -15,24 : l'écart tient sans doute à la façon de compter les blocs incomplets d'un fichier aussi court).</li>
	<li>Mesure en direct avec la carte AC'97 de QEMU : enregistrement, silence affiché sous -120 dBFS, passage du micro à l'entrée ligne par le menu Mesure. Un sinus de 1 kHz envoyé à l'entrée de la carte émulée est bien mesuré (crête -6,0 dBFS), mais QEMU ne fournit dans cet environnement qu'une partie des échantillons : la justesse du niveau en direct reste à vérifier sur une vraie carte son. <code>MDMINPUT</code> a été essayé sur l'AC'97 et l'ES1370 de QEMU (l'enregistrement avance avec le micro et avec l'entrée ligne).</li>
</ul>

## Graveur CD/DVD (GRAVEUR.PAS)


<b>Nouveau.</b> Le <b>Graveur CD/DVD</b> du dossier <b>Multimédia</b> (icône d'un disque argenté et d'une flamme) fabrique des disques de données et des CD audio, crée et grave des images, copie et efface des disques. Il a l'allure d'OS/2 Warp 3 : menus <b>Fichier</b>, <b>Projet</b>, <b>Graveur</b>, <b>Options</b> et <b>Aide</b> (mnémoniques et raccourcis), boîtes grises, arbre du projet avec ses colonnes, jauge du support (CD 650/700 Mo, DVD 4,7/8,5 Go ou le disque inséré). Tout le programme est dans un seul fichier, <b>GRAVEUR.PAS</b>, compilé par OS2PC. Syntaxe : <code>GRAVEUR [projet.GRV | image.ISO]</code>.

<img width="640" height="480" alt="Graveur CD/DVD : projet de données" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GRAVEUR_DONNEES.png" />

<table>
	<tr><th>Fonction</th><th>Détails</th></tr>
	<tr><td>Disque de données</td><td>Image <b>ISO 9660</b> niveau 1 (noms 8.3 calculés et rendus uniques) avec un second arbre <b>Joliet</b> (noms longs de 64 caractères) ; disque amorçable <b>El Torito</b> sans émulation (comme le CD d'OS2-Zero) ou en émulation de disquette 1,2, 1,44 ou 2,88 Mo ; nom du volume, éditeur, préparateur (Projet - Propriétés). Projets enregistrés dans des fichiers texte <b>.GRV</b>.</td></tr>
	<tr><td>CD audio</td><td>Pistes <b>WAV</b> PCM : le format du CD (44,1 kHz, 16 bits, stéréo) est copié tel quel, les autres WAV PCM sont convertis à la volée (marqués *) ; les WAV compressés sont refusés avec la raison. Ordre des pistes (Monter, Descendre), pauses de 2 s, image <b>BIN/CUE</b>.</td></tr>
	<tr><td>Travaux</td><td>Créer une image ISO ou BIN/CUE, graver le projet (l'image est fabriquée en flux, sans fichier temporaire) ou une image ISO, copier un disque (dans un .ISO, puis le graver si demandé, ou directement d'un lecteur à un autre), effacer un disque réinscriptible (rapide ou complet), informations sur le disque et le graveur, éjecter ou recharger. Options : simulation, vérification après gravure, finalisation, éjection, méthode Auto/DAO/TAO, vitesse.</td></tr>
	<tr><td>Fenêtre de progression</td><td>Étapes cochées, barres de l'étape et de l'ensemble, débit, temps écoulé et restant, tampon du graveur, journal, bouton Annuler (le fichier partiel est supprimé). Le travail se fait dans un fil (<code>DosCreateThread</code>) : le bureau reste libre.</td></tr>
	<tr><td>Lecteurs</td><td>Lecteurs ATAPI en IDE (PIO) et en SATA AHCI. Les erreurs du lecteur (clé, ASC, ASCQ) sont traduites en français. Le lecteur qui porte le CD du système n'est pas pris comme graveur.</td></tr>
</table>

<b>Noyau.</b> Le Graveur parle au lecteur en commandes <b>MMC</b> (READ DISC INFORMATION, READ TOC, GET CONFIGURATION, WRITE, SEND CUE SHEET, BLANK, CLOSE SESSION...) par deux nouvelles opérations de <code>KrnDiskCtl</code> : <b>23</b> (liste et description des lecteurs ATAPI : <code>p1 = -1</code> rend 4D4D4300h + leur nombre) et <b>24</b> (une commande ATAPI de 12 octets au lecteur <code>p1</code>, avec ses données, son sens et l'état de détection du lecteur). Sans ces opérations (noyau plus ancien), le programme le dit et garde la création des images.

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MULTIMEDIA_GRAVEUR.png" width="400" alt="Dossier Multimédia"><br><i>L'objet Graveur CD/DVD dans le dossier Multimédia</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GRAVEUR.png" width="400" alt="Graveur CD/DVD"><br><i>Au démarrage : nouveau disque de données</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GRAVEUR_PROPRIETES.png" width="400" alt="Propriétés du disque"><br><i>Propriétés du disque : Joliet, El Torito</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GRAVEUR_IMAGE.png" width="400" alt="Création de l'image ISO"><br><i>Création de l'image ISO : fenêtre de progression</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GRAVEUR_AUDIO.png" width="400" alt="CD audio"><br><i>CD audio : pistes WAV (piste convertie marquée *)</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GRAVEUR_BINCUE.png" width="400" alt="Image BIN/CUE"><br><i>Image BIN/CUE du CD audio</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GRAVEUR_GRAVER.png" width="400" alt="Boîte Graver"><br><i>Boîte Graver : graveur, vitesse, méthode, options</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GRAVEUR_SIMULATION.png" width="400" alt="Simulation refusée"><br><i>Simulation dans QEMU : le CD-ROM n'est pas inscriptible</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GRAVEUR_INFOS.png" width="400" alt="Informations"><br><i>Informations sur le disque et le graveur (IDE)</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GRAVEUR_INFOS_SATA.png" width="400" alt="Informations SATA"><br><i>Le même lecteur en SATA AHCI</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GRAVEUR_COPIE.png" width="400" alt="Copier un disque"><br><i>Copier un disque : dans un fichier .ISO ou vers un graveur</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GRAVEUR_COPIE_SATA.png" width="400" alt="Copie en cours"><br><i>Copie d'un disque (lecteur SATA) vers COPIE.ISO</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GRAVEUR_EFFACER.png" width="400" alt="Effacer un disque"><br><i>Effacer un disque réinscriptible</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GRAVEUR_MENU_GRAVEUR.png" width="400" alt="Menu Graveur"><br><i>Le menu Graveur</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GRAVEUR_OPTIONS.png" width="400" alt="Menu Options"><br><i>Le menu Options</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GRAVEUR_AIDE.png" width="400" alt="Aide"><br><i>Aide générale</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GRAVEUR_APROPOS.png" width="400" alt="Informations sur le produit"><br><i>Informations sur le produit</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ARCHITEC_VUE6_MMC.png" width="400" alt="Architecture, schéma 6"><br><i>Application Architecture : commandes MMC 23/24 du noyau</i></td>
	</tr>
</table>

Essais faits dans QEMU : les images ISO produites sont lues par <code>isoinfo</code> et <code>xorriso</code> (ISO 9660 et Joliet corrects, « good »), les fichiers extraits sont identiques aux sources (dont un fichier de 60 Mo et un nom long) ; une ISO de tout C:\ avec OS2BOOT démarre OS2-Zero ; les images BIN/CUE ont les bonnes pistes (conversion 22,05 kHz 8 bits mono vérifiée) ; la copie d'un disque (lecteur IDE maître, IDE esclave, SATA AHCI) donne une image identique à l'original ; projets .GRV enregistrés et rouverts (1 053 fichiers). Limites : <b>aucune gravure réelle n'a été essayée</b> — QEMU n'émule pas de graveur (il refuse WRITE, BLANK, SEND CUE SHEET, CLOSE SESSION) ; les chemins de gravure, d'effacement et des DVD inscriptibles sont écrits d'après la norme MMC mais restent à essayer sur un vrai graveur (VirtualBox en mode passthrough ou un PC). Le texte de la fenêtre de progression est parfois rogné un instant (il se répare en 2 s au plus).

## Téléviseur (TV.PAS)

Le <b>Téléviseur</b> (TV.EXE, source [TV.PAS](https://github.com/gladir/OS2-0/blob/main/TV.PAS)) du dossier <b>Multimédia</b> est un syntoniseur TV dans l'apparence d'OS/2 Warp : menus Fichier, Canal, Source, Affichage, Enregistrement, Horaire et Aide, et un carnet à cinq onglets (<b>Télévision</b>, <b>Canaux</b>, <b>Horaire</b>, <b>Enregistrements</b>, <b>Syntoniseur</b>). Il choisit entre les modes <b>Antenne</b> (ATSC numérique 8VSB, canaux 2 à 36), <b>Air</b> (NTSC analogique, canaux 2 à 69) et <b>Câble</b> (QAM 64/256 et NTSC, canaux 1 à 135). Il cherche les canaux, change de canal (boutons, + et −, chiffres, « Aller au canal »), enregistre, programme des enregistrements et montre l'horaire télé tiré des tables PSIP (EIT et ETT). Tout est dans un seul fichier, <b>TV.PAS</b> : le pilote de la clé USB, le démultiplexeur MPEG-TS, le décodeur d'image MPEG-2 (repris d'ANYMP4) et le décodeur de son AC-3 (repris de VIDPLAY), joué par MDM.DLL.

<img width="640" height="480" alt="Téléviseur : canal 2.1 de démonstration" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TV_TELE.png" />

<b>Clé USB Mygica A681B.</b> Le Téléviseur pilote la clé Mygica (Geniatech) A681B (USB 1F4D:692F, ainsi que 1F4D:E691 PT682C et 1F4D:692A) par la pile USB de GAMEPAD.DLL (EHCI ou xHCI), qui a reçu pour cela un flux en bloc en sortie (<code>UsbStrWrite</code>, export n° 20 ; <code>UsbStrOpen</code> accepte un point de sortie ; genre de périphérique 12, « Syntoniseur TV USB »). Le pilote est écrit d'après les pilotes Linux mxl692 et dvbsky : commandes du pont sur le point 01h, réponses sur 81h, flux TS sur 82h. La puce MaxLinear MxL692 ne reçoit que l'ATSC (8VSB) et le QAM : <b>la clé ne capte pas le NTSC analogique</b>, malgré ce qu'en dit son annonce. Son micrologiciel (<code>dvb-demod-mxl692.fw</code>, propriétaire) n'est pas livré avec OS2-Zero : on le copie en <code>C:\TV\MXL692.FW</code> (ou <code>C:\TV\DVB-DEMOD-MXL692.FW</code>), ou on dépose le pilote Windows <code>cyDtv.sys</code> en <code>C:\TV\CYDTV.SYS</code>, où le Téléviseur retrouve et vérifie le micrologiciel. <b>Le pilote n'a pas encore été essayé avec une vraie clé</b> : les flux en bloc de GAMEPAD.DLL ont été vérifiés sur EHCI et xHCI avec une clé de stockage USB de QEMU (<code>TV /USBTEST</code>).

<b>Démonstration.</b> Sans clé (dans QEMU, par exemple), la barre d'état indique « Aucun syntoniseur Mygica A681B détecté » et tout ce qui est montré porte la mention DÉMONSTRATION. En Antenne, le canal RF 7 joue <code>C:\TV\DEMO.TS</code> (canaux 2.1 et 2.2 : mires MPEG-2 352×240 avec son AC-3 et vraies tables PSIP recalées sur l'heure actuelle ; les émissions sont fictives) et le canal RF 22 une mire numérique. En Air, les canaux 3, 9 et 12 sont des mires NTSC plus ou moins enneigées, avec une tonalité de 1 kHz. En Câble, 78-1 et 78-2 viennent de DEMO.TS et le canal 3 est une mire analogique.

<img width="640" height="480" alt="Téléviseur : grille horaire" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TV_HORAIRE.png" />

<table>
	<tr><th>Fonction</th><th>Détails</th></tr>
	<tr><td>Canaux</td><td>Recherche (F5) canal RF par canal RF, avec une barre de progression ; liste par mode (numéro, nom et nom long de la TVCT ou de la CVCT, RF, fréquence, modulation, programme), gardée dans <code>C:\TV\CANAUX.DAT</code>.</td></tr>
	<tr><td>Horaire</td><td>Grille de 3 heures par canal (EIT-0 à EIT-3) et descriptions (ETT) ; Horaire → Actualiser parcourt tous les canaux RF ; heure locale tirée de la STT ; gardé dans <code>C:\TV\HORAIRE.DAT</code>.</td></tr>
	<tr><td>Enregistrement</td><td>Enregistrer maintenant (R), arrêter (S), Enregistrer pendant…, programmer (canal, date, heure, durée, titre) ou Entrée sur une émission de la grille. Fichiers <code>C:\TV\MMJJHHMM.TS</code> (paquets du programme et ses tables PSIP), relus par Fichier → Ouvrir. Les enregistrements programmés (<code>C:\TV\PROGRAM.DAT</code>) se font tant que le Téléviseur est ouvert. Les mires de démonstration ne s'enregistrent pas.</td></tr>
	<tr><td>Autres</td><td>Image en BMP (<code>C:\TV\IMAGEnnn.BMP</code>), son coupé (M), retour au canal d'avant (Retour arr.), onglet Syntoniseur : état de la clé, compteurs du flux, journal du pilote.</td></tr>
	<tr><td>Ligne de commande</td><td><code>TV [/DEMO] [/TEST [/CON]] [/USBTEST] [fichier.TS]</code> : <code>/DEMO</code> force la démonstration, <code>/TEST</code> fait un essai sans fenêtre (sortie sur COM1 : recherche dans les trois modes, décodage de 2.1, tables PSIP, enregistrement et relecture), <code>/USBTEST</code> essaie les flux en bloc sur une clé de stockage USB.</td></tr>
</table>

Limites connues : les textes PSIP compressés par Huffman (A/65 annexe C) ne sont pas décodés ; la relecture d'un fichier n'affiche pas son horaire ; sous QEMU sans accélération, une partie des images B est sautée.

<img width="640" height="480" alt="L'objet Téléviseur dans le dossier Multimédia" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TV_DOSSIER.png" />
<img width="640" height="480" alt="Téléviseur : menu Source (Antenne, Air, Câble)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TV_MENU.png" />
<img width="640" height="480" alt="Téléviseur : recherche des canaux en mode Air" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TV_RECHERCHE.png" />
<img width="640" height="480" alt="Téléviseur : mire NTSC du canal 9 en mode Air (démonstration)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TV_AIR.png" />
<img width="640" height="480" alt="Téléviseur : mire numérique du canal 22.1" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TV_MIRE.png" />
<img width="640" height="480" alt="Téléviseur : liste des canaux" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TV_CANAUX.png" />
<img width="640" height="480" alt="Téléviseur : Aller au canal" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TV_ALLER.png" />
<img width="640" height="480" alt="Téléviseur : enregistrements" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TV_ENREG.png" />
<img width="640" height="480" alt="Téléviseur : programmer un enregistrement" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TV_PROG.png" />
<img width="640" height="480" alt="Téléviseur : ouvrir un enregistrement .TS" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TV_OUVRIR.png" />
<img width="640" height="480" alt="Téléviseur : onglet Syntoniseur" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TV_SYNTO.png" />

<b>Nouveau (optimiseur d'OS2PC).</b> TV.PAS est compilé avec <code>{$OPTIMIZATION REGVAR,PEEPHOLE}</code> (démultiplexage MPEG-TS, décodage et dessin de l'image avec leurs variables dans ESI, EDI et EBX) et ses routines <code>WrL</code>, <code>RdL</code>, <code>RdB</code> sont en <code>Register</code> : 335 360 → 290 304 octets (−13 %). Essai dans QEMU : la démonstration (mire animée, canal 2.1) s'affiche, et <code>TV /TEST</code> réussit (horaire, enregistrement et relecture de 49 images, recherche Air et Câble, aucune perte TS) ; pas d'essai avec un vrai syntoniseur.


<b>Nouveau (demande 306) : canal 0.1 « Feu de cheminée », fenêtre agrandissable et plein écran.</b> Le Téléviseur a maintenant un canal <b>local</b> 0.1 (nom court FOYER, source « Local (Feu) ») qui ne vient ni de l'antenne ni du câble : il est toujours en tête de la liste des canaux, dans les trois modes (Antenne, Air, Câble), avec ou sans syntoniseur et en démonstration, et il n'est jamais écrit dans <code>C:\TV\CANAUX.DAT</code>. On y va comme sur les autres canaux : Canal + / −, taper <code>0.1</code> puis Entrée, Entrée ou double clic dans la liste des canaux ; quand aucun canal n'a été trouvé, c'est lui qui est montré. L'horaire donne l'émission « Feu de cheminée » en continu, 24 heures sur 24 (onglet Télévision : « En continu, 24 h »). Le canal montre un feu de bûches dans une cheminée : un foyer voûté de briques sable et ocre (claveaux de l'arc, briques du fond et des côtés en perspective, âtre de pierre), trois bûches (l'écorce claire de celle de devant avec son bout coupé, ses cernes et ses fentes ; celles de derrière carbonisées « en peau de crocodile », dont les fentes rougeoient), un lit de braises, des flammes jaune-blanc au cœur, orange puis rouges aux bords, qui montent haut au centre et restent basses sur les côtés, et la lumière du feu qui vacille doucement sur les briques. Rien n'y est brusque : les flammes ondulent lentement, de rares étincelles montent, et la bûche du milieu s'affaisse un peu toutes les 4 à 12 minutes ; le bruit qui anime les flammes ne se répète pas, même après des heures. Le son est celui du feu de bois, et rien d'autre : grondement doux, froissement des flammes, crépitements et petits claquements au hasard, et de temps en temps le sifflement de la sève ; le son coupé (M) et le volume du Téléviseur s'appliquent.

<img width="640" height="480" alt="Téléviseur : canal 0.1 Feu de cheminée" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TV_FOYER.png" />
<img width="640" height="480" alt="Téléviseur : le canal 0.1 en plein écran" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TV_FOYER_PLEIN.png" />

La fenêtre du Téléviseur a maintenant une <b>bordure de taille et un bouton Agrandir</b> : le cadre de l'image, les colonnes de droite et les boutons suivent la taille de la fenêtre (632 × 420 au moins), et les images (MPEG-2, mires, feu) sont produites directement à la taille du cadre, pour garder le chemin rapide de GpiDrawBits. <b>Affichage → Plein écran</b> (F11, Alt+Entrée, ou double clic sur l'image) fait disparaître le cadre, le titre, le menu et les onglets : seule l'image reste, sur tout l'écran ; Échap, F11, Alt+Entrée ou un double clic reviennent à la fenêtre (agrandie de nouveau si elle l'était). Le plein écran vaut pour tous les canaux.

<img width="640" height="480" alt="Téléviseur : le canal 0.1 en tête de la liste des canaux" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TV_FOYER_CANAUX.png" />
<img width="640" height="480" alt="Téléviseur : horaire, Feu de cheminée en continu sur 0.1" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TV_FOYER_HORAIRE.png" />
<img width="800" height="600" alt="Téléviseur : fenêtre agrandie (écran de 800 x 600)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TV_AGRANDIE.png" />
<img width="640" height="480" alt="Téléviseur : le canal 0.1 sur un écran de 16 couleurs (tramage)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TV_FOYER_16.png" />

Comment c'est fait (tout dans TV.PAS, en nombres entiers seulement, sans virgule flottante) :

<table>
	<tr><th>Partie</th><th>Détails</th></tr>
	<tr><td>Canal</td><td>Genre <code>kdFire</code>, origine <code>orLocal</code> : <code>EnsureFire</code> l'ajoute après la lecture de <code>CANAUX.DAT</code> et après une recherche ; <code>ChVisible</code> le montre dans tous les modes ; <code>SaveChans</code> et <code>SaveGuide</code> le sautent. L'horaire (<code>SynthGuide</code>) est une émission de 24 heures par jour. Après une recherche ou un changement de mode, le premier canal reçu est préféré au 0.1.</td></tr>
	<tr><td>Image</td><td>Le fil de la source (<code>pkFire</code>, au plus 20 images/s) appelle <code>FoFrame</code>. La scène fixe (briques, bûches, braises) est dessinée une fois par taille d'image (<code>FoPrepare</code>, 0,3 s en 448 × 336) avec, pour chaque point, sa zone et son occlusion. À chaque image : grille de chaleur de 96 × 84 cases faite de 11 langues de flamme (enveloppes gaussiennes qui s'amincissent en montant, hauteurs en marche aléatoire lente, balancement) érodées par un bruit de valeur fractal qui défile vers le haut (décalages pris modulo 65 536 : rien ne déborde au fil des heures), lissée dans le temps et par un filtre [1 2 1] ; agrandissement bilinéaire ; couleurs du corps noir ajoutées à la scène éclairée par la lumière du feu ; pulsation lente des braises et des fentes ; étincelles. Au-delà de 520 000 points, l'image est calculée à demi-résolution et doublée.</td></tr>
	<tr><td>16 couleurs</td><td>La profondeur de l'écran est lue par <code>DevQueryCaps</code> ; en 16 couleurs, l'image est tramée (matrice de Bayer 4 × 4 entre deux couleurs du VGA, table de 64 Ko) et devient une image de 8 bits par point à palette, recopiée par le chemin rapide de PMGPI (sans recherche de la couleur la plus proche pour chaque point). Fichier → Enregistrer l'image (BMP) écrit alors un BMP de 8 bits à 16 couleurs.</td></tr>
	<tr><td>Son</td><td><code>SfFill</code>, dans le fil du son à la place de la tonalité des mires, puis MDM.DLL (<code>MdmStream</code> / <code>MdmFeed</code>) comme le son AC-3 : bruit brun filtré (grondement), froissement de 300 à 1 200 Hz modulé par le vacillement, 16 voix de crépitement (bruit dérivé sous enveloppe, résonateurs amortis de 350 à 2 050 Hz pour les claquements), à un rythme de 3 à 13 événements par seconde qui varie lentement, grappes de micro-crépitements, un claquement toutes les 6 secondes en moyenne, et le sifflement de la sève (bruit filtré et sifflement doux) environ toutes les 75 secondes.</td></tr>
	<tr><td>Fenêtre</td><td><code>FCF_SIZEBORDER</code> et <code>FCF_MAXBUTTON</code> ; <code>WM_SIZE</code> appelle <code>Layout</code>, qui recalcule la zone cliente, l'image en mémoire de la fenêtre (allouée à la taille de l'écran), le cadre de l'image (<code>VidBoxW</code> × <code>VidBoxH</code>, lus par les fils qui produisent les images : <code>BoxFit</code>) et la place des boutons. Le plein écran (<code>SetFull</code>, comme le NES) place le cadre de la fenêtre hors de l'écran par <code>WinCalcFrameRect</code> pour que la zone cliente couvre tout l'écran.</td></tr>
</table>

L'enregistrement du canal 0.1 est refusé par une boîte (R, Enregistrer pendant…, programmer, ou Entrée sur l'émission de l'horaire) : tout est calculé en direct, il n'y a pas de flux MPEG-2 à écrire, et le feu est là 24 heures sur 24. <code>TV /TEST</code> essaie aussi le canal 0.1 : place dans la liste, horaire, images par seconde en 448 × 336, en 640 × 480 et tramé en 16 couleurs, son produit, coût d'une image sans limite de cadence.

Essais dans QEMU (<code>-vga std</code>, 256 Mo, carte son SB16 et sortie <code>-audiodev wav</code>) :

<ul>
	<li><code>TV /TEST</code> : 0.1 en tête de la liste dans les trois modes ; 20,0 images/s en 448 × 336 et 19,3 à 19,8 en 640 × 480 (limite de 20), 16,5 en 640 × 480 tramé en 16 couleurs ; une image coûte de 21 à 34 ms en 448 × 336 et de 36 à 46 ms en 640 × 480 sans limite de cadence (deux essais) ; scène préparée en 0,3 s (448 × 336) et 0,6 s (640 × 480) ; son produit (environ 391 000 échantillons en 8 s à 48 000 Hz).</li>
	<li>Écran 640 × 480 en couleurs vraies : 18 à 20 images/s dans la fenêtre, 15,5 à 18,8 en plein écran ; écran de 800 × 600 : 15,8 images/s dans la fenêtre agrandie, 11,3 en plein écran. Le bureau reste utilisable (menus, onglets, changement de canal). Quinze minutes sans interruption sur le canal 0.1 : de 18,7 à 20 images/s du début à la fin.</li>
	<li>Écran de 16 couleurs (<code>SET PMRESOLUTION=640x480x4</code>) : 11,8 images/s dans la fenêtre, 5 à 8 en plein écran (la recopie d'une image de 640 × 480 vers les plans du VGA prend 50 à 90 ms).</li>
	<li>Son (140 s du fichier WAV de QEMU) : crête à −13,7 dBFS, niveau moyen −42,6 dBFS (doux), environ 2,2 crépitements nets par seconde, énergie répartie de 20 Hz à 20 kHz, aucune musique ni tonalité, aucune répétition (corrélation de l'enveloppe au plus 0,046 entre 5 et 70 s), pas de trou pendant le feu, sauf aux changements de canal et, dans un des essais, un trou de 0,1 s au passage en plein écran ; M coupe le son et le rend.</li>
	<li>Agrandir, plein écran (F11, Alt+Entrée, menu, double clic), retour (Échap, double clic, Alt+Entrée), plein écran depuis la fenêtre agrandie et retour à la fenêtre agrandie ; les canaux de démonstration 2.1 et 22.1 s'affichent toujours.</li>
</ul>

Limites : en 16 couleurs, le tramage ne rend qu'une partie des briques et le plein écran est lent ; au-delà de 640 × 480, le plein écran passe sous 15 images/s ; PMWIN n'impose pas de taille minimale au cadre (une fenêtre rendue plus petite que 632 × 420 garde la mise en page de départ, coupée à droite et en bas) ; le Téléviseur n'a pas de liste de favoris. L'essai n'a pas été fait sur une vraie machine ni avec une vraie clé.

<b>Corrigé (demande 305) : son muet avec la carte AC97.</b> Avec la carte Intel AC'97 (<code>-device AC97</code> dans QEMU), le Téléviseur ne jouait qu'une seconde de son puis restait muet (canal 0.1 Feu de cheminée comme son AC-3 du canal 2.1), alors que tout marchait avec la Sound Blaster 16. Le défaut n'était pas dans TV.PAS mais dans <a href="Matériel-et-multimédia#multimédia--audio-numérique-digaudiopas-mdmdll-et-pilotes-des-cartes-son">MDM.DLL</a> : la routine <code>MulDiv</code> (A × B / C) calculait le reste <code>(A Mod C) × B</code> sur 32 bits, qui déborde dès que B et C dépassent 46 340. L'AC'97 (fréquence variable, VRA) joue le son du Téléviseur à 48 000 Hz : pendant 7 % de chaque seconde, la position rendue par <code>MDMFEED</code> reculait d'environ 1,86 s (ou retombait à 0 la première seconde) ; le Téléviseur, qui ne garde que 0,7 s d'avance, croyait alors avoir trop d'avance et jetait le son décodé. La Sound Blaster 16 (44 100 Hz au plus) restait juste sous la limite. Le reste se calcule maintenant sur 64 bits (IMUL/IDIV) ; TV.PAS n'a pas changé.

Mesures dans QEMU (<code>-audiodev wav</code>, <code>TV /TEST</code>, environ 58 s de son capturé) : AC97 avant, son pendant 0,9 s seulement (moyenne 11,7 sur tout l'essai) et « son : 0 echantillons, crete 0 » pour le canal 0.1 ; après, les deux cartes essayées en même temps (même charge de la machine) donnent le même résultat : AC97, moyenne 204,6, crête 3 672, canal 0.1 : 391 168 échantillons (crête 8 226) ; SB16, moyenne 199,4, crête 4 795, canal 0.1 : 390 144 échantillons (crête 7 703). Les courts silences du canal 2.1 (décodage AC-3 en retard dans QEMU sans accélération) sont comparables avec les deux cartes (aux mêmes moments, de 10 à 330 ms ; plutôt moins avec l'AC97).

### Nouveau (demande 306) : canal 0.2 Météo

Le Téléviseur a un deuxième canal <b>local</b>, le <b>0.2 « Météo »</b> (nom court METEO, source « Local (Météo) »), rangé juste après le 0.1 et branché comme lui : il est dans la liste des canaux des trois modes (Antenne, Air, Câble), avec ou sans syntoniseur et en démonstration, il n'est jamais écrit dans <code>C:\TV\CANAUX.DAT</code>, on y va par Canal + / −, en tapant <code>0.2</code> puis Entrée, ou depuis la liste, et l'horaire donne « Météo en continu » 24 heures sur 24. C'est une émission météo sans fin, présentée par une <b>présentatrice en dessin animé aux cheveux blonds</b> (un dessin original fait pour OS2-Zero, veste rouge) : elle cligne des yeux, parle, montre la carte du bras, change de pose à chaque segment et s'excuse quand les données manquent.

<img width="640" height="480" alt="Téléviseur : canal 0.2 Météo, conditions actuelles à Montréal" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TV_METEO.png" />
<img width="640" height="480" alt="Canal 0.2 en plein écran : carte du monde, la présentatrice montre Reykjavik" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TV_METEO_CARTE.png" />

<b>Les données</b> viennent d'<a href="https://open-meteo.com/">Open-Meteo</a> (API gratuite et sans clé, données CC BY 4.0), par <code>api.open-meteo.com/v1/forecast</code>, comme dans l'exemple <code>?latitude=45.50&amp;longitude=-73.57&amp;current=temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m</code>. Deux requêtes à plusieurs coordonnées (Open-Meteo rend alors un tableau JSON) : les villes du <b>pays courant</b> (conditions actuelles avec <code>is_day</code>, et prévisions de 5 jours : <code>daily=weather_code,temperature_2m_max,temperature_2m_min</code>, <code>timezone=auto</code>), puis <b>20 grandes villes du monde</b> (Paris, Londres, Reykjavik, New York, Los Angeles, Mexico, Rio de Janeiro, Buenos Aires, Le Caire, Lagos, Nairobi, Johannesburg, Moscou, Dubaï, Mumbai, Pékin, Tokyo, Singapour, Sydney, Anchorage). Le pays courant est celui de <code>COUNTRY=</code> dans CONFIG.SYS (variable COUNTRY du noyau ; <code>SET METEOPAYS=33</code> le remplace) ; sans elle, le Canada (Montréal, 45,50 / −73,57). 47 pays, ceux des langues d'OS2-Zero et quelques autres, ont chacun jusqu'à 8 grandes villes en table (298 villes). Les codes WMO (<code>weather_code</code>) donnent un texte en français et un pictogramme dessiné : soleil (lune la nuit), éclaircies, nuages, brouillard, bruine, pluie, neige, averses, orage.

<b>L'émission</b> est une boucle de cinq segments (12 à 18 s chacun) : <b>conditions actuelles</b> de la grande ville du pays (température, ressenti, humidité, vent, heure locale), <b>prévisions</b> de 4 jours (maximum, minimum, ciel), <b>villes du pays</b>, <b>carte du monde</b> (contours des continents dessinés pour OS2-Zero, projection de Miller ; un cercle montre chaque ville à tour de rôle, la présentatrice la désigne du bras et un cartouche donne le temps, l'heure locale et le vent) et <b>grandes villes du monde</b> avec leur heure locale (tirée de l'en-tête <code>Date:</code> de la réponse et du décalage <code>utc_offset_seconds</code>). Un bandeau défile en bas (toutes les villes), l'heure et la date sont en haut à droite, avec le logo « 0.2 MÉTÉO ». Une musique d'ambiance douce, composée et calculée par le Téléviseur (nappe, basse et arpège avec écho), accompagne l'émission ; M (son coupé) et le volume s'appliquent.

<img width="640" height="480" alt="Canal 0.2 : prévisions de 4 jours" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TV_METEO_PREVISIONS.png" />
<img width="640" height="480" alt="Canal 0.2 : villes du pays courant (Canada)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TV_METEO_PAYS.png" />
<img width="640" height="480" alt="Canal 0.2 : grandes villes du monde et leur heure locale" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TV_METEO_VILLES.png" />
<img width="640" height="480" alt="Canal 0.2 en plein écran : conditions actuelles" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TV_METEO_ACTUEL.png" />

<b>Sans Internet</b>, ou quand la demande échoue (pas de réseau, nom introuvable, pas de réponse, erreur HTTP, JSON illisible, erreur rendue par Open-Meteo), le canal fait comme une vraie station : une mire assombrie, la carte « <b>Nous éprouvons des difficultés techniques</b> — Veuillez rester à l'écoute », la raison de l'échec et le compte à rebours du nouvel essai, la présentatrice gênée (sourcils tristes, goutte de sueur). Le nouvel essai se fait toutes les 60 secondes ; dès que les données arrivent, l'émission reprend. Si des données récentes existent déjà (moins de 6 heures), elles restent affichées quand une mise à jour échoue (heure de la dernière mise à jour à l'écran, nouvel essai dans 5 minutes). Sinon, les données sont mises à jour toutes les 20 minutes, et seulement tant que le canal 0.2 est regardé.

<img width="640" height="480" alt="Canal 0.2 sans Internet : Nous éprouvons des difficultés techniques" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TV_METEO_DIFFICULTES.png" />
<img width="640" height="480" alt="Canal 0.2 dans la fenêtre : nom introuvable, nouvel essai dans 34 s" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TV_METEO_DIFF_FENETRE.png" />

L'enregistrement du canal 0.2 est refusé par une boîte, comme pour le 0.1 (R, Enregistrer pendant…, programmer, Entrée sur l'émission de l'horaire) : tout est calculé en direct, il n'y a pas de flux MPEG-2 à écrire.

<img width="640" height="480" alt="Canal 0.2 : l'enregistrement est refusé" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TV_METEO_ENREG.png" />
<img width="640" height="480" alt="Liste des canaux : 0.1 Feu de cheminée puis 0.2 Météo" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TV_METEO_CANAUX.png" />
<img width="640" height="480" alt="Horaire : Météo en continu sur 0.2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TV_METEO_HORAIRE.png" />
<img width="640" height="480" alt="Canal 0.2 sur un écran de 16 couleurs (tramage)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TV_METEO_16.png" />

Comment c'est fait (tout dans TV.PAS, en nombres entiers seulement) :

<table>
	<tr><th>Partie</th><th>Détails</th></tr>
	<tr><td>Canal</td><td>Genre <code>kdWeather</code>, origine <code>orLocal</code> : <code>EnsureWeather</code> l'ajoute après <code>EnsureFire</code> ; <code>FireChan</code> et <code>WeatherChan</code> distinguent les deux canaux locaux par leur genre. La source <code>pkWeather</code> du fil de la source produit au plus 15 images/s (<code>WeatherProduce</code>, toutes les 66 ms).</td></tr>
	<tr><td>Réseau</td><td>Un fil à part (<code>MeThread</code>, préempté) ne travaille que si le canal est regardé : il charge <code>TCPIP32.DLL</code> et <code>TLS32.DLL</code> à la demande (<code>DosLoadModule</code> : le Téléviseur démarre sans elles), demande en HTTPS (port 443), puis en HTTP (port 80) si la poignée de main TLS échoue. Les appels de TCPIP32 attendent par <code>DosSleep</code> : ni le bureau ni l'image ne se figent pendant une demande. Réponse lue jusqu'à 256 Ko ; en-têtes <code>Date:</code>, <code>Content-Length</code> et contenu « chunked ». Les données sont publiées sous un compteur (impair pendant la copie) que lit le fil de l'image.</td></tr>
	<tr><td>JSON</td><td>Lecteur propre (<code>MeParse</code>) : un objet (un lieu) ou un tableau d'objets (plusieurs lieux), <code>current</code>, <code>daily</code>, <code>utc_offset_seconds</code>, <code>error</code> / <code>reason</code> ; nombres gardés en dixièmes (exposant, <code>null</code>), sans virgule flottante.</td></tr>
	<tr><td>Image</td><td>Scène de référence de 640 × 480 ramenée à la taille du cadre (bilinéaire, ou copie directe en 640 × 480 ; tramée en 16 couleurs comme le 0.1). Le fond de chaque segment est gardé en mémoire et refait seulement au changement de segment, de données ou de minute ; chaque image ajoute la présentatrice, le bandeau, l'heure et les parties animées. Polygones antialiasés (coordonnées en 1/16 de point, 4 sous-rangées), ellipses, membres arrondis, texte agrandi lissé à partir de la police 8 × 16, tables de sinus et d'arc tangente.</td></tr>
	<tr><td>Présentatrice</td><td><code>MeGirl</code> : cheveux blonds (calotte, frange, mèches sur les épaules), yeux bleus qui clignent toutes les 2,4 à 5,6 s, bouche à quatre ouvertures pendant qu'elle parle, bras en deux segments dont les angles glissent vers la pose voulue (montrer la carte, présenter, mains jointes, s'excuser).</td></tr>
	<tr><td>Son</td><td><code>MuFill</code> dans le fil du son (<code>ToneOn = 3</code>), comme le feu du 0.1 : 84 temps par minute, Fa majeur 7, Ré mineur 9, Si bémol majeur 7, Do 9 suspendu (deux mesures chacun), sinus par table de 1 024 points, écho à la croche pointée ; crête d'environ −15 dBFS.</td></tr>
</table>

<b>Pour essayer sans Internet</b> : <code>SET METEOHOTE=hôte:port</code> (HTTP) ou <code>SET METEOHOTE=https://hôte:port</code> dans CONFIG.SYS fait demander les données à un autre serveur qu'<code>api.open-meteo.com</code>, avec le même chemin <code>/v1/forecast?...</code> ; dans QEMU (<code>-nic user</code>), <code>10.0.2.2</code> est la machine hôte. Les essais ont été faits ainsi, avec un petit serveur sur l'hôte (en HTTP et en HTTPS) qui rend des réponses au format d'Open-Meteo pour les coordonnées demandées, en contenu « chunked ». <code>TV /TEST</code> essaie aussi le canal 0.2 sur COM1 : lecture de réponses d'essai incluses dans le programme (un lieu avec prévisions, trois lieux dont un <code>null</code> et un exposant, erreur d'Open-Meteo, JSON tronqué), codes WMO, pays courant, musique, place dans la liste, horaire, demande au réseau (ou difficultés techniques), images par seconde et coût de chaque segment.

Essais dans QEMU (<code>-vga std</code>, 256 Mo, AC97, carte E1000) :

<ul>
	<li><code>TV /TEST</code> sans carte réseau : toutes les lectures JSON réussies ; « Réseau indisponible (carte, DHCP) » en 90 ms, segment « difficultés techniques », nouvel essai dans 58 s ; 14,2 images/s en 448 × 336 et en 640 × 480 tramé en 16 couleurs (limite 15) ; une image coûte de 33 à 58 ms en 640 × 480 selon le segment (fond refait en 60 à 100 ms), 37 ms en 448 × 336.</li>
	<li><code>TV /TEST</code> avec <code>METEOHOTE=10.0.2.2:18306</code> (serveur d'essai, réponses « chunked ») : les deux requêtes (8 villes du Canada avec prévisions, 20 villes du monde) en 1,24 s, DHCP compris ; heure UTC lue dans <code>Date:</code> ; 14,0 images/s en 448 × 336, 10,8 en 640 × 480 tramé ; musique jouée (223 232 échantillons à 48 000 Hz).</li>
	<li>En HTTPS par TLS32.DLL (<code>METEOHOTE=https://10.0.2.2:18443</code>, serveur d'essai avec certificat auto-signé) : les deux requêtes en 1,77 s, mêmes données ; 13,0 images/s en 448 × 336.</li>
	<li>Bureau en couleurs vraies : 12,5 à 13,7 images/s dans la fenêtre ; menus, onglets, horaire et changement de canal restent utilisables pendant les demandes. Sans <code>METEOHOTE</code>, avec la carte réseau de QEMU mais sans accès à Internet : « Nom introuvable : api.open-meteo.com » et l'écran des difficultés techniques.</li>
	<li>Écran de 16 couleurs (<code>SET PMRESOLUTION=640x480x4</code>) : 9,8 images/s dans la fenêtre ; tout reste lisible, mais le tramage rend gris les tons doux (peau, ciel, continents).</li>
</ul>

Limites : <b>la vraie API d'Open-Meteo n'a pas pu être appelée pendant les essais</b> (l'environnement de construction n'a pas accès à <code>api.open-meteo.com</code>) : le format des réponses suit la documentation d'Open-Meteo et l'exemple de la demande, le chemin HTTPS a été vérifié avec un serveur d'essai local (certificat auto-signé), le repli de HTTPS vers HTTP sur le port 80 ne l'a pas été ; TLS32.DLL ne vérifie pas les certificats et ne sert qu'une connexion à la fois. La présentatrice est un dessin simple (pas d'animation des jambes) ; les grandes villes du monde sont fixes ; il n'y a pas de choix de ville dans l'interface (seulement <code>SET METEOPAYS=</code>).
