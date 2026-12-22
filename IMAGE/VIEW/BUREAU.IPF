.* Aide du bureau OS2-Zero : source IPF de BUREAU.INF, le livre ouvert par
.* le bouton Aide (?) du LaunchPad, la touche F1 sur le bureau, l'article
.* Aide du menu du bureau et l'objet Aide du bureau du dossier Systeme
.* OS2-Zero. Compile par TOOLS/IPFC.PAS (KERNEL/BUILD.sh, BUILD.BAT).
.* Accents ecrits en symboles IPF (&ea. = e aigu, &eg. = e grave...).
.* Les images (:artwork.) sont des captures reelles d'OS2-Zero, en BMP de
.* 16 couleurs, rangees dans IMAGE/VIEW/BUREAU/ ; les cercles rouges
.* numerotes renvoient aux listes numerotees qui les suivent.
:userdoc.
:title.Aide du bureau OS2-Zero

:h1 res=1 id=BIENVENUE.Bienvenue
:i1.bureau
:i1.Workplace Shell
:p.Le :hp2.bureau:ehp2. (Workplace Shell) est l'&ea.cran qui appara&ic.t
au d&ea.marrage d'OS2-Zero. Tout s'y fait avec des :hp2.objets:ehp2. &colon.
chaque ic&oc.ne repr&ea.sente un dossier, un programme, un lecteur, un
fichier ou un outil. On ouvre un objet par un double clic, on le
d&ea.place en le glissant, et le bouton 2 de la souris (le bouton droit)
affiche tout ce qu'on peut en faire.
:artwork name='BUREAU/BUREAU.BMP' align=center.
:ol compact.
:li.:hp2.Syst&eg.me OS2-Zero:ehp2. &colon. le dossier des outils du
syst&eg.me (configuration, informations, gestionnaire des t&ac.ches,
sessions DOS, virtualisation...).
:li.:hp2.Lecteurs:ehp2. &colon. une ic&oc.ne par unit&ea. (disquette,
disque dur, CD-ROM, disques r&ea.seau).
:li.:hp2.Invite de commandes OS/2:ehp2. &colon. la ligne de commande
CMD.EXE en plein &ea.cran (Fen&ec.tre OS/2, &ag. c&oc.t&ea., l'ouvre
dans une fen&ec.tre du bureau).
:li.:hp2.Broyeur:ehp2. &colon. d&ea.posez-y un objet pour le supprimer.
:li.:hp2.Arr&ec.t:ehp2. &colon. ferme les fen&ec.tres et &ea.teint
l'ordinateur.
:li.:hp2.Dossiers d'applications:ehp2. &colon. Productivit&ea.,
Technologie, Jeux, Outils r&ea.seau, Multim&ea.dia, Outils IA, Loisirs,
Urgence, Developer Kit et Science.
:li.Le :hp2.LaunchPad:ehp2., petits boutons &colon. Verrouiller,
Rechercher, Arr&ec.t, Liste des fen&ec.tres.
:li.Le :hp2.LaunchPad:ehp2., grands boutons &colon. Lecteur C&colon.,
Invite OS/2, Aide et Imprimante, chacun avec son tiroir.
:eol.
:p.:hp7.Pour commencer:ehp7.
:ul compact.
:li.:link reftype=hd refid=SOURIS.Utiliser la souris:elink.
:li.:link reftype=hd refid=CLAVIER.Utiliser le clavier:elink.
:li.:link reftype=hd refid=OBJETS.Les objets du bureau:elink.
:li.:link reftype=hd refid=FENETRES.Les fen&ec.tres:elink.
:li.:link reftype=hd refid=LAUNCHPAD.Le LaunchPad:elink.
:li.:link reftype=hd refid=LANCER.Lancer un programme:elink.
:li.:link reftype=hd refid=ARRET.Arr&ec.ter l'ordinateur:elink.
:eul.
:note.Dans VIEW, la table des mati&eg.res est &ag. gauche&semi. l'Index
(menu Options ou Ctrl+I) liste les mots importants de ce livre et
Rechercher (menu Services ou Ctrl+S) trouve un mot dans tous les sujets.
&Ea.chap revient au sujet pr&ea.c&ea.dent.

.* ------------------------------------------------------------------
:h1 res=10 id=PREMIERS.Premiers pas
:i1.premiers pas
:p.Ces deux sujets d&ea.crivent les gestes de base, qui sont les
m&ec.mes partout dans OS2-Zero &colon. sur le bureau, dans les dossiers
et dans les applications.
:ul compact.
:li.:link reftype=hd refid=SOURIS.Utiliser la souris:elink.
:li.:link reftype=hd refid=CLAVIER.Utiliser le clavier:elink.
:eul.

:h2 res=11 id=SOURIS.Utiliser la souris
:i1.souris
:i1.double clic
:i1.bouton 2
:p.OS2-Zero suit les conventions d'OS/2 &colon. le :hp2.bouton 1:ehp2.
(le bouton gauche) choisit et ouvre, le :hp2.bouton 2:ehp2. (le bouton
droit) affiche les menus et d&ea.place les objets.
:table cols='18 30'.
:row.
:c.Geste
:c.Effet
:row.
:c.Clic
:c.choisit un objet (son nom passe en bleu)
:row.
:c.Ctrl+clic
:c.ajoute l'objet au choix, ou l'en retire
:row.
:c.Double clic
:c.ouvre l'objet (dossier, programme, document)
:row.
:c.Clic du bouton 2
:c.menu contextuel de l'objet ou du fond
:row.
:c.Glisser (bouton 2)
:c.d&ea.place ou copie l'objet
:row.
:c.Glisser un bord
:c.change la taille d'une fen&ec.tre
:etable.
:p.Un glisser ne commence qu'au-del&ag. de 10 points &colon. un double
clic un peu tremblant ne d&ea.place rien. La souris immobile sur un
bouton du LaunchPad affiche son nom.
:p.Voir aussi &colon. :link reftype=hd refid=GLISSER.Glisser-d&ea.poser:elink.,
:link reftype=hd refid=PERSO.Souris - Param&eg.tres:elink..

