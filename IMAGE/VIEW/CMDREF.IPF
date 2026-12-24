.* Reference des commandes OS2-Zero : source IPF de CMDREF.INF
.* Compile par TOOLS/IPFC.PAS (KERNEL/BUILD.sh) ; lu par VIEW (APPS/VIEW.PAS) :
.*   VIEW CMDREF            VIEW CMDREF DIR          VIEW /MEM
.* Accents ecrits en symboles IPF (&ea. = e aigu, &eg. = e grave...).
:userdoc.
:title.R&ea.f&ea.rence des commandes OS2-Zero
:h1 res=101 id=INTRO.R&ea.f&ea.rence des commandes OS2-Zero
:i1.r&ea.f&ea.rence des commandes
:i1.aide
:p.Ce document d&ea.crit les commandes de l'interpr&ea.teur CMD.EXE, les commandes externes (programmes de C&colon.\) et les instructions du fichier CONFIG.SYS d'OS2-Zero.
:p.Pour ouvrir directement la description d'une commande, tapez &ag. l'invite &colon.
:xmp.
VIEW CMDREF nom_de_la_commande
VIEW CMDREF DIR
:exmp.
:p.Le document se lit avec VIEW &colon. la table des mati&eg.res est &ag. gauche, le sujet &ag. droite. Les mots soulign&ea.s en bleu sont des liens &colon. Tab les choisit, Entr&ea.e les suit, &Ea.chap revient au sujet pr&ea.c&ea.dent. Services, Rechercher (Ctrl+S) trouve un mot dans tous les sujets.
:p.Les parties du document :
:ul compact.
:li.:link reftype=hd refid=SYNTAXE.Lire les syntaxes:elink.
:li.:link reftype=hd refid=INTERNES.Commandes de CMD.EXE:elink.
:li.:link reftype=hd refid=EXTERNES.Commandes externes:elink.
:li.:link reftype=hd refid=CONFIG.Instructions de CONFIG.SYS:elink.
:eul.
:h2 res=102 id=SYNTAXE.Lire les syntaxes
:i1.syntaxe
:i1.notation
:p.Les syntaxes suivent les conventions des manuels d'OS/2 &colon.
:dl tsize=16 break=fit.
:dt.MAJUSCULES
:dd.mots &ag. taper tels quels (en majuscules ou en minuscules)
:dt.minuscules
:dd.valeurs &ag. remplacer (nomfich, unit&ea., chemin...)
:dt.[ ]
:dd.partie facultative ; les crochets ne se tapent pas
:dt.a | b
:dd.un seul des choix
:dt.&period...
:dd.la partie pr&ea.c&ea.dente peut se r&ea.p&ea.ter
:dt.unit&ea.&colon.
:dd.lettre d'une unit&ea. suivie de deux-points (A&colon., C&colon....)
:edl.
:p.Toutes les commandes affichent leur aide avec le param&eg.tre /?. Les noms de fichiers peuvent contenir les caract&eg.res g&ea.n&ea.riques * et ? lorsque la description le pr&ea.cise.
:h1 res=103 id=INTERNES.Commandes de CMD.EXE
:i1.commandes internes
:i1.CMD.EXE
:p.Ces commandes font partie de l'interpr&ea.teur CMD.EXE &colon. elles n'ont pas de fichier .EXE. Elles s'utilisent &ag. l'invite et dans les fichiers de commandes (.CMD).
:h2 res=104 id=C_BREAK.BREAK
:i1.BREAK
:p.:hp2.BREAK:ehp2. (commande interne)
:p.:hp7.Syntaxe:ehp7.
:xmp.
BREAK [ON | OFF]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.ON:ehp2.
:pd.active la v&ea.rification de Ctrl+C et Ctrl+Break
:pt.:hp2.OFF:ehp2.
:pd.la d&ea.sactive
:eparml.
:p.:hp7.Description:ehp7.
:p.Fixe ou affiche l'&ea.tat de la v&ea.rification de Ctrl+Break. Sans param&eg.tre, l'&ea.tat actuel est affich&ea..
:p.:hp7.Exemple:ehp7.
:xmp.
BREAK ON
:exmp.
:h2 res=105 id=C_CALL.CALL
:i1.CALL
:p.:hp2.CALL:ehp2. (commande interne)
:p.:hp7.Syntaxe:ehp7.
:xmp.
CALL [unit&ea.&colon.][chemin]fichier [param&eg.tres]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.fichier:ehp2.
:pd.fichier de commandes (.CMD ou .BAT) ou programme
:pt.:hp2.param&eg.tres:ehp2.
:pd.re&cc.us par le fichier dans %1 &ag. %9 (SHIFT pour les suivants)
:eparml.
:p.:hp7.Description:ehp7.
:p.Appelle un fichier de commandes comme un sous-programme &colon. &ag. sa fin, le fichier appelant reprend &ag. la ligne suivante.
:p.:hp7.Exemple:ehp7.
:xmp.
CALL SAUVE.CMD C&colon.\TRAVAIL
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_GOTO.GOTO:elink., :link reftype=hd refid=C_SHIFT.SHIFT:elink..
:h2 res=106 id=C_CD.CD
:i1.CD
:p.:hp2.CD:ehp2. (commande interne (aussi CHDIR))
:p.:hp7.Syntaxe:ehp7.
:xmp.
CD [unit&ea.&colon.][chemin]
CHDIR [unit&ea.&colon.][chemin]
CD -
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.chemin:ehp2.
:pd.r&ea.pertoire qui devient le r&ea.pertoire courant
:pt.:hp2.-:ehp2.
:pd.revient au r&ea.pertoire pr&ea.c&ea.dent
:eparml.
:p.:hp7.Description:ehp7.
:p.Affiche ou change le r&ea.pertoire courant. Sans param&eg.tre, le r&ea.pertoire courant est affich&ea..
CHDIR
:p.:hp7.Exemple:ehp7.
:xmp.
CD \OS2\DLL
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_MD.MD:elink., :link reftype=hd refid=C_RD.RD:elink..
:h2 res=107 id=C_CHCP.CHCP
:i1.CHCP
:p.:hp2.CHCP:ehp2. (commande interne)
:p.:hp7.Syntaxe:ehp7.
:xmp.
CHCP [code]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.code:ehp2.
:pd.page de codes pr&ea.par&ea.e par CODEPAGE= dans CONFIG.SYS (437, 850...)
:eparml.
:p.:hp7.Description:ehp7.
:p.Affiche ou change la page de codes de la session.
:p.:hp7.Exemple:ehp7.
:xmp.
CHCP 850
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_CODEPAGE.CODEPAGE=:elink..
:h2 res=108 id=C_CLS.CLS
:i1.CLS
:p.:hp2.CLS:ehp2. (commande interne)
:p.:hp7.Syntaxe:ehp7.
:xmp.
CLS
:exmp.
:p.:hp7.Description:ehp7.
:p.Efface l'&ea.cran de la session et place le curseur en haut &ag. gauche.
:h2 res=109 id=C_COPY.COPY
:i1.COPY
:p.:hp2.COPY:ehp2. (commande interne)
:p.:hp7.Syntaxe:ehp7.
:xmp.
COPY [/P] source destination
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.source:ehp2.
:pd.fichier(s) &ag. copier ; * et ? accept&ea.s
:pt.:hp2.destination:ehp2.
:pd.fichier ou r&ea.pertoire de destination
:pt.:hp2./P:ehp2.
:pd.demande une confirmation pour chaque fichier
:eparml.
:p.:hp7.Description:ehp7.
:p.Copie un ou plusieurs fichiers. Pour copier des r&ea.pertoires entiers, utilisez XCOPY.
:p.:hp7.Exemple:ehp7.
:xmp.
COPY *.TXT A&colon.\
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_XCOPY.XCOPY:elink., :link reftype=hd refid=C_DEL.DEL:elink..
:h2 res=110 id=C_DATE.DATE
:i1.DATE
:p.:hp2.DATE:ehp2. (commande interne)
:p.:hp7.Syntaxe:ehp7.
:xmp.
DATE
:exmp.
:p.:hp7.Description:ehp7.
:p.Affiche la date du syst&eg.me.
:h2 res=111 id=C_DEL.DEL
:i1.DEL
:p.:hp2.DEL:ehp2. (commande interne (aussi DELETE, ERASE, ERA))
:p.:hp7.Syntaxe:ehp7.
:xmp.
DEL [unit&ea.&colon.][chemin]nomfich
ERASE [unit&ea.&colon.][chemin]nomfich
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.nomfich:ehp2.
:pd.fichier(s) &ag. supprimer ; * et ? accept&ea.s
:eparml.
:p.:hp7.Description:ehp7.
:p.Supprime des fichiers. Un fichier supprim&ea. par erreur peut parfois &ec.tre r&ea.cup&ea.r&ea. par UNDELETE.
:p.Avec * et ?, tous les fichiers qui correspondent au masque sont supprim&ea.s (jamais les r&ea.pertoires), selon les m&ec.mes r&eg.gles que DIR &colon. DEL A*. supprime les fichiers sans extension qui commencent par A. DEL *.* demande une confirmation (O/N). Un nom avec des espaces s'&ea.crit entre guillemets.
ERASE
DELETE
:p.:hp7.Exemple:ehp7.
:xmp.
DEL *.BAK
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_UNDELETE.UNDELETE:elink., :link reftype=hd refid=C_RD.RD:elink..
:h2 res=112 id=C_DETACH.DETACH
:i1.DETACH
:p.:hp2.DETACH:ehp2. (commande interne)
:p.:hp7.Syntaxe:ehp7.
:xmp.
DETACH commande [param&eg.tres]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.commande:ehp2.
:pd.programme lanc&ea. en arri&eg.re-plan
:eparml.
:p.:hp7.Description:ehp7.
:p.Lance un programme en arri&eg.re-plan, sans &ea.cran ni clavier &colon. l'invite revient aussit&oc.t et le num&ea.ro du processus est affich&ea..
:p.:hp7.Exemple:ehp7.
:xmp.
DETACH WEBSRV /SERVICE
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_RUN.RUN=:elink..
:h2 res=113 id=C_DIR.DIR
:i1.DIR
:p.:hp2.DIR:ehp2. (commande interne)
:p.:hp7.Syntaxe:ehp7.
:xmp.
DIR [unit&ea.&colon.][chemin][nomfich] [/W | /2] [/B] [/P]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2./W:ehp2.
:pd.pr&ea.sentation en largeur (noms seulement, sur plusieurs colonnes)
:pt.:hp2./2:ehp2.
:pd.pr&ea.sentation sur deux colonnes
:pt.:hp2./B:ehp2.
:pd.noms seuls, un par ligne
:pt.:hp2./P:ehp2.
:pd.s'arr&ec.te &ag. chaque page
:eparml.
:p.:hp7.Description:ehp7.
:p.Affiche la liste des fichiers et des sous-r&ea.pertoires d'un r&ea.pertoire, avec leur taille et leur date, puis l'espace libre de l'unit&ea..
:p.Masques (r&eg.gles d'OS/2, sur toutes les unit&ea.s) &colon. * et *.* donnent tout ; un masque termin&ea. par un point (*. ou A*.) ne donne que les noms sans extension ; NOM.* donne aussi NOM ; ? remplace un caract&eg.re, ou aucun en fin de nom ou devant le point (A?.TXT donne A.TXT et AB.TXT). Un chemin avec des espaces s'&ea.crit entre guillemets.
:p.:hp7.Exemple:ehp7.
:xmp.
DIR C&colon.\OS2 /W
:exmp.
:h2 res=114 id=C_DPATH.DPATH
:i1.DPATH
:p.:hp2.DPATH:ehp2. (commande interne)
:p.:hp7.Syntaxe:ehp7.
:xmp.
DPATH [[unit&ea.&colon.]chemin[;...]]
DPATH ;
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.chemin:ehp2.
:pd.r&ea.pertoires o&ug. les programmes cherchent leurs fichiers de donn&ea.es
:eparml.
:p.:hp7.Description:ehp7.
:p.Affiche ou fixe la variable DPATH. DPATH ; vide la liste.
:p.:hp7.Exemple:ehp7.
:xmp.
DPATH C&colon.\OS2;C&colon.\DONNEES
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_PATH.PATH:elink., :link reftype=hd refid=C_APPEND.APPEND:elink..
:h2 res=115 id=C_ECHO.ECHO
:i1.ECHO
:p.:hp2.ECHO:ehp2. (commande interne)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ECHO [ON | OFF | message]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.ON | OFF:ehp2.
:pd.affiche ou non les commandes d'un fichier de commandes
:pt.:hp2.message:ehp2.
:pd.texte &ag. afficher
:eparml.
:p.:hp7.Description:ehp7.
:p.Affiche un message ou r&eg.gle l'&ea.cho des commandes. @ECHO OFF en t&ec.te d'un fichier de commandes n'affiche pas m&ec.me cette ligne.
:p.:hp7.Exemple:ehp7.
:xmp.
ECHO Sauvegarde termin&ea.e
:exmp.
:h2 res=116 id=C_ENDLOCAL.ENDLOCAL
:i1.ENDLOCAL
:p.:hp2.ENDLOCAL:ehp2. (commande interne)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ENDLOCAL
:exmp.
:p.:hp7.Description:ehp7.
:p.R&ea.tablit les variables d'environnement, l'unit&ea. et le r&ea.pertoire gard&ea.s par le dernier SETLOCAL.
:p.Voir aussi : :link reftype=hd refid=C_SETLOCAL.SETLOCAL:elink..
:h2 res=117 id=C_EXIT.EXIT
:i1.EXIT
:p.:hp2.EXIT:ehp2. (commande interne)
:p.:hp7.Syntaxe:ehp7.
:xmp.
EXIT [code]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.code:ehp2.
:pd.code de sortie rendu au programme parent
:eparml.
:p.:hp7.Description:ehp7.
:p.Quitte l'interpr&ea.teur CMD.EXE (ferme la fen&ec.tre ou la session plein &ea.cran).
:h2 res=118 id=C_EXTPROC.EXTPROC
:i1.EXTPROC
:p.:hp2.EXTPROC:ehp2. (commande interne)
:p.:hp7.Syntaxe:ehp7.
:xmp.
EXTPROC [unit&ea.&colon.][chemin]programme [param&eg.tres]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.programme:ehp2.
:pd.interpr&ea.teur qui ex&ea.cute le reste du fichier
:eparml.
:p.:hp7.Description:ehp7.
:p.Premi&eg.re ligne d'un fichier de commandes &colon. le fichier est confi&ea. &ag. un autre interpr&ea.teur (par exemple PMREXX ou PYTHON3).
:h2 res=119 id=C_FOR.FOR
:i1.FOR
:p.:hp2.FOR:ehp2. (commande interne)
:p.:hp7.Syntaxe:ehp7.
:xmp.
FOR %%variable IN (groupe) DO commande [param&eg.tres]
FOR %variable IN (groupe) DO commande [param&eg.tres]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.%%variable:ehp2.
:pd.dans un fichier de commandes (une lettre)
:pt.:hp2.%variable:ehp2.
:pd.sur la ligne de commande
:pt.:hp2.(groupe):ehp2.
:pd.mots s&ea.par&ea.s par des espaces ; *.TXT donne les fichiers .TXT
:eparml.
:p.:hp7.Description:ehp7.
:p.Ex&ea.cute une commande pour chaque &ea.l&ea.ment d'un groupe.
:p.:hp7.Exemple:ehp7.
:xmp.
FOR %F IN (*.CMD *.BAT) DO TYPE %F
:exmp.
:h2 res=120 id=C_GOTO.GOTO
:i1.GOTO
:p.:hp2.GOTO:ehp2. (commande interne)
:p.:hp7.Syntaxe:ehp7.
:xmp.
GOTO &ea.tiquette
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.&ea.tiquette:ehp2.
:pd.ligne du fichier qui commence par deux-points (&colon.FIN)
:eparml.
:p.:hp7.Description:ehp7.
:p.Poursuit un fichier de commandes &ag. l'&ea.tiquette donn&ea.e.
:p.:hp7.Exemple:ehp7.
:xmp.
IF ERRORLEVEL 1 GOTO ERREUR
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_IF.IF:elink., :link reftype=hd refid=C_CALL.CALL:elink..
:h2 res=121 id=C_HELP.HELP
:i1.HELP
:p.:hp2.HELP:ehp2. (commande interne)
:p.:hp7.Syntaxe:ehp7.
:xmp.
HELP [commande]
:exmp.
:p.:hp7.Description:ehp7.
:p.Sans param&eg.tre, affiche la liste des commandes de CMD.EXE. HELP commande affiche l'aide de la commande (comme commande /?). Pour une aide plus compl&eg.te, utilisez VIEW CMDREF commande.
:p.:hp7.Exemple:ehp7.
:xmp.
HELP COPY
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_VIEW.VIEW:elink..
:h2 res=122 id=C_IF.IF
:i1.IF
:p.:hp2.IF:ehp2. (commande interne)
:p.:hp7.Syntaxe:ehp7.
:xmp.
IF [NOT] ERRORLEVEL nombre commande
IF [NOT] cha&ic.ne1==cha&ic.ne2 commande
IF [NOT] EXIST fichier commande
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.ERRORLEVEL n:ehp2.
:pd.vrai si le code de retour du dernier programme est sup&ea.rieur ou &ea.gal &ag. n
:pt.:hp2.cha&ic.ne1==cha&ic.ne2:ehp2.
:pd.vrai si les deux cha&ic.nes sont identiques
:pt.:hp2.EXIST fichier:ehp2.
:pd.vrai si le fichier existe (* et ? accept&ea.s)
:pt.:hp2.NOT:ehp2.
:pd.inverse la condition
:eparml.
:p.:hp7.Description:ehp7.
:p.Ex&ea.cute une commande selon une condition.
ERRORLEVEL
:p.:hp7.Exemple:ehp7.
:xmp.
IF EXIST C&colon.\CONFIG.BAK DEL C&colon.\CONFIG.BAK
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_GOTO.GOTO:elink., :link reftype=hd refid=C_FOR.FOR:elink..
:h2 res=123 id=C_LIBPATH.LIBPATH
:i1.LIBPATH
:p.:hp2.LIBPATH:ehp2. (commande interne)
:p.:hp7.Syntaxe:ehp7.
:xmp.
LIBPATH [=] [unit&ea.&colon.]chemin[;[unit&ea.&colon.]chemin...]
LIBPATH ;
:exmp.
:p.:hp7.Description:ehp7.
:p.Indique les r&ea.pertoires de recherche des biblioth&eg.ques de liens dynamiques (DLL). Sans param&eg.tre, la liste actuelle est affich&ea.e. Le changement vaut jusqu'au red&ea.marrage ; voir aussi l'instruction LIBPATH= de CONFIG.SYS.
:p.Voir aussi : :link reftype=hd refid=C_LIBPATH.LIBPATH=:elink..
:h2 res=124 id=C_LOADHIGH.LOADHIGH
:i1.LOADHIGH
:i1.LH
:p.:hp2.LOADHIGH:ehp2. (commande interne (aussi LH))
:p.:hp7.Syntaxe:ehp7.
:xmp.
LOADHIGH [/L&colon.r&ea.gion1[,taillemin1][;...]] [/S] [unit&ea.&colon.][chemin]fichier [param&eg.tres]
:exmp.
:p.:hp7.Description:ehp7.
:p.Charge un programme en m&ea.moire sup&ea.rieure. Une session OS/2 n'a pas de m&ea.moire sup&ea.rieure &colon. le programme est lanc&ea. normalement.
:h2 res=125 id=C_MD.MD
:i1.MD
:p.:hp2.MD:ehp2. (commande interne (aussi MKDIR))
:p.:hp7.Syntaxe:ehp7.
:xmp.
MD [unit&ea.&colon.]chemin
MKDIR [unit&ea.&colon.]chemin
:exmp.
:p.:hp7.Description:ehp7.
:p.Cr&ea.e un r&ea.pertoire.
MKDIR
:p.:hp7.Exemple:ehp7.
:xmp.
MD C&colon.\TRAVAIL
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_CD.CD:elink., :link reftype=hd refid=C_RD.RD:elink..
:h2 res=126 id=C_PATH.PATH
:i1.PATH
:p.:hp2.PATH:ehp2. (commande interne)
:p.:hp7.Syntaxe:ehp7.
:xmp.
PATH [[unit&ea.&colon.]chemin[;...]]
PATH ;
:exmp.
:p.:hp7.Description:ehp7.
:p.Affiche ou fixe les r&ea.pertoires o&ug. CMD.EXE cherche les programmes (.EXE, .COM, .CMD, .BAT).
:p.:hp7.Exemple:ehp7.
:xmp.
PATH C&colon.\;C&colon.\OS2;C&colon.\APPS
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_DPATH.DPATH:elink., :link reftype=hd refid=C_SET.SET:elink..
:h2 res=127 id=C_PAUSE.PAUSE
:i1.PAUSE
:p.:hp2.PAUSE:ehp2. (commande interne)
:p.:hp7.Syntaxe:ehp7.
:xmp.
PAUSE [texte]
:exmp.
:p.:hp7.Description:ehp7.
:p.Suspend un fichier de commandes jusqu'&ag. ce qu'une touche soit press&ea.e.
:h2 res=128 id=C_PROMPT.PROMPT
:i1.PROMPT
:p.:hp2.PROMPT:ehp2. (commande interne)
:p.:hp7.Syntaxe:ehp7.
:xmp.
PROMPT [texte]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.$$:ehp2.
:pd.le caract&eg.re $
:pt.:hp2.$B:ehp2.
:pd.le caract&eg.re |
:pt.:hp2.$D:ehp2.
:pd.la date
:pt.:hp2.$E:ehp2.
:pd.le caract&eg.re &Ea.chap (s&ea.quences ANSI)
:pt.:hp2.$G:ehp2.
:pd.le caract&eg.re >
:pt.:hp2.$H:ehp2.
:pd.retour arri&eg.re (efface le caract&eg.re pr&ea.c&ea.dent)
:pt.:hp2.$L:ehp2.
:pd.le caract&eg.re <
:pt.:hp2.$N:ehp2.
:pd.l'unit&ea. courante
:pt.:hp2.$P:ehp2.
:pd.l'unit&ea. et le r&ea.pertoire courants
:pt.:hp2.$Q:ehp2.
:pd.le caract&eg.re =
:pt.:hp2.$T:ehp2.
:pd.l'heure
:pt.:hp2.$V:ehp2.
:pd.la version du syst&eg.me
:pt.:hp2.$_:ehp2.
:pd.passage &ag. la ligne
:eparml.
:p.:hp7.Description:ehp7.
:p.Change l'invite de CMD.EXE. Sans texte, l'invite par d&ea.faut ($P$G) est r&ea.tablie. L'invite est gard&ea.e dans la variable PROMPT.
:p.:hp7.Exemple:ehp7.
:xmp.
PROMPT [$T] $P$G
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_SET.SET:elink..
:h2 res=129 id=C_RD.RD
:i1.RD
:i1.RMDIR
:p.:hp2.RD:ehp2. (commande interne (aussi RMDIR))
:p.:hp7.Syntaxe:ehp7.
:xmp.
RD [unit&ea.&colon.]chemin
RMDIR [unit&ea.&colon.]chemin
:exmp.
:p.:hp7.Description:ehp7.
:p.Supprime un r&ea.pertoire vide.
:p.Voir aussi : :link reftype=hd refid=C_MD.MD:elink., :link reftype=hd refid=C_DEL.DEL:elink..
:h2 res=130 id=C_REM.REM
:i1.REM
:p.:hp2.REM:ehp2. (commande interne)
:p.:hp7.Syntaxe:ehp7.
:xmp.
REM [commentaire]
:exmp.
:p.:hp7.Description:ehp7.
:p.Commentaire dans un fichier de commandes ou dans CONFIG.SYS.
:h2 res=131 id=C_REN.REN
:i1.REN
:p.:hp2.REN:ehp2. (commande interne (aussi RENAME))
:p.:hp7.Syntaxe:ehp7.
:xmp.
REN [unit&ea.&colon.][chemin]ancien nouveau
:exmp.
:p.:hp7.Description:ehp7.
:p.Renomme un fichier ou un groupe de fichiers (* et ? accept&ea.s).
RENAME
:p.:hp7.Exemple:ehp7.
:xmp.
REN *.TXT *.DOC
:exmp.
:h2 res=132 id=C_SET.SET
:i1.SET
:p.:hp2.SET:ehp2. (commande interne)
:p.:hp7.Syntaxe:ehp7.
:xmp.
SET [variable=[valeur]]
:exmp.
:p.:hp7.Description:ehp7.
:p.Affiche, cr&ea.e ou supprime des variables d'environnement. SET variable= supprime la variable. Une variable s'utilise dans les commandes sous la forme %variable%.
:p.:hp7.Exemple:ehp7.
:xmp.
SET BOOKSHELF=C&colon.\;C&colon.\BOOK
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_PATH.PATH:elink., :link reftype=hd refid=C_SETLOCAL.SETLOCAL:elink..
:h2 res=133 id=C_SETLOCAL.SETLOCAL
:i1.SETLOCAL
:p.:hp2.SETLOCAL:ehp2. (commande interne)
:p.:hp7.Syntaxe:ehp7.
:xmp.
SETLOCAL
:exmp.
:p.:hp7.Description:ehp7.
:p.Garde les variables d'environnement, l'unit&ea. et le r&ea.pertoire courants ; ENDLOCAL les r&ea.tablit.
:p.Voir aussi : :link reftype=hd refid=C_ENDLOCAL.ENDLOCAL:elink., :link reftype=hd refid=C_SET.SET:elink..
:h2 res=134 id=C_SHIFT.SHIFT
:i1.SHIFT
:p.:hp2.SHIFT:ehp2. (commande interne)
:p.:hp7.Syntaxe:ehp7.
:xmp.
SHIFT
:exmp.
:p.:hp7.Description:ehp7.
:p.D&ea.cale les param&eg.tres d'un fichier de commandes &colon. %2 devient %1, et ainsi de suite.
:h2 res=135 id=C_TIME.TIME
:i1.TIME
:p.:hp2.TIME:ehp2. (commande interne)
:p.:hp7.Syntaxe:ehp7.
:xmp.
TIME
:exmp.
:p.:hp7.Description:ehp7.
:p.Affiche l'heure du syst&eg.me.
:h2 res=136 id=C_TRACE.TRACE
:i1.TRACE
:p.:hp2.TRACE:ehp2. (commande interne et instruction de CONFIG.SYS)
:p.:hp7.Syntaxe:ehp7.
:xmp.
TRACE OFF | ON [sp&ea.c_code_maj | sp&ea.c_code_min |
         sp&ea.c_tdf | sp&ea.c_type_&ea.vnt | mot_cl&ea._tdf]
         [/P&colon.sp&ea.c_pid] [/S] [/R] [/C]
TRACE=ON | OFF [;sp&ea.c]   (CONFIG.SYS)
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.ON | OFF:ehp2.
:pd.active ou arr&ec.te le tra&cc.age du syst&eg.me
:pt.:hp2.sp&ea.c_code_maj:ehp2.
:pd.codes majeurs des &ea.v&ea.nements trac&ea.s &colon. 1 PROC, 2 THREAD, 3 MODULE, 4 FILE, 5 SESSION, 6 EXCEPT, 7 VDM, 8 MEM, 9 LOG
:pt.:hp2.sp&ea.c_code_min:ehp2.
:pd.codes mineurs, sous la forme maj.min
:pt.:hp2.sp&ea.c_tdf:ehp2.
:pd.fichier de d&ea.finition de tra&cc.age
:pt.:hp2./P&colon.sp&ea.c_pid:ehp2.
:pd.ne trace que les processus donn&ea.s
:pt.:hp2./S:ehp2.
:pd.suspend le tra&cc.age (les d&ea.finitions sont gard&ea.es)
:pt.:hp2./R:ehp2.
:pd.reprend le tra&cc.age suspendu
:pt.:hp2./C:ehp2.
:pd.vide la m&ea.moire tampon de tra&cc.age
:eparml.
:p.:hp7.Description:ehp7.
:p.Contr&oc.le le tra&cc.age du syst&eg.me &colon. les &ea.v&ea.nements choisis sont &ea.crits dans la m&ea.moire tampon de tra&cc.age (TRACEBUF=), puis affich&ea.s par TRACEFMT.
:p.:hp7.Exemple:ehp7.
:xmp.
TRACE ON 4
TRACEFMT
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_TRACEBUF.TRACEBUF=:elink., :link reftype=hd refid=C_TRACEFMT.TRACEFMT:elink..
:h2 res=137 id=C_TRUENAME.TRUENAME
:i1.TRUENAME
:p.:hp2.TRUENAME:ehp2. (commande interne)
:p.:hp7.Syntaxe:ehp7.
:xmp.
TRUENAME [unit&ea.&colon.][chemin]nomfich
:exmp.
:p.:hp7.Description:ehp7.
:p.Affiche le nom complet d'un fichier (unit&ea.s jointes par JOIN ou substitu&ea.es par SUBST r&ea.solues).
:p.Voir aussi : :link reftype=hd refid=C_SUBST.SUBST:elink., :link reftype=hd refid=C_JOIN.JOIN:elink..
:h2 res=138 id=C_TYPE.TYPE
:i1.TYPE
:p.:hp2.TYPE:ehp2. (commande interne)
:p.:hp7.Syntaxe:ehp7.
:xmp.
TYPE [unit&ea.&colon.][chemin]nomfich
:exmp.
:p.:hp7.Description:ehp7.
:p.Affiche le contenu d'un fichier texte. Utilisez MORE pour l'afficher page par page.
:p.:hp7.Exemple:ehp7.
:xmp.
TYPE C&colon.\CONFIG.SYS | MORE
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_MORE.MORE:elink..
:h2 res=139 id=C_VER.VER
:i1.VER
:p.:hp2.VER:ehp2. (commande interne)
:p.:hp7.Syntaxe:ehp7.
:xmp.
VER
:exmp.
:p.:hp7.Description:ehp7.
:p.Affiche la version d'OS2-Zero.
:h2 res=140 id=C_VERIFY.VERIFY
:i1.VERIFY
:p.:hp2.VERIFY:ehp2. (commande interne)
:p.:hp7.Syntaxe:ehp7.
:xmp.
VERIFY [ON | OFF]
:exmp.
:p.:hp7.Description:ehp7.
:p.Active ou d&ea.sactive la v&ea.rification des &ea.critures sur disque.
:h2 res=141 id=C_VOL.VOL
:i1.VOL
:p.:hp2.VOL:ehp2. (commande interne)
:p.:hp7.Syntaxe:ehp7.
:xmp.
VOL [unit&ea.&colon.]
:exmp.
:p.:hp7.Description:ehp7.
:p.Affiche le nom de volume et le num&ea.ro de s&ea.rie d'une unit&ea..
:p.Voir aussi : :link reftype=hd refid=C_LABEL.LABEL:elink..
:h1 res=142 id=EXTERNES.Commandes externes
:i1.commandes externes
:p.Les commandes externes sont des programmes (.EXE) plac&ea.s dans C&colon.\. Elles se lancent &ag. l'invite de CMD.EXE ; la plupart acceptent /? pour leur aide.
:h2 res=143 id=C_ADAC.ADAC
:i1.ADAC
:i1.Ada
:i1.compilateur Ada
:p.:hp2.ADAC:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ADAC [options] fichier.adb [autres.adb/.ads ...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=16 break=fit compact.
:pt.:hp2./T&colon.OS2:ehp2.
:pd.ex&ea.cutable LX 32 bits pour OS/2 et OS2-Zero (d&ea.faut)
:pt.:hp2./T&colon.WIN:ehp2.
:pd.ex&ea.cutable PE 32 bits pour Windows (console) et OS2-Zero
:pt.:hp2./T&colon.DOS:ehp2.
:pd.ex&ea.cutable MZ 8086 pour MS-DOS
:pt.:hp2./O&colon.fichier:ehp2.
:pd.nom de l'ex&ea.cutable (d&ea.faut &colon. nom du premier source)
:pt.:hp2./I&colon.r&ea.p:ehp2.
:pd.r&ea.pertoire des unit&ea.s (with) ; r&ea.p&ea.table, ou /I&colon.A;B
:pt.:hp2./SYNTAX:ehp2.
:pd.analyse seulement, sans ex&ea.cutable
:pt.:hp2./NOCHECKS:ehp2.
:pd.sans contr&oc.les &ag. l'ex&ea.cution (pragma Suppress)
:pt.:hp2./STACK&colon.octets:ehp2.
:pd.taille de la pile (d&ea.faut 1 Mo)
:pt.:hp2./V, /TIME:ehp2.
:pd.d&ea.tails des &ea.tapes, dur&ea.e de chaque &ea.tape
:eparml.
:p.:hp7.Description:ehp7.
:p.Compilateur Ada pour OS/2, Windows et DOS. Les unit&ea.s sont cherch&ea.es dans le r&ea.pertoire du source, puis dans les r&ea.pertoires de /I&colon. (A.B donne a-b.ads et a-b.adb). La biblioth&eg.que int&ea.gr&ea.e comprend Ada.Text_IO, Ada.Strings, Ada.Numerics, Ada.Command_Line, Ada.Calendar, Ada.Containers.Vectors... Codes de sortie &colon. 0 r&ea.ussite, 1 erreurs, 2 usage. Les options s'&ea.crivent avec / ou -.
:p.:hp7.Exemple:ehp7.
:xmp.
ADAC BONJOUR.ADB
ADAC /T&colon.DOS /O&colon.JEU.EXE JEU.ADB
:exmp.
:p.Tapez :hp2.ADAC /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_MODULA2C.MODULA2C:elink., :link reftype=hd refid=C_CSC.CSC:elink..
:h2 res=144 id=C_APPEND.APPEND
:i1.APPEND
:p.:hp2.APPEND:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
APPEND [[unit&ea.&colon.]chemin[;...]] [/X[&colon.ON | &colon.OFF]] [/PATH&colon.ON | /PATH&colon.OFF] [/E]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.chemin:ehp2.
:pd.r&ea.pertoires o&ug. les programmes DOS cherchent leurs fichiers de donn&ea.es
:pt.:hp2./X:ehp2.
:pd.s'applique aussi &ag. la recherche des programmes
:pt.:hp2./PATH:ehp2.
:pd.cherche aussi lorsque le nom contient un chemin
:pt.:hp2./E:ehp2.
:pd.garde la liste dans la variable APPEND
:eparml.
:p.:hp7.Description:ehp7.
:p.Indique aux programmes des sessions DOS o&ug. trouver leurs fichiers de donn&ea.es.
:p.:hp7.Exemple:ehp7.
:xmp.
APPEND C&colon.\DONNEES
:exmp.
:h2 res=145 id=C_ARJ.ARJ
:i1.ARJ
:i1.archives ARJ
:p.:hp2.ARJ:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ARJ commande [-options] archive.arj [fichiers...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.a:ehp2.
:pd.ajoute des fichiers &ag. l'archive
:pt.:hp2.d:ehp2.
:pd.supprime des fichiers de l'archive
:pt.:hp2.e:ehp2.
:pd.extrait les fichiers (sans le chemin)
:pt.:hp2.x:ehp2.
:pd.extrait avec le chemin enregistr&ea.
:pt.:hp2.f, u:ehp2.
:pd.rafra&ic.chit les fichiers existants ; met &ag. jour (nouveaux et plus r&ea.cents)
:pt.:hp2.m:ehp2.
:pd.ajoute puis supprime les fichiers sources
:pt.:hp2.l, v:ehp2.
:pd.liste le contenu (v &colon. avec d&ea.tails)
:pt.:hp2.t:ehp2.
:pd.teste l'int&ea.grit&ea. de l'archive
:pt.:hp2.-r:ehp2.
:pd.parcourt les sous-r&ea.pertoires
:pt.:hp2.-m<N>:ehp2.
:pd.m&ea.thode de compression (0 &ag. 4)
:pt.:hp2.-x<patron>:ehp2.
:pd.exclut les fichiers de ce patron
:pt.:hp2.-y:ehp2.
:pd.r&ea.pond Oui &ag. toutes les questions
:eparml.
:p.:hp7.Description:ehp7.
:p.Cr&ea.e, lit, teste et extrait les archives ARJ.
:p.:hp7.Exemple:ehp7.
:xmp.
ARJ a -r SAUVE.ARJ C&colon.\TRAVAIL\*.*
ARJ x SAUVE.ARJ
:exmp.
:p.Tapez :hp2.ARJ /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_LHICE.LHICE:elink., :link reftype=hd refid=C_UNZIP.UNZIP:elink..
:h2 res=235 id=C_ASM430.ASM430
:i1.ASM430
:i1.assembleur
:p.:hp2.ASM430:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ASM430 source [-B=sortie.BIN] [-L=listing.LIS] [-E]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=16 break=fit compact.
:pt.:hp2.-B=fichier:ehp2.
:pd.image binaire (2048 octets, de F800h &ag. FFFFh)
:pt.:hp2.-L=fichier:ehp2.
:pd.listing
:pt.:hp2.-E:ehp2.
:pd.affiche les erreurs (toujours affich&ea.es)
:eparml.
:p.:hp7.Description:ehp7.
:p.Assembleur du microcontr&oc.leur TI MSP430, port&ea. du d&ea.p&oc.t DEV-COOLS. Exemples 430HELLO.S43, 430FIBO.S43 et 430FACT.S43 dans C&colon.\ASMDEV.
:p.Code de retour 0 (succ&eg.s), 1 (erreurs d'assemblage) ou 2 (ligne de commande ou fichier). Les erreurs ont la forme FICHIER(ligne) &colon. erreur &colon. texte, que lit Assembler Developer.
:p.:hp7.Exemple:ehp7.
:xmp.
ASM430 C&colon.\ASMDEV\430HELLO.S43
:exmp.
:p.Tapez :hp2.ASM430 /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_MASM.MASM:elink., :link reftype=hd refid=C_LINK.LINK:elink..
:h2 res=236 id=C_ASM6502.ASM6502
:i1.ASM6502
:i1.assembleur
:p.:hp2.ASM6502:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ASM6502 [-L] [-B[=nom]] [-O] [-E] source
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=16 break=fit compact.
:pt.:hp2.-L:ehp2.
:pd.listing .LIS
:pt.:hp2.-B[=nom]:ehp2.
:pd.binaire (produit seulement avec -B)
:pt.:hp2.-O:ehp2.
:pd.objet texte
:pt.:hp2.-E:ehp2.
:pd.affiche les erreurs
:eparml.
:p.:hp7.Description:ehp7.
:p.Assembleur du MOS 6502 (macros, page z&ea.ro), port&ea. du d&ea.p&oc.t DEV-COOLS. Exemples 65HELLO.A65, 65FIBO.A65 et 65MAJ.A65 dans C&colon.\ASMDEV.
:p.Code de retour 0 (succ&eg.s), 1 (erreurs d'assemblage) ou 2 (ligne de commande ou fichier). Les erreurs ont la forme FICHIER(ligne) &colon. erreur &colon. texte, que lit Assembler Developer.
:p.:hp7.Exemple:ehp7.
:xmp.
ASM6502 -L -B 65FIBO.A65
:exmp.
:p.Tapez :hp2.ASM6502 /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_MASM.MASM:elink., :link reftype=hd refid=C_LINK.LINK:elink..
:h2 res=237 id=C_ASM68.ASM68
:i1.ASM68
:i1.assembleur
:p.:hp2.ASM68:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ASM68 fichier [-o obj] [-l lst] [-d sym] [-i r&ea.p] [-e] [-w] [-s] [-n] [-x] [-v]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=16 break=fit compact.
:pt.:hp2.-o fichier:ehp2.
:pd.S-Record (.S68)
:pt.:hp2.-l fichier:ehp2.
:pd.listing pagin&ea.
:pt.:hp2.-d sym:ehp2.
:pd.d&ea.finit un symbole
:pt.:hp2.-i r&ea.p:ehp2.
:pd.r&ea.pertoire des INCLUDE
:pt.:hp2.-x:ehp2.
:pd.macros d&ea.velopp&ea.es dans le listing
:eparml.
:p.:hp7.Description:ehp7.
:p.Assembleur du Motorola 68000 (macros, &ea.tiquettes locales), port&ea. du d&ea.p&oc.t DEV-COOLS ; produit des S-Records. Exemples 68KHELLO.X68, 68KFIBO.X68 et 68KFACT.X68 dans C&colon.\ASMDEV.
:p.Code de retour 0 (succ&eg.s), 1 (erreurs d'assemblage) ou 2 (ligne de commande ou fichier). Les erreurs ont la forme FICHIER(ligne) &colon. erreur &colon. texte, que lit Assembler Developer.
:p.:hp7.Exemple:ehp7.
:xmp.
ASM68 68KFIBO.X68 -l 68KFIBO.LST
:exmp.
:p.Tapez :hp2.ASM68 /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_MASM.MASM:elink., :link reftype=hd refid=C_LINK.LINK:elink..
:h2 res=238 id=C_ASM8080.ASM8080
:i1.ASM8080
:i1.assembleur
:p.:hp2.ASM8080:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ASM8080 [-L[=nom]] [-B[=nom]] [-O[=nom]] [-E] source
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=16 break=fit compact.
:pt.:hp2.-L[=nom]:ehp2.
:pd.listing .LIS
:pt.:hp2.-B[=nom]:ehp2.
:pd.binaire .BIN (toujours produit)
:pt.:hp2.-O[=nom]:ehp2.
:pd.objet texte .DAT
:pt.:hp2.-E:ehp2.
:pd.affiche les erreurs
:eparml.
:p.:hp7.Description:ehp7.
:p.Assembleur de l'Intel 8080, port&ea. du d&ea.p&oc.t DEV-COOLS ; les exemples sont des programmes CP/M (.COM charg&ea.s en 0100h). Exemples 85HELLO.A80, 85FIBO.A80 et 85MAJ.A80 dans C&colon.\ASMDEV.
:p.Code de retour 0 (succ&eg.s), 1 (erreurs d'assemblage) ou 2 (ligne de commande ou fichier). Les erreurs ont la forme FICHIER(ligne) &colon. erreur &colon. texte, que lit Assembler Developer.
:p.:hp7.Exemple:ehp7.
:xmp.
ASM8080 -L 85HELLO.A80
:exmp.
:p.Tapez :hp2.ASM8080 /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_MASM.MASM:elink., :link reftype=hd refid=C_LINK.LINK:elink..
:h2 res=239 id=C_ASM89.ASM89
:i1.ASM89
:i1.assembleur
:p.:hp2.ASM89:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ASM89 source [-B=sortie.BIN] [-L=listing.LIS] [-E]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=16 break=fit compact.
:pt.:hp2.-B=fichier:ehp2.
:pd.binaire
:pt.:hp2.-L=fichier:ehp2.
:pd.listing
:pt.:hp2.-E:ehp2.
:pd.affiche les erreurs (toujours affich&ea.es)
:eparml.
:p.:hp7.Description:ehp7.
:p.Assembleur du processeur d'entr&ea.es-sorties Intel 8089, port&ea. du d&ea.p&oc.t DEV-COOLS. Exemples 89HELLO.A89, 89COMPT.A89 et 89COPIE.A89 dans C&colon.\ASMDEV.
:p.Code de retour 0 (succ&eg.s), 1 (erreurs d'assemblage) ou 2 (ligne de commande ou fichier). Les erreurs ont la forme FICHIER(ligne) &colon. erreur &colon. texte, que lit Assembler Developer.
:p.:hp7.Exemple:ehp7.
:xmp.
ASM89 89HELLO.A89 -L=89HELLO.LIS
:exmp.
:p.Tapez :hp2.ASM89 /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_MASM.MASM:elink., :link reftype=hd refid=C_LINK.LINK:elink..
:h2 res=240 id=C_ASMARM.ASMARM
:i1.ASMARM
:i1.assembleur
:p.:hp2.ASMARM:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ASMARM [-L[=nom]] [-B=nom] [-ELF[=nom]] [-ORG=adr] [-E] source[.S|.ARM]
ASMARM /TEST
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=16 break=fit compact.
:pt.:hp2.-L[=nom]:ehp2.
:pd.listing .LST et table des symboles
:pt.:hp2.-B=nom:ehp2.
:pd.binaire (charg&ea. en 8000h)
:pt.:hp2.-ELF[=nom]:ehp2.
:pd.ex&ea.cutable ELF32 ARM (EABI 5)
:pt.:hp2.-ORG=adr:ehp2.
:pd.adresse de chargement
:pt.:hp2./TEST:ehp2.
:pd.table d'essais des encodages
:eparml.
:p.:hp7.Description:ehp7.
:p.Assembleur ARM 32 bits (ARMv4T et ARMv5TE, Thumb), syntaxe de GNU as ou d'armasm &colon. LDR Rx,=valeur, ADR, &ea.tiquettes locales, .include. Exemples ARMHELLO.ARM, ARMFIBO.ARM et ARMTHUMB.ARM dans C&colon.\ASMDEV.
:p.Code de retour 0 (succ&eg.s), 1 (erreurs d'assemblage) ou 2 (ligne de commande ou fichier). Les erreurs ont la forme FICHIER(ligne) &colon. erreur &colon. texte, que lit Assembler Developer.
:p.:hp7.Exemple:ehp7.
:xmp.
ASMARM -L -ELF ARMTHUMB.ARM
:exmp.
:p.Tapez :hp2.ASMARM /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_MASM.MASM:elink., :link reftype=hd refid=C_LINK.LINK:elink..
:h2 res=241 id=C_ASMPCODE.ASMPCODE
:i1.ASMPCODE
:i1.assembleur
:p.:hp2.ASMPCODE:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ASMPCODE source [destination]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=16 break=fit compact.
:pt.:hp2.destination:ehp2.
:pd.fichier de p-code (par d&ea.faut source.COD)
:eparml.
:p.:hp7.Description:ehp7.
:p.Assembleur du p-code UCSD Pascal, port&ea. du d&ea.p&oc.t DEV-COOLS. Exemples PCHELLO.PCA, PCFIBO.PCA et PCFACT.PCA dans C&colon.\ASMDEV.
:p.Code de retour 0 (succ&eg.s), 1 (erreurs d'assemblage) ou 2 (ligne de commande ou fichier). Les erreurs ont la forme FICHIER(ligne) &colon. erreur &colon. texte, que lit Assembler Developer.
:p.:hp7.Exemple:ehp7.
:xmp.
ASMPCODE PCFIBO.PCA
:exmp.
:p.Tapez :hp2.ASMPCODE /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_MASM.MASM:elink., :link reftype=hd refid=C_LINK.LINK:elink..
:h2 res=242 id=C_ASMZ80.ASMZ80
:i1.ASMZ80
:i1.assembleur
:p.:hp2.ASMZ80:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ASMZ80 [-L[=nom]] [-B[=nom]] [-O[=nom]] [-E] [-W] source
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=16 break=fit compact.
:pt.:hp2.-L[=nom]:ehp2.
:pd.listing .LIS
:pt.:hp2.-B[=nom]:ehp2.
:pd.binaire .BIN
:pt.:hp2.-O[=nom]:ehp2.
:pd.objet texte .DAT
:pt.:hp2.-W:ehp2.
:pd.avertissements
:eparml.
:p.:hp7.Description:ehp7.
:p.Assembleur du Zilog Z80, port&ea. du d&ea.p&oc.t DEV-COOLS ; les exemples sont des programmes CP/M. Exemples Z80HELLO.Z80 et Z80FIBO.Z80 dans C&colon.\ASMDEV.
:p.Code de retour 0 (succ&eg.s), 1 (erreurs d'assemblage) ou 2 (ligne de commande ou fichier). Les erreurs ont la forme FICHIER(ligne) &colon. erreur &colon. texte, que lit Assembler Developer.
:p.:hp7.Exemple:ehp7.
:xmp.
ASMZ80 -L -B Z80FIBO.Z80
:exmp.
:p.Tapez :hp2.ASMZ80 /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_MASM.MASM:elink., :link reftype=hd refid=C_LINK.LINK:elink..
:h2 res=243 id=C_ASMZ8000.ASMZ8000
:i1.ASMZ8000
:i1.assembleur
:p.:hp2.ASMZ8000:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ASMZ8000 source [-B=x.BIN] [-L=x.LIS] [-E]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=16 break=fit compact.
:pt.:hp2.-B=fichier:ehp2.
:pd.binaire
:pt.:hp2.-L=fichier:ehp2.
:pd.listing
:pt.:hp2.-E:ehp2.
:pd.affiche les erreurs
:eparml.
:p.:hp7.Description:ehp7.
:p.Assembleur du Zilog Z8000 (Z8002, non segment&ea.), port&ea. du d&ea.p&oc.t DEV-COOLS. Exemples Z8KHELLO.Z8K et Z8KFIBO.Z8K dans C&colon.\ASMDEV.
:p.Code de retour 0 (succ&eg.s), 1 (erreurs d'assemblage) ou 2 (ligne de commande ou fichier). Les erreurs ont la forme FICHIER(ligne) &colon. erreur &colon. texte, que lit Assembler Developer.
:p.:hp7.Exemple:ehp7.
:xmp.
ASMZ8000 Z8KFIBO.Z8K -L=Z8KFIBO.LIS
:exmp.
:p.Tapez :hp2.ASMZ8000 /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_MASM.MASM:elink., :link reftype=hd refid=C_LINK.LINK:elink..
:h2 res=146 id=C_ASSIGN.ASSIGN
:i1.ASSIGN
:p.:hp2.ASSIGN:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ASSIGN [x=y [...]]
ASSIGN /STATUS
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.x:ehp2.
:pd.unit&ea. de disque virtuelle
:pt.:hp2.y:ehp2.
:pd.unit&ea. de disque r&ea.elle
:pt.:hp2./STATUS:ehp2.
:pd.affiche la liste des affectations d'unit&ea.s
:eparml.
:p.:hp7.Description:ehp7.
:p.Redirige les acc&eg.s &ag. une lettre d'unit&ea. vers une autre unit&ea..
:p.:hp7.Exemple:ehp7.
:xmp.
ASSIGN A=C
ASSIGN /STATUS
:exmp.
:p.Tapez :hp2.ASSIGN /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_SUBST.SUBST:elink., :link reftype=hd refid=C_JOIN.JOIN:elink..
:h2 res=147 id=C_ATTRIB.ATTRIB
:i1.ATTRIB
:p.:hp2.ATTRIB:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ATTRIB nomfich [+R | -R] [+A | -A] [+S | -S] [+H | -H]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.R:ehp2.
:pd.lecture seule
:pt.:hp2.A:ehp2.
:pd.archive
:pt.:hp2.S:ehp2.
:pd.syst&eg.me
:pt.:hp2.H:ehp2.
:pd.cach&ea.
:eparml.
:p.:hp7.Description:ehp7.
:p.Affiche ou change les attributs des fichiers (+ pose l'attribut, - l'enl&eg.ve).
:p.:hp7.Exemple:ehp7.
:xmp.
ATTRIB +R C&colon.\CONFIG.SYS
:exmp.
:h2 res=148 id=C_BACKUP.BACKUP
:i1.BACKUP
:p.:hp2.BACKUP:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
BACKUP [[unit&ea._source&colon.]chemin]nomfich [unit&ea._cible&colon.] [/S] [/M] [/A]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2./S:ehp2.
:pd.sauvegarde aussi les sous-r&ea.pertoires
:pt.:hp2./M:ehp2.
:pd.seulement les fichiers modifi&ea.s (attribut archive)
:pt.:hp2./A:ehp2.
:pd.ajoute &ag. une sauvegarde existante
:eparml.
:p.:hp7.Description:ehp7.
:p.Sauvegarde des fichiers sur une autre unit&ea. ; RESTORE les r&ea.tablit.
:p.:hp7.Exemple:ehp7.
:xmp.
BACKUP C&colon.\TRAVAIL\*.* A&colon. /S
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_RESTORE.RESTORE:elink., :link reftype=hd refid=C_XCOPY.XCOPY:elink..
:h2 res=149 id=C_BASH.BASH
:i1.BASH
:i1.interpr&ea.teur bash
:i1.Unix
:p.:hp2.BASH:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
BASH [-ceilnsuvx] [-c commande [nom [arguments]]]
BASH [options] script.sh [arguments]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-c commande:ehp2.
:pd.ex&ea.cute la commande puis termine
:pt.:hp2.-l:ehp2.
:pd.interpr&ea.teur de connexion &colon. lit d'abord C&colon.\PROFILE.SH
:pt.:hp2.-i:ehp2.
:pd.interactif
:pt.:hp2.-n:ehp2.
:pd.lit les commandes sans les ex&ea.cuter
:pt.:hp2.-e, -u, -v, -x:ehp2.
:pd.comme set -e, -u, -v, -x
:eparml.
:p.:hp7.Description:ehp7.
:p.Interpr&ea.teur de commandes bash d'Unix. Sans argument, il est interactif &colon. il lit C&colon.\BASHRC.SH, puis montre l'invite [bash C&colon.\]$. Le langage est celui de bash &colon. variables, tubes, redirections, if, while, for, case, fonctions, [[ ]], (( )), tableaux, printf, read... EXIT ou Ctrl+D quitte BASH.
:p.:hp7.Exemple:ehp7.
:xmp.
BASH
BASH -c "ls -l | wc -l"
BASH SCRIPT.SH
:exmp.
:p.Tapez :hp2.BASH --help:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_CMD.CMD:elink..
:h2 res=150 id=C_CACHE.CACHE
:i1.CACHE
:p.:hp2.CACHE:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
CACHE [/LAZY&colon.ON | OFF] [/MAXAGE&colon.temps] [/DISKIDLE&colon.temps]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2./LAZY:ehp2.
:pd.&ea.criture diff&ea.r&ea.e des unit&ea.s HPFS
:pt.:hp2./MAXAGE:ehp2.
:pd.&ac.ge maximal (ms) d'un bloc modifi&ea. avant son &ea.criture
:pt.:hp2./DISKIDLE:ehp2.
:pd.temps d'inactivit&ea. du disque avant l'&ea.criture (ms)
:eparml.
:p.:hp7.Description:ehp7.
:p.Affiche ou r&eg.gle l'ant&ea.m&ea.moire du syst&eg.me de fichiers HPFS. Sans param&eg.tre, les r&ea.glages sont affich&ea.s.
:p.:hp7.Exemple:ehp7.
:xmp.
CACHE /LAZY&colon.ON /MAXAGE&colon.5000
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_IFS.IFS=:elink..
:h2 res=151 id=C_CHKDSK.CHKDSK
:i1.CHKDSK
:p.:hp2.CHKDSK:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
CHKDSK [unit&ea.&colon.] [/F] [/V]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2./F:ehp2.
:pd.corrige les erreurs trouv&ea.es
:pt.:hp2./V:ehp2.
:pd.affiche chaque fichier v&ea.rifi&ea.
:eparml.
:p.:hp7.Description:ehp7.
:p.V&ea.rifie le syst&eg.me de fichiers d'une unit&ea. (HPFS, FAT, NTFS) et affiche un rapport sur l'espace utilis&ea.. Voir aussi l'application ScanDisk.
:p.:hp7.Exemple:ehp7.
:xmp.
CHKDSK C&colon. /F
:exmp.
:h2 res=152 id=C_CMD.CMD
:i1.CMD
:i1.interpr&ea.teur de commandes
:p.:hp2.CMD:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
CMD [/C commande]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2./C commande:ehp2.
:pd.ex&ea.cute la commande (tout ce qui suit /C) puis termine
:eparml.
:p.:hp7.Description:ehp7.
:p.Lance un autre interpr&ea.teur de commandes OS/2 (CMD.EXE). Sans param&eg.tre, l'interpr&ea.teur est interactif ; EXIT le termine. Les commandes internes sont d&ea.crites dans la partie Commandes de CMD.EXE.
:p.&Ea.dition de la ligne &colon. fl&eg.ches gauche et droite, D&ea.but, Fin, Suppr, Retour arri&eg.re, &Ea.chap (efface la ligne), fl&eg.ches haut et bas (commandes pr&ea.c&ea.dentes, voir KEYS), F3 (derni&eg.re ligne). Tab compl&eg.te le dernier mot avec un nom de fichier ou de r&ea.pertoire (chemin relatif ou absolu, avec l'unit&ea.) &colon. CD \AT puis Tab donne CD \ATARIST\. Les Tab suivants font d&ea.filer les autres noms dans l'ordre alphab&ea.tique, Maj+Tab en arri&eg.re. Un r&ea.pertoire re&cc.oit \ &ag. la fin, un nom avec des espaces est mis entre guillemets.
:p.:hp7.Exemple:ehp7.
:xmp.
CMD /C DIR C&colon.\ /W
:exmp.
:p.Tapez :hp2.CMD /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_COMMAND.COMMAND:elink., :link reftype=hd refid=C_BASH.BASH:elink., :link reftype=hd refid=C_ZPSHELL.ZPSHELL:elink..
:h2 res=248 id=C_COBOLC.COBOLC
:i1.COBOLC
:i1.COBOL
:i1.compilateur COBOL
:p.:hp2.COBOLC:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
COBOLC [options] programme.cbl [sous-programmes]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=16 break=fit compact.
:pt.:hp2./T&colon.OS2:ehp2.
:pd.ex&ea.cutable LX 32 bits pour OS/2 et OS2-Zero (d&ea.faut)
:pt.:hp2./T&colon.WIN:ehp2.
:pd.ex&ea.cutable PE 32 bits pour Windows (console) et OS2-Zero
:pt.:hp2./T&colon.DOS:ehp2.
:pd.ex&ea.cutable MZ 8086 pour MS-DOS
:pt.:hp2./O&colon.fichier:ehp2.
:pd.nom de l'ex&ea.cutable
:pt.:hp2./I&colon.r&ea.p:ehp2.
:pd.r&ea.pertoire des livres de copie et des sous-programmes
:pt.:hp2./FIXED, /FREE:ehp2.
:pd.format fixe (colonnes 7-72) ou format libre
:pt.:hp2./SYNTAX:ehp2.
:pd.analyse seulement, sans ex&ea.cutable
:pt.:hp2./NOCHECKS:ehp2.
:pd.sans contr&oc.les &ag. l'ex&ea.cution
:pt.:hp2./V, /TIME:ehp2.
:pd.d&ea.tails des &ea.tapes, dur&ea.e de chaque &ea.tape
:eparml.
:p.:hp7.Description:ehp7.
:p.Compilateur COBOL (COBOL-85 et une bonne partie de COBOL 2002) pour OS/2, Windows et DOS. Un CALL "NOM" dont le programme manque fait chercher NOM.CBL puis NOM.COB (r&ea.pertoire du programme, puis /I&colon.). Biblioth&eg.que int&ea.gr&ea.e &colon. arithm&ea.tique d&ea.cimale exacte, fichiers s&ea.quentiels, relatifs et index&ea.s, SORT et MERGE, 92 fonctions intrins&eg.ques. Exemples dans C&colon.\COBOL.
:p.:hp7.Exemple:ehp7.
:xmp.
COBOLC BONJOUR.CBL
COBOLC /T&colon.WIN /O&colon.APPELW.EXE APPEL.CBL
:exmp.
:p.Tapez :hp2.COBOLC /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_F77C.F77C:elink., :link reftype=hd refid=C_MODULA2C.MODULA2C:elink..
:h2 res=153 id=C_COMMAND.COMMAND
:i1.COMMAND
:i1.COMMAND.COM
:i1.DOS
:p.:hp2.COMMAND:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
COMMAND [/C commande]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2./C commande:ehp2.
:pd.ex&ea.cute la commande puis termine
:eparml.
:p.:hp7.Description:ehp7.
:p.Interpr&ea.teur de commandes de DOS (COMMAND.COM), avec ses commandes internes de DOS.
:p.:hp7.Exemple:ehp7.
:xmp.
COMMAND /C VER
:exmp.
:p.Tapez :hp2.COMMAND /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_CMD.CMD:elink..
:h2 res=154 id=C_COMP.COMP
:i1.COMP
:p.:hp2.COMP:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
COMP fichier1 fichier2 [/A] [/C] [/D] [/L] [/M]
:exmp.
:p.:hp7.Description:ehp7.
:p.Compare deux fichiers et affiche leurs diff&ea.rences.
:h2 res=249 id=C_CPPC.CPPC
:i1.CPPC
:i1.C++
:i1.compilateur C++
:p.:hp2.CPPC:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
CPPC [options] source.cpp [autres sources]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=16 break=fit compact.
:pt.:hp2./T&colon.OS2:ehp2.
:pd.ex&ea.cutable LX 32 bits pour OS/2 et OS2-Zero (d&ea.faut)
:pt.:hp2./T&colon.WIN:ehp2.
:pd.ex&ea.cutable PE 32 bits pour Windows (console) et OS2-Zero
:pt.:hp2./T&colon.DOS:ehp2.
:pd.ex&ea.cutable MZ 8086 pour MS-DOS
:pt.:hp2./O&colon.fichier:ehp2.
:pd.nom de l'ex&ea.cutable
:pt.:hp2./I&colon.r&ea.p:ehp2.
:pd.r&ea.pertoires des en-t&ec.tes
:pt.:hp2./D&colon.NOM[=val]:ehp2.
:pd.d&ea.finir un symbole du pr&ea.processeur
:pt.:hp2./E:ehp2.
:pd.sortie du pr&ea.processeur
:pt.:hp2./SYNTAX:ehp2.
:pd.analyse seulement, sans ex&ea.cutable
:pt.:hp2./NOCHECKS:ehp2.
:pd.sans contr&oc.les &ag. l'ex&ea.cution
:pt.:hp2./V, /TIME:ehp2.
:pd.d&ea.tails des &ea.tapes, dur&ea.e de chaque &ea.tape
:eparml.
:p.:hp7.Description:ehp7.
:p.Compilateur C++ (C++98/03 et une bonne partie de C++11 &colon. auto, lambdas, for sur un intervalle, enum class, constexpr...) pour OS/2, Windows et DOS ; il compile aussi le C. Biblioth&eg.ques C et C++ int&ea.gr&ea.es &colon. iostream, fstream, sstream, string, vector, list, map, set, algorithm... Plusieurs sources sont compil&ea.s et li&ea.s ensemble. Exemples dans C&colon.\CPP.
:p.:hp7.Exemple:ehp7.
:xmp.
CPPC BONJOUR.CPP
CPPC /T&colon.WIN PRINCIP.CPP GEOM.CPP
:exmp.
:p.Tapez :hp2.CPPC /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_CSC.CSC:elink., :link reftype=hd refid=C_COBOLC.COBOLC:elink..
:h2 res=155 id=C_CREATEDD.CREATEDD
:i1.CREATEDD
:p.:hp2.CREATEDD:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
CREATEDD [unit&ea.&colon.] [/F&colon.taille] [/Y]
:exmp.
:p.:hp7.Description:ehp7.
:p.Pr&ea.pare une disquette ou une unit&ea. pour recevoir le vidage de la m&ea.moire (TRAPDUMP, DUMPPROCESS).
:p.Voir aussi : :link reftype=hd refid=C_TRAPDUMP.TRAPDUMP=:elink..
:h2 res=156 id=C_CSC.CSC
:i1.CSC
:i1.C#
:i1.Zero C#
:i1.compilateur C#
:p.:hp2.CSC:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
CSC [options] fichier.cs ... (jokers *.cs, @fichier.rsp)
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=18 break=fit compact.
:pt.:hp2./out&colon.fichier:ehp2.
:pd.nom de l'ex&ea.cutable (d&ea.faut &colon. premier source .EXE)
:pt.:hp2./platform&colon.os2:ehp2.
:pd.LX 32 bits pour OS/2 et OS2-Zero (d&ea.faut)
:pt.:hp2./platform&colon.win32:ehp2.
:pd.PE 32 bits pour Windows et OS2-Zero
:pt.:hp2./platform&colon.dos:ehp2.
:pd.MZ 8086 pour MS-DOS
:pt.:hp2./main&colon.type:ehp2.
:pd.classe qui contient le Main &ag. utiliser
:pt.:hp2./define&colon.A;B:ehp2.
:pd.symboles du pr&ea.processeur
:pt.:hp2./optimize[+|-]:ehp2.
:pd.optimisations
:pt.:hp2./warn&colon.0..4:ehp2.
:pd.niveau des avertissements (d&ea.faut 4)
:pt.:hp2./listing, /asm, /map:ehp2.
:pd.fichiers .LST, .ASM et .MAP
:pt.:hp2./syntaxonly:ehp2.
:pd.analyse seulement, sans ex&ea.cutable
:pt.:hp2./help&colon.sujet:ehp2.
:pd.aide sur options, langage, extensions, bibliotheques ou dos
:eparml.
:p.:hp7.Description:ehp7.
:p.Zero C# &colon. compilateur C# pour OS/2 (LX), Windows (PE) et MS-DOS (MZ). Les options commencent par / ou -, sans distinction de casse.
:p.:hp7.Exemple:ehp7.
:xmp.
CSC BONJOUR.CS
CSC /platform&colon.dos /out&colon.JEU.EXE *.CS
:exmp.
:p.Tapez :hp2.CSC /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_ADAC.ADAC:elink., :link reftype=hd refid=C_MODULA2C.MODULA2C:elink..
:h2 res=157 id=C_CURL.CURL
:i1.CURL
:i1.HTTP
:i1.HTTPS
:i1.URL
:p.:hp2.CURL:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
CURL [options...] url
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-o fichier:ehp2.
:pd.&ea.crit le contenu dans un fichier
:pt.:hp2.-O:ehp2.
:pd.&ea.crit dans un fichier au nom du fichier distant
:pt.:hp2.-L:ehp2.
:pd.suit les redirections
:pt.:hp2.-i, -I:ehp2.
:pd.affiche les en-t&ec.tes de la r&ea.ponse ; en-t&ec.tes seulement (HEAD)
:pt.:hp2.-X m&ea.thode:ehp2.
:pd.m&ea.thode HTTP (GET, POST, PUT, DELETE...)
:pt.:hp2.-d donn&ea.es:ehp2.
:pd.envoie des donn&ea.es (POST)
:pt.:hp2.-H en-t&ec.te:ehp2.
:pd.ajoute un en-t&ec.te &ag. la requ&ec.te
:pt.:hp2.-x h&oc.te&colon.port:ehp2.
:pd.proxy HTTP (sinon SET HTTPS_PROXY ou HTTP_PROXY)
:pt.:hp2.-s, -v:ehp2.
:pd.silencieux ; d&ea.tails de la requ&ec.te
:eparml.
:p.:hp7.Description:ehp7.
:p.Transf&eg.re une adresse URL par HTTP ou HTTPS (TCPIP32.DLL et TLS32.DLL), comme la commande curl. Le certificat du serveur n'est jamais v&ea.rifi&ea..
:p.:hp7.Exemple:ehp7.
:xmp.
CURL -L -o PAGE.HTM https&colon.//www.gladir.com/
:exmp.
:p.Tapez :hp2.CURL /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_WGET.WGET:elink..
:h2 res=280 id=C_CV.CV
:i1.CV
:i1.Zero CodeView
:i1.d&ea.bogueur en mode texte
:p.:hp2.CV:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
CV [options] [programme [arguments]]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2./43, /50:ehp2.
:pd.nombre de lignes demand&ea. (si la session le permet)
:pt.:hp2./B:ehp2.
:pd.noir et blanc
:pt.:hp2./M:ehp2.
:pd.sans souris
:pt.:hp2./S, /F:ehp2.
:pd.avec (d&ea.faut) ou sans &ea.change d'&ea.cran
:pt.:hp2./C"cmds":ehp2.
:pd.commandes ex&ea.cut&ea.es au d&ea.marrage (s&ea.par&ea.es par ;)
:pt.:hp2./ASCII128:ehp2.
:pd.cadres dessin&ea.s avec les caract&eg.res - | +
:pt.:hp2./TEST:ehp2.
:pd.essais automatiques (r&ea.sultats sur le port s&ea.rie COM1)
:eparml.
:p.:hp7.Description:ehp7.
:p.Zero CodeView, d&ea.bogueur en mode texte (session plein &ea.cran ou fen&ec.tre OS/2) avec les menus de CodeView &colon. Fichier, Edition, Vue, Recherche, Ex&ea.cute, Surveille, Options, Appels, Aide. Il lance le programme (PE ou LX) sous contr&oc.le et l'arr&ec.te &ag. son point d'entr&ea.e &colon. fen&ec.tres Source (source, mixte, assembleur 386), M&ea.moire, Registres, 8087, Locale, Surveille et Commande.
:p.Touches &colon. F5 ex&ea.cuter, F8 trace, F10 pas, F7 jusqu'au curseur, F9 point d'arr&ec.t, F2 registres, F3 mode, F4 &ea.cran du programme, F6 fen&ec.tre suivante, F1 aide. Commandes &colon. G, T, P, BP, BC, BL, D, E, R, U, K, L, ?, W?, Q... Les symboles viennent de la carte .MAP d'OS2PC (option -GD).
:p.:hp7.Exemple:ehp7.
:xmp.
CV C&colon.\CV\CVDEMO.EXE
CV /C"BP CARRE;G" C&colon.\CV\CVDEMO.EXE
:exmp.
:p.Tapez :hp2.CV /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_DEBUG.DEBUG:elink., :link reftype=hd refid=C_OS2PC.OS2PC:elink..
:h2 res=158 id=C_DEBUG.DEBUG
:i1.DEBUG
:i1.d&ea.bogueur
:p.:hp2.DEBUG:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
DEBUG
:exmp.
:p.:hp7.Description:ehp7.
:p.D&ea.bogueur en ligne de commande, &ag. la mani&eg.re de DEBUG de DOS &colon. afficher et modifier la m&ea.moire et les registres, assembler, d&ea.sassembler, ex&ea.cuter pas &ag. pas. Q quitte, ? liste les commandes.
:p.:hp7.Exemple:ehp7.
:xmp.
DEBUG
:exmp.
:p.Tapez :hp2.DEBUG /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_EXE2BIN.EXE2BIN:elink..
:h2 res=159 id=C_DISKCOMP.DISKCOMP
:i1.DISKCOMP
:i1.comparer des disquettes
:p.:hp2.DISKCOMP:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
DISKCOMP unit&ea.&colon. fichier
DISKCOMP fichier fichier
DISKCOMP fichier unit&ea.&colon.
:exmp.
:p.:hp7.Description:ehp7.
:p.Compare deux disquettes, ou une disquette et une image de disquette, ou deux images, secteur par secteur.
:p.:hp7.Exemple:ehp7.
:xmp.
DISKCOMP A&colon. C&colon.\DOS.IMG
:exmp.
:p.Tapez :hp2.DISKCOMP /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_DISKCOPY.DISKCOPY:elink., :link reftype=hd refid=C_COMP.COMP:elink..
:h2 res=160 id=C_DISKCOPY.DISKCOPY
:i1.DISKCOPY
:p.:hp2.DISKCOPY:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
DISKCOPY unit&ea.&colon. fichier
:exmp.
:p.:hp7.Description:ehp7.
:p.Copie une disquette dans un fichier image.
:p.:hp7.Exemple:ehp7.
:xmp.
DISKCOPY A&colon. C&colon.\DISQUE.IMG
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_VMDISK.VMDISK:elink., :link reftype=hd refid=C_XDFCOPY.XDFCOPY:elink..
:h2 res=161 id=C_DISKPC.DISKPC
:i1.DISKPC
:i1.image de disque FAT
:p.:hp2.DISKPC:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
DISKPC image.img fichier1 [fichier2 ...] [/SYS&colon.fichier]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2./SYS&colon.fichier:ehp2.
:pd.place un fichier syst&eg.me au d&ea.but de la zone de donn&ea.es (FAT12/FAT16), en d&ea.pla&cc.ant les unit&ea.s d'allocation au besoin
:eparml.
:p.:hp7.Description:ehp7.
:p.Copie des fichiers dans la racine de la premi&eg.re partition FAT (FAT12, FAT16 ou FAT32) d'une image de disque PC. Les noms longs VFAT ne sont pas cr&ea.&ea.s.
:p.:hp7.Exemple:ehp7.
:xmp.
DISKPC DOS.IMG AUTOEXEC.BAT CONFIG.SYS
:exmp.
:p.Tapez :hp2.DISKPC /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_UNDISKPC.UNDISKPC:elink., :link reftype=hd refid=C_SYS.SYS:elink..
:h2 res=162 id=C_DOSKEY.DOSKEY
:i1.DOSKEY
:p.:hp2.DOSKEY:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
DOSKEY /SHELL
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2./SHELL:ehp2.
:pd.lance l'interpr&ea.teur de commandes avec le rappel des commandes
:eparml.
:p.:hp7.Description:ehp7.
:p.Rappel et &ea.dition des commandes tap&ea.es. Le mode r&ea.sident de DOS n'existe pas sous OS2-Zero &colon. seul DOSKEY /SHELL est gard&ea..
:p.Tapez :hp2.DOSKEY /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_KEYS.KEYS:elink..
:h2 res=163 id=C_EDLIN.EDLIN
:i1.EDLIN
:i1.&ea.diteur de lignes
:p.:hp2.EDLIN:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
EDLIN [nomfich]
:exmp.
:p.:hp7.Description:ehp7.
:p.&Ea.diteur de texte en ligne de commande (fichiers texte ASCII), &ag. la mani&eg.re d'EDLIN de DOS &colon. L liste, I ins&eg.re, D supprime, E enregistre et quitte, Q quitte sans enregistrer.
:p.:hp7.Exemple:ehp7.
:xmp.
EDLIN AUTOEXEC.BAT
:exmp.
:p.Tapez :hp2.EDLIN /?:ehp2. pour l'aide compl&eg.te.
:h2 res=164 id=C_EXE2BIN.EXE2BIN
:i1.EXE2BIN
:p.:hp2.EXE2BIN:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
EXE2BIN fichier.exe [fichier.bin]
:exmp.
:p.:hp7.Description:ehp7.
:p.Convertit un programme .EXE de DOS en fichier binaire (.COM ou .BIN). Sans second nom, l'extension devient .BIN.
:p.:hp7.Exemple:ehp7.
:xmp.
EXE2BIN PROG.EXE PROG.COM
:exmp.
:p.Tapez :hp2.EXE2BIN /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_LINK.LINK:elink., :link reftype=hd refid=C_MASM.MASM:elink..
:h2 res=247 id=C_F77C.F77C
:i1.F77C
:i1.Fortran 77
:i1.compilateur Fortran
:p.:hp2.F77C:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
F77C [options] programme.f [autres sources]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=16 break=fit compact.
:pt.:hp2./T&colon.OS2:ehp2.
:pd.ex&ea.cutable LX 32 bits pour OS/2 et OS2-Zero (d&ea.faut)
:pt.:hp2./T&colon.WIN:ehp2.
:pd.ex&ea.cutable PE 32 bits pour Windows (console) et OS2-Zero
:pt.:hp2./T&colon.DOS:ehp2.
:pd.ex&ea.cutable MZ 8086 pour MS-DOS
:pt.:hp2./O&colon.fichier:ehp2.
:pd.nom de l'ex&ea.cutable
:pt.:hp2./I&colon.r&ea.p:ehp2.
:pd.r&ea.pertoire des fichiers INCLUDE et des sous-programmes
:pt.:hp2./FIXED, /FREE:ehp2.
:pd.forme fixe (d&ea.faut, colonnes 1-72) ou forme libre
:pt.:hp2./SYNTAX:ehp2.
:pd.analyse seulement, sans ex&ea.cutable
:pt.:hp2./NOCHECKS:ehp2.
:pd.sans contr&oc.les &ag. l'ex&ea.cution (indices, sous-cha&ic.nes...)
:pt.:hp2./V, /TIME:ehp2.
:pd.d&ea.tails des &ea.tapes, dur&ea.e de chaque &ea.tape
:eparml.
:p.:hp7.Description:ehp7.
:p.Compilateur Fortran 77 pour OS/2, Windows et DOS. Plusieurs sources donn&ea.s sont li&ea.s ensemble ; un sous-programme appel&ea. mais absent est cherch&ea. dans NOM.F (r&ea.pertoire du source, puis /I&colon.). Biblioth&eg.que int&ea.gr&ea.e &colon. E/S format&ea.es, fichiers s&ea.quentiels et &ag. acc&eg.s direct, 112 fonctions intrins&eg.ques. STOP n donne le code de sortie n. Exemples dans C&colon.\F77.
:p.:hp7.Exemple:ehp7.
:xmp.
F77C TRIGO.F
F77C /T&colon.DOS /O&colon.MULTID.EXE MULTI.F MOYENNE.F
:exmp.
:p.Tapez :hp2.F77C /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_MODULA2C.MODULA2C:elink., :link reftype=hd refid=C_OBERONC.OBERONC:elink..
:h2 res=165 id=C_FDISK.FDISK
:i1.FDISK
:p.:hp2.FDISK:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
FDISK [/DISK&colon.n] [fichier] [commande [arguments...]]
:exmp.
:p.:hp7.Description:ehp7.
:p.Affiche et modifie les partitions des disques durs. L'application FDISKPM fait la m&ec.me chose dans une fen&ec.tre.
:h2 res=166 id=C_FIND.FIND
:i1.FIND
:p.:hp2.FIND:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
FIND "cha&ic.ne" [fichier] [/I] [/N] [/V]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2./I:ehp2.
:pd.sans tenir compte des majuscules
:pt.:hp2./N:ehp2.
:pd.num&ea.rote les lignes
:pt.:hp2./V:ehp2.
:pd.affiche les lignes qui ne contiennent pas la cha&ic.ne
:eparml.
:p.:hp7.Description:ehp7.
:p.Cherche une cha&ic.ne dans un fichier ou dans la sortie d'une autre commande.
:p.:hp7.Exemple:ehp7.
:xmp.
TYPE C&colon.\CONFIG.SYS | FIND "IFS"
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_SORT.SORT:elink., :link reftype=hd refid=C_MORE.MORE:elink..
:h2 res=167 id=C_FORMAT.FORMAT
:i1.FORMAT
:p.:hp2.FORMAT:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
FORMAT unit&ea.&colon. [/FS&colon.syst&eg.me] [/V&colon.nom] [/Q] [/F&colon.taille] [/Y]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2./FS:ehp2.
:pd.syst&eg.me de fichiers &colon. HPFS, FAT32 ou NTFS
:pt.:hp2./V:ehp2.
:pd.nom de volume
:pt.:hp2./Q:ehp2.
:pd.formatage rapide
:pt.:hp2./Y:ehp2.
:pd.sans confirmation
:eparml.
:p.:hp7.Description:ehp7.
:p.Formate une unit&ea.. Toutes les donn&ea.es de l'unit&ea. sont perdues.
:p.:hp7.Exemple:ehp7.
:xmp.
FORMAT D&colon. /FS&colon.HPFS /V&colon.DONNEES
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_LABEL.LABEL:elink., :link reftype=hd refid=C_CHKDSK.CHKDSK:elink..
:h2 res=168 id=C_FSACCESS.FSACCESS
:i1.FSACCESS
:p.:hp2.FSACCESS:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
FSACCESS [!] lettre
:exmp.
:p.:hp7.Description:ehp7.
:p.Donne (ou retire avec !) aux sessions DOS l'acc&eg.s &ag. une unit&ea. d'OS2-Zero.
:h2 res=169 id=C_GIT.GIT
:i1.GIT
:i1.Zero Git
:i1.gestion de versions
:p.:hp2.GIT:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
GIT [-C dossier] [-c nom=valeur] commande [arguments]
GIT help [commande]
GIT /?
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=24 break=fit compact.
:pt.:hp2.init, clone:ehp2.
:pd.cr&ea.e un d&ea.p&oc.t ; copie un d&ea.p&oc.t distant (http, https, git&colon.//)
:pt.:hp2.add, rm, mv, status:ehp2.
:pd.zone de travail
:pt.:hp2.commit, log, diff, show:ehp2.
:pd.historique
:pt.:hp2.branch, switch, merge, rebase:ehp2.
:pd.branches et fusions
:pt.:hp2.fetch, pull, push, remote:ehp2.
:pd.collaboration
:pt.:hp2.help:ehp2.
:pd.aide en fran&cc.ais (git commande -h &colon. aide d'une commande)
:eparml.
:p.:hp7.Description:ehp7.
:p.Zero Git &colon. la commande git d'OS2-Zero, compatible avec git (d&ea.p&oc.ts .git lus et &ea.crits par le git d'origine, m&ec.mes options, m&ec.mes sorties, m&ec.mes codes de retour). git citool et git gui lancent le Client GitHub (GITCLI.EXE). GIT /? donne la m&ec.me aide que GIT help.
:p.:hp7.Exemple:ehp7.
:xmp.
GIT clone https&colon.//github.com/gladir/OS2-0
GIT status
GIT commit -a -m "Correction"
:exmp.
:p.Tapez :hp2.GIT /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_SVN.SVN:elink..
:h2 res=170 id=C_GRAFTABL.GRAFTABL
:i1.GRAFTABL
:p.:hp2.GRAFTABL:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
GRAFTABL [/STA | /STATUS]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2./STATUS:ehp2.
:pd.indique si une table est d&ea.j&ag. charg&ea.e
:eparml.
:p.:hp7.Description:ehp7.
:p.Charge en m&ea.moire la table des caract&eg.res 128 &ag. 255 des modes graphiques (sessions DOS).
:p.Tapez :hp2.GRAFTABL /?:ehp2. pour l'aide compl&eg.te.
:h2 res=171 id=C_GREP.GREP
:i1.GREP
:i1.expressions r&ea.guli&eg.res
:i1.chercher
:p.:hp2.GREP:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
GREP [options] motif [fichier...]
GREP [options] -e motif [-e motif...] [-f fichier] [fichier...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-E, -F:ehp2.
:pd.expression &ea.tendue ; cha&ic.ne fixe
:pt.:hp2.-i:ehp2.
:pd.sans distinction des majuscules
:pt.:hp2.-v:ehp2.
:pd.lignes sans le motif
:pt.:hp2.-w, -x:ehp2.
:pd.mot entier ; ligne enti&eg.re
:pt.:hp2.-n, -c:ehp2.
:pd.num&ea.ros de ligne ; nombre de lignes
:pt.:hp2.-l, -L:ehp2.
:pd.fichiers avec ou sans le motif
:pt.:hp2.-A N, -B N, -C N:ehp2.
:pd.lignes de contexte apr&eg.s, avant, les deux
:pt.:hp2.-r:ehp2.
:pd.dossier et sous-dossiers
:eparml.
:p.:hp7.Description:ehp7.
:p.Cherche des motifs (expressions r&ea.guli&eg.res) dans des fichiers. Sans fichier, GREP lit l'entr&ea.e standard (DIR | GREP -i ".exe$"). Les jokers sont accept&ea.s.
:p.:hp7.Exemple:ehp7.
:xmp.
GREP -n Begin *.PAS
GREP -r -i "OS2-Zero" C&colon.\DOCS
:exmp.
:p.Tapez :hp2.GREP /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_FIND.FIND:elink., :link reftype=hd refid=C_WC.WC:elink..
:h2 res=172 id=C_HOST.HOST
:i1.HOST
:i1.DNS
:p.:hp2.HOST:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
HOST nom
:exmp.
:p.:hp7.Description:ehp7.
:p.Affiche l'adresse IP d'un nom (serveur DNS de la configuration DHCP ou IP_DNS de CONFIG.SYS).
:p.:hp7.Exemple:ehp7.
:xmp.
HOST www.gladir.com
:exmp.
:p.Tapez :hp2.HOST (sans param&eg.tre):ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_PING.PING:elink., :link reftype=hd refid=C_IPCONFIG.IPCONFIG:elink..
:h2 res=173 id=C_IFCONFIG.IFCONFIG
:i1.IFCONFIG
:i1.interface r&ea.seau
:p.:hp2.IFCONFIG:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
IFCONFIG [lan0] [/RENEW]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2./RENEW:ehp2.
:pd.nouvelle demande d'adresse (DHCP)
:eparml.
:p.:hp7.Description:ehp7.
:p.Affiche l'&ea.tat et la configuration de l'interface r&ea.seau lan0 (carte, lien, adresses).
:p.Tapez :hp2.IFCONFIG /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_IPCONFIG.IPCONFIG:elink..
:h2 res=174 id=C_IPCONFIG.IPCONFIG
:i1.IPCONFIG
:i1.adresse IP
:i1.DHCP
:p.:hp2.IPCONFIG:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
IPCONFIG [/ALL] [/RENEW]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2./ALL:ehp2.
:pd.affiche tous les d&ea.tails de la configuration
:pt.:hp2./RENEW:ehp2.
:pd.renouvelle l'adresse IP (nouvelle demande DHCP)
:eparml.
:p.:hp7.Description:ehp7.
:p.Affiche la configuration IP de l'ordinateur.
:p.:hp7.Exemple:ehp7.
:xmp.
IPCONFIG /ALL
:exmp.
:p.Tapez :hp2.IPCONFIG /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_IFCONFIG.IFCONFIG:elink., :link reftype=hd refid=C_PING.PING:elink..
:h2 res=175 id=C_JOIN.JOIN
:i1.JOIN
:p.:hp2.JOIN:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
JOIN unit&ea.&colon. unit&ea.&colon.\r&ea.pertoire
JOIN unit&ea.&colon. /D
:exmp.
:p.:hp7.Description:ehp7.
:p.Joint une unit&ea. &ag. un r&ea.pertoire d'une autre unit&ea. &colon. le r&ea.pertoire donne acc&eg.s au contenu de l'unit&ea..
:p.Voir aussi : :link reftype=hd refid=C_SUBST.SUBST:elink., :link reftype=hd refid=C_TRUENAME.TRUENAME:elink..
:h2 res=176 id=C_KEYB.KEYB
:i1.KEYB
:p.:hp2.KEYB:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
KEYB [xx[,[yyy][,[unit&ea.&colon.][chemin]fichier]]] [/E] [/ID&colon.nnn]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.xx:ehp2.
:pd.code du clavier (FR, CF, US, GR...)
:pt.:hp2.yyy:ehp2.
:pd.page de codes
:eparml.
:p.:hp7.Description:ehp7.
:p.Choisit la disposition du clavier. Sans param&eg.tre, la disposition actuelle est affich&ea.e.
:p.:hp7.Exemple:ehp7.
:xmp.
KEYB CF
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_CHCP.CHCP:elink..
:h2 res=177 id=C_KEYS.KEYS
:i1.KEYS
:p.:hp2.KEYS:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
KEYS [ON | OFF | LIST]
:exmp.
:p.:hp7.Description:ehp7.
:p.Active la m&ea.moire des commandes de CMD.EXE (fl&eg.ches haut et bas) ou affiche les commandes gard&ea.es.
:h2 res=178 id=C_LABEL.LABEL
:i1.LABEL
:p.:hp2.LABEL:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
LABEL [unit&ea.&colon.][nom]
:exmp.
:p.:hp7.Description:ehp7.
:p.Affiche ou change le nom de volume d'une unit&ea..
:p.Voir aussi : :link reftype=hd refid=C_VOL.VOL:elink., :link reftype=hd refid=C_FORMAT.FORMAT:elink..
:h2 res=179 id=C_LHICE.LHICE
:i1.LHICE
:i1.archives ICE
:i1.LHarc
:p.:hp2.LHICE:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
LHICE commande [/options...] archive[.ICE] [fichiers...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.a, u, m, f:ehp2.
:pd.ajoute ; met &ag. jour ; d&ea.place ; rafra&ic.chit
:pt.:hp2.d:ehp2.
:pd.supprime des fichiers de l'archive
:pt.:hp2.e, x:ehp2.
:pd.extrait des fichiers
:pt.:hp2.p:ehp2.
:pd.affiche sur la sortie standard
:pt.:hp2.l, v:ehp2.
:pd.liste les fichiers (v &colon. d&ea.taill&ea.e)
:pt.:hp2.t:ehp2.
:pd.teste l'int&ea.grit&ea. (CRC)
:pt.:hp2./m:ehp2.
:pd.pas de confirmation (oui &ag. tout)
:pt.:hp2./x:ehp2.
:pd.noms avec r&ea.pertoire
:eparml.
:p.:hp7.Description:ehp7.
:p.Cr&ea.e, lit et extrait les archives LHarc/ICE (m&ea.thode -lh1-).
:p.:hp7.Exemple:ehp7.
:xmp.
LHICE a SAUVE *.TXT
LHICE x SAUVE
:exmp.
:p.Tapez :hp2.LHICE /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_ARJ.ARJ:elink., :link reftype=hd refid=C_UNZIP.UNZIP:elink..
:h2 res=180 id=C_LINK.LINK
:i1.LINK
:i1.&ea.diteur de liens
:p.:hp2.LINK:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
LINK objets[+objets...] [,ex&ea.cutable [,carte [,biblioth&eg.ques [,fichier.DEF]]]] [;]
LINK @fichier_r&ea.ponse
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=16 break=fit compact.
:pt.:hp2./FORMAT&colon.DOS:ehp2.
:pd.MS-DOS .EXE (MZ) ; /FORMAT&colon.COM &colon. .COM
:pt.:hp2./FORMAT&colon.NE:ehp2.
:pd.OS/2 1.x 16 bits
:pt.:hp2./FORMAT&colon.LX:ehp2.
:pd.OS/2 2.x et Warp 32 bits
:pt.:hp2./FORMAT&colon.PE:ehp2.
:pd.Windows 32 bits
:pt.:hp2./MAP[&colon.fichier]:ehp2.
:pd.carte avec les symboles publics
:pt.:hp2./STACK&colon.n:ehp2.
:pd.taille de la pile
:pt.:hp2./DEF&colon.fichier:ehp2.
:pd.fichier de d&ea.finitions (.DEF)
:pt.:hp2./PMTYPE&colon.PM|VIO|NOVIO:ehp2.
:pd.type d'application OS/2
:eparml.
:p.:hp7.Description:ehp7.
:p.&Ea.diteur de liens OMF (syntaxe de LINK de Microsoft et de LINK386 d'OS/2) &colon. programmes MS-DOS, OS/2 1.x et 2.x, Windows. Sans option, le format est choisi par le .DEF, sinon par les objets (segments USE32 &colon. LX, USE16 &colon. MS-DOS).
:p.:hp7.Exemple:ehp7.
:xmp.
LINK PROG.OBJ,PROG.EXE;
:exmp.
:p.Tapez :hp2.LINK /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_MASM.MASM:elink., :link reftype=hd refid=C_EXE2BIN.EXE2BIN:elink..
:h2 res=181 id=C_MAKEINI.MAKEINI
:i1.MAKEINI
:p.:hp2.MAKEINI:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
MAKEINI fichier.INI fichier.RC
:exmp.
:p.:hp7.Description:ehp7.
:p.Cr&ea.e ou compl&eg.te un fichier de profil (.INI) &ag. partir d'un fichier de ressources texte.
:p.:hp7.Exemple:ehp7.
:xmp.
MAKEINI OS2.INI INI.RC
:exmp.
:h2 res=182 id=C_MASM.MASM
:i1.MASM
:i1.assembleur
:p.:hp2.MASM:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
MASM [options] source[.ASM] [obj[.OBJ] [lst[.LST] [crf]]]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2./L:ehp2.
:pd.produit le listing .LST
:pt.:hp2./ML, /MX:ehp2.
:pd.labels ; publics et externes sensibles &ag. la casse
:pt.:hp2./W0 /W1 /W2:ehp2.
:pd.niveau des avertissements
:pt.:hp2./I chemin:ehp2.
:pd.r&ea.pertoire de recherche des INCLUDE
:pt.:hp2./Dsym[=val]:ehp2.
:pd.d&ea.finit un symbole
:pt.:hp2./Z:ehp2.
:pd.affiche la ligne source de chaque erreur
:eparml.
:p.:hp7.Description:ehp7.
:p.Macro-assembleur 8086 compatible MASM 5.x &colon. produit un objet OMF (.OBJ) pour LINK.
:p.:hp7.Exemple:ehp7.
:xmp.
MASM PROG.ASM;
LINK PROG;
:exmp.
:p.Tapez :hp2.MASM /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_LINK.LINK:elink., :link reftype=hd refid=C_EXE2BIN.EXE2BIN:elink..
:h2 res=183 id=C_MEM.MEM
:i1.MEM
:p.:hp2.MEM:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
MEM [/CLASSIFY | /DEBUG | /FREE | /MODULE programme] [/PAGE]
:exmp.
:p.:hp7.Description:ehp7.
:p.Affiche l'utilisation de la m&ea.moire &colon. m&ea.moire totale, libre, et celle des processus et des modules.
:p.:hp7.Exemple:ehp7.
:xmp.
MEM /FREE
:exmp.
:h2 res=244 id=C_ML.ML
:i1.ML
:i1.assembleur
:p.:hp2.ML:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ML [options] fichier.asm ... [/link options]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=16 break=fit compact.
:pt.:hp2./c:ehp2.
:pd.assemble seulement (objet COFF)
:pt.:hp2./Fo fichier:ehp2.
:pd.nom de l'objet
:pt.:hp2./Fl[fichier]:ehp2.
:pd.listing
:pt.:hp2./I chemin:ehp2.
:pd.r&ea.pertoire des INCLUDE
:pt.:hp2./link /OUT&colon.fichier:ehp2.
:pd.nom de l'ex&ea.cutable (aussi /SUBSYSTEM&colon., /ENTRY&colon., /STACK&colon.)
:eparml.
:p.:hp7.Description:ehp7.
:p.Assembleur 80386 compatible avec MASM 6 (ML.EXE), port&ea. du d&ea.p&oc.t DEV-COOLS &colon. .386, .MODEL FLAT, PROC USES, LOCAL, INVOKE ; produit directement un ex&ea.cutable PE32 console qui s'ex&ea.cute dans OS2-Zero. Exemples 386HELLO.ASM, 386FIBO.ASM et 386FACT.ASM dans C&colon.\ASMDEV.
:p.Code de retour 0 (succ&eg.s), 1 (erreurs d'assemblage) ou 2 (ligne de commande ou fichier). Les erreurs ont la forme FICHIER(ligne) &colon. erreur &colon. texte, que lit Assembler Developer.
:p.:hp7.Exemple:ehp7.
:xmp.
ML 386HELLO.ASM
386HELLO
:exmp.
:p.Tapez :hp2.ML /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_MASM.MASM:elink., :link reftype=hd refid=C_LINK.LINK:elink..
:h2 res=184 id=C_MODE.MODE
:i1.MODE
:p.:hp2.MODE:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
MODE [p&ea.riph&ea.rique] [/STATUS]
MODE COMn[&colon.] d&ea.bit[,parit&ea.[,donn&ea.es[,arr&ec.t[,r]]]]
MODE COMn BAUD=b PARITY=p DATA=d STOP=s RETRY=r
MODE LPTn[&colon.] colonnes[,lignes[,r]]  |  MODE LPTn=COMm
MODE CON RATE=r DELAY=d
MODE CON CODEPAGE PREPARE=((cp,cp) fichier.DCP) | SELECT=cp | REFRESH | /STATUS
MODE CO80 | BW80 | MONO
:exmp.
:p.:hp7.Description:ehp7.
:p.R&eg.gle les ports s&ea.rie et parall&eg.les et le mode de l'&ea.cran de la session.
:p.:hp7.Exemple:ehp7.
:xmp.
MODE COM1 9600,N,8,1
MODE LPT1=COM2
MODE CON RATE=20 DELAY=2
:exmp.
:p.L'&ea.cran texte reste en 80 colonnes et 25 lignes &colon. 40 colonnes, 43 et 50 lignes sont refus&ea.s.
:h2 res=185 id=C_MODULA2C.MODULA2C
:i1.MODULA2C
:i1.Modula-2
:i1.compilateur Modula-2
:p.:hp2.MODULA2C:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
MODULA2C [options] fichier.mod [autres .def/.mod]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=16 break=fit compact.
:pt.:hp2./T&colon.OS2:ehp2.
:pd.ex&ea.cutable LX 32 bits pour OS/2 et OS2-Zero (d&ea.faut)
:pt.:hp2./T&colon.WIN:ehp2.
:pd.ex&ea.cutable PE 32 bits pour Windows (console) et OS2-Zero
:pt.:hp2./T&colon.DOS:ehp2.
:pd.ex&ea.cutable MZ 8086 pour MS-DOS
:pt.:hp2./O&colon.fichier:ehp2.
:pd.nom de l'ex&ea.cutable
:pt.:hp2./I&colon.r&ea.p:ehp2.
:pd.r&ea.pertoire des modules import&ea.s
:pt.:hp2./SYNTAX:ehp2.
:pd.analyse seulement, sans ex&ea.cutable
:pt.:hp2./NOCHECKS:ehp2.
:pd.sans contr&oc.les &ag. l'ex&ea.cution (indices, intervalles, NIL...)
:pt.:hp2./V, /TIME:ehp2.
:pd.d&ea.tails des &ea.tapes, dur&ea.e de chaque &ea.tape
:eparml.
:p.:hp7.Description:ehp7.
:p.Compilateur Modula-2 pour OS/2, Windows et DOS. Les modules sont cherch&ea.s dans le r&ea.pertoire du source, puis dans ceux de /I&colon. (Nom.DEF et Nom.MOD). Biblioth&eg.que int&ea.gr&ea.e &colon. InOut, RealInOut, Terminal, Strings, MathLib, FileSystem... et les modules ISO (STextIO, SWholeIO...).
:p.:hp7.Exemple:ehp7.
:xmp.
MODULA2C HELLO.MOD
MODULA2C /T&colon.WIN /O&colon.CALC.EXE CALC.MOD
:exmp.
:p.Tapez :hp2.MODULA2C /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_ADAC.ADAC:elink., :link reftype=hd refid=C_CSC.CSC:elink..
:h2 res=186 id=C_MORE.MORE
:i1.MORE
:p.:hp2.MORE:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
MORE < fichier
commande | MORE
:exmp.
:p.:hp7.Description:ehp7.
:p.Affiche un texte page par page.
:p.:hp7.Exemple:ehp7.
:xmp.
DIR C&colon.\OS2 | MORE
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_TYPE.TYPE:elink., :link reftype=hd refid=C_SORT.SORT:elink., :link reftype=hd refid=C_FIND.FIND:elink..
:h2 res=187 id=C_MOVE.MOVE
:i1.MOVE
:p.:hp2.MOVE:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
MOVE source destination
:exmp.
:p.:hp7.Description:ehp7.
:p.D&ea.place un fichier, ou renomme un fichier ou un r&ea.pertoire.
:p.:hp7.Exemple:ehp7.
:xmp.
MOVE C&colon.\LETTRE.TXT C&colon.\DOCS
:exmp.
:p.Tapez :hp2.MOVE /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_COPY.COPY:elink., :link reftype=hd refid=C_REN.REN:elink..
:h2 res=188 id=C_NET.NET
:i1.NET
:i1.lecteurs r&ea.seau
:i1.NET USE
:p.:hp2.NET:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
NET USE
NET USE lettre&colon. \\serveur\partage [motdepasse | *] [/USER&colon.[domaine\]nom]
NET USE * \\serveur\partage ...
NET USE lettre&colon. /DELETE
:exmp.
:p.:hp7.Description:ehp7.
:p.G&eg.re les lecteurs r&ea.seau (SMB.IFS, VBOXSF.IFS). Sans param&eg.tre apr&eg.s USE, liste les lecteurs ; * prend la premi&eg.re lettre libre ; \\VBOXSVR\partage donne un dossier partag&ea. de VirtualBox.
:p.:hp7.Exemple:ehp7.
:xmp.
NET USE Z&colon. \\SERVEUR\PUBLIC /USER&colon.INVITE
NET USE Z&colon. /DELETE
:exmp.
:p.Tapez :hp2.NET (sans param&eg.tre):ehp2. pour l'aide compl&eg.te.
:h2 res=189 id=C_NODE.NODE
:i1.NODE
:i1.JavaScript
:i1.Zero Node.js
:p.:hp2.NODE:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
NODE [options] [script.js] [arguments]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-e script:ehp2.
:pd.&ea.value le script
:pt.:hp2.-p script:ehp2.
:pd.&ea.value et affiche le r&ea.sultat
:pt.:hp2.-c:ehp2.
:pd.v&ea.rifie la syntaxe sans ex&ea.cuter
:pt.:hp2.-i:ehp2.
:pd.entre toujours dans la boucle interactive (REPL)
:pt.:hp2.-v:ehp2.
:pd.version de Node.js ; --zero-version &colon. version de Zero Node.js
:eparml.
:p.:hp7.Description:ehp7.
:p.Zero Node.js &colon. moteur JavaScript (ECMAScript 2023) et environnement compatible Node.js v22. Sans script, NODE ouvre la boucle interactive.
:p.:hp7.Exemple:ehp7.
:xmp.
NODE APP.JS
NODE -p "1+2"
:exmp.
:p.Tapez :hp2.NODE --help:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_NPM.NPM:elink., :link reftype=hd refid=C_NPX.NPX:elink..
:h2 res=190 id=C_NPM.NPM
:i1.NPM
:i1.paquets Node.js
:p.:hp2.NPM:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
NPM commande [arguments]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.install [paquet]:ehp2.
:pd.installe les d&ea.pendances du projet, ou un paquet
:pt.:hp2.test:ehp2.
:pd.lance les essais du projet
:pt.:hp2.run nom:ehp2.
:pd.lance le script nom de package.json
:pt.:hp2.commande -h:ehp2.
:pd.aide d'une commande ; -l &colon. toutes les commandes
:eparml.
:p.:hp7.Description:ehp7.
:p.Gestionnaire de paquets de Zero Node.js, compatible npm 10.
:p.:hp7.Exemple:ehp7.
:xmp.
NPM init -y
NPM install lodash
:exmp.
:p.Tapez :hp2.NPM /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_NODE.NODE:elink., :link reftype=hd refid=C_NPX.NPX:elink..
:h2 res=191 id=C_NPX.NPX
:i1.NPX
:p.:hp2.NPX:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
NPX [options] paquet[@version] [arguments]
:exmp.
:p.:hp7.Description:ehp7.
:p.Ex&ea.cute la commande d'un paquet npm (compatible npx de npm 10) &colon. les arguments sont traduits comme par npx, puis NPM.EXE est lanc&ea. avec exec.
:p.:hp7.Exemple:ehp7.
:xmp.
NPX cowsay Bonjour
:exmp.
:p.Tapez :hp2.NPX -h:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_NPM.NPM:elink., :link reftype=hd refid=C_NODE.NODE:elink..
:h2 res=246 id=C_OBERONC.OBERONC
:i1.OBERONC
:i1.Oberon
:i1.compilateur Oberon
:p.:hp2.OBERONC:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
OBERONC [options] fichier.obn [autres modules .obn]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=16 break=fit compact.
:pt.:hp2./T&colon.OS2:ehp2.
:pd.ex&ea.cutable LX 32 bits pour OS/2 et OS2-Zero (d&ea.faut)
:pt.:hp2./T&colon.WIN:ehp2.
:pd.ex&ea.cutable PE 32 bits pour Windows (console) et OS2-Zero
:pt.:hp2./T&colon.DOS:ehp2.
:pd.ex&ea.cutable MZ 8086 pour MS-DOS
:pt.:hp2./O&colon.fichier:ehp2.
:pd.nom de l'ex&ea.cutable
:pt.:hp2./I&colon.r&ea.p:ehp2.
:pd.r&ea.pertoire des modules import&ea.s
:pt.:hp2./SYNTAX:ehp2.
:pd.analyse seulement, sans ex&ea.cutable
:pt.:hp2./NOCHECKS:ehp2.
:pd.sans contr&oc.les &ag. l'ex&ea.cution (indices, NIL, gardes de type...)
:pt.:hp2./V, /TIME:ehp2.
:pd.d&ea.tails des &ea.tapes, dur&ea.e de chaque &ea.tape
:eparml.
:p.:hp7.Description:ehp7.
:p.Compilateur Oberon (Oberon, Oberon-2 et Oberon-07) pour OS/2, Windows et DOS. Les modules import&ea.s sont cherch&ea.s dans le r&ea.pertoire du source, puis dans ceux de /I&colon.. Biblioth&eg.que int&ea.gr&ea.e &colon. Out, In, Files, Math, MathL, Strings, Input (Oakwood), Err, Args, Bit, Timer, Random, Conv, Heap, DynLink, Coroutines. Exemples dans C&colon.\OBERON.
:p.:hp7.Exemple:ehp7.
:xmp.
OBERONC HELLO.OBN
OBERONC /T&colon.WIN /O&colon.DESSINW.EXE DESSIN.OBN
:exmp.
:p.Tapez :hp2.OBERONC /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_MODULA2C.MODULA2C:elink., :link reftype=hd refid=C_ADAC.ADAC:elink..
:h2 res=192 id=C_OS2PC.OS2PC
:i1.OS2PC
:i1.compilateur Pascal
:p.:hp2.OS2PC:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
OS2PC [options] source.pas [sortie.EXE] [options]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=12 break=fit compact.
:pt.:hp2.-COS2:ehp2.
:pd.programme OS2-Zero 32 bits (d&ea.faut)
:pt.:hp2.-COS2LX:ehp2.
:pd.programme LX pour OS/2 (Warp 3/4) et OS2-Zero
:pt.:hp2.-CD:ehp2.
:pd.programme MS-DOS 16 bits
:pt.:hp2.-CW32:ehp2.
:pd.programme Windows 32 bits
:pt.:hp2.-obj, -asm:ehp2.
:pd.objet COFF seulement ; liste .ASM en plus
:pt.:hp2.-tp1 ... -tp8:ehp2.
:pd.version de Turbo Pascal vis&ea.e (d&ea.faut -tp7)
:pt.:hp2.-D<syms>:ehp2.
:pd.symboles conditionnels
:pt.:hp2.-Q:ehp2.
:pd.silencieux
:eparml.
:p.:hp7.Description:ehp7.
:p.Compilateur Pascal d'OS2-Zero (d&ea.riv&ea. de TPCW32), celui qui compile tout le syst&eg.me &colon. noyau, DLL, programmes OS/2, et aussi des programmes MS-DOS, Windows et de plusieurs ordinateurs 8 bits et 68000.
:p.:hp7.Exemple:ehp7.
:xmp.
OS2PC -Q BONJOUR.PAS BONJOUR.EXE
:exmp.
:p.Tapez :hp2.OS2PC /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_PASCAL4.PASCAL4:elink..
:h2 res=245 id=C_OS9ASM.OS9ASM
:i1.OS9ASM
:i1.assembleur
:p.:hp2.OS9ASM:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
OS9ASM fichier [O[=nom]] [L] [S] [C] [Dnn] [Wnn] [#nK]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=16 break=fit compact.
:pt.:hp2.O[=nom]:ehp2.
:pd.module OS-9 (.obj)
:pt.:hp2.L:ehp2.
:pd.listing sur la sortie standard
:pt.:hp2.S:ehp2.
:pd.table des symboles
:eparml.
:p.:hp7.Description:ehp7.
:p.Assembleur du Motorola 6809 compatible avec l'assembleur Microware d'OS-9 (ASM.PAS du d&ea.p&oc.t DEV-COOLS) ; produit des modules OS-9. Exemples 69HELLO.A69 et 69FIBO.A69 dans C&colon.\ASMDEV.
:p.Code de retour 0 (succ&eg.s), 1 (erreurs d'assemblage) ou 2 (ligne de commande ou fichier). Les erreurs ont la forme FICHIER(ligne) &colon. erreur &colon. texte, que lit Assembler Developer.
:p.:hp7.Exemple:ehp7.
:xmp.
OS9ASM 69HELLO.A69 O
:exmp.
:p.Tapez :hp2.OS9ASM /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_MASM.MASM:elink., :link reftype=hd refid=C_LINK.LINK:elink..
:h2 res=193 id=C_PASCAL4.PASCAL4
:i1.PASCAL4
:i1.Pascal/4
:i1.ABAP/4
:p.:hp2.PASCAL4:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
PASCAL4 [options] source[.P4] [sortie.EXE]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=12 break=fit compact.
:pt.:hp2./P:ehp2.
:pd.traduit seulement (programme Pascal source.PAS)
:pt.:hp2./K:ehp2.
:pd.garde le programme Pascal traduit
:pt.:hp2./S:ehp2.
:pd.v&ea.rifie la syntaxe seulement
:pt.:hp2./C&colon.chemin:ehp2.
:pd.compilateur OS2PC &ag. utiliser
:pt.:hp2./LX:ehp2.
:pd.ex&ea.cutable LX (OS/2 d'origine) au lieu de PE
:pt.:hp2./D&colon.sym:ehp2.
:pd.d&ea.finit un symbole de compilation
:pt.:hp2./Q, /V:ehp2.
:pd.silencieux ; d&ea.tails
:eparml.
:p.:hp7.Description:ehp7.
:p.Compilateur Pascal/4 &colon. Pascal &ea.tendu aux instructions de gestion d'ABAP/4. Le source est traduit en Pascal, puis compil&ea. par OS2PC.
:p.:hp7.Exemple:ehp7.
:xmp.
PASCAL4 RAPPORT.P4
:exmp.
:p.Tapez :hp2.PASCAL4 /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_OS2PC.OS2PC:elink..
:h2 res=194 id=C_PATCH.PATCH
:i1.PATCH
:p.:hp2.PATCH:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
PATCH [unit&ea.&colon.][chemin]nomfich.suf [/A]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2./A:ehp2.
:pd.applique les corrections sans confirmation
:eparml.
:p.:hp7.Description:ehp7.
:p.Applique les corrections d'un fichier de correctifs &ag. des programmes.
:h2 res=195 id=C_PING.PING
:i1.PING
:i1.ICMP
:p.:hp2.PING:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
PING h&oc.te [nombre]
:exmp.
:p.:hp7.Description:ehp7.
:p.Envoie des demandes d'&ea.cho ICMP (56 octets, une par seconde, 4 par d&ea.faut) &ag. un h&oc.te (nom ou adresse a.b.c.d) et affiche les r&ea.ponses (temps aller-retour, TTL) et le bilan.
:p.:hp7.Exemple:ehp7.
:xmp.
PING 10.0.2.2
PING www.gladir.com 10
:exmp.
:p.Tapez :hp2.PING (sans param&eg.tre):ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_HOST.HOST:elink., :link reftype=hd refid=C_IPCONFIG.IPCONFIG:elink..
:h2 res=251 id=C_CSCRIPT.CSCRIPT
:i1.CSCRIPT
:i1.VBScript
:p.:hp2.CSCRIPT:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
CSCRIPT [options] script.vbs [arguments]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.//B:ehp2.
:pd.mode lot : pas de messages d'erreur ni de questions
:pt.:hp2.//Nologo:ehp2.
:pd.n'affiche pas la banni&eg.re
:pt.:hp2.//T&colon.n:ehp2.
:pd.d&ea.lai maximal d'ex&ea.cution en secondes
:pt.:hp2.arguments:ehp2.
:pd.transmis au script (WScript.Arguments.Count et WScript.Arguments(n))
:eparml.
:p.:hp7.Description:ehp7.
:p.H&oc.te de script VBScript en mode console, compatible Windows Script Host 5.812 (portage de la commande CSCRIPT de DEV-COOLS) : Dim, ReDim, If, Select Case, For, For Each, Do, While, Sub, Function, On Error Resume Next, 67 fonctions et les objets WScript et Err.
:p.Code de sortie : celui de WScript.Quit, 1 en cas d'erreur ou de fichier introuvable.
:p.:hp7.Exemple:ehp7.
:xmp.
CD C&colon.\CSCRIPT
CSCRIPT //Nologo 14SELECT.VBS
CSCRIPT 12ARGS.VBS un deux
:exmp.
:p.Tapez :hp2.CSCRIPT //?:ehp2. pour l'aide compl&eg.te.
:h2 res=250 id=C_PSCRIPT.PSCRIPT
:i1.PSCRIPT
:i1.PascalScript
:p.:hp2.PSCRIPT:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
PSCRIPT script.psc [arguments]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.script.psc:ehp2.
:pd.fichier PascalScript &ag. ex&ea.cuter
:pt.:hp2.arguments:ehp2.
:pd.transmis au script (WScript.Arguments.Count et WScript.Arguments.Item(n))
:eparml.
:p.:hp7.Description:ehp7.
:p.Interpr&eg.te un script PascalScript en mode console (portage de la commande PSCRIPT de DEV-COOLS). Une instruction par ligne : affectation, If/Then/Else, For/To/DownTo, While, Repeat/Until, Case/Of, Try/Except, Exit, proc&ea.dures et fonctions (Var, Const, Result).
:p.Fonctions int&ea.gr&ea.es : IntToStr, FloatToStr, VarToStr, Length, Low, High, UpperCase, LowerCase, Copy, Pos, SetLength, Write, WriteLn et l'objet WScript (Echo, Arguments, ScriptName, FullName). Code de sortie 1 si le fichier est introuvable ou en cas d'erreur d'ex&ea.cution.
:p.:hp7.Exemple:ehp7.
:xmp.
CD C&colon.\PSCRIPT
PSCRIPT 08FONCT.PSC
PSCRIPT 10ARGS.PSC un deux
:exmp.
:p.Tapez :hp2.PSCRIPT /?:ehp2. pour l'aide compl&eg.te.
:h2 res=196 id=C_PYTHON3.PYTHON3
:i1.PYTHON3
:i1.Python
:p.:hp2.PYTHON3:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
PYTHON3 [option] ... [-c cmd | -m module | fichier | -] [arguments]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-c cmd:ehp2.
:pd.programme pass&ea. en cha&ic.ne
:pt.:hp2.-m module:ehp2.
:pd.ex&ea.cute un module de la biblioth&eg.que comme un script
:pt.:hp2.-i:ehp2.
:pd.interactif apr&eg.s l'ex&ea.cution du script
:pt.:hp2.-q:ehp2.
:pd.sans les messages de version au d&ea.marrage
:pt.:hp2.-V:ehp2.
:pd.version
:eparml.
:p.:hp7.Description:ehp7.
:p.Interpr&ea.teur Python 3. Sans fichier, PYTHON3 ouvre la boucle interactive (>>>).
:p.:hp7.Exemple:ehp7.
:xmp.
PYTHON3 SCRIPT.PY
PYTHON3 -c "print(2**100)"
:exmp.
:p.Tapez :hp2.PYTHON3 /?:ehp2. pour l'aide compl&eg.te.
:h2 res=197 id=C_QBASIC.QBASIC
:i1.QBASIC
:p.:hp2.QBASIC:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
QBASIC [/B] [/EDITOR] [/G] [/H] [/MBF] [/NOHI] [[/RUN] [unit&ea.&colon.][chemin]fichier]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2./B:ehp2.
:pd.noir et blanc
:pt.:hp2./EDITOR:ehp2.
:pd.&ea.diteur de texte seulement
:pt.:hp2./G:ehp2.
:pd.&ea.criture rapide sur l'&ea.cran
:pt.:hp2./H:ehp2.
:pd.le plus grand nombre de lignes de l'&ea.cran
:pt.:hp2./MBF:ehp2.
:pd.nombres en format binaire Microsoft
:pt.:hp2./NOHI:ehp2.
:pd.&ea.cran sans haute intensit&ea.
:pt.:hp2./RUN:ehp2.
:pd.ex&ea.cute le programme d&eg.s son chargement
:eparml.
:p.:hp7.Description:ehp7.
:p.Environnement de programmation en BASIC.
:p.:hp7.Exemple:ehp7.
:xmp.
QBASIC /RUN JEU.BAS
:exmp.
:h2 res=198 id=C_REPLACE.REPLACE
:i1.REPLACE
:p.:hp2.REPLACE:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
REPLACE source destination [/P]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2./P:ehp2.
:pd.demande une confirmation avant de remplacer
:eparml.
:p.:hp7.Description:ehp7.
:p.Remplace les fichiers du r&ea.pertoire de destination par ceux de la source.
:p.:hp7.Exemple:ehp7.
:xmp.
REPLACE A&colon.\*.DOC C&colon.\DOCS
:exmp.
:p.Tapez :hp2.REPLACE /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_COPY.COPY:elink., :link reftype=hd refid=C_XCOPY.XCOPY:elink..
:h2 res=199 id=C_RESTORE.RESTORE
:i1.RESTORE
:p.:hp2.RESTORE:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
RESTORE unit&ea._source&colon. [unit&ea._cible&colon.][chemin]nomfich [/S] [/P] [/M] [/N]
:exmp.
:p.:hp7.Description:ehp7.
:p.R&ea.tablit des fichiers sauvegard&ea.s par BACKUP.
:p.Voir aussi : :link reftype=hd refid=C_BACKUP.BACKUP:elink..
:h2 res=252 id=C_RUSTC.RUSTC
:i1.RUSTC
:i1.Rust
:i1.compilateur Rust
:p.:hp2.RUSTC:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
RUSTC [options] fichier.rs
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=16 break=fit compact.
:pt.:hp2./T&colon.OS2:ehp2.
:pd.ex&ea.cutable LX 32 bits pour OS/2 et OS2-Zero (d&ea.faut)
:pt.:hp2./T&colon.WIN:ehp2.
:pd.ex&ea.cutable PE 32 bits pour Windows (console) et OS2-Zero
:pt.:hp2./T&colon.DOS:ehp2.
:pd.ex&ea.cutable MZ 8086 pour MS-DOS
:pt.:hp2./O&colon.fichier, -o fichier:ehp2.
:pd.nom de l'ex&ea.cutable
:pt.:hp2./D&colon.NOM, --cfg NOM:ehp2.
:pd.activer une condition cfg
:pt.:hp2.--edition 2015|2018|2021:ehp2.
:pd.&ea.dition du langage (2021 par d&ea.faut)
:pt.:hp2.-O:ehp2.
:pd.optimiser
:pt.:hp2./SYNTAX:ehp2.
:pd.analyse et v&ea.rifications seulement, sans ex&ea.cutable
:pt.:hp2./NOWARN, -A warnings:ehp2.
:pd.sans avertissements
:pt.:hp2./NOCHECKS:ehp2.
:pd.sans contr&oc.les &ag. l'ex&ea.cution (d&ea.bordements, indices)
:pt.:hp2.--version, -V:ehp2.
:pd.version du compilateur
:pt.:hp2./V, /TIME:ehp2.
:pd.d&ea.tails des &ea.tapes, dur&ea.e de chaque &ea.tape
:eparml.
:p.:hp7.Description:ehp7.
:p.Compilateur Rust (&ea.dition 2021) pour OS/2, Windows et DOS &colon. propri&ea.t&ea. et emprunts (erreurs E0382, E0502, E0384...), traits et g&ea.n&ea.riques, enum et match, it&ea.rateurs et fermetures, Vec, String, HashMap, Option et Result, modules (mod nom; lu dans nom.rs). La biblioth&eg.que std de base est int&ea.gr&ea.e ; pas de crates externes. Un programme qui panique se termine avec le code 101. Exemples dans C&colon.\RUST.
:p.:hp7.Code de sortie:ehp7.
:p.0 compilation r&ea.ussie, 1 erreurs de compilation, 2 ligne de commande ou fichier introuvable.
:p.:hp7.Exemple:ehp7.
:xmp.
RUSTC BONJOUR.RS
RUSTC /T&colon.WIN -o COLLECT.EXE COLLECT.RS
:exmp.
:p.Tapez :hp2.RUSTC /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_CPPC.CPPC:elink., :link reftype=hd refid=C_CSC.CSC:elink..
:h2 res=200 id=C_SETVER.SETVER
:i1.SETVER
:p.:hp2.SETVER:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
SETVER [unit&ea.&colon.chemin]
SETVER [unit&ea.&colon.chemin] fichier n.nn
SETVER [unit&ea.&colon.chemin] fichier /DELETE [/QUIET]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.fichier n.nn:ehp2.
:pd.version de DOS annonc&ea.e au programme
:pt.:hp2./DELETE:ehp2.
:pd.retire le programme de la table
:pt.:hp2./QUIET:ehp2.
:pd.sans message
:eparml.
:p.:hp7.Description:ehp7.
:p.Affiche ou modifie la table des versions de DOS annonc&ea.es aux programmes des sessions DOS.
:p.:hp7.Exemple:ehp7.
:xmp.
SETVER ANCIEN.EXE 5.00
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_SHARE.SHARE:elink..
:h2 res=201 id=C_SHARE.SHARE
:i1.SHARE
:p.:hp2.SHARE:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
SHARE [/F&colon.espace] [/L&colon.verrous]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2./F:ehp2.
:pd.espace r&ea.serv&ea. aux noms des fichiers partag&ea.s (octets)
:pt.:hp2./L:ehp2.
:pd.nombre de verrous
:eparml.
:p.:hp7.Description:ehp7.
:p.Active le contr&oc.le du partage des fichiers dans le noyau &colon. modes de partage d'OS/2 pour tous les syst&eg.mes de fichiers (et les sessions DOS), espace des noms et nombre de r&ea.gions verrouill&ea.es limit&ea.s. Sans param&eg.tre, affiche l'&ea.tat et les fichiers ouverts.
:h2 res=202 id=C_SORT.SORT
:i1.SORT
:p.:hp2.SORT:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
SORT [/R] fichier
commande | SORT [/R]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2./R:ehp2.
:pd.ordre inverse
:eparml.
:p.:hp7.Description:ehp7.
:p.Trie les lignes d'un texte.
:p.:hp7.Exemple:ehp7.
:xmp.
DIR /B | SORT
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_FIND.FIND:elink., :link reftype=hd refid=C_MORE.MORE:elink..
:h2 res=203 id=C_SQLCMD.SQLCMD
:i1.SQLCMD
:i1.SQL Server
:i1.MDF
:p.:hp2.SQLCMD:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
SQLCMD [-S fichier.mdf] [options]
SQLCMD --createmdf[=fichier.mdf]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=16 break=fit compact.
:pt.:hp2.-S fichier.mdf:ehp2.
:pd.fichier MDF &ag. ouvrir (d&ea.faut &colon. master.mdf)
:pt.:hp2.-d base:ehp2.
:pd.nom de la base de donn&ea.es
:pt.:hp2.-q "requ&ec.te":ehp2.
:pd.ex&ea.cute une requ&ec.te et quitte
:pt.:hp2.-i script.sql:ehp2.
:pd.ex&ea.cute un script SQL et quitte
:pt.:hp2.-o sortie.txt:ehp2.
:pd.redirige la sortie vers un fichier
:pt.:hp2.--vertical:ehp2.
:pd.une colonne par ligne
:pt.:hp2.--createmdf:ehp2.
:pd.cr&ea.e un fichier master.mdf vide
:eparml.
:p.:hp7.Description:ehp7.
:p.SQL Server en ligne de commande, sur des fichiers .MDF. Sans -q ni -i, SQLCMD est interactif.
:p.:hp7.Exemple:ehp7.
:xmp.
SQLCMD -S VENTES.MDF -q "SELECT * FROM CLIENTS"
:exmp.
:p.Tapez :hp2.SQLCMD /?:ehp2. pour l'aide compl&eg.te.
:h2 res=204 id=C_SUBST.SUBST
:i1.SUBST
:p.:hp2.SUBST:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
SUBST [unit&ea.1&colon. [unit&ea.2&colon.]chemin]
SUBST unit&ea.1&colon. /D
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.unit&ea.1&colon.:ehp2.
:pd.nouvelle unit&ea.
:pt.:hp2.chemin:ehp2.
:pd.r&ea.pertoire qu'elle repr&ea.sente
:pt.:hp2./D:ehp2.
:pd.supprime la substitution
:eparml.
:p.:hp7.Description:ehp7.
:p.Fait d'un r&ea.pertoire une unit&ea.. Sans param&eg.tre, les substitutions sont affich&ea.es.
:p.:hp7.Exemple:ehp7.
:xmp.
SUBST X&colon. C&colon.\TRAVAIL\PROJET
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_JOIN.JOIN:elink., :link reftype=hd refid=C_TRUENAME.TRUENAME:elink..
:h2 res=205 id=C_SVN.SVN
:i1.SVN
:i1.Subversion
:i1.Zero SVN
:p.:hp2.SVN:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
SVN sous-commande [options] [param&eg.tres]
SVN help [sous-commande]
SVN /?
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=24 break=fit compact.
:pt.:hp2.checkout (co):ehp2.
:pd.extrait une copie de travail
:pt.:hp2.update (up):ehp2.
:pd.met &ag. jour la copie de travail
:pt.:hp2.commit (ci):ehp2.
:pd.envoie les modifications
:pt.:hp2.add, delete, move, copy:ehp2.
:pd.ajoute, supprime, d&ea.place, copie
:pt.:hp2.status, diff, log, info:ehp2.
:pd.&ea.tat, diff&ea.rences, historique, informations
:pt.:hp2.help:ehp2.
:pd.aide en fran&cc.ais (help sous-commande)
:eparml.
:p.:hp7.Description:ehp7.
:p.Zero SVN &colon. client Subversion 1.14 en ligne de commande (svn&colon.//, http&colon.//, https&colon.//), avec les m&ec.mes options et les m&ec.mes sorties que svn. SVN /? donne la m&ec.me aide que SVN help.
:p.:hp7.Exemple:ehp7.
:xmp.
SVN checkout svn&colon.//serveur/projet/trunk PROJET
SVN commit -m "Correction"
:exmp.
:p.Tapez :hp2.SVN /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_GIT.GIT:elink..
:h2 res=206 id=C_SYS.SYS
:i1.SYS
:i1.fichiers syst&eg.me
:i1.image de disque
:i1.amorce
:p.:hp2.SYS:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
SYS [source&colon.] [destination&colon.] [/IMG&colon.fichier]
    [/FORMAT&colon.FAT12|FAT16] [/DOS&colon.famille]
    [/NOBOOT] [/ACTIVE[&colon.N]] [/INFO]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=16 break=fit compact.
:pt.:hp2.source&colon.:ehp2.
:pd.unit&ea. source des fichiers syst&eg.me (d&ea.faut &colon. r&ea.pertoire courant)
:pt.:hp2.destination&colon.:ehp2.
:pd.unit&ea. cible (omise si /IMG&colon. est donn&ea.)
:pt.:hp2./IMG&colon.fichier:ehp2.
:pd.&ea.crit les fichiers syst&eg.me dans une image de disque au lieu d'une unit&ea. r&ea.elle &colon. image brute .IMG ou VHD fixe (VirtualBox). TeleDisk (.TD0), VHD dynamique et VMDK sparse ne sont lus que par UNDISKPC &colon. les convertir d'abord en .IMG brute
:pt.:hp2./FORMAT&colon.FAT12:ehp2.
:pd.formate la partition cible en FAT12 avant le transfert
:pt.:hp2./FORMAT&colon.FAT16:ehp2.
:pd.formate la partition cible en FAT16 avant le transfert ; si l'image n'a pas de MBR, un MBR avec une seule partition couvrant toute l'image est cr&ea.&ea.
:pt.:hp2./DOS&colon.famille:ehp2.
:pd.famille de DOS (d&ea.faut &colon. MS-DOS), voir la Description
:pt.:hp2./NOBOOT:ehp2.
:pd.ne r&ea.&ea.crit pas le secteur d'amorce de l'image apr&eg.s le transfert (/FORMAT en cr&ea.e d&ea.j&ag. un correct)
:pt.:hp2./ACTIVE[&colon.N]:ehp2.
:pd.marque la partition N (1 &ag. 4, d&ea.faut 1) active (amor&cc.able) dans le MBR et d&ea.sactive les autres ; utile pour les images de disque dur &ag. plusieurs partitions
:pt.:hp2./INFO:ehp2.
:pd.analyse l'image et affiche le type de partition, le secteur d'amorce, le BPB, le type de FAT et le DOS install&ea., sans rien &ea.crire
:eparml.
:p.:hp7.Description:ehp7.
:p.Transf&eg.re les fichiers syst&eg.me sur un disque ou dans une image de disque, pour le rendre amor&cc.able. Familles reconnues par /DOS&colon. (fichiers transf&ea.r&ea.s) &colon.
:dl tsize=10 break=fit compact.
:dt.MS-DOS
:dd.IO.SYS, MSDOS.SYS, COMMAND.COM
:dt.PC-DOS
:dd.IBMBIO.COM, IBMDOS.COM, COMMAND.COM
:dt.DR-DOS
:dd.IBMBIO.COM, IBMDOS.COM, COMMAND.COM
:dt.FreeDOS
:dd.KERNEL.SYS, COMMAND.COM
:dt.RxDOS
:dd.RXDOSBIO.SYS, RXDOS.SYS, COMMAND.COM
:dt.Win95
:dd.IO.SYS, MSDOS.SYS, COMMAND.COM (MS-DOS 7)
:dt.PTS-DOS
:dd.PTSBIO.SYS, PTSDOS.SYS, COMMAND.COM
:dt.OS/2
:dd.OS2BOOT, OS2LDR, OS2KRNL
:dt.WinNT
:dd.NTLDR, NTDETECT.COM, BOOT.INI (NT, 2000, XP)
:edl.
:p.Avec /IMG&colon., les fichiers syst&eg.me sont lus dans le r&ea.pertoire courant (ou dans source&colon.), puis &ea.crits dans le r&ea.pertoire racine FAT12 ou FAT16 de l'image, avec l'allocation des unit&ea.s et la mise &ag. jour de toutes les copies de la FAT. FAT32 n'est pas accept&ea. par SYS.
:p.:hp7.Exemple:ehp7.
:xmp.
SYS /IMG&colon.DOS.IMG /FORMAT&colon.FAT12
SYS /IMG&colon.DISQUE.IMG /DOS&colon.FreeDOS /ACTIVE&colon.1
SYS /IMG&colon.DOS.IMG /INFO
:exmp.
:p.Tapez :hp2.SYS /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_FORMAT.FORMAT:elink., :link reftype=hd refid=C_DISKPC.DISKPC:elink., :link reftype=hd refid=C_UNDISKPC.UNDISKPC:elink., :link reftype=hd refid=C_FDISK.FDISK:elink..
:h2 res=207 id=C_TRACEFMT.TRACEFMT
:i1.TRACEFMT
:p.:hp2.TRACEFMT:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
TRACEFMT [/F&colon.fichier]
:exmp.
:p.:hp7.Description:ehp7.
:p.Affiche le contenu de la m&ea.moire tampon de tra&cc.age (TRACE, TRACEBUF=), dans l'ordre inverse chronologique (le plus r&ea.cent d'abord).
:p.Voir aussi : :link reftype=hd refid=C_TRACE.TRACE:elink., :link reftype=hd refid=C_TRACEBUF.TRACEBUF=:elink..
:h2 res=208 id=C_TREE.TREE
:i1.TREE
:p.:hp2.TREE:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
TREE [r&ea.pertoire]
:exmp.
:p.:hp7.Description:ehp7.
:p.Affiche l'arborescence des r&ea.pertoires.
:p.:hp7.Exemple:ehp7.
:xmp.
TREE C&colon.\
:exmp.
:h2 res=209 id=C_UNDELETE.UNDELETE
:i1.UNDELETE
:p.:hp2.UNDELETE:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
UNDELETE [[unit&ea.&colon.]chemin]nomfich [/L] [/S] [/A] [/F]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2./L:ehp2.
:pd.liste les fichiers r&ea.cup&ea.rables sans les r&ea.cup&ea.rer
:pt.:hp2./S:ehp2.
:pd.inclut les sous-r&ea.pertoires
:pt.:hp2./A:ehp2.
:pd.r&ea.cup&eg.re tous les fichiers sans confirmation
:pt.:hp2./F:ehp2.
:pd.d&ea.truit d&ea.finitivement les fichiers supprim&ea.s
:eparml.
:p.:hp7.Description:ehp7.
:p.R&ea.cup&eg.re des fichiers supprim&ea.s (gard&ea.s dans le r&ea.pertoire donn&ea. par la variable DELDIR).
:p.:hp7.Exemple:ehp7.
:xmp.
UNDELETE C&colon.\TRAVAIL\*.TXT /L
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_DEL.DEL:elink..
:h2 res=210 id=C_UNDISKPC.UNDISKPC
:i1.UNDISKPC
:i1.extraire une image de disque
:p.:hp2.UNDISKPC:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
UNDISKPC image.img [destination] [/V]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.image.img:ehp2.
:pd.image de disque &colon. brute (IMG), TeleDisk (TD0), VirtualBox (VDI, VHD) ou VMware (VMDK)
:pt.:hp2.destination:ehp2.
:pd.r&ea.pertoire cible
:pt.:hp2./V:ehp2.
:pd.affiche chaque fichier extrait, le format, les partitions et le BPB
:eparml.
:p.:hp7.Description:ehp7.
:p.Extrait les fichiers d'une image de disque PC (FAT12, FAT16, FAT32, et HPFS en lecture). Les noms longs VFAT sont ignor&ea.s &colon. les noms 8.3 sont utilis&ea.s.
:p.:hp7.Exemple:ehp7.
:xmp.
UNDISKPC DOS.IMG C&colon.\DOS
:exmp.
:p.Tapez :hp2.UNDISKPC /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_DISKPC.DISKPC:elink., :link reftype=hd refid=C_SYS.SYS:elink..
:h2 res=211 id=C_UNPACK.UNPACK
:i1.UNPACK
:p.:hp2.UNPACK:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
UNPACK [unit&ea.&colon.[chemin]]nomfich [unit&ea.&colon.[chemin]] [/V] [/F] [/N&colon.nomfich]
UNPACK nomfich /SHOW
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2./V:ehp2.
:pd.v&ea.rifie les fichiers &ea.crits
:pt.:hp2./F:ehp2.
:pd.accept&ea. sans effet
:pt.:hp2./N:ehp2.
:pd.n'extrait que les fichiers de ce nom (jokers * et ?)
:pt.:hp2./SHOW:ehp2.
:pd.affiche le contenu du fichier compact&ea.
:eparml.
:p.:hp7.Description:ehp7.
:p.D&ea.compacte les fichiers compact&ea.s des disquettes d'installation.
:p.:hp7.Exemple:ehp7.
:xmp.
UNPACK A&colon.\PMWIN.DL@ C&colon.\OS2\DLL
:exmp.
:h2 res=212 id=C_UNZIP.UNZIP
:i1.UNZIP
:i1.archives ZIP
:i1.ZIP
:p.:hp2.UNZIP:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
UNZIP [options] archive.ZIP
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-l, -v:ehp2.
:pd.liste les fichiers (v &colon. d&ea.taill&ea.e)
:pt.:hp2.-t:ehp2.
:pd.teste les fichiers
:pt.:hp2.-d r&ea.p:ehp2.
:pd.r&ea.pertoire de destination
:pt.:hp2.-x motif:ehp2.
:pd.exclut des fichiers
:pt.:hp2.-o, -n:ehp2.
:pd.&ea.crase toujours ; n'&ea.crase jamais
:pt.:hp2.-j:ehp2.
:pd.ignore les chemins
:pt.:hp2.-P mot:ehp2.
:pd.mot de passe (ZipCrypto)
:eparml.
:p.:hp7.Description:ehp7.
:p.Liste, teste et extrait les archives ZIP &colon. m&ea.thodes store, shrink, reduce, implode, deflate, Deflate64, BZIP2, LZMA, Zstandard...
:p.:hp7.Exemple:ehp7.
:xmp.
UNZIP -d C&colon.\JEUX JEUX.ZIP
UNZIP -l JEUX.ZIP
:exmp.
:p.Tapez :hp2.UNZIP /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_ARJ.ARJ:elink., :link reftype=hd refid=C_LHICE.LHICE:elink., :link reftype=hd refid=C_UNPACK.UNPACK:elink..
:h2 res=213 id=C_VIEW.VIEW
:i1.VIEW
:p.:hp2.VIEW:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
VIEW [unit&ea.&colon.][chemin]nomfich[+nomfich...] [sujet]
VIEW /sujet
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.nomfich:ehp2.
:pd.document en ligne ; sans extension, .INF est ajout&ea.e
:pt.:hp2.sujet:ehp2.
:pd.mot cherch&ea. dans l'index puis dans les titres
:pt.:hp2./sujet:ehp2.
:pd.cherche le sujet dans les documents de BOOKSHELF
:eparml.
:p.:hp7.Description:ehp7.
:p.Affiche un document en ligne (.INF) ou un fichier d'aide (.HLP). Le document est cherch&ea. dans le r&ea.pertoire courant, puis dans les r&ea.pertoires de la variable BOOKSHELF, puis dans C&colon.\. Plusieurs documents reli&ea.s par + s'affichent ensemble.
:p.:hp7.Exemple:ehp7.
:xmp.
VIEW CMDREF
VIEW CMDREF COPY
VIEW /MEM
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_SET.SET:elink..
:h2 res=214 id=C_VMDISK.VMDISK
:i1.VMDISK
:p.:hp2.VMDISK:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
VMDISK unit&ea._source [unit&ea._cible][chemin]nomfich
VMDISK unit&ea._source unit&ea._cible chemin nomfich
:exmp.
:p.:hp7.Description:ehp7.
:p.Copie une disquette (360 Ko &ag. 2,88 Mo) dans un fichier image brut, secteur par secteur. Les r&ea.pertoires du chemin sont cr&ea.&ea.s au besoin. L'image sert &ag. la Virtualisation, &ag. la Copie de disque et &ag. XDFCOPY.
:p.:hp7.Exemple:ehp7.
:xmp.
VMDISK A&colon. C&colon.\DOS.IMG
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_DISKCOPY.DISKCOPY:elink., :link reftype=hd refid=C_XDFCOPY.XDFCOPY:elink..
:h2 res=215 id=C_WC.WC
:i1.WC
:i1.compter les lignes
:p.:hp2.WC:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
WC [-l] [-w] [-c] [-m] [-L] [fichier(s)]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-l:ehp2.
:pd.compte les lignes
:pt.:hp2.-w:ehp2.
:pd.compte les mots
:pt.:hp2.-c:ehp2.
:pd.compte les octets
:pt.:hp2.-m:ehp2.
:pd.compte les caract&eg.res (sans les CR des fins de ligne)
:pt.:hp2.-L:ehp2.
:pd.longueur de la plus longue ligne
:eparml.
:p.:hp7.Description:ehp7.
:p.Compte les lignes, les mots et les octets de fichiers (jokers accept&ea.s) ou de l'entr&ea.e standard. Sans option &colon. lignes, mots et octets. Les options s'&ea.crivent aussi avec /.
:p.:hp7.Exemple:ehp7.
:xmp.
WC -l *.PAS
DIR | WC -l
:exmp.
:p.Tapez :hp2.WC /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_GREP.GREP:elink., :link reftype=hd refid=C_FIND.FIND:elink..
:h2 res=216 id=C_WGET.WGET
:i1.WGET
:i1.t&ea.l&ea.charger
:p.:hp2.WGET:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
WGET http[s]&colon.//h&oc.te[&colon.port]/chemin [fichier]
:exmp.
:p.:hp7.Description:ehp7.
:p.T&ea.l&ea.charge une page ou un fichier par HTTP ou HTTPS (TLS 1.3 ou 1.2, certificat non v&ea.rifi&ea.). La r&ea.ponse (ligne d'&ea.tat et en-t&ec.tes) est affich&ea.e ; le contenu est &ea.crit dans le fichier donn&ea., sinon dans le nom du chemin.
:p.:hp7.Exemple:ehp7.
:xmp.
WGET http&colon.//10.0.2.2&colon.8000/PROG.ZIP
:exmp.
:p.Tapez :hp2.WGET (sans param&eg.tre):ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_CURL.CURL:elink..
:h2 res=217 id=C_XCOPY.XCOPY
:i1.XCOPY
:p.:hp2.XCOPY:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
XCOPY source destination [/S] [/E] [/A] [/P] [/W]
:exmp.
:p.:hp7.Description:ehp7.
:p.Copie des fichiers et des r&ea.pertoires.
:p.:hp7.Exemple:ehp7.
:xmp.
XCOPY C&colon.\TRAVAIL D&colon.\COPIE /S
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_COPY.COPY:elink..
:h2 res=218 id=C_XDFCOPY.XDFCOPY
:i1.XDFCOPY
:p.:hp2.XDFCOPY:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
XDFCOPY unit&ea._source fichier_image unit&ea._cible
XDFCOPY unit&ea._source fichier_image
XDFCOPY fichier_image unit&ea._cible
:exmp.
:p.:hp7.Description:ehp7.
:p.Copie une disquette par un fichier image &colon. disquette vers image, image vers disquette (v&ea.rifi&ea.e piste par piste), ou les deux &ag. la suite. Le pilote de disquettes d'OS2-Zero ne lit que les secteurs de 512 octets &colon. une vraie disquette XDF (1,86 Mo) est refus&ea.e.
:p.:hp7.Exemple:ehp7.
:xmp.
XDFCOPY A&colon. C&colon.\VMB\X.IMG A&colon.
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_DISKCOPY.DISKCOPY:elink., :link reftype=hd refid=C_VMDISK.VMDISK:elink..
:h2 res=219 id=C_ZPSHELL.ZPSHELL
:i1.ZPSHELL
:i1.Zero PowerSheller
:i1.PowerShell
:p.:hp2.ZPSHELL:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ZPSHELL [-NoLogo] [-NoProfile] [-NoExit] [-Command texte] [-File script.ps1 [arguments]]
ZPSHELL script.ps1 [arguments]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Command texte:ehp2.
:pd.ex&ea.cute la commande puis termine (sauf -NoExit)
:pt.:hp2.-File script:ehp2.
:pd.ex&ea.cute un script .PS1
:pt.:hp2.-NoLogo:ehp2.
:pd.sans le titre
:pt.:hp2.-NoProfile:ehp2.
:pd.sans le profil
:eparml.
:p.:hp7.Description:ehp7.
:p.Zero PowerSheller &colon. interpr&ea.teur de commandes &ag. objets (langage et applets &ag. la PowerShell). Les applets produisent des objets que le tube (|) passe &ag. la suivante. Dans l'interpr&ea.teur, Get-Help et Get-Command donnent l'aide.
:p.:hp7.Exemple:ehp7.
:xmp.
ZPSHELL -Command "Get-ChildItem C&colon.\ | Sort-Object Length"
:exmp.
:p.Tapez :hp2.ZPSHELL /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_CMD.CMD:elink., :link reftype=hd refid=C_BASH.BASH:elink..
:h1 res=220 id=CONFIG.Instructions de CONFIG.SYS
:i1.CONFIG.SYS
:p.Le fichier C&colon.\CONFIG.SYS est lu au d&ea.marrage par le noyau. Chaque ligne est une instruction de la forme MOT=valeur. Les changements valent au prochain d&ea.marrage.
:h2 res=221 id=C_CODEPAGE.CODEPAGE=
:i1.CODEPAGE=
:p.:hp2.CODEPAGE=:ehp2. (instruction de CONFIG.SYS)
:p.:hp7.Syntaxe:ehp7.
:xmp.
CODEPAGE=principale[,secondaire]
:exmp.
:p.:hp7.Description:ehp7.
:p.Pr&ea.pare les pages de codes du syst&eg.me (437, 850, 863...). CHCP passe de l'une &ag. l'autre.
:p.:hp7.Exemple:ehp7.
:xmp.
CODEPAGE=850,863
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_CHCP.CHCP:elink., :link reftype=hd refid=C_COUNTRY.COUNTRY=:elink..
:h2 res=222 id=C_COUNTRY.COUNTRY=
:i1.COUNTRY=
:p.:hp2.COUNTRY=:ehp2. (instruction de CONFIG.SYS)
:p.:hp7.Syntaxe:ehp7.
:xmp.
COUNTRY=code[,[unit&ea.&colon.][chemin]COUNTRY.SYS]
:exmp.
:p.:hp7.Description:ehp7.
:p.Choisit le pays &colon. formats de la date, de l'heure et des nombres (2 Canada fran&cc.ais, 33 France, 1 &Ea.tats-Unis).
:p.:hp7.Exemple:ehp7.
:xmp.
COUNTRY=002
:exmp.
:h2 res=223 id=C_DUMPPROCESS.DUMPPROCESS=
:i1.DUMPPROCESS=
:p.:hp2.DUMPPROCESS=:ehp2. (instruction de CONFIG.SYS)
:p.:hp7.Syntaxe:ehp7.
:xmp.
DUMPPROCESS=unit&ea.
:exmp.
:p.:hp7.Description:ehp7.
:p.&Ea.crit un vidage du processus sur l'unit&ea. donn&ea.e lorsqu'un programme est arr&ec.t&ea. par une erreur (TRAP).
:p.Voir aussi : :link reftype=hd refid=C_TRAPDUMP.TRAPDUMP=:elink., :link reftype=hd refid=C_CREATEDD.CREATEDD:elink..
:h2 res=224 id=C_IFS.IFS=
:i1.IFS=
:p.:hp2.IFS=:ehp2. (instruction de CONFIG.SYS)
:p.:hp7.Syntaxe:ehp7.
:xmp.
IFS=[unit&ea.&colon.][chemin]fichier.IFS [param&eg.tres]
:exmp.
:p.:hp7.Description:ehp7.
:p.Charge un syst&eg.me de fichiers installable &colon. HPFS.IFS, NTFS.IFS, FAT32.IFS, SMB.IFS, VBOXSF.IFS (8 au plus).
:p.:hp7.Exemple:ehp7.
:xmp.
IFS=C&colon.\HPFS.IFS /CACHE&colon.2048
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_CACHE.CACHE:elink., :link reftype=hd refid=C_FORMAT.FORMAT:elink..
:h2 res=225 id=C_LIBPATH.LIBPATH=
:i1.LIBPATH=
:p.:hp2.LIBPATH=:ehp2. (instruction de CONFIG.SYS)
:p.:hp7.Syntaxe:ehp7.
:xmp.
LIBPATH=[unit&ea.&colon.]chemin[;...]
:exmp.
:p.:hp7.Description:ehp7.
:p.R&ea.pertoires o&ug. le noyau cherche les biblioth&eg.ques de liens dynamiques (DLL).
:p.:hp7.Exemple:ehp7.
:xmp.
LIBPATH=.;C&colon.\;C&colon.\DLL
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_LIBPATH.LIBPATH:elink..
:h2 res=226 id=C_MAXWAIT.MAXWAIT=
:i1.MAXWAIT=
:p.:hp2.MAXWAIT=:ehp2. (instruction de CONFIG.SYS)
:p.:hp7.Syntaxe:ehp7.
:xmp.
MAXWAIT=x
:exmp.
:p.:hp7.Description:ehp7.
:p.Temps (en secondes, de 1 &ag. 255) au bout duquel une t&ac.che qui attend le processeur voit sa priorit&ea. augment&ea.e.
:p.:hp7.Exemple:ehp7.
:xmp.
MAXWAIT=3
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_TIMESLICE.TIMESLICE=:elink..
:h2 res=227 id=C_MEMMAN.MEMMAN=
:i1.MEMMAN=
:p.:hp2.MEMMAN=:ehp2. (instruction de CONFIG.SYS)
:p.:hp7.Syntaxe:ehp7.
:xmp.
MEMMAN=SWAP | NOSWAP[,PROTECT]
:exmp.
:p.:hp7.Description:ehp7.
:p.R&eg.gle la gestion de la m&ea.moire virtuelle (fichier d'&ea.change).
:h2 res=228 id=C_PROTSHELL.PROTSHELL=
:i1.PROTSHELL=
:p.:hp2.PROTSHELL=:ehp2. (instruction de CONFIG.SYS)
:p.:hp7.Syntaxe:ehp7.
:xmp.
PROTSHELL=[unit&ea.&colon.][chemin]programme
:exmp.
:p.:hp7.Description:ehp7.
:p.Programme lanc&ea. au d&ea.marrage comme interface du syst&eg.me (PMSHELL.EXE, le bureau).
:p.:hp7.Exemple:ehp7.
:xmp.
PROTSHELL=C&colon.\PMSHELL.EXE
:exmp.
:h2 res=229 id=C_RUN.RUN=
:i1.RUN=
:p.:hp2.RUN=:ehp2. (instruction de CONFIG.SYS)
:p.:hp7.Syntaxe:ehp7.
:xmp.
RUN=[unit&ea.&colon.][chemin]programme [param&eg.tres]
:exmp.
:p.:hp7.Description:ehp7.
:p.Lance un programme en arri&eg.re-plan pendant le d&ea.marrage.
:p.Voir aussi : :link reftype=hd refid=C_DETACH.DETACH:elink..
:h2 res=230 id=C_SET.SET
:i1.SET
:i1.BOOKSHELF
:p.:hp2.SET:ehp2. (instruction de CONFIG.SYS)
:p.:hp7.Syntaxe:ehp7.
:xmp.
SET variable=valeur
:exmp.
:p.:hp7.Description:ehp7.
:p.Fixe une variable de l'environnement de tous les programmes (PATH, DPATH, BOOKSHELF, HELP, TEMP...).
:p.:hp7.Exemple:ehp7.
:xmp.
SET BOOKSHELF=C&colon.\;C&colon.\BOOK
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_PATH.PATH:elink., :link reftype=hd refid=C_SETLOCAL.SETLOCAL:elink..
:h2 res=231 id=C_THREADS.THREADS=
:i1.THREADS=
:p.:hp2.THREADS=:ehp2. (instruction de CONFIG.SYS)
:p.:hp7.Syntaxe:ehp7.
:xmp.
THREADS=x
:exmp.
:p.:hp7.Description:ehp7.
:p.Nombre maximal de fils d'ex&ea.cution (t&ac.ches) du syst&eg.me. Le noyau d'OS2-Zero a au plus 128 t&ac.ches &colon. une valeur plus grande est ramen&ea.e &ag. 128. MEM affiche la valeur.
:p.:hp7.Exemple:ehp7.
:xmp.
THREADS=128
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_TIMESLICE.TIMESLICE=:elink., :link reftype=hd refid=C_MAXWAIT.MAXWAIT=:elink..
:h2 res=232 id=C_TIMESLICE.TIMESLICE=
:i1.TIMESLICE=
:p.:hp2.TIMESLICE=:ehp2. (instruction de CONFIG.SYS)
:p.:hp7.Syntaxe:ehp7.
:xmp.
TIMESLICE=x[,y]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.x:ehp2.
:pd.tranche minimale en millisecondes (32 au moins)
:pt.:hp2.y:ehp2.
:pd.tranche maximale (65536 au plus)
:eparml.
:p.:hp7.Description:ehp7.
:p.Dur&ea.e des tranches de temps de l'ordonnanceur (30 ms sans cette ligne). MEM affiche la valeur.
:p.:hp7.Exemple:ehp7.
:xmp.
TIMESLICE=32,64
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_MAXWAIT.MAXWAIT=:elink., :link reftype=hd refid=C_THREADS.THREADS=:elink..
:h2 res=233 id=C_TRACEBUF.TRACEBUF=
:i1.TRACEBUF=
:p.:hp2.TRACEBUF=:ehp2. (instruction de CONFIG.SYS)
:p.:hp7.Syntaxe:ehp7.
:xmp.
TRACEBUF=x
:exmp.
:p.:hp7.Description:ehp7.
:p.Taille de la m&ea.moire tampon de tra&cc.age, en tranches de 4 Ko (voir TRACE et TRACEFMT).
:p.:hp7.Exemple:ehp7.
:xmp.
TRACEBUF=63
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_TRACE.TRACE:elink., :link reftype=hd refid=C_TRACEFMT.TRACEFMT:elink..
:h2 res=234 id=C_TRAPDUMP.TRAPDUMP=
:i1.TRAPDUMP=
:p.:hp2.TRAPDUMP=:ehp2. (instruction de CONFIG.SYS)
:p.:hp7.Syntaxe:ehp7.
:xmp.
TRAPDUMP=[HF,unit&ea.&colon. | EF,unit&ea.&colon. | LS,unit&ea.&colon.]
TRAPDUMP=ON[,unit&ea.&colon.] | OFF | R0[,unit&ea.&colon.]
:exmp.
:p.:hp7.Description:ehp7.
:p.&Ea.crit un clich&ea. du syst&eg.me (registres, pile, processus, THREADS et TIMESLICE, derniers &ea.v&ea.nements du tra&cc.age) dans unit&ea.&colon.\TRAPDUMP.nnn lors d'une trappe &colon. ON toute trappe, HF (ou R0) celles du code du syst&eg.me, EF les exceptions des programmes. LS ajoute les alertes du noyau (messages SYSnnnn) &ag. unit&ea.&colon.\TRAPLOG.TXT. Unit&ea. par d&ea.faut &colon. C&colon..
:p.Voir aussi : :link reftype=hd refid=C_DUMPPROCESS.DUMPPROCESS=:elink., :link reftype=hd refid=C_CREATEDD.CREATEDD:elink..
:euserdoc.
