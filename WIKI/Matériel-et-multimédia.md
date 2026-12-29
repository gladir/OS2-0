Cette page décrit les pilotes et bibliothèques du matériel multimédia : le son (**MDM.DLL** et les pilotes Sound Blaster, AC'97 et AudioPCI), les manettes de jeu USB (**GAMEPAD.DLL**), les caméras USB (**CAMERA.DLL**) et OpenGL (**OPENGL.DLL**). Les applications du dossier Multimédia (Lecteur MP3, Notator, Convertisseur et Visionneuse vidéo, Compteur de décibels) sont dans [Multimédia](Programmes-Multimédia).

**Sur cette page :**

- [Manettes de jeu USB : GAMEPAD.DLL, Manette de jeu et Casse-Brique](#manettes-de-jeu-usb--gamepaddll-manette-de-jeu-et-casse-brique)
- [Caméras USB : CAMERA.DLL, Caméra et Gestionnaire de périphériques](#caméras-usb--cameradll-caméra-et-gestionnaire-de-périphériques)
- [Multimédia : Audio numérique (DIGAUDIO.PAS), MDM.DLL et pilotes des cartes son](#multimédia--audio-numérique-digaudiopas-mdmdll-et-pilotes-des-cartes-son)
- [Carte son : détection, Gestionnaire de périphériques et installation](#carte-son--détection-gestionnaire-de-périphériques-et-installation)
- [OpenGL (OPENGL.DLL) et Essai OpenGL (APPS/GLTEST.PAS)](#opengl-opengldll-et-essai-opengl-appsgltestpas)

## Manettes de jeu USB : GAMEPAD.DLL, Manette de jeu et Casse-Brique


OS2-Zero sait lire les <b>manettes de jeu USB</b> : l'<b>ASUS ROG Raikiri Pro</b> et les autres manettes de style Xbox (Xbox One et Series, Xbox 360), ainsi que les manettes et joysticks HID. Le pilote est <b>GAMEPAD.DLL</b> (<code>DLL/GAMEPAD.PAS</code>), la première pile USB du système, réduite à ce qu'il faut pour les manettes ; l'application <b>Manette de jeu</b> (MANETTE.EXE, dossier <b>Multimédia</b>) l'essaie et en donne les informations, et le <b>Casse-Brique</b> se joue à la manette.

<ul>
	<li><b>Contrôleurs</b> : GAMEPAD.DLL ne touche à rien avant le premier <code>GpOpen</code> ; il cherche alors sur le bus PCI les contrôleurs USB (classe 0Ch, sous-classe 03h) <b>UHCI</b>, <b>OHCI</b>, <b>EHCI</b> et <b>xHCI</b> (8 au plus), les prend au BIOS (OHCI : OwnershipChangeRequest ; EHCI et xHCI : capacité « USB Legacy Support », bit « OS Owned » ; UHCI : SMI coupées), les remet à zéro et alimente leurs ports racine. Un port pleine ou basse vitesse de l'EHCI est rendu à son contrôleur compagnon (OHCI ou UHCI) ; sur les chipsets Intel, les ports partagés sont dirigés vers le xHCI. Si le système a démarré d'une clé USB lue par le BIOS, les contrôleurs restent au BIOS (état « laissé au BIOS »).</li>
	<li><b>Pilote scruté</b>, comme le réseau : pas d'interruption ; chaque <code>GpPoll</code> sert les contrôleurs, relit les ports racine toutes les 50 ms, énumère un appareil branché (descripteurs, adresse, configuration, chaînes) et relit les transferts d'interruption en file. La mémoire des échanges vient du tas du noyau (adresse linéaire = adresse physique) ; les registres sont lus à leur adresse physique (projection à l'identique des 4 Go).</li>
	<li><b>Protocoles</b> : <b>GIP</b> (Xbox One et Series, ROG Raikiri Pro ; interface FFh/47h/D0h, paquets d'initialisation, touche Xbox acquittée, vibrations par la commande 09h), <b>XInput</b> (Xbox 360 ; DEL du numéro de manette, vibrations) et <b>HID</b> (descripteur de rapport analysé : sticks, gâchettes, chapeau, jusqu'à 27 boutons ; pas de vibreur). Quatre manettes au plus ; état commun de 64 octets (boutons, sticks de -32768 à 32767, gâchettes de 0 à 255, croix).</li>
	<li><b>Interface</b> (exports par nom) : <code>GpOpen</code>, <code>GpClose</code>, <code>GpCount</code>, <code>GpPoll</code>, <code>GpInfo</code>, <code>GpRumble</code>, <code>GpRaw</code>, <code>GpDesc</code>, <code>GpHostCount</code>, <code>GpHostInfo</code>, <code>GpPortInfo</code>. Les programmes la chargent par <code>DosLoadModule</code> et fonctionnent sans elle.</li>
	<li><b>Mode d'essai</b> : <code>SET GAMEPAD=TEST</code> fait aussi d'une souris ou d'une tablette USB HID une manette (déplacement → stick gauche, boutons → A, B…) ; c'est ce qui a servi aux essais dans QEMU (<code>-device pci-ohci,id=oh -device usb-tablet,bus=oh.0</code>), QEMU n'émulant pas de manette Xbox.</li>
	<li><b>VirtualBox</b> : brancher la manette à la machine virtuelle par un filtre USB (Configuration → USB, contrôleur USB 2.0 OHCI + EHCI ou USB 3.0 xHCI, filtre « ASUSTeK ROG RAIKIRI PRO »), puis lancer Manette de jeu.</li>
	<li><b>Limites</b> : les concentrateurs (hubs) USB externes ne sont pas gérés (seuls les ports racine) ; une fois les contrôleurs pris par GAMEPAD.DLL, le clavier et la souris USB émulés par le BIOS ne répondent plus (le clavier et la souris PS/2 restent) ; les manettes HID n'ont pas de vibreur. Les protocoles GIP et XInput sont écrits d'après les sources publiques (xpad de Linux) ; ils n'ont pas encore été essayés avec une vraie manette Xbox ou Raikiri Pro : les quatre types de contrôleurs et le chemin HID ont été essayés dans QEMU.</li>
</ul>

<b>Manette de jeu</b> (MANETTE.EXE) : fenêtre à l'apparence d'OS/2 Warp 3 (menus Fichier, Affichage, Manette, Aide) avec trois vues choisies par les onglets ou le menu Affichage, et les boutons 1 à 4 (voyant vert : manette branchée) pour choisir la manette :

<ul>
	<li><b>Test</b> : la manette dessinée dont les boutons s'allument (A, B, X, Y, LB, RB, View, Menu, Xbox, Partager, clics des sticks, croix), les deux sticks avec leur point et leurs valeurs, les gâchettes en barres, le chapeau, les 32 bits du masque des boutons, le nombre de rapports reçus et leur débit ;</li>
	<li><b>Informations</b> : VID/PID, fabricant, produit, numéro de série, protocole, vitesse USB, contrôleur hôte et port, points d'accès et intervalle, boutons, axes, vibreur, erreurs, puis la liste des contrôleurs USB et de leurs ports racine ;</li>
	<li><b>Données brutes</b> : le dernier rapport reçu et les descripteurs USB en hexadécimal, avec un court décodage (appareil, configuration, interface, point d'accès, HID).</li>
</ul>

Manette → Vibrations... règle les deux moteurs et les essaie ; Fichier → Enregistrer le rapport écrit tout dans <code>C:\MANETTE.TXT</code> ; <code>MANETTE /TEST</code> écrit les informations sur COM1 (essais automatiques). Sans GAMEPAD.DLL, l'application démarre et dit ce qui manque.

<b>Casse-Brique</b> : nouveau menu <b>Manette</b> (Utiliser la manette, Vibrations, Sensibilité lente, normale ou rapide, Manette 1 à 4, État de la manette...). Le stick gauche ou la croix déplace la raquette, A lance la balle, Menu met en pause, View commence une nouvelle partie (confirmation à la manette) ; la manette vibre quand une balle est perdue et, légèrement, à chaque brique cassée ; une manette débranchée met la partie en pause. Sans GAMEPAD.DLL ou sans manette, le jeu se joue comme avant au clavier et à la souris.

Manette de jeu, vue Test (mode d'essai dans QEMU : la tablette USB tient lieu de manette, boutons A et B pressés) :

<img width="640" height="480" alt="OS2-Zero : Manette de jeu, vue Test" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MANETTE1.png" />

Vue Informations (appareil, contrôleur OHCI et port racine) :

<img width="640" height="480" alt="OS2-Zero : Manette de jeu, vue Informations" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MANETTE2.png" />

Vue Données brutes (rapport et descripteurs USB décodés) :

<img width="640" height="480" alt="OS2-Zero : Manette de jeu, vue Données brutes" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MANETTE3.png" />

L'objet Manette de jeu dans le dossier Multimédia :

<img width="640" height="480" alt="OS2-Zero : dossier Multimédia avec Manette de jeu" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MANETTE4.png" />

Le Casse-Brique joué à la manette (« Manette 1 : prête ») et son menu Manette :

<img width="640" height="480" alt="OS2-Zero : Casse-Brique joué à la manette" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BREAKOUT2.png" />

<img width="640" height="480" alt="OS2-Zero : Casse-Brique, menu Manette" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BREAKOUT3.png" />

### Jeux à la manette


En plus du Casse-Brique, les jeux du tableau ci-dessous se jouent à la manette USB (d'autres, comme Othello, Bataille navale, Hockey ou Imperium, sont décrits dans leur propre section). Les treize premiers : Le Plombier, Grenouille, Machine à boule, Bubble Shooter, Coureur de filons, Blox, Astéroïde, Baseball, Soccer, Aviation de 1942, Invasion de l'espace, Soko-Ban et Les bulles du marsien. Chacun reprend la charpente du Casse-Brique : GAMEPAD.DLL est chargée par <code>DosLoadModule</code> si elle est présente (fonctions cherchées par leur nom), la manette est lue à chaque tic de la minuterie du jeu, et un menu <b>Manette</b>, placé avant <b>Aide</b>, offre <i>Utiliser la manette de jeu</i>, <i>Vibrations</i>, <i>Sensibilité lente/normale/rapide</i> (seulement pour les jeux à déplacement analogique : Bubble Shooter, Astéroïde, Soccer, Aviation de 1942, Invasion de l'espace), <i>Manette 1</i> à <i>4</i> et <i>État de la manette...</i>. Sans GAMEPAD.DLL ou sans manette, le menu est grisé (sauf <i>État de la manette...</i>) et le jeu se joue exactement comme avant au clavier et à la souris.

Règles communes : <b>Menu</b> met en pause, <b>Affichage</b> propose une nouvelle partie (dans Soko-Ban : recommencer l'étage), confirmée dans le jeu quand une partie est en cours (A : oui, B : non), une manette débranchée en cours de partie met le jeu en pause avec un message et A reprend quand elle est rebranchée. Les vibrations sont coupées pendant les boîtes de dialogue, qui suspendent aussi la minuterie. Soko-Ban, jeu au tour par tour, a reçu une minuterie de 35 ms qui ne sert qu'à lire la manette ; les jeux sur grille (Soko-Ban, Blox, Grenouille) répètent le déplacement après un délai, comme une touche du clavier.

<table>
	<tr><th>Jeu</th><th>Se déplacer / viser</th><th>Actions</th><th>Vibrations</th></tr>
	<tr><td><b>Le Plombier</b> (PLOMBIER.EXE)</td><td>Stick gauche ou croix : Lorenzo avance tant qu'on les tient</td><td>A, B ou croix haut : sauter</td><td>Vie perdue, bloc POW, ennemi éliminé, phase terminée</td></tr>
	<tr><td><b>Grenouille</b> (FROGGER.EXE)</td><td>Croix ou stick : un bond par appui (répété lentement si tenu)</td><td>A : bond vers le haut</td><td>Grenouille perdue, nénuphar atteint, niveau réussi</td></tr>
	<tr><td><b>Machine à boule</b> (PINBALL.EXE)</td><td>LB / gâchette gauche / croix gauche : batteur gauche ; RB / gâchette droite / croix droite : batteur droit</td><td>A, croix bas ou stick vers le bas : ressort ; Y ou coup de stick : secouer (TILT)</td><td>Balle perdue, TILT, secousse, lancer, bumpers</td></tr>
	<tr><td><b>Bubble Shooter</b> (BUBBLE.EXE)</td><td>Stick gauche ou croix : tourner le canon ; LB / RB : réglage fin ; stick droit : visée directe</td><td>A ou croix haut : tirer</td><td>Grappe éclatée, plafond qui descend, partie perdue</td></tr>
	<tr><td><b>Coureur de filons</b> (LODERUNN.EXE)</td><td>Stick ou croix : courir, grimper, lâcher la corde</td><td>X / LB / gâchette gauche : creuser à gauche ; B / RB / gâchette droite : à droite ; A : devant soi</td><td>Coureur perdu, niveau réussi, gardien piégé ou enseveli, pépite</td></tr>
	<tr><td><b>Blox</b> (BLOX.EXE)</td><td>Croix ou stick : déplacer et descendre (répétition comme au clavier)</td><td>A / croix haut / RB : tourner ; B / LB : autre sens ; X / Y : chute</td><td>Lignes complètes, rangée de briques, partie perdue</td></tr>
	<tr><td><b>Astéroïde</b> (ASTEROID.EXE)</td><td>Le vaisseau vise la direction du stick ; la croix (ou LB, RB : demande 202) le fait tourner</td><td>A ou gâchette droite : tirer (tir continu si tenu) ; Y : démonstration (demande 202)</td><td>Vaisseau touché, astéroïde qui explose</td></tr>
	<tr><td><b>Baseball</b> (BASEBALL.EXE)</td><td>Stick, croix haut/bas, LB / RB : puissance du lancer</td><td>A : lancer au monticule, frapper au bâton</td><td>Contact du bâton, retrait sur trois prises, coup de circuit</td></tr>
	<tr><td><b>Soccer</b> (SOCCER.EXE)</td><td>Stick gauche analogique (sensibilité réglable) ou croix : déplacer le joueur</td><td>A : passe ou tacle ; X : centre ; B : tir (tenu : plus fort) ; Y / LB : changer de joueur</td><td>Buts, tacles, fautes</td></tr>
	<tr><td><b>Aviation de 1942</b> (1942.EXE)</td><td>Stick gauche analogique (sensibilité réglable) ou croix : piloter</td><td>A : tirer ; B ou X : looping</td><td>Avion abattu, bombardier ou forteresse abattus</td></tr>
	<tr><td><b>Invasion de l'espace</b> (INVADERS.EXE)</td><td>Stick ou croix : déplacer le canon</td><td>A : tirer</td><td>Canon détruit, vaisseau mère, envahisseur abattu</td></tr>
	<tr><td><b>Soko-Ban</b> (SOKOBAN.EXE)</td><td>Croix ou stick : marcher (répétition si tenu)</td><td>B : annuler un pas ; Y : recommencer ; LB / RB : étage précédent / suivant ; A : étage suivant une fois réussi</td><td>Caisse sur une cible, étage réussi</td></tr>
	<tr><td><b>Les bulles du marsien</b> (MARSIEN.EXE)</td><td>Stick gauche ou croix : courir</td><td>A ou croix haut : sauter ; B ou X : souffler une bulle</td><td>Ennemi pris ou aspiré dans la soucoupe, vie perdue, partie perdue</td></tr>
	<tr><td><b>Bataille de chars</b> (CHARS.EXE)</td><td>Croix ou stick gauche : rouler</td><td>A ou gâchette droite : tirer</td><td>Char du joueur détruit ou QG touché, ennemi détruit, bonus</td></tr>
	<tr><td><b>Test de conduite</b> (VOITURE.EXE, dossier Loisirs)</td><td>Stick gauche (direction proportionnelle) ou croix : diriger</td><td>Gâchette droite ou A : accélérer ; gâchette gauche ou B : freiner ; RB ou Y : monter un rapport ; LB ou X : descendre ; stick droit vers le haut : klaxon</td><td>Choc (voiture, arbre, poteau, maison)</td></tr>
	<tr><td><b>Flight</b> (FLIGHT.EXE, dossier Loisirs)</td><td>Stick gauche : manche (ailerons et profondeur) ; stick droit ou LB / RB : palonnier ; croix : comme les flèches</td><td>Gâchettes : gaz ; stick droit haut/bas : volets ; A : freins ; B : pilote automatique ; X : train ; Y : vue ; Affichage : carte ; Menu : pause</td><td>Écrasement, toucher des roues, décrochage</td></tr>
	<tr><td><b>TileMan</b> (TILEMAN.EXE, demande 161)</td><td>Croix, chapeau ou stick gauche : diriger le disque (comme les flèches)</td><td>A : s'arrêter dans son territoire, reprendre, nouvelle partie après la fin ; Menu : pause ; Affichage : nouvelle partie (confirmée par A, B ou Menu : non) ; tout bouton arrête la démonstration</td><td>Vie perdue, niveau réussi, grande zone conquise</td></tr>
	<tr><td><b>Échecs</b> (ECHECS.EXE, demande 158)</td><td>Croix ou stick : curseur de case (cadre rouge, en 2D comme en vue 3D ; répétition si tenu)</td><td>A : choisir la pièce puis la case d'arrivée ; B : annuler la sélection ; X : annuler le coup ; Y : vue 2D ou 3D ; Menu : nouvelle partie (A pour confirmer ; pas de pause aux échecs) ; Affichage : démonstration (tout bouton l'arrête)</td><td>Aucune</td></tr>
</table>

Correction de GAMEPAD.DLL faite à cette occasion : une manette débranchée puis rebranchée reprend sa place (son numéro) au lieu d'en prendre une nouvelle, même si elle revient sur un autre port USB ; on cherche d'abord la même manette au même endroit, puis une manette débranchée du même modèle (VID/PID), puis la première débranchée, puis une place libre.

Essais : chaque jeu a été joué dans QEMU avec le mode d'essai de GAMEPAD.DLL (<code>SET GAMEPAD=TEST</code> : la tablette USB de QEMU devient la manette 1, sa position donne le stick gauche, ses boutons A, B et X), et le débranchement et le rebranchement à chaud ont été essayés (<code>device_del</code> / <code>device_add</code> dans QMP) ; les modes <code>/TEST</code> du Plombier, de Grenouille, de Blox et des bulles du marsien ont été relancés et réussissent toujours. La croix, Menu, Affichage, les gâchettes, LB/RB et les vibrations, que la tablette ne peut pas produire, ont été vérifiés à la lecture du code et, pour plusieurs jeux, avec une copie d'essai qui faisait passer ces boutons par la tablette.

Le menu Manette (ici dans Bubble Shooter) :

<img width="640" height="480" alt="OS2-Zero : menu Manette de Bubble Shooter" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/GAMEMENU.png" />

Le Plombier joué à la manette :

<img width="640" height="480" alt="OS2-Zero : Le Plombier joué à la manette" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PLOMBPAD.png" />

Grenouille jouée à la manette (état de la manette dans le panneau) :

<img width="640" height="480" alt="OS2-Zero : Grenouille jouée à la manette (état de la manette dans le panneau)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/FROGPAD.png" />

Machine à boule : ressort tiré à la manette :

<img width="640" height="480" alt="OS2-Zero : Machine à boule : ressort tiré à la manette" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PINBPAD.png" />

Bubble Shooter : grappe éclatée à la manette :

<img width="640" height="480" alt="OS2-Zero : Bubble Shooter : grappe éclatée à la manette" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BUBBLPAD.png" />

Coureur de filons : pause par le bouton Menu :

<img width="640" height="480" alt="OS2-Zero : Coureur de filons : pause par le bouton Menu" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/LODEPAD.png" />

Blox joué à la manette :

<img width="640" height="480" alt="OS2-Zero : Blox joué à la manette" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BLOXPAD.png" />

Astéroïde joué à la manette :

<img width="640" height="480" alt="OS2-Zero : Astéroïde joué à la manette" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ASTERPAD.png" />

Baseball joué à la manette :

<img width="640" height="480" alt="OS2-Zero : Baseball joué à la manette" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BASEBPAD.png" />

Soccer : tir chargé avec B tenu :

<img width="640" height="480" alt="OS2-Zero : Soccer : tir chargé avec B tenu" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SOCCPAD.png" />

Aviation de 1942 jouée à la manette :

<img width="640" height="480" alt="OS2-Zero : Aviation de 1942 jouée à la manette" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/1942PAD.png" />

Invasion de l'espace jouée à la manette :

<img width="640" height="480" alt="OS2-Zero : Invasion de l'espace jouée à la manette" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/INVADPAD.png" />

Soko-Ban joué à la manette :

<img width="640" height="480" alt="OS2-Zero : Soko-Ban joué à la manette" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/SOKOPAD.png" />

Les bulles du marsien : bulles soufflées à la manette :

<img width="640" height="480" alt="OS2-Zero : Les bulles du marsien : bulles soufflées à la manette" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MARSPAD.png" />

<b>Nouveau : point d'interruption générique et adaptateurs Bluetooth.</b> GAMEPAD.DLL lit maintenant le point d'interruption d'un appareil USB pour tout programme : <code>UsbIntOpen(Hdl)</code> (export n° 21) met l'appareil en lecture continue (rend le numéro de la file, 1 ou 2, ou une erreur négative ; refusé pour une manette, servie par <code>GpPoll</code>), <code>UsbIntRead(Hdl, Tampon, Taille)</code> (n° 22) sert le contrôleur, vide les paquets arrivés (jusqu'à 8 tours de 1 ms tant que des paquets pleins arrivent) et rend les octets reçus, <code>UsbIntClose(Hdl)</code> (n° 23) arrête. Chaque file garde 4 Ko ; deux appareils au plus en même temps. Les <b>adaptateurs Bluetooth</b> (interface E0h/01h/01h, ou FFh/01h/01h chez Broadcom 0A5Ch et Apple 05ACh) sont reconnus : genre 13, « Adaptateur Bluetooth (HCI) », point d'interruption des événements HCI choisi. C'est ce que lit l'application <a href="Programmes-Outils-réseau#outils-réseau--bluetooth-appsbluetootpas-nouveau">Bluetooth</a> (Outils réseau). <b>Corrigé</b> : le numéro de génération d'un appareil rebranché (<code>Gen</code>) est de nouveau masqué à 16 bits (<code>And $FFFF</code>, comme dans le handle) : la constante avait disparu du source (<code>GenCtr And ;</code>), ligne qu'OS2PC acceptait sans signaler d'erreur. Les manettes (mode d'essai <code>GAMEPAD=TEST</code> avec la tablette de QEMU, MANETTE /TEST) donnent le même résultat qu'avec la version précédente.

<b>Nouveau : onduleurs (UPS) USB.</b> GAMEPAD.DLL reconnaît les <b>UPS USB de la classe HID Power Device</b> (CyberPower, APC, Eaton, Tripp Lite...) : quand la première collection d'application du descripteur de rapport d'une interface HID est un UPS (usage 84h:04h), une alimentation (84h:05h) ou un usage de la page 85h (Battery System), l'appareil reçoit le genre <b>14</b> (<code>K_UPS</code>), « Onduleur USB (HID Power Device) », au lieu d'« autre », et le point d'interruption IN de cette interface est retenu pour <code>UsbIntOpen</code>. Rien d'autre n'est lu par la DLL : c'est l'application <a href="Programmes-Système#système-os2-zero--ups-appsupspas-nouveau">UPS</a> (dossier Système OS2-Zero) qui relit le descripteur de rapport et les rapports par <code>UsbCtl</code> et <code>UsbIntRead</code>. Le <b>Gestionnaire de périphériques</b> range un tel UPS dans « Périphériques USB » avec le pilote « UPS.EXE (HID Power Device) sur GAMEPAD.DLL ». Rappel : dès qu'un programme ouvre GAMEPAD.DLL (<code>GpOpen</code> : Manette de jeu, Bluetooth, UPS...), les contrôleurs USB sont pris au BIOS et un clavier ou une souris USB émulés par le BIOS ne répondent plus (le clavier et la souris PS/2 restent) ; UPS ne touche pas à l'USB si l'option USB est décochée. Essais (QEMU) : UPS imité par <code>usb-redir</code> (vendeur 0764h) sur UHCI reconnu au genre 14 ; souris USB de QEMU toujours reconnue comme souris (genre 6).

## Caméras USB : CAMERA.DLL, Caméra et Gestionnaire de périphériques


OS2-Zero sait se servir des <b>caméras USB</b> de la classe vidéo (<b>UVC</b>) : l'<b>Anker PowerConf C200</b> et la plupart des webcams (Logitech, Microsoft LifeCam...). Le pilote est <b>CAMERA.DLL</b> (<code>DLL/CAMERA.PAS</code>) ; l'application <b>Caméra</b> (WEBCAM.EXE, dossier <b>Multimédia</b>) montre l'image, essaie la caméra et en donne les informations ; le <b>Gestionnaire de périphériques</b> liste maintenant les caméras et les autres périphériques USB branchés.

<ul>
	<li><b>Une seule pile USB</b> : CAMERA.DLL ne touche pas au matériel. La pile USB reste dans <b>GAMEPAD.DLL</b>, qui exporte maintenant une <b>couche USB générique</b> : <code>UsbDevCount</code>, <code>UsbDevInfo</code> (fiche d'un appareil : VID/PID, classe, vitesse, contrôleur, port, adresse, chaînes), <code>UsbCtl</code> (transfert de contrôle), <code>UsbStrOpen</code> / <code>UsbStrRead</code> / <code>UsbStrInfo</code> / <code>UsbStrClose</code> (flux <b>isochrones</b> et <b>en bloc</b>) et <code>UsbPoll</code>. Les flux passent par <b>EHCI</b> (USB 2.0, haute vitesse : 64 iTD, une par trame, jusqu'à 3 × 1024 octets par micro-trame) et <b>xHCI</b> (USB 3 : anneau de TRB isochrones ou normaux). Un appareil vidéo ou audio n'est plus pris pour une manette.</li>
	<li><b>CAMERA.DLL</b> lit les descripteurs de la classe vidéo (terminal caméra, unité de traitement, unités d'extension, formats MJPEG, YUY2 et NV12 ; H.264 listé seulement), négocie le flux (PROBE / COMMIT, 26, 34 ou 48 octets selon la version UVC), choisit le plus grand réglage de bande passante que le contrôleur accepte (3 × 1024 octets par micro-trame au plus sur EHCI), réassemble les images (en-têtes UVC, bit FID, fin d'image ; une image incomplète est jetée) et pilote les commandes de l'image : luminosité, contraste, teinte, saturation, netteté, gamma, balance des blancs, contre-jour, gain, fréquence du secteur, exposition, mise au point, zoom. Exports : <code>CamOpen</code>, <code>CamScan</code>, <code>CamCount</code>, <code>CamInfo</code>, <code>CamModeCount</code>, <code>CamMode</code>, <code>CamAltCount</code>, <code>CamAlt</code>, <code>CamDesc</code>, <code>CamStart</code>, <code>CamStop</code>, <code>CamPoll</code>, <code>CamGetFrame</code>, <code>CamStats</code>, <code>CamCtlCount</code>, <code>CamCtlInfo</code>, <code>CamCtlSet</code>, <code>CamClose</code>.</li>
	<li><b>Caméra</b> (WEBCAM.EXE) : fenêtre à l'apparence d'OS/2 Warp 3, menus <b>Fichier</b> (Enregistrer la photo BMP, l'image JPEG, le rapport, Quitter), <b>Caméra</b> (caméra 1 à 4, En marche, format suivant et précédent, valeurs par défaut des réglages, Rechercher les caméras), <b>Affichage</b> (les cinq vues) et <b>Aide</b>, avec des onglets et les boutons 1 à 4 (voyant vert : caméra en marche).</li>
	<li><b>Décodage</b> dans le programme : JPEG de base (Huffman, IDCT entière, sans virgule flottante, réduction 1/2, 1/4 ou 1/8 au-delà de 640 points de large), YUY2 et NV12 convertis directement ; un <b>fil de calcul</b> (<code>DosCreateThread</code>) reçoit et décode, et cède le processeur toutes les 12 ms pour que le bureau reste fluide.</li>
	<li><b>Photos</b> : P écrit <code>C:\PHOTOnnn.BMP</code> (pleine taille, 24 bits) ; en MJPEG, Fichier → Enregistrer l'image JPEG écrit l'image de la caméra telle quelle (<code>C:\PHOTOnnn.JPG</code>, avec les tables de Huffman normalisées quand la caméra les omet). Fichier → Enregistrer le rapport écrit tout dans <code>C:\CAMERA.TXT</code>.</li>
	<li><b>Branchement à chaud</b> : les caméras sont recherchées toutes les 2 secondes ; une caméra débranchée arrête le flux (« Aucune caméra »), rebranchée elle reprend toute seule.</li>
	<li><code>WEBCAM /TEST</code> fait l'essai complet sans fenêtre et l'écrit sur COM1 (<code>/TEST /CON</code> : sur la sortie standard) : c'est ce qui a servi aux essais automatiques.</li>
	<li><b>Gestionnaire de périphériques</b> : les périphériques USB branchés sont lus auprès de GAMEPAD.DLL ; les caméras vont dans la nouvelle catégorie <b>Cameras</b> (pilote CAMERA.DLL sur GAMEPAD.DLL), les manettes, claviers et souris USB dans <b>Entrée</b>, les autres (concentrateurs, stockage...) dans <b>Périphériques USB</b>, avec la vitesse, le contrôleur, le port, l'adresse, le VID:PID, le fabricant et le numéro de série. Les contrôleurs USB ne sont plus marqués « Aucun pilote » : leur pilote est GAMEPAD.DLL.</li>
	<li><b>VirtualBox</b> : Configuration → USB, contrôleur <b>USB 2.0 (OHCI + EHCI)</b> ou <b>USB 3.0 (xHCI)</b>, filtre pour la caméra (par exemple « Anker PowerConf C200 »), puis lancer Caméra.</li>
	<li><b>Limites</b> : pas de concentrateur (hub) USB externe ; pas de flux vidéo par OHCI ou UHCI (une caméra doit être sur EHCI ou xHCI) ; H.264 non décodé ; pas de son (l'interface audio de la caméra est listée, sans pilote).</li>
</ul>

<b>Corrigé (touches 1 à 4).</b> Les touches <b>1</b> à <b>4</b> de la fenêtre Caméra ne choisissaient pas la caméra : à cause d'un défaut d'OS2PC sur les plages de <code>Case</code> calculées (voir [Construction](Construction#os2pc--plage-de-case-calculée-ord0ord9-corrigé)), leur branche <code>Ord('1')..Ord('4')</code> envoyait le programme dans une autre branche. WEBCAM.EXE est recompilé avec OS2PC corrigé. La correction a été vérifiée par le programme d'essai du compilateur, pas encore avec une vraie caméra.

<b>Essais</b> : faits dans QEMU avec une caméra UVC émulée (redirection USB <code>usb-redir</code> vers un petit émulateur : 7 formats MJPEG et YUY2 de 160 × 120 à 1280 × 720, 13 commandes, 4 réglages de bande passante), sur EHCI et sur xHCI, en isochrone et en bloc ; pas encore avec une vraie caméra. <code>WEBCAM /TEST</code> donne dans les quatre cas « la caméra fonctionne », environ 30 images par seconde reçues dans chaque format, aucune image jetée et aucune erreur USB (par exemple sur xHCI en isochrone : 31 933 paquets, 18,3 Mo, 0 erreur, 0 paquet perdu). Les essais ont fait corriger le type des TRB isochrones du xHCI (type 5). Dans la fenêtre, sous QEMU sans accélération, le dessin de l'aperçu ralentit tout l'invité : la caméra montre alors de 3 à 16 images par seconde.

Caméra, vue Aperçu (image en direct de la caméra émulée, MJPEG 640 × 480) :

<img width="640" height="480" alt="OS2-Zero : Caméra, vue Aperçu" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CAMERA1.png" />

Vue Formats (formats, tailles et cadences ; Entrée démarre le format choisi) :

<img width="640" height="480" alt="OS2-Zero : Caméra, vue Formats" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CAMERA2.png" />

Vue Réglages (commandes de l'image envoyées à la caméra) :

<img width="640" height="480" alt="OS2-Zero : Caméra, vue Réglages" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CAMERA3.png" />

Vue Informations (fabricant, VID:PID, vitesse, contrôleur EHCI et port, classe vidéo) :

<img width="640" height="480" alt="OS2-Zero : Caméra, vue Informations" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CAMERA4.png" />

Vue Test après « Lancer l'essai » :

<img width="640" height="480" alt="OS2-Zero : Caméra, vue Test" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CAMERA5.png" />

L'objet Caméra dans le dossier Multimédia :

<img width="640" height="480" alt="OS2-Zero : dossier Multimédia avec Caméra" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CAMERA6.png" />

Le Gestionnaire de périphériques avec la catégorie Cameras :

<img width="640" height="480" alt="OS2-Zero : Gestionnaire de périphériques, catégorie Cameras" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DEVMGR_CAM.png" />

<b>Nouveau (optimiseur d'OS2PC).</b> WEBCAM.PAS (Caméra) et CAMERA.DLL sont compilés avec <code>{$OPTIMIZATION REGVAR,PEEPHOLE}</code> (boucles de conversion YUY2/NV12 et de décodage avec leurs variables dans ESI, EDI et EBX), et leurs petites routines d'accès à la mémoire sont en <code>Register</code> : WEBCAM.EXE 183 808 → 159 232 octets (−13 %), CAMERA.DLL 67 072 → 59 904 octets (−11 %). Essai dans QEMU (sans caméra) : la fenêtre s'ouvre, <code>WEBCAM /TEST</code> charge le pilote et la pile USB et signale l'absence de caméra comme avant ; pas encore d'essai avec une caméra.

## Multimédia : Audio numérique (DIGAUDIO.PAS), MDM.DLL et pilotes des cartes son


Le dossier <b>Multimédia</b> du bureau contient <b>Audio numérique</b>, l'application « Digital Audio » de MMPM/2 (le multimédia d'OS/2 Warp), et les sons du système ; un fichier <code>.WAV</code> ouvert depuis un dossier du bureau s'ouvre aussi dans Audio numérique. Tout est écrit en Pascal et compilé par OS2PC, avec trois nouveaux pilotes pour les cartes son les plus répandues.

<img width="640" height="480" alt="OS/2-0 : Audio numérique (lecture de DEMARRE.WAV) ouvert depuis le dossier Multimédia" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/AUDIONUM.png" />

<table>
	<tr><th>Élément</th><th>Rôle</th></tr>
	<tr><td><b>Audio numérique</b> (DIGAUDIO.PAS → DIGAUDIO.EXE)</td><td>Fenêtre de Warp : informations d'édition (partie affichée, sélection avec champs à flèches), boutons début, arrêt, pause, lecture, fin, enregistrement, position du média (position, longueur, temps d'enregistrement disponible), bouton du volume, forme d'onde (clic : position ; glisser ou Maj+clic : sélection ; curseur de lecture ; barre de défilement). Menus Fichier (nouveau, ouvrir, enregistrer, enregistrer sous : boîte avec unités, répertoires et fichiers WAV), Édition (annuler, couper, copier, coller, supprimer, tout sélectionner), Affichage (zoom), Options (effets sur la sélection ou tout le son : inverser, amplifier, atténuer, fondus entrant et sortant, écho, silence), Contrôle, Type (11 025, 22 050, 44 100 Hz ; 8 ou 16 bits ; mono ou stéréo : le son est converti), Aide. Clavier : Espace lecture/arrêt, Début, Fin, flèches (Maj : sélection), Suppr, Ctrl+X, C, V, Z, R. L'enregistrement remplace la sélection ou s'insère à la position. Fichiers WAV PCM 8 ou 16 bits, mono ou stéréo, jusqu'à 3 Mo de son.</td></tr>
	<tr><td><b>MDM.DLL</b> (DLL/MDM.PAS)</td><td>Le « Media Device Manager » de MMPM/2 : choix du pilote (variable <code>AUDIODRIVER</code> de CONFIG.SYS : SBAUDIO, ICHAUDIO, ESAUDIO ou NONE ; sans elle, détection), fil de flux qui remplit le tampon circulaire de la carte en convertissant le son au format de la carte (8/16 bits, mono/stéréo, changement de fréquence) avec le volume ; interface de chaînes MCI <code>mciSendString</code> pour l'appareil <code>waveaudio</code> (open, play, record, stop, pause, resume, seek, status, set, save, close, info, capability, sysinfo ; positions en millisecondes, échantillons ou octets ; <code>notify</code> poste MM_MCINOTIFY) et <code>mciGetErrorString</code> ; points d'entrée internes MDMPLAY, MDMRECORD, MDMSTOP, MDMPAUSE, MDMPOSITION, MDMSTATE, MDMVOLUME, MDMAUDIOINFO, MDMCARDFORMAT, et MDMSTREAM, MDMFEED pour jouer en flux un son produit au fur et à mesure (Lecteur MP3).</td></tr>
	<tr><td><b>SBAUDIO.DLL</b> (DLL/SBAUDIO.PAS)</td><td>Creative Sound Blaster 1.x, 2.0, Pro, 16 (et AWE32/64, compatibles) : DSP aux ports 220h à 280h (ou variable <code>BLASTER</code>), version du DSP, DMA ISA 8 bits et 16 bits du 8237 en mode auto-initialisé, mélangeur ; SB16 : 8/16 bits, mono/stéréo, 5 000 à 44 100 Hz.</td></tr>
	<tr><td><b>ICHAUDIO.DLL</b> (DLL/ICHAUDIO.PAS)</td><td>AC'97 des jeux de composants Intel (ICH à ICH7, 440MX) et compatibles (nVidia nForce, AMD-8111) : recherche sur le bus PCI, remise à zéro du lien AC'97, codec (volumes, fréquence variable VRA), bus maître avec une liste de 32 descripteurs parcourue en boucle ; lecture et enregistrement.</td></tr>
	<tr><td><b>ESAUDIO.DLL</b> (DLL/ESAUDIO.PAS)</td><td>Ensoniq AudioPCI ES1370 (Sound Blaster PCI 64) : bus maître PCI, canaux DAC2 (lecture) et ADC (enregistrement) en boucle, diviseur de fréquence, codec AK4531 ; lecture et enregistrement.</td></tr>
</table>

Un pilote de carte son est une DLL à un seul point d'entrée, <code>AUDIOSTRATEGY</code> (ordinal 1), qui reçoit un paquet de requête comme un pilote de périphérique d'OS/2 : détecter, ouvrir (format demandé → format de la carte, tampon circulaire de 64 Ko pris dans le tas du noyau, en mémoire basse : convient au DMA ISA et au bus maître PCI), démarrer, position, arrêter, volume, fermer. La position est lue dans la carte (compteur du 8237, CIV/PICB de l'AC'97, compteur de trame de l'ES1370) : les pilotes n'ont pas besoin des interruptions. Un programme de Presentation Manager n'étant pas préempté, MDM.DLL alimente aussi le tampon quand le programme demande la position du flux.

<img width="640" height="480" alt="OS/2-0 : le dossier Multimédia du bureau (Audio numérique, Lecteur MP3, Notator for OS2-Zero, sons)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MULTIMEDIA.png" />

Le noyau donne maintenant aux processus de grands blocs de mémoire (KrnTaskCtl 15 à 17 : mémoire physique au-delà de 16 Mo, vue à la même adresse, rendue à la fin du processus) : DOSCALLS.DLL les utilise pour DosAllocMem à partir de 64 Ko, au lieu du petit tas du noyau. Le programme <b>DLL/TESTMDM.PAS</b> vérifie MDM.DLL et le pilote (41 vérifications : lecture à 11 025, 22 050 et 44 100 Hz en 8 et 16 bits, mono et stéréo, pause, reprise, arrêt, chaînes MCI, enregistrement, sauvegarde et relecture d'un WAV) ; avec QEMU, <code>-audiodev wav</code> recueille le son produit :

<pre>qemu-system-i386 -m 64 -cdrom IMAGE/OS2CD.ISO -boot d -audiodev wav,id=son,path=sortie.wav -device sb16,audiodev=son
qemu-system-i386 -m 64 -cdrom IMAGE/OS2CD.ISO -boot d -audiodev pa,id=son -device AC97,audiodev=son
qemu-system-i386 -m 64 -cdrom IMAGE/OS2CD.ISO -boot d -audiodev pa,id=son -device ES1370,audiodev=son</pre>

Les sons <b>DEMARRE.WAV</b> (carillon, 22 050 Hz, 16 bits, mono) et <b>CLOCHE.WAV</b> (11 025 Hz, 8 bits, stéréo) de <b>IMAGE/SONS</b> sont des sons originaux synthétisés. Écrire ces programmes a fait apparaître d'autres pièges d'OS2PC : <code>Detect</code> (constante de l'unité Graph) et <code>Mem</code> (tableau de Turbo Pascal) sont des noms réservés qui ne peuvent pas nommer une fonction ou une variable.

<b>Corrigé (demande 167) : retard des flux MDMSTREAM.</b> Un programme qui joue en flux (<code>MDMSTREAM</code>, <code>MDMFEED</code> : jeux avec musique, émulateurs, lecteurs) entendait ses bruitages avec près d'une demi-seconde de retard. MDM.DLL remplissait <b>tout</b> l'anneau de la carte (64 Ko, soit 0,37 s à 44 100 Hz, 16 bits, stéréo) : quand le programme n'avait pas encore écrit la suite, il complétait par du silence, et le son écrit ensuite passait derrière ce silence. Le retard était donc celui de l'anneau de la carte plus l'avance du programme. MDM.DLL fait maintenant ceci :

<ul>
	<li>Tout le son que le programme a déjà annoncé par <code>MDMFEED</code> est copié aussitôt dans la carte (jusqu'aux 7/8 de l'anneau). Le silence, en revanche, n'est ajouté que pour garder une <b>petite avance</b> : <b>40 ms</b> par défaut (AC'97, AudioPCI), <b>60 ms</b> avec la Sound Blaster, dont le DMA avance par blocs. Cette marge se règle par <code>SET AUDIOLEAD=ms</code> dans CONFIG.SYS (de 10 à 300). Le retard d'un bruitage est donc l'avance que le programme choisit lui-même, et le son déjà écrit protège autant qu'avant contre un dessin qui prive le fil du flux du processeur.</li>
	<li>Le son déjà joué est effacé derrière la carte. Si le fil de MDM passe trop tard, la carte joue ce silence (et non un vieux morceau de l'anneau), puis l'écriture repart de la position de la carte.</li>
	<li>La position rendue par <code>MDMFEED</code> et <code>MDMPOSITION</code> compte exactement le silence ajouté. MDM garde la liste des silences pas encore joués, alors qu'avant il les retirait dès leur écriture, avec jusqu'à 0,37 s d'erreur.</li>
	<li>Une position de la carte qui recule est écartée : si la carte semble avoir avancé de plus des 7/8 de l'anneau d'un coup alors qu'elle n'a pas pu jouer autant depuis la lecture précédente (horloge du système, + 0,1 s), MDM ignore cette lecture. ICHAUDIO.DLL lisait CIV puis PICB ; si le contrôleur changeait de descripteur entre les deux lectures, la position reculait d'un bloc et MDM croyait que la carte avait fait un tour d'anneau entier. Il réécrivait alors 0,37 s, presque tout en silence : c'est l'explication la plus probable des trous de 0,36 à 0,37 s (exactement un anneau) entendus de temps en temps dans la musique, qui ont disparu. ICHAUDIO relit maintenant PICB si CIV a changé.</li>
</ul>

L'interface ne change pas (mêmes points d'entrée, mêmes paramètres). <code>MDMPLAY</code> et les commandes MCI gardent leur fonctionnement (seul l'écart des positions qui reculent les concerne aussi) : TESTMDM donne le même résultat qu'avant (36 essais réussis ; les 4 essais d'enregistrement échouent avant comme après, la sortie WAV de QEMU n'ayant pas d'entrée). Mesures réelles dans QEMU (sortie <code>-audiodev wav</code>), Mahjongg avec la musique, 10 touches Entrée et Échap. Le retard est compté depuis la touche jusqu'au bruitage dans le fichier WAV ; sans musique, par <code>MDMPLAY</code>, il est de 25 ms. « Après » comprend aussi le réglage de Mahjongg (91 ms d'avance au lieu de 0,15 s) ; avec la seule correction de MDM, il était de 230 ms (AC97) :

<table>
	<tr><th>Carte (pilote)</th><th>Avant</th><th>Après</th></tr>
	<tr><td>AC97 (ICHAUDIO)</td><td>488 ms (442 à 512)</td><td>127 ms (120 à 140)</td></tr>
	<tr><td>Sound Blaster 16 (SBAUDIO)</td><td>580 ms (569 à 592)</td><td>137 et 146 ms (115 à 160)</td></tr>
	<tr><td>ES1370 (ESAUDIO)</td><td>568 ms (554 à 582)</td><td>124 ms (113 à 140)</td></tr>
</table>

Continuité (silences de plus de 3 ms dans le fichier WAV) :

<ul>
	<li><b>Mahjongg laissé seul 200 s</b> (AC97) : avant, 3 trous de 361 à 370 ms ; après, aucun.</li>
	<li><b>Essai de 52 s</b> (touches, trois nouvelles donnes, menus) : avant, un trou de 44 ms (AC97) ; après, aucun avec les trois cartes.</li>
	<li><b>Les bulles du marsien</b> : retard d'une bulle de 522 ms avant et de 261 ms après (325 ms avec la seule correction de MDM). Les 40 premières secondes de jeu avec la musique avaient 8 trous (jusqu'à 331 ms) ; il n'y en a plus aucun.</li>
	<li><b>Lecteur MP3</b> (AURORE.MP3, AC97) : avant, 407 ms de silence au départ et 198 silences pendant le morceau (saccades) ; après, 75 ms au départ et seulement les 14 silences de la musique elle-même, qu'on retrouve aux mêmes endroits avant la correction. La fin du morceau est toujours détectée.</li>
</ul>

Les programmes à flux profitent de la correction sans que leur source change : L'Apocalypse des Smilings, Test de conduite, émulateurs (NES, PS1, Amiga, Apple II, Atari ST, C64), Lecteur MP3, Visionneuse vidéo, Téléviseur. Avec la seule correction de MDM, le retard a baissé de 0,26 s dans Mahjongg (de 488 à 230 ms) et de 0,2 s dans Les bulles du marsien ; ces deux jeux ont aussi été ajustés (voir [Jeux](Programmes-Jeux)). Parmi les programmes non modifiés, seul le Lecteur MP3 a été essayé (plus haut).

<b>Nouveau (demande 174) : mélangeur, égaliseur et sons du système dans MDM.DLL.</b> L'objet <a href="Programmes-Système#son-soundpas-nouveau-demande-174">Son</a> de Configuration du système règle le son de tout le système. Ce travail est fait par MDM.DLL, dont les données sont globales (une seule copie pour tous les processus) :

<ul>
	<li><b>Mélangeur</b> (nouveau point d'entrée <code>MDMMIXER</code>, ordinal 113 : lire, écrire, enregistrer, relire, voies de la carte, mesure de l'égaliseur, hôte des sons) : volume général, balance, coupure, volume du son numérique, de chaque source analogique et des sons du système, et les onze gains de l'égaliseur ; gardés dans OS2.INI (<code>MMPM2_Son</code>, clé <code>MELANGEUR</code>) et relus au premier appel. Le volume général, la balance et le son numérique sont appliqués par MDM.DLL à chaque trame qu'elle écrit dans l'anneau de la carte (loi en carré : 50 % = -12 dB), en plus du volume propre du programme (<code>MDMVOLUME</code>) : le résultat est le même sur les trois cartes et agit sur les programmes déjà lancés. Les voies générale et numérique de la carte sont mises une fois à 0 dB (l'AC'97 de QEMU lit le registre PCM 18h comme une atténuation et ne l'applique qu'à une écriture faite pendant la lecture) ; les sources analogiques passent par la nouvelle commande 9 <code>MELANGEUR</code> des pilotes (ICHAUDIO : registres 02h, 12h, 10h, 0Eh ; SBAUDIO : registres 30h-3Fh de la SB16, quartets de la SB Pro ; ESAUDIO : AK4531), la voie -1 rendant les voies présentes.</li>
	<li><b>Égaliseur</b> : dix filtres en cloche (formules RBJ, une octave, Q 1,41) de 31 Hz à 16 kHz et la préamplification, calculés à la fréquence de la carte (une bande au-dessus de 0,45 × la fréquence est sautée), coefficients en virgule fixe Q28 et sommes sur 64 bits (routine <code>EqRun</code> en assembleur) ; une bande à 0 dB n'est pas calculée. Le temps passé est compté par RDTSC (lu par <code>MDMMIXER</code> 6) : environ 6 % du processeur dans QEMU sans KVM pour dix bandes à 44 100 Hz stéréo.</li>
	<li><b>Sons du système</b> (nouveaux points d'entrée <code>MDMSYSSOUND</code>, ordinal 114, et <code>MDMSOUNDFILE</code>, ordinal 115) : un WAV par événement (OS2.INI, <code>MMPM2_AlarmSounds</code>), au plus 128 Ko. Quand un son joue déjà, le son du système lui est superposé dans le mélange ; sinon il est joué par un fil de lecture du bureau : PMSHELL s'inscrit comme hôte (<code>MDMMIXER</code> 11 avec sa fenêtre et le message <code>WM_SYSSOUND</code>, 1174h) et MDM.DLL lui poste le son, pour que le fil n'appartienne pas à un programme qui se termine. PMWIN cherche <code>MDMSYSSOUND</code> par DosQueryProcAddr au premier besoin (pas d'importation : PMWIN marche sans MDM.DLL) ; sans carte, sans fichier ou sons désactivés, <code>WinAlarm</code> fait le bip comme avant.</li>
	<li><b>Balance</b> : SBAUDIO et ESAUDIO ouvraient la carte en mono pour un son mono, et la balance n'avait alors aucun effet. MDM.DLL demande maintenant toujours la stéréo ; si la carte doit pour cela baisser la fréquence (Sound Blaster Pro), elle rouvre en mono.</li>
	<li><b>Corrigé</b> : les appels de MDM.DLL vers une fonction exportée par une autre DLL (adresse obtenue par DosQueryProcAddr : <code>WinPostMsg</code> pour la notification MCI <code>MM_MCINOTIFY</code>) empilaient les paramètres dans l'ordre inverse de la convention des exportations d'OS2PC (premier paramètre au sommet de la pile, comme pour <code>MDMAUDIOINFO</code> dans DEVMGR plus bas) : la notification partait avec la fenêtre et le message intervertis. CallPas4 et CallPas6 empilent maintenant le dernier paramètre d'abord.</li>
</ul>

Mesures (QEMU, <code>-audiodev wav</code>, <code>SOUND /TEST</code>) : mêmes résultats avec l'AC'97, la SB16 et l'ES1370 (général 50 % : -12,1 dB ; coupure : un silence de 2,0 s et aucun autre trou ; balance : une voie muette ; égaliseur 1 kHz +12 dB : +11,8 dB) ; détail dans la page de l'objet Son. Le schéma 27 de l'application <a href="Architecture">Architecture</a> (« Son (MDM.DLL) ») montre ce chemin.

<img width="640" height="480" alt="OS2-Zero : schéma Son (MDM.DLL) de l'application Architecture" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ARCHITEC_SON.png" />

<b>Corrigé (demande 305) : son à 48 000 Hz muet ou coupé avec l'AC'97.</b> La routine <code>MulDiv</code> de MDM.DLL (A × B / C « sans dépasser 32 bits ») calculait le reste <code>(A Mod C) × B</code> sur 32 bits ; il déborde dès que B et C dépassent 46 340 (46 341² > 2³¹). Elle sert à convertir les trames de la carte en trames du programme (<code>PlayPos</code>, donc <code>MDMPOSITION</code> et <code>MDMFEED</code>) et à calculer la fin d'un son (<code>NeedDev</code> de <code>MDMPLAY</code>). Les deux fréquences valent 48 000 Hz quand un programme joue à 48 000 Hz sur une carte à fréquence variable (ICHAUDIO avec VRA, ESAUDIO) :

<ul>
	<li><b>Flux</b> (<code>MDMSTREAM</code>) : pendant 7 % de chaque seconde (reste de plus de 44 739 trames), la position jouée reculait d'environ 1,86 s, ou retombait à 0 pendant les deux premières secondes. Le <a href="Programmes-Multimédia#téléviseur-tvpas">Téléviseur</a>, qui ne garde que 0,7 s d'avance, croyait alors avoir trop d'avance et jetait le son : muet après la première seconde.</li>
	<li><b>Son entier</b> (<code>MDMPLAY</code>) : un son de 48 000 Hz dont la durée dépasse un nombre entier de secondes de plus de 0,932 s s'arrêtait tout de suite (fin calculée négative) : aucun son.</li>
</ul>

La Sound Blaster 16 (44 100 Hz au plus : 44 099 × 48 000 < 2³¹) restait juste sous la limite, d'où un défaut propre à l'AC'97. Le reste se calcule maintenant sur 64 bits (IMUL donne EDX:EAX, IDIV le divise ; son quotient est plus petit que B, la division ne peut pas déborder). Mesures dans QEMU (<code>-device AC97</code>, <code>-audiodev wav</code>) : un flux de 3 s à 48 000 Hz rendait à la fin une position de 205 748 octets au lieu d'environ 565 000 (564 876 après) ; un son de 47 000 trames à 48 000 Hz par <code>MDMPLAY</code> donnait 0 s de son (1,00 s après) ; le Téléviseur rejoue son son (voir sa page). Avec la SB16, mêmes positions qu'avant (563 288 octets pour le même flux) ; 44 100 et 22 050 Hz n'étaient pas touchés. Les autres programmes à 48 000 Hz (Lecteur MP3, Visionneuse vidéo, émulateurs) profitent de la correction sans changer.

## Carte son : détection, Gestionnaire de périphériques et installation


Sous VirtualBox (Sound Blaster 16 configurée), le Gestionnaire de périphériques ne montrait aucune carte son, l'installation ne proposait pas de choisir la Sound Blaster et le son pouvait manquer sans explication. Quatre causes ont été corrigées :

<ul>
	<li><b>DEVMGR.EXE</b> appelait <code>MDMAUDIOINFO</code> de MDM.DLL (chargée par DosLoadModule) en empilant les deux paramètres dans le mauvais ordre : les exportations d'une DLL d'OS2PC suivent la convention _System (premier paramètre au sommet de la pile, pile nettoyée par l'appelant). MDM.DLL écrivait donc le nom de la carte dans un tampon de longueur nulle, et la catégorie Multimédia restait vide même quand la carte jouait. La carte détectée s'affiche maintenant (« Carte son Sound Blaster », SBAUDIO.DLL) ; sans carte, une ligne rouge « Carte son : aucune detectee » donne les ressources attendues (ISA 220h, IRQ 5, DMA 1/5, ou PCI AC'97 et AudioPCI) et la raison donnée par chaque pilote. Le menu <b>Périphériques → Rechercher une carte son</b> relance la détection sans redémarrer.</li>
	<li><b>MDM.DLL</b> ne cherchait la carte qu'une fois : un échec restait définitif jusqu'au redémarrage. Elle note maintenant la raison de chaque pilote essayé (DLL non chargée, point d'entrée absent, carte absente, message du pilote), réessaie seule toutes les 10 s (six fois au plus) tant qu'aucune carte n'est trouvée, et retombe sur les autres pilotes si celui de <code>AUDIODRIVER</code> échoue. Nouveau point d'entrée <code>MDMDETECT</code> (ordinal 111) : relance la détection et rend le même texte que <code>MDMAUDIOINFO</code>, avec la raison quand il n'y a pas de carte.</li>
	<li><b>SBAUDIO.DLL</b> remet le DSP à zéro de façon plus tolérante : trois essais, attente de l'octet AAh pendant 20 000 lectures puis jusqu'à 60 ms (DosSleep), octets parasites ignorés ; un port qui lit FFh est abandonné tout de suite (aucune carte). En cas d'échec, la raison est précise : DSP muet (avec les octets lus aux ports 22Eh et 22Ah), tas du noyau plein pour le tampon DMA de 128 Ko, tampon au-delà de 16 Mo.</li>
	<li><b>INSTALL.EXE</b> : la page Configuration du système proposait seulement « Aucun » ou « Sound Blaster » pour le Multimédia, et le choix n'était pas écrit dans CONFIG.SYS (seules les lignes <code>REM</code> l'étaient). Le choix est maintenant : Détection automatique (par défaut), Sound Blaster 16, Intel AC'97 (ICH), Ensoniq AudioPCI ou Aucun ; il écrit <code>SET AUDIODRIVER=SBAUDIO</code> et <code>SET BLASTER=A220 I5 D1 H5 T6</code> (Sound Blaster), <code>SET AUDIODRIVER=ICHAUDIO</code>, <code>ESAUDIO</code> ou <code>NONE</code>. Sur un système déjà installé, il suffit d'ajouter ces deux lignes à <code>C:\CONFIG.SYS</code> (ou de retirer le <code>REM</code>).</li>
</ul>

<img width="640" height="480" alt="OS2-Zero : le Gestionnaire de périphériques montre la carte Sound Blaster 16 et son pilote SBAUDIO.DLL" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DEVMGR_SB16.png" />

<img width="640" height="480" alt="OS2-Zero : sans carte son, le Gestionnaire de périphériques donne la raison de chaque pilote" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DEVMGR_SANS_SON.png" />

<img width="640" height="480" alt="OS2-Zero : Périphériques, Rechercher une carte son" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/DEVMGR_RECHERCHE_SON.png" />

## OpenGL (OPENGL.DLL) et Essai OpenGL (APPS/GLTEST.PAS)


OS/2-0 a maintenant <b>OpenGL 1.1</b> : <b>OPENGL.DLL</b> (DLL/OPENGL.PAS) est un rendu logiciel porté de l'OPENGL32.DLL de <a href="https://github.com/gladir/Pasdows95">Pasdows 95</a> (moteur de rastérisation et couche GL de son noyau VMM32), avec l'interface de Presentation Manager de l'OpenGL d'OS/2 Warp (<b>PGL</b>) à la place de WGL : <code>pglChooseConfig</code> (attributs PGL_RGBA, PGL_DOUBLEBUFFER, PGL_DEPTH_SIZE…), <code>pglQueryConfigs</code>, <code>pglCreateContext</code>, <code>pglMakeCurrent(hab, hgc, hwnd)</code>, <code>pglSwapBuffers(hab, hwnd)</code> (tampon arrière recopié dans la zone client par <code>GpiDrawBits</code> en 24 bits), <code>pglDestroyContext</code>, <code>pglGetCurrentContext</code>, <code>pglQueryVersion</code>… : 389 fonctions exportées (371 <code>gl*</code>, 18 <code>pgl*</code>).

<ul>
	<li>Sommets par glBegin/glEnd et tableaux de sommets (glDrawArrays, glDrawElements, glInterleavedArrays), piles de matrices, 8 lumières et matériaux, brouillard, découpage, textures 2D corrigées en perspective (deux unités), tampon Z de 24 bits, test et mélange alpha, glScissor, glPushAttrib, glGet*, glReadPixels et glDrawPixels.</li>
	<li>Les tampons suivent la taille de la fenêtre (agrandir la fenêtre les recrée).</li>
	<li>Comme dans Pasdows, les listes d'affichage, l'accumulation, le stencil, les évaluateurs, le mode sélection et <code>pglUseFont</code> sont acceptés sans effet ; seul le mode RVB existe (pas d'index de couleur).</li>
	<li>Les paramètres flottants suivent la convention de Pasdows : un <code>float</code> est passé par ses 32 bits IEEE (LongInt), un <code>double</code> en deux LongInt (bas, haut).</li>
	<li>PMGPI.DLL a un chemin rapide pour <code>GpiDrawBits</code> d'une image de 24 bits par pel (sans étirement) : la recopie de chaque image est environ trois fois plus rapide.</li>
</ul>

L'objet <b>Essai OpenGL</b> du dossier <b>Multimédia</b> (GLTEST.EXE, l'exemple de Pasdows réécrit pour Presentation Manager) dessine un cube texturé et éclairé (glBegin/glEnd), une pyramide en tableaux de sommets (glDrawElements), un sol dans le brouillard et un carré translucide (mélange alpha), en double tampon ; Échap ou la fermeture de la fenêtre pour quitter. Il écrit dans le journal le nom du rendu et, après 30 images, l'erreur GL (0).

<img width="640" height="480" alt="OS/2-0 : Essai OpenGL (cube texturé et éclairé, pyramide, sol dans le brouillard, carré translucide)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OPENGL_GLTEST.png" />

<b>Corrigé (OPENGL.DLL, 15 et 16 bits par pixel).</b> Dans <code>RtPut</code> (écriture d'un pixel dans la cible de rendu), une parenthèse mal placée (<code>... Or)</code> puis <code>((C Shr 3) And $1F);</code> à la ligne suivante) faisait que le dernier <code>Or</code> n'avait pas d'opérande : OS2PC l'acceptait sans message et le combinait avec une valeur quelconque, et la composante bleue était perdue. Les couleurs étaient donc fausses dans les modes 5:6:5 et 5:5:5 ; les modes 8, 24 et 32 bits n'étaient pas touchés. Le défaut a été trouvé quand OS2PC a commencé à refuser un opérande manquant (voir [Construction](Construction)).

<b>Nouveau (demande 376, OpenGL) : optimisations de registres d'OS2PC.</b> OPENGL.DLL est compilée avec <code>{$OPTIMIZATION REGVAR,PEEPHOLE}</code> et 73 de ses routines reçoivent leurs paramètres dans les registres (<code>Register</code>) ; les boucles les plus chaudes ont été reprises sans changer un seul calcul : effacement (<code>glClear</code>) par <code>REP STOSD</code>, recopie 32 → 24 bits de <code>pglSwapBuffers</code> en assembleur, <code>glReadPixels</code> par mots de 32 bits, chemin rapide des triangles sans appel par point, nouveau chemin exact pour les surfaces éclairées avec spéculaire et pour les deux unités de texture (au lieu d'un appel à <code>D3DPixel</code> par point, une dizaine d'appels chacun), attributs inutiles non interpolés, arrondi <code>DRound</code> sans ses bornes pour les petits nombres. Le dessin est <b>identique au point près</b> : les CRC-32 des images sont les mêmes avant et après (voir le tableau). OPENGL.DLL passe de 243 712 à 224 256 octets. Détails techniques : <a href="Construction#os2pc--optimiseur-optimization-regvar-et-directive-register-nouveau">Construction</a>.

<b>Nouveau : banc d'essai <code>GLTEST /BENCH</code>.</b> Lancé de l'invite de commandes, GLTEST ouvre sa fenêtre, dessine 11 scènes qui passent par toutes les parties d'OPENGL.DLL, deux fois, puis se ferme sans attendre. Pour chaque scène, il écrit dans le journal (COM1) une ligne <code>GLBENCH nom : T ms, crc XXXXXXXX</code> : T est le temps de dessin (<code>DosQuerySysInfo</code>, en millisecondes) et le CRC-32 est celui de l'image lue par <code>glReadPixels</code> ; puis le total de chaque tour et l'erreur GL. <code>GLTEST /BENCHV</code> écrit en plus le CRC de chacune des 40 images de la première scène. Mesures dans QEMU (<code>-icount shift=1</code> : temps de l'invité, le même d'un essai à l'autre ; zone client de 384 × 288), tour 1 (le tour 2 donne les mêmes temps à 1 % près et les mêmes CRC) :

<table>
<tr><th>Scène (<code>GLBENCH</code>)</th><th>Contenu</th><th>Avant</th><th>Directive seule</th><th>Après</th></tr>
<tr><td>scene</td><td>Scène de GLTEST (40 images : cube, pyramide, sol, carré translucide ; éclairage avec spéculaire, brouillard)</td><td>6 910 ms</td><td>4 030 ms</td><td>2 210 ms</td></tr>
<tr><td>recopie</td><td>40 <code>pglSwapBuffers</code></td><td>1 790 ms</td><td>1 400 ms</td><td>840 ms</td></tr>
<tr><td>effacement</td><td>100 <code>glClear</code> (couleur et Z)</td><td>1 740 ms</td><td>1 380 ms</td><td>60 ms</td></tr>
<tr><td>gouraud</td><td>400 triangles de Gouraud × 5 images</td><td>990 ms</td><td>630 ms</td><td>360 ms</td></tr>
<tr><td>textures</td><td>20 carrés texturés, 4 modes de texture, 5 formats</td><td>820 ms</td><td>540 ms</td><td>360 ms</td></tr>
<tr><td>eclairage</td><td>Grille 16 × 16 éclairée par 3 lumières (directionnelle, ponctuelle, projecteur), spéculaire</td><td>1 100 ms</td><td>730 ms</td><td>390 ms</td></tr>
<tr><td>melange</td><td>4 fonctions de mélange, test alpha, brouillard EXP2</td><td>1 850 ms</td><td>1 040 ms</td><td>740 ms</td></tr>
<tr><td>lignes</td><td>Lignes, lignes brisées, points, <code>glPolygonMode</code></td><td>1 660 ms</td><td>1 320 ms</td><td>850 ms</td></tr>
<tr><td>multitexture</td><td>Deux unités de texture</td><td>790 ms</td><td>550 ms</td><td>280 ms</td></tr>
<tr><td>pixels</td><td>20 <code>glDrawPixels</code> et 10 <code>glReadPixels</code></td><td>930 ms</td><td>590 ms</td><td>320 ms</td></tr>
<tr><td>tableaux</td><td><code>glInterleavedArrays</code>, <code>glDrawElements</code>, <code>glScissor</code>, <code>glDrawArrays</code></td><td>1 480 ms</td><td>1 000 ms</td><td>650 ms</td></tr>
<tr><td><b>total</b></td><td>11 scènes (tour complet, avec la préparation : 28 470 → 19 640 → 11 490 ms)</td><td><b>20 060 ms</b></td><td><b>13 210 ms</b></td><td><b>7 060 ms</b></td></tr>
</table>

CRC-32 (les mêmes avant, avec la directive seule et après, dans les deux tours) : scene 515EED32, recopie 00000000 (la recopie ne lit pas l'image), effacement 441C5824, gouraud 145084DA, textures 18B15759, eclairage B0B010F0, melange 9B8859EC, lignes 727DC900, multitexture D5DBEB52, pixels 0536B003, tableaux 667EEA3C ; erreur GL 0. En usage normal (QEMU sans <code>-icount</code>, 40 secondes après le lancement de GLTEST), l'essai en était à l'image 100 avant et à l'image 400 après. Captures (vraies captures d'OS2-Zero dans QEMU, à des instants différents de l'animation) : avant, puis après.

<img width="640" height="480" alt="OS2-Zero : Essai OpenGL avec l'ancienne OPENGL.DLL (avant la demande 376)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OPENGL_AVANT376.png" />

<img width="640" height="480" alt="OS2-Zero : Essai OpenGL avec la nouvelle OPENGL.DLL (optimisations de registres d'OS2PC, demande 376)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OPENGL_APRES376.png" />