:h2 res=12 id=CLAVIER.Utiliser le clavier
:i1.clavier
:i1.raccourcis clavier
:i1.touches
:p.Tout le bureau s'utilise aussi sans souris. Les touches suivantes
agissent sur le bureau et dans les dossiers &colon.
:table cols='16 32'.
:row.
:c.Touche
:c.Effet
:row.
:c.Fl&eg.ches
:c.choisissent l'objet voisin
:row.
:c.D&ea.but, Fin
:c.premier ou dernier objet
:row.
:c.Lettre
:c.objet suivant qui commence par cette lettre
:row.
:c.Entr&ea.e
:c.ouvre l'objet choisi
:row.
:c.Maj+F10
:c.menu contextuel de l'objet choisi
:row.
:c.F1
:c.ce livre d'aide
:row.
:c.F2
:c.renommer l'objet choisi
:row.
:c.F5
:c.actualiser le dossier
:row.
:c.Suppr
:c.supprimer (apr&eg.s confirmation)
:row.
:c.Retour arri&eg.re
:c.dossier parent
:row.
:c.Ctrl+A
:c.s&ea.lectionner tout
:row.
:c.Ctrl+X, Ctrl+C
:c.couper, copier
:row.
:c.Ctrl+V
:c.coller
:etable.
:p.Touches de toutes les fen&ec.tres et du syst&eg.me &colon.
:table cols='16 32'.
:row.
:c.Touche
:c.Effet
:row.
:c.Alt+F4
:c.ferme la fen&ec.tre (sur le bureau &colon. Arr&ec.t)
:row.
:c.F10
:c.active la barre de menus
:row.
:c.Alt+F9, Alt+F10
:c.r&ea.duire, agrandir la fen&ec.tre
:row.
:c.Alt+F5
:c.restaurer la taille d'origine
:row.
:c.Tab, Maj+Tab
:c.champ suivant ou pr&ea.c&ea.dent
:row.
:c.Ctrl+&Ea.chap
:c.Liste des fen&ec.tres
:row.
:c.Alt+&Ea.chap
:c.session suivante (plein &ea.cran)
:row.
:c.Ctrl+Alt+Suppr
:c.bo&ic.te S&ea.curit&ea. d'OS/2
:etable.

.* ------------------------------------------------------------------
:h1 res=20 id=OBJETS.Les objets du bureau
:i1.objets
:i1.ic&oc.nes
:p.Un :hp2.objet:ehp2. est tout ce qui a une ic&oc.ne. Il y en a de
plusieurs sortes &colon.
:dl tsize=18 break=fit.
:dt.:hp2.Dossiers:ehp2.
:dd.contiennent d'autres objets (ic&oc.ne jaune). Voir
:link reftype=hd refid=DOSSIERS.Les dossiers du bureau:elink..
:dt.:hp2.Programmes:ehp2.
:dd.ouvrir un programme le lance (fichiers .EXE, .COM, .CMD, .BAT).
:dt.:hp2.Fichiers de donn&ea.es:ehp2.
:dd.documents&semi. les ouvrir lance le programme associ&ea. &ag.
leur extension (Bloc-notes pour .TXT, Paint pour .BMP, Navigateur Web
pour .HTML, WorDium, Excelsior...).
:dt.:hp2.Lecteurs:ehp2.
:dd.une unit&ea. de disque&semi. l'ouvrir montre son r&ea.pertoire racine.
:dt.:hp2.Raccourcis:ehp2.
:dd.renvoient &ag. un autre objet (&ea.tiquette en couleur). Voir
:link reftype=hd refid=RACCOURCIS.Les raccourcis:elink..
:dt.:hp2.Outils:ehp2.
:dd.Broyeur, Arr&ec.t, Liste des fen&ec.tres, Mod&eg.les.
:edl.
:p.Les ic&oc.nes du bureau se placent o&ug. l'on veut &colon. glissez-les
avec le bouton 2. Leur position est gard&ea.e d'un d&ea.marrage &ag.
l'autre (fichier OS2.INI). Le menu du fond, :hp2.R&ea.organiser:ehp2.,
les remet en colonnes.
:p.Les fichiers pos&ea.s dans le r&ea.pertoire C&colon.\DESKTOP
apparaissent aussi sur le bureau.

