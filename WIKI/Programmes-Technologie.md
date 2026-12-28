Le dossier **Technologie** du bureau regroupe des outils d'ingénierie portés des dépôts de l'auteur : soufflerie aérodynamique, hydratation du ciment, balistique, simulation multiphysique, conception d'aéronefs et matériaux, ainsi qu'un calendrier agricole.

**Sur cette page :**

- [Technologie : Soufflerie (AVIONIX) et VCCTL (CIMENT-0)](#technologie--soufflerie-avionix-et-vcctl-ciment-0)
- [Technologie (suite) : CHAIRGUN, COMSOL, OpenVSP et CEMGEMS](#technologie-suite--chairgun-comsol-openvsp-et-cemgems)
- [Calendrier agricole (CALAGRIC.PAS) (nouveau, demande 337)](#calendrier-agricole-calagricpas-nouveau-demande-337)

## Technologie : Soufflerie (AVIONIX) et VCCTL (CIMENT-0)


Le dossier <b>Technologie</b> du bureau, placé juste après le dossier <b>Science</b> (créé s'il contient au moins un de ses programmes), regroupe des simulateurs d'ingénierie venus d'autres dépôts de l'auteur, chacun porté en un seul fichier source compilé par OS2PC, avec les menus, les boîtes de dialogue et l'apparence d'OS/2 Warp 3 :

<img width="640" height="480" alt="OS2-Zero : le dossier Technologie du bureau" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TECHNOLOGIE.png" />

<ul>
	<li><b>Soufflerie</b> (SOUFFLE.EXE, icône d'un profil d'aile dans des lignes de courant) : soufflerie aérodynamique en deux dimensions.</li>
	<li><b>VCCTL - Ciment et béton</b> (VCCTL.EXE, icône d'un cube de voxels) : laboratoire virtuel d'essais du ciment et du béton.</li>
</ul>

<b>La Soufflerie (APPS/SOUFFLE.PAS)</b> reprend SOUFFLE.PAS du dépôt <b>AVIONIX</b> (Turbo Pascal 7 et Free Pascal, unités Graph et Crt, menus dessinés par le programme). Un profil d'aile est lu dans un fichier <b>.PRO</b> (sections <code>$nom</code>, <code>$coord</code>, <code>$endcoord</code>) ou calculé (NACA 0012 par défaut) ; il est tourné de l'angle d'attaque et placé dans la veine d'air, où 220 particules avancent à la vitesse du vent et sont déviées le long du contour, avec une traînée de 10 positions. Les calculs et toutes les fonctions de l'original sont gardés ; pour OS/2 :

<ul>
	<li>barre de menus d'OS/2 : <b>Fichier</b> (Ouvrir un profil .PRO, Profil par défaut, Recharger, Quitter), <b>Profil</b> (Information, AoA +1°, AoA -1°, AoA = 0), <b>Simulation</b> (Démarrer, Arrêter, Réinitialiser, Vent +, Vent -), <b>Affichage</b> (Profil, Corde, Grille, Particules, Traînées, Indicateur de pression, cochés) et <b>Aide</b> (Touches, À propos), avec des choix grisés quand ils sont sans effet ;</li>
	<li>veine d'air dessinée dans une image en mémoire recopiée par GpiDrawBits, simulation à la minuterie (40 ms) suspendue pendant les menus et les boîtes, ligne d'état (profil, angle d'attaque, vent, état) ;</li>
	<li>boîte grise <b>Ouvrir un profil .PRO</b> (répertoires, fichiers avec leur taille), boîtes Information, Touches et À propos ; les six profils Eppler du dépôt (EPP168 à EPP180) sont copiés sur le disque, dans le répertoire <code>C:\SOUFFLE</code> ;</li>
	<li>les touches de la version DOS (F1, F2, F3, F5, F6, Espace, + et -, 0, Pg.préc. et Pg.suiv.) et Ctrl+O ; <code>SOUFFLE fichier.PRO</code> ouvre un profil, <code>SOUFFLE /TEST</code> fait dix essais (lecture des .PRO, polygone, particules, angles extrêmes) et écrit le résultat sur COM1 ;</li>
	<li>le profil par défaut est un vrai NACA 0012 (12 % d'épaisseur) : l'original multipliait par 50 au lieu de 500.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : la Soufflerie avec le profil Eppler 174" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SOUFFLE.png" />

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SOUFFLE_MENU.png" width="400" alt="Soufflerie : menu Affichage"><br><i>Le menu Affichage et ses coches</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SOUFFLE_OUVRIR.png" width="400" alt="Soufflerie : Ouvrir un profil .PRO"><br><i>La boîte Ouvrir un profil .PRO avec les profils Eppler</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SOUFFLE_GRILLE.png" width="400" alt="Soufflerie : grille et indicateur de pression"><br><i>Grille et indicateur de pression, angle d'attaque de 6°</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SOUFFLE_INFO.png" width="400" alt="Soufflerie : Information du profil"><br><i>La boîte Information du profil NACA 0012</i></td>
	</tr>
</table>

<b>VCCTL (APPS/VCCTL.PAS)</b> reprend VCCTL.PAS du dépôt <b>CIMENT-0</b>, clone du <i>Virtual Cement and Concrete Testing Laboratory</i> : choix des matériaux (ciment Portland, cendres volantes, laitier, calcaire, fumée de silice, granulats), calcul de Bogue, formulation (rapport E/L, proportions du béton), génération d'une microstructure 3D en voxels, hydratation par automate cellulaire (cinétique des phases, température, calibrage), puis propriétés : porosité, percolation, distribution des pores, modules élastiques, résistance à la compression, conductivité et diffusivité, zone de transition autour des granulats. Toutes les fonctions sont gardées, ainsi que les fichiers VCT, MIC, CSV et BMP ; pour OS/2 :

<ul>
	<li>barre de menus d'OS/2 construite par WinCreateMenu : <b>Fichier</b>, <b>Matériaux</b>, <b>Mélange</b>, <b>Hydratation</b>, <b>Propriétés</b>, <b>Vue</b> (coupes XY, XZ, YZ, vue 3D), <b>Outils</b> (Calculateur de Bogue...) et <b>Aide</b>, avec mnémoniques, coches et choix grisés ; barre d'outils, vue de la microstructure et panneau Informations (état, temps, degré d'hydratation, chaleur, porosité, phases en % du volume) ;</li>
	<li>messages, confirmations et saisies dans des boîtes natives de PM, boîtes de paramètres, listes et graphiques dessinés dans le style d'OS/2 ;</li>
	<li>les longs calculs (génération, hydratation, percolation, pores, conductivité) rendent la main au bureau toutes les 50 ms : on peut réduire VCCTL et travailler ailleurs pendant qu'il calcule ; Échap interrompt le calcul ;</li>
	<li>les grilles de voxels (jusqu'à 100 × 100 × 100) sont allouées par DosAllocMem ; les calculs de virgule flottante sont protégés contre les débordements (mot de contrôle x87 d'OS2PC) ;</li>
	<li>cinq projets d'exemple (EXEMPLE, CENDRES, LAITIER, SCELLE, ZTI .VCT) sont copiés sur le disque, dans le répertoire <code>C:\VCCTL</code> ; <code>VCCTL /B projet.VCT resultats.CSV</code> calcule sans fenêtre (mode lot) et <code>VCCTL /TEST</code> écrit sur COM1 un essai complet, aux mêmes valeurs que l'original compilé par Free Pascal.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : VCCTL, coupe XY de la pâte hydratée à 28 jours" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VCCTL.png" />

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VCCTL_MENU.png" width="400" alt="VCCTL : menu Matériaux"><br><i>Le menu Matériaux</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VCCTL_3D.png" width="400" alt="VCCTL : vue 3D"><br><i>Vue 3D du cube de pâte hydratée</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VCCTL_COURBE.png" width="400" alt="VCCTL : degré d'hydratation"><br><i>Degré d'hydratation en fonction du temps (échelle logarithmique)</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/VCCTL_DIALOGUE.png" width="400" alt="VCCTL : Conductivité et diffusivité"><br><i>Les paramètres de Conductivité et diffusivité</i></td>
	</tr>
</table>

## Technologie (suite) : CHAIRGUN, COMSOL, OpenVSP et CEMGEMS


Quatre programmes de plus rejoignent le dossier <b>Technologie</b>, à la suite de la Soufflerie et de VCCTL. Comme eux, chacun est le portage en un seul fichier source, compilé par OS2PC, d'un programme d'un autre dépôt de l'auteur : la barre de menus d'OS/2 (mnémoniques, coches, articles grisés), des boîtes de dialogue grises, un dessin fait dans une image en mémoire recopiée par GpiDrawBits, et une fenêtre qui tient dans 640 × 480 en 16 couleurs. Les calculs et les formats de fichiers sont ceux des originaux : le mode <code>/TEST</code> de chacun donne sur COM1 les mêmes résultats que l'original compilé par Free Pascal sous Linux.

<ul>
	<li><b>CHAIRGUN</b> (CHAIRGUN.EXE, icône d'une lunette de visée sous une trajectoire) : balistique extérieure des carabines à air ;</li>
	<li><b>COMSOL</b> (COMSOL.EXE, icône d'une carte de couleurs sur un maillage) : simulation par éléments finis en deux dimensions ;</li>
	<li><b>OpenVSP</b> (OPENVSP.EXE, icône d'un avion en fil de fer) : modeleur d'avions paramétriques ;</li>
	<li><b>CEMGEMS</b> (CEMGEMS.EXE, icône d'aires empilées) : thermodynamique de l'hydratation du ciment.</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : le dossier Technologie avec ses six programmes" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TECHNOLOGIE6.png" />

<b>CHAIRGUN (APPS/CHAIRGUN.PAS)</b> reprend CHAIRGUN.PAS du dépôt <b>BALLISTICS-0</b>. Seize champs (calibre, masse, coefficient balistique, vitesse, zéro, hauteur de la lunette, portée, pas du tableau, inclinaison, vent et son angle, grossissement, clic MOA, zone utile, température, pression) décrivent le tir ; le programme dessine les trajectoires des quatre distances de zéro (10, 20, 30 et 50 m), la table de tir (point d'impact, clics, mils, vitesse) et le réticule avec ses repères de distance. Menus <b>Fichier</b> (profils .CHG, export CSV), <b>Affichage</b>, <b>Graphiques</b> (trajectoire, vitesse, énergie, dérive au vent, temps de vol), <b>Réticule</b> (Mil-Dot, Demi Mil-Dot, Duplex), <b>Outils</b> (zéro optimal, mesure du BC, estimation de la distance) et <b>Aide</b> ; les touches de l'original (F1, Pg.préc./Pg.suiv., Tab, Entrée, 1 à 4) restent. Les profils <code>CHAIRGUN.CHG</code> et <code>CAL55.CHG</code> sont copiés sur le disque, dans le répertoire <code>C:\CHAIRGUN</code>.

<img width="640" height="480" alt="OS2-Zero : CHAIRGUN après le calcul du zéro optimal" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CHAIRGUN.png" />

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CHAIRGUN_MENU.png" width="400" alt="CHAIRGUN : menu Graphiques"><br><i>Le menu Graphiques et sa coche</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CHAIRGUN_RETICULE.png" width="400" alt="CHAIRGUN : réticule Duplex"><br><i>Réticule Duplex et graphique du temps de vol</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CHAIRGUN_BC.png" width="400" alt="CHAIRGUN : Mesurer le BC"><br><i>Outils : la boîte Mesurer le BC</i></td>
		<td></td>
	</tr>
</table>

<b>COMSOL (APPS/COMSOL.PAS)</b> reprend COMSOL.PAS du dépôt <b>BALLISTICS-0</b>, un petit simulateur par éléments finis dans l'esprit du logiciel du même nom : un rectangle 2D, un matériau homogène, une physique (<b>transfert thermique</b> ou <b>potentiel électrique</b>), des conditions aux quatre bords, un maillage structuré et une étude stationnaire résolue par itérations. La fenêtre montre la barre d'outils (Nouveau, Ouvrir, Enregistrer, Mailler, Calculer F5), l'<b>arbre du modèle</b> cliquable, les <b>réglages</b> du nœud choisi, la <b>carte de couleurs</b> (ou les flux, le maillage, la géométrie) et le panneau <b>Messages / Progression</b>. Menus Fichier, Modèle, Physique, Maillage, Étude, Résultats et Aide ; modèles <b>.CSM</b>, export CSV. Le calcul est découpé à la minuterie : le bureau reste utilisable, le bouton Calculer devient Annuler et Échap interrompt. Le <b>mode lot</b> de l'original (options de comsolbatch : <code>-inputfile</code>, <code>-paramfile</code>, <code>-pindex</code>, <code>-batchlog</code>, <code>-study</code>...) est gardé. <code>CHALEUR.CSM</code>, <code>ELECTRO.CSM</code> et <code>PARAMS.TXT</code> sont copiés sur le disque, dans le répertoire <code>C:\COMSOL</code>.

<img width="640" height="480" alt="OS2-Zero : COMSOL, solution convergée du transfert thermique" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/COMSOL.png" />

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/COMSOL_MENU.png" width="400" alt="COMSOL : menu Résultats"><br><i>Le menu Résultats</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/COMSOL_CALCUL.png" width="400" alt="COMSOL : calcul en cours"><br><i>Calcul en cours sur une grille 40 × 40 : bouton Annuler, itérations en direct</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/COMSOL_ELECTRO.png" width="400" alt="COMSOL : potentiel électrique"><br><i>ELECTRO.CSM : potentiel électrique résolu</i></td>
		<td></td>
	</tr>
</table>

<b>OpenVSP (APPS/OPENVSP.PAS)</b> reprend OPENVSP.PAS du dépôt <b>AVIONIX</b>, modeleur d'avions paramétriques dans l'esprit d'OpenVSP de la NASA : un avion est une liste de géométries (fuselage, aile, nacelle, hélice...) aux paramètres modifiables par des curseurs (onglets Gén, Pos, Forme, Sect), affichée en 3D en fil de fer, lignes cachées ou ombré, tournée et zoomée à la souris. Menus <b>Fichier</b> (modèles .VSP, profils .PRO, exports STL, OBJ et CSV dégénéré, rapport complet), <b>Édition</b> (annuler, dupliquer, symétrie, visibilité), <b>Géométrie</b>, <b>Vue</b>, <b>Analyse</b> (CompGeom, planforme, masse et inerties, traînée parasite, ligne portante, polaires, conditions de vol) et <b>Aide</b>. Les 338 avions d'exemple du dépôt (fichiers .VSP, huit noms raccourcis en 8.3 : ALBATROS, BALTIMOR, BLERIO11, HURRICAN, MYSTER4A, PLANESPL, PLANETPL, TORNAIDS) sont copiés sur le disque, dans le répertoire <code>C:\OPENVSP</code> ; <code>OPENVSP fichier.VSP</code> en ouvre un.

<img width="640" height="480" alt="OS2-Zero : OpenVSP, B-17G en rendu ombré" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OPENVSP.png" />

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OPENVSP_MENU.png" width="400" alt="OpenVSP : menu Vue"><br><i>Le menu Vue et ses coches</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OPENVSP_OMBRE.png" width="400" alt="OpenVSP : DC-3 ombré"><br><i>DC3.VSP ombré, tourné et zoomé à la souris</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OPENVSP_POLAIRES.png" width="400" alt="OpenVSP : polaires"><br><i>Analyse : polaires aérodynamiques (ligne portante)</i></td>
		<td></td>
	</tr>
</table>

<b>CEMGEMS (APPS/CEMGEMS.PAS)</b> reprend CEMGEMS.PAS du dépôt <b>CIMENT-0</b>, calculateur thermodynamique de l'hydratation du ciment dans l'esprit de GEMS : base Cemdata18 simplifiée, <b>solveur de Gibbs</b> (points intérieurs, puis polissage de Newton), cinétique de <b>Parrot-Killoh</b>, et six processus : équilibre, hydratation, mélange, lixiviation, carbonatation et sels (chlorures). La fenêtre montre la recette, le processus et la solution interstitielle (pH, force ionique, porosité, concentrations), le graphique des phases par étape et l'assemblage de phases de l'étape choisie. Menus Fichier, Recette, Processus, Résultats, Vue, Base de données, Outils (calculateur de Bogue, vérification du moteur) et Aide ; graphiques et aires empilées dans une fenêtre à part ; export CSV et BMP. Les calculs rendent la main au bureau toutes les 50 ms et Échap les interrompt. Neuf recettes d'exemple (.CGM : CEMI, CENDRES, LAITIER, LC3, BALAYAGE, SULFATES, CARBONAT, LIXIVIAT, CHLORURE) sont copiées sur le disque, dans le répertoire <code>C:\CEMGEMS</code> ; <code>CEMGEMS /B recette.CGM resultats.CSV</code> calcule sans fenêtre.

<img width="640" height="480" alt="OS2-Zero : CEMGEMS, hydratation d'un CEM I sur 365 jours" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CEMGEMS.png" />

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CEMGEMS_MENU.png" width="400" alt="CEMGEMS : menu Recette"><br><i>Le menu Recette</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CEMGEMS_CIMENT.png" width="400" alt="CEMGEMS : boîte Ciment"><br><i>La boîte de recette Ciment (composition minéralogique)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CEMGEMS_AIRES.png" width="400" alt="CEMGEMS : aires empilées"><br><i>Aires empilées : volumes des phases pendant l'hydratation</i></td>
		<td></td>
	</tr>
</table>

Limites connues : OS2PC calcule en précision étendue x87 (Free Pascal en double SSE), d'où quelques écarts à la 12ᵉ décimale dans le mode lot de COMSOL et un arrondi d'affichage différent dans OpenVSP (281,6 K au lieu de 281,7 K) ; les gros avions d'OpenVSP affichent « Maillage tronqué » à la résolution 0, comme l'original ; les libellés coupés de l'arbre de COMSOL et du panneau de CEMGEMS viennent des originaux.

## Calendrier agricole (CALAGRIC.PAS) (nouveau, demande 337)

Le dossier <b>Technologie</b> a un objet <b>Calendrier agricole</b> (CALAGRIC.EXE, affiché si <code>C:\CALAGRIC.EXE</code> existe), avec une icône dessinée : une page de calendrier à bandeau rouge et anneaux gris devant une pousse verte qui sort de la terre. C'est le portage de <b>CALAGRIC.PAS</b> du dépôt <b>AlimBase</b> de l'auteur (Turbo Pascal 7 et Free Pascal, mode texte) : pour un légume et une date de semis, il donne les jours de germination et le jour de la maturité (récolte). Le programme est un seul fichier source (<a href="https://github.com/gladir/OS2-0/blob/main/CALAGRIC.PAS">CALAGRIC.PAS</a>, à la racine, compilé par OS2PC) ; il garde la ligne de commande de l'original et ajoute une fenêtre de Presentation Manager à l'allure d'OS/2 Warp 3.

<img width="640" height="480" alt="OS2-Zero : le Calendrier agricole dans le dossier Technologie" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CALAGRIC_DOSSIER.png" />

<b>La fenêtre</b> (zone client de 620 × 410 points, lisible en 16 couleurs, police 8 × 16) s'ouvre quand le programme est lancé sans paramètre (depuis le dossier Technologie ou par <code>CALAGRIC</code>) :

<ul>
	<li>une barre de boutons : <b>Mois</b> et <b>Saison</b> (la vue choisie paraît enfoncée), <b>Semis...</b> (date de semis), <b>&lt;</b> et <b>&gt;</b> (mois précédent ou suivant) de part et d'autre du titre de la période ;</li>
	<li>à gauche, la <b>liste des 20 cultures</b> (liste de PM : clic ou flèches) et la <b>fiche</b> de la culture choisie : hauteur, espacement des graines et des rangs, profondeur du semis, sol, ensoleillement, jours de germination et de maturité ;</li>
	<li>à droite, la vue <b>Mois</b> (grille de 7 × 6 cases, dimanche en rouge foncé) ou la vue <b>Saison</b> (six petits mois à partir du mois affiché) : le jour du semis en vert foncé (« Semis »), les jours de germination en jaune (« Germ. »), la croissance soulignée de vert, le jour de la maturité en rouge (« Récolte »), aujourd'hui encadré de bleu. <b>Un clic sur un jour y place le semis</b> ;</li>
	<li>la légende des couleurs, la <b>frise du cycle</b> (du semis à la récolte, à l'échelle, la germination en jaune et aujourd'hui en trait bleu) et une ligne d'état (dates du semis, de la germination et de la récolte).</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : Calendrier agricole, carottes semées le 5 avril 2027 (vue Mois)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CALAGRIC.png" />

Menus d'OS/2 (mnémoniques soulignées) :

<ul>
	<li><b>Fichier</b> : <b>Exporter en texte...</b> (Ctrl+E ; boîte grise avec le nom du fichier, <code>C:\CALAGRIC.TXT</code> par défaut : la fiche et les mois du semis à la maturité, exactement comme la ligne de commande), <b>Quitter</b> (F3) ;</li>
	<li><b>Culture</b> : culture précédente ou suivante (Ctrl+Haut, Ctrl+Bas), liste des cultures (Ctrl+L), <b>Date de semis...</b> (Ctrl+D : boîte Jour, Mois, Année qui montre en direct la germination et la récolte, bouton Aujourd'hui), semer aujourd'hui (T), semis un jour plus tôt ou plus tard (Gauche, Droite), une semaine plus tôt ou plus tard (Haut, Bas) ;</li>
	<li><b>Affichage</b> : <b>Mois</b> (M) ou <b>Saison (six mois)</b> (S), cochés ; mois précédent ou suivant (Pg.Préc, Pg.Suiv) ; aller au semis (Origine) ou à la maturité (Fin) ;</li>
	<li><b>Aide</b> : index de l'aide (F1), clavier et souris, ligne de commande, <b>À propos du Calendrier agricole</b> (boîte grise avec l'icône).</li>
</ul>

La culture et la vue sont retenues dans OS2.INI (application <code>OS2CALAGRIC</code>). Le dessin se fait par appels GPI directs (une centaine de cases au plus), sans boucle longue ; aucun calcul en virgule flottante (mesures en centièmes de centimètre, dates en jours juliens).

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CALAGRIC_SAISON.png" width="400" alt="Calendrier agricole : vue Saison"><br><i>Vue Saison : six mois, du semis à la récolte</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CALAGRIC_MENU.png" width="400" alt="Calendrier agricole : menu Culture"><br><i>Le menu Culture</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CALAGRIC_SEMIS.png" width="400" alt="Calendrier agricole : boîte Date de semis"><br><i>La boîte Date de semis (germination et récolte en direct)</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CALAGRIC_RECOLTE.png" width="400" alt="Calendrier agricole : mois de la récolte"><br><i>Fin : le mois de la récolte (maturité)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CALAGRIC_EXPORT.png" width="400" alt="Calendrier agricole : Exporter en texte"><br><i>Fichier → Exporter en texte</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CALAGRIC_APROPOS.png" width="400" alt="Calendrier agricole : À propos"><br><i>La boîte À propos</i></td>
	</tr>
</table>

<b>La ligne de commande de l'original est conservée</b> : avec un légume, le programme écrit sur la console (session plein écran, Fenêtre OS/2 ou invite sur COM1) et rend l'invite, sans fenêtre.

<pre>
CALAGRIC legume [jour] [mois] [annee]
CALAGRIC /?            (aussi --help, -h, /h, /H, /AIDE)
CALAGRIC /LISTE        tableau des 20 cultures et de leurs mesures
CALAGRIC /PM [legume [jour] [mois] [annee]]   ouvre la fenêtre sur ce légume et cette date
CALAGRIC               (sans paramètre) : la fenêtre
</pre>

La sortie garde le format de l'original (colonnes de 9 caractères, Dimanche à Samedi, une ligne de numéros puis une ligne de marques <code>Semer</code>, <code>Germin.</code>, <code>Maturité</code> par semaine), précédée d'une fiche : semis, germination, maturité (récolte), hauteur, espacement des graines et des rangs, profondeur, sol, ensoleillement. Le nom se compare sans majuscules ni accents (<code>CALAGRIC Mais</code>, <code>CALAGRIC celeri</code>) ; un nom de plusieurs mots s'écrit tel quel (<code>CALAGRIC Petits pois 5 4 2027</code>) ou entre guillemets ; un début de nom qui ne désigne qu'une culture suffit (<code>CALAGRIC carot</code>). Le jour, le mois et l'année absents sont ceux d'aujourd'hui. Un légume inconnu, une option inconnue ou une date impossible (<code>CALAGRIC Mais 31 4 2027</code> : « avril 2027 a 30 jours ») donnent un message, la liste des cultures connues s'il y a lieu, et le code de retour 1.

<img width="640" height="480" alt="OS2-Zero : CALAGRIC Radis 1 5 2027 dans une Fenêtre OS/2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CALAGRIC_COMMANDE.png" />

Les 20 cultures (valeurs de l'original) : Betteraves, Carottes, Céleri, Chou, Chou-fleurs, Chou frisé, Citrouille, Concombres, Courges, Courgettes, Épinard, Haricots, Laitue, Laitue Simpson, Maïs, Petits pois, Piments, Radis, Tomate, Tomate cerise ; de 27 jours (radis) à 120 jours (citrouille) entre le semis et la maturité.

<b>Corrigé par rapport à AlimBase</b> :

<ul>
	<li>le mois de départ n'était jamais montré : le premier titre était celui du mois choisi, mais la grille était celle du mois suivant, affichée deux fois (deux appels de <code>PutCalendar</code> après <code>Inc(CurrMonth)</code>) ; chaque mois est maintenant montré une seule fois, du mois du semis à celui de la maturité ;</li>
	<li>la maturité n'était visible que si elle tombait dans ces deux mois : tous les mois nécessaires sont écrits (jusqu'à cinq pour la citrouille, 120 jours) ;</li>
	<li>un légume inconnu laissait l'indice de la culture à -1 (lecture hors du tableau, plantage) : il est signalé ;</li>
	<li>Maïs : hauteur de 2 à 2,5 « cm » (des mètres) : 200 à 250 cm ;</li>
	<li>les marques de la dernière semaine du mois (incomplète) n'étaient pas écrites ;</li>
	<li>sans jour, le semis tombait le 1<sup>er</sup> du mois suivant : c'est maintenant aujourd'hui ; un jour, un mois ou une année invalide est refusé ;</li>
	<li>les jours se comptent depuis le semis (jour 0) : germination 8 à 10 jours après le semis, maturité 90 jours après (l'original comptait le jour du semis comme le premier) ;</li>
	<li>sans paramètre, au lieu de « Paramètre requis », la fenêtre s'ouvre ; les textes sont accentués (page de codes 850).</li>
</ul>

Essais faits dans QEMU (CD en direct) : <code>CALAGRIC /?</code>, <code>CALAGRIC Carottes 5 4 2027</code>, <code>CALAGRIC carot</code> (date du jour), <code>CALAGRIC Petits pois 5 4 2027</code>, <code>CALAGRIC "Tomate cerise" 1 5</code>, <code>CALAGRIC Legume</code> (légume inconnu), <code>CALAGRIC Mais 31 4 2027</code> et <code>CALAGRIC Chou 1 13</code> (dates refusées), <code>CALAGRIC /X</code>, <code>CALAGRIC /LISTE</code> sur COM1 ; <code>CALAGRIC Radis 1 5 2027</code> dans une Fenêtre OS/2 ; la fenêtre ouverte depuis le dossier Technologie et par <code>CALAGRIC /PM Carottes 5 4 2027</code> : choix de la culture dans la liste et au clavier, vues Mois et Saison, clic sur un jour, boîte Date de semis, Fin (mois de la récolte), Exporter en texte (fichier relu par <code>TYPE C:\CALAGRIC.TXT</code>), aide et À propos.

<b>Nouveau (demande 339) : icônes des cultures.</b> Dans la liste des cultures, chaque nom est précédé d'une petite icône dessinée (14 × 14 points, 16 couleurs) : betterave violette, carotte, branches de céleri, chou pommé, chou-fleur blanc, chou frisé, citrouille, concombre, courge jaune, courgette, feuilles d'épinard, haricot, laitue, laitue Simpson aux bords dorés, épi de maïs, cosse de petits pois, piment, radis rouge au bout blanc, tomate et grappe de tomates cerises. La liste est dessinée par le programme (<code>LS_OWNERDRAW</code>) : à chaque message <code>WM_DRAWITEM</code>, <code>DrawCultIco</code> trace l'icône par lignes GPI (une ligne par suite de points de même couleur), puis avance le début du texte de 20 points et laisse PMWIN écrire le nom, en blanc sur bleu pour la culture choisie. Les icônes sont des tableaux de lettres dans le source (<code>CultIco</code>, une lettre par point). Les 16 couleurs du VGA n'ont pas d'orange : la carotte et la citrouille sont peintes en damier brun et rouge, qui donne de l'orange à l'œil. La liste se manie comme avant (clic, flèches, Origine, Fin).

<img width="640" height="480" alt="OS2-Zero : Calendrier agricole, liste des cultures avec leurs icônes (Betteraves à Concombres)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CALAGRIC_ICONES.png" />

<img width="640" height="480" alt="OS2-Zero : Calendrier agricole, fin de la liste (Laitue à Tomate cerise) avec leurs icônes" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CALAGRIC_ICONES_FIN.png" />

Essai (QEMU, CD en direct) : <code>CALAGRIC</code> lancé de la console COM1, captures du haut de la liste puis de la fin (clic dans la liste et touche Fin) ; les 20 icônes s'affichent devant leur nom, aussi sur l'article choisi.
