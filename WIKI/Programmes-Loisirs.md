Le dossier **Loisirs** du bureau regroupe des applications de divertissement et de création : astromancie, rêves, générateurs de mots croisés, de Sodoku, de labyrinthes et de fractales, test de conduite, simulateur de vol, livre de recettes de cuisine (Cuisiner), planificateur de mariage (Mariage), modèles de briques en 3D (Cadre de Bloc) et suivi d'une piscine (Piscine).

**Sur cette page :**

- [Loisirs : Astromancie (APPS/ASTROMAN.PAS) et Onirologie (APPS/REVES.PAS)](#loisirs--astromancie-appsastromanpas-et-onirologie-appsrevespas)
- [Loisirs : Générateur de mots croisés (APPS/CROSSGEN.PAS)](#loisirs--générateur-de-mots-croisés-appscrossgenpas)
- [Loisirs : Générateur de Sodoku (APPS/GSODOKU.PAS)](#loisirs--générateur-de-sodoku-appsgsodokupas)
- [Loisirs : Générateur de labyrinthe (APPS/MAKEMAZE.PAS)](#loisirs--générateur-de-labyrinthe-appsmakemazepas)
- [Loisirs : Générateur de Fractal (APPS/FRACTAL.PAS)](#loisirs--générateur-de-fractal-appsfractalpas)
- [Loisirs : Test de conduite (VOITURE.PAS)](#loisirs--test-de-conduite-voiturepas)
- [Loisirs : Flight, simulateur de vol (APPS/FLIGHT.PAS)](#loisirs--flight-simulateur-de-vol-appsflightpas)
- [Loisirs : Cuisiner (APPS/CUISINE.PAS)](#loisirs--cuisiner-appscuisinepas)
  - [Nouveau : la recette « Pâté à la viande »](#nouveau--la-recette--pâté-à-la-viande-)
- [Loisirs : Mariage (APPS/MARIAGE.PAS)](#loisirs--mariage-appsmariagepas)
- [Loisirs : Cadre de Bloc (APPS/CADBLOC.PAS)](#loisirs--cadre-de-bloc-appscadblocpas)
- [Loisirs : Piscine (APPS/PISCINE.PAS)](#loisirs--piscine-appspiscinepas)

## Loisirs : Astromancie (APPS/ASTROMAN.PAS) et Onirologie (APPS/REVES.PAS)


Le dossier <b>Loisirs</b> du bureau contient deux applications portées du dépôt <b>Mystix</b> (Turbo Pascal 7 et Free Pascal, BGI en 640 x 480 x 16 couleurs) vers Presentation Manager : <b>Astromancie</b>, logiciel interactif d'interprétation de l'astrologie (clone graphique du logiciel URRIS de 1985), et <b>Onirologie</b>, interprète de rêves. Comme les autres applications, leurs sources sont dans le dossier <b>APPS</b> du dépôt, chacune en un seul fichier (moteur, textes d'interprétation, dictionnaire et interface). Le moteur d'origine est conservé tel quel ; ce qui change pour OS/2 :

<table>
	<tr><th>Élément</th><th>OS/2-0</th></tr>
	<tr><td>Fenêtre</td><td>Fenêtre de Presentation Manager : barre de titre (nom de la personne, titre du rêve), menu système, barre de menus d'OS/2 construite à partir des tables de menus d'origine dans la langue choisie (F10, Alt + lettre, souris ; raccourcis F1 à F9 et Alt+X affichés). La fenêtre tient dans un écran de 640 x 480 (32 lignes de texte par page au lieu de 34).</td></tr>
	<tr><td>Pages</td><td>Pages de texte, éditeur du récit et graphiques sur fond blanc, avec les couleurs d'origine assombries pour rester lisibles ; barre d'information et barre d'état grises ; barre de défilement d'OS/2 (flèches et pages à la souris). La carte du ciel et les pages d'accueil gardent leur ciel étoilé.</td></tr>
	<tr><td>Dialogues</td><td>Boîtes de dialogue, boutons, zones de saisie et listes dans le style d'OS/2 ; les messages et les questions (Oui/Non) passent par <code>WinMessageBox</code>.</td></tr>
	<tr><td>Menus</td><td>Astromancie : les choix qui demandent un thème sont grisés tant qu'aucun horoscope n'est ouvert. Onirologie : Surligner est un choix coché.</td></tr>
</table>

<img width="640" height="480" alt="Le dossier Loisirs du bureau : Astromancie et Onirologie" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/LOISIRS.png" />

<b>Astromancie</b> (ASTROMAN.EXE) : nouvel horoscope (nom, date et heure de naissance, pays, état, ville : les coordonnées et le décalage horaire sont retrouvés dans l'atlas intégré), calepin des personnes (ASTROMAN.CAL), thème natal (planètes, signes, maisons, mots-clés, planète dominante, ascendant), maisons, carte du ciel (roue du zodiaque, aspects, planètes du jour sur l'anneau extérieur), détail d'une planète ou d'une maison, thème du jour, prévisions, tarot astrologique, comparaison de deux thèmes, exportation de la page (ASTROMAN.TXT), guide ; cinq langues (variable <code>LANGUAGE</code> : FR, EN, DE, ES, IT).

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ASTROMANCIE.png" width="400" alt="Astromancie : thème natal"><br><i>Thème natal (15/03/1970, 14 h 30, Paris)</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ASTROMANCIE_CARTE.png" width="400" alt="Astromancie : carte du ciel"><br><i>Carte du ciel (F7)</i></td>
	</tr>
</table>

<b>Onirologie</b> (REVES.EXE) : éditeur du récit (accents par Tab, mots-clés surlignés : symboles, émotions positives et négatives), propriétés du rêve (titre, date, rêveur, humeur au réveil, langue du récit, rêve récurrent ou lucide), analyse par un dictionnaire intégré de 442 symboles et 17 831 mots-clés en cinq langues (détection de la langue), sens du rêve, rapport complet, symboles, tonalité et émotions (camembert, jauge, évolution au fil du récit), thèmes et domaines de vie, classification, archétypes, dictionnaire (parcourir, chercher, par catégorie), journal des rêves (REVES.JNL) et ses statistiques, importation et exportation de textes. <code>REVES récit.txt</code> ouvre un récit dans l'éditeur ; le CD-ROM contient l'exemple <b>REVE.TXT</b>.

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ONIROLOGIE.png" width="400" alt="Onirologie : éditeur du récit"><br><i>Le récit, mots-clés surlignés</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ONIROLOGIE_TONALITE.png" width="400" alt="Onirologie : tonalité et émotions"><br><i>Tonalité et émotions (F7)</i></td>
	</tr>
</table>

La couche d'OS/2 de chaque programme dessine dans une image en mémoire de 640 x 480 (les routines de l'unité Graph utilisées sont réécrites : traits, rectangles, cercles, arcs, secteurs, texte agrandi), montrée dans la fenêtre par <code>GpiDrawBits</code> ; la file de messages de PM alimente la boucle d'origine (touches, clics, choix des menus). Dans OS2PC, chaque élément d'un tableau de <code>String[n]</code> occupe 256 octets : les 17 831 mots-clés et les 3 872 lignes de texte d'Onirologie sont regroupés dans des chaînes de 200 caractères, indexées au démarrage (REVES.EXE passe de 6,7 Mo à 1,7 Mo, sous la limite de 4 Mo de l'image d'un programme). Le portage a été vérifié par les modes texte d'origine : <code>ASTROMAN /TEST</code> (deux thèmes : Paris 1970 et Montréal 1985) et <code>REVES /TEST</code> et <code>/RAPPORT</code> donnent exactement les mêmes lignes que les programmes d'origine compilés par Free Pascal sous Linux. Ce travail a corrigé trois défauts d'OS2PC, valables pour tous les programmes : une fonction qui rend un <code>Single</code> effaçait 8 octets au lieu de 4 en commençant (l'EBP sauvé de l'appelant était remis à zéro) ; un paramètre <code>Integer</code>, <code>Word</code> ou <code>Byte</code> passé par valeur et modifié dans la procédure (<code>A := A + 360</code>) n'était réécrit que sur 2 octets mais relu sur 4 ; <code>Read(F, S)</code> sur un fichier texte lisait toute la ligne au lieu de s'arrêter avant la fin de ligne, comme Turbo Pascal.

## Loisirs : Générateur de mots croisés (APPS/CROSSGEN.PAS)


Le dossier <b>Loisirs</b> contient aussi le <b>Générateur de mots croisés</b> (CROSSGEN.EXE, icône d'une petite grille), l'interface graphique de la commande <b>CROSSGEN.PAS</b> du dépôt <b>VIE</b> (<a href="https://github.com/gladir/vie">gladir/vie</a>), avec les menus et l'apparence d'OS/2 : fenêtre de Presentation Manager à bordure de taille, menus déroulants d'OS/2 (<b>Fichier</b>, <b>Mots</b>, <b>Grille</b>, <b>Affichage</b>, <b>Jeu</b>, <b>Options</b>, <b>?</b>), menus contextuels du bouton 2, boîtes de dialogue d'OS/2 (zones de saisie, cases à cocher, listes déroulantes), barre d'outils et barre d'état. Un seul fichier source, APPS/CROSSGEN.PAS, compilé par OS2PC, sans dépendance externe ; le moteur est celui de CROSSGEN (liste de mots, plusieurs essais aléatoires, la meilleure grille est gardée : le plus de mots placés, puis le plus de croisements, puis la plus petite surface).

<img width="1024" height="768" alt="OS/2-0 : Générateur de mots croisés, la grille de la liste intégrée en cours de remplissage, les définitions à droite" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CROSSGEN.png" />

<ul>
	<li><b>L'aperçu de la grille</b> est toujours affiché, sur une feuille blanche : cases noires, cases numérotées, grille à remplir ou <b>solution</b> (F9, bouton Solution). On peut la remplir : un clic sur une case (un second clic, ou Espace, change de sens), les lettres au clavier, Tab pour le mot suivant ; le mot et sa définition sont surlignés ; <b>Vérifier</b> (F8) marque les lettres fausses en rouge (« Bravo ! » quand tout est juste) ; Révéler la lettre, Révéler le mot, Effacer mes réponses.</li>
	<li><b>À droite</b>, l'onglet <b>Définitions</b> (Horizontalement, Verticalement ; un clic mène au mot) et l'onglet <b>Mots</b> : la liste, avec un crochet vert pour chaque mot placé, un X rouge pour ceux qui n'ont pas trouvé de place et un trait pour ceux que la longueur ou la taille de la grille écarte ; Ajouter, Modifier, Supprimer.</li>
	<li><b>La barre d'outils</b> : nouvelle liste (la liste intégrée), ouvrir une liste de mots, enregistrer la liste, exporter, <b>Générer</b> (F5, nouvelle graine), même graine (Maj+F5), <b>Solution</b>, vérifier, effacer les réponses, ajouter des mots, paramètres (F6), aide.</li>
	<li><b>Fichier de mots</b> : un mot par ligne, avec un indice facultatif (<code>MOT;indice</code> ou une tabulation ; les lignes qui commencent par ; ou # sont ignorées), en UTF-8, Latin-1, CP437 ou CP850 ; les mots sont mis en majuscules sans accents (ÉLÉPHANT devient ELEPHANT). La liste modifiée s'enregistre en CP850.</li>
</ul>

<img width="1024" height="768" alt="OS/2-0 : Générateur de mots croisés, la solution et l'onglet Mots (crochets verts et X rouges)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CROSSGEN_SOLUTION.png" />

Chaque option de la commande CROSSGEN a son menu ou sa boîte de dialogue :

<table>
	<tr><th>Option de CROSSGEN</th><th>Dans la fenêtre</th></tr>
	<tr><td><code>fichier</code>, <code>/F</code></td><td>Fichier → Ouvrir une liste de mots (Ctrl+O), avec la liste des fichiers .TXT et .LST</td></tr>
	<tr><td><code>/E:m1,m2=indice</code>, mots en paramètres</td><td>Mots → Ajouter des mots (Ins), Ajouter un mot et son indice</td></tr>
	<tr><td><code>/W</code>, <code>/HEIGHT</code>, <code>/SIZE</code></td><td>Grille → Taille (9 x 9 à 25 x 25, Personnalisée), Paramètres</td></tr>
	<tr><td><code>/N</code>, <code>/MIN</code>, <code>/MAX</code>, <code>/T</code>, <code>/S</code>, <code>/I</code></td><td>Grille → Paramètres de génération (F6), Grille → Graine</td></tr>
	<tr><td><code>/ORDER</code>, <code>/FULL</code></td><td>Grille → Ordre des mots (longs d'abord, courts d'abord, aléatoire, ordre de la liste), Garder toute la grille</td></tr>
	<tr><td><code>/A</code>, <code>/SOLONLY</code>, <code>/NOGRID</code>, <code>/NOCLUE</code>, <code>/FMT</code>, <code>/OUT</code>, <code>/G</code>, <code>/BLOCK</code>, <code>/EMPTY</code>, <code>/LC</code></td><td>Fichier → Exporter la grille (Ctrl+E) : texte, page Web (HTML en UTF-8) ou CSV ; Exporter rapidement ; Copier la grille (texte) dans le presse-papiers</td></tr>
	<tr><td><code>/CP437</code></td><td>Mots → Encodage des fichiers de mots (Automatique, CP437, CP850)</td></tr>
	<tr><td><code>/LANG</code></td><td>Options → Langue des grilles : français, anglais, allemand, espagnol, italien (titres, définitions par défaut et liste intégrée)</td></tr>
	<tr><td><code>/ALL</code>, <code>/Q</code>, <code>/V</code></td><td>Options → Avertir si des mots ne sont pas placés, Résumé après chaque génération ; Grille → Détail des essais, Statistiques</td></tr>
</table>

<img width="1024" height="768" alt="OS/2-0 : Générateur de mots croisés, les paramètres de génération" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CROSSGEN_PARAMS.png" />

Les mêmes options sont acceptées en paramètres ; avec <code>/OUT:fichier</code>, la grille est générée et écrite sans ouvrir de fenêtre, comme la commande d'origine (par exemple <code>CROSSGEN MOTS.TXT /S:42 /A /FMT:HTML /OUT:D:\GRILLE.HTM</code>). Le hasard est un générateur pseudo-aléatoire propre au programme : une même graine redonne exactement la même grille. La police de Presentation Manager n'ayant pas les lettres accentuées de CP850 au-delà du code 175 (È, Ê, Î...), la liste les montre à l'écran par leur lettre de base, sans changer le texte enregistré.

<img width="1024" height="768" alt="Le dossier Loisirs du bureau : Astromancie, Onirologie et le Générateur de mots croisés" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CROSSGEN_LOISIRS.png" />

## Loisirs : Générateur de Sodoku (APPS/GSODOKU.PAS)


Le dossier <b>Loisirs</b> contient aussi le <b>Générateur de Sodoku</b> (GSODOKU.EXE, icône d'une petite grille 9 x 9), l'interface graphique de la commande <b>GSODOKU.PAS</b> du dépôt <b>VIE</b> (<a href="https://github.com/gladir/vie">gladir/vie</a>) et de sa compagne <b>SSODOKU</b> (résolution d'un fichier .SDK), avec les menus et l'apparence d'OS/2 : fenêtre de Presentation Manager à bordure de taille, menus déroulants d'OS/2 (<b>Fichier</b>, <b>Grille</b>, <b>Jeu</b>, <b>Affichage</b>, <b>Options</b>, <b>?</b>), menu contextuel du bouton 2, boîtes de dialogue d'OS/2, barre d'outils avec bulles d'aide et barre d'état. Un seul fichier source, APPS/GSODOKU.PAS, compilé par OS2PC, sans dépendance externe.

<img width="1024" height="768" alt="OS/2-0 : Générateur de Sodoku, une partie en cours : chiffres donnés en noir, saisis en bleu, un chiffre faux en rouge après Vérifier, des notes au crayon" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GSODOKU.png" />

<ul>
	<li><b>L'aperçu de la grille</b> est toujours affiché, sur une feuille blanche, avec les traits épais des carrés 3 x 3 : chiffres donnés en noir, chiffres saisis en bleu, chiffres faux en rouge après <b>Vérifier</b> (F8), <b>solution</b> en vert (F9, bouton Solution). La ligne, la colonne et le carré de la case courante sont grisés, et les cases qui portent le même chiffre sont surlignées.</li>
	<li><b>Jouer</b> : un clic sur une case (ou les flèches), les chiffres au clavier ou sur le <b>pavé</b> à droite (chaque bouton indique combien il reste de ce chiffre), Effacer (Suppr, 0), <b>Notes</b> au crayon (N : jusqu'à neuf petits chiffres par case, Notes automatiques), Indice (H), Annuler (Ctrl+Z), Recommencer, Effacer mes réponses ; « Bravo ! » quand la grille est juste.</li>
	<li><b>À droite</b>, le panneau <b>Partie</b> : niveau, cases données, cases à remplir, erreurs vérifiées, indices, temps, graine (et nombre d'essais avec /SHOWTRY), barre de progression ; puis le pavé et les règles en vigueur.</li>
	<li><b>La barre d'outils</b> : nouvelle grille, ouvrir un fichier .SDK, enregistrer, exporter, <b>Générer</b> (F5, nouvelle graine ; Maj+F5 : même graine), <b>Résoudre</b> (F7), <b>Solution</b> (F9), vérifier, indice, notes, annuler, paramètres (F6), aide.</li>
	<li><b>Fichiers .SDK</b> : neuf lignes de neuf caractères, un chiffre de 1 à 9 ou un autre caractère (point, espace, 0) pour une case vide ; les lignes « 5 3 4 ... » de la sortie de GSODOKU sont aussi lues, celles qui commencent par ; ou # sont ignorées. <b>Grille → Saisir une grille</b> permet d'entrer une grille à la main (d'un journal, par exemple) puis de la résoudre ou de la jouer.</li>
</ul>

<img width="1024" height="768" alt="OS/2-0 : Générateur de Sodoku, la solution affichée en vert" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GSODOKU_SOLUTION.png" />

Chaque paramètre de GSODOKU (et de SSODOKU) a son menu ou sa boîte de dialogue :

<table>
	<tr><th>Paramètre</th><th>Dans la fenêtre</th></tr>
	<tr><td><code>GSODOKU</code> (grille 9 x 9 complète)</td><td>Grille → Régénérer (F5), bouton Générer ; Niveau (Facile 40, Moyen 32, Difficile 27, Expert 23 cases données, Personnalisé) pour la grille à jouer</td></tr>
	<tr><td>Méthode d'origine de GSODOKU (lignes et colonnes sans les carrés)</td><td>Options → Règle des carrés 3 x 3 : décochée, la grille est faite par l'algorithme d'origine, essai par essai (carré latin, comme GSODOKU) ; Paramètres → Essais de la méthode d'origine</td></tr>
	<tr><td><code>/SHOWTRY</code></td><td>Options → Afficher le nombre d'essais : le panneau et le Détail de la génération donnent le nombre d'essais (« Nombre d'essaie », comme l'original)</td></tr>
	<tr><td><code>SSODOKU fichier.SDK</code></td><td>Fichier → Ouvrir (Ctrl+O), puis Grille → Résoudre (F7) : exacte (retour arrière) ou par essais aléatoires comme SSODOKU (Paramètres → Résolution, nombre d'essais) ; le nombre de solutions est indiqué</td></tr>
	<tr><td>Sortie texte de GSODOKU</td><td>Fichier → Enregistrer (.SDK), Enregistrer la solution, Exporter (texte ou page Web, avec ou sans solution), Copier la grille dans le presse-papiers</td></tr>
	<tr><td>Hasard (<code>Randomize</code>)</td><td>Grille → Graine (graine fixe ou au hasard), Paramètres → Graine fixe ; Solution unique et Cases retirées en symétrie centrale (Options)</td></tr>
</table>

<img width="1024" height="768" alt="OS/2-0 : Générateur de Sodoku, la boîte Paramètres" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GSODOKU_PARAMS.png" />

Les mêmes options sont acceptées en paramètres : <code>GSODOKU [fichier.SDK] [/SHOWTRY] [/S:graine] [/LEVEL:F|M|D|E|n] [/CLASSIC] [/TRY:n] [/SOLVE] [/SSODOKU] [/PUZZLE] [/OUT:fichier]</code>. Avec <code>/OUT:fichier</code>, rien ne s'affiche : la grille complète est écrite comme par la commande d'origine (« 5 3 4 6 ... », précédée de « Nombre d'essaie : n » avec /SHOWTRY), la solution d'un fichier .SDK avec <code>/SOLVE</code> (comme SSODOKU), ou une grille à jouer en .SDK avec <code>/PUZZLE</code> (par exemple <code>GSODOKU /PUZZLE /LEVEL:D /S:42 /OUT:D:\GRILLE.SDK</code>). Le hasard est un générateur pseudo-aléatoire propre au programme : une même graine redonne exactement la même grille.

<img width="1024" height="768" alt="Le dossier Loisirs du bureau : Astromancie, Onirologie, le Générateur de mots croisés et le Générateur de Sodoku" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GSODOKU_LOISIRS.png" />

## Loisirs : Générateur de labyrinthe (APPS/MAKEMAZE.PAS)


Le dossier <b>Loisirs</b> contient aussi le <b>Générateur de labyrinthe</b> (MAKEMAZE.EXE, icône d'un petit labyrinthe traversé par son chemin), l'interface graphique de la commande <b>MAKEMAZE.PAS</b> du dépôt <b>VIE</b> (<a href="https://github.com/gladir/vie">gladir/vie</a>), avec les menus et l'apparence d'OS/2 : fenêtre de Presentation Manager à bordure de taille, menus déroulants d'OS/2 (<b>Fichier</b>, <b>Labyrinthe</b>, <b>Jeu</b>, <b>Affichage</b>, <b>Options</b>, <b>?</b>), menu contextuel du bouton 2, boîtes de dialogue d'OS/2, barre d'outils avec bulles d'aide et barre d'état. Un seul fichier source, APPS/MAKEMAZE.PAS, compilé par OS2PC, sans dépendance externe. Le moteur est celui de MAKEMAZE : les cellules frontières, les branches d'au plus <code>/MAXBRANCH</code> cases et la grille de 640 / n x 350 / n cases (l'écran graphique de l'original, au plus 200 x 109). La résolution est aussi celle de MAKEMAZE : on longe les murs, et le bit 7 de chaque case marque le chemin, ce qui efface les impasses.

<img width="1024" height="768" alt="OS/2-0 : Générateur de labyrinthe, une partie en cours : le chemin parcouru en bleu, les cases visitées en gris, un indice en rose" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MAKEMAZE.png" />

<ul>
	<li><b>L'aperçu du labyrinthe</b> est toujours affiché, sur une feuille blanche : entrée (flèche verte) à gauche, sortie (flèche rouge) à droite. On y voit le chemin parcouru, les cases visitées, l'indice et la <b>solution</b> (F9, bouton Solution). <b>Résoudre</b> (F7) anime la résolution de MAKEMAZE : le chemin avance le long des murs et les impasses s'effacent. Avec <b>Animer la construction</b>, on voit les murs tomber un à un comme avec <code>/SHOWGRAPH</code>.</li>
	<li><b>Jouer</b> se fait comme la résolution à la main de l'original :
		<ul>
			<li>les flèches, WASD, ZQSD ou IJKM, le pavé de direction à droite, ou un clic sur une case du même couloir ;</li>
			<li>Maj+flèche court jusqu'au prochain carrefour ;</li>
			<li>Retour arrière revient d'un pas, H donne un indice (les 8 prochaines cases), X abandonne (comme dans MAKEMAZE, la solution s'affiche) et Ctrl+R fait recommencer.</li>
		</ul>
	« Bravo » donne le nombre de déplacements, le chemin le plus court et l'efficacité.</li>
	<li><b>À droite</b>, deux panneaux :
		<ul>
			<li><b>Labyrinthe</b> : dimensions, taille des cases, branche maximale, graine, longueur de la solution, culs-de-sac ;</li>
			<li><b>Partie</b> : déplacements, temps, indices, distance à la sortie et barre de progression.</li>
		</ul>
	</li>
	<li><b>La barre d'outils</b> : nouveau, ouvrir, enregistrer, exporter, <b>Générer</b> (F5, nouvelle graine ; Maj+F5 : même graine), <b>Solution</b> (F9), résoudre (F7), indice, retour, recommencer, paramètres (F6), aide.</li>
	<li><b>Styles</b> : papier (noir sur blanc), d'origine (murs verts sur fond noir et chemin blanc, les couleurs de MAKEMAZE), plan d'architecte (blanc sur bleu).</li>
</ul>

<img width="1024" height="768" alt="OS/2-0 : Générateur de labyrinthe, la solution dans le style d'origine de MAKEMAZE (murs verts sur fond noir)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MAKEMAZE_SOLUTION.png" />

Chaque paramètre de MAKEMAZE a son menu ou sa boîte de dialogue :

<table>
	<tr><th>Paramètre de MAKEMAZE</th><th>Dans la fenêtre</th></tr>
	<tr><td><code>/WIDTH=largeur</code> (2 à 95)</td><td>Labyrinthe → Difficulté : très facile (13 x 7), facile (19 x 10), moyen (39 x 21), difficile (79 x 43), expert (159 x 87), extrême (200 x 109) ; Paramètres → Taille des cases ; Dimensions personnalisées (2 x 2 à 200 x 109)</td></tr>
	<tr><td><code>/MAXBRANCH=branche</code></td><td>Labyrinthe → Branche maximale : illimitée (défaut de MAKEMAZE), 1 (facile), 5, 10, 25, 50 (difficile), Autre</td></tr>
	<tr><td><code>/SOLVE</code></td><td>Options → Afficher immédiatement la solution ; Jeu → Résoudre (F7, animé) ; Affichage → Solution (F9)</td></tr>
	<tr><td><code>/SHOWGRAPH</code></td><td>Options → Animer la construction (la fenêtre est l'écran graphique)</td></tr>
	<tr><td><code>/FILE:fichier</code></td><td>Fichier → Enregistrer sous : le texte de MAKEMAZE (3 x 3 caractères par case, points du chemin avec la solution) ; Fichier → Ouvrir le relit</td></tr>
	<tr><td><code>/SAVECSV:fichier</code></td><td>Fichier → Enregistrer en CSV : les drapeaux de chaque case (murs, type de cellule, bit 7 du chemin) ; Fichier → Ouvrir le relit</td></tr>
	<tr><td>Résolution à la main (flèches, IJKM, WASD, X)</td><td>Le jeu : clavier, pavé de direction, souris</td></tr>
</table>

<img width="1024" height="768" alt="OS/2-0 : Générateur de labyrinthe, la boîte Paramètres" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MAKEMAZE_PARAMS.png" />

Fichier → Exporter écrit aussi un <b>texte compact</b> (un caractère par mur ou par case), une <b>page Web</b> ou une <b>image BMP</b>, avec ou sans la solution. Fichier → Copier met le texte compact dans le presse-papiers. Options → Ouvrir l'entrée et la sortie dans le fichier texte perce le bord du fichier à l'entrée et à la sortie, pour qu'on les retrouve en l'ouvrant. Décochée, le fichier est exactement celui de MAKEMAZE.

Les mêmes options sont acceptées en paramètres : <code>MAKEMAZE [fichier] [/SHOWGRAPH] [/WIDTH=largeur] [/MAXBRANCH=branche] [/SOLVE] [/FILE:fichier] [/SAVECSV:fichier] [/S:graine] [/SIZE:LxH] [/TEXT:fichier] [/HTML:fichier] [/BMP:fichier]</code>. Avec <code>/FILE</code> ou <code>/SAVECSV</code>, le labyrinthe est écrit sans fenêtre, comme la commande d'origine (par exemple <code>MAKEMAZE /WIDTH=16 /SOLVE /FILE:D:\LABY.TXT</code>). Avec <code>/SHOWGRAPH</code> en plus, la fenêtre s'ouvre ensuite et montre sa construction. Le hasard est un générateur pseudo-aléatoire propre au programme : une même graine redonne exactement le même labyrinthe. Sans <code>/WIDTH</code>, la taille des cases est 16 (MAKEMAZE la demandait au clavier).

<img width="1024" height="768" alt="Le dossier Loisirs du bureau : Astromancie, Onirologie, le Générateur de mots croisés, le Générateur de Sodoku et le Générateur de labyrinthe" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MAKEMAZE_LOISIRS.png" />

## Loisirs : Générateur de Fractal (APPS/FRACTAL.PAS)


Le dossier <b>Loisirs</b> contient aussi le <b>Générateur de Fractal</b> (FRACTAL.EXE, icône d'un petit ensemble de Mandelbrot). Il a les menus et l'apparence d'OS/2 : fenêtre de Presentation Manager à bordure de taille, menus déroulants d'OS/2 (<b>Fichier</b>, <b>Fractale</b>, <b>Affichage</b>, <b>Options</b>, <b>?</b>), menus contextuels du bouton 2, boîtes de dialogue d'OS/2, barre d'outils avec bulles d'aide et barre d'état. Un seul fichier source, APPS/FRACTAL.PAS, compilé par OS2PC, sans dépendance externe.

<img width="1024" height="768" alt="OS/2-0 : Générateur de Fractal, la vallée des hippocampes de l'ensemble de Mandelbrot, la liste des fractales à gauche et les propriétés à droite" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/FRACTAL.png" />

<ul>
	<li><b>À gauche, la liste des fractales prédéfinies</b>, chacune avec une miniature calculée au démarrage, en quatre familles :
		<ul>
			<li><b>Temps d'échappement</b> : Mandelbrot, Julia, Burning Ship, Tricorne, Multibrot, Newton (z<sup>n</sup> = 1, une couleur par racine), Phoenix ;</li>
			<li><b>Fonctions itérées (IFS)</b> : fougère de Barnsley, triangle et tapis de Sierpinski, courbe du dragon, courbe de Lévy ;</li>
			<li><b>Courbes et arbres</b> : flocon de Koch (angle réglable), courbe de Hilbert, arbre fractal, arbre de Pythagore ;</li>
			<li><b>Attracteurs étranges</b> : Lorenz, Clifford.</li>
		</ul>
	</li>
	<li><b>Au centre, l'aperçu</b>, toujours affiché et calculé par étapes (un aperçu grossier, puis l'image précise, avec une barre de progression ; Échap arrête le calcul). Un clic agrandit autour du point, Maj+clic éloigne, et un rectangle tracé à la souris devient la vue. Le bouton 2 ouvre un menu : centrer, vue initiale, <b>ensemble de Julia de ce point</b> (depuis Mandelbrot, Multibrot, Burning Ship ou Tricorne). Les flèches déplacent la vue, + et − font le zoom. Les coordonnées du pointeur s'affichent dans la barre d'état.</li>
	<li><b>À droite, les propriétés</b> de la fractale choisie, dans une grille. Un clic choisit une ligne, un double clic (ou Entrée) la modifie dans une boîte de dialogue. <b>Propriétés</b> (F6) les montre toutes dans une seule boîte, et <b>Par défaut</b> remet les valeurs initiales. Sous la grille, la formule et le détail du calcul (taille, temps, part de l'intérieur, itérations moyennes ou nombre de points).</li>
	<li><b>La barre d'outils</b> : nouveau (valeurs initiales), ouvrir et enregistrer les paramètres (.FRC), exporter l'image (BMP), <b>Générer</b> (F5), arrêter, zoom avant, zoom arrière, vue initiale, axes et coordonnées, <b>couleurs animées</b>, propriétés (F6), aide.</li>
</ul>

<img width="1392" height="885" alt="Les 18 fractales prédéfinies du Générateur de Fractal, dans l'ordre de la liste : Mandelbrot, Julia, Burning Ship, Tricorne, Multibrot, Newton, Phoenix, fougère de Barnsley, triangle et tapis de Sierpinski, courbe du dragon, courbe de Lévy, flocon de Koch, courbe de Hilbert, arbre fractal, arbre de Pythagore, attracteurs de Lorenz et de Clifford" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/FRACTAL_GALERIE.png" />

<img width="1024" height="768" alt="OS/2-0 : Générateur de Fractal, la fougère de Barnsley" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/FRACTAL_FOUGERE.png" />

Les propriétés dépendent de la fractale :

<table>
	<tr><th>Fractales</th><th>Propriétés</th></tr>
	<tr><td>Toutes</td><td>Centre X, centre Y, largeur visible ; palette (classique, feu, océan, arc-en-ciel, électrique, forêt, niveaux de gris, pastel), décalage de palette, palette inversée, fond ou intérieur (noir, blanc, bleu nuit)</td></tr>
	<tr><td>Temps d'échappement</td><td>Itérations maximales, rayon de fuite, coloration (lissée ou par bandes), densité des couleurs ; puissance (Multibrot) ; constante c (Julia, Phoenix) et p (Phoenix) ; degré n et relaxation (Newton)</td></tr>
	<tr><td>Fonctions itérées</td><td>Nombre de points, couleur des points (densité, par transformation, unie)</td></tr>
	<tr><td>Courbes et arbres</td><td>Profondeur, angle (Koch, arbres), rapport des branches, épaisseur des traits, couleur des traits (dégradé le long du tracé ou unie)</td></tr>
	<tr><td>Attracteurs</td><td>Paramètres a, b, c, d (Clifford) ou sigma, rho, bêta et rotation (Lorenz), nombre de points</td></tr>
</table>

<img width="1024" height="768" alt="OS/2-0 : Générateur de Fractal, la boîte Propriétés de l'ensemble de Julia" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/FRACTAL_PROPS.png" />

L'image est en 256 couleurs. Changer de palette, la décaler, l'inverser ou l'animer (<b>Couleurs animées</b>, C) ne refait donc pas le calcul. Fichier → Enregistrer écrit les paramètres de la fractale dans un fichier texte .FRC (<code>FRACTALE=MANDELBROT</code>, puis une ligne <code>CLE=valeur</code> par propriété), que Fichier → Ouvrir relit. Fichier → Exporter écrit l'image en BMP, à la taille de l'aperçu ou à une autre taille (jusqu'à 1280 x 1024, calculée à nouveau).

En paramètres : <code>FRACTAL [fichier.FRC] [/F:fractale] [/BMP:image] [/W:largeur] [/H:hauteur] [/ITER:n] [/PAL:n] [/SUM:fichier]</code>. Avec <code>/BMP</code>, l'image est calculée et écrite sans fenêtre (par exemple <code>FRACTAL /F:FOUGERE /W:800 /H:600 /BMP:D:\FOUGERE.BMP</code>). <code>/SUM</code> écrit une somme de contrôle de l'image. Le jeu du chaos des fonctions itérées utilise un générateur pseudo-aléatoire à graine fixe : une même fractale redonne exactement la même image.

<img width="1024" height="768" alt="Le dossier Loisirs du bureau avec le Générateur de Fractal" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/FRACTAL_LOISIRS.png" />

## Loisirs : Test de conduite (VOITURE.PAS)


Le dossier <b>Loisirs</b> contient aussi <b>Test de conduite</b> (VOITURE.EXE, icône d'un volant), un simulateur de conduite automobile vu du <b>siège du conducteur</b> : le pare-brise (route, paysage, rétroviseur) en haut, le tableau de bord (cadrans, volant, levier de vitesses) en bas. C'est une réalisation originale d'OS2-Zero dans le genre des jeux d'essai routier des années 1980-1990 : les six voitures, la route, les dessins et les sons sont imaginaires et fabriqués par le programme lui-même (un seul fichier source, sans image ni son à côté). La fenêtre (576 × 398) tient dans un écran de 640 × 480 et l'image est en 256 couleurs.

<img width="640" height="480" alt="OS2-Zero : Test de conduite, la Condor V12 double une voiture verte ; volant tourné, aiguilles, rétroviseur et crédit d'essai au tableau de bord" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VOITURE1.png" />

<ul>
	<li><b>Six voitures imaginaires</b>, choisies dans la <b>salle d'exposition</b> (Partie → Choisir la voiture..., F3 ; boutons Précédente et Suivante) : Strada 2.0 (150 ch), Mistral RS (235 ch), Lince Turbo (300 ch), Vento GT (340 ch), Aquila V10 (420 ch) et Condor V12 (480 ch). Chacune a sa puissance, son couple, sa masse, 5 ou 6 rapports, son régime maximal, son réservoir, sa consommation, sa couleur et <b>son tableau de bord</b> (garniture de bois, d'aluminium, de cuir ou de carbone, couleur de l'afficheur, graduation du compteur).</li>
	<li><b>L'essai</b> : une route de montagne de 24 km à deux voies (virages, côtes et descentes, forêts, champs, village) ; on roule à droite, la circulation vient en face et des voitures plus lentes roulent devant. L'essai dispose d'un <b>crédit en kilomètres</b> (10, 20 ou 40 km, menu Options), affiché au tableau de bord (« ESSAI : 12,4 km ») ; à 0, ou en panne sèche (le réservoir n'est pas plein au départ), l'essai est terminé et un <b>bilan</b> s'affiche : distance, temps, vitesses moyenne et maximale, accidents, contraventions, essence consommée.</li>
	<li><b>Collisions</b> : une voiture touchée, un arbre, un poteau ou une maison arrêtent la voiture, le pare-brise se fêle un moment et le compteur d'accidents augmente ; hors de la route, l'herbe freine et secoue la voiture.</li>
	<li><b>Police et radars</b> (option) : le détecteur du tableau de bord s'allume à l'approche d'une voiture de police ; passer devant à plus de 130 km/h déclenche une poursuite (on la voit arriver dans le rétroviseur, gyrophares allumés). Rattrapé, on est verbalisé (le crédit d'essai perd 1 km) ; semée sur 1,2 km, la police abandonne.</li>
	<li><b>Physique</b> (virgule fixe, un pas de 40 ms) : courbe de couple, force aux roues limitée par l'adhérence (patinage), résistance de l'air calculée pour la vitesse de pointe, roulement, pente ; le régime chute au passage d'un rapport supérieur et remonte en rétrogradant (refusé s'il dépasserait le régime maximal), limiteur, embrayage de 0,2 s ; boîte <b>manuelle</b> ou <b>automatique</b> ; force centrifuge et glissade dans les virages.</li>
	<li><b>Rendu</b> : pseudo-3D logiciel par segments de route projetés (900 m visibles), ciel en dégradé, montagnes enneigées et collines en parallaxe, brouillard de distance, sapins, arbres, rochers, maisons, poteaux, panneaux, bornes kilométriques ; le <b>rétroviseur</b> est un second rendu de la route vers l'arrière, en miroir, avec les voitures qui suivent ; le <b>volant</b> tourne avec la direction (rayons, moyeu et repères dessinés avec une rotation), le <b>levier de vitesses</b> suit le rapport engagé.</li>
	<li><b>Son</b> (MDM.DLL, chargée par <code>DosLoadModule</code> ; sans elle le jeu est muet) : un flux fabriqué à 11 025 Hz et joué à 44 100 Hz, 16 bits, stéréo ; le moteur (fréquence des allumages = régime × cylindres / 120, timbre propre à chaque moteur, de 4 à 12 cylindres), le crissement des pneus, le gravier, le klaxon (K), la sirène de la police, le choc et le changement de rapport.</li>
	<li><b>Manette</b> (GAMEPAD.DLL, chargée par <code>DosLoadModule</code>, menu Options → Manette de jeu et Vibrations) : stick gauche (direction proportionnelle) ou croix pour diriger, gâchette droite ou A pour accélérer, gâchette gauche ou B pour freiner, RB ou Y et LB ou X pour monter ou descendre un rapport, Menu : pause, Affichage : nouvel essai ; vibrations au choc.</li>
	<li><b>Clavier</b> : flèches gauche et droite (diriger), haut (accélérer), bas (freiner) ; A ou Maj (monter un rapport), Z ou Ctrl (descendre) ; K (klaxon) ; P, Pause ou Échap (pause) ; Entrée (commencer) ; F2 (nouvel essai) ; F3 (choisir la voiture) ; F1 (commandes).</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : Test de conduite, la salle d'exposition, Vento GT bleue, avec sa fiche technique" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VOITURE2.png" />

<img width="640" height="480" alt="OS2-Zero : Test de conduite, la Lince Turbo, tableau de bord à afficheur vert, compte-tours dans la zone rouge" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VOITURE5.png" />

<b>OpenGL ou rendu logiciel ?</b> OPENGL.DLL (OpenGL 1.1 en rendu logiciel) a été essayé par un programme de mesure qui dessinait la même route (60 segments, herbe, route, bandes, ligne, arbres : environ 650 triangles) dans une fenêtre de 528 × 300, plus le rétroviseur : 4 à 5 images par seconde avec tampon Z et brouillard, 5 à 6,6 sans, dans QEMU sans KVM. Le même décor en logiciel, en 256 couleurs, donne 14 images par seconde ; presque tout le temps y est la recopie par <code>GpiDrawBits</code> (59 ms pour 528 × 300 points), le dessin ne prenant que 0,8 ms. OpenGL étant deux à trois fois trop lent pour une conduite fluide, le jeu dessine en logiciel dans une image en mémoire et ne recopie à chaque image que ce qui change (la vue, les cadrans dont l'aiguille a bougé, le volant s'il a tourné, l'afficheur) : 10 à 15 images par seconde dans QEMU sans KVM, dont 4 à 5 ms de dessin par image.

<img width="640" height="480" alt="OS2-Zero : Test de conduite, le bilan de l'essai de la Condor V12" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VOITURE3.png" />

En paramètres : <code>VOITURE [/VOITURE:n] [/KM:n] [/SEED:n] [/AUTO] [/NOSOUND] [/BENCH] [/TEST]</code>. <code>/VOITURE:n</code> choisit le modèle (1 à 6), <code>/KM:n</code> le crédit d'essai, <code>/AUTO</code> fait conduire l'ordinateur (démonstration, aussi au menu Options : il suit les voitures plus lentes, les double quand la voie d'en face est libre et freine avant les virages), <code>/BENCH</code> écrit la cadence sur COM1 et <code>/TEST</code> fait 13 essais sans fenêtre, résultats sur le port série COM1 : les six modèles, l'accélération de 0 à 100 km/h (de 6,6 s pour la Strada à 5,0 s pour la Condor), la vitesse de pointe (à 1 % près de la valeur annoncée), les rapports et le régime, le limiteur et la boîte automatique, la distance et le crédit, la fin de l'essai, les collisions, la sortie de route, la police, l'essence, le rendu (vue, rétroviseur, volant, cadrans) et 6 km conduits par l'ordinateur avec la circulation (sans accident, environ 140 km/h de moyenne).

<img width="640" height="480" alt="OS2-Zero : Test de conduite, le menu Options (boîte, circulation, police et radars, crédit d'essai, son, manette, démonstration)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VOITURE4.png" />

<img width="640" height="480" alt="Le dossier Loisirs du bureau avec Test de conduite (icône d'un volant)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VOITURE6.png" />

<b>Nouveau (demande 278) : optimisations.</b> VOITURE.PAS est compilé avec la directive <code>{$OPTIMIZATION REGVAR,PEEPHOLE}</code> d'OS2PC et 33 petites routines portent la directive <code>Register</code> (<code>MinI</code>, <code>MaxI</code>, <code>Clamp</code>, <code>Rnd</code>, <code>ISin</code>, <code>ICos</code>, <code>ISqrt</code>, <code>RGB</code>, <code>Mix</code>, <code>RowA</code>, <code>Pix</code>, <code>GetPix</code>, <code>SegOfZ</code>, <code>RoadY</code>, <code>DZ</code>, <code>GX</code>, <code>GY</code>, <code>GAng</code>, <code>TorqueAt</code>, <code>WheelRpm</code>...). Algorithmes, sans rien changer à l'image : racine carrée entière lue dans une table de 64 Ko (disques des cadrans et du volant) ; chaque ligne de la route est remplie une seule fois, bande par bande (herbe, bas-côté, bordure, route), au lieu de quatre remplissages superposés ; le rétroviseur calcule la colonne du panorama une fois par colonne et non une fois par point ; le texte est dessiné rangée par rangée ; les anneaux chromés des cadrans sortent leurs carrés des boucles. Le paramètre <code>/BENCH:n</code> (le <code>/BENCH</code> seul mesure toujours la cadence dans la fenêtre) fait conduire l'ordinateur sans fenêtre pendant n images (graine 12345 sauf <code>/SEED:n</code>) et écrit sur COM1 le temps de la simulation, de la vue avant, de l'habitacle, du rétroviseur et du tableau de bord, puis la distance, la vitesse et une empreinte de l'image. Mesures dans QEMU (<code>-icount shift=1</code>, médiane de 3 tours, ancien et nouvel EXE dans le même système) :
<table>
	<tr><th>VOITURE /BENCH:1500</th><th>Avant</th><th>Après</th></tr>
	<tr><td>Vue avant (route, paysage, circulation)</td><td>10 630 ms</td><td>6 130 ms (−42 %)</td></tr>
	<tr><td>Tableau de bord (cadrans, volant, afficheurs)</td><td>7 160 ms</td><td>3 660 ms (−49 %)</td></tr>
	<tr><td>Rétroviseur</td><td>1 600 ms</td><td>980 ms (−39 %)</td></tr>
	<tr><td>Habitacle</td><td>400 ms</td><td>290 ms</td></tr>
	<tr><td>Simulation</td><td>200 ms</td><td>80 ms</td></tr>
	<tr><td>1 500 images</td><td>20 060 ms</td><td>11 070 ms (−45 %)</td></tr>
	<tr><td>Total (préparation comprise)</td><td>25 590 ms</td><td>14 510 ms (−43 %)</td></tr>
</table>
L'empreinte est la même (<code>534953A9</code>, 2,3 km, 161 km/h, aucun accident). VOITURE.EXE passe de 275 456 à 236 544 octets (mode <code>/BENCH:n</code> compris ; 271 360 octets avant la demande). Dans la fenêtre, la recopie par <code>GpiDrawBits</code> reste la plus grosse part du temps de chaque image.

<img width="640" height="480" alt="OS2-Zero : Test de conduite, démonstration (l'ordinateur conduit la Vento GT) avec la version optimisée" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VOITURE7.png" />

## Loisirs : Flight, simulateur de vol (APPS/FLIGHT.PAS)


Le dossier <b>Loisirs</b> contient aussi <b>Flight</b> (FLIGHT.EXE, icône d'un avion blanc vu de dessus dans le ciel), le <b>simulateur de vol</b> FLIGHT.PAS du dépôt <b>AVIONIX</b> porté sur Presentation Manager. Tout le simulateur de la version DOS (Turbo Pascal, Graph et Crt) est conservé — fiches d'avions, physique, pilote automatique, météo, monde, moteur 3D, modèles OpenVSP, instruments, carte, langues — et il est mis dans une fenêtre d'OS/2 avec une barre de menus, des boîtes de dialogue grises et le look &amp; feel de Warp 3. Le programme est un seul fichier source (<code>APPS/FLIGHT.PAS</code>) ; ses données sont les 222 fiches <code>IMAGE/FLIGHT/*.FLT</code>, installées dans <b>C:\FLIGHT</b>, et les modèles 3D sont les 338 avions .VSP d'OpenVSP (dossier Technologie) de <b>C:\OPENVSP</b>.

<img width="640" height="480" alt="OS2-Zero : Flight, le Cessna 172 en montée après le décollage automatique, vue extérieure, tableau de bord et barre de menus d'OS/2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/FLIGHT1.png" />

<ul>
	<li><b>Écran d'accueil</b> : le menu principal de la version DOS, dessiné de la même façon (avion, aéroport, départ sur la piste, en finale ou en croisière, heure, vent, météo, niveau de détail, stabilisateur) ; flèches haut et bas pour choisir, gauche et droite pour changer, Entrée pour voler, ou un clic de la souris. Les mêmes réglages sont dans le menu <b>Options</b>.</li>
	<li><b>Barre de menus d'OS/2</b> avec mnémoniques, coches et choix grisés : <b>Vol</b> (Décoller, Recommencer le vol, Pause, Décollage automatique, Pilote automatique, Menu principal, Quitter), <b>Avion</b> (Choisir l'avion..., Fiche technique...), <b>Commandes</b> (gaz, plein gaz, ralenti, train, volets, freins, centrer les commandes), <b>Options</b> (Aéroport, Départ, Heure, Vent, Météo, Niveau de détail, Stabilisateur, Alarme sonore, Manette de jeu, Vibrations de la manette), <b>Affichage</b> (Cockpit, Vue extérieure, Tour de contrôle, Carte, zoom de la carte, aéroport de destination) et <b>Aide</b> (Touches..., À propos). Pendant le vol, les options qui exigent de recommencer sont grisées.</li>
	<li><b>Choix de l'avion</b> : une liste de PM des 222 fiches (Cessna 172, Piper, Boeing, Airbus, Concorde, avions de chasse, hydravions, planeurs, avions anciens...), un <b>aperçu 3D qui tourne</b> du modèle OpenVSP et la fiche technique (moteur, vitesse maximale, masse, envergure, longueur, année) ; boutons Choisir, Voler et Annuler.</li>
	<li><b>Le vol</b> : la physique de la version DOS (portance, traînée, poussée, poids, effet de sol, vent et turbulence, décrochage, survitesse, facteur de charge ; atterrissage noté par le taux de chute ; écrasement sur le relief, un bâtiment, l'eau, train rentré...) avance à la minuterie de PM, une image tous les 40 ms et la physique en sous-pas de 25 ms. Le vol se fige quand un menu ou une boîte est ouvert ou que la fenêtre n'est pas active.</li>
	<li><b>Les vues</b> (V, menu Affichage) : cockpit, extérieure (derrière l'avion), tour de contrôle et carte (M, zoom avec [ et ], route vers l'aéroport de destination choisi par Tab).</li>
	<li><b>Pilote automatique</b> (A ; flèches : cap et altitude, + et - : vitesse) et <b>décollage automatique</b> (menu Vol ou boîte Pause) : plein gaz, volets de décollage, rotation et montée, puis le pilote automatique prend le relais (cap, altitude et vitesse affichés au bas du tableau de bord).</li>
	<li><b>Échap</b> ouvre la boîte <b>Pause</b> (Reprendre le vol, Décollage automatique, Menu principal, Quitter) ; F1, H ou ? ouvrent la boîte des <b>commandes</b>.</li>
	<li><b>Alarme de décrochage</b> : le <code>Sound(880)</code> de la version DOS devient un son fabriqué par le programme (onde carrée de 880 Hz) et joué par MDM.DLL ; sans carte son, l'alarme de PM. <code>/NOSOUND</code> ou le menu Options la coupe.</li>
	<li><b>Manette de jeu USB</b> (GAMEPAD.DLL, comme les jeux du dossier Jeux et le Test de conduite) : le <b>stick gauche</b> est le manche (pousser fait piquer, tirer fait cabrer, comme les flèches ; courbe exponentielle pour la finesse au centre, profondeur au neutre quand on le lâche), le <b>stick droit</b> le palonnier (gauche/droite) et les volets (haut : rentrer, bas : sortir), <b>LB / RB</b> le palonnier, les <b>gâchettes</b> les gaz progressifs (droite : plus, gauche : moins ; la vitesse du pilote automatique s'il est engagé) ; <b>A</b> freins, <b>B</b> pilote automatique, <b>X</b> train, <b>Y</b> vue suivante, <b>Affichage</b> carte, <b>Menu</b> pause, la <b>croix</b> fait comme les flèches. Sur l'écran d'accueil, la croix ou le stick choisissent les lignes et les options, A active la ligne et Menu fait décoller. La manette vibre à l'écrasement, au toucher des roues et pendant le décrochage ; débranchée en vol, elle met le vol en pause avec un message. Menu <b>Options</b> : <i>Manette de jeu</i> et <i>Vibrations de la manette</i> (grisés sans GAMEPAD.DLL) ; sans manette, Flight se pilote au clavier comme avant.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : Flight, l'écran d'accueil (menu principal de la version DOS) sous la barre de menus d'OS/2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/FLIGHT2.png" />

<img width="640" height="480" alt="OS2-Zero : Flight, la boîte Choix de l'avion : liste des 222 fiches, aperçu 3D du Beriev Be-200 et fiche technique" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/FLIGHT4.png" />

<img width="640" height="480" alt="OS2-Zero : Flight, vue du cockpit en montée, pilote automatique engagé" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/FLIGHT3.png" />

<img width="640" height="480" alt="OS2-Zero : Flight, la carte : aéroports, lacs, montagnes et route vers l'aéroport de destination" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/FLIGHT6.png" />

<img width="640" height="480" alt="OS2-Zero : Flight, la boîte Pause ouverte par Échap" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/FLIGHT5.png" />

<img width="640" height="480" alt="OS2-Zero : Flight, le menu Options pendant le vol : sous-menus, Stabilisateur, Alarme sonore, Manette de jeu et Vibrations de la manette cochés" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/FLIGHT7.png" />

<img width="640" height="480" alt="OS2-Zero : Flight, la manette débranchée pendant le vol : le vol est mis en pause avec un message" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/FLIGHT9.png" />

<b>Le portage.</b> La version DOS dessine avec l'unité Graph (BGI, 640 × 480 en 16 couleurs) et lit le clavier avec Crt. FLIGHT.PAS garde ces appels et les fait aboutir dans une couche Graph écrite dans le programme (lignes, rectangles, polygones remplis, ellipses, police 8 × 8 du BGI, fenêtres de dessin) qui dessine dans une image en mémoire de 256 couleurs, recopiée par <code>GpiDrawBits</code> ; seules les bandes modifiées (la vue, le tableau de bord) sont recopiées. Les touches de PM (WM_CHAR) sont converties en codes du BIOS et mises dans une file lue par <code>KeyPressed</code> et <code>ReadKey</code>. Les boucles de la version DOS qui attendaient une touche (menu principal, pause, aide, choix de l'avion) sont devenues l'écran d'accueil et des boîtes de dialogue de PM, et la boucle de vol est devenue la minuterie. La fenêtre tient dans un écran de 640 × 480 : la vue 3D raccourcit d'autant (432 points de haut au lieu de 480), comme le fait la version DOS avec <code>-maxscreen</code>. Les options propres à Free Pascal et à Windows (<code>-maxscreen</code>, <code>-maxcolors</code>, <code>-gpu</code>, <code>-nogpu</code> : couleurs directes et Direct3D) sont retirées. Trois fiches ont un nom raccourci en 8.3, comme leurs modèles d'OpenVSP : ALBATROS, BLERIO11 et HURRICAN.

En paramètres : <code>FLIGHT [/NOSOUND]</code>, <code>FLIGHT /?</code> (aide) et <code>FLIGHT /TEST</code> : 21 essais sans fenêtre, résultats sur le port série COM1 — la liste des avions (222 fiches), la lecture de toutes les fiches, l'avion par défaut, le modèle 3D du C172 (1457 sommets, 1596 facettes) et ceux de tous les avions, l'avion posé sur la piste, l'accélération au roulage (94 kt après 30 s plein gaz), le décollage automatique et la montée, le dessin des quatre vues avec leur durée (4 à 22 ms par image), le tableau de bord, l'écran d'accueil, la manette (un état fabriqué, sans appeler GAMEPAD.DLL : stick gauche vers le manche, A et X vers les freins et le train, manche lâché au neutre, gâchette droite vers les gaz, RB et stick droit vers le palonnier et les volets) et un vol de nuit avec orage.

Essai de la manette dans QEMU, avec le mode d'essai de GAMEPAD.DLL (<code>SET GAMEPAD=TEST</code>, tablette USB de QEMU commandée par QMP) : choix des lignes de l'écran d'accueil au stick, décollage par A, freins relâchés par A, rotation et montée en tirant le stick, virage au stick, pilote automatique par B, débranchement en vol (pause et message) puis rebranchement à chaud (<code>device_del</code> / <code>device_add</code>). La croix, Menu, Affichage, les gâchettes, LB/RB, le stick droit et les vibrations, que la tablette ne produit pas, sont vérifiés par les essais de <code>/TEST</code> et à la lecture du code. La langue des textes du simulateur suit, comme la version DOS, la variable d'environnement LANGUAGE (français par défaut ; EN, GR, SP, IT, ALB, PT, SE, DK, JP).

<img width="640" height="480" alt="Le dossier Loisirs du bureau avec Flight (icône d'un avion)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/FLIGHT8.png" />

## Loisirs : Cuisiner (APPS/CUISINE.PAS)


<b>Cuisiner</b> (CUISINE.EXE, icône d'une marmite rouge fumante avec une cuillère de bois) est le livre de recettes du dossier <b>Loisirs</b>. Le nom visible est « Cuisiner » plutôt que « Cuisine », pour ne pas le confondre avec la section du site. Son contenu est celui de la <a href="https://www.gladir.com/CUISINE/">section Cuisine de gladir.com</a> : les 21 repas, les deux recettes détaillées (sauce à spaghetti et sauce aux champignons), les 946 ingrédients et les six pages de l'annexe, repris tels quels (seules quelques coquilles évidentes sont corrigées, ex. « Steak/Frites », « sandwich », « petit pois »). S'y ajoutent les recettes personnelles et trois outils : une liste d'épicerie, un convertisseur de mesures et une minuterie. Tout le programme est un seul fichier source, <code>APPS/CUISINE.PAS</code>.

<img width="640" height="480" alt="OS2-Zero : Cuisiner, la page d'accueil (sommaire à gauche, vignettes des photos, liens)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CUISINER.png" />

<ul>
	<li><b>La fenêtre</b> a le look &amp; feel d'OS/2 Warp 3 : barre de menus avec mnémoniques (<b>Fichier</b>, <b>Édition</b>, <b>Affichage</b>, <b>Recettes</b>, <b>Outils</b>, <b>Aide</b>), à gauche un <b>sommaire en arbre</b> comme celui du site (Les bases, Ingrédients, Annexe, Mes recettes, Outils ; les cases + et - replient une section), à droite la page avec son titre, une bande d'outils grise pour certaines pages (zone de saisie, boutons, choix des quantités), une barre de défilement et une barre d'état (nombre d'éléments, temps de la minuterie, lignes affichées). Les titres soulignés sont des liens ; <b>Ret. arr.</b> ou Affichage → Page précédente revient en arrière.</li>
	<li><b>Liste des recettes</b> : les 21 repas avec la vignette de leur photo et les composantes de l'assiette ; « Sauce à Spaghetti » du Spaghetti gratiné est un lien vers sa recette.</li>
	<li><b>Sauce à spaghetti</b> et <b>sauce aux champignons</b> : présentation, préparation (avec les huit photos des étapes de la sauce à spaghetti), ingrédients et date de mise à jour. La bande <b>Quantités</b> (ou le menu Recettes) choisit x½, x1, x2, x3 ou x4 : les quantités sont recalculées (fractions ½, ¼, 1/8..., « Une cuillère » qui devient « 2 cuillères », accord du pluriel des unités). Quand la préparation donne une durée de cuisson (« environ 2 heures »), un lien règle la minuterie.</li>
	<li><b>Ingrédients</b> : tous les ingrédients ou ceux d'une catégorie (fruits, légumes et champignons ; herbes, épices et graines ; huiles et matières grasses ; miels et confitures, pâtisserie, condiments et conserves ; produits laitiers et fermiers). La zone <b>Rechercher</b> filtre la liste à chaque touche, en français, anglais, espagnol et latin, <b>sans tenir compte des accents ni de la casse</b> (« CREME F » trouve « Crème fleurette ») ; une lettre tapée dans la page va dans la zone (Ctrl+F y place le curseur). Sous la liste, la <b>fiche</b> de l'ingrédient choisi : nom en français, anglais, espagnol et latin, catégories et description.</li>
	<li><b>Annexe</b> : utilisation des herbes, confitures, gelées et marinades, conseils généraux sur les marinades, les confitures et les gelées, congélation des aliments ; les tableaux du site sont montrés rangée par rangée (« colonne : valeur »).</li>
	<li><b>Mes recettes</b> : <b>Nouvelle recette...</b>, <b>Modifier...</b> et <b>Supprimer</b> (avec confirmation ; aussi la touche Suppr). La boîte de la recette demande le nom, la catégorie et les portions, puis les ingrédients et les étapes, chacun dans une liste avec sa zone de saisie et les boutons Ajouter, Remplacer et Retirer (Entrée ajoute la ligne tapée). Une recette personnelle s'affiche comme les sauces, avec le choix des quantités et le lien vers la minuterie. Les recettes sont gardées dans <b>CUISINER.DAT</b>, un fichier texte du répertoire du programme (<code>[Recette]</code>, puis des lignes <code>Nom=</code>, <code>Categorie=</code>, <code>Portions=</code>, <code>Ingredient=</code> et <code>Etape=</code>) ; si l'écriture y est refusée, il va dans <b>D:\CUISINER.DAT</b>. Sur le CD-ROM en direct, le fichier est écrit dans le disque virtuel en mémoire superposé à C: et se perd à l'arrêt.</li>
	<li><b>Liste d'épicerie</b> (Outils) : on coche des repas, les deux sauces, le pâté à la viande et ses propres recettes ; leurs ingrédients sont regroupés sans tenir compte des accents, de la casse ni du pluriel, avec le nombre de recettes qui en demandent (« Frite (x2) »). <b>Enregistrer...</b> (ou Fichier → Enregistrer la liste d'épicerie) écrit un fichier texte, EPICERIE.TXT par défaut, avec des cases à cocher <code>[ ]</code>.</li>
	<li><b>Convertisseur de mesures</b> : on tape une quantité (1,5 ou 3/4 ou 1 1/2) et on choisit son unité ; les équivalences s'affichent en face des autres unités de volume (tasse, cuillère à soupe, cuillère à thé, millilitre, litre, once liquide), de masse (once, livre, gramme, kilogramme) ou de température (°F, °C), avec les repères du four.</li>
	<li><b>Minuterie</b> : grands chiffres, boutons +1 min, +5 min, -1 min, Démarrer/Arrêter et Zéro, et des durées courantes (œufs, pâtes, riz, patates, pâté à la viande, sauce). Elle tourne pendant qu'on consulte les autres pages, avec le temps restant dans la barre d'état ; à zéro, elle affiche « Terminé ! » et sonne quelques notes courtes (<code>DosBeep</code>, une note par tic de la minuterie de PM : rien ne bloque le bureau).</li>
	<li><b>Édition → Copier la page</b> met le texte de la page dans le presse-papiers ; <b>Fichier → Enregistrer la page...</b> l'écrit dans un fichier texte (CUISINER.TXT par défaut, sur D: quand C: est le CD-ROM). Aide → Utilisation (F1) et À propos.</li>
</ul>

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CUISINER_RECETTES.png" width="400" alt="Cuisiner : la liste des recettes"><br><i>Liste des recettes (21 repas et leur photo)</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CUISINER_SAUCE.png" width="400" alt="Cuisiner : la sauce à spaghetti et les photos des étapes"><br><i>Sauce à spaghetti : préparation et photos des étapes</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CUISINER_QUANTITES.png" width="400" alt="Cuisiner : les ingrédients de la sauce à spaghetti en quantités doublées"><br><i>Quantités x2 : les ingrédients recalculés</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CUISINER_INGREDIENTS.png" width="400" alt="Cuisiner : la recherche d'ingrédients et la fiche"><br><i>Ingrédients : recherche « tomate » et fiche</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CUISINER_ANNEXE.png" width="400" alt="Cuisiner : l'annexe, utilisation des herbes"><br><i>Annexe : utilisation des herbes</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CUISINER_EPICERIE.png" width="400" alt="Cuisiner : la liste d'épicerie"><br><i>Liste d'épicerie : trois repas cochés, 19 articles</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CUISINER_CONVERT.png" width="400" alt="Cuisiner : le convertisseur de mesures"><br><i>Convertisseur : 2 1/2 livres</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CUISINER_MINUTERIE.png" width="400" alt="Cuisiner : la minuterie en marche"><br><i>Minuterie : riz blanc, 18 minutes</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CUISINER_EDITION.png" width="400" alt="Cuisiner : la boîte Nouvelle recette"><br><i>Mes recettes : la boîte Nouvelle recette</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CUISINER_MESRECETTES.png" width="400" alt="Cuisiner : une recette personnelle en quantités doublées"><br><i>La recette personnelle, quantités x2</i></td>
	</tr>
</table>

<b>Les photos.</b> Les vignettes des photos du site (96 × 72 pour les repas, 72 × 96 pour les étapes, 96 × 128 pour la photo de la sauce à spaghetti) sont recadrées, réduites et ramenées à une palette commune de 92 couleurs par l'outil hôte <code>TOOLS/MKCUISIN.PY</code> (Python et Pillow), qui écrit aussi le texte des pages : le tout est dans <code>APPS/CUISINE.PAS</code>, entre les lignes « Données : début » et « Données : fin » (pas de fichier inclus), et la construction n'a pas besoin de Python. Le texte (page de codes 850, environ 190 Ko) et les points des vignettes (un caractère par point, environ 260 Ko) sont rangés dans des chaînes de 254 caractères mises bout à bout ; une vignette est décodée à son premier affichage dans une image de 8 bits par point, recopiée par <code>GpiDrawBits</code>. En <b>16 couleurs</b> (<code>SET PMRESOLUTION=640x480x4</code>), Cuisiner le détecte (<code>DevQueryCaps</code>) et trame les vignettes dans les 16 couleurs du VGA (Floyd-Steinberg, erreur diffusée aux trois quarts pour une trame moins bruitée) ; le reste de la fenêtre n'utilise que les couleurs du VGA.

<img width="640" height="480" alt="OS2-Zero : Cuisiner en 16 couleurs, les vignettes tramées" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CUISINER_16C.png" />

En paramètres : <code>CUISINE [/PAGE:n] [/ING:texte]</code>. <code>/PAGE:n</code> ouvre la page n (0 accueil, 1 liste des recettes, 2 sauce à spaghetti, 3 sauce aux champignons, 4 ingrédients, 5 annexe, 6 mes recettes, 7 liste d'épicerie, 8 convertisseur, 9 minuterie, 10 outils, 13 pâté à la viande) ; <code>/ING:texte</code> ouvre les ingrédients avec cette recherche.

Essai dans QEMU (640 × 480, couleurs directes et 16 couleurs) : toutes les pages, les liens et le retour, la recherche d'ingrédients (accents et majuscules), les quantités x½ et x2, la liste d'épicerie et son enregistrement, le convertisseur, la minuterie d'une minute arrivée à zéro pendant qu'une autre page était ouverte, Copier la page (texte collé dans une zone de saisie), la création, la modification et la suppression d'une recette personnelle, et sa relecture au lancement suivant (<code>TYPE C:\CUISINER.DAT</code> sur la console série). Le son de l'alarme n'a pas été écouté (QEMU sans sortie audio pour le haut-parleur).

<img width="640" height="480" alt="Le dossier Loisirs du bureau avec Cuisiner (icône d'une marmite)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CUISINER_LOISIRS.png" />

### Nouveau : la recette « Pâté à la viande »

Cuisiner a une troisième recette détaillée, le <b>pâté à la viande</b> : une recette de l'auteur (elle n'est pas sur le site), un mets traditionnel québécois du temps des Fêtes fait d'une pâte tendre et feuilletée et d'une garniture de porc haché assaisonnée à la soupe à l'oignon. On l'ouvre par le sommaire (<b>Les bases → Pâté à la viande</b>), par le lien de l'accueil, par <b>Affichage → Pâté à la viande</b> ou par <code>CUISINE /PAGE:13</code>. La page a la même présentation que les sauces :

<ul>
	<li><b>Cuisson</b> : 45 minutes, four à 400 °F (205 °C) ;</li>
	<li><b>Ingrédients de la pâte</b> (6 tasses de farine tout usage, 1 livre de graisse végétale ou de saindoux, 2 tasses d'eau froide, 1 cuillère à soupe de poudre à pâte, ¼ de cuillère à thé de sel) et <b>de la garniture</b> (porc haché, 1 sachet de préparation pour soupe à l'oignon) ; la bande <b>Quantités</b> les recalcule (x2 : 12 tasses, 2 livres, ½ cuillère, 2 sachets) ;</li>
	<li>trois étapes, <b>préparation de la pâte</b>, <b>préparation de la garniture</b>, <b>assemblage et cuisson des pâtés</b>, puis la <b>conservation</b> (3 à 4 jours au réfrigérateur, 2 à 3 mois au congélateur) ; l'étape de cuisson a le lien <b>Minuterie : 45 min</b> ;</li>
	<li>sept vignettes faites des six photos de l'auteur : la photo principale (les pâtés assemblés, 96 × 128) et six photos d'étapes (72 × 96), dans l'ordre : les ingrédients, la farine et la graisse dans le bol, le porc haché dans le chaudron, le porc cuit avec la soupe à l'oignon, les pâtés assemblés, puis la pâte abaissée découpée avec un moule.</li>
</ul>

Le pâté à la viande est aussi dans la <b>liste d'épicerie</b> (section Recettes : ses sept ingrédients s'ajoutent à la liste) et dans les durées courantes de la <b>minuterie</b> (« Pâté à la viande : 45 min »). Le texte de la recette, écrit dans <code>TOOLS/MKCUISIN.PY</code> (page intégrée <code>pate-a-la-viande.htm</code>), reprend celui de l'auteur avec le nom officiel « Pâté à la viande ». Les photos brutes (1500 × 2000) ne sont pas dans le dépôt : l'outil les recadre sur le sujet (table <code>PREP</code>), relève un peu le contraste et les couleurs, puis les réduit comme les autres ; seuls les points des vignettes vont dans <code>APPS/CUISINE.PAS</code> (pas de métadonnées).

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CUISINER_PATE.png" width="400" alt="Cuisiner : la page Pâté à la viande, photo principale et présentation"><br><i>Pâté à la viande : photo principale et présentation</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CUISINER_PATE_ETAPES.png" width="400" alt="Cuisiner : la préparation de la garniture et les photos des étapes"><br><i>Préparation de la garniture et photos des étapes</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CUISINER_PATE_FIN.png" width="400" alt="Cuisiner : le lien de la minuterie, les dernières photos et la conservation"><br><i>Minuterie : 45 min, dernières photos et conservation</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CUISINER_PATE_EPICERIE.png" width="400" alt="Cuisiner : la liste d'épicerie avec le pâté à la viande et la soupe à l'oignon"><br><i>Liste d'épicerie : pâté à la viande et soupe à l'oignon</i></td>
	</tr>
</table>

Essai dans QEMU (640 × 480) : ouverture par <code>/PAGE:13</code>, par le sommaire, par le lien de l'accueil et par le menu Affichage (coche sur l'article), défilement de toute la page et affichage des sept vignettes, quantités x2, lien de la minuterie (45:00), durée courante de la minuterie, liste d'épicerie avec le pâté coché ; les autres pages (accueil, sauces, ingrédients) sont inchangées.

## Loisirs : Mariage (APPS/MARIAGE.PAS)


<b>Mariage</b> (MARIAGE.EXE, icône de deux alliances d'or entrelacées avec un diamant et un petit cœur) est le planificateur de mariage du dossier <b>Loisirs</b>. Il ne s'arrête pas aux noms des mariés : il suit <b>toutes les étapes</b> de la préparation d'un mariage, de l'annonce des fiançailles aux remerciements, avec le statut de chacune (<b>non commencée</b>, <b>en cours</b>, <b>complétée</b> ou sans objet), et prend en charge la cérémonie (religieuse, civile, laïque), les faire-part, les tenues, le repas et la réception, les invités, le budget, les prestataires, le jour J et la lune de miel. Tout le programme est un seul fichier source, <code>APPS/MARIAGE.PAS</code> (environ 8 000 lignes).

<img width="640" height="480" alt="OS2-Zero : Mariage, le tableau de bord du plan d'exemple (compte à rebours, cérémonie, progression, prochaines échéances)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MARIAGE.png" />

<ul>
	<li><b>La fenêtre</b> a le look &amp; feel d'OS/2 Warp 3 : barre de menus avec mnémoniques (<b>Fichier</b>, <b>Édition</b>, <b>Affichage</b>, <b>Étape</b>, <b>Outils</b>, <b>Aide</b>), à gauche un <b>sommaire en arbre</b> avec une icône par section (Tableau de bord, Les mariés, Cérémonie, Étapes et ses dix périodes, Faire-part, Tenues, Repas et réception, Invités, Budget, Prestataires, Jour J, Lune de miel, Après le mariage), à droite la page avec une bande d'outils grise (boutons, listes déroulantes, zone de recherche), une fiche de l'élément choisi sous les listes et une barre d'état (élément choisi, « Progression nn % », jours restants et date, Modifié ou Enregistré).</li>
	<li><b>Tableau de bord</b> : noms des mariés, compte à rebours en grands chiffres (jours restants d'après la date du système), date et heure, cérémonie et réception, progression des étapes (barre et nombre par statut), étapes en retard, prochaines échéances, invités et budget, avec des liens vers chaque section.</li>
	<li><b>Étapes</b> : une liste type de plus de cent étapes réparties en dix périodes (12 mois et plus avant, 9 à 12 mois, 6 à 9 mois, 4 à 6 mois, 2 à 4 mois, 1 à 2 mois, 2 à 4 semaines, la dernière semaine, le jour J, après) et douze catégories (cérémonie, réception, repas, invités, faire-part, tenues, prestataires, budget, administratif, lune de miel...). Chaque étape a son échéance (calculée à partir de la date du mariage, ou fixée à la main), une description, une note et son <b>statut</b>, montré par une <b>pastille de couleur</b> dans la liste et dans le sommaire : gris (non commencée), jaune (en cours), vert avec crochet (complétée), cercle vide barré (sans objet) et rouge « ! » quand l'échéance est passée. Le sommaire donne la progression de chaque période (« 7/10 »).</li>
	<li><b>Se promener dans la liste</b> : flèches, Pg. préc., Pg. suiv., Début et Fin dans la liste, Gauche et Droite pour passer à l'élément voisin du sommaire, boutons &lt; et &gt; (étape précédente et suivante), molette de la souris ; filtres par statut (dont « En retard ») et par catégorie, recherche de texte, une page par période. <b>Espace</b> (ou un clic sur la pastille) fait avancer le statut, les boutons <b>Non commencée</b>, <b>En cours</b> et <b>Complétée</b> (ou le menu Étape) le fixent, <b>Entrée</b> ou un double-clic ouvre la <b>fiche de l'étape</b> (titre, période, catégorie, échéance, statut en boutons radio, note, description) ; Inser ajoute une étape personnelle, Suppr la supprime (avec confirmation).</li>
	<li><b>Les mariés</b> : les deux personnes (pas seulement « époux » et « épouse » : le rôle de chacun se choisit, Mariée, Marié ou Conjoint(e)), coordonnées, parents, jusqu'à quatre témoins, date et heure du mariage, thème, couleurs, nombre d'invités visé et budget total.</li>
	<li><b>Cérémonie</b> : onze types (religieuse : église catholique, protestante, orthodoxe, synagogue, mosquée, autre ; civile : palais de justice, mairie, célébrant désigné ; laïque ; civile et religieuse), lieu, adresse, officiant, heure, durée, publication des bans, alliances, <b>documents requis</b> selon le type (cases à cocher), déroulement (entrée, lectures, vœux, échange des alliances, signature du registre, sortie), musique et lectures. Les étapes propres à un type de cérémonie ne paraissent que pour ce type (« Rencontrer le prêtre ou le ministre du culte », « Commencer la préparation au mariage », « Publier les bans à la paroisse » pour une cérémonie religieuse, « Réserver la date au palais de justice » pour une cérémonie civile...).</li>
	<li><b>Faire-part</b> : trois cartes (faire-part, « Réservez la date », remerciements) et cinq modèles dessinés (Classique, Élégant, Champêtre, Moderne, Romantique). Le texte est <b>composé à partir du plan</b> (parents, noms des mariés, date et heure écrites en toutes lettres, lieu de la cérémonie avec la bonne préposition, réception, date limite de réponse), modifiable ligne par ligne (Texte..., « Recomposer » revient au texte automatique) ; l'aperçu est dessiné à l'écran et Outils → Exporter le faire-part écrit le texte dans un fichier. L'envoi est suivi invité par invité.</li>
	<li><b>Tenues</b> : les articles de chacun des mariés (robe, voile, chaussures, bijoux, coiffure, maquillage, bouquet ; habit, cravate, boutonnière...) et du cortège, avec la boutique, le prix, deux essayages, les retouches, la date de cueillette et le statut (« 5 prêt(s) sur 15 article(s) »).</li>
	<li><b>Repas et réception</b> : salle (capacité, prix), traiteur, type de service, menu en dix services (cocktail, entrée, potage, trois plats au choix dont un végétarien, dessert, gâteau de noces, vins, repas des enfants), couverts calculés depuis les invités confirmés, coût estimé, restrictions alimentaires, <b>plan de tables</b> (tables nommées, places, « Placer les invités » qui ajoute des tables au besoin).</li>
	<li><b>Invités</b> : nom, côté, groupe, adresse, adultes et enfants, faire-part envoyés, réponse (en attente, confirmé, refusé), choix du plat, restriction, table ; sept filtres, cinq tris, recherche et totaux (invitations, personnes, confirmés).</li>
	<li><b>Budget</b> : treize postes avec montant prévu, réel, versé et reste à payer, au cent près (« 1 234,56 $ »), barre par rapport au budget total et dépassement en rouge. <b>Prestataires</b> : photographe, vidéaste, fleuriste, DJ ou musiciens, pâtissier, coiffure et maquillage, transport... avec contact, prix, acompte, contrat et statut (non contacté, devis, réservé).</li>
	<li><b>Jour J</b> (horaire de la journée, modifiable), <b>Lune de miel</b> (voyage et préparatifs à cocher) et <b>Après le mariage</b> (remerciements suivis, conseils).</li>
	<li><b>Fichier</b> : le plan est un fichier texte <b>.MAR</b> (sections <code>[Mariage]</code>, <code>[Personne]</code>, <code>[Ceremonie]</code>, <code>[Etape]</code>, <code>[Invite]</code>, <code>[Depense]</code>, <code>[Prestataire]</code>, <code>[Tenue]</code>, <code>[Reception]</code>, <code>[Horaire]</code>, <code>[FairePart]</code>... de lignes <code>Cle=Valeur</code>), MARIAGE.MAR par défaut dans le répertoire du programme (D:\MARIAGE.MAR si l'écriture y est refusée). Au premier lancement, le plan est vide mais déjà rempli des étapes, des postes du budget, des tenues et de l'horaire types. Fichier → Nouveau plan, Ouvrir..., Plan d'exemple, Enregistrer, Enregistrer sous..., <b>Exporter le plan</b> (tout le plan dans un fichier texte lisible), Enregistrer la page ; l'enregistrement est proposé avant de quitter. Édition → Copier la page ; Aide → Utilisation (F1) et À propos.</li>
</ul>

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MARIAGE_ETAPES.png" width="400" alt="Mariage : la liste des étapes par période avec les pastilles de statut"><br><i>Étapes de 6 à 9 mois avant : pastilles de statut et fiche</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MARIAGE_FICHE.png" width="400" alt="Mariage : la fiche d'une étape"><br><i>Fiche de l'étape : période, catégorie, échéance, statut, note</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MARIAGE_CEREMONIE.png" width="400" alt="Mariage : la cérémonie religieuse et ses documents requis"><br><i>Cérémonie religieuse : lieu, officiant, bans, documents</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MARIAGE_FAIREPART.png" width="400" alt="Mariage : le faire-part, modèle Champêtre"><br><i>Faire-part, modèle Champêtre (date en toutes lettres)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MARIAGE_FAIREPART2.png" width="400" alt="Mariage : le faire-part, modèle Élégant"><br><i>Le même faire-part, modèle Élégant</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MARIAGE_TENUES.png" width="400" alt="Mariage : les tenues de la mariée"><br><i>Tenues : articles, statut, prix, essayages</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MARIAGE_REPAS.png" width="400" alt="Mariage : le repas et la réception"><br><i>Repas et réception : couverts, coût estimé, menu</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MARIAGE_INVITES.png" width="400" alt="Mariage : la liste des invités"><br><i>Invités : réponses, personnes, envois, tables</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MARIAGE_BUDGET.png" width="400" alt="Mariage : le budget par poste"><br><i>Budget : prévu, réel, reste, dépassement en rouge</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MARIAGE_JOURJ.png" width="400" alt="Mariage : l'horaire du jour J"><br><i>Horaire du jour J</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MARIAGE_MENU.png" width="400" alt="Mariage : le menu Étape déroulé"><br><i>Menu Étape : statuts, navigation, filtres</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MARIAGE_NOUVEAU.png" width="400" alt="Mariage : un nouveau plan déjà rempli des étapes types"><br><i>Nouveau plan : 94 étapes types déjà prêtes</i></td>
	</tr>
</table>

En paramètres : <code>MARIAGE [fichier.MAR] [/PAGE:n] [/EXEMPLE] [/TEST]</code>. <code>/PAGE:n</code> ouvre la page n (0 tableau de bord, 1 mariés, 2 cérémonie, 3 étapes, 4 faire-part, 5 tenues, 6 repas, 7 invités, 8 budget, 9 prestataires, 10 jour J, 11 lune de miel, 12 après) ; <code>/EXEMPLE</code> ouvre le plan d'exemple (fictif : Isabelle Tremblay et Marc-Antoine Gagnon, samedi 19 juin 2027) ; <code>/TEST</code> fait 23 essais sans fenêtre, avec le résultat sur COM1 (dates et jours de la semaine, date et heure en toutes lettres, échéances, pourcentages, montants et totaux du budget en cents, faire-part, écriture puis relecture d'un fichier .MAR identique à l'octet près).

En <b>16 couleurs</b> (<code>SET PMRESOLUTION=640x480x4</code>), la fenêtre n'utilise que les couleurs du VGA :

<img width="640" height="480" alt="OS2-Zero : Mariage en 16 couleurs" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MARIAGE_16COULEURS.png" />

Essai dans QEMU (640 × 480, couleurs directes et 16 couleurs) : <code>/TEST</code> (23 essais réussis), toutes les pages, la promenade dans les étapes au clavier et à la souris, le changement de statut (Espace, boutons, menu Étape ; pastille du sommaire, fraction de la période et progression mises à jour), la fiche d'une étape, une étape ajoutée puis supprimée, un invité et une dépense ajoutés, les cinq modèles et les trois cartes du faire-part, le changement de type de cérémonie, le placement des invités, Enregistrer sous puis relance du programme (plan relu), Exporter le plan (D:\PLAN.TXT), la demande d'enregistrement en quittant et le lancement par l'objet du dossier Loisirs (nouveau plan de 94 étapes). Les boîtes des prestataires, de la lune de miel et de la musique, Copier la page et Exporter le faire-part n'ont pas été essayés.

<img width="640" height="480" alt="Le dossier Loisirs du bureau avec Mariage (icône de deux alliances)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MARIAGE_LOISIRS.png" />

## Loisirs : Cadre de Bloc (APPS/CADBLOC.PAS)


<b>Cadre de Bloc</b> (CADBLOC.EXE, icône de briques de construction) est un logiciel de conception assistée par ordinateur pour <b>assembler des briques de construction en 3D</b>. C'est le portage sur Presentation Manager de <code>LEOCAD.PAS</code> du dépôt <b>CloneDRAW</b>, renommé Cadre de Bloc et rangé dans le dossier <b>Loisirs</b>. Tout le modeleur de la version d'origine est gardé ; seule l'interface (barre de menus, boîtes de dialogue) devient celle d'OS/2 Warp 3. Le programme tient dans un seul fichier source d'environ 10 700 lignes.

<img width="640" height="480" alt="OS2-Zero : Cadre de Bloc, la maison d'exemple en perspective avec le panneau des pièces et la palette de couleurs" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CADBLOC.png" />

<ul>
	<li><b>La fenêtre</b> a la barre de menus d'OS/2 : <b>Fichier</b>, <b>Édition</b>, <b>Affichage</b>, <b>Pièce</b>, <b>Transformer</b>, <b>Étapes</b>, <b>Sous-modèles</b>, <b>Caméra</b>, <b>Aide</b>, avec mnémoniques, raccourcis, coches et articles grisés. Les boîtes de dialogue sont les boîtes grises de PM : messages, saisie, listes, choix d'un fichier (répertoires, lecteurs, type), préférences, raccourcis clavier, pièces utilisées, aide, À propos. La barre d'outils, les onglets des sous-modèles, les vues 3D, le panneau de droite et la barre d'état sont dessinés dans une image en mémoire recopiée par <code>GpiDrawBits</code>.</li>
	<li><b>Fichiers LDraw</b> : lecture et écriture des modèles <b>.LDR</b> et <b>.MPD</b> (sous-modèles <code>0 FILE</code>), lecture des pièces <b>.DAT</b> (lignes de types 1 à 5, BFC, lignes optionnelles, couleurs directes <code>0x2RRGGBB</code>, catégories et mots clefs), méta-commandes de groupes, caméras, pièces cachées et verrouillées ; couleurs de <code>LDCONFIG.LDR</code> (chrome, perle, métal, caoutchouc, translucides). Un .DAT peut s'ouvrir comme modèle.</li>
	<li><b>Rendu 3D logiciel</b> : perspective ou orthogonal, ombrage à deux lumières, arêtes, élimination des faces cachées (BFC), grille, tenons complets, simples ou aucun, mode filaire, <b>une ou quatre vues</b> (dessus, face, côté et perspective).</li>
	<li><b>Édition</b> : sélection (cadre, mode ajout), groupes, verrouillage, insertion avec <b>aimantation sur le réseau de tenons</b>, déplacement et rotation par poignées, alignement, répartition, miroir, tableau, transformation numérique, pivot, couper, copier, coller, annuler et rétablir (12 niveaux), <b>étapes de montage</b> (<code>0 STEP</code>), sous-modèles en onglets, plusieurs documents ouverts.</li>
	<li><b>Panneaux</b> : <b>Pièces</b> (catégories, recherche, miniatures), <b>Propriétés</b> (position, rotation, couleur, étapes, matrice : champs modifiables), <b>Chronologie</b> (étapes et pièces de chacune), palette des couleurs LDraw.</li>
	<li><b>Caméras</b> nommées, champ de vision, <b>animation</b> (images clefs, lecture des étapes, GIF animé).</li>
	<li><b>Exports</b> : image PNG, BMP ou GIF (rendu de qualité : tampon de profondeur, translucidité, ombres, anticrénelage), instructions de montage en HTML par étape, POV-Ray, Wavefront OBJ, 3D Studio, XML d'inventaire BrickLink (export et import), liste des pièces.</li>
	<li><b>Bibliothèque et exemples</b> : un sous-ensemble de pièces (index <code>PARTS.LST</code>), <code>LDCONFIG.LDR</code> et des plans de montage (maison, voiture à sous-modèles, pont, escalier, pyramide, tour...) sont dans <code>C:\CADBLOC</code> (<code>D:\CADBLOC</code> sur le CD en direct) ; lancé sans fichier, le programme s'y place. Les pièces sont aussi cherchées dans le répertoire du modèle ouvert, puis dans une bibliothèque LDraw complète désignée par la variable <code>LDRAWDIR</code>.</li>
	<li><b>Réglages</b> : préférences (<code>CADBLOC.INI</code>), raccourcis clavier modifiables (<code>CADBLOC.KEY</code>), sauvegarde automatique avec récupération (<code>CADBLOC.AUT</code>) ; sur un CD-ROM, ces fichiers vont dans <code>D:\</code>.</li>
	<li><b>Ligne de commande</b> : <code>CADBLOC [fichier.LDR|fichier.MPD|fichier.DAT]</code> ; <code>CADBLOC /TEST</code> fait des essais automatiques sans fenêtre (résultats sur COM1).</li>
</ul>

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CADBLOC_MENU.png" width="400" alt="Cadre de Bloc : le menu Fichier"><br><i>Menu Fichier : ouvrir, enregistrer, exports, pièces utilisées</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CADBLOC_4VUES.png" width="400" alt="Cadre de Bloc : quatre vues"><br><i>Quatre vues : dessus, perspective, face et côté</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CADBLOC_PIECES.png" width="400" alt="Cadre de Bloc : insertion d'une pièce"><br><i>Panneau Pièces : insertion avec aimantation sur les tenons</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CADBLOC_PROPRIETES.png" width="400" alt="Cadre de Bloc : panneau Propriétés"><br><i>Panneau Propriétés : position, rotation, couleur, étapes</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CADBLOC_ETAPES.png" width="400" alt="Cadre de Bloc : chronologie des étapes"><br><i>Chronologie : les étapes de montage et leurs pièces</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CADBLOC_VOITURE.png" width="400" alt="Cadre de Bloc : voiture à sous-modèles"><br><i>Voiture (.MPD) : le modèle principal</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CADBLOC_SOUSMODELE.png" width="400" alt="Cadre de Bloc : sous-modèle roue"><br><i>Onglet du sous-modèle : la roue</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CADBLOC_PONT.png" width="400" alt="Cadre de Bloc : le pont"><br><i>Le plan du pont</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CADBLOC_OUVRIR.png" width="400" alt="Cadre de Bloc : ouvrir un modèle"><br><i>Boîte Ouvrir un modèle de PM (C:\CADBLOC)</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CADBLOC_PREFERENCES.png" width="400" alt="Cadre de Bloc : préférences"><br><i>Préférences : grille, axes, tenons, fond, sauvegarde automatique</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CADBLOC_FOND.png" width="400" alt="Cadre de Bloc : fond noir"><br><i>Fond noir choisi dans les préférences</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CADBLOC_FENETRE.png" width="400" alt="Cadre de Bloc : fenêtre réduite sur le bureau"><br><i>Fenêtre redimensionnée sur le bureau</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CADBLOC_APROPOS.png" width="400" alt="Cadre de Bloc : À propos"><br><i>À propos de Cadre de Bloc</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/LOISIRS_CADBLOC.png" width="400" alt="Le dossier Loisirs avec Cadre de Bloc"><br><i>Le dossier Loisirs du bureau : objet Cadre de Bloc</i></td>
	</tr>
</table>

## Loisirs : Piscine (APPS/PISCINE.PAS)


<b>Piscine</b> (PISCINE.EXE, icône d'une piscine vue de dessus avec son échelle et une bouée) aide à <b>connaître et entretenir une piscine</b>. La fenêtre a le look &amp; feel d'OS/2 Warp 3 : barre de menus avec mnémoniques (<b>Fichier</b>, <b>Édition</b>, <b>Affichage</b>, <b>Entretien</b>, <b>Aide</b>), panneaux à titre gris en relief, cases à cocher et boîtes de dialogue grises. Au centre, une <b>vue aérienne</b> de la piscine ; à droite, la <b>liste des propriétés</b> ; à gauche, l'<b>arbre des entretiens</b> (chlore, pH...) ; en bas, la <b>barre d'état</b> donne la <b>consommation électrique théorique</b> de la pompe de filtration et de la thermopompe. Un seul fichier source, <a href="https://github.com/gladir/OS2-0/blob/main/APPS/PISCINE.PAS">APPS/PISCINE.PAS</a>, compilé par OS2PC.

<img width="640" height="480" alt="OS2-Zero : Piscine, une piscine creusée rectangulaire de 16 x 32 pieds au sel ; la fiche du taux de sel dit combien de sel ajouter" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PISCINE.png" />

<ul>
	<li><b>La vue aérienne</b> est dessinée d'après les propriétés, à l'échelle, dans une image en mémoire (<code>GpiDrawBits</code>) : <b>six formes</b> (ronde, ovale, rectangulaire, en L, en U, haricot), terrasse de dalles grises (creusée), de planches (semi-creusée) ou paroi (hors-terre), margelle, eau de plus en plus foncée vers la partie profonde quand le fond est incliné (en cuvette pour une ronde), toile solaire à demi tirée (bleu-vert à bulles) et son enrouleur, échelle ou marches, écumoire, buses de retour, drain, projecteur, grille de 5 pieds (ou de 1 m), flèche du nord, et l'<b>équipement</b> relié par les tuyaux : pompe (voyant vert si elle est branchée), filtre, thermopompe. Les <b>cotes</b> (diamètre, ou longueur et largeur) et les profondeurs sont écrites sur la vue. Double-clic dans la vue : propriétés de la piscine.</li>
	<li><b>Les propriétés</b> (à droite, par groupes) : nom, <b>type</b> (creusée, hors-terre, semi-creusée), <b>forme</b>, revêtement (toile vinyle, béton, fibre de verre), unités (impériales : pieds, gallons ; métriques : mètres, litres), <b>diamètre</b> si la piscine est ronde, sinon <b>longueur et largeur</b> (et la largeur et la longueur des bras en L et en U), <b>profondeur</b> (4 pieds par défaut), fond incliné et profondeur maximale ; <b>température extérieure</b>, température de l'eau voulue, exposition au soleil, toile solaire, désinfection (chlore, sel par électrolyse, brome) ; pompe de filtration (branchée ou non, puissance en W ou en HP, heures par jour), filtre (sable, cartouche, diatomées), <b>thermopompe</b> (branchée ou non, BTU/h ou kW, COP), éclairage ; tarif de l'électricité (0,1065 $/kWh par défaut) et dates d'ouverture et de fermeture de la saison. Puis les <b>calculs</b> : surface, volume en litres, en gallons US et impériaux, pertes de chaleur, apport solaire, besoin de chauffe, heures de la thermopompe, COP réel, mise en température, évaporation et coût de la saison. Entrée ou double-clic modifie la propriété choisie (liste déroulante, zone de saisie) ; Espace ou un clic sur la case coche une propriété oui/non. Les longueurs s'écrivent <code>24 pi</code>, <code>4'6"</code>, <code>4 pi 6 po</code>, <code>7,3 m</code> ou <code>730 cm</code> ; une température <code>72 F</code> est convertie. Le menu Édition ouvre aussi quatre boîtes groupées (piscine, eau et climat, équipement, électricité et saison).</li>
	<li><b>L'arbre des entretiens</b> (à gauche) a quatre branches : <b>Analyses</b> (chlore libre — ou brome —, pH, alcalinité, dureté calcique, stabilisant, taux de sel avec un électrolyseur), <b>Traitements</b> (choc, algicide), <b>Nettoyage</b> (écumoire, lavage du filtre, aspirateur, brossage, niveau d'eau, ligne d'eau) et <b>Saison</b> (ouverture, fermeture). Chacun a sa fréquence (modifiable), sa date du dernier entretien et sa prochaine échéance, marquée par une pastille : verte (à jour), jaune (aujourd'hui ou demain), rose (dernière mesure hors de la cible), rouge (en retard, avec le nombre de retards sur la branche), grise (hors saison). Sous la vue, la <b>fiche</b> de l'entretien choisi : mesure et verdict, correction, échéance, cible, conseil ; boutons <b>Fait ce jour</b> (F5) et <b>Mesure...</b>.</li>
	<li><b>Analyses de l'eau</b> : Entretien → Saisir une analyse de l'eau prend les valeurs d'une bandelette ou d'une trousse et dit quoi corriger, dans l'ordre conseillé (alcalinité, pH, chlore), avec une <b>quantité théorique</b> de produit calculée d'après le volume d'eau (hypochlorite de calcium 65 % ou chlore liquide 12 %, carbonate ou bisulfate de sodium, bicarbonate, chlorure de calcium, acide cyanurique, sel ; eau à remplacer quand une valeur est trop haute). Ce sont des estimations : le programme rappelle de suivre l'étiquette du produit. Entretien → Échéances (liste triée par date) et Journal (chaque entretien et chaque mesure notés).</li>
	<li><b>Barre d'état</b> : consommation de la filtration (pompe et électrolyseur au sel) et de la thermopompe en kWh par jour et en dollars, total par jour et par mois, coût de la saison, et « Modifié » ou « Enregistré ».</li>
	<li><b>Fichier</b> : une piscine est un fichier texte <b>.PSC</b> (sections <code>[Piscine]</code>, <code>[Eau]</code>, <code>[Equipement]</code>, <code>[Electricite]</code>, <code>[Saison]</code>, <code>[Affichage]</code>, <code>[Entretien]</code>, <code>[Journal]</code> de lignes <code>Cle=Valeur</code>, longueurs en mm). Trois exemples dans <code>C:\PISCINE</code> : <b>HORSTERR.PSC</b> (hors-terre ronde de 24 pieds, thermopompe), <b>CREUSEE.PSC</b> (creusée rectangulaire de 16 x 32 pieds, fond incliné de 3 pi 6 po à 8 pi, au sel) et <b>OVALE.PSC</b> (hors-terre ovale de 15 x 30 pieds, unités métriques, au brome) ; leurs dates d'entretien sont relatives au jour (<code>J-3</code> : il y a 3 jours). Lancée sans fichier, Piscine ouvre <code>PISCINE.PSC</code> s'il existe (sinon une piscine hors-terre ronde de 24 pieds) et se place dans <code>C:\PISCINE</code>. Édition → Copier la fiche met toute la fiche en texte dans le presse-papiers ; Fichier → Exporter la fiche l'écrit dans un fichier .TXT.</li>
</ul>

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PISCINE_OVALE.png" width="400" alt="Piscine : une piscine hors-terre ovale en unités métriques, désinfectée au brome"><br><i>Hors-terre ovale de 15 x 30 pieds, en mètres, au brome</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PISCINE_ENTRETIEN.png" width="400" alt="Piscine : le résultat d'une analyse de l'eau"><br><i>Résultat d'une analyse de l'eau : quoi corriger et combien</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PISCINE_PROPRIETES.png" width="400" alt="Piscine : la boîte Propriétés de la piscine"><br><i>Édition → Propriétés de la piscine</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PISCINE_AIDE.png" width="400" alt="Piscine : l'aide illustrée"><br><i>Aide générale illustrée (F1)</i></td>
	</tr>
</table>

<b>Formules</b> (Aide → Formules utilisées ; toutes sont des ordres de grandeur) :

<table>
	<tr><th>Calcul</th><th>Formule</th></tr>
	<tr><td>Surface, volume</td><td>ronde π D²/4 ; ovale (stade) (L − W) W + π W²/4 ; en L : L W + bras ; en U : L W − (L − 2b)(W − b) ; haricot : intégration numérique ; volume = surface × profondeur moyenne ; 1 gal US = 3,785 L, 1 gal imp. = 4,546 L</td></tr>
	<tr><td>Pertes de chaleur</td><td>surface × U × (T eau − T ext.) × 24 h, U = 15 W/m².°C sans toile, 7,5 avec la toile solaire</td></tr>
	<tr><td>Apport solaire</td><td>surface × 3,0 / 1,8 / 0,6 kWh/m² par jour (plein soleil, mi-ombre, ombragé) ; besoin de chauffe = pertes − apport (au moins 0)</td></tr>
	<tr><td>Thermopompe</td><td>puissance (kW) = BTU/h × 0,000293 ; COP réel = COP × (1 − 0,025 × (26 − T ext.)), borné de 0,35 à 1,2 fois le COP ; arrêt sous 8 °C ; heures = chauffe / puissance (au plus 24 : « insuffisante ») ; kWh = heures × puissance / COP réel ; la pompe tourne au moins aussi longtemps</td></tr>
	<tr><td>Pompe et autres</td><td>kWh = W × heures / 1000 (1 HP = 1066 W consommés) ; électrolyseur 150 W pendant la filtration ; coût = kWh × tarif ; mois = 30 jours</td></tr>
	<tr><td>Doses (V en m³)</td><td>chlore ppm × V / 0,65 g d'hypochlorite 65 % ; pH plus 2,3 g de carbonate de sodium par m³ et par 0,1 ; pH moins 4,5 g de bisulfate ; alcalinité 1,8 g de bicarbonate par m³ et par ppm ; dureté 1,5 g de chlorure de calcium ; stabilisant 1 g ; sel 1 g</td></tr>
</table>

En paramètres : <code>PISCINE [fichier.PSC] [/TEST]</code> (un nom sans chemin est cherché dans <code>C:\PISCINE</code>). <code>/TEST</code> fait 66 essais sans fenêtre, résultats sur COM1 : surfaces et volumes des six formes (ronde de 24 pi × 4 pi : 51 230 L, 13 530 gal US ; rectangle de 16 × 32 pi de 4 à 8 pi : 22 980 gal US), lecture et écriture des longueurs et des températures, consommation de la pompe et de la thermopompe, échéances, doses, écriture puis relecture d'un fichier .PSC et dessin de la vue pour chaque forme et chaque type.

Essai dans QEMU (640 × 480, date du système au 15 juillet 2026 pour que la saison soit ouverte) : <code>PISCINE /TEST</code> (66 essais réussis sur 66), lancement depuis le dossier Loisirs, ouverture des trois exemples (boîte Ouvrir), changement de forme (les six formes), de type, d'unités et de la température extérieure, toile solaire cochée et décochée (consommation de la thermopompe mise à jour dans la barre d'état), une mesure du pH, une analyse complète, Fait ce jour, la fiche d'un entretien, les échéances, l'aide, les formules, les valeurs cibles, À propos, Copier la fiche, Exporter la fiche (fichier relu par <code>TYPE</code>), enregistrement par Ctrl+S (fichier relu) et la question « Voulez-vous enregistrer les modifications ? ».

<img width="640" height="480" alt="Le dossier Loisirs du bureau avec Piscine (icône d'une piscine vue de dessus)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PISCINE_LOISIRS.png" />