:h2 res=21 id=DOSSIERS.Les dossiers
:i1.dossiers
:i1.Syst&eg.me OS2-Zero
:i1.Productivit&ea.
:i1.Jeux
:i1.Developer Kit
:p.Les programmes d'OS2-Zero sont rang&ea.s par th&eg.me dans des
dossiers pos&ea.s sur le bureau &colon.
:table cols='16 34'.
:row.
:c.Dossier
:c.Contenu
:row.
:c.Syst&eg.me OS2-Zero
:c.invite de commandes, lecteurs, configuration, informations, gestionnaire des t&ac.ches, sessions DOS et Windows, &ea.mulateurs, aide, arr&ec.t
:row.
:c.Productivit&ea.
:c.traitement de texte, tableur, courrier, calendrier, calculatrice, projets...
:row.
:c.Technologie
:c.outils techniques et &ea.lectroniques
:row.
:c.Jeux
:c.jeux de cartes, de plateau, de r&ea.flexion, d'arcade et de sport
:row.
:c.Outils r&ea.seau
:c.serveurs Web, SSH et Bureau &ag. distance, clients r&ea.seau
:row.
:c.Multim&ea.dia
:c.son, musique, vid&ea.o, images, t&ea.l&ea.vision
:row.
:c.Outils IA
:c.outils d'intelligence artificielle
:row.
:c.Loisirs
:c.cuisine, mariage, cr&ea.ations, passe-temps
:row.
:c.Urgence
:c.outils de mesure et de premiers secours
:row.
:c.Developer Kit
:c.compilateurs et environnements de d&ea.veloppement
:row.
:c.Science
:c.math&ea.matiques, cartographie, sciences
:etable.
:p.Un dossier d&ea.j&ag. ouvert est ramen&ea. devant au lieu d'&ec.tre
rouvert. Dans un dossier, :hp2.Retour arri&eg.re:ehp2. revient au dossier
parent.
:p.Voir aussi &colon. :link reftype=hd refid=FENETRES.Les fen&ec.tres:elink..

:h2 res=22 id=LECTEURS.Lecteurs, fichiers
:i1.Lecteurs
:i1.fichiers
:i1.unit&ea.s
:i1.CD-ROM
:p.Le dossier :hp2.Lecteurs:ehp2. montre une ic&oc.ne par unit&ea. &colon.
A&colon. (disquette), C&colon. (le disque o&ug. OS2-Zero est install&ea.,
ou le CD-ROM quand le syst&eg.me d&ea.marre du CD), D&colon. et les
suivantes (autres partitions, CD-ROM, disques r&ea.seau ou partag&ea.s).
:artwork name='BUREAU/LECTEURS.BMP' align=center.
:p.Ouvrir un lecteur montre ses r&ea.pertoires et ses fichiers dans un
dossier. Pour travailler sur les fichiers comme dans un gestionnaire de
fichiers (arborescence &ag. gauche, d&ea.tails, copie entre deux
volets), utilisez l':hp2.Explorateur OS2-Zero:ehp2. (menu du bureau,
ou :hp1.Ouvrir dans l'Explorateur:ehp1. dans le menu d'un dossier).

:h2 res=23 id=MODELES.Les mod&eg.les
:i1.Mod&eg.les
:i1.nouveau dossier
:p.Le dossier :hp2.Mod&eg.les:ehp2. cr&ea.e de nouveaux objets &colon.
ouvrez un mod&eg.le, ou glissez-le sur un dossier, et un nouvel objet est
cr&ea.&ea. (un num&ea.ro est ajout&ea. si le nom existe d&ea.j&ag.).
:artwork name='BUREAU/MODELES.BMP' align=center.
:ul compact.
:li.:hp2.Dossier:ehp2. &colon. un nouveau dossier.
:li.:hp2.Fichier de donn&ea.es:ehp2. &colon. un fichier texte vide.
:li.:hp2.Fichier de commandes:ehp2. &colon. un fichier .CMD.
:eul.
:p.Le sous-menu :hp2.Nouveau:ehp2. du menu contextuel fait la m&ec.me
chose plus vite. Voir :link reftype=hd refid=NOUVEAU.Le sous-menu
Nouveau:elink..

:h2 res=24 id=BROYEUR.Le Broyeur
:i1.Broyeur
:i1.supprimer
:p.Glissez un objet sur le :hp2.Broyeur:ehp2. pour le supprimer. Une
confirmation est demand&ea.e d'abord. On peut aussi choisir l'objet et
appuyer sur :hp2.Suppr:ehp2., ou choisir :hp1.Supprimer...:ehp1. dans
son menu contextuel.
:warning.Un fichier supprim&ea. ne va pas dans une corbeille &colon. il
est effac&ea. du disque.
:ewarning.
:p.Les objets du syst&eg.me (dossiers du bureau, programmes du syst&eg.me)
ne peuvent pas &ec.tre supprim&ea.s. Supprimer un raccourci ne supprime
que le raccourci.

.* ------------------------------------------------------------------
:h1 res=30 id=MENUS.Les menus contextuels
:i1.menus contextuels
:i1.bouton droit
:p.Chaque objet, et le fond du bureau ou d'un dossier, a un :hp2.menu
contextuel:ehp2. &colon. cliquez dessus avec le bouton 2, ou choisissez-le
et appuyez sur Maj+F10. Ce menu montre tout ce qu'on peut faire &ag.
cet endroit&semi. les articles qui ne s'appliquent pas sont gris&ea.s.
:ul compact.
:li.:link reftype=hd refid=MENUBUR.Le menu du bureau:elink.
:li.:link reftype=hd refid=NOUVEAU.Le sous-menu Nouveau:elink.
:li.:link reftype=hd refid=MENUOBJ.Le menu d'un objet:elink.
:eul.

