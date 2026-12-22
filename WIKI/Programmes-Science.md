Le dossier **Science** du bureau regroupe les applications scientifiques et éducatives : astronomie, planètes, anatomie, chimie, histoire, mathématiques et météorologie.

**Sur cette page :**

- [Science : Astronomie, Simulateur de planète, Anatomie 3D, Table des éléments et Dessin de chimie (APPS)](#science--astronomie-simulateur-de-planète-anatomie-3d-table-des-éléments-et-dessin-de-chimie-apps)
- [Histoire (APPS/HISTORY.PAS, dossier Science)](#histoire-appshistorypas-dossier-science)
- [Math (APPS/MATH.PAS, dossier Science)](#math-appsmathpas-dossier-science)
- [StormView (APPS/STORMVW.PAS, dossier Science)](#stormview-appsstormvwpas-dossier-science)
- [Statistiques de température (APPS/TEMP.PAS, dossier Science)](#statistiques-de-température-appstemppas-dossier-science)
- [Cartographium (APPS/CARTOGRA.PAS et APPS/CARTPROC.PAS, dossier Science)](#cartographium-appscartograpas-et-appscartprocpas-dossier-science)

## Science : Astronomie, Simulateur de planète, Anatomie 3D, Table des éléments et Dessin de chimie (APPS)


Le dossier <b>Science</b> du bureau contient sept applications graphiques portées vers Presentation Manager, chacune en un seul fichier source du dossier <b>APPS</b> du dépôt :

<table>
	<tr><th>Application</th><th>Source</th><th>Dépôt d'origine</th><th>Contenu</th></tr>
	<tr><td>Astronomie</td><td><code>APPS/ASTRO.PAS</code> (ASTRO.EXE)</td><td>Axtro</td><td>Calendriers (jour julien, rang du jour, Pâques et fêtes mobiles, calendriers grégorien, julien, hébreu, maya…), coordonnées (équatoriales, écliptiques, galactiques, horizontales, géographiques), observation (équation du temps, réfraction, cadran solaire), éphémérides (planètes, étoiles doubles, comètes), phénomènes (phases de la Lune, lever, coucher et passage au méridien, satellites de Jupiter, Mars, Saturne, Uranus, Neptune et Pluton, réduction des observations physiques) ; vues graphiques : calendrier lunaire, système solaire, comètes, Voie lactée, catalogue de 92 planètes et exoplanètes, 88 constellations, 1000 étoiles.</td></tr>
	<tr><td>Simulateur de planète</td><td><code>APPS/SIMUPLAN.PAS</code> (SIMUPLAN.EXE)</td><td>Axtro</td><td>Simulation animée du système solaire : démarrer, pause, recommencer, vitesse ; orbites, noms des astres, ceinture d'astéroïdes, étoiles du fond ; système intérieur ou complet, zoom ; fiche des astres de la simulation.</td></tr>
	<tr><td>Anatomie 3D du système circulatoire</td><td><code>APPS/CS3DA.PAS</code> (CS3DA.EXE, avec <code>HUMAN.C3D</code> et <code>PHYSIO.CFG</code>)</td><td>BIOLOGIE-0</td><td>Modèle 3D du corps humain (artères, veines, capillaires, cœur), animation de la circulation, physiologie (fréquence cardiaque, pression, débit…), électrocardiogramme et courbe de pression.</td></tr>
	<tr><td>Table des éléments</td><td><code>APPS/ELEMENTS.PAS</code> (ELEMENTS.EXE)</td><td>QCHIMIE</td><td>Tableau périodique des 118 éléments (F5) ou liste des éléments (F6), fiche de chaque élément (numéro, symbole, masse, groupe, période, catégorie, état), recherche par nom, symbole ou numéro (F3), couleurs des catégories.</td></tr>
	<tr><td>Dessin de chimie</td><td><code>APPS/CHEMDRAW.PAS</code> (CHEMDRAW.EXE)</td><td>QCHIMIE</td><td>Éditeur de structures chimiques (atomes, liaisons, cycles, flèches, texte), importation et exportation SMILES, MOL, InChI, SVG, BMP, analyse (formule brute, masse, RMN, spectre de masse).</td></tr>
	<tr><td>Histoire</td><td><code>APPS/HISTORY.PAS</code> (HISTORY.EXE)</td><td>gladir.com (Science &gt; Histoire)</td><td>Dictionnaire des dates, Les bases, Annexes (amiraux, vice-rois), recherches historiques, graphiques de comparaison, frise chronologique, tableaux de progression ; décrite plus bas.</td></tr>
	<tr><td>Math</td><td><code>APPS/MATH.PAS</code> (MATH.EXE, avec <code>CALCUL.M</code>, <code>ALGEBRE.M</code> et <code>GRAPHES.NB</code>)</td><td>MATHIX (MATHEMATICA.PAS)</td><td>Carnet de calcul numérique et symbolique (dérivées, intégrales, simplification, développement, équations), graphiques 2D et 3D, palettes ; décrite plus bas.</td></tr>
	<tr><td>StormView</td><td><code>APPS/STORMVW.PAS</code> (STORMVW.EXE, avec ses échantillons dans <code>C:\STORMVW</code>)</td><td>METEOPOLIS (STORMVIEW.PAS)</td><td>Visionneuse de radar météo : séquences d'images, carte, cellules orageuses, suivi, alertes, foudre, animation ; décrite plus bas.</td></tr>
	<tr><td>Statistiques de température</td><td><code>APPS/TEMP.PAS</code> (TEMP.EXE)</td><td>METEOPOLIS (TEMP.PAS et CONVERS.PAS)</td><td>Températures mensuelles de 249 pays, graphiques en colonnes, comparaisons, classements, carte du monde, exportations, conversions ; décrite plus bas.</td></tr>
</table>

<img width="640" height="480" alt="Le dossier Science du bureau" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SCIENCE.png" />

<b>Astronomie</b> utilise au maximum les composants d'OS/2 au lieu de dessiner elle-même ses contrôles, ce qui la rend plus fluide que la version DOS :

<table>
	<tr><th>Élément</th><th>OS/2-0</th></tr>
	<tr><td>Menus</td><td>Barre de menus de PM (Alt + lettre, F10, souris), construite à partir des tables de menus d'origine (le menu Phénomènes, limité à 18 choix dans la version DOS, perdait ses quatre derniers : Réduction Neptune, Réduction Pluton, Constellations et Étoiles ; il en a maintenant 22).</td></tr>
	<tr><td>Saisies</td><td>Boîte de dialogue modale de PM : champ de saisie (<code>WC_ENTRYFIELD</code>, texte proposé sélectionné), boutons <b>OK</b> et <b>Annuler</b> (<code>WC_BUTTON</code>), Entrée et Échap ; la fenêtre principale est désactivée pendant la saisie.</td></tr>
	<tr><td>Messages et questions</td><td><code>WinMessageBox</code> (information, Oui/Non).</td></tr>
	<tr><td>Résultats</td><td>Fenêtre de PM « Résultats » : texte dans la police du système, barres de défilement de PM verticale et horizontale (<code>WC_SCROLLBAR</code>), flèches, Pg préc., Pg suiv., Début, Fin, boutons <b>Enregistrer...</b> (fichier texte) et <b>Fermer</b>.</td></tr>
	<tr><td>Vues graphiques</td><td>Calendrier lunaire, système solaire, comètes, Voie lactée, planètes, constellations et étoiles s'ouvrent chacune dans sa propre fenêtre de PM (barre de titre, menu système) avec de vrais boutons de PM (Mois précédent, &lt; Heure, Jour &gt;&gt;, Fermer…) et, pour les catalogues, une liste de PM avec sa barre de défilement (jusqu'à 1000 étoiles) ; seuls les dessins scientifiques (orbites, figures des constellations, couleur des étoiles) restent dessinés.</td></tr>
	<tr><td>Barre d'outils</td><td>Icônes des sept vues sous la barre de menus (souris).</td></tr>
</table>

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ASTRONOMIE.png" width="400" alt="Astronomie : saisie de la date"><br><i>Saisie (Phases de la Lune)</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ASTRONOMIE_RESULTATS.png" width="400" alt="Astronomie : fenêtre des résultats"><br><i>Fenêtre des résultats (date → jour julien)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ASTRONOMIE_CONSTELLATIONS.png" width="400" alt="Astronomie : constellations"><br><i>Les 88 constellations (liste de PM)</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ASTRONOMIE_SYSTEME.png" width="400" alt="Astronomie : système solaire"><br><i>Système solaire (boutons de PM)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SIMUPLAN.png" width="400" alt="Simulateur de planète"><br><i>Simulateur de planète</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CS3DA.png" width="400" alt="Anatomie 3D du système circulatoire"><br><i>Anatomie 3D du système circulatoire</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ELEMENTS.png" width="400" alt="Table des éléments"><br><i>Table des éléments</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CHEMDRAW.png" width="400" alt="Dessin de chimie"><br><i>Dessin de chimie (aspirine importée en SMILES)</i></td>
	</tr>
</table>

Les cinq programmes partagent une couche d'OS/2 qui remplace l'unité Graph du BGI, Crt et la souris : le dessin va dans une image en mémoire de 640 x 480 en 256 couleurs (palette d'origine et couleurs supplémentaires), montrée par <code>GpiDrawBits</code> et figée pendant qu'un menu ou une autre fenêtre est au premier plan ; la file de messages de PM alimente les boucles d'origine (touches, clics, choix des menus). La barre de menus dessinée par chaque programme est remplacée par celle de PM. Les saisies et les messages de l'Anatomie 3D, de la Table des éléments et du Dessin de chimie passent aussi par les boîtes de dialogue de PM. L'Anatomie 3D lit son modèle <code>HUMAN.C3D</code> et sa physiologie <code>PHYSIO.CFG</code> à côté de son programme ; ils sont copiés sur le CD-ROM et installés avec elle.

Ce travail a corrigé un défaut d'<b>OS2PC</b>, valable pour tous les programmes : une constante réelle déclarée dans une procédure (<code>Const G = 0.01720209895;</code>) était écrite en données sur 8 octets (Double) mais relue selon le type de son littéral (Extended, 10 octets, ou Single) : elle valait NaN ou 0 (la vue des comètes d'Astronomie bouclait sans fin). Elle est maintenant écrite dans le type de son littéral. Une sous-routine locale d'Astronomie qui déclarait un tableau de 1000 étoiles (100 Ko) sur la pile est passée sur le tas.

## Histoire (APPS/HISTORY.PAS, dossier Science)


<b>Histoire</b> (HISTORY.EXE, icône d'un livre ouvert devant un sablier) est un logiciel de référence historique pour le Presentation Manager. Son contenu est celui de la section <b>Science &gt; Histoire</b> du site gladir.com (<a href="https://www.gladir.com/SCIENCE/HISTOIRE/index.htm">accueil</a>, <a href="https://www.gladir.com/SCIENCE/HISTOIRE/dictionnaire-des-dates.htm">dictionnaire des dates</a>), repris en entier : toutes les données et tous les textes sont des constantes Pascal du seul fichier <code>APPS/HISTORY.PAS</code>, sans fichier de données :

<ul>
	<li>le <b>Dictionnaire des dates</b> : 390 événements de 1460 à 2020 (date, emplacement, description), rattachés à un pays, à une grande région et à un siècle pour les calculs ;</li>
	<li>les 11 pages du menu <b>Les bases</b> : Introduction, L'étude des faits et événements historiques, Les sources historiques, La chronologie et périodisation, Les structures et organisations sociales, Les causes et conséquences, Les changements et continuités, Les interactions culturelles et échanges, L'histoire comparée et globale, Les méthodes et rigueur scientifique, L'utilité et les applications ;</li>
	<li>les <b>Annexes</b> : le Dictionnaire des dates, Les meilleurs amiraux de tous les temps (21) et la Référence des vice-rois (150).</li>
</ul>

La fenêtre s'ouvre sur le Dictionnaire des dates : tableau à colonnes triables par un clic sur l'en-tête, filtres Siècle et Région dans des listes déroulantes, aperçu de la ligne choisie et ligne d'état ; Entrée ou un double-clic ouvre la boîte <b>Détails</b> (Précédent, Suivant, Copier, « Que s'est-il passé en... ? »), le bouton droit un menu contextuel.

<img width="640" height="480" alt="OS2-Zero : Histoire, le Dictionnaire des dates" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/HISTORY.png" />

La barre de menus d'OS/2 compte neuf menus :

<ul>
	<li><b>Fichier</b> : exporter la vue en texte, CSV ou HTML (boîte Enregistrer sous), Quitter ;</li>
	<li><b>Édition</b> : Copier (Ctrl+C), Copier tout, Rechercher dans la vue (Ctrl+F), Rechercher le suivant (F3) ;</li>
	<li><b>Les bases</b> : chaque page s'ouvre dans une fenêtre de lecture (titres, texte justifié, puces ; Précédente, Suivante, Sommaire, Rechercher) ; dans l'Introduction, les liens ouvrent les pages ;</li>
	<li><b>Annexes</b> : Dictionnaire des dates, amiraux et vice-rois, chacun en tableau triable et filtrable avec ses détails ;</li>
	<li><b>Recherche</b> : par mot-clé (casse, accents, mots entiers, sources), par période, par lieu ou région, recherche avancée, « Que s'est-il passé en... ? » (événements de l'année et des années voisines, vice-rois en fonction, amiraux vivants), comparer deux périodes, comparer deux régions ou pays, personnage ; les résultats s'ouvrent dans une liste (Détails, Filtrer le tableau, Copier, Exporter) ;</li>
	<li><b>Graphiques</b> : histogrammes par siècle, demi-siècle, quart de siècle ou décennie (aussi empilés par région), <b>comparaison</b> de régions ou de pays, secteurs par région, <b>frise chronologique</b> (zoom, défilement), diagrammes de Gantt des mandats des vice-rois et de la vie des amiraux, courbe cumulative ;</li>
	<li><b>Tableaux</b> : <b>progression dans le temps</b> (nombre, cumul, part, variation par rapport à la période précédente), tableau croisé région × siècle, statistiques, périodes les plus riches, années à plusieurs événements, durée des mandats, longévité des amiraux ;</li>
	<li><b>Fenêtre</b> : jusqu'à 12 vues ouvertes (F6, Maj+F6, Ctrl+F4, Fermer toutes) ;</li>
	<li><b>Aide</b> : Index (F1), Utilisation, Touches, Sources, À propos.</li>
</ul>

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/HISTORY_MENU.png" width="400" alt="Histoire : menu Les bases"><br><i>Le menu Les bases</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/HISTORY_LECTURE.png" width="400" alt="Histoire : page Les sources historiques"><br><i>La page « Les sources historiques »</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/HISTORY_RECHERCHE.png" width="400" alt="Histoire : résultats d'une recherche"><br><i>Recherche par mot-clé « guerre » : 116 résultats</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/HISTORY_DETAILS.png" width="400" alt="Histoire : détails d'un événement"><br><i>Détails de l'événement de 1534 (Nouvelle-France)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/HISTORY_COMPARAISON.png" width="400" alt="Histoire : comparaison de régions"><br><i>Comparaison de régions par siècle</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/HISTORY_FRISE.png" width="400" alt="Histoire : frise chronologique"><br><i>Frise chronologique de 1450 à 2030, un couloir par région</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/HISTORY_PROGRESSION.png" width="400" alt="Histoire : tableau de progression"><br><i>Tableau de progression par siècle</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/HISTORY_GANTT.png" width="400" alt="Histoire : Gantt des vice-rois"><br><i>Mandats des vice-rois (diagramme de Gantt)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/HISTORY_SECTEURS.png" width="400" alt="Histoire : secteurs par région"><br><i>Répartition des événements par région</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/HISTORY_APROPOS.png" width="400" alt="Histoire : À propos"><br><i>Aide : À propos de Histoire</i></td>
	</tr>
</table>

<code>HISTORY /TEST</code> fait 25 essais (données, tris, chaque recherche, tableaux, graphiques, exportation, presse-papiers, fenêtres) et écrit le résultat sur COM1. Un lieu qui nomme deux pays (« Angleterre / France ») compte pour les deux dans les filtres et les comparaisons, et pour le premier seulement dans les secteurs, le tableau croisé et la frise ; les dates de la Référence des vice-rois sont reprises telles que la source les donne.

## Math (APPS/MATH.PAS, dossier Science)


<b>Math</b> (MATH.EXE, icône d'une page de carnet avec le signe d'intégrale et une sinusoïde) est le portage pour le Presentation Manager de <b>MATHEMATICA.PAS</b> du dépôt <b>MATHIX</b>, un clone de Mathematica écrit en Free Pascal (unités Graph et Crt, menus dessinés à la main). Le programme est renommé <b>Math</b> ; tout le noyau de calcul est conservé dans le seul fichier <code>APPS/MATH.PAS</code> et donne les mêmes résultats que la version d'origine :

<ul>
	<li><b>Carnet</b> de cellules : on tape une expression dans une cellule d'entrée, <b>Maj+Entrée</b> (ou Entrée du pavé numérique) l'évalue ; la cellule prend le numéro <code>In[n]</code> et le résultat s'affiche dans <code>Out[n]</code>. Cellules de texte, de graphique et de message ; couper, copier et coller par le presse-papiers de PM.</li>
	<li><b>Langage</b> inspiré du Wolfram Language : opérateurs transformés en formes pleines (<code>Plus</code>, <code>Times</code>, <code>Power</code>...), listes <code>{a, b}</code>, comparaisons, logique, règles <code>-&gt;</code> et <code>:&gt;</code>, <code>/.</code> et <code>//.</code>, affectations <code>x = y</code> et fonctions <code>f[x_] := ...</code>.</li>
	<li><b>Calcul</b> : entiers exacts de 32 bits et réels en double précision, fonctions élémentaires, <code>Factorial</code>, <code>GCD</code>, <code>LCM</code>, <code>Mod</code>, <code>PrimeQ</code> ; listes (<code>Range</code>, <code>Table</code>, <code>Sum</code>, <code>Product</code>, <code>Map</code>, <code>Apply</code>...).</li>
	<li><b>Symbolique</b> : <code>D</code> (dérivées), <code>Integrate</code> (primitives des polynômes, de Sin, Cos, Exp, Log ; intégrale définie par la méthode de Simpson), <code>Simplify</code>, <code>Expand</code>, <code>Solve</code> (équation linéaire), remplacements avec motifs.</li>
	<li><b>Graphiques</b> : <code>Plot</code> (une ou plusieurs courbes), <code>ListPlot</code>, <code>ParametricPlot</code>, <code>Plot3D</code> (fil de fer) et <code>ContourPlot</code> (carte de 8 couleurs), dessinés dans le carnet ; boîtes du menu Graphiques qui insèrent et évaluent la commande.</li>
	<li><b>Palettes</b> (mathématiques de base, symboles grecs et constantes, calcul, algèbre) : un bouton insère un modèle à la position du curseur.</li>
	<li><b>Fichiers</b> : carnets <code>.NB</code>, scripts <code>.M</code> et <code>.WL</code> (Importer, Exporter), conteneurs <code>.MX</code> et <code>.CDF</code>, <code>.WXF</code>, archives <code>.NBP</code>, définitions <code>.WDX</code>. Trois exemples sont copiés sur le disque, dans le répertoire <code>C:\MATH</code> : <code>CALCUL.M</code> (arithmétique, listes, variables), <code>ALGEBRE.M</code> (développement, dérivées, intégrales, Solve) et <code>GRAPHES.NB</code> (les cinq sortes de graphiques).</li>
</ul>

Pour OS/2, la barre de menus d'OS/2 reprend les huit menus d'origine (Fichier, Édition, Insertion, Évaluation, Graphiques, Palettes, Fenêtre, Aide) avec mnémoniques et raccourcis ; les boîtes Ouvrir, Enregistrer sous, Importer, Exporter, les boîtes des graphiques, l'aide et À propos sont des boîtes de dialogue grises d'OS/2 ; le carnet est dessiné dans une image en mémoire recopiée par <code>GpiDrawBits</code>, avec une barre d'état et une barre de défilement d'OS/2. Les fonctions laissées vides par la version d'origine sont réalisées (presse-papiers, supprimer la cellule courante, évaluer tout le carnet, effacer les sorties, abandonner un calcul). Les longs calculs rendent la main au bureau toutes les 100 ms et s'abandonnent par Échap ; un débordement de virgule flottante devient un message <code>$Failed</code> au lieu d'arrêter le programme. Un défaut de la version d'origine est corrigé : <code>Integrate</code> d'un produit de plusieurs facteurs en x (<code>x*x</code>, <code>3*x*x</code>) se rappelait sans fin et bloquait le programme ; les puissances de x sont maintenant additionnées, et un produit non géré (<code>x*Sin[x]</code>) donne <code>$Failed</code>. Les limites de la version d'origine restent : entiers de 32 bits (<code>Factorial</code> jusqu'à 12!), résultats symboliques peu simplifiés.

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MATH.png" width="400" alt="Math : le carnet CALCUL.M évalué"><br><i>Le carnet d'exemple CALCUL.M évalué</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MATH_MENU.png" width="400" alt="Math : menu d'OS/2"><br><i>Barre de menus d'OS/2</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MATH_PLOT.png" width="400" alt="Math : Plot"><br><i>Graphique Plot dans le carnet</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MATH_GRAPHES.png" width="400" alt="Math : Plot3D et ContourPlot"><br><i>GRAPHES.NB : Plot3D et ContourPlot</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MATH_PALETTE.png" width="400" alt="Math : palette"><br><i>La palette Calcul (un bouton insère un modèle)</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MATH_CONTOUR.png" width="400" alt="Math : boîte ContourPlot"><br><i>Boîte du menu Graphiques (ContourPlot)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MATH_OUVRIR.png" width="400" alt="Math : Ouvrir"><br><i>Boîte Ouvrir d'OS/2</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MATH_AIDE.png" width="400" alt="Math : aide"><br><i>Aide en ligne</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MATH_APROPOS.png" width="400" alt="Math : À propos"><br><i>Aide : À propos de Math</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SCIENCE7.png" width="400" alt="Le dossier Science avec Math"><br><i>Le dossier Science avec Histoire et Math</i></td>
	</tr>
</table>

<code>MATH /TEST</code> évalue une série d'expressions (arithmétique, listes, dérivées, intégrales, Expand, Solve, règles, graphiques, débordements), enregistre et relit le carnet dans chaque format, et écrit le résultat sur COM1.

## StormView (APPS/STORMVW.PAS, dossier Science)


<b>StormView</b> (STORMVW.EXE, icône d'un écran de radar rond avec un orage en couleurs) est le portage pour le Presentation Manager de <b>STORMVIEW.PAS</b> du dépôt <b>METEOPOLIS</b>, une visionneuse de radar météo écrite pour Turbo Pascal 7 et Free Pascal (unités Graph, Crt et Dos, souris par l'interruption 33h, menus et boîtes dessinés par le programme). Les données, la lecture des fichiers, les calculs, les dessins de la carte et des panneaux et toutes les commandes sont conservés dans le seul fichier <code>APPS/STORMVW.PAS</code> :

<ul>
	<li><b>Séquences</b> d'au plus 24 images radar sur une grille d'au plus 120 × 80 cases (2 dBZ par niveau) : fichiers <code>.SVR</code> (source, produit, boîte géographique, lieux, stations, foudre, alertes avec polygone, images), grilles ESRI ASCII <code>.ASC</code> (réduites au besoin) et listes <code>.LST</code> de grilles ; un balayage polaire est converti en grille.</li>
	<li><b>Carte</b> en projection équirectangulaire : contours, villes, grille de latitudes et longitudes, échelle, zoom et déplacement à la souris ; légende des dBZ, vue d'ensemble, état du lieu choisi, conditions des stations, alertes actives.</li>
	<li><b>Cellules orageuses</b> (zones connexes d'au moins 40 dBZ), <b>suivi</b> d'une cellule d'image en image avec vitesse, cap, trajectoire prévue à +1 h et +2 h et heure d'arrivée sur le lieu ; <b>mesure</b> de distance et de cap ; <b>animation</b> (lecture, boucle, image par image, ligne du temps).</li>
	<li><b>Sources</b> : MRMS (NOAA), NEXRAD niveau II, NOAA nowCOAST, HRRR, RainViewer, ECCC GeoMet (informations et adresse de chaque source) ; exportation de la séquence en <code>.SVR</code>.</li>
</ul>

Pour OS/2, la barre de menus d'OS/2 (Fichier, Source, Couches, Animation, Outils, Aide) remplace les menus dessinés, avec mnémoniques, raccourcis, coches et choix grisés ; un menu contextuel s'ouvre sur la carte (bouton 2). La barre d'outils, la ligne du temps et la barre d'état sont grises, en relief ; la carte et les panneaux gardent le fond noir du radar. Les boîtes Ouvrir, Exporter, Informations, Légende, Formats, Source, Aide et À propos sont des boîtes de dialogue grises d'OS/2. L'écran est dessiné dans une image en mémoire recopiée par <code>GpiDrawBits</code>, et l'animation avance à la minuterie de PM au lieu d'une boucle avec Delay. Les échantillons (Oklahoma, KTLX, Texas, Floride, Grands Lacs, Québec et quatre grilles ASCII du Québec) sont copiés dans <code>C:\STORMVW</code> ; lancé sans fichier, StormView ouvre <code>OKLAHOMA.SVR</code>. <code>STORMVW /TEST</code> lit tous les échantillons, cherche les cellules, suit une cellule, mesure, exporte puis relit la séquence, dessine l'écran et écrit le résultat sur COM1.

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/STORMVW.png" width="400" alt="StormView : orages en Oklahoma"><br><i>Séquence OKLAHOMA.SVR : orages, lieux, stations et alerte</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/STORMVW_SOURCE.png" width="400" alt="StormView : menu Source"><br><i>Menu Source d'OS/2 pendant l'animation</i></td>
	</tr>
</table>

## Statistiques de température (APPS/TEMP.PAS, dossier Science)


<b>Statistiques de température</b> (TEMP.EXE, icône d'un graphique en colonnes du froid au chaud à côté d'un thermomètre) est une application du Presentation Manager construite sur <b>TEMP.PAS</b> du dépôt <b>METEOPOLIS</b>, une commande qui affichait les températures mensuelles d'un pays ou d'une capitale à l'écran, en SQL ou en XML ; le menu <b>Outils</b> reprend les conversions de <b>CONVERS.PAS</b> du même dépôt. Tout est dans le seul fichier <code>APPS/TEMP.PAS</code>, données comprises : les 249 pays et territoires de l'original (nom, capitale, position, superficie, 12 moyennes, 12 minimums et 12 maximums mensuels) sont des tableaux constants du source.

<ul>
	<li><b>Fenêtre</b> : barre d'outils (vues, unités °C, °F, K, pays précédent et suivant), liste des pays avec une zone de recherche (les lettres tapées filtrent la liste, sans tenir compte des accents ni de la casse ; le nom de la capitale marche aussi), en-tête du pays (capitale, coordonnées, superficie, moyenne annuelle, régime thermique, mois le plus chaud et le plus froid), barre d'état ; le survol d'une colonne ou d'une case donne ses valeurs.</li>
	<li><b>Vues</b> : <b>Moyennes</b> (graphique en colonnes coloré selon la température, valeurs, moyenne annuelle en pointillé), <b>Min-Max</b> (minimums, moyennes et maximums groupés par mois), <b>Tableau</b> (minimum, moyenne, maximum, écart et écart à l'année de chaque mois, ligne de l'année, saisons selon l'hémisphère), <b>Comparer</b> (jusqu'à quatre pays), <b>Classement</b> (les 249 pays selon la moyenne annuelle, le mois le plus chaud ou le plus froid, l'amplitude, le maximum ou le minimum absolu) et <b>Monde</b> (carte des capitales colorées selon la moyenne annuelle, un clic choisit le pays, et histogramme par tranches de 5 °C).</li>
	<li><b>Menus</b> d'OS/2 : Fichier (exporter le pays, tous les pays ou le classement en texte, CSV, SQL, XML ou HTML par une boîte Enregistrer sous), Édition (copier la vue ou le tableau CSV, rechercher), Affichage (vues, unités, valeurs, quadrillage, moyenne), Analyse (fiche du pays, comparer des pays, critères de classement, statistiques mondiales), Outils et Aide ; menu contextuel par le bouton 2.</li>
	<li><b>Outils</b> : boîte <b>Conversion de températures</b> (Ctrl+T) qui convertit en direct entre Celsius, Fahrenheit, Kelvin, Rankine, Réaumur, Newton, Delisle et Rømer, table de conversion de -40 à 100 °C avec le zéro absolu, et formules. CONVERS.PAS prenait 273,16 et 491,69 ; les valeurs exactes 273,15 et 491,67 sont employées.</li>
	<li><b>Ligne de commande</b> de l'original conservée : <code>TEMP Canada /SQL</code>, <code>TEMP Ottawa /XML</code>, <code>TEMP Yaounde /TEXTE</code> écrivent la sortie d'origine sans ouvrir de fenêtre (l'étiquette XML de novembre, mal fermée dans l'original, est corrigée) ; <code>TEMP /CONV:37,5,C</code> et la syntaxe de CONVERS.PAS (<code>TEMP /CONV celcius TO fahrenheit 100</code>) convertissent ; <code>TEMP pays</code> ouvre la fenêtre sur ce pays, plusieurs pays ouvrent la comparaison, <code>/F</code>, <code>/K</code> et <code>/TABLEAU</code>, <code>/MONDE</code>... choisissent l'unité et la vue de départ.</li>
</ul>

Les données sont celles de la source, sans retouche : pour 90 mois, la moyenne de la capitale sort de l'intervalle minimum-maximum du pays (la fiche Aide → Sources l'explique). <code>TEMP /TEST</code> vérifie les données, la recherche, le filtre, les statistiques, les unités, les conversions, le classement, le dessin des six vues dans les trois unités, les sorties SQL, XML et texte de l'original, les exportations et la navigation, et écrit le résultat sur COM1 (12 essais).

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TEMP.png" width="400" alt="Statistiques de température : moyennes du Brésil"><br><i>Moyennes mensuelles du Brésil</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TEMP_TABLEAU.png" width="400" alt="Statistiques de température : tableau"><br><i>Tableau mensuel et saisons de l'hémisphère sud</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TEMP_COMPARER.png" width="400" alt="Statistiques de température : comparaison"><br><i>Comparaison de quatre pays</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TEMP_MONDE.png" width="400" alt="Statistiques de température : monde"><br><i>Carte des capitales et histogramme mondial</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TEMP_CONVERSION.png" width="400" alt="Statistiques de température : conversion"><br><i>Outils → Conversion de températures</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SCIENCE8.png" width="400" alt="Le dossier Science avec StormView et Statistiques de température"><br><i>Le dossier Science avec StormView et Statistiques de température</i></td>
	</tr>
</table>

## Cartographium (APPS/CARTOGRA.PAS et APPS/CARTPROC.PAS, dossier Science)


<b>Cartographium</b> est le système d'information géographique (SIG) d'OS2-Zero, rangé dans le dossier <b>Science</b>. C'est le portage des programmes <code>QGIS.PAS</code> et <code>QGIS_PROCESS.PAS</code> du dépôt <b>GEO-COMMANDER</b>, renommés : <b>CARTOGRA.EXE</b> (l'application de Presentation Manager, environ 10 200 lignes) et <b>CARTPROC.EXE</b> (« Cartographium - traitements », le moteur de traitement en mode console, environ 31 100 lignes). Toutes les fonctions d'origine sont gardées ; l'interface dessinée à la main en VGA devient celle d'OS/2 Warp 3. Les cartes d'exemple sont dans un dossier : <code>C:\CARTOGRA</code> (<code>D:\CARTOGRA</code> sur le CD en direct).

<img width="640" height="480" alt="OS2-Zero : Cartographium, la carte de la province de Québec" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CARTOGRA_QUEBEC.png" />

<ul>
	<li><b>La fenêtre</b> : barre de menus d'OS/2 <b>Projet</b>, <b>Édition</b>, <b>Vue</b>, <b>Couche</b>, <b>Réglages</b>, <b>Extensions</b>, <b>Vecteur</b>, <b>Raster</b>, <b>Traitement</b>, <b>Aide</b> ; barre d'outils de 16 boutons dessinés en GPI (nouveau, ouvrir, enregistrer, déplacer, zoom avant et arrière, identifier, sélectionner, mesurer, zoom sur tout, sur la couche, sur la sélection, zoom précédent et suivant, table d'attributs, boîte à outils de traitement) ; <b>panneau des couches</b> (case de visibilité, symbole, nom ; clic = couche active, double clic = propriétés, bouton 2 = menu contextuel : zoom, table, propriétés, monter, descendre, couleur, supprimer) ; <b>canevas de la carte</b> (glisser = déplacer, molette = zoom, rectangle = zoom ou sélection ; étiquettes et barre d'échelle) ; barre d'état sur deux lignes (message, coordonnées sous la souris, échelle, SCR EPSG du projet, projet modifié, rendu en cours).</li>
	<li><b>Sans geler le bureau</b> : un fil d'exécution fait le rendu de la carte, la lecture des projets et des couches et l'exportation d'une image ; un rendu en cours est abandonné dès que la vue change.</li>
	<li><b>Formats lus</b> : GeoJSON (<code>.GJS</code>, <code>.GEOJSON</code>, <code>.JSON</code>), Shapefile (<code>.SHP</code> + <code>.DBF</code> + <code>.PRJ</code>), texte délimité (<code>.CSV</code>, <code>.TXT</code>, <code>.TSV</code> : colonnes X/Y, lon/lat, degrés-minutes-secondes ou WKT), grilles ESRI ASCII (<code>.ASC</code>) et projets <b>.QGS</b> (format XML de QGIS 3.34 : arbre des couches, étendue, SCR, couleurs). <b>Écrits</b> : GeoJSON, projet .QGS, DXF (R12), PNG et BMP. Les textes UTF-8 ou Latin-1 sont convertis dans la page de codes 850. Reprojection à la volée entre EPSG:4326 et EPSG:3857.</li>
	<li><b>Outils de la carte</b> : <b>identification</b> d'une entité (attributs, géométrie, coordonnées), <b>sélection</b> (clic ou rectangle), <b>mesure</b> des distances, <b>table d'attributs</b> (filtre, tri, sélection, zoom sur la sélection), propriétés et couleur de chaque couche, signets de zoom.</li>
	<li><b>Traitement</b> : les menus <b>Vecteur</b>, <b>Raster</b> et <b>Traitement</b> (boîte à outils avec filtre) lancent <code>CARTPROC.EXE</code> avec les mêmes arguments que qgis_process (<code>list</code>, <code>help ID</code>, <code>run ID --PARAM=valeur...</code>) ; la sortie est recueillie sans figer le bureau et les couches produites sont ajoutées au projet (historique et journal du dernier algorithme).</li>
	<li><b>Cartes d'exemple</b> : 48 projets .QGS avec leurs couches .GJS en noms 8.3 (monde, continents, océans, Arctique en projection polaire, Canada, provinces, Québec et ses régions, Abitibi, métro de Montréal, rues du quartier Sainte-Dorothée de Laval, voies ferrées, mines...) ; <b>Projet → Cartes d'exemple</b> en donne la liste avec leur titre ; <code>SOURCES.TXT</code> indique l'origine et la licence de chaque carte. Lancé sans fichier, le programme se place dans ce dossier.</li>
	<li><b>Ligne de commande</b> (comme QGIS) : <code>CARTOGRA [options] [fichiers]</code> avec <code>--project</code>, <code>--snapshot</code> (avec <code>--width</code>, <code>--height</code>, <code>--extent</code>) et <code>--dxf-export</code> qui travaillent sans fenêtre, <code>--code</code> et <code>--python</code> (lancent <code>C:\PYTHON3.EXE</code>), etc. ; <code>/TEST</code> : essais sans fenêtre, résultats sur COM1 (lecture de cartes, projections, écriture GeoJSON, DXF et BMP).</li>
</ul>

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CARTOGRA.png" width="400" alt="Cartographium : la carte du monde"><br><i>Carte du monde (EPSG:4326)</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CARTOGRA_MENU.png" width="400" alt="Cartographium : le menu Couche"><br><i>Menu Couche : ajouter, supprimer, ordre, couleur, propriétés</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CARTOGRA_METRO.png" width="400" alt="Cartographium : le métro de Montréal"><br><i>Le métro de Montréal : lignes et stations</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CARTOGRA_RUES.png" width="400" alt="Cartographium : rues de Sainte-Dorothée"><br><i>Rues du quartier Sainte-Dorothée (Laval) à 1:7 370</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CARTOGRA_IDENT.png" width="400" alt="Cartographium : identification d'une station"><br><i>Résultat de l'identification d'une station</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CARTOGRA_TABLE.png" width="400" alt="Cartographium : table d'attributs"><br><i>Table d'attributs des stations avec sélection</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CARTOGRA_MESURE.png" width="400" alt="Cartographium : mesure d'une distance"><br><i>Mesure d'une distance en quatre points</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CARTOGRA_TRAITEMENT.png" width="400" alt="Cartographium : résultat d'un tampon"><br><i>Traitement : tampon (Buffer) calculé par CARTPROC et ajouté au projet</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CARTOGRA_EXEMPLES.png" width="400" alt="Cartographium : cartes d'exemple"><br><i>Projet → Cartes d'exemple (48 projets de C:\CARTOGRA)</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CARTOGRA_APROPOS.png" width="400" alt="Cartographium : À propos"><br><i>À propos de Cartographium</i></td>
	</tr>
</table>

### CARTPROC.EXE : le moteur de traitement


<b>CARTPROC.EXE</b> (« Cartographium - traitements ») est le portage de <code>QGIS_PROCESS.PAS</code> : un programme en mode console qui exécute les <b>169 algorithmes</b> natifs, GDAL et QGIS (tampons, découpages, unions, dissolutions, centroïdes, reprojections, interpolation, rasters, statistiques zonales, distances ellipsoïdales...) sur les couches GeoJSON (<code>.GJS</code>), Shapefile, GeoPackage, KML/KMZ, GML, CSV, grilles ASCII et GeoTIFF. Il se pilote comme qgis_process : <code>CARTPROC list</code>, <code>CARTPROC help native:buffer</code>, <code>CARTPROC run native:buffer --INPUT=C:\CARTOGRA\AFRIQU02.GJS --DISTANCE=0.5 --OUTPUT=C:\TAMPON.GJS</code>, avec <code>--json</code> pour une sortie JSON et <code>-</code> pour lire les paramètres en JSON sur l'entrée standard (utile au-delà des 255 caractères d'une ligne de commande : <code>CARTPROC run ALGO - &lt; PARAMS.JSN</code>). Si le dossier de sortie n'est pas inscriptible (CD-ROM), le résultat va dans le dossier courant ou dans <code>C:\</code>, avec une note. L'aide est en français (<code>CARTPROC /?</code>). Les résultats ont été comparés, sur 100 commandes, à ceux du programme d'origine compilé sous Linux : sortie et fichiers identiques, aux derniers chiffres des nombres réels près.

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CARTPROC_LIST.png" width="400" alt="CARTPROC list : liste des algorithmes"><br><i><code>CARTPROC list | MORE</code> : les algorithmes du fournisseur Cartographium (natif)</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CARTPROC_RUN.png" width="400" alt="CARTPROC : distance Montréal-Paris en JSON"><br><i><code>CARTPROC --version</code>, puis la distance Montréal-Paris en JSON (5 505,6 km)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SCIENCE_CARTOGRA.png" width="400" alt="Le dossier Science avec Cartographium"><br><i>Le dossier Science du bureau : objet Cartographium</i></td>
	</tr>
</table>

### Cartes d'exemple : CD d'installation seulement (nouveau)

<b>Nouveau.</b> Les cartes d'exemple (48 projets .QGS, 205 couches .GJS, <code>SEPTILES.CSV</code>, <code>SOURCES.TXT</code> : 11 Mo) ne sont plus sur le CD-ROM en direct. Elles sont emballées dans <b>CARTOGRA.PAK</b> (2,6 Mo, archive PAK compressée par <code>MKPAK /Z</code>), placé seulement sur le <b>CD-ROM d'installation</b> : l'installation le déplie dans <b>C:\CARTOGRA</b> du disque dur (voir [Installation](Installation#cartes-de-cartographium-dans-cartograpak-nouveau)). Le CD-ROM en direct est plus léger de 11,2 Mo et le CD-ROM d'installation de 8,5 Mo.

<ul>
	<li><b>Système installé</b> : rien ne change ; lancé sans fichier, Cartographium se place dans <code>C:\CARTOGRA</code>, et <b>Projet → Cartes d'exemple</b> donne les 48 projets.</li>
	<li><b>CD-ROM en direct</b> (pas de répertoire CARTOGRA) : Cartographium démarre sur une carte vide, la barre d'état dit « Prêt - cartes d'exemple absentes (CD en direct) », la boîte <b>Ouvrir</b> part du répertoire de travail, et <b>Projet → Cartes d'exemple</b> explique, au lieu de « Le dossier des cartes ... est introuvable » : « Les cartes d'exemple ne sont pas sur le CD en direct : elles sont installées avec OS2-Zero (CD-ROM d'installation) dans C:\CARTOGRA. Projet → Ouvrir lit vos propres projets .QGS et couches GeoJSON. » L'aide (F1) le rappelle aussi. Cartographium ne parle que le français : le message n'existe qu'en français.</li>
	<li><b>CARTPROC</b> : son aide dit maintenant que les cartes sont installées dans <code>C:\CARTOGRA</code> (CARTOGRA.PAK du CD-ROM d'installation), et non plus dans le dossier <code>\CARTOGRA</code> du CD-ROM.</li>
</ul>

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CARTOGRA_SANSCARTES.png" width="400" alt="Cartographium sur le CD en direct : Projet → Cartes d'exemple explique où sont les cartes"><br><i>CD-ROM en direct : Projet → Cartes d'exemple</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CARTOGRA_INSTALLE.png" width="400" alt="Cartographium sur le disque dur installé : C:\CARTOGRA\CANADA.QGS"><br><i>Disque dur installé : <code>C:\CARTOGRA\CANADA.QGS</code>, déplié de CARTOGRA.PAK</i></td>
	</tr>
</table>

Essais dans QEMU : sur un CD-ROM en direct d'essai sans répertoire CARTOGRA, Cartographium démarre, Projet → Cartes d'exemple affiche le message ci-dessus et la boîte Ouvrir s'ouvre sur <code>C:\</code> ; après une installation faite à partir d'un CD-ROM d'installation d'essai avec CARTOGRA.PAK, <code>C:\CARTOGRA</code> contient les 255 fichiers identiques aux originaux et <code>CARTOGRA.EXE C:\CARTOGRA\CANADA.QGS</code> ouvre la carte du Canada.

