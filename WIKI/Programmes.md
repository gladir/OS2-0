Les programmes d'OS2-Zero sont rangés dans les dossiers du bureau (Workplace Shell), comme sous OS/2 Warp 3. Chacun est une application de Presentation Manager écrite dans un seul fichier Pascal, avec les menus déroulants, les boîtes de dialogue grises et les icônes d'OS/2.

| Dossier | Contenu |
|---|---|
| [Applications principales](Applications-principales) | Explorateur OS2-Zero, Calculatrice, Navigateur Web, WorDium, Excelsior, Outlink, Paint, Gestionnaire des tâches |
| [Système OS2-Zero](Programmes-Système) | Architecture, Outil de migration, Virtualisation, North Commander, ScanDisk, Formatage, Copie de disque, Partitionnement, Grep pour OS2Zero, Éditeur Hex, Archive compressé, Bash, UPS |
| [Productivité](Programmes-Productivité) | Maximilien CRM, Sample Accounting, Acrodoc, News Master, PresentPoint, Bloc-notes, Traducteur, CorailDRAW, PhotoEditor, Calendrier, Horloge |
| [Jeux](Programmes-Jeux) | 76 jeux de Presentation Manager : cartes, plateau, arcade, réflexion, simulation, et les Statistiques de jeu |
| [Multimédia](Programmes-Multimédia) | Audio numérique, Lecteur MP3, Notator, Essai OpenGL, Manette, Caméra, Convertisseur et Visionneuse vidéo, Compteur de décibels |
| [Loisirs](Programmes-Loisirs) | Astromancie, Onirologie, Mots croisés, Sodoku, Labyrinthe, Fractal, Test de conduite, Flight, Cuisiner, Mariage, Cadre de Bloc |
| [Urgence](Programmes-Urgence) | Compteur Geiger (compteurs GQ GMC par USB ou port série, échelle des dangers) |
| [Science](Programmes-Science) | Astronomie, Simulateur de planète, Anatomie 3D, Table des éléments, Dessin de chimie, Histoire, Math, StormView, Températures, Cartographium |
| [Technologie](Programmes-Technologie) | Soufflerie, VCCTL, CHAIRGUN, COMSOL, OpenVSP, CEMGEMS |
| [Developer Kit](Programmes-Developer-Kit) | Pascal Developer, Web Developer, SQL Developer, PascalFlow, Visual Pascal, Debugger, GW-BASIC, Zero QBasic, Pascal/4, Zero C#, SolderRun-BPM, Test de charge |
| [Outils réseau](Programmes-Outils-réseau) | Clients FTP, SSH, Bureau à distance, GitHub, SVN, IRC, Usenet, Gopher, Telegram ; Zero TeleMate (modem et Telnet : ZMODEM, YMODEM, XMODEM, Kermit) ; Configuration TCP/IP |
| [Serveurs](Serveurs) | Serveur Web, Serveur Bureau à distance, Serveur SSH, Serveur de jeux, Serveur Gopher, Serveur DNS, UniPascal |
| [Outils IA](Programmes-Outils-IA) | Python 3, Résumé automatique, Agent conversationnel |

Les commandes en ligne (CMD.EXE et les programmes `.EXE` sans fenêtre) sont dans [Commandes](Commandes).

## Exemples dans le répertoire de chaque application


Les fichiers d'exemple des applications ne sont plus à la racine du CD-ROM et du disque (les 338 avions <code>.VSP</code> d'OpenVSP y côtoyaient les programmes) : chacun est dans le répertoire de son application, sur le CD-ROM en direct comme sur le disque installé.

<table>
	<tr><th>Répertoire</th><th>Application</th><th>Exemples</th></tr>
	<tr><td><code>C:\OPENVSP</code></td><td>OpenVSP</td><td>338 avions <code>.VSP</code></td></tr>
	<tr><td><code>C:\SOUFFLE</code></td><td>Soufflerie</td><td>profils Eppler <code>EPP168.PRO</code> à <code>EPP180.PRO</code></td></tr>
	<tr><td><code>C:\VCCTL</code></td><td>VCCTL</td><td>projets <code>.VCT</code> (EXEMPLE, CENDRES, LAITIER, SCELLE, ZTI)</td></tr>
	<tr><td><code>C:\CHAIRGUN</code></td><td>CHAIRGUN</td><td><code>CHAIRGUN.CHG</code>, <code>CAL55.CHG</code></td></tr>
	<tr><td><code>C:\COMSOL</code></td><td>COMSOL</td><td><code>CHALEUR.CSM</code>, <code>ELECTRO.CSM</code>, <code>PARAMS.TXT</code></td></tr>
	<tr><td><code>C:\CEMGEMS</code></td><td>CEMGEMS</td><td>neuf recettes <code>.CGM</code></td></tr>
	<tr><td><code>C:\MATH</code></td><td>Math</td><td><code>CALCUL.M</code>, <code>ALGEBRE.M</code>, <code>GRAPHES.NB</code></td></tr>
</table>

<ul>
	<li><b>Ouvrir directement dans le bon répertoire</b> : lancée sans fichier (depuis le bureau ou l'invite), l'application se place dans son répertoire ; sa boîte <b>Ouvrir</b> montre donc tout de suite ses exemples (<i>Répertoire : C:\OPENVSP\*.VSP</i>), et on peut toujours remonter avec <code>[..]</code>.</li>
	<li><b>Ligne de commande</b> : <code>OPENVSP C172.VSP</code>, <code>VCCTL /B LAITIER.VCT</code>, <code>CEMGEMS /B CEMI.CGM</code>, <code>COMSOL -inputfile CHALEUR.CSM -paramfile PARAMS.TXT</code>, <code>MATH CALCUL.M</code>... : un nom sans chemin absent du répertoire courant est cherché dans le répertoire de l'application. Les modes <code>/TEST</code> trouvent ainsi leurs exemples (<code>OPENVSP /TEST /TOUS</code> relit les 338 avions de <code>C:\OPENVSP</code>) et donnent les mêmes résultats qu'avant.</li>
	<li><b>MAKEISO</b> (TOOLS/MAKEISO.PAS) fait maintenant un répertoire du CD-ROM de chaque sous-répertoire rencontré par un joker (un niveau, entrées « . » et « .. », tables des chemins L et M) ; les fichiers restent en 8.3.</li>
	<li><b>INSTALL</b> recopie ces répertoires sur le disque dur (créés par DosCreateDir), avec tous leurs fichiers.</li>
	<li><b>BUILD.sh</b> et <b>BUILD.BAT</b> copient les exemples dans <code>CD\OPENVSP</code>, <code>CD\SOUFFLE</code>... et retirent les copies laissées à la racine par une construction précédente.</li>
</ul>

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OPENVSP_OUVRIR.png" width="400" alt="OpenVSP : la boîte Ouvrir dans C:\OPENVSP"><br><i>OpenVSP lancé sans fichier : Ouvrir montre C:\OPENVSP</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OPENVSP_A10.png" width="400" alt="OpenVSP : A10.VSP ouvert depuis C:\OPENVSP"><br><i>A10.VSP ouvert depuis C:\OPENVSP</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MATH_REP.png" width="400" alt="Math : la boîte Ouvrir dans C:\MATH"><br><i>Math : Ouvrir un carnet dans C:\MATH</i></td>
		<td></td>
	</tr>
</table>