:h2 res=31 id=MENUBUR.Le menu du bureau
:i1.menu du bureau
:i1.Trier
:i1.R&ea.organiser
:p.Cliquez avec le bouton 2 sur une partie vide du bureau.
:artwork name='BUREAU/MENUBUR.BMP' align=center.
:dl tsize=20 break=fit.
:dt.Nouveau
:dd.cr&ea.e un dossier ou un document vide.
:dt.Coller, Coller le raccourci
:dd.d&ea.pose les objets copi&ea.s ou coup&ea.s.
:dt.S&ea.lectionner tout
:dd.choisit tous les objets.
:dt.Actualiser (F5)
:dd.relit le contenu.
:dt.R&ea.organiser
:dd.remet les ic&oc.nes en colonnes.
:dt.Trier
:dd.Non tri&ea., Par ordre alphab&ea.tique ou Par cat&ea.gorie (dossiers
d'abord, puis programmes, documents par type, raccourcis).
:dt.Liste des fen&ec.tres
:dd.voir :link reftype=hd refid=LISTEFEN.La liste des fen&ec.tres:elink..
:dt.Gestionnaire des t&ac.ches
:dd.programmes en cours, m&ea.moire, processeur&semi. permet d'arr&ec.ter
un programme qui ne r&ea.pond plus.
:dt.Explorateur OS2-Zero
:dd.le gestionnaire de fichiers.
:dt.Navigateur Web
:dd.pages Web et documents HTML.
:dt.Informations syst&eg.me
:dd.processeur, m&ea.moire, disques, affichage, pilotes, r&ea.seau.
:dt.Param&eg.tres du syst&eg.me
:dd.voir :link reftype=hd refid=PARAM.Syst&eg.me - Param&eg.tres:elink..
:dt.Arri&eg.re-plan du bureau
:dd.couleur ou image du fond.
:dt.Aide
:dd.ce livre.
:dt.Arr&ec.t
:dd.voir :link reftype=hd refid=ARRET.Arr&ec.ter l'ordinateur:elink..
:edl.

:h2 res=32 id=NOUVEAU.Le menu Nouveau
:i1.Nouveau
:i1.document texte
:i1.image bitmap
:p.Le sous-menu :hp2.Nouveau:ehp2. du bureau et des dossiers cr&ea.e un
objet &ag. l'endroit o&ug. on a cliqu&ea. &colon.
:artwork name='BUREAU/NOUVEAU.BMP' align=center.
:ul compact.
:li.:hp2.Dossier:ehp2. &colon. &laquo. Nouveau dossier &raquo..
:li.:hp2.Document texte:ehp2. &colon. un fichier .TXT ouvert par le
Bloc-notes.
:li.:hp2.Image bitmap:ehp2. &colon. une image .BMP blanche ouverte par
Paint.
:li.:hp2.Document HTML:ehp2. &colon. une page .HTML ouverte par le
Navigateur Web.
:li.:hp2.Fichier de commandes:ehp2. &colon. un fichier .CMD.
:eul.
:p.Donnez-lui tout de suite un nom parlant avec :hp2.F2:ehp2.
(Renommer).

:h2 res=33 id=MENUOBJ.Le menu d'un objet
:i1.menu d'un objet
:i1.Ouvrir
:i1.Propri&ea.t&ea.s
:p.Cliquez avec le bouton 2 sur une ic&oc.ne.
:artwork name='BUREAU/MENUOBJ.BMP' align=center.
:dl tsize=20 break=fit.
:dt.Ouvrir
:dd.ouvre l'objet, ou tous les objets choisis.
:dt.Ouvrir dans l'Explorateur
:dd.(dossier) l'Explorateur OS2-Zero sur ce dossier.
:dt.Modifier
:dd.(fichier de commandes, page HTML, texte) l'ouvre dans le Bloc-notes.
:dt.Couper, Copier
:dd.voir :link reftype=hd refid=COPIER.Couper, copier et coller:elink..
:dt.Cr&ea.er un raccourci
:dd.voir :link reftype=hd refid=RACCOURCIS.Les raccourcis:elink..
:dt.Supprimer... (Suppr)
:dd.supprime l'objet apr&eg.s confirmation.
:dt.Renommer... (F2)
:dd.change le nom du fichier ou du dossier.
:dt.Propri&ea.t&ea.s
:dd.type, emplacement, taille, dates et attributs&semi. pour un
programme, carnet &ag. trois onglets (Programme, Session, G&ea.n&ea.ral)
o&ug. l'on r&eg.gle les param&eg.tres, le r&ea.pertoire de travail et le
genre de session.
:edl.

.* ------------------------------------------------------------------
:h1 res=40 id=TRAVAIL.Copier et d&ea.placer
:i1.travailler avec les objets
:p.Les sujets suivants expliquent comment choisir, copier, d&ea.placer,
renommer et supprimer des objets.
:ul compact.
:li.:link reftype=hd refid=CHOIX.Choisir plusieurs objets:elink.
:li.:link reftype=hd refid=COPIER.Couper, copier et coller:elink.
:li.:link reftype=hd refid=GLISSER.Glisser-d&ea.poser:elink.
:li.:link reftype=hd refid=RACCOURCIS.Les raccourcis:elink.
:li.:link reftype=hd refid=RENOMMER.Renommer et propri&ea.t&ea.s:elink.
:eul.

:h2 res=41 id=CHOIX.Choisir des objets
:i1.s&ea.lection
:i1.choisir
:ul.
:li.Cliquez sur un objet pour le choisir.
:li.Ctrl+clic ajoute un objet au choix, ou l'en retire.
:li.Ctrl+A (ou :hp1.S&ea.lectionner tout:ehp1.) choisit tous les objets
du bureau ou du dossier&semi. dans un dossier, :hp1.Inverser la
s&ea.lection:ehp1. choisit les autres.
:eul.
:p.Ouvrir, Couper, Copier, Supprimer et Propri&ea.t&ea.s agissent alors
sur tous les objets choisis (une seule confirmation pour une
suppression).

:h2 res=42 id=COPIER.Copier et coller
:i1.copier
:i1.couper
:i1.coller
:i1.presse-papiers
:ol.
:li.Choisissez un ou plusieurs objets.
:li.Appuyez sur :hp2.Ctrl+C:ehp2. (copier) ou :hp2.Ctrl+X:ehp2. (couper),
ou utilisez le menu contextuel.
:li.Ouvrez le dossier de destination (ou cliquez sur le bureau) et
appuyez sur :hp2.Ctrl+V:ehp2.. Coller sur l'ic&oc.ne d'un dossier colle
dans ce dossier.
:eol.
:p.Couper d&ea.place les fichiers&semi. copier les duplique. Coller dans le
m&ec.me dossier cr&ea.e &laquo. Copie de ... &raquo.. Avant de remplacer
un objet du m&ec.me nom, OS2-Zero demande confirmation.
:p.Le presse-papiers est partag&ea. avec l'Explorateur OS2-Zero &colon.
copiez sur le bureau et collez dans l'Explorateur, ou l'inverse.
:p.Un programme du syst&eg.me (un jeu, Fen&ec.tre OS/2...) se copie mais
ne se coupe pas &colon. le coller cr&ea.e un raccourci.

:h2 res=43 id=GLISSER.Glisser-d&ea.poser
:i1.glisser-d&ea.poser
:i1.d&ea.placer
:p.Pour d&ea.placer un objet, appuyez sur le :hp2.bouton 2:ehp2. de la
souris sur son ic&oc.ne, gardez-le enfonc&ea., amenez l'ic&oc.ne &ag.
l'endroit voulu et rel&ac.chez le bouton. (Dans un dossier, le bouton 1
fonctionne aussi.)
:table cols='22 26'.
:row.
:c.D&ea.poser sur...
:c.Effet
:row.
:c.un dossier ou sa fen&ec.tre
:c.d&ea.place l'objet dans ce dossier
:row.
:c.une autre unit&ea.
:c.copie l'objet
:row.
:c.le Broyeur
:c.supprime l'objet (confirmation)
:row.
:c.le LaunchPad
:c.ajoute l'objet au LaunchPad
:row.
:c.un vide du bureau
:c.change la place de l'ic&oc.ne
:etable.
:p.Touches pendant le glisser &colon. :hp2.Ctrl:ehp2. copie au lieu de
d&ea.placer&semi. :hp2.Ctrl+Maj:ehp2. cr&ea.e un raccourci.

