Les applications principales d'OS2-Zero : l'**Explorateur OS2-Zero** (dossier Productivité et menu du bureau), la **Calculatrice**, **Paint**, **WorDium** (traitement de texte), **Excelsior** (tableur) et **Outlink** (courrier), rangés dans le dossier Productivité ; le **Navigateur Web**, sur le bureau et dans le dossier Système OS2-Zero ; le **Gestionnaire des tâches**, ouvert par Ctrl+Alt+Suppr (Sécurité d'OS/2).

**Sur cette page :**

- [Calculatrice (CALC.PAS)](#calculatrice-calcpas)
- [Explorateur OS2-Zero (EXPLORER.PAS)](#explorateur-os2-zero-explorerpas)
- [Paint (APPS/PAINT.PAS) : dessin bitmap](#paint-appspaintpas--dessin-bitmap)
- [WorDium (WORDIUM.PAS) : traitement de texte](#wordium-wordiumpas--traitement-de-texte)
- [Excelsior (EXCELSIO.PAS) : tableur](#excelsior-excelsiopas--tableur)
- [Outlink (OUTLINK.PAS) : courrier IMAP, POP3 et SMTP](#outlink-outlinkpas--courrier-imap-pop3-et-smtp)
- [Gestionnaire des tâches (TASKMGR.PAS)](#gestionnaire-des-tâches-taskmgrpas)
- [Navigateur Web (BROWSER.PAS)](#navigateur-web-browserpas)

## Calculatrice (CALC.PAS)


OS/2 Warp 3 n'avait pas de calculatrice. OS/2-0 en a une : celle de Pasdows 95 (<code>APPS/CALC.PAS</code>, programme Win32), portée vers l'API d'OS/2 et l'apparence de Warp. Elle est dans le nouveau dossier <b>Productivité</b> de Système OS2-Zero (objet <b>Calculatrice</b>) ; <code>CALC</code> à l'invite de commandes la lance aussi. Le programme d'installation la copie toujours.

<img width="640" height="480" alt="OS/2-0 : la Calculatrice, ouverte depuis le dossier Productivité du bureau" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CALCULATRICE.png" />

<table>
	<tr><th>Élément</th><th>Pasdows 95 (Win32)</th><th>OS/2-0 (Presentation Manager)</th></tr>
	<tr><td>Fenêtre</td><td>RegisterClassA, CreateWindowExA, AdjustWindowRect</td><td>WinRegisterClass, WinCreateStdWindow (titre, menu système, réduction, liste des fenêtres, bordure de dialogue : taille fixe), taille du cadre calculée par WinQueryWindowRect</td></tr>
	<tr><td>Menus</td><td>CreateMenu, AppendMenuA</td><td>Gabarit de menu de PM (MENUTEMPLATE) et WinCreateMenu : <u>É</u>dition (Copier Ctrl+C, Coller Ctrl+V), <u>A</u>ffichage (Standard, Scientifique, Financier, Programmeur, Romain ; coche sur le mode courant ; Grands nombres (vinculum)), A<u>i</u>de (À propos)</td></tr>
	<tr><td>Dessin</td><td>GDI : FillRect, crayons, LineTo, TextOutA</td><td>WinFillRect, GpiSetColor, GpiMove, GpiLine, WinDrawText (DT_CENTER, DT_RIGHT, DT_VCENTER) ; origine en bas à gauche</td></tr>
	<tr><td>Apparence</td><td>Boutons en relief de Windows 95</td><td>Boutons poussoirs de PMWIN (blanc et noir à l'extérieur, gris foncé à l'intérieur ; inversés quand enfoncés), affichage en creux comme une zone de saisie, couleurs foncées lisibles même en VGA 16 couleurs</td></tr>
	<tr><td>Clavier et souris</td><td>WM_CHAR, WM_KEYDOWN, SetCapture</td><td>WM_CHAR de PM (KC_CHAR, KC_VIRTUALKEY, KC_CTRL), WM_BUTTON1DOWN/UP, WinSetCapture</td></tr>
	<tr><td>Presse-papiers</td><td>GlobalAlloc, SetClipboardData</td><td>WinOpenClipbrd, WinSetClipbrdData (CF_TEXT, CFI_POINTER), WinQueryClipbrdData</td></tr>
	<tr><td>Séparateur décimal</td><td>GetLocaleInfoA</td><td>Carnet Pays (OS2.INI, PM_National, sDecimal), sinon DosQueryCtryInfo</td></tr>
	<tr><td>Langue</td><td colspan="2">Variable <code>LANGUAGE</code> de CONFIG.SYS : français, anglais, allemand, italien, espagnol</td></tr>
	<tr><td>À propos, bip</td><td>MessageBoxA, MessageBeep</td><td>WinMessageBox, WinAlarm</td></tr>
</table>

Le calcul est celui de Pasdows 95, en double précision : chiffres, virgule, +/-, quatre opérations, racine carrée (<code>sqrt</code>), pourcentage, inverse (<code>1/x</code>), égal qui répète la dernière opération, mémoire (MC, MR, MS, M+, indicateur <b>M</b>), Retour arrière, CE et C ; affichage sur 15 chiffres significatifs, notation scientifique au-delà (<code>1,5e+020</code>). Clavier : chiffres, <code>.</code> ou <code>,</code>, <code>+ - * /</code>, Entrée ou <code>=</code>, <code>@</code> (racine), <code>%</code>, <code>R</code> (1/x), F9 (+/-), Retour arrière, Suppr (CE), Échap (C), Ctrl+L, R, M, P (mémoire), Ctrl+C et Ctrl+V (le texte collé est tapé touche par touche). Les exceptions du coprocesseur sont masquées et chaque résultat est vérifié : une division par zéro ou un dépassement affiche un message (« Impossible de diviser par zéro. », « Dépassement de capacité. ») au lieu d'une TRAP 0010 sous VirtualBox.

### Modes Scientifique, Financier et Programmeur


Le menu <b>Affichage</b> offre quatre modes (cinq depuis le mode <b>Romain</b>, décrit plus bas) ; le mode courant est coché. La fenêtre change de taille en gardant son bord supérieur à sa place (et reste dans l'écran), la valeur affichée passe d'un mode à l'autre, et le mode, l'unité des angles, la base, la taille des entiers, P/an, Début et les deux taux de taxe sont gardés dans OS2.INI (application <code>OS2CALC</code>). Aide → Index de l'aide montre les touches du mode courant.
<ul>
	<li><b>Scientifique</b> : priorité des opérateurs (^ et x^1/y, puis * / Mod, puis + -, ^ associatif à droite), parenthèses imbriquées (indicateur <b>(=n</b>), expression en cours affichée au-dessus du nombre ; sin, cos, tan avec <b>Inv</b> (asin...) et <b>Hyp</b> (sinh...) ; Deg, Rad, Grad (multiples de 90° exacts) ; x^2, x^3, x^y, x^1/y, racine, 10^x, e^x, log, ln, n!, 1/x, |x|, Int, Frac, dms, pi, e, Exp (exposant), F-E (notation scientifique), Mod, %, mémoire MC, MR, MS, M+, M-.</li>
	<li><b>Financier</b> : valeur temporelle de l'argent avec les registres N, I/an, P/an, Début/Fin, PV, PMT et FV affichés sous le nombre (un nombre suivi d'une touche la remplit, la touche seule calcule la valeur manquante ; I/an par la méthode de Newton ; argent reçu positif, versé négatif) ; amortissement (intérêt, capital et solde d'une période) ; variation en %, marge, majoration ; +Taxes et -Taxes avec deux taux (TPS 5 % et TVQ 9,975 % au départ, 0 pour une seule taxe) ; taux nominal ↔ effectif.</li>
	<li><b>Programmeur</b> : entiers signés Qword, Dword, Word ou Byte ; HEX, DEC, OCT et BIN affichés ensemble (un clic sur une ligne choisit la base) ; panneau des 64 bits (un clic inverse un bit) ; And, Or, Xor, Not, Nand, Nor, Lsh, Rsh, RoL, RoR, Mod et les quatre opérations entières ; les chiffres qui n'existent pas dans la base sont grisés.</li>
</ul>
<code>CALC /TEST</code> fait 101 vérifications sur COM1 (155 depuis le mode Romain, voir plus bas) (Standard 6, Scientifique 42, Financier 22, Programmeur 28, passage d'un mode à l'autre 3), toutes réussies dans OS2-Zero (QEMU) : par exemple sin 30° = 0,5, 2^3^2 = 512, 2+3*4 = 14 ; un prêt de 200 000 à 5 % sur 25 ans, mensuel : PMT = -1169,18, première période : intérêt -833,33, capital -335,85, solde 199 664,15 ; FF AND F = F, -1 en Word = FFFF, RoL 81h (Byte) = 3. Limites : en Financier et en Programmeur, les opérations se font de gauche à droite comme en Standard ; 170! dépasse la limite d'affichage (1e300).

<img width="640" height="480" alt="OS2-Zero : la Calculatrice en mode Standard" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CALC_STANDARD.png" />

<img width="640" height="480" alt="OS2-Zero : la Calculatrice en mode Scientifique, expression en cours avec parenthèses" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CALC_SCIENTIFIQUE.png" />

<img width="640" height="480" alt="OS2-Zero : la Calculatrice en mode Financier, paiement et amortissement d'un prêt" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CALC_FINANCIER.png" />

<img width="640" height="480" alt="OS2-Zero : la Calculatrice en mode Programmeur, bases et bits" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CALC_PROGRAMMEUR.png" />

<img width="640" height="480" alt="OS2-Zero : la Calculatrice, menu Affichage" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CALC_AFFICHAGE.png" />

<img width="640" height="480" alt="OS2-Zero : la Calculatrice en VGA 16 couleurs" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CALC_16COUL.png" />

### Nouveau (demande 232) : mode Romain


Un cinquième mode, <b>Affichage → Romain</b> (mnémonique <u>R</u>), calcule en chiffres romains : <code>III + V = VIII</code>. Comme les autres modes, il est coché dans le menu, retenu dans OS2.INI (<code>OS2CALC</code>, clé <code>Mode</code> = 4) et la fenêtre (342 × 266 points de zone client) tient dans l'écran de 640 × 480.

<ul>
	<li><b>Afficheur</b> à trois lignes : en haut, l'opération en cours en gris (<code>III + V =</code>) ou un message en rouge ; au milieu, le nombre romain ; en bas, son équivalent décimal en bleu (<code>VIII = 8</code>) et, après une division, le reste en rouge (<code>reste II = 2</code>). Indicateur <b>M</b> quand la mémoire n'est pas vide.</li>
	<li><b>Touches</b> : <b>M D C</b>, <b>L X V</b>, <b>I</b> (chiffres romains, en bleu), <b>Barre (x1000)</b> (vinculum, en vert, enfoncée tant qu'elle est active), <b>+ - * / =</b>, <b>Retour</b>, <b>CE</b>, <b>C</b> et la colonne de la mémoire <b>MC MR MS M+ M-</b>.</li>
	<li><b>Clavier</b> : <code>I V X L C D M</code> en majuscules ou en minuscules, <code>+ - * /</code>, Entrée ou <code>=</code>, <code>_</code> ou F2 (Barre), Retour arrière, Suppr (CE), Échap (C), Ctrl+L, Ctrl+R, Ctrl+M, Ctrl+P, Ctrl+Q (mémoire). Aide → Index de l'aide décrit le mode.</li>
</ul>

<b>Règle de saisie : forme canonique seulement.</b> Un nombre romain canonique s'écrit par milliers, centaines, dizaines et unités avec <code>M, CM, D, CD, C, XC, L, XL, X, IX, V, IV, I</code> (notation soustractive, trois lettres identiques au plus). Chaque lettre tapée est vérifiée : si le nombre ne serait plus canonique, elle est refusée (bip et message « XIIII refusé : non canonique »), le nombre reste tel qu'il était. Sont ainsi refusés <code>IIII</code>, <code>VX</code>, <code>VV</code>, <code>IL</code>, <code>XM</code>, <code>IIV</code>, <code>IXI</code>, <code>MMMM</code>... Comme tous les débuts d'un nombre canonique sont eux aussi canoniques (<code>M</code>, <code>MC</code>, <code>MCM</code>, <code>MCMX</code>...), n'importe quel nombre de 1 à 3999 se tape lettre par lettre.

<b>Calcul entier, zéro et négatifs.</b> Les opérations se font de gauche à droite, comme en Standard (<code>=</code> répète la dernière opération). Il n'y a ni zéro ni nombre négatif en chiffres romains :
<ul>
	<li>un résultat nul s'affiche <b>nulla</b>, le mot latin qu'employaient les Romains (abrégé N) ; nulla sert aussi d'opérande (<code>V - V = nulla</code>, puis <code>+ V = V</code>) ;</li>
	<li>un résultat négatif affiche « Négatif impossible », un résultat trop grand « Hors limites (max. ...) », une division par nulla « Division par nulla impossible » ; C ou CE efface le message (jamais de plantage) ;</li>
	<li>la division est entière : le quotient est affiché et le reste montré dessous (<code>C / VII = XIV</code>, reste II ; <code>II / V = nulla</code>, reste II).</li>
</ul>

<b>Limites et vinculum.</b> En notation classique, la limite est <b>3999</b> (<code>MMMCMXCIX</code>). L'option <b>Affichage → Grands nombres (vinculum)</b>, cochée au départ et retenue dans OS2.INI (clé <code>Vinculum</code>), porte la limite à <b>3 999 999</b> : au-delà de 3999, la partie des milliers est écrite sous une barre (le vinculum des Romains, qui multiplie par 1000), dessinée par un trait de deux points au-dessus des lettres — lisible avec la police 8 × 16 de PM, même en 16 couleurs. Exemple : 12 234 = X̅I̅I̅CCXXXIV (en texte <code>(XII)CCXXXIV</code>) ; 3 999 999 = M̅M̅M̅C̅M̅X̅C̅I̅X̅CMXCIX. Pour taper un nombre barré : <b>Barre</b>, les lettres des milliers, <b>Barre</b> de nouveau, puis le reste (inférieur à M). Sans l'option, la touche Barre est grisée et la limite revient à 3999 (une valeur plus grande devient nulla, avec un message).

<b>Presse-papiers.</b> Copier donne le nombre romain en texte ; la partie barrée, qui n'existe pas en texte simple, s'écrit entre parenthèses : <code>(XII)CCXXXIV</code>, et 0 s'écrit <code>nulla</code>. Coller accepte un nombre romain (majuscules ou minuscules, avec ou sans partie entre parenthèses), un nombre décimal entier converti (<code>1994</code> → MCMXCIV), <code>nulla</code> ou <code>N</code>, et même une opération (<code>III + V =</code>). Un nombre collé non canonique est lu à la façon classique (une lettre plus petite que la suivante se soustrait) puis récrit en forme canonique, avec un message : <code>IIII</code> → « IIII corrigé en IV », <code>MMMM</code> → I̅V̅. Un nombre décimal non entier (<code>12,5</code>) n'est pas reconnu.

<b>Passage d'un mode à l'autre.</b> La valeur passe d'un mode à l'autre comme avant : un entier de 0 à la limite devient un nombre romain (1994 en Standard → MCMXCIV), et un nombre romain devient un entier décimal dans les autres modes. Une valeur non représentable (12,5, -3, ou plus grande que la limite) devient nulla, avec le message « 12,5 : non représentable ».

<b>Essais.</b> <code>CALC /TEST</code> fait maintenant 155 vérifications sur COM1, toutes réussies dans OS2-Zero (QEMU) : les 101 d'avant, 49 pour le mode Romain (III+V = VIII, MCMXCIV = 1994, MMMCMXCIX = 3999, IV*IX = XXXVI, C/VII = XIV reste II, V-V = nulla, V-X = Négatif impossible, X/nulla, les saisies refusées IIII, VX, IL, IIV, IXI, VV, XM, MMMM, Retour arrière, vinculum <code>(XII)CCXXXIV</code> = 12234, 3 999 999 et Hors limites, limite 3999 sans vinculum, Coller <code>iiii</code>, <code>1994</code>, <code>III + V =</code>, <code>(V)</code>, <code>MMMM</code>, <code>12,5</code>, <code>nulla</code>, mémoire) et 5 pour le passage entre le mode Romain et les modes Standard et Programmeur. Les quatre autres modes ont aussi été essayés à la main après le changement.

<img width="640" height="480" alt="OS2-Zero : la Calculatrice en mode Romain, III + V = VIII" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CALC_ROMAIN.png" />

<img width="640" height="480" alt="OS2-Zero : la Calculatrice, menu Affichage avec le mode Romain et l'option Grands nombres (vinculum)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CALC_ROMAIN_MENU.png" />

<img width="640" height="480" alt="OS2-Zero : la Calculatrice en mode Romain, division entière C / VII = XIV, reste II" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CALC_ROMAIN_DIVISION.png" />

<img width="640" height="480" alt="OS2-Zero : la Calculatrice en mode Romain, nombre barré (vinculum) : (XII)CCXXXIV * III = (XXXVI)DCCII = 36702" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CALC_ROMAIN_VINCULUM.png" />

<img width="640" height="480" alt="OS2-Zero : la Calculatrice en mode Romain, saisie non canonique XIIII refusée" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/CALC_ROMAIN_REFUS.png" />

## Explorateur OS2-Zero (EXPLORER.PAS)


Le Workplace Shell d'OS/2 montre les fichiers dans des dossiers d'objets, une fenêtre par dossier. Ce modèle convient à beaucoup de travaux, mais pas à tous : certains utilisateurs veulent parfois un explorateur à deux volets, l'arbre des dossiers d'un côté et le contenu de l'autre. <b>Explorateur OS2-Zero</b> répond à ce besoin sans toucher au bureau : c'est une application de Presentation Manager indépendante (comme un traitement de texte ou la Calculatrice), portée de l'Explorateur Pasdows de Pasdows 95, qui faisait partie du noyau <code>VMM32</code> et devient ici un programme qui utilise l'API d'OS/2. On l'ouvre de deux façons : l'objet <b>Explorateur OS2-Zero</b> du dossier <b>Productivité</b> (Système OS2-Zero), ou le menu contextuel du bureau (bouton 2), entre <i>Gestionnaire des tâches</i> et <i>Navigateur Web</i>. <code>EXPLORER [dossier]</code> à l'invite l'ouvre aussi.

<img width="640" height="480" alt="OS/2-0 : l'Explorateur OS2-Zero (arbre des dossiers et contenu de C:, Grandes icônes)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EXPLORATEUR.png" />
<img width="640" height="480" alt="OS/2-0 : l'Explorateur OS2-Zero en mode Détails" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EXPLORATEUR_DETAILS.png" />

<table>
	<tr><th>Partie</th><th>Description</th></tr>
	<tr><td>Arbre « Tous les dossiers »</td><td>Bureau, Poste de travail, lecteurs (disque, CD-ROM, disquette), dossiers ; cases + et −, traits pointillés, branches dépliées à la demande ; l'arbre suit le dossier affiché. Clavier : flèches haut et bas (le contenu suit), gauche (replier ou remonter), droite (déplier).</td></tr>
	<tr><td>« Contenu de »</td><td><b>Grandes icônes</b> (cellules de 100 × 70 comme Pasdows 95, étiquettes sur deux lignes) ou <b>Détails</b> (nom, taille en Ko, type, date de modification). Dossiers d'abord, puis fichiers, par ordre alphabétique. Barres de défilement, flèches, Début, Fin, Pg.préc., Pg.suiv., une lettre : objet suivant qui commence par elle.</td></tr>
	<tr><td>Barre d'état</td><td>Nombre d'objets ou objet choisi (taille en octets ; espace libre et capacité d'un lecteur), espace disque libre du lecteur.</td></tr>
	<tr><td>Ouvrir (double clic, Entrée)</td><td>Dossier ou lecteur : l'affiche. <code>.EXE</code>, <code>.COM</code> : lance le programme (nouvelle session, comme les objets programme du bureau) ; <code>.CMD</code>, <code>.BAT</code> : par CMD.EXE ; <code>.TXT</code> : Bloc-notes (nouveau) ; autres textes et sources (<code>.PAS</code>, <code>.INI</code>…) : Pascal Developer ; <code>.WAV</code> : Audio numérique ; <code>.MP3</code>, <code>.M3U</code> : Lecteur MP3 ; <code>.HTM</code> : Navigateur Web.</td></tr>
	<tr><td>Menus</td><td>Fichier (Ouvrir, Nouveau dossier, Supprimer, Renommer, Propriétés, Fermer), Édition (Couper, Copier, Coller, Sélectionner tout, Inverser la sélection), Affichage (Grandes icônes, Détails, Actualiser F5), Aller à (Dossier parent : Retour arrière, Poste de travail, Adresse... : F4), Outils (Connecter un lecteur réseau…, Déconnecter un lecteur réseau…), ? (À propos). Bouton 2 : menu contextuel (voir ci-dessous) ; sur le Poste de travail et ses lecteurs, aussi Connecter et Déconnecter un lecteur réseau ; sur un lecteur réseau, Déconnecter. Tab passe de l'arbre au contenu.</td></tr>
	<tr><td>Propriétés (Alt+Entrée)</td><td>Fichier, dossier ou plusieurs éléments : boîte <b>Propriétés</b> (voir ci-dessous). Lecteur : boîte <b>Propriétés de (C:)</b> de Pasdows 95 (voir ci-dessous).</td></tr>
</table>

<b>Couper, Copier, Coller, Sélectionner tout, Propriétés.</b> L'Explorateur OS2-Zero reprend les nouveautés de l'Explorateur de Pasdows 95 (menus contextuels de Windows 95), avec l'API d'OS/2 :

<ul>
	<li><b>Menus contextuels</b> (bouton 2) : sur un fichier ou un dossier, <i>Ouvrir</i>, <b>Couper</b>, <b>Copier</b>, <b>Coller</b> (dans ce dossier), <i>Supprimer</i>, <i>Renommer</i>, <b>Sélectionner tout</b> et <b>Propriétés</b> ; sur le fond du dossier, <b>Sélectionner tout</b>, <b>Actualiser</b>, <b>Coller</b>, <i>Nouveau dossier</i> et <i>Propriétés</i> ; sur un dossier de l'arbre, <i>Coller</i> et <i>Nouveau dossier</i>.</li>
	<li><b>Sélection multiple</b> : <b>Ctrl+clic</b> ajoute ou retire un élément, <b>Maj+clic</b> (ou Maj+flèches) choisit une plage, <b>Sélectionner tout</b> (<b>Ctrl+A</b>) tout le dossier, <i>Inverser la sélection</i> ; la barre d'état donne « <i>n</i> objet(s) sélectionné(s) » et leur taille. Couper, Copier, Supprimer et Propriétés portent sur tous les éléments choisis (« Voulez-vous vraiment supprimer ces 2 éléments ? ») ; Renommer, sur un seul.</li>
	<li><b>Couper / Copier / Coller</b> (<b>Ctrl+X</b>, <b>Ctrl+C</b>, <b>Ctrl+V</b>) : fichiers et dossiers avec tout leur contenu (<code>DosCopy</code>), d'un lecteur à l'autre (HPFS, NTFS, disque virtuel, lecteurs réseau SMB, depuis le CD-ROM) ; Couper déplace (<code>DosMove</code> sur le même lecteur, sinon copie puis suppression). Copier dans le même dossier crée « Copie de <i>nom</i> », « Copie (2) de <i>nom</i> »… ; un élément qui existe déjà fait demander <i>Voulez-vous le remplacer ?</i> (Oui, Non, Annuler) ; copier un dossier dans lui-même est refusé. La liste des fichiers est gardée dans une mémoire partagée nommée (<code>\SHAREMEM\EXPLORER.CLP</code> : d'un Explorateur à l'autre) et le presse-papiers de PM reçoit leurs chemins en texte (un texte copié ensuite remplace la liste).</li>
	<li><b>Supprimer</b> (<b>Suppr</b>) avec confirmation, dossiers compris ; <b>Renommer</b> (<b>F2</b>) ; <b>Nouveau dossier</b> (« Nouveau dossier », puis la boîte Renommer comme sous Windows).</li>
	<li><b>Propriétés</b> d'un fichier ou d'un dossier (boîte de Presentation Manager) : icône et nom, <b>type</b>, <b>emplacement</b>, <b>taille</b> (« 126 Ko (129 024 octets) »), <b>contenu</b> d'un dossier (fichiers et sous-dossiers, taille totale), dates de <b>création</b>, de <b>modification</b> et de <b>dernier accès</b> (« samedi 21 novembre 2026 22:37:34 ») et <b>attributs</b> <i>Lecture seule</i>, <i>Masqué</i>, <i>Archive</i>, <i>Système</i>, modifiables (<code>DosSetPathInfo</code>) par OK ou Appliquer, grisés sur le CD-ROM. Pour plusieurs éléments : nombre de fichiers et de dossiers, dossier commun, taille totale, attributs communs.</li>
	<li>Un fichier <code>.MP3</code>, <code>.M3U</code> ou <code>.PLS</code> s'ouvre dans le <b>Lecteur MP3</b> (il n'était associé à rien).</li>
	<li><b>Nouveau : projets de Davidson Project.</b> Un fichier <code>.MPP</code>, <code>.MPT</code> ou <code>.MPX</code> (type « Projet (Davidson Project) ») s'ouvre dans <a href="Programmes-Productivité#davidson-project-appsdavidsonpas--gestion-de-projets-doffice-0">Davidson Project</a> (il n'était associé à rien).</li>
	<li><b>Nouveau : bases dBASE.</b> Un fichier <code>.DBF</code> (type « Base de données (dBASE) ») s'ouvre dans <a href="Programmes-Productivité#zero-dbase-dbasepas--bases-de-données-en-mode-texte-façon-dbase-iii-plus">Zero dBASE</a>, dans sa propre session : la base est ouverte (USE) et l'Assistant attend (il n'était associé à rien).</li>
	<li><b>Nouveau : archives compressées.</b> Une archive (<code>.ZIP</code>, <code>.ARJ</code>, <code>.LZH</code>, <code>.ARC</code>, <code>.ZOO</code>, <code>.GZ</code>, <code>.TAR</code>, <code>.TGZ</code>, <code>.BZ2</code>, <code>.XZ</code>, <code>.Z</code>...) est du type « Archive compressée » et s'ouvre dans l'<a href="Programmes-Système#archive-compressé-appsarchivepas">Archive compressé</a>. Son menu contextuel a <b>Visualiser l'archive</b>, <b>Décompresser ici</b>, <b>Décompresser...</b> et <b>Tester l'archive</b> ; celui de tout fichier ou dossier (ou d'une sélection) a <b>Ajouter à l'archive...</b> (une longue sélection passe par le fichier <code>C:\ARCADD.LST</code>). Après Décompresser ici, Décompresser... ou Ajouter à l'archive..., l'Explorateur surveille le dossier pendant deux minutes et actualise la vue dès qu'il change (sans F5).</li>
</ul>

<img width="640" height="480" alt="OS/2-0 : menu contextuel d'un fichier dans l'Explorateur OS2-Zero (Ouvrir, Couper, Copier, Supprimer, Renommer, Sélectionner tout, Propriétés)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EXPLORATEUR_MENU_FICHIER.png" />
<img width="640" height="480" alt="OS/2-0 : l'Explorateur OS2-Zero, deux éléments choisis (Copie de HANOIS.EXE et HANOIS.EXE) et la barre d'état" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EXPLORATEUR_SELECTION.png" />
<img width="640" height="480" alt="OS/2-0 : Propriétés d'un fichier dans l'Explorateur OS2-Zero (type, emplacement, taille, dates, attributs)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EXPLORATEUR_PROPRIETES_FICHIER.png" />
<img width="640" height="480" alt="OS/2-0 : Propriétés de deux éléments dans l'Explorateur OS2-Zero" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EXPLORATEUR_PROPRIETES_PLUSIEURS.png" />
<img width="640" height="480" alt="OS/2-0 : Coller sur un élément qui existe déjà : Confirmer le remplacement" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EXPLORATEUR_REMPLACER.png" />
<img width="640" height="480" alt="OS2-Zero : menu contextuel d'une archive dans l'Explorateur OS2-Zero (Visualiser l'archive, Décompresser ici, Décompresser..., Tester l'archive, Ajouter à l'archive...)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ARCHIVE_EXPLORATEUR.png" />

La boîte <b>Propriétés de (C:)</b> d'un lecteur reprend celle de Pasdows 95 : onglet <b>Général</b> avec l'icône du lecteur, son nom de volume (modifiable sur un disque dur ou le disque virtuel : <code>DosSetFSInfo</code> niveau 2, bouton Appliquer), son type et son système de fichiers, l'espace utilisé (bleu) et l'espace libre (magenta) en octets et en Ko, Mo ou Go, la capacité, et un <b>camembert en relief</b> (ellipse et flanc dessinés par segments, part libre dans le sens trigonométrique depuis 0°) avec « Lecteur C » ; onglet <b>Outils</b> (Vérifier maintenant… lance CHKDSK ; sauvegarde et défragmentation grisées) ; onglet <b>Partage</b> ; boutons OK, Annuler, Appliquer ; Tab et Maj+Tab changent d'onglet, Entrée vaut OK, Échap Annuler. Elle s'ouvre par Fichier → Propriétés ou le menu contextuel d'un lecteur dans l'Explorateur, et aussi par le menu contextuel d'un lecteur du dossier <b>Lecteurs</b> du bureau, qui lance <code>EXPLORER /PROPS:C:</code> (la boîte seule). De même, <code>EXPLORER /FPROPS fichier…</code> ouvre seule la boîte Propriétés de fichiers ou de dossiers (menu contextuel du bureau et des dossiers).

<img width="640" height="480" alt="OS/2-0 : Propriétés de (C:) ouvertes depuis le dossier Lecteurs du bureau, avec le camembert de l'espace utilisé et libre" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EXPLORATEUR_PROPRIETES.png" />

Le portage remplace les services du noyau de Pasdows par l'API d'OS/2 : <code>DosFindFirst</code>/<code>DosFindNext</code> (FILEFINDBUF3 : nom, taille, attributs, date) au lieu du parcours direct des répertoires FAT et ISO 9660 ; <code>DosQueryCurrentDisk</code> pour les lecteurs, <code>DosQueryFSInfo</code> (étiquette de volume, espace libre) et <code>DosQueryFSAttach</code> (nom du système de fichiers) ; <code>DosExecPgm</code> pour ouvrir ; fenêtre standard, gabarit de menu, <code>WinPopupMenu</code> et <code>WinMessageBox</code> de PM. Les icônes de Pasdows 95 (grille de 32 × 32 mise à l'échelle : 32 points dans le contenu, 16 dans l'arbre et les Détails) sont redessinées par <code>WinFillRect</code> et <code>GpiLine</code> ; les reliefs, les en-têtes et la barre d'état gardent l'apparence de Windows 95. Langue : variable <code>LANGUAGE</code> (français, anglais, allemand, italien, espagnol).

<b>Nouveau : les fichiers .TXT s'ouvrent avec le Bloc-notes.</b> Un double clic (ou Entrée, ou Ouvrir) sur un fichier <code>.TXT</code> l'ouvre dans le **Bloc-notes** au lieu de Pascal Developer, comme sur le bureau ; grâce aux onglets du Bloc-notes, un second fichier s'ajoute dans un onglet de la fenêtre déjà ouverte. Les sources et les autres textes (<code>.PAS</code>, <code>.INC</code>, <code>.ASM</code>, <code>.INI</code>, <code>.CFG</code>, <code>.SYS</code>, <code>.LOG</code>, <code>.ME</code>, sans extension) restent ouverts par Pascal Developer ; si NOTEPAD.EXE est absent, un .TXT va aussi à Pascal Developer.

<img width="640" height="480" alt="OS2-Zero : fichier .TXT ouvert depuis l'Explorateur dans le Bloc-notes" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EXPLORER_TXT_BLOCNOTES.png" />

Essai (QEMU) : Explorateur sur D:, Entrée sur NP850.TXT -> le Bloc-notes s'ouvre avec ce fichier (onglet « NP850.TXT », page 850, CR LF).

<b>Nouveau : barre d'adresse.</b> Entre les menus et les volets « Tous les dossiers » et « Contenu de », une barre <b>Adresse</b> (zone de saisie) montre en permanence le chemin complet du dossier affiché (<code>C:\</code>, <code>C:\NODEJS</code>, « Poste de travail ») et suit chaque changement de dossier (double clic, arbre, Retour arrière). Comme dans l'Explorateur de Windows, on peut y taper directement un emplacement puis <b>Entrée</b> :

<ul>
	<li>chemin complet (<code>C:\NODEJS</code>), en minuscules ou majuscules, avec <code>\</code> ou <code>/</code> : l'Explorateur reprend la casse réelle des noms sur le disque et l'arbre se déplie jusqu'au dossier ;</li>
	<li>chemin relatif au dossier courant (<code>SOUS-DOSSIER</code>, <code>..\MATH</code>), <code>\</code> pour la racine du lecteur, <code>.</code> et <code>..</code> ;</li>
	<li>un <b>fichier</b> : son dossier s'affiche et le fichier s'ouvre avec son application (comme un double clic) ;</li>
	<li>un chemin réseau <code>\\serveur\partage</code>, ou « Poste de travail » ;</li>
	<li>un emplacement qui n'existe pas (ou un lecteur absent, ou des jokers <code>*</code> <code>?</code>) : « Impossible de trouver '...' » et la saisie reste à corriger.</li>
</ul>

<b>Échap</b> (ou Tab) remet le chemin du dossier courant et rend le clavier aux volets. On atteint la barre par un clic, par <b>F4</b>, <b>Ctrl+L</b>, <b>Alt+D</b> ou par le menu <b>Aller à → Adresse...</b> (le texte est alors tout sélectionné : il suffit de taper). F5 actualise aussi depuis la barre.

<img width="640" height="480" alt="OS2-Zero : saisie de c:\nodejs dans la barre d'adresse de l'Explorateur OS2-Zero" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EXPLORER_ADRESSE_SAISIE.png" />
<img width="640" height="480" alt="OS2-Zero : après Entrée, l'Explorateur affiche C:\NODEJS et l'arbre suit" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EXPLORER_ADRESSE.png" />

Essai (QEMU) : F4, <code>c:/nodejs</code>, Entrée -> C:\NODEJS (arbre déplié) ; <code>xyz</code> -> « Impossible de trouver 'xyz'. » ; Échap -> C:\NODEJS revient ; <code>..\math</code> -> C:\MATH ; clic dans la barre, <code>\algebre.m</code> ajouté, Entrée -> le fichier est ouvert (ici « Aucune application n'est associée », .M n'ayant pas d'application).


<b>Nouveau : Git clone... et SVN Checkout... dans le menu contextuel.</b> Comme TortoiseGit et TortoiseSVN sous Windows, le menu contextuel d'un dossier a deux éléments de plus, <b>Git clone...</b> (si <code>C:\GIT.EXE</code> est installé) et <b>SVN Checkout...</b> (si <code>C:\SVN.EXE</code> est installé). Ils apparaissent partout où l'on peut viser un dossier :

<ul>
	<li>dans le volet <b>Contenu de ...</b>, sur un dossier choisi (le dépôt est créé dans ce dossier) ;</li>
	<li>dans le volet <b>Contenu de ...</b>, sur le fond de la liste (le dépôt est créé dans le dossier ouvert) ;</li>
	<li>dans l'arbre <b>Tous les dossiers</b>, sur un dossier ou un lecteur ;</li>
	<li>dans le Poste de travail, sur un lecteur.</li>
</ul>

Ils ne sont pas proposés sur un CD-ROM, que l'Explorateur traite en lecture seule. C'est le cas de C: sur le CD en direct : il faut alors viser D: (disque virtuel) ou un disque dur.

La boîte <b>Git clone</b>, dans le style des boîtes d'OS/2, contient les champs suivants :

<ul>
	<li><b>URL</b> : <code>https://</code>, <code>http://</code>, <code>git://</code> ou un dossier local ;</li>
	<li><b>Répertoire</b> : rempli d'après l'URL (dossier du menu + nom du dépôt sans <code>.git</code>) tant qu'on ne l'a pas modifié à la main ;</li>
	<li>les options <b>Profondeur</b> N (<code>--depth</code>), <b>Récursif (sous-modules)</b> (<code>--recursive</code>), <b>Cloner en dépôt nu (--bare)</b>, <b>Sans extraction</b> (<code>--no-checkout</code>), <b>Branche</b> (<code>-b</code>) et <b>Nom de l'origine</b> (<code>-o</code>, <code>origin</code> par défaut) ;</li>
	<li>les boutons <b>OK</b>, <b>Annuler</b> et <b>Aide</b>.</li>
</ul>

Taper dans un champ coche sa case. OK vérifie la saisie : une URL est exigée, le répertoire doit être complet et ne pas être un dossier non vide déjà présent, la profondeur doit être un nombre et la ligne de commande doit tenir. OK lance ensuite <code>GIT.EXE clone [options] URL répertoire</code>.

La boîte <b>SVN Checkout</b> reprend celle de TortoiseSVN :

<ul>
	<li><b>URL du dépôt</b> ;</li>
	<li><b>Répertoire d'extraction</b> : dossier du menu + dernier élément de l'URL, <code>trunk</code> étant sauté ;</li>
	<li><b>Profondeur</b> : Entièrement récursif, Enfants immédiats (dossiers compris), Seulement les fichiers enfants ou Seulement cet élément, c'est-à-dire <code>--depth infinity/immediates/files/empty</code> ;</li>
	<li><b>Ignorer les externes (svn:externals)</b> (<code>--ignore-externals</code>) ;</li>
	<li><b>Révision</b> : HEAD, ou un numéro (<code>-r N</code>).</li>
</ul>

OK lance <code>SVN.EXE checkout [options] URL répertoire</code>.

Dans les deux cas, la commande s'exécute dans une <b>fenêtre de CMD.EXE</b> ouverte sur le dossier du menu. Elle est lancée par <code>CMD /K</code>, nouveau : la fenêtre reste ouverte sur la sortie de Git ou de SVN, et <code>EXIT</code> la ferme. L'Explorateur surveille le dossier pendant deux minutes et y montre le nouveau dépôt dès qu'il apparaît.

Ce qui n'est pas repris de TortoiseGit : <i>Load Putty Key</i> (pas de SSH dans <code>GIT.EXE</code>) et <i>From SVN Repository</i> (pas de <code>git svn</code>). <code>GIT.EXE</code> accepte <code>--recursive</code> mais ne récupère pas encore les sous-modules.

<img width="640" height="480" alt="OS2-Zero : menu contextuel d'un dossier dans le volet Contenu de l'Explorateur, avec Git clone... et SVN Checkout..." src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EXPLORER_MENU_GIT.png" />
<img width="640" height="480" alt="OS2-Zero : menu contextuel du fond du volet Contenu de l'Explorateur (dossier ouvert), avec Git clone... et SVN Checkout..." src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EXPLORER_MENU_FOND.png" />
<img width="640" height="480" alt="OS2-Zero : la boîte Git clone de l'Explorateur, répertoire rempli d'après l'URL" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EXPLORER_GITCLONE.png" />
<img width="720" height="400" alt="OS2-Zero : le clonage dans la fenêtre de CMD.EXE (Cloning into 'DEPOT'... done.)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EXPLORER_GITCLONE_FAIT.png" />
<img width="640" height="480" alt="OS2-Zero : la boîte SVN Checkout de l'Explorateur (URL du dépôt, répertoire d'extraction, profondeur, externes, révision)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EXPLORER_SVNCO.png" />
<img width="640" height="480" alt="OS2-Zero : l'aide de la boîte SVN Checkout" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EXPLORER_SVNCO_AIDE.png" />

Essais faits dans QEMU sur le CD en direct :

<ul>
	<li>Les deux éléments sont présents dans le menu d'un dossier de la liste, dans celui du fond de la liste (D:\PROJETS) et dans celui de D: dans l'arbre. Ils sont absents sur C: (CD).</li>
	<li>Git clone de <code>D:\DEPOT</code> (dépôt local d'un commit) dans D:\PROJETS donne <code>Cloning into 'DEPOT'... done.</code> ; le dossier cloné contient <code>lisez.txt</code>, et <code>git log</code> montre <code>HEAD -> master, origin/master</code>. Le nouveau dossier apparaît ensuite dans l'Explorateur sans F5.</li>
	<li>Un répertoire existant et non vide est refusé par « Le répertoire ... existe déjà et n'est pas vide. ».</li>
	<li>SVN Checkout de <code>https://svn.code.sf.net/p/tortoisesvn/code/trunk</code> remplit <code>D:\PROJETS\code</code>, et la commande s'exécute. Le banc d'essai n'ayant pas de réseau, SVN répond <code>E670002 : Nom d'hôte inconnu</code> ; l'extraction réelle d'un dépôt n'a pas été essayée.</li>
</ul>

<b>Nouveau</b> : un double clic (ou Entrée) sur un programme de l'Atari ST (<b>.PRG</b>, <b>.APP</b>, <b>.TOS</b>, <b>.TTP</b>, type « Programme Atari ST ») ouvre l'émulateur Atari ST en fenêtre, qui démarre le bureau GEM puis lance le programme (voir <a href="Programmes-Système#atari-st-appsataristpas">Atari ST</a>). Le bureau (dossiers des lecteurs) et North Commander font de même.

<b>Nouveau</b> : de même, un programme de l'Amiga (<b>.HNK</b>, type « Programme Amiga ») ouvre l'émulateur Amiga en fenêtre, qui démarre le Workbench puis lance le programme (voir <a href="Programmes-Système#amiga-appsamigapas">Amiga</a>).

<b>Nouveau (optimiseur d'OS2PC).</b> EXPLORER.PAS est compilé avec <code>{$OPTIMIZATION REGVAR,PEEPHOLE}</code> (variables locales des boucles dans ESI, EDI et EBX, optimisations à lucarne) et ses petites routines d'accès à la mémoire (<code>RdB</code>, <code>RdW</code>, <code>RdL</code>, <code>WrB</code>, <code>WrW</code>, <code>WrL</code>, <code>MinI</code>, <code>MaxI</code>) reçoivent leurs paramètres en registres (<code>Register</code>), comme PMWIN, PMGPI et PMSHELL : 309 248 → 279 552 octets (−10 %). Essai dans QEMU : arbre, 492 objets de C:\ en grandes icônes et en Détails, fin de liste, RAMDISK.

<b>Nouveau</b> : une image de disquette de l'Apple II (<b>.DSK</b>, <b>.DO</b> ou <b>.PO</b>, 140 Ko) ouvre l'émulateur Apple II en fenêtre, qui la met dans le lecteur 1 et démarre dessus (voir <a href="Programmes-Système#apple-ii-appsapple2pas">Apple II</a>).

<b>Nouveau (demande 173) : Explorateur plus rapide au clavier et à la souris.</b> Une flèche, Pg.suiv., une lettre tapée (objet suivant), un clic sur un élément ou sur la barre de défilement, Sélectionner tout et Inverser la sélection ne redessinent plus toute la fenêtre : seulement la barre d'état et les éléments qui ont changé, ou le volet du contenu quand il défile (l'arbre, les en-têtes et la barre d'adresse restent tels quels). Les en-têtes de sections d'un programme sont lus d'un coup quand l'Explorateur regarde s'il est un programme de PM (ouverture d'un .EXE), les dossiers sont lus 64 entrées à la fois, et EXPLORER.PAS est compilé avec <code>{$R-,S-,I-}</code> et <code>Register</code> sur 19 petites routines de plus. Mesuré dans QEMU (mode déterministe) sur C:\ du CD (522 entrées) : défilement en Détails −39 %, en Grandes icônes −48 %, lettres −46 %, sélection −41 %, lecture des en-têtes des 372 .EXE −36 %, lecture du dossier −12 % ; un dessin complet de la fenêtre ne change pas (son temps est dans PMWIN). L'affichage est le même : 29 captures d'une même suite de manipulations sont identiques au pixel près avec l'ancien et le nouvel EXE. EXPLORER.EXE : 272 896 → 268 800 octets. Le tableau complet est dans <a href="Construction#os2pc--optimiseur-optimization-regvar-et-directive-register-nouveau">Construction</a>.

<b>Nouveau (demande 173) : mode d'essai <code>EXPLORER /BENCH [dossier]</code>.</b> L'Explorateur s'ouvre normalement sur le dossier (C: par défaut), puis fait trois tours de mesures et écrit sur COM1 une ligne par opération (<code>BENCH nom ms détails</code>) : ListDir (20 lectures du dossier), Ouvrir, Icones et Details (dessins complets), DefilDet et DefilIco (Pg.suiv. jusqu'à la fin puis 40 flèches), Select, Lettres, Arbre, TreeInit, Tailles (taille de l'arborescence), EnTetes (en-têtes des .EXE), Copie (8 petits fichiers collés dans D:\BENCH) et Suppr ; puis <code>BENCH FIN</code>, et la fenêtre se ferme. Les détails (nombre d'entrées, signature de la liste triée, texte de la barre d'état...) servent à vérifier qu'une version modifiée fait la même chose.

<b>Nouveau (demande 230) : programmes Linux.</b> Un fichier sans extension dont les premiers octets sont <code>7Fh 'ELF'</code> (programme Linux, ex. les commandes BINLINUX de DEV-COOLS) a l'icône d'une application et, en vue Détails, le type « Linux (ELF) ». Un double clic (ou Entrée, ou Ouvrir) l'exécute dans une <b>fenêtre OS/2</b> (<code>CMD /C programme &amp; PAUSE</code>, procédure <code>RunInWindow</code> : la fenêtre reste ouverte à la fin pour lire la sortie). Le chargeur du noyau le confie à la couche Linux ELFRUN.EXE (voir <a href="Compatibilité-et-virtualisation#programmes-linux-elf--couche-elfrun-nouveau">Programmes Linux (ELF)</a>). La détection lit 4 octets du fichier (<code>IsElfFile</code>) ; les <code>.EXE</code> restent reconnus par <code>IsPmProgram</code> (<code>KrnTaskCtl</code> 130 pour un programme compressé).

<img width="640" height="480" alt="Explorateur OS2-Zero : programmes Linux de type « Linux (ELF) » dans C:\LINUX" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ELF_EXPLORER.png" />

<img width="640" height="480" alt="Explorateur OS2-Zero : double clic sur ADA2C, exécuté dans une fenêtre OS/2" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ELF_EXPLORER2.png" />

Essai (QEMU) : <code>EXPLORER C:\LINUX</code>, vue Détails, double clic sur ASM68, ADA2C et HC (programme C lié statiquement avec glibc).

<b>Nouveau (demande 240) : programmes macOS.</b> Un fichier sans extension qui commence par <code>CFh FAh EDh FEh</code> (Mach-O 64 bits) ou <code>CAh FEh BAh BEh</code> (fichier universel de moins de 20 tranches) est un programme macOS : icône d'une application et, en vue Détails, le type « macOS Mach-O ». Un double clic (ou Entrée, ou Ouvrir) l'exécute dans une fenêtre OS/2 comme un programme Linux ; le noyau le confie à la couche macOS MACHORUN (voir <a href="Compatibilité-et-virtualisation#programmes-macos-mach-o-64-bits-x86-64-et-arm64--couche-machorun-nouveau">Programmes macOS (Mach-O)</a>).

<img width="640" height="480" alt="Explorateur OS2-Zero : programmes macOS de type « macOS Mach-O » dans C:\MACTEST" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MACHO_EXPLORER.png" />

<img width="640" height="480" alt="Explorateur OS2-Zero : Entrée sur BONJOURU, fichier universel exécuté" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/MACHO_EXPLORER2.png" />

Essai (QEMU) : <code>EXPLORER C:\MACTEST</code> (programmes d'essai x86-64 et arm64), vue Détails, Entrée sur BONJOURU (fichier universel : la tranche x86_64 est exécutée).

<b>Corrigé (demande 256) : la molette de la souris.</b> L'Explorateur dessine lui-même ses barres de défilement ; il ne traitait pas le message <code>WM_VSCROLL</code> que PMWIN envoie, à chaque cran de molette, à la fenêtre sous le pointeur : la molette ne faisait rien. Elle fait maintenant défiler le panneau sous le pointeur : le contenu (trois lignes par cran en Détails, une rangée en Grandes icônes) ou l'arbre « Tous les dossiers » (trois lignes par cran). Essayé dans OS2-Zero (QEMU, molette du moniteur QEMU) : dans un dossier de 61 fichiers, deux crans descendent le contenu de deux rangées, trois crans descendent l'arbre de neuf lignes, et la molette vers le haut revient au début.

<img width="640" height="480" alt="Explorateur OS2-Zero : contenu et arbre défilés par la molette de la souris" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EXPLORER_MOLETTE.png" />

<b>Corrigé (demande 257) : un fichier .ASM s'ouvre dans Assembler Developer.</b> Un double-clic sur un .ASM l'ouvrait dans Pascal Developer. Il va maintenant à Assembler Developer, qui reconnaît le processeur (8086 avec MASM, 80386 avec ML) d'après <code>.MODEL</code> ; Pascal Developer ne l'ouvre plus que si Assembler Developer est absent. Même correction dans North Commander ([Programmes système](Programmes-Système#north-commander-appsncpas--gestionnaire-de-fichiers-à-deux-panneaux)). Essayé dans OS2-Zero (QEMU) : ESSAI.ASM ouvert depuis l'Explorateur.

<img width="640" height="480" alt="Assembler Developer ouvert par un double-clic sur ESSAI.ASM dans l'Explorateur" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EXPLORER_ASM_ASMDEV.png" />

<b>Nouveau (demande 402) : Copier et Coller des fichiers par le Bureau à distance.</b> Pendant une session du <a href="Serveurs#nouveau-demande-402--fichiers-copiés-par-le-presse-papiers">Serveur Bureau à distance</a> (RDPSRV), des fichiers et des dossiers copiés dans l'Explorateur (Édition → Copier, Ctrl+C) se collent chez le client (Explorateur de Windows, par exemple) : RDPSRV lit la liste que l'Explorateur garde dans <code>\SHAREMEM\EXPLORER.CLP</code>. Dans l'autre sens, des fichiers copiés chez le client arrivent dans cette liste sous un nouveau mode (mode 3 : « fichiers du client, pas encore reçus ») ; Édition → Coller (Ctrl+V) demande alors à RDPSRV de les recevoir (mémoire partagée <code>\SHAREMEM\RDPCLIP.DAT</code>), suit la réception par une minuterie de 500 ms sans bloquer le bureau, montre la progression sur toute la largeur de la barre d'état (« Bureau à distance : 1/5 fichier(s), 727/1409 Ko (Echap : annuler) »), puis déplace les éléments reçus dans le dossier ouvert (avec la question de remplacement habituelle). Échap annule ; une session fermée, un client muet ou un disque plein donnent un message. Coller sur le bureau (Workplace Shell) indique de coller ces fichiers dans l'Explorateur. Essai (QEMU, xfreerdp) : dossier « Rapport 2026 » (sous-dossier, « résumé.txt », 1,2 Mo) et « note.txt » collés dans <code>D:\</code>, contenus identiques aux originaux (SHA-256).

<img width="640" height="480" alt="Explorateur OS2-Zero : Coller de fichiers copiés chez le client du Bureau à distance, progression dans la barre d'état" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/RDPSRV_FICHIERS_RECEPTION.png" />

## Paint (APPS/PAINT.PAS) : dessin bitmap


<b>Paint</b> est le programme de dessin d'OS/2-0, dans le dossier <b>Productivité</b> (bureau → Productivité → Paint ; <code>PAINT [fichier]</code> à l'invite). Une image (<code>.BMP</code>, <code>.PCX</code>, <code>.GIF</code>, <code>.PNG</code>, <code>.JPG</code>…) ouverte depuis un dossier du bureau ou depuis l'Explorateur OS2-Zero s'ouvre aussi dans Paint. C'est le <code>PAINT.PAS</code> de Pasdows 95 (lui-même issu de CloneDRAW, pour MS-DOS) : tous les outils (sélection, gomme, remplissage, pipette, loupe, crayon, pinceau, aérographe, texte, ligne, courbe, rectangle, polygone, ellipse, rectangle arrondi), les menus Fichier, Modifier, Affichage, Image, Couleurs, Outils et ?, Annuler/Rétablir, une trentaine de formats d'image en lecture et en écriture.

<img width="800" height="600" alt="OS/2-0 : Paint sur un bureau de 800 x 600, avec PAYSAGE.BMP" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PAINT.png" />
<img width="800" height="600" alt="OS/2-0 : Paint, menu Image de Presentation Manager" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PAINT_MENU.png" />

<table>
	<tr><th>Partie</th><th>Version Pasdows 95 (Win32)</th><th>OS/2-0 (Presentation Manager)</th></tr>
	<tr><td>Fenêtre</td><td>Fenêtre Win32 (CreateWindowEx), image de 256 couleurs montrée par SetDIBitsToDevice</td><td>Fenêtre de PM (WinCreateStdWindow : barre de titre, menu système, bouton de réduction, liste des fenêtres), image en mémoire (DosAllocMem) montrée par <code>GpiDrawBits</code>, zones modifiées seulement</td></tr>
	<tr><td>Menus</td><td>Barre de menus dessinée par PAINT</td><td>Barre de menus de PM construite à partir des menus de PAINT : lettres soulignées, raccourcis à droite, éléments grisés ou cochés ; une commande appelle <code>HandleMenuClick</code></td></tr>
	<tr><td>Souris et clavier</td><td>WM_MOUSEMOVE, WM_LBUTTONDOWN, WM_KEYDOWN, WM_CHAR</td><td>WM_MOUSEMOVE, WM_BUTTON1DOWN…, WM_CHAR de PM (codes de <code>ReadKey</code>) ; fermer la fenêtre ou Alt+F4 : Quitter avec confirmation ; F10 active la barre de menus, comme dans OS/2</td></tr>
	<tr><td>Fichiers</td><td colspan="2">Boîtes Ouvrir et Enregistrer sous de PAINT (dossiers et fichiers par DosFindFirst) ; le dossier racine vide d'un lecteur (disque virtuel D:) est maintenant accepté comme destination</td></tr>
</table>

PAINT est dessiné pour un écran de 640 × 480, sa barre de menus comprise. Sur un bureau d'au moins 800 × 600, Paint a une fenêtre complète de 640 × 480 (captures ci-dessus) ; sur un bureau de 640 × 480, comme la version Pasdows 95 qui passait alors en plein écran sans cadre, la fenêtre n'a que la barre de menus de PM, qui prend la place de celle de PAINT, et les boîtes de dialogue sont centrées au-dessus de la ligne d'état. L'exemple <b>PAYSAGE.BMP</b> (<code>IMAGE/EXEMPLES</code>) est copié sur le CD-ROM.

PAINT.PAS (45 000 lignes) est écrit pour Free Pascal : AnsiString, Int64, PByte, l'arithmétique des pointeurs, tableaux dynamiques, Try/Except. Il est compilé par OS2PC comme les autres programmes (fonctions <code>External 'PMWIN'</code> et <code>'PMGPI'</code>) : le compilateur de Pasdows 95, qui descend d'OS2PC et avait ajouté cette syntaxe, a été fusionné dans OS2PC (voir plus haut). Seule la couche de PAINT qui remplaçait Graph, Crt et la souris par Win32 est remplacée, par une couche qui utilise l'API d'OS/2 ; le reste du programme est celui de Pasdows 95. Le noyau fournit maintenant <code>sprintf</code> et <code>strtod</code>, que le runtime d'OS2PC appelle pour écrire et lire les réels (<code>Str</code>, <code>Write</code>, <code>Val</code>) : elles étaient listées dans DOSCALLS.DLL mais absentes, et tout programme qui affichait un réel s'arrêtait (SYS1804).

<b>Corrigé (OS2PC).</b> Un GIF enregistré par Paint ne commençait pas par <code>GIF87a</code> ou <code>GIF89a</code> : <code>Move(GIF87_SIGNATURE[1], ...)</code> copiait n'importe quoi, par un défaut d'OS2PC sur les constantes chaînes indexées. Paint est recompilé avec le compilateur corrigé. Voir [Construction](Construction#os2pc--constante-chaîne-indexée-nomi-corrigé).


## WorDium (WORDIUM.PAS) : traitement de texte


<b>WorDium</b> est le traitement de texte d'OS/2-0, dans le dossier <b>Productivité</b> (bureau → Productivité → WorDium ; <code>WORDIUM [/CLASSICMENU | /RUBANMENU] [document]</code> à l'invite, <code>WORDIUM /?</code> : aide). Un document (<code>.DOCX</code>, <code>.DOC</code>, <code>.PDF</code>, <code>.GAT</code>, <code>.GPX</code>, <code>.WPD</code>) ouvert depuis un dossier du bureau ou depuis l'Explorateur OS2-Zero s'ouvre aussi dans WorDium. C'est le <code>WORD.PAS</code> du dépôt OFFICE-0, écrit pour MS-DOS (BGI en 640 × 480, souris de l'interruption 33h), porté vers Presentation Manager avec toutes ses fonctions :

<ul>
	<li>saisie et mise en forme : gras, italique, souligné, tailles de 6 à 72 points, 16 couleurs, alignements (gauche, centré, droite, justifié), retraits, filets, sauts de page ; affichage Normal ou Mise en page, règle, zoom ;</li>
	<li>tableaux (insertion, lignes et colonnes, menu contextuel du bouton droit), images (BMP, PCX, GIF, JPEG, TIFF, XBM, BGX, GPX), symboles ;</li>
	<li>boîtes Police, Paragraphe, Zoom, Rechercher, Remplacer, Statistiques, Options, Sommaire de l'aide, À propos ; Annuler et Rétablir ;</li>
	<li>formats : <b>WPD</b> (format natif), <b>DOCX</b> (lecture et écriture : ZIP et Deflate écrits en Pascal, styles, numérotation, en-têtes et pieds de page, images), <b>DOC</b> de Word 97 (lecture), <b>PDF</b> (lecture : texte placé, flux FlateDecode, graphiques), <b>GAT</b> du MonsterBook (lecture et écriture : attributs gras, souligné, italique, double largeur, images <code>[DC:</code>), <b>GPX</b> ;</li>
	<li><b>correcteur d'orthographe</b> (F7) : français, anglais, allemand, espagnol et italien, suggestions, Remplacer, Ignorer ;</li>
	<li>cinq langues de l'interface, comme la version DOS : la variable <code>LANGUAGE</code> (réglée par Configuration du système) choisit le français, l'anglais (EN), l'espagnol (ES ou SP), l'italien (IT) ou l'allemand (DE ou GR) ;</li>
	<li>menus classiques (style Word 2003, par défaut) ou ruban (<code>/RUBANMENU</code>, style Word 2007).</li>
</ul>

<img width="800" height="600" alt="OS/2-0 : WorDium sur un bureau de 800 x 600, avec le document MONSTER.GAT du MonsterBook" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WORDIUM.png" />
<img width="800" height="600" alt="OS/2-0 : WorDium, correcteur d'orthographe en français" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WORDIUM_ORTHO.png" />

<table>
	<tr><th>Partie</th><th>Version DOS (OFFICE-0)</th><th>OS/2-0 (Presentation Manager)</th></tr>
	<tr><td>Fenêtre</td><td>Plein écran BGI 640 × 480, barre de menus dessinée par WorDium</td><td>Fenêtre de PM (barre de titre avec le nom du document, menu système, bouton de réduction, liste des fenêtres) ; l'image de 640 × 480 est gardée en mémoire et montrée par <code>GpiDrawBits</code>, zones modifiées seulement</td></tr>
	<tr><td>Menus</td><td>Menus déroulants de WorDium, F10, Alt+lettre</td><td>Barre de menus de PM construite à partir des menus de WorDium (lettres soulignées, raccourcis à droite, coches de l'Affichage) ; avec le ruban, les titres de la barre de menus de PM sont les onglets</td></tr>
	<tr><td>Boîtes</td><td>Cadres gris, barre de titre bleue</td><td>Barre de titre d'OS/2 (case du menu système, titre centré) ; messages et questions par <code>WinMessageBox</code></td></tr>
	<tr><td>Clavier et souris</td><td><code>ReadKey</code>, interruption 33h ou PtcMouse avec flèche dessinée par WorDium</td><td>WM_CHAR (codes de <code>ReadKey</code>, lettres accentuées de la page de codes 850 acceptées), WM_BUTTON*, pointeur de PM ; fermer la fenêtre : Fichier → Quitter</td></tr>
	<tr><td>Impression</td><td>Absente (« Impression disponible sous Windows »)</td><td>Tampon d'impression d'OS/2 : chaque page est dessinée par la GPI (<code>DevOpenDC</code> OD_QUEUED, PM_Q_STD) et imprimée par PMSPL et PicPrint en graphique ESC/P, page de 8 × 10,5 pouces</td></tr>
</table>

<img width="480" height="633" alt="OS/2-0 : page imprimée par WorDium (MONSTER.GAT), sortie ESC/P du port LPT1 décodée" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WORDIUM_IMPRESSION.png" />

Les exemples <b>MONSTER.GAT</b> (MonsterBook) et <b>LETTRE.PDF</b> (<code>IMAGE/EXEMPLES</code>) sont copiés sur le CD-ROM. WORDIUM.PAS (18 000 lignes) est compilé par OS2PC ; le portage a été vérifié en comparant, fichier par fichier, ce que lisent et écrivent WorDium compilé par Free Pascal sous Linux et WorDium compilé par OS2PC sous OS/2-0 (quatre PDF, un GAT, un DOCX, les enregistrements DOCX, GAT et WPD, les suggestions du correcteur dans les cinq langues) : les résultats sont identiques, et LibreOffice ouvre les DOCX écrits par WorDium. Ce travail a corrigé OS2PC : <code>Assign</code>, <code>Reset</code>, <code>Rewrite</code>, <code>Close</code>… sur une variable fichier qui est un champ d'enregistrement (<code>Z.F</code>), <code>Byte('&lt;')</code> (code du caractère), paramètres <code>Const</code> chaîne recopiés à l'entrée (une chaîne temporaire pouvait être recouverte), types du programme qui masquent les types prédéfinis du même nom (<code>PWord</code>), champs d'un <code>With</code> prioritaires sur les variables, <code>ClrEol</code> qui applique la couleur courante (la ligne de titre de CMD est bleue sur toute la largeur). Le noyau sert les <code>GetMem</code> de 64 Ko et plus par de grands blocs de mémoire physique (le tas du noyau ne compte que quelques Mo) ; PMSPL transmet la taille de page <code>/W:</code> <code>/H:</code> à PicPrint.

## Excelsior (EXCELSIO.PAS) : tableur


<b>Excelsior</b> est le tableur d'OS/2-0, dans le dossier <b>Productivité</b> (bureau → Productivité → Excelsior ; <code>EXCELSIO [/CLASSICMENU | /RUBANMENU] [classeur]</code> à l'invite, <code>EXCELSIO /?</code> : aide). Un classeur (<code>.XLC</code>, <code>.XLS</code>, <code>.XLSX</code>) ouvert depuis un dossier du bureau ou depuis l'Explorateur OS2-Zero s'ouvre aussi dans Excelsior. C'est le <code>EXCEL.PAS</code> du dépôt OFFICE-0, écrit pour MS-DOS (BGI en 640 × 480, souris de l'interruption 33h), porté vers Presentation Manager avec toutes ses fonctions :

<ul>
	<li>les mêmes dimensions que la version DOS : <b>16 feuilles de 4096 lignes sur 256 colonnes</b> (A à IV), lignes allouées à la demande ; onglets des feuilles (insérer, renommer, supprimer), largeurs des colonnes et hauteurs des lignes ;</li>
	<li>saisie et barre de formule ; <b>formules</b> avec opérateurs (+ − × ÷ ^ &amp; comparaisons), plages et références, recalcul automatique, erreurs (#DIV/0!, #VALUE!, #NAME?, #CIRC!) et une cinquantaine de fonctions en anglais ou en français (SUM, AVERAGE/MOYENNE, MIN, MAX, COUNT, PRODUCT/PRODUIT, IF/SI, ROUND/ARRONDI, SQRT/RACINE, POWER/PUISSANCE, LEFT/GAUCHE, MID/STXT, LEN/NBCAR, UPPER/MAJUSCULE, AND/ET, OR/OU, MOD, INT/ENT, PI, TODAY/AUJOURDHUI…) ;</li>
	<li>sélection (souris, F8), Couper, Copier, Coller, Annuler et Rétablir (30 niveaux), menus contextuels des cellules et des onglets ;</li>
	<li>mise en forme des cellules : gras, italique, souligné, alignements, formats Nombre, Pourcentage, Monétaire, Date et Texte, couleurs du texte et du fond ;</li>
	<li><b>graphiques</b> (barres, lignes, secteurs) et images BMP ancrés aux cellules ;</li>
	<li>formats : <b>XLC</b> (format natif), <b>XLS</b> d'Excel 97 à 2003 (BIFF8 dans un conteneur OLE2, lecture et écriture) et <b>XLSX</b> (ZIP et Deflate écrits en Pascal, lecture et écriture) ; boîtes Ouvrir et Enregistrer sous avec les lecteurs et les dossiers ;</li>
	<li>menus classiques (style Excel 2003, par défaut) ou ruban (<code>/RUBANMENU</code>, style Excel 2007).</li>
</ul>

<img width="800" height="600" alt="OS/2-0 : Excelsior sur un bureau de 800 x 600, avec le classeur BUDGET.XLC et un graphique en secteurs" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EXCELSIOR.png" />
<img width="800" height="600" alt="OS/2-0 : Excelsior avec le ruban (/RUBANMENU)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/EXCELSIOR_RUBAN.png" />

<table>
	<tr><th>Partie</th><th>Version DOS (OFFICE-0)</th><th>OS/2-0 (Presentation Manager)</th></tr>
	<tr><td>Fenêtre</td><td>Plein écran BGI 640 × 480, barre de menus dessinée par Excelsior</td><td>Fenêtre de PM (barre de titre avec le nom du classeur, menu système, bouton de réduction, liste des fenêtres) ; l'image de 640 × 480 est gardée en mémoire et montrée par <code>GpiDrawBits</code>, zones modifiées seulement</td></tr>
	<tr><td>Menus</td><td>Menus déroulants d'Excelsior, F10, Alt+lettre</td><td>Barre de menus de PM construite à partir des menus d'Excelsior (lettres soulignées, raccourcis à droite ; les commandes que la version DOS n'a pas sont grisées, comme dans son ruban) ; avec le ruban, les titres de la barre de menus de PM sont les onglets</td></tr>
	<tr><td>Boîtes</td><td>Cadres gris, barre de titre bleue</td><td>Barre de titre d'OS/2 (case du menu système, titre centré) ; messages et confirmations par <code>WinMessageBox</code></td></tr>
	<tr><td>Clavier et souris</td><td><code>ReadKey</code>, interruption 33h ou PtcMouse</td><td>WM_CHAR (codes de <code>ReadKey</code>), WM_BUTTON*, pointeur de PM ; Alt+F4 ou fermer la fenêtre : Quitter ; la boucle principale rend la main à OS/2 quand il n'y a rien à faire</td></tr>
</table>

L'exemple <b>BUDGET.XLC</b> (<code>IMAGE/EXEMPLES</code> : deux feuilles, une trentaine de formules, formats et couleurs) est copié sur le CD-ROM. EXCELSIO.PAS (9 400 lignes) est compilé par OS2PC ; le portage a été vérifié en comparant ce que lisent et écrivent Excelsior compilé par Free Pascal sous Linux et Excelsior compilé par OS2PC sous OS/2-0 (un XLC avec formules, un XLSX et un XLS écrits par LibreOffice ; pour chacun, les cellules calculées, puis les enregistrements XLC, XLS et XLSX relus) : les résultats sont identiques (les fichiers XLC d'OS/2 ont des fins de ligne CR-LF). Des défauts de la version DOS sont corrigés : le flux XLS de moins de 4096 octets (qui doit aller dans le mini-flux d'OLE2) est complété comme le fait Excel et la longueur de l'enregistrement FONT est la bonne (ni Excel, ni LibreOffice, ni Excelsior lui-même ne relisaient les XLS d'Excelsior ; LibreOffice les ouvre maintenant) ; la lecture XLS prend les nombres RK et MULRK et les résultats des formules (FORMULA, STRING) qu'écrivent Excel et LibreOffice ; une formule dont le résultat est un texte (<code>=SI(…;"grand";"petit")</code>, <code>=A2&amp;" et "&amp;A3</code>) est enregistrée en XLS et en XLSX avec ce texte, et non comme le nombre 0. Ce travail a corrigé OS2PC : un <code>Break</code> ou un <code>Continue</code> placé dans un <code>Case</code> laissait le sélecteur du <code>Case</code> sur la pile (la boucle <code>For</code> qui l'entourait relisait sa borne au mauvais endroit). Le noyau honore la réserve de pile de l'en-tête PE quand un programme demande plus de 1 Mo (<code>{$M}</code> d'OS2PC ; Excelsior prend 2 Mo pour l'évaluation récursive des formules) et sert jusqu'à 2048 grands blocs de mémoire par processus (une ligne d'Excelsior en est un).

Les boîtes qu'Excelsior dessine lui-même et qui attendent la souris (<i>À propos de Excelsior</i>, <i>Format de cellule</i>, attente du relâchement du bouton après une boîte de message) rendent la main aux autres programmes de PM toutes les 10 ms (<code>DosSleep</code>), comme sa boucle principale : North Commander, le bureau et les autres fenêtres continuent de se redessiner pendant qu'elles sont ouvertes, et le clic sur le bouton OK de la boîte <i>À propos</i> ne sélectionne plus la cellule qui est dessous.

## Outlink (OUTLINK.PAS) : courrier IMAP, POP3 et SMTP


<b>Outlink</b> est le client de messagerie d'OS/2-0, dans le dossier <b>Productivité</b> (bureau → Productivité → Outlink ; <code>OUTLINK [/ACCOUNTS:fichier]</code> à l'invite). C'est un portage de <code>OUTLOOK.PAS</code>, le clone d'Outlook du dépôt OFFICE-0, écrit pour MS-DOS : la version d'origine dessine avec l'unité Graph du BGI, lit la souris par l'interruption 33h et passe par un pilote de paquets pour le réseau. Sous OS/2-0, Outlink est une vraie fenêtre de Presentation Manager, avec la barre de titre et la barre de menus d'OS/2 (Fichier, Édition, Affichage, Outils, Message, ?, avec leurs lettres soulignées et leurs raccourcis), et ses communications passent par l'API réseau d'OS/2 : les sockets de <b>TCPIP32.DLL</b> (<code>gethostbyname</code>, <code>socket</code>, <code>connect</code>, <code>send</code>, <code>recv</code>, <code>soclose</code>) et le chiffrement de <b>TLS32.DLL</b> (TLS 1.3 et 1.2).

Outlink figure aussi dans le dossier <b>Outils réseau</b> (bureau → Outils réseau → Outlink), à côté du Client IRC et du Client Usenet : c'est le même programme, sous une seconde icône.

<img width="640" height="480" alt="OS/2-0 : Outlink, boîte de réception IMAP et prévisualisation d'un message" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OUTLINK.png" />
<img width="640" height="480" alt="OS/2-0 : Outlink, nouveau message" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OUTLINK_MESSAGE.png" />

<table>
	<tr><th>Partie</th><th>Description</th></tr>
	<tr><td>Fenêtre</td><td>Barre d'outils (Nouveau, Répondre, Répondre à tous, Transférer, Envoyer/Recevoir, Supprimer, Imprimer, Adresses), dossiers des comptes, liste des messages (priorité, pièce jointe, indicateur, De, Objet, Date JJ/MM/AA, Taille ; tri par colonne), volet de prévisualisation avec défilement, barre d'état. L'image est dessinée en mémoire et seules les zones changées sont recopiées (<code>GpiDrawBits</code>).</td></tr>
	<tr><td>Comptes</td><td>Outils → Comptes (fichier <code>OUTLINK.ACC</code> à côté du programme, ou <code>/ACCOUNTS:</code>) : réception IMAP ou POP3, envoi SMTP (AUTH PLAIN) ; pour chaque serveur, sans chiffrement, TLS implicite (993, 995, 465) ou STARTTLS (IMAP, SMTP) / STLS (POP3).</td></tr>
	<tr><td>Envoyer/Recevoir (F5)</td><td>Relève la boîte de réception du compte choisi (les 100 messages les plus récents) ; au démarrage, relève du compte par défaut. Une fenêtre d'attente montre l'avancement.</td></tr>
	<tr><td>Lecture</td><td>Clic ou flèches, Pg préc./Pg suiv., Début, Fin (la liste défile ; la version DOS ne montrait que les premiers messages). En-têtes MIME (<code>=?UTF-8?Q?…?=</code>, <code>=?ISO-8859-1?B?…?=</code>), corps <i>quoted-printable</i> ou base64, parties <code>multipart</code> (le texte est choisi, les pièces jointes signalées), HTML ramené à du texte (paragraphes, listes, entités <code>&amp;eacute;</code> et <code>&amp;#233;</code>, style et script omis) ; UTF-8, ISO-8859-1 et Windows-1252 convertis en page de codes 850 : les accents sont conservés (la version DOS les retirait). Messages complets gardés dans de grands tampons (la version DOS se limitait à des chaînes de 255 caractères).</td></tr>
	<tr><td>Écriture</td><td>Nouveau message (Ctrl+N), Répondre (Ctrl+R), Transférer (Ctrl+F) : A, Cc, Cci (plusieurs adresses séparées par des virgules), Objet, texte ; envoi en Windows-1252 8 bits, transparence des points (<i>dot-stuffing</i>). Fichier → Ouvrir (.eml) et Enregistrer sous.</td></tr>
</table>

Les raccourcis affichés dans les menus (F1, F5, Ctrl+lettre, Suppr) sont maintenant tous traités ; Échap ferme les menus et les boîtes mais ne quitte plus le programme (Fichier → Quitter ou Alt+F4). Limites : les pièces jointes ne sont pas envoyées, et comme pour le Navigateur Web et WGET, le certificat du serveur n'est pas vérifié. Il faut le composant <b>Réseau TCP/IP</b> de l'installation (TCPIP32.DLL, TLS32.DLL et un pilote de carte).

Le portage a mis au jour quelques défauts corrigés au passage : <b>OS2PC</b> comparait mal deux chaînes calculées (<code>Copy(S,1,6) = T + ' '</code> était toujours vrai : l'opérande de gauche est maintenant copié dans un tampon avant la comparaison), <code>Delete(S, I, N)</code> lisait au-delà de la fin de la chaîne quand <code>N</code> dépassait la longueur (le nombre est maintenant borné), <code>GetFAttr</code> et <code>SetFAttr</code> lisaient le nom à la mauvaise place dans la variable fichier et réutilisaient les mêmes étiquettes à chaque appel (deux <code>GetFAttr</code> dans un programme faisaient boucler le second), et les zéros de fin du segment de données n'étaient pas écrits dans le .EXE (les données initialisées sont placées avant les tableaux à zéro, que le chargeur du noyau remplit déjà de zéros ; OUTLINK.EXE fait ainsi 1 Mo). <b>PMGPI.DLL</b> convertissait la couleur de chaque point dans <code>GpiDrawBits</code> ; une copie simple (SRCCOPY, sans étirement, image de 1, 4 ou 8 bits par point) convertit maintenant la palette une seule fois, ce qui accélère tous les programmes qui dessinent dans une image en mémoire (Outlink, Notator, les jeux).

<b>Corrigé (OS2PC).</b> Les fichiers de sauvegarde d'Outlink portaient une signature décalée d'un caractère (<code>EBACKUP</code> suivi d'un #0 au lieu de <code>OEBACKUP</code>), par un défaut d'OS2PC sur les constantes chaînes indexées. Outlink est recompilé avec le compilateur corrigé ; les sauvegardes faites avant restent lisibles. Voir [Construction](Construction#os2pc--constante-chaîne-indexée-nomi-corrigé).

<b>Nouveau (demande 368) : optimisations des registres d'OS2PC.</b> La directive <code>{$OPTIMIZATION REGVAR,PEEPHOLE}</code> est active dans tout OUTLINK.PAS (dans <code>{$IFDEF OS2PC}</code>), avec <code>Register</code> sur 13 petites routines (OsWrB, OsPkB, OsWrW, OsWrL, OsRdL, OsLo16, OsHi16, OsS16, OsPlot, OsKeyPush, OsFillB, OlSortCmp, CalendarDays ; toutes vérifiées dans le listage <code>-asm</code> : entrée <code>NOM_R</code>). Points chauds relevés par échantillonnage du registre EIP dans QEMU et corrigés sans changer ce qui est affiché : les rangées de l'image (fonds, barres, cadres) sont remplies par <code>OsFillB</code> (<code>REP STOSD</code>) au lieu d'un point à la fois, les traits verticaux par <code>OsVSpan</code>, le texte est écrit directement dans l'image avec des bornes calculées une fois par chaîne, le tri des messages est un tri par fusion stable sur des clés préparées une fois (l'ancien tri à bulles relisait les en-têtes du message à chaque comparaison), et le calendrier calcule le moment de chaque rendez-vous une fois par dessin au lieu d'une fois par jour affiché ; les ensembles (<code>In [...]</code>) des fonctions de dates sont remplacés par des comparaisons.

Nouvelle option <code>OUTLINK /BENCH</code> : banc d'essai sur COM1 (100 courriels MIME fictifs du domaine <code>exemple.org</code> : <i>quoted-printable</i> UTF-8, ISO-8859-1, <code>multipart/alternative</code>, pièces jointes en base64, HTML Windows-1252), avec le temps et une empreinte de chaque étape ; rien n'est enregistré. Mesures (QEMU <code>-icount shift=1</code>, temps de l'invité, deux tours identiques à 50 ms près ; « avant » est le source d'origine avec les deux corrections ci-dessous, pour comparer à résultats égaux) :

<table>
	<tr><th>Étape</th><th>Avant</th><th>Directive seule</th><th>Après</th></tr>
	<tr><td>Réception de 100 messages (×3)</td><td>2,35 s</td><td>2,05 s</td><td>1,36 s</td></tr>
	<tr><td>Dessin complet de la fenêtre (×10)</td><td>0,53 s</td><td>0,35 s</td><td>0,06 s</td></tr>
	<tr><td>Navigation au clavier (260 touches)</td><td>7,06 s</td><td>4,30 s</td><td>0,55 s</td></tr>
	<tr><td>Clic sur chaque message (×2)</td><td>5,38 s</td><td>3,28 s</td><td>0,42 s</td></tr>
	<tr><td>Tri par chaque colonne (2 sens)</td><td>15,96 s</td><td>14,69 s</td><td>0,12 s</td></tr>
	<tr><td>Rédaction d'un message (frappe)</td><td>18,64 s</td><td>12,39 s</td><td>0,64 s</td></tr>
	<tr><td>Réponse à 20 messages</td><td>1,80 s</td><td>1,17 s</td><td>0,11 s</td></tr>
	<tr><td>Calendrier (64 jours et mois)</td><td>8,78 s</td><td>7,33 s</td><td>0,40 s</td></tr>
	<tr><td>Agenda du jour et nouveau rendez-vous</td><td>7,20 s</td><td>5,71 s</td><td>0,36 s</td></tr>
	<tr><td>Boîtes de dialogue (6 × 3)</td><td>2,22 s</td><td>1,46 s</td><td>0,25 s</td></tr>
	<tr><td><b>Total</b></td><td><b>69,92 s</b></td><td><b>52,73 s</b></td><td><b>4,27 s</b></td></tr>
</table>

Les empreintes (messages lus, image dessinée, ordre des tris, rendez-vous) sont les mêmes avant et après pour toutes les étapes. OUTLINK.EXE (non compressé, banc compris) : 1 119 232 octets avant, 986 112 avec la directive seule, 989 696 après (1 064 960 octets sans le banc avant la demande).

<b>Corrigé (demande 368).</b> Deux défauts trouvés par le banc : (1) le calendrier marquait d'une étoile des jours sans rendez-vous (sur la capture ci-dessous, seul le 29 doit l'être ; avant, la plupart des jours du mois l'étaient) : <code>TEventMoment(Days)</code>, transtypage par un alias de <code>Real</code>, ne chargeait pas la valeur dans le x87 avec OS2PC ; le calcul s'écrit maintenant <code>Days * 1440.0</code>. (2) Des messages reçus sans pièce jointe recevaient le trombone : dans <code>Pos('ATTACHMENT', OlUp(OlHdr(...)))</code>, le motif placé par OS2PC dans son anneau de chaînes temporaires était recouvert par les centaines de chaînes temporaires d'<code>OlHdr</code> avant l'appel ; l'en-tête est maintenant d'abord rangé dans une variable.

<img width="640" height="480" alt="OS2-Zero : Outlink, courriel ouvert et calendrier avec un rendez-vous le 29 décembre" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/OUTLINK_CALENDRIER.png" />


## Gestionnaire des tâches (TASKMGR.PAS)


L'OS/2 d'origine n'avait <b>pas de gestionnaire des tâches</b> : la Liste des fenêtres (Ctrl+Échap) permettait seulement de passer d'un programme à l'autre ou d'en fermer un, sans rien dire de l'occupation du processeur ni de la mémoire. OS/2-0 en ajoute un : <b>TASKMGR.PAS</b> (TASKMGR.EXE) reprend la présentation et les fonctions du Gestionnaire des tâches de Windows XP, avec l'apparence d'OS/2 Warp 3 (fond gris, reliefs, onglets de carnet, cadres de groupe gravés, boutons de PM). On l'ouvre par le menu contextuel du bureau (<b>Gestionnaire des tâches</b>) ou par son objet du dossier <b>Système OS2-Zero</b> (icône d'un moniteur avec sa courbe).

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TASKMGR_PERF.png" width="400" alt="Gestionnaire des tâches : Performances"><br><i>Performances : utilisation du processeur (temps du noyau en rouge) et de la mémoire, pendant le lancement de Klondike puis de Mahjongg</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TASKMGR_PROC.png" width="400" alt="Gestionnaire des tâches : Processus"><br><i>Processus : nom, PID, processeur, mémoire, fils et session de chaque processus, triés par colonne</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TASKMGR_RESEAU.png" width="400" alt="Gestionnaire des tâches : Réseau"><br><i>Réseau : trames par seconde de l'interface lan0 (carte Intel PRO/1000, adresse obtenue par DHCP)</i></td>
		<td></td>
	</tr>
</table>

<table>
	<tr><th>Onglet</th><th>Contenu</th></tr>
	<tr><td><b>Applications</b></td><td>Fenêtres principales des programmes (cadres de PMWIN avec un titre) et sessions plein écran. <b>Fin de tâche</b> (WM_CLOSE à la fenêtre, ou arrêt des processus de la session), <b>Basculer vers</b> (double clic, Entrée), <b>Nouvelle tâche...</b> (dialogue « Créer une nouvelle tâche » : le programme est cherché dans le répertoire courant, le PATH et C:\ ; un programme de PM démarre dans la session de PM, les autres dans une nouvelle session ; .CMD et .BAT par CMD.EXE).</td></tr>
	<tr><td><b>Processus</b></td><td>Nom de l'image et type (PM, VIO, LX, DOS), PID, utilisation du processeur (%), mémoire (fenêtre du processus, blocs du tas du noyau, grands blocs), nombre de fils, session ; le <b>Processus inactif</b> et le noyau (<b>OS2KRNL</b>) ; tri en cliquant les titres des colonnes. <b>Terminer le processus</b> (Suppr), après confirmation : DosKillProcess.</td></tr>
	<tr><td><b>Performances</b></td><td>Jauge et historique de l'utilisation du processeur (vert vif sur grille vert sombre qui défile ; temps du noyau en rouge : menu Affichage), jauge et historique de la mémoire utilisée (jaune) ; <b>Totaux</b> (handles, fils, processus), <b>Mémoire physique</b> (totale, disponible, disque virtuel), <b>Charge dédiée</b> (totale, limite, maximale), <b>Mémoire du noyau</b> (totale, tas des processus, noyau).</td></tr>
	<tr><td><b>Réseau</b></td><td>Historique des trames par seconde de l'interface lan0 (échelle automatique), carte et pilote, adresse MAC, état de la liaison et adresse IP, trames reçues et envoyées (TCPIP32.DLL).</td></tr>
	<tr><td><b>Utilisateurs</b></td><td>Sessions de l'utilisateur : numéro, état (actif au premier plan, arrière-plan, inactif) et titre ; <b>Basculer vers</b>, <b>Fermer la session</b> (arrête ses programmes).</td></tr>
	<tr><td>Menus et barre d'état</td><td>Fichier (Nouvelle tâche, Quitter), Affichage (Actualiser maintenant F5, fréquence d'actualisation haute 0,5 s, normale 1 s, basse 4 s ou suspendue, temps du noyau), Aide ; barre d'état : processus, utilisation du processeur, charge dédiée. Ctrl+Tab change d'onglet.</td></tr>
</table>

Le multitâche du noyau existait (tâches, ordonnanceur préemptif, sessions) ; pour le Gestionnaire des tâches, le noyau compte maintenant le temps du processeur à chaque interruption de la minuterie (100 Hz) : temps <b>inactif</b> (processeur arrêté par hlt dans la boucle d'attente), temps de chaque <b>processus</b>, temps du <b>noyau</b> (code interrompu hors du programme : noyau et DLL du système). Deux nouvelles fonctions le donnent aux programmes : <b>KrnTaskCtl 34</b> (état du système : tops, temps inactif et du noyau, mémoire physique et disponible, tas du noyau, fils, processus, handles, disque virtuel) et <b>KrnTaskCtl 35</b> (un processus : PID, parent, fils, temps du processeur, mémoire, session, type, nom et chemin). PMWIN détruit maintenant les fenêtres d'un processus terminé de force (au plus une fois par seconde, pendant l'attente des messages) et efface le curseur d'une fenêtre détruite. Les graphiques utilisent des couleurs RGB (GpiCreateLogColorTable, LCOLF_RGB) quand l'écran a plus de 16 couleurs.

<b>Nouveau (optimiseur d'OS2PC).</b> TASKMGR.PAS est compilé avec <code>{$OPTIMIZATION REGVAR,PEEPHOLE}</code> et ses routines <code>RdB</code>, <code>WrB</code>, <code>RdL</code>, <code>MinI</code>, <code>MaxI</code> sont en <code>Register</code> : 84 992 → 77 824 octets (−8 %). Essai dans QEMU : onglets Performances (graphiques) et Processus.

<b>Corrigé (demande 173) : tout au clavier.</b> Quand la souris manquait (demande 152), le Gestionnaire des tâches ne se menait pas au clavier : Tab ne faisait rien, et les flèches et les pages ne servaient qu'à la liste de l'onglet affiché (rien sur Performances, l'onglet de départ). Il se mène maintenant comme un carnet d'OS/2 :

<table>
	<tr><th>Touches</th><th>Effet</th></tr>
	<tr><td>Tab, Maj+Tab</td><td>Focus suivant ou précédent : onglets, liste (Applications, Processus, Utilisateurs), puis chaque bouton ; l'élément qui a le focus a un cadre pointillé (blanc sur la ligne choisie).</td></tr>
	<tr><td>Ctrl+PgSuiv, Ctrl+PgPrec, Ctrl+Tab, Ctrl+Maj+Tab</td><td>Onglet suivant ou précédent (en boucle) ; avec le focus sur les onglets : flèches gauche et droite, Début et Fin.</td></tr>
	<tr><td>Haut, Bas, PgPrec, PgSuiv, Début, Fin</td><td>Ligne choisie dans la liste, avec défilement (Bas depuis les onglets entre dans la liste).</td></tr>
	<tr><td>Gauche, Droite</td><td>Entre les boutons quand l'un d'eux a le focus.</td></tr>
	<tr><td>Entrée, Espace</td><td>Bouton qui a le focus ; dans la liste, l'action par défaut (Basculer vers pour Applications et Utilisateurs).</td></tr>
	<tr><td>Suppr</td><td>Fin de tâche (avec confirmation), Terminer le processus, Fermer la session.</td></tr>
	<tr><td>F10, Alt, Alt+lettre soulignée</td><td>Menus Fichier, Affichage, Aide (PMWIN) ; F1 aide, F5 actualiser.</td></tr>
</table>

Les questions Oui / Non du Gestionnaire des tâches ont maintenant <b>Non</b> comme bouton par défaut : dans une boîte Oui / Non sans Annuler, Échap rend le bouton par défaut de PMWIN, et Échap dans « Fin de tâche » fermait donc le programme. Essai dans QEMU au clavier seul (sendkey), le Gestionnaire étant ouvert : Tab des onglets à la liste et aux boutons, Ctrl+PgPrec et Ctrl+PgSuiv, flèches et Fin dans les listes Processus et Utilisateurs, Entrée sur « Terminer le processus » puis Entrée (Non : rien n'est arrêté), Suppr puis Échap, F10 et Alt+A (menu Affichage).

<img width="640" height="480" alt="Gestionnaire des tâches mené au clavier : focus sur la liste des processus" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TASKMGR_CLAVIER.png" />

<b>Nouveau (demande 398) : un historique par processeur.</b> Sous VirtualBox, AWS ou QEMU avec plusieurs cœurs, le Gestionnaire des tâches ne montrait qu'un processeur : le noyau n'en utilisait qu'un. Le noyau est maintenant [multiprocesseur](Amorce-et-noyau#multiprocesseur-smp--détection-des-processeurs-démarrage-des-ap-et-calcul-en-parallèle-nouveau-demande-398) et le Gestionnaire des tâches le montre :
<ul>
	<li>onglet <b>Performances</b> : le cadre s'appelle « Historique de l'utilisation UC (<i>n</i> processeurs) » et contient un historique par processeur, numéroté en haut à gauche (comme l'option « Un graphique par UC » de Windows) ; le temps du noyau (en rouge, menu Affichage) n'est tracé que sur le processeur 0, le seul où le noyau s'exécute ; la jauge <b>UC</b> et la barre d'état donnent la moyenne de tous les processeurs. Avec un seul processeur, l'onglet est le même qu'avant ;</li>
	<li>onglet <b>Processus</b> : le pourcentage d'un processus est rapporté à l'ensemble des processeurs (deux programmes de calcul sur quatre processeurs : 25 % chacun, et le processus inactif le reste), comme dans Windows ;</li>
	<li>les chiffres viennent de <code>KrnTaskCtl 240</code> (processeurs en service) et <code>KrnTaskCtl 241</code> (tops occupés et de repos de chaque processeur : le processeur 0 compte par la minuterie du PIT, les autres par la minuterie de leur APIC local, à 100 Hz aussi).</li>
</ul>
<b>Corrigé en même temps :</b> une courbe à 100 % se confondait avec le bord haut du cadre ; les courbes vont maintenant de 2 points au-dessus du bord bas (0) à 3 points sous le bord haut (100 %).

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TASKMGR_SMP4.png" width="400" alt="Gestionnaire des tâches : quatre processeurs, deux programmes de calcul sur les processeurs 1 et 2"><br><i>Quatre processeurs (QEMU <code>-smp 4</code>) : deux <code>SMPTEST /CHARGE</code> occupent les processeurs 1 et 2, UC 53 %</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TASKMGR_SMP4_PROC.png" width="400" alt="Gestionnaire des tâches : onglet Processus, deux SMPTEST à 25 %"><br><i>Processus : chacun des deux programmes de calcul compte pour 25 % des quatre processeurs</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TASKMGR_SMP2.png" width="400" alt="Gestionnaire des tâches : deux processeurs"><br><i>Deux processeurs : un calcul sur le processeur 1 tout le temps, un second 25 s sur le processeur 0</i></td>
		<td></td>
	</tr>
</table>

<b>Essai</b> (QEMU <code>-smp 2</code> et <code>-smp 4</code>, CD en direct) : <code>DETACH SMPTEST /CHARGE:600</code> une ou deux fois, puis <code>DETACH TASKMGR</code> : les courbes des processeurs occupés montent à 100 %, celle du processeur 0 reste basse ; un <code>DETACH SMPTEST /CHARGE:25</code> de plus (les AP étant occupés) fait monter le processeur 0 pendant 25 s. Avec <code>-smp 1</code>, l'onglet n'a qu'un historique, comme avant.

## Navigateur Web (BROWSER.PAS)


On a beaucoup reproché à OS/2 Warp 3 sa faiblesse sur le <b>Web</b> : à l'heure où Internet arrivait chez tout le monde, il n'offrait qu'un navigateur à part, le WebExplorer de l'Internet Access Kit, vite dépassé (ni JavaScript, ni outils pour les développeurs) et mal intégré au reste du système. OS/2-0 en a un, intégré au bureau : <b>BROWSER.PAS</b> (BROWSER.EXE). On l'ouvre par le menu contextuel du bureau (<b>Navigateur Web</b>), par son icône du bureau (un globe devant une page) ou par son objet du dossier <b>Système OS2-Zero</b> ; depuis CMD, <code>BROWSER adresse</code> l'ouvre sur une page.

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WEB_BUREAU.png" width="400" alt="Bureau : icône et menu contextuel du Navigateur Web"><br><i>Le Navigateur Web sur le bureau et dans son menu contextuel</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WEB_GLADIR.png" width="400" alt="Navigateur Web : page de type Gladir.com"><br><i>Page reproduisant la structure de www.gladir.com : bandeau, colonne de rubriques, tableaux imbriqués, images</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WEB_GOOGLE.png" width="400" alt="Navigateur Web : page de type Google"><br><i>Page reproduisant celle de www.google.ca : logo PNG, formulaire de recherche, scripts</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WEB_JS.png" width="400" alt="Navigateur Web : démonstration JavaScript"><br><i>JavaScript : document.write, DOM modifié par un clic, horloge (setInterval), feuille CSS externe</i></td>
	</tr>
</table>

### Le concept : le navigateur de DEV-COOLS, refait pour Presentation Manager


Le point de départ est le navigateur graphique <b>BROWSER.PAS</b> du dépôt <b>DEV-COOLS</b> (Turbo Pascal / Free Pascal, unité Graph, WinInet). Son architecture est gardée : lecture de la source HTML, analyseur qui construit un arbre de nœuds, moteur de rendu par balises, décodeurs d'images GIF, PNG, JPEG et BMP, historique, favoris, barre d'adresse et boutons Précédent / Suivant / Actualiser. Tout le reste est refait pour qu'il soit un vrai programme d'OS/2, qui ne pourrait pas tourner ailleurs :

<table>
	<tr><th>Élément</th><th>Avec l'apparence d'OS/2 Warp 3</th></tr>
	<tr><td>Fenêtre</td><td>Cadre de PM redimensionnable (titre, menu système, bordure), vrai menu de PM (Fichier, Affichage, Aller, Signets, Options, Aide), raccourcis (Alt+Gauche, F5, Ctrl+U, F12...), barre d'état gravée, boîtes de message et dialogues de PM.</td></tr>
	<tr><td>Barre d'outils</td><td>Boutons en relief portant des <b>icônes d'OS/2</b> créées par l'API des pointeurs et icônes (WinCreatePointerIndirect, WinDrawPointer) : Précédent, Suivant, Arrêter, Actualiser, Accueil, Signets, Code source ; grisées (DP_HALFTONED) quand l'action est impossible ; globe d'OS/2 allumé pendant le chargement, grisé ensuite.</td></tr>
	<tr><td>Contrôles</td><td>Champ d'adresse WC_ENTRYFIELD (tout sélectionné à l'activation : la frappe remplace l'adresse), barre de défilement WC_SCROLLBAR, menu contextuel par WinCreateMenu et WinPopupMenu, presse-papiers de PM.</td></tr>
	<tr><td>Dessin</td><td>GPI : couleurs RGB, polices mises à l'échelle (GpiSetCharBox), images par GpiDrawBits, à partir d'une liste d'affichage ; le défilement et les scripts ne redessinent que ce qui change. En 16 couleurs, les couleurs des pages sont ramenées à celles de la palette.</td></tr>
	<tr><td>Réseau</td><td>TCPIP32.DLL d'OS/2-0 (HTTP/1.1 : redirections, transfert « chunked », proxy HTTP), dans un fil d'exécution à part : la fenêtre reste vivante pendant le chargement (bouton Arrêter).</td></tr>
	<tr><td>Réglages</td><td>Signets, page d'accueil, proxy et options dans <b>OS2.INI</b> (application BROWSER).</td></tr>
</table>

### Les problèmes corrigés


Le navigateur d'origine plantait sur <b>www.google.ca</b> et sur <b>www.gladir.com</b>. Les causes, et celles trouvées en chemin dans OS/2-0 lui-même, sont corrigées :

<table>
	<tr><th>Problème</th><th>Correction</th></tr>
	<tr><td>Le contenu des &lt;script&gt; et &lt;style&gt; était analysé comme du HTML (un <code>a&lt;b</code> d'un script ouvrait des balises sans fin)</td><td>Contenu de &lt;script&gt;, &lt;style&gt; et &lt;textarea&gt; lu comme texte brut, jusqu'à sa balise de fin.</td></tr>
	<tr><td>Pages très imbriquées (tableaux dans des tableaux), pages énormes</td><td>Profondeur de l'arbre et de la récursion bornées, tableaux aux colonnes et lignes bornées (au-delà de 12 niveaux, cellules mesurées simplement), corps des réponses et images de taille bornée, mémoire épuisée gérée (page tronquée au lieu d'un plantage).</td></tr>
	<tr><td>Accents illisibles</td><td>UTF-8 reconnu par validation des séquences complètes, converti en page de codes 850 ; entités inconnues gardées telles quelles.</td></tr>
	<tr><td>Attributs sans valeur ou mal fermés, images tronquées ou corrompues</td><td>Analyseur tolérant ; décodeurs d'images vérifiés à chaque lecture (image ignorée au lieu d'un plantage).</td></tr>
	<tr><td>Boucle sans fin dans un script</td><td>Budget d'instructions et mémoire bornée pour le JavaScript : le script est arrêté, avec un message dans la Console.</td></tr>
	<tr><td>Débordement de pile (« runtime error 216 ») sur certaines pages</td><td>Défaut du compilateur <b>OS2PC</b> : ses routines de chaînes écrivaient un octet nul <i>après</i> le 255<sup>e</sup> caractère, une case trop loin. Elles sont maintenant limitées à 254 caractères.</td></tr>
	<tr><td><code>Break</code> compilé comme un appel de procédure, appels à des procédures inexistantes acceptés sans rien dire</td><td>OS2PC : un littéral d'un caractère comme <code>')'</code> était confondu avec la ponctuation, ce qui faussait la suite de l'instruction. Il avertit aussi maintenant des procédures et fonctions non définies (et, avec -w, des variables implicites).</td></tr>
	<tr><td>Fonction qui s'appelait elle-même sans fin (plantage TRAP 6)</td><td>OS2PC compile le nom d'une fonction lu dans son propre corps comme un appel récursif : le navigateur utilise une variable locale pour le résultat.</td></tr>
	<tr><td>Calculs en virgule flottante faux quand plusieurs programmes tournent</td><td>Noyau : l'état du coprocesseur x87 est sauvé et rendu à chaque changement de tâche (FNSAVE, FRSTOR).</td></tr>
	<tr><td>F12 agissait comme F5</td><td>PMWIN : codes de balayage de F11 et F12 (0x57 et 0x58) traduits en VK_F11 et VK_F12.</td></tr>
	<tr><td>Page qui clignotait chaque seconde avec une horloge en JavaScript</td><td>Redessin partiel : après chaque mise en page, seules les opérations de dessin qui ont changé sont invalidées.</td></tr>
</table>

Pour s'en assurer, le moteur (analyseur, CSS, mise en page, JavaScript) est aussi compilé par Free Pascal sur l'hôte, avec vérification des bornes, et passé au <b>test aléatoire</b> : 400 pages HTML et 600 scripts déformés au hasard, sans aucun plantage ; puis 40 pages dans OS/2-0 sous QEMU. Remarque : l'environnement des essais n'avait pas accès aux vrais sites ; www.google.ca et www.gladir.com ont donc été <b>reproduits</b> sur un petit serveur HTTP local (même structure, mêmes pièges : scripts, tableaux imbriqués, UTF-8, images), que QEMU voit à l'adresse 10.0.2.2.

### Les possibilités


<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WEB_MENU.png" width="400" alt="Navigateur Web : menu contextuel d'un lien"><br><i>Bouton 2 sur un lien : menu contextuel de PM</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WEB_QR.png" width="400" alt="Navigateur Web : code QR de la page"><br><i>Créer un code QR pour cette page : à lire avec un téléphone</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WEB_SOURCE.png" width="400" alt="Navigateur Web : code source"><br><i>Code source (view-source:, Ctrl+U) numéroté et coloré</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WEB_INSPECTEUR.png" width="400" alt="Outils de développement : Inspecteur"><br><i>F12, Inspecteur : élément choisi à la souris, encadré en orange dans la page</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WEB_CONSOLE.png" width="400" alt="Outils de développement : Console"><br><i>Console : expressions évaluées, erreurs, DOM modifié en direct</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WEB_RESEAU.png" width="400" alt="Outils de développement : Réseau"><br><i>Réseau : chaque requête de la page (état, type, taille, durée)</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WEB_STYLE.png" width="400" alt="Outils de développement : Éditeur de style"><br><i>Éditeur de style : la couleur du titre changée en direct dans demo.css</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WEB_DEBOGUEUR.png" width="400" alt="Outils de développement : Débogueur"><br><i>Débogueur : scripts de la page, internes et externes</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WEB_HTTPS.png" width="400" alt="Navigateur Web : https://www.gladir.com/ en TLS 1.3"><br><i>https://www.gladir.com/ (le vrai site) en TLS 1.3 par TLS32.DLL : la barre d'état indique la connexion chiffrée</i></td>
		<td></td>
	</tr>
</table>

### HTTPS : TLS32.DLL


Les adresses <b>https://</b> sont chiffrées par <b>TLS32.DLL</b> (DLL/TLS32.PAS), entièrement écrite en Pascal pour OS/2-0 : <b>TLS 1.3</b> (RFC 8446, suite TLS_AES_128_GCM_SHA256) et, pour les serveurs qui ne le connaissent pas, <b>TLS 1.2</b> (ECDHE-RSA et ECDHE-ECDSA avec AES-128-GCM et SHA-256). L'échange de clés se fait en <b>X25519</b> (RFC 7748), ou en <b>secp256r1</b> / <b>secp384r1</b> quand le serveur les demande (demande 375, voir plus bas). SHA-256, HMAC, HKDF, la PRF de TLS 1.2, AES-128 et GCM sont aussi écrits en Pascal, sans entiers de 64 bits (OS2PC n'en a pas). Le chiffrement a été vérifié avec les vecteurs d'essai des normes, puis en connexion avec OpenSSL (TLS 1.3, TLS 1.2 RSA et ECDSA, demande de certificat client) et avec de vrais sites. Le Navigateur Web et <code>WGET https://...</code> s'en servent ; avec un proxy, la connexion passe par un tunnel <code>CONNECT</code>.
Le navigateur masque les exceptions du coprocesseur (arithmétique IEEE du JavaScript : <code>1/0</code> donne <code>Infinity</code>) : le runtime d'OS2PC les démasque comme Free Pascal, et sous VirtualBox (virtualisation matérielle, CR0.NE) le calcul de <code>Infinity</code> arrêtait le navigateur (SYS3175, TRAP 0010) dès qu'une page comme https://www.gladir.com/ exécutait son JavaScript ; QEMU, en émulation, ne lève pas cette exception.
<b>Limite :</b> la chaîne de certificats du serveur n'est <b>pas vérifiée</b> (OS/2-0 n'a pas de magasin d'autorités de certification). La connexion est chiffrée et le message Finished du serveur est vérifié, mais un intermédiaire actif pourrait se faire passer pour le serveur ; la barre d'état le rappelle (« certificat non vérifié »). Un serveur qui n'accepte que la courbe P-256 pour l'échange de clés refusait la connexion : corrigé par la demande 375 (voir plus bas).

<b>Nouveau (phase 4 du serveur Kestrel de Zero C#) :</b> TLS32.DLL sait aussi être le <b>serveur</b> d'une connexion TLS 1.3 (TLS_AES_128_GCM_SHA256, X25519, signature ECDSA P-256), avec 16 connexions à la fois ; elle crée au besoin un certificat auto-signé (<code>localhost</code>, 127.0.0.1). Les programmes ASP.NET Core compilés par Zero C# s'en servent pour leurs adresses <code>https://</code> (voir [Zero C#, serveur Kestrel (phase 4)](Programmes-Developer-Kit#nouveau--serveur-kestrel-phase-4)) ; le Navigateur Web s'y connecte (« connexion chiffrée (TLS 1.3, certificat non vérifié) »). Les points d'entrée du client ne changent pas.

<b>Corrigé (demande 375) : HelloRetryRequest et ECDHE P-256 / P-384 côté client.</b> Le premier ClientHello n'offre qu'une clé X25519, mais annonce aussi secp256r1 et secp384r1 dans <code>supported_groups</code>. Un serveur qui préfère une de ces courbes répond par un <b>HelloRetryRequest</b> (RFC 8446, 4.1.4 : un ServerHello dont le nombre aléatoire vaut SHA-256(« HelloRetryRequest »)). TLS32 s'arrêtait là (« Le serveur TLS demande un autre groupe que X25519 (HelloRetryRequest) ») : c'est ce qui empêchait <code>git clone https://github.com/...</code> sans mandataire, et PIP d'atteindre PyPI dans QEMU. Maintenant :
<ul>
	<li>le client lit dans le HelloRetryRequest le groupe demandé (<code>key_share</code>) et le <code>cookie</code> éventuel, qu'il renvoie tel quel ;</li>
	<li>dans la transcription de la poignée de main, le premier ClientHello est remplacé par <code>message_hash</code> (type 254, SHA-256 du premier ClientHello, RFC 8446, 4.4.1), suivi du HelloRetryRequest ;</li>
	<li>il crée une clé éphémère sur la courbe demandée et envoie un deuxième ClientHello (mêmes nombre aléatoire et identifiant de session) avec ce point non compressé (<code>04 || X || Y</code>, 65 octets en P-256, 97 en P-384) ; un deuxième HelloRetryRequest est refusé ;</li>
	<li>le point du serveur est vérifié (coordonnées inférieures à p, équation y² = x³ − 3x + b) avant le calcul du secret partagé (X de d·Q, 32 ou 48 octets), puis la poignée de main TLS 1.3 continue comme avec X25519 ;</li>
	<li>les mêmes courbes servent en <b>TLS 1.2</b> : un ServerKeyExchange secp256r1 ou secp384r1 est accepté (il fallait X25519) ;</li>
	<li>un autre groupe (secp521r1, X448, X25519MLKEM768...) donne un message qui le nomme, par exemple « Le serveur TLS demande le groupe secp521r1 (HelloRetryRequest) : TLS32 ne connaît que X25519, secp256r1 et secp384r1. » (ce cas n'a pas été provoqué dans les essais : OpenSSL ne demande pas un groupe que le client n'annonce pas).</li>
</ul>
L'arithmétique est celle de la signature ECDSA P-256 du côté serveur (phase 4 : chiffres de 15 bits, multiplication de Montgomery), généralisée à 26 chiffres pour P-384 ; P-256 garde ses 18 chiffres, et le serveur (Kestrel) se comporte comme avant. Le premier ClientHello ne change pas : un serveur qui accepte X25519 ne voit aucune différence. L'échange sur les courbes NIST n'est pas à temps constant (clé éphémère, une par connexion). La politique de vérification ne change pas : ni la chaîne de certificats ni la signature CertificateVerify (ECDSA P-256 ou P-384, RSA-PSS, RSA PKCS#1, toutes annoncées dans <code>signature_algorithms</code>) ne sont vérifiées ; seuls les messages Finished le sont. TLS32.DLL passe de 105 472 à 114 688 octets.

<img width="640" height="480" alt="OS2-Zero : le Navigateur Web connecté à un serveur OpenSSL qui ne connaît que P-384 (HelloRetryRequest)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/TLS_HRR_WEB.png" />

<i>Le Navigateur Web sur <code>https://10.0.2.2:4463/</code> : <code>openssl s_server -tls1_3 -groups P-384</code> de la machine hôte répond au premier ClientHello par un HelloRetryRequest, puis la page s'affiche.</i>

<b>Essais.</b> Sous Linux, le noyau TLS de la DLL compilé par Free Pascal contre <code>openssl s_server</code> (OpenSSL 3.0.13) : TLS 1.3 avec <code>-groups X25519</code> (sans HelloRetryRequest), <code>P-256</code> et <code>P-384</code> (HelloRetryRequest, visible dans la trace <code>-trace</code> : ServerHello de 84 octets avec <code>key_share</code> de 2 octets, puis deuxième ClientHello avec la clé secp256r1 ou secp384r1), certificats ECDSA P-256 et RSA (RSA-PSS) ; TLS 1.2 avec P-256, P-384 et X25519, ECDSA et RSA ; <code>-groups P-521</code> : alerte handshake_failure (TLS32 n'annonce pas ce groupe) ; la même DLL d'avant la correction échoue sur P-256 par « Le serveur TLS demande un autre groupe que X25519 (HelloRetryRequest) ». Le serveur de la DLL (certificat créé, signature ECDSA) a été essayé avec curl et <code>openssl s_client</code>, et le certificat vérifié par <code>openssl verify -check_ss_sig</code>. Dans QEMU (CD en direct, sans mandataire) : CURL et le Navigateur Web sur des serveurs OpenSSL de l'hôte en X25519, P-256 et P-384 (TLS 1.3) et en P-256 RSA (TLS 1.2) ; <code>git clone https://github.com/gladir/corail-Purple</code> (voir [Zero Git](Commandes#corrigé-demande-375--githubcom-sans-mandataire-et-accents-en-page-850)), <code>PIP download six</code> depuis PyPI et <code>NPM view left-pad version</code> (1.3.0) ; le serveur Kestrel de la phase 4 (<code>CRMWEB.EXE --launch-profile https</code>) répond en HTTPS à curl (pages 200, six connexions simultanées) et à <code>openssl s_client</code> (X25519, signature ECDSA). Le cookie du HelloRetryRequest n'a pas pu être essayé : OpenSSL 3.0 n'en envoie pas dans ces essais.

<table>
	<tr><th>Fonction</th><th>Détails</th></tr>
	<tr><td><b>Pages</b></td><td>HTML (titres, paragraphes, listes, tableaux, formulaires, liens, ancres, &lt;meta refresh&gt;), CSS (feuilles &lt;link&gt; et &lt;style&gt;, attribut style ; couleurs, fonds, polices, alignement, marges et espacements), images GIF, PNG, JPEG et BMP, pages text/plain, adresses http://, file:///C:/... et about:home. Enregistrer sous : les octets reçus tels quels, avec confirmation avant de remplacer un fichier.</td></tr>
	<tr><td><b>JavaScript</b></td><td>Moteur Jx (ECMAScript 2025, voir « Le moteur de Pasdows95 » plus bas), qui remplace le sous-ensemble d'ECMAScript 5 et 6 d'origine : var, let, const, fonctions et fonctions fléchées, objets, tableaux (map, filter, reduce, forEach...), chaînes, décomposition (...), switch, try/catch, for-in/for-of, Math, Date, JSON ; document.write, DOM (getElementById, querySelector, innerHTML, textContent, style, classList, createElement, appendChild...), événements (onclick, addEventListener, onload, DOMContentLoaded, onsubmit, onchange, survol), setTimeout et setInterval, location, history, alert.</td></tr>
	<tr><td><b>Code source</b></td><td>view-source:adresse, Ctrl+U ou menu Affichage : lignes numérotées ; balises, attributs, valeurs, commentaires, scripts et styles en couleurs.</td></tr>
	<tr><td><b>Menu contextuel</b></td><td>Bouton 2 dans la page : Ouvrir le lien, Code QR du lien, Copier l'adresse du lien (presse-papiers de PM), Précédent, Suivant, Actualiser, Voir le code source, Enregistrer sous..., Créer un code QR pour cette page, Inspecter (F12). Les actions impossibles sont grisées.</td></tr>
	<tr><td><b>Code QR</b></td><td>Générateur écrit pour OS/2-0 : versions 1 à 10 (jusqu'à 271 octets), niveau de correction L, blocs Reed-Solomon entrelacés, choix du meilleur des 8 masques. Vérifié par un vérificateur indépendant (format BCH, syndromes Reed-Solomon) et, module par module, sur la capture d'écran.</td></tr>
	<tr><td><b>Outils de développement (F12)</b></td><td>Panneau ancré sous la page, à la manière de <b>Firebug</b> : <b>Inspecteur</b> (arbre du DOM repliable, attributs, style calculé ; bouton de sélection puis clic dans la page, ou Inspecter du menu contextuel), <b>Débogueur</b> (scripts internes et externes), <b>Éditeur de style</b> (double clic sur une ligne d'une feuille : la page est restylée aussitôt), <b>Console</b> (messages de console.log, warn et error, erreurs des scripts ; Entrée évalue une expression dans la page, flèches haut et bas pour l'historique), <b>Réseau</b> (état, méthode, domaine, fichier, type, taille et durée de chaque requête ; clic : détails dans la barre d'état).</td></tr>
	<tr><td><b>Presse-papiers</b></td><td>Ajouté pour l'occasion aux champs de saisie de PMWIN, avec les touches CUA d'OS/2 : Maj+Inser (coller), Ctrl+Inser (copier), Maj+Suppr (couper), et aussi Ctrl+V, Ctrl+C et Ctrl+X.</td></tr>
	<tr><td><b>Cookies</b></td><td>Cookies HTTP (RFC 6265) : <code>Set-Cookie</code> des réponses, redirections comprises (connexion à un site : 302 vers la page suivante), et en-tête <code>Cookie</code> des requêtes selon l'hôte et le chemin ; attributs Domain, Path, Max-Age, Expires, Secure et HttpOnly ; 96 cookies au plus, gardés pendant la session du navigateur ; <code>document.cookie</code> lit et écrit le même magasin (sauf les cookies HttpOnly) ; <i>Options → Effacer les cookies</i>. Les sessions des sites (PSP, ASP, PHP, UniPascal) fonctionnent donc dans le navigateur. Tableaux : sans <code>cellpadding</code>, l'espacement des cellules suit le <code>padding</code> de la feuille de style (td, th).</td></tr>
	<tr><td><b>Envoi de formulaires</b></td><td>Le corps d'un POST n'est plus limité à 255 caractères : il est construit dans un tampon de 1 Mo et envoyé par tranches de 8 Ko. <code>&lt;input type="file"&gt;</code> : bouton <i>Parcourir...</i> qui ouvre la boîte <i>Joindre un fichier</i> (chemin du fichier local, vérifié) ; un formulaire <code>enctype="multipart/form-data"</code> envoie ses champs et le contenu des fichiers (type d'après l'extension), texte en UTF-8. Les boîtes de saisie du navigateur sélectionnent le texte proposé : la frappe le remplace. Une zone de texte (<code>&lt;textarea&gt;</code>) longue ou sur plusieurs lignes part entière avec le formulaire, fins de ligne comprises (elle n'est pas modifiable dans le navigateur, dont l'édition se fait sur une ligne).</td></tr>
	<tr><td><b>Diagnostic</b></td><td><code>SET BROWSER_TRACE=1</code> dans CONFIG.SYS recopie la console et les étapes du chargement sur la sortie standard (le port série sous QEMU).</td></tr>
</table>

Pour l'essayer sous QEMU, il faut une carte réseau : <code>qemu-system-i386 -m 64 -cdrom IMAGE/OS2CD.ISO -boot d -nic user,model=e1000</code>. Les sites en <b>https://</b> passent par <b>TLS32.DLL</b> (voir plus bas) ; un proxy HTTP reste possible (menu Options - Proxy, ou <code>SET HTTP_PROXY=hôte:port</code> : tunnel CONNECT). Du navigateur d'origine, ne sont pas encore repris : les flux RSS/Atom, les cadres &lt;iframe&gt; affichés dans la page (ils sont remplacés par un lien), la liste des répertoires ftp://, le texte des PDF et les images SVG.

### Le moteur de Pasdows95 : CSS 2, JavaScript Jx et fluidité


Le navigateur était devenu le maillon faible : <b>www.gladir.com</b> y était à peine reconnaissable à côté de Chrome ou de Firefox. Entre-temps, le BROWSER.PAS de <b>Pasdows95</b> (porté au départ de cette version d'OS/2-0) avait beaucoup progressé. Ses apports sont ramenés dans OS/2-0, toujours en un seul fichier source et adaptés à Presentation Manager :

<table>
	<tr><th>Apport</th><th>Détails</th></tr>
	<tr><td><b>Rendu CSS 2</b></td><td>Modèle de boîtes (marges, bordures, rembourrage, largeurs en % et <code>calc()</code>), <code>float</code> et <code>clear</code>, <code>position</code> relative, absolue et fixe, <code>display</code> (block, inline-block, table-cell, none), <code>overflow</code> (découpage par une région de PM, <code>GpiSetClipRegion</code>), images de fond (<code>background-image</code>, <code>-repeat</code>, <code>-position</code>), cascade, héritage et requêtes <code>@media</code>.</td></tr>
	<tr><td><b>JavaScript Jx</b></td><td>Moteur complet <b>ECMAScript 2025</b> : analyseur, compilateur en code octet, machine virtuelle, ramasse-miettes ; classes (champs privés), générateurs, promesses, <code>async</code>/<code>await</code>, modules, expressions régulières Unicode, <code>Map</code>/<code>Set</code>, méthodes récentes (<code>toSorted</code>, <code>Object.groupBy</code>...). Liaison avec le DOM : document, éléments, événements, minuteries, <code>localStorage</code>, <code>fetch</code> et <code>XMLHttpRequest</code>, <code>document.cookie</code>.</td></tr>
	<tr><td><b>Cookies</b></td><td>Magasin conforme à la RFC 6265 et aux préfixes <code>__Secure-</code> / <code>__Host-</code> et à <code>SameSite</code> de la RFC 6265bis.</td></tr>
	<tr><td><b>Mémoire</b></td><td>Les grandes tables (expressions régulières, cookies) sont allouées par <code>DosAllocMem</code> au démarrage : l'image de BROWSER.EXE (3 Mo) tient dans la fenêtre de 4 Mo d'un processus d'OS/2-0 (une image plus grande était refusée par le chargeur, erreur 8).</td></tr>
</table>

<b>Fluidité.</b> Un programme de Presentation Manager n'est pas préempté, et PMWIN ne lit la souris et le clavier que dans <code>WinGetMsg</code> / <code>WinPeekMsg</code> : tant que le navigateur calcule dans le fil de sa fenêtre, le pointeur et tout le bureau sont figés. C'était le « monopole » du navigateur. Toutes ses boucles longues (analyse HTML, feuilles de style, mise en page, décodage des images et <i>inflate</i>, analyse, compilation et exécution du JavaScript, ramasse-miettes) passent maintenant par <code>BwPulse</code> : au plus toutes les 40 ms, le navigateur regarde si <b>Échap</b> a été tapée (arrêt du script), puis cède le processeur par <code>DosSleep(0)</code> ; les autres programmes de PM lisent alors leurs messages et le pointeur bouge. Rien n'est distribué pendant la cession (les procédures de fenêtre du navigateur passent la main à <code>WinDefWindowProc</code>), si bien que le moteur n'est jamais réentré. La fluidité se mesure : compilé avec <code>os2pc -DBWTRACE</code>, le navigateur écrit sur COM1 tout intervalle de plus de 120 ms sans cession. Sous QEMU sans accélération matérielle (environ vingt fois plus lent qu'un vrai processeur), le pire intervalle sur gladir.com est passé de 2 040 ms (le prélude JavaScript du DOM, du code sans boucle, échappait au compteur des sauts arrière) à environ 300 ms, celui du dessin de la page la plus chargée en images ; une boucle <code>while(true){}</code> n'empêche plus de déplacer la souris, et Échap l'arrête.

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WEB_GLADIR_CSS2.png" width="400" alt="Navigateur Web : page d'accueil de gladir.com avec le rendu CSS 2"><br><i>Copie locale de www.gladir.com : bandeau dégradé (image de fond), logo, cases Nouvelles et Recherches flottantes, date de mise à jour écrite par le JavaScript de la page</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WEB_GLADIR_CSS2_BAS.png" width="400" alt="Navigateur Web : bas de la page d'accueil de gladir.com"><br><i>Plus bas : colonne des rubriques avec icônes, image JPEG, statistiques</i></td>
	</tr>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WEB_JX.png" width="400" alt="Navigateur Web : essai du moteur Jx et du CSS 2"><br><i>Boîtes flottantes, classe à champ privé, Map, gabarits, toSorted, Object.groupBy, événement et document.cookie</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WEB_ECHAP.png" width="400" alt="Navigateur Web : boucle sans fin arrêtée par Échap"><br><i>Boucle <code>while(true){}</code> : la souris reste libre, Échap l'arrête (« Chargement arrete »)</i></td>
	</tr>
</table>

Comparée dans Chromium, la même page a la même structure (bandeau, logo, cases, rubriques, image, statistiques) ; les différences tiennent à la police unique de PM (8 × 16, sans les polices proportionnelles du Web) et à la palette de 16 couleurs. Le cadre <code>&lt;iframe&gt;</code> des nouvelles est remplacé par un lien <code>[Cadre : ...]</code>.

### Formulaires et recherche sur Google


Essayés après la fusion, les formulaires ne fonctionnaient plus : un clic dans un champ ne lui donnait pas la saisie (la barre d'espace faisait défiler la page) et ni Entrée ni le bouton d'envoi ne partaient. La fonction <code>JsFire</code> du moteur Jx rend <b>vrai si l'événement n'est pas annulé</b> (comme <code>dispatchEvent</code>), alors que le clic, l'envoi d'un formulaire et <code>element.click()</code>, hérités de l'ancien navigateur, la lisaient à l'envers : tout clic sur un élément passait pour annulé par un script. Les autres défauts trouvés en cherchant sur Google :

<ul>
	<li><b>Champs cachés tronqués</b> : après l'exécution des scripts, les contrôles sont relevés de nouveau et les valeurs déjà saisies restaurées ; la longueur était lue dans le premier caractère de la copie (<code>ArStr</code> n'a pas d'octet de longueur). Les valeurs perdaient leurs premiers caractères : <code>hl=fr</code>, <code>source=hp</code> et <code>gbv=1</code> de Google partaient vides.</li>
	<li><b>&lt;noscript&gt;</b> est maintenant du texte brut non affiché, comme dans un navigateur dont les scripts sont actifs (norme HTML) : le <code>&lt;meta http-equiv="refresh"&gt;</code> qu'il contient (page « Activez JavaScript pour continuer à rechercher » de Google) était suivi avant l'exécution des scripts de la page.</li>
	<li><b>User-Agent</b> <code>Mozilla/5.0 (OS/2; Warp 3) OS2-Zero/1.0</code>, le même dans l'en-tête HTTP et dans <code>navigator.userAgent</code> : Google répondait « Mettez à jour votre navigateur » à l'ancien <code>Mozilla/4.0</code>.</li>
	<li><b>Libellé de bouton</b> plus large que le bouton : coupé à droite au lieu de déborder à gauche (« erche Google »). Un <code>&lt;input type="button"&gt;</code> ne dit plus que JavaScript n'est pas pris en charge.</li>
	<li><b>Alt+Flèche gauche / droite</b> (Précédent, Suivant) : PMWIN ne traduisait pas les codes étendus d'Alt+touches de déplacement (97h-A3h) ni ceux de Ctrl+Haut, Bas, Inser, Suppr en touches virtuelles.</li>
</ul>

Vérifié dans QEMU avec un petit serveur d'écho : un formulaire GET (<code>/search?q=os2+warp</code>, par Entrée ou par le bouton) et un formulaire POST (texte, case à cocher, liste, zone de texte : <code>nom=GladirXY&amp;ok=on&amp;lang=en&amp;txt=abc</code>) partent correctement, et le formulaire d'une copie locale de la page d'accueil de Google envoie tous ses champs (<code>hl=fr&amp;source=hp&amp;q=...&amp;btnG=Recherche+Google&amp;iflsig=...&amp;gbv=2</code>, <code>gbv=2</code> étant écrit par le script de la page ; <code>biw</code> et <code>bih</code>, la taille de la fenêtre, restent vides). Sur le vrai Google, la recherche part, mais le serveur de Google répond depuis l'environnement d'essai (adresse d'un centre de données) par sa page « Nos systèmes ont détecté un trafic exceptionnel » (erreur 429) : c'est un blocage de l'adresse IP par Google, pas un défaut du navigateur, et le défi JavaScript de la page de résultats n'a donc pas pu être essayé.

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WEB_FORMULAIRE.png" width="400" alt="Navigateur Web : formulaire rempli"><br><i>Formulaire d'essai : champ Nom modifié au clavier, case cochée, liste, zone de texte</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/WEB_FORMULAIRE_POST.png" width="400" alt="Navigateur Web : réponse du serveur au formulaire POST"><br><i>Réponse du serveur d'écho : le corps POST reçu</i></td>
	</tr>
</table>

### Optimisations d'OS2PC et mode de mesure /BENCH

<b>Nouveau (demande 174b)</b> : BROWSER.PAS est compilé avec l'optimiseur d'OS2PC (<code>{$OPTIMIZATION REGVAR,PEEPHOLE}</code> sur tout le source, moteur JavaScript Jx compris), <code>Register</code> sur une cinquantaine de petites routines, les branches de la machine virtuelle Jx rangées par fréquence et quelques algorithmes refaits sans changer le résultat (copies et remises à zéro par <code>Move</code> / <code>FillChar</code>, IDCT du JPEG qui saute les lignes nulles, conversion YCbCr par ligne, bits de inflate lus sur place, reste entier rapide). Dans QEMU en mode déterministe (médiane de 3 tours, ancien et nouvel EXE dans le même système) : une page de 126 Ko s'affiche en 2 440 ms au lieu de 4 520 pour trois chargements (−46 %), les scripts de la page JavaScript d'essai prennent 3 360 ms au lieu de 6 350 (−47 %), le décodage des images est deux fois plus rapide (JPEG −52 %, PNG −51 %, GIF −58 %, BMP −65 %), un changement de taille de la fenêtre −14 % ; le défilement ne change presque pas (−1 % : il passe son temps à redessiner la vue dans PMGPI.DLL). Les mêmes pages lues par HTTP sur le Serveur Web d'OS2-Zero donnent le même gain. BROWSER.EXE passe de 1 866 752 à 1 613 824 octets. Les empreintes de mise en page et d'images, la console JavaScript et les captures des pages sont identiques avant et après. Détails et tableau complet : <a href="Construction#os2pc--optimiseur-optimization-regvar-et-directive-register-nouveau">optimiseur d'OS2PC</a>.

<b>Mode de mesure.</b> <code>BROWSER /BENCH [dossier]</code> (dossier par défaut <code>C:\</code>) lit <code>BENCH.LST</code> dans ce dossier, chronomètre chaque essai et écrit les résultats sur COM1 (le journal du port série sous QEMU), puis quitte. Une ligne par essai, <code>;</code> commence un commentaire :

<table>
	<tr><th>Ligne</th><th>Essai</th></tr>
	<tr><td><code>P fichier N</code></td><td>Page chargée N fois : lecture (comptée à part), mise en route du moteur JavaScript, analyse HTML, scripts, feuilles de style, mise en page, dessin. <code>fichier</code> est un fichier du dossier ou une adresse <code>http://</code> ou <code>https://</code>. Écrit aussi une empreinte de la mise en page (<code>BENCH SIG</code>) et les lignes de la console JavaScript (<code>BENCH CONSOLE</code>).</td></tr>
	<tr><td><code>I fichier N</code></td><td>Page, puis chacune de ses images (GIF, PNG, JPEG, BMP) lue et décodée N fois, avec une empreinte des points ; puis la page redessinée avec ses images.</td></tr>
	<tr><td><code>S fichier N</code></td><td>Page, puis N défilements d'un tiers de vue, redessinés.</td></tr>
	<tr><td><code>R fichier N</code></td><td>Page, puis N changements de taille de la fenêtre (empreinte de la mise en page).</td></tr>
</table>

Les temps sont en millisecondes ; avec QEMU en mode <code>-icount</code>, ils se répètent à 10 ms près d'un tour à l'autre, ce qui permet de comparer deux versions du navigateur. Les empreintes servent à vérifier qu'une optimisation ne change pas l'affichage.

### Corrigé (demande 326) : sites ASP.NET (boso)

<b>Corrigé.</b> En ouvrant boso (site ASP.NET Web Forms servi par le [Serveur Web](Serveurs) et Zero ASP.NET, lancé par Démarrer dans [Vitrine Studio](Programmes-Developer-Kit#nouveau-demande-326--démarrer-un-site-aspnet-serveur-web-puis-navigateur-web)), trois défauts du Navigateur Web sont apparus :

<ul>
<li><b>Fond d'un élément en ligne.</b> <code>&lt;a style="background-color:Blue;color:White"&gt;English&lt;/a&gt;</code> s'écrivait en blanc sur blanc : seul le fond d'un bloc (rectangle de fond) était dessiné. Le fond d'un élément en ligne (<code>&lt;a&gt;</code>, <code>&lt;span&gt;</code>, <code>&lt;mark&gt;</code>, <code>bgcolor</code>, <code>background-color</code>) est maintenant peint derrière chacun de ses mots (champ <code>IBack</code> du style, <code>Back</code> de l'opération de texte) ; un bloc ou une cellule garde son rectangle et ne le répète pas sous son texte.</li>
<li><b>Bouton image.</b> <code>&lt;input type="image" src="..."&gt;</code> (l'<code>ImageButton</code> d'ASP.NET, le bouton de connexion de boso) n'était pas dessiné du tout une fois son image chargée ; l'image est maintenant dessinée à la place du bouton (cadre bleu quand il a le focus). Le clic envoie toujours <code>NOM.x</code> et <code>NOM.y</code>.</li>
<li><b>Champ caché long.</b> Un champ <code>&lt;input type="hidden"&gt;</code> de plus de 254 caractères était tronqué à l'envoi du formulaire (valeur dans une chaîne Pascal). Le <code>__VIEWSTATE</code> d'ASP.NET dépasse vite cette taille (environ 490 caractères pour la page de connexion de boso) : le serveur levait <code>ArgumentOutOfRangeException</code> (« L'index et la longueur doivent faire référence à un emplacement situé dans la chaîne ») en le décodant. La valeur est maintenant lue directement dans le document, par morceaux, pour un envoi <code>application/x-www-form-urlencoded</code> ou <code>multipart/form-data</code> (<code>PostLongAttr</code>), sauf si un script l'a changée.</li>
</ul>

<b>Essais</b> (QEMU) : une page d'essai (flottants à gauche et à droite avec <code>overflow:hidden</code>, lien blanc sur bleu, bouton image PNG) s'affiche comme prévu ; dans boso, la connexion de l'utilisateur de démonstration aboutit au menu de l'administration (au lieu de l'erreur 500), puis la gestion des utilisateurs affiche le DataGrid.

<img width="640" height="480" alt="boso dans le Navigateur Web : lien English blanc sur bleu, menu de l'administration après la connexion" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BROWSER_BOSO_ADMIN.png" />
