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
:h2 res=143 id=C_APPEND.APPEND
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
:h2 res=144 id=C_ATTRIB.ATTRIB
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
:h2 res=145 id=C_BACKUP.BACKUP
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
:h2 res=146 id=C_CACHE.CACHE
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
:h2 res=147 id=C_CHKDSK.CHKDSK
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
:h2 res=148 id=C_COMP.COMP
:i1.COMP
:p.:hp2.COMP:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
COMP fichier1 fichier2 [/A] [/C] [/D] [/L] [/M]
:exmp.
:p.:hp7.Description:ehp7.
:p.Compare deux fichiers et affiche leurs diff&ea.rences.
:h2 res=149 id=C_CREATEDD.CREATEDD
:i1.CREATEDD
:p.:hp2.CREATEDD:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
CREATEDD [unit&ea.&colon.] [/F&colon.taille] [/Y]
:exmp.
:p.:hp7.Description:ehp7.
:p.Pr&ea.pare une disquette ou une unit&ea. pour recevoir le vidage de la m&ea.moire (TRAPDUMP, DUMPPROCESS).
:p.Voir aussi : :link reftype=hd refid=C_TRAPDUMP.TRAPDUMP=:elink..
:h2 res=150 id=C_DISKCOPY.DISKCOPY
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
:h2 res=151 id=C_FDISK.FDISK
:i1.FDISK
:p.:hp2.FDISK:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
FDISK [/DISK&colon.n] [fichier] [commande [arguments...]]
:exmp.
:p.:hp7.Description:ehp7.
:p.Affiche et modifie les partitions des disques durs. L'application FDISKPM fait la m&ec.me chose dans une fen&ec.tre.
:h2 res=152 id=C_FIND.FIND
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
:h2 res=153 id=C_FORMAT.FORMAT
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
:h2 res=154 id=C_FSACCESS.FSACCESS
:i1.FSACCESS
:p.:hp2.FSACCESS:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
FSACCESS [!] lettre
:exmp.
:p.:hp7.Description:ehp7.
:p.Donne (ou retire avec !) aux sessions DOS l'acc&eg.s &ag. une unit&ea. d'OS2-Zero.
:h2 res=155 id=C_JOIN.JOIN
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
:h2 res=156 id=C_KEYB.KEYB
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
:h2 res=157 id=C_KEYS.KEYS
:i1.KEYS
:p.:hp2.KEYS:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
KEYS [ON | OFF | LIST]
:exmp.
:p.:hp7.Description:ehp7.
:p.Active la m&ea.moire des commandes de CMD.EXE (fl&eg.ches haut et bas) ou affiche les commandes gard&ea.es.
:h2 res=158 id=C_LABEL.LABEL
:i1.LABEL
:p.:hp2.LABEL:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
LABEL [unit&ea.&colon.][nom]
:exmp.
:p.:hp7.Description:ehp7.
:p.Affiche ou change le nom de volume d'une unit&ea..
:p.Voir aussi : :link reftype=hd refid=C_VOL.VOL:elink., :link reftype=hd refid=C_FORMAT.FORMAT:elink..
:h2 res=159 id=C_MAKEINI.MAKEINI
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
:h2 res=160 id=C_MEM.MEM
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
:h2 res=161 id=C_MODE.MODE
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
:h2 res=162 id=C_MORE.MORE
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
:h2 res=163 id=C_PATCH.PATCH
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
:h2 res=164 id=C_QBASIC.QBASIC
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
:h2 res=165 id=C_RESTORE.RESTORE
:i1.RESTORE
:p.:hp2.RESTORE:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
RESTORE unit&ea._source&colon. [unit&ea._cible&colon.][chemin]nomfich [/S] [/P] [/M] [/N]
:exmp.
:p.:hp7.Description:ehp7.
:p.R&ea.tablit des fichiers sauvegard&ea.s par BACKUP.
:p.Voir aussi : :link reftype=hd refid=C_BACKUP.BACKUP:elink..
:h2 res=166 id=C_SETVER.SETVER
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
:h2 res=167 id=C_SHARE.SHARE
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
:h2 res=168 id=C_SORT.SORT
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
:h2 res=169 id=C_SUBST.SUBST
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
:h2 res=170 id=C_TRACEFMT.TRACEFMT
:i1.TRACEFMT
:p.:hp2.TRACEFMT:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
TRACEFMT [/F&colon.fichier]
:exmp.
:p.:hp7.Description:ehp7.
:p.Affiche le contenu de la m&ea.moire tampon de tra&cc.age (TRACE, TRACEBUF=), dans l'ordre inverse chronologique (le plus r&ea.cent d'abord).
:p.Voir aussi : :link reftype=hd refid=C_TRACE.TRACE:elink., :link reftype=hd refid=C_TRACEBUF.TRACEBUF=:elink..
:h2 res=171 id=C_TREE.TREE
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
:h2 res=172 id=C_UNDELETE.UNDELETE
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
:h2 res=173 id=C_UNPACK.UNPACK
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
:h2 res=174 id=C_VIEW.VIEW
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
:h2 res=175 id=C_VMDISK.VMDISK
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
:h2 res=176 id=C_XCOPY.XCOPY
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
:h2 res=177 id=C_XDFCOPY.XDFCOPY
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
:h1 res=178 id=CONFIG.Instructions de CONFIG.SYS
:i1.CONFIG.SYS
:p.Le fichier C&colon.\CONFIG.SYS est lu au d&ea.marrage par le noyau. Chaque ligne est une instruction de la forme MOT=valeur. Les changements valent au prochain d&ea.marrage.
:h2 res=179 id=C_CODEPAGE.CODEPAGE=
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
:h2 res=180 id=C_COUNTRY.COUNTRY=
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
:h2 res=181 id=C_DUMPPROCESS.DUMPPROCESS=
:i1.DUMPPROCESS=
:p.:hp2.DUMPPROCESS=:ehp2. (instruction de CONFIG.SYS)
:p.:hp7.Syntaxe:ehp7.
:xmp.
DUMPPROCESS=unit&ea.
:exmp.
:p.:hp7.Description:ehp7.
:p.&Ea.crit un vidage du processus sur l'unit&ea. donn&ea.e lorsqu'un programme est arr&ec.t&ea. par une erreur (TRAP).
:p.Voir aussi : :link reftype=hd refid=C_TRAPDUMP.TRAPDUMP=:elink., :link reftype=hd refid=C_CREATEDD.CREATEDD:elink..
:h2 res=182 id=C_IFS.IFS=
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
:h2 res=183 id=C_LIBPATH.LIBPATH=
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
:h2 res=184 id=C_MAXWAIT.MAXWAIT=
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
:h2 res=185 id=C_MEMMAN.MEMMAN=
:i1.MEMMAN=
:p.:hp2.MEMMAN=:ehp2. (instruction de CONFIG.SYS)
:p.:hp7.Syntaxe:ehp7.
:xmp.
MEMMAN=SWAP | NOSWAP[,PROTECT]
:exmp.
:p.:hp7.Description:ehp7.
:p.R&eg.gle la gestion de la m&ea.moire virtuelle (fichier d'&ea.change).
:h2 res=186 id=C_PROTSHELL.PROTSHELL=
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
:h2 res=187 id=C_RUN.RUN=
:i1.RUN=
:p.:hp2.RUN=:ehp2. (instruction de CONFIG.SYS)
:p.:hp7.Syntaxe:ehp7.
:xmp.
RUN=[unit&ea.&colon.][chemin]programme [param&eg.tres]
:exmp.
:p.:hp7.Description:ehp7.
:p.Lance un programme en arri&eg.re-plan pendant le d&ea.marrage.
:p.Voir aussi : :link reftype=hd refid=C_DETACH.DETACH:elink..
:h2 res=188 id=C_SET.SET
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
:h2 res=189 id=C_THREADS.THREADS=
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
:h2 res=190 id=C_TIMESLICE.TIMESLICE=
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
:h2 res=191 id=C_TRACEBUF.TRACEBUF=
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
:h2 res=192 id=C_TRAPDUMP.TRAPDUMP=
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