:h2 res=44 id=RACCOURCIS.Les raccourcis
:i1.raccourcis
:i1.shadow
:p.Un :hp2.raccourci:ehp2. (shadow d'OS/2) est une copie l&eg.g&eg.re
d'une ic&oc.ne qui ouvre l'objet d'origine. Son &ea.tiquette est en
couleur. Pour en cr&ea.er un &colon.
:ul compact.
:li.menu contextuel de l'objet, :hp1.Cr&ea.er un raccourci:ehp1.&semi.
:li.ou glisser l'objet en tenant :hp2.Ctrl+Maj:ehp2.&semi.
:li.ou Copier, puis :hp1.Coller le raccourci:ehp1..
:eul.
:p.Mettez sur le bureau un raccourci vers les programmes que vous
utilisez le plus. Supprimer un raccourci ne supprime pas l'objet
d'origine.

:h2 res=45 id=RENOMMER.Nom et propri&ea.t&ea.s
:i1.renommer
:i1.propri&ea.t&ea.s
:p.:hp2.Renommer (F2):ehp2. ouvre une bo&ic.te o&ug. le nom sans
l'extension est d&ea.j&ag. choisi &colon. tapez le nouveau nom et
appuyez sur Entr&ea.e.
:p.:hp2.Propri&ea.t&ea.s:ehp2. montre le type, l'emplacement, la taille,
le contenu (pour un dossier), les dates de cr&ea.ation, de modification
et de dernier acc&eg.s, et les attributs (lecture seule, cach&ea.,
syst&eg.me, archive) qu'on peut modifier.

.* ------------------------------------------------------------------
:h1 res=50 id=FENETRES.Les fen&ec.tres
:i1.fen&ec.tres
:i1.barre de titre
:i1.menu syst&eg.me
:p.Chaque dossier et chaque programme s'ouvre dans une
:hp2.fen&ec.tre:ehp2.. Toutes les fen&ec.tres ont les m&ec.mes
&ea.l&ea.ments &colon.
:artwork name='BUREAU/FENETRE.BMP' align=center.
:ol compact.
:li.:hp2.Menu syst&eg.me:ehp2. &colon. Restaurer, D&ea.placer, Taille,
R&ea.duire, Agrandir, Fermer (double clic &colon. fermer).
:li.:hp2.Barre de titre:ehp2. &colon. glissez-la pour d&ea.placer la
fen&ec.tre&semi. elle est bleue quand la fen&ec.tre est active.
:li.:hp2.R&ea.duire:ehp2. &colon. cache la fen&ec.tre (la Liste des
fen&ec.tres la ram&eg.ne).
:li.:hp2.Agrandir:ehp2. &colon. la fen&ec.tre occupe tout l'&ea.cran&semi.
un second clic la remet &ag. sa taille.
:li.:hp2.Barre de d&ea.filement:ehp2. &colon. montre le reste du contenu.
:li.:hp2.Bord:ehp2. &colon. glissez un bord ou un coin pour changer la
taille (le pointeur devient une double fl&eg.che).
:li.Objet choisi (nom sur fond bleu).
:eol.
:p.Cliquez dans une fen&ec.tre pour l'amener devant. Alt+F4 la ferme.
:ul compact.
:li.:link reftype=hd refid=LISTEFEN.La liste des fen&ec.tres:elink.
:eul.

:h2 res=51 id=LISTEFEN.Liste des fen&ec.tres
:i1.Liste des fen&ec.tres
:i1.Ctrl+&Ea.chap
:i1.changer de programme
:p.La :hp2.Liste des fen&ec.tres:ehp2. montre toutes les fen&ec.tres et
toutes les sessions en cours. Elle s'ouvre par :hp2.Ctrl+&Ea.chap:ehp2.
(m&ec.me depuis un programme en plein &ea.cran), par l'objet Liste des
fen&ec.tres du bureau ou par le petit bouton du LaunchPad.
:artwork name='BUREAU/LISTEFEN.BMP' align=center.
:p.Double-cliquez sur une ligne (ou choisissez-la et appuyez sur
Entr&ea.e) pour y passer. &Ea.chap ferme la liste.

.* ------------------------------------------------------------------
:h1 res=60 id=LAUNCHPAD.Le LaunchPad
:i1.LaunchPad
:i1.barre de lancement
:p.Le :hp2.LaunchPad:ehp2. est la barre toujours visible en bas de
l'&ea.cran. Elle donne acc&eg.s en un clic aux actions et aux objets les
plus utilis&ea.s.
:artwork name='BUREAU/LAUNCHPD.BMP' align=center.
:ol compact.
:li.:hp2.Verrouiller:ehp2. &colon. cache l'&ea.cran jusqu'&ag. ce
qu'on le d&ea.verrouille (mot de passe facultatif).
:li.:hp2.Arr&ec.t:ehp2. &colon. arr&ec.te l'ordinateur.
:li.:hp2.Rechercher:ehp2. &colon. trouve des fichiers sur toutes les
unit&ea.s.
:li.:hp2.Liste des fen&ec.tres:ehp2..
:li.:hp2.Fl&eg.che de tiroir:ehp2. &colon. ouvre le tiroir du bouton.
:li.:hp2.Lecteur C&colon.:ehp2. (tiroir &colon. Lecteurs et les autres
unit&ea.s).
:li.:hp2.Invite de commandes OS/2:ehp2. (tiroir &colon. Syst&eg.me
OS2-Zero, Mod&eg.les).
:li.:hp2.Aide:ehp2. &colon. ce livre (tiroir &colon. Informations sur
le syst&eg.me).
:li.:hp2.Imprimante:ehp2. &colon. la file d'attente d'impression
(tiroir &colon. Imprimer un fichier...).
:eol.
:p.La souris immobile sur un bouton affiche son nom. Le LaunchPad se
d&ea.place en glissant son fond&semi. sa place est gard&ea.e.
:p.Au clavier &colon. quand la barre est active, les fl&eg.ches gauche et
droite passent d'un bouton &ag. l'autre, Entr&ea.e ou espace
l'ouvre, fl&eg.che haut ouvre le tiroir, &Ea.chap quitte la barre.

:h2 res=61 id=TIROIRS.Les tiroirs
:i1.tiroirs
:p.Cliquez sur la petite fl&eg.che au-dessus d'un grand bouton pour
ouvrir son :hp2.tiroir:ehp2. &colon. d'autres objets apparaissent
au-dessus. Cliquez de nouveau sur la fl&eg.che pour le refermer.
:artwork name='BUREAU/TIROIR.BMP' align=center.

:h2 res=62 id=RECHERCHE.Rechercher
:i1.rechercher
:i1.trouver un fichier
:p.Le bouton :hp2.Rechercher:ehp2. (la loupe) ouvre la fen&ec.tre
:hp2.Rechercher des objets:ehp2.. Tapez un nom ou un masque avec * et ?
(par exemple CALC* ou *.TXT) puis appuyez sur Entr&ea.e. Toutes les
unit&ea.s sont parcourues en arri&eg.re-plan&semi. double-cliquez sur un
r&ea.sultat pour l'ouvrir.
:artwork name='BUREAU/RECHERCH.BMP' align=center.

:h2 res=63 id=AJOUTER.Ajouter, retirer
:i1.LaunchPad, ajouter
:p.Pour ajouter un objet au LaunchPad, glissez-le du bureau ou d'un
dossier sur la barre (sur un grand bouton &colon. dans son tiroir).
:p.Le menu contextuel du LaunchPad (bouton 2) propose &colon.
:ul compact.
:li.Ajouter un programme ou un dossier...
:li.Retirer cet objet
:li.Mot de passe de verrouillage...
:li.Fermer le LaunchPad
:eul.

.* ------------------------------------------------------------------
:h1 res=70 id=LANCER.Lancer un programme
:i1.lancer un programme
:i1.sessions
:i1.programmes
:p.Double-cliquez sur l'objet du programme, dans un dossier du bureau ou
dans un lecteur. Selon son genre, le programme s'ouvre &colon.
:ul.
:li.dans une :hp2.fen&ec.tre du bureau:ehp2. (programmes de Presentation
Manager &colon. la plupart des applications)&semi.
:li.dans une :hp2.session plein &ea.cran:ehp2. (programmes en mode texte,
programmes DOS, jeux)&semi.
:li.dans une :hp2.Fen&ec.tre OS/2:ehp2. ou une :hp2.Fen&ec.tre DOS:ehp2.
(la ligne de commande dans une fen&ec.tre).
:eul.
:p.Le bureau continue de fonctionner pendant que le programme s'ex&ea.cute.
Quand un programme en mode texte se termine, OS2-Zero attend une touche
avant de revenir au bureau, pour qu'on puisse lire ce qu'il a affich&ea..

:h2 res=71 id=FENOS2.Fen&ec.tre OS/2
:i1.Fen&ec.tre OS/2
:i1.invite de commandes
:i1.CMD.EXE
:p.:hp2.Fen&ec.tre OS/2:ehp2. ouvre la ligne de commande CMD.EXE dans
une fen&ec.tre du bureau&semi. :hp2.Invite de commandes OS/2:ehp2.
l'ouvre en plein &ea.cran.
:artwork name='BUREAU/FENOS2.BMP' align=center.
:p.Tapez :hp2.HELP:ehp2. pour la liste des commandes, ou une commande
suivie de :hp2./?:ehp2. pour son aide. :hp2.EXIT:ehp2. ferme la session.
La :hp2.R&ea.f&ea.rence des commandes:ehp2. (VIEW CMDREF) d&ea.crit
chaque commande en d&ea.tail.

:h2 res=72 id=PLEINECRAN.Plein &ea.cran
:i1.plein &ea.cran
:i1.Alt+&Ea.chap
:i1.retour au bureau
:p.Un programme en plein &ea.cran occupe tout l'&ea.cran, mais le bureau
reste l&ag. &colon.
:ul compact.
:li.:hp2.Ctrl+&Ea.chap:ehp2. revient &ag. la Liste des fen&ec.tres du
bureau&semi.
:li.:hp2.Alt+&Ea.chap:ehp2. passe &ag. la session suivante.
:eul.
:p.Le programme continue de s'ex&ea.cuter&semi. revenez-y par la Liste
des fen&ec.tres.

:h2 res=73 id=DOSWIN.DOS et Windows
:i1.DOS
:i1.WIN-OS/2
:i1.Windows
:p.OS2-Zero ex&ea.cute aussi les programmes DOS (machine virtuelle
DOS), les programmes d'OS/2 1.x et 2.x, et les programmes Windows 3.1
dans WIN-OS/2. Les objets :hp1.Fen&ec.tre DOS:ehp1., :hp1.DOS plein
&ea.cran:ehp1. et :hp1.WIN-OS/2:ehp1. sont dans le dossier Syst&eg.me
OS2-Zero. Les param&eg.tres DOS d'un programme (m&ea.moire EMS, XMS,
DPMI...) se r&eg.glent dans ses :hp2.Propri&ea.t&ea.s:ehp2., onglet
Session, bouton Param&eg.tres DOS.

