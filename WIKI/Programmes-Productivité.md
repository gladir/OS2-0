Le dossier **Productivité** du bureau regroupe les applications de bureautique et de gestion. L'Explorateur OS2-Zero, la Calculatrice, Paint, WorDium, Excelsior et Outlink, rangés eux aussi dans ce dossier, sont décrits dans [Applications principales](Applications-principales).

**Sur cette page :**

- [Productivité : Maximilien CRM, Sample Accounting, Acrodoc, News Master et PresentPoint (APPS)](#productivité--maximilien-crm-sample-accounting-acrodoc-news-master-et-presentpoint-apps)
- [Bloc-notes (APPS/NOTEPAD.PAS)](#bloc-notes-appsnotepadpas)
  - [Onglets du Bloc-notes (nouveau)](#onglets-du-bloc-notes-nouveau)
- [Traducteur de langue (APPS/TRANSLAT.PAS) : ARGOS-TRANSLATE pour le Presentation Manager](#traducteur-de-langue-appstranslatpas--argos-translate-pour-le-presentation-manager)
- [CorailDRAW (APPS/CORELDRW.PAS) : dessin vectoriel de CloneDRAW pour le Presentation Manager](#coraildraw-appscoreldrwpas--dessin-vectoriel-de-clonedraw-pour-le-presentation-manager)
- [PhotoEditor (APPS/PSP.PAS) : retouche d'images de CloneDRAW pour le Presentation Manager](#photoeditor-appspsppas--retouche-dimages-de-clonedraw-pour-le-presentation-manager)
- [Horloge (HORLOGE.PAS)](#horloge-horlogepas)
- [Calendrier (CALENDAR.PAS)](#calendrier-calendarpas)
- [Carnet d'adresses (APPS/CARNET.PAS)](#carnet-dadresses-appscarnetpas)
- [Davidson Project (APPS/DAVIDSON.PAS) : gestion de projets d'OFFICE-0](#davidson-project-appsdavidsonpas--gestion-de-projets-doffice-0)
- [Accès (APPS/ACCES.PAS) : bases de données d'OFFICE-0](#accès-appsaccespas--bases-de-données-doffice-0)
- [AutraCAD (APPS/AUTRACAD.PAS) : dessin assisté par ordinateur de CloneDRAW](#autracad-appsautracadpas--dessin-assisté-par-ordinateur-de-clonedraw)
- [Edit (EDIT.PAS) : éditeur en mode texte de Pasdows95](#edit-editpas--éditeur-en-mode-texte-de-pasdows95)
- [Zero 1-2-3 (123.PAS) : tableur en mode texte façon Lotus 1-2-3](#zero-1-2-3-123pas--tableur-en-mode-texte-façon-lotus-1-2-3)
- [Zero dBASE (DBASE.PAS) : bases de données en mode texte façon dBASE III Plus](#zero-dbase-dbasepas--bases-de-données-en-mode-texte-façon-dbase-iii-plus)

## Productivité : Maximilien CRM, Sample Accounting, Acrodoc, News Master et PresentPoint (APPS)


Le dossier <b>Productivité</b> du bureau reçoit cinq applications du dépôt <b>OFFICE-0</b>, portées vers Presentation Manager avec l'apparence d'OS/2 et ses menus, chacune en un seul fichier source du dossier <b>APPS</b> :

<table>
	<tr><th>Application</th><th>Source</th><th>Contenu</th><th>Composants d'OS/2</th></tr>
	<tr><td>Maximilien CRM</td><td><code>APPS/MAXIMIZE.PAS</code> (MAXIMIZE.EXE)</td><td>Gestion des relations clients (clone de Maximizer CRM) : moteur MyISAM (.frm, .MYD, .MYI) et SQL intégrés, carnet d'adresses, contacts, notes, journée de travail, opportunités, hotlist, calendrier, courriels, bibliothèque de documents, commandes (OrderDesk), plans d'action, publipostage, rapports, console SQL ; accueil (exemple, nouveau CRM vide, CRM existant).</td><td>Barre de menus de PM (neuf menus, coches), menu contextuel de PM (clic droit, F9) avec ses sous-menus et ses choix grisés, fiches de PM (étiquettes, champs de saisie, cases à cocher, boutons de liste, barre de défilement, Tab et Maj+Tab, F2, F4), listes de PM, visionneuse de rapports avec barres de défilement de PM, boîtes de message et de saisie de PM ; tables, éditeur de texte, chronomètre et À propos dans des fenêtres de PM à part avec de vrais boutons ; boutons de PM sur l'écran d'accueil ; titre de la fenêtre = nom du CRM ouvert.</td></tr>
	<tr><td>Sample Accounting</td><td><code>APPS/SIMPLY.PAS</code> (SIMPLY.EXE)</td><td>Comptabilité (clone de Simply Accounting) : grand livre, comptes, fournisseurs, clients, paie, inventaire, projets, transactions, conciliation, rapports (bilan, état des résultats, journaux), graphiques.</td><td>Barre de menus de PM (neuf menus), fenêtres de la version DOS refaites en contrôles de PM (champs, cases, listes déroulantes, boutons, onglets), boîtes de message de PM.</td></tr>
	<tr><td>Acrodoc</td><td><code>APPS/ACROBAT.PAS</code> (ACROBAT.EXE)</td><td>Visionneuse et éditeur PDF (clone d'Acrobat) : filtres Flate, ASCIIHex, ASCII85, polices, images JPEG, JPEG 2000, JBIG2, CCITT, dégradés, calques ; commentaires (texte, note, surlignage, crayon, formes, tampon, signature, biffure), pages (insertion, rotation, recadrage, filigrane, numérotation), recherche, vignettes, enregistrement incrémental, exportation en texte et en BMP.</td><td>Barre de menus de PM (six menus, coches et choix grisés), rendu dans une image de 256 couleurs (cube 6 x 6 x 6 et gris), formulaires de PM (champs, listes déroulantes, cases à cocher, échantillons de couleur), boîte de fichiers de PM, boîtes de message de PM ; sélecteur de couleurs et boîtes d'information (À propos avec son illustration) dans des fenêtres de PM à part.</td></tr>
	<tr><td>News Master</td><td><code>APPS/NEWS.PAS</code> (NEWS.EXE)</td><td>Mise en page de journaux (clone de NewsMaster) : pages, colonnes, titres, textes, images, polices, impression.</td><td>Barre de menus de PM, menu principal et boîtes de la version DOS en boîtes de PM (boutons, saisies), boîte de fichiers de PM.</td></tr>
	<tr><td>PresentPoint</td><td><code>APPS/POWERPNT.PAS</code> (POWERPNT.EXE)</td><td>Présentations (clone de PowerPoint) : diapositives, texte, formes vectorielles, thèmes, transitions, animations, diaporama, mode plan.</td><td>Barre de menus de PM sur deux lignes (dix menus), boîte de fichiers de PM, boîtes de message et de saisie de PM.</td></tr>
</table>

<img width="640" height="480" alt="Le dossier Productivité du bureau" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PRODUCTIVITE_OFFICE.png" />

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MAXIMIZE.png" width="400" alt="Maximilien CRM"><br><i>Maximilien CRM : carnet d'adresses</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MAXIMIZE_FICHE.png" width="400" alt="Maximilien CRM : fiche de PM"><br><i>Fiche de PM (liste F4 « Statut »)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MAXIMIZE_MENU.png" width="400" alt="Maximilien CRM : menu contextuel de PM"><br><i>Menu contextuel de PM (clic droit)</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MAXIMIZE_TABLE.png" width="400" alt="Maximilien CRM : table des utilisateurs"><br><i>Table des utilisateurs dans sa fenêtre de PM</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SIMPLY.png" width="400" alt="Sample Accounting"><br><i>Sample Accounting</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ACROBAT.png" width="400" alt="Acrodoc"><br><i>Acrodoc : LETTRE.PDF</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ACROBAT_FORMULAIRE.png" width="400" alt="Acrodoc : formulaire de PM"><br><i>Acrodoc : formulaire de PM (filigrane)</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ACROBAT_APROPOS.png" width="400" alt="Acrodoc : À propos"><br><i>Acrodoc : À propos</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NEWS.png" width="400" alt="News Master"><br><i>News Master : menu principal</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/POWERPNT.png" width="400" alt="PresentPoint"><br><i>PresentPoint</i></td>
	</tr>
</table>

Les cinq programmes partagent la couche d'OS/2 du dossier Science (unité Graph, Crt et souris sur la file de messages de PM, image en mémoire montrée par <code>GpiDrawBits</code>) ; la barre de titre et la barre de menus qu'ils dessinaient sont celles d'OS/2. Les fenêtres de PM communes (boucle modale qui garde sa boîte, vue dessinée dans une fenêtre de PM à part dont les boutons sont de vrais boutons de PM transmis au bouton dessiné, l'image d'avant revenant dans la fenêtre principale à la fermeture) servent à Maximilien CRM et à Acrodoc. <b>PMWIN</b> resserre l'espacement des titres d'une barre de menus qui ne tient pas sur une ligne, puis la répartit sur plusieurs lignes (Sample Accounting, PresentPoint) ; <code>WinCalcFrameRect</code> en tient compte.

Ce travail a corrigé deux défauts d'<b>OS2PC</b>, valables pour tous les programmes : <code>FillChar(X, N, ' ')</code> remplissait avec l'octet de poids faible de l'adresse de la chaîne <code>' '</code> au lieu du code du caractère (les champs vides des fiches de Maximilien CRM contenaient des <code>ÿ</code>) ; <code>With F(I)^ Do</code>, où <code>F</code> est une fonction qui rend un pointeur, n'était pas reconnu et les champs étaient pris pour des variables globales (Acrodoc l'emploie 29 fois). Le <code>FindNext</code> d'Acrodoc (recherche du texte suivant), du même nom que <code>FindNext(SR)</code> de l'unité DOS, est renommé.

<b>Optimisé (demande 331) : registres d'OS2PC (Acrodoc).</b> La directive <code>{$OPTIMIZATION REGVAR,PEEPHOLE}</code> est active dans tout ACROBAT.PAS (variables locales dans ESI, EDI et EBX) et <code>Register</code> est posé sur 56 petites routines appelées très souvent (<code>WrB</code>, <code>Plot</code>, <code>PutPixel</code>, <code>GetPixel</code>, <code>IMin</code>, <code>IMax</code>, <code>ObjP</code>, <code>PgP</code>, <code>ScrCol</code>, <code>CharW</code>, <code>MXp</code>, <code>MYp</code>, <code>IsWs</code>, <code>HexVal</code>, <code>GetBits</code>, <code>JDClamp</code>...), toutes vérifiées dans le listage <code>-asm</code> (entrée <code>NOM_R</code>). Algorithmes améliorés sans changer un seul point de l'image : le contour des lettres (<code>VGlyph</code>) n'essaie plus que les points du rectangle orienté autour de chaque segment, avec les termes de colonne et de ligne calculés une fois ; le décodeur JPEG lit un bit d'un appel, saute les coefficients et les lignes nuls de la DCT inverse, convertit YCbCr en RGB par tables et échantillonne une ligne entière à la fois ; la réduction et l'affichage d'une image lisent directement leurs points. Nouveau mode <code>ACROBAT /BENCH [fichier.pdf ...]</code> (sans fenêtre, résultats sur COM1) : ouverture, rendu de toutes les pages en pleine largeur, à 200 % et en page entière, recherche, exportation du texte, enregistrements incrémental et complet et relecture, avec le temps et l'empreinte de chaque étape. Mesures dans QEMU (<code>-icount shift=1</code>, temps de l'invité), avant → après :

<table>
	<tr><th>Document</th><th>Avant</th><th>Après</th><th>Exemples</th></tr>
	<tr><td>LETTRE.PDF (1 page, 13 objets)</td><td>1 460 ms</td><td>800 ms</td><td>pleine largeur 300 → 160 ms, 200 % 650 → 340 ms</td></tr>
	<tr><td>Manuel de 28 pages (2 751 objets)</td><td>32 990 ms</td><td>18 570 ms</td><td>56 vues en pleine largeur 13 570 → 7 420 ms</td></tr>
	<tr><td>Document de 9 pages (517 objets)</td><td>16 550 ms</td><td>9 520 ms</td><td>18 vues en pleine largeur 6 530 → 3 640 ms</td></tr>
	<tr><td>4 photos JPEG de 1024 × 768</td><td>80 620 ms</td><td>29 520 ms</td><td>ouverture 23 710 → 8 440 ms, 200 % 4 450 → 1 970 ms</td></tr>
</table>

Toutes les empreintes (images rendues, texte exporté, fichiers enregistrés et relus) sont identiques avant et après. ACROBAT.EXE passe de 904 192 à 763 904 octets.

<b>Corrigé (demande 331).</b> Fichier → Enregistrer sous (réécriture complète compressée) arrêtait Acrodoc (exception 06) : <code>DeflateBuf</code> gardait ses tables <code>Head</code> et <code>Prev</code> (256 Ko) dans la pile, aussi grande que toute la pile d'un programme (256 Ko), et écrasait la fin des variables globales. Les tables sont maintenant prises dans le tas ; l'enregistrement complet et sa relecture ont été essayés sur quatre PDF. C'était un défaut d'Acrodoc, pas d'OS2PC.

## Bloc-notes (APPS/NOTEPAD.PAS)


Le dossier <b>Productivité</b> a maintenant un <b>Bloc-notes</b> (NOTEPAD.EXE, avant Maximilien CRM) : celui de Pasdows 95, une application intégrée au noyau de Pasdows (<code>KERNEL/VMM32.PAS</code>), porté vers l'API d'OS/2 et compilé par OS2PC en un seul fichier source, <code>APPS/NOTEPAD.PAS</code>. Les fenêtres internes, la barre de menus, les boîtes Ouvrir, Enregistrer sous et Rechercher dessinées, le presse-papiers et les boîtes de message du noyau de Pasdows sont remplacés par les composants de Presentation Manager :

<img width="640" height="480" alt="OS/2-0 : le Bloc-notes, boîte Rechercher de PM" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BLOCNOTES.png" />

<table>
	<tr><th>Élément</th><th>Pasdows 95</th><th>OS/2-0 (Presentation Manager)</th></tr>
	<tr><td>Fenêtre</td><td>Fenêtre interne du noyau</td><td>WinCreateStdWindow : titre, menu système, réduction, agrandissement, liste des fenêtres, bordure de taille, barres de défilement de PM (verticale et horizontale)</td></tr>
	<tr><td>Menus</td><td>Barre de menus dessinée</td><td>Gabarit de menu et WinCreateMenu : Fichier, Édition, Recherche, Aide ; mnémoniques, raccourcis, choix grisés à l'ouverture du menu (WM_INITMENU)</td></tr>
	<tr><td>Ouvrir, Enregistrer sous</td><td>Boîtes dessinées</td><td>Boîte de PM : champ du nom (WC_ENTRYFIELD), répertoire, liste des répertoires et des fichiers (WC_LISTBOX, DosFindFirst), masque, boutons</td></tr>
	<tr><td>Rechercher</td><td>Boîte dessinée</td><td>Boîte de PM : champ de saisie, case Respecter la casse, boutons Suivant et Annuler ; F3 cherche encore</td></tr>
	<tr><td>Presse-papiers, messages</td><td>Du noyau de Pasdows</td><td>Presse-papiers de PM (CF_TEXT) ; WinMessageBox (À propos, « Voulez-vous enregistrer les modifications ? » avec Oui, Non et Annuler)</td></tr>
	<tr><td>Fichiers</td><td>API du noyau</td><td>DosOpen, DosRead, DosWrite (CR LF ; LF seul et Ctrl+Z acceptés à la lecture)</td></tr>
</table>

Texte jusqu'à 256 Ko, sélection à la souris ou avec Maj et les flèches, Annuler (un second Annuler rétablit), Couper, Copier, Coller, Supprimer, Sélectionner tout, Heure/Date (F5), Rechercher (Ctrl+F) et Suivant (F3). Le bureau ouvre les fichiers .TXT, .INI, .LOG, .PAS, .CFG et .SYS avec le Bloc-notes (icône de bloc à spirale), et <code>NOTEPAD fichier</code> l'ouvre depuis l'invite de commandes. Ce travail a corrigé la constante <code>MB_YESNOCANCEL</code> (5 ; la valeur 3 donnait Abandonner, Réessayer, Ignorer) dans le Bloc-notes, Lecteur MP3, Pascal Developer, Audio numérique, Maximilien CRM, Sample Accounting et Acrodoc.

<b>Nouveau.</b> Les touches CUA d'OS/2 s'ajoutent à Ctrl+X, Ctrl+C et Ctrl+V : <b>Maj+Suppr</b> coupe, <b>Ctrl+Inser</b> copie, <b>Maj+Inser</b> colle. Le texte copié sur l'hôte VirtualBox, dans une session plein écran ou par <code>xclip</code> de bash se colle dans le Bloc-notes (voir [Presse-papiers du système](Compatibilité-et-virtualisation#presse-papiers-du-système--plein-écran-fenêtre-os2-bash-bloc-notes)).

<img width="640" height="480" alt="OS2-Zero : texte de l'hôte collé dans le Bloc-notes par Maj+Inser" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BLOCNOTES_MAJINSER.png" />

### Onglets du Bloc-notes (nouveau)

Le Bloc-notes ouvre maintenant plusieurs documents dans une même fenêtre, chacun dans son **onglet**. La barre d'onglets est dessinée comme les onglets d'un carnet d'OS/2 (relief gris, coins en biais) ; l'onglet actif est blanc et relié à la page. Chaque onglet montre le nom du fichier (« Sans titre », « Sans titre 2 »... pour un nouveau texte), une `*` si le texte est modifié et une case de fermeture ; des flèches font défiler la barre quand les onglets ne tiennent pas.

<img width="640" height="480" alt="OS2-Zero : Bloc-notes avec quatre onglets et la barre d'état" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NOTEPAD_ONGLETS.png" />

<ul>
	<li><b>Souris</b> : clic sur un onglet pour l'activer, glisser pour changer l'ordre, case de fermeture (avec la question d'enregistrement si le texte est modifié), double clic dans la zone vide pour un nouvel onglet, bouton 2 pour le menu de l'onglet (Fermer, Fermer les autres, Fermer les onglets à droite, Enregistrer, Copier le chemin, Nouvel onglet).</li>
	<li><b>Clavier</b> : Ctrl+T (ou Ctrl+N) nouvel onglet, Ctrl+Maj+N nouvelle fenêtre, Ctrl+W ou Ctrl+F4 fermer l'onglet, Ctrl+Tab et Ctrl+Pg.Suiv. onglet suivant, Ctrl+Maj+Tab et Ctrl+Pg.Préc. onglet précédent, Alt+1 à Alt+8 tel onglet, Alt+9 le dernier, Ctrl+Maj+S enregistrer tout.</li>
	<li><b>Menus</b> : Fichier (Nouvel onglet, Nouvelle fenêtre, Ouvrir, Enregistrer, Enregistrer sous, Enregistrer tout, Fermer l'onglet, sous-menus <b>Encodage</b> : page de codes 850, UTF-8, UTF-8 avec BOM, et <b>Fin de ligne</b> : CR LF, LF (Unix), CR, Quitter) ; nouveau menu <b>Affichage</b> (ouvrir les fichiers dans des onglets ou dans une nouvelle fenêtre, rouvrir les onglets de la session précédente, barre d'état) ; nouveau menu <b>Fenêtre</b> (onglet suivant, précédent, liste numérotée des documents, l'actif coché).</li>
	<li><b>Chaque onglet garde son état</b> : texte, fichier, encodage, fin de ligne, position du curseur, défilement, annulation, marque de modification. À l'ouverture, l'encodage est reconnu (BOM, UTF-8 valide, sinon page 850) ainsi que la fin de ligne ; un fichier UTF-8 est affiché en page 850 (les guillemets et tirets typographiques deviennent leurs équivalents ASCII, un caractère absent de la page 850 devient « ? », avec un avertissement) et réenregistré dans son encodage.</li>
	<li><b>Barre d'état</b> (nouvelle) : ligne et colonne, « Onglet n/N », encodage, fin de ligne ; la barre de titre suit l'onglet actif.</li>
	<li><b>Une seule fenêtre</b> : <code>NOTEPAD fichier</code> (invite de commandes, double clic sur un .TXT du bureau) ajoute le fichier dans un onglet de la fenêtre déjà ouverte (mémoire partagée <code>\SHAREMEM\NOTEPAD.OPN</code> et message à la fenêtre), la remet à l'écran et l'active ; un fichier déjà ouvert active simplement son onglet. <code>NOTEPAD /N</code> force une nouvelle fenêtre. Fermer le dernier onglet laisse un onglet vide « Sans titre » ; Quitter demande l'enregistrement de chaque document modifié.</li>
	<li><b>Réglages</b> gardés dans OS2.INI (application <code>OS2NOTEPAD</code>) : mode d'ouverture, reprise de la session, barre d'état et liste des onglets.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : Bloc-notes, menu de l'onglet (bouton 2)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NOTEPAD_ONGLETS_MENU.png" />
<img width="640" height="480" alt="OS2-Zero : Bloc-notes, treize onglets et flèches de défilement" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NOTEPAD_ONGLETS_DEFIL.png" />
<img width="640" height="480" alt="OS2-Zero : Bloc-notes, menu Fenêtre avec la liste des documents" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NOTEPAD_ONGLETS_FENETRE.png" />
<img width="640" height="480" alt="OS2-Zero : Bloc-notes, sous-menu Encodage" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NOTEPAD_ONGLETS_ENCODAGE.png" />

**Corrigé** dans PMWIN.DLL au passage : Ctrl+Tab arrivait sans touche virtuelle (code étendu 94h) ; il donne maintenant `VK_TAB`, comme Tab, à tous les programmes de PM.

Essais (QEMU) : fichiers en page 850 / CR LF, UTF-8 / LF et UTF-8 avec BOM ouverts et réenregistrés dans leur encodage (tailles vérifiées) ; 13 fichiers envoyés par <code>DETACH NOTEPAD fichier</code> ouverts dans la même fenêtre ; ouverture depuis le bureau avec le Bloc-notes réduit ; Ctrl+Tab, Ctrl+Maj+Tab, Ctrl+Pg.Préc., Alt+2, menu Fenêtre ; Fermer les onglets à droite, case de fermeture d'un onglet modifié, Ctrl+W jusqu'au dernier onglet ; glisser d'un onglet ; reprise des onglets au lancement suivant ; Ctrl+Maj+N. Limite : le noyau ne transmet pas Ctrl+1 à Ctrl+9 (sauf Ctrl+2) à PM, d'où Alt+chiffre.

### Nouveau : menu Édition à la Notepad++ et menu contextuel

Le menu **Édition** reçoit des sous-menus en cascade, comme celui de Notepad++ :
<ul>
<li><b>Indentation</b> : Augmenter (Tab sur une sélection de plusieurs lignes), Diminuer (Maj+Tab) ; une tabulation si le document indente déjà ainsi, sinon 4 espaces.</li>
<li><b>MAJUSCULE/minuscule</b> : MAJUSCULES (Ctrl+Maj+U), minuscules (Ctrl+U), Première Lettre En Majuscule, Première lettre de la phrase, Inverser la casse, Casse aléatoire — sur la sélection ou le mot sous le curseur, lettres accentuées comprises.</li>
<li><b>Ligne</b> : Dupliquer (Ctrl+D), Supprimer les lignes en double, les doubles consécutifs, Séparer, Joindre (Ctrl+J), Déplacer vers le haut/bas (Ctrl+Maj+Haut/Bas), Enlever les lignes vides (avec ou sans blancs), Insérer une ligne vide avant/après, Inverser l'ordre, Trier aléatoirement, et <b>Trier les lignes</b> : lexicographique (avec ou sans la casse), entier, décimal (virgule ou point), croissant ou décroissant (tri stable).</li>
<li><b>Commentaire</b> : Commenter/Décommenter (Ctrl+Q), selon l'extension (<code>//</code>, <code>REM</code>, <code>;</code>, <code>#</code>...).</li>
<li><b>Traitement des espacements</b> : blancs en fin, en début, aux deux ; tabulations en espaces ; espaces en tabulations (début ou tout).</li>
</ul>
Les opérations portent sur les lignes de la sélection, ou sur tout le document sans sélection ; Annuler (Ctrl+Z) défait chacune d'un coup.
Le bouton 2 dans le texte ouvre un <b>menu contextuel</b> (Annuler, Couper, Copier, Coller, Supprimer, Sélectionner tout, MAJUSCULE/minuscule, Ligne, Indentation) ; le curseur va d'abord au point du clic.

<img width="640" height="480" alt="Bloc-notes : Édition - Ligne" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NOTEPAD_LIGNE.png" />
<img width="640" height="480" alt="Bloc-notes : Trier les lignes" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NOTEPAD_TRIER.png" />
<img width="640" height="480" alt="Bloc-notes : MAJUSCULE/minuscule" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NOTEPAD_CASSE.png" />
<img width="640" height="480" alt="Bloc-notes : menu contextuel" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NOTEPAD_CONTEXTE.png" />
<img width="640" height="480" alt="Bloc-notes : avant le tri" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NOTEPAD_TRI_AVANT.png" />
<img width="640" height="480" alt="Bloc-notes : après le tri par ordre d'entier" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NOTEPAD_TRI_APRES.png" />

### Nouveau : page de codes 437

Fichier → Encodage propose **Page de codes 437** (jeu de l'IBM PC d'origine) en plus de la page 850, d'UTF-8 et d'UTF-8 avec BOM ; la barre d'état affiche « Page 437 ». Les fichiers 437 sont convertis à la lecture et reconvertis à l'enregistrement (`?` et un avertissement pour un caractère sans équivalent). Un fichier dont les traits doubles/simples mixtes (╒ ╕ ╘ ╛...) n'existent qu'en page 437 est reconnu automatiquement ; Fichier → Encodage → **Relire avec** relit un fichier en page 850, 437 ou UTF-8 quand la reconnaissance se trompe.

<img width="640" height="480" alt="Bloc-notes : Encodage, page 437" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NOTEPAD_ENCODAGE.png" />
<img width="640" height="480" alt="Bloc-notes : fichier reconnu en page 437" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NOTEPAD_437.png" />

Essais (QEMU) : tris lexicographique, sans casse, entier et décimal ; doublons ; Ctrl+Z après chaque opération ; Ctrl+D, Ctrl+J, déplacement, lignes vides, Séparer ; casse avec accents ; Tab/Maj+Tab ; Ctrl+Q ; espacements ; enregistrement en page 437 comparé octet par octet (COMP) avec une référence ; reconnaissance d'un fichier 437. Limites : une tabulation s'affiche sur une colonne (d'où l'indentation par 4 espaces) ; sur 640 × 480, les sous-menus Ligne et Trier recouvrent en partie le menu parent.

### Corrigé : une frappe ne redessine plus toute la fenêtre

Le Bloc-notes redessinait toute sa zone de texte à chaque caractère tapé. Il ne repeint plus que ce qui change. À chaque dessin, il garde une <b>empreinte</b> de chaque ligne affichée : les caractères visibles, la sélection, la colonne du curseur et le bloc rectangulaire. Il en garde aussi une de la barre d'état et une de la barre d'onglets. Après une touche, il recalcule ces empreintes et ne fait repeindre que les bandes qui diffèrent (<code>WinInvalidateRect</code> puis <code>WinUpdateWindow</code> pour chaque bande, car PMWIN ne garde qu'un rectangle à mettre à jour par fenêtre) :

<ul>
	<li>un caractère tapé : la ligne touchée et la barre d'état (ligne, colonne) ;</li>
	<li>un clic ou une flèche : la ligne quittée par le curseur et la ligne où il arrive ;</li>
	<li>Entrée ou Retour arrière : les lignes décalées, à partir de la ligne du curseur ;</li>
	<li>défilement, nouvelle taille de fenêtre, nouvelle première colonne : toute la fenêtre, comme avant.</li>
</ul>

De son côté, le dessin (<code>WM_PAINT</code>) n'efface et ne redessine que le rectangle rendu par <code>WinBeginPaint</code>.

La capture ci-dessous vient d'une <b>version d'essai</b> du Bloc-notes, qui peint le fond de chaque zone redessinée d'une couleur différente ; le programme livré garde le fond blanc. Le texte est ouvert en entier (vert), puis on clique sur la ligne 5 (la ligne 1, quittée par le curseur, est repeinte en cyan) et on tape « XYZ ». Seules la ligne 5 (rose) et la barre d'état ont été repeintes.

<img width="640" height="480" alt="Bloc-notes, version d'essai : seules la ligne tapée (rose) et la ligne quittée par le curseur (cyan) sont redessinées" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NOTEPAD_DESSIN.png" />

### Nouveau : sélection rectangulaire (Alt+Maj+flèches, Alt+glisser)

Comme dans Notepad++, le Bloc-notes sélectionne un <b>bloc rectangulaire</b> de texte, en plus de la sélection ordinaire d'une partie du texte :

<ul>
	<li><b>Alt+Maj+flèches</b> (et Alt+Maj+Début, Fin, Pg. préc., Pg. suiv.) étendent le bloc à partir de la position du curseur ; <b>Alt+glisser</b> avec la souris fait de même. La colonne peut dépasser la fin des lignes courtes (espace virtuel, en bleu).</li>
	<li><b>Copier</b> (Ctrl+C, Ctrl+Inser) met dans le presse-papiers chaque ligne du bloc, suivie d'une fin de ligne.</li>
	<li><b>Couper</b> (Ctrl+X, Maj+Suppr), <b>Suppr</b> et <b>Retour arrière</b> enlèvent le rectangle de chaque ligne. Il reste alors un curseur sur chaque ligne (bloc de largeur nulle).</li>
	<li><b>Saisie sur plusieurs lignes</b> : un caractère tapé remplace le rectangle sur toutes les lignes du bloc à la fois. Les lignes trop courtes sont complétées par des espaces. Sur un bloc de largeur nulle, Suppr et Retour arrière enlèvent un caractère de chaque ligne.</li>
	<li><b>Coller</b> (Ctrl+V, Maj+Inser) : un texte copié depuis un bloc se colle <b>en colonne</b>, une ligne du presse-papiers par ligne du texte, à la colonne du curseur ou du bloc. Des lignes sont ajoutées en fin de texte au besoin. Un autre texte se colle normalement (le bloc est d'abord enlevé).</li>
	<li><b>Annuler</b> (Ctrl+Z) défait chaque opération. Une flèche sans Alt, un clic sans Alt, Échap ou toute autre commande quittent le mode bloc.</li>
</ul>

Pour Alt+glisser, <b>PMWIN</b> a été corrigé : les indicateurs Maj, Ctrl et Alt des messages de la souris (<code>WM_BUTTON1DOWN</code>, <code>WM_MOUSEMOVE</code>...) viennent maintenant de l'état réel du clavier (<code>KrnKbdCtl 0</code>). Avant, PMWIN ne les mettait à jour qu'à l'arrivée d'un caractère : une touche Alt ou Maj tenue seule n'était pas vue au clic.

<img width="640" height="480" alt="Bloc-notes : bloc rectangulaire choisi par Alt+Maj+flèches, au-delà de la fin des lignes courtes" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NOTEPAD_BLOC.png" />
<img width="640" height="480" alt="Bloc-notes : bloc collé en colonne au début des lignes, puis « > » tapé sur cinq lignes à la fois" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NOTEPAD_BLOC_SAISIE.png" />
<img width="640" height="480" alt="Bloc-notes : bloc choisi en glissant la souris avec Alt" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/NOTEPAD_BLOC_SOURIS.png" />

Essais (QEMU) : Alt+Maj+Bas et Alt+Maj+Droite sur quatre lignes de longueurs différentes ; Ctrl+C puis Ctrl+V en fin de texte (lignes ajoutées) et au début du texte (collage en colonne) ; bloc de largeur nulle sur cinq lignes et saisie de « > » ; Suppr d'un bloc 3 × 5 ; Alt+glisser vers le haut ; Ctrl+X puis Ctrl+Z ; Échap. Pour le dessin, une version d'essai colorant les zones redessinées : frappe, clic, Entrée, Retour arrière.

## Traducteur de langue (APPS/TRANSLAT.PAS) : ARGOS-TRANSLATE pour le Presentation Manager


Le dossier <b>Productivité</b> contient le <b>Traducteur de langue</b> (TRANSLAT.EXE, icône de deux bulles, un A et un é), l'interface graphique d'<b>ARGOS-TRANSLATE.PAS</b> du dépôt VIE : le moteur de traduction à règles d'ARGOS-TRANSLATE (analyse, accords, conjugaisons, lexiques) est repris tel quel, avec les menus, les boîtes de dialogue et l'apparence d'OS/2 Warp 3. Un seul fichier source, APPS/TRANSLAT.PAS, compilé par OS2PC, sans dépendance externe.

<img width="1024" height="768" alt="OS/2-0 : Traducteur de langue, texte polonais à gauche et sa traduction française à droite, phrase courante surlignée des deux côtés" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TRANSLAT_POLONAIS.png" />

<ul>
	<li><b>Deux volets</b> : à gauche l'<b>éditeur du texte à traduire</b>, à droite la <b>traduction</b> (une ligne pour chaque ligne du texte d'origine, coupure des lignes à la largeur du volet, séparateur déplaçable). En haut à gauche la <b>langue d'origine</b>, en haut à droite la <b>langue cible</b> (listes déroulantes), et entre les deux le bouton <b>Inverser</b> (la traduction devient le texte d'origine).</li>
	<li><b>22 langues d'origine</b> : anglais, français, allemand, japonais (romaji), espagnol, albanais, portugais, suédois, danois, italien, latin, gallois, afrikaans, maltais, islandais, néerlandais, norvégien (bokmål), polonais, roumain, catalan, ancien français (roman) et innu-aimun ; langues cibles : français, anglais et allemand, selon les paires du moteur (41 paires).</li>
	<li><b>Unicode</b> : les accents comptent pour la traduction (polonais, maltais, roumain…). L'éditeur garde les points de code ; les lettres que la police de l'écran n'a pas (ą, ł, ż, ș, ħ, ŵ, ā, œ, ð…) sont dessinées à partir de la lettre de base et du signe diacritique. La <b>barre des caractères spéciaux</b> propose les lettres de la langue d'origine ; Ctrl+K insère tout point de code.</li>
	<li><b>Barre d'outils</b> : nouveau, ouvrir, enregistrer, couper, copier, coller, rechercher, <b>Traduire</b> (régénérer la traduction, F5), inverser les langues, <b>Solution</b> (correspondance des phrases, F9 : la phrase du curseur est surlignée dans les deux volets, qui défilent ensemble), copier et enregistrer la traduction, page Web, paires de langues, aide.</li>
	<li><b>Traduction automatique</b> pendant la frappe (délai réglable) ; les phrases déjà traduites viennent d'un cache ; le découpage en phrases est celui d'ARGOS-TRANSLATE, une ligne plus longue que les 255 octets du moteur est traduite phrase par phrase. Les lexiques se chargent par étapes au démarrage (barre de progression), la fenêtre reste active.</li>
	<li><b>Fichiers</b> : ouverture en UTF-8 (avec ou sans BOM), UTF-16 ou page 850 ; enregistrement du texte d'origine et de la traduction en UTF-8 (comme ARGOS-TRANSLATE), UTF-8 avec BOM ou page 850 ; <b>page Web</b> à deux colonnes, une phrase par rangée. Les réglages (langues, options, barres) sont gardés dans TRANSLAT.INI.</li>
	<li><b>Options d'ARGOS-TRANSLATE</b> : <code>-f</code> / <code>--from-lang</code> et <code>-t</code> / <code>--to-lang</code> (menu Traduction, F6), <code>-l</code> / <code>--list</code> (boîte des paires de langues, F7), <code>-V</code> / <code>--version</code> (Aide - Version), <code>-h</code> / <code>--help</code> / <code>/?</code> (Aide - Options de la ligne de commande) ; le texte peut suivre. Avec <code>/O:fichier</code> (et <code>/I:fichier</code> ou le texte), la traduction est écrite <b>sans fenêtre</b>, comme la commande d'origine : <code>TRANSLAT -f la -t fr /I:C:\TEXTE.TXT /O:C:\TRAD.TXT</code>.</li>
</ul>

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TRANSLAT_LATIN.png" width="400" alt="Traducteur de langue : latin vers français"><br><i>TRANSLAT -f la -t fr : deux phrases latines, la première surlignée des deux côtés</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TRANSLAT_LANGUES.png" width="400" alt="Traducteur de langue : liste des langues cibles"><br><i>La liste de la langue cible : seules les paires du moteur sont proposées</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TRANSLAT_PAIRES.png" width="400" alt="Traducteur de langue : paires de langues"><br><i>F7 (option -l) : les 41 paires de langues ; double-clic pour en changer</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TRANSLAT_DOSSIER.png" width="400" alt="Le dossier Productivité avec le Traducteur de langue"><br><i>Le dossier Productivité du bureau, avec le Traducteur de langue</i></td>
	</tr>
</table>

## CorailDRAW (APPS/CORELDRW.PAS) : dessin vectoriel de CloneDRAW pour le Presentation Manager


Le dossier <b>Productivité</b> contient <b>CorailDRAW</b> (CORELDRW.EXE, icône d'une branche de corail et d'une poignée de courbe de Bézier), le logiciel de dessin vectoriel <b>CORELDRW.PAS</b> du dépôt <b>CloneDRAW</b> (clone de CorelDRAW), porté vers l'API d'OS/2 et compilé par OS2PC en un seul fichier source, <code>APPS/CORELDRW.PAS</code>. Tout le dessin de la version d'origine est conservé : outils Pointeur, Forme (noeuds), Zoom, Main, Ligne, Polyligne, Courbe, Bézier, Rectangle, Ellipse, Polygone, Étoile, Texte artistique et Dégradé interactif ; remplissages unis, dégradés (vertical, horizontal, radial, conique, carré), motifs et couleurs CMJN ; contours (couleur, épaisseur, style), ombre portée et extrusion ; ordre, groupes, alignement, répartition, rotation, inclinaison, miroirs, conversion en courbes ; soudure, intersection, découpe, couteau, combiner, séparer, mélange, contour, perspective et enveloppes ; cotes et connecteurs ; calques, pages, page maîtresse, repères, grille et magnétisme ; annuler et rétablir. Les fichiers sont ceux de CloneDRAW : CDR natif (lecture et écriture), CorelDRAW 5 à 9 (lecture, écriture en CDR 9), WPG, et l'importation DXF, EPS, PDF, AI, WMF, EMF, BMP, PCX, PNG, GIF, TIFF et JPEG ; exportation SVG, PDF, EPS, DXF, WMF, BMP et PNG.

<img width="640" height="480" alt="OS2-Zero : CorailDRAW, le dessin LOGO.CDR, ellipse sélectionnée" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CORELDRW.png" />

L'interface que la version DOS dessinait elle-même (unités Graph, Crt et PtcMouse) est remplacée par les composants de Presentation Manager :

<table>
	<tr><th>Élément</th><th>Version DOS (CloneDRAW)</th><th>OS2-Zero (Presentation Manager)</th></tr>
	<tr><td>Fenêtre</td><td>Plein écran graphique</td><td>WinCreateStdWindow : titre (nom du dessin, * s'il est modifié), menu système, bordure de taille, réduction, agrandissement, liste des fenêtres</td></tr>
	<tr><td>Menus</td><td>Barre et menus déroulants dessinés</td><td>Barre de menus de PM construite à partir des tables de menus d'origine (Fichier, Édition, Vue, Page, Organiser, Effets, Texte, Outils, Formes, Aide) : lettres soulignées, raccourcis, coches et choix grisés mis à jour à l'ouverture (WM_INITMENU) ; menu contextuel de PM (WinPopupMenu) au clic droit sur la page</td></tr>
	<tr><td>Barre d'icônes, boîte à outils</td><td>Boutons dessinés</td><td>Boutons poussoirs de PM (WC_BUTTON) ; leurs icônes sont dessinées par les routines d'origine et posées sur le bouton par une sous-classe ; l'outil courant reste enfoncé (BM_SETHILITE), les commandes inactives sont grisées</td></tr>
	<tr><td>Barre de propriétés</td><td>Texte et boutons dessinés</td><td>Champs de saisie de PM (WC_ENTRYFIELD) pour X, Y, la largeur et la hauteur de la sélection en mm (sans sélection : la taille de la page), Entrée applique la valeur (déplacement, mise à l'échelle) ; boutons d'épaisseur du contour, de remplissage, Ombre, Extrusion ; nombre de côtés du polygone ou de l'étoile (ou taille du texte) avec ses boutons - et +</td></tr>
	<tr><td>Défilement</td><td>Barres dessinées</td><td>Barres de défilement de PM (WC_SCROLLBAR) : flèches, pages, curseur</td></tr>
	<tr><td>Boîtes de dialogue</td><td>Boîtes dessinées, boucle de la souris</td><td>Fenêtres de PM modales : WinMessageBox (messages ; Oui, Non, Annuler), saisie (champ de saisie, OK, Annuler), listes de choix (WC_LISTBOX), couleurs (les 48 couleurs, Aucune, OK, Annuler), fichiers (nom, répertoire, liste des répertoires et des fichiers, liste des types de fichier, Ouvrir/Enregistrer/Importer/Exporter), gestionnaire de calques (liste et boutons), raccourcis clavier, À propos avec l'illustration du corail</td></tr>
	<tr><td>Page et règles</td><td>Unité Graph</td><td>Fenêtre de dessin : le moteur de rendu d'origine dessine dans une image de 256 couleurs en mémoire (Line, Bar, Ellipse, FillPoly, texte, mode XOR des aperçus... récrits pour cette image), montrée par GpiDrawBits ; seules les zones modifiées sont recopiées</td></tr>
	<tr><td>Palette, barre d'état</td><td>Dessinées</td><td>Palette de couleurs (clic : remplissage, clic droit : contour, X : aucune) ; barre d'état en creux : message, position du curseur en mm, zoom, couleurs courantes</td></tr>
	<tr><td>Souris et clavier</td><td>Pilote de souris, Crt</td><td>Messages de PM de la fenêtre de dessin (WM_MOUSEMOVE, WM_BUTTON*, WM_CHAR traduit en codes de Crt) ; raccourcis de la version d'origine (Ctrl+N/O/S, Ctrl+Z/Y, Ctrl+X/C/V, flèches, F1 à F9, lettres des outils)</td></tr>
</table>

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CORELDRW_MENU.png" width="400" alt="CorailDRAW : menu Effets de PM"><br><i>Le menu Effets de PM (Ombre portée cochée)</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CORELDRW_COULEURS.png" width="400" alt="CorailDRAW : choix de la couleur"><br><i>Remplissage uniforme : les 48 couleurs de la palette</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CORELDRW_CALQUES.png" width="400" alt="CorailDRAW : gestionnaire de calques"><br><i>Gestionnaire de calques : liste et boutons de PM</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CORELDRW_FICHIER.png" width="400" alt="CorailDRAW : importer un fichier"><br><i>Importer un fichier : répertoires, fichiers et types</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CORELDRW_APROPOS.png" width="400" alt="CorailDRAW : À propos"><br><i>À propos de CorailDRAW</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CORELDRW_DOSSIER.png" width="400" alt="Le dossier Productivité avec CorailDRAW"><br><i>Le dossier Productivité du bureau</i></td>
	</tr>
</table>

<code>CORELDRW fichier</code> ouvre un dessin (CDR, WPG...), <code>CORELDRW /CONVERT entrée sortie</code> convertit sans fenêtre (CDR, WPG et les formats importés vers CDR, CDR 9, SVG, PDF, EPS, DXF, WMF, BMP ou PNG), <code>CORELDRW /SAMPLES</code> écrit les exemples de CloneDRAW. <code>CORELDRW /TEST</code> fait cinq essais, résultats sur le port série COM1 : les quatre exemples enregistrés en CDR puis relus, les exportations (SVG, PDF, EPS, DXF, WMF, BMP, PNG) et CorelDRAW 9 relu, les outils de formes (soudure, intersection, mélange, contour, rotation, annuler), le rendu de la page dans l'image avec les aperçus en XOR effacés, les sept remplissages et les 120 commandes des dix menus.

## PhotoEditor (APPS/PSP.PAS) : retouche d'images de CloneDRAW pour le Presentation Manager


Le dossier <b>Productivité</b> contient aussi <b>PhotoEditor</b> (PSP.EXE, icône d'une photo encadrée et d'un pinceau), le logiciel de retouche d'images <b>PSP.PAS</b> du dépôt <b>CloneDRAW</b> (clone simplifié d'Adobe Photoshop), porté vers l'API d'OS/2 et compilé par OS2PC en un seul fichier source, <code>APPS/PSP.PAS</code>. Tout le traitement d'image de la version d'origine est conservé : 24 outils (déplacement, sélection rectangulaire, lasso, baguette, recadrage, pipette, pinceau, tampon, gomme, dégradé, pot de peinture, flou, densité, plume, texte, sélection de tracé, forme, main, loupe, crayon, ligne, rectangle, ellipse), huit calques (visibilité, dupliquer, supprimer, aplatir), annuler, sélection, tracé vectoriel, filtres (inverser, niveaux de gris, lumière +/-, flou directionnel, netteté), rotation à l'angle près et taille de l'image (rééchantillonnage, résolution, taille d'impression), et toutes les fonctions 3D : calques 3D importés (OBJ, STL), extrusion du calque, du tracé ou de la sélection, maillage depuis un calque, groupes, mise au sol, peinture mosaïque, UV, atténuation et système de peinture, zones peignables, division, coupe, union pour l'impression, simplification, masque de polygones, tracé depuis un calque 3D, rendu vers fichier, esquisse au pinceau, impression 3D (STL) et panorama sphérique. Les fichiers sont ceux de CloneDRAW : lecture BMP, DIB, GIF, JPEG, PNG/APNG, PCX, PSD, BGX (MonsterBook), ARW et CR2 (Bayer), CUR ; écriture BMP, PSD, TGA et PPM ; information sur le fichier (IPTC, GPS...) dans un fichier compagnon.

<img width="640" height="480" alt="OS2-Zero : PhotoEditor, l'image PAYSAGE.BMP" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PSP.png" />

L'interface que la version DOS dessinait elle-même (unités Graph, Crt et PtcMouse) est remplacée par les composants de Presentation Manager :

<table>
	<tr><th>Élément</th><th>Version DOS (CloneDRAW)</th><th>OS2-Zero (Presentation Manager)</th></tr>
	<tr><td>Fenêtre</td><td>Plein écran graphique</td><td>WinCreateStdWindow : titre (nom de l'image, * si elle est modifiée), menu système, bordure de taille, réduction, agrandissement, liste des fenêtres</td></tr>
	<tr><td>Menus</td><td>Barre et menus déroulants dessinés</td><td>Barre de menus de PM construite à partir des tables de menus d'origine (Fichier, Édition, Image, Calque, Sélection, Filtre, 3D, Affichage, Fenêtre, Aide) : lettres soulignées, raccourcis, choix sans effet grisés, panneaux du menu Fenêtre cochés (WM_INITMENU) ; menu contextuel de PM (WinPopupMenu) au clic droit sur l'image</td></tr>
	<tr><td>Barre d'outils</td><td>24 boutons dessinés</td><td>24 boutons poussoirs de PM (WC_BUTTON) ; leurs icônes sont dessinées par la routine d'origine (DrawToolButton) et posées sur le bouton par une sous-classe ; l'outil courant reste enfoncé (BM_SETHILITE) ; couleurs de premier plan et d'arrière-plan, boutons X (permuter) et D (défaut)</td></tr>
	<tr><td>Barre d'options</td><td>Texte dessiné</td><td>Outil courant et son aide ; champs de saisie de PM (WC_ENTRYFIELD) pour la taille du pinceau et le zoom (Entrée applique), boutons - et +, bouton 100 %</td></tr>
	<tr><td>Calques, nuancier</td><td>Panneau dessiné</td><td>Liste de PM (WC_LISTBOX : [x] visible, nom ; double clic : afficher ou masquer), case à cocher « Calque visible », boutons Nouveau, Dupliquer, Supprimer, Aplatir, Renommer... ; nuancier de 16 couleurs (clic : premier plan, clic droit : arrière-plan)</td></tr>
	<tr><td>Boîtes communes</td><td>Boîtes dessinées, boucle de la souris</td><td>Fenêtres de PM modales : WinMessageBox (messages, Oui/Non), saisie (champ de saisie, OK, Annuler), information sur le fichier (liste des catégories et un champ de saisie par donnée), ouvrir et enregistrer sous (nom, répertoire, liste des répertoires et des fichiers avec taille et date, liste des types de fichier), À propos (avec l'illustration d'origine)</td></tr>
	<tr><td>Boîtes spécialisées (rotation, taille de l'image, flou, netteté, 23 boîtes 3D)</td><td>Boîtes dessinées avec aperçus, boucle de la souris et du clavier</td><td>« Boîte hôte » : chaque boîte s'ouvre dans un cadre de PM (titre, menu système) et garde sa logique et ses aperçus ; ses boutons deviennent des boutons poussoirs de PM, ses options des cases à cocher de PM, ses champs des champs de saisie de PM, créés à la place exacte où la version DOS les dessinait ; un clic sur l'un d'eux, ou la frappe dans un champ, est transmis à la boîte comme le clic ou la touche qu'elle attend</td></tr>
	<tr><td>Image</td><td>Unité Graph</td><td>Fenêtre de la zone de travail : l'image (et le damier de transparence) est écrite dans une image en mémoire montrée par GpiDrawBits ; les aperçus en XOR des outils, le tracé et les dessins des boîtes passent par les routines de Graph récrites pour ces images</td></tr>
	<tr><td>Souris et clavier</td><td>Pilote de souris, Crt</td><td>Messages de PM (WM_MOUSEMOVE, WM_BUTTON*, WM_CHAR traduit en codes de Crt) ; raccourcis d'origine (Ctrl+N/O/S/W/Z, Ctrl+A/D, lettres des outils, [ et ] pour le pinceau, + et - pour le zoom, F1, F12)</td></tr>
</table>

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PSP_ROTATION.png" width="400" alt="PhotoEditor : rotation de l'image"><br><i>Rotation de l'image : boîte hôte avec boutons, cases et champ de saisie de PM</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PSP_TAILLE.png" width="400" alt="PhotoEditor : taille de l'image"><br><i>Taille de l'image : dimensions, résolution et taille d'impression</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PSP_FLOU.png" width="400" alt="PhotoEditor : flou directionnel"><br><i>Flou directionnel : angle, distance, force et passes</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PSP_3D.png" width="400" alt="PhotoEditor : extrusion 3D"><br><i>Extrusion 3D du calque</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PSP_MENU.png" width="400" alt="PhotoEditor : menu 3D de PM"><br><i>Le menu 3D de PM</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PSP_OUVRIR.png" width="400" alt="PhotoEditor : ouvrir un fichier"><br><i>Ouvrir un fichier : répertoires, fichiers et types</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PSP_APROPOS.png" width="400" alt="PhotoEditor : À propos"><br><i>À propos de PhotoEditor</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PSP_DOSSIER.png" width="400" alt="Le dossier Productivité avec PhotoEditor"><br><i>Le dossier Productivité du bureau</i></td>
	</tr>
</table>

<code>PSP image</code> ouvre une image au démarrage, <code>PSP /?</code> affiche l'aide. <code>PSP /TEST</code> fait sept essais, résultats sur le port série COM1 : les outils de dessin (rectangle, ligne, ellipse, pot de peinture), les calques (nouveau, dupliquer, composition, aplatir, supprimer), les fichiers (BMP, PSD, TGA, PPM écrits, BMP et PSD relus), la rotation, la taille de l'image, les symétries et les filtres, le flou directionnel et la netteté, l'extrusion 3D avec l'export OBJ et le rendu de la zone de travail, puis une grande image (560 x 370). <code>PSP /TEST2</code> ouvre chacune des boîtes spécialisées dans sa boîte hôte de PM, sur une image d'essai avec un calque 3D, et l'annule (Échap) puis l'applique (Entrée).

Remarque sur le compilateur : OS2PC suit Turbo Pascal, où le nom d'une fonction sans paramètre employé dans son propre corps est un appel récursif ; Free Pascal y lit le résultat. La seule fonction de PSP.PAS écrite ainsi (ValidAngle de la boîte Rotation) est récrite dans le portage.

## Horloge (HORLOGE.PAS)


L'<b>Horloge</b> (objet du dossier <b>Productivité</b>, <code>HORLOGE.EXE</code>) donne l'heure avec un <b>cadran à aiguilles</b> par défaut, dans l'esprit de l'horloge d'OS/2 Warp, mais dessiné à neuf. C'est une fenêtre de Presentation Manager redimensionnable (le cadran suit sa taille), avec les menus <b>Fichier</b>, <b>Affichage</b>, <b>Options</b> et <b>Aide</b> et l'apparence de Warp 3.
<ul>
	<li><b>Analogique</b> (par défaut) : lunette en relief, 60 graduations des minutes et 12 des heures, chiffres arabes ou romains (au choix), aiguilles en forme de feuille avec leur ombre, trotteuse rouge à contrepoids, repère rouge de l'heure de l'alarme ; la date en français sous le cadran ou dans une petite fenêtre à 3 heures. Double clic : affichage numérique.</li>
	<li><b>Numérique</b> : grands chiffres à 7 segments (les segments éteints restent visibles en pâle), secondes, AM ou PM en format 12 heures, la date et l'état de l'alarme.</li>
	<li><b>Chronomètre</b> (h:mm:ss.d) avec Démarrer / Arrêter, Tour et Remise à zéro, et la liste des tours ; <b>Minuterie</b> (compte à rebours, barre de progression, message à la fin, Recommencer).</li>
	<li><b>Alarme</b> (Ctrl+A) : heure (<code>07:30</code>, <code>7h30</code>, <code>7:30 PM</code>), message, tous les jours ou une seule fois, son ; à l'heure dite, la fenêtre passe au premier plan, la sonnerie (DosBeep) retentit et une boîte propose Arrêter ou Rappel dans 5 minutes ; minuit est géré. Carillon à chaque heure juste en option ; Fichier → Régler la date et l'heure (DosSetDateTime).</li>
	<li>Dessin dans une image en mémoire recopiée par GpiDrawBits (sans scintillement), fond du cadran préparé une seule fois ; palette lisible en 16 couleurs ; pas de redessin pendant qu'une boîte est ouverte. Réglages, position et taille gardés dans <code>C:\HORLOGE.INI</code>. Touches : A, N, H, M (vues), Espace, T, R, E, Échap (coupe la sonnerie), F1, F3.</li>
	<li><code>HORLOGE /TEST</code> : 68 vérifications sur COM1 (angles des aiguilles, formats 12/24 h, chronomètre et minuterie, heures tapées, déclenchement de l'alarme et du rappel au passage de minuit, dates) : 68 réussies dans QEMU.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : l'Horloge, cadran à aiguilles et date" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/HORLOGE_ANALOGIQUE.png" />

<img width="640" height="480" alt="OS2-Zero : l'Horloge, affichage numérique à 7 segments" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/HORLOGE_NUMERIQUE.png" />

<img width="640" height="480" alt="OS2-Zero : l'Horloge, menu Affichage" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/HORLOGE_MENU.png" />

<img width="640" height="480" alt="OS2-Zero : l'Horloge, chronomètre et tours" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/HORLOGE_CHRONO.png" />

<img width="640" height="480" alt="OS2-Zero : l'Horloge, minuterie en marche" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/HORLOGE_MINUTERIE.png" />

<img width="640" height="480" alt="OS2-Zero : l'Horloge, alarme déclenchée" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/HORLOGE_ALARME.png" />

<img width="640" height="480" alt="OS2-Zero : l'Horloge agrandie, le cadran suit la fenêtre" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/HORLOGE_REDIM.png" />

Limites : pas de « toujours visible » (PMWIN n'a pas de fenêtre au-dessus des autres ; seule l'alarme ramène la fenêtre au premier plan) ; le son (DosBeep) n'a pas pu être écouté dans QEMU sans affichage, seul le déclenchement est vérifié ; Régler la date et l'heure n'a pas été essayé dans QEMU.

## Calendrier (CALENDAR.PAS)


Le <b>Calendrier</b> (objet du dossier <b>Productivité</b>, <code>CALENDAR.EXE</code>) est un calendrier grégorien des années 1 à 9999, avec les menus <b>Fichier</b>, <b>Edition</b>, <b>Affichage</b>, <b>Aller</b>, <b>Rechercher</b>, <b>Outils</b>, <b>Options</b> et <b>Aide</b> et l'apparence d'OS/2 Warp 3.
<ul>
	<li><b>Vues</b> : <b>Mois</b> (grille avec les numéros de semaine ISO, fériés en rouge, phases de la lune et événements dans les cases), <b>Semaine</b> et <b>Année</b> (12 mini-mois) ; barre de boutons ( &lt;&lt; &lt; &gt; &gt;&gt; ), Aujourd'hui, clavier (flèches, Pg Préc/Pg Suiv, M, S, A, T), double clic. Le panneau de droite donne, pour le jour choisi : jour de l'année et jours restants, semaine ISO, trimestre, année bissextile ou non, jour julien, phase et éclairement de la lune, écart avec aujourd'hui et événements.</li>
	<li><b>Rechercher une date</b> (Ctrl+F) : jour, mois (nombre ou nom) et année donnent le <b>jour de la semaine</b>, la semaine ISO, le jour de l'année, le trimestre, l'année bissextile, le jour julien, l'écart avec aujourd'hui, le jour férié, la lune et Pâques de cette année ; « Aller à cette date » y place le calendrier.</li>
	<li><b>Années bissextiles</b> : une année est-elle bissextile, et pourquoi (divisible par 4, par 100, par 400) ; précédente et suivante ; liste des années bissextiles d'un intervalle avec le jour de la semaine du 29 février ; bouton Règle... (règle grégorienne) ; l'aide explique aussi la réforme de 1582.</li>
	<li><b>Outils</b> : écart entre deux dates (jours, semaines, années/mois/jours, jours de semaine, jours ouvrables sans les fériés), ajouter des jours, semaines, mois ou années à une date (ou N jours ouvrables), rechercher un jour de semaine (tous les vendredis 13 d'une période), jours fériés de l'année (Québec, Canada ou France, Pâques calculé) et prochain férié, phases de la lune de l'année.</li>
	<li><b>Événements</b> : ajout, remplacement, suppression, heure facultative, répétition chaque semaine, mois ou année ; recherche d'un événement ; gardés dans <code>C:\CALENDAR.DAT</code> (une ligne par événement). Exporter l'année en texte, copier le mois ou l'année dans le presse-papiers ; premier jour de la semaine (dimanche ou lundi) en option.</li>
	<li><code>CALENDAR /TEST</code> : 75 vérifications sur COM1 (jours de la semaine de dates connues, années bissextiles, semaines ISO, Pâques, jour julien, écarts et ajouts, les 3 652 059 dates de l'an 1 à 9999 aller-retour, fériés, lune) : 75 réussies dans QEMU.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : le Calendrier, vue Mois et panneau du jour" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CALENDAR_MOIS.png" />

<img width="640" height="480" alt="OS2-Zero : le Calendrier, Rechercher une date (4 juillet 1776, un jeudi)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CALENDAR_RECHERCHE.png" />

<img width="640" height="480" alt="OS2-Zero : le Calendrier, années bissextiles" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CALENDAR_BISSEXTILE.png" />

<img width="640" height="480" alt="OS2-Zero : le Calendrier, vue Année" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CALENDAR_ANNEE.png" />

<img width="640" height="480" alt="OS2-Zero : le Calendrier, vue Semaine" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CALENDAR_SEMAINE.png" />

<img width="640" height="480" alt="OS2-Zero : le Calendrier, menu Rechercher" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CALENDAR_MENU.png" />

<img width="640" height="480" alt="OS2-Zero : le Calendrier, événements d'un jour" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CALENDAR_EVENEMENT.png" />

<img width="640" height="480" alt="OS2-Zero : le Calendrier, recherche des vendredis 13" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CALENDAR_JOURSEMAINE.png" />

<img width="640" height="480" alt="OS2-Zero : le Calendrier, écart entre deux dates" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CALENDAR_ECART.png" />

<img width="640" height="480" alt="OS2-Zero : le Calendrier, ajout de jours ouvrables" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CALENDAR_AJOUT.png" />

<img width="640" height="480" alt="OS2-Zero : le Calendrier, jours fériés du Québec" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CALENDAR_FERIES.png" />

<img width="640" height="480" alt="OS2-Zero : le Calendrier, phases de la lune" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CALENDAR_LUNE.png" />

Limites : lune en heures UTC, à quelques minutes près ; les reports d'un jour férié tombé une fin de semaine ne sont pas gérés ; calendrier grégorien proleptique avant 1582 ; 1000 événements au plus ; pas d'impression.

## Carnet d'adresses (APPS/CARNET.PAS)

Le <b>Carnet d'adresses</b> (`CARNET.EXE`, source [APPS/CARNET.PAS](https://github.com/gladir/OS2-0/blob/main/APPS/CARNET.PAS)) est le portage pour Presentation Manager du Carnet d'adresses de Pasdows 95 (`APPS/WAB.PAS` du dépôt gladir/Pasdows95). Il présente les contacts dans une liste à colonnes (Nom, Adresse de messagerie, Tél. bureau, Tél. domicile), sous une barre d'outils (Nouveau contact, Propriétés, Supprimer, Rechercher) et la zone « Tapez le nom ou sélectionnez-le dans la liste ».

<img width="640" height="480" alt="Le Carnet d'adresses dans le dossier Productivité" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CARNET_DOSSIER.png" />

<img width="640" height="480" alt="Carnet d'adresses" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CARNET_ADRESSES.png" />

<ul>
<li><b>Fiche du contact</b> (Nouveau contact Ctrl+N, Propriétés par Entrée ou double clic) : prénom, nom, messagerie, téléphones (domicile, bureau, mobile), société, adresse, ville, code postal, pays, fonction et remarques. Tab passe d'un champ à l'autre.</li>
<li><b>Tri</b> par un clic sur l'en-tête d'une colonne (un second clic inverse l'ordre) ou par le menu Affichage : nom, prénom, adresse de messagerie, téléphones, société.</li>
<li><b>Recherche</b> : la zone de saisie choisit le premier nom qui commence par le texte tapé ; Rechercher (Ctrl+F) et Rechercher le suivant (Ctrl+G) cherchent dans tous les champs, sans tenir compte des majuscules ni des accents.</li>
<li><b>Importer et exporter</b> : fichiers CSV (virgule ou point-virgule, en-têtes de Windows, d'Outlook ou d'Outlink reconnus) et cartes de visite vCard (.VCF ; lecture des versions 2.1, 3.0 et 4.0, écriture de la 3.0 en UTF-8). Le codage du fichier importé (UTF-8, Windows-1252 ou page 850) est reconnu automatiquement.</li>
<li><b>Menu contextuel</b> (bouton 2) sur la liste : Nouveau contact, Propriétés, Supprimer, Copier la fiche, Exporter la fiche en vCard.</li>
<li><b>Imprimer</b> (Ctrl+P) la fiche choisie, la liste ou toutes les fiches sur l'imprimante (PRN) ; <b>Copier</b> la fiche en texte dans le presse-papiers.</li>
<li>Le carnet est enregistré à chaque changement dans <code>CARNET.WAB</code> : <code>%HOME%\CARNET.WAB</code> si la variable HOME est définie, sinon <code>C:\CARNET.WAB</code> ; un autre carnet se donne sur la ligne de commande (<code>CARNET D:\AMIS.WAB</code>). C'est le format du Carnet d'adresses de Pasdows 95 (ligne d'en-tête <code>PASDOWS-WAB 1</code>, un contact par ligne, champs séparés par des tabulations, texte ANSI) : les deux programmes échangent leurs carnets tels quels.</li>
</ul>

<img width="640" height="480" alt="Nouveau contact" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CARNET_NOUVEAU.png" />
<img width="640" height="480" alt="Menu contextuel du Carnet d'adresses" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CARNET_CONTEXTE.png" />
<img width="640" height="480" alt="Carnet d'adresses : menu Fichier" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CARNET_MENU_FICHIER.png" />
<img width="640" height="480" alt="Carnet d'adresses : menu Édition" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CARNET_MENU_EDITION.png" />
<img width="640" height="480" alt="Carnet d'adresses : menu Affichage" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CARNET_MENU_AFFICHAGE.png" />
<img width="640" height="480" alt="Carnet d'adresses : Imprimer" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CARNET_IMPRIMER.png" />
<img width="640" height="480" alt="Carnet d'adresses : Aide" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CARNET_AIDE.png" />

L'objet <b>Carnet d'adresses</b> est dans le dossier Productivité, après l'Horloge (icône d'un carnet bleu à anneaux et onglets de couleur), avec son nom traduit dans les 49 langues du bureau. Limites : 79 caractères par champ ; sur le CD en direct, <code>C:\CARNET.WAB</code> est perdu au redémarrage.

## Davidson Project (APPS/DAVIDSON.PAS) : gestion de projets d'OFFICE-0

Le dossier <b>Productivité</b> contient <b>Davidson Project</b> (DAVIDSON.EXE, source [APPS/DAVIDSON.PAS](https://github.com/gladir/OS2-0/blob/main/APPS/DAVIDSON.PAS), un seul fichier ; icône d'un diagramme de Gantt), le logiciel de gestion de projets du dépôt <b>OFFICE-0</b> (PROJECT.PAS) porté vers Presentation Manager. Le corps de l'original est conservé en entier ; toutes ses fonctions restent :

<ul>
<li><b>Vues</b> : diagramme de <b>Gantt</b> (tableau des tâches, barres, chemin critique en rouge, jalons, liens), <b>réseau PERT</b>, feuille des <b>ressources</b>, <b>utilisation</b> (heures par jour, par tâche ou par ressource), <b>calendrier</b> ; zoom avant, arrière, ajuster.</li>
<li><b>Tâches</b> : tâches résumé (abaisser, relever), jalons, prédécesseurs (FD, DD, FF, DF avec décalage), pourcentage d'achèvement, priorité, marges totale et libre, colonnes et champs personnalisés, notes, images BMP, PCX et GIF ; annuler et rétablir ; couper, copier, coller.</li>
<li><b>Outils</b> : tableau des ressources, nivellement, suivi, planning de base, calendriers du projet, statistiques, rapports avec aperçu, impression et exportation.</li>
<li><b>Mesure du logiciel</b> : atelier <b>COSMIC</b> (processus fonctionnels, mouvements de données E/X/R/W, CFP, analyse des exigences, estimation) et mesures <b>IFPUG</b> (UFP, VAF, AFP).</li>
<li><b>Fichiers</b> : projets <code>.MPP</code>, <code>.MPT</code>, <code>.MPD</code>, <code>.MPX</code>, <code>.XML</code> (Microsoft Project), <code>.CSV</code> et <code>.COS</code> (COSMIC).</li>
</ul>

Pour OS/2 : fenêtre de PM de 640 × 430 points dont la barre de titre donne le nom du projet ; vraie barre de menus de PM (Fichier, Édition, Affichage, Insertion, Format, Outils, Projet, COSMIC, Fenêtre, Aide, avec mnémoniques, raccourcis et choix grisés) ; chaque boîte de l'original (Infos projet, Propriétés, Infos tâche, Suivi, Rapports, IFPUG, COSMIC, Formats, Colonnes, Calendriers...) s'ouvre dans sa propre fenêtre de dialogue de PM, modale ; boîtes de fichiers, messages (Oui/Non/Annuler), saisie, menu contextuel surgissant et presse-papiers de PM. Quitter avec un projet modifié propose de l'enregistrer ; Ctrl+N, Ctrl+O, Ctrl+S, Ctrl+P et Ctrl+G fonctionnent. Lancé sans fichier, le programme se place dans <code>C:\DAVIDSON</code>, qui contient quatre projets d'exemple : <code>MAISON.MPP</code> (construction d'une maison, 30 tâches, 7 ressources), <code>LOGICIEL.XML</code> et <code>LOGICIEL.COS</code> (projet logiciel mesuré en COSMIC : 4 processus, 11 CFP), <code>DEMENAG.MPX</code> (déménagement de bureaux). <code>DAVIDSON fichier</code> ouvre un projet ; <code>DAVIDSON /TEST</code> fait les essais des calculs et des fichiers (sortie sur COM1).

<b>Corrigé (défauts de l'original trouvés par les essais).</b> La lecture d'un <code>.XML</code> (et donc d'un <code>.MPP</code>) bouclait sans fin dès la 7<sup>e</sup> tâche ; la lecture d'un <code>.MPX</code> prenait la ligne de modèle pour une tâche ; les <code>.CSV</code> et <code>.MPX</code> enregistrés perdaient les prédécesseurs (ils sont maintenant écrits et relus, par exemple <code>3;5DD+2</code>) ; les boutons Paramètres et Fermer de l'atelier COSMIC ne répondaient pas à la souris ; dans les vues Réseau, Utilisation et Calendrier, les noms des tâches et des ressources étaient coupés à deux ou trois caractères (largeur donnée en caractères au lieu de points).

Essais dans QEMU : ouverture des quatre exemples (boîte de fichiers de PM et ligne de commande), les cinq vues, Informations sur la tâche, menu contextuel, copier-coller d'une tâche par le presse-papiers de PM, rapport et aperçu, atelier COSMIC, enregistrement, Alt+F4 avec la question d'enregistrement ; <code>DAVIDSON /TEST</code> réussit ses 83 essais.

<img width="640" height="480" alt="L'objet Davidson Project dans le dossier Productivité" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DAVIDSON_DOSSIER.png" />
<img width="640" height="480" alt="Davidson Project : DEMENAG.MPX, diagramme de Gantt" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DAVIDSON_DEMENAG.png" />
<img width="640" height="480" alt="Davidson Project : réseau PERT de DEMENAG.MPX" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DAVIDSON_PERT.png" />

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DAVIDSON_ACCUEIL.png" width="400" alt="Écran d'accueil"><br><i>Écran d'accueil</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DAVIDSON_OUVRIR.png" width="400" alt="Ouvrir : boîte de fichiers de PM, C:\DAVIDSON"><br><i>Ouvrir : boîte de fichiers de PM, C:\DAVIDSON</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DAVIDSON_GANTT.png" width="400" alt="MAISON.MPP : tableau des tâches et diagramme de Gantt"><br><i>MAISON.MPP : tableau des tâches et diagramme de Gantt</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DAVIDSON_MENU.png" width="400" alt="Menu contextuel de PM (Liens)"><br><i>Menu contextuel de PM (Liens)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DAVIDSON_TACHE.png" width="400" alt="Informations sur la tâche (Maj+F2)"><br><i>Informations sur la tâche (Maj+F2)</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DAVIDSON_RAPPORT.png" width="400" alt="Rapport : liste des tâches"><br><i>Rapport : liste des tâches</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DAVIDSON_COSMIC.png" width="400" alt="Atelier COSMIC : processus fonctionnels"><br><i>Atelier COSMIC : processus fonctionnels</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DAVIDSON_LOGICIEL.png" width="400" alt="LOGICIEL.XML : ruban Accueil"><br><i>LOGICIEL.XML : ruban Accueil</i></td>
	</tr>
</table>

<b>Nouveau (fichiers de projet ouverts depuis OS2-Zero).</b> Un projet <code>.MPP</code>, <code>.MPT</code> (modèle) ou <code>.MPX</code> s'ouvre dans Davidson Project par un double clic (ou Entrée) dans l'<a href="Applications-principales#explorateur-os2-zero-explorerpas">Explorateur OS2-Zero</a>, dans un dossier de lecteur du bureau ou dans North Commander. Avant, l'Explorateur répondait « Aucune application n'est associée à ce fichier ». L'Explorateur affiche ces fichiers comme « Projet (Davidson Project) ». Le bureau leur donne l'icône de Davidson Project (seulement si C:\DAVIDSON.EXE est installé). Davidson Project charge le fichier reçu en paramètre selon son extension. Les fichiers <code>.XML</code> restent associés à leur application habituelle ; un projet XML s'ouvre par Fichier → Ouvrir.

Essayé dans OS2-Zero (QEMU) : l'Explorateur ouvert dans <code>C:\DAVIDSON</code>, Entrée sur MAISON.MPP puis sur DEMENAG.MPX : chaque projet s'ouvre dans Davidson Project avec son diagramme de Gantt. North Commander dans <code>C:\DAVIDSON</code>, Entrée sur MAISON.MPP : même résultat.

<img width="640" height="480" alt="MAISON.MPP ouvert depuis l'Explorateur OS2-Zero dans Davidson Project" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DAVIDSON_EXPLORATEUR.png" />

## Accès (APPS/ACCES.PAS) : bases de données d'OFFICE-0

Le dossier <b>Productivité</b> contient <b>Accès</b> (ACCES.EXE, source [APPS/ACCES.PAS](https://github.com/gladir/OS2-0/blob/main/APPS/ACCES.PAS), un seul fichier ; icône d'une grille de table et d'un cylindre bordeaux), le gestionnaire de bases de données relationnelles du dépôt <b>OFFICE-0</b> (ACCESS.PAS) porté vers Presentation Manager. Le moteur de l'original est conservé ; toutes ses vues restent :

<ul>
<li><b>Fenêtre Base de données</b> (F11) : panneau des objets et onglets Tables, Requêtes, Formulaires, États (Macros et Modules inactifs comme dans l'original) ; boutons Ouvrir, Créer et Supprimer, utilisables aussi au clavier.</li>
<li><b>Feuille de données</b> : saisie (F2, Entrée, frappe directe, Échap), valeur contrôlée selon le type du champ (texte refusé dans un champ Monétaire ou Oui/Non ; « 29,99 » devient 29.99), colonnes redimensionnables à la souris, défilement horizontal, ligne « * (Nouvel enregistrement) », tri croissant ou décroissant, Filtre / Tri.</li>
<li><b>Mode Création</b> : grille Nom / Type / Description, 15 types (liste par F4), propriétés (F6), ajout et suppression de champs (Inser, Suppr), clé primaire.</li>
<li><b>Requêtes</b> : éditeur SQL et grille des résultats (F5). Le moteur SQL comprend <code>SELECT [DISTINCT] ... [AS] ... FROM ... WHERE ... ORDER BY ... ASC|DESC</code>, <code>INSERT ... VALUES</code>, <code>UPDATE ... SET ... WHERE</code>, <code>DELETE ... WHERE</code>, <code>CREATE TABLE</code> (types, PRIMARY KEY, NOT NULL), <code>DROP TABLE</code>, <code>LIKE</code>, <code>AND</code>, <code>OR</code>, <code>NOT</code>, les quatre opérations et les parenthèses.</li>
<li><b>Formulaires</b> (un champ par ligne, case à cocher pour Oui/Non), <b>États</b> (aperçu paginé, Pg.Préc / Pg.Suiv) et <b>Relations</b> (boîtes déplaçables à la souris, jointures un-à-plusieurs, intégrité référentielle, mises à jour et suppressions en cascade).</li>
<li><b>Fichiers</b> : bases <code>.MDB</code> (format binaire d'OFFICE-0) et scripts <code>.SQL</code> (CREATE TABLE / INSERT INTO) ; importation et exportation <code>.CSV</code> ; Imprimer écrit un fichier texte.</li>
</ul>

Pour OS/2 : vraie barre de menus de PM (Fichier, Édition, Affichage, Insérer, Format, Enregistrements, Outils, Fenêtre, Aide, avec mnémoniques, raccourcis et choix grisés ou cochés selon la vue) ; la barre d'outils de l'original est gardée, en boutons en relief à l'OS/2 ; barre d'état à deux cases ; les boîtes dessinées (À propos, Ajouter une relation, Aide) s'ouvrent dans des fenêtres de dialogue de PM ; boîtes de fichiers, messages, questions (Oui / Non / Annuler à la fermeture d'une base modifiée) et presse-papiers de PM (une cellule, un enregistrement, une table entière en colonnes séparées par des tabulations, ou le texte SQL). F10 ouvre la barre de menus, comme dans OS/2. Les choix de l'original qui affichaient « à implémenter » (Couper, Copier, Coller, Rechercher, Remplacer, Atteindre, Police, Cellules, Hauteur de ligne, Largeur de colonne...) sont tous faits ; Annuler et Rétablir gardent 64 niveaux.

Lancé sans fichier, le programme se place dans <code>C:\ACCES</code> et ouvre <code>COMMERCE.MDB</code>. Ce dossier contient quatre bases d'exemple : <code>COMMERCE.MDB</code> (Clients, Produits, Commandes, Lignes : 44 enregistrements, 3 relations, 4 requêtes, 3 formulaires, 2 états), <code>BIBLIO.MDB</code> (Auteurs, Livres, Prêts), <code>INVENT.SQL</code> (Fournisseurs, Articles, Mouvements) et <code>ECOLE.SQL</code> (Classes, Élèves, Matières, Notes). Ligne de commande : <code>ACCES [/CLASSICMENU | /RUBANMENU] [base.MDB | base.SQL]</code> ; <code>ACCES /?</code> affiche l'aide ; <code>ACCES /TEST</code> fait 90 essais internes (moteur SQL, feuille de données, mode Création, fichiers, exemples, menus ; sortie sur COM1). Une base <code>.MDB</code> s'ouvre aussi par un double clic dans un dossier du bureau, dans l'Explorateur OS2-Zero (« Base de données (Accès) ») ou dans North Commander.

Les requêtes, formulaires et états sont maintenant enregistrés : dans un <code>.MDB</code>, par un bloc <code>OFQ1</code> ajouté en fin de fichier, que l'original ignore (un <code>.MDB</code> de l'original se lit toujours) ; dans un <code>.SQL</code>, par des commentaires <code>--@</code> (relations, requêtes, formulaires, états) que l'original prend pour des commentaires.

<b>Corrigé (défauts de l'original trouvés par les essais).</b> Le <code>.MDB</code> perdait les requêtes, formulaires et états ; le <code>.SQL</code> perdait aussi les relations et coupait toute instruction de plus de 250 caractères ; les calculs SQL étaient tronqués à l'entier (10 / 4 donnait 2) ; <code>UPDATE ... SET ... WHERE</code> modifiait toutes les lignes ; <code>WHERE Prix 20</code> (condition incomplète) gardait tout, et <code>DELETE</code> supprimait tout : c'est maintenant une erreur ; DISTINCT et AS étaient ignorés ; DROP TABLE laissait des relations, formulaires et états pointer sur une autre table ; l'export CSV et les états comptaient les enregistrements supprimés ; Ctrl+H était pris pour Retour arrière ; ouvrir un fichier introuvable vidait la base en cours ; une erreur d'E/S arrêtait le programme (« Runtime error 2 »).

Essais dans QEMU : <code>ACCES /TEST</code> réussit ses 90 essais ; ouverture des exemples (au lancement, par Ctrl+O et par un double clic sur BIBLIO.MDB dans le dossier <code>C:\ACCES</code> du bureau) ; chaque type d'objet ; création d'une table (types Monétaire et Oui/Non, valeurs refusées), enregistrement en <code>.MDB</code> puis en <code>.SQL</code>, relecture identique ; menus, Rechercher, Filtre / Tri, À propos, Aide ; Alt+F4 avec la question d'enregistrement. Limites : la vue est dessinée avec la police 8 × 8 (Format → Police le signale) ; une colonne de plus de 26 caractères est coupée à l'écran (Format → Largeur de colonne ou la souris l'élargissent).

<b>Optimisé (demande 331) : registres d'OS2PC.</b> La directive <code>{$OPTIMIZATION REGVAR,PEEPHOLE}</code> est active dans tout ACCES.PAS (variables locales dans ESI, EDI et EBX) et <code>Register</code> est posé sur 29 petites routines appelées très souvent (<code>WrB</code>, <code>WrW</code>, <code>WrL</code>, <code>Plot</code>, <code>FillSpan</code>, <code>PeekB</code>, <code>SqlIsAlpha</code>, <code>SqlIsDigit</code>, <code>SqlIsAlnum</code>, <code>RowAtY</code>, <code>DesignColumnX</code>, <code>SkCmp</code>...), toutes vérifiées dans le listage <code>-asm</code> (entrée <code>NOM_R</code>). Algorithmes améliorés sans changer les résultats : les tris (ORDER BY, Tri croissant et décroissant, tri d'un résultat de requête) passent par un tri par fusion stable sur des clés préparées une seule fois, au lieu d'un tri à bulles qui convertissait les deux valeurs à chaque comparaison (une colonne qui mêle nombres et textes garde l'algorithme d'origine) ; le moteur SQL garde les jetons d'une condition WHERE ou d'un SET pendant la boucle des enregistrements au lieu de relire le texte à chaque ligne, et compare les noms et les textes en majuscules sans copie ; les lignes horizontales et les lettres sont écrites directement dans l'image. Nouveau mode <code>ACCES /BENCH</code> (sans fenêtre, résultats sur COM1) : CREATE et 2 012 INSERT, 10 SELECT trois fois, UPDATE et DELETE, 7 tris de 2 000 enregistrements, Rechercher et Remplacer, fichiers .MDB, .SQL et .CSV, puis le dessin de chaque vue, avec le temps et l'empreinte de chaque étape. Mesures dans QEMU (<code>-icount shift=1</code>, temps de l'invité), avant → après :

<table>
	<tr><th>Étape</th><th>Avant</th><th>Après</th></tr>
	<tr><td>CREATE TABLE et 2 012 INSERT</td><td>580 ms</td><td>470 ms</td></tr>
	<tr><td>10 SELECT × 3 (WHERE, LIKE, ORDER BY...)</td><td>5 640 ms</td><td>890 ms</td></tr>
	<tr><td>3 UPDATE et 1 DELETE</td><td>250 ms</td><td>100 ms</td></tr>
	<tr><td>7 tris de 2 000 enregistrements</td><td>47 200 ms</td><td>160 ms</td></tr>
	<tr><td>Rechercher (5 + 150) et 2 Remplacer tout</td><td>240 ms</td><td>230 ms</td></tr>
	<tr><td>Fichiers .MDB, .SQL, .CSV (enregistrer et relire)</td><td>1 070 ms</td><td>960 ms</td></tr>
	<tr><td>Feuille de données, 60 positions</td><td>5 260 ms</td><td>2 270 ms</td></tr>
	<tr><td>Formulaire, état, requête, relations, Création, fenêtre Base de données</td><td>5 770 ms</td><td>2 420 ms</td></tr>
	<tr><td><b>Total</b></td><td><b>66 010 ms</b></td><td><b>7 500 ms</b></td></tr>
</table>

Les 17 empreintes sont identiques avant et après, et <code>ACCES /TEST</code> donne la même sortie (90 essais, 90 réussis). ACCES.EXE passe de 445 440 à 378 880 octets. Aucun défaut d'OS2PC n'a été trouvé.

<img width="640" height="480" alt="L'objet Accès dans le dossier Productivité" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ACCES_DOSSIER.png" />
<img width="640" height="480" alt="Accès : fenêtre Base de données de COMMERCE.MDB" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ACCES.png" />
<img width="640" height="480" alt="Accès : feuille de données Clients" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ACCES_TABLE.png" />

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ACCES_CREATION.png" width="400" alt="Mode Création d'une nouvelle table (Monétaire choisi par F4)"><br><i>Mode Création d'une nouvelle table (Monétaire choisi par F4)</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ACCES_SAISIE.png" width="400" alt="Saisie : une valeur refusée dans un champ Monétaire"><br><i>Saisie : une valeur refusée dans un champ Monétaire</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ACCES_REQUETE.png" width="400" alt="Requête CommandesEnCours exécutée (F5)"><br><i>Requête CommandesEnCours exécutée (F5)</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ACCES_FORMULAIRE.png" width="400" alt="Formulaire FicheProduit"><br><i>Formulaire FicheProduit</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ACCES_ETAT.png" width="400" alt="État ListeDesClients"><br><i>État ListeDesClients</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ACCES_RELATIONS.png" width="400" alt="Fenêtre Relations (boîte déplacée à la souris)"><br><i>Fenêtre Relations (boîte déplacée à la souris)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ACCES_MENU.png" width="400" alt="Menu Édition de PM"><br><i>Menu Édition de PM</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ACCES_OUVRIR.png" width="400" alt="Ouvrir une base : boîte de fichiers de PM"><br><i>Ouvrir une base : boîte de fichiers de PM</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ACCES_APROPOS.png" width="400" alt="À propos d'Accès"><br><i>À propos d'Accès</i></td>
	</tr>
</table>

## AutraCAD (APPS/AUTRACAD.PAS) : dessin assisté par ordinateur de CloneDRAW

Le dossier <b>Productivité</b> contient <b>AutraCAD</b> (AUTRACAD.EXE, source [APPS/AUTRACAD.PAS](https://github.com/gladir/OS2-0/blob/main/APPS/AUTRACAD.PAS), un seul fichier ; icône d'un plan bleu quadrillé avec une maison, une cote rouge et un crayon), la version de l'auteur d'AutoCAD tirée du dépôt <b>CloneDRAW</b> (AUTOCAD.PAS) et portée vers Presentation Manager. Tout le logiciel d'origine et toutes ses améliorations sont gardés :

<ul>
<li><b>Dessin</b> : ligne, demi-droite, droite de construction, polyligne, polygone, rectangle, arc, cercle, spline, ellipse, point (styles et taille), hachures, région, texte, surface, solide ; chaque outil ouvre sa boîte de saisie (onglets Relatif, Absolue, Polaire, couleur et palette, aperçu dessiné).</li>
<li><b>Modification</b> : effacer, copier, miroir, décaler, réseau, déplacer, rotation, échelle, étirer, briser, chanfrein, raccord, décomposer, propriétés et copie des propriétés ; sélection par clic, par fenêtre et par fenêtre croisée, poignées ; Annuler et Rétablir.</li>
<li><b>Calques</b> (visibilité, verrouillage, gel, couleur, type et épaisseur de ligne), couleurs ACI, types de ligne avec échelle, épaisseurs, <b>cotations</b> (linéaire, alignée, longueur d'arc, ordonnée, rayon, diamètre, angulaire, ligne de base, continue, repère, cotation rapide), <b>blocs</b>, références externes, références d'images, objets OLE, importation 3DS et SAT.</li>
<li><b>Affichage</b> : zoom (avant, arrière, fenêtre, étendue, tout, molette), panoramique, grille, accrochage, ortho, curseur en croix et coordonnées, panneau des propriétés, barres d'outils avec infobulles, unités (types, précision, angles, unité d'insertion, règles).</li>
<li><b>Ligne de commande</b> (« Command: ») : commandes tapées (<code>LINE</code>, <code>CIRCLE</code>, <code>RECTANG</code>, <code>ARC</code>, <code>PLINE</code>...) qui demandent ensuite leurs points, et <b>interpréteur AutoLISP</b> (analyseur, évaluateur, <code>setq</code>, <code>defun</code>, <code>if</code>, <code>cond</code>, <code>while</code>, <code>foreach</code>, <code>mapcar</code>, fonctions mathématiques, listes et chaînes, <code>command</code>, <code>entmake</code>, <code>entmod</code>, <code>entget</code>, <code>entsel</code>, <code>ssget</code>...), applications <code>.LSP</code> et scripts <code>.SCR</code>.</li>
<li><b>Fichiers</b> : DWG (lecture et écriture), DXF, SVG et Visio (VSD, VSDX) en importation et en exportation.</li>
</ul>

Pour OS/2 : vraie barre de menus de PM faite des onze menus de l'original (Fichier, Édition, Affichage, Insertion, Format, Outils, Dessin, Cotation, Modifier, Fenêtre, Aide ; mnémoniques, raccourcis affichés et actifs avec Ctrl, Suppr, F1), sur deux lignes à 640 × 480 ; menus surgissants de PM pour le clic droit dans le dessin et pour le clic droit sur la ligne de commande (commandes rangées par catégorie, en sous-menus) ; boîtes de fichiers de PM (répertoires, lecteurs, type de fichier) pour Ouvrir, Enregistrer sous, Importer, Exporter et les autres choix des menus qui demandent un nom de fichier (la saisie dans la ligne de commande reste possible) ; boîtes de message et question de PM (Oui / Non / Annuler avant de quitter un dessin modifié). Les boîtes dessinées de l'original (saisie des commandes, Unités, Style de point, Épaisseur et Type de ligne, À propos) gardent leurs champs, palettes, règles et aperçus dans une fenêtre de dialogue de PM. La zone de dessin, les barres d'outils, la ligne de commande et la barre d'état sont dessinées par le code d'origine dans une image en mémoire recopiée par <code>GpiDrawBits</code> ; la boucle principale rend la main à PM à chaque tour.

Lancé sans fichier, le programme se place dans <code>C:\AUTRACAD</code>, qui contient huit dessins d'exemple (<code>ARC</code>, <code>CERCLE</code>, <code>ETOILE</code>, <code>LIGNE</code>, <code>MAISON</code>, <code>RECT</code>, <code>ROUE</code> et le plan de site <code>TERRAIN1</code>, 443 objets). Ligne de commande : <code>AUTRACAD [-maxscreen] [dessin.dwg]</code> (un <code>.DXF</code>, <code>.SVG</code>, <code>.VSD</code> ou <code>.VSDX</code> est importé) ; <code>-maxscreen</code> agrandit la fenêtre « Command: » ; <code>AUTRACAD /?</code> affiche l'aide ; <code>AUTRACAD /TEST</code> fait 27 essais sans fenêtre (lecture des huit exemples, écriture et relecture DWG, DXF, SVG et Visio, AutoLISP dont <code>defun</code>, <code>(command "LINE" ...)</code> et <code>(command "CIRCLE" ...)</code> ; sortie sur COM1). Échap annule la commande en cours (<code>*Cancel*</code>) mais ne ferme pas le programme, comme sous OS/2 : on quitte par Alt+F4 ou Fichier → Quitter (avec la question si le dessin est modifié) ; la version d'origine quittait sur Échap.

<b>Corrigé (défauts de l'original trouvés par les essais).</b> Toute expression AutoLISP finissait en erreur « Parenthèse fermante attendue » (<code>LispNextChar</code> s'appelait lui-même et consommait toute l'entrée) ; <code>(command "LINE" ...)</code>, <code>entmake</code> et la création d'un objet reprenaient d'anciennes cases au-delà du nombre d'objets et faisaient réapparaître des centaines d'objets effacés ; les actions du menu contextuel (répéter la dernière commande, couper, copier, coller, effacer) n'étaient pas branchées ; l'importation et l'exportation Visio existaient sans être proposées par les menus.

<b>Défaut d'OS2PC contourné.</b> Dans <code>With ... Do</code>, le champ d'enregistrement <code>Line</code> était pris pour la procédure <code>Line</code> de l'unité Graph intégrée au compilateur (appel de <code>MoveToEx</code>, absent de DOSCALLS : SYS1804) ; le champ était écrit en entier. <b>Corrigé</b> depuis dans OS2PC (un champ du <code>With</code> masque la routine prédéfinie, voir [Construction](Construction#os2pc--champ-dun-with-qui-porte-le-nom-dune-routine-prédéfinie-line-corrigé)) : AutraCAD écrit de nouveau <code>Line := 0</code>. Les variables globales d'AutraCAD font plus de 40 Mo : le noyau charge le programme hors de la fenêtre des programmes (00400000h-007FFFFFh) et PMWIN appelle alors ses procédures de fenêtre avec la convention _System (arguments dans l'ordre inverse) ; les procédures de fenêtre passent donc par une entrée qui remet l'ordre selon l'adresse de chargement.

Essais dans QEMU : <code>AUTRACAD /TEST</code> réussissait ses 24 essais (27 depuis les corrections ci-dessous) ; lancement depuis le dossier Productivité (et, avec 128 Mo de mémoire, par <code>STARTUP.CMD</code>), ouverture de MAISON.DWG et TERRAIN1.DWG par la boîte de fichiers, ligne et rectangle par leurs boîtes de saisie, <code>CIRCLE</code> et une expression AutoLISP <code>(command "LINE" ...)</code> tapées, sélection d'un cercle, Suppr puis Ctrl+Z, menus surgissants (dessin et ligne de commande, sous-menu Dessin → Rectangle), Unités, Type de ligne, Style de point, À propos, enregistrement en <code>.DXF</code> puis relecture, exportation <code>.SVG</code>, Alt+F4 (question Oui / Non / Annuler) et Fichier → Quitter, deuxième lancement. Limites (celles de l'original, gardées) : l'importation d'un <code>.VSDX</code> écrit par AutraCAD ne relit aucun objet ; à 640 points de large, « Sel: n obj » chevauche le zoom dans la barre d'état. Les autres limites relevées à l'intégration (DXF, <code>defun</code>, <code>strcat</code>, résultat AutoLISP, menu du clic droit en anglais, Ouvrir sans question) sont corrigées : voir le paragraphe suivant.

<b>Corrigé (intégration dans OS2-Zero).</b> Un <code>.DXF</code> relu perdait une entité sur deux : la lecture prenait le nom de l'entité suivante puis le jetait (222 des 443 objets de TERRAIN1 ; maintenant 443 sur 443, et l'essai <code>/TEST</code> compare le nombre exact). Une fonction définie par <code>defun</code> est maintenant trouvée à l'appel : sa définition est recopiée hors de la réserve de nœuds du parseur (vidée à chaque expression), et l'appel lie les paramètres, met à <code>nil</code> les variables locales écrites après <code>/</code>, puis rend leur valeur aux variables ; la récursivité marche (<code>(fact 6)</code> donne 720). <code>strcat</code> ne double plus les guillemets (<code>"AutraCAD"</code>). Le résultat d'une expression AutoLISP tapée s'affiche dans la ligne de commande (<code>(aire 2) =&gt; 12.56636</code>), comme dans AutoCAD. <code>(command "CIRCLE" "0,0" "40")</code> lisait le rayon donné entre guillemets comme 0 (cercle invisible) ; les objets créés par <code>(command ...)</code> prennent maintenant le calque, la couleur et le type de trait courants, comme les commandes tapées. Ouvrir (menu Fichier ou bouton de la barre d'outils) et Nouveau proposent d'enregistrer un dessin modifié (Oui / Non / Annuler), comme à la sortie ; un dessin ouvert n'est plus marqué modifié. Le menu du clic droit dans le dessin est en français (Répéter la dernière commande, Saisies récentes, Couper, Copier, Coller, Effacer, Panoramique, Zoom, Propriétés, Options...). Essayé dans QEMU : <code>/TEST</code> 27 sur 27, menu du clic droit, Échap (le programme reste ouvert), <code>defun</code> puis appel, <code>(command "CIRCLE" ...)</code> visible, Ouvrir sur un dessin modifié (Annuler garde le dessin, Non ouvre la boîte de fichiers, ROUE.DWG s'ouvre sans astérisque), Alt+F4, lancement depuis le dossier Productivité. L'impression, <code>-maxscreen</code>, les références externes et les importations 3DS et SAT n'ont pas été essayées dans QEMU.

<img width="640" height="480" alt="L'objet AutraCAD dans le dossier Productivité" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/AUTRACAD_DOSSIER.png" />
<img width="640" height="480" alt="AutraCAD : le plan de site TERRAIN1.DWG" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/AUTRACAD.png" />
<img width="640" height="480" alt="AutraCAD : menu Dessin de PM" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/AUTRACAD_MENU.png" />

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/AUTRACAD_OUVRIR.png" width="400" alt="Ouvrir un fichier : boîte de fichiers de PM"><br><i>Ouvrir un fichier : boîte de fichiers de PM</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/AUTRACAD_LIGNE.png" width="400" alt="Boîte de saisie de la ligne (aperçu)"><br><i>Boîte de saisie de la ligne (aperçu)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/AUTRACAD_LISP.png" width="400" alt="CIRCLE et (command &quot;LINE&quot; ...) tapés dans la ligne de commande"><br><i>CIRCLE et <code>(command "LINE" ...)</code> tapés dans la ligne de commande</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/AUTRACAD_CONTEXTE.png" width="400" alt="Menu surgissant de PM (clic droit dans le dessin)"><br><i>Menu surgissant de PM (clic droit dans le dessin)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/AUTRACAD_COMMANDE.png" width="400" alt="Clic droit sur la ligne de commande : commandes par catégorie"><br><i>Clic droit sur la ligne de commande : commandes par catégorie</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/AUTRACAD_UNITES.png" width="400" alt="Format → Unités"><br><i>Format → Unités</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/AUTRACAD_TYPELIGNE.png" width="400" alt="Format → Type de ligne (Tirets)"><br><i>Format → Type de ligne (Tirets)</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/AUTRACAD_APROPOS.png" width="400" alt="À propos d'AutraCAD"><br><i>À propos d'AutraCAD</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/AUTRACAD_QUITTER.png" width="400" alt="Alt+F4 sur un dessin modifié"><br><i>Alt+F4 sur un dessin modifié</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/AUTRACAD_DEFUN.png" width="400" alt="defun, appel et résultat affichés ; cercle créé par (command &quot;CIRCLE&quot; ...)"><br><i><code>defun</code>, appel et résultat affichés ; cercle de <code>(command "CIRCLE" ...)</code></i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/AUTRACAD_ENREG.png" width="400" alt="Ouvrir sur un dessin modifié : Oui / Non / Annuler"><br><i>Ouvrir sur un dessin modifié : Oui / Non / Annuler</i></td>
	</tr>
</table>

<b>Vérifié (demande 150)</b> : l'objet AutraCAD est toujours dans le dossier Productivité après les fusions de Zero 1-2-3 et de l'émulateur C64 : PMSHELL le montre, entre Accès et Edit, dès que <code>C:\AUTRACAD.EXE</code> existe, et la construction (BUILD.sh et BUILD.BAT) compile AUTRACAD.EXE et l'installe (fonction <code>Wanted</code> d'INSTALL). Sur la capture ci-dessous, prise dans QEMU avec le PMSHELL fusionné, AutraCAD et Zero 1-2-3 sont côte à côte. Il manquait seulement sur le CD d'essai monté pour vérifier Zero 1-2-3, préparé avant AutraCAD, et non dans le système construit.

<img width="640" height="480" alt="Dossier Productivité agrandi : AutraCAD entre Accès et Edit (mode texte), puis Zero 1-2-3" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PRODUCTIVITE_AUTRACAD.png" />

<b>Corrigé (programmes PM de plus de 4 Mo)</b> : AutraCAD regardait si sa procédure de fenêtre était dans la fenêtre 00400000h-007FFFFFh pour savoir dans quel ordre PMWIN lui passait les paramètres (Pascal dans la fenêtre, convention des DLL au-delà). PMWIN appelle maintenant les procédures d'un programme d'OS2PC avec la convention Pascal où qu'il soit chargé (<code>KrnTaskCtl</code> 134, voir [Amorce et noyau](Amorce-et-noyau#programmes-pm-de-plus-de-4-mo--krntaskctl-134-corrigé)) : l'ordre Pascal est toujours le bon. Essai dans QEMU : la zone de dessin, la barre d'outils, la ligne de commande et le menu Fichier.

<img width="640" height="480" alt="OS2-Zero : AutraCAD, menu Fichier ouvert" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/AUTRACAD_4MO.png" />

## Edit (EDIT.PAS) : éditeur en mode texte de Pasdows95

Le dossier <b>Productivité</b> contient, après Accès, l'objet <b>Edit (mode texte)</b> (<code>EDIT.EXE</code>, source [EDIT.PAS](https://github.com/gladir/OS2-0/blob/main/EDIT.PAS), un seul fichier ; icône d'un petit écran noir en mode texte, avec barre de menus et ligne d'état grises). C'est la commande <b>EDIT</b>, portage d'<code>EDIT.PAS</code> du dépôt [Pasdows95](https://github.com/gladir/Pasdows95), un clone de l'éditeur de texte de MS-DOS : il est rangé à côté du Bloc-notes, autre éditeur de texte venu de Pasdows95, mais il reste en mode texte. L'objet l'ouvre dans une <b>fenêtre OS/2</b> ; la même commande tapée dans l'« Invite de commandes OS/2 » l'ouvre en <b>plein écran</b>. La souris marche dans les deux cas (dans la fenêtre depuis la demande 207). Menus Fichier, Edition, Recherche, Vue, Options et Aide, sélection, presse-papiers du système (celui de Presentation Manager), recherche et remplacement, fenêtre fragmentée : tout est décrit dans <a href="Commandes#commande-edit--éditeur-de-texte-plein-écran-editpas">Commande EDIT</a>.

<img width="640" height="480" alt="L'objet Edit (mode texte) dans le dossier Productivité" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EDIT_PRODUCTIVITE.png" />

<img width="640" height="480" alt="Edit lancé par son objet : fenêtre OS/2, HELLO.PAS dans une fenêtre fragmentée" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EDIT_FENETRE.png" />

Essai dans QEMU : l'objet apparaît à la fin du dossier Productivité quand <code>C:\EDIT.EXE</code> existe ; Entrée sur l'objet ouvre EDIT dans une fenêtre OS/2 (titre « Edit (mode texte) ») ; Fichier → Ouvrir, <code>C:\HELLO.PAS</code>, Vue → Fragmente une fenêtre, F6, Ctrl+Fin ; Échap ferme la fenêtre.

<b>Nouveau (demande 207) : la souris dans la fenêtre.</b> L'objet ouvre EDIT dans une fenêtre OS/2, où la souris ne faisait rien : elle sert maintenant comme en plein écran (menus au clic ou en glissant, curseur, sélection en glissant avec défilement automatique, double clic sur un mot, molette, barres de défilement verticale et horizontale, séparation des vues, <code>F1=Aide</code>, boutons, cases et listes des boîtes, double clic dans la liste de la boîte Ouvrir). Détails et captures : <a href="Commandes#commande-edit--éditeur-de-texte-plein-écran-editpas">Commande EDIT</a>.

<img width="640" height="480" alt="Edit (mode texte) dans une fenêtre OS/2 : sélection faite en glissant la souris" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EDIT_SOURIS_FENETRE.png" />

<b>Nouveau (demandes 280 à 293).</b> Dans la fenêtre de l'objet Edit comme en plein écran : sélection en <b>bloc</b> rectangulaire par Alt+Maj+flèches ou Alt+glisser, avec frappe sur toutes les lignes du bloc et collage en colonne (demande 280) ; menus conduits à la <b>souris</b> (survol, sous-menus en cascade, clic ailleurs pour fermer ; demande 290) ; le menu <b>Edition</b> reçoit tous les articles de celui du Bloc-notes : Annuler (Ctrl+Z), Sélectionner tout, Heure/Date, Indentation, MAJUSCULE/minuscule, Ligne (dupliquer, déplacer, doubles, trier...), Commentaire, Traitement des espacements (demande 291) ; EDIT est plus rapide (optimisations d'OS2PC, demande 292) ; <code>HISTORY | EDIT</code> ouvre le texte reçu dans un document sans nom (demande 293). Détails et captures : <a href="Commandes#nouveau-demande-280--sélection-en-bloc-altmajflèches">Commande EDIT</a>.

<img width="640" height="480" alt="Edit (mode texte) dans une fenêtre OS/2 : menu Edition ouvert à la souris, sous-menu Commentaire" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EDIT_MENUWIN.png" />

## Zero 1-2-3 (123.PAS) : tableur en mode texte façon Lotus 1-2-3

Le dossier <b>Productivité</b> contient, après Edit, l'objet <b>Zero 1-2-3</b> (<code>123.EXE</code>, source [123.PAS](https://github.com/gladir/OS2-0/blob/main/123.PAS), un seul fichier ; icône d'un écran noir en mode texte avec le panneau de commande, la bordure cyan des colonnes et des lignes, des nombres verts, le pointeur de cellule gris et un petit histogramme). C'est la commande <b>123</b> : un tableur <b>en mode texte</b> à la manière de Lotus 1-2-3 version 2 pour MS-DOS, achèvement du prototype <code>123.PAS</code> du dépôt [Corail](https://github.com/gladir/corail) (ses menus français et leurs légendes sont gardés tels quels ; tout ce qui n'y était qu'esquissé est écrit). Le nom visible est « Zero 1-2-3 » ; « Lotus 1-2-3 » ne désigne que le format des fichiers lus et écrits. L'objet l'ouvre dans une <b>fenêtre OS/2</b> ; la commande <code>123</code> tapée dans l'« Invite de commandes OS/2 » l'ouvre en <b>plein écran</b> (souris par MOUCALLS). Lancé sans fichier, il se place dans <code>C:\123</code>, où sont les feuilles d'exemple ; un nom sans répertoire absent du répertoire courant y est aussi cherché (<code>123 BUDGET</code>).

<img width="640" height="480" alt="L'objet Zero 1-2-3 à la fin du dossier Productivité" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/123_PRODUCTIVITE.png" />

<img width="640" height="480" alt="Zero 1-2-3 dans une fenêtre OS/2 : BUDGET.WK1 et le menu principal, Champ choisi" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/123_FENETRE.png" />

<img width="720" height="400" alt="Zero 1-2-3 en plein écran : PRET.WK1, titres figés, formule @ROUND($MENSUALITE,2) dans le panneau" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/123_PRET.png" />

<b>Écran</b> (80 colonnes ; 25 lignes, ou davantage si la session est dans un autre mode) : lignes 1 à 3, le panneau de commande — adresse de la cellule, format entre parenthèses (<code>(F2)</code>, <code>(C0)</code>, <code>(,2)</code>, <code>(P1)</code>, <code>(D1)</code>...), <code>U</code> pour une cellule déprotégée, largeur <code>[W12]</code> et contenu ; ligne 2 la saisie ou les articles du menu, ligne 3 la légende de l'article ou le sous-menu ; en haut à droite l'indicateur de mode (PRET, VALEUR, LIBELLE, EDIT, POINT, MENU, AIDE, ERREUR, ATTENTE, NOMS, FICHIERS, CHERCHE, STAT). Puis la bordure des colonnes (A à IV, 256 colonnes) et des lignes (1 à 8192), la feuille, et la ligne d'état : date et heure (ou le nom du fichier), CALC (recalcul manuel en retard), CIRC (référence circulaire), FIN (touche Fin), RFP (refrappe), PAS (pas à pas), CMD (macro), MAJ, NUM et DEF (verrouillages du clavier).

<b>Saisie, comme 1-2-3</b> : un chiffre ou <code>+ - . ( @ # $</code> commence une VALEUR, tout autre caractère un LIBELLE (préfixes <code>'</code> gauche, <code>"</code> droite, <code>^</code> centré, <code>\</code> répété, <code>|</code> non imprimé). Les flèches terminent la saisie et déplacent le pointeur. Dans une formule, une flèche passe en mode <b>POINT</b> (le point <code>.</code> ancre une plage, F4 rend une référence absolue <code>$A$1</code>, <code>A$1</code>, <code>$A1</code>). F2 édite la cellule, F5 Aller à, F6 change de fenêtre, F7 refait la dernière requête, F8 la dernière table d'hypothèses, F9 recalcule, F10 montre le graphique, Alt+F2 le pas à pas des macros, Alt+F3 lance une macro par son nom, Alt+lettre la macro <code>\lettre</code>, Suppr efface la cellule. Formules : opérateurs <code>^</code>, <code>-</code> et <code>+</code> unaires, <code>* /</code>, <code>+ -</code>, <code>&amp;</code> (chaînes), <code>= &lt;&gt; &lt; &gt; &lt;= &gt;=</code>, <code>#NOT#</code>, <code>#AND#</code>, <code>#OR#</code>, avec les priorités de 1-2-3 (<code>-2^2</code> vaut -4) ; noms de champs (relatifs, <code>$NOM</code> absolu) ; recalcul naturel (ordre des dépendances), par colonne ou par ligne, automatique ou manuel, itérations ; division par zéro, débordement et opérations impossibles donnent ERR (l'unité de calcul ne s'arrête jamais).

<b>Fonctions @</b> (celles de 1-2-3 version 2.x) : @ABS @ACOS @ASIN @ATAN @ATAN2 @COS @EXP @INT @LN @LOG @MOD @PI @RAND @ROUND @SIN @SQRT @TAN ; @AVG @COUNT @MAX @MIN @STD @SUM @VAR ; @CTERM @DDB @FV @IRR @NPV @PMT @PV @RATE @SLN @SYD @TERM ; @DATE @DATEVALUE @DAY @HOUR @MINUTE @MONTH @NOW @SECOND @TIME @TIMEVALUE @YEAR (et @TODAY) ; @CHOOSE @FALSE @IF @ISERR @ISNA @ISNUMBER @ISSTRING @NA @ERR @TRUE ; @CELL @CELLPOINTER @CHOOSE @COLS @HLOOKUP @INDEX @ROWS @VLOOKUP @@ ; @DAVG @DCOUNT @DMAX @DMIN @DSTD @DSUM @DVAR ; @CHAR @CLEAN @CODE @EXACT @FIND @LEFT @LENGTH @LOWER @MID @N @PROPER @REPEAT @REPLACE @RIGHT @S @STRING @TRIM @UPPER @VALUE. Le séparateur des arguments est la virgule ou le point-virgule.

<b>Menus</b> (barre oblique <code>/</code> ou <code>&lt;</code> ; première lettre, ou flèches et Entrée ; Échap remonte d'un niveau, Ctrl+Pause (ou Ctrl+C) revient au mode PRET ; la souris choisit un article des lignes 2 et 3) :

<ul>
	<li><b>Feuille</b> : Global (Format, Aligne, Largeur, Recalcul Naturel/Colonne/Ligne/Automatique/Manuel/Itération, Protection, Zéro, Défaut Imprimante/Répertoire/Statut/Màj/Autres International-Horloge, réglages enregistrés dans <code>123.CNF</code>), Insère et Détruit (colonnes, lignes ; les formules, les noms et les champs des commandes suivent), Colonne (Largeur, Standard, Masque, Affiche, Plage), RAZ, Titres (Les deux, Horizontaux, Verticaux, Aucun), Fenêtre (Horizontale, Verticale, Synchro, Désynchro, Unique), Statut, Page.</li>
	<li><b>Champ</b> : Format (Fixe, Scientifique, Monétaire, <code>,</code>, Général, <code>+/-</code>, Pourcent, Date D1 à D9 et heures, Texte, Caché, RAZ), Aligne, Efface, Noms (Crée, Détruit, Etiquettes, RAZ, Table), Justifie, Protège, Déprotège, Saisie, Valeurs, Transpose, Cherche (et remplace) ; <b>Recopie</b> et <b>Déplace</b> (références relatives et absolues comme 1-2-3).</li>
	<li><b>Transfert</b> : Charge, Sauve (Annule, Remplace, Sauvegarde en .BAK), Associe (Copie, Ajoute, Soustrait ; tout ou un champ), Extrait (Formules, Valeurs), Détruit, Liste, Importe (Texte, Nombres d'un .PRN), Répertoire.</li>
	<li><b>Impression</b> : Imprimante (le spouleur, <code>PRN</code> par défaut) ou Fichier (<code>.PRN</code>), puis Champ, Ligne, Page, Options (En-tête et Pied avec <code>|</code>, <code>#</code> page et <code>@</code> date, Marges, Bordures, Setup, Longueur, Autres Tel-quel/Contenus/Formaté/Brut), RAZ, Aligne, Go, Quitte.</li>
	<li><b>Graphe</b> : Type (Ligne, Barres, XY, Empilé, Secteur), X et A à F, RAZ, Visualisation, Sauve (image texte <code>.TXT</code>), Option (Légende, Format, Titres, Grille, Echelle Y/X/Saut, Couleur, N&amp;B, Intitulés), Nom (Utilise, Crée, Efface, RAZ, Table), Quitte. Les graphiques sont dessinés en mode texte (blocs et trames de couleur).</li>
	<li><b>Outils</b> : Ecrit-série, Hypothèses (tables à 1 et 2 entrées), Trie (clés primaire et secondaire, croissant ou décroissant), Base (Entrée, Critère, Sortie, Trouve, Recopie, Unique, Détruit), Fréquence, Matrice (Inverse, Multiplie), Régression (16 variables au plus, constante calculée ou nulle), Analyse (lignes de format <code>|</code> et découpage des libellés).</li>
	<li><b>Système</b> (CMD.EXE, EXIT revient au tableur) et <b>Quitte</b> (Non, Oui ; question si la feuille n'est pas sauvée).</li>
</ul>

<img width="720" height="400" alt="Le menu principal de Zero 1-2-3, Transfert choisi : son sous-menu en ligne 3" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/123_MENU.png" />

<img width="720" height="400" alt="CLIENTS.WK1 triée par /Outils Trie Go (ventes décroissantes)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/123_TRI.png" />

<img width="640" height="480" alt="Le graphique en barres de VENTES.WK1 (/Graphe Visualisation) dans une fenêtre OS/2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/123_GRAPHE.png" />

<b>Macros</b> : libellés d'une colonne nommés <code>\A</code> à <code>\Z</code> (Alt+lettre), <code>\0</code> (lancée à l'ouverture du fichier) ou n'importe quel nom (Alt+F3) ; touches <code>~</code> {UP} {DOWN} {LEFT} {RIGHT} {PGUP} {PGDN} {HOME} {END} {ESC} {BS} {DEL} {EDIT} {NAME} {ABS} {GOTO} {WINDOW} {QUERY} {TABLE} {CALC} {GRAPH} {BIGLEFT} {BIGRIGHT} (avec un nombre de répétitions), {?} ; commandes {BRANCH} {QUIT} {RETURN} {IF} {LET} {PUT} {FOR} {GETNUMBER} {GETLABEL} {BLANK} {BEEP} {MENUBRANCH} {MENUCALL} {INDICATE} {WAIT} {RECALC} {BREAKON}/{BREAKOFF} {PANELON}/{PANELOFF} {WINDOWSON}/{WINDOWSOFF} et {sous-programme} ; anciennes commandes /XI /XG /XC /XR /XQ /XM /XN /XL.

<b>Aide</b> : F1 ouvre l'aide en français du mode en cours (21 sujets : modes, touches, formules, fonctions, fichiers, impression, graphiques, outils, macros, système, erreurs, noms) ; F1 dans l'aide montre le sommaire.

<img width="720" height="400" alt="Le sommaire de l'aide de Zero 1-2-3 (F1)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/123_AIDE.png" />

<b>Fichiers</b> : extension par défaut <code>.WK1</code>.
<ul>
	<li><b>.WK1</b> (1-2-3 version 2) et <b>.WKS</b> (version 1A) : lus et écrits — cellules (libellés, entiers, nombres, formules et leur valeur, chaînes des formules), formats et protection, largeurs et colonnes masquées, noms de champs, réglages globaux, titres et fenêtres, champs des commandes (impression, tri et ses clés, requête, table d'hypothèses, fréquence, Ecrit-série), en-tête et pied, marges, graphique actuel et graphiques nommés. Les accents sont convertis entre la page de code 850 et le jeu LICS de Lotus. Un .WKS n'a pas de chaînes dans les formules (1-2-3 1A) : une formule de chaîne y est écrite comme son résultat (libellé).</li>
	<li><b>.WK3</b> et <b>.WK4</b> (versions 3 et 4) : lus <b>et écrits</b> (voir « Nouveau (demande 149) » ci-dessous), première feuille (libellés, nombres en virgule flottante étendue sur 10 octets, petits nombres codés sur 16 bits, formules en code 3.x, noms, largeurs, formats ; une formule sans équivalent — autre feuille, fonction de la version 3 — est remplacée par sa valeur, avec un avertissement).</li>
	<li><b>.CSV</b> en lecture et en écriture, importation d'un <b>.PRN</b> (texte ou nombres).</li>
	<li><b>Lecture robuste</b> : le fichier est lu en entier en mémoire puis parcouru ; un enregistrement inconnu est sauté, une longueur fausse ou un fichier tronqué arrête la lecture proprement, une formule illisible devient sa valeur ; un message dit ce qui a été ignoré. Un fichier protégé par mot de passe est refusé, un fichier qui n'est pas de Lotus aussi. Rien de tout cela ne fait planter le programme.</li>
</ul>

<b>Options de la commande</b> : <code>123 [fichier[.WK1]]</code> ; <code>123 /?</code> l'aide ; <code>123 /TEST [répertoire]</code> les essais (résultats sur COM1) ; <code>123 /DUMP fichier</code> la liste des cellules et l'image de l'écran ; <code>123 /CONV source cible</code> la conversion (.WK1, .WKS, .WK3, .WK4, .CSV d'après les extensions) ; <code>123 /EXEMPLES [répertoire]</code> écrit les feuilles d'exemple ; <code>123 /BENCH [répertoire [exemples]]</code> les mesures (demande 335, voir plus bas). Les exemples de <code>C:\123</code> (dans <code>IMAGE/123</code>, écrits par <code>123 /EXEMPLES</code>) : <b>BUDGET.WK1</b> (budget familial d'un trimestre, formats <code>,2</code> et pourcent), <b>PRET.WK1</b> (tableau d'amortissement de 240 mois avec @PMT et des noms de champs, titres figés), <b>CLIENTS.WK1</b> (base de 12 clients, champs de tri et de requête prêts, @DSUM), <b>VENTES.WK1</b> (ventes par trimestre et quatre graphiques nommés ; la macro <code>\G</code>, Alt+G, les montre l'un après l'autre).

<b>Essais</b> :
<ul>
	<li><code>123 /TEST D:\</code> (lancé par <code>STARTUP.CMD</code> dans QEMU, résultats sur COM1) : <b>166 essais sur 166 réussis</b> — formules et fonctions (valeurs attendues, ERR et NA), rédaction des formules (priorités, parenthèses, noms, <code>$NOM</code>), recalcul naturel et CIRC, recopie relative et absolue, insertion et suppression de lignes et de colonnes, déplacement, tri, requête, Ecrit-série, régression, matrice inverse, saisie et menus au clavier (<code>/CFF2</code>, <code>/R</code>, mode POINT, <code>/FIL</code>, <code>/FCL</code>, recalcul manuel et {CALC}), macro (Alt+M, {LET}, {IF}, {BRANCH}), sauvegarde .WK1 puis relecture cellule par cellule, .WKS et .CSV, lecture d'un .WK1 et d'un .WK3 construits octet par octet, 40 fichiers tronqués et 40 fichiers altérés au hasard lus sans planter, fichier qui n'est pas de Lotus refusé, impression dans un .PRN, graphique. Les mêmes essais, compilés par Free Pascal, réussissent sous Linux.</li>
	<li><b>Échange avec LibreOffice</b> (sous Linux, <code>soffice --headless --convert-to csv</code> et <code>fods</code>) : les .WK1 et .WKS écrits par Zero 1-2-3 (essais et exemples) et le .WK3 construit octet par octet s'ouvrent dans LibreOffice Calc avec les mêmes valeurs ; les formules y arrivent intactes (<code>@PMT(CAPITAL,TAUX/12,C5*12)</code> devient <code>PMT(C3;C4/12;C5*12)</code>, <code>@SUM</code>, <code>@IF</code>, <code>@ROUND</code>, références absolues). Différence constatée : LibreOffice lit les caractères accentués avec une page de code DOS et non le jeu LICS de 1-2-3, les accents y changent donc (le texte ASCII, les nombres et les formules sont exacts). LibreOffice n'écrit pas de .WK1 : le sens inverse est vérifié par les fichiers construits octet par octet des essais (aucun fichier de Lotus pris sur Internet n'est dans le dépôt).</li>
	<li>Dans QEMU, en plein écran (Invite de commandes OS/2) et dans une fenêtre OS/2 (objet du dossier Productivité) : Transfert Charge avec la liste des fichiers, Sauve sur <code>D:</code>, menus, mode POINT à la souris et au clavier, graphiques (et la macro <code>\G</code>), tri, aide, Système et EXIT, Quitte.</li>
	<li>Limites : dans une fenêtre OS/2, F10 est pris par Presentation Manager (il active le menu de la fenêtre) : y passer par <code>/Graphe Visualisation</code> ; les graphiques ne sont pas écrits en .PIC (Graphe Sauve donne une image texte) ; .WK3 et .WK4 sont écrits depuis la demande 149, mais une seule feuille (A) ; le mode 43 ou 50 lignes est pris en compte s'il est déjà celui de la session (non essayé : <code>MODE CO80,50</code> ne change pas le mode dans QEMU).</li>
</ul>

<b>Nouveau (demande 149) : écriture des .WK3 et .WK4</b>. Transfert Sauve (<code>/TS</code>) et Transfert Extrait écrivent un vrai fichier de 1-2-3 version 3 (<code>.WK3</code>) ou version 4 (<code>.WK4</code>) quand le nom a cette extension ; le nom du fichier garde alors son extension (auparavant un .WK3 chargé était renommé en .WK1). Le fichier a une feuille, la A :
<ul>
	<li><b>BOF</b> (0000h) de 26 octets : code <code>1000h</code> (.WK3) ou <code>1002h</code> (.WK4), <code>0004h</code>, étendue de la feuille (ligne, feuille, colonne), compteur, groupe LMBCS 1 ; puis position du pointeur (0005h), largeur par défaut (0006h), largeurs des colonnes (0007h), format global et formats des cellules ligne par ligne avec répétitions groupées (0013h), noms de plages (0009h), les cellules ligne par ligne et <b>EOF</b> (0001h).</li>
	<li>Cellules : <b>LABEL</b> 0016h (préfixe et texte), <b>NUMBER</b> 0017h (réel de 10 octets du x87, fabriqué octet par octet à partir du Double, sans instruction du x87), petit nombre 0018h (entiers de -16384 à 16383), <b>FORMULA</b> 0019h avec sa valeur et le <b>code des formules 3.x</b>, suivi de 001Ah pour un résultat texte, ERR 0014h et NA 0015h.</li>
	<li>Code 3.x : les formules ne sont pas écrites comme valeurs. Le code interne (celui des .WK1) est traduit : opérateurs renumérotés (<code>+</code> 0Fh, <code>*</code> 11h, <code>&amp;</code> 1Eh...), références écrites en adresses absolues (ligne, feuille, colonne) avec des bits de relativité (colonne, ligne, feuille ; trois de plus pour la fin d'une plage), constantes en réels de 10 octets ou en petits nombres, <code>@DSUM</code> à <code>@DSTD</code> et <code>@INDEX</code> avec leur nombre d'arguments. Une formule qu'on ne peut pas écrire (dans un Extrait, une adresse qui sortirait de la feuille) est écrite <b>par sa valeur</b>, et un message le dit.</li>
	<li>Texte en LMBCS groupe 1, c'est-à-dire la page de code 850 sans conversion : les accents passent tels quels.</li>
	<li><b>Relecture</b> : Transfert Charge lit maintenant les <b>formules</b> des .WK3 et .WK4 (et non plus leur seule valeur), avec les références relatives et absolues, les noms de plages (aussi ceux cités dans une formule, 07h et 08h), les largeurs, les formats et la position du pointeur ; un aller-retour .WK3 → Zero 1-2-3 → .WK3 garde les formules. Une formule qui vient d'une autre feuille ou qui utilise une fonction de la version 3 sans équivalent (<code>@SUMPRODUCT</code>...) garde sa valeur, avec un avertissement. <code>@TODAY</code> (83h) devient <code>@INT(@NOW)</code>.</li>
	<li><b>Corrigé</b> en passant : la conversion des réels de 10 octets ne pouvait pas lire un nombre proche de 1E+300 (garde de débordement trop stricte), et l'affichage de 1E-300 donnait 1E-297 (puissance de 10 qui dépassait la capacité d'un Double) ; le titre de l'exemple PRET.WK1 dit « prêt ».</li>
</ul>

<img width="720" height="400" alt="Zero 1-2-3 en plein écran : BUDGET.WK1 sauvé en D:\BUDGET.WK3, rechargé (formule @SUM(E5..E10), format ,2, largeur 11), puis Transfert Sauve propose D:\BUDGET.WK3" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/123_WK3.png" />

Essais de la demande 149 :
<ul>
	<li><code>123 /TEST D:\</code> dans QEMU (programme compressé par MKZEXE, comme sur le CD) : <b>195 essais sur 195 réussis</b>, dont les nouveaux : .WK3 construit octet par octet d'après la description du format (formule <code>+A2*2</code> en code 3.x, nom <code>DEUX</code> cité dans <code>@SUM(DEUX)</code>, formule texte et son 001Ah, format Pourcent 1, largeur, formule <code>@SUMPRODUCT</code> lue par sa valeur avec un avertissement, autre feuille ignorée) ; .WK3 et .WK4 écrits puis relus cellule par cellule (valeurs, libellés, formules, formats), largeurs, noms, extension gardée ; octets de l'en-tête (BOF de 26 octets, 1000h ou 1002h, 0004h) et de l'EOF ; aller-retour exact des réels de 10 octets (1/3, ±1E+300, 1E-300, 1.5E+308) et des petits nombres (16383, -16384) ; Extrait avec une formule écrite par sa valeur (avertissement) et une autre gardée (<code>@SUM(D2..D4)</code> devient <code>@SUM(A1..A3)</code>) ; 40 .WK3 tronqués et 100 .WK3 altérés au hasard lus sans planter. Les mêmes essais réussissent sous Linux (Free Pascal).</li>
	<li>À la main, en plein écran dans QEMU : <code>123 BUDGET</code>, <code>/TS</code> <code>D:\BUDGET.WK3</code>, <code>/TC</code> <code>D:\BUDGET.WK3</code> (formules, formats et largeurs relus), <code>/TS</code> <code>D:\BUDGET.WK4</code>, Quitte, <code>DIR D:\BUDGET.*</code> (deux fichiers de 1345 octets).</li>
	<li><b>Échange avec LibreOffice</b> 24.2 (<code>soffice --headless --convert-to csv</code> et <code>fods</code>) sur les .WK3 et .WK4 écrits par le même source compilé pour Linux (essais et les quatre exemples convertis par <code>123 /CONV</code>) : LibreOffice les ouvre avec les mêmes valeurs et <b>avec leurs formules</b> (<code>=[.B2]*[.C2]</code>, <code>SUM</code>, <code>AVERAGE</code>, <code>IF</code>, <code>PMT</code>, <code>ROUND</code>, <code>DATE</code>, <code>$B$9</code> absolu), les largeurs et les formats monétaire, pourcent et date ; les accents y sont justes (Février, Montréal), mieux qu'en .WK1. Ce qui ne passe pas : LibreOffice traduit <code>@STRING(D6;2)</code> d'un .WK3/.WK4 en <code>TEXT(D6;2)</code> et affiche « Total : 2 » au lieu de « Total : 38.48 » (le même fichier en .WK1 donne <code>FIXED</code> et le bon résultat) ; les noms de plages servent à LibreOffice pour lire les formules mais ne deviennent pas des noms de la feuille. Le fichier construit octet par octet s'ouvre aussi, la formule <code>@SUM(DEUX)</code> comprise (45.5). LibreOffice n'écrit pas de .WK3 : le sens inverse repose sur ce fichier construit octet par octet.</li>
	<li>Gnumeric 1.12.56 (<code>ssconvert</code>) : le .WK4 est lu avec les valeurs, les formules, les largeurs et les formats monétaire et date ; il ne connaît pas le sous-type « format global » de 0013h (simple avertissement) et montre les références relatives d'une fonction comme absolues. Il lit les cellules d'un .WK3 (1000h) mais en décode les formules comme celles d'un .WK1 (« crudely handled » dans son source) : seules les valeurs y sont justes.</li>
	<li>Non vérifié : aucun vrai Lotus 1-2-3 version 3 ou 4 n'a été essayé (aucun n'est disponible ici) ; la disposition des enregistrements 0005h, 0006h et 0013h suit les lecteurs de LibreOffice et de Gnumeric. Pour un fichier écrit dans QEMU, seule la relecture dans Zero 1-2-3 a été faite (le disque D: virtuel n'a pas pu être recopié vers Linux) ; LibreOffice a lu les fichiers écrits par la version Linux du même source.</li>
</ul>

<b>Optimisé (demande 335) : registres d'OS2PC.</b> La directive <code>{$OPTIMIZATION REGVAR,PEEPHOLE}</code> est active dans tout 123.PAS (dans <code>{$IFDEF OS2PC}</code> ; la version Free Pascal pour Linux ne change pas) et <code>Register</code> est posé sur 42 petites routines appelées sans cesse (<code>GetCell</code>, <code>PutCell</code>, <code>ColWidth</code>, <code>MinI</code>, <code>MaxI</code>, <code>UpCh</code>, <code>FnIndex</code>, <code>CEmit</code>, <code>EncodeCol</code>, <code>EnsureCalc</code>, <code>CellValue</code>, <code>ToNum</code>, <code>BinOp</code>, <code>DoFunc</code>, <code>StoreResult</code>, <code>RdB</code>, <code>WB</code>, <code>C3B</code>...), toutes vérifiées dans le listage <code>-asm</code> (entrée <code>NOM_R</code>). Le principal obstacle était ailleurs : les six tableaux dynamiques (<code>Array Of</code>) des commandes Données (tri, requêtes, fréquence, matrices, régression) faisaient effacer par OS2PC les variables locales de <b>toutes</b> les routines du programme, ce qui prend EDI partout ; ils sont devenus des tableaux pris dans le tas (<code>ZAlloc</code>, <code>ZFree</code>), et 50 routines gardent maintenant leurs variables dans les registres (5 avant). Autres changements, à résultat identique : <code>Stats</code> (fonctions @SUM, @AVG, @MIN, @MAX...) sans procédures imbriquées, constantes, plages et chaînes d'<code>EvalCode</code> dans des routines à part, <code>DigitsOf</code> sans concaténation par chiffre, <code>FnIndex</code> par une table des 256 codes. Nouveau mode <code>123 /BENCH [répertoire [exemples]]</code> (sans écran, temps et empreinte de chaque étape sur COM1 ; sous Linux, sur la sortie standard) : saisie d'une feuille de 1 000 lignes et 8 colonnes de formules (@SUM, @IF, @ROUND, @SQRT, @MOD, @STRING, @VLOOKUP, @AVG, @MAX, @MIN, @COUNT), recalculs en ordre naturel, par colonne et par ligne, rédaction des formules, 150 écrans, écriture et relecture .WK1, .WK3 et .WK4, puis lecture et 20 recalculs des quatre exemples de <code>C:\123</code> ; le code du banc est compilé sans l'optimiseur pour coûter le même temps avant et après. Mesures dans QEMU (<code>-icount shift=1</code>, temps de l'invité, <code>123 /BENCH D:\</code>), avant → après :

<table>
	<tr><th>Étape</th><th>Avant</th><th>Après</th></tr>
	<tr><td>saisie de 8 000 cellules</td><td>1 930 ms</td><td>1 220 ms</td></tr>
	<tr><td>recalcul naturel ×10</td><td>3 620 ms</td><td>1 520 ms</td></tr>
	<tr><td>recalcul par colonne et par ligne ×2</td><td>1 630 ms</td><td>750 ms</td></tr>
	<tr><td>rédaction des 7 000 formules</td><td>440 ms</td><td>230 ms</td></tr>
	<tr><td>affichage de 150 écrans</td><td>900 ms</td><td>460 ms</td></tr>
	<tr><td>écriture et lecture .WK1, .WK3, .WK4</td><td>4 660 ms</td><td>2 420 ms</td></tr>
	<tr><td>BUDGET, PRET, CLIENTS et VENTES (lecture, 20 recalculs)</td><td>390 ms</td><td>260 ms</td></tr>
	<tr><td>total</td><td>13 570 ms</td><td>6 860 ms (−49 %)</td></tr>
</table>

Essais de la demande 335 (dans QEMU, ancien et nouveau 123.EXE) : les 12 empreintes de <code>/BENCH</code> sont les mêmes, sur deux tours ; <code>123 /TEST D:\</code> réussit les 195 essais d'avant et 7 nouveaux (produit de matrices et fréquence) : <b>202 essais sur 202</b> ; les quatre exemples de <code>C:\123</code> et les feuilles écrites par <code>123 /EXEMPLES</code>, convertis par <code>123 /CONV</code> en .WK1, .WK3, .WK4, .WKS et .CSV, puis les .WK3 et .WK4 reconvertis en .WK1 et .CSV, donnent 58 fichiers identiques octet pour octet (MD5) ; les listes de <code>123 /DUMP</code> ne diffèrent que par l'heure de la ligne d'état. Les mêmes essais sur la version Linux (Free Pascal) donnent aussi les mêmes fichiers. 123.EXE passe de 708 608 à 628 736 octets, banc compris. Voir aussi <a href="Construction#os2pc--optimiseur-optimization-regvar-et-directive-register-nouveau">Construction</a>.

## Zero dBASE (DBASE.PAS) : bases de données en mode texte façon dBASE III Plus

Le dossier <b>Productivité</b> contient, après Zero 1-2-3, l'objet <b>Zero dBASE</b> (<code>DBASE.EXE</code>, source [DBASE.PAS](https://github.com/gladir/OS2-0/blob/main/DBASE.PAS), un seul fichier ; icône d'un cylindre de base de données cyan à bandes bleues, devant lequel est posée une petite grille d'enregistrements). C'est la commande <b>DBASE</b> : un gestionnaire de bases de données <b>en mode texte</b> à la manière de dBASE III Plus pour MS-DOS, achèvement du prototype <code>DBASE.PAS</code> du dépôt [Corail](https://github.com/gladir/corail). Les menus de l'Assistant du prototype et ses deux langues (français et anglais, selon <code>SET LANGUAGE</code>) sont gardés ; tout ce qui n'y était qu'esquissé (« Cette fonctionnalité n'est pas implémentée ») est écrit : fichiers, langage de commandes, programmes, écrans de saisie, rapports, étiquettes. Le nom visible est « Zero dBASE » ; « dBASE » ne désigne que le langage et le format des fichiers. L'objet l'ouvre dans une <b>fenêtre OS/2</b> ; la commande <code>DBASE</code> tapée dans l'« Invite de commandes OS/2 » l'ouvre en <b>plein écran</b> (souris par MOUCALLS). Lancé sans programme, il se place dans <code>C:\DBASE</code>, où sont les exemples.

<img width="640" height="480" alt="L'objet Zero dBASE à la fin du dossier Productivité" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DBASE_PRODUCTIVITE.png" />

<img width="720" height="400" alt="L'Assistant de Zero dBASE en plein écran : menu Demande ouvert, ligne d'action USE CLIENTS.DBF INDEX CLIVILLE.NDX" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DBASE_ASSISTANT.png" />

<b>Écran</b> (80 colonnes, 25 lignes) : dans l'<b>Assistant</b>, la barre des huit menus avec l'heure (Ajustement, Créer, Mise à jour, Position, Demande, Organise, Modifie, Outils), les menus déroulants, la <b>ligne d'action</b> « Commande : ... » qui montre la commande que les choix composent, la ligne d'état en vidéo inverse (ASSIST, unité, base en usage, <code>Enr : n/total</code>, Ins), la ligne de navigation et un message d'aide sur l'article choisi. Échap passe au <b>point d'invite</b> (.) ; <code>ASSIST</code> ou F2 y revient. Flèches, Entrée, première lettre ou souris dans les menus ; F1 donne l'aide.

<ul>
	<li><b>Ajustement</b> : Fichier de base de données (liste des .DBF, puis « Le fichier est-il indexé ? » et la liste des .NDX), Format de l'écran (.FMT), Requête (.QRY), Catalogue (.CAT), Vue (.VUE), Sortir de dBASE.</li>
	<li><b>Créer</b> : Fichier de base de données (écran de structure), Format (peintre d'écran), Vue, Requête, Rapport (peintre de rapport), Étiquette.</li>
	<li><b>Mise à jour</b> : Ajoute, Edite, Affiche, Navigue (BROWSE), Remplace, Efface, Rappel, Compacte (PACK).</li>
	<li><b>Position</b> : Positionne (SEEK dans l'index maître), Emplacement (LOCATE), Continue, Saut (SKIP), Aller à l'enregistrement.</li>
	<li><b>Demande</b> : Liste, Affiche, Rapport, Étiquette, Somme, Moyenne, Compte ; chacun propose « Exécuter la commande », « Préciser la portée » (ALL, NEXT, RECORD, REST), « Construire une liste de champs », « Construire une condition de recherche » (champ, opérateur, valeur, liaison .AND./.OR. : <code>FOR SOLDE &gt; 500</code>) et « Construire une condition de portée » (WHILE), puis « Diriger la sortie vers l'imprimante ? ».</li>
	<li><b>Organise</b> : Index (expression de la clé, nom du .NDX), Tri, Copie ; <b>Modifie</b> : Fichier de base de données (MODIFY STRUCTURE), Format, Vue, Requête, Rapport, Étiquette ; <b>Outils</b> : Unité de disque, Copie de fichier, Répertoire, Renomme, Efface, Liste la structure, Importe, Exporte.</li>
</ul>

<img width="720" height="400" alt="BROWSE sur CLIENTS.DBF : boîte d'aide des touches, tableau défilant, ligne d'état" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DBASE_BROWSE.png" />

<img width="720" height="400" alt="L'écran de structure (MODIFY STRUCTURE) de CLIENTS.DBF : nom, type, largeur, décimales, octets restants" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DBASE_STRUCTURE.png" />

<b>Écrans pleins</b> : APPEND, EDIT, CHANGE et INSERT (un champ par ligne, ou l'écran du fichier .FMT en usage), BROWSE (tableau défilant ; F10 : Bas, Haut, Verrouille, Enregistrement no, Fige ; Ctrl+U marque un enregistrement à effacer), <code>@ ... SAY ... GET</code> et READ avec les gabarits PICTURE (<code>9 # A N X L Y ! $ * , .</code> et fonctions <code>@! @B @C @X @( @Z @D @E @R</code>) et RANGE, écran de structure (CREATE, MODIFY STRUCTURE qui garde les données), peintre d'écran (CREATE SCREEN, écrit le .FMT), peintre de rapport (CREATE REPORT : Options, Groupes, Colonnes, Situe, Sortie), peintre d'étiquettes (CREATE LABEL : tailles prédéfinies, Options, Contenu), requête et vue, éditeur de texte (MODIFY COMMAND et mémos par Ctrl+Début : Ctrl+W ou Ctrl+Fin enregistre, Échap abandonne). En SET CONFIRM OFF (défaut), un champ rempli passe seul au suivant, comme dans dBASE.

<b>Le point d'invite</b> parle le langage de dBASE III Plus. Une erreur donne le message de dBASE (en français), la ligne fautive avec <code>?</code> et « Voulez-vous de l'aide ? (O/N) » ; dans un programme : « Annuler, Ignorer ou Suspendre ? ». Flèches haut et bas : historique (LIST HISTORY) ; F1 HELP, F2 ASSIST, F3 à F10 : LIST, DIR, DISPLAY STRUCTURE, DISPLAY STATUS, DISPLAY MEMORY, DISPLAY, APPEND, EDIT (SET FUNCTION les change).

<img width="720" height="400" alt="Le point d'invite : USE avec deux index, SEEK, ?, COUNT, LIST NEXT 6 dans l'ordre de l'index CLINOM" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DBASE_INVITE.png" />

<ul>
	<li><b>Bases et zones</b> : USE (INDEX, ALIAS, <code>?</code> pour choisir), SELECT (zones 1 à 10, A à J, alias), CLOSE (DATABASES, INDEX, FORMAT, PROCEDURE, ALTERNATE, ALL), CREATE (et CREATE ... FROM), MODIFY STRUCTURE, COPY TO (STRUCTURE, STRUCTURE EXTENDED, SDF, DELIMITED, FIELDS, FOR), APPEND FROM (DBF, SDF, DELIMITED), SORT (/A /D /C), TOTAL ON, JOIN, UPDATE, IMPORT/EXPORT, COPY FILE, ERASE, DELETE FILE, RENAME, DIR, TYPE.</li>
	<li><b>Enregistrements</b> : APPEND (BLANK), INSERT, EDIT, CHANGE, BROWSE (FIELDS, FREEZE, LOCK), REPLACE ... WITH, DELETE, RECALL, PACK, ZAP, GO/GOTO (TOP, BOTTOM, n), SKIP, LOCATE/CONTINUE, SEEK, FIND, INDEX ON ... TO (UNIQUE), SET INDEX TO, SET ORDER TO, REINDEX, SET RELATION TO ... INTO, SET FILTER TO (FILE), SET FIELDS, SET VIEW, SET CATALOG ; portées ALL, NEXT n, RECORD n, REST, et FOR, WHILE.</li>
	<li><b>Sorties</b> : LIST et DISPLAY (STRUCTURE, STATUS, MEMORY, HISTORY ; OFF ; TO PRINT), ?, ??, COUNT, SUM, AVERAGE (TO variables), REPORT FORM (groupes, sous-groupes, totaux, PLAIN, HEADING, NOEJECT, SUMMARY, TO PRINT, TO FILE), LABEL FORM (SAMPLE), EJECT, TEXT/ENDTEXT, SET PRINT ON, SET DEVICE TO PRINT, SET PRINTER TO (PRN, le spouleur d'OS2-Zero, ou un fichier), SET ALTERNATE TO/ON.</li>
	<li><b>Variables et programmes</b> : STORE, <code>=</code>, RELEASE (ALL LIKE/EXCEPT), SAVE TO, RESTORE FROM (ADDITIVE), PUBLIC, PRIVATE, PARAMETERS, DO prog WITH (passage par référence), RETURN (TO MASTER), IF/ELSE/ENDIF, DO WHILE/ENDDO, LOOP, EXIT, DO CASE/CASE/OTHERWISE/ENDCASE, PROCEDURE et SET PROCEDURE TO, ACCEPT, INPUT, WAIT, @ SAY/GET, READ, CLEAR (GETS, ALL, MEMORY), CANCEL, SUSPEND, RESUME, RETRY, ON ERROR/ESCAPE/KEY, RUN et <code>!</code> (CMD.EXE /C), MODIFY COMMAND, HELP, QUIT ; macros <code>&amp;nom</code> ; ligne continuée par <code>;</code> ; commentaires <code>*</code>, NOTE et <code>&amp;&amp;</code> ; SET TALK, ECHO, DELETED, EXACT, CONFIRM, BELL, CENTURY, DATE (AMERICAN, ANSI, BRITISH, FRENCH, GERMAN, ITALIAN), DECIMALS, DEFAULT, PATH, COLOR, CONSOLE, ESCAPE, HEADING, MENU, SAFETY, STATUS, UNIQUE, MARGIN, MEMOWIDTH, HISTORY, FUNCTION, DELIMITERS...</li>
	<li><b>Fonctions</b> (celles de dBASE III Plus, plus DTOS) : ABS ASC AT BOF CDOW CHR CMONTH COL CTOD DATE DAY DBF DELETED DISKSPACE DOW DTOC DTOS EOF ERROR EXP FIELD FILE FKLABEL FKMAX FOUND GETENV IIF INKEY INT ISALPHA ISCOLOR ISLOWER ISUPPER LEFT LEN LOG LOWER LTRIM LUPDATE MAX MESSAGE MIN MOD MONTH NDX OS PCOL PROW READKEY RECCOUNT RECNO RECSIZE REPLICATE RIGHT ROUND ROW RTRIM SPACE SQRT STR STUFF SUBSTR TIME TRANSFORM TRIM TYPE UPPER VAL VERSION YEAR ; opérateurs <code>+ - * / ** ^</code>, <code>$</code>, <code>= &lt;&gt; # &lt; &gt; &lt;= &gt;=</code>, <code>.NOT. .AND. .OR.</code>.</li>
</ul>

<img width="720" height="400" alt="REPORT FORM CLIENTS lancé de l'Assistant : titre sur deux lignes, groupes par ville et sous-totaux" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DBASE_RAPPORT.png" />

<img width="640" height="480" alt="Zero dBASE dans une fenêtre OS/2 : BROWSE de CLIENTS.DBF lancé par l'Assistant" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DBASE_FENETRE.png" />

<b>Fichiers</b> (ceux de dBASE III Plus) :
<ul>
	<li><b>.DBF</b> : en-tête 03h (83h avec des mémos), date de mise à jour, nombre d'enregistrements, descripteurs de 32 octets, 0Dh, enregistrements marqués « * » quand ils sont effacés, 1Ah final ; champs C (1 à 254), N (1 à 19, décimales), D (AAAAMMJJ), L et M. Le texte est en page de code 850.</li>
	<li><b>.DBT</b> : mémos en blocs de 512 octets, terminés par 1Ah 1Ah ; <b>.NDX</b> : index en B-arbre de dBASE III (pages de 512 octets ; clés caractère, ou numériques et dates en réels de 8 octets, la date en jour julien ; UNIQUE) ; <b>.FRM</b> : rapports (1990 octets) ; <b>.LBL</b> : étiquettes (1034 octets) ; <b>.MEM</b> : variables ; <b>.CAT</b> : catalogue (une .DBF) ; <b>.FMT</b> et <b>.PRG</b> : texte.</li>
	<li><b>.QRY</b> et <b>.VUE</b> : écrits ici comme de petits fichiers de commandes en texte (<code>SET FILTER TO ...</code> ; USE, SELECT, SET RELATION), car le format binaire de l'original n'est pas documenté : ils ne s'échangent donc pas avec un vrai dBASE.</li>
</ul>

<b>Options de la commande</b> : <code>DBASE</code> (l'Assistant) ; <code>DBASE prog[.PRG]</code> exécute le programme puis donne le point d'invite ; <code>DBASE base.DBF</code> ouvre la base puis l'Assistant (l'<b>Explorateur OS2-Zero</b> ouvre ainsi un fichier .DBF) ; <code>/FR</code> et <code>/EN</code> la langue ; <code>/INVITE</code> commence au point d'invite ; <code>DBASE /TEST [répertoire]</code> les essais (résultats sur COM1) ; <code>DBASE /EXEMPLES [répertoire]</code> écrit les exemples ; <code>DBASE /?</code> l'aide. Les exemples de <code>C:\DBASE</code> (dans <code>IMAGE/DBASE</code>, écrits par <code>DBASE /EXEMPLES</code>, données inventées) :
<ul>
	<li><b>CLIENTS.DBF</b> (12 clients, avec des mémos dans CLIENTS.DBT) et ses index <b>CLINOM.NDX</b> (<code>UPPER(NOM+PRENOM)</code>), <b>CLICODE.NDX</b>, <b>CLIVILLE.NDX</b> ; <b>PRODUITS.DBF</b> (index PRODCODE) ; <b>FACTURES.DBF</b> (lignes de factures, index FACCLI) ;</li>
	<li><b>CLIENTS.FRM</b> (soldes par ville, sous-totaux) et <b>FACTURES.FRM</b> (par client, total des montants), <b>CLIENTS.LBL</b> (étiquettes sur deux colonnes), <b>CLIENTS.FMT</b> (fiche du client), <b>GROSSOLD.QRY</b>, <b>VENTES.VUE</b> ;</li>
	<li><b>MENU.PRG</b> (menu de l'application : <code>DO MENU</code> ; liste, ajout avec l'écran CLIENTS.FMT, fiche, facture, rapport, étiquettes), <b>FACTURE.PRG</b> (facture d'un client : SEEK, SET RELATION vers PRODUITS, procédures <code>Taxes</code> et <code>Ligne</code> de <b>OUTILS.PRG</b> avec paramètres par référence, TPS et TVQ), <b>BONJOUR.PRG</b>.</li>
</ul>

<b>Essais</b> :
<ul>
	<li><code>DBASE /TEST D:\ESSDB</code> dans QEMU (commande envoyée à CMD.EXE par COM1 ; programme tel que compilé, puis compressé par MKZEXE comme sur le CD) : <b>101 essais sur 101 réussis</b> — création d'une base avec mémo, APPEND BLANK et REPLACE, index caractère et numérique, SEEK, GO TOP/BOTTOM, index relus du disque, clé modifiée suivie par l'index, COUNT/SUM/AVERAGE, LOCATE/CONTINUE, LIST ... FOR, DELETE/RECALL/PACK (mémos gardés), .FRM écrit puis relu et REPORT FORM avec sous-totaux, LABEL FORM, programme (PARAMETERS, PRIVATE, DO WHILE avec LOOP et EXIT, IF imbriqués, DO CASE, procédure avec paramètre par référence, PUBLIC), une trentaine d'expressions et de fonctions, macro <code>&amp;</code>, SAVE/RESTORE, SORT, COPY SDF et DELIMITED puis APPEND FROM, TOTAL, COPY STRUCTURE EXTENDED et CREATE FROM, index de 3000 clés sur plusieurs niveaux relu et parcouru dans l'ordre, puis les exemples et <code>DO FACTURE WITH "C00001"</code> (sous-total 174.85, total 201.03). Les sommes CRC32 des fichiers écrits sont les mêmes dans OS2-Zero et sous Linux (même source compilé par Free Pascal : mêmes 101 essais réussis).</li>
	<li>À la main dans QEMU, en plein écran (Invite de commandes OS/2) et dans une fenêtre OS/2 (objet du dossier Productivité) : par l'Assistant, création d'une base (écran de structure, puis saisie de trois enregistrements), Navigue (BROWSE), Index, Positionne (« Aucune correspondance » pour une clé absente ; SEEK qui trouve a été essayé au point d'invite), Liste avec une liste de champs et la condition <code>FOR SOLDE &gt; 500</code>, Rapport à l'écran, Efface <code>FOR ACTIF = .F.</code> puis Compacte (avec reconstruction de l'index ouvert), Modifie la structure (ouverte puis abandonnée), Sortir de dBASE ; au point d'invite : <code>DO MENU</code> (facture, étiquettes, fiche du client avec l'écran .FMT et le mémo édité par Ctrl+Début), LIST, SEEK, COUNT, SUM, DIR, DISPLAY STATUS, <code>DBASE /?</code>, <code>DO BONJOUR</code>, <code>SET DEFAULT TO C:</code> puis DIR ; depuis l'Explorateur OS2-Zero, Entrée sur <code>C:\DBASE\CLIENTS.DBF</code> ouvre Zero dBASE en plein écran, la base en usage (<code>Enr : 1/12</code>).</li>
	<li><b>Échange des fichiers</b>, sous Linux : les .DBF et .DBT écrits par Zero dBASE (exemples et essais) sont lus par les modules Python <code>dbfread</code> et <code>dbf</code> avec les mêmes valeurs (accents, dates, logiques, nombres, mémos, version 03h/83h) ; dans l'autre sens, une base avec mémos écrite par le module <code>dbf</code> (type db3, page 850, un mémo de 700 caractères) est lue par Zero dBASE (LIST, INDEX, SEEK), un enregistrement y est ajouté et le module la relit. Les .NDX de Zero dBASE (exemples, index de 3000 clés caractère et numériques) sont parcourus par un lecteur de B-arbre indépendant écrit pour l'essai (clés dans l'ordre, bons numéros d'enregistrement), et deux .NDX de 2500 clés (caractère et numérique) construits par ce programme indépendant sont relus par Zero dBASE (SEEK justes, GO TOP et GO BOTTOM). Les .FRM d'exemple sont relus par un lecteur indépendant qui suit la disposition de FRMBACK.PRG (titre, groupe, colonnes, totaux).</li>
	<li>Non vérifié : aucun vrai dBASE III Plus n'a été essayé ; LibreOffice, présent sur la machine d'essai, n'a pas pu ouvrir de .DBF (son pilote dBASE n'y est pas installé), d'où les modules Python. Les .QRY et .VUE ne sont pas au format de l'original (voir plus haut). Le menu F10 de BROWSE n'a été essayé qu'en plein écran (dans une fenêtre OS/2, Presentation Manager prend F10, comme pour Zero 1-2-3).</li>
</ul>
