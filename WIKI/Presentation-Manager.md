Presentation Manager (PM) est l'interface graphique d'OS/2 : fenêtres, messages, menus, contrôles et dessin. Dans OS2-Zero, il est fait de DLL écrites en Pascal : **PMWIN** (fenêtres, messages, menus, contrôles, presse-papiers), **PMGPI** (dessin, polices, images), **PMMERGE**, **PMDRAG** (glisser-déposer), **PMPIC**, **PMSHAPI** (profils et liste des programmes, relayés à PMMERGE), **PMSPL** (impression) et **PMVIOP** (les fenêtres OS/2, c'est-à-dire les sessions texte dans une fenêtre).

Quelques règles qui comptent pour les programmes : les programmes PM ne sont pas préemptés entre eux (une longue boucle bloque le bureau, d'où l'usage de minuteries ou de fils séparés) ; le texte utilise une police de 8 × 16 points ; l'écran de base est 640 × 480 en 16 couleurs, et les modes VESA vont jusqu'à 1024 × 768 en 16 millions de couleurs. Le bureau lui-même est décrit dans [Workplace Shell](Workplace-Shell).

**Sur cette page :**

- [Bibliothèque PMDRAG.DLL](#bibliothèque-pmdragdll)
- [Bibliothèque PMWIN.DLL](#bibliothèque-pmwindll)
- [Bibliothèque PMGPI.DLL](#bibliothèque-pmgpidll)
- [Bibliothèque PMMERGE.DLL](#bibliothèque-pmmergedll)
- [Bibliothèque PMPIC.DLL](#bibliothèque-pmpicdll)
- [Bibliothèque PMSHAPI.DLL](#bibliothèque-pmshapidll)
- [Bibliothèque PMSPL.DLL](#bibliothèque-pmspldll)
- [Bibliothèque PMVIOP.DLL et fenêtres OS/2](#bibliothèque-pmviopdll-et-fenêtres-os2)
- [Caractères à double octet (japonais, chinois, coréen) (nouveau)](#caractères-à-double-octet-japonais-chinois-coréen-nouveau)
- [Pages de codes 866 (cyrillique) et 864 (arabe) (nouveau)](#pages-de-codes-866-cyrillique-et-864-arabe-nouveau)
- [Page de codes 852 (roumain) (nouveau)](#page-de-codes-852-roumain-nouveau)
- [Page de codes 850 : vrais glyphes (corrigé)](#page-de-codes-850--vrais-glyphes-corrigé)
- [Listes dessinées par leur propriétaire (LS_OWNERDRAW, CBS_OWNERDRAW) (nouveau)](#listes-dessinées-par-leur-propriétaire-ls_ownerdraw-cbs_ownerdraw-nouveau)
- [Neuf pages de codes de plus (turc, grec, hébreu, balte, ukrainien, kazakh, ourdou) (nouveau)](#neuf-pages-de-codes-de-plus-turc-grec-hébreu-balte-ukrainien-kazakh-ourdou-nouveau)
- [Écritures de l'Inde, thaï et vietnamien (nouveau)](#écritures-de-linde-thaï-et-vietnamien-nouveau)

## Bibliothèque PMDRAG.DLL


Le fichier <b>DLL/PMDRAG.PAS</b> est la bibliothèque OS/2 <b>PMDRAG.DLL</b> (liée à 00A00000h), la manipulation directe (glisser-déposer) de Presentation Manager, avec ses 76 points d'entrée : ordinaux 1 à 31 (points d'entrée 16 bits, noms en majuscules) et 32 à 62 (32 bits) pour les 31 fonctions de base, 63 à 66 pour DrgDragFiles et DrgAcceptDroppedFiles, 67 à 76 pour le glissement différé et les fonctions de Warp. OS/2-0 n'a pas Presentation Manager : PMDRAG tient un registre de fenêtres (point d'entrée interne DRGREGISTERWINDOW : handle, rectangle de l'écran en pels, procédure de fenêtre _System ou Pascal d'OS2PC) qui reçoivent les messages DM_* ; DrgDrag suit la souris (MOUCALLS.DLL) jusqu'au relâchement du bouton ou à Échap.

<table>
	<tr><th>Fonctions</th><th>Rôle</th></tr>
	<tr><td>DrgAllocDraginfo, DrgReallocDraginfo, DrgFreeDraginfo, DrgAccessDraginfo, DrgPushDraginfo, DrgQueryDragitem, DrgQueryDragitemCount, DrgQueryDragitemPtr, DrgSetDragitem, DrgQueryDraginfoPtr...</td><td>Structures DRAGINFO et DRAGITEM (mémoire partagée, accès comptés : après DM_DROP, la cible libère).</td></tr>
	<tr><td>DrgAddStrHandle, DrgDeleteStrHandle, DrgQueryStrName, DrgQueryStrNameLen, DrgDeleteDraginfoStrHandles</td><td>Chaînes par handles (HSTR C000h à C0FFh, partagées et comptées).</td></tr>
	<tr><td>DrgQueryNativeRMF, DrgVerifyRMF, DrgVerifyNativeRMF, DrgQueryFormat, DrgQueryTrueType, DrgVerifyTrueType, DrgVerifyType, DrgVerifyTypeSet</td><td>Mécanismes et formats de rendu (&lt;m,f&gt; et (m1,m2)x(f1,f2)), types.</td></tr>
	<tr><td>DrgDrag, DrgLazyDrag, DrgLazyDrop, DrgCancelLazyDrag, DrgQueryDragStatus, DrgSetDragPointer, DrgSetDragImage</td><td>Glissement à la souris (DM_DRAGOVER, DM_DRAGLEAVE, DM_DROP) ou différé.</td></tr>
	<tr><td>DrgAllocDragtransfer, DrgFreeDragtransfer, DrgSendTransferMsg, DrgPostTransferMsg</td><td>Transferts (DRAGTRANSFER) ; messages envoyés ou postés (remis à la fin du message en cours).</td></tr>
	<tr><td>DrgDragFiles, DrgAcceptDroppedFiles</td><td>Glissement de fichiers : la fenêtre cible copie ou déplace les fichiers dans son répertoire (DM_ENDCONVERSATION, DM_DRAGFILECOMPLETE ; DM_RENDERFILE si la source fait le rendu).</td></tr>
	<tr><td>DrgGetPS, DrgGetClipPS, DrgReleasePS</td><td>Espaces de présentation (handles sans dessin : pas de GPI).</td></tr>
</table>

Le programme <b>DLL/TESTDRG.PAS</b> vérifie ces fonctions (42 vérifications ; il se termine par trois glissements à la souris, voir son en-tête pour les événements à envoyer avec QEMU).

## Bibliothèque PMWIN.DLL


Le fichier <b>DLL/PMWIN.PAS</b> est la bibliothèque OS/2 <b>PMWIN.DLL</b> (liée à 00B00000h), le gestionnaire de fenêtres de Presentation Manager, avec ses 649 ordinaux (387 fonctions : ordinaux 1 à 640 de l'interface 16 bits, noms en majuscules quand la fonction est aussi exportée à un ordinal 32 bits, et 700 à 996), plus les points d'entrée internes WINSYSCLASSPROC (ordinal 1000, procédure des classes du système), WINQUERYPSINFO (ordinal 1001, fenêtre, origine et rectangle visible d'un HPS, utilisé par PMGPI.DLL), WINQUERYSCREENTEXT (ordinal 1002, texte écrit à l'écran, pour les programmes d'essai) et WINHIDEOVERLAYS (ordinal 1003, retire le pointeur et le curseur avant un dessin direct de PMGPI.DLL).

<b>Nouveau</b> : WINCXWIDTH (ordinal 1013) et WINCXCUT (ordinal 1014), largeur et coupure d'un texte thaï, vietnamien ou ISCII (voir [Écritures de l'Inde, thaï et vietnamien](#écritures-de-linde-thaï-et-vietnamien-nouveau)).

PMWIN dessine en mode graphique : la première file de messages passe l'écran en 640 x 480 (VioSetMode ; origine en bas à gauche). Par défaut, c'est un mode VESA à mémoire linéaire (32, sinon 16 bits par pel, avec les couleurs du VGA) ; sans BIOS VESA, c'est le mode 12h du VGA (640 x 480 x 16 couleurs, quatre plans). <code>SET PMRESOLUTION=640x480x4</code> force le mode 12h. Le dessin direct dans les plans demandait, pour chaque octet, une lecture et une écriture de la fenêtre A0000h et des écritures dans les ports du VGA : sous VirtualBox au-dessus de Hyper-V, chacune est une sortie de la machine virtuelle et le dessin y devenait très lent (environ 420 000 accès pour afficher le bureau). En VGA 16 couleurs, PMWIN et PMGPI dessinent maintenant dans un <b>écran fantôme</b> en mémoire (un octet par pel, comme une mémoire linéaire de 8 bits) ; quand la file de messages est au repos (au plus toutes les 60 ms pendant un dessin continu), <code>GFlush</code> compare l'écran fantôme à ce que le VGA affiche et ne recopie que les groupes de 32 pels qui ont changé : une écriture de 32 bits en mode d'écriture 2 pour un groupe d'une seule couleur, quatre (une par plan, en mode d'écriture 0) sinon, et quatre écritures de port pour tout le vidage. Les zones effacées puis redessinées à l'identique ne vont plus au VGA, et rien n'y est relu. Ouvrir puis fermer un dossier : environ 632 000 accès au VGA avant, environ 20 000 écritures de 32 bits et 128 accès aux ports avec l'écran fantôme, pour une image identique au pel près. <code>SET PMSHADOW=NON</code> revient au dessin direct. Les fenêtres sont dessinées en pels, comme sous OS/2 Warp :

<table>
	<tr><th>Élément</th><th>Dessin</th></tr>
	<tr><td>Cadre (FS_SIZEBORDER, FS_DLGBORDER, FS_BORDER)</td><td>Bordure grise en relief de 4, 3 ou 1 pel ; barre de titre de 20 pels (couleur de la fenêtre active ou inactive, titre centré) ; menu système et boutons de réduction et d'agrandissement (ou de restauration) en relief ; une fenêtre se déplace en tirant sa barre de titre.</td></tr>
	<tr><td>Menus</td><td>Barre d'actions de 20 pels, menus déroulants en relief (lignes de 20 pels, mnémoniques soulignés, coches, séparateurs gravés, flèche des sous-menus, raccourcis après une tabulation alignés à droite), article choisi en surbrillance.</td></tr>
	<tr><td>Boutons</td><td>Boutons poussoirs en relief (enfoncés quand on clique, cadre noir pour le bouton par défaut, pointillés autour du texte qui a le focus), cases à cocher (coche dessinée, état indéterminé), boutons radio ronds.</td></tr>
	<tr><td>Champs, listes, défilement</td><td>Champs de saisie et textes multilignes en creux avec un curseur vertical, listes en creux (sélection en surbrillance, article courant en pointillés), listes déroulantes avec leur bouton, barres de défilement (flèches, curseur proportionnel à SBM_SETTHUMBSIZE que l'on peut glisser : SB_SLIDERTRACK puis SB_SLIDERPOSITION), groupes au cadre gravé.</td></tr>
	<tr><td>Dessin du programme</td><td>WinFillRect, WinDrawText (mnémonique souligné), WinDrawBorder, WinInvertRect, WinDrawBitmap (bitmaps OS/2 de 1, 4, 8 et 24 bits, étirées ; bitmaps du système), WinDrawPointer, WinScrollWindow (pels déplacés par octets entiers) ; les fonctions Gpi* de PMGPI.DLL dessinent dans les mêmes espaces de présentation.</td></tr>
	<tr><td>Pointeur et curseur</td><td>Flèche noire et blanche suivant la souris (positions en pels), curseur en rectangle inversé ; ils sont retirés avant un dessin qui les touche et remis quand le programme lit ses messages.</td></tr>
</table>

<b>Nouveau (VGA 16 couleurs plus rapide : installation, bureau).</b> Même avec l'écran fantôme, l'affichage restait lent en 640 x 480 x 16 couleurs sous VirtualBox, surtout dans l'installation : chaque groupe de 32 pels changé coûtait une écriture de 32 bits par plan, et chaque écriture dans la fenêtre A0000h est une sortie de la machine virtuelle (VirtualBox au-dessus de Hyper-V). <code>GFlush</code> réunit maintenant les groupes changés voisins en <b>plages</b> (moins de 64 octets d'écart : les lignes successives d'une fenêtre forment une seule plage) et écrit chaque plage dans chaque plan par <b>une seule instruction</b> <code>REP MOVSD</code>, que l'hyperviseur traite en une fois au lieu d'une sortie par mot. Les quatre plans sont préparés dans un tampon rangé comme le VGA (huit pels deviennent un octet de plan par deux multiplications, au lieu d'une boucle par pel). Passer de la page Bienvenue à la page Configuration du système de l'installation change 4168 groupes : c'était de 4168 à 16672 écritures séparées dans le VGA (selon les groupes d'une seule couleur), ce sont maintenant 25 plages, donc 100 instructions <code>REP MOVSD</code> et toujours 16 écritures de port. Essayé dans QEMU avec <code>SET PMRESOLUTION=640x480x4</code> : installation (pages, liste des pays) et bureau (dossier, défilement, menu) donnent des images identiques au pel près à l'ancienne version. QEMU sans KVM ne montre pas le gain : il n'a pas de sorties de machine virtuelle à économiser. Le gain n'a pas pu être mesuré dans QEMU ; il a été constaté ensuite sous VirtualBox : l'installation en 16 couleurs s'y affiche plus vite.

<img width="1296" height="480" alt="OS/2-0 : PMWIN.DLL en 640 x 480 x 16 couleurs (menu, dialogue)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PMWIN.png" />

Le texte est celui de la police 8 x 16 du VGA ; les couleurs CLR_*, SYSCLR_* et RVB deviennent les 16 couleurs du VGA. Quand le dernier programme de PM appelle WinTerminate, l'écran revient au mode texte ; CMD.EXE y revient aussi quand un programme se termine en laissant l'écran en mode graphique. Avec <b>SET PMMODE=TEXTE</b>, PM reste dans l'écran texte de 80 x 25 cellules, vu en coordonnées de 640 x 400 pels (une cellule = 8 x 16 pels). Le clavier (KBDCALLS.DLL) et la souris (MOUCALLS.DLL) sont lus par WinGetMsg et WinPeekMsg. Les procédures de fenêtre d'un programme OS2PC (adresses 00400000h à 007FFFFFh) sont appelées avec la convention Pascal, les autres avec la convention _System.

<table>
	<tr><th>Fonctions</th><th>Rôle</th></tr>
	<tr><td>WinInitialize, WinTerminate, WinCreateMsgQueue, WinDestroyMsgQueue, WinGetLastError, WinGetErrorInfo, WinQueryVersion...</td><td>Ancres (HAB), files de messages (HMQ), erreurs PMERR_* (gravité 4).</td></tr>
	<tr><td>WinRegisterClass, WinCreateWindow, WinCreateStdWindow, WinDestroyWindow, WinSetWindowPos, WinQueryWindow, WinQueryWindowULong, WinSetParent, WinWindowFromID, WinBeginEnumWindows...</td><td>Classes, arbre des parents et des propriétaires, ordre de superposition, mots réservés, texte, énumération.</td></tr>
	<tr><td>WinSendMsg, WinPostMsg, WinGetMsg, WinPeekMsg, WinDispatchMsg, WinBroadcastMsg, WinStartTimer, WinSetHook, WinSetFocus, WinSetActiveWindow, WinSetCapture...</td><td>Messages, WM_PAINT, minuteries, crochets (HK_INPUT, HK_SENDMSG, HK_MSGFILTER...), focus, activation, capture, clavier (WM_CHAR) et souris (WM_BUTTONxDOWN...).</td></tr>
	<tr><td>WinBeginPaint, WinGetPS, WinFillRect, WinDrawText, WinDrawBorder, WinInvalidateRect, WinUpdateWindow, WinScrollWindow, WinSetRect, WinIntersectRect...</td><td>Espaces de présentation, mise à jour, dessin en pels (en cellules avec PMMODE=TEXTE), rectangles.</td></tr>
	<tr><td>WinDefWindowProc, WinDefDlgProc, WinCreateDlg, WinDlgBox, WinProcessDlg, WinDismissDlg, WinMessageBox, WinCreateMenu, WinLoadMenu, WinPopupMenu...</td><td>Contrôles (cadre, barre de titre, bouton, statique, champ de saisie, liste, liste déroulante, barre de défilement, menu, texte multiligne), dialogues (modèles DLGTEMPLATE, unités de dialogue = 2 pels), boîtes de message, menus (barre d'actions, sous-menus, mnémoniques).</td></tr>
	<tr><td>WinCreateAccelTable, WinTranslateAccel, WinOpenClipbrd, WinSetClipbrdData, WinAddAtom, WinCreateHeap, WinLoadString, WinQuerySysValue, WinSetSysColors, WinUpper, WinCpTranslateString, WinSetPresParam...</td><td>Accélérateurs, presse-papiers, atomes, tas, ressources (RT_STRING, RT_MESSAGE, RT_MENU, RT_DIALOG, RT_ACCELTABLE), valeurs et couleurs du système, pages de codes 437 et 850, paramètres de présentation. Sous VirtualBox, le texte du presse-papiers est partagé avec l'hôte (voir <a href="Compatibilité-et-virtualisation#virtualbox--presse-papiers-partagé">VirtualBox : presse-papiers partagé</a>).</td></tr>
</table>

Limites : les fonctions Gpi* sont dans PMGPI.DLL (qui accepte les HPS et HDC de PMWIN) ; les régions de PMWIN se limitent à la fenêtre entière (en mode texte, une bitmap est dessinée en trame) ; une seule police ; les pointeurs du système sont dessinés en flèche ; WinCatch et WinThrow ne peuvent dérouler la pile (WinThrow rend FALSE), les messages envoyés à une fenêtre d'un autre processus ne sont remis que si sa procédure est dans une DLL. Le programme <b>DLL/TESTWIN.PAS</b> vérifie ces fonctions (75 vérifications ; il se termine par des entrées du clavier et de la souris, voir son en-tête pour les événements à envoyer avec QEMU).

<b>Corrigé (activation après la fermeture d'une boîte de dialogue).</b> Quand la fenêtre active disparaît, l'activation passe maintenant à son <b>propriétaire</b> s'il est affiché (la fenêtre principale sous une boîte de dialogue), sinon à la première fenêtre affichée de premier niveau. PMWIN lui envoie WM_ACTIVATE, ce qui remet sa barre de titre en bleu ; si plus rien n'a le focus, elle le reprend. C'était déjà le cas quand la boîte était détruite par WinDestroyWindow. Ce l'est maintenant aussi quand elle est seulement <b>cachée</b> (WinShowWindow(FALSE) ou SWP_HIDE). Avant, la boîte cachée restait la fenêtre active : le titre de la fenêtre principale restait gris et le clavier n'allait plus nulle part jusqu'au prochain clic. Les programmes n'ont plus besoin d'appeler WinSetActiveWindow avant de fermer leurs boîtes ; le Calendrier le fait encore, sans effet de bord. Essayé dans QEMU avec trois façons de fermer une boîte du Calendrier : la détruire après avoir réactivé la fenêtre principale, la détruire avant, ou seulement la cacher. Dans les trois cas, le titre redevient bleu et les flèches déplacent le jour choisi.
<b>Corrigé (programme PM lancé d'une session plein écran)</b> : taper <code>architec</code> (ou tout programme de Presentation Manager) dans l'<b>Invite de commandes OS/2</b> plein écran laissait un écran vert uni : la carte restait en mode texte (720 x 400) pendant que PM dessinait en mode graphique, et Ctrl+Échap n'y changeait rien puisque PM était déjà au premier plan. À sa première file de messages, le programme rejoint la session de PM (<code>KrnSesCtl 5</code>, qui la ramène au premier plan) ; PMWIN reprenait l'écran graphique seulement pour la toute première file ou pendant un <code>WinSuspendScreen</code>, et le compteur des bascules (<code>PmEpoch</code>), commun à tous les programmes de PM, était mis à jour tout de suite : la bascule n'était vue par personne. <code>WinCreateMsgQueue</code> reprend maintenant l'écran graphique (<code>ScreenStart</code> : mode graphique, tout l'écran à redessiner) quand <code>KrnSesCtl 5</code> a basculé de session. Essai dans QEMU : ARCHITEC s'affiche, le quitter ramène au bureau, la <b>Liste des fenêtres</b> ramène à l'invite plein écran, Ctrl+Échap en revient, et un second lancement s'affiche aussi.

<img width="640" height="480" alt="OS2-Zero : Architecture lancée par la commande architec dans l'Invite de commandes OS/2 plein écran" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/ARCHITEC_PLEIN_ECRAN.png" />

<b>Corrigé (éclairs quand des fenêtres se superposent).</b> Avec plusieurs fenêtres ouvertes l'une sur l'autre (dossiers, Fenêtre OS/2, Horloge, GW-BASIC...), l'affichage clignotait : PMWIN dessinait comme un peintre, du fond vers le dessus. Chaque fois qu'une fenêtre se redessinait (une horloge qui avance, un programme qui écrit sans arrêt, une fenêtre qu'on active), toutes les fenêtres placées au-dessus d'elle étaient invalidées et redessinées à leur tour : la fenêtre du dessous apparaissait un instant par-dessus celles qui la recouvrent, puis elles se redessinaient. PMWIN <b>découpe</b> maintenant le dessin d'une fenêtre par les fenêtres qui la recouvrent, au lieu de redessiner celles-ci :
<ul>
<li><code>WinBeginPaint</code>, <code>WinGetPS</code> et le dessin du bureau retirent du découpage les rectangles des fenêtres placées au-dessus (sœurs de la fenêtre et de ses ancêtres, jusqu'à 16 ; au-delà, l'ancienne méthode reste employée) : une fenêtre du dessous qui se redessine ne touche plus aux pels de celles du dessus, et ces dernières ne sont plus invalidées. <code>WinQueryObscuring</code> (ordinal 1011, utilisé par PMGPI) donne la même liste.</li>
<li><b>Activer</b> une fenêtre (clic dans sa barre de titre) ne redessine plus son intérieur : seuls le cadre et la barre de titre changent de couleur, et seules les parties qui étaient cachées par une autre fenêtre et qui deviennent visibles sont redessinées. La fenêtre qui perd l'activation ne redessine que son cadre et son titre.</li>
<li><b>Déplacer, agrandir ou fermer</b> une fenêtre ne redessine, dans les fenêtres du dessous, que la partie découverte (l'ancien rectangle), et seulement dans celles qui n'étaient pas déjà au-dessus d'elle.</li>
<li><code>WinScrollWindow</code> ne fait plus défiler les pels de l'écran quand une autre fenêtre recouvre la zone (elle serait copiée avec le reste) : la zone est alors redessinée.</li>
</ul>
Essai dans QEMU : une Fenêtre OS/2 posée sur l'Horloge (qui se redessine chaque seconde) et sur GW-BASIC qui écrit en boucle (<code>10 PRINT I : I=I+1 : GOTO 10</code>) : sur 60 captures prises d'affilée (Horloge) puis 50 (GW-BASIC), la fenêtre du dessus ne change jamais d'un pel ; deux dossiers superposés activés tour à tour, glissés l'un sur l'autre, fermés, agrandis puis restaurés ; menus déroulants et menu contextuel ouverts sur une fenêtre qui se redessine : tout reste net. Un dossier du bureau qui change de sélection redessine toujours tout son intérieur (fond blanc puis icônes) : c'est le programme (PMSHELL) qui l'invalide en entier.

<img width="640" height="480" alt="OS2-Zero : Fenêtre OS/2 posée sur l'Horloge, qui se redessine dessous sans éclair" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PM_SUPERPOS.png" />

<b>Corrigé (dossiers lents à dessiner, demande 122).</b> Le découpage par les fenêtres du dessus (paragraphe précédent) avait ralenti les dossiers pleins d'icônes. Chaque primitive dessinée pendant un WM_PAINT (un trait, une case, un texte d'icône) demandait à PMWIN la liste des fenêtres placées au-dessus (<code>WinQueryObscuring</code>, appelé par PMGPI). Pour cela, PMWIN reconstruisait tout l'ordre de superposition (<code>BuildPOrd</code>) en balayant ses 1024 fenêtres deux fois pour chaque fenêtre ouverte, soit des centaines de milliers de tours par primitive. Maintenant :

<ul>
	<li><code>WinBeginPaint</code> et le dessin du bureau relèvent une seule fois, au début du dessin, les fenêtres qui recouvrent la zone ; <code>WinQueryObscuring</code> rend ce relevé jusqu'à <code>WinEndPaint</code>.</li>
	<li><code>BuildPOrd</code> trie une fois les fenêtres par parent et par ordre de superposition (tri de Shell) puis descend l'arbre ; l'ordre obtenu est le même qu'avant.</li>
	<li>Une fenêtre <b>sans cadre</b> (le bureau de PMSHELL) n'est plus redessinée quand elle perd ou reprend l'activation : rien de son dessin n'en dépend, et elle reçoit <code>WM_ACTIVATE</code> si elle veut se redessiner. Avant, ouvrir un dossier redessinait tout le bureau et toutes ses icônes.</li>
	<li>PMSHELL redessine tout de suite l'objet qui perd la sélection, puis celui qui la reçoit. PMWIN ne garde qu'un rectangle à mettre à jour par fenêtre : invalider les deux ensemble redessinait toutes les cellules entre les deux, souvent tout le dossier.</li>
</ul>

Mesures dans QEMU (dossier Developer Kit, même image du CD, seul PMWIN.DLL ou PMSHELL.EXE change ; temps jusqu'à ce que l'écran ne change plus) :

<table>
	<tr><th>Action</th><th>Avant</th><th>Après</th></tr>
	<tr><td>Ouvrir le dossier (double-clic sur le bureau)</td><td>1,01 s</td><td>0,43 à 0,50 s</td></tr>
	<tr><td>Faire défiler tout le dossier (Fin, Début)</td><td>0,44 s</td><td>0,14 s</td></tr>
	<tr><td>Changer la sélection (clic sur un autre objet)</td><td>le rectangle qui englobe les deux objets</td><td>les deux cellules seulement</td></tr>
	<tr><td>Bureau redessiné à l'ouverture d'un dossier</td><td>tout l'écran (640 × 480) et la zone entre les deux objets choisis</td><td>les deux icônes dont la sélection change</td></tr>
</table>

<b>Nouveau (code plus rapide, demande 123).</b> PMWIN.DLL, PMGPI.DLL et PMSHELL.EXE sont maintenant compilés avec l'optimiseur d'OS2PC (<code>{$OPTIMIZATION REGVAR,PEEPHOLE}</code> en tête du source : variables de 32 bits dans les registres ESI, EDI et EBX, optimisations à lucarne), et leurs petites routines d'accès à la mémoire (RdL, WrL, RdB, MinI, MaxI...) reçoivent leurs paramètres dans les registres (directive <code>Register</code>). PMWIN passe de 543 744 à 452 608 octets et PMGPI de 366 080 à 320 512 octets. Mesuré dans OS2-Zero (QEMU) par un programme qui dessine 100 fois une scène (rectangle plein, 24 boîtes, 192 traits, 24 textes) puis force 100 rafraîchissements de sa fenêtre : dessin GPI 7 970 → 4 550 ms (−43 %), rafraîchissement 5 170 → 3 610 ms (−30 %). Détails : [OS2PC : optimiseur et directive Register](Construction#os2pc--optimiseur-optimization-regvar-et-directive-register-nouveau).

<b>Corrigé (Maj, Ctrl et Alt avec la souris).</b> Les indicateurs <code>KC_SHIFT</code>, <code>KC_CTRL</code> et <code>KC_ALT</code> des messages de la souris (<code>WM_BUTTON1DOWN</code>, <code>WM_MOUSEMOVE</code>...) et <code>WinGetKeyState</code> pour ces trois touches viennent maintenant de l'état réel du clavier, lu dans le noyau (<code>KrnKbdCtl 0</code>) à chaque événement de la souris. Avant, PMWIN ne les mettait à jour qu'à l'arrivée d'un caractère : une touche Alt ou Maj tenue seule n'était pas vue au clic. C'est ce qui permet l'Alt+glisser du [Bloc-notes](Programmes-Productivité#nouveau--sélection-rectangulaire-altmajflèches-altglisser).

## Bibliothèque PMGPI.DLL

 <b>Découpage par les fenêtres placées au-dessus</b> : un espace de présentation obtenu hors de WM_PAINT (<code>WinGetPS</code>, <code>WinGetClipPS</code>, contexte de fenêtre), celui des animations comme l'Essai OpenGL, ne dessine pas sur les menus et les fenêtres qui le recouvrent : PMWIN donne leurs rectangles (point d'entrée interne WINQUERYOBSCURING, ordinal 1011) et PMGPI les retire de sa liste de rectangles de découpage. Un menu système ouvert sur une animation reste donc visible et utilisable.
Le fichier <b>DLL/PMGPI.PAS</b> est la bibliothèque OS/2 <b>PMGPI.DLL</b> (base préférée 00800000h, relogée par le noyau si la place est prise), l'interface graphique GPI de Presentation Manager, avec ses 572 ordinaux (303 fonctions Dev*, Gpi*, Dsp*, Mt*, Segs* et Fmt* : ordinaux 1 à 312 de l'interface 16 bits, noms en majuscules quand la fonction est aussi exportée à un ordinal 32 bits, et 351 à 657). Elle dessine dans quatre sortes de cibles :

<table>
	<tr><th>Cible</th><th>Dessin</th></tr>
	<tr><td>Bitmap en mémoire (DevOpenDC OD_MEMORY + GpiSetBitmap)</td><td>1, 4, 8 ou 24 bits par pel, lignes de bas en haut alignées sur 4 octets, table de couleurs RVB (format BITMAPINFOHEADER et BITMAPINFOHEADER2).</td></tr>
	<tr><td>Écran graphique (DevOpenDC OD_DIRECT, mode choisi par VioSetMode)</td><td>640 x 480 x 16 couleurs (mode 12h, VGA en mode d'écriture 2), 640 x 480 x 2, 640 x 350 x 16, 640 x 200 x 16, 320 x 200 x 16 et 320 x 200 x 256 couleurs (13h). Les couleurs par défaut de PM vont aux index usuels du pilote VGA (CLR_BLUE = bleu vif 9, CLR_DARKBLUE = 1...).</td></tr>
	<tr><td>Espaces de présentation de PMWIN (WinGetPS, WinBeginPaint, WinGetScreenPS)</td><td>Écran graphique de PM (640 x 480 x 16 couleurs), découpé par le rectangle visible de la fenêtre ; le pointeur et le curseur de PMWIN sont retirés avant le dessin. Avec PMMODE=TEXTE : 640 x 400 pels sur 80 x 25 cellules (une zone colore le fond des cellules, le texte s'écrit dans les cellules).</td></tr>
	<tr><td>Métafichier (OD_METAFILE)</td><td>Journal des appels Gpi* (rejoué par GpiPlayMetaFile, enregistré par GpiSaveMetaFile sous l'en-tête « OS20MF01 »).</td></tr>
	<tr><td>Tampon d'impression (OD_QUEUED)</td><td>Travail de PMSPL.DLL : DEVESC_STARTDOC, DEVESC_ENDDOC (numéro du travail), DEVESC_ABORTDOC, DEVESC_RAWDATA ; en PM_Q_STD, les appels Gpi* sont enregistrés comme un métafichier puis imprimés par PicPrint.</td></tr>
</table>

<table>
	<tr><th>Fonctions</th><th>Rôle</th></tr>
	<tr><td>DevOpenDC, DevCloseDC, DevQueryCaps, DevEscape, DevQueryDeviceNames, DevPostDeviceModes...</td><td>Contextes de périphériques (CAPS_*), la fermeture d'un DC de métafichier rend le HMF.</td></tr>
	<tr><td>GpiCreatePS, GpiAssociate, GpiDestroyPS, GpiSavePS, GpiRestorePS, GpiResetPS, GpiErase, GpiSetPS, GpiQueryPS...</td><td>Espaces de présentation (micro-PS et PS normaux, unités PU_PELS, PU_LOMETRIC, PU_HIMETRIC, PU_LOENGLISH, PU_HIENGLISH, PU_TWIPS, PU_ARBITRARY).</td></tr>
	<tr><td>GpiMove, GpiLine, GpiPolyLine, GpiBox, GpiFullArc, GpiPartialArc, GpiPointArc, GpiPolySpline, GpiPolyFillet, GpiPolyFilletSharp, GpiCharStringAt, GpiCharStringPosAt, GpiMarker, GpiPolyMarker, GpiImage, GpiSetPel, GpiQueryPel, GpiFloodFill, GpiPolygons...</td><td>Primitives : types et épaisseur de ligne, coins arrondis, arcs d'ellipse, Bézier, coniques, texte 8 x 16 de la police VGA (boîte de caractères, angle, cisaillement, direction, alignement), marqueurs, mélanges FM_* et BM_*, motifs PATSYM_* et motifs de bitmap.</td></tr>
	<tr><td>GpiBeginArea, GpiEndArea, GpiBeginPath, GpiEndPath, GpiFillPath, GpiStrokePath, GpiOutlinePath, GpiModifyPath, GpiPathToRegion, GpiSetClipPath...</td><td>Zones et chemins (alternance ou enroulement).</td></tr>
	<tr><td>GpiCreateRegion, GpiCombineRegion, GpiEqualRegion, GpiOffsetRegion, GpiPtInRegion, GpiRectInRegion, GpiQueryRegionRects, GpiPaintRegion, GpiSetClipRegion, GpiIntersectClipRectangle, GpiExcludeClipRectangle...</td><td>Régions (listes de rectangles), découpage.</td></tr>
	<tr><td>GpiSetModelTransformMatrix, GpiSetDefaultViewMatrix, GpiSetSegmentTransformMatrix, GpiTranslate, GpiScale, GpiRotate, GpiConvert, GpiSetPageViewport, GpiSetGraphicsField, GpiSetViewingLimits...</td><td>Transformations (MATRIXLF en FIXED 16.16), espaces de coordonnées monde, modèle, page par défaut, page et périphérique.</td></tr>
	<tr><td>GpiCreateBitmap, GpiSetBitmap, GpiQueryBitmapBits, GpiSetBitmapBits, GpiBitBlt, GpiWCBitBlt, GpiDrawBits, GpiLoadBitmap...</td><td>Bitmaps, transferts de blocs (les 256 opérations ROP sur source, motif et destination, étirement ou réduction par échantillonnage), conversion monochrome et couleur.</td></tr>
	<tr><td>GpiCreateLogColorTable, GpiQueryRGBColor, GpiCreatePalette, GpiSelectPalette, GpiQueryFonts, GpiCreateLogFont, GpiQueryFontMetrics, GpiLoadFonts...</td><td>Tables de couleurs (index, RVB), palettes, polices (System VIO et System Monospaced).</td></tr>
	<tr><td>GpiOpenSegment, GpiCloseSegment, GpiDrawChain, GpiDrawSegment, GpiSetElementPointer, GpiLabel, GpiQueryElement, GpiPutData, GpiCorrelateChain, GpiQueryBoundaryData, GpiPlayMetaFile, GpiLoadMetaFile, GpiSaveMetaFile...</td><td>Segments retenus (DM_RETAIN, éléments, étiquettes, attributs et priorités), corrélation (zone de sélection, balises), données de limites, métafichiers.</td></tr>
</table>

<img width="640" height="480" alt="OS/2-0 : PMGPI.DLL en 640 x 480 x 16 couleurs" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PMGPI.png" />

Limites : une seule police (8 x 16 de VIOCALLS, agrandie ou réduite par la boîte de caractères) ; les éléments des segments et des métafichiers sont des appels Gpi* enregistrés (pas d'ordres GOCA) ; les codes PMERR_* sont transmis à WinGetLastError de PMWIN ; un programme qui passe l'écran en mode graphique doit revenir au mode texte (VioSetMode) avant de rendre la main à CMD. L'ordinal 541 porte le nom GPISETPATTERNSET de la liste fournie et appelle GpiSetPatternSet (dans OS/2, cet ordinal est GpiSetPattern). Les codes PMERR_* sont des valeurs approchées. Le programme <b>DLL/TESTGPI.PAS</b> vérifie ces fonctions (68 vérifications ; il affiche quelques secondes l'écran ci-dessus en 640 x 480, puis dessine dans un espace de présentation de PMWIN).

## Bibliothèque PMMERGE.DLL


Le fichier <b>DLL/PMMERGE.PAS</b> est la bibliothèque OS/2 <b>PMMERGE.DLL</b> (base préférée 00800000h, relogée par le noyau si la place est prise), qui réunit dans OS/2 Warp 4 PMWIN, PMSHAPI (profils, liste des programmes) et des points d'entrée internes de PMGRE et de PMVIOP. Elle a 1039 ordinaux (2000 à 10021 ; le nom Win32CalcFrameRect est donné deux fois, l'ordinal 5118 l'exporte en majuscules) :

<table>
	<tr><th>Fonctions</th><th>Réalisation</th></tr>
	<tr><td>Win* et Win32* du gestionnaire de fenêtres (WinCreateWindow, Win32SendMsg, WinGetPS...)</td><td>Transmises à PMWIN.DLL (et GpiLoadBitmap), qui garde l'état : fenêtres, files, écran graphique.</td></tr>
	<tr><td>Liste des tâches et démarrage (WinAddSwitchEntry, WinQuerySwitchList, WinSwitchToProgram, SheSystemShutdown, StartSystemExecutables...)</td><td>Transmises à OS2SM.DLL ; WinStartApp démarre aussi un programme de Presentation Manager ; WinHAPPfromPID et WinHSWITCHfromHAPP lisent la liste des tâches.</td></tr>
	<tr><td>PrfOpenProfile, PrfQueryProfileString, PrfWriteProfileData, PrfQueryProfileSize, PrfReset, PrfQueryProfile, Prf32*, WinQueryProfile*, WinWriteProfile*, PrfWriteToDisk, PrfSuspendWriteToDisk...</td><td>Profils dans des fichiers INI au format binaire d'OS/2 (en-tête FFFFFFFFh, applications, clés, données) : HINI_USERPROFILE (OS2.INI), HINI_SYSTEMPROFILE (OS2SYS.INI), HINI_PROFILE (les deux en lecture), fichiers ouverts par PrfOpenProfile ; noms pris dans USER_INI et SYSTEM_INI (par défaut C:\OS2.INI et C:\OS2SYS.INI) ; listes des applications et des clés, suppression, écriture à chaque modification (ou retardée).</td></tr>
	<tr><td>PrfAddProgram, PrfChangeProgram, PrfQueryDefinition, PrfQueryProgramTitles, PrfCreateGroup, PrfDestroyGroup, PrfQueryProgramHandle, WinAddProgram, WinQueryProgramTitles...</td><td>Liste des programmes et des groupes (PROGDETAILS, PROGTITLE, SGH_ROOT), gardée dans le profil (applications PM_Programs et PM_Groups).</td></tr>
	<tr><td>WinSetProperty, WinQueryProperty, WinEnumProperties, WinSetClassProperty..., WinSetControlColors, WinQueryDesktopWorkArea, DAXCREATECARET, DaxSwapMouseButton, Win32AddClipbrdViewer, Win32IsWindowOfClass, WinMessageBox2, WinDrawTabbedText...</td><td>Fonctions de Warp 4 : propriétés des fenêtres et des classes, couleurs des contrôles (paramètres de présentation), zone de travail du bureau, curseur DAX, chaîne des visualiseurs du presse-papiers, boîte de message à boutons choisis.</td></tr>
	<tr><td>Edit* (EditCreate, EditSetSelection, EditReplace, EditCopy, EditCXFromICH...)</td><td>Agissent sur un champ de saisie de PMWIN désigné par son HWND.</td></tr>
	<tr><td>WinXX* (tas), SS* (mémoire), RamSem*, PMRequestMutexSem, WinMsp*...</td><td>Tas dans la mémoire partagée de la DLL, blocs de DosAllocMem, sémaphores en mémoire (LongInt : processus propriétaire), sémaphores mutex de DOSCALLS.</td></tr>
	<tr><td>Gre*, PmWinGreEntry*, InnerGre32Entry*, Dispatch16Gate*, PFN*R2, *_Call_16, GRE16*...</td><td>Entrées du moteur graphique et du code 16 bits, absents d'OS/2-0 : elles rendent 0 (fonction inconnue).</td></tr>
</table>

Limites : les entrées de données de Warp 4 (ShellWindow, PMSemaphores, PHandleTable, PSharedHeap, GreMemptrs, FPen, VPAULDefaultColors) sont des fonctions qui rendent l'adresse de la donnée ; GetIconWindows* ne lit pas les icônes de Windows ; les noms d'applications et de clés des profils distinguent les majuscules. Le programme <b>DLL/TESTMRG.PAS</b> vérifie ces fonctions (47 vérifications : ordinaux, profil et format du fichier INI, programmes et groupes, relais vers PMWIN, propriétés, champ de saisie, couleurs, tas, mémoire, sémaphores).

## Bibliothèque PMPIC.DLL


Le fichier <b>DLL/PMPIC.PAS</b> est la bibliothèque OS/2 <b>PMPIC.DLL</b> (base préférée 00800000h, relogée si la place est prise), celle des outils PICPRINT et PICICHG d'OS/2 :

<table>
	<tr><th>Fonction</th><th>Rôle</th></tr>
	<tr><td>PicPrint(hab, pszFilename, lType, pszParams) (1)</td><td>Imprime un métafichier (PIP_MF 1) ou un fichier PIF (PIP_PIF 2) : l'image est dessinée par PMGPI.DLL dans une page de 640 x 480 pels (options /W:n et /H:n), puis envoyée en graphique ESC/P (ESC @, bandes de 8 lignes ESC * 1 à 120 points par pouce et ESC J 24, saut de page) à PRN, LPT1 à LPT3 ou à un fichier (premier mot de pszParams ; PRN par défaut).</td></tr>
	<tr><td>PicIchg(hab, pszFilename1, pszFilename2, lType) (2)</td><td>Conversion PIC_PIFTOMET (0) : fichier PIF -> métafichier ; PIC_SSTOFONT (2, jeu de symboles de GDDM -> police) rend FALSE.</td></tr>
	<tr><td>pif2met(pszPif, pszMet) (3)</td><td>Conversion d'un fichier PIF en métafichier de PMGPI.DLL.</td></tr>
</table>

Le fichier PIF (Picture Interchange Format de GDDM) est lu comme une suite d'ordres de dessin GDF/GOCA (nombres de 16 bits, octet fort en premier ; texte en EBCDIC, page de codes 037) : couleur et couleur étendue, mélanges, motif, type et largeur de ligne, marqueur, position courante, paramètres d'arc, boîte et angle des caractères, lignes (absolues et relatives), boîtes, cercles, arcs, filets, marqueurs, texte, zones ; les autres ordres (segments, commentaires...) sont sautés d'après leur longueur (formes courte, longue et très longue). Limites : les en-têtes d'enregistrements des fichiers de GDDM ne sont pas interprétés (le fichier doit commencer par les ordres), PIC_SSTOFONT n'est pas réalisée, l'impression est en noir et blanc (seuil de luminance) pour une imprimante ESC/P. Le programme <b>DLL/TESTPIC.PAS</b> vérifie ces fonctions (17 vérifications : conversion, pels du métafichier rejoué, sorties d'impression ; avec QEMU, <code>-parallel file:sortie.txt</code> recueille ce qui est envoyé à PRN).

## Bibliothèque PMSHAPI.DLL


Le fichier <b>DLL/PMSHAPI.PAS</b> est la bibliothèque OS/2 <b>PMSHAPI.DLL</b> (base préférée 00800000h, relogée si la place est prise), l'interface de l'interpréteur de Presentation Manager d'OS/2 1.x, 2.x et Warp 3 : 144 ordinaux (1 à 213) pour les profils (Prf*, WinQueryProfile*, WinWriteProfile*), la liste des programmes et des groupes (PrfAddProgram, PrfQueryProgramTitles, WinAddProgram, WinCreateGroup...), la liste des tâches et le démarrage des programmes (WinAddSwitchEntry, WinQuerySwitchList, WinSwitchToProgram, WinStartApp, WinHAPPfromPID...) et les points d'entrée internes de l'interpréteur (ShePI*, Shp*, SheSystemShutdown, StartSystemExecutables, ShellWindow...).

Comme sous OS/2 Warp 4, où ces fonctions sont passées dans PMMERGE.DLL, chaque point d'entrée de PMSHAPI appelle par son nom la fonction de <b>PMMERGE.DLL</b> qui la réalise : un programme voit les mêmes profils, les mêmes programmes et la même liste des tâches, qu'il soit lié à PMSHAPI ou à PMMERGE. Quand un nom figure deux fois (ordinal 16 bits et ordinal 32 bits : PrfQueryProfileInt 32 et 114, WinStartApp 119 et 201...), l'ordinal le plus bas est exporté sous le nom en majuscules (PRFQUERYPROFILEINT, WINSTARTAPP). PMSHAPI ajoute le crochet des profils : <b>SheSetProfileHook</b>(pfnHook) l'installe ou le retire pour le processus appelant, il est appelé (fl = HINI, pszApp, pszKey) après chaque écriture réussie faite par PMSHAPI (PrfWriteProfileString, PrfWriteProfileData, WinWriteProfileString, WinWriteProfileData), et <b>SheProfileHook</b>(fl, pszApp, pszKey) l'appelle et rend sa valeur. Le programme <b>DLL/TESTSHA.PAS</b> vérifie ces fonctions (34 vérifications : ordinaux et noms, profils lus et écrits par PMSHAPI et PMMERGE, crochet, programmes et groupes, liste des tâches).

## Bibliothèque PMSPL.DLL


Le fichier <b>DLL/PMSPL.PAS</b> est la bibliothèque OS/2 <b>PMSPL.DLL</b> (base préférée 00800000h, relogée si la place est prise), le tampon d'impression (spouleur) de Presentation Manager : 44 ordinaux (1 à 90, noms en majuscules) et un point d'entrée interne (1001, procédure de la fenêtre du délai de SplMessageBox).

<table>
	<tr><th>Fonctions</th><th>Rôle</th></tr>
	<tr><td>SPLQMOPEN, SPLQMSTARTDOC, SPLQMWRITE, SPLQMENDDOC, SPLQMCLOSE, SPLQMABORTDOC, SPLQMABORT (1 à 8)</td><td>Travail d'impression : SplQmOpen(pszToken, lCount, DEVOPENSTRUC) choisit la file (pszLogAddress : file, imprimante ou port ; vide : file par défaut) et le type de données (PM_Q_STD par défaut, PM_Q_RAW) et rend un HSPL ; les données vont dans le fichier de spoule <code>C:\SPOOL\file\nnnnn.SPL</code> ; SplQmEndDoc rend le numéro du travail ; SplQmClose termine le document commencé, SplQmAbort l'abandonne.</td></tr>
	<tr><td>SPLMESSAGEBOX (7)</td><td>Boîte de message du spouleur (file de messages créée si besoin) : texte complété par l'imprimante et les erreurs SPLDATA_*, icône d'après SPLINFO_* ; après trois minutes (clé MSGTIMEOUT de PM_SPOOLER, en secondes), elle rend MBID_RETRY.</td></tr>
	<tr><td>SPLINIT (20)</td><td>Initialisation : lit les files et les imprimantes du profil du système (applications PM_SPOOLER, PM_SPOOLER_QUEUE, PM_SPOOLER_QUEUE_DESCR, PM_SPOOLER_PRINTER, PM_SPOOLER_PRINTER_DESCR d'OS2SYS.INI) ; sans file, crée PRINTER1 (LPT1, pilote IBMNULL) et LPT1Q.</td></tr>
	<tr><td>SPLQMLISTQUEUES, SPLQMQUERYQINFO, SPLQMLISTJOBS, SPLQMQUERYJINFO, SPLQMQUERYPINFO (21 à 24, 33)</td><td>Listes et informations au format 32 bits d'OS/2 : PRQINFO3, PRQINFO6, niveau 4 (file suivie de ses PRJINFO2), numéros de travaux (niveau 0), PRJINFO2, PRJINFO3, PRDINFO3 ; chaînes placées à la fin du tampon ; ERROR_MORE_DATA, NERR_BufTooSmall et pcbNeeded.</td></tr>
	<tr><td>SPLQMHOLDQUEUE, SPLQMRELEASEQUEUE, SPLQMHOLDJOB, SPLQMRELEASEJOB, SPLQMCANCELJOB, SPLQMRESTARTJOB, SPLQMREPEATJOB, SPLQMPRINTJOBNEXT, SPLQMCHANGEJOBPRTY, SPLQMSETSTATUS, SPLQMUPDATEQPROCPARMS (25 à 32, 34, 36, 42)</td><td>Gestion : retenir et libérer une file ou un travail, annuler, reprendre depuis le début, copier un travail, le mettre en tête, changer sa priorité (1 à 99, 50 par défaut, PRTY=n), fixer les bits d'état PRJ_* et le texte d'état, changer les paramètres du processeur (COP=n : copies).</td></tr>
	<tr><td>SPLQMWRITEFILE, SPLQMQUERYPRINTDATA (35, 41)</td><td>Un fichier devient un travail PM_Q_RAW (commande PRINT) ; lecture des données d'un travail.</td></tr>
	<tr><td>SPLQMCREATEQUEUE, SPLQMDESTROYQUEUE, SPLQMLISTAVAILQUEUES, SPLQMLISTDIRECTPRINTERS (37 à 40)</td><td>Création d'une file (PRQINFO3 ; pszPrinters : imprimante, port ou « nom=port », le port pouvant être PRN, LPT1 à LPT3, COMn, NUL ou un fichier), suppression, noms des files, ports parallèles présents.</td></tr>
	<tr><td>SPLSTDOPEN, SPLSTDCLOSE, SPLSTDSTART, SPLSTDSTOP, SPLSTDDELETE, SPLSTDGETBITS, SPLSTDQUERYLENGTH (50 à 56)</td><td>Données PM_Q_STD : les appels de la GPI faits sur un DC de PMGPI.DLL sont enregistrés dans un métafichier (HSTD), lu par SplStdGetBits.</td></tr>
	<tr><td>PRTOPEN, PRTWRITE, PRTDEVIOCTL, PRTCLOSE, PRTABORT (70 à 73, 75)</td><td>Accès à l'imprimante : si une file sert le port, les données forment un travail PM_Q_RAW (imprimé à PrtClose, abandonné par PrtAbort), sinon le port est ouvert directement ; PrtDevIOCtl (ordre d'OS/2 1.x) gère la catégorie 5 (contrôle de la page, réessai, initialisation, police, état du port parallèle).</td></tr>
	<tr><td>SPLRING3 (90)</td><td>Appelle pfn(ulParam) et rend sa valeur (tout s'exécute en anneau 0 sous OS/2-0).</td></tr>
</table>

Un travail est imprimé dès qu'il est complet si sa file et lui-même ne sont pas retenus et si l'heure est dans la plage de la file. Le processeur PMPRINT envoie le fichier séparateur puis les données : PM_Q_RAW telles quelles, PM_Q_STD dessinées par PicPrint de PMPIC.DLL (graphique ESC/P) ; un port qui ne s'ouvre pas laisse le travail retenu avec PRJ_ERROR et PRJ_DESTOFFLINE. Un DC <b>OD_QUEUED</b> de PMGPI.DLL est maintenant un travail du spouleur : SplQmOpen à DevOpenDC, DEVESC_STARTDOC, DEVESC_ENDDOC (rend le numéro du travail), DEVESC_ABORTDOC, DEVESC_RAWDATA, et en PM_Q_STD l'enregistrement des appels de la GPI (points d'entrée internes GPISTDSTART 1001 et GPISTDSTOP 1002 de PMGPI). Limites : 16 files, 16 imprimantes, 64 travaux ; l'impression se fait dans le processus qui termine le travail ; un travail PM_Q_STD tient sur une page ; les pilotes d'imprimante ne sont pas chargés. Le programme <b>DLL/TESTSPL.PAS</b> vérifie ces fonctions (46 vérifications : files, travaux, impression dans un fichier, port en erreur, Prt* vers LPT1, SplStd*, DC OD_QUEUED imprimé par PicPrint, délai de SplMessageBox, SplRing3).

## Bibliothèque PMVIOP.DLL et fenêtres OS/2


Le fichier <b>DLL/PMVIOP.PAS</b> est la bibliothèque OS/2 <b>PMVIOP.DLL</b> (base préférée 00800000h, relogée si la place est prise), le « bouclier VIO » (VIO Shield) de Presentation Manager : il montre un écran de caractères (cellules caractère + attribut du mode texte) dans une fenêtre de PM. C'est la base des <b>fenêtres OS/2</b> : l'objet <b>Fenêtre OS/2</b> du bureau (et du dossier Système OS2-Zero) lance CMD.EXE dans une nouvelle session dont l'écran est montré dans une fenêtre, à côté des autres, pendant que le bureau reste visible. Elle exporte les 73 ordinaux de la liste d'OS/2 (1 à 57 et 101 à 122), avec les noms en majuscules du PMVIOP.DLL d'origine (un module LX surtout en 16 bits, de 64 entrées : 44, 45, 50, 51 et 55 viennent d'une version plus récente) ; les variables de l'original (102, 104, 107, 108, 110 à 121, dans son segment de données) sont rendues par des fonctions (OS2PC n'exporte que des constantes).

<img width="640" height="480" alt="OS/2-0 : une fenêtre OS/2 (CMD.EXE dans une fenêtre du bureau, PMVIOP.DLL)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/FENETREOS2.png" />

<b>Historique et barre de défilement.</b> Une fenêtre OS/2 garde les lignes qui sortent en haut de l'écran de sa session (1000 par défaut, jusqu'à 10 000) : la barre de défilement verticale, <b>Maj+Pg.préc.</b>, <b>Maj+Pg.suiv.</b>, <b>Maj+↑</b>, <b>Maj+↓</b>, <b>Ctrl+Maj+Début</b> et <b>Ctrl+Maj+Fin</b> parcourent cet historique ; Marquer et Copier prennent les lignes affichées, et une touche frappée pour le programme ramène à l'écran de la session. Les lignes sont gardées par le noyau, dans un tampon circulaire par session (<code>KrnSesCtl</code> 22 : taille ; 23 : lecture), au moment où elles quittent l'écran : aucune n'est perdue, même quand la sortie défile plus vite que la fenêtre ne se redessine. L'article <b>Paramètres...</b> du menu système (icône de la fenêtre) et du menu du bouton 2 ouvre une boîte où l'on choisit le nombre de lignes gardées et un <b>fichier d'historique</b> facultatif (par exemple <code>C:\HISTO.TXT</code>) : chaque ligne qui sort de l'écran y est ajoutée, puis le contenu de l'écran à la fermeture de la fenêtre. Ces choix sont retenus dans OS2.INI (application <code>PMVIOP</code>, clés <code>LIGNES</code> et <code>FICHIER</code>).

<table>
	<tr>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/FENETREOS2_HISTORIQUE.png" width="400" alt="Fenêtre OS/2 : historique et barre de défilement"><br><i>Maj+Pg.préc. : les lignes de HELP sorties de l'écran, barre de défilement à droite</i></td>
		<td align="center"><img src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/FENETREOS2_PARAMETRES.png" width="400" alt="Fenêtre OS/2 : boîte Paramètres"><br><i>Paramètres : lignes gardées et fichier d'historique</i></td>
	</tr>
</table>

<table>
	<tr><th>Fonctions</th><th>Rôle</th></tr>
	<tr><td>WinCreateConsole, WinDestroyConsole, QueryConsole, HFrameWindowFromConsole, MakeVisible (1, 2, 41, 122, 42)</td><td>Console : fenêtre à titre, menu système et bouton de réduction (zone client de la classe PMVIOP_SHIELD, procédure VioShieldWindowProc ; cadre sous-classé par ShieldFrameProc) ; fl : 1 visible, 2 session (numéro dans les bits 8 à 15), 4 clavier ouvert. La fenêtre est bornée par l'écran (en 640 x 480 : 79 colonnes visibles, la zone visible suit le curseur). Handle 56430001h + rang (16 consoles).</td></tr>
	<tr><td>WinSyncWithPS, LockVioPS, UnlockVioPS, UnlockSemaphores, ClearData (3, 27, 28, 39, 40)</td><td>Console privée : son tampon est rempli depuis un espace de présentation AVIO de VIOCALLS.DLL (cellules de 2 ou 4 octets, taille du PS) ; verrou du redessin ; tampon vidé.</td></tr>
	<tr><td>ScreenGroupToFPConsole (101)</td><td>Console montrant une session : le tampon vidéo logique de la session est relu toutes les 120 ms (KrnSesCtl 18), les lignes changées et le curseur sont redessinés ; les touches frappées dans la fenêtre vont au clavier de la session (KrnSesCtl 19) ; pour une session DOS, la souris va aussi au pilote INT 33h de la machine (KrnSesCtl 21) ; la console se ferme quand la session se termine.</td></tr>
	<tr><td>WinConsoleSetStatus, WinConsoleGetStatus, WinShieldPreThaw, WinShieldAbort (6, 7, 35, 24)</td><td>État : 1 gelée (l'écran n'est plus redessiné), 2 marquage, 4 sélection faite ; dégel avec redessin complet ; abandon : fin des programmes de la session (KrnSesCtl 20) et console détruite.</td></tr>
	<tr><td>WinConsoleSetCP, WinConsoleGetCP, WinConsoleKbdXlate, WinConsoleSetCustXt, PCharXlateTblDefault (8, 10, 11, 12, 111)</td><td>Page de codes (437, 850, 852, 857, 860, 861, 863, 865, 866, 869) ; traduction d'une KBDKEYINFO par la table de la console (256 octets) ou la table par défaut.</td></tr>
	<tr><td>WinConsoleOpenKbd, WinConsoleCloseKbd, WinConsoleGetFocus, WinConsoleFreeFocus, WinConsoleReadKeyEvent, WinConsoleFlushKeyEvents, WinConsoleGetKbdHandle, KeyboardEvent, EstablishKbdEnvironment (4, 5, 13 à 16, 31, 105, 106)</td><td>Clavier : file de 32 événements (WM_CHAR de la fenêtre ou KeyboardEvent) lus en KBDKEYINFO, avec ou sans attente ; focus d'un processus (ERROR_BUSY pour les autres).</td></tr>
	<tr><td>WinConsoleQueuedPointerEvents, WinConsoleReadPointerEvent, WinConsoleFlushPointerEvents, WinConsoleGet/SetPointerFilterMask, WinConsoleGet/SetPtrPos, WinConsoleAttach/DetachMouseUser (17 à 23, 32, 33)</td><td>Souris : file de 32 MOUEVENTINFO (ligne et colonne de la cellule) pour les utilisateurs attachés ; masque des événements ignorés ; position du pointeur en cellules.</td></tr>
	<tr><td>WinDefAVioWindowProc (30)</td><td>Procédure AVIO par défaut : une application AVIO lui passe tous les WM_SIZE de la fenêtre à laquelle son espace de présentation AVIO est associé, avec les paramètres reçus ; la taille de la fenêtre est gardée dans le PS (VIOCALLS) qui est redessiné, et, pour une console, les cellules visibles sont recalculées. Ce n'est pas un remplacement de WinDefWindowProc, que l'application appelle comme d'habitude : les autres messages ne sont pas traités (elle rend 0).</td></tr>
	<tr><td>MarkingWindowProc, TaskMgrSubClassProc, GetPasteChar (29, 34, 43)</td><td>Bouton 2 dans la fenêtre (ou Maj+F10) : menu Marquer, Copier, Tout copier, Coller, Plein écran, Fermer. Marquer : glisser avec le bouton 1 choisit un rectangle de cellules (inversé), Copier le met dans le presse-papiers de PM (texte) ; Coller envoie le texte du presse-papiers au programme quelques caractères à la fois ; Fermer demande confirmation si un programme s'exécute.</td></tr>
	<tr><td>WinInitShield, Mortician, HMQTaskmgr, HMyModuleHandle, NPSZStrings, GetSelAccess, SelCommonList, usCommonSegSize, APFNVDMServ (36, 37, 110, 107, 104, 103, 119, 120, 102)</td><td>Initialisation (classes publiques, file de la liste des tâches) ; consoles des processus terminés ; données internes (chaînes, liste des consoles, table des services).</td></tr>
	<tr><td>Seamless*, VDM*, PM32ClipDDENotify, TerminateClipDDE, NotifyAllVDMs, Get32DisplayType, VdmRegisterHook, VdmDeregisterHook, FKbdHook, FMouHook, FSeamlessCaptured, HAPPSeamlessCommonVDM*, HMODSeamless (44 à 57, 108, 112 à 121)</td><td>Il n'y a pas de WIN-OS/2 dans OS/2-0 : SeamlessCommonVDM rend ERROR_NOT_SUPPORTED, les objets « seamless » sont seulement enregistrés ; NotifyAllVDMs poste un message à toutes les consoles ; Get32DisplayType rend 3 (VGA) ou 8 (BIOS VESA).</td></tr>
</table>

Le noyau a trois nouvelles opérations de KrnSesCtl : 18 (écran d'une session : tampon vidéo, curseur, lignes, colonnes, nombre de processus), 19 (touche ajoutée au clavier d'une session) et 20 (fin des processus d'une session). Le programme <b>DLL/TESTVIOP.PAS</b> vérifie ces fonctions (70 vérifications : ordinaux, console privée remplie depuis un PS AVIO et dessinée, fenêtre AVIO d'un programme (WM_SIZE passé à WinDefAVioWindowProc, PS associé au DC de la fenêtre et dessiné dedans, VioSetOrg), console redimensionnée, état, page de codes, traduction, clavier et souris par messages, marquage et presse-papiers, menu, entrées seamless et VDM, puis CMD.EXE dans une fenêtre OS/2 : commandes tapées par KeyboardEvent, WM_CHAR et Coller, sortie dessinée dans la fenêtre, WinShieldAbort).

<b>Nouveau (presse-papiers).</b> Dans une fenêtre OS/2, <b>Maj+Inser</b> colle et <b>Ctrl+Inser</b> copie le rectangle marqué (tout l'écran s'il n'y en a pas) ; le menu montre ces touches à côté de Copier et Coller, et le collage va jusqu'à 8 Ko (255 caractères auparavant). PMWIN tient le presse-papiers de PM égal à celui du noyau (sessions plein écran, <code>xclip</code> de bash) et à celui de l'hôte VirtualBox, même quand une session plein écran est au premier plan : voir [Presse-papiers du système](Compatibilité-et-virtualisation#presse-papiers-du-système--plein-écran-fenêtre-os2-bash-bloc-notes).

<img width="640" height="480" alt="OS2-Zero : Fenêtre OS/2, texte collé par Maj+Inser, menu avec les touches du presse-papiers" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/FENETRE_OS2_COLLER.png" />

## Caractères à double octet (japonais, chinois, coréen) (nouveau)

Presentation Manager dessine maintenant le japonais, le chinois simplifié et le coréen, comme les versions J, PRC et H d'OS/2 : par une **page de codes à double octet** (DBCS) propre à chaque processus et à chaque file de messages. Un caractère y fait deux octets (un *premier octet* puis un *second octet*) et 16 points de large, soit exactement deux cellules de la police de 8 x 16 : tous les calculs de largeur faits à 8 points par octet (`Length(S) * 8`, centrage, listes, champs) restent justes sans changer les programmes.

<table>
	<tr><th>Page de codes</th><th>Langue</th><th>Premiers octets</th><th>Seconds octets</th><th>Police</th><th>Caractères</th></tr>
	<tr><td>932 (Shift-JIS, JIS X 0208)</td><td>Japonais</td><td>81h-9Fh, E0h-FCh</td><td>40h-FCh (sauf 7Fh)</td><td>DBCSJPN.DLL</td><td>6 962, plus les katakana à demi-chasse A1h-DFh (8 x 16)</td></tr>
	<tr><td>1381 (GB 2312, EUC-CN)</td><td>Chinois simplifié</td><td>A1h-F7h</td><td>A1h-FEh</td><td>DBCSCHS.DLL</td><td>7 445</td></tr>
	<tr><td>949 (KS X 1001, EUC-KR)</td><td>Coréen (hangeul et hanja)</td><td>A1h-FEh</td><td>A1h-FEh</td><td>DBCSKOR.DLL</td><td>8 225</td></tr>
</table>

<ul>
	<li><b>DOSCALLS.DLL</b> : <code>DosSetProcessCp</code> accepte toujours 932, 1381 et 949 (les autres pages doivent être préparées par <code>CODEPAGE=</code>) ; <code>DosQueryDBCSEnv</code> rend les plages des premiers octets (81h-9Fh, E0h-FCh pour 932 ; A1h-FEh pour 1381 et 949) au lieu d'un vecteur vide ; <code>DosQueryCtryInfo</code> et les autres fonctions de pays acceptent ces pages et connaissent la Corée du Sud (082, KRW) et la Chine (086, CNY).</li>
	<li><b>PMWIN.DLL</b> : <code>WinSetCp</code> accepte 932, 1381 et 949 ; une nouvelle file de messages prend la page de codes de son processus (<code>DosQueryCp</code>) au lieu de 850. Quand la page de la file est à double octet, le texte (WinDrawText, titres, menus, boutons, statiques, listes, boîtes de message) passe les paires d'octets à la police de la langue ; la coupure des lignes (DT_WORDBREAK, statiques, WinMessageBox) se fait entre deux caractères, jamais au milieu d'une paire.</li>
	<li><b>PMGPI.DLL</b> : <code>GpiCharStringAt</code> et les autres fonctions de texte font de même selon la page de l'espace de présentation (<code>GpiSetCp</code> ; au départ, celle du processus) : moitié gauche du glyphe à la place du premier octet, moitié droite à la place du second (aussi en police agrandie ou tournée).</li>
	<li><b>DBCSJPN.DLL, DBCSCHS.DLL, DBCSKOR.DLL</b> (<code>DLL/DBCS*.PAS</code>) : une table de glyphes de 16 x 16 (8 LongInt par case, toutes les cases de la page) et trois exports : <code>DbcsGlyph(Code, PBuf)</code> (2 : glyphe de 16 x 16 ; 1 : de 8 x 16 ; 0 : aucun), <code>DbcsLead(B)</code>, <code>DbcsPage</code>. PMWIN et PMGPI les chargent par <code>DosLoadModule</code> la première fois qu'il le faut ; elles restent résidentes (environ 280 Ko chacune). Sans la DLL, les octets sont dessinés un par un dans la police de 8 points.</li>
</ul>

Les glyphes viennent de **GNU Unifont 15.1** (glyphes japonais de `unifont_jp`, aux formes des kanji du Japon, tirés des polices Izumi16 et Shinonome du domaine public), sous la **SIL Open Font License 1.1** (Unifont est aussi offerte sous GPL 2 avec l'exception des polices) ; la notice de la licence est recopiée dans chaque DLL. L'outil hôte [TOOLS/MKDBCS.PY](https://github.com/gladir/OS2-0/blob/main/TOOLS/MKDBCS.PY) écrit les trois sources à partir de `unifont.hex` et `unifont_jp.hex` (paquet `unifont` de Debian ou d'Ubuntu) et des tables de conversion de Python (`cp932`, `gb2312`, `euc_kr`) : `python3 TOOLS/MKDBCS.PY /usr/share/unifont DLL`. Les sources contiennent déjà le résultat : la construction n'a pas besoin de Python.

Le premier programme à s'en servir est le [programme d'installation](Installation#japonais-chinois-et-coréen-nouveau), en japonais, en chinois et en coréen. Pas encore fait : les méthodes de saisie (kana-kanji, hangeul, pinyin), les champs de saisie qui déplacent le curseur par caractère double, la page 950 (chinois traditionnel).

## Pages de codes 866 (cyrillique) et 864 (arabe) (nouveau)

PMWIN.DLL et PMGPI.DLL dessinent maintenant deux pages de codes à un octet de plus : **866** (cyrillique, pour le russe) et **864** (arabe). Leurs 128 caractères du haut (80h-FFh) sont dans le tableau `SbFontL` de chaque DLL : deux pages de 128 caractères de 8 x 16 points, écrites par l'outil hôte [TOOLS/MKSBCS.PY](https://github.com/gladir/OS2-0/blob/main/TOOLS/MKSBCS.PY) à partir de la police libre GNU Unifont (entre les lignes `{ --- debut des polices 866 et 864 (TOOLS/MKSBCS.PY) --- }` et `{ --- fin des polices 866 et 864 --- }`) ; les lettres cyrilliques y sont épaissies d'un point pour aller avec la police VGA. Les caractères 00h-7Fh restent ceux de la police du système.

<ul>
<li><b>PMWIN</b> : `WinSetCp(hmq, 866)` ou `WinSetCp(hmq, 864)` (acceptés maintenant) ; les menus, les titres, les contrôles et `WinDrawText` prennent alors chaque caractère de 128 à 255 dans la page de la file de messages.</li>
<li><b>PMGPI</b> : `GpiCharString` et ses semblables suivent la page de codes de l'espace de présentation (`GpiSetCp`), comme pour les pages à double octet.</li>
</ul>

La page 864 contient les <b>formes de présentation</b> de l'arabe (isolée, initiale, médiane, finale, ligatures lam-alef) : PM ne les choisit pas lui-même et n'inverse pas le sens de l'écriture ; le texte arrive déjà mis en forme et en ordre visuel (c'est le travail de [TOOLS/CP864.PY](https://github.com/gladir/OS2-0/blob/main/TOOLS/CP864.PY) pour les textes de l'installation et du bureau). Voir [Russe et arabe](Installation#russe-et-arabe-nouveau) et [Bureau en quatorze langues](Workplace-Shell#bureau-en-quatorze-langues-nouveau).

<img width="640" height="480" alt="OS2-Zero : bureau en russe (page 866)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PMSHELL_BUREAU_RU.png" />
<img width="640" height="480" alt="OS2-Zero : bureau en arabe (page 864)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/PMSHELL_BUREAU_AR.png" />

## Page de codes 852 (roumain) (nouveau)

PMWIN.DLL et PMGPI.DLL dessinent aussi la page de codes **852** (Europe centrale), pour le roumain : `WinSetCp(hmq, 852)` et `GpiSetCp(hps, 852)`. Le tableau `SbFontL` a une troisième page, écrite par [TOOLS/MKSBCS.PY](https://github.com/gladir/OS2-0/blob/main/TOOLS/MKSBCS.PY). Un caractère qui a la même place dans les pages 437 et 850 (é, ü, Ç, les cadres et les trames) est pris dans la police du système, par le tableau `Sb852Map`, pour que le texte garde la même allure. Les autres caractères (ă, â au bon endroit, ş, ţ, ł, ő...) viennent de GNU Unifont, mis en gras. Voir [Roumain](Installation#roumain-nouveau) et [Bureau en roumain](Workplace-Shell#bureau-en-roumain-nouveau).

## Page de codes 850 : vrais glyphes (corrigé)

<b>Corrigé.</b> La police 8 x 16 de PMWIN est lue dans le VGA (VioGetFont) : c'est la page **437**. Les lettres de la page 850 qui n'y sont pas (ã, õ, ø, Ø, Á, Â, À, Ê, Í, Ó, Ô, Ú...) sortaient en caractères de cadre ou en lettres grecques. PMWIN dessine maintenant les vrais glyphes de la page 850 :

<ul>
	<li>le tableau <code>SbFontL</code> a une quatrième page, écrite par [TOOLS/MKSBCS.PY](https://github.com/gladir/OS2-0/blob/main/TOOLS/MKSBCS.PY) à partir de GNU Unifont (en gras, comme la police du VGA), et <code>Sb850Map</code> renvoie à la police du système un caractère qui existe aussi en page 437 (é, ç, ü, cadres de même place...) ;</li>
	<li>seulement pour une file de messages dont la page a été choisie par <code>WinSetCp(hmq, 850)</code> : le bureau (PMSHELL), le LaunchPad et l'installation le font. Les autres programmes gardent l'affichage d'avant, parce que certains écrivent des caractères de la page 437 (π, Σ, ≥, cadres) dans leurs textes de PM.</li>
</ul>

Essai (QEMU) : installation en portugais et en danois (ã, õ, ø, æ, å), bureau en portugais et en français.

## Listes dessinées par leur propriétaire (LS_OWNERDRAW, CBS_OWNERDRAW) (nouveau)


PMWIN accepte maintenant le style <code>LS_OWNERDRAW</code> (2) d'OS/2 pour une liste (<code>WC_LISTBOX</code>), et le style <code>CBS_OWNERDRAW</code> (<code>0100h</code>, propre à OS2-Zero) pour une liste déroulante (<code>WC_COMBOBOX</code>). Pour chaque article à dessiner, PMWIN peint le fond (couleur de sélection si l'article est choisi), puis envoie <code>WM_DRAWITEM</code> (<code>0037h</code>) au propriétaire. <code>mp1</code> est l'identificateur du contrôle ; <code>mp2</code> pointe sur un <code>OWNERITEM</code> comme dans OS/2 :
<ul>
	<li><code>hwnd</code> ;</li>
	<li><code>hps</code> : on y dessine avec les fonctions Gpi* ;</li>
	<li><code>fsState</code> : 1 si l'article est choisi ;</li>
	<li><code>fsAttribute</code>, <code>fsStateOld</code>, <code>fsAttributeOld</code> ;</li>
	<li><code>rclItem</code> : le rectangle de l'article, en +24 ;</li>
	<li><code>idItem</code> : le rang de l'article, en +40 ;</li>
	<li><code>hItem</code> : la valeur de <code>LM_SETITEMHANDLE</code>, en +44.</li>
</ul>

Le propriétaire répond de l'une de deux façons :
<ul>
	<li><b>TRUE</b> : il a tout dessiné, comme dans OS/2 ;</li>
	<li><b>FALSE</b> : PMWIN écrit le texte de l'article. Si le propriétaire a avancé <code>rclItem.xLeft</code>, le texte commence à cette position. C'est un ajout d'OS2-Zero : il permet de mettre une petite image devant le texte sans réécrire le texte soi-même. Un programme d'OS/2 qui retourne FALSE sans rien changer garde l'affichage d'avant.</li>
</ul>

Pour une liste déroulante, le même message vient pour les articles de la liste ouverte : la liste le passe au champ, qui le renvoie à son propriétaire avec son propre identificateur. Il vient aussi pour l'article montré dans le champ (<code>fsState</code> à 0). Les valeurs de <code>LM_SETITEMHANDLE</code> sont recopiées dans la liste ouverte. Une liste déroulante <code>CBS_OWNERDRAW</code> n'a pas de curseur de saisie ; un cadre pointillé y montre le focus. Avec <code>PMMODE=TEXTE</code>, les listes gardent l'affichage en caractères, sans <code>WM_DRAWITEM</code>. Premier usage : les drapeaux des pays du carnet « Pays - Paramètres » (voir [Workplace Shell](Workplace-Shell#carnet--pays---paramètres-)).

## Neuf pages de codes de plus (turc, grec, hébreu, balte, ukrainien, kazakh, ourdou) (nouveau)

Pour les [trente-deux nouvelles langues](Installation#trente-deux-nouvelles-langues-nouveau), PMWIN.DLL et PMGPI.DLL dessinent neuf pages à un octet de plus : **857** (turc), **869** (grec), **862** (hébreu), **874** (thaï), **921** (balte : lituanien), **1125** (ukrainien), **1048** (kazakh), **1258** (vietnamien) et **1006** (ourdou). Leurs caractères 80h-FFh sont les pages 4 à 12 du tableau `SbFontL` (glyphes de 8 x 16 de GNU Unifont, mis en gras comme pour la page 852), écrits par [TOOLS/MKSBCS.PY](https://github.com/gladir/OS2-0/blob/main/TOOLS/MKSBCS.PY) ; le tableau `SbNewMap` prend dans la police du système (page 437) tout caractère qui y existe déjà, pour que le texte garde l'allure de la police VGA. `WinSetCp(hmq, 857)`... et `GpiSetCp(hps, 857)`... acceptent ces pages ; les polices de la bulgare (866) et des langues d'Europe centrale (852 : croate, hongrois, polonais, slovaque, slovène, tchèque) existaient déjà.

<ul>
	<li><b>Hébreu (862) et ourdou (1006)</b> : comme l'arabe en page 864, le texte arrive en <b>ordre visuel</b> (préparé par [TOOLS/MKLANGS.PY](https://github.com/gladir/OS2-0/blob/main/TOOLS/MKLANGS.PY) : paragraphe de droite à gauche, suites latines et chiffres gardés dans leur ordre, parenthèses retournées) ; la page 1006 contient les formes de présentation de l'ourdou (isolée, initiale, médiane, finale), choisies par MKLANGS. PM n'a pas d'algorithme bidirectionnel.</li>
	<li><b>Thaï (874)</b> : les voyelles hautes et basses et les tons (octets D1h, D4h-DAh, E7h-EEh, tableau `SbZwMap`) n'ont pas de largeur : ils sont posés sur la cellule de la lettre précédente, par PMWIN comme par PMGPI.</li>
	<li><b>Vietnamien (1258)</b> : une lettre suivie d'un ton (octets CCh, D2h, DEh, ECh, F2h) est dessinée d'un seul glyphe précomposé (tableaux `VnKey` et `VnFontL`, 112 glyphes) ; sans glyphe, le ton est posé sur la lettre. PMGPI pose toujours le ton sur la lettre.</li>
</ul>

## Écritures de l'Inde, thaï et vietnamien (nouveau)

Les neuf écritures de l'Inde utilisent les pages **ISCII** (numérotées comme dans Windows) : 57002 devanagari (hindi, marathi), 57003 bengali, 57004 tamoul, 57005 télougou, 57007 odia, 57008 kannada, 57009 malayalam, 57010 gujarati, 57011 gurmukhi (pendjabi). Les octets A1h-FAh y ont la même disposition pour toutes les écritures (voyelles, consonnes, signes des voyelles, virama E8h, nukta E9h, danda EAh, chiffres) ; OS2-Zero ajoute dans les octets 80h-86h, libres dans ISCII-91, les lettres qui manquent à la norme (tippi, addak et rra du gurmukhi, chillus du malayalam, khanda ta du bengali, wa de l'odia, marques de longueur...). Un ZWJ ou un ZWNJ après un virama devient E9h ou E8h, comme le prévoit ISCII.

La nouvelle bibliothèque **ISCII.DLL** ([DLL/ISCII.PAS](https://github.com/gladir/OS2-0/blob/main/DLL/ISCII.PAS), écrite par l'outil hôte [TOOLS/MKISCII.PY](https://github.com/gladir/OS2-0/blob/main/TOOLS/MKISCII.PY)) contient 689 glyphes de 16 x 16 de GNU Unifont et la classe de chaque octet de chaque écriture. Elle exporte trois fonctions : `IsciiGlyph` (ordinal 1 : glyphe d'un code), `IsciiTable` (ordinal 2 : classes des 256 octets d'une écriture : lettre, signe posé, signe avant ou après dans sa cellule, voyelle placée avant la première consonne, voyelle en deux parties, virama, nukta) et `IsciiScript` (ordinal 3 : écriture d'une page de codes). PMWIN la charge à la première utilisation d'une page ISCII, comme les DLL des caractères à double octet.

PMWIN met ces textes en forme en les dessinant (procédures `Cx*` et `Ix*`) : `CxLay` range chaque glyphe (position en pels, sorte, code, soulignement de la mnémonique) et donne la largeur après chaque octet ; `GText`, `TextPS`, `WinDrawText`, `GTextW`, `VisLen` et `CutLine` passent par là quand la page de la file de messages est le thaï, le vietnamien ou une page ISCII (écran graphique). Une lettre ISCII occupe deux cellules ; les signes posés n'ont pas de largeur ; la voyelle i (et e, ai des écritures du sud et de l'est) est dessinée avant la première consonne du groupe ; les voyelles en deux parties (ো, ொ...) sont coupées de part et d'autre. `CxCut` coupe une ligne sans séparer une consonne de ses signes, de préférence à un espace ; en thaï, jamais avant une voyelle ou un ton posé, ni après une voyelle écrite avant sa consonne (E0h-E4h).

Deux fonctions de plus dans PMWIN (nouveau), pour un programme qui coupe lui-même ses textes : <b>WinCxWidth</b>(cp, pszPascal) (ordinal 1013) rend la largeur en pels d'une chaîne Pascal dans la page cp (0 : celle de la file), et <b>WinCxCut</b>(cp, pszPascal, cellules, pSuivant) (ordinal 1014) le nombre d'octets de la première ligne d'au plus « cellules » cellules et le début de la suivante ; toutes deux rendent -1 pour une page simple (un octet par cellule). Le bureau s'en sert pour couper et centrer les libellés de ses icônes en thaï, en vietnamien et dans les langues de l'Inde (avant, un libellé thaï pouvait commencer sa seconde ligne par une voyelle posée).

Ce qui manque (mise en forme minimale) : pas de ligatures ni de conjointes (le virama reste visible : क्ष s'écrit « क् ष »), pas de reph remonté, pas d'ajustement des voyelles en deux parties ni des signes empilés ; quelques espaces apparaissent dans un groupe. En thaï, pas de coupure des mots par dictionnaire ni de remontée d'un ton au-dessus d'une voyelle haute. PMGPI dessine le thaï et le vietnamien en posant les signes sans largeur sur la lettre précédente (sans les glyphes précomposés du vietnamien, que seul PMWIN utilise), mais pas encore la mise en forme ISCII.

<img width="640" height="480" alt="OS2-Zero : installation en hindi (ISCII 57002, mise en forme par PMWIN)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/INSTALL_HI.png" />
<img width="640" height="480" alt="OS2-Zero : bureau en thaï (page 874)" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BUREAU_TH.png" />
<img width="640" height="480" alt="OS2-Zero : bureau en hindi" src="https://raw.githubusercontent.com/gladir/OS2-0/main/IMAGE/BUREAU_HI.png" />