.* ------------------------------------------------------------------
:h1 res=80 id=PERSO.Personnaliser
:i1.personnaliser
:i1.Configuration du syst&eg.me
:p.Le dossier :hp2.Configuration du syst&eg.me:ehp2. (dans Syst&eg.me
OS2-Zero) contient les carnets de r&ea.glage &colon.
:artwork name='BUREAU/CONFIG.BMP' align=center.
:dl tsize=22 break=fit.
:dt.Syst&eg.me
:dd.r&ea.solution de l'&ea.cran, confirmations, titres, fen&ec.tres,
logo, langue, arri&eg.re-plan.
:dt.Souris
:dd.vitesse, double clic, boutons pour gaucher.
:dt.Clavier
:dd.disposition du clavier (23 pays, dessin des touches, aussit&oc.t
appliqu&ea.e et gard&ea.e dans CONFIG.SYS), d&ea.lai et vitesse de
r&ea.p&ea.tition.
:dt.Couleurs du bureau
:dd.couleurs des fen&ec.tres et du fond.
:dt.Langue
:dd.langue des menus et des messages (47 langues).
:dt.Gestionnaire de p&ea.riph&ea.riques
:dd.mat&ea.riel d&ea.tect&ea. et pilotes.
:dt.Pays
:dd.formats de la date, de l'heure, des nombres et de la monnaie.
:edl.

