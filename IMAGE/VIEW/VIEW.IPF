.* Utilisation de VIEW : source IPF de VIEW.INF (menu Aide de VIEW,
.* ou VIEW VIEW). Compile par TOOLS/IPFC.PAS (KERNEL/BUILD.sh).
.* Accents ecrits en symboles IPF (&ea. = e aigu, &eg. = e grave...).
:userdoc.
:title.Utilisation de VIEW
:h1 res=1 id=VIEW.Utilisation de VIEW
:i1.VIEW
:p.VIEW affiche les documents en ligne d'OS2-Zero (fichiers .INF) et les
fichiers d'aide (.HLP) produits par le compilateur IPF.
:p.La fen&ec.tre a deux volets &colon.
:ul compact.
:li.&ag. gauche, la :hp2.table des mati&eg.res:ehp2. (ou l'index, ou les
sujets trouv&ea.s par une recherche)&semi.
:li.&ag. droite, le :hp2.sujet:ehp2. choisi.
:eul.
:p.Voir aussi &colon.
:ul compact.
:li.:link reftype=hd refid=LANCER.Lancer VIEW:elink.
:li.:link reftype=hd refid=TOUCHES.Les touches:elink.
:li.:link reftype=hd refid=CHERCHER.Rechercher un mot:elink.
:li.:link reftype=hd refid=MENUS.Les menus:elink.
:li.:link reftype=hd refid=ECRIRE.&Ea.crire un document:elink.
:eul.

:h2 res=2 id=LANCER.Lancer VIEW
:i1.ligne de commande
:i1.BOOKSHELF
:p.:hp7.Syntaxe:ehp7.
:xmp.
VIEW [unit&ea.&colon.][chemin]nomfich[+nomfich...] [sujet]
VIEW /sujet
:exmp.
:parml tsize=12 break=fit compact.
:pt.:hp2.nomfich:ehp2.
:pd.document &ag. afficher&semi. sans extension, .INF est ajout&ea.e.
:pt.:hp2.+:ehp2.
:pd.r&ea.unit plusieurs documents dans la m&ec.me fen&ec.tre (une seule
table des mati&eg.res, un seul index).
:pt.:hp2.sujet:ehp2.
:pd.mot cherch&ea. dans l'index puis dans les titres&semi. le sujet
trouv&ea. s'affiche aussit&oc.t.
:pt.:hp2./sujet:ehp2.
:pd.cherche le sujet dans tous les documents de BOOKSHELF.
:eparml.
:p.Un nom sans unit&ea. ni r&ea.pertoire est cherch&ea. dans le
r&ea.pertoire courant, puis dans les r&ea.pertoires de la variable
BOOKSHELF (s&ea.par&ea.s par des points-virgules), puis dans C&colon.\.
:p.:hp7.Exemples:ehp7.
:xmp.
VIEW CMDREF
VIEW CMDREF COPY
SET BOOKSHELF=C&colon.\;C&colon.\BOOK
VIEW /MEM
:exmp.

:h2 res=3 id=TOUCHES.Les touches
:i1.touches
:i1.clavier
:dl tsize=16 break=fit.
:dthd.:hp2.Touche:ehp2.
:ddhd.:hp2.Effet:ehp2.
:dt.Fl&eg.ches
:dd.choisissent une ligne de la table des mati&eg.res, ou font d&ea.filer
le sujet.
:dt.Pg.Pr&ea.c, Pg.Suiv
:dd.page pr&ea.c&ea.dente, page suivante.
:dt.Entr&ea.e
:dd.ouvre le sujet choisi, ou suit le lien choisi.
:dt.+ et -
:dd.d&ea.veloppent ou r&ea.duisent une branche de la table des
mati&eg.res.
:dt.Tab
:dd.passe au lien suivant (Maj+Tab &colon. au lien pr&ea.c&ea.dent).
:dt.F6
:dd.passe d'un volet &ag. l'autre.
:dt.&Ea.chap
:dd.revient au sujet pr&ea.c&ea.dent.
:dt.Ctrl+S
:dd.recherche.
:dt.Ctrl+C, Ctrl+I
:dd.table des mati&eg.res, index.
:dt.F3
:dd.quitte VIEW.
:edl.
:p.La molette de la souris fait d&ea.filer le volet sous le pointeur&semi.
un clic sur un lien le suit.

:h2 res=4 id=CHERCHER.Rechercher un mot
:i1.recherche
:i1.index
:p.:hp2.Services, Rechercher:ehp2. (Ctrl+S) demande un mot ou une suite de
mots, puis la port&ea.e de la recherche &colon.
:ul compact.
:li.:hp1.Tous les sujets:ehp1. &colon. les titres et le texte de tous les
sujets&semi.
:li.:hp1.Titres et index:ehp1. &colon. seulement les titres et les entr&ea.es
de l'index.
:eul.
:p.Les sujets trouv&ea.s remplacent la table des mati&eg.res dans le volet
de gauche, et le mot est surlign&ea. en jaune dans le texte.
:hp2.Options, Table des mati&eg.res:ehp2. (Ctrl+C) rend la table.
:p.:hp2.Options, Index:ehp2. (Ctrl+I) affiche l'index tri&ea. &colon. une
lettre va &ag. la premi&eg.re entr&ea.e qui commence par elle.

:h2 res=5 id=MENUS.Les menus
:i1.menus
:i1.imprimer
:parml tsize=14 break=fit compact.
:pt.:hp2.Services:ehp2.
:pd.Rechercher, Imprimer (le sujet, la table des mati&eg.res ou tous les
sujets, sur PRN), Copier dans le fichier TEMP (TEXT.TMP du r&ea.pertoire de
la variable TEMP), Quitter.
:pt.:hp2.Options:ehp2.
:pd.D&ea.velopper un niveau, la branche, tout&semi. R&ea.duire tout&semi.
Table des mati&eg.res&semi. Index&semi. Pr&ea.c&ea.dent.
:pt.:hp2.Aide:ehp2.
:pd.Utilisation (r&ea.sum&ea. des touches&semi. VIEW VIEW ouvre ce document) et A propos.
:eparml.

:h2 res=6 id=ECRIRE.&Ea.crire un document
:i1.IPF
:i1.IPFC
:p.Un document se compile avec IPFC &ag. partir d'un source IPF (balises
:hp2.&colon.h1.:ehp2. &ag. :hp2.&colon.h6.:ehp2., :hp2.&colon.p.:ehp2.,
:hp2.&colon.xmp.:ehp2., :hp2.&colon.link.:ehp2., :hp2.&colon.i1.:ehp2....).
Le document des commandes, CMDREF.INF, est construit ainsi.
:xmp.
IPFC CMDREF.IPF CMDREF.INF
:exmp.
:p.:hp7.Images:ehp7.
:p.La balise :hp2.&colon.artwork:ehp2. place une image BMP (1, 4 ou 8
bits par point, non compress&ea.e) dans le texte &colon.
:xmp.
&colon.artwork name='BUREAU/LAUNCHPD.BMP' align=center.
:exmp.
:p.align=left, center ou right choisit la place de l'image&semi. une
image plus large que la fen&ec.tre est r&ea.duite. IPFC range l'image dans
le document, qui se suffit &ag. lui-m&ec.me. L'Aide du bureau (BUREAU.INF)
est illustr&ea.e ainsi.
:p.Voir aussi :link reftype=hd refid=LANCER.Lancer VIEW:elink..
:euserdoc.