:h2 res=81 id=PARAM.Param&eg.tres syst&eg.me
:i1.Syst&eg.me - Param&eg.tres
:i1.r&ea.solution de l'&ea.cran
:i1.carnet
:p.Les r&ea.glages d'OS2-Zero sont pr&ea.sent&ea.s comme dans OS/2 &colon.
un :hp2.carnet:ehp2. &ag. reliure dont chaque onglet est une page.
:artwork name='BUREAU/PARAM.BMP' align=center.
:ol compact.
:li.:hp2.Onglets:ehp2. &colon. cliquez sur un onglet pour ouvrir sa page
(&Ea.cran, Confirmations, Titre, Fen&ec.tre, Entr&ea.e, Logo,
G&ea.n&ea.ral, Langue, Arri&eg.re-plan).
:li.Le contenu de la page (ici la liste des r&ea.solutions de
l'&ea.cran).
:li.:hp2.Appliquer:ehp2. enregistre les r&ea.glages, :hp2.Annuler:ehp2.
les oublie, :hp2.Par d&ea.faut:ehp2. remet ceux d'origine.
:li.La :hp2.reliure:ehp2. du carnet.
:eol.
:p.Pour changer la r&ea.solution &colon. choisissez-la dans la page
&Ea.cran, cliquez sur Appliquer, puis confirmez. Si l'image n'est pas
correcte, ne touchez &ag. rien &colon. l'ancien mode revient
apr&eg.s quelques secondes.
:p.L'arri&eg.re-plan (couleur unie ou image BMP en mode normal, mosa&ie.que
ou &ea.tir&ea.) se choisit aussi par :hp1.Arri&eg.re-plan du
bureau...:ehp1. dans le menu du bureau.

.* ------------------------------------------------------------------
:h1 res=90 id=ARRET.Arr&ec.ter l'ordinateur
:i1.Arr&ec.t
:i1.&ea.teindre
:i1.Ctrl+Alt+Suppr
:i1.verrouiller
:p.Avant d'&ea.teindre l'ordinateur, faites toujours un :hp2.Arr&ec.t:ehp2.
&colon. il ferme les programmes et &ea.crit sur le disque les fichiers
encore en m&ea.moire. Utilisez l'objet Arr&ec.t du bureau, le bouton
rouge du LaunchPad, l'article Arr&ec.t... du menu du bureau, ou Alt+F4
sur le bureau.
:artwork name='BUREAU/ARRET.BMP' align=center.
:p.Apr&eg.s :hp2.OK:ehp2., l'ordinateur est mis hors tension (ACPI). Sur
un ordinateur sans ACPI, un message indique qu'il peut &ec.tre
&ea.teint&semi. Ctrl+Alt+Suppr le red&ea.marre.
:p.:hp7.Ctrl+Alt+Suppr:ehp7.
:p.Sur le bureau, :hp2.Ctrl+Alt+Suppr:ehp2. ouvre la bo&ic.te
:hp2.S&ea.curit&ea. d'OS/2:ehp2. &colon. Verrouiller, Fermer la session,
Arr&ec.ter, Gestionnaire des t&ac.ches ou Annuler.

.* ------------------------------------------------------------------
:h1 res=100 id=DEPANNAGE.D&ea.pannage
:i1.d&ea.pannage
:i1.probl&eg.mes
:i1.SYS3175
:dl tsize=4 break=all.
:dt.:hp2.Un programme ne r&ea.pond plus:ehp2.
:dd.Ouvrez le :hp2.Gestionnaire des t&ac.ches:ehp2. (menu du bureau, ou
Ctrl+Alt+Suppr), choisissez le programme et cliquez sur Terminer.
:dt.:hp2.Une bo&ic.te SYS3175 appara&ic.t:ehp2.
:dd.Le programme s'est arr&ec.t&ea. sur une erreur (exception ou erreur
d'ex&ea.cution). La bo&ic.te indique le programme, la nature de l'erreur
et l'adresse&semi. notez-les pour signaler le d&ea.faut. Le reste du
syst&eg.me continue de fonctionner.
:dt.:hp2.Un programme en plein &ea.cran cache le bureau:ehp2.
:dd.Ctrl+&Ea.chap revient &ag. la Liste des fen&ec.tres.
:dt.:hp2.Une fen&ec.tre a disparu:ehp2.
:dd.Elle est peut-&ec.tre r&ea.duite ou cach&ea.e sous une autre&semi.
ouvrez la Liste des fen&ec.tres (Ctrl+&Ea.chap).
:dt.:hp2.Les ic&oc.nes sont en d&ea.sordre:ehp2.
:dd.Menu du bureau, R&ea.organiser, ou Trier.
:dt.:hp2.L'&ea.cran est illisible apr&eg.s un changement de
r&ea.solution:ehp2.
:dd.Attendez quelques secondes&semi. l'ancien mode revient tout seul si
on ne confirme pas.
:dt.:hp2.Un fichier n'est pas modifiable sur C&colon.:ehp2.
:dd.Au d&ea.marrage du CD-ROM, C&colon. est le CD &colon. enregistrez vos
fichiers sur D&colon. (disque virtuel) ou installez OS2-Zero sur le
disque dur.
:edl.

.* ------------------------------------------------------------------
:h1 res=110 id=PLUSAIDE.Pour en savoir plus
:i1.aide
:i1.VIEW
:i1.HELP
:p.OS2-Zero contient d'autres sources d'aide &colon.
:ul.
:li.:hp2.VIEW CMDREF:ehp2. &colon. la R&ea.f&ea.rence des commandes
(chaque commande de CMD.EXE et des utilitaires).
:li.:hp2.HELP:ehp2. dans une invite de commandes &colon. la liste des
commandes&semi. :hp2.commande /?:ehp2. &colon. l'aide d'une commande.
:li.Le menu :hp2.Aide:ehp2. de chaque application.
:li.:hp2.VIEW VIEW:ehp2. &colon. comment utiliser VIEW, le lecteur de
ce livre.
:li.Le fichier LISEZMOI.TXT du CD-ROM.
:li.Le wiki du projet &colon. https&colon.//github.com/gladir/OS2-0/wiki
:eul.

:h1 res=120 id=GLOSSAIRE.Glossaire
:i1.glossaire
:dl tsize=4 break=all.
:dt.:hp2.Bureau (Workplace Shell):ehp2.
:dd.l'&ea.cran principal d'OS2-Zero, fait d'objets (programme
PMSHELL.EXE).
:dt.:hp2.Carnet:ehp2.
:dd.fen&ec.tre de r&ea.glages &ag. onglets et &ag. reliure.
:dt.:hp2.Dossier:ehp2.
:dd.objet qui contient d'autres objets&semi. sur un disque, c'est un
r&ea.pertoire.
:dt.:hp2.LaunchPad:ehp2.
:dd.barre de boutons en bas de l'&ea.cran.
:dt.:hp2.Menu contextuel:ehp2.
:dd.menu ouvert par le bouton 2 de la souris ou Maj+F10.
:dt.:hp2.Objet:ehp2.
:dd.tout ce qui a une ic&oc.ne.
:dt.:hp2.Presentation Manager (PM):ehp2.
:dd.l'interface graphique d'OS/2 et d'OS2-Zero (fen&ec.tres, menus,
souris).
:dt.:hp2.Raccourci:ehp2.
:dd.objet qui renvoie &ag. un autre (shadow).
:dt.:hp2.Session:ehp2.
:dd.programme et son &ea.cran&semi. une session plein &ea.cran a l'&ea.cran
entier, une session PM partage le bureau.
:dt.:hp2.Tiroir:ehp2.
:dd.groupe d'objets suppl&ea.mentaires au-dessus d'un bouton du
LaunchPad.
:edl.
:euserdoc.
