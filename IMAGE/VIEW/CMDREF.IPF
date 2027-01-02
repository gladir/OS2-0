.* Reference des commandes OS2-Zero : source IPF de CMDREF.INF
.* Compile par TOOLS/IPFC.PAS (KERNEL/BUILD.sh) ; lu par VIEW (APPS/VIEW.PAS) :
.*   VIEW CMDREF            VIEW CMDREF DIR          VIEW /MEM
.* Accents ecrits en symboles IPF (&ea. = e aigu, &eg. = e grave...).
.* Parties Commandes de Bash, Commandes de Zero PowerSheller et Commandes d'OS-9 :
.*   une page par commande, relevee dans BASH.PAS, ZPSHELL.PAS et APPS/OS9.PAS.
:userdoc.
:title.R&ea.f&ea.rence des commandes OS2-Zero
:h1 res=101 id=INTRO.R&ea.f&ea.rence des commandes OS2-Zero
:i1.r&ea.f&ea.rence des commandes
:i1.aide
:p.Ce document d&ea.crit les commandes de l'interpr&ea.teur CMD.EXE, les commandes externes (programmes de C&colon.\) et les instructions du fichier CONFIG.SYS d'OS2-Zero.
:p.Trois parties d&ea.crivent aussi, une page par commande, les commandes des autres interpr&ea.teurs &colon. Bash (commandes internes et commandes Linux int&ea.gr&ea.es de BASH.EXE), Zero PowerSheller (applets de ZPSHELL.EXE) et OS-9 (shell et utilitaires d'OS9.EXE).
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
:li.:link reftype=hd refid=BASH_CMDS.Commandes de Bash:elink.
:li.:link reftype=hd refid=ZPS_CMDS.Commandes de Zero PowerSheller:elink.
:li.:link reftype=hd refid=OS9_CMDS.Commandes d'OS-9:elink.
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
:h2 res=3640 id=C_ALIAS.ALIAS
:i1.ALIAS
:i1.alias
:i1.EXCEL
:p.:hp2.ALIAS:ehp2. (commande interne, comme celle de 4DOS)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ALIAS [/P] [/R fichier [fichier...]] [nom[=][valeur]]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2./P:ehp2.
:pd.pause apr&eg.s chaque page de la liste des alias (&Ea.chap arr&ec.te la liste)
:pt.:hp2./R fichier:ehp2.
:pd.charge les alias des fichiers indiqu&ea.s (lignes nom=valeur ; lignes vides et commentaires ;, #, REM, &colon.&colon. ignor&ea.s)
:pt.:hp2.nom:ehp2.
:pd.nom de l'alias (majuscules et minuscules confondues)
:pt.:hp2.valeur:ehp2.
:pd.commande ex&ea.cut&ea.e &ag. la place du nom
:eparml.
:p.:hp7.Description:ehp7.
:p.D&ea.finit un alias, c'est-&ag.-dire un raccourci de commande. Sans param&eg.tre, ALIAS affiche la liste tri&ea.e des alias sous la forme nom=valeur. ALIAS nom affiche la valeur d'un alias ; ALIAS nom= le supprime (comme :link reftype=hd refid=C_UNALIAS.UNALIAS:elink.). ALIAS nom valeur (sans =) d&ea.finit aussi l'alias.
:p.Quand le premier mot d'une commande est le nom d'un alias (&ag. l'invite, dans un fichier de commandes, apr&eg.s &amp., &amp.&amp. ou ||, apr&eg.s IF ou FOR, &ag. droite d'un |), il est remplac&ea. par la valeur de l'alias avant l'ex&ea.cution &colon.
:ul compact.
:li.%1 &ag. %9 dans la valeur sont les param&eg.tres de la commande (%0 &colon. le nom de l'alias) ; les param&eg.tres qui suivent le plus grand %n utilis&ea. sont ajout&ea.s &ag. la fin, comme dans 4DOS ;
:li.%&amp. ou %* &colon. tous les param&eg.tres ; %n&amp. &colon. le param&eg.tre n et les suivants ; %% &colon. un % ;
:li.sans %, les param&eg.tres suivent la valeur ;
:li.les redirections et le tube de la commande (&lt., &gt., &gt.&gt., |) restent &ag. la fin de la commande obtenue ;
:li.une valeur peut contenir plusieurs commandes s&ea.par&ea.es par &amp., &amp.&amp. ou || &colon. tapez-la entre accents graves (`...`) ou &ea.crivez ^&amp. ;
:li.un alias peut en appeler un autre (8 niveaux au plus), mais pas lui-m&ec.me &colon. ALIAS DIR=DIR /P donne la commande interne DIR /P ;
:li.*nom ex&ea.cute la commande nom sans remplacer d'alias (*DIR).
:eul.
:p.Alias pr&ea.d&ea.finis au d&ea.marrage de CMD.EXE (ils peuvent &ec.tre red&ea.finis ou supprim&ea.s) &colon.
:xmp.
&period...=CD ..\..
&period..=CD ..
EXCEL=EXCELSIO
PHP=WEBSRV /PSP
PYTHON=PYTHON3
TPC=OS2PC -tp7 -CD
WORD=WORDIUM
:exmp.
:p.Ensuite, CMD.EXE lit le fichier nomm&ea. par la variable ALIASFILE, sinon C&colon.\ALIAS.LST s'il existe. ALIAS &gt. C&colon.\ALIAS.LST garde les alias de la session pour les prochaines. Les alias valent pour l'interpr&ea.teur courant &colon. un CMD.EXE lanc&ea. depuis celui-ci repart des alias pr&ea.d&ea.finis et du fichier.
:p.:hp7.Alias de touches:ehp7. (comme 4DOS) &colon. un nom qui commence par @ est une touche de fonction de l'invite &colon. @F1 &ag. @F12, @Alt-F5, @Ctrl-F5, @Shift-F5 (aussi &ea.crits Alt+F5, Maj-F5...).
:ul compact.
:li.ALIAS @F5=texte &colon. la touche ins&eg.re le texte au curseur, comme s'il &ea.tait tap&ea. (on peut encore le modifier avant Entr&ea.e) ;
:li.ALIAS @@F5=commande &colon. la touche ex&ea.cute la commande tout de suite, sans Entr&ea.e ; la ligne qui &ea.tait tap&ea.e revient ensuite &ag. l'invite, et la commande ne va pas dans l'historique ;
:li.@F5 et @@F5 sont la m&ec.me touche &colon. d&ea.finir l'un retire l'autre ; les noms sont rang&ea.s sous une forme unique (@F5, @@Alt-F5...) ;
:li.ils s'affichent dans la liste d'ALIAS, se suppriment par UNALIAS @F5 ou ALIAS @F5=, et se chargent de C&colon.\ALIAS.LST, de ALIASFILE ou d'ALIAS /R comme les autres ;
:li.ils marchent dans une fen&ec.tre OS/2 et en plein &ea.cran, seulement &ag. l'invite de ce CMD.EXE (pas dans les programmes qu'il lance) ; ils passent avant F3.
:eul.
:p.:hp7.Exemples:ehp7.
:xmp.
ALIAS
ALIAS /P
EXCEL
ALIAS LS=DIR /W
ALIAS VOIR=TYPE %1 | MORE
ALIAS CC=`CLS &amp. DIR /W`
ALIAS /R C&colon.\MESALIAS.LST
ALIAS LS=
*DIR
ALIAS @F5=DIR /W
ALIAS @@F6=CLS
ALIAS @Ctrl-F7=TYPE
UNALIAS @F5
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_UNALIAS.UNALIAS:elink., :link reftype=hd refid=C_HISTORY.HISTORY:elink..
:h2 res=3800 id=C_BEEP.BEEP
:i1.BEEP
:i1.bip
:i1.haut-parleur
:p.:hp2.BEEP:ehp2. (commande interne, comme celle de 4DOS)
:p.:hp7.Syntaxe:ehp7.
:xmp.
BEEP [fr&ea.quence dur&ea.e ...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.fr&ea.quence:ehp2.
:pd.fr&ea.quence du son en hertz (37 &ag. 32767) ; 0 (ou moins de 37) donne un silence de la dur&ea.e indiqu&ea.e
:pt.:hp2.dur&ea.e:ehp2.
:pd.dur&ea.e du son en 1/18 de seconde (comme 4DOS) ; 2 si elle manque apr&eg.s la derni&eg.re fr&ea.quence
:eparml.
:p.:hp7.Description:ehp7.
:p.&Ea.met un son par le haut-parleur du PC. Sans param&eg.tre, le bip habituel (440 Hz pendant 2/18 s) ; dans un terminal (console s&ea.rie COM1, session SSH), le caract&eg.re BEL, que le terminal fait sonner.
:p.Avec des param&eg.tres, les paires fr&ea.quence et dur&ea.e sont jou&ea.es dans l'ordre (DosBeep) &colon. une petite m&ea.lodie. Ctrl+C arr&ec.te la suite. Le son sort toujours du haut-parleur de l'ordinateur, m&ec.me quand la commande est tap&ea.e dans une fen&ec.tre OS/2 ou depuis un terminal.
:p.:hp7.Exemple:ehp7.
:xmp.
BEEP
BEEP 262 4 330 4 392 4 523 8
BEEP 440 18 0 9 880 9
:exmp.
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
:h2 res=3801 id=C_COLOR.COLOR
:i1.COLOR
:i1.couleur
:p.:hp2.COLOR:ehp2. (commande interne, comme celle de 4DOS)
:p.:hp7.Syntaxe:ehp7.
:xmp.
COLOR [[BRIght] [BLInk] texte ON fond] [BORder cadre]
COLOR fond_texte
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.texte:ehp2.
:pd.couleur d'&ea.criture
:pt.:hp2.fond:ehp2.
:pd.couleur d'arri&eg.re-plan
:pt.:hp2.cadre:ehp2.
:pd.couleur du cadre (bordure) de l'&ea.cran
:pt.:hp2.BRIght:ehp2.
:pd.texte en surbrillance (BRI suffit) ; devant le fond, fond intense
:pt.:hp2.BLInk:ehp2.
:pd.texte clignotant (BLI suffit), voir plus bas
:pt.:hp2.fond_texte:ehp2.
:pd.style de Windows &colon. deux chiffres hexad&ea.cimaux, le fond puis le texte (COLOR 1F &colon. blanc intense sur bleu)
:eparml.
:p.:hp7.Description:ehp7.
:p.Change la couleur du texte &ea.crit ensuite et de l'effacement de l'&ea.cran (CLS) dans la session, en plein &ea.cran comme dans une fen&ec.tre OS/2. Les couleurs gardent leur effet apr&eg.s les programmes lanc&ea.s (l'invite les remet). Sans param&eg.tre, COLOR affiche la couleur courante.
:p.Noms des couleurs (trois lettres au moins) &colon. Black, Blue, Green, Cyan, Red, Magenta, Yellow, White (comme 4DOS ; Yellow sans BRIght est le brun), et aussi Brown, Gray, Grey ; en fran&cc.ais Noir, Bleu, Vert, Cyan, Rouge, Magenta, Jaune, Brun, Blanc, Gris. ON s'&ea.crit aussi SUR, BRIght BRIllant, BLInk CLIgnotant, BORder BORdure.
:p.BLInk (et BRIght devant le fond) met le bit 7 de l'attribut. En plein &ea.cran, OS2-Zero est en mode &odq.fond intense&cdq. &colon. le fond devient clair au lieu de clignoter (COLOR BLINK WHITE ON RED donne du blanc sur rouge clair). Dans une fen&ec.tre OS/2 et dans un terminal (console s&ea.rie, SSH), le bit 7 est sans effet &colon. ni clignotement ni fond clair.
:p.BORder ne change le cadre qu'en plein &ea.cran au premier plan (VioSetState) ; dans une fen&ec.tre OS/2 ou un terminal, il est ignor&ea.. Dans un terminal (console s&ea.rie, SSH), les couleurs passent par les s&ea.quences ANSI.
:p.:hp7.Exemple:ehp7.
:xmp.
COLOR BRIGHT WHITE ON BLUE
COLOR BRI YEL ON BLA BOR BLU
COLOR BLANC SUR ROUGE
COLOR 07
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_CLS.CLS:elink., :link reftype=hd refid=C_PROMPT.PROMPT:elink..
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
:h2 res=3802 id=C_CTTY.CTTY
:i1.CTTY
:i1.console s&ea.rie
:i1.COM1
:p.:hp2.CTTY:ehp2. (commande interne)
:p.:hp7.Syntaxe:ehp7.
:xmp.
CTTY [COM1 | AUX | CON]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.COM1, AUX:ehp2.
:pd.la console s&ea.rie du noyau (COM1, 115200 bauds) devient celle de l'interpr&ea.teur
:pt.:hp2.CON:ehp2.
:pd.rendre le port s&ea.rie &colon. la console revient au clavier et &ag. l'&ea.cran
:eparml.
:p.:hp7.Description:ehp7.
:p.Change le p&ea.riph&ea.rique d'entr&ea.e et de sortie de l'interpr&ea.teur. Apr&eg.s CTTY COM1, tap&ea. dans une fen&ec.tre OS/2 ou en plein &ea.cran, CMD.EXE lit les commandes re&cc.ues par le port s&ea.rie et y &ea.crit, ainsi que les programmes qu'il lance ; l'&ea.cran de la session continue d'afficher et son clavier de servir. CTTY CON, tap&ea. sur le terminal s&ea.rie ou dans la session, rend le port &colon. la console s&ea.rie est ferm&ea.e et la touche suivante re&cc.ue par COM1 en ouvre une nouvelle.
:p.COM1 est la console s&ea.rie du noyau &colon. une touche re&cc.ue par le port ouvre d'elle-m&ec.me une session CMD.EXE. Si une telle console est d&ea.j&ag. ouverte, CTTY COM1 refuse (tapez EXIT ou CTTY CON sur le terminal d'abord). CTTY COM1 est aussi refus&ea. sans port COM1, avec SET SERIALCONSOLE=NON dans CONFIG.SYS et dans une session SSH. COM2 &ag. COM4 ne sont pas des terminaux du syst&eg.me (les programmes comme TM les pilotent eux-m&ec.mes). Sans param&eg.tre, CTTY affiche la console courante.
:p.:hp7.Exemple:ehp7.
:xmp.
CTTY COM1
CTTY CON
:exmp.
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
:h2 res=3803 id=C_DESCRIBE.DESCRIBE
:i1.DESCRIBE
:i1.DESCRIPT.ION
:i1.description de fichier
:p.:hp2.DESCRIBE:ehp2. (commande interne, comme celle de 4DOS)
:p.:hp7.Syntaxe:ehp7.
:xmp.
DESCRIBE fichier ["description"] ...
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.fichier:ehp2.
:pd.fichier(s) ou r&ea.pertoire(s) ; * et ? accept&ea.s ; un nom avec des espaces entre guillemets
:pt.:hp2.description:ehp2.
:pd.description, entre guillemets, des fichiers nomm&ea.s avant elle (200 caract&eg.res au plus) ; "" la supprime
:eparml.
:p.:hp7.Description:ehp7.
:p.Cr&ea.e, modifie ou supprime la description d'un ou de plusieurs fichiers. DIR l'affiche &ag. droite de la date (coup&ea.e &ag. la largeur de l'&ea.cran). Sans description, DESCRIBE la demande pour chaque fichier &colon. la ligne d'&ea.dition commence avec l'ancienne description (60 caract&eg.res au plus), une ligne vide la supprime (&Ea.chap efface la ligne) ; en plein &ea.cran, Ctrl+C puis Entr&ea.e arr&ec.te sans rien changer.
:p.Comme sous 4DOS, les descriptions sont gard&ea.es dans le fichier cach&ea. DESCRIPT.ION du r&ea.pertoire, une ligne par fichier (NOM description). DIR ne montre pas ce fichier, sauf avec /A. COPY recopie la description avec le fichier, REN la fait suivre au nouveau nom et DEL la retire (DESCRIPT.ION est effac&ea. quand il ne reste aucune description). Sur un volume en lecture seule, un message l'indique (ERRORLEVEL 1).
:p.:hp7.Exemple:ehp7.
:xmp.
DESCRIBE LISEZMOI.TXT "Notes de la version"
DESCRIBE *.CMD "Fichier de commandes" A.TXT "Premier essai"
DESCRIBE RAPPORT.TXT
DESCRIBE A.TXT ""
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_DIR.DIR:elink..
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
DIR [unit&ea.&colon.][chemin][nomfich] [/W | /2] [/A] [/B] [/L] [/P] [/S]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2./W:ehp2.
:pd.pr&ea.sentation en largeur (noms seulement, sur plusieurs colonnes)
:pt.:hp2./2:ehp2.
:pd.pr&ea.sentation sur deux colonnes
:pt.:hp2./A:ehp2.
:pd.montre aussi le fichier cach&ea. DESCRIPT.ION (descriptions de DESCRIBE)
:pt.:hp2./B:ehp2.
:pd.noms seuls, un par ligne
:pt.:hp2./L:ehp2.
:pd.noms en minuscules
:pt.:hp2./P:ehp2.
:pd.s'arr&ec.te &ag. chaque page
:pt.:hp2./S:ehp2.
:pd.parcourt aussi les sous-r&ea.pertoires
:eparml.
:p.:hp7.Description:ehp7.
:p.Affiche la liste des fichiers et des sous-r&ea.pertoires d'un r&ea.pertoire, avec leur taille et leur date, puis l'espace libre de l'unit&ea..
:p.Avec /W et /2, chaque rang&ea.e se termine par un retour &ag. la ligne (aussi la derni&eg.re, m&ec.me incompl&eg.te), sans espaces en fin de ligne. Avec /B, seulement les noms, un par ligne, sans . ni .., sans en-t&ec.te ni r&ea.sum&ea. ; avec /B /S, le chemin complet de chaque fichier. /S affiche un titre par r&ea.pertoire et les totaux &ag. la fin. /B l'emporte sur /W et /2. Le r&ea.sum&ea. compte toutes les entr&ea.es et additionne la taille des fichiers. Une option inconnue (/O...) est ignor&ea.e.
:p.Une description donn&ea.e par :link reftype=hd refid=C_DESCRIBE.DESCRIBE:elink. s'affiche &ag. droite de la date, coup&ea.e &ag. la largeur de l'&ea.cran (pas avec /W, /2 ni /B) ; le fichier DESCRIPT.ION qui les garde n'est ni montr&ea. ni compt&ea., sauf avec /A.
:p.Masques (r&eg.gles d'OS/2, sur toutes les unit&ea.s) &colon. * et *.* donnent tout ; un masque termin&ea. par un point (*. ou A*.) ne donne que les noms sans extension ; NOM.* donne aussi NOM ; ? remplace un caract&eg.re, ou aucun en fin de nom ou devant le point (A?.TXT donne A.TXT et AB.TXT). Un chemin avec des espaces s'&ea.crit entre guillemets.
:p.:hp7.Exemple:ehp7.
:xmp.
DIR C&colon.\OS2 /W
DIR /B /S C&colon.\MATH
DIR *.CMD /S /P
:exmp.
:h2 res=3808 id=C_DIRS.DIRS
:i1.DIRS
:i1.pile des r&ea.pertoires
:p.:hp2.DIRS:ehp2. (commande interne, comme celle de 4DOS)
:p.:hp7.Syntaxe:ehp7.
:xmp.
DIRS
:exmp.
:p.:hp7.Description:ehp7.
:p.Affiche la pile des r&ea.pertoires remplie par :link reftype=hd refid=C_PUSHD.PUSHD:elink., le sommet en premier &colon. la premi&eg.re ligne est le r&ea.pertoire o&ug. reviendra le prochain :link reftype=hd refid=C_POPD.POPD:elink.. Une pile vide est signal&ea.e par un message.
:p.Voir aussi : :link reftype=hd refid=C_PUSHD.PUSHD:elink., :link reftype=hd refid=C_POPD.POPD:elink..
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
:h2 res=3807 id=C_FREE.FREE
:i1.FREE
:i1.espace disque
:p.:hp2.FREE:ehp2. (commande interne, comme celle de 4DOS)
:p.:hp7.Syntaxe:ehp7.
:xmp.
FREE [unit&ea.&colon. ...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.unit&ea.&colon.:ehp2.
:pd.une ou plusieurs unit&ea.s de disque &ag. analyser (C&colon., D&colon. ...) ; l'unit&ea. courante si aucune n'est donn&ea.e
:eparml.
:p.:hp7.Description:ehp7.
:p.Affiche, pour chaque unit&ea., le nom du volume et son num&ea.ro de s&ea.rie, puis l'espace disque total, l'espace disque utilis&ea. et l'espace libre, en octets, avec des s&ea.parateurs de milliers (une espace en fran&cc.ais, une virgule avec SET LANGUAGE=EN). Les nombres sont calcul&ea.s sans limite de 2 Go. Sur le CD-ROM, l'espace libre est nul.
:p.Une unit&ea. absente (lettre sans volume) ou pas pr&ea.te (disquette absente) donne un message et ERRORLEVEL 1 ; les autres unit&ea.s de la ligne sont quand m&ec.me affich&ea.es.
:p.:hp7.Exemple:ehp7.
:xmp.
FREE
FREE C&colon. D&colon.
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_DIR.DIR:elink., :link reftype=hd refid=C_CHKDSK.CHKDSK:elink..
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
:h2 res=3641 id=C_HISTORY.HISTORY
:i1.HISTORY
:i1.historique
:p.:hp2.HISTORY:ehp2. (commande interne, comme celle de 4DOS)
:p.:hp7.Syntaxe:ehp7.
:xmp.
HISTORY [/A commande] [/F] [/P] [/R fichier]
HISTORY EDIT
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2./A commande:ehp2.
:pd.ajoute la commande (le reste de la ligne) &ag. l'historique
:pt.:hp2./F:ehp2.
:pd.efface l'historique
:pt.:hp2./P:ehp2.
:pd.pause apr&eg.s chaque page de la liste (&Ea.chap arr&ec.te la liste)
:pt.:hp2./R fichier:ehp2.
:pd.ajoute les commandes du fichier (une par ligne, lignes vides ignor&ea.es)
:pt.:hp2.EDIT:ehp2.
:pd.ouvre l'historique dans l'&ea.diteur EDIT
:eparml.
:p.:hp7.Description:ehp7.
:p.Affiche ou modifie l'historique des commandes. C'est celui de l'&ea.diteur de ligne du noyau &colon. les fl&eg.ches haut et bas rappellent les m&ec.mes lignes, y compris celles ajout&ea.es par /A et /R. Il garde les 64 derni&eg.res lignes (127 caract&eg.res au plus) ; une ligne &ea.gale &ag. la pr&ea.c&ea.dente n'est gard&ea.e qu'une fois. Sans /A, /F ni /R, la liste est affich&ea.e, la plus ancienne en premier (la ligne HISTORY qui vient d'&ec.tre tap&ea.e est la derni&eg.re). L'historique est commun aux sessions en mode texte (plein &ea.cran et fen&ec.tres OS/2) ; KEYS OFF le vide et arr&ec.te le rappel.
:p.HISTORY &gt. fichier garde l'historique ; HISTORY /R fichier le reprend.
:p.HISTORY EDIT ouvre l'historique dans l'&ea.diteur :link reftype=hd refid=C_EDIT.EDIT:elink., dans un document sans nom (SANSNOM1) &colon. en plein &ea.cran dans une session plein &ea.cran, dans la fen&ec.tre dans une fen&ec.tre OS/2. L'historique passe par un fichier temporaire (HISTEDIT.TMP, dans le r&ea.pertoire de TEMP, sinon C&colon.\) donn&ea. comme entr&ea.e standard &ag. EDIT, comme HISTORY | EDIT ; il est supprim&ea. quand on quitte EDIT. Pour garder le texte modifi&ea., Fichier, Sauvegarde sous.
:p.:hp7.Exemples:ehp7.
:xmp.
HISTORY
HISTORY /P
HISTORY | FIND "DIR"
HISTORY &gt. C&colon.\HIST.TXT
HISTORY /F
HISTORY /R C&colon.\HIST.TXT
HISTORY /A COPY A.TXT B.TXT
HISTORY EDIT
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_KEYS.KEYS:elink., :link reftype=hd refid=C_ALIAS.ALIAS:elink..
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
:h2 res=3806 id=C_POPD.POPD
:i1.POPD
:i1.pile des r&ea.pertoires
:p.:hp2.POPD:ehp2. (commande interne, comme celle de 4DOS)
:p.:hp7.Syntaxe:ehp7.
:xmp.
POPD [*]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.*:ehp2.
:pd.vider compl&eg.tement la pile des r&ea.pertoires sauvegard&ea.s, sans changer de r&ea.pertoire courant
:eparml.
:p.:hp7.Description:ehp7.
:p.Restitue l'unit&ea. de disque et le r&ea.pertoire courants &ag. partir du sommet de la pile remplie par :link reftype=hd refid=C_PUSHD.PUSHD:elink., puis le retire de la pile. Pile vide &colon. le message &odq.POPD &colon. la pile des r&ea.pertoires est vide.&cdq. et ERRORLEVEL 1. Si le r&ea.pertoire sauvegard&ea. n'existe plus, un message le dit (ERRORLEVEL 1) et il est retir&ea. de la pile.
:p.:hp7.Exemple:ehp7.
:xmp.
PUSHD D&colon.\OUTILS
POPD
POPD *
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_PUSHD.PUSHD:elink., :link reftype=hd refid=C_DIRS.DIRS:elink..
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
:h2 res=3805 id=C_PUSHD.PUSHD
:i1.PUSHD
:i1.pile des r&ea.pertoires
:p.:hp2.PUSHD:ehp2. (commande interne, comme celle de 4DOS)
:p.:hp7.Syntaxe:ehp7.
:xmp.
PUSHD [chemin]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.chemin:ehp2.
:pd.nouvelle unit&ea. de disque et nouveau r&ea.pertoire o&ug. aller (facultatif) ; D&colon. seul va au r&ea.pertoire courant de l'unit&ea. D&colon.
:eparml.
:p.:hp7.Description:ehp7.
:p.Sauvegarde dans la pile l'unit&ea. de disque et le r&ea.pertoire courants, pour y revenir ensuite avec :link reftype=hd refid=C_POPD.POPD:elink.. Avec un chemin, PUSHD change aussi d'unit&ea. et de r&ea.pertoire (contrairement &ag. CD, qui ne change pas d'unit&ea.). Un chemin introuvable donne un message et ERRORLEVEL 1, et rien n'est empil&ea..
:p.La pile est propre &ag. l'interpr&ea.teur (un CMD.EXE lanc&ea. depuis un autre a la sienne) ; elle garde 32 r&ea.pertoires. :link reftype=hd refid=C_DIRS.DIRS:elink. l'affiche.
:p.:hp7.Exemple:ehp7.
:xmp.
PUSHD
PUSHD D&colon.\OUTILS
PUSHD ..
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_POPD.POPD:elink., :link reftype=hd refid=C_CD.CD:elink..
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
:h2 res=3804 id=C_REBOOT.REBOOT
:i1.REBOOT
:i1.red&ea.marrage
:p.:hp2.REBOOT:ehp2. (commande interne, comme celle de 4DOS)
:p.:hp7.Syntaxe:ehp7.
:xmp.
REBOOT [/C] [/V] [/M] [/S]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2./C:ehp2.
:pd.red&ea.marrage &ag. froid (le BIOS refait son autotest) ; par d&ea.faut, red&ea.marrage &ag. chaud
:pt.:hp2./V:ehp2.
:pd.demander confirmation avant de red&ea.marrer (OS2-Zero la demande toujours)
:pt.:hp2./M:ehp2.
:pd.d&ea.sactiver la surveillance (4DOS 7.96) &colon. sans effet, OS2-Zero n'a pas de surveillance mat&ea.rielle
:pt.:hp2./S:ehp2.
:pd.suspendre l'alimentation (4DOS 7.96) &colon. non disponible, OS2-Zero n'a pas de mise en veille
:eparml.
:p.:hp7.Description:ehp7.
:p.Red&ea.marre l'ordinateur &ag. chaud ou &ag. froid. Une confirmation est toujours demand&ea.e, m&ec.me sans /V &colon. &odq.Confirmer le red&ea.marrage du syst&eg.me (O/N) ?&cdq. ; seule la touche O (ou Y) red&ea.marre, toute autre r&ea.ponse annule et rend l'invite avec ERRORLEVEL 1. La r&ea.ponse se tape au clavier (ou sur le terminal, console s&ea.rie ou SSH) ; elle n'est jamais lue dans une entr&ea.e redirig&ea.e.
:p.Avant de red&ea.marrer, les fichiers ouverts et les tampons de tous les disques sont &ea.crits (comme SHUTDOWN /R et l'objet Arr&ec.t du bureau), puis le contr&oc.leur du clavier remet l'ordinateur &ag. z&ea.ro. &Ag. chaud, le drapeau de red&ea.marrage du BIOS (0040h&colon.0072h) vaut 1234h &colon. le BIOS saute le test de la m&ea.moire ; &ag. froid (/C), il vaut 0 et le BIOS refait tout son autotest.
:p.REBOOT /S n'&ea.teint ni ne suspend rien &colon. un message indique d'utiliser SHUTDOWN /S ou POWER ADV&colon.OFF pour &ea.teindre l'ordinateur (ERRORLEVEL 1).
:p.:hp7.Exemple:ehp7.
:xmp.
REBOOT
REBOOT /C
REBOOT /V
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_SHUTDOWN.SHUTDOWN:elink., :link reftype=hd refid=C_POWER.POWER:elink..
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
:h2 res=3870 id=C_TPC.TPC
:i1.TPC
:i1.Turbo Pascal 7
:p.:hp2.TPC:ehp2. (alias pr&ea.d&ea.fini de CMD.EXE)
:p.:hp7.Syntaxe:ehp7.
:xmp.
TPC [options] fichier.PAS [sortie.EXE]
TPC /?
:exmp.
:p.:hp7.Description:ehp7.
:p.Le compilateur Turbo Pascal 7 en ligne de commande (TPC.EXE), assur&ea. par le compilateur d'OS2-Zero &colon. TPC est l'alias OS2PC -tp7 -CD. OS2PC compile le source en mode Turbo Pascal 7 (-tp7) et produit un ex&ea.cutable MS-DOS 16 bits (-CD), qui tourne dans la machine DOS d'OS2-Zero (Fen&ec.tre OS/2, plein &ea.cran ou session DOS). Les autres param&eg.tres passent tels quels &ag. OS2PC (OS2PC /? les d&ea.crit) ; le code de retour d'OS2PC (0, ou 1 en cas d'erreur) va dans ERRORLEVEL.
:p.TPC /? seul affiche une aide courte de l'alias. Un programme TPC.EXE, TPC.COM, TPC.CMD ou TPC.BAT du r&ea.pertoire courant ou du PATH passe avant l'alias (un vrai Turbo Pascal 7 install&ea. reste utilisable) ; *TPC lance toujours le programme TPC ; UNALIAS TPC supprime l'alias, ALIAS TPC=... le red&ea.finit.
:p.:hp7.Exemple:ehp7.
:xmp.
TPC BONJOUR.PAS
BONJOUR
TPC -B PROJET.PAS &amp.&amp. PROJET
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_ALIAS.ALIAS:elink., :link reftype=hd refid=C_OS2PC.OS2PC:elink..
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
:h2 res=3642 id=C_UNALIAS.UNALIAS
:i1.UNALIAS
:p.:hp2.UNALIAS:ehp2. (commande interne, comme celle de 4DOS)
:p.:hp7.Syntaxe:ehp7.
:xmp.
UNALIAS [/Q] [/R fichier [fichier...]] nom [nom...] | *
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2./Q:ehp2.
:pd.pas de message pour un alias introuvable
:pt.:hp2./R fichier:ehp2.
:pd.supprime les alias nomm&ea.s dans les fichiers (lignes nom=valeur)
:pt.:hp2.nom:ehp2.
:pd.alias &ag. supprimer
:pt.:hp2.*:ehp2.
:pd.supprime tous les alias, les pr&ea.d&ea.finis aussi
:eparml.
:p.:hp7.Description:ehp7.
:p.Supprime des alias d&ea.finis par :link reftype=hd refid=C_ALIAS.ALIAS:elink.. Un alias pr&ea.d&ea.fini supprim&ea. revient au prochain d&ea.marrage de CMD.EXE.
:p.:hp7.Exemples:ehp7.
:xmp.
UNALIAS EXCEL
UNALIAS LS VOIR
UNALIAS @F5 @@Alt-F6
UNALIAS *
:exmp.
:p.Un alias de touche (@F5, @@Alt-F6...) se supprime de la m&ec.me fa&cc.on &colon. la touche ne fait plus rien &ag. l'invite.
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
:h2 res=390 id=C_123.123
:i1.123
:i1.Zero 1-2-3
:i1.tableur (Lotus 1-2-3)
:p.:hp2.123:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
123 [[unit&ea.&colon.][chemin]fichier[.WK1]]
123 /TEST [r&ea.pertoire]
123 /DUMP fichier
123 /CONV source cible
123 /EXEMPLES [r&ea.pertoire]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.fichier:ehp2.
:pd.feuille &ag. ouvrir &colon. .WK1 (1-2-3 version 2), .WKS (1-2-3 version 1A), .WK3 (1-2-3 version 3), .WK4 (1-2-3 version 4), .CSV ; sans extension, .WK1 est ajout&ea.
:pt.:hp2./TEST:ehp2.
:pd.essais automatiques (formules, fonctions, recalcul, recopie, tri, fichiers .WK1 et .WKS, fichiers ab&ic.m&ea.s, macro), r&ea.sultats sur le port s&ea.rie COM1 ; les fichiers d'essai vont dans le r&ea.pertoire indiqu&ea.
:pt.:hp2./DUMP:ehp2.
:pd.liste les cellules d'une feuille (contenu, format, valeur) et l'image de l'&ea.cran
:pt.:hp2./CONV:ehp2.
:pd.convertit une feuille d'un format &ag. l'autre (.WK1, .WKS, .WK3, .WK4, .CSV) d'apr&eg.s les extensions
:pt.:hp2./EXEMPLES:ehp2.
:pd.&ea.crit les feuilles d'exemple (BUDGET, PRET, CLIENTS, VENTES)
:eparml.
:p.:hp7.Description:ehp7.
:p.Tableur en mode texte &ag. la mani&eg.re de Lotus 1-2-3 pour MS-DOS (d'apr&eg.s le prototype 123.PAS de Corail), en session plein &ea.cran ou dans une fen&ec.tre OS/2 &colon. panneau de commande sur trois lignes et indicateur de mode (PRET, VALEUR, LIBELLE, EDIT, POINT, MENU...), 256 colonnes (A &ag. IV) et 8192 lignes.
:p.La barre oblique / (ou <) ouvre le menu &colon. Feuille, Champ, Recopie, D&ea.place, Transfert, Impression, Graphe, Outils, Syst&eg.me et Quitte ; la premi&eg.re lettre ou les fl&eg.ches et Entr&ea.e choisissent, &Ea.chap remonte d'un niveau. Formules et fonctions @ de 1-2-3 version 2 (@SUM, @PMT, @IF, @VLOOKUP, @DSUM, @DATE...), r&ea.f&ea.rences relatives et absolues ($A$1, F4), mode POINT, noms de champs, recalcul automatique ou manuel (F9), graphiques en mode texte (F10), macros (\A &ag. \Z, \0, Alt+lettre, Alt+F3). F1 affiche l'aide. Sans fichier, le programme se place dans C&colon.\123 (feuilles d'exemple).
:p.:hp7.Exemple:ehp7.
:xmp.
123 BUDGET
123 /CONV D&colon.\VENTES.WK1 D&colon.\VENTES.CSV
123 /CONV D&colon.\VENTES.WK1 D&colon.\VENTES.WK3
:exmp.
:p.:hp7.Fichiers .WK3 et .WK4:ehp7.
:p.Transfert Sauve et Transfert Extrait &ea.crivent un vrai fichier de 1-2-3 version 3 (.WK3) ou version 4 (.WK4) quand le nom a cette extension &colon. une feuille (A), libell&ea.s, nombres (r&ea.els de 10 octets et petits nombres), formules en code 3.x, r&ea.sultats texte, ERR et NA, noms de plages, largeurs des colonnes et formats. Une formule dont une adresse sortirait de la feuille (Extrait) est &ea.crite par sa valeur, avec un avertissement.
:p.Transfert Charge relit les formules de ces fichiers (et non plus leur seule valeur), avec les noms, les largeurs et les formats ; une formule qui vient d'une autre feuille ou qui utilise une fonction de la version 3 sans &ea.quivalent garde sa valeur (avertissement).
:p.Tapez :hp2.123 /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_EDIT.EDIT:elink..
:h2 res=3900 id=C_ACALC.ACALC
:i1.ACALC
:i1.calculatrice
:i1.expression arithm&ea.tique
:p.:hp2.ACALC:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ACALC [/T&colon.format] expression
ACALC [/T&colon.format]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2./T&colon.D:ehp2.
:pd.r&ea.sultat en d&ea.cimal (par d&ea.faut), jusqu'&ag. 15 chiffres significatifs
:pt.:hp2./T&colon.B:ehp2.
:pd.en binaire (suffixe B) ; un r&ea.el garde sa partie fractionnaire (0.5 donne 0.1B)
:pt.:hp2./T&colon.O:ehp2.
:pd.en octal (suffixe O)
:pt.:hp2./T&colon.X:ehp2.
:pd.en hexad&ea.cimal (suffixe H ; 255.75 donne FF.CH)
:pt.:hp2./T&colon.A:ehp2.
:pd.les quatre bases, une ligne chacune
:pt.:hp2.expression:ehp2.
:pd.expression &ag. calculer ; sans expression, ACALC lit une expression par ligne (invite ACALC&gt.) jusqu'&ag. une ligne vide, QUIT ou EXIT
:eparml.
:p.:hp7.Description:ehp7.
:p.Calcule une expression avec des nombres entiers ou r&ea.els &colon. 12, 3.75, .5, 1.5E-3, 0x1F, 0b101, 0o17, 0FFH, 101B, 17O. Op&ea.rateurs, du moins prioritaire au plus prioritaire &colon. + et - ; *, / et % (reste r&ea.el) ; &amp. (ET), &colon. (OU) et ^ (OU exclusif) sur la partie enti&eg.re ; les accolades ouvrante et fermante (d&ea.calages) ; le signe - ; ** (puissance) ; les parenth&eg.ses.
:p.Constantes PI, E et ANS (r&ea.sultat pr&ea.c&ea.dent). Fonctions (arguments s&ea.par&ea.s par ; ou ,) &colon. ABS, SQRT, SQR, SIN, COS, TAN, ASIN, ACOS, ATAN, ATAN2, SINH, COSH, TANH, EXP, LN, LOG, LOG2, LOGN, POW, ROOT, INT, FRAC, ROUND, CEIL, FLOOR, SIGN, MIN, MAX, SUM, AVG, DEG, RAD, FACT, MOD, HYPOT. Les angles sont en radians.
:p.Le signe &amp. s&ea.pare les commandes dans CMD.EXE &colon. une expression qui le contient s'&ea.crit entre guillemets. Code de sortie 1 en cas d'erreur (division par z&ea.ro, parenth&eg.ses, fonction inconnue, argument hors du domaine, d&ea.passement).
:p.:hp7.Exemple:ehp7.
:xmp.
ACALC 2.5*4+1
ACALC SQRT(2)
ACALC /T&colon.X 255.75
ACALC "12&amp.10"
ACALC &lt. CALCULS.TXT
:exmp.
:p.Tapez :hp2.ACALC /?:ehp2. pour l'aide compl&eg.te.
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
:h2 res=3901 id=C_ARC.ARC
:i1.ARC
:i1.archives ARC (SEA)
:p.:hp2.ARC:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ARC commande[options][g<mot de passe>] archive[.ARC] [fichiers...] [/M&colon.n]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.a:ehp2.
:pd.ajoute des fichiers &ag. l'archive (jokers * et ?) ; un fichier d&ea.j&ag. pr&ea.sent est remplac&ea.
:pt.:hp2.m:ehp2.
:pd.ajoute puis supprime les fichiers sources
:pt.:hp2.u, f:ehp2.
:pd.met &ag. jour (fichiers absents ou plus r&ea.cents) ; rafra&ic.chit (seulement ceux qui sont d&ea.j&ag. dans l'archive et plus r&ea.cents)
:pt.:hp2.d:ehp2.
:pd.supprime des fichiers de l'archive
:pt.:hp2.x, e:ehp2.
:pd.extrait les fichiers dans le r&ea.pertoire courant (date et heure d'origine)
:pt.:hp2.p:ehp2.
:pd.copie les fichiers vers la sortie standard
:pt.:hp2.l, v:ehp2.
:pd.liste le contenu (v &colon. m&ea.thode, taux, taille dans l'archive, heure, CRC)
:pt.:hp2.t:ehp2.
:pd.teste l'int&ea.grit&ea. de l'archive (CRC-16 et taille)
:pt.:hp2.c:ehp2.
:pd.recompresse les entr&ea.es (convertit les anciennes m&ea.thodes)
:pt.:hp2.b, s, w, n, q:ehp2.
:pd.garde une copie .BAK ; stockage seul ; sans avertissements ; sans notes ; Squashed (m&ea.thode 9) au lieu de Crunched
:pt.:hp2.g<mot>:ehp2.
:pd.chiffre ou d&ea.chiffre les donn&ea.es avec le mot de passe (celui d'ARC &colon. OU exclusif)
:pt.:hp2./M&colon.n:ehp2.
:pd.impose la m&ea.thode n &colon. 2 (stock&ea.), 3 (Packed), 8 (Crunched) ou 9 (Squashed)
:eparml.
:p.:hp7.Description:ehp7.
:p.Cr&ea.e, lit, teste et extrait les archives .ARC de SEA (ARC 5.x, PKPAK). Lit les neuf m&ea.thodes (1 et 2 stock&ea., 3 Packed, 4 Squeezed, 5 &ag. 7 ancien Crunched, 8 Crunched, 9 Squashed) ; &ea.crit les m&ea.thodes 2, 3, 8 et 9 en gardant pour chaque fichier la plus courte, comme ARC. Les archives se lisent avec ARC 5.21 et nomarch, et r&ea.ciproquement. Port&ea.e du d&ea.p&oc.t corail.
:p.:hp7.Exemple:ehp7.
:xmp.
ARC a SAUVE *.TXT
ARC v SAUVE
ARC x SAUVE LISEZMOI.TXT
:exmp.
:p.Tapez :hp2.ARC /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_ARJ.ARJ:elink., :link reftype=hd refid=C_LHICE.LHICE:elink., :link reftype=hd refid=C_UNZIP.UNZIP:elink..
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
:p.Voir aussi : :link reftype=hd refid=C_CMD.CMD:elink., :link reftype=hd refid=BASH_CMDS.Commandes de Bash:elink..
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
:h2 res=1690 id=C_CONDA.CONDA
:i1.CONDA
:i1.conda
:i1.environnements Python
:i1.paquets Python
:p.:hp2.CONDA:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
CONDA commande [options] [paquets]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.create -n nom:ehp2.
:pd.cr&ea.e un environnement (paquets et contraintes de version, --clone)
:pt.:hp2.install paquet:ehp2.
:pd.installe des paquets (r&ea.solution des d&ea.pendances, plan de transaction)
:pt.:hp2.remove paquet:ehp2.
:pd.retire des paquets ; remove -n nom --all retire l'environnement
:pt.:hp2.update paquet:ehp2.
:pd.met des paquets &ag. jour
:pt.:hp2.list:ehp2.
:pd.paquets de l'environnement (--export, --explicit, --revisions)
:pt.:hp2.search motif:ehp2.
:pd.cherche dans les canaux ; --info : fiche compl&ea.te (auteur, site, description lus dans le paquet)
:pt.:hp2.activate nom:ehp2.
:pd.active un environnement (PATH, PYTHONPATH, invite) ; deactivate le quitte
:pt.:hp2.env:ehp2.
:pd.env list, env export, env create -f, env remove
:pt.:hp2.run -n nom cmd:ehp2.
:pd.ex&ea.cute une commande dans un environnement
:pt.:hp2.info, config, clean:ehp2.
:pd.informations, fichier .condarc, nettoyage des caches
:pt.:hp2.-y, --json:ehp2.
:pd.sans confirmation ; sortie JSON (comme conda)
:eparml.
:p.:hp7.Description:ehp7.
:p.Clone de la commande conda 24 &colon. environnements Python, paquets .tar.bz2 et repodata.json. Le canal local C&colon.\CONDAPKG (canal zero) contient des paquets Python purs. Sur le CD en direct, la racine est D&colon.\CONDA ; sur le disque dur, C&colon.\CONDA (variable CONDA_ROOT).
:p.:hp7.Exemple:ehp7.
:xmp.
D&colon.
CONDA create -n demo python=3.8 packaging -y
CONDA activate demo
python -c "import appdirs"
CONDA deactivate
:exmp.
:p.Tapez :hp2.CONDA --help:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_PYTHON3.PYTHON3:elink..
:h2 res=3625 id=C_CPAN.CPAN
:i1.CPAN
:p.:hp2.CPAN:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
CPAN [-acfgimnstTuvVwX] [-M miroirs] [-j fichier] module ...
CPAN -A | -C | -D | -L | -x module ...
CPAN -l | -O | -P | -r | -h | -J | -G | -F
CPAN                      (shell cpan>)
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.module:ehp2.
:pd.installe le module (t&ea.l&ea.chargement, Makefile.PL, tests, installation, pr&ea.requis)
:pt.:hp2.-a:ehp2.
:pd.cr&ea.e un Bundle&colon.&colon.Snapshot des modules install&ea.s
:pt.:hp2.-A, -D, -L:ehp2.
:pd.mainteneur, d&ea.tails d'un module, modules d'un auteur
:pt.:hp2.-c, -t, -m, -g, -G:ehp2.
:pd.make clean, test, make, t&ea.l&ea.charger, d&ea.baller
:pt.:hp2.-C:ehp2.
:pd.affiche le fichier Changes
:pt.:hp2.-f, -T, -i:ehp2.
:pd.forcer, sans tests, installer
:pt.:hp2.-I:ehp2.
:pd.utilise local&colon.&colon.lib (C&colon.\PERL\LOCAL)
:pt.:hp2.-j, -J:ehp2.
:pd.lit ou affiche la configuration (MyConfig.pm)
:pt.:hp2.-l, -O, -r, -u:ehp2.
:pd.modules install&ea.s, p&ea.rim&ea.s, &ag. r&ea.installer, mettre &ag. jour
:pt.:hp2.-M miroir:ehp2.
:pd.miroir(s) &ag. utiliser (http&colon.//, https&colon.//, file&colon., zero&colon.)
:pt.:hp2.-n, -p, -P:ehp2.
:pd.essai &ag. blanc, ping des miroirs, meilleurs miroirs
:pt.:hp2.-s:ehp2.
:pd.ouvre le shell cpan> (o conf, m, a, d, i, install, r, upgrade, h, q...)
:pt.:hp2.-v, -V, -h:ehp2.
:pd.version, configuration, aide
:pt.:hp2.-w, -x, -X:ehp2.
:pd.avertissements, noms approchants, liste des paquetages de l'index
:eparml.
:p.:hp7.Description:ehp7.
:p.Zero CPAN, clone de la commande cpan de Perl &colon. il lit l'index 02packages du CPAN (HTTPS par TLS32.DLL), t&ea.l&ea.charge et d&ea.balle les archives .tar.gz (inflate et tar int&ea.gr&ea.s), lit META.json, META.yml et Makefile.PL, r&ea.sout les pr&ea.requis, lance les tests t/*.t avec PERL.EXE et installe dans C&colon.\PERL\SITE\LIB. Les distributions qui contiennent du code C (XS) sont refus&ea.es. Sans r&ea.seau, un d&ea.p&oc.t int&ea.gr&ea. (zero&colon.) fournit quelques modules de d&ea.monstration (Zero&colon.&colon.Text, Zero&colon.&colon.Table...).
:p.:hp7.Exemple:ehp7.
:xmp.
CPAN Text&colon.&colon.Table
CPAN -M zero&colon. Zero&colon.&colon.Table
CPAN -D JSON&colon.&colon.PP
CPAN -l
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_PERL.PERL:elink..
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
:pt.:hp2./T&colon.WINDLL, /DLL:ehp2.
:pd.DLL PE 32 bits pour Windows et OS2-Zero (NOM.DLL) &colon. exportations par __declspec(dllexport), _export ou un fichier .DEF, DllMain facultatif, relocalisations
:pt.:hp2./DEF&colon.fichier:ehp2.
:pd.fichier de d&ea.finition de module (EXPORTS, LIBRARY) d'une DLL
:pt.:hp2./BASE&colon.adresse:ehp2.
:pd.adresse de base d'une DLL (d&ea.faut 10000000h)
:pt.:hp2.NOM.DLL, NOM.LIB:ehp2.
:pd.DLL appel&ea.e par le programme (ses exportations sont lues) ; aussi #pragma comment(lib, "NOM")
:pt.:hp2./T&colon.DOS:ehp2.
:pd.ex&ea.cutable MZ 8086 pour MS-DOS
:pt.:hp2./T&colon.LINUX32:ehp2.
:pd.ex&ea.cutable ELF i386 pour Linux, li&ea. statiquement, sans extension (aussi /T&colon.LINUX, /T&colon.ELF32) ; OS2-Zero le lance par ELFRUN
:pt.:hp2./T&colon.LINUX64:ehp2.
:pd.ex&ea.cutable ELF x86-64 pour Linux (aussi /T&colon.ELF64) &colon. long de 64 bits, pointeurs et size_t de 32 bits, m&ea.moire du programme sous 2 Go
:pt.:hp2./T&colon.MACOS64:ehp2.
:pd.ex&ea.cutable Mach-O x86-64 pour macOS en mode console, sans extension (aussi /T&colon.MACHO64, /T&colon.MACOS) &colon. mod&eg.le de /T&colon.LINUX64 ; OS2-Zero le lance par MACHORUN
:pt.:hp2./HEAP&colon.octets:ehp2.
:pd.taille du tas d'un programme macOS (d&ea.faut 64 Mo, 1 Go au plus)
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
:pt.:hp2.--turbocpp:ehp2.
:pd.extensions de Turbo C++ 3.0 (EDI Zero Turbo C++, TC) &colon. near, far, huge, cdecl, pascal, interrupt, _cs, _ds..., asm, __TURBOC__ = 0x0300, conio.h, dos.h, bios.h, mem.h, alloc.h, process.h ; cible DOS &colon. pseudo-registres _AX.._DH, _CS, _DS, _FLAGS..., geninterrupt, fonctions interrupt
:pt.:hp2./MODEL&colon.T|S|M|C|L|H:ehp2.
:pd.mod&eg.le de m&ea.moire (macros __TINY__..., avec --turbocpp)
:pt.:hp2./ANSIKW, /NESTED:ehp2.
:pd.mots cl&ea.s ANSI seuls, commentaires imbriqu&ea.s (avec --turbocpp)
:pt.:hp2./PASCAL, /OVERLAY:ehp2.
:pd.macros __PASCAL__, __OVERLAY__ (avec --turbocpp)
:pt.:hp2./CPU&colon.86|186|286|386:ehp2.
:pd.processeur (macro __CPPC_CPU__, avec --turbocpp)
:eparml.
:p.:hp7.Description:ehp7.
:p.Compilateur C++ (C++98/03 et une bonne partie de C++11 &colon. auto, lambdas, for sur un intervalle, enum class, constexpr...) pour OS/2, Windows et DOS ; il compile aussi le C. Biblioth&eg.ques C et C++ int&ea.gr&ea.es &colon. iostream, fstream, sstream, string, vector, list, map, set, algorithm... Plusieurs sources sont compil&ea.s et li&ea.s ensemble. Exemples dans C&colon.\CPP.
:p.Cibles Linux (/T&colon.LINUX32, /T&colon.LINUX64) &colon. ex&ea.cutable ELF statique, sans interpr&eg.te ni biblioth&eg.que partag&ea.e ; la biblioth&eg.que int&ea.gr&ea.e appelle directement Linux (INT 80h en 32 bits, SYSCALL en 64 bits). Le m&ec.me fichier tourne sur un vrai Linux et sous OS2-Zero (couche ELFRUN). En 64 bits, le code 80386 est traduit en code x86-64 ; long vaut 64 bits, mais les pointeurs restent de 32 bits (comme l'ABI x32). Macros __linux__, __i386__ ou __x86_64__.
:p.Cible macOS (/T&colon.MACOS64) &colon. ex&ea.cutable Mach-O 64 bits (MH_EXECUTE, x86-64) qui ne demande que dyld et libSystem sans en appeler les fonctions &colon. la biblioth&eg.que int&ea.gr&ea.e fait elle-m&ec.me ses appels syst&eg.me (SYSCALL, num&ea.ros BSD de macOS). M&ec.me code et m&ec.me mod&eg.le que /T&colon.LINUX64 (long de 64 bits, pointeurs de 32 bits, tout le programme sous 2 Go). Macros __APPLE__, __MACH__ et __x86_64__. Sous OS2-Zero, la couche MACHORUN l'ex&ea.cute.
:p.:hp7.Exemple:ehp7.
:xmp.
CPPC BONJOUR.CPP
CPPC /T&colon.WIN PRINCIP.CPP GEOM.CPP
CPPC --turbocpp /T&colon.WINDLL MADLL.CPP MADLL.DEF
CPPC --turbocpp /T&colon.WIN UTILDLL.CPP MADLL.DLL
CPPC /T&colon.LINUX64 C&colon.\TCPP\LINUX.CPP
CPPC /T&colon.MACOS64 C&colon.\TCPP\MACOS.CPP
:exmp.
:p.Tapez :hp2.CPPC /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_TC.TC:elink., :link reftype=hd refid=C_CSC.CSC:elink., :link reftype=hd refid=C_COBOLC.COBOLC:elink., :link reftype=hd refid=C_ELFRUN.ELFRUN:elink..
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
:p.Avec la carte d'OS2PC -GD, qui donne aussi les lignes du source, T, P, F8 et F10 avancent d'une ligne en mode Source et :hp2.BP .43:ehp2. arr&ec.te &ag. la ligne 43. :hp2.A:ehp2. assemble des instructions du 386 dans le programme, :hp2.RM:ehp2. montre les registres MMX, :hp2.DI:ehp2. la table IDT, :hp2.DM:ehp2. les blocs de m&ea.moire, :hp2.Z:ehp2. met un double mot &ag. z&ea.ro. Un point d'arr&ec.t dans une DLL passe par les registres DR0 &ag. DR3 (quatre au plus). Sur une exception, le programme reste arr&ec.t&ea. &colon. apr&eg.s une correction (R, E), G, T ou P reprennent l'instruction (exemple C&colon.\CV\CVEXC.EXE). Dans une fen&ec.tre OS/2, F10 et Alt seul vont au d&ea.bogueur, Alt+Espace ouvre le menu de la fen&ec.tre. L'&ea.cran reste en 25 lignes (/43 et /50 &colon. message CV0105).
:p.:hp7.Exemple:ehp7.
:xmp.
CV C&colon.\CV\CVDEMO.EXE
CV /C"BP CARRE;G" C&colon.\CV\CVDEMO.EXE
:exmp.
:p.Tapez :hp2.CV /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_DEBUG.DEBUG:elink., :link reftype=hd refid=C_OS2PC.OS2PC:elink..
:h2 res=3811 id=C_CVS.CVS
:i1.CVS
:i1.Zero CVS
:i1.Concurrent Versions System
:i1.gestion de versions
:p.:hp2.CVS:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
CVS [-d d&ea.p&oc.t] [-q | -Q] [-n] [-f] commande [options] [fichiers]
CVS --help | -H commande
CVS /?
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=24 break=fit compact.
:pt.:hp2.init, import:ehp2.
:pd.cr&ea.e un d&ea.p&oc.t ; importe un projet (branche du fournisseur 1.1.1)
:pt.:hp2.checkout (co), export:ehp2.
:pd.extrait une copie de travail ; exporte sans r&ea.pertoires CVS
:pt.:hp2.update (up), status:ehp2.
:pd.met &ag. jour (fusion &ag. trois voies, conflits marqu&ea.s) ; &ea.tat des fichiers
:pt.:hp2.add, remove (rm), commit (ci):ehp2.
:pd.ajoute, retire, envoie les modifications
:pt.:hp2.log, diff, annotate:ehp2.
:pd.historique, diff&ea.rences (-u, -c), auteur de chaque ligne
:pt.:hp2.tag, rtag:ehp2.
:pd.&ea.tiquettes et branches (-b)
:pt.:hp2.history, rlog, rannotate, release, version:ehp2.
:pd.historique du d&ea.p&oc.t, commandes sur des modules du d&ea.p&oc.t
:pt.:hp2.login, logout:ehp2.
:pd.mot de passe d'un serveur &colon.pserver&colon. (fichier .cvspass, brouill&ea. comme cvs)
:pt.:hp2.-d d&ea.p&oc.t:ehp2.
:pd.C&colon.\CVSROOT, &colon.local&colon.C&colon.\CVSROOT ou &colon.pserver&colon.utilisateur@h&oc.te&colon./chemin (sinon la variable CVSROOT ou CVS\Root)
:eparml.
:p.:hp7.Description:ehp7.
:p.Zero CVS &colon. la commande cvs d'OS2-Zero, clone de CVS 1.12. Le d&ea.p&oc.t est un r&ea.pertoire de fichiers RCS (,v, Attic, CVSROOT) lisible et modifiable par le cvs d'origine ; la copie de travail a ses r&ea.pertoires CVS (Root, Repository, Entries). Sorties et codes de retour de cvs ; l'aide est en fran&cc.ais. Le mot de passe n'est jamais &ea.crit en clair.
:p.:hp7.Exemple:ehp7.
:xmp.
SET CVSROOT=D&colon.\ARCHIVES
CVS init
CVS import -m "Import initial" appli gladir debut
CVS checkout appli
CVS commit -m "Version 1.1"
:exmp.
:p.Tapez :hp2.CVS /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_HG.HG:elink., :link reftype=hd refid=C_SVN.SVN:elink., :link reftype=hd refid=C_GIT.GIT:elink..
:h2 res=3176 id=C_DBASE.DBASE
:i1.DBASE
:i1.Zero dBASE
:i1.bases de donn&ea.es (dBASE III Plus)
:p.:hp2.DBASE:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
DBASE [programme[.PRG]] [/FR | /EN] [/INVITE]
DBASE /TEST [r&ea.pertoire]
DBASE /EXEMPLES [r&ea.pertoire]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.programme:ehp2.
:pd.programme dBASE (.PRG) &ag. ex&ea.cuter (comme DO programme), puis le point d'invite
:pt.:hp2./FR /EN:ehp2.
:pd.langue des messages et des menus (sinon la variable LANGUAGE)
:pt.:hp2./INVITE:ehp2.
:pd.commence au point d'invite plut&oc. que dans l'Assistant
:pt.:hp2./TEST:ehp2.
:pd.essais automatiques (cr&ea.ation d'une base, ajouts, m&ea.mos, index, SEEK, LOCATE, COUNT/SUM, PACK, rapport, &ea.tiquettes, programme, fonctions, SAVE/RESTORE, SORT, COPY, TOTAL, index de 3000 cl&ea.s), r&ea.sultats et sommes de contr&oc.le sur le port s&ea.rie COM1
:pt.:hp2./EXEMPLES:ehp2.
:pd.&ea.crit les bases, index, rapports, &ea.tiquettes, &ea.cran de saisie et programmes d'exemple
:eparml.
:p.:hp7.Description:ehp7.
:p.Gestionnaire de bases de donn&ea.es en mode texte &ag. la mani&eg.re de dBASE III Plus (d'apr&eg.s le prototype DBASE.PAS de Corail), en session plein &ea.cran ou dans une fen&ec.tre OS/2. L'Assistant (menus Installer, Cr&ea.er, Mettre &ag. jour, Position, Extraire, Organiser, Modifier, Outils) montre la commande qu'il construit &ag. la ligne d'action ; F2 ou ASSIST y revient, &Ea.chap passe au point d'invite.
:p.Au point d'invite, le langage de commandes de dBASE III Plus &colon. USE, APPEND, EDIT, BROWSE, REPLACE, DELETE, PACK, INDEX ON, SEEK, LOCATE, LIST, REPORT FORM, LABEL FORM, SORT, COPY, TOTAL, SET RELATION, SET FILTER, CREATE, MODIFY STRUCTURE, MODIFY COMMAND, DO, IF, DO WHILE, DO CASE, PROCEDURE, @ SAY GET, READ, les variables m&ea.moire, les macros (&amp.) et les fonctions (SUBSTR, STR, DTOC, IIF, TRANSFORM, FOUND, RECNO...). HELP commande affiche l'aide d'une commande.
:p.Les fichiers sont ceux de dBASE III Plus &colon. bases .DBF et m&ea.mos .DBT, index .NDX, rapports .FRM, &ea.tiquettes .LBL, &ea.crans .FMT, requ&ec.tes .QRY, vues .VUE, catalogues .CAT, variables .MEM, programmes .PRG. Sans programme, DBASE se place dans C&colon.\DBASE (exemples CLIENTS, PRODUITS, FACTURES, MENU.PRG, FACTURE.PRG).
:p.:hp7.Exemple:ehp7.
:xmp.
DBASE
DBASE MENU
DBASE /INVITE /EN
:exmp.
:p.Tapez :hp2.DBASE /?:ehp2. pour l'aide.
:p.Voir aussi : :link reftype=hd refid=C_123.123:elink., :link reftype=hd refid=C_SQLCMD.SQLCMD:elink..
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
:h2 res=540 id=C_DIS6502.DIS6502
:i1.DIS6502
:i1.d&ea.sassembleur
:p.:hp2.DIS6502:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
DIS6502 [-A=adr] [-D=adr,nb] [-S] [-O=nom] fichier
:exmp.
:p.:hp7.Description:ehp7.
:p.D&ea.sassembleur MOS 6502 &colon. listing, ou source r&ea.assemblable par ASM6502 avec -S (ORG, &ea.tiquettes Lxxxx, DB). -A origine, -D zone de donn&ea.es, -O fichier de sortie ; nombres 512, $0200, 0x0200 ou 0200H. Les opcodes non document&ea.s sont &ea.crits en DB en mode -S. Port&ea. du d&ea.p&oc.t DEV-COOLS.
:p.Tapez :hp2.DIS6502 /?:ehp2. pour l'aide compl&eg.te.
:h2 res=541 id=C_DIS6809.DIS6809
:i1.DIS6809
:i1.d&ea.sassembleur
:p.:hp2.DIS6809:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
DIS6809 [-A=adr] [-D=adr,nb] [-S] [-O=nom] fichier
:exmp.
:p.:hp7.Description:ehp7.
:p.D&ea.sassembleur Motorola 6809 &colon. reconna&ic.t les modules OS-9 (en-t&ec.te, nom, point d'entr&ea.e, CRC) ; source r&ea.assemblable par OS9ASM avec -S (OPT M, ORG, PCR, FCB pour les encodages que l'assembleur ne reproduit pas). Port&ea. du d&ea.p&oc.t DEV-COOLS.
:p.Tapez :hp2.DIS6809 /?:ehp2. pour l'aide compl&eg.te.
:h2 res=542 id=C_DIS8080.DIS8080
:i1.DIS8080
:i1.d&ea.sassembleur
:p.:hp2.DIS8080:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
DIS8080 [-A=adr] [-D=adr,nb] [-S] [-O=nom] fichier
:exmp.
:p.:hp7.Description:ehp7.
:p.D&ea.sassembleur Intel 8080/8085 (RIM, SIM) &colon. listing ou source r&ea.assemblable par ASM8080 (-S) ; un .COM prend l'origine 0100H ; -d ADDR COUNT est aussi admis. Port&ea. du d&ea.p&oc.t DEV-COOLS.
:p.Tapez :hp2.DIS8080 /?:ehp2. pour l'aide compl&eg.te.
:h2 res=543 id=C_DISCRAY1.DISCRAY1
:i1.DISCRAY1
:i1.d&ea.sassembleur
:p.:hp2.DISCRAY1:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
DISCRAY1 fichier [-O=listing] [-A=adresse] [-LE] [-NC]
:exmp.
:p.:hp7.Description:ehp7.
:p.D&ea.sassembleur du supercalculateur Cray-1 (parcelles de 16 bits, adresses en octal) &colon. -LE parcelles petit-boutistes, -NC sans les parcelles en octal ; codes vectoriels 160 &ag. 177 d&ea.cod&ea.s ; code de retour 4 si des instructions sont tronqu&ea.es. Port&ea. du d&ea.p&oc.t DEV-COOLS.
:p.Tapez :hp2.DISCRAY1 /?:ehp2. pour l'aide compl&eg.te.
:h2 res=544 id=C_DISDCU.DISDCU
:i1.DISDCU
:i1.d&ea.sassembleur
:p.:hp2.DISDCU:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
DISDCU fichier.dcu [fichier.pas]
:exmp.
:p.:hp7.Description:ehp7.
:p.D&ea.compile une unit&ea. Delphi compil&ea.e (.DCU Win32, Delphi 2 &ag. 11 environ) en source .PAS &colon. uses, types simples, variables, constantes, classes et proc&ea.dures, avec le code 80386 d&ea.sassembl&ea. dans un bloc asm et les appels nomm&ea.s par les correctifs. Code de retour 0 (complet), 1 (erreur) ou 2 (partiel). Port&ea. du d&ea.p&oc.t DEV-COOLS.
:p.Tapez :hp2.DISDCU /?:ehp2. pour l'aide compl&eg.te.
:h2 res=545 id=C_DISEXE.DISEXE
:i1.DISEXE
:i1.d&ea.sassembleur
:p.:hp2.DISEXE:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
DISEXE [-16|-32] [-o fichier] [-map fichier] [-v] [-hex] fichier.exe
:exmp.
:p.:hp7.Description:ehp7.
:p.D&ea.sassembleur de programmes .EXE MZ (DOS 16 bits) et PE 32 bits &colon. source .ASM (syntaxe MASM) avec &ea.tiquettes sub_/loc_, importations, donn&ea.es et cha&ic.nes, puis un rapport. Nouveau d&ea.codeur x86 (8086 &ag. P6, x87, pr&ea.fixes, ModR/M, SIB), v&ea.rifi&ea. contre objdump. Port&ea. du d&ea.p&oc.t DEV-COOLS.
:p.Tapez :hp2.DISEXE /?:ehp2. pour l'aide compl&eg.te.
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
:h2 res=546 id=C_DISNT.DISNT
:i1.DISNT
:i1.d&ea.sassembleur
:p.:hp2.DISNT:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
DISNT [options] fichier
:exmp.
:p.:hp7.Description:ehp7.
:p.Analyseur et d&ea.sassembleur d'images PE/COFF de Windows NT (programmes, DLL, pilotes .SYS ; les EXE et DLL d'OS2-Zero sont aussi des PE32) &colon. en-t&ec.tes, sections, importations (DLL!fonction), exportations, relogements, cha&ic.nes, et code 32 bits avec appels nomm&ea.s par l'IAT. /O&colon. /IMPORTS /EXPORTS /RELOC /STRINGS /ENTRY /XREF /DEMANGLE /SYSCALL /ASM&colon.NASM... (DISNT /?). Port&ea. du d&ea.p&oc.t DEV-COOLS.
:p.Tapez :hp2.DISNT /?:ehp2. pour l'aide compl&eg.te.
:h2 res=547 id=C_DISOBJ.DISOBJ
:i1.DISOBJ
:i1.d&ea.sassembleur
:p.:hp2.DISOBJ:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
DISOBJ [fichier-obj] [sortie] [/LANGUAGE&colon.TEXT|TURBOPASCAL]
:exmp.
:p.:hp7.Description:ehp7.
:p.Analyse et d&ea.sassemble un fichier objet .OBJ, OMF (MASM, TASM, Turbo Pascal, NASM, 16 et 32 bits) ou COFF i386 &colon. chaque enregistrement (LNAMES, SEGDEF, PUBDEF, EXTDEF, LEDATA, FIXUPP...) ou les sections et symboles COFF, et le code annot&ea. par les corrections. Sans fichier, il le demande ; sans sortie, le r&ea.sultat va &ag. l'&ea.cran. Port&ea. du d&ea.p&oc.t DEV-COOLS.
:p.Tapez :hp2.DISOBJ /?:ehp2. pour l'aide compl&eg.te.
:h2 res=548 id=C_DISOVL.DISOVL
:i1.DISOVL
:i1.d&ea.sassembleur
:p.:hp2.DISOVL:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
DISOVL [-o fichier] [-loadseg&colon.XXXX] [-reloc&colon.XXXX] [-entry&colon.XXXX] [-map fichier] [-v] [-hex] fichier.ovl
:exmp.
:p.:hp7.Description:ehp7.
:p.D&ea.sassemble un overlay DOS (.OVL, en-t&ec.te MZ) en .ASM 8086/80286/80386 &colon. suit le flux d'ex&ea.cution, nomme les sous-programmes et les &ea.tiquettes, applique les relogements MZ, annote les interruptions DOS et les ports, signale les instructions du mode prot&ea.g&ea. et finit par un rapport. Port&ea. du d&ea.p&oc.t DEV-COOLS.
:p.Tapez :hp2.DISOVL /?:ehp2. pour l'aide compl&eg.te.
:h2 res=549 id=C_DISPAK.DISPAK
:i1.DISPAK
:i1.d&ea.sassembleur
:p.:hp2.DISPAK:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
DISPAK [options] fichier.pak [fichier.asm]
:exmp.
:p.:hp7.Description:ehp7.
:p.D&ea.sassemble une cartouche .PAK du TRS-80 Color Computer 3 (6809E ou HD6309 avec -cpu 6309 ; en-t&ec.te PAK reconnu, ou ROM brute) en .ASM, liste .LST ou texte &colon. &ea.tiquettes, octets, cycles, registres GIME/SAM/PIA, EQU, r&ea.f&ea.rences crois&ea.es, cha&ic.nes, symboles (-symbols). DISPAK -h pour toutes les options. Port&ea. du d&ea.p&oc.t DEV-COOLS.
:p.Tapez :hp2.DISPAK /?:ehp2. pour l'aide compl&eg.te.
:h2 res=550 id=C_DISPCODE.DISPCODE
:i1.DISPCODE
:i1.d&ea.sassembleur
:p.:hp2.DISPCODE:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
DISPCODE fichier [/S=d&ea.but] [/N=nb] [/NOOPCODE]
:exmp.
:p.:hp7.Description:ehp7.
:p.D&ea.sassembleur de p-code UCSD p-System II ; la sortie est relue telle quelle par ASMPCODE. Port&ea. du d&ea.p&oc.t DEV-COOLS.
:p.Tapez :hp2.DISPCODE /?:ehp2. pour l'aide compl&eg.te.
:h2 res=551 id=C_DISPRG.DISPRG
:i1.DISPRG
:i1.d&ea.sassembleur
:p.:hp2.DISPRG:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
DISPRG fichier.prg [-o sortie.s] [-v] [-hex] [-sym] [-reloc] [-data]
:exmp.
:p.:hp7.Description:ehp7.
:p.D&ea.sassembleur des programmes Atari ST (.PRG, .TOS, .TTP, .APP, .GTP, .ACC, 68000) en source .S &colon. sections TEXT, DATA et BSS, table des symboles, relogements ; les modes d'adressage interdits sur le 68000 deviennent des DC.W. Port&ea. du d&ea.p&oc.t DEV-COOLS.
:p.Tapez :hp2.DISPRG /?:ehp2. pour l'aide compl&eg.te.
:h2 res=552 id=C_DISSYS.DISSYS
:i1.DISSYS
:i1.d&ea.sassembleur
:p.:hp2.DISSYS:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
DISSYS fichier [/O&colon.fichier] [/FMT&colon.SYS|COM|EXE|RAW|AUTO] [/SEG&colon.xxxx] [options]
:exmp.
:p.:hp7.Description:ehp7.
:p.D&ea.sassembleur r&ea.cursif de noyaux et pilotes DOS 16 bits (MSDOS.SYS, IO.SYS, pilotes DEVICE=, .COM, .EXE MZ, image brute comme OS2LDR) &colon. suit les CALL et JMP, annote l'en-t&ec.te de pilote (Strategy, Interrupt), les appels INT 21h/2Fh/13h/10h et les structures DOS (DPB, SFT, MCB, InDOS). Exemple &colon. DISSYS C&colon.\OS2LDR /FMT&colon.RAW /SEG&colon.2000 /O&colon.D&colon.\LDR.ASM. Port&ea. du d&ea.p&oc.t DEV-COOLS.
:p.Tapez :hp2.DISSYS /?:ehp2. pour l'aide compl&eg.te.
:h2 res=553 id=C_DISZ80.DISZ80
:i1.DISZ80
:i1.d&ea.sassembleur
:p.:hp2.DISZ80:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
DISZ80 [-A=adr] [-D=adr,nb] [-S] [-O=nom] fichier
:exmp.
:p.:hp7.Description:ehp7.
:p.D&ea.sassembleur Zilog Z80 complet (CB, ED, DD/FD, DDCB, IXH/IXL, SLL) &colon. listing ou source r&ea.assemblable par ASMZ80 (-S). Port&ea. du d&ea.p&oc.t DEV-COOLS.
:p.Tapez :hp2.DISZ80 /?:ehp2. pour l'aide compl&eg.te.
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
:h2 res=270 id=C_EDIT.EDIT
:i1.EDIT
:i1.&ea.diteur de texte plein &ea.cran
:p.:hp2.EDIT:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
EDIT [/ASCII128] [[unit&ea.&colon.][chemin]nomfich]
commande | EDIT
EDIT /TEST
EDIT /BENCH
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.nomfich:ehp2.
:pd.fichier &ag. ouvrir (noms longs accept&ea.s) ; un fichier qui n'existe pas est cr&ea.&ea. &ag. la premi&eg.re sauvegarde
:pt.:hp2./ASCII128:ehp2.
:pd.cadres dessin&ea.s avec les caract&eg.res - | +
:pt.:hp2./TEST:ehp2.
:pd.essais automatiques, r&ea.sultats sur le port s&ea.rie COM1
:pt.:hp2./BENCH:ehp2.
:pd.mesures sur un texte de 20 000 lignes (lecture, affichage, recherche, remplacer tout, tri, annuler, sauvegarde), temps sur COM1
:eparml.
:p.:hp7.Description:ehp7.
:p.&Ea.diteur de texte en mode texte &ag. la mani&eg.re de l'&ea.diteur de MS-DOS (portage d'EDIT.PAS de Pasdows95), en session plein &ea.cran ou dans une fen&ec.tre OS/2 &colon. menus Fichier, Edition, Recherche, Vue, Options et Aide (Alt, F10 ou Alt+lettre), s&ea.lection par Maj+d&ea.placement, presse-papiers du syst&eg.me (Ctrl+X, Ctrl+C, Ctrl+V), recherche et remplacement (F3), fen&ec.tre fragment&ea.e (F6), souris en plein &ea.cran. F1 affiche les touches.
:p.S&ea.lection en bloc (rectangulaire) par Alt+Maj+fl&eg.ches ou Alt+glisser &colon. la frappe, Retour arri&eg.re et Suppr agissent sur toutes les lignes du bloc, Ctrl+C et Ctrl+V copient et collent en colonne. Les menus se conduisent &ag. la souris (survol, sous-menus en cascade, clic ailleurs pour fermer).
:p.Le menu Edition a aussi les articles du Bloc-notes &colon. Annuler (Ctrl+Z, un niveau, un second Annuler r&ea.tablit), S&ea.lectionner tout (Ctrl+A), Heure/Date (F5), Indentation (Tab, Maj+Tab), MAJUSCULE/minuscule (Ctrl+Maj+U, Ctrl+U), Ligne (dupliquer Ctrl+D, joindre Ctrl+J, d&ea.placer Ctrl+Maj+Haut/Bas, doubles, lignes vides, inverser, trier), Commentaire (Ctrl+Q) et Traitement des espacements.
:p.Quand l'entr&ea.e standard est redirig&ea.e et qu'aucun fichier n'est donn&ea., EDIT ouvre le texte re&cc.u dans un document sans nom (SANSNOM1).
:p.:hp7.Exemples:ehp7.
:xmp.
EDIT D&colon.\NOTES.TXT
HISTORY | EDIT
TYPE C&colon.\CONFIG.SYS | EDIT
:exmp.
:p.Tapez :hp2.EDIT /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_EDLIN.EDLIN:elink..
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
:h2 res=3700 id=C_ELFRUN.ELFRUN
:i1.ELFRUN
:i1.programme Linux (ELF)
:i1.couche Linux
:p.:hp2.ELFRUN:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ELFRUN programme [arguments...]
ELFRUN /INFO programme
ELFRUN /TRACE programme [arguments...]
ELFRUN /TEST
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml compact tsize=14 break=none.
:pt.:hp2.programme:ehp2.
:pd.programme Linux (fichier ELF) &ag. ex&ea.cuter, suivi de ses arguments
:pt.:hp2./INFO:ehp2.
:pd.d&ea.crit le fichier ELF (classe, processeur, segments, interpr&eg.te) sans l'ex&ea.cuter
:pt.:hp2./TRACE:ehp2.
:pd.affiche chaque appel syst&eg.me de Linux et, &ag. la fin, le nombre d'instructions
:pt.:hp2./TEST:ehp2.
:pd.essais du processeur et des appels syst&eg.me, r&ea.sultats sur le port s&ea.rie COM1
:eparml.
:p.:hp7.Description:ehp7.
:p.Couche Linux d'OS2-Zero &colon. ex&ea.cute un programme Linux li&ea. statiquement, au format ELF 64 bits pour x86-64 ou ELF 32 bits pour i386 (par exemple les commandes du dossier BINLINUX du d&ea.p&oc.t DEV-COOLS, produites par Free Pascal). Le code du programme est interpr&ea.t&ea. (processeur x86-64 &ea.crit en Pascal, avec SSE, SSE2 et x87) et ses appels syst&eg.me de Linux sont traduits vers OS2-Zero.
:p.Il n'est pas n&ea.cessaire de taper ELFRUN &colon. le chargeur du noyau reconna&ic.t la signature d'un fichier ELF et lance ELFRUN tout seul. Il suffit de taper le nom du programme (avec ou sans chemin, recherch&ea. dans le r&ea.pertoire courant puis dans le PATH) dans CMD.EXE ou Bash, d'appuyer sur Entr&ea.e dans North Commander ou de cliquer deux fois sur le fichier dans l'Explorateur OS2-Zero ou dans un dossier du bureau.
:p.L'entr&ea.e et la sortie standard sont celles de la commande &colon. les redirections (> < >>) et les tubes (|) marchent. Les chemins de Linux sont accept&ea.s &colon. /x/y d&ea.signe x\y de l'unit&ea. courante.
:p.Les programmes produits par :link reftype=hd refid=C_OS2PC.OS2PC:elink. -CLINUX32 ou -CLINUX64 (et par Bor&ea.al Pascal ou Zero Turbo Pascal, Compiler, Cible, Linux) s'ex&ea.cutent de la m&ec.me fa&cc.on ; en mode caract&eg.re du terminal (ReadKey de l'unit&ea. Crt), ELFRUN lit chaque touche et rend les touches sp&ea.ciales sous forme de s&ea.quences d'&ea.chappement.
:p.Un programme li&ea. dynamiquement (qui demande /lib64/ld-linux-x86-64.so.2) est refus&ea. avec un message &colon. il faut une version li&ea.e statiquement. Code de sortie &colon. celui du programme ; 126 fichier non ex&ea.cutable, 127 introuvable, 132 instruction inconnue, 216 acc&eg.s m&ea.moire.
:p.:hp7.Exemples:ehp7.
:xmp.
CD \LINUX
ASM68 TEST.ASM -l TEST.LST
ASC2C DATA.TXT > OUT.TXT
ELFRUN /INFO HEXDUMP
:exmp.
:p.Tapez :hp2.ELFRUN /?:ehp2. pour l'aide compl&eg.te.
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
:h2 res=3940 id=C_FTP.FTP
:i1.FTP
:i1.transfert de fichiers
:i1.client FTP
:p.:hp2.FTP:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
FTP [-v] [-n] [-i] [-d] [-g] [-t] [-p]
    [-A] [-s&colon.fichier] [-w&colon.taille]
    [-P&colon.port] [h&oc.te [port]]
FTP ftp&colon.//[nom[&colon.mdp]@]h&oc.te[&colon.port]/chemin
FTP /?
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=16 break=fit compact.
:pt.:hp2.-v:ehp2.
:pd.n'affiche pas les r&ea.ponses du serveur (sauf les erreurs)
:pt.:hp2.-n:ehp2.
:pd.pas d'ouverture de session automatique &ag. la connexion (commande user ensuite)
:pt.:hp2.-i:ehp2.
:pd.pas de confirmation pour mget, mput et mdelete
:pt.:hp2.-d:ehp2.
:pd.d&ea.bogage &colon. affiche les commandes envoy&ea.es au serveur (---> USER...)
:pt.:hp2.-g:ehp2.
:pd.pas de jokers dans les noms de fichiers
:pt.:hp2.-p, -a:ehp2.
:pd.mode passif (EPSV puis PASV, par d&ea.faut) ; mode actif (PORT)
:pt.:hp2.-A:ehp2.
:pd.session anonyme (anonymous)
:pt.:hp2.-s&colon.fichier:ehp2.
:pd.lit les commandes dans un fichier, puis l'entr&ea.e standard ; les r&ea.ponses aux questions (nom, mot de passe) y sont lues aussi, comme sous Windows
:pt.:hp2.-w&colon.taille:ehp2.
:pd.taille du tampon de transfert (512 &ag. 32768 octets)
:pt.:hp2.-P&colon.port:ehp2.
:pd.port du serveur (21 par d&ea.faut ; aussi &odq.FTP h&oc.te port&cdq.)
:eparml.
:p.:hp7.Commandes &ag. l'invite ftp>:ehp7.
:parml tsize=22 break=fit compact.
:pt.:hp2.open, close, bye:ehp2.
:pd.connexion &ag. un serveur ; fermeture ; fin (aussi disconnect, quit)
:pt.:hp2.user, pass, account:ehp2.
:pd.ouverture de session (mot de passe tap&ea. sans &ea.cho)
:pt.:hp2.ls, dir, mls, mdir:ehp2.
:pd.liste des noms (NLST) ou d&ea.taill&ea.e (LIST), &ag. l'&ea.cran ou dans un fichier local
:pt.:hp2.cd, cdup, pwd, lcd:ehp2.
:pd.r&ea.pertoire distant ; r&ea.pertoire local
:pt.:hp2.get, put, append:ehp2.
:pd.re&cc.oit, envoie, ajoute un fichier (aussi recv, send)
:pt.:hp2.mget, mput, mdelete:ehp2.
:pd.plusieurs fichiers, jokers * ? [...] (locaux pour mput, distants pour mget)
:pt.:hp2.reget, restart:ehp2.
:pd.reprise d'un transfert interrompu (REST)
:pt.:hp2.ascii, binary, type:ehp2.
:pd.mode texte (fins de ligne CR LF) ou binaire (aussi image, tenex)
:pt.:hp2.passive, active:ehp2.
:pd.connexions de donn&ea.es passives (EPSV, PASV) ou actives (PORT)
:pt.:hp2.delete, rename, mkdir, rmdir:ehp2.
:pd.fichiers et r&ea.pertoires distants
:pt.:hp2.size, modtime, newer:ehp2.
:pd.taille (SIZE), date (MDTM) ; get si le fichier distant est plus r&ea.cent
:pt.:hp2.quote, site, rhelp:ehp2.
:pd.commande telle quelle (aussi literal) ; SITE ; aide du serveur
:pt.:hp2.prompt, hash, bell, glob:ehp2.
:pd.bascules &colon. confirmations, marques #, bip, jokers (aussi verbose, debug, trace)
:pt.:hp2.status, system:ehp2.
:pd.&ea.tat de la session ; syst&eg.me distant (SYST)
:pt.:hp2.macdef, $:ehp2.
:pd.d&ea.finit une macro, ex&ea.cute une macro ($1 &ag. $9 &colon. arguments)
:pt.:hp2.!commande:ehp2.
:pd.commande de CMD.EXE (! seul &colon. CMD.EXE, EXIT pour revenir)
:pt.:hp2.help, ?:ehp2.
:pd.liste des commandes ; help commande &colon. d&ea.tail
:eparml.
:p.:hp7.Description:ehp7.
:p.Clone de la commande ftp d'OS/2 Warp (TCP/IP d'IBM), de Windows et de BSD, d'apr&eg.s FTP.PAS du d&ea.p&oc.t NETWORKKIT-P &colon. m&ec.mes options, m&ec.mes commandes (abr&ea.geables), sockets de TCPIP32.DLL. Apr&eg.s l'ouverture de session, un serveur &odq.UNIX Type&colon. L8&cdq. passe en binaire et les noms passent en UTF-8 si le serveur l'annonce (FEAT). Le mode ascii convertit les fins de ligne (CR LF sur le r&ea.seau).
:p.Les commandes peuvent venir d'un fichier (-s&colon., FTP < fichier, tube) &colon. elles sont recopi&ea.es apr&eg.s l'invite, sans les mots de passe. Fichier NETRC (variable NETRC, %ETC%\NETRC, %HOME%\NETRC ou C&colon.\NETRC) &colon. machine, login, password, account, macdef (macro init lanc&ea.e &ag. la connexion). FTPMODE=active ou passive choisit le mode des connexions de donn&ea.es.
:p.Codes de sortie &colon. 0 succ&eg.s, 1 commande ou transfert en &ea.chec, 2 erreur de syntaxe, 3 connexion impossible ou coup&ea.e, 4 session refus&ea.e. Limites &colon. pas d'IPv6, pas de FTPS (AUTH TLS), fichiers de moins de 2 Go.
:p.:hp7.Exemple:ehp7.
:xmp.
FTP ftp.exemple.com
FTP -s&colon.ENVOI.FTP
FTP -n -i 10.0.2.2 2121 < COMMANDES.TXT
FTP ftp&colon.//ftp.exemple.com/pub/LISEZMOI.TXT
:exmp.
:p.Tapez :hp2.FTP /?:ehp2. pour l'aide des param&eg.tres et :hp2.help:ehp2. &ag. l'invite ftp> pour les commandes.
:p.Voir aussi : :link reftype=hd refid=C_CURL.CURL:elink., :link reftype=hd refid=C_WGET.WGET:elink., :link reftype=hd refid=C_PING.PING:elink..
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
:p.Voir aussi : :link reftype=hd refid=C_SVN.SVN:elink., :link reftype=hd refid=C_LAZYGIT.LAZYGIT:elink..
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
:h2 res=3772 id=C_HC.HC
:i1.HC
:i1.WinHelp
:i1.compilateur d'aide
:i1.fichier .HLP
:i1.WinHelp 4
:i1.KWBTREE
:p.:hp2.HC:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
HC [options] projet[.HPJ]
HC /DUMP fichier.HLP
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2./A:ehp2.
:pd.compiler tous les topics, m&ec.me ceux qui ne sont pas r&ea.f&ea.renc&ea.s
:pt.:hp2./C, /P:ehp2.
:pd.supprimer ; garder les fichiers interm&ea.diaires
:pt.:hp2./E:ehp2.
:pd.arr&ec.ter &ag. la premi&eg.re erreur
:pt.:hp2./L:ehp2.
:pd.journal d&ea.taill&ea. (projet.LOG)
:pt.:hp2./N:ehp2.
:pd.ne pas compresser le fichier interne |TOPIC
:pt.:hp2./M, /V, /Q:ehp2.
:pd.plus d'informations ; mode verbeux ; mode silencieux
:pt.:hp2./T:ehp2.
:pd.statistiques et temps de compilation
:pt.:hp2./W30, /W31:ehp2.
:pd.produire un fichier WinHelp 3.0 (sans compression) ; WinHelp 3.1 (d&ea.faut)
:pt.:hp2./W4, /4:ehp2.
:pd.produire un fichier WinHelp 4.0 (Windows 95) ; sans option, VERSION= de [OPTIONS], sinon WinHelp 4 si le projet a une ligne HCW= (Help Workshop), sinon 3.1
:pt.:hp2./DUMP:ehp2.
:pd.v&ea.rifier un .HLP &colon. en-t&ec.te, version de WinHelp et enregistrements de |SYSTEM, r&ea.pertoire interne (arbre B), fichiers internes, sommes CRC-32, contr&oc.le de chaque arbre B, liste de l'index des mots-cl&ea.s K et A
:eparml.
:p.:hp7.Description:ehp7.
:p.Compilateur d'aide WinHelp 3.x (clone du Microsoft Help Compiler), port&ea. du d&ea.p&oc.t DEV-COOLS. Le projet .HPJ (format INI &colon. [OPTIONS], [FILES], [MAP], [ALIAS], [BITMAPS], [CONFIG]) cite les sources .RTF ; chaque topic finit par \page et ses notes de bas de page donnent le contexte (#), le titre ($) et les mots-cl&ea.s (K). HC &ea.crit projet.HLP &colon. fichiers internes |SYSTEM, |TOPIC (compression LZ77 de WinHelp), |CONTEXT, |CTXOMAP, |TTLBTREE et l'index des mots-cl&ea.s |KWBTREE, |KWDATA, |KWMAP. Exemples dans C&colon.\HC.
:p.:hp2.Nouveau (demande 277).:ehp2. Les mots-cl&ea.s K forment l'index de WinHelp &colon. |KWBTREE est un arbre B de pages de 2048 octets (plusieurs pages feuilles et des pages d'index si l'index est grand), |KWDATA la liste des topics de chaque mot-cl&ea., |KWMAP la liste des pages feuilles. |CONTEXT (avec les contextes de [ALIAS]) et |TTLBTREE sont aussi de vrais arbres B. HC produit WinHelp 3.0, 3.1 ou 4.0 (Windows 95) &colon. en WinHelp 4, |SYSTEM version 33 avec LCID=, CHARSET=, DEFFONT=, INDEX_SEPARATORS=, CNT=, les mots-cl&ea.s A (ALink &colon. |AWBTREE, |AWDATA, |AWMAP) et le fichier de contenu &colon. la section [CONTENTS] du projet est &ea.crite dans projet.CNT. [WINDOWS], [CONFIG] et CITATION= donnent leurs enregistrements de |SYSTEM. Non pris en charge &colon. compression de phrases (Hall), |FONT, [MACROS].
:p.:hp7.Code de sortie:ehp7.
:p.0 r&ea.ussite (/DUMP &colon. fichier valide), 1 erreurs dans le projet (/DUMP &colon. anomalie), 2 ligne de commande, projet introuvable ou arr&ec.t par /E.
:p.:hp7.Exemple:ehp7.
:xmp.
CD C&colon.\HC
HC /V /T EXEMPLE.HPJ
HC /DUMP EXEMPLE.HLP
HC /T CMDINDEX.HPJ
HC /DUMP CMDINDEX.HLP
HC /W4 AIDE95.HPJ
:exmp.
:p.Tapez :hp2.HC /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_RC.RC:elink..
:h2 res=3812 id=C_HG.HG
:i1.HG
:i1.Zero Hg
:i1.Mercurial
:i1.gestion de versions
:p.:hp2.HG:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
HG [-R d&ea.p&oc.t] [--cwd r&ea.p] [-q] [-v] [--config section.cl&ea.=valeur] commande [arguments]
HG help [commande]
HG /?
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=24 break=fit compact.
:pt.:hp2.init, clone:ehp2.
:pd.cr&ea.e un d&ea.p&oc.t ; copie un d&ea.p&oc.t (chemin local ou http&colon.//)
:pt.:hp2.add, remove, addremove, forget, status (st):ehp2.
:pd.copie de travail (.hgignore)
:pt.:hp2.commit (ci), log, diff, annotate, cat:ehp2.
:pd.historique (log -G : graphe), diff&ea.rences, contenu &ag. une r&ea.vision
:pt.:hp2.update (up), merge, resolve, revert:ehp2.
:pd.change de r&ea.vision, fusionne, conflits
:pt.:hp2.branch, branches, tag, tags, heads:ehp2.
:pd.branches nomm&ea.es et &ea.tiquettes (.hgtags)
:pt.:hp2.pull, push, incoming, outgoing:ehp2.
:pd.&ea.changes (pull et clone aussi par HTTP)
:pt.:hp2.serve:ehp2.
:pd.serveur HTTP (port 8000) pour hg clone et hg pull
:pt.:hp2.summary, identify, parents, manifest, root, paths:ehp2.
:pd.renseignements
:eparml.
:p.:hp7.Description:ehp7.
:p.Zero Hg &colon. la commande hg d'OS2-Zero, clone de Mercurial. Le d&ea.p&oc.t .hg (revlog, dirstate, store) est celui de Mercurial &colon. m&ec.mes identifiants de changesets, d&ea.p&oc.ts lus et v&ea.rifi&ea.s par le Mercurial d'origine. L'auteur vient de HGUSER ou de [ui] username (.hg\hgrc, C&colon.\MERCURIAL.INI). Sorties et codes de retour de hg ; l'aide est en fran&cc.ais.
:p.:hp7.Exemple:ehp7.
:xmp.
HG init
HG add
HG commit -m "Version 1.0"
HG clone D&colon.\WEB D&colon.\COPIE
HG update 1
:exmp.
:p.Tapez :hp2.HG /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_CVS.CVS:elink., :link reftype=hd refid=C_GIT.GIT:elink., :link reftype=hd refid=C_SVN.SVN:elink..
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
:h2 res=3790 id=C_HTOP.HTOP
:i1.HTOP
:i1.processus
:i1.htop
:i1.priorit&ea.
:p.:hp2.HTOP:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
HTOP [-d d&ea.lai] [-s colonne] [-u [utilisateur]] [-p pid[,pid...]]
     [-t] [-C] [-F filtre] [--readonly]
HTOP -h | -v | /TEST
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=16 break=fit compact.
:pt.:hp2.-d d&ea.lai:ehp2.
:pd.temps entre deux mesures, en dixi&eg.mes de seconde (15 &colon. 1,5 s)
:pt.:hp2.-s colonne:ehp2.
:pd.colonne du tri &colon. PID, PPID, USER, PRIORITY, NICE, M_VIRT, M_RESIDENT, M_SHARE, STATE, PERCENT_CPU, PERCENT_MEM, TIME, NLWP, SESSION, COMM (ou CPU%, MEM%, TIME+...)
:pt.:hp2.-u [nom]:ehp2.
:pd.seulement les processus de cet utilisateur (sans nom &colon. celui de la session)
:pt.:hp2.-p pid,...:ehp2.
:pd.seulement ces processus
:pt.:hp2.-t:ehp2.
:pd.vue arborescente (parent et enfants)
:pt.:hp2.-C:ehp2.
:pd.monochrome (--no-color)
:pt.:hp2.-F texte:ehp2.
:pd.filtre sur le nom du programme
:pt.:hp2.--readonly:ehp2.
:pd.ni signal, ni changement de priorit&ea.
:pt.:hp2./TEST:ehp2.
:pd.une mesure, l'&ea.cran rendu en texte sur la sortie et des essais (console s&ea.rie)
:pt.:hp2.-h, /?:ehp2.
:pd.aide ; :hp2.-v:ehp2. version
:eparml.
:p.:hp7.Description:ehp7.
:p.Visualiseur interactif des processus en mode texte, &ag. la fa&cc.on de htop (Linux) &colon. en haut une jauge du processeur (vert les programmes, rouge le noyau), de la m&ea.moire et de l'&ea.change, le nombre de t&ac.ches et de fils, la charge moyenne (1, 5 et 15 minutes) et le temps depuis le d&ea.marrage ; puis la liste des processus (PID, USER, PRI, NI, VIRT, RES, SHR, S, CPU%, MEM%, TIME+, Commande), rafra&ic.chie toutes les 1,5 s.
:p.HTOP fonctionne en session plein &ea.cran, dans une fen&ec.tre OS/2 et dans un terminal SSH (Serveur SSH) ou sur la console s&ea.rie COM1 &colon. il y &ea.crit l'&ea.cran en s&ea.quences ANSI. La taille d'un terminal se donne par les variables COLUMNS et LINES (80 x 25 par d&ea.faut).
:p.Touches &colon. fl&eg.ches, Pg.pr&ea.c., Pg.suiv., D&ea.but, Fin choisir un processus ; F1 aide ; F2 configuration (gard&ea.e dans C&colon.\HTOP.CFG) ; F3 ou / chercher ; F4 ou \ filtrer ; F5 ou t arbre ; F6 trier (P, M, T, N, I) ; F7 et F8 priorit&ea. (Nice - et Nice +) ; F9 ou k envoyer un signal (le processus est arr&ec.t&ea.) ; Espace marquer ; u utilisateur ; K noyau ; Z pause ; F10 ou q quitter.
:p.OS2-Zero n'a pas d'utilisateurs Unix ni de fichier d'&ea.change &colon. USER est l'utilisateur SSH (sessions du Serveur SSH), system (noyau) ou root ; l'&ea.change vaut 0 ; NI est la classe de priorit&ea. d'OS/2 (temps libre 19, normale 0, serveur de premier plan -10, temps critique -20).
:p.:hp7.Exemple:ehp7.
:xmp.
HTOP
HTOP -t -d 30
HTOP -s PERCENT_MEM -u essai
:exmp.
:p.Tapez :hp2.HTOP -h:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_MEM.MEM:elink., :link reftype=hd refid=C_HOST.HOST:elink..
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
:h2 res=4061 id=C_JAVA.JAVA
:i1.JAVA
:i1.JVM
:i1.Java
:i1.machine virtuelle Java
:p.:hp2.JAVA:ehp2. ou :hp2.JVM:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
JAVA [options] Classe [arguments]
JAVA [options] -jar archive.jar [arguments]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-cp chemins:ehp2.
:pd.r&ea.pertoires et archives .jar o&ug. chercher les classes (s&ea.par&ea.s par ;) ; sans -cp &colon. la variable CLASSPATH, sinon le r&ea.pertoire courant
:pt.:hp2.-jar archive:ehp2.
:pd.lance la classe Main-Class du manifeste de l'archive
:pt.:hp2.-text:ehp2.
:pd.sans mode graphique (AWT et Swing refus&ea.s)
:pt.:hp2.-debug:ehp2.
:pd.affiche les exceptions au moment o&ug. elles sont lev&ea.es
:pt.:hp2.-version:ehp2.
:pd.affiche la version
:eparml.
:p.:hp7.Description:ehp7.
:p.Machine virtuelle Java (portage de JVM.PAS du d&ea.p&oc.t DEV-COOLS) &colon. ex&ea.cute les fichiers .class (Java 21) et les archives .jar produits par un compilateur Java. La sortie texte reste dans la session qui a lanc&ea. JAVA (plein &ea.cran, fen&ea.tre OS/2, SSH) ; les fen&ea.tres AWT et Swing s'ouvrent dans une fen&ea.tre de Presentation Manager. Le code de sortie est celui de System.exit.
:p.:hp7.Exemple:ehp7.
:xmp.
JAVA -cp C&colon.\JAVADEMO\DEMOS.JAR Bonjour
JAVA -jar C&colon.\JAVADEMO\DEMOS.JAR
JAVA -cp C&colon.\JAVADEMO\DEMOS.JAR Fenetre
:exmp.
:p.Tapez :hp2.JAVA /?:ehp2. pour l'aide compl&eg.te.
:h2 res=3830 id=C_JAVAC.JAVAC
:i1.JAVAC
:i1.Java
:i1.compilateur Java
:p.:hp2.JAVAC:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
JAVAC [options] fichier.java [autres fichiers .java ou .jav]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=16 break=fit compact.
:pt.:hp2./T&colon.JVM:ehp2.
:pd.fichiers .class pour une machine virtuelle Java (d&ea.faut)
:pt.:hp2./T&colon.OS2:ehp2.
:pd.ex&ea.cutable LX 32 bits pour OS/2 et OS2-Zero (DOSCALLS seule)
:pt.:hp2./T&colon.WIN:ehp2.
:pd.ex&ea.cutable PE 32 bits pour Windows (console, KERNEL32 seule) et OS2-Zero
:pt.:hp2./T&colon.DOS:ehp2.
:pd.ex&ea.cutable MZ pour MS-DOS (80386, 64 Ko de code et 64 Ko de donn&ea.es)
:pt.:hp2./O&colon.fichier:ehp2.
:pd.nom de l'ex&ea.cutable (d&ea.faut &colon. premier source, extension .EXE)
:pt.:hp2./JDK&colon.r&ea.pertoire:ehp2.
:pd.sources java/... &ag. utiliser au lieu de la biblioth&eg.que int&ea.gr&ea.e
:pt.:hp2.-d r&ea.pertoire:ehp2.
:pd.r&ea.pertoire de sortie des fichiers .class
:pt.:hp2.-cp chemin, -sourcepath chemin:ehp2.
:pd.classes et sources cherch&ea.es (r&ea.pertoires, archives .jar)
:pt.:hp2.-target N, --release N:ehp2.
:pd.version des fichiers .class (8 &ag. 25, 11 par d&ea.faut)
:pt.:hp2.-g, -nowarn, -Xlint, -Werror:ehp2.
:pd.d&ea.bogage et avertissements, comme le javac du JDK
:pt.:hp2.-verbose, -version:ehp2.
:pd.d&ea.tails de la compilation, version du compilateur
:eparml.
:p.:hp7.Description:ehp7.
:p.Compilateur Java (Java 21 &colon. g&ea.n&ea.riques, lambdas et r&ea.f&ea.rences de m&ea.thodes, records, enums, switch et motifs, var, blocs de texte). Sans option /T&colon., il se comporte comme le javac du JDK et &ea.crit un fichier .class par classe (version 55 par d&ea.faut).
:p.Avec /T&colon.OS2, /T&colon.WIN ou /T&colon.DOS, le programme et la partie utile d'une petite biblioth&eg.que Java int&ea.gr&ea.e (java.lang, java.util, java.util.function, console de java.io) sont traduits en code 80386 et &ea.crits dans un seul ex&ea.cutable, sans machine virtuelle. Limites de ces cibles &colon. pas de ramasse-miettes, Thread.start ex&ea.cute le fil aussit&oc.t, pas de r&ea.flexion, pas de java.util.stream, de java.nio ni de java.net. Exemples dans C&colon.\JAVA.
:p.:hp7.Code de sortie:ehp7.
:p.0 compilation r&ea.ussie, 1 erreurs de compilation ou fichier introuvable, 2 ligne de commande. Un programme natif qui l&eg.ve une exception non rattrap&ea.e l'affiche et se termine avec le code 1.
:p.:hp7.Exemple:ehp7.
:xmp.
JAVAC BONJOUR.JAV
JAVAC /T&colon.OS2 BONJOUR.JAV
JAVAC /T&colon.DOS /O&colon.COLLECTD.EXE COLLECT.JAV
:exmp.
:p.Tapez :hp2.JAVAC /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_RUSTC.RUSTC:elink., :link reftype=hd refid=C_ADAC.ADAC:elink..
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
:h2 res=3866 id=C_JOVIALC.JOVIALC
:i1.JOVIALC
:i1.Jovial 73
:i1.compilateur Jovial
:p.:hp2.JOVIALC:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
JOVIALC [options] programme.jov [autres sources .jov/.j73/.cpl]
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
:pd.nom de l'ex&ea.cutable (aussi -o fichier)
:pt.:hp2./I&colon.r&ea.p:ehp2.
:pd.r&ea.pertoires des COMPOOL (!COMPOOL 'NOM')
:pt.:hp2./SYNTAX:ehp2.
:pd.analyse seulement, sans ex&ea.cutable
:pt.:hp2./NOCHECKS:ehp2.
:pd.sans contr&oc.le des indices (aussi -nbc)
:pt.:hp2./M2:ehp2.
:pd.garde le texte interm&ea.diaire programme.M2 (aussi -asm)
:pt.:hp2./V, /TIME:ehp2.
:pd.d&ea.tails des &ea.tapes, dur&ea.e de chaque &ea.tape
:eparml.
:p.:hp7.Description:ehp7.
:p.Compilateur Jovial 73 (MIL-STD-1589C) pour OS/2, Windows et DOS, tir&ea. des compilateurs JOVIAL86 et JOVCW32 du d&ea.p&oc.t DEV-COOLS. Il accepte START ... TERM, PROGRAM, PROC (entr&ea.es &colon. sorties), ITEM (S, U, F, A, B, C, P, STATUS), TABLE (jusqu'&ag. 7 dimensions, entr&ea.es &ag. plusieurs items), TYPE, CONSTANT, DEFINE, BLOCK, IF, CASE, WHILE, FOR, GOTO, EXIT, STOP, ABORT, les COMPOOL, OUTPUT et INPUT, les fonctions BIT, BYTE, SHIFTL, SHIFTR, LOC, NEXT, LBOUND, UBOUND, NWSDEN et math&ea.matiques, et le dialecte MODULE ... END MODULE de DEV-COOLS. Exemples dans C&colon.\JOVIAL.
:p.:hp7.Exemple:ehp7.
:xmp.
CD C&colon.\JOVIAL
JOVIALC PROCS.JOV
JOVIALC /T&colon.DOS /O&colon.NAVIGD.EXE NAVIG.JOV
:exmp.
:p.Tapez :hp2.JOVIALC /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_PL1C.PL1C:elink., :link reftype=hd refid=C_MODULA2C.MODULA2C:elink..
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
:p.L'historique garde les 64 derni&eg.res lignes ; la commande interne HISTORY de CMD.EXE l'affiche, le compl&eg.te (/A, /R) et l'efface (/F).
:p.Voir aussi : :link reftype=hd refid=C_HISTORY.HISTORY:elink..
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
:h2 res=3797 id=C_LAZYGIT.LAZYGIT
:i1.LAZYGIT
:i1.Zero Lazygit
:i1.gestion de versions
:p.:hp2.LAZYGIT:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
LAZYGIT [chemin] [-p chemin] [-h] [-v]
LAZYGIT /TEST [/KEYS&colon.touches]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=24 break=fit compact.
:pt.:hp2.chemin, -p chemin:ehp2.
:pd.dossier du d&ea.p&oc.t git (sinon le dossier courant ; --path chemin est accept&ea. aussi)
:pt.:hp2.-h, --help, /?:ehp2.
:pd.aide
:pt.:hp2.-v, --version:ehp2.
:pd.version
:pt.:hp2./TEST:ehp2.
:pd.essai &colon. &ea.crit l'&ea.tat des panneaux et l'&ea.cran 80 x 25 en texte puis quitte
:pt.:hp2./KEYS&colon.touches:ehp2.
:pd.touches simul&ea.es pendant /TEST (~E Entr&ea.e, ~X &Ea.chap, ~_ espace, ~T Tab, ~U ~D ~L ~R fl&eg.ches)
:eparml.
:p.:hp7.Description:ehp7.
:p.Zero Lazygit &colon. interface texte de git en panneaux, dans l'esprit de lazygit (r&ea.alisation propre). &Ag. gauche, les panneaux Statut, Fichiers (arbres de travail, sous-modules), Branches (distants, &ea.tiquettes), Commits (reflog) et Remise ; &ag. droite, les diff&ea.rences en couleurs et le journal des commandes git ex&ea.cut&ea.es.
:p.Touches &colon. 1 &ag. 5 et Tab choisissent le panneau ; espace indexe un fichier ou extrait une branche ; c valide ; Entr&ea.e indexe par lignes ; M fusionne, r rebase ; g remet &ag. z&ea.ro ; C et V copient et collent des commits (cherry-pick) ; s, f, r, d &colon. squash, fixup, reformuler, supprimer un commit ; p tire, P pousse, f r&ea.cup&eg.re ; z annule par le reflog ; / filtre ; ? donne tous les raccourcis ; x le menu du panneau ; q quitte.
:p.Fonctionne en plein &ea.cran, dans une fen&ec.tre OS/2 et dans une session SSH (s&ea.quences ANSI). Utilise :link reftype=hd refid=C_GIT.GIT:elink. (option --stderr-to-stdout).
:p.:hp7.Exemple:ehp7.
:xmp.
LAZYGIT
LAZYGIT D&colon.\DEPOT
LAZYGIT /TEST
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_GIT.GIT:elink..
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
:h2 res=3701 id=C_MACHORUN.MACHORUN
:i1.MACHORUN
:i1.programme macOS (Mach-O)
:i1.couche macOS
:p.:hp2.MACHORUN:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
MACHORUN programme [arguments...]
MACHORUN /ARCH&colon.ARM64 programme [arguments...]
MACHORUN /ARCH&colon.X86_64 programme [arguments...]
MACHORUN /INFO programme
MACHORUN /TRACE programme [arguments...]
MACHORUN /TEST
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml compact tsize=14 break=none.
:pt.:hp2.programme:ehp2.
:pd.programme macOS (fichier Mach-O 64 bits ou universel) &ag. ex&ea.cuter, suivi de ses arguments
:pt.:hp2./ARCH&colon.ARM64:ehp2.
:pd.fichier universel &colon. prendre la tranche arm64 (Apple Silicon) plut&oc.t que la tranche x86_64
:pt.:hp2./ARCH&colon.X86_64:ehp2.
:pd.fichier universel &colon. prendre la tranche x86_64 (choix par d&ea.faut quand les deux sont l&ag.)
:pt.:hp2./INFO:ehp2.
:pd.d&ea.crit le fichier (tranches, processeur, segments, placement, point d'entr&ea.e, biblioth&eg.ques, liaisons, fonctions import&ea.es) sans l'ex&ea.cuter
:pt.:hp2./TRACE:ehp2.
:pd.affiche chaque appel syst&eg.me et chaque fonction de la libSystem appel&ea.e
:pt.:hp2./TEST:ehp2.
:pd.essais du processeur et de la biblioth&eg.que int&ea.gr&ea.e
:eparml.
:p.:hp7.Description:ehp7.
:p.Couche macOS d'OS2-Zero &colon. ex&ea.cute en mode console un programme macOS au format Mach-O 64 bits, pour Intel (x86-64) ou pour Apple Silicon (arm64), ou un fichier universel (fat) qui contient l'une de ces tranches. Le code est interpr&ea.t&ea. (processeur x86-64 repris d'ELFRUN, avec SSE &ag. SSE4.1 et x87 ; processeur AArch64 avec virgule flottante et NEON, tous deux &ea.crits en Pascal).
:p.MACHORUN tient lieu de dyld et de la libSystem de macOS &colon. il lit les liaisons (LC_DYLD_INFO, LC_DYLD_CHAINED_FIXUPS) et fournit lui-m&ec.me plus de 400 fonctions de la biblioth&eg.que C (600 noms avec les variantes) (printf, malloc, fopen, qsort, math, temps, getopt, opendir, setjmp, locale C, minimum du C++). Les appels syst&eg.me BSD de XNU (SYSCALL en x86-64, SVC #80h en arm64) sont traduits vers OS2-Zero. Une fonction absente arr&ec.te le programme au moment de l'appel avec son nom (dyld&colon. Symbol not found).
:p.Il n'est pas n&ea.cessaire de taper MACHORUN &colon. le chargeur du noyau reconna&ic.t la signature d'un fichier Mach-O (CFFAEDFEh) ou universel (CAFEBABEh) et lance MACHORUN tout seul, depuis CMD.EXE, Bash, North Commander, l'Explorateur OS2-Zero ou un dossier du bureau.
:p.Non pris en charge &colon. fork, sockets, fils multiples, Objective-C, Cocoa et les autres biblioth&eg.ques que la libSystem, programmes arm64e (pointeurs authentifi&ea.s), Mach-O 32 bits. Code de sortie &colon. celui du programme ; 126 fichier refus&ea., 132 instruction inconnue (Illegal instruction&colon. 4), 134 abandon (Abort trap&colon. 6), 139 acc&eg.s m&ea.moire (Segmentation fault&colon. 11).
:p.:hp7.Exemples:ehp7.
:xmp.
CD \MAC
HELLO
WC -l TEXTE.TXT
MACHORUN /INFO HELLO
MACHORUN /ARCH&colon.ARM64 OUTIL
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_ELFRUN.ELFRUN:elink..
:p.Tapez :hp2.MACHORUN /?:ehp2. pour l'aide compl&eg.te.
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
:pt.:hp2.-CLINUX32:ehp2.
:pd.programme Linux ELF 32 bits i386, statique (aussi -CLINUX, -CELF32)
:pt.:hp2.-CLINUX64:ehp2.
:pd.programme Linux ELF 64 bits x86-64, statique (aussi -CELF64)
:pt.:hp2.-CMACOS64:ehp2.
:pd.programme macOS Mach-O 64 bits x86-64 en mode console (aussi -CMACHO64, -CMACOS)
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
:p.-CLINUX32 et -CLINUX64 produisent un ex&ea.cutable de Linux (ELF li&ea. statiquement, sans extension) &colon. il tourne sous Linux et dans OS2-Zero, o&ug. le noyau le fait ex&ea.cuter par :link reftype=hd refid=C_ELFRUN.ELFRUN:elink.. Symboles LINUX et UNIX, avec LINUX32 ou LINUX64 ; unit&ea.s Crt (s&ea.quences ANSI), Dos et Strings ; pas de Graph, Printer, Overlay ni de DLL d'OS/2.
:p.-CMACOS64 (nouveau) produit un ex&ea.cutable Mach-O 64 bits x86-64 de macOS en mode console (sans extension, appels syst&eg.me BSD directs par SYSCALL) &colon. dans OS2-Zero, MACHORUN.EXE, la couche macOS, l'ex&ea.cute (MACHORUN programme param&eg.tres). Symboles DARWIN, MACOS, MACOS64 et UNIX ; unit&ea.s Crt, Dos et Strings ; pas de Graph, Printer, Overlay, Exec ni de DLL d'OS/2.
:p.:hp7.Exemple:ehp7.
:xmp.
OS2PC -Q BONJOUR.PAS BONJOUR.EXE
OS2PC -CLINUX64 C:\PASCAL\56LINUX.PAS BONJOUR
BONJOUR un deux
OS2PC -CMACOS64 C:\PASCAL\58MACOS.PAS D:\M58
MACHORUN D:\M58 un deux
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
:p.Voir aussi : :link reftype=hd refid=C_MASM.MASM:elink., :link reftype=hd refid=C_LINK.LINK:elink., :link reftype=hd refid=OS9_CMDS.Commandes d'OS-9:elink..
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
:h2 res=3624 id=C_PERL.PERL
:i1.PERL
:i1.Perl
:p.:hp2.PERL:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
PERL [options] [-e programme | fichier.pl | -] [arguments]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-e prog:ehp2.
:pd.une ligne de programme (plusieurs -e possibles) ; -E active aussi say
:pt.:hp2.-n, -p:ehp2.
:pd.boucle sur les lignes de l'entr&ea.e (-p les affiche)
:pt.:hp2.-l, -a, -F:ehp2.
:pd.fins de ligne, d&ea.coupage automatique dans @F, s&ea.parateur de -a
:pt.:hp2.-i[.ext]:ehp2.
:pd.modifie les fichiers sur place (copie de s&ea.curit&ea. .ext)
:pt.:hp2.-c:ehp2.
:pd.v&ea.rifie la syntaxe seulement (&laquo. fichier syntax OK &raquo.)
:pt.:hp2.-w, -W:ehp2.
:pd.avertissements
:pt.:hp2.-I rep:ehp2.
:pd.ajoute un r&ea.pertoire &ag. @INC
:pt.:hp2.-M, -m:ehp2.
:pd.charge un module (use / use ... ())
:pt.:hp2.-x, -s, -0:ehp2.
:pd.saute le texte avant #!perl, options de script, s&ea.parateur d'enregistrement
:pt.:hp2.-v, -V, -h:ehp2.
:pd.version, configuration, aide
:eparml.
:p.:hp7.Description:ehp7.
:p.Zero Perl, interpr&eg.te Perl 5 &ea.crit en Pascal &colon. scalaires, tableaux, hachages, r&ea.f&ea.rences, paquetages et objets, expressions r&ea.guli&eg.res, sprintf, pack, sort, local, eval, fichiers, here-docs, overload. Les modules en Perl pur se trouvent dans C&colon.\PERL\LIB et C&colon.\PERL\SITE\LIB (install&ea.s par CPAN) ; une soixantaine de modules courants (strict, warnings, Data&colon.&colon.Dumper, JSON&colon.&colon.PP, List&colon.&colon.Util, Test&colon.&colon.More, File&colon.&colon.Spec...) sont int&ea.gr&ea.s &ag. PERL.EXE. Les modules en C (XS) ne sont pas pris en charge. Une erreur affiche &laquo. ... at fichier line N. &raquo. et rend un code de sortie non nul.
:p.:hp7.Exemple:ehp7.
:xmp.
PERL C&colon.\PERL\BONJOUR.PL
PERL -e "print 2**10, qq(\n)"
PERL -ne "print if /OS2/" C&colon.\CONFIG.SYS
PERL -c SCRIPT.PL
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_CPAN.CPAN:elink., :link reftype=hd refid=B_PERL.perl (BASH):elink..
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
:h2 res=3660 id=C_PL1C.PL1C
:i1.PL1C
:i1.PL/I
:i1.compilateur PL/I
:p.:hp2.PL1C:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
PL1C [options] programme.pli [autres sources .pli]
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
:pd.r&ea.pertoires des fichiers %INCLUDE
:pt.:hp2./MARGINS&colon.g,d:ehp2.
:pd.colonnes lues dans chaque ligne (ex. 2,72)
:pt.:hp2./SYNTAX:ehp2.
:pd.analyse seulement, sans ex&ea.cutable
:pt.:hp2./NOCHECKS:ehp2.
:pd.sans contr&oc.les &ag. l'ex&ea.cution
:pt.:hp2./V, /TIME:ehp2.
:pd.d&ea.tails des &ea.tapes, dur&ea.e de chaque &ea.tape
:eparml.
:p.:hp7.Description:ehp7.
:p.Compilateur PL/I (PL/1) pour OS/2, Windows et DOS, tir&ea. des compilateurs PL/I du d&ea.p&oc.t DEV-COOLS. Il accepte un sous-ensemble r&ea.aliste du langage &colon. DECLARE (FIXED BINARY et DECIMAL, FLOAT, CHARACTER VARYING, BIT, PICTURE, POINTER), tableaux et structures (LIKE, BY NAME), INITIAL, BASED avec ALLOCATE et FREE, DO (WHILE, UNTIL, TO BY, REPEAT), SELECT, LEAVE, ITERATE, proc&ea.dures internes et externes, RECURSIVE, RETURNS, PUT et GET LIST, EDIT et DATA, fichiers STREAM et RECORD, ON-units (ENDFILE, ZERODIVIDE, CONVERSION, ERROR, CONDITION...), %INCLUDE et %REPLACE, plus de 90 fonctions pr&ea.d&ea.finies. Le premier source contient la proc&ea.dure OPTIONS(MAIN), les autres des proc&ea.dures externes. Exemples dans C&colon.\PL1 ; EDI &colon. PL/1 Developer (dossier Developer Kit).
:p.:hp7.Exemple:ehp7.
:xmp.
CD C&colon.\PL1
PL1C BONJOUR.PLI
PL1C /T&colon.DOS /O&colon.FACTDOS.EXE FACTOR.PLI
:exmp.
:p.Tapez :hp2.PL1C /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_COBOLC.COBOLC:elink., :link reftype=hd refid=C_MODULA2C.MODULA2C:elink..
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
:h2 res=3623 id=C_POWER.POWER
:i1.POWER
:i1.alimentation
:i1.APM
:p.:hp2.POWER:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
POWER [ADV&colon.MAX | ADV&colon.MIN | ADV&colon.OFF | ADV&colon.REG | ADV&colon.STD]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.(aucun):ehp2.
:pd.affiche l'&ea.tat de la gestion de l'alimentation
:pt.:hp2.ADV&colon.MAX:ehp2.
:pd.aucune &ea.conomie &colon. le processeur n'est plus arr&ec.t&ea. au repos
:pt.:hp2.ADV&colon.MIN:ehp2.
:pd.processeur arr&ec.t&ea. au repos et &ea.cran &ea.teint apr&eg.s 5 minutes sans clavier ni souris
:pt.:hp2.ADV&colon.OFF:ehp2.
:pd.&ea.teindre l'ordinateur (comme SHUTDOWN /S)
:pt.:hp2.ADV&colon.REG:ehp2.
:pd.valeur par d&ea.faut &colon. processeur arr&ec.t&ea. (HLT) d&eg.s que toutes les t&ac.ches attendent
:pt.:hp2.ADV&colon.STD:ehp2.
:pd.comme REG &colon. OS2-Zero n'a pas de pilote APM
:eparml.
:p.:hp7.Description:ehp7.
:p.Portage de POWER de MSDOS-0, avec les m&ec.mes param&eg.tres. Le r&ea.glage est gard&ea. par le noyau jusqu'au red&ea.marrage et partag&ea. avec l'objet Gestion de l'alimentation du dossier Configuration du syst&eg.me. Sans param&eg.tre, POWER affiche le r&ea.glage, l'&ea.conomie d'&ea.nergie (active ou non), le temps de repos du processeur mesur&ea. sur une seconde, l'extinction de l'&ea.cran, l'APM (absent) et ce que d&ea.clarent les tables ACPI. Il n'y a pas de mise en veille.
:p.Voir aussi : :link reftype=hd refid=C_SHUTDOWN.SHUTDOWN:elink..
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
:pt.:hp2.-X pydevdbg=PREFIXE:ehp2.
:pd.d&ea.bogueur pas &ag. pas de Python Developer &colon. points d'arr&ec.t, pile, variables et espions &ea.chang&ea.s par les fichiers PREFIXE.CMD et PREFIXE.OUT (demande 227)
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
:h2 res=538 id=C_QP.QP
:i1.QP
:i1.Zero QuickPascal
:i1.QuickPascal
:p.:hp2.QP:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
QP [fichier.PAS ...] [/TEST] [/?]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.fichier.PAS:ehp2.
:pd.source(s) Pascal &ag. ouvrir dans des fen&ec.tres d'&ea.dition (cr&ea.&ea.s s'ils n'existent pas)
:pt.:hp2./TEST:ehp2.
:pd.essai automatique (compilation, position d'une erreur, d&ea.bogueur, aide), r&ea.sultats sur COM1
:pt.:hp2./?:ehp2.
:pd.syntaxe
:eparml.
:p.:hp7.Description:ehp7.
:p.Zero QuickPascal, environnement de d&ea.veloppement en mode texte &ag. la fa&cc.on de QuickPascal (plein &ea.cran ou fen&ec.tre OS/2) &colon. menus Fichier, Edition, Vue, Recherche, Compiler, Ex&ea.cuter, D&ea.bogage, Options et Aide, fen&ec.tres d'&ea.dition, aide en ligne, d&ea.bogueur (points d'arr&ec.t, pas &ag. pas, espions).
:p.Il compile avec :hp2.OS2PC --quickpascal:ehp2. (unit&ea. MSGraph, type CSTRING). Sans fichier, QP se place dans C&colon.\QP (exemples).
:p.:hp7.Exemple:ehp7.
:xmp.
QP TRI.PAS
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_OS2PC.OS2PC:elink..
:h2 res=3813 id=C_RAR.RAR
:i1.RAR
:i1.archives RAR
:i1.RAR 5.0
:p.:hp2.RAR:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
RAR commande [-options] archive [@liste...] [fichiers...] [chemin\]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.a:ehp2.
:pd.ajoute des fichiers &ag. l'archive (la cr&ea.e au besoin)
:pt.:hp2.u, f:ehp2.
:pd.met &ag. jour (nouveaux et plus r&ea.cents) ; rafra&ic.chit les fichiers d&ea.j&ag. archiv&ea.s
:pt.:hp2.m, mf:ehp2.
:pd.d&ea.place dans l'archive (les fichiers sources sont supprim&ea.s)
:pt.:hp2.x, e:ehp2.
:pd.extrait avec les chemins ; sans les chemins
:pt.:hp2.t:ehp2.
:pd.teste les fichiers de l'archive (CRC32 ou BLAKE2sp)
:pt.:hp2.l, v:ehp2.
:pd.liste le contenu (lt, vt &colon. d&ea.tails techniques ; lb, vb &colon. noms seuls)
:pt.:hp2.p:ehp2.
:pd.envoie un fichier sur la sortie standard
:pt.:hp2.i=texte:ehp2.
:pd.cherche une cha&ic.ne dans les fichiers de l'archive (ic &colon. casse exacte, ih &colon. hexad&ea.cimal)
:pt.:hp2.d, rn:ehp2.
:pd.supprime ; renomme des fichiers de l'archive
:pt.:hp2.c, cw:ehp2.
:pd.ajoute le commentaire de l'archive ; l'&ea.crit dans un fichier
:pt.:hp2.k, ch:ehp2.
:pd.verrouille l'archive ; change ses param&eg.tres
:pt.:hp2.s, s-:ehp2.
:pd.rend l'archive auto-extractible (.EXE) ; retire le module
:pt.:hp2.r:ehp2.
:pd.reconstruit une archive endommag&ea.e (rebuilt.nom)
:pt.:hp2.-m0..-m5:ehp2.
:pd.niveau de compression (0 &colon. stock&ea., 3 &colon. normal, 5 &colon. maximal)
:pt.:hp2.-md<n>:ehp2.
:pd.taille du dictionnaire (128 Ko &ag. 4 Mo)
:pt.:hp2.-s:ehp2.
:pd.archive solide
:pt.:hp2.-p, -hp:ehp2.
:pd.chiffre les donn&ea.es (AES-256) ; les donn&ea.es et les en-t&ec.tes
:pt.:hp2.-htb:ehp2.
:pd.somme de contr&oc.le BLAKE2sp au lieu de CRC32
:pt.:hp2.-r:ehp2.
:pd.parcourt les sous-r&ea.pertoires
:pt.:hp2.-x<fichier>:ehp2.
:pd.exclut les fichiers de ce masque (-n &colon. ne prend que ceux-l&ag.)
:pt.:hp2.-o+, -o-:ehp2.
:pd.remplace ; ne remplace pas les fichiers existants
:pt.:hp2.-y:ehp2.
:pd.r&ea.pond Oui &ag. toutes les questions
:pt.:hp2.-ma4:ehp2.
:pd.cr&ea.e une archive au format RAR 4.x (fichiers stock&ea.s)
:eparml.
:p.:hp7.Description:ehp7.
:p.Clone de la commande RAR 6.02 (mode console). Les archives sont au format RAR 5.0, lisibles par RAR, UnRAR et 7-Zip &colon. compression LZ et Huffman, archives solides, chiffrement AES-256, commentaire, verrouillage. RAR d&ea.compresse aussi les archives RAR 5.0 du vrai RAR (filtres DELTA, E8, E8E9, ARM) et lit les fichiers stock&ea.s des archives RAR 4.x.
:p.Non pris en charge &colon. enregistrement de r&ea.paration (rr, -rr), volumes (-v, rv, rc), d&ea.compression RAR 2.9/4.x. Les options par d&ea.faut se lisent dans la variable RAR et dans RAR.INI (switches=) &ag. c&oc.t&ea. de RAR.EXE. Codes de sortie de RAR (0 &ag. 12, 255).
:p.:hp7.Exemple:ehp7.
:xmp.
RAR a -r -s SAUVE.RAR C&colon.\TRAVAIL\*.*
RAR t SAUVE.RAR
RAR x SAUVE.RAR D&colon.\SORTIE\
:exmp.
:p.Tapez :hp2.RAR:ehp2. ou :hp2.RAR -?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_ARJ.ARJ:elink., :link reftype=hd refid=C_LHICE.LHICE:elink., :link reftype=hd refid=C_UNZIP.UNZIP:elink..
:h2 res=3773 id=C_RC.RC
:i1.RC
:i1.ressources
:i1.compilateur de ressources
:i1.fichier .RES
:p.:hp2.RC:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
RC [options] fichier.RC [fichier.RES | programme.EXE]
RC fichier.RES programme.EXE
RC /DUMP fichier.RES
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=16 break=fit compact.
:pt.:hp2./OS2, -T&colon.OS2:ehp2.
:pd..RES d'OS/2 (Presentation Manager)
:pt.:hp2./WIN, -T&colon.WIN:ehp2.
:pd..RES de Windows (32 bits par d&ea.faut)
:pt.:hp2.-16, -32:ehp2.
:pd.format de Windows 16 bits (Windows 3.x) ou 32 bits
:pt.:hp2.-o nom, /fo nom:ehp2.
:pd.nom du .RES (d&ea.faut &colon. nom du .RC, extension .RES)
:pt.:hp2.-i rep, -I<rep>:ehp2.
:pd.r&ea.pertoire des fichiers inclus (#include, RCINCLUDE)
:pt.:hp2.-d sym, -D<sym>[=val]:ehp2.
:pd.d&ea.finir un symbole du pr&ea.processeur (aussi /D sym=val, une macro) ; /u<sym> le retire
:pt.:hp2.-r:ehp2.
:pd.compiler seulement, sans lier au programme
:pt.:hp2.-x:ehp2.
:pd.ignorer la variable INCLUDE
:pt.:hp2.-v:ehp2.
:pd.mode d&ea.taill&ea.
:pt.:hp2./DUMP:ehp2.
:pd.lister les ressources d'un .RES (types, num&ea.ros, tailles, CRC-32) et v&ea.rifier sa structure
:eparml.
:p.:hp7.Description:ehp7.
:p.Compilateur de ressources d'OS/2 et de Windows, port&ea. du d&ea.p&oc.t DEV-COOLS. Cible OS/2 &colon. ICON, POINTER, BITMAP, FONT, MENU (SUBMENU, MENUITEM, MIS_*, MIA_*), DLGTEMPLATE et DIALOG avec tous les contr&oc.les de PM (CONTROL, WINDOW, FRAME, PRESPARAMS, CTLDATA), STRINGTABLE, MESSAGETABLE, ACCELTABLE, RCDATA, RESOURCE, HELPTABLE, HELPSUBTABLE, DLGINCLUDE, CODEPAGE et RCINCLUDE ; les symboles FCF_*, WS_*, DT_*, BS_*, ES_*... sont connus sans os2.h. Cible Windows &colon. MENU/POPUP, DIALOG(EX), STRINGTABLE, ACCELERATORS, VERSIONINFO, ICON, CURSOR, BITMAP, RCDATA, MANIFEST... en .RES 16 ou 32 bits.
:p.Sans /OS2 ni /WIN, RC lit le script et compte les mots propres &ag. chaque syst&eg.me (DLGTEMPLATE, SUBMENU, ACCELTABLE, MIS_, FCF_, <os2.h>... pour OS/2 ; POPUP, ACCELERATORS, VERSIONINFO, CAPTION, STYLE, <windows.h>... pour Windows) &colon. OS/2 doit l'emporter, sinon la cible est Windows.
:p.Avec un programme .EXE en second param&eg.tre, RC compile le .RES puis le lie au programme (section .rsrc du PE produit par OS2PC) &colon. WinLoadString, WinLoadMenu, WinDlgBox, FCF_MENU, FCF_ACCELTABLE et DosGetResource le trouvent ensuite. Exemples dans C&colon.\RC (RCDEMO &colon. menu, touches, dialogue, cha&ic.nes et ic&oc.ne).
:p.Nouveau (demande 276) &colon. le programme peut aussi &ec.tre un ex&ea.cutable LX (OS2PC -COS2LX, ou un LX d'OS/2) &colon. RC ajoute un objet de ressources et remplit la table des ressources de l'en-t&ec.te LX, comme le RC d'IBM ; un NE d'OS/2 1.x est refus&ea.. Exemple &colon. LXDEMO (C&colon.\RC\LXDEMO.RC, LXDEMO.PAS).
:p.Nouveau (demande 276) &colon. pr&ea.processeur complet &colon. #define &ag. expression ou &ag. cha&ic.ne, macros &ag. param&eg.tres #define F(a,b) (avec #a et a ## b), #undef, #if et #elif avec defined() et des macros, #ifdef, #ifndef, #else, #endif, #include "x.h" ; constantes d'OS/2 pr&ea.d&ea.finies en cible OS/2, celles de Windows (IDOK, WS_*, DS_*...) en cible Windows.
:p.Nouveau (demande 276) &colon. ASSOCTABLE id BEGIN "nom", "filtre", drapeaux [, ic&oc.ne] ... END (type 17 ; EAF_DEFAULTOWNER, EAF_UNCHANGEABLE, EAF_REUSEICON). BITMAP &colon. un BMP de Windows (1 &ag. 32 bits, RLE4, RLE8) est converti au format d'OS/2 1.x ; un bitmap d'OS/2 passe tel quel. FONT &colon. une police .FNT de Windows 2.0 ou 3.0 (matricielle) est convertie au format des polices d'OS/2 ; une police d'OS/2 passe telle quelle ; RC ajoute le r&ea.pertoire des polices (FONTDIR). /DUMP d&ea.taille les BITMAP, FONT, FONTDIR et ASSOCTABLE.
:p.:hp7.Code de sortie:ehp7.
:p.0 succ&eg.s (/DUMP &colon. .RES valide), 1 erreur de compilation ou de liaison (/DUMP &colon. anomalie), 2 ligne de commande ou fichier introuvable.
:p.:hp7.Exemple:ehp7.
:xmp.
CD C&colon.\RC
RC RCDEMO.RC
RC /DUMP RCDEMO.RES
RC RCDEMO.RC RCDEMO.EXE
RC -16 WINDEMO.RC
RC LXDEMO.RC LXDEMO.EXE
RC -D SANS_POLICE LXDEMO.RC
:exmp.
:p.Tapez :hp2.RC /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_HC.HC:elink., :link reftype=hd refid=C_LINK.LINK:elink..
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
:h2 res=3661 id=C_RUBYC.RUBYC
:i1.RUBYC
:i1.Ruby
:i1.compilateur Ruby
:p.:hp2.RUBYC:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
RUBYC [options] programme.rb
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
:pd.nom de l'ex&ea.cutable (d&ea.faut &colon. nom du source)
:pt.:hp2./I&colon.rep1;rep2:ehp2.
:pd.r&ea.pertoires des fichiers de require "nom"
:pt.:hp2./SYNTAX, -c:ehp2.
:pd.analyse seulement, sans ex&ea.cutable
:pt.:hp2./ERRLIMIT&colon.n:ehp2.
:pd.arr&ec.t apr&eg.s n erreurs (100 par d&ea.faut)
:pt.:hp2./NOWARN, -W0:ehp2.
:pd.sans avertissements
:pt.:hp2./STACK&colon.octets:ehp2.
:pd.taille de la pile (1 Mo par d&ea.faut)
:pt.:hp2./V, /TIME:ehp2.
:pd.d&ea.tails des &ea.tapes, dur&ea.e de chaque &ea.tape
:pt.:hp2./VERSION, --version, -v:ehp2.
:pd.version du compilateur
:eparml.
:p.:hp7.Description:ehp7.
:p.Compilateur Ruby 3 pour OS/2, Windows et DOS &colon. le programme est compil&ea. en code natif, sans interpr&eg.te embarqu&ea.. Entiers illimit&ea.s, Float, String, Symbol, Array, Hash, Range, blocs, yield, Proc et lambda, classes, modules et mixins, exceptions (retry, catch et throw), Struct, Comparable, Enumerable, Regexp, Set, Time, File, gets, format, require_relative. Ne sont pas pris en charge &colon. case ... in, eval, Thread, Fiber, Rational, Complex et les gems. Les cha&ic.nes sont en octets (page de codes 850). Ruby Developer (Developer Kit) est son EDI. Exemples dans C&colon.\RUBY.
:p.:hp7.Code de sortie:ehp7.
:p.0 compilation r&ea.ussie, 1 erreurs de compilation, 2 ligne de commande ou fichier introuvable. Un programme compil&ea. qui l&eg.ve une exception non rattrap&ea.e se termine avec le code 1.
:p.:hp7.Exemple:ehp7.
:xmp.
RUBYC BONJOUR.RB
RUBYC /T&colon.DOS -o HANOI.EXE HANOI.RB
:exmp.
:p.Tapez :hp2.RUBYC /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_RUSTC.RUSTC:elink., :link reftype=hd refid=C_PL1C.PL1C:elink..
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
:h2 res=3774 id=C_SASS.SASS
:i1.SASS
:i1.SCSS
:i1.CSS
:i1.feuille de style
:p.:hp2.SASS:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
SASS [options] entree.scss [sortie.css | -]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=16 break=fit compact.
:pt.:hp2.sortie.css:ehp2.
:pd.fichier CSS (d&ea.faut &colon. nom de l'entr&ea.e avec .css) ; :hp2.-:ehp2. &ea.crit le CSS &ag. l'&ea.cran
:pt.:hp2./C, /COMPRESSED:ehp2.
:pd.CSS compact (aussi --style compressed)
:pt.:hp2./E, /EXPANDED:ehp2.
:pd.CSS lisible, une d&ea.claration par ligne (d&ea.faut ; aussi --style expanded)
:pt.:hp2./I&colon.chemin, -I chemin:ehp2.
:pd.r&ea.pertoire de plus pour @import (8 au plus)
:pt.:hp2./STDOUT:ehp2.
:pd.CSS &ag. l'&ea.cran (comme la sortie -)
:pt.:hp2./NOLOGO, /Q:ehp2.
:pd.sans banni&eg.re ; silencieux (ni banni&eg.re ni ligne OK)
:pt.:hp2./V, --version:ehp2.
:pd.version
:eparml.
:p.:hp7.Description:ehp7.
:p.Compilateur de feuilles de style SCSS (syntaxe de Sass) vers CSS, port&ea. du d&ea.p&oc.t DEV-COOLS. SASS comprend les variables ($nom, !default, !global), l'imbrication des r&eg.gles et la r&ea.f&ea.rence au parent (&amp.&colon.hover, &amp.__element), les propri&ea.t&ea.s imbriqu&ea.es, l'interpolation #{...}, @mixin et @include (param&eg.tres par d&ea.faut et nomm&ea.s, bloc @content), @function et @return, @extend et les %substituts, @if, @else if, @else, @for, @each (listes et tables), @while, @import (fichier, .scss, .scs, _partiel), @at-root, @debug, @warn et @error.
:p.Les r&eg.gles @media, @supports, @keyframes, @font-face... sont recopi&ea.es ; un @media plac&ea. dans une r&eg.gle remonte autour du s&ea.lecteur. Op&ea.rations + - * / % avec les unit&ea.s (la barre / reste un s&ea.parateur CSS, comme dans font&colon. 12px/1.5, sauf avec une variable, une fonction ou entre parenth&eg.ses), comparaisons, and, or, not. Fonctions de couleur (lighten, darken, saturate, desaturate, adjust-hue, mix, rgba, hsl, invert, grayscale, complement...), de nombres (percentage, round, ceil, floor, min, max, div...), de cha&ic.nes, de listes (length, nth, join, index) et de tables (map-get, map-keys). Les commentaires /* */ sont gard&ea.s en sortie lisible, /*! */ aussi en sortie compacte.
:p.Non pris en charge &colon. la syntaxe indent&ea.e (.sass), les modules (@use ... as et @forward se comportent comme @import) et l'arithm&ea.tique des couleurs ; une valeur ou un s&ea.lecteur fait au plus 255 caract&eg.res. Exemples dans C&colon.\SASS (fichiers .SCS, partiel _BASE.SCS).
:p.:hp7.Code de sortie:ehp7.
:p.0 r&ea.ussite (avec ou sans avertissements), 1 erreurs dans la feuille SCSS, 2 ligne de commande incorrecte ou fichier introuvable.
:p.:hp7.Exemple:ehp7.
:xmp.
CD C&colon.\SASS
SASS VARIABLE.SCS
SASS BOUCLES.SCS -
SASS /C THEME.SCS THEMEMIN.CSS
:exmp.
:p.Tapez :hp2.SASS /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_TSC.TSC:elink., :link reftype=hd refid=C_NODE.NODE:elink..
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
:h2 res=3622 id=C_SHUTDOWN.SHUTDOWN
:i1.SHUTDOWN
:i1.arr&ec.t de l'ordinateur
:i1.red&ea.marrage
:p.:hp2.SHUTDOWN:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
SHUTDOWN [/S | /R | /L | /A | /W] [/T&colon.n | now | +m | hh&colon.mm] [/F] [/Y] [/C "texte"]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.(aucun):ehp2.
:pd.demande &odq.Voulez-vous fermer l'ordinateur (O/N) ?&cdq. ; seul O (ou Y) arr&ec.te l'ordinateur
:pt.:hp2./S:ehp2. (-h, -P)
:pd.arr&ec.ter l'ordinateur (mise hors tension)
:pt.:hp2./R:ehp2. (-r)
:pd.red&ea.marrer l'ordinateur
:pt.:hp2./L:ehp2.
:pd.fermer la session &colon. les programmes ouverts sont arr&ec.t&ea.s (pas le bureau ni le LaunchPad)
:pt.:hp2./A:ehp2. (-c)
:pd.annuler l'arr&ec.t programm&ea. par un autre SHUTDOWN /T (dans une autre fen&ec.tre)
:pt.:hp2./W:ehp2. (-w)
:pd.&ea.crire seulement les fichiers sur les disques, sans arr&ec.ter
:pt.:hp2./T&colon.n:ehp2. (/T n, -t n)
:pd.attendre n secondes (0 &ag. 86400) avant l'action ; &Ea.chap (ou A) annule le compte &ag. rebours
:pt.:hp2.now, +m, hh&colon.mm:ehp2.
:pd.tout de suite, dans m minutes, &ag. l'heure indiqu&ea.e
:pt.:hp2./F:ehp2.
:pd.forcer &colon. pas de confirmation, le compte &ag. rebours ne s'annule plus au clavier
:pt.:hp2./Y:ehp2. (/Q)
:pd.ne pas demander de confirmation
:pt.:hp2./C "texte":ehp2.
:pd.message affich&ea. avant l'action
:eparml.
:p.:hp7.Description:ehp7.
:p.Ferme l'ordinateur par le m&ec.me chemin que l'objet Arr&ec.t du bureau &colon. les fichiers sont &ea.crits (DosShutdown, puis les tampons de tous les volumes), puis l'alimentation est coup&ea.e par l'ACPI (&ea.tat S5). Si elle ne peut pas l'&ec.tre, SHUTDOWN indique que l'ordinateur peut &ec.tre &ea.teint. Une action explicite (/S, /R, /L) s'ex&ea.cute sans confirmation.
:p.Codes de sortie &colon. 0 fait, 1 annul&ea. ou impossible, 2 param&eg.tre incorrect. L'aide est en anglais avec SET LANGUAGE=EN.
:p.:hp7.Exemple:ehp7.
:xmp.
SHUTDOWN
SHUTDOWN /R
SHUTDOWN /S /T&colon.60 /C "Sauvegarde terminee"
SHUTDOWN /A
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_POWER.POWER:elink..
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
:h2 res=3177 id=C_SOUND.SOUND
:i1.SOUND
:i1.Son
:i1.Volume
:i1.&Ea.galiseur
:p.:hp2.SOUND:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
SOUND [/PAGE&colon.n]
SOUND /VOLUME
SOUND r&ea.glages...
SOUND /ETAT
SOUND /TEST
SOUND /?
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=22 break=fit compact.
:pt.:hp2./PAGE&colon.n:ehp2.
:pd.ouvre le carnet Son &ag. la page n (1 Volume, 2 &Ea.galiseur, 3 Sons, 4 Mat&ea.riel)
:pt.:hp2./VOLUME:ehp2.
:pd.petite fen&ec.tre Volume (bouton du haut-parleur du LaunchPad)
:pt.:hp2./GENERAL&colon.n:ehp2.
:pd.volume g&ea.n&ea.ral, 0 &ag. 100 (aussi /VOL&colon.n)
:pt.:hp2./BALANCE&colon.n:ehp2.
:pd.0 = gauche, 50 = centre, 100 = droite
:pt.:hp2./MUET[&colon.OUI|NON]:ehp2.
:pd.couper ou rendre le son
:pt.:hp2./NUMERIQUE&colon.n:ehp2.
:pd.volume du son num&ea.rique (aussi /SYNTHE, /CD, /LIGNE, /MICRO pour les autres sources)
:pt.:hp2./EGALISEUR&colon.OUI|NON:ehp2.
:pd.activer l'&ea.galiseur
:pt.:hp2./PREAMPLI&colon.n:ehp2.
:pd.pr&ea.amplification, -12 &ag. +12 dB
:pt.:hp2./EQ&colon.b1,...,b10:ehp2.
:pd.les dix bandes de 31 Hz &ag. 16 kHz, -12 &ag. +12 dB
:pt.:hp2./BANDE&colon.f&colon.n:ehp2.
:pd.une bande (f = 31, 62, 125, 250, 500, 1k, 2k, 4k, 8k, 16k ou 1 &ag. 10)
:pt.:hp2./PREREGLAGE&colon.nom:ehp2.
:pd.Plat, Rock, Pop, Jazz, Classique, Voix, Graves+ ou Aigus+ (active l'&ea.galiseur)
:pt.:hp2./SONS&colon.OUI|NON:ehp2.
:pd.sons du syst&eg.me ; /VOLSONS&colon.n leur volume
:pt.:hp2./DEFAUT:ehp2.
:pd.volumes et &ea.galiseur d'origine
:pt.:hp2./ETAT:ehp2.
:pd.affiche les r&ea.glages sans rien changer
:pt.:hp2./TEST:ehp2.
:pd.essai sans fen&ec.tre (r&ea.sultats sur le port s&ea.rie COM1)
:pt.:hp2./?:ehp2.
:pd.aide
:eparml.
:p.:hp7.Description:ehp7.
:p.Sans param&eg.tre, SOUND ouvre l'objet Son du dossier Configuration du syst&eg.me &colon. un carnet de quatre pages (Volume, &Ea.galiseur, Sons, Mat&ea.riel). Un clic sur un onglet, ou Pg.Suiv. et Pg.Pr&ea.c., change de page.
:p.Avec des r&ea.glages, SOUND n'ouvre pas de fen&ec.tre &colon. les r&ea.glages sont appliqu&ea.s dans l'ordre par MDM.DLL (pour tout le syst&eg.me, programmes d&ea.j&ag. lanc&ea.s compris), &ea.crits dans OS2.INI, puis l'&ea.tat est affich&ea.. Un volume pr&ea.c&ea.d&ea. de + ou - est relatif (/GENERAL&colon.+10). Si un param&eg.tre est faux, un message le dit, rien n'est chang&ea. et le code de retour est 1.
:p.:hp7.Exemple:ehp7.
:xmp.
SOUND /GENERAL&colon.60 /BALANCE&colon.50
SOUND /PREREGLAGE&colon.ROCK
SOUND /EQ&colon.4,3,2,0,0,0,0,2,3,4
SOUND /BANDE&colon.1K&colon.-3 /MUET&colon.NON
SOUND /GENERAL&colon.-10
:exmp.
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
:h2 res=395 id=C_ST.ST
:i1.ST
:i1.Zero Scream Tracker
:i1.STM
:i1.MOD
:p.:hp2.ST:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ST [fichier.MOD | fichier.STM]
ST /PLAY fichier
ST /WAV fichier sortie.WAV
ST /TEST
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=16 break=fit compact.
:pt.:hp2.fichier:ehp2.
:pd.module &ag. charger et &ag. jouer dans l'interface
:pt.:hp2./PLAY fichier:ehp2.
:pd.joue le morceau en mode texte simple, jusqu'&ag. la fin du morceau ou &Ea.chap
:pt.:hp2./WAV f s.WAV:ehp2.
:pd.&ea.crit le morceau dans un fichier WAV (16 bits, 44,1 kHz, st&ea.r&ea.o)
:pt.:hp2./TEST:ehp2.
:pd.essais automatiques (r&ea.sultats sur le port s&ea.rie COM1)
:pt.:hp2./?:ehp2.
:pd.aide
:eparml.
:p.:hp7.Description:ehp7.
:p.Zero Scream Tracker est un lecteur et un &ea.diteur de modules de musique en mode texte (80 x 25, session plein &ea.cran ou fen&ec.tre OS/2), &ag. la fa&cc.on de Scream Tracker 2.2 &colon. formats .STM (Scream Tracker 2, 4 canaux, effets A &ag. J) et .MOD (M.K., M!K!, FLT4, FLT8, 2CHN &ag. 8CHN, ancien format &ag. 15 instruments).
:p.Le son est mix&ea. par un fil s&ea.par&ea. (44,1 kHz, 16 bits, st&ea.r&ea.o Amiga, interpolation lin&ea.aire) et envoy&ea. &ag. la carte son par MDM.DLL &colon. la musique continue pendant l'&ea.dition. Sans carte son, la lecture est muette mais l'affichage suit.
:p.Touches &colon. F1 aide, F2 patterns, F3 samples, F4 ordres, F5 jouer le morceau, F6 jouer le pattern, F7 jouer depuis la ligne, F8 arr&ec.ter, F9 biblioth&eg.que, &Ea.chap ou Alt la barre de menus. Sans fichier, ST se place dans C&colon.\ST (modules d'exemple).
:p.:hp7.Exemple:ehp7.
:xmp.
ST C&colon.\ST\ETOILES.MOD
ST /PLAY C&colon.\ST\CASCADE.STM
:exmp.
:p.Tapez :hp2.ST /?:ehp2. pour l'aide compl&eg.te.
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
:h2 res=3902 id=C_TAR.TAR
:i1.TAR
:i1.archives tar
:i1.GNU tar
:i1.tar.gz
:p.:hp2.TAR:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
TAR {A|c|d|r|t|u|x}[options] [arguments...]
TAR -c [-f ARCHIVE] [OPTIONS] [FICHIER...]
TAR --extract [--file=ARCHIVE] [OPTIONS] [MEMBRE...]
:exmp.
:p.:hp7.Modes:ehp7.
:parml tsize=22 break=fit compact.
:pt.:hp2.-c, --create:ehp2.
:pd.cr&ea.e une nouvelle archive
:pt.:hp2.-t, --list:ehp2.
:pd.liste le contenu (-tv &colon. en d&ea.tail, comme GNU tar)
:pt.:hp2.-x, --extract:ehp2.
:pd.extrait les fichiers (tous, ou les membres nomm&ea.s)
:pt.:hp2.-d, --diff:ehp2.
:pd.compare l'archive et les fichiers du disque (code 1 s'ils diff&eg.rent)
:pt.:hp2.-r, --append:ehp2.
:pd.ajoute des fichiers &ag. la fin de l'archive
:pt.:hp2.-u, --update:ehp2.
:pd.n'ajoute que les fichiers plus r&ea.cents que leur copie dans l'archive
:pt.:hp2.-A, --catenate:ehp2.
:pd.ajoute les membres d'autres archives tar
:pt.:hp2.--delete:ehp2.
:pd.supprime des membres de l'archive
:pt.:hp2.--test-label:ehp2.
:pd.teste l'&ea.tiquette de volume (-V)
:eparml.
:p.:hp7.Options principales:ehp7.
:parml tsize=22 break=fit compact.
:pt.:hp2.-f ARCHIVE:ehp2.
:pd.fichier de l'archive (&odq.-&cdq. &colon. entr&ea.e ou sortie standard)
:pt.:hp2.-v, -vv:ehp2.
:pd.liste les fichiers trait&ea.s (en d&ea.tail)
:pt.:hp2.-C R&Ea.P:ehp2.
:pd.change de r&ea.pertoire (cr&ea.ation et extraction)
:pt.:hp2.-z -j -J -Z:ehp2.
:pd.compression gzip, bzip2, xz, compress (aussi --lzma, --lzip, -a par le suffixe) ; reconnue automatiquement &ag. la lecture
:pt.:hp2.-I PROG:ehp2.
:pd.compression par un programme externe (PROG -d pour lire)
:pt.:hp2.-H FORMAT:ehp2.
:pd.gnu (d&ea.faut), oldgnu, pax (posix), ustar, v7
:pt.:hp2.--exclude=MOTIF:ehp2.
:pd.exclut des fichiers (aussi -X, --exclude-vcs, --exclude-caches, --exclude-tag)
:pt.:hp2.-T FICHIER:ehp2.
:pd.lit les noms dans un fichier (--null &colon. s&ea.par&ea.s par NUL)
:pt.:hp2.--strip-components=N:ehp2.
:pd.retire N composants en t&ec.te des noms &ag. l'extraction
:pt.:hp2.--transform=s/RE/REMPL/:ehp2.
:pd.transforme les noms (expression de sed)
:pt.:hp2.-O, --to-command=CMD:ehp2.
:pd.extrait vers la sortie standard ; vers une commande (variables TAR_FILENAME, TAR_SIZE...)
:pt.:hp2.-k, --skip-old-files:ehp2.
:pd.ne remplace pas les fichiers existants (erreur ; sans message)
:pt.:hp2.-P:ehp2.
:pd.garde l'unit&ea. et les &odq./&cdq. de t&ec.te des noms
:pt.:hp2.-S, -W, -g, -N:ehp2.
:pd.fichiers creux ; v&ea.rification apr&eg.s &ea.criture ; sauvegarde incr&ea.mentale ; fichiers plus r&ea.cents qu'une date
:pt.:hp2.--help, --usage, --version:ehp2.
:pd.aide compl&eg.te, r&ea.sum&ea. des options, version
:eparml.
:p.:hp7.Description:ehp7.
:p.Clone de la commande tar de GNU tar 1.35 &colon. m&ec.mes modes, m&ec.mes options (style traditionnel &odq.TAR cvf a.tar rep&cdq., options courtes et options longues abr&ea.geables) et m&ec.mes codes de sortie (0 succ&eg.s, 1 diff&ea.rences, 2 erreur). Les archives &ea.chang&ea.es avec GNU tar sont identiques octet pour octet aux formats gnu, oldgnu, ustar et v7. Les noms longs (././@LongLink), les en-t&ec.tes pax, les fichiers creux et les noms UTF-8 (convertis en page 850) sont lus.
:p.&Ag. l'extraction, l'unit&ea. et les &odq./&cdq. de t&ec.te sont retir&ea.s et un membre dont le nom contient &odq...&cdq. est refus&ea. &colon. rien ne sort du r&ea.pertoire de destination. Sans objet sous OS2-Zero mais accept&ea.s &colon. bandes et p&ea.riph&ea.riques distants, ACL, SELinux, attributs &ea.tendus (propri&ea.taire root, uid et gid 0). Les liens symboliques sont remplac&ea.s par une copie de leur cible. Non pris en charge &colon. archives multivolumes (-M), zstd et lzop (utiliser -I).
:p.:hp7.Exemple:ehp7.
:xmp.
TAR -czvf D&colon.\SRC.TGZ SRC
TAR tvf D&colon.\SRC.TGZ
TAR -xf D&colon.\SRC.TGZ -C D&colon.\TMP --strip-components=1
:exmp.
:p.Tapez :hp2.TAR --help:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_ARJ.ARJ:elink., :link reftype=hd refid=C_RAR.RAR:elink., :link reftype=hd refid=C_UNZIP.UNZIP:elink..
:h2 res=3228 id=C_TC.TC
:i1.TC
:i1.Zero Turbo C++
:i1.EDI C++
:p.:hp2.TC:ehp2. (commande externe) &colon. Zero Turbo C++
:p.:hp7.Syntaxe:ehp7.
:xmp.
TC [fichier...|projet.PRJ] [/TEST] [/?]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=12 break=fit compact.
:pt.:hp2.fichier:ehp2.
:pd.sources ouverts dans des fen&ec.tres d'&ea.dition (.CPP ajout&ea. si le nom n'a pas d'extension)
:pt.:hp2.projet.PRJ:ehp2.
:pd.ouvre le projet (fen&ec.tre Projet)
:pt.:hp2./TEST:ehp2.
:pd.essais automatiques (r&ea.sultats sur COM1)
:pt.:hp2./?:ehp2.
:pd.aide de la ligne de commande, sans ouvrir l'EDI
:eparml.
:p.:hp7.Description:ehp7.
:p.Environnement de d&ea.veloppement int&ea.gr&ea. C/C++ en mode texte, &ag. la fa&cc.on de Turbo C++ 3.0 &colon. plein &ea.cran ou fen&ec.tre OS/2, barre de menus (Syst&eg.me, Fichier, &Ea.diter, Chercher, Ex&ea.cuter, Compiler, D&ea.boguer, Projet, Options, Fen&ec.tre, Aide), &ea.diteur avec coloration du C/C++, blocs, recherche et remplacement, fen&ec.tres Messages, Sortie, Espions, Projet, aide par liens (langage, extensions de Turbo C++, en-t&ec.tes, biblioth&eg.que).
:p.Il compile avec CPPC.EXE et l'option --turbocpp (mots r&ea.serv&ea.s et extensions de Turbo C++ 3.0) pour les cibles DOS (pseudo-registres _AX..., geninterrupt, asm, fonctions interrupt, conio.h, dos.h), Windows, DLL Windows (NOM.DLL, fonctions _export), OS/2, Linux 32 bits (ELF i386), Linux 64 bits (ELF x86-64) et macOS 64 bits (Mach-O x86-64) (Options, Application ; un programme Linux ou macOS n'a pas d'extension et Ctrl+F9 le lance par ELFRUN ou MACHORUN). Ctrl+F9 compile et ex&ea.cute, Alt+F9 compile, F9 Make ; les erreurs vont dans la fen&ec.tre Messages. F7 et F8 ouvrent Zero Turbo Debugger (TD) pour les cibles OS/2 et Windows. Configuration TCCONFIG.TC, bureau TC.DSK, projets .PRJ ; exemples dans C&colon.\TCPP.
:p.:hp7.Exemple:ehp7.
:xmp.
TC C&colon.\TCPP\BONJOUR.CPP
TC C&colon.\TCPP\DEMO.PRJ
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_CPPC.CPPC:elink., :link reftype=hd refid=C_TD.TD:elink..
:h2 res=290 id=C_TD.TD
:i1.TD
:i1.Zero Turbo Debugger
:i1.d&ea.bogueur
:p.:hp2.TD:ehp2. (commande externe) &colon. Zero Turbo Debugger
:p.:hp7.Syntaxe:ehp7.
:xmp.
TD [options] [programme [arguments]]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=12 break=fit compact.
:pt.:hp2.-sd<r&ea.p>:ehp2.
:pd.r&ea.pertoires des sources (s&ea.par&ea.s par ;)
:pt.:hp2.-c<fichier>:ehp2.
:pd.fichier de configuration (TD.CFG par d&ea.faut)
:pt.:hp2.-p:ehp2.
:pd.sans souris
:pt.:hp2.-ds, -dn, -dp:ehp2.
:pd.&ea.change d'&ea.cran toujours, jamais, intelligent (d&ea.faut)
:pt.:hp2./TEST:ehp2.
:pd.essais automatiques (r&ea.sultats sur COM1)
:pt.:hp2.-h, -?:ehp2.
:pd.aide de la syntaxe
:eparml.
:p.:hp7.Description:ehp7.
:p.D&ea.bogueur en mode texte d'OS2-Zero, dans l'esprit de Turbo Debugger &colon. plein &ea.cran ou fen&ec.tre OS/2, barre de menus (Syst&eg.me, Fichier, Edition, Vue, Ex&ea.cuter, Arr&ec.ts, Donn&ea.es, Options, Fen&ec.tre, Aide), menus locaux (Alt+F10 ou bouton droit), fen&ec.tre CPU (code d&ea.sassembl&ea., registres, indicateurs, m&ea.moire, pile), Module, Espions, Points d'arr&ec.t, Pile, Journal, Variables, Coprocesseur, Historique, Inspecteurs.
:p.Le programme (PE 32 bits d'OS2PC, ou LX) est charg&ea. et arr&ec.t&ea. par le noyau (DosExecPgm en mode tra&cc.age, KrnTaskCtl 60 &ag. 72) &colon. F9 Ex&ea.cuter, F7 Tracer, F8 Pas &ag. pas, F4 Jusqu'au curseur, Alt+F8 Jusqu'au retour, F2 point d'arr&ec.t, Ctrl+F2 R&ea.initialiser, Ctrl+Pause pour l'arr&ec.ter. Les symboles viennent des exportations, des importations et de la carte .MAP d'OS2PC (option -GD).
:p.:hp7.Exemple:ehp7.
:xmp.
OS2PC -GD CARRE.PAS
TD CARRE
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_OS2PC.OS2PC:elink., :link reftype=hd refid=C_DEBUG.DEBUG:elink..
:h2 res=3214 id=C_TM.TM
:i1.TM
:i1.Zero TeleMate
:i1.modem
:i1.ZMODEM
:p.:hp2.TM:ehp2. (commande externe) &colon. Zero TeleMate
:p.:hp7.Syntaxe:ehp7.
:xmp.
TM [/T] [/O] [/N] [/D] [/F] [/=NOM] [/COMn] [/LOG] [/ASCII128] [/E] [script]
TM /?
TM /TEST
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=12 break=fit compact.
:pt.:hp2./T:ehp2.
:pd.ouvrir le terminal au d&ea.marrage
:pt.:hp2./O:ehp2.
:pd.d&ea.j&ag. en ligne &colon. pas d'initialisation du modem
:pt.:hp2./N:ehp2.
:pd.ne pas initialiser le modem
:pt.:hp2./D:ehp2.
:pd.composer la liste d'appel sauv&ea.e
:pt.:hp2./F:ehp2.
:pd.plein &ea.cran, sans barre de menus ni ligne d'&ea.tat
:pt.:hp2./=NOM:ehp2.
:pd.charger le r&ea.pertoire de num&ea.rotation NOM.FON
:pt.:hp2./COMn:ehp2.
:pd.port s&ea.rie (COM1 &ag. COM4 ; COM2 par d&ea.faut, COM1 &ea.tant la console du noyau)
:pt.:hp2./LOG:ehp2.
:pd.r&ea.sultats des transferts aussi sur COM1
:pt.:hp2./ASCII128:ehp2.
:pd.cadres en caract&eg.res ASCII
:pt.:hp2./E:ehp2.
:pd.textes en anglais
:pt.:hp2./TEST:ehp2.
:pd.essais automatiques (r&ea.sultats sur COM1)
:pt.:hp2.script:ehp2.
:pd.ex&ea.cuter NOM.SCR au d&ea.marrage
:eparml.
:p.:hp7.Description:ehp7.
:p.Logiciel de communication par modem et par Telnet en mode texte, dans l'esprit de TeleMate 4.21 &colon. r&ea.pertoire de num&ea.rotation TM.FON (Alt+D), terminal ANSI, VT102, VT52, AVATAR (Alt+T), &ea.diteur (Alt+E), visionneuse (Alt+V), tampon arri&eg.re (Alt+B), macros (Alt+M), options (Alt+O, fichier TM.CFG), scripts .SCR (langage TMScript), aide F1.
:p.Protocoles &colon. ZMODEM (reprise, lot, t&ea.l&ea.chargement automatique), YMODEM, YMODEM-G, XMODEM, XMODEM-1K, Telink, Modem7, Kermit, ASCII et protocoles externes &colon. Pg.Pr&ea.c envoie, Pg.Suiv re&cc.oit. Un num&ea.ro TELNET&colon.h&oc.te&colon.port joint un BBS par Internet.
:p.La fen&ec.tre de commandes (Alt+R) ex&ea.cute DIR, CD, COPY, DEL, TYPE... et toute commande de CMD.EXE sans interrompre le transfert en cours &colon. le transfert, la ligne s&ea.rie et le script tournent chacun dans un fil.
:p.:hp7.Exemple:ehp7.
:xmp.
TM /T
TM BBSDEMO
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_CMD.CMD:elink..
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
:h2 res=3702 id=C_TSC.TSC
:i1.TSC
:i1.TypeScript
:i1.compilateur TypeScript
:p.:hp2.TSC:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
TSC [options] [fichier.ts ...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=16 break=fit compact.
:pt.:hp2.(aucun):ehp2.
:pd.compile le projet d&ea.crit par tsconfig.json (ou TSCONFIG.JSO) du r&ea.pertoire courant
:pt.:hp2.--init:ehp2.
:pd.cr&ea.e un tsconfig.json comment&ea.
:pt.:hp2.--project, -p chemin:ehp2.
:pd.compile le projet de ce dossier ou de ce fichier .json
:pt.:hp2.--target, -t version:ehp2.
:pd.version de JavaScript produite &colon. es3, es5 (d&ea.faut), es2015 &ag. es2023, esnext
:pt.:hp2.--module, -m genre:ehp2.
:pd.commonjs, es2015, esnext, none, node16, nodenext
:pt.:hp2.--outDir dossier:ehp2.
:pd.r&ea.pertoire des fichiers produits
:pt.:hp2.--outFile fichier:ehp2.
:pd.un seul fichier .js
:pt.:hp2.--noEmit:ehp2.
:pd.v&ea.rifie les types sans rien produire
:pt.:hp2.--noCheck:ehp2.
:pd.produit le JavaScript sans v&ea.rifier les types
:pt.:hp2.--declaration, -d:ehp2.
:pd.fichiers de d&ea.claration .d.ts
:pt.:hp2.--sourceMap:ehp2.
:pd.fichiers de correspondance .js.map
:pt.:hp2.--strict:ehp2.
:pd.toutes les v&ea.rifications strictes
:pt.:hp2.--removeComments:ehp2.
:pd.sans les commentaires
:pt.:hp2.--watch, -w:ehp2.
:pd.surveille les fichiers et recompile (Ctrl+C arr&ec.te)
:pt.:hp2.--version, -v:ehp2.
:pd.version du compilateur
:pt.:hp2./T&colon.OS2, /T&colon.WIN, /T&colon.DOS:ehp2.
:pd.ex&ea.cutable natif au lieu du JavaScript &colon. LX 32 bits pour OS/2 et OS2-Zero, PE 32 bits pour Windows (console), MZ 8086 pour MS-DOS (aussi --platform os2|win|dos)
:pt.:hp2./O&colon.fichier, --outExe fichier:ehp2.
:pd.nom de l'ex&ea.cutable natif
:eparml.
:p.:hp7.Description:ehp7.
:p.Compilateur TypeScript (messages et codes TSnnnn de tsc 5.9) &colon. analyse, v&ea.rification des types (structurels, unions, g&ea.n&ea.riques, mode strict) et production de JavaScript (ES3 &ag. ESNext), &ag. ex&ea.cuter avec NODE. Avec /T&colon., le programme devient un ex&ea.cutable OS/2, Windows ou DOS (sans async/await, g&ea.n&ea.rateurs ni expressions r&ea.guli&eg.res). Sur le CD, tsconfig.json s'appelle TSCONFIG.JSO. Exemples dans C&colon.\TS ; EDI &colon. TypeScript Developer (dossier Developer Kit).
:p.:hp7.Code de sortie:ehp7.
:p.0 r&ea.ussite, 1 erreur d'options ou rien produit, 2 erreurs dans le programme.
:p.:hp7.Exemple:ehp7.
:xmp.
TSC BONJOUR.TS
NODE BONJOUR.JS
TSC --target es2020 --outDir dist
TSC /T&colon.OS2 /O&colon.CLASSES.EXE CLASSES.TS
:exmp.
:p.Tapez :hp2.TSC /?:ehp2. pour l'aide compl&eg.te.
:p.Voir aussi : :link reftype=hd refid=C_NODE.NODE:elink., :link reftype=hd refid=C_RUSTC.RUSTC:elink..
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
:h2 res=3871 id=C_UPTIME.UPTIME
:i1.UPTIME
:i1.temps &ea.coul&ea. depuis le d&ea.marrage
:p.:hp2.UPTIME:ehp2. (commande externe)
:p.:hp7.Syntaxe:ehp7.
:xmp.
UPTIME [-p | --pretty] [-s | --since] [-h | --help] [-V | --version]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-p, --pretty:ehp2.
:pd.temps &ea.coul&ea. en clair &colon. up 2 days, 3 hours, 17 minutes
:pt.:hp2.-s, --since:ehp2.
:pd.date et heure du d&ea.marrage (aaaa-mm-jj hh&colon.mm&colon.ss)
:pt.:hp2.-h, --help, /?:ehp2.
:pd.aide
:pt.:hp2.-V, --version:ehp2.
:pd.version
:eparml.
:p.:hp7.Description:ehp7.
:p.Clone de la commande uptime d'Unix et de Linux &colon. sans option, une ligne avec l'heure, le temps &ea.coul&ea. depuis le d&ea.marrage et le nombre d'utilisateurs, sous la forme anglaise d'Unix (14&colon.32&colon.05 up 2 days,  3&colon.17,  1 user). Les options s'&ea.crivent aussi /P, /S, /V, /H.
:p.Le temps vient du compteur de la minuterie du noyau (100 Hz, KrnTaskCtl 34), lu sans signe &colon. il ne reboucle qu'apr&eg.s 497 jours. Les utilisateurs sont la console plus une connexion par session SSH ouverte. La charge moyenne (load average) n'est pas affich&ea.e &colon. le noyau d'OS2-Zero ne la calcule pas (HTOP mesure une charge pendant qu'il tourne). Code de sortie 1 pour une option inconnue.
:p.:hp7.Exemple:ehp7.
:xmp.
UPTIME
UPTIME -p
UPTIME -s
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_TIME.TIME:elink., :link reftype=hd refid=C_HTOP.HTOP:elink..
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
:p.Voir aussi : :link reftype=hd refid=C_CMD.CMD:elink., :link reftype=hd refid=C_BASH.BASH:elink., :link reftype=hd refid=ZPS_CMDS.Commandes de Zero PowerSheller:elink..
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
:h1 res=1001 id=BASH_CMDS.Commandes de Bash
:i1.Bash (commandes)
:i1.commandes de Bash
:p.BASH.EXE est l'interpr&ea.teur de commandes bash d'OS2-Zero (portage de l'interpr&ea.teur de LINUX-0). Il comprend deux sortes de commandes qui n'ont pas de fichier .EXE &colon. les commandes internes de bash (cd, echo, read, set...) et plus de 170 commandes Linux int&ea.gr&ea.es (ls, cat, grep, sed, awk, gzip, vi...), d&ea.crites dans cette partie.
:p.:hp7.Lancer Bash:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.BASH:ehp2.
:pd.interactif (invite [bash C&colon.\]$)
:pt.:hp2.BASH -c "commande":ehp2.
:pd.ex&ea.cute la commande puis termine
:pt.:hp2.BASH SCRIPT.SH [args]:ehp2.
:pd.ex&ea.cute un script
:pt.:hp2.BASH -l:ehp2.
:pd.interpr&ea.teur de connexion (lit C&colon.\PROFILE.SH)
:eparml.
:p.Au d&ea.marrage interactif, BASH lit C&colon.\BASHRC.SH (ou BASHRC.SH du r&ea.pertoire HOME). Il fonctionne en session plein &ea.cran, dans une fen&ec.tre OS/2 et sur la console s&ea.rie COM1. EXIT, ou Ctrl+D sur une ligne vide, le termine. Voir aussi la page BASH des commandes externes pour les options de lancement.
:p.Page de la commande : :link reftype=hd refid=C_BASH.BASH:elink..
:p.:hp7.Ordre de recherche d'une commande:ehp7.
:ol compact.
:li.alias, puis fonctions d&ea.finies dans le script ou &ag. l'invite ;
:li.commandes internes de bash ;
:li.commandes Linux int&ea.gr&ea.es (enable -n nom les retire, help nom les d&ea.crit, nom --help donne leur aide) ;
:li.programmes du r&ea.pertoire courant puis de PATH (extensions .EXE, .COM, .CMD, .BAT, .SH) ;
:li.commandes internes de CMD.EXE (dir, type, copy, del, ren, md, rd, cls, ver, vol...), pass&ea.es &ag. COMSPEC /C.
:eol.
:p.Plusieurs commandes Linux int&ea.gr&ea.es ont le nom d'une commande d'OS/2 de sens diff&ea.rent (format, sort, find, more, date, tree, free...) &colon. dans BASH, format est celle de Linux, et FORMAT (en majuscules) ou FORMAT.COM lance le programme d'OS/2.
:p.:hp7.&Ea.diteur de ligne:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.Fl&eg.ches haut, bas:ehp2.
:pd.historique (HISTFILE, sinon BASHHIST.TXT de HOME)
:pt.:hp2.Fl&eg.ches, D&ea.but, Fin:ehp2.
:pd.d&ea.placement dans la ligne ; Suppr, Retour arri&eg.re
:pt.:hp2.Tab:ehp2.
:pd.compl&eg.te les noms de commandes et de fichiers
:pt.:hp2.Ctrl+A, Ctrl+E:ehp2.
:pd.d&ea.but, fin de la ligne
:pt.:hp2.Ctrl+B, Ctrl+F:ehp2.
:pd.caract&eg.re pr&ea.c&ea.dent, suivant
:pt.:hp2.Ctrl+K, Ctrl+U, Ctrl+W:ehp2.
:pd.efface jusqu'&ag. la fin, jusqu'au d&ea.but, le mot pr&ea.c&ea.dent
:pt.:hp2.Ctrl+L:ehp2.
:pd.efface l'&ea.cran
:pt.:hp2.Ctrl+P, Ctrl+N:ehp2.
:pd.ligne pr&ea.c&ea.dente, suivante de l'historique
:pt.:hp2.Ctrl+fl&eg.ches gauche, droite:ehp2.
:pd.mot pr&ea.c&ea.dent, suivant
:pt.:hp2.&Ea.chap:ehp2.
:pd.efface la ligne
:pt.:hp2.Ctrl+C:ehp2.
:pd.abandonne la ligne
:pt.:hp2.Ctrl+D:ehp2.
:pd.termine BASH (sur une ligne vide)
:eparml.
:p.:hp7.Chemins:ehp7.
:p.Les unit&ea.s (C&colon.) et les deux s&ea.parateurs \ et / sont accept&ea.s ; les noms ne tiennent pas compte de la casse. \ &ea.tant le caract&eg.re d'&ea.chappement de bash, &ea.crire C&colon./PASCAL/*.PAS ou "C&colon.\PASCAL\*.PAS". ~ d&ea.signe HOME (C&colon.\ par d&ea.faut).
:p.:hp7.Les parties:ehp7.
:ul compact.
:li.:link reftype=hd refid=B_INTERNES.Commandes internes de Bash:elink. &colon. 60 commandes
:li.:link reftype=hd refid=B_LXA.Commandes Linux &colon. Texte:elink. &colon. 25 commandes
:li.:link reftype=hd refid=B_LXB.Commandes Linux &colon. Encodage, sommes et comparaison:elink. &colon. 25 commandes
:li.:link reftype=hd refid=B_LXC.Commandes Linux &colon. Fichiers et syst&eg.me:elink. &colon. 43 commandes
:li.:link reftype=hd refid=B_LXD.Commandes Linux &colon. Compression et calcul:elink. &colon. 14 commandes
:li.:link reftype=hd refid=B_LXE.Commandes Linux &colon. Recherche et &ea.diteurs:elink. &colon. 13 commandes
:li.:link reftype=hd refid=B_LXF.Commandes Linux &colon. Famille troff:elink. &colon. 18 commandes
:li.:link reftype=hd refid=B_LXG.Commandes Linux &colon. D&ea.veloppement:elink. &colon. 16 commandes
:li.:link reftype=hd refid=B_LXH.Commandes Linux &colon. Langages et images:elink. &colon. 9 commandes
:li.:link reftype=hd refid=B_LXI.Commandes Linux &colon. Comptes, r&ea.seau, donn&ea.es et presse-papiers:elink. &colon. 9 commandes
:eul.
:h2 res=1002 id=B_INTERNES.Commandes internes
:i1.commandes internes de Bash
:p.Commandes ex&ea.cut&ea.es par l'interpr&ea.teur lui-m&ec.me (table des commandes internes de BASH.PAS). help nom affiche leur syntaxe dans BASH. declare, typeset, let, mapfile, readarray, printf, shopt, pushd, popd, dirs, complete, compgen, enable, disown, bind, caller, compopt et help sont propres &ag. bash (absentes du mode sh).
:ul compact.
:li.:link reftype=hd refid=B_DOT..:elink. &colon. Lit et ex&ea.cute les commandes du fichier dans l'interpr&ea.teur courant (pas dans un sous-interpr&ea.teur) &colon. les variables, fonctions, alias et le r&ea.pertoire courant chang&ea.s par le script restent apr&eg.s lui
:li.:link reftype=hd refid=B_COLON.&colon.:elink. &colon. Commande vide &colon. ne fait rien et rend toujours 0
:li.:link reftype=hd refid=B_LBRK.[:elink. &colon. M&ec.me commande que test, &ea.crite entre crochets
:li.:link reftype=hd refid=B_ALIAS.alias:elink. &colon. D&ea.finit ou affiche des alias
:li.:link reftype=hd refid=B_BG.bg:elink. &colon. Reprendre un travail suspendu en arri&eg.re-plan
:li.:link reftype=hd refid=B_BIND.bind:elink. &colon. Associe des touches aux fonctions de readline
:li.:link reftype=hd refid=B_BREAK.break:elink. &colon. Sort de la boucle for, while, until ou select en cours (ou des n boucles englobantes)
:li.:link reftype=hd refid=B_BUILTIN.builtin:elink. &colon. Ex&ea.cute la commande interne m&ec.me si une fonction ou un alias porte le m&ec.me nom
:li.:link reftype=hd refid=B_CALLER.caller:elink. &colon. Contexte de l'appel de la fonction en cours
:li.:link reftype=hd refid=B_CD.cd:elink. &colon. Change le r&ea.pertoire courant
:li.:link reftype=hd refid=B_CHDIR.chdir:elink. &colon. M&ec.me commande que cd (ancien nom gard&ea. de LINUX-0)
:li.:link reftype=hd refid=B_COMMAND.command:elink. &colon. Ex&ea.cute la commande en ignorant les fonctions du m&ec.me nom &colon. commande interne, commande Linux int&ea.gr&ea.e ou programme de PATH
:li.:link reftype=hd refid=B_COMPGEN.compgen:elink. &colon. Produit des compl&ea.tions possibles
:li.:link reftype=hd refid=B_COMPLETE.complete:elink. &colon. R&eg.gles de compl&ea.tion programmable
:li.:link reftype=hd refid=B_COMPOPT.compopt:elink. &colon. Options de compl&ea.tion
:li.:link reftype=hd refid=B_CONTINUE.continue:elink. &colon. Passe au tour suivant de la boucle for, while, until ou select en cours
:li.:link reftype=hd refid=B_DECLARE.declare:elink. &colon. D&ea.clare des variables et leurs attributs (dans une fonction, elles sont locales sauf avec -g)
:li.:link reftype=hd refid=B_DIRS.dirs:elink. &colon. Affiche la pile des r&ea.pertoires (le r&ea.pertoire courant en premier)
:li.:link reftype=hd refid=B_DISOWN.disown:elink. &colon. D&ea.tache un travail de l'interpr&ea.teur
:li.:link reftype=hd refid=B_ECHO.echo:elink. &colon. &Ea.crit les arguments s&ea.par&ea.s par une espace, suivis d'une fin de ligne, sur la sortie standard
:li.:link reftype=hd refid=B_ENABLE.enable:elink. &colon. Active ou retire les commandes Linux int&ea.gr&ea.es (format, sort, find, more, tree
:li.:link reftype=hd refid=B_EVAL.eval:elink. &colon. R&ea.unit les arguments en une ligne et l'ex&ea.cute comme une commande de bash, apr&eg.s un second d&ea.veloppement
:li.:link reftype=hd refid=B_EXEC.exec:elink. &colon. Sans commande, applique les redirections &ag. l'interpr&ea.teur courant (elles restent actives pour la suite)
:li.:link reftype=hd refid=B_EXIT.exit:elink. &colon. Termine l'interpr&ea.teur (ou le sous-interpr&ea.teur ( 
:li.:link reftype=hd refid=B_EXPORT.export:elink. &colon. Marque des variables pour qu'elles soient transmises aux programmes lanc&ea.s par BASH
:li.:link reftype=hd refid=B_FALSE.false:elink. &colon. Ne fait rien et rend 1 (&ea.chec)
:li.:link reftype=hd refid=B_FG.fg:elink. &colon. Ram&eg.ne un travail lanc&ea. en arri&eg.re-plan (&amp.) au premier plan &colon. BASH attend sa fin et prend son code de retour
:li.:link reftype=hd refid=B_GETOPTS.getopts:elink. &colon. Analyse les options d'un script ou d'une fonction, une par appel &colon. la lettre va dans nom, la valeur dans OPTARG, l'indice du prochain argument dans OPTIND
:li.:link reftype=hd refid=B_HASH.hash:elink. &colon. M&ea.moire des chemins des programmes
:li.:link reftype=hd refid=B_HELP.help:elink. &colon. Sans argument, liste les commandes internes puis les commandes Linux int&ea.gr&ea.es
:li.:link reftype=hd refid=B_HISTORY.history:elink. &colon. Affiche l'historique des commandes, num&ea.rot&ea.es
:li.:link reftype=hd refid=B_JOBS.jobs:elink. &colon. Liste les travaux lanc&ea.s en arri&eg.re-plan (&amp.) avec leur num&ea.ro, leur &ea.tat (En cours, Fini) et leur commande
:li.:link reftype=hd refid=B_KILL.kill:elink. &colon. Termine un processus
:li.:link reftype=hd refid=B_LET.let:elink. &colon. &Ea.value chaque expression arithm&ea.tique (entiers)
:li.:link reftype=hd refid=B_LOCAL.local:elink. &colon. D&ea.clare des variables locales dans une fonction &colon. elles masquent les variables de m&ec.me nom jusqu'&ag. la fin de la fonction
:li.:link reftype=hd refid=B_LOGOUT.logout:elink. &colon. Termine l'interpr&ea.teur de connexion, comme exit
:li.:link reftype=hd refid=B_MAPFILE.mapfile:elink. &colon. Lit les lignes de l'entr&ea.e standard dans un tableau index&ea., une ligne par &ea.l&ea.ment
:li.:link reftype=hd refid=B_POPD.popd:elink. &colon. Retire le r&ea.pertoire du sommet de la pile et y retourne ; affiche la pile
:li.:link reftype=hd refid=B_PRINTF.printf:elink. &colon. &Ea.crit les arguments mis en forme selon le format, comme printf du langage C
:li.:link reftype=hd refid=B_PUSHD.pushd:elink. &colon. Empile le r&ea.pertoire courant puis change de r&ea.pertoire ; affiche la pile
:li.:link reftype=hd refid=B_PWD.pwd:elink. &colon. Affiche le r&ea.pertoire courant, &ag. la mani&eg.re d'OS/2 (C&colon.\PASCAL)
:li.:link reftype=hd refid=B_READ.read:elink. &colon. Lit une ligne de l'entr&ea.e standard et la d&ea.coupe en mots selon IFS
:li.:link reftype=hd refid=B_READARRAY.readarray:elink. &colon. Synonyme de mapfile
:li.:link reftype=hd refid=B_READONLY.readonly:elink. &colon. Rend des variables non modifiables
:li.:link reftype=hd refid=B_RETURN.return:elink. &colon. Termine la fonction en cours (ou le script lu par 
:li.:link reftype=hd refid=B_SET.set:elink. &colon. Change les options de l'interpr&ea.teur ou les param&eg.tres positionnels
:li.:link reftype=hd refid=B_SHIFT.shift:elink. &colon. D&ea.cale les param&eg.tres positionnels &colon. $2 devient $1, etc
:li.:link reftype=hd refid=B_SHOPT.shopt:elink. &colon. Options de bash
:li.:link reftype=hd refid=B_SOURCE.source:elink. &colon. Synonyme de la commande 
:li.:link reftype=hd refid=B_TEST.test:elink. &colon. &Ea.value une expression conditionnelle et rend 0 (vrai) ou 1 (faux)
:li.:link reftype=hd refid=B_TIMES.times:elink. &colon. Affiche les temps utilisateur et syst&eg.me de l'interpr&ea.teur et de ses fils
:li.:link reftype=hd refid=B_TRAP.trap:elink. &colon. Installe un pi&eg.ge
:li.:link reftype=hd refid=B_TRUE.true:elink. &colon. Ne fait rien et rend 0 (succ&eg.s)
:li.:link reftype=hd refid=B_TYPE.type:elink. &colon. Indique comment chaque nom serait interpr&ea.t&ea. &colon. alias, fonction, commande interne (y compris les commandes Linux int&ea.gr&ea.es) ou programme trouv&ea. dans PATH (avec son chemin)
:li.:link reftype=hd refid=B_TYPESET.typeset:elink. &colon. Synonyme de declare (nom venant du KornShell)
:li.:link reftype=hd refid=B_ULIMIT.ulimit:elink. &colon. Limites de ressources des processus
:li.:link reftype=hd refid=B_UMASK.umask:elink. &colon. Affiche ou change le masque des droits des fichiers cr&ea.&ea.s
:li.:link reftype=hd refid=B_UNALIAS.unalias:elink. &colon. Supprime des alias
:li.:link reftype=hd refid=B_UNSET.unset:elink. &colon. Supprime des variables ou des fonctions
:li.:link reftype=hd refid=B_WAIT.wait:elink. &colon. Attend la fin de travaux lanc&ea.s en arri&eg.re-plan ; le code de retour est celui du dernier attendu
:eul.
:h3 res=1003 id=B_DOT..
:i1.. (Bash)
:p.:hp2..:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
&period. fichier [arguments]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.fichier:ehp2.
:pd.script &ag. lire ; cherch&ea. tel quel, puis dans PATH
:pt.:hp2.arguments:ehp2.
:pd.deviennent $1, $2... pendant la lecture du script
:eparml.
:p.:hp7.Description:ehp7.
:p.Lit et ex&ea.cute les commandes du fichier dans l'interpr&ea.teur courant (pas dans un sous-interpr&ea.teur) &colon. les variables, fonctions, alias et le r&ea.pertoire courant chang&ea.s par le script restent apr&eg.s lui. Le code de retour est celui de la derni&eg.re commande du script. M&ec.me commande que source.
:p.:hp7.Exemple:ehp7.
:xmp.
&period. C&colon./BASHRC.SH
&period. ./FONCTIONS.SH
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_SOURCE.source:elink., :link reftype=hd refid=B_EXEC.exec:elink., :link reftype=hd refid=B_EVAL.eval:elink..
:h3 res=1004 id=B_COLON.&colon.
:i1.&colon. (Bash)
:p.:hp2.&colon.:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
&colon. [arguments]
:exmp.
:p.:hp7.Description:ehp7.
:p.Commande vide &colon. ne fait rien et rend toujours 0. Les arguments sont tout de m&ec.me d&ea.velopp&ea.s (variables, $(...)), ce qui sert &ag. donner une valeur par d&ea.faut &colon. &colon. ${X&colon.=valeur}.
:p.:hp7.Exemple:ehp7.
:xmp.
&colon. ${REP&colon.=C&colon./TEMP}
while &colon.; do read l || break; echo "$l"; done < FICHIER.TXT
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_TRUE.true:elink., :link reftype=hd refid=B_FALSE.false:elink..
:h3 res=1005 id=B_LBRK.[
:i1.[ (Bash)
:p.:hp2.[:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
[ expression ]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.expression:ehp2.
:pd.m&ec.mes op&ea.rateurs que test ; le ] final est obligatoire
:eparml.
:p.:hp7.Description:ehp7.
:p.M&ec.me commande que test, &ea.crite entre crochets. Les espaces autour de [ et ] et des op&ea.rateurs sont obligatoires.
:p.:hp7.Exemple:ehp7.
:xmp.
if [ -d C&colon./PASCAL ]; then echo oui; fi
[ $# -eq 0 ] &amp.&amp. echo "aucun argument"
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_TEST.test:elink..
:h3 res=1006 id=B_ALIAS.alias
:i1.alias (Bash)
:p.:hp2.alias:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
alias [nom[=valeur] ...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.nom=valeur:ehp2.
:pd.d&ea.finit l'alias nom ; la valeur remplace le premier mot de la commande
:pt.:hp2.nom:ehp2.
:pd.affiche l'alias nom
:eparml.
:p.:hp7.Description:ehp7.
:p.D&ea.finit ou affiche des alias. Sans argument, la liste des alias est affich&ea.e sous la forme alias nom='valeur'. Un alias n'est d&ea.velopp&ea. qu'en t&ec.te de commande.
:p.:hp7.Exemple:ehp7.
:xmp.
alias ll='ls -l'
alias
alias ll
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_UNALIAS.unalias:elink., :link reftype=hd refid=B_TYPE.type:elink..
:h3 res=1007 id=B_BG.bg
:i1.bg (Bash)
:p.:hp2.bg:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
bg [travail]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.travail:ehp2.
:pd.num&ea.ro de travail (%n)
:eparml.
:p.:hp7.Description:ehp7.
:p.Reprendre un travail suspendu en arri&eg.re-plan. OS2-Zero ne suspend pas les programmes (pas de Ctrl+Z ni de signaux) &colon. les travaux lanc&ea.s avec &amp. tournent d&ea.j&ag. &colon. bg affiche la commande du travail et rend 0 (ou une erreur si le travail n'existe pas).
:p.:hp7.Exemple:ehp7.
:xmp.
bg %1
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_FG.fg:elink., :link reftype=hd refid=B_JOBS.jobs:elink., :link reftype=hd refid=B_WAIT.wait:elink..
:h3 res=1008 id=B_BIND.bind
:i1.bind (Bash)
:p.:hp2.bind:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
bind ...
:exmp.
:p.:hp7.Description:ehp7.
:p.Associe des touches aux fonctions de readline. L'&ea.diteur de ligne de BASH a des touches fixes (voir la page Commandes de Bash) &colon. bind est accept&ea. et ne fait rien.
:p.:hp7.Exemple:ehp7.
:xmp.
bind '"\e[A"&colon. history-search-backward'
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_HISTORY.history:elink..
:h3 res=1009 id=B_BREAK.break
:i1.break (Bash)
:p.:hp2.break:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
break [n]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.n:ehp2.
:pd.nombre de boucles imbriqu&ea.es &ag. quitter (1 par d&ea.faut)
:eparml.
:p.:hp7.Description:ehp7.
:p.Sort de la boucle for, while, until ou select en cours (ou des n boucles englobantes). Hors d'une boucle, break ne fait rien.
:p.:hp7.Exemple:ehp7.
:xmp.
for f in *.TXT; do [ -s "$f" ] || break; echo $f; done
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_CONTINUE.continue:elink..
:h3 res=1010 id=B_BUILTIN.builtin
:i1.builtin (Bash)
:p.:hp2.builtin:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
builtin commande [arguments]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.commande:ehp2.
:pd.commande interne de bash ou commande Linux int&ea.gr&ea.e
:eparml.
:p.:hp7.Description:ehp7.
:p.Ex&ea.cute la commande interne m&ec.me si une fonction ou un alias porte le m&ec.me nom. Sert &ag. &ea.crire une fonction qui enveloppe une commande interne (par exemple une fonction cd qui appelle builtin cd).
:p.:hp7.Exemple:ehp7.
:xmp.
cd() { builtin cd "$@" &amp.&amp. ls; }
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_COMMAND.command:elink., :link reftype=hd refid=B_ENABLE.enable:elink., :link reftype=hd refid=B_TYPE.type:elink..
:h3 res=1011 id=B_CALLER.caller
:i1.caller (Bash)
:p.:hp2.caller:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
caller [n]
:exmp.
:p.:hp7.Description:ehp7.
:p.Contexte de l'appel de la fonction en cours. Accept&ea., sans effet (rend 0 sans rien afficher) ; utiliser les tableaux FUNCNAME et la variable LINENO.
:p.:hp7.Exemple:ehp7.
:xmp.
f() { echo "${FUNCNAME[0]} ligne $LINENO"; }
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_DECLARE.declare:elink..
:h3 res=1012 id=B_CD.cd
:i1.cd (Bash)
:p.:hp2.cd:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
cd [-] [r&ea.pertoire]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.r&ea.pertoire:ehp2.
:pd.nouveau r&ea.pertoire courant ; unit&ea. permise (C&colon./PASCAL, D&colon.)
:pt.:hp2.-:ehp2.
:pd.revient au r&ea.pertoire pr&ea.c&ea.dent (OLDPWD) et l'affiche
:eparml.
:p.:hp7.Description:ehp7.
:p.Change le r&ea.pertoire courant. Sans argument, va dans HOME (C&colon.\ par d&ea.faut). Met &ag. jour PWD et OLDPWD. Les s&ea.parateurs / et \ sont accept&ea.s (\ doit &ec.tre prot&ea.g&ea. &colon. cd 'C&colon.\PASCAL').
:p.:hp7.Exemple:ehp7.
:xmp.
cd C&colon./PASCAL
cd ..
cd -
cd
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_PWD.pwd:elink., :link reftype=hd refid=B_PUSHD.pushd:elink., :link reftype=hd refid=B_POPD.popd:elink., :link reftype=hd refid=B_CHDIR.chdir:elink..
:h3 res=1013 id=B_CHDIR.chdir
:i1.chdir (Bash)
:p.:hp2.chdir:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
chdir r&ea.pertoire
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.r&ea.pertoire:ehp2.
:pd.nouveau r&ea.pertoire courant
:eparml.
:p.:hp7.Description:ehp7.
:p.M&ec.me commande que cd (ancien nom gard&ea. de LINUX-0).
:p.:hp7.Exemple:ehp7.
:xmp.
chdir C&colon./PASCAL
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_CD.cd:elink..
:h3 res=1014 id=B_COMMAND.command
:i1.command (Bash)
:p.:hp2.command:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
command [-pvV] commande [arguments]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-v:ehp2.
:pd.affiche le chemin ou le nom de la commande (comme which)
:pt.:hp2.-V:ehp2.
:pd.d&ea.crit la commande (alias, fonction, commande interne, programme)
:pt.:hp2.-p:ehp2.
:pd.accept&ea. (sans effet)
:eparml.
:p.:hp7.Description:ehp7.
:p.Ex&ea.cute la commande en ignorant les fonctions du m&ec.me nom &colon. commande interne, commande Linux int&ea.gr&ea.e ou programme de PATH. Avec -v ou -V, d&ea.crit la commande au lieu de l'ex&ea.cuter ; le code de retour est 1 si elle est introuvable.
:p.:hp7.Exemple:ehp7.
:xmp.
command -v grep
command -V ls
command ls -l
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_TYPE.type:elink., :link reftype=hd refid=B_BUILTIN.builtin:elink., :link reftype=hd refid=B_WHICH.which:elink..
:h3 res=1015 id=B_COMPGEN.compgen
:i1.compgen (Bash)
:p.:hp2.compgen:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
compgen ...
:exmp.
:p.:hp7.Description:ehp7.
:p.Produit des compl&ea.tions possibles. Accept&ea. et sans effet dans BASH pour OS2-Zero.
:p.:hp7.Exemple:ehp7.
:xmp.
compgen -c
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_COMPLETE.complete:elink..
:h3 res=1016 id=B_COMPLETE.complete
:i1.complete (Bash)
:p.:hp2.complete:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
complete ...
:exmp.
:p.:hp7.Description:ehp7.
:p.R&eg.gles de compl&ea.tion programmable. La touche Tab de BASH compl&eg.te les commandes et les noms de fichiers ; complete est accept&ea. (pour les fichiers BASHRC venant de Linux) et ne fait rien.
:p.:hp7.Exemple:ehp7.
:xmp.
complete -d cd
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_COMPGEN.compgen:elink., :link reftype=hd refid=B_COMPOPT.compopt:elink..
:h3 res=1017 id=B_COMPOPT.compopt
:i1.compopt (Bash)
:p.:hp2.compopt:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
compopt ...
:exmp.
:p.:hp7.Description:ehp7.
:p.Options de compl&ea.tion. Accept&ea. et sans effet.
:p.:hp7.Exemple:ehp7.
:xmp.
compopt -o nospace
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_COMPLETE.complete:elink..
:h3 res=1018 id=B_CONTINUE.continue
:i1.continue (Bash)
:p.:hp2.continue:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
continue [n]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.n:ehp2.
:pd.reprend la n-i&eg.me boucle englobante (1 par d&ea.faut)
:eparml.
:p.:hp7.Description:ehp7.
:p.Passe au tour suivant de la boucle for, while, until ou select en cours.
:p.:hp7.Exemple:ehp7.
:xmp.
for i in 1 2 3 4; do [ $i = 2 ] &amp.&amp. continue; echo $i; done
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_BREAK.break:elink..
:h3 res=1019 id=B_DECLARE.declare
:i1.declare (Bash)
:p.:hp2.declare:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
declare [-aAilnrux] [-p] [-f] [-g]
    [nom[=valeur] ...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-a:ehp2.
:pd.tableau index&ea.
:pt.:hp2.-A:ehp2.
:pd.tableau associatif
:pt.:hp2.-i:ehp2.
:pd.entier &colon. les affectations sont &ea.valu&ea.es comme $((...))
:pt.:hp2.-l, -u:ehp2.
:pd.la valeur est convertie en minuscules, en majuscules
:pt.:hp2.-n:ehp2.
:pd.r&ea.f&ea.rence &ag. une autre variable (nameref)
:pt.:hp2.-r:ehp2.
:pd.lecture seule
:pt.:hp2.-x:ehp2.
:pd.export&ea.e
:pt.:hp2.+lettre:ehp2.
:pd.retire l'attribut
:pt.:hp2.-p:ehp2.
:pd.affiche les d&ea.clarations
:pt.:hp2.-f, -F:ehp2.
:pd.fonctions (noms et d&ea.finitions)
:pt.:hp2.-g:ehp2.
:pd.variable globale m&ec.me dans une fonction
:eparml.
:p.:hp7.Description:ehp7.
:p.D&ea.clare des variables et leurs attributs (dans une fonction, elles sont locales sauf avec -g). Sans nom, affiche les variables ayant ces attributs.
:p.:hp7.Exemple:ehp7.
:xmp.
declare -i n=5+3; echo $n
declare -A age=([marie]=30 [paul]=25)
declare -u NOM=dupont; echo $NOM
declare -p age
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_TYPESET.typeset:elink., :link reftype=hd refid=B_LOCAL.local:elink., :link reftype=hd refid=B_EXPORT.export:elink., :link reftype=hd refid=B_READONLY.readonly:elink..
:h3 res=1020 id=B_DIRS.dirs
:i1.dirs (Bash)
:p.:hp2.dirs:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
dirs
:exmp.
:p.:hp7.Description:ehp7.
:p.Affiche la pile des r&ea.pertoires (le r&ea.pertoire courant en premier).
:p.:hp7.Exemple:ehp7.
:xmp.
dirs
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_PUSHD.pushd:elink., :link reftype=hd refid=B_POPD.popd:elink..
:h3 res=1021 id=B_DISOWN.disown
:i1.disown (Bash)
:p.:hp2.disown:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
disown [travail]
:exmp.
:p.:hp7.Description:ehp7.
:p.D&ea.tache un travail de l'interpr&ea.teur. Accept&ea. et sans effet &colon. les travaux en arri&eg.re-plan continuent de toute fa&cc.on apr&eg.s la fin de BASH.
:p.:hp7.Exemple:ehp7.
:xmp.
disown %1
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_JOBS.jobs:elink..
:h3 res=1022 id=B_ECHO.echo
:i1.echo (Bash)
:p.:hp2.echo:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
echo [-neE] [arguments]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-n:ehp2.
:pd.sans fin de ligne
:pt.:hp2.-e:ehp2.
:pd.interpr&eg.te les s&ea.quences \n \t \r \a \b \f \v \e \c \\ \0nnn \xHH
:pt.:hp2.-E:ehp2.
:pd.n'interpr&eg.te pas les s&ea.quences (par d&ea.faut)
:eparml.
:p.:hp7.Description:ehp7.
:p.&Ea.crit les arguments s&ea.par&ea.s par une espace, suivis d'une fin de ligne, sur la sortie standard. \c (avec -e) arr&ec.te la sortie &ag. cet endroit.
:p.:hp7.Exemple:ehp7.
:xmp.
echo Bonjour $USER
echo -n "Nom &colon. "
echo -e "colonne1\tcolonne2"
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_PRINTF.printf:elink., :link reftype=hd refid=B_READ.read:elink..
:h3 res=1023 id=B_ENABLE.enable
:i1.enable (Bash)
:p.:hp2.enable:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
enable [-a] [-n] [nom ...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.nom:ehp2.
:pd.remet la commande Linux int&ea.gr&ea.e
:pt.:hp2.-n nom:ehp2.
:pd.retire la commande Linux int&ea.gr&ea.e &colon. le programme de PATH du m&ec.me nom est lanc&ea. &ag. sa place
:pt.:hp2.-a:ehp2.
:pd.liste aussi les commandes retir&ea.es
:eparml.
:p.:hp7.Description:ehp7.
:p.Active ou retire les commandes Linux int&ea.gr&ea.es (format, sort, find, more, tree... ont un homonyme sous OS/2). Sans nom, liste les commandes internes et les commandes int&ea.gr&ea.es actives.
:p.:hp7.Exemple:ehp7.
:xmp.
enable -n sort
sort < LISTE.TXT
enable sort
enable -a
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_BUILTIN.builtin:elink., :link reftype=hd refid=B_HELP.help:elink., :link reftype=hd refid=B_TYPE.type:elink..
:h3 res=1024 id=B_EVAL.eval
:i1.eval (Bash)
:p.:hp2.eval:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
eval [arguments]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.arguments:ehp2.
:pd.texte r&ea.uni (s&ea.par&ea. par des espaces) puis lu comme une commande
:eparml.
:p.:hp7.Description:ehp7.
:p.R&ea.unit les arguments en une ligne et l'ex&ea.cute comme une commande de bash, apr&eg.s un second d&ea.veloppement. Le code de retour est celui de la commande.
:p.:hp7.Exemple:ehp7.
:xmp.
cmd="ls -l"; eval $cmd
n=X; eval "$n=5"; echo $X
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_EXEC.exec:elink., :link reftype=hd refid=B_SOURCE.source:elink..
:h3 res=1025 id=B_EXEC.exec
:i1.exec (Bash)
:p.:hp2.exec:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
exec [commande [arguments]] [redirections]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.commande:ehp2.
:pd.programme qui remplace l'interpr&ea.teur
:pt.:hp2.redirections:ehp2.
:pd.sans commande &colon. changent les descripteurs de l'interpr&ea.teur lui-m&ec.me (exec 3>FICHIER, exec 2>ERREURS.TXT)
:eparml.
:p.:hp7.Description:ehp7.
:p.Sans commande, applique les redirections &ag. l'interpr&ea.teur courant (elles restent actives pour la suite). Avec une commande, l'ex&ea.cute puis termine BASH avec son code de retour (OS2-Zero n'a pas d'appel exec &colon. le programme est lanc&ea., puis BASH se termine).
:p.:hp7.Exemple:ehp7.
:xmp.
exec 3> JOURNAL.TXT; echo "debut" >&amp.3
exec 2> ERREURS.TXT
exec CMD.EXE
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_EVAL.eval:elink., :link reftype=hd refid=B_EXIT.exit:elink..
:h3 res=1026 id=B_EXIT.exit
:i1.exit (Bash)
:p.:hp2.exit:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
exit [n]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.n:ehp2.
:pd.code de retour (0 &ag. 255) ; par d&ea.faut celui de la derni&eg.re commande
:eparml.
:p.:hp7.Description:ehp7.
:p.Termine l'interpr&ea.teur (ou le sous-interpr&ea.teur ( ... ) / $( ... )) avec le code n. Le pi&eg.ge EXIT est ex&ea.cut&ea. avant. Dans une session interactive, la fen&ec.tre ou la session plein &ea.cran se ferme.
:p.:hp7.Exemple:ehp7.
:xmp.
exit
exit 2
[ -f CONFIG.SYS ] || exit 1
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_LOGOUT.logout:elink., :link reftype=hd refid=B_RETURN.return:elink., :link reftype=hd refid=B_TRAP.trap:elink..
:h3 res=1027 id=B_EXPORT.export
:i1.export (Bash)
:p.:hp2.export:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
export [-p] [-n] [nom[=valeur] ...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.nom=valeur:ehp2.
:pd.donne la valeur et marque la variable pour l'environnement des programmes lanc&ea.s
:pt.:hp2.-p:ehp2.
:pd.liste les variables export&ea.es
:pt.:hp2.-n:ehp2.
:pd.retire la marque d'exportation
:eparml.
:p.:hp7.Description:ehp7.
:p.Marque des variables pour qu'elles soient transmises aux programmes lanc&ea.s par BASH. Elles sont &ea.crites dans l'environnement du syst&eg.me juste avant le lancement d'un programme (en majuscules) et retir&ea.es quand BASH se termine.
:p.:hp7.Exemple:ehp7.
:xmp.
export LANGUAGE=EN
export PATH="$PATH;C&colon.\OUTILS"
export -p
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_DECLARE.declare:elink., :link reftype=hd refid=B_UNSET.unset:elink., :link reftype=hd refid=B_READONLY.readonly:elink., :link reftype=hd refid=B_ENV.env:elink..
:h3 res=1028 id=B_FALSE.false
:i1.false (Bash)
:p.:hp2.false:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
false
:exmp.
:p.:hp7.Description:ehp7.
:p.Ne fait rien et rend 1 (&ea.chec).
:p.:hp7.Exemple:ehp7.
:xmp.
false || echo "echec"
until false; do read l || break; done
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_TRUE.true:elink., :link reftype=hd refid=B_COLON.&colon.:elink..
:h3 res=1029 id=B_FG.fg
:i1.fg (Bash)
:p.:hp2.fg:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
fg [travail]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.travail:ehp2.
:pd.%n &colon. num&ea.ro de travail ; sans argument, le dernier
:eparml.
:p.:hp7.Description:ehp7.
:p.Ram&eg.ne un travail lanc&ea. en arri&eg.re-plan (&amp.) au premier plan &colon. BASH attend sa fin et prend son code de retour.
:p.:hp7.Exemple:ehp7.
:xmp.
NOTEPAD.EXE &amp.
fg %1
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_BG.bg:elink., :link reftype=hd refid=B_JOBS.jobs:elink., :link reftype=hd refid=B_WAIT.wait:elink..
:h3 res=1030 id=B_GETOPTS.getopts
:i1.getopts (Bash)
:p.:hp2.getopts:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
getopts options nom [arguments]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.options:ehp2.
:pd.lettres des options reconnues ; une lettre suivie de &colon. attend une valeur ; &colon. en t&ec.te = mode silencieux
:pt.:hp2.nom:ehp2.
:pd.variable qui re&cc.oit la lettre de l'option (? si inconnue)
:pt.:hp2.arguments:ehp2.
:pd.&ag. analyser ; par d&ea.faut les param&eg.tres positionnels
:eparml.
:p.:hp7.Description:ehp7.
:p.Analyse les options d'un script ou d'une fonction, une par appel &colon. la lettre va dans nom, la valeur dans OPTARG, l'indice du prochain argument dans OPTIND. Rend 1 quand il n'y a plus d'option.
:p.:hp7.Exemple:ehp7.
:xmp.
while getopts "vo&colon." opt; do
  case $opt in v) V=1;; o) SORTIE=$OPTARG;; esac
done; shift $((OPTIND-1))
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_SHIFT.shift:elink., :link reftype=hd refid=B_GETOPT.getopt:elink., :link reftype=hd refid=B_SET.set:elink..
:h3 res=1031 id=B_HASH.hash
:i1.hash (Bash)
:p.:hp2.hash:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
hash
:exmp.
:p.:hp7.Description:ehp7.
:p.M&ea.moire des chemins des programmes. BASH pour OS2-Zero cherche toujours dans PATH &colon. hash est accept&ea. et ne fait rien.
:p.:hp7.Exemple:ehp7.
:xmp.
hash
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_TYPE.type:elink., :link reftype=hd refid=B_WHICH.which:elink..
:h3 res=1032 id=B_HELP.help
:i1.help (Bash)
:p.:hp2.help:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
help [commande ...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.commande:ehp2.
:pd.nom ou motif (*, ?) d'une commande interne ou int&ea.gr&ea.e
:eparml.
:p.:hp7.Description:ehp7.
:p.Sans argument, liste les commandes internes puis les commandes Linux int&ea.gr&ea.es. Avec un nom, affiche la syntaxe d'une commande interne ou le r&oc.le d'une commande Linux int&ea.gr&ea.e (l'aide compl&eg.te de celle-ci s'obtient par nom --help).
:p.:hp7.Exemple:ehp7.
:xmp.
help
help read
help "ls*"
grep --help
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_ENABLE.enable:elink., :link reftype=hd refid=B_TYPE.type:elink..
:h3 res=1033 id=B_HISTORY.history
:i1.history (Bash)
:p.:hp2.history:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
history [n]
history -c
history -d n
history -w
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.n:ehp2.
:pd.affiche les n derni&eg.res lignes
:pt.:hp2.-c:ehp2.
:pd.vide l'historique
:pt.:hp2.-d n:ehp2.
:pd.retire la ligne n
:pt.:hp2.-w:ehp2.
:pd.&ea.crit l'historique dans le fichier (HISTFILE, sinon BASHHIST.TXT de HOME)
:eparml.
:p.:hp7.Description:ehp7.
:p.Affiche l'historique des commandes, num&ea.rot&ea.es. Les fl&eg.ches haut et bas (ou Ctrl+P et Ctrl+N) le parcourent dans l'&ea.diteur de ligne. L'expansion d'historique (!! et !n) n'est pas prise en charge.
:p.:hp7.Exemple:ehp7.
:xmp.
history
history 10
history -c
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_SET.set:elink..
:h3 res=1034 id=B_JOBS.jobs
:i1.jobs (Bash)
:p.:hp2.jobs:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
jobs
:exmp.
:p.:hp7.Description:ehp7.
:p.Liste les travaux lanc&ea.s en arri&eg.re-plan (&amp.) avec leur num&ea.ro, leur &ea.tat (En cours, Fini) et leur commande.
:p.:hp7.Exemple:ehp7.
:xmp.
WGET.EXE http&colon.//10.0.2.2/x.zip &amp.
jobs
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_FG.fg:elink., :link reftype=hd refid=B_BG.bg:elink., :link reftype=hd refid=B_WAIT.wait:elink., :link reftype=hd refid=B_KILL.kill:elink., :link reftype=hd refid=B_DISOWN.disown:elink..
:h3 res=1035 id=B_KILL.kill
:i1.kill (Bash)
:p.:hp2.kill:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
kill [-s signal | -signal] pid | %travail ...
kill -l
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.pid:ehp2.
:pd.num&ea.ro du processus ($! pour le dernier lanc&ea. en arri&eg.re-plan)
:pt.:hp2.%travail:ehp2.
:pd.num&ea.ro de travail donn&ea. par jobs
:pt.:hp2.-s signal, -signal:ehp2.
:pd.nom (TERM, KILL, INT...) ou num&ea.ro du signal
:pt.:hp2.-l:ehp2.
:pd.liste des signaux
:eparml.
:p.:hp7.Description:ehp7.
:p.Termine un processus. OS2-Zero n'a pas de signaux &colon. le programme est arr&ec.t&ea. (KrnTaskCtl 5) quel que soit le signal ; kill -SIG $$ d&ea.clenche le pi&eg.ge trap de ce signal dans BASH.
:p.:hp7.Exemple:ehp7.
:xmp.
kill %1
kill -9 $!
kill -l
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_JOBS.jobs:elink., :link reftype=hd refid=B_TRAP.trap:elink., :link reftype=hd refid=B_WAIT.wait:elink..
:h3 res=1036 id=B_LET.let
:i1.let (Bash)
:p.:hp2.let:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
let expression ...
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.expression:ehp2.
:pd.expression arithm&ea.tique (+ - * / % ** << >> &amp. | ^ ~ ! &amp.&amp. || ?&colon. = += ++ --...)
:eparml.
:p.:hp7.Description:ehp7.
:p.&Ea.value chaque expression arithm&ea.tique (entiers). Rend 0 si la derni&eg.re vaut autre chose que 0, sinon 1. &Ea.quivaut &ag. (( expression )).
:p.:hp7.Exemple:ehp7.
:xmp.
let i=i+1
let "x = 2 ** 10"; echo $x
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_DECLARE.declare:elink., :link reftype=hd refid=B_EXPR.expr:elink., :link reftype=hd refid=B_BC.bc:elink..
:h3 res=1037 id=B_LOCAL.local
:i1.local (Bash)
:p.:hp2.local:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
local [nom[=valeur] ...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.nom=valeur:ehp2.
:pd.variable locale &ag. la fonction
:eparml.
:p.:hp7.Description:ehp7.
:p.D&ea.clare des variables locales dans une fonction &colon. elles masquent les variables de m&ec.me nom jusqu'&ag. la fin de la fonction. Accepte les m&ec.mes options que declare (-a, -A, -i...).
:p.:hp7.Exemple:ehp7.
:xmp.
f() { local i=0 tmp; ... }
f() { local -a t=(a b c); echo ${#t[@]}; }
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_DECLARE.declare:elink., :link reftype=hd refid=B_TYPESET.typeset:elink., :link reftype=hd refid=B_RETURN.return:elink..
:h3 res=1038 id=B_LOGOUT.logout
:i1.logout (Bash)
:p.:hp2.logout:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
logout [n]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.n:ehp2.
:pd.code de retour
:eparml.
:p.:hp7.Description:ehp7.
:p.Termine l'interpr&ea.teur de connexion, comme exit.
:p.:hp7.Exemple:ehp7.
:xmp.
logout
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_EXIT.exit:elink..
:h3 res=1039 id=B_MAPFILE.mapfile
:i1.mapfile (Bash)
:p.:hp2.mapfile:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
mapfile [-t] [-n n] [-O origine] [-s n] [-d c]
    [-u fd] [tableau]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-t:ehp2.
:pd.retire la fin de ligne de chaque &ea.l&ea.ment
:pt.:hp2.-n n:ehp2.
:pd.lit au plus n lignes
:pt.:hp2.-O origine:ehp2.
:pd.premier indice rempli (0 par d&ea.faut)
:pt.:hp2.-s n:ehp2.
:pd.saute les n premi&eg.res lignes
:pt.:hp2.-d c:ehp2.
:pd.c termine chaque &ea.l&ea.ment au lieu de la fin de ligne
:pt.:hp2.-u fd:ehp2.
:pd.lit le descripteur fd
:pt.:hp2.tableau:ehp2.
:pd.tableau rempli (MAPFILE par d&ea.faut)
:eparml.
:p.:hp7.Description:ehp7.
:p.Lit les lignes de l'entr&ea.e standard dans un tableau index&ea., une ligne par &ea.l&ea.ment.
:p.:hp7.Exemple:ehp7.
:xmp.
mapfile -t lignes < C&colon./CONFIG.SYS; echo ${#lignes[@]}
ls | mapfile -t noms
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_READARRAY.readarray:elink., :link reftype=hd refid=B_READ.read:elink..
:h3 res=1040 id=B_POPD.popd
:i1.popd (Bash)
:p.:hp2.popd:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
popd
:exmp.
:p.:hp7.Description:ehp7.
:p.Retire le r&ea.pertoire du sommet de la pile et y retourne ; affiche la pile.
:p.:hp7.Exemple:ehp7.
:xmp.
pushd C&colon./TEMP; ...; popd
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_PUSHD.pushd:elink., :link reftype=hd refid=B_DIRS.dirs:elink..
:h3 res=1041 id=B_PRINTF.printf
:i1.printf (Bash)
:p.:hp2.printf:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
printf [-v var] format [arguments]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.format:ehp2.
:pd.texte avec %s %d %i %u %x %X %o %c %f %e %g %b %q %% (largeur, pr&ea.cision, -, 0, +) et \n \t...
:pt.:hp2.-v var:ehp2.
:pd.range le r&ea.sultat dans la variable au lieu de l'&ea.crire
:pt.:hp2.arguments:ehp2.
:pd.valeurs ; le format est repris tant qu'il en reste
:eparml.
:p.:hp7.Description:ehp7.
:p.&Ea.crit les arguments mis en forme selon le format, comme printf du langage C. Pas de fin de ligne automatique.
:p.:hp7.Exemple:ehp7.
:xmp.
printf "%-10s %5d\n" Total 42
printf -v x "%04d" 7; echo $x
printf "%s\n" *.TXT
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_ECHO.echo:elink., :link reftype=hd refid=B_FORMAT.format:elink..
:h3 res=1042 id=B_PUSHD.pushd
:i1.pushd (Bash)
:p.:hp2.pushd:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
pushd [r&ea.pertoire]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.r&ea.pertoire:ehp2.
:pd.nouveau r&ea.pertoire courant ; l'ancien est empil&ea.
:eparml.
:p.:hp7.Description:ehp7.
:p.Empile le r&ea.pertoire courant puis change de r&ea.pertoire ; affiche la pile. Sans argument, &ea.change le r&ea.pertoire courant et le sommet de la pile. La pile garde 32 r&ea.pertoires.
:p.:hp7.Exemple:ehp7.
:xmp.
pushd C&colon./MATH
popd
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_POPD.popd:elink., :link reftype=hd refid=B_DIRS.dirs:elink., :link reftype=hd refid=B_CD.cd:elink..
:h3 res=1043 id=B_PWD.pwd
:i1.pwd (Bash)
:p.:hp2.pwd:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
pwd
:exmp.
:p.:hp7.Description:ehp7.
:p.Affiche le r&ea.pertoire courant, &ag. la mani&eg.re d'OS/2 (C&colon.\PASCAL).
:p.:hp7.Exemple:ehp7.
:xmp.
pwd
ICI=$(pwd)
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_CD.cd:elink., :link reftype=hd refid=B_DIRS.dirs:elink..
:h3 res=1044 id=B_READ.read
:i1.read (Bash)
:p.:hp2.read:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
read [-r] [-s] [-p invite] [-n n] [-N n] [-d
    c] [-t s] [-u fd] [-a tableau] [nom ...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-r:ehp2.
:pd.la barre oblique inverse n'&ea.chappe rien
:pt.:hp2.-p invite:ehp2.
:pd.affiche l'invite avant de lire
:pt.:hp2.-s:ehp2.
:pd.ne montre pas les caract&eg.res tap&ea.s (mot de passe)
:pt.:hp2.-n n:ehp2.
:pd.lit au plus n caract&eg.res
:pt.:hp2.-N n:ehp2.
:pd.lit exactement n caract&eg.res
:pt.:hp2.-d c:ehp2.
:pd.le caract&eg.re c termine la lecture au lieu de la fin de ligne
:pt.:hp2.-t s:ehp2.
:pd.d&ea.lai &colon. -t 0 rend 1 tout de suite si la lecture se fait au clavier ; un autre d&ea.lai est accept&ea. sans effet
:pt.:hp2.-u fd:ehp2.
:pd.lit le descripteur fd
:pt.:hp2.-a tableau:ehp2.
:pd.range les mots dans un tableau index&ea.
:pt.:hp2.-e:ehp2.
:pd.accept&ea. (l'&ea.diteur de ligne est toujours actif)
:pt.:hp2.nom ...:ehp2.
:pd.variables qui re&cc.oivent les mots (le dernier re&cc.oit le reste) ; REPLY sans nom
:eparml.
:p.:hp7.Description:ehp7.
:p.Lit une ligne de l'entr&ea.e standard et la d&ea.coupe en mots selon IFS. Rend 1 &ag. la fin du fichier.
:p.:hp7.Exemple:ehp7.
:xmp.
read -p "Votre nom &colon. " nom
while read -r ligne; do echo "$ligne"; done < FICHIER.TXT
IFS=, read a b c <<< "1,2,3"
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_MAPFILE.mapfile:elink., :link reftype=hd refid=B_READARRAY.readarray:elink., :link reftype=hd refid=B_ECHO.echo:elink., :link reftype=hd refid=B_PRINTF.printf:elink..
:h3 res=1045 id=B_READARRAY.readarray
:i1.readarray (Bash)
:p.:hp2.readarray:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
readarray [-t] [-n n] [-O origine] [-s n] [-d
    c] [tableau]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.options:ehp2.
:pd.celles de mapfile
:eparml.
:p.:hp7.Description:ehp7.
:p.Synonyme de mapfile.
:p.:hp7.Exemple:ehp7.
:xmp.
readarray -t t < LISTE.TXT
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_MAPFILE.mapfile:elink., :link reftype=hd refid=B_READ.read:elink..
:h3 res=1046 id=B_READONLY.readonly
:i1.readonly (Bash)
:p.:hp2.readonly:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
readonly [nom[=valeur] ...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.nom=valeur:ehp2.
:pd.variable qui ne pourra plus &ec.tre chang&ea.e ni supprim&ea.e
:eparml.
:p.:hp7.Description:ehp7.
:p.Rend des variables non modifiables. Sans argument, affiche la liste des variables en lecture seule.
:p.:hp7.Exemple:ehp7.
:xmp.
readonly PI=3.14159
readonly
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_DECLARE.declare:elink., :link reftype=hd refid=B_EXPORT.export:elink., :link reftype=hd refid=B_UNSET.unset:elink..
:h3 res=1047 id=B_RETURN.return
:i1.return (Bash)
:p.:hp2.return:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
return [n]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.n:ehp2.
:pd.code de retour ; par d&ea.faut celui de la derni&eg.re commande
:eparml.
:p.:hp7.Description:ehp7.
:p.Termine la fonction en cours (ou le script lu par . ou source) avec le code n. Hors d'une fonction et d'un script, return est une erreur.
:p.:hp7.Exemple:ehp7.
:xmp.
estpair() { return $(( $1 % 2 )); }
estpair 4 &amp.&amp. echo pair
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_EXIT.exit:elink., :link reftype=hd refid=B_LOCAL.local:elink..
:h3 res=1048 id=B_SET.set
:i1.set (Bash)
:p.:hp2.set:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
set [-euxvnfaC] [+euxvnfaC] [-o option] [--]
    [arguments]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-e:ehp2.
:pd.quitte &ag. la premi&eg.re commande en &ea.chec (errexit)
:pt.:hp2.-u:ehp2.
:pd.une variable non d&ea.finie est une erreur (nounset)
:pt.:hp2.-x:ehp2.
:pd.affiche chaque commande avant de l'ex&ea.cuter (xtrace)
:pt.:hp2.-v:ehp2.
:pd.affiche les lignes lues (verbose)
:pt.:hp2.-n:ehp2.
:pd.lit sans ex&ea.cuter (noexec)
:pt.:hp2.-f:ehp2.
:pd.pas de jokers (noglob)
:pt.:hp2.-a:ehp2.
:pd.exporte toute variable affect&ea.e (allexport)
:pt.:hp2.-C:ehp2.
:pd.> n'&ea.crase pas un fichier existant (noclobber)
:pt.:hp2.-o option:ehp2.
:pd.errexit, nounset, xtrace, verbose, noexec, noglob, noclobber, allexport ou pipefail ; set -o seul liste leur &ea.tat
:pt.:hp2.+lettre:ehp2.
:pd.d&ea.sactive l'option
:pt.:hp2.-- arguments:ehp2.
:pd.remplace les param&eg.tres positionnels $1, $2...
:eparml.
:p.:hp7.Description:ehp7.
:p.Change les options de l'interpr&ea.teur ou les param&eg.tres positionnels. Sans argument, affiche les variables.
:p.:hp7.Exemple:ehp7.
:xmp.
set -e
set -o pipefail
set -- a b c; echo $2
set -x; ls; set +x
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_SHOPT.shopt:elink., :link reftype=hd refid=B_SHIFT.shift:elink., :link reftype=hd refid=B_DECLARE.declare:elink..
:h3 res=1049 id=B_SHIFT.shift
:i1.shift (Bash)
:p.:hp2.shift:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
shift [n]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.n:ehp2.
:pd.nombre de positions (1 par d&ea.faut)
:eparml.
:p.:hp7.Description:ehp7.
:p.D&ea.cale les param&eg.tres positionnels &colon. $2 devient $1, etc. $# diminue de n. Rend 1 si n d&ea.passe $#.
:p.:hp7.Exemple:ehp7.
:xmp.
while [ $# -gt 0 ]; do echo "$1"; shift; done
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_SET.set:elink., :link reftype=hd refid=B_GETOPTS.getopts:elink..
:h3 res=1050 id=B_SHOPT.shopt
:i1.shopt (Bash)
:p.:hp2.shopt:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
shopt [-su] [option ...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-s:ehp2.
:pd.active les options
:pt.:hp2.-u:ehp2.
:pd.d&ea.sactive les options
:pt.:hp2.option:ehp2.
:pd.extglob, nullglob, dotglob, nocasematch, failglob, globstar
:eparml.
:p.:hp7.Description:ehp7.
:p.Options de bash. extglob &colon. motifs ?(...) *(...) +(...) @(...) !(...) ; nullglob &colon. un joker sans correspondance dispara&ic.t ; dotglob &colon. les jokers trouvent aussi les noms commen&cc.ant par un point ; nocasematch &colon. case et [[ == ]] ignorent la casse ; failglob &colon. un joker sans correspondance est une erreur ; globstar &colon. ** parcourt les sous-r&ea.pertoires. Sans option, affiche leur &ea.tat.
:p.:hp7.Exemple:ehp7.
:xmp.
shopt -s nullglob
shopt -s globstar; ls **/*.PAS
shopt
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_SET.set:elink..
:h3 res=1051 id=B_SOURCE.source
:i1.source (Bash)
:p.:hp2.source:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
source fichier [arguments]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.fichier:ehp2.
:pd.script &ag. lire dans l'interpr&ea.teur courant
:pt.:hp2.arguments:ehp2.
:pd.param&eg.tres positionnels pendant la lecture
:eparml.
:p.:hp7.Description:ehp7.
:p.Synonyme de la commande . (point) &colon. ex&ea.cute le fichier dans l'interpr&ea.teur courant. Sert &ag. recharger BASHRC.SH ou &ag. charger une biblioth&eg.que de fonctions.
:p.:hp7.Exemple:ehp7.
:xmp.
source C&colon./BASHRC.SH
source OUTILS.SH; mafonction
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_DOT..:elink., :link reftype=hd refid=B_EXEC.exec:elink..
:h3 res=1052 id=B_TEST.test
:i1.test (Bash)
:p.:hp2.test:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
test expression
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-e -f -d -s -r -w -x -L -h -b -c -p -u -g -k -O -G fichier:ehp2.
:pd.le fichier existe, est un fichier, un r&ea.pertoire, n'est pas vide, est lisible, modifiable, ex&ea.cutable...
:pt.:hp2.-z cha&ic.ne, -n cha&ic.ne:ehp2.
:pd.cha&ic.ne vide, non vide
:pt.:hp2.-t fd:ehp2.
:pd.le descripteur est un terminal
:pt.:hp2.c1 = c2, c1 != c2, c1 < c2, c1 > c2:ehp2.
:pd.comparaison de cha&ic.nes
:pt.:hp2.n1 -eq -ne -lt -le -gt -ge n2:ehp2.
:pd.comparaison de nombres
:pt.:hp2.f1 -nt -ot -ef f2:ehp2.
:pd.plus r&ea.cent, plus ancien, m&ec.me fichier
:pt.:hp2.! expr, expr -a expr, expr -o expr, ( expr ):ehp2.
:pd.n&ea.gation, et, ou, groupement
:eparml.
:p.:hp7.Description:ehp7.
:p.&Ea.value une expression conditionnelle et rend 0 (vrai) ou 1 (faux). Voir aussi la forme [ expression ] et le mot r&ea.serv&ea. [[ ... ]] (motifs, =~).
:p.:hp7.Exemple:ehp7.
:xmp.
test -f C&colon./CONFIG.SYS &amp.&amp. echo present
test "$a" = "$b"
test $n -gt 10
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_LBRK.[:elink., :link reftype=hd refid=B_LET.let:elink..
:h3 res=1053 id=B_TIMES.times
:i1.times (Bash)
:p.:hp2.times:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
times
:exmp.
:p.:hp7.Description:ehp7.
:p.Affiche les temps utilisateur et syst&eg.me de l'interpr&ea.teur et de ses fils. OS2-Zero ne mesure pas ces temps &colon. times affiche toujours 0m0.00s.
:p.:hp7.Exemple:ehp7.
:xmp.
times
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_ULIMIT.ulimit:elink..
:h3 res=1054 id=B_TRAP.trap
:i1.trap (Bash)
:p.:hp2.trap:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
trap [commande] signal ...
trap - signal ...
trap
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.commande:ehp2.
:pd.texte ex&ea.cut&ea. quand le signal ou l'&ea.v&ea.nement arrive ; '' l'ignore
:pt.:hp2.-:ehp2.
:pd.r&ea.tablit le comportement par d&ea.faut
:pt.:hp2.signal:ehp2.
:pd.EXIT (0), ERR, DEBUG, RETURN, ou nom de signal (INT, TERM, HUP...)
:eparml.
:p.:hp7.Description:ehp7.
:p.Installe un pi&eg.ge. EXIT (fin de l'interpr&ea.teur), ERR (commande en &ea.chec), DEBUG (avant chaque commande) et RETURN (fin d'une fonction) fonctionnent ; les autres signaux ne sont d&ea.clench&ea.s que par kill -SIG $$, OS2-Zero n'envoyant pas de signaux. Sans argument, liste les pi&eg.ges.
:p.:hp7.Exemple:ehp7.
:xmp.
trap 'rm -f $TMPF' EXIT
trap 'echo erreur ligne $LINENO' ERR
trap - EXIT
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_KILL.kill:elink., :link reftype=hd refid=B_SET.set:elink., :link reftype=hd refid=B_EXIT.exit:elink..
:h3 res=1055 id=B_TRUE.true
:i1.true (Bash)
:p.:hp2.true:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
true
:exmp.
:p.:hp7.Description:ehp7.
:p.Ne fait rien et rend 0 (succ&eg.s).
:p.:hp7.Exemple:ehp7.
:xmp.
while true; do read l || break; done
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_FALSE.false:elink., :link reftype=hd refid=B_COLON.&colon.:elink..
:h3 res=1056 id=B_TYPE.type
:i1.type (Bash)
:p.:hp2.type:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
type nom ...
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.nom:ehp2.
:pd.commande &ag. d&ea.crire
:eparml.
:p.:hp7.Description:ehp7.
:p.Indique comment chaque nom serait interpr&ea.t&ea. &colon. alias, fonction, commande interne (y compris les commandes Linux int&ea.gr&ea.es) ou programme trouv&ea. dans PATH (avec son chemin). Rend 1 si un nom est introuvable.
:p.:hp7.Exemple:ehp7.
:xmp.
type ls cd ll
type CMD
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_COMMAND.command:elink., :link reftype=hd refid=B_WHICH.which:elink., :link reftype=hd refid=B_ALIAS.alias:elink..
:h3 res=1057 id=B_TYPESET.typeset
:i1.typeset (Bash)
:p.:hp2.typeset:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
typeset [-aAilnrux] [nom[=valeur] ...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.options:ehp2.
:pd.celles de declare
:eparml.
:p.:hp7.Description:ehp7.
:p.Synonyme de declare (nom venant du KornShell).
:p.:hp7.Exemple:ehp7.
:xmp.
typeset -i compteur=0
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_DECLARE.declare:elink., :link reftype=hd refid=B_LOCAL.local:elink..
:h3 res=1058 id=B_ULIMIT.ulimit
:i1.ulimit (Bash)
:p.:hp2.ulimit:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ulimit
:exmp.
:p.:hp7.Description:ehp7.
:p.Limites de ressources des processus. OS2-Zero n'en a pas &colon. ulimit affiche toujours unlimited.
:p.:hp7.Exemple:ehp7.
:xmp.
ulimit
:exmp.
:h3 res=1059 id=B_UMASK.umask
:i1.umask (Bash)
:p.:hp2.umask:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
umask [nnn]
umask -S
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.nnn:ehp2.
:pd.nouveau masque en octal
:pt.:hp2.-S:ehp2.
:pd.affiche les droits laiss&ea.s par le masque, sous forme symbolique (umask 022 &colon. u=rwx,g=rx,o=rx ; umask 012 &colon. u=rwx,g=rw,o=rx)
:eparml.
:p.:hp7.Description:ehp7.
:p.Affiche ou change le masque des droits des fichiers cr&ea.&ea.s. Le masque est gard&ea. par BASH (OS/2 n'a pas de droits Unix) et sert aux commandes qui en tiennent compte (mkdir, touch...).
:p.:hp7.Exemple:ehp7.
:xmp.
umask
umask 022
umask -S
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_CHMOD.chmod:elink..
:h3 res=1060 id=B_UNALIAS.unalias
:i1.unalias (Bash)
:p.:hp2.unalias:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
unalias [-a] nom ...
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.nom:ehp2.
:pd.alias &ag. retirer
:pt.:hp2.-a:ehp2.
:pd.retire tous les alias
:eparml.
:p.:hp7.Description:ehp7.
:p.Supprime des alias.
:p.:hp7.Exemple:ehp7.
:xmp.
unalias ll
unalias -a
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_ALIAS.alias:elink..
:h3 res=1061 id=B_UNSET.unset
:i1.unset (Bash)
:p.:hp2.unset:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
unset [-fv] nom ...
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-v:ehp2.
:pd.nom est une variable (par d&ea.faut)
:pt.:hp2.-f:ehp2.
:pd.nom est une fonction
:pt.:hp2.nom[indice]:ehp2.
:pd.retire un &ea.l&ea.ment d'un tableau
:eparml.
:p.:hp7.Description:ehp7.
:p.Supprime des variables ou des fonctions. Une variable export&ea.e est aussi retir&ea.e de l'environnement des programmes lanc&ea.s ensuite.
:p.:hp7.Exemple:ehp7.
:xmp.
unset TMPF
unset -f mafonction
unset t[2]
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_EXPORT.export:elink., :link reftype=hd refid=B_DECLARE.declare:elink., :link reftype=hd refid=B_READONLY.readonly:elink..
:h3 res=1062 id=B_WAIT.wait
:i1.wait (Bash)
:p.:hp2.wait:ehp2. (commande interne de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
wait [travail ...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.travail:ehp2.
:pd.%n ou num&ea.ro de processus ; sans argument, tous les travaux en arri&eg.re-plan
:eparml.
:p.:hp7.Description:ehp7.
:p.Attend la fin de travaux lanc&ea.s en arri&eg.re-plan ; le code de retour est celui du dernier attendu.
:p.:hp7.Exemple:ehp7.
:xmp.
UNZIP.EXE A.ZIP &amp. UNZIP.EXE B.ZIP &amp.
wait; echo fini
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_JOBS.jobs:elink., :link reftype=hd refid=B_FG.fg:elink., :link reftype=hd refid=B_KILL.kill:elink..
:h2 res=1063 id=B_LXA.Linux &colon. Texte
:p.Commandes qui lisent du texte (fichiers ou entr&ea.e standard) et &ea.crivent le r&ea.sultat sur la sortie standard &colon. elles s'encha&ic.nent par des tubes (|). Ces commandes sont int&ea.gr&ea.es &ag. BASH.EXE (port&ea.es des programmes de LINUX-0) ; nom --help affiche leur aide.
:ul compact.
:li.:link reftype=hd refid=B_CAT.cat:elink. &colon. afficher et concat&ea.ner des fichiers
:li.:link reftype=hd refid=B_COLUMN.column:elink. &colon. afficher un fichier CSV ou des colonnes en tableau
:li.:link reftype=hd refid=B_COMM.comm:elink. &colon. comparer deux fichiers tri&ea.s ligne par ligne
:li.:link reftype=hd refid=B_CUT.cut:elink. &colon. extraire des colonnes ou des champs de chaque ligne
:li.:link reftype=hd refid=B_EXPAND.expand:elink. &colon. convertir les tabulations en espaces
:li.:link reftype=hd refid=B_EXPR.expr:elink. &colon. &ea.valuer une expression
:li.:link reftype=hd refid=B_FACTOR.factor:elink. &colon. d&ea.composer des nombres en facteurs premiers
:li.:link reftype=hd refid=B_FMT.fmt:elink. &colon. reformater les paragraphes de texte
:li.:link reftype=hd refid=B_FOLD.fold:elink. &colon. couper les lignes trop longues
:li.:link reftype=hd refid=B_HEAD.head:elink. &colon. afficher le d&ea.but d'un fichier
:li.:link reftype=hd refid=B_JOIN.join:elink. &colon. joindre les lignes de deux fichiers sur un champ commun
:li.:link reftype=hd refid=B_NL.nl:elink. &colon. num&ea.roter les lignes
:li.:link reftype=hd refid=B_PASTE.paste:elink. &colon. fusionner les lignes de plusieurs fichiers
:li.:link reftype=hd refid=B_PR.pr:elink. &colon. paginer des fichiers pour l'impression
:li.:link reftype=hd refid=B_REV.rev:elink. &colon. inverser les caract&eg.res de chaque ligne
:li.:link reftype=hd refid=B_SEQ.seq:elink. &colon. afficher une suite de nombres
:li.:link reftype=hd refid=B_SORT.sort:elink. &colon. trier les lignes de texte
:li.:link reftype=hd refid=B_TAC.tac:elink. &colon. afficher un fichier de la derni&eg.re ligne &ag. la premi&eg.re
:li.:link reftype=hd refid=B_TAIL.tail:elink. &colon. afficher la fin d'un fichier
:li.:link reftype=hd refid=B_TEE.tee:elink. &colon. copier l'entr&ea.e vers la sortie et des fichiers
:li.:link reftype=hd refid=B_TR.tr:elink. &colon. remplacer, comprimer ou supprimer des caract&eg.res
:li.:link reftype=hd refid=B_UNEXPAND.unexpand:elink. &colon. convertir des espaces en tabulations
:li.:link reftype=hd refid=B_UNIQ.uniq:elink. &colon. enlever les lignes r&ea.p&ea.t&ea.es cons&ea.cutives
:li.:link reftype=hd refid=B_WC.wc:elink. &colon. compter les lignes, les mots et les octets
:li.:link reftype=hd refid=B_YES.yes:elink. &colon. r&ea.p&ea.ter une ligne (y) jusqu'a Ctrl+C
:eul.
:h3 res=1064 id=B_CAT.cat
:i1.cat (Bash)
:p.:hp2.cat:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
cat [option] [fichier...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.fichier:ehp2.
:pd.Indique le nom du fichier &ag. afficher (- &colon. entr&ea.e standard).
:pt.:hp2.-A:ehp2.
:pd.Equivalent de -vET
:pt.:hp2.-b:ehp2.
:pd.Affiche les num&ea.ros de ligne si la ligne n'est pas vide
:pt.:hp2.-E:ehp2.
:pd.Affiche un caract&eg.re $ &ag. la fin d'une ligne.
:pt.:hp2.-e:ehp2.
:pd.Equivalent de -vE
:pt.:hp2.-n:ehp2.
:pd.Affiche les num&ea.ros de ligne
:pt.:hp2.-s:ehp2.
:pd.Enl&eg.ve les duplications de ligne blanche
:pt.:hp2.-t:ehp2.
:pd.Equivalent de -vT
:pt.:hp2.-T:ehp2.
:pd.Affiche un ^I &ag. la place d'une tabulation.
:pt.:hp2.-v:ehp2.
:pd.Utilise des notations ^ et M- pour les caract&eg.res non imprimable
:pt.:hp2.--c:ehp2.
:pd.Affiche chacune des lignes en cha&ic.ne de caract&eg.res C
:pt.:hp2.--help:ehp2.
:pd.Affiche l'aide de cette commande
:pt.:hp2.--hex:ehp2.
:pd.Affiche chacune des lignes en hexad&ea.cimal
:pt.:hp2.--html:ehp2.
:pd.Affiche chacune des lignes en HTML
:pt.:hp2.--lower:ehp2.
:pd.Met en minuscule chacune des lignes
:pt.:hp2.--number:ehp2.
:pd.Affiche les num&ea.ros de ligne
:pt.:hp2.--number-nonblank:ehp2.
:pd.Affiche les num&ea.ros de ligne si la ligne n'est pas vide
:pt.:hp2.--pascal:ehp2.
:pd.Affiche chacune des lignes en cha&ic.ne de caract&eg.res Pascal
:pt.:hp2.--show-all:ehp2.
:pd.Equivalent de -vET
:pt.:hp2.--show-nonprinting:ehp2.
:pd.Utilise des notations ^ et M- pour les caract&eg.res non imprimable
:pt.:hp2.--show-tabs:ehp2.
:pd.Affiche un ^I &ag. la place d'une tabulation.
:pt.:hp2.--squeeze-blank:ehp2.
:pd.Enl&eg.ve les duplications de ligne blanche
:pt.:hp2.--trim:ehp2.
:pd.Enl&eg.ve les espaces au d&ea.but &ag. la fin de chacun des lignes
:pt.:hp2.--uniq:ehp2.
:pd.Affiche une fois les lignes dupliqu&ea.es
:pt.:hp2.--upper:ehp2.
:pd.Met en majuscule chacune des lignes
:pt.:hp2.--version:ehp2.
:pd.Demande la version de la commande
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'afficher le contenu du fichier.
:p.:hp7.Exemple:ehp7.
:xmp.
cat C&colon./CONFIG.SYS
cat -n LISEZMOI.TXT | more
cat A.TXT B.TXT > AB.TXT
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_TAC.tac:elink., :link reftype=hd refid=B_HEAD.head:elink., :link reftype=hd refid=B_TAIL.tail:elink., :link reftype=hd refid=B_MORE.more:elink., :link reftype=hd refid=B_LESS.less:elink., :link reftype=hd refid=B_LXA.Texte:elink..
:h3 res=1065 id=B_COLUMN.column
:i1.column (Bash)
:p.:hp2.column:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
COLUMN [-t] [-s s&ea.parateurs] [fichier.CSV]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.fichier.CSV:ehp2.
:pd.Nom du fichier a afficher (sans fichier &colon. entr&ea.e standard ; l'extension .CSV est ajout&ea.e si le nom n'en a pas)
:pt.:hp2.-s chars:ehp2.
:pd.Caract&eg.res s&ea.parateurs (virgule par d&ea.faut)
:pt.:hp2.-t:ehp2.
:pd.Tableau ; sans -s, les champs sont s&ea.par&ea.s par des blancs
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de visualiser proprement un fichier CSV dans un terminal.
:p.:hp7.Exemple:ehp7.
:xmp.
column -t -s , DONNEES.CSV
ls | column
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_CUT.cut:elink., :link reftype=hd refid=B_PASTE.paste:elink., :link reftype=hd refid=B_PR.pr:elink., :link reftype=hd refid=B_LXA.Texte:elink..
:h3 res=1066 id=B_COMM.comm
:i1.comm (Bash)
:p.:hp2.comm:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
COMM [-1] [-2] [-3] fichier1 fichier2
:exmp.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de s&ea.lectionner ou rejeter des lignes communes dans deux fichiers.
:xmp.
 Colonne 1 &colon. lignes seulement dans fichier1, colonne 2 &colon. seulement dans
 fichier2, colonne 3 &colon. lignes communes (les fichiers doivent &ec.tre tri&ea.s).
 -1, -2, -3  Cache la colonne indiqu&ea.e (ex. -12 &colon. lignes communes seules)
 -           Un fichier - d&ea.signe l'entr&ea.e standard
:exmp.
:p.:hp7.Exemple:ehp7.
:xmp.
comm A.TXT B.TXT
comm -12 A.TXT B.TXT
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_DIFF.diff:elink., :link reftype=hd refid=B_JOIN.join:elink., :link reftype=hd refid=B_SORT.sort:elink., :link reftype=hd refid=B_UNIQ.uniq:elink., :link reftype=hd refid=B_LXA.Texte:elink..
:h3 res=1067 id=B_CUT.cut
:i1.cut (Bash)
:p.:hp2.cut:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
CUT [-b liste | -c liste | -f liste [-d car]
    [-s]] [fichier...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.fichier:ehp2.
:pd.Ce param&eg.tre permet d'indiquer le fichier a traiter (sans fichier ou avec - &colon. entr&ea.e standard)
:pt.:hp2.-b <liste>:ehp2.
:pd.Ce param&eg.tre permet d'indiquer les octets &ag. garder
:pt.:hp2.-c <liste>:ehp2.
:pd.Ce param&eg.tre permet d'indiquer les caract&eg.res &ag. garder
:pt.:hp2.-f <liste>:ehp2.
:pd.Ce param&eg.tre permet d'indiquer les champs &ag. garder
:pt.:hp2.-d <car>:ehp2.
:pd.S&ea.parateur des champs (tabulation par d&ea.faut)
:pt.:hp2.-s:ehp2.
:pd.N'affiche pas les lignes sans s&ea.parateur (avec -f) liste &colon. N, N-M, N-, -M s&ea.par&ea.s par des virgules (ex. 1,3-5)
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de supprimer des sections de chaque ligne des fichiers.
:p.:hp7.Exemple:ehp7.
:xmp.
cut -c 1-8 LISTE.TXT
cut -d , -f 1,3 DONNEES.CSV
echo "a&colon.b&colon.c" | cut -d &colon. -f 2
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_PASTE.paste:elink., :link reftype=hd refid=B_AWK.awk:elink., :link reftype=hd refid=B_COLUMN.column:elink., :link reftype=hd refid=B_JOIN.join:elink., :link reftype=hd refid=B_LXA.Texte:elink..
:h3 res=1068 id=B_EXPAND.expand
:i1.expand (Bash)
:p.:hp2.expand:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
EXPAND [option] [fichier...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.fichier:ehp2.
:pd.Indique le nom du fichier &ag. traiter (sans fichier &colon. entr&ea.e standard)
:pt.:hp2.-i:ehp2.
:pd.Ne pas convertir les tabulations apr&eg.s des caract&eg.res non blancs
:pt.:hp2.-t N:ehp2.
:pd.Indique le nombre d'espace pour une tabulation
:pt.:hp2.--firstonly:ehp2.
:pd.Enl&eg.ve seulement la premi&eg.re tabulation de chaque ligne
:pt.:hp2.--help:ehp2.
:pd.Affiche l'aide sur cette commande
:pt.:hp2.--initial:ehp2.
:pd.Ne pas convertir les tabulations apr&eg.s des caract&eg.res non blancs
:pt.:hp2.--eol:ehp2.
:pd.Enl&eg.ve les espaces en fin de ligne
:pt.:hp2.--tabs=x:ehp2.
:pd.Indique le nombre d'espace pour une tabulation
:pt.:hp2.--version:ehp2.
:pd.Affiche la version de cette commande.
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de convertir des tabulations en espaces.
:p.:hp7.Exemple:ehp7.
:xmp.
expand PROGRAMME.C
expand -t 4 SOURCE.PAS > SANSTAB.PAS
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_UNEXPAND.unexpand:elink., :link reftype=hd refid=B_TR.tr:elink., :link reftype=hd refid=B_LXA.Texte:elink..
:h3 res=1069 id=B_EXPR.expr
:i1.expr (Bash)
:p.:hp2.expr:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
EXPR expression
:exmp.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'&ea.valuer une expression.
:p.:hp2.Op&ea.rateurs, par ordre de priorit&ea.:ehp2.
:xmp.
  |  choix entre deux valeurs
  &amp.  et logique
  = != < <= > >=  comparaisons
  + -  addition et soustraction
  * / %  multiplication, division enti&eg.re et reste
  ( )  parenth&eg.se une sous-expression
  length CHAINE, substr CHAINE POS LONG, index CHAINE CARS
Les arguments doivent &ec.tre s&ea.par&ea.s; prot&ea.ger * entre quotes dans le shell.
:exmp.
:p.Exemple&colon. EXPR 1 + 2 * 3
:p.:hp7.Exemple:ehp7.
:xmp.
expr 1 + 2 \* 3
n=$(expr $n + 1)
expr length "OS2-Zero"
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_BC.bc:elink., :link reftype=hd refid=B_LET.let:elink., :link reftype=hd refid=B_TEST.test:elink., :link reftype=hd refid=B_LXA.Texte:elink..
:h3 res=1070 id=B_FACTOR.factor
:i1.factor (Bash)
:p.:hp2.factor:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
FACTOR [nombre...]
:exmp.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de calculer les facteurs premiers d'un nombre.
:p.Sans nombre, lit les nombres sur l'entr&ea.e standard (entiers de 0 &ag. 2147483647).
:p.:hp7.Exemple:ehp7.
:xmp.
factor 360
factor 97 1001
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_SEQ.seq:elink., :link reftype=hd refid=B_BC.bc:elink., :link reftype=hd refid=B_EXPR.expr:elink., :link reftype=hd refid=B_LXA.Texte:elink..
:h3 res=1071 id=B_FMT.fmt
:i1.fmt (Bash)
:p.:hp2.fmt:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
FMT [option] [fichier...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.fichier:ehp2.
:pd.Indique le nom du fichier &ag. traiter (sans fichier &colon. entr&ea.e standard)
:pt.:hp2.--uniform-spacing:ehp2.
:pd.Un espace entre les mots (-u)
:pt.:hp2.--width=WIDTH:ehp2.
:pd.Indique la largeur d'une ligne (la valeur par d&ea.faut est 75 colonnes ; -w N, -N)
:pt.:hp2.--version:ehp2.
:pd.Affiche la version de cette commande.
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de reformater le texte du paragraphe.
:p.:hp7.Exemple:ehp7.
:xmp.
fmt LETTRE.TXT
fmt -w 60 NOTES.TXT > NOTES2.TXT
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_FOLD.fold:elink., :link reftype=hd refid=B_PR.pr:elink., :link reftype=hd refid=B_NROFF.nroff:elink., :link reftype=hd refid=B_LXA.Texte:elink..
:h3 res=1072 id=B_FOLD.fold
:i1.fold (Bash)
:p.:hp2.fold:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
FOLD [option] [fichier...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.fichier:ehp2.
:pd.Indique le nom du fichier &ag. traiter (sans fichier &colon. entr&ea.e standard)
:pt.:hp2.-b:ehp2.
:pd.Compte les octets plut&oc.t que les colonnes
:pt.:hp2.--bytes:ehp2.
:pd.Compte les octets plut&oc.t que les colonnes
:pt.:hp2.-s, --spaces:ehp2.
:pd.Coupe apr&eg.s le dernier blanc
:pt.:hp2.-w N:ehp2.
:pd.Indique la largeur (80 par d&ea.faut).
:pt.:hp2.--help:ehp2.
:pd.Affiche l'aide de cette commande.
:pt.:hp2.--width=WIDTH:ehp2.
:pd.Indique la largeur.
:pt.:hp2.--version:ehp2.
:pd.Affiche la version de cette commande.
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'envelopper les lignes d'entr&ea.e pour s'adapter &ag. la largeur sp&ea.cifi&ea.e.
:p.:hp7.Exemple:ehp7.
:xmp.
fold -w 40 TEXTE.TXT
fold -s -w 60 LISEZMOI.TXT
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_FMT.fmt:elink., :link reftype=hd refid=B_PR.pr:elink., :link reftype=hd refid=B_LXA.Texte:elink..
:h3 res=1073 id=B_HEAD.head
:i1.head (Bash)
:p.:hp2.head:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
head [-n N] [-c N] [-N] [-q] [-v]
    [nomdufichier...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.nomdufichier:ehp2.
:pd.Ce param&eg.tre permet d'indiquer le fichier &ag. afficher. Sans fichier (ou avec -), lit l'entr&ea.e standard.
:pt.:hp2.--bytes N:ehp2.
:pd.Ce param&eg.tre permet d'afficher les N premiers octets.
:pt.:hp2.-c N:ehp2.
:pd.Ce param&eg.tre permet d'afficher les N premiers octets.
:pt.:hp2.--lines N:ehp2.
:pd.Ce param&eg.tre permet d'afficher le nombre de ligne sp&ea.cifi&ea..
:pt.:hp2.-n N, -N:ehp2.
:pd.Ce param&eg.tre permet d'afficher le nombre de ligne sp&ea.cifi&ea..
:pt.:hp2.-q:ehp2.
:pd.N'affiche jamais le nom des fichiers.
:pt.:hp2.-v:ehp2.
:pd.Affiche toujours le nom des fichiers.
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'afficher le d&ea.but du fichier.
:p.:hp7.Exemple:ehp7.
:xmp.
head C&colon./CONFIG.SYS
head -n 5 LISTE.TXT
ls -l | head -3
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_TAIL.tail:elink., :link reftype=hd refid=B_CAT.cat:elink., :link reftype=hd refid=B_SED.sed:elink., :link reftype=hd refid=B_LXA.Texte:elink..
:h3 res=1074 id=B_JOIN.join
:i1.join (Bash)
:p.:hp2.join:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
join [-a 1|2] [-v 1|2] [-e empty-string] [-o
    field-list...] [-t char]
[-j[1|2] field] [-1 field] [-2 field] file1
    file2
join {--help,--version}
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-1 champ:ehp2.
:pd.Champ de jointure du fichier 1
:pt.:hp2.-2 champ:ehp2.
:pd.Champ de jointure du fichier 2
:pt.:hp2.-a numero:ehp2.
:pd.Affiche aussi les lignes du fichier 1 ou 2 sans correspondance
:pt.:hp2.-e chaine:ehp2.
:pd.Remplace les champs vides ou absents par cette chaine
:pt.:hp2.-i:ehp2.
:pd.Ignore la casse lors de la comparaison
:pt.:hp2.-j champ:ehp2.
:pd.Champ de jointure des deux fichiers
:pt.:hp2.-j1 champ:ehp2.
:pd.Champ de jointure du fichier 1
:pt.:hp2.-j2 champ:ehp2.
:pd.Champ de jointure du fichier 2
:pt.:hp2.-o liste:ehp2.
:pd.Format de sortie&colon. 0 (champ de jointure) ou F.N (fichier F, champ N)
:pt.:hp2.-t car:ehp2.
:pd.Utilise car comme separateur de champs
:pt.:hp2.-v numero:ehp2.
:pd.N'affiche que les lignes sans correspondance du fichier 1 ou 2
:pt.:hp2.--help:ehp2.
:pd.Affiche cette aide
:pt.:hp2.--version:ehp2.
:pd.Affiche la version Un fichier - designe l'entree standard.
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de fusionner des lignes de deux fichiers en un champ commun.
:p.:hp7.Exemple:ehp7.
:xmp.
join -t , CLIENTS.CSV COMMANDES.CSV
sort A.TXT > A1; sort B.TXT > B1; join A1 B1
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_PASTE.paste:elink., :link reftype=hd refid=B_COMM.comm:elink., :link reftype=hd refid=B_SORT.sort:elink., :link reftype=hd refid=B_LXA.Texte:elink..
:h3 res=1075 id=B_NL.nl
:i1.nl (Bash)
:p.:hp2.nl:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
NL [fichier] [param&eg.tres]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.fichier:ehp2.
:pd.Nom du fichier &ag. visualiser (sans fichier &colon. entr&ea.e standard)
:pt.:hp2.-b [a|t|n]:ehp2.
:pd.Lignes num&ea.rot&ea.es &colon. toutes, non vides, aucune (d&ea.faut &colon. a)
:pt.:hp2.-i:ehp2.
:pd.Incr&ea.mentation en chaque ligne
:pt.:hp2.-n [ln|rn|rz]:ehp2.
:pd.Format du num&ea.ro de ligne
:pt.:hp2.-s:ehp2.
:pd.S&ea.parateur entre le num&ea.ro de ligne et la ligne
:pt.:hp2.-v:ehp2.
:pd.Num&ea.ro de ligne de d&ea.but
:pt.:hp2.-w:ehp2.
:pd.Largeur d'un num&ea.ro de ligne
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'afficher du texte avec des num&ea.ros de ligne.
:p.:hp7.Exemple:ehp7.
:xmp.
nl PROGRAMME.PAS
nl -b t LISEZMOI.TXT
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_CAT.cat:elink., :link reftype=hd refid=B_PR.pr:elink., :link reftype=hd refid=B_LXA.Texte:elink..
:h3 res=1076 id=B_PASTE.paste
:i1.paste (Bash)
:p.:hp2.paste:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
PASTE [options] [fichier...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2./?:ehp2.
:pd.Affiche cette aide
:pt.:hp2.--help:ehp2.
:pd.Affiche cette aide
:pt.:hp2.-h:ehp2.
:pd.Affiche cette aide
:pt.:hp2.-s:ehp2.
:pd.Mode s&ea.rie (fusionner les lignes d'un fichier)
:pt.:hp2.--serial:ehp2.
:pd.Mode s&ea.rie
:pt.:hp2.-d DELIM:ehp2.
:pd.Sp&ea.cifier les d&ea.limiteurs (\t \n \\ \0)
:pt.:hp2.--delimiters=DEL:ehp2.
:pd.Sp&ea.cifier les d&ea.limiteurs
:pt.:hp2.--version:ehp2.
:pd.Affiche la version
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de fusionner les lignes des fichiers.
:p.Sans fichier (ou avec -), lit l'entr&ea.e standard.
:p.:hp7.Exemple:ehp7.
:xmp.
paste NOMS.TXT AGES.TXT
paste -d , A.TXT B.TXT
paste -s -d + NOMBRES.TXT | bc
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_CUT.cut:elink., :link reftype=hd refid=B_JOIN.join:elink., :link reftype=hd refid=B_COLUMN.column:elink., :link reftype=hd refid=B_LXA.Texte:elink..
:h3 res=1077 id=B_PR.pr
:i1.pr (Bash)
:p.:hp2.pr:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
PR [-l N] [-h titre] [-t] [-n] [-d] [-o N]
    [fichier...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.fichier:ehp2.
:pd.Permet d'indiquer le fichier &ag. imprimer (sans fichier &colon. entr&ea.e standard)
:pt.:hp2.-l N:ehp2.
:pd.Longueur de la page (66 lignes par d&ea.faut)
:pt.:hp2.-h titre:ehp2.
:pd.Titre de l'en-t&ec.te (nom du fichier par d&ea.faut)
:pt.:hp2.-t:ehp2.
:pd.Sans en-t&ec.te ni bas de page
:pt.:hp2.-n:ehp2.
:pd.Num&ea.rote les lignes
:pt.:hp2.-d:ehp2.
:pd.Double interligne
:pt.:hp2.-o N:ehp2.
:pd.Marge de gauche de N espaces Pour imprimer &colon. pr fichier > /dev/lp0 (ou > PRN)
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'afficher un/des fichier(s) pour l'impression.
:p.:hp7.Exemple:ehp7.
:xmp.
pr -h "Rapport" RAPPORT.TXT | lp
pr -n -l 60 PROGRAMME.PAS
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_LP.lp:elink., :link reftype=hd refid=B_FMT.fmt:elink., :link reftype=hd refid=B_NL.nl:elink., :link reftype=hd refid=B_LXA.Texte:elink..
:h3 res=1078 id=B_REV.rev
:i1.rev (Bash)
:p.:hp2.rev:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
rev [fichier]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-h, --help, -?:ehp2.
:pd.Affiche cette aide
:pt.:hp2.-V, --version:ehp2.
:pd.Affiche la version
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'inverser les caract&eg.res de chaque ligne.
:p.Sans fichier, lit l'entr&ea.e standard.
:p.:hp7.Exemple:ehp7.
:xmp.
rev NOMS.TXT
echo OS2-Zero | rev
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_TAC.tac:elink., :link reftype=hd refid=B_TR.tr:elink., :link reftype=hd refid=B_LXA.Texte:elink..
:h3 res=1079 id=B_SEQ.seq
:i1.seq (Bash)
:p.:hp2.seq:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
SEQ [options] last
SEQ [options] first last
SEQ [options] first incremental last
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.first:ehp2.
:pd.Indique le d&ea.but de la boucle
:pt.:hp2.last:ehp2.
:pd.Indique la fin de la boucle incremental Indique le saut de la boucle (peut &ec.tre n&ea.gatif)
:pt.:hp2.-f format:ehp2.
:pd.Indique un format de formatage (%d, %5d, %05d, %c)
:pt.:hp2.-s chaine:ehp2.
:pd.Indique le s&ea.parateur de valeur
:pt.:hp2.-w:ehp2.
:pd.Indique qu'il faut &ea.galiser la largeur des nombres
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de g&ea.n&ea.rer des nombres selon l'intervalle et le saut sp&ea.cifi&ea..
:p.:hp7.Exemple:ehp7.
:xmp.
seq 10
seq 0 5 100
seq -w 1 10
for i in $(seq 3); do echo $i; done
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_FACTOR.factor:elink., :link reftype=hd refid=B_EXPR.expr:elink., :link reftype=hd refid=B_YES.yes:elink., :link reftype=hd refid=B_LXA.Texte:elink..
:h3 res=1080 id=B_SORT.sort
:i1.sort (Bash)
:p.:hp2.sort:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
sort [-r] [-n] [-f] [-u] [-t car] [-k N[,M]]
    [-o sortie] [fichier...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-r:ehp2.
:pd.Ordre d&ea.croissant
:pt.:hp2.-n:ehp2.
:pd.Tri num&ea.rique
:pt.:hp2.-f:ehp2.
:pd.Ignore la casse
:pt.:hp2.-u:ehp2.
:pd.N'affiche qu'une fois les lignes &ea.gales
:pt.:hp2.-t car:ehp2.
:pd.S&ea.parateur des champs (blancs par d&ea.faut)
:pt.:hp2.-k N[,M]:ehp2.
:pd.Trie sur les champs N &ag. M
:pt.:hp2.-o sortie:ehp2.
:pd.&Ea.crit le r&ea.sultat dans un fichier Sans fichier (ou avec -), lit l'entr&ea.e standard.
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de trier un fichier texte ASCII.
:p.
:p.:hp7.Exemple:ehp7.
:xmp.
sort NOMS.TXT
sort -n -r NOMBRES.TXT
sort -t , -k 2 DONNEES.CSV -o TRIE.CSV
ls | sort -f
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_UNIQ.uniq:elink., :link reftype=hd refid=B_COMM.comm:elink., :link reftype=hd refid=B_JOIN.join:elink., :link reftype=hd refid=B_TAC.tac:elink., :link reftype=hd refid=C_SORT.SORT (OS/2):elink., :link reftype=hd refid=B_LXA.Texte:elink..
:h3 res=1081 id=B_TAC.tac
:i1.tac (Bash)
:p.:hp2.tac:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
TAC [option] [fichier...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.fichier:ehp2.
:pd.Ce param&eg.tre permet d'indiquer le fichier &ag. afficher (sans fichier ou avec - &colon. entr&ea.e standard).
:pt.:hp2.-b:ehp2.
:pd.Ce param&eg.tre fixe le s&ea.parateur avant au lieu d'apr&eg.s.
:pt.:hp2.--before:ehp2.
:pd.Ce param&eg.tre fixe le s&ea.parateur avant au lieu d'apr&eg.s.
:pt.:hp2.--help:ehp2.
:pd.Ce param&eg.tre permet d'afficher l'aide de cette commande.
:pt.:hp2.--version:ehp2.
:pd.Ce param&eg.tre permet d'indiquer la version de la commande.
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'afficher le contenu du fichier dans le sens inverse.
:p.:hp7.Exemple:ehp7.
:xmp.
tac JOURNAL.TXT
seq 5 | tac
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_CAT.cat:elink., :link reftype=hd refid=B_REV.rev:elink., :link reftype=hd refid=B_SORT.sort:elink., :link reftype=hd refid=B_LXA.Texte:elink..
:h3 res=1082 id=B_TAIL.tail
:i1.tail (Bash)
:p.:hp2.tail:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
TAIL [--lines lignes] [--bytes octets] [-f]
    [nomdufichier...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-f:ehp2.
:pd.Ce param&eg.tre permet de surveiller sans arr&ec.t la fin du fichier (Ctrl+C pour terminer).
:pt.:hp2.--lines lignes:ehp2.
:pd.Ce param&eg.tre permet d'indiquer le nombre de ligne &ag. lire.
:pt.:hp2.-n lignes, -N:ehp2.
:pd.Idem ; +N &colon. &ag. partir de la ligne N.
:pt.:hp2.--bytes octets:ehp2.
:pd.Ce param&eg.tre permet d'indiquer le nombre d'octets &ag. lire.
:pt.:hp2.-c octets:ehp2.
:pd.Idem ; +N &colon. &ag. partir de l'octet N.
:pt.:hp2.-q, -v:ehp2.
:pd.Jamais / toujours le nom des fichiers. Sans fichier (ou avec -), lit l'entr&ea.e standard.
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'afficher la fin du fichier.
:p.:hp7.Exemple:ehp7.
:xmp.
tail C&colon./CONFIG.SYS
tail -n 20 JOURNAL.TXT
tail -f JOURNAL.TXT
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_HEAD.head:elink., :link reftype=hd refid=B_TAC.tac:elink., :link reftype=hd refid=B_LESS.less:elink., :link reftype=hd refid=B_LXA.Texte:elink..
:h3 res=1083 id=B_TEE.tee
:i1.tee (Bash)
:p.:hp2.tee:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
TEE [-a] [nomdufichier...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-a:ehp2.
:pd.Ajoute &ag. la fin des fichiers au lieu de les remplacer
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'envoyer l'entr&ea.e standard vers la sortie standard et vers des fichiers.
:p.:hp7.Exemple:ehp7.
:xmp.
ls -l | tee LISTE.TXT
make 2>&amp.1 | tee -a JOURNAL.TXT
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_CAT.cat:elink., :link reftype=hd refid=B_XCLIP.xclip:elink., :link reftype=hd refid=B_LXA.Texte:elink..
:h3 res=1084 id=B_TR.tr
:i1.tr (Bash)
:p.:hp2.tr:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
TR [options] set1 [set2]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.set1:ehp2.
:pd.Ensemble de recherche
:pt.:hp2.set2:ehp2.
:pd.Ensemble de remplacement
:pt.:hp2.-c:ehp2.
:pd.Utilise le compl&ea.ment de SET1.
:pt.:hp2.-d:ehp2.
:pd.Supprime les caract&eg.res de SET1.
:pt.:hp2.-s:ehp2.
:pd.Remplace une suite du m&ec.me caract&eg.re (de SET2, ou de SET1 sans SET2) par un seul.
:pt.:hp2.-t:ehp2.
:pd.Tronquer SET1 &ag. la longueur de SET2.
:pt.:hp2.--help:ehp2.
:pd.Affiche l'aide de cette commande.
:pt.:hp2.--truncate-set1:ehp2.
:pd.Tronquer SET1 &ag. la longueur de SET2.
:pt.:hp2.--version:ehp2.
:pd.Affiche la version de cette commande. Ensembles &colon. a-z (intervalle), \n \t \\ \NNN (octal), c* (r&ea.p&ea.tition)
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'envoyer le contenu de l'entr&ea.e standard vers la sortie standard en effectuant le traitement sp&ea.cifi&ea..
:p.:hp2.Ensemble pr&ea.defini:ehp2.
:parml tsize=14 break=fit compact.
:pt.:hp2.[&colon.alnum&colon.]:ehp2.
:pd.Toutes les lettres et chiffres
:pt.:hp2.[&colon.alpha&colon.]:ehp2.
:pd.Toutes les lettres
:pt.:hp2.[&colon.blank&colon.]:ehp2.
:pd.Tous les espaces horizontaux
:pt.:hp2.[&colon.cntrl&colon.]:ehp2.
:pd.Tous les caract&eg.res de contr&oc.le
:pt.:hp2.[&colon.digit&colon.]:ehp2.
:pd.Tous les chiffres
:pt.:hp2.[&colon.graph&colon.]:ehp2.
:pd.Tous les caract&eg.res imprimables, sans compter l'espace
:pt.:hp2.[&colon.lower&colon.]:ehp2.
:pd.Toutes les lettres minuscules
:pt.:hp2.[&colon.print&colon.]:ehp2.
:pd.Tous les caract&eg.res imprimables, y compris l'espace
:pt.:hp2.[&colon.punct&colon.]:ehp2.
:pd.Tous les caract&eg.res de ponctuation
:pt.:hp2.[&colon.space&colon.]:ehp2.
:pd.Tous les espaces horizontaux ou verticaux
:pt.:hp2.[&colon.upper&colon.]:ehp2.
:pd.Toutes les lettres majuscules
:pt.:hp2.[&colon.xdigit&colon.]:ehp2.
:pd.Tous les chiffres hexad&ea.cimaux
:eparml.
:p.:hp7.Exemple:ehp7.
:xmp.
tr a-z A-Z < LISTE.TXT
echo "a  b   c" | tr -s " "
tr -d '\r' < DOS.TXT > UNIX.TXT
tr '[&colon.lower&colon.]' '[&colon.upper&colon.]' < A.TXT
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_SED.sed:elink., :link reftype=hd refid=B_EXPAND.expand:elink., :link reftype=hd refid=B_DOS2UNIX.dos2unix:elink., :link reftype=hd refid=B_LXA.Texte:elink..
:h3 res=1085 id=B_UNEXPAND.unexpand
:i1.unexpand (Bash)
:p.:hp2.unexpand:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
UNEXPAND [source [destination]] [--tabs=x]
    [--first-only]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.source:ehp2.
:pd.Fichier &ag. convertir (sans fichier ou - &colon. entr&ea.e standard)
:pt.:hp2.destination:ehp2.
:pd.Le nouveau fichier cr&ea.&ea. (sinon &colon. sortie standard)
:pt.:hp2.--tabs=x:ehp2.
:pd.Indique le nombre d'espace pour une tabulation (ou -t x)
:pt.:hp2.--first-only:ehp2.
:pd.Ne convertit que les blancs en d&ea.but de ligne
:pt.:hp2.-a:ehp2.
:pd.Convertit tous les blancs (d&ea.faut)
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de convertir des espaces en tabulation.
:p.:hp7.Exemple:ehp7.
:xmp.
unexpand SOURCE.TXT RESULTAT.TXT
unexpand A.TXT B.TXT --tabs=4
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_EXPAND.expand:elink., :link reftype=hd refid=B_LXA.Texte:elink..
:h3 res=1086 id=B_UNIQ.uniq
:i1.uniq (Bash)
:p.:hp2.uniq:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
UNIQ [-c] [-d] [-u] [-i] [nomdufichier
    [sortie]]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-c:ehp2.
:pd.Pr&ea.c&eg.de chaque ligne du nombre de r&ea.p&ea.titions
:pt.:hp2.-d:ehp2.
:pd.N'affiche que les lignes r&ea.p&ea.t&ea.es
:pt.:hp2.-u:ehp2.
:pd.N'affiche que les lignes uniques
:pt.:hp2.-i:ehp2.
:pd.Ignore la casse Sans fichier (ou avec -), lit l'entr&ea.e standard.
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de sortir le contenu d'un fichier sans duplication du contenu de ses lignes.
:p.:hp7.Exemple:ehp7.
:xmp.
sort NOMS.TXT | uniq
sort NOMS.TXT | uniq -c
uniq -d LISTE.TXT
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_SORT.sort:elink., :link reftype=hd refid=B_COMM.comm:elink., :link reftype=hd refid=B_LXA.Texte:elink..
:h3 res=1087 id=B_WC.wc
:i1.wc (Bash)
:p.:hp2.wc:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
WC [-l] [-w] [-c] [-m] [-L] [nomdefichier(s)]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.--bytes:ehp2.
:pd.Ce param&eg.tre permet de compter les octets
:pt.:hp2.-c:ehp2.
:pd.Ce param&eg.tre permet de compter les octets
:pt.:hp2.-C, -m:ehp2.
:pd.Ce param&eg.tre permet de compter les caract&eg.res
:pt.:hp2.--chars:ehp2.
:pd.Ce param&eg.tre permet de compter les caract&eg.res
:pt.:hp2.-l:ehp2.
:pd.Ce param&eg.tre permet de compter les lignes
:pt.:hp2.-w:ehp2.
:pd.Ce param&eg.tre permet de compter les mots
:pt.:hp2.-L:ehp2.
:pd.Ce param&eg.tre permet d'afficher la longueur de la plus longue ligne Sans option &colon. lignes, mots et octets ; sans fichier &colon. entr&ea.e standard.
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de compter le nombre de mots, de lignes, de caract&eg.res.
:p.:hp7.Exemple:ehp7.
:xmp.
wc C&colon./CONFIG.SYS
wc -l *.PAS
ls | wc -l
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_CAT.cat:elink., :link reftype=hd refid=B_NL.nl:elink., :link reftype=hd refid=B_GREP.grep:elink., :link reftype=hd refid=C_WC.WC (OS/2):elink., :link reftype=hd refid=B_LXA.Texte:elink..
:h3 res=1088 id=B_YES.yes
:i1.yes (Bash)
:p.:hp2.yes:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
yes [texte ...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.texte:ehp2.
:pd.texte r&ea.p&ea.t&ea. (les arguments s&ea.par&ea.s par une espace) ; y par d&ea.faut
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de r&ea.p&ea.ter une ligne de texte (y par d&ea.faut) sur la sortie standard, jusqu'&ag. Ctrl+C.
:p.Quand la sortie n'est pas l'&ea.cran (tube, fichier), yes s'arr&ec.te apr&eg.s 10000 lignes &colon. les &ea.l&ea.ments d'un tube ne s'ex&ea.cutent pas en m&ec.me temps sous OS2-Zero. yes n'a pas d'option --help (yes --help r&ea.p&eg.te &laquo. --help &raquo.).
:p.:hp7.Exemple:ehp7.
:xmp.
yes | head -5
yes non | head -3
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_SEQ.seq:elink., :link reftype=hd refid=B_REPEAT.repeat:elink., :link reftype=hd refid=B_LXA.Texte:elink..
:h2 res=1089 id=B_LXB.Linux &colon. Encodage, sommes et comparaison
:p.D&ea.coupage de fichiers, sommes de contr&oc.le, encodages (base64, UUE), vidages en hexad&ea.cimal, fins de ligne, jeux de caract&eg.res et comparaison de fichiers. Ces commandes sont int&ea.gr&ea.es &ag. BASH.EXE (port&ea.es des programmes de LINUX-0) ; nom --help affiche leur aide.
:ul compact.
:li.:link reftype=hd refid=B_BASE64.base64:elink. &colon. encoder ou d&ea.coder en base64
:li.:link reftype=hd refid=B_BDIFF.bdiff:elink. &colon. comparer de grands fichiers par blocs de lignes
:li.:link reftype=hd refid=B_CKSUM.cksum:elink. &colon. CRC-32 et nombre d'octets des fichiers
:li.:link reftype=hd refid=B_CMP.cmp:elink. &colon. comparer deux fichiers octet par octet
:li.:link reftype=hd refid=B_CSPLIT.csplit:elink. &colon. d&ea.couper un fichier aux num&ea.ros de lignes donn&ea.s
:li.:link reftype=hd refid=B_DIFF.diff:elink. &colon. comparer des fichiers ligne par ligne
:li.:link reftype=hd refid=B_DIRCMP.dircmp:elink. &colon. comparer les fichiers de deux r&ea.pertoires
:li.:link reftype=hd refid=B_DOS2UNIX.dos2unix:elink. &colon. fins de ligne DOS (CR LF) vers Unix (LF)
:li.:link reftype=hd refid=B_DSPLIT.dsplit:elink. &colon. d&ea.couper un fichier binaire en morceaux num&ea.rot&ea.s
:li.:link reftype=hd refid=B_FROMDOS.fromdos:elink. &colon. fins de ligne DOS vers Unix (ou -u &colon. Unix vers DOS)
:li.:link reftype=hd refid=B_GETTEXT.gettext:elink. &colon. traduire un message par un fichier .PO
:li.:link reftype=hd refid=B_HD.hd:elink. &colon. vidage hexad&ea.cimal et ASCII
:li.:link reftype=hd refid=B_HEXDUMP.hexdump:elink. &colon. vidage hexad&ea.cimal et ASCII
:li.:link reftype=hd refid=B_ICONV.iconv:elink. &colon. convertir d'un jeu de caract&eg.res &ag. un autre
:li.:link reftype=hd refid=B_LOOK.look:elink. &colon. lignes qui commencent par un texte
:li.:link reftype=hd refid=B_MD5SUM.md5sum:elink. &colon. calculer ou v&ea.rifier des sommes MD5
:li.:link reftype=hd refid=B_MERGE.merge:elink. &colon. fusion &ag. trois fichiers (comme merge de RCS)
:li.:link reftype=hd refid=B_OD.od:elink. &colon. vidage en octal, d&ea.cimal, hexad&ea.cimal ou caract&eg.res
:li.:link reftype=hd refid=B_SDIFF.sdiff:elink. &colon. comparer deux fichiers c&oc.te &ag. c&oc.te
:li.:link reftype=hd refid=B_SPLIT.split:elink. &colon. d&ea.couper un fichier texte en morceaux de N lignes
:li.:link reftype=hd refid=B_STRINGS.strings:elink. &colon. cha&ic.nes affichables d'un fichier binaire
:li.:link reftype=hd refid=B_SUM.sum:elink. &colon. somme de contr&oc.le BSD et blocs de 1 Ko
:li.:link reftype=hd refid=B_TODOS.todos:elink. &colon. fins de ligne Unix vers DOS (ou -d &colon. DOS vers Unix)
:li.:link reftype=hd refid=B_UUDECODE.uudecode:elink. &colon. d&ea.coder un fichier UUE
:li.:link reftype=hd refid=B_UUENCODE.uuencode:elink. &colon. encoder un fichier binaire en UUE
:eul.
:h3 res=1090 id=B_BASE64.base64
:i1.base64 (Bash)
:p.:hp2.base64:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
base64 [-d] [fichier...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-d, --decode:ehp2.
:pd.D&ea.code le base64 (le r&ea.sultat est binaire)
:pt.:hp2.fichier:ehp2.
:pd.Aucun ou - &colon. entr&ea.e standard
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de retourner en base64 un fichier.
:p.:hp7.Exemple:ehp7.
:xmp.
base64 IMAGE.PNG > IMAGE.B64
base64 -d IMAGE.B64 > IMAGE.PNG
echo -n OS2 | base64
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_UUENCODE.uuencode:elink., :link reftype=hd refid=B_UUDECODE.uudecode:elink., :link reftype=hd refid=B_OD.od:elink., :link reftype=hd refid=B_LXB.Encodage, sommes et comparaison:elink..
:h3 res=1091 id=B_BDIFF.bdiff
:i1.bdiff (Bash)
:p.:hp2.bdiff:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
bdiff fichier1 fichier2 [n] [-s]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.n:ehp2.
:pd.Nombre maximal de lignes compar&ea.es par bloc (1 &ag. 64)
:pt.:hp2.-s:ehp2.
:pd.Supprime les diagnostics
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de comparer de grands fichiers texte par blocs de lignes.
:p.:hp7.Exemple:ehp7.
:xmp.
bdiff GRAND1.TXT GRAND2.TXT
bdiff A.TXT B.TXT 2000 -s
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_DIFF.diff:elink., :link reftype=hd refid=B_LXB.Encodage, sommes et comparaison:elink..
:h3 res=1092 id=B_CKSUM.cksum
:i1.cksum (Bash)
:p.:hp2.cksum:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
cksum [/?] [fichier...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2./?:ehp2.
:pd.Ce param&eg.tre permet de fournir de l'aide sur cette commande.
:pt.:hp2.fichier:ehp2.
:pd.Ce param&eg.tre permet d'indiquer le fichier &ag. v&ea.rifier (aucun ou - &colon. entr&ea.e standard)
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'afficher la sommation de v&ea.rification CRC et le nombre d'octets de chaque fichier.
:p.Le CRC est le CRC-32 de ZIP, affich&ea. en hexad&ea.cimal.
:p.:hp7.Exemple:ehp7.
:xmp.
cksum ARCHIVE.ZIP
cksum *.ISO
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_SUM.sum:elink., :link reftype=hd refid=B_MD5SUM.md5sum:elink., :link reftype=hd refid=B_LXB.Encodage, sommes et comparaison:elink..
:h3 res=1093 id=B_CMP.cmp
:i1.cmp (Bash)
:p.:hp2.cmp:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
cmp [-b] [-i SAUT1&colon.SAUT2] [-l] [-n LIMITE]
    [-s] FICHIER1 FICHIER2
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-b, --print-bytes:ehp2.
:pd.Afficher les valeurs des octets diff&ea.rents
:pt.:hp2.-i, --ignore-initial N[&colon.M]:ehp2.
:pd.Sauter des octets dans les fichiers
:pt.:hp2.-l, --verbose:ehp2.
:pd.Lister tous les octets diff&ea.rents
:pt.:hp2.-n, --bytes:ehp2.
:pd.LIMITE Comparer au plus LIMITE octets
:pt.:hp2.-s, --quiet, --silent:ehp2.
:pd.Supprimer les sorties normales
:pt.:hp2.-v, --version:ehp2.
:pd.Afficher la version
:pt.:hp2.--help:ehp2.
:pd.Afficher cette aide Code de retour &colon. 0 identiques, 1 diff&ea.rents, 2 erreur ; - &colon. entr&ea.e standard.
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de comparer deux fichiers octet par octet.
:p.:hp7.Exemple:ehp7.
:xmp.
cmp A.BIN B.BIN
cmp -l A.EXE B.EXE
cmp -s A B &amp.&amp. echo identiques
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_DIFF.diff:elink., :link reftype=hd refid=B_DIRCMP.dircmp:elink., :link reftype=hd refid=B_LXB.Encodage, sommes et comparaison:elink..
:h3 res=1094 id=B_CSPLIT.csplit
:i1.csplit (Bash)
:p.:hp2.csplit:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
csplit [options] fichier ligne[...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.fichier:ehp2.
:pd.Nom du fichier &ag. d&ea.couper. Si le nom du fichier est - alors il lit &ag. partir de l'entr&ea.e standard.
:pt.:hp2.ligne[...]:ehp2.
:pd.Un ou des num&ea.ros de lignes o&ug. d&ea.couper
:pt.:hp2.--help:ehp2.
:pd.Affiche l'aide de cette commande.
:pt.:hp2.--prefix=valeur:ehp2.
:pd.Pr&ea.fixe pour les noms de fichiers &ag. cr&ea.er (xx)
:pt.:hp2.--version:ehp2.
:pd.Affiche la version de cette commande.
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de s&ea.parer un fichier en plusieurs sections d&ea.termin&ea.es par des num&ea.ros de lignes.
:p.:hp7.Exemple:ehp7.
:xmp.
csplit LIVRE.TXT 100 200 300
csplit --prefix=CH LIVRE.TXT 120
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_SPLIT.split:elink., :link reftype=hd refid=B_DSPLIT.dsplit:elink., :link reftype=hd refid=B_LXB.Encodage, sommes et comparaison:elink..
:h3 res=1095 id=B_DIFF.diff
:i1.diff (Bash)
:p.:hp2.diff:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
diff [options] fichier1 fichier2
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-u, --unified[=N]:ehp2.
:pd.Format unifi&ea.
:pt.:hp2.-U N:ehp2.
:pd.Format unifi&ea. avec N lignes de contexte
:pt.:hp2.-c, --context[=N]:ehp2.
:pd.Format contexte
:pt.:hp2.-C N:ehp2.
:pd.Format contexte avec N lignes de contexte
:pt.:hp2.-e, --ed:ehp2.
:pd.Produit un script ed
:pt.:hp2.-f, --forward-ed:ehp2.
:pd.Produit un script ed en ordre avant
:pt.:hp2.-n, --rcs:ehp2.
:pd.Produit un diff au format RCS --line-format=FMT         Format programmable des lignes --old-line-format=FMT     Format des lignes supprim&ea.es --new-line-format=FMT     Format des lignes ajout&ea.es --unchanged-line-format=FMT Format des lignes communes --old-group-format=FMT    Format des groupes supprim&ea.s --new-group-format=FMT    Format des groupes ajout&ea.s --changed-group-format=FMT Format des groupes chang&ea.s --unchanged-group-format=FMT Format des groupes communs
:pt.:hp2.-y, --side-by-side:ehp2.
:pd.Affichage c&oc.te &ag. c&oc.te
:pt.:hp2.-W N, --width=N:ehp2.
:pd.Largeur du format c&oc.te &ag. c&oc.te
:pt.:hp2.-q, --brief:ehp2.
:pd.Indique seulement si les fichiers diff&eg.rent
:pt.:hp2.-s, --report-identical-files:ehp2.
:pd.Indique si les fichiers sont identiques
:pt.:hp2.-i, --ignore-case:ehp2.
:pd.Ignore la casse
:pt.:hp2.-w, --ignore-all-space:ehp2.
:pd.Ignore tous les espaces
:pt.:hp2.-b, --ignore-space-change:ehp2.
:pd.Ignore les changements de quantit&ea. d'espaces
:pt.:hp2.-B, --ignore-blank-lines:ehp2.
:pd.Ignore les lignes blanches
:pt.:hp2.-Z, --ignore-trailing-space:ehp2.
:pd.Ignore les espaces de fin de ligne --strip-trailing-cr       Retire CR en fin de ligne --color[=QUAND]           Colore la sortie &colon. never, auto, always
:pt.:hp2.-L, --label=LIBELLE:ehp2.
:pd.Libell&ea. pour formats -u et -c
:pt.:hp2.-N, --new-file:ehp2.
:pd.Fichier manquant consid&ea.r&ea. vide
:pt.:hp2.-r, --recursive:ehp2.
:pd.Compare r&ea.cursivement les r&ea.pertoires --help, -h, /?            Affiche cette aide --version, -v             Affiche la version
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de comparer des fichiers ligne par ligne.
:p.Formats FMT&colon. lignes %l/%L/%n/%N, groupes %< %> %= %F %L %N %f %l %n. Notes &colon. cette version impl&ea.mente le coeur texte de diff (4000 lignes, lignes de 255 caract&eg.res au plus ; - &colon. entr&ea.e standard).
:p.:hp7.Exemple:ehp7.
:xmp.
diff ANCIEN.TXT NOUVEAU.TXT
diff -u ANCIEN.PAS NOUVEAU.PAS > CORRECTIF.DIF
diff -q -r REP1 REP2
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_SDIFF.sdiff:elink., :link reftype=hd refid=B_CMP.cmp:elink., :link reftype=hd refid=B_COMM.comm:elink., :link reftype=hd refid=B_MERGE.merge:elink., :link reftype=hd refid=B_BDIFF.bdiff:elink., :link reftype=hd refid=B_LXB.Encodage, sommes et comparaison:elink..
:h3 res=1096 id=B_DIRCMP.dircmp
:i1.dircmp (Bash)
:p.:hp2.dircmp:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
dircmp [-d] [-s] [-w largeur] repertoire1
    repertoire2
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-d:ehp2.
:pd.Afficher seulement les entr&ea.es diff&ea.rentes
:pt.:hp2.-s:ehp2.
:pd.Cacher les fichiers identiques
:pt.:hp2.-w N:ehp2.
:pd.D&ea.finir la largeur du nom affich&ea.
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de comparer les fichiers de deux r&ea.pertoires.
:xmp.
Les fichiers sont compar&ea.s octet par octet, sans parcours r&ea.cursif.
Marques &colon. = identiques, ! diff&ea.rents, < seulement dans repertoire1,
          > seulement dans repertoire2.
:exmp.
:p.:hp7.Exemple:ehp7.
:xmp.
dircmp C&colon./SAUVE C&colon./TRAVAIL
dircmp -d REP1 REP2
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_DIFF.diff:elink., :link reftype=hd refid=B_CMP.cmp:elink., :link reftype=hd refid=B_LXB.Encodage, sommes et comparaison:elink..
:h3 res=1097 id=B_DOS2UNIX.dos2unix
:i1.dos2unix (Bash)
:p.:hp2.dos2unix:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
dos2unix [options] [fichier ...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-a:ehp2.
:pd.Toujours r&ea.&ea.crire le fichier, m&ec.me sans changement
:pt.:hp2.-b:ehp2.
:pd.Garder l'original dans un fichier .BAK
:pt.:hp2.-d:ehp2.
:pd.Convertir DOS vers Unix (d&ea.faut)
:pt.:hp2.-u:ehp2.
:pd.Convertir Unix vers DOS
:pt.:hp2.-e:ehp2.
:pd.Arr&ec.ter au premier fichier en erreur
:pt.:hp2.-f:ehp2.
:pd.Autoriser la conversion des fichiers en lecture seule
:pt.:hp2.-o:ehp2.
:pd.Remplacer l'original sans sauvegarde
:pt.:hp2.-p:ehp2.
:pd.Pr&ea.server la date et l'heure DOS
:pt.:hp2.-v:ehp2.
:pd.Afficher les fichiers trait&ea.s
:pt.:hp2.-h, --help:ehp2.
:pd.Afficher cette aide
:pt.:hp2.-V, --version:ehp2.
:pd.Afficher la version
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de convertir les sauts de ligne DOS en saut de ligne UNIX.
:p.Sans fichier &colon. de l'entr&ea.e standard vers la sortie standard.
:p.:hp7.Exemple:ehp7.
:xmp.
dos2unix SCRIPT.SH
dos2unix -b NOTES.TXT
dos2unix -u UNIX.TXT
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_FROMDOS.fromdos:elink., :link reftype=hd refid=B_TODOS.todos:elink., :link reftype=hd refid=B_TR.tr:elink., :link reftype=hd refid=B_LXB.Encodage, sommes et comparaison:elink..
:h3 res=1098 id=B_DSPLIT.dsplit
:i1.dsplit (Bash)
:p.:hp2.dsplit:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
dsplit [-q] [-size N] [fichier_entree
    [base_sortie]]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-size N:ehp2.
:pd.Taille maximale de chaque morceau en octets (1440000)
:pt.:hp2.-q:ehp2.
:pd.Mode silencieux
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de d&ea.couper un fichier volumineux en morceaux binaires num&ea.rot&ea.s.
:p.Sans base_sortie, le pr&ea.fixe utilis&ea. est x. Les morceaux sont nomm&ea.s base_sortie000, base_sortie001, etc.
:p.:hp7.Exemple:ehp7.
:xmp.
dsplit IMAGE.ISO
dsplit -size 1000000 ARCHIVE.ZIP PART
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_SPLIT.split:elink., :link reftype=hd refid=B_CAT.cat:elink., :link reftype=hd refid=B_DD.dd:elink., :link reftype=hd refid=B_LXB.Encodage, sommes et comparaison:elink..
:h3 res=1099 id=B_FROMDOS.fromdos
:i1.fromdos (Bash)
:p.:hp2.fromdos:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
fromdos [options] [fichier ...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-a:ehp2.
:pd.Toujours r&ea.&ea.crire le fichier, m&ec.me sans changement
:pt.:hp2.-b:ehp2.
:pd.Garder l'original dans un fichier .BAK
:pt.:hp2.-d:ehp2.
:pd.Convertir DOS vers Unix (d&ea.faut)
:pt.:hp2.-u:ehp2.
:pd.Convertir Unix vers DOS
:pt.:hp2.-e:ehp2.
:pd.Arr&ec.ter au premier fichier en erreur
:pt.:hp2.-f:ehp2.
:pd.Autoriser la conversion des fichiers en lecture seule
:pt.:hp2.-o:ehp2.
:pd.Remplacer l'original sans sauvegarde
:pt.:hp2.-p:ehp2.
:pd.Pr&ea.server la date et l'heure DOS
:pt.:hp2.-v:ehp2.
:pd.Afficher les fichiers trait&ea.s
:pt.:hp2.-h, --help:ehp2.
:pd.Afficher cette aide
:pt.:hp2.-V, --version:ehp2.
:pd.Afficher la version
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de convertir automatiquement les fins de ligne DOS et Unix.
:p.Sans fichier &colon. de l'entr&ea.e standard vers la sortie standard.
:p.:hp7.Exemple:ehp7.
:xmp.
fromdos SCRIPT.SH
fromdos -u NOTES.TXT
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_TODOS.todos:elink., :link reftype=hd refid=B_DOS2UNIX.dos2unix:elink., :link reftype=hd refid=B_LXB.Encodage, sommes et comparaison:elink..
:h3 res=1100 id=B_GETTEXT.gettext
:i1.gettext (Bash)
:p.:hp2.gettext:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
gettext [option] [[textdomain] msgid]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.msgid:ehp2.
:pd.Indique le MsgId
:pt.:hp2.textdomain:ehp2.
:pd.Fichier .PO (d&ea.faut &colon. variable TEXTDOMAIN)
:pt.:hp2.-h:ehp2.
:pd.Affiche l'aide de cette commande
:pt.:hp2.-V:ehp2.
:pd.Affiche la version de cette commande.
:pt.:hp2.--domain=textdomain:ehp2.
:pd.Indique le nom du domaine (g&ea.n&ea.ralement un fichier .PO)
:pt.:hp2.--help:ehp2.
:pd.Affiche l'aide de cette commande
:pt.:hp2.--version:ehp2.
:pd.Affiche la version de cette commande. Le fichier est cherch&ea. aussi dans le r&ea.pertoire TEXTDOMAINDIR.
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'afficher les traductions de langages humains natifs dans un message textuel.
:p.:hp7.Exemple:ehp7.
:xmp.
gettext --domain=MESSAGES.PO "Hello"
TEXTDOMAIN=FR.PO gettext "File"
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_PRINTF.printf:elink., :link reftype=hd refid=B_ECHO.echo:elink., :link reftype=hd refid=B_LXB.Encodage, sommes et comparaison:elink..
:h3 res=1101 id=B_HD.hd
:i1.hd (Bash)
:p.:hp2.hd:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
hd [fichier] [option]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.fichier:ehp2.
:pd.Nom du fichier &ag. afficher (aucun ou - &colon. entr&ea.e standard)
:pt.:hp2./AZTECC86:ehp2.
:pd.Mode de compatibilit&ea. Aztec C86
:pt.:hp2.-s d&ea.placement:ehp2.
:pd.D&ea.placement d'octets &ag. partir du d&ea.but
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'afficher le contenu d'un fichier en format hexad&ea.cimal.
:p.:hp7.Exemple:ehp7.
:xmp.
hd C&colon./PASCALLDR | more
hd IMAGE.BIN -s 512
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_HEXDUMP.hexdump:elink., :link reftype=hd refid=B_OD.od:elink., :link reftype=hd refid=B_LXB.Encodage, sommes et comparaison:elink..
:h3 res=1102 id=B_HEXDUMP.hexdump
:i1.hexdump (Bash)
:p.:hp2.hexdump:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
hexdump [fichier] [option]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.fichier:ehp2.
:pd.Nom du fichier &ag. afficher (aucun ou - &colon. entr&ea.e standard)
:pt.:hp2.-s d&ea.placement:ehp2.
:pd.D&ea.placement d'octets &ag. partir du d&ea.but
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'afficher le contenu d'un fichier en format hexad&ea.cimal.
:p.:hp7.Exemple:ehp7.
:xmp.
hexdump C&colon./CONFIG.SYS
hexdump DONNEES.BIN -s 256
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_HD.hd:elink., :link reftype=hd refid=B_OD.od:elink., :link reftype=hd refid=B_LXB.Encodage, sommes et comparaison:elink..
:h3 res=1103 id=B_ICONV.iconv
:i1.iconv (Bash)
:p.:hp2.iconv:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
iconv [-f format] [source] [-o destination]
    [-t format]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.source:ehp2.
:pd.Nom du fichier source (aucun ou - &colon. entr&ea.e standard)
:pt.:hp2.-f format:ehp2.
:pd.Format source (d&ea.faut &colon. 850)
:pt.:hp2.-l:ehp2.
:pd.Affiche la liste des formats
:pt.:hp2.-o destination:ehp2.
:pd.Nom du fichier destination (d&ea.faut &colon. sortie standard)
:pt.:hp2.-t format:ehp2.
:pd.Format destination (d&ea.faut &colon. 850)
:pt.:hp2.--list:ehp2.
:pd.Affiche la liste des formats Un caract&eg.re absent du format destination devient ?.
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de convertir un fichier d'un format &ag. un autre.
:p.:hp7.Exemple:ehp7.
:xmp.
iconv -f 850 -t UTF-8 TEXTE.TXT -o TEXTE.UTF
iconv -f 8859_1 -t 850 LATIN1.TXT -o DOS.TXT
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_DOS2UNIX.dos2unix:elink., :link reftype=hd refid=B_TR.tr:elink., :link reftype=hd refid=B_LXB.Encodage, sommes et comparaison:elink..
:h3 res=1104 id=B_LOOK.look
:i1.look (Bash)
:p.:hp2.look:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
look [-f] texte fichier
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.texte:ehp2.
:pd.Ce param&eg.tre permet d'indiquer le texte &ag. rechercher.
:pt.:hp2.fichier:ehp2.
:pd.Ce param&eg.tre permet d'indiquer le fichier &ag. analyser (- &colon. entr&ea.e standard)
:pt.:hp2.-f, --ignore-case:ehp2.
:pd.Ne pas tenir compte de la casse
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de rechercher les lignes commen&cc.ant par un texte sp&ea.cifi&ea..
:p.:hp7.Exemple:ehp7.
:xmp.
look abc MOTS.TXT
look -f os2 DICT.TXT
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_GREP.grep:elink., :link reftype=hd refid=B_SORT.sort:elink., :link reftype=hd refid=B_LXB.Encodage, sommes et comparaison:elink..
:h3 res=1105 id=B_MD5SUM.md5sum
:i1.md5sum (Bash)
:p.:hp2.md5sum:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
md5sum [-bv] [-c [ fichier ]]
md5sum fichier ...
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-b, --binary:ehp2.
:pd.Fichiers binaires
:pt.:hp2.-c file, --check=file:ehp2.
:pd.V&ea.rifie les sommes d'un fichier produit pr&ea.c&ea.demment
:pt.:hp2.-s string, --string=string:ehp2.
:pd.Calcule la somme d'une cha&ic.ne au lieu d'un fichier
:pt.:hp2.-t, --text:ehp2.
:pd.Fichiers texte
:pt.:hp2.-v, --verbose:ehp2.
:pd.Affichage d&ea.taill&ea.
:pt.:hp2.--help:ehp2.
:pd.Affiche cette aide
:pt.:hp2.--version:ehp2.
:pd.Affiche la version
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'effectuer la v&ea.rification et la g&ea.n&ea.ration d'un message MD5.
:p.:hp7.Exemple:ehp7.
:xmp.
md5sum ARCHIVE.ZIP
md5sum *.EXE > SOMMES.MD5
md5sum -c SOMMES.MD5
md5sum -s "texte"
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_CKSUM.cksum:elink., :link reftype=hd refid=B_SUM.sum:elink., :link reftype=hd refid=B_LXB.Encodage, sommes et comparaison:elink..
:h3 res=1106 id=B_MERGE.merge
:i1.merge (Bash)
:p.:hp2.merge:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
merge [ options ] fichier1 fichier2 fichier3
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-A:ehp2.
:pd.Conflits au style -A de diff3 (affiche aussi le texte d'origine)
:pt.:hp2.-E:ehp2.
:pd.Conflits d&ea.limit&ea.s par <<<<<<< ======= >>>>>>> (d&ea.faut)
:pt.:hp2.-e:ehp2.
:pd.Comme -E, sans avertissement en cas de conflit
:pt.:hp2.-L &ea.tiquette:ehp2.
:pd.&Ea.tiquette des marqueurs de conflit (jusqu'&ag. trois fois)
:pt.:hp2.-p:ehp2.
:pd.&Ea.crit le r&ea.sultat sur la sortie standard au lieu de fichier1
:pt.:hp2.-q:ehp2.
:pd.Mode silencieux &colon. pas d'avertissement de conflit
:pt.:hp2.-V:ehp2.
:pd.Affiche la version
:pt.:hp2.--help, /?:ehp2.
:pd.Affiche cette aide
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'effectuer la fusion de deux fichiers en un nouveau fichier.
:p.Incorpore dans fichier1 les modifications qui m&eg.nent de fichier2 &ag. fichier3.
:p.Code de retour &colon. 0 sans conflit, 1 avec conflits, 2 en cas d'erreur.
:p.:hp7.Exemple:ehp7.
:xmp.
merge MIEN.TXT ORIGINE.TXT AUTRE.TXT
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_DIFF.diff:elink., :link reftype=hd refid=B_SDIFF.sdiff:elink., :link reftype=hd refid=B_LXB.Encodage, sommes et comparaison:elink..
:h3 res=1107 id=B_OD.od
:i1.od (Bash)
:p.:hp2.od:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
od [-b|-c|-d|-o|-x] [fichier]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-b:ehp2.
:pd.Affiche les octets en octal (d&ea.faut)
:pt.:hp2.-c:ehp2.
:pd.Affiche en caract&eg.res avec &ea.chappement
:pt.:hp2.-d:ehp2.
:pd.Affiche en d&ea.cimales (mots de 16 bits)
:pt.:hp2.-o:ehp2.
:pd.Affiche en octal (mots de 16 bits)
:pt.:hp2.-x:ehp2.
:pd.Affiche en hexad&ea.cimal
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'afficher le contenu d'un fichier selon un format sp&ea.cifique.
:p.Sans fichier (ou -) &colon. entr&ea.e standard ; le d&ea.placement est en hexad&ea.cimal.
:p.:hp7.Exemple:ehp7.
:xmp.
od -x PROGRAMME.EXE | head
od -c FICHIER.TXT
echo ABC | od -b
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_HD.hd:elink., :link reftype=hd refid=B_HEXDUMP.hexdump:elink., :link reftype=hd refid=B_STRINGS.strings:elink., :link reftype=hd refid=B_LXB.Encodage, sommes et comparaison:elink..
:h3 res=1108 id=B_SDIFF.sdiff
:i1.sdiff (Bash)
:p.:hp2.sdiff:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
sdiff fichier1 fichier2
sdiff --version
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.fichier1:ehp2.
:pd.Premier fichier texte
:pt.:hp2.fichier2:ehp2.
:pd.Deuxi&eg.me fichier texte
:pt.:hp2.--version:ehp2.
:pd.Indique le num&ea.ro de la version du programme.
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de rechercher les diff&ea.rences c&oc.te &ag. c&oc.te.
:xmp.
 Marques &colon. | lignes diff&ea.rentes, < seulement dans fichier1,
           > seulement dans fichier2 (comparaison ligne &ag. ligne).
:exmp.
:p.:hp7.Exemple:ehp7.
:xmp.
sdiff ANCIEN.TXT NOUVEAU.TXT
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_DIFF.diff:elink., :link reftype=hd refid=B_CMP.cmp:elink., :link reftype=hd refid=B_LXB.Encodage, sommes et comparaison:elink..
:h3 res=1109 id=B_SPLIT.split
:i1.split (Bash)
:p.:hp2.split:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
split nombredeligne fichiersource [pr&ea.fixe]
split -l nombredeligne fichiersource [pr&ea.fixe]
:exmp.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de s&ea.parer un fichier en plusieurs fichiers.
:p.Les morceaux se nomment pr&ea.fixe.001, pr&ea.fixe.002... (pr&ea.fixe FILESPLT par d&ea.faut) ; fichiersource - &colon. entr&ea.e standard.
:p.:hp7.Exemple:ehp7.
:xmp.
split 1000 GRAND.TXT MORCEAU
split -l 500 JOURNAL.TXT
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_CSPLIT.csplit:elink., :link reftype=hd refid=B_DSPLIT.dsplit:elink., :link reftype=hd refid=B_CAT.cat:elink., :link reftype=hd refid=B_LXB.Encodage, sommes et comparaison:elink..
:h3 res=1110 id=B_STRINGS.strings
:i1.strings (Bash)
:p.:hp2.strings:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
strings [option(s)] [fichier...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.fichier:ehp2.
:pd.Fichier binaire &ag. examiner (aucun &colon. entr&ea.e standard)
:pt.:hp2.-<nombre>, -n <nombre>:ehp2.
:pd.Indique la longueur minimale d'un mot (Valeur par d&ea.faut &colon. 4).
:pt.:hp2.-o:ehp2.
:pd.Pr&ea.c&ea.der par le d&ea.placement (en octal)
:pt.:hp2.--help:ehp2.
:pd.Affiche l'aide de cette commande
:pt.:hp2.--output-separator=<chaine>:ehp2.
:pd.S&ea.parateur entre chaque cha&ic.ne de caract&eg.res
:pt.:hp2.--print-file-name:ehp2.
:pd.Affiche le nom du fichier avant le d&ea.placement
:pt.:hp2.--version:ehp2.
:pd.Demande la version de la commande
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de trouver les cha&ic.nes de caract&eg.res affichables dans un objet ou un autre fichier binaire.
:p.:hp7.Exemple:ehp7.
:xmp.
strings C&colon./BASH.EXE | more
strings -n 8 PROGRAMME.EXE
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_OD.od:elink., :link reftype=hd refid=B_HD.hd:elink., :link reftype=hd refid=B_GREP.grep:elink., :link reftype=hd refid=B_LXB.Encodage, sommes et comparaison:elink..
:h3 res=1111 id=B_SUM.sum
:i1.sum (Bash)
:p.:hp2.sum:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
sum [/?] [fichier...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2./?:ehp2.
:pd.Ce param&eg.tre permet de fournir de l'aide sur cette commande.
:pt.:hp2.fichier:ehp2.
:pd.Ce param&eg.tre permet d'indiquer le fichier &ag. v&ea.rifier (aucun ou - &colon. entr&ea.e standard)
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'afficher la sommation de chaque fichier.
:p.:hp7.Exemple:ehp7.
:xmp.
sum C&colon./CONFIG.SYS
sum *.EXE
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_CKSUM.cksum:elink., :link reftype=hd refid=B_MD5SUM.md5sum:elink., :link reftype=hd refid=B_LXB.Encodage, sommes et comparaison:elink..
:h3 res=1112 id=B_TODOS.todos
:i1.todos (Bash)
:p.:hp2.todos:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
todos [options] [fichier ...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-a:ehp2.
:pd.Toujours r&ea.&ea.crire le fichier, m&ec.me sans changement
:pt.:hp2.-b:ehp2.
:pd.Garder l'original dans un fichier .BAK
:pt.:hp2.-d:ehp2.
:pd.Convertir DOS vers Unix
:pt.:hp2.-u:ehp2.
:pd.Convertir Unix vers DOS (d&ea.faut)
:pt.:hp2.-e:ehp2.
:pd.Arr&ec.ter au premier fichier en erreur
:pt.:hp2.-f:ehp2.
:pd.Autoriser la conversion des fichiers en lecture seule
:pt.:hp2.-o:ehp2.
:pd.Remplacer l'original sans sauvegarde
:pt.:hp2.-p:ehp2.
:pd.Pr&ea.server la date et l'heure DOS
:pt.:hp2.-v:ehp2.
:pd.Afficher les fichiers trait&ea.s
:pt.:hp2.-h, --help:ehp2.
:pd.Afficher cette aide
:pt.:hp2.-V, --version:ehp2.
:pd.Afficher la version
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de convertir les fins de ligne Unix et DOS.
:p.Sans fichier &colon. de l'entr&ea.e standard vers la sortie standard.
:p.:hp7.Exemple:ehp7.
:xmp.
todos LISEZMOI.TXT
todos -d FICHIER.TXT
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_FROMDOS.fromdos:elink., :link reftype=hd refid=B_DOS2UNIX.dos2unix:elink., :link reftype=hd refid=B_LXB.Encodage, sommes et comparaison:elink..
:h3 res=1113 id=B_UUDECODE.uudecode
:i1.uudecode (Bash)
:p.:hp2.uudecode:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
uudecode [fichier_source
    [fichier_destination]]
:exmp.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'effectuer le d&ea.codage d'un fichier binaire de format UUE.
:p.Sans destination, le nom vient de la ligne begin ; source - ou absente &colon. entr&ea.e standard.
:p.:hp7.Exemple:ehp7.
:xmp.
uudecode ARCHIVE.UUE
uudecode ARCHIVE.UUE COPIE.ZIP
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_UUENCODE.uuencode:elink., :link reftype=hd refid=B_BASE64.base64:elink., :link reftype=hd refid=B_LXB.Encodage, sommes et comparaison:elink..
:h3 res=1114 id=B_UUENCODE.uuencode
:i1.uuencode (Bash)
:p.:hp2.uuencode:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
uuencode fichier_source [fichier_destination]
:exmp.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'effectuer un encodage d'un fichier binaire.
:p.Sans destination, le r&ea.sultat va dans NOM.UUE ; - &colon. sortie standard.
:p.:hp7.Exemple:ehp7.
:xmp.
uuencode ARCHIVE.ZIP ARCHIVE.UUE
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_UUDECODE.uudecode:elink., :link reftype=hd refid=B_BASE64.base64:elink., :link reftype=hd refid=B_LXB.Encodage, sommes et comparaison:elink..
:h2 res=1115 id=B_LXC.Linux &colon. Fichiers et syst&eg.me
:p.Fichiers, r&ea.pertoires, unit&ea.s, m&ea.moire, utilisateur, date et heure, impression et pagination. Ces commandes sont int&ea.gr&ea.es &ag. BASH.EXE (port&ea.es des programmes de LINUX-0) ; nom --help affiche leur aide.
:ul compact.
:li.:link reftype=hd refid=B_AC.ac:elink. &colon. statistiques du temps de connexion
:li.:link reftype=hd refid=B_ACCESS.access:elink. &colon. v&ea.rifier les droits sur un fichier
:li.:link reftype=hd refid=B_BASENAME.basename:elink. &colon. nom du fichier sans le r&ea.pertoire (ni le suffixe)
:li.:link reftype=hd refid=B_CAL.cal:elink. &colon. calendrier
:li.:link reftype=hd refid=B_CHMOD.chmod:elink. &colon. changer les attributs des fichiers
:li.:link reftype=hd refid=B_CLEAR.clear:elink. &colon. effacer l'&ea.cran
:li.:link reftype=hd refid=B_CP.cp:elink. &colon. copier des fichiers et des r&ea.pertoires
:li.:link reftype=hd refid=B_CRONTAB.crontab:elink. &colon. installer ou afficher une table cron
:li.:link reftype=hd refid=B_DATE.date:elink. &colon. afficher ou r&ea.gler la date et l'heure
:li.:link reftype=hd refid=B_DF.df:elink. &colon. espace libre des unit&ea.s
:li.:link reftype=hd refid=B_DIRCOLORS.dircolors:elink. &colon. r&ea.glages de couleurs LS_COLORS
:li.:link reftype=hd refid=B_DIRNAME.dirname:elink. &colon. r&ea.pertoire d'un chemin
:li.:link reftype=hd refid=B_DU.du:elink. &colon. espace occup&ea. par des r&ea.pertoires
:li.:link reftype=hd refid=B_ENV.env:elink. &colon. environnement, ou commande dans un environnement
:li.:link reftype=hd refid=B_FALLOCATE.fallocate:elink. &colon. allouer une plage dans un fichier
:li.:link reftype=hd refid=B_FREE.free:elink. &colon. m&ea.moire libre et utilis&ea.e
:li.:link reftype=hd refid=B_GCAL.gcal:elink. &colon. calendrier julien ou gr&ea.gorien, avec notes
:li.:link reftype=hd refid=B_GETENT.getent:elink. &colon. entr&ea.es des bases passwd, group, hosts...
:li.:link reftype=hd refid=B_GETOPT.getopt:elink. &colon. analyser les options d'une ligne de commande
:li.:link reftype=hd refid=B_GROUPS.groups:elink. &colon. groupes d'un utilisateur
:li.:link reftype=hd refid=B_HALT.halt:elink. &colon. arr&ec.ter l'ordinateur
:li.:link reftype=hd refid=B_ID.id:elink. &colon. identit&ea. de l'utilisateur et ses groupes
:li.:link reftype=hd refid=B_LASTLOG.lastlog:elink. &colon. derni&eg.re connexion des utilisateurs
:li.:link reftype=hd refid=B_LESS.less:elink. &colon. visualiser un texte en avant et en arri&eg.re
:li.:link reftype=hd refid=B_LOGNAME.logname:elink. &colon. nom de connexion
:li.:link reftype=hd refid=B_LP.lp:elink. &colon. imprimer des fichiers
:li.:link reftype=hd refid=B_LS.ls:elink. &colon. contenu des r&ea.pertoires
:li.:link reftype=hd refid=B_MKDIRHIER.mkdirhier:elink. &colon. cr&ea.er un r&ea.pertoire et ses parents
:li.:link reftype=hd refid=B_MKTEMP.mktemp:elink. &colon. cr&ea.er un fichier ou r&ea.pertoire temporaire
:li.:link reftype=hd refid=B_MORE.more:elink. &colon. afficher un texte un &ea.cran &ag. la fois
:li.:link reftype=hd refid=B_MV.mv:elink. &colon. d&ea.placer ou renommer des fichiers
:li.:link reftype=hd refid=B_REBOOT.reboot:elink. &colon. red&ea.marrer l'ordinateur
:li.:link reftype=hd refid=B_REPEAT.repeat:elink. &colon. ex&ea.cuter une commande plusieurs fois
:li.:link reftype=hd refid=B_RM.rm:elink. &colon. supprimer des fichiers ou des r&ea.pertoires
:li.:link reftype=hd refid=B_RMDIR.rmdir:elink. &colon. supprimer des r&ea.pertoires vides
:li.:link reftype=hd refid=B_SLEEP.sleep:elink. &colon. attendre un nombre de secondes
:li.:link reftype=hd refid=B_STAT.stat:elink. &colon. informations sur des fichiers
:li.:link reftype=hd refid=B_TOUCH.touch:elink. &colon. cr&ea.er un fichier ou changer sa date
:li.:link reftype=hd refid=B_TREE.tree:elink. &colon. arbre des r&ea.pertoires
:li.:link reftype=hd refid=B_UNAME.uname:elink. &colon. informations sur le syst&eg.me
:li.:link reftype=hd refid=B_UNLINK.unlink:elink. &colon. supprimer un fichier
:li.:link reftype=hd refid=B_WHICH.which:elink. &colon. localiser une commande
:li.:link reftype=hd refid=B_ZFORCE.zforce:elink. &colon. ajouter .gz aux fichiers gzip
:eul.
:h3 res=1116 id=B_AC.ac
:i1.ac (Bash)
:p.:hp2.ac:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
AC [options] [utilisateur]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-d, --daily-totals:ehp2.
:pd.Affiche les totaux quotidiens
:pt.:hp2.-p, --individual-totals:ehp2.
:pd.Affiche les totaux individuels
:pt.:hp2.-f, --file <fichier>:ehp2.
:pd.Utilise un fichier wtmp alternatif
:pt.:hp2.-z, --print-zeros:ehp2.
:pd.Affiche les entr&ea.es nulles
:pt.:hp2.-V, --version:ehp2.
:pd.Affiche les informations version
:pt.:hp2.-h, --help:ehp2.
:pd.Affiche l'aide de cette commande
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'afficher les statistiques de temps de connexions d'un utilisateur.
:p.Fichier par d&ea.faut &colon. C&colon.\VAR\LOG\WTMP (format wtmp de Linux) ; les dur&ea.es sont en heures.
:p.:hp7.Exemple:ehp7.
:xmp.
ac
ac -d
ac -p
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_LASTLOG.lastlog:elink., :link reftype=hd refid=B_LXC.Fichiers et syst&eg.me:elink..
:h3 res=1117 id=B_ACCESS.access
:i1.access (Bash)
:p.:hp2.access:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ACCESS mode fichier
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.mode:ehp2.
:pd.Indique r (lecture), w (&ea.criture), x (ex&ea.cutable), f (existence)
:pt.:hp2.fichier:ehp2.
:pd.Le nom du fichier &ag. v&ea.rifier
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de v&ea.rifier si un fichier est disponible pour les actions sp&ea.cifi&ea.s avec les modes de lecture (r), d'&ea.criture (w) ou d'ex&ea.cution (x).
:p.Code de retour &colon. 0 acc&eg.s autoris&ea., 255 refus&ea., 2 fichier introuvable ou mode invalide.
:p.:hp7.Exemple:ehp7.
:xmp.
access r C&colon./CONFIG.SYS &amp.&amp. echo lisible
access w NOTES.TXT || echo "lecture seule"
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_TEST.test:elink., :link reftype=hd refid=B_CHMOD.chmod:elink., :link reftype=hd refid=B_STAT.stat:elink., :link reftype=hd refid=B_LXC.Fichiers et syst&eg.me:elink..
:h3 res=1118 id=B_BASENAME.basename
:i1.basename (Bash)
:p.:hp2.basename:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
basename chemin [suffixe]
:exmp.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de retourner le nom du fichier seulement.
:p.:hp7.Exemple:ehp7.
:xmp.
basename C&colon./PASCAL/BONJOUR.PAS
basename RAPPORT.TXT .TXT
for f in *.PAS; do echo $(basename $f .PAS); done
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_DIRNAME.dirname:elink., :link reftype=hd refid=B_LXC.Fichiers et syst&eg.me:elink..
:h3 res=1119 id=B_CAL.cal
:i1.cal (Bash)
:p.:hp2.cal:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
CAL [/h] [/y<aaaa> | <[aaaa-]mm> | mois ann&ea.e
    | ann&ea.e | -y]
:exmp.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'afficher un calendrier.
:xmp.
 /yAAAA, ann&ea.e, -y   Les douze mois d'une ann&ea.e (-y &colon. l'ann&ea.e courante)
 mm, AAAA-mm         Un mois (de l'ann&ea.e courante)
 mois ann&ea.e          Un mois d'une ann&ea.e
:exmp.
:p.:hp7.Exemple:ehp7.
:xmp.
cal
cal 2027
cal 12 2026
cal -y
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_GCAL.gcal:elink., :link reftype=hd refid=B_DATE.date:elink., :link reftype=hd refid=B_LXC.Fichiers et syst&eg.me:elink..
:h3 res=1120 id=B_CHMOD.chmod
:i1.chmod (Bash)
:p.:hp2.chmod:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
CHMOD [-v|-c|--quiet] fichiers [+/-rsha]
CHMOD [-v|-c|--quiet] mode fichiers
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-v:ehp2.
:pd.Affiche les d&ea.tails
:pt.:hp2.-c:ehp2.
:pd.Affiche les fichiers modifi&ea.s
:pt.:hp2.--quiet:ehp2.
:pd.Ne pas afficher les messages d'erreurs
:pt.:hp2.--verbose:ehp2.
:pd.Affiche les d&ea.tails
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de changer le mode des fichiers.
:xmp.
  r - Lecture seulement
  a - Archive
  s - Syst&eg.me
  h - Cacher
  +w / -w, u+w, a-w, 644, 444... &colon. &ea.criture permise ou lecture seule
  (sans mode &colon. affiche les attributs)
:exmp.
:p.:hp7.Exemple:ehp7.
:xmp.
chmod A.TXT
chmod A.TXT +r
chmod -v 644 NOTES.TXT
chmod a-w *.PAS
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_LS.ls:elink., :link reftype=hd refid=B_STAT.stat:elink., :link reftype=hd refid=B_UMASK.umask:elink., :link reftype=hd refid=B_LXC.Fichiers et syst&eg.me:elink..
:h3 res=1121 id=B_CLEAR.clear
:i1.clear (Bash)
:p.:hp2.clear:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
CLEAR [/?] [-x]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2./?:ehp2.
:pd.Ce param&eg.tre permet d'afficher l'aide sur cette commande
:pt.:hp2.-x:ehp2.
:pd.Ne pas effacer l'historique de d&ea.filement (sans effet ici)
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'effacer l'&ea.cran.
:p.:hp7.Exemple:ehp7.
:xmp.
clear
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_LXC.Fichiers et syst&eg.me:elink..
:h3 res=1122 id=B_CP.cp
:i1.cp (Bash)
:p.:hp2.cp:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
cp [-h] [-v] [-r] [-f] [-i] [-n] [-p]
    source... destination
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-h:ehp2.
:pd.Ce param&eg.tre permet d'afficher l'aide sur cette commande
:pt.:hp2.-v:ehp2.
:pd.Ce param&eg.tre permet d'afficher les d&ea.tails
:pt.:hp2.-r, -R:ehp2.
:pd.Copier les r&ea.pertoires et leur contenu (r&ea.cursif)
:pt.:hp2.-f:ehp2.
:pd.Remplacer aussi les fichiers en lecture seule
:pt.:hp2.-i:ehp2.
:pd.Demander avant de remplacer un fichier
:pt.:hp2.-n:ehp2.
:pd.Ne jamais remplacer un fichier existant
:pt.:hp2.-p:ehp2.
:pd.Garder la date et l'heure des fichiers
:pt.:hp2.-a:ehp2.
:pd.Comme -r -p
:pt.:hp2.source:ehp2.
:pd.Ce param&eg.tre permet d'indiquer le ou les fichiers source
:pt.:hp2.destination:ehp2.
:pd.Ce param&eg.tre permet d'indiquer le fichier ou le r&ea.pertoire destination
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'effectuer la copie de fichier vers un autre emplacement.
:p.:hp7.Exemple:ehp7.
:xmp.
cp A.TXT B.TXT
cp *.PAS C&colon./SAUVE
cp -r C&colon./PROJET D&colon./COPIE
cp -i -v NOTES.TXT C&colon./DOCS
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_MV.mv:elink., :link reftype=hd refid=B_RM.rm:elink., :link reftype=hd refid=B_DD.dd:elink., :link reftype=hd refid=B_LXC.Fichiers et syst&eg.me:elink..
:h3 res=1123 id=B_CRONTAB.crontab
:i1.crontab (Bash)
:p.:hp2.crontab:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
crontab [-u utilisateur] fichier
crontab [-u utilisateur] [-l | -r | -e] [-i]
    [-s]
crontab -c r&ea.pertoire
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-u UTILISATEUR:ehp2.
:pd.Choisir le propri&ea.taire de la table
:pt.:hp2.-l:ehp2.
:pd.Afficher la table courante
:pt.:hp2.-r, -d:ehp2.
:pd.Supprimer la table courante
:pt.:hp2.-e:ehp2.
:pd.Modifier avec l'&ea.diteur int&ea.gr&ea. (une ligne . termine)
:pt.:hp2.-i:ehp2.
:pd.Confirmer avant la suppression
:pt.:hp2.-s:ehp2.
:pd.Ajouter MLS_LEVEL depuis l'environnement
:pt.:hp2.-c REP:ehp2.
:pd.Choisir le r&ea.pertoire d'entreposage
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'installer, d'afficher, de modifier ou de supprimer une table cron.
:p.Le nom - lit la table de remplacement depuis l'entr&ea.e standard. R&ea.pertoire par d&ea.faut &colon. CRONTAB_DIR, sinon C&colon.\CRONTABS (table UTILISATEUR.tab). OS2-Zero n'a pas de d&ea.mon cron &colon. les tables sont seulement entrepos&ea.es.
:p.:hp7.Exemple:ehp7.
:xmp.
crontab -l
crontab TACHES.TXT
crontab -r
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_SLEEP.sleep:elink., :link reftype=hd refid=B_REPEAT.repeat:elink., :link reftype=hd refid=B_LXC.Fichiers et syst&eg.me:elink..
:h3 res=1124 id=B_DATE.date
:i1.date (Bash)
:p.:hp2.date:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
date [-u] [-d date] [-s date] [-t
    minutes-ouest] [-a ajustement] [+format]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-u:ehp2.
:pd.Interpr&ea.ter et afficher la valeur en UTC
:pt.:hp2.-d DATE:ehp2.
:pd.Afficher une date analys&ea.e sans changer l'horloge
:pt.:hp2.-s DATE:ehp2.
:pd.R&ea.gler la date et l'heure du syst&eg.me
:pt.:hp2.-n:ehp2.
:pd.Avec -s &colon. ne pas changer l'horloge
:pt.:hp2.-t MINUTES:ehp2.
:pd.D&ea.finir le d&ea.calage ouest pour %z et %s
:pt.:hp2.-a AJUST:ehp2.
:pd.Ajouter un d&ea.calage en secondes (ex. -a 3600, -a -1.5)
:pt.:hp2.+FORMAT:ehp2.
:pd.Formater avec les conversions strftime (%Y %m %d %H %M %S %a %b %j %s...)
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'afficher ou de r&ea.gler la date et l'heure du syst&eg.me.
:p.Formes de date &colon. AAAAMMJJ[hh[mm[ss]]], AAAA-MM-JJ [hh&colon.mm[&colon.ss]], MM/JJ/AA, @secondes. Prend en charge les conversions de calendrier, heure, semaine et epoch.
:p.:hp7.Exemple:ehp7.
:xmp.
date
date +%Y-%m-%d
date -d 2026-12-25 +%A
date -s "2026-01-01 08&colon.00"
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_CAL.cal:elink., :link reftype=hd refid=B_GCAL.gcal:elink., :link reftype=hd refid=B_TOUCH.touch:elink., :link reftype=hd refid=C_DATE.DATE (OS/2):elink., :link reftype=hd refid=B_LXC.Fichiers et syst&eg.me:elink..
:h3 res=1125 id=B_DF.df
:i1.df (Bash)
:p.:hp2.df:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
df [-h] [-k] [unit&ea.&colon....]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-h:ehp2.
:pd.Tailles lisibles (K, M, G), par d&ea.faut
:pt.:hp2.-k:ehp2.
:pd.Tailles en blocs de 1 Ko unit&ea.&colon.  Les unit&ea.s &ag. afficher (sinon C&colon. &ag. Z&colon.)
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'afficher l'espace libre sur les syst&eg.mes de fichiers.
:p.:hp7.Exemple:ehp7.
:xmp.
df
df -h
df C&colon. D&colon.
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_DU.du:elink., :link reftype=hd refid=B_FREE.free:elink., :link reftype=hd refid=B_LXC.Fichiers et syst&eg.me:elink..
:h3 res=1126 id=B_DIRCOLORS.dircolors
:i1.dircolors (Bash)
:p.:hp2.dircolors:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
dircolors [-b|-c|-p] [fichier ...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-b, --sh, --bourne-shell:ehp2.
:pd.Produire la syntaxe Bourne shell
:pt.:hp2.-c, --csh, --c-shell:ehp2.
:pd.Produire la syntaxe C shell
:pt.:hp2.-p, --print-database:ehp2.
:pd.Afficher la base de couleurs int&ea.gr&ea.e
:pt.:hp2.-q:ehp2.
:pd.Ne pas signaler les fichiers illisibles
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de g&ea.n&ea.rer les r&ea.glages de couleurs LS_COLORS.
:p.Sans fichier, utilise la base int&ea.gr&ea.e (eval "$(dircolors)" fixe LS_COLORS).
:p.:hp7.Exemple:ehp7.
:xmp.
dircolors
eval $(dircolors -b)
dircolors -p > COULEURS.TXT
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_LS.ls:elink., :link reftype=hd refid=B_LXC.Fichiers et syst&eg.me:elink..
:h3 res=1127 id=B_DIRNAME.dirname
:i1.dirname (Bash)
:p.:hp2.dirname:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
DIRNAME chemin... [-z]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-z:ehp2.
:pd.S&ea.parer les r&ea.sultats par le caract&eg.re nul (au lieu d'une fin de ligne)
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de retourner le r&ea.pertoire d'un chemin.
:p.:hp7.Exemple:ehp7.
:xmp.
dirname C&colon./PASCAL/BONJOUR.PAS
cd "$(dirname "$0")"
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_BASENAME.basename:elink., :link reftype=hd refid=B_PWD.pwd:elink., :link reftype=hd refid=B_LXC.Fichiers et syst&eg.me:elink..
:h3 res=1128 id=B_DU.du
:i1.du (Bash)
:p.:hp2.du:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
DU [option] [r&ea.pertoire|fichier...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-a, --all:ehp2.
:pd.Affiche aussi chaque fichier
:pt.:hp2.-b:ehp2.
:pd.Affiche la taille en octets
:pt.:hp2.--bytes:ehp2.
:pd.Affiche la taille en octets
:pt.:hp2.-c:ehp2.
:pd.Ajoute une ligne du total g&ea.n&ea.ral
:pt.:hp2.-d N:ehp2.
:pd.Profondeur maximale affich&ea.e (--max-depth=N)
:pt.:hp2.-h:ehp2.
:pd.Affiche une taille lisible pour un humain (exemple&colon. 1K, 234M, 2G,...)
:pt.:hp2.--help:ehp2.
:pd.Affiche de l'aide sur cette commande
:pt.:hp2.--human-readable:ehp2.
:pd.Affiche une taille lisible pour un humain (exemple&colon. 1K, 234M, 2G,...)
:pt.:hp2.-s:ehp2.
:pd.Affiche seulement le total
:pt.:hp2.--summarize:ehp2.
:pd.Affiche seulement le total
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de comptabiliser l'espace occup&ea. par un r&ea.pertoire et ses enfants.
:p.r&ea.pertoire        Emplacement o&ug. effectuer la comptabilisation
:p.Sans -b ni -h, les tailles sont en Ko (chaque fichier arrondi au Ko).
:p.:hp7.Exemple:ehp7.
:xmp.
du
du -h C&colon./PASCAL
du -s -h *
du -d 1 C&colon./
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_DF.df:elink., :link reftype=hd refid=B_LS.ls:elink., :link reftype=hd refid=B_TREE.tree:elink., :link reftype=hd refid=B_LXC.Fichiers et syst&eg.me:elink..
:h3 res=1129 id=B_ENV.env
:i1.env (Bash)
:p.:hp2.env:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ENV [/?] [-p] [-0] [-i] [-u NOM]
    [NOM=valeur...] [commande [param&eg.tres]]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2./?:ehp2.
:pd.Ce param&eg.tre permet d'afficher l'aide sur cette commande
:pt.:hp2.-p:ehp2.
:pd.Ce param&eg.tre permet d'effectuer une pause entre chaque page
:pt.:hp2.-0:ehp2.
:pd.Terminer chaque ligne par le caract&eg.re nul
:pt.:hp2.-i:ehp2.
:pd.Commencer avec un environnement vide
:pt.:hp2.-u NOM:ehp2.
:pd.Retirer la variable NOM de l'environnement
:pt.:hp2.NOM=val:ehp2.
:pd.Fixer une variable pour la commande
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de fixer ou demander le contenu des variables d'environnement du syst&eg.me d'exploitation.
:p.:hp7.Exemple:ehp7.
:xmp.
env
env LANGUAGE=EN ls --help
env -u TEMP CMD.EXE /C SET
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_EXPORT.export:elink., :link reftype=hd refid=B_SET.set:elink., :link reftype=hd refid=B_LXC.Fichiers et syst&eg.me:elink..
:h3 res=1130 id=B_FALLOCATE.fallocate
:i1.fallocate (Bash)
:p.:hp2.fallocate:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
FALLOCATE [options] fichier
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-h, --help:ehp2.
:pd.Afficher cette aide
:pt.:hp2.-V, --version:ehp2.
:pd.Afficher la version
:pt.:hp2.-l, --length N:ehp2.
:pd.Taille de la plage, en octets (suffixes K, M, G)
:pt.:hp2.-o, --offset N:ehp2.
:pd.Position de la plage, en octets
:pt.:hp2.-n, --keep-size:ehp2.
:pd.Ne pas modifier la longueur du fichier
:pt.:hp2.-p, --punch-hole:ehp2.
:pd.Remplacer par des z&ea.ros dans la plage existante
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'allouer une plage dans un fichier.
:p.Limites &colon. pas de r&ea.servation creuse, la plage est remplie de z&ea.ros ; punch-hole &ea.crit des z&ea.ros mais ne lib&eg.re pas les blocs du disque.
:p.:hp7.Exemple:ehp7.
:xmp.
fallocate -l 1M DISQUE.IMG
fallocate -o 512 -l 512 -p DISQUE.IMG
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_DD.dd:elink., :link reftype=hd refid=B_TOUCH.touch:elink., :link reftype=hd refid=B_LXC.Fichiers et syst&eg.me:elink..
:h3 res=1131 id=B_FREE.free
:i1.free (Bash)
:p.:hp2.free:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
FREE [/?] [-b|-k|-m|-g] [-t]
FREE unite&colon.
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.unite&colon.:ehp2.
:pd.Affiche les statistiques d'un unit&ea. (style 4DOS)
:pt.:hp2.-b:ehp2.
:pd.Affiche les statistiques en octets (style Linux)
:pt.:hp2.-k:ehp2.
:pd.Affiche les statistiques en kibioctets (style Linux)
:pt.:hp2.--kibi:ehp2.
:pd.Affiche les statistiques en kibioctets (style Linux)
:pt.:hp2.--kilo:ehp2.
:pd.Affiche les statistiques en kilooctets (style Linux)
:pt.:hp2.-m:ehp2.
:pd.Affiche les statistiques en m&ea.bioctets (style Linux)
:pt.:hp2.--mebi:ehp2.
:pd.Affiche les statistiques en m&ea.bioctets (style Linux)
:pt.:hp2.--mega:ehp2.
:pd.Affiche les statistiques en m&ea.gaoctets (style Linux)
:pt.:hp2.-g:ehp2.
:pd.Affiche les statistiques en gibioctets (style Linux)
:pt.:hp2.--gibi:ehp2.
:pd.Affiche les statistiques en gibioctets (style Linux)
:pt.:hp2.--giga:ehp2.
:pd.Affiche les statistiques en gigaoctets (style Linux)
:pt.:hp2.-t:ehp2.
:pd.Ajoute une ligne de total
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de demander les ressources de disponible (style Linux) ou les statistiques d'un unit&ea. de disque (style 4DOS)
:p.OS2-Zero n'a pas de fichier d'&ea.change &colon. la ligne &Ea.change est &ag. z&ea.ro.
:p.:hp7.Exemple:ehp7.
:xmp.
free
free -m -t
free C&colon.
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_DF.df:elink., :link reftype=hd refid=B_UNAME.uname:elink., :link reftype=hd refid=C_MEM.MEM (OS/2):elink., :link reftype=hd refid=B_LXC.Fichiers et syst&eg.me:elink..
:h3 res=1132 id=B_GCAL.gcal
:i1.gcal (Bash)
:p.:hp2.gcal:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
GCAL [options] [mois [ann&ea.e]] [@fichier-notes]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-g:ehp2.
:pd.Calendrier gr&ea.gorien (d&ea.faut)
:pt.:hp2.-j:ehp2.
:pd.Calendrier julien
:pt.:hp2.-m:ehp2.
:pd.Semaines commen&cc.ant lundi (d&ea.faut)
:pt.:hp2.-s:ehp2.
:pd.Semaines commen&cc.ant dimanche
:pt.:hp2.-y ANNEE:ehp2.
:pd.Afficher les douze mois de l'ann&ea.e %AAAA-MM-JJ Afficher le mois de la date indiqu&ea.e @fichier    Notes au format AAAA-MM-JJ texte
:pt.:hp2.-h, --help:ehp2.
:pd.Afficher cette aide
:pt.:hp2.-V, --version:ehp2.
:pd.Afficher la version
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'afficher un calendrier julien ou gr&ea.gorien.
:p.:hp7.Exemple:ehp7.
:xmp.
gcal
gcal -y 2027
gcal -j 2 1752
gcal 12 2026 @NOTES.TXT
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_CAL.cal:elink., :link reftype=hd refid=B_DATE.date:elink., :link reftype=hd refid=B_LXC.Fichiers et syst&eg.me:elink..
:h3 res=1133 id=B_GETENT.getent
:i1.getent (Bash)
:p.:hp2.getent:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
GETENT [option] database [key]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.database:ehp2.
:pd.Indique le nom de la base de donn&ea.es (passwd, group, hosts, shells...).
:pt.:hp2.key:ehp2.
:pd.Indique le nom de la clef &ag. rechercher.
:pt.:hp2.--help:ehp2.
:pd.Affiche l'aide sur cette commande.
:pt.:hp2.--output&colon.format:ehp2.
:pd.Formatage de sortie &colon. CSV, HTML, TSV ou XML.
:pt.:hp2.--version:ehp2.
:pd.Indique la version de la commande.
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de demander les entr&ea.es de la base de donn&ea.es administrative.
:p.Les bases sont lues dans C&colon.\ETC (variable ETC) ; sans fichier, passwd, group, hosts et shells d&ea.crivent l'utilisateur unique d'OS2-Zero.
:p.:hp7.Exemple:ehp7.
:xmp.
getent passwd
getent hosts localhost
getent --output&colon.CSV group
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_ID.id:elink., :link reftype=hd refid=B_USERADD.useradd:elink., :link reftype=hd refid=B_LXC.Fichiers et syst&eg.me:elink..
:h3 res=1134 id=B_GETOPT.getopt
:i1.getopt (Bash)
:p.:hp2.getopt:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
GETOPT [-a] [-qQTu] [-o optstring] [-l
    longopts]
[-n progname] [-s shell] [--] optstring
    parametres
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-a, --alternative:ehp2.
:pd.Autoriser les options longues -nom
:pt.:hp2.-l, --longoptions:ehp2.
:pd.LISTE D&ea.finir les options longues
:pt.:hp2.-n, --name NOM:ehp2.
:pd.Nom utilis&ea. pour les erreurs
:pt.:hp2.-o, --options CHAINE:ehp2.
:pd.D&ea.finir les options courtes
:pt.:hp2.-q, --quiet:ehp2.
:pd.Supprimer les diagnostics
:pt.:hp2.-Q, --quiet-output:ehp2.
:pd.Ne rien &ea.crire en sortie normale
:pt.:hp2.-s, --shell SHELL:ehp2.
:pd.Conventions de citation sh ou csh
:pt.:hp2.-T, --test:ehp2.
:pd.Afficher la version et retourner 4
:pt.:hp2.-u, --unquoted:ehp2.
:pd.Ne pas citer les arguments
:pt.:hp2.-h, --help:ehp2.
:pd.Afficher cette aide
:pt.:hp2.-V, --version:ehp2.
:pd.Afficher la version
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'analyser les options d'une ligne de commande.
:p.:hp7.Exemple:ehp7.
:xmp.
getopt -o vo&colon. -- -v -o sortie.txt fichier
set -- $(getopt -o ab&colon. -- "$@")
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_GETOPTS.getopts:elink., :link reftype=hd refid=B_SET.set:elink., :link reftype=hd refid=B_LXC.Fichiers et syst&eg.me:elink..
:h3 res=1135 id=B_GROUPS.groups
:i1.groups (Bash)
:p.:hp2.groups:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
GROUPS [utilisateur...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.--help:ehp2.
:pd.Affiche l'aide de cette commande.
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'afficher les groupes d'un utilisateur.
:p.utilisateur Indique le nom de l'utilisateur
:p.Bases &colon. C&colon.\ETC\PASSWD et C&colon.\ETC\GROUP (sinon le groupe users de l'utilisateur unique).
:p.:hp7.Exemple:ehp7.
:xmp.
groups
groups marie
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_ID.id:elink., :link reftype=hd refid=B_GETENT.getent:elink., :link reftype=hd refid=B_GROUPDEL.groupdel:elink., :link reftype=hd refid=B_LXC.Fichiers et syst&eg.me:elink..
:h3 res=1136 id=B_HALT.halt
:i1.halt (Bash)
:p.:hp2.halt:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
HALT [option]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-p:ehp2.
:pd.Mettre l'ordinateur hors tension (par d&ea.faut)
:pt.:hp2.-r:ehp2.
:pd.Red&ea.marrer l'ordinateur
:pt.:hp2.--help:ehp2.
:pd.Affiche l'aide de cette commande
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'arr&ec.ter l'ordinateur.
:p.:hp7.Exemple:ehp7.
:xmp.
halt
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_REBOOT.reboot:elink., :link reftype=hd refid=B_LXC.Fichiers et syst&eg.me:elink..
:h3 res=1137 id=B_ID.id
:i1.id (Bash)
:p.:hp2.id:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
id [OPTION]... [utilisateur]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-g:ehp2.
:pd.Affiche uniquement l'ID de groupe effectif
:pt.:hp2.-G:ehp2.
:pd.Affiche tous les ID de groupe
:pt.:hp2.-u:ehp2.
:pd.Affiche uniquement l'ID de l'utilisateur effectif
:pt.:hp2.-n:ehp2.
:pd.Avec -u, -g ou -G &colon. les noms au lieu des num&ea.ros
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'afficher les informations d'utilisateur ou de groupe pour l'utilisateur sp&ea.cifi&ea. ou (quand il est omis) pour l'utilisateur courant.
:p.utilisateur Indique le nom de l'utilisateur
:p.Les bases sont C&colon.\ETC\PASSWD et C&colon.\ETC\GROUP (variable ETC) ; sans elles, OS2-Zero a un seul utilisateur (uid 1000, groupe users).
:p.:hp7.Exemple:ehp7.
:xmp.
id
id -u
id -n -G
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_GROUPS.groups:elink., :link reftype=hd refid=B_LOGNAME.logname:elink., :link reftype=hd refid=B_GETENT.getent:elink., :link reftype=hd refid=B_LXC.Fichiers et syst&eg.me:elink..
:h3 res=1138 id=B_LASTLOG.lastlog
:i1.lastlog (Bash)
:p.:hp2.lastlog:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
LASTLOG [-u utilisateur] [-f fichier]
    [utilisateur]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-f fichier:ehp2.
:pd.Fichier lastlog (d&ea.faut &colon. C&colon.\VAR\LOG\LASTLOG)
:pt.:hp2.--help:ehp2.
:pd.Affiche l'aide de cette commande.
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'afficher la derni&eg.re connexion d'un utilisateur sp&ea.cifi&ea. ou de tous les utilisateurs.
:p.utilisateur Indique le nom de l'utilisateur
:p.:hp7.Exemple:ehp7.
:xmp.
lastlog
lastlog -u marie
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_AC.ac:elink., :link reftype=hd refid=B_ID.id:elink., :link reftype=hd refid=B_LXC.Fichiers et syst&eg.me:elink..
:h3 res=1139 id=B_LESS.less
:i1.less (Bash)
:p.:hp2.less:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
LESS [--endoffile] [nomdufichier]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.--endoffile:ehp2.
:pd.Ce param&eg.tre permet d'indiquer qu'il faut partir de la fin (aussi -eof)
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de visualiser un fichier page par page, en avant et en arri&eg.re.
:p.Touches &colon. Espace/PgDn page suivante, b/PgUp page pr&ea.c&ea.dente, Entr&ea.e/j/Bas ligne suivante, k/Haut ligne pr&ea.c&ea.dente, g/D&ea.but d&ea.but, G/Fin fin, Gauche/Droite d&ea.filement horizontal, /motif recherche, n suivant, q ou &Ea.chap quitter. Sans fichier, l'entr&ea.e standard est affich&ea.e (ex. ls -l | less).
:p.:hp7.Exemple:ehp7.
:xmp.
less JOURNAL.TXT
ls -lR C&colon./ | less
less --endoffile JOURNAL.TXT
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_MORE.more:elink., :link reftype=hd refid=B_TAIL.tail:elink., :link reftype=hd refid=B_LXC.Fichiers et syst&eg.me:elink..
:h3 res=1140 id=B_LOGNAME.logname
:i1.logname (Bash)
:p.:hp2.logname:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
LOGNAME
:exmp.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de demander le nom de connexion.
:p.:hp7.Exemple:ehp7.
:xmp.
logname
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_ID.id:elink., :link reftype=hd refid=B_GROUPS.groups:elink., :link reftype=hd refid=B_LXC.Fichiers et syst&eg.me:elink..
:h3 res=1141 id=B_LP.lp
:i1.lp (Bash)
:p.:hp2.lp:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
LP [-d destination] [-n copies] [-s]
    [fichier...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-d dest:ehp2.
:pd.Imprimante ou fichier de destination (d&ea.faut &colon. PRN)
:pt.:hp2.-n N:ehp2.
:pd.Nombre de copies
:pt.:hp2.-s:ehp2.
:pd.Ne pas afficher le compte rendu
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'imprimer le contenu du fichier.
:p.Sans fichier (ou avec -), l'entr&ea.e standard est imprim&ea.e.
:p.:hp7.Exemple:ehp7.
:xmp.
lp RAPPORT.TXT
lp -n 2 LETTRE.TXT
ls -l | lp -d C&colon./LISTE.PRN
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_PR.pr:elink., :link reftype=hd refid=B_CAT.cat:elink., :link reftype=hd refid=B_LXC.Fichiers et syst&eg.me:elink..
:h3 res=1142 id=B_LS.ls
:i1.ls (Bash)
:p.:hp2.ls:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ls [OPTIONS] [nom ...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-a:ehp2.
:pd.Afficher tous les fichiers, y compris les fichiers cach&ea.s
:pt.:hp2.-A:ehp2.
:pd.Afficher presque tous les fichiers, sauf . et ..
:pt.:hp2.-B:ehp2.
:pd.Ignorer les fichiers de sauvegarde se terminant par ~
:pt.:hp2.-d:ehp2.
:pd.Afficher les informations sur le r&ea.pertoire lui-m&ec.me
:pt.:hp2.-F:ehp2.
:pd.Ajouter un caract&eg.re sp&ea.cial aux fichiers selon leur type
:pt.:hp2.-h:ehp2.
:pd.Avec -l, tailles lisibles (1K, 234M, 2G)
:pt.:hp2.-i:ehp2.
:pd.Afficher le num&ea.ro (inode) des fichiers
:pt.:hp2.-l:ehp2.
:pd.Afficher les fichiers en format long
:pt.:hp2.-m:ehp2.
:pd.Afficher les fichiers s&ea.par&ea.s par des virgules
:pt.:hp2.-n:ehp2.
:pd.Afficher les num&ea.ros d'utilisateur et de groupe
:pt.:hp2.-p:ehp2.
:pd.Ajouter un / aux r&ea.pertoires
:pt.:hp2.-q:ehp2.
:pd.Remplacer les caract&eg.res non imprimables par des ?
:pt.:hp2.-Q:ehp2.
:pd.Mettre les noms de fichiers entre guillemets
:pt.:hp2.-R:ehp2.
:pd.Afficher les r&ea.pertoires de mani&eg.re r&ea.cursive
:pt.:hp2.-r:ehp2.
:pd.Trier dans l'ordre inverse
:pt.:hp2.-S:ehp2.
:pd.Trier par taille
:pt.:hp2.-s:ehp2.
:pd.Afficher la taille des fichiers en blocs de 1 Ko
:pt.:hp2.-t:ehp2.
:pd.Trier par date de modification
:pt.:hp2.-U:ehp2.
:pd.Ne pas trier (ordre du r&ea.pertoire)
:pt.:hp2.-X:ehp2.
:pd.Trier par extension
:pt.:hp2.-x:ehp2.
:pd.Afficher les fichiers en lignes
:pt.:hp2.-C:ehp2.
:pd.Afficher les fichiers en colonnes
:pt.:hp2.-1:ehp2.
:pd.Afficher un fichier par ligne
:pt.:hp2.-w colonnes:ehp2.
:pd.Indique la largeur de l'&ea.cran
:pt.:hp2.-T colonnes:ehp2.
:pd.Indique la taille des tabulations
:pt.:hp2.-I motif:ehp2.
:pd.Ignore les fichiers correspondant au motif
:pt.:hp2.--all:ehp2.
:pd.Tous les fichiers, y compris les fichiers cach&ea.s
:pt.:hp2.--almost-all:ehp2.
:pd.Presque tous les fichiers, sauf . et ..
:pt.:hp2.--ignore-backups:ehp2.
:pd.Ignore les fichiers se terminant par ~
:pt.:hp2.--classify:ehp2.
:pd.Ajouter un caract&eg.re selon le type
:pt.:hp2.--directory:ehp2.
:pd.Le r&ea.pertoire lui-m&ec.me
:pt.:hp2.--format=FORMAT:ehp2.
:pd.long, commas, across, vertical, single-column
:pt.:hp2.--sort=ORDRE:ehp2.
:pd.none, time, size, extension
:pt.:hp2.--ignore=MOTIF:ehp2.
:pd.Ignore les fichiers correspondant au motif
:pt.:hp2.--width=COLONNES:ehp2.
:pd.Indique la largeur de l'&ea.cran
:pt.:hp2.--recursive:ehp2.
:pd.Afficher les r&ea.pertoires de mani&eg.re r&ea.cursive
:pt.:hp2.--reverse:ehp2.
:pd.Trier dans l'ordre inverse
:pt.:hp2.--size:ehp2.
:pd.Afficher la taille en blocs
:pt.:hp2.--inode:ehp2.
:pd.Afficher le num&ea.ro des fichiers
:pt.:hp2.--full-time:ehp2.
:pd.Afficher l'heure compl&eg.te de modification
:pt.:hp2.--help:ehp2.
:pd.Afficher l'aide
:pt.:hp2.--version:ehp2.
:pd.Afficher la version
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'afficher le contenu des r&ea.pertoires.
:p.:hp7.Exemple:ehp7.
:xmp.
ls
ls -l C&colon./PASCAL
ls -la *.TXT
ls -lS | head
ls -R C&colon./TRAVAIL
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_TREE.tree:elink., :link reftype=hd refid=B_DU.du:elink., :link reftype=hd refid=B_STAT.stat:elink., :link reftype=hd refid=B_DIRCOLORS.dircolors:elink., :link reftype=hd refid=B_LXC.Fichiers et syst&eg.me:elink..
:h3 res=1143 id=B_MKDIRHIER.mkdirhier
:i1.mkdirhier (Bash)
:p.:hp2.mkdirhier:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
mkdirhier directory ...
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.directory:ehp2.
:pd.Chemin &ag. cr&ea.er; les r&ea.pertoires parents manquants sont cr&ea.&ea.s aussi
:pt.:hp2.-v:ehp2.
:pd.Affiche chaque r&ea.pertoire cr&ea.&ea.
:pt.:hp2./?, --help:ehp2.
:pd.Affiche cette aide
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de cr&ea.er un r&ea.pertoire hi&ea.rarchique.
:p.:hp7.Exemple:ehp7.
:xmp.
mkdirhier C&colon./PROJET/SRC/UNITES
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_RMDIR.rmdir:elink., :link reftype=hd refid=B_MKTEMP.mktemp:elink., :link reftype=hd refid=B_LXC.Fichiers et syst&eg.me:elink..
:h3 res=1144 id=B_MKTEMP.mktemp
:i1.mktemp (Bash)
:p.:hp2.mktemp:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
MKTEMP [options] [mod&eg.le]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-d:ehp2.
:pd.Permet d'indiquer de cr&ea.er un r&ea.pertoire.
:pt.:hp2.-u:ehp2.
:pd.Permet d'indiquer de ne rien cr&ea.er.
:pt.:hp2.-q:ehp2.
:pd.Permet d'indiquer de ne pas afficher les messages d'erreur
:pt.:hp2.-p DIR:ehp2.
:pd.R&ea.pertoire temporaire (comme --tmpdir=DIR).
:pt.:hp2.--tmpdir=DIR:ehp2.
:pd.Permet d'indiquer le r&ea.pertoire temporaire.
:pt.:hp2.--version:ehp2.
:pd.Permet d'afficher la version de la commande
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de cr&ea.er un fichier ou un r&ea.pertoire temporaire.
:p.mod&eg.le        Nom avec des X remplac&ea.s au hasard (d&ea.faut &colon. XXXXXXXX.TMP)
:p.Sans -p &colon. TMPDIR, TMP, TEMP, sinon C&colon.\TEMP.
:p.:hp7.Exemple:ehp7.
:xmp.
f=$(mktemp)
mktemp -d
mktemp -p C&colon./TEMP RAPPORTXXXX.TXT
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_TOUCH.touch:elink., :link reftype=hd refid=B_MKDIRHIER.mkdirhier:elink., :link reftype=hd refid=B_LXC.Fichiers et syst&eg.me:elink..
:h3 res=1145 id=B_MORE.more
:i1.more (Bash)
:p.:hp2.more:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
MORE [fichier...]
:exmp.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de recevoir l'entr&ea.e puis l'affiche sur un p&ea.riph&ea.rique de sortie un &ea.cran &ag. la fois.
:p.Touches &colon. Espace page suivante, Entr&ea.e ligne suivante, q ou &Ea.chap quitter. Sans fichier, l'entr&ea.e standard est affich&ea.e (ex. ls -l | more).
:p.:hp7.Exemple:ehp7.
:xmp.
more C&colon./CONFIG.SYS
ls -l | more
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_LESS.less:elink., :link reftype=hd refid=B_CAT.cat:elink., :link reftype=hd refid=C_MORE.MORE (OS/2):elink., :link reftype=hd refid=B_LXC.Fichiers et syst&eg.me:elink..
:h3 res=1146 id=B_MV.mv
:i1.mv (Bash)
:p.:hp2.mv:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
MV [-f] [-i] [-n] [-v] source... destination
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-f:ehp2.
:pd.Remplacer sans demander (aussi les fichiers en lecture seule)
:pt.:hp2.-i:ehp2.
:pd.Demander avant de remplacer un fichier
:pt.:hp2.-n:ehp2.
:pd.Ne jamais remplacer un fichier existant
:pt.:hp2.-v:ehp2.
:pd.Afficher chaque fichier d&ea.plac&ea.
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de d&ea.placer un fichier.
:p.:hp7.Exemple:ehp7.
:xmp.
mv ANCIEN.TXT NOUVEAU.TXT
mv *.LOG C&colon./JOURNAUX
mv -i A.TXT C&colon./DOCS
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_CP.cp:elink., :link reftype=hd refid=B_RM.rm:elink., :link reftype=hd refid=B_LXC.Fichiers et syst&eg.me:elink..
:h3 res=1147 id=B_REBOOT.reboot
:i1.reboot (Bash)
:p.:hp2.reboot:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
REBOOT [/?] [-w]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2./?:ehp2.
:pd.Ce param&eg.tre permet d'afficher l'aide sur cette commande
:pt.:hp2.-w:ehp2.
:pd.Ne pas red&ea.marrer &colon. &ea.crire seulement les fichiers (DosShutdown)
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de red&ea.marrer l'ordinateur.
:p.:hp7.Exemple:ehp7.
:xmp.
reboot
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_HALT.halt:elink., :link reftype=hd refid=B_LXC.Fichiers et syst&eg.me:elink..
:h3 res=1148 id=B_REPEAT.repeat
:i1.repeat (Bash)
:p.:hp2.repeat:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
repeat nombre commande [arguments ...]
:exmp.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'ex&ea.cuter une commande plusieurs fois.
:p.La commande est lanc&ea.e le nombre de fois indiqu&ea. ; le code de retour est celui de la derni&eg.re ex&ea.cution. Ctrl+C entre deux ex&ea.cutions arr&ec.te.
:p.:hp7.Exemple:ehp7.
:xmp.
repeat 3 echo Bonjour
repeat 10 date
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_SEQ.seq:elink., :link reftype=hd refid=B_SLEEP.sleep:elink., :link reftype=hd refid=B_LXC.Fichiers et syst&eg.me:elink..
:h3 res=1149 id=B_RM.rm
:i1.rm (Bash)
:p.:hp2.rm:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
RM [/?] [-i] [-v] [-f] [-r]
    fichier|r&ea.pertoire...
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2./?:ehp2.
:pd.Ce param&eg.tre permet d'afficher l'aide sur cette commande
:pt.:hp2.-f:ehp2.
:pd.Ce param&eg.tre permet d'ignorer les fichiers absents (et la lecture seule)
:pt.:hp2.-i:ehp2.
:pd.Ce param&eg.tre permet de demander une confirmation avant de supprimer
:pt.:hp2.-r, -R:ehp2.
:pd.Ce param&eg.tre permet de supprimer le r&ea.pertoire r&ea.cursivement
:pt.:hp2.--recursive:ehp2.
:pd.Ce param&eg.tre permet de supprimer le r&ea.pertoire r&ea.cursivement
:pt.:hp2.-v:ehp2.
:pd.Ce param&eg.tre permet d'afficher les fichiers supprim&ea.s.
:pt.:hp2.--verbose:ehp2.
:pd.Ce param&eg.tre permet d'afficher les fichiers supprim&ea.s.
:pt.:hp2.fichier:ehp2.
:pd.Ce param&eg.tre permet d'indiquer le nom du fichier &ag. supprimer.
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'effectuer la suppression de fichier sur un unit&ea. de disque.
:p.:hp7.Exemple:ehp7.
:xmp.
rm A.TXT
rm -f *.BAK
rm -r C&colon./TEMP/ESSAI
rm -i *.TMP
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_RMDIR.rmdir:elink., :link reftype=hd refid=B_UNLINK.unlink:elink., :link reftype=hd refid=B_MV.mv:elink., :link reftype=hd refid=B_LXC.Fichiers et syst&eg.me:elink..
:h3 res=1150 id=B_RMDIR.rmdir
:i1.rmdir (Bash)
:p.:hp2.rmdir:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
rmdir [-p|--parents] [-v] [--help] [--version]
    repertoire ...
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-p, --parents:ehp2.
:pd.Supprimer aussi les r&ea.pertoires parents devenus vides
:pt.:hp2.-v, --verbose:ehp2.
:pd.Afficher chaque r&ea.pertoire supprim&ea.
:pt.:hp2.--ignore-fail-on-non-empty:ehp2.
:pd.Ne rien dire d'un r&ea.pertoire non vide
:pt.:hp2.-h, --help:ehp2.
:pd.Affiche ce message d'aide
:pt.:hp2.-V, --version:ehp2.
:pd.Affiche la version de la commande
:pt.:hp2.repertoire ...:ehp2.
:pd.Indiquer les r&ea.pertoires &ag. supprimer
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'enlever un ou plusieurs r&ea.pertoires vides.
:p.:hp7.Exemple:ehp7.
:xmp.
rmdir VIDE
rmdir -p A/B/C
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_RM.rm:elink., :link reftype=hd refid=B_MKDIRHIER.mkdirhier:elink., :link reftype=hd refid=B_LXC.Fichiers et syst&eg.me:elink..
:h3 res=1151 id=B_SLEEP.sleep
:i1.sleep (Bash)
:p.:hp2.sleep:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
SLEEP nombre[s|m|h|d]...
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.s:ehp2.
:pd.secondes (par d&ea.faut), m minutes, h heures, d jours
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'attendre le nombre de secondes sp&ea.cifi&ea.s.
:p.Les dur&ea.es s'additionnent (ex. sleep 1m 30s) ; 0.5 = une demi-seconde.
:p.:hp7.Exemple:ehp7.
:xmp.
sleep 5
sleep 2m
while true; do date; sleep 60; done
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_REPEAT.repeat:elink., :link reftype=hd refid=B_DATE.date:elink., :link reftype=hd refid=B_LXC.Fichiers et syst&eg.me:elink..
:h3 res=1152 id=B_STAT.stat
:i1.stat (Bash)
:p.:hp2.stat:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
STAT [-t] fichiers
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-t:ehp2.
:pd.Une seule ligne par fichier (nom taille blocs acc&eg.s date)
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'afficher des informations sur des fichiers.
:p.:hp7.Exemple:ehp7.
:xmp.
stat C&colon./CONFIG.SYS
stat -t *.EXE
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_LS.ls:elink., :link reftype=hd refid=B_TOUCH.touch:elink., :link reftype=hd refid=B_DU.du:elink., :link reftype=hd refid=B_LXC.Fichiers et syst&eg.me:elink..
:h3 res=1153 id=B_TOUCH.touch
:i1.touch (Bash)
:p.:hp2.touch:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
TOUCH [-c] [-t CCAAMMJJhhmmSS] nomdufichier...
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-c:ehp2.
:pd.Ne pas cr&ea.er les fichiers absents
:pt.:hp2.-t:ehp2.
:pd.Date et heure &ag. donner (sinon l'heure actuelle)
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de modifier la date d'un fichier (il est cr&ea.&ea. s'il n'existe pas).
:p.Exemple &colon. TOUCH abcd.txt -t 20100101235910
:p.:hp7.Exemple:ehp7.
:xmp.
touch NOUVEAU.TXT
touch -c EXISTANT.TXT
touch abcd.txt -t 20100101235910
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_STAT.stat:elink., :link reftype=hd refid=B_LS.ls:elink., :link reftype=hd refid=B_LXC.Fichiers et syst&eg.me:elink..
:h3 res=1154 id=B_TREE.tree
:i1.tree (Bash)
:p.:hp2.tree:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
TREE [-f] [-a] [-A] [-L niveau] [r&ea.pertoire]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-f:ehp2.
:pd.Afficher aussi les fichiers (/F de TREE d'OS/2)
:pt.:hp2.-a:ehp2.
:pd.Afficher aussi les fichiers cach&ea.s
:pt.:hp2.-A:ehp2.
:pd.Traits en ASCII (+--- et |)
:pt.:hp2.-L:ehp2.
:pd.Profondeur maximale
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'afficher un arbre de r&ea.pertoire.
:p.:hp7.Exemple:ehp7.
:xmp.
tree
tree -f C&colon./TRAVAIL
tree -A -L 2 C&colon./PASCAL
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_LS.ls:elink., :link reftype=hd refid=B_DU.du:elink., :link reftype=hd refid=C_TREE.TREE (OS/2):elink., :link reftype=hd refid=B_LXC.Fichiers et syst&eg.me:elink..
:h3 res=1155 id=B_UNAME.uname
:i1.uname (Bash)
:p.:hp2.uname:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
UNAME [-asnrvmpo] [--version]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-h:ehp2.
:pd.Affiche l'aide de cette commande
:pt.:hp2.-a:ehp2.
:pd.Affiche toutes les informations du noyau
:pt.:hp2.-s:ehp2.
:pd.Affiche le nom du noyau (OS2-Zero)
:pt.:hp2.-n:ehp2.
:pd.Affiche le nom de la machine (HOSTNAME)
:pt.:hp2.-r:ehp2.
:pd.Affiche la version du noyau
:pt.:hp2.-v:ehp2.
:pd.Affiche la version
:pt.:hp2.-m:ehp2.
:pd.Affiche l'architecture de la machine
:pt.:hp2.-o:ehp2.
:pd.Affiche le syst&eg.me d'exploitation
:pt.:hp2.-p:ehp2.
:pd.Affiche le microprocesseur
:pt.:hp2.--version:ehp2.
:pd.Affiche la version de la commande
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'afficher des informations sur le syst&eg.me d'exploitation.
:p.:hp7.Exemple:ehp7.
:xmp.
uname
uname -a
uname -r
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_FREE.free:elink., :link reftype=hd refid=B_DATE.date:elink., :link reftype=hd refid=B_LXC.Fichiers et syst&eg.me:elink..
:h3 res=1156 id=B_UNLINK.unlink
:i1.unlink (Bash)
:p.:hp2.unlink:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
UNLINK nomdufichier
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.nomdufichier:ehp2.
:pd.Nom des fichiers &ag. d&ea.lier
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de supprimer un fichier (un lien symbolique sous Unix).
:p.:hp7.Exemple:ehp7.
:xmp.
unlink A.TXT
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_RM.rm:elink., :link reftype=hd refid=B_LXC.Fichiers et syst&eg.me:elink..
:h3 res=1157 id=B_WHICH.which
:i1.which (Bash)
:p.:hp2.which:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
WHICH [-a] [-s] nomdufichier...
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-a:ehp2.
:pd.Afficher toutes les correspondances (pas seulement la premi&eg.re)
:pt.:hp2.-s:ehp2.
:pd.Silencieux &colon. seulement le code de retour
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de localiser l'emplacement d'une commande.
:p.Les alias, les fonctions et les commandes internes du bash sont signal&ea.s ; les programmes sont cherch&ea.s dans le r&ea.pertoire courant puis dans PATH (extensions .EXE, .COM, .CMD, .BAT et .SH).
:p.:hp7.Exemple:ehp7.
:xmp.
which grep
which -a CMD
which ls cd
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_TYPE.type:elink., :link reftype=hd refid=B_COMMAND.command:elink., :link reftype=hd refid=B_LXC.Fichiers et syst&eg.me:elink..
:h3 res=1158 id=B_ZFORCE.zforce
:i1.zforce (Bash)
:p.:hp2.zforce:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ZFORCE [nom...]
:exmp.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de forcer l'ajout d'extension &laquo. .gz &raquo. s'il n'existe pas sur tous les fichiers de format &laquo. gzip &raquo..
:p.Sans nom &colon. les fichiers du r&ea.pertoire courant. Les fichiers d&ea.j&ag. en .gz, .tgz, .z ou .taz ne sont pas renomm&ea.s.
:p.:hp7.Exemple:ehp7.
:xmp.
zforce SAUVEGARDE
zforce *
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_GZIP.gzip:elink., :link reftype=hd refid=B_GUNZIP.gunzip:elink., :link reftype=hd refid=B_LXC.Fichiers et syst&eg.me:elink..
:h2 res=1159 id=B_LXD.Linux &colon. Compression et calcul
:p.Archives et compression (ar, gzip, bzip2, compress), calculatrices (bc, dc), mise en forme et banni&eg.res, mots de passe d'Apache. Ces commandes sont int&ea.gr&ea.es &ag. BASH.EXE (port&ea.es des programmes de LINUX-0) ; nom --help affiche leur aide.
:ul compact.
:li.:link reftype=hd refid=B_AR.ar:elink. &colon. cr&ea.er, lister, extraire une archive Unix ar
:li.:link reftype=hd refid=B_BANNER.banner:elink. &colon. afficher un message en grandes lettres
:li.:link reftype=hd refid=B_BC.bc:elink. &colon. calculatrice en ligne de commande (expressions, variables)
:li.:link reftype=hd refid=B_BZIP2.bzip2:elink. &colon. compresser ou d&ea.compresser au format bzip2 (.bz2)
:li.:link reftype=hd refid=B_COMPRESS.compress:elink. &colon. compresser au format Unix .Z (LZW 12 bits)
:li.:link reftype=hd refid=B_DC.dc:elink. &colon. calculatrice en notation polonaise inverse (grands entiers)
:li.:link reftype=hd refid=B_FORMAT.format:elink. &colon. mettre en forme une cha&ic.ne (%s, %d, %x...) comme printf
:li.:link reftype=hd refid=B_GUNZIP.gunzip:elink. &colon. d&ea.compresser des fichiers gzip (.gz)
:li.:link reftype=hd refid=B_GZEXE.gzexe:elink. &colon. compresser un ex&ea.cutable en script (gzexe -d &colon. restaurer)
:li.:link reftype=hd refid=B_GZIP.gzip:elink. &colon. compresser ou d&ea.compresser au format gzip (.gz)
:li.:link reftype=hd refid=B_HTDIGEST.htdigest:elink. &colon. mots de passe "digest" d'Apache (htdigest)
:li.:link reftype=hd refid=B_HTPASSWD.htpasswd:elink. &colon. mots de passe .htpasswd d'Apache (crypt, MD5, SHA)
:li.:link reftype=hd refid=B_PCAT.pcat:elink. &colon. compresser un fichier au format Unix .Z (garde l'original)
:li.:link reftype=hd refid=B_ZCAT.zcat:elink. &colon. d&ea.compresser des fichiers gzip vers la sortie standard
:eul.
:h3 res=1160 id=B_AR.ar
:i1.ar (Bash)
:p.:hp2.ar:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ar [options] d|m|p|q|r|t|x [archive]
    [fichiers...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.d:ehp2.
:pd.Supprime les membres; m  deplace les membres en fin d'archive
:pt.:hp2.p:ehp2.
:pd.Ecrit les membres sur stdout; q  ajoute; r  remplace/ajoute
:pt.:hp2.t:ehp2.
:pd.Liste les membres; x  extrait les membres
:pt.:hp2.v:ehp2.
:pd.Affichage detaille; V  version
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de manipuler une archive Unix ar.
:p.Format standard pris en charge; l'index des symboles ELF n'est pas regenere.
:p.:hp7.Exemple:ehp7.
:xmp.
ar t LIBRAIRIE.A
ar r LIBRAIRIE.A UN.O DEUX.O
ar x LIBRAIRIE.A
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_GZIP.gzip:elink., :link reftype=hd refid=B_BZIP2.bzip2:elink., :link reftype=hd refid=B_LXD.Compression et calcul:elink..
:h3 res=1161 id=B_BANNER.banner
:i1.banner (Bash)
:p.:hp2.banner:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
BANNER message [/OUTPUT&colon.format]
    [/FILE&colon.fichier] [/CHAR&colon.valeur]
    [/FONT&colon.name]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.message:ehp2.
:pd.Message &ag. sortir
:pt.:hp2./CHAR&colon.valeur:ehp2.
:pd.Un caract&eg.re ou une valeur entre 0 et 255. Par d&ea.faut #.
:pt.:hp2./FILE&colon.fichier:ehp2.
:pd.Nom du fichier de sortie &ag. place de l'&ea.cran
:pt.:hp2./FONT&colon.nom:ehp2.
:pd.Nom de la police &colon. DEFAULT, COMPUTER, SCRIPT,...
:pt.:hp2./OUTPUT&colon.BASH:ehp2.
:pd.Message en code source BASH
:pt.:hp2./OUTPUT&colon.C:ehp2.
:pd.Message en code source C
:pt.:hp2./OUTPUT&colon.PASCAL:ehp2.
:pd.Message en code source Pascal
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'afficher une banni&eg.re.
:p.:hp7.Exemple:ehp7.
:xmp.
banner OS2-Zero
banner Bonjour /CHAR&colon.*
banner Titre /OUTPUT&colon.PASCAL /FILE&colon.TITRE.PAS
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_ECHO.echo:elink., :link reftype=hd refid=B_LXD.Compression et calcul:elink..
:h3 res=1162 id=B_BC.bc
:i1.bc (Bash)
:p.:hp2.bc:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
bc [-hilqswv] [fichier ...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-l, --mathlib:ehp2.
:pd.Active les fonctions mathematiques
:pt.:hp2.-q, --quiet:ehp2.
:pd.Supprime la banniere
:pt.:hp2.-i, --interactive:ehp2.
:pd.Force le mode interactif
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de lancer une calculatrice en ligne de commande.
:p.Expressions, variables, affectations, scale et parentheses sont prises en charge.
:p.:hp7.Exemple:ehp7.
:xmp.
echo "2^64" | bc
echo "scale=10; 4*a(1)" | bc -l
bc CALCULS.BC
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_DC.dc:elink., :link reftype=hd refid=B_EXPR.expr:elink., :link reftype=hd refid=B_FACTOR.factor:elink., :link reftype=hd refid=B_LXD.Compression et calcul:elink..
:h3 res=1163 id=B_BZIP2.bzip2
:i1.bzip2 (Bash)
:p.:hp2.bzip2:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
bzip2 [OPTIONS] FICHIER...
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-1..-9:ehp2.
:pd.Choisir le niveau inscrit dans l'entete
:pt.:hp2.--fast, --best:ehp2.
:pd.Choisir le niveau 1 ou 9
:pt.:hp2.-c, --stdout:ehp2.
:pd.Ecrire la sortie sur stdout
:pt.:hp2.-d, --decompress:ehp2.
:pd.Decompresser
:pt.:hp2.-z, --compress:ehp2.
:pd.Forcer la compression
:pt.:hp2.-f, --force:ehp2.
:pd.Ecraser les fichiers de sortie existants
:pt.:hp2.-k, --keep:ehp2.
:pd.Conserver les fichiers source
:pt.:hp2.-q, --quiet:ehp2.
:pd.Supprimer les diagnostics non critiques
:pt.:hp2.-s, --small:ehp2.
:pd.Mode de compatibilite a memoire bornee
:pt.:hp2.-t, --test:ehp2.
:pd.Verifier le flux et son CRC
:pt.:hp2.-v, --verbose:ehp2.
:pd.Augmenter le detail; repeter pour les blocs
:pt.:hp2.-V, --version:ehp2.
:pd.Afficher la version
:pt.:hp2.-L, --license:ehp2.
:pd.Afficher la licence
:pt.:hp2.-h, --help, /?, /h, /H:ehp2.
:pd. Afficher cette aide
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de compresser et de decompresser des flux bzip2.
:p.La compression native utilise des blocs de 512 octets maximum. Le niveau choisi est inscrit dans l'entete du flux.
:p.:hp7.Exemple:ehp7.
:xmp.
bzip2 RAPPORT.TXT
bzip2 -d ARCHIVE.BZ2
bzip2 -k -9 DONNEES.CSV
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_GZIP.gzip:elink., :link reftype=hd refid=B_COMPRESS.compress:elink., :link reftype=hd refid=B_LXD.Compression et calcul:elink..
:h3 res=1164 id=B_COMPRESS.compress
:i1.compress (Bash)
:p.:hp2.compress:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
compress [-c] [-f] [-v] fichier ...
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-c:ehp2.
:pd.Ecrire les donnees compressees sur la sortie standard
:pt.:hp2.-f:ehp2.
:pd.Forcer la compression et ecraser les fichiers .Z existants
:pt.:hp2.-v:ehp2.
:pd.Afficher le taux de compression
:pt.:hp2.--help, --version:ehp2.
:pd.Afficher l'aide ou la version
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de compresser des fichiers au format LZW Unix .Z.
:p.Le compresseur natif utilise des codes LZW de 12 bits.
:p.:hp7.Exemple:ehp7.
:xmp.
compress RAPPORT.TXT
compress -c DONNEES.TXT > DONNEES.Z
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_PCAT.pcat:elink., :link reftype=hd refid=B_GZIP.gzip:elink., :link reftype=hd refid=B_LXD.Compression et calcul:elink..
:h3 res=1165 id=B_DC.dc
:i1.dc (Bash)
:p.:hp2.dc:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
dc [fichier]
:exmp.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'utiliser une calculatrice RPN a entiers de grande pr&ea.cision.
:xmp.
Operateurs &colon. + - * / % ~ ^
Commandes &colon. p afficher, n afficher/depiler, f pile, d dupliquer, r inverser, c vider
            sa/la stocker/charger le registre a; i/o bases entree/sortie; q quitter
Base numerique 2..16; _ prefixe un nombre negatif.
:exmp.
:p.:hp7.Exemple:ehp7.
:xmp.
echo "2 3 + p" | dc
dc CALCULS.DC
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_BC.bc:elink., :link reftype=hd refid=B_EXPR.expr:elink., :link reftype=hd refid=B_LXD.Compression et calcul:elink..
:h3 res=1166 id=B_FORMAT.format
:i1.format (Bash)
:p.:hp2.format:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
FORMAT formatString [arguments ...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.%s texte:ehp2.
:pd.Chaine
:pt.:hp2.%d, %i:ehp2.
:pd.Entier decimal
:pt.:hp2.%u:ehp2.
:pd.Entier non signe
:pt.:hp2.%x, %X, %o:ehp2.
:pd.Entier hexadecimal ou octal
:pt.:hp2.%c:ehp2.
:pd.Caractere
:pt.:hp2.%%:ehp2.
:pd.Signe pourcent
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de formater une chaine avec des arguments.
:p.Largeur, precision, - pour aligner a gauche et 0 sont reconnus. Echappements&colon. \n, \t, \r, \\
:p.:hp7.Exemple:ehp7.
:xmp.
format "%-10s|%5d" Total 42
format "%x" 255
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_PRINTF.printf:elink., :link reftype=hd refid=B_ECHO.echo:elink., :link reftype=hd refid=C_FORMAT.FORMAT (OS/2):elink., :link reftype=hd refid=B_LXD.Compression et calcul:elink..
:h3 res=1167 id=B_GUNZIP.gunzip
:i1.gunzip (Bash)
:p.:hp2.gunzip:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
gunzip [-acfhlLnNrtvV] [-S suffixe] [fichier
    ...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-c, --stdout:ehp2.
:pd.Ecrire vers la sortie standard
:pt.:hp2.-d, --decompress:ehp2.
:pd.Decompresser (mode par defaut)
:pt.:hp2.-f, --force:ehp2.
:pd.Ecraser les fichiers de sortie
:pt.:hp2.-l, --list:ehp2.
:pd.Afficher les tailles compressee et originale
:pt.:hp2.-n, --no-name:ehp2.
:pd.Ignorer le nom de fichier sauvegarde
:pt.:hp2.-N, --name:ehp2.
:pd.Utiliser le nom sauvegarde
:pt.:hp2.-q, --quiet:ehp2.
:pd.Supprimer les avertissements
:pt.:hp2.-r, --recursive:ehp2.
:pd.Parcourir les repertoires
:pt.:hp2.-S, --suffix SUF:ehp2.
:pd.Definir le suffixe compresse
:pt.:hp2.-t, --test:ehp2.
:pd.Verifier sans produire de sortie
:pt.:hp2.-v, --verbose:ehp2.
:pd.Signaler chaque fichier traite
:pt.:hp2.-h, --help;:ehp2.
:pd.-L, --license; -V, --version
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de d&ea.compresser des fichiers gzip.
:p.Prend en charge les blocs DEFLATE stockes, fixes et dynamiques.
:p.:hp7.Exemple:ehp7.
:xmp.
gunzip RAPPORT.TXT.GZ
gunzip -c ARCHIVE.GZ > ARCHIVE.TAR
gunzip -t ARCHIVE.GZ
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_GZIP.gzip:elink., :link reftype=hd refid=B_ZCAT.zcat:elink., :link reftype=hd refid=B_LXD.Compression et calcul:elink..
:h3 res=1168 id=B_GZEXE.gzexe
:i1.gzexe (Bash)
:p.:hp2.gzexe:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
gzexe [ -d ] [ name ... ]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.name:ehp2.
:pd.Fichier(s) a compresser; l'original est sauve dans name~
:pt.:hp2.-d:ehp2.
:pd.Decompresse les fichiers deja traites par gzexe
:pt.:hp2./?, --help:ehp2.
:pd.Affiche cette aide
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'effectuer la compression de fichiers executables.
:p.Sous OS2-Zero, le fichier produit est un script /bin/sh d'Unix qui ne s'ex&ea.cute pas tel quel &colon. gzexe -d le remet dans son &ea.tat d'origine.
:p.:hp7.Exemple:ehp7.
:xmp.
gzexe OUTIL.EXE
gzexe -d OUTIL.EXE
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_GZIP.gzip:elink., :link reftype=hd refid=B_LXD.Compression et calcul:elink..
:h3 res=1169 id=B_GZIP.gzip
:i1.gzip (Bash)
:p.:hp2.gzip:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
gzip [-acdfhlLnNrtvV19] [-S suffixe] [fichier
    ...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-1..-9, --fast, --best:ehp2.
:pd.Regler le niveau de compression
:pt.:hp2.-c, --stdout:ehp2.
:pd.Ecrire vers la sortie standard
:pt.:hp2.-d, --decompress:ehp2.
:pd.Decompresser
:pt.:hp2.-f, --force:ehp2.
:pd.Ecraser les fichiers de sortie
:pt.:hp2.-l, --list:ehp2.
:pd.Afficher les informations du fichier
:pt.:hp2.-n, --no-name:ehp2.
:pd.Ne pas sauvegarder le nom original
:pt.:hp2.-N, --name:ehp2.
:pd.Sauvegarder le nom original
:pt.:hp2.-q, --quiet:ehp2.
:pd.Supprimer les avertissements
:pt.:hp2.-r, --recursive:ehp2.
:pd.Demander le parcours recursif
:pt.:hp2.-S, --suffix SUFFIXE:ehp2.
:pd.Definir le suffixe gzip
:pt.:hp2.-t, --test:ehp2.
:pd.Verifier l'integrite du fichier
:pt.:hp2.-v, --verbose:ehp2.
:pd.Afficher le taux de compression
:pt.:hp2.-h, --help;:ehp2.
:pd.-L, --license; -V, --version
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de compresser et d&ea.compresser des fichiers au format gzip.
:p.Le compresseur natif utilise LZ77 et DEFLATE a Huffman fixe.
:p.:hp7.Exemple:ehp7.
:xmp.
gzip RAPPORT.TXT
gzip -d RAPPORT.TXT.GZ
gzip -9 -c DONNEES.CSV > DONNEES.GZ
gzip -l ARCHIVE.GZ
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_GUNZIP.gunzip:elink., :link reftype=hd refid=B_ZCAT.zcat:elink., :link reftype=hd refid=B_BZIP2.bzip2:elink., :link reftype=hd refid=B_COMPRESS.compress:elink., :link reftype=hd refid=B_ZFORCE.zforce:elink., :link reftype=hd refid=B_LXD.Compression et calcul:elink..
:h3 res=1170 id=B_HTDIGEST.htdigest
:i1.htdigest (Bash)
:p.:hp2.htdigest:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
htdigest [ -c ] passwdfile realm username
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-c:ehp2.
:pd.Cree le fichier de mots de passe (ecrase s'il existe)
:pt.:hp2.passwdfile:ehp2.
:pd.Fichier contenant les mots de passe
:pt.:hp2.realm:ehp2.
:pd.Nom de domaine ("realm") de l'utilisateur
:pt.:hp2.username:ehp2.
:pd.Utilisateur a creer ou mettre a jour
:pt.:hp2./?, --help:ehp2.
:pd.Affiche cette aide
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'effectuer la gestion des fichiers utilisateur pour l'authentification "digest" d'Apache.
:p.:hp7.Exemple:ehp7.
:xmp.
htdigest -c .htdigest "Zone privee" marie
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_HTPASSWD.htpasswd:elink., :link reftype=hd refid=B_LXD.Compression et calcul:elink..
:h3 res=1171 id=B_HTPASSWD.htpasswd
:i1.htpasswd (Bash)
:p.:hp2.htpasswd:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
htpasswd [-cmD] passwordfile username
htpasswd -b[cmDdps] passwordfile username
    password
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-b:ehp2.
:pd.Mode lot&colon. le mot de passe est donne sur la ligne de commande
:pt.:hp2.-c:ehp2.
:pd.Cree le fichier de mots de passe (ecrase s'il existe)
:pt.:hp2.-n:ehp2.
:pd.Affiche le resultat sur la sortie standard au lieu d'un fichier
:pt.:hp2.-m:ehp2.
:pd.Encryption MD5 (apr1)
:pt.:hp2.-d:ehp2.
:pd.Encryption crypt() (par defaut)
:pt.:hp2.-s:ehp2.
:pd.Encryption SHA-1
:pt.:hp2.-p:ehp2.
:pd.Mot de passe en clair
:pt.:hp2.-D:ehp2.
:pd.Supprime l'utilisateur
:pt.:hp2.--help:ehp2.
:pd.Affiche cette aide
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'encrypter les mots de passe des fichiers ".htpasswd" qu'utilise Apache.
:xmp.
        htpasswd -n[mdps] username
        htpasswd -nb[mdps] username password
:exmp.
:p.:hp7.Exemple:ehp7.
:xmp.
htpasswd -c C&colon./WWW/.htpasswd marie
htpasswd -b -m .htpasswd paul secret
htpasswd -nb marie motdepasse
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_HTDIGEST.htdigest:elink., :link reftype=hd refid=B_LXD.Compression et calcul:elink..
:h3 res=1172 id=B_PCAT.pcat
:i1.pcat (Bash)
:p.:hp2.pcat:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
pcat fichier
:exmp.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de compresser un fichier au format Unix .Z (LZW)
:p.Cree fichier.Z et conserve le fichier original. Si la taille ne diminue pas, le fichier .Z est supprime.
:p.:hp7.Exemple:ehp7.
:xmp.
pcat RAPPORT.TXT
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_COMPRESS.compress:elink., :link reftype=hd refid=B_ZCAT.zcat:elink., :link reftype=hd refid=B_LXD.Compression et calcul:elink..
:h3 res=1173 id=B_ZCAT.zcat
:i1.zcat (Bash)
:p.:hp2.zcat:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
zcat [-fhLV] [fichier ...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-f, --force:ehp2.
:pd.Forcer si le fichier possede plusieurs liens
:pt.:hp2.-h, --help:ehp2.
:pd.Afficher cette aide
:pt.:hp2.-L, --license:ehp2.
:pd.Afficher les informations de licence
:pt.:hp2.-V, --version:ehp2.
:pd.Afficher les informations de version
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de d&ea.compresser des fichiers gzip vers la sortie standard.
:p.Prend en charge gzip et les blocs DEFLATE stockes, fixes ou dynamiques.
:p.:hp7.Exemple:ehp7.
:xmp.
zcat JOURNAL.GZ | more
zcat DONNEES.GZ | grep erreur
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_GZIP.gzip:elink., :link reftype=hd refid=B_GUNZIP.gunzip:elink., :link reftype=hd refid=B_CAT.cat:elink., :link reftype=hd refid=B_LXD.Compression et calcul:elink..
:h2 res=1174 id=B_LXE.Linux &colon. Recherche et &ea.diteurs
:p.Recherche d'expressions r&ea.guli&eg.res (grep), &ea.diteurs de flux (sed, awk), &ea.diteurs de texte ligne par ligne et plein &ea.cran. Ces commandes sont int&ea.gr&ea.es &ag. BASH.EXE (port&ea.es des programmes de LINUX-0) ; nom --help affiche leur aide.
:ul compact.
:li.:link reftype=hd refid=B_AWK.awk:elink. &colon. langage AWK de traitement de texte
:li.:link reftype=hd refid=B_ED.ed:elink. &colon. &ea.diteur de texte ligne par ligne
:li.:link reftype=hd refid=B_EGREP.egrep:elink. &colon. recherche d'expressions r&ea.guli&eg.res &ea.tendues
:li.:link reftype=hd refid=B_EMACS.emacs:elink. &colon. &ea.diteur de texte plein &ea.cran (touches Emacs)
:li.:link reftype=hd refid=B_FGREP.fgrep:elink. &colon. recherche de cha&ic.nes litt&ea.rales
:li.:link reftype=hd refid=B_GREP.grep:elink. &colon. recherche d'une expression r&ea.guli&eg.re
:li.:link reftype=hd refid=B_ISPELL.ispell:elink. &colon. v&ea.rification d'orthographe (lexique int&ea.gr&ea.)
:li.:link reftype=hd refid=B_NANO.nano:elink. &colon. &ea.diteur de texte plein &ea.cran simple
:li.:link reftype=hd refid=B_PICO.pico:elink. &colon. &ea.diteur de texte plein &ea.cran (Pine)
:li.:link reftype=hd refid=B_RED.red:elink. &colon. &ea.diteur ligne par ligne restreint
:li.:link reftype=hd refid=B_REPLACE.replace:elink. &colon. remplace des cha&ic.nes dans des fichiers ou un flux
:li.:link reftype=hd refid=B_SED.sed:elink. &colon. &ea.diteur de flux (s, d, p, adresses, blocs...)
:li.:link reftype=hd refid=B_VI.vi:elink. &colon. &ea.diteur de texte plein &ea.cran modal
:eul.
:h3 res=1175 id=B_AWK.awk
:i1.awk (Bash)
:p.:hp2.awk:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
AWK [-F fs] [-v var=valeur] ['programme' | -f
    nomfichier] [fichier ...]
:exmp.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de lancer le langage de programmation AWK.
:xmp.
 -f   Ce param&eg.tre permet d'indiquer un fichier de code source AWK
 -F   S&ea.parateur des champs (FS), -Ft &colon. tabulation
 -v   Affecte une variable avant BEGIN
Motifs &colon. BEGIN END expression /regex/ m1,m2 ; instructions &colon. if while do for
break continue next nextfile exit return delete getline print printf function
Fonctions &colon. length substr index split sub gsub match sprintf tolower toupper
int sqrt exp log sin cos atan2 rand srand system close fflush
:exmp.
:p.:hp7.Exemple:ehp7.
:xmp.
awk '{print $1}' LISTE.TXT
awk -F , '{s+=$3} END {print s}' VENTES.CSV
ls -l | awk '$5 > 100000 {print $NF}'
awk -f SCRIPT.AWK DONNEES.TXT
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_SED.sed:elink., :link reftype=hd refid=B_GREP.grep:elink., :link reftype=hd refid=B_CUT.cut:elink., :link reftype=hd refid=B_A2P.a2p:elink., :link reftype=hd refid=B_LXE.Recherche et &ea.diteurs:elink..
:h3 res=1176 id=B_ED.ed
:i1.ed (Bash)
:p.:hp2.ed:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ed [-C] [-p chaine] [-s] [-x] [fichier]
:exmp.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de lancer l'&ea.diteur de texte ligne par ligne.
:xmp.
Commandes &colon. a ajouter, i inserer, c changer, d supprimer, p afficher, n numeroter, l lister
            s/motif/remplacement/[g], w [fichier], e fichier, r fichier, q, Q
La saisie de a/i/c se termine par un point seul sur une ligne.
:exmp.
:p.:hp7.Exemple:ehp7.
:xmp.
ed NOTES.TXT
printf '1,$p\nq\n' | ed -s NOTES.TXT
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_RED.red:elink., :link reftype=hd refid=B_SED.sed:elink., :link reftype=hd refid=B_VI.vi:elink., :link reftype=hd refid=B_LXE.Recherche et &ea.diteurs:elink..
:h3 res=1177 id=B_EGREP.egrep
:i1.egrep (Bash)
:p.:hp2.egrep:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
egrep [options] expression [fichier ...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-b:ehp2.
:pd.Indique le prefixe octet
:pt.:hp2.-c:ehp2.
:pd.Compte les lignes correspondant au motif
:pt.:hp2.-h:ehp2.
:pd.N'affiche pas le nom des fichiers
:pt.:hp2.-i:ehp2.
:pd.Ignore la casse
:pt.:hp2.-l:ehp2.
:pd.Affiche uniquement les noms des fichiers contenant des correspondances
:pt.:hp2.-L:ehp2.
:pd.Affiche uniquement les noms des fichiers ne contenant pas de correspondances
:pt.:hp2.-n:ehp2.
:pd.Affiche le numero de ligne
:pt.:hp2.-q:ehp2.
:pd.Mode silencieux
:pt.:hp2.-s:ehp2.
:pd.Supprime les messages d'erreur
:pt.:hp2.-v:ehp2.
:pd.Inverse la correspondance
:pt.:hp2.-w:ehp2.
:pd.Correspondance sur des mots entiers
:pt.:hp2.-x:ehp2.
:pd.Correspondance sur des lignes entieres
:pt.:hp2.-V:ehp2.
:pd.Affiche la version
:pt.:hp2.-e expression:ehp2.
:pd.-f fichier-expressions  -A num  -B num  -C num  -num ERE&colon. | () [] [[&colon.digit&colon.]] . ^ $ * + ? {m,n}; -- termine les options. Limites&colon. lignes/motifs 255 octets; contexte 64; repetition 255; pas de backreferences. 
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de rechercher des expressions r&ea.guli&eg.res &ea.tendues.
:p.:hp7.Exemple:ehp7.
:xmp.
egrep "erreur|avertissement" JOURNAL.TXT
egrep -c "^[0-9]+$" NOMBRES.TXT
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_GREP.grep:elink., :link reftype=hd refid=B_FGREP.fgrep:elink., :link reftype=hd refid=B_LXE.Recherche et &ea.diteurs:elink..
:h3 res=1178 id=B_EMACS.emacs
:i1.emacs (Bash)
:p.:hp2.emacs:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
EMACS [--help] [fichier]
:exmp.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'utiliser un editeur de texte avec macros.
:p.Commandes&colon. C-x C-s enregistrer, C-x C-c quitter, C-s rechercher, C-k couper, C-y coller.
:p.:hp7.Exemple:ehp7.
:xmp.
emacs NOTES.TXT
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_VI.vi:elink., :link reftype=hd refid=B_NANO.nano:elink., :link reftype=hd refid=B_ETAGS.etags:elink., :link reftype=hd refid=B_LXE.Recherche et &ea.diteurs:elink..
:h3 res=1179 id=B_FGREP.fgrep
:i1.fgrep (Bash)
:p.:hp2.fgrep:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
FGREP [options] motif [fichier ...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-b -n:ehp2.
:pd.Afficher les offsets et numeros de ligne
:pt.:hp2.-c:ehp2.
:pd.Compter les lignes correspondantes
:pt.:hp2.-e motif:ehp2.
:pd.Ajouter un motif litteral
:pt.:hp2.-f fichier:ehp2.
:pd.Lire les motifs depuis un fichier
:pt.:hp2.-h:ehp2.
:pd.Masquer les noms de fichiers
:pt.:hp2.-i:ehp2.
:pd.Ignorer la casse
:pt.:hp2.-l / -L:ehp2.
:pd.Lister les fichiers avec / sans correspondance
:pt.:hp2.-q -s:ehp2.
:pd.Mode silencieux / masquer les erreurs de lecture
:pt.:hp2.-v -w -x:ehp2.
:pd.Inverser / mot entier / ligne entiere
:pt.:hp2.-A n -B n -C n, -NUM:ehp2.
:pd.Afficher du contexte
:pt.:hp2.--help /?:ehp2.
:pd.Afficher cette aide
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de rechercher des chaines litterales dans les fichiers.
:p.Les motifs sont litteraux&colon. aucune expression reguliere n'est interpretee.
:p.:hp7.Exemple:ehp7.
:xmp.
fgrep "a.b*c" TEXTE.TXT
fgrep -f MOTS.TXT DOCUMENT.TXT
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_GREP.grep:elink., :link reftype=hd refid=B_EGREP.egrep:elink., :link reftype=hd refid=B_LXE.Recherche et &ea.diteurs:elink..
:h3 res=1180 id=B_GREP.grep
:i1.grep (Bash)
:p.:hp2.grep:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
grep [options] "chaine" [fichier ...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-i, /I:ehp2.
:pd.Ignore la casse            -v  Inverse la correspondance
:pt.:hp2.-n:ehp2.
:pd.Num&ea.ro de ligne            -c  Compte les lignes trouv&ea.es
:pt.:hp2.-l:ehp2.
:pd.Fichiers qui correspondent   -L  Fichiers sans correspondance
:pt.:hp2.-h, -H:ehp2.
:pd.Sans / avec le nom du fichier devant chaque ligne
:pt.:hp2.-q:ehp2.
:pd.Silencieux (code de sortie)  -s  Pas de message d'erreur
:pt.:hp2.-w, -x:ehp2.
:pd.Mot entier, ligne enti&eg.re   -o  Seulement la partie trouv&ea.e
:pt.:hp2.-E:ehp2.
:pd.Expression &ea.tendue (egrep)   -F  Chaine fixe (fgrep)
:pt.:hp2.-e:ehp2.
:pd.expr Expression (peut commencer par -)
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de rechercher une chaine de caract&eg.res dans des fichiers.
:p.Expression de base &colon. . [] [^] [[&colon.digit&colon.]] * ^ $ \( \) \{m,n\} \| \+ \? \1 \< \> Sans fichier, lit l'entr&ea.e standard. Code de sortie &colon. 0 trouv&ea., 1 rien, 2 erreur.
:p.:hp7.Exemple:ehp7.
:xmp.
grep DEVICE C&colon./CONFIG.SYS
grep -i -n erreur JOURNAL.TXT
grep -l "Program " *.PAS
ls -l | grep -v "^d"
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_EGREP.egrep:elink., :link reftype=hd refid=B_FGREP.fgrep:elink., :link reftype=hd refid=B_SED.sed:elink., :link reftype=hd refid=B_AWK.awk:elink., :link reftype=hd refid=B_LOOK.look:elink., :link reftype=hd refid=C_GREP.GREP (OS/2):elink., :link reftype=hd refid=B_LXE.Recherche et &ea.diteurs:elink..
:h3 res=1181 id=B_ISPELL.ispell
:i1.ispell (Bash)
:p.:hp2.ispell:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ispell [-l|-c|-a|-e|-D] [-d dictionnaire] [-w
    caracteres] [fichier ...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-l:ehp2.
:pd.Liste les mots incorrects
:pt.:hp2.-c:ehp2.
:pd.V&ea.rifie l'orthographe
:pt.:hp2.-a:ehp2.
:pd.Mode pipe
:pt.:hp2.-e:ehp2.
:pd.Mode expansion
:pt.:hp2.-D:ehp2.
:pd.Affiche le dictionnaire int&ea.gr&ea.
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de v&ea.rifier l'orthographe avec un lexique int&ea.gr&ea..
:p.Sans fichier, lit l'entree standard.
:p.:hp7.Exemple:ehp7.
:xmp.
ispell LETTRE.TXT
ispell -l < LETTRE.TXT
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_GREP.grep:elink., :link reftype=hd refid=B_LXE.Recherche et &ea.diteurs:elink..
:h3 res=1182 id=B_NANO.nano
:i1.nano (Bash)
:p.:hp2.nano:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
nano [OPTIONS] [[+LIGNE[,COLONNE]] FICHIER]...
:exmp.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de lancer l'editeur de texte ASCII.
:xmp.
  -A, --smarthome       -i, --autoindent
  -B, --backup          -C dir, --backupdir=dir
  -c, --const           -k, --cut
  -E, --tabstospaces    -F, --multibuffer
  -L, --nonewlines      -O, --morespace
  -R, --restricted      -T n, --tabsize=n
  -t, --tempfile        -v, --view
  -w, --nowrap          -x, --nohelp
  -h, --help            -V, --version
:exmp.
:p.:hp7.Exemple:ehp7.
:xmp.
nano NOTES.TXT
nano +10 PROGRAMME.PAS
nano -v LISEZMOI.TXT
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_PICO.pico:elink., :link reftype=hd refid=B_VI.vi:elink., :link reftype=hd refid=B_EMACS.emacs:elink., :link reftype=hd refid=B_LXE.Recherche et &ea.diteurs:elink..
:h3 res=1183 id=B_PICO.pico
:i1.pico (Bash)
:p.:hp2.pico:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
pico [fichier]
:exmp.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de lancer l'&ea.diteur de texte en mode terminal.
:p.Raccourcis&colon. Ctrl-G aide, Ctrl-O ecrire, Ctrl-X quitter
:p.:hp7.Exemple:ehp7.
:xmp.
pico LETTRE.TXT
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_NANO.nano:elink., :link reftype=hd refid=B_VI.vi:elink., :link reftype=hd refid=B_LXE.Recherche et &ea.diteurs:elink..
:h3 res=1184 id=B_RED.red
:i1.red (Bash)
:p.:hp2.red:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
red [-C] [-p chaine] [-s] [-] [-x] fichier
:exmp.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de lancer l'&ea.diteur de texte ligne par ligne restreint.
:xmp.
Commandes &colon. a ajouter, i inserer, c changer, d supprimer, p afficher
            s/motif/remplacement/[g], w [fichier], e fichier, r fichier, q, Q
La saisie de a/i/c se termine par un point seul sur une ligne.
Les noms de fichiers sont limites au repertoire courant.
:exmp.
:p.:hp7.Exemple:ehp7.
:xmp.
red NOTES.TXT
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_ED.ed:elink., :link reftype=hd refid=B_LXE.Recherche et &ea.diteurs:elink..
:h3 res=1185 id=B_REPLACE.replace
:i1.replace (Bash)
:p.:hp2.replace:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
replace [-s] [-v] [-#debug_options] source
    cible [source cible]... [-- fichier ...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-s:ehp2.
:pd.Mode silencieux, ne pas afficher les messages d'information
:pt.:hp2.-v:ehp2.
:pd.Mode verbeux, afficher les messages d'information
:pt.:hp2.-#debug_options:ehp2.
:pd.Options de debug (ex&colon. -d pour activer le debug)
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de remplacer toutes les occurrences d'une chaine.
:p.Sans fichier, lit l'entree standard et ecrit sur la sortie standard. Un fichier est modifie seulement si au moins un remplacement a eu lieu.
:p.:hp7.Exemple:ehp7.
:xmp.
replace OS2 OS2-Zero -- NOTES.TXT
echo "un deux" | replace un 1 deux 2
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_SED.sed:elink., :link reftype=hd refid=B_TR.tr:elink., :link reftype=hd refid=C_REPLACE.REPLACE (OS/2):elink., :link reftype=hd refid=B_LXE.Recherche et &ea.diteurs:elink..
:h3 res=1186 id=B_SED.sed
:i1.sed (Bash)
:p.:hp2.sed:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
sed [OPTION]... SCRIPT [FICHIER]...
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-e SCRIPT, --expression=SCRIPT:ehp2.
:pd.ajouter un script
:pt.:hp2.-f FICHIER, --file=FICHIER:ehp2.
:pd.ajouter un fichier de commandes
:pt.:hp2.-i[SUFFIXE], --in-place[=SUFFIXE]:ehp2.
:pd.modifier les fichiers sur place
:pt.:hp2.-n, --quiet, --silent:ehp2.
:pd.supprimer l'affichage automatique
:pt.:hp2.-l N, --line-length=N:ehp2.
:pd.d&ea.finir la largeur de la commande l
:pt.:hp2.-r, -E, --regexp-extended:ehp2.
:pd.activer les expressions r&ea.guli&eg.res &ea.tendues
:pt.:hp2.-s, --separate:ehp2.
:pd.traiter les fichiers s&ea.par&ea.ment
:pt.:hp2.-u, --unbuffered:ehp2.
:pd.vider la sortie apr&eg.s chaque ligne
:pt.:hp2.--follow-symlinks, --POSIX, --version:ehp2.
:pd.
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de lancer l'&ea.diteur de flux pour les scripts de base.
:xmp.
Adresses &colon. N  $  /re/[I]  \cREc  N~P  A1,A2  A1,+N  A!
Commandes &colon. s/re/nouveau/[gpNIw]  y/abc/xyz/  d D p P l = q Q n N g G h H x z
            a i c TEXTE  r w FICHIER  { }  &colon.ETIQUETTE b t T  #commentaire
:exmp.
:p.:hp7.Exemple:ehp7.
:xmp.
sed 's/OS2/OS2-Zero/g' A.TXT
sed -n '1,10p' LISTE.TXT
sed -i.BAK '/^REM/d' C&colon./CONFIG.SYS
ls | sed 's/\.PAS$//'
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_AWK.awk:elink., :link reftype=hd refid=B_GREP.grep:elink., :link reftype=hd refid=B_TR.tr:elink., :link reftype=hd refid=B_ED.ed:elink., :link reftype=hd refid=B_S2P.s2p:elink., :link reftype=hd refid=B_LXE.Recherche et &ea.diteurs:elink..
:h3 res=1187 id=B_VI.vi
:i1.vi (Bash)
:p.:hp2.vi:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
VI [+ligne] nomdufichier
:exmp.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de lancer l'&ea.diteur de texte VI.
:xmp.
Mode normal &colon. h j k l 0 ^ $ w b G gg x X D dd yy p P J r ~ o O i I a A
             /motif ?motif n N, nombre devant (ex. 3dd, 10G)
Commandes  &colon. &colon.w [fichier]  &colon.q  &colon.q!  &colon.wq  &colon.x  &colon.N (aller &ag. la ligne N)  ZZ
:exmp.
:p.:hp7.Exemple:ehp7.
:xmp.
vi NOTES.TXT
vi +25 PROGRAMME.PAS
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_NANO.nano:elink., :link reftype=hd refid=B_EMACS.emacs:elink., :link reftype=hd refid=B_PICO.pico:elink., :link reftype=hd refid=B_ED.ed:elink., :link reftype=hd refid=B_LXE.Recherche et &ea.diteurs:elink..
:h2 res=1188 id=B_LXF.Linux &colon. Famille troff
:p.Formateur de documents groff/nroff et ses pr&ea.processeurs (&ea.quations, images, bibliographies), polices et v&ea.rifications. Ces commandes sont int&ea.gr&ea.es &ag. BASH.EXE (port&ea.es des programmes de LINUX-0) ; nom --help affiche leur aide.
:ul compact.
:li.:link reftype=hd refid=B_ADDFTINFO.addftinfo:elink. &colon. ajoute les metriques a une police troff
:li.:link reftype=hd refid=B_AFMTODIT.afmtodit:elink. &colon. cree une police groff depuis un fichier AFM
:li.:link reftype=hd refid=B_CHECKEQ.checkeq:elink. &colon. verifie l'appariement des .EQ et .EN
:li.:link reftype=hd refid=B_CHECKNR.checknr:elink. &colon. verifie macros et echappements nroff/troff
:li.:link reftype=hd refid=B_DPOST.dpost:elink. &colon. convertit la sortie ditroff en PostScript
:li.:link reftype=hd refid=B_EQN.eqn:elink. &colon. preprocesseur d'equations pour troff
:li.:link reftype=hd refid=B_GEQN.geqn:elink. &colon. preprocesseur GNU d'equations pour troff
:li.:link reftype=hd refid=B_GLOOKBIB.glookbib:elink. &colon. recherche interactive dans une bibliographie
:li.:link reftype=hd refid=B_GPIC.gpic:elink. &colon. compilateur d'images pic pour troff ou TeX
:li.:link reftype=hd refid=B_GREFER.grefer:elink. &colon. preprocesseur de references bibliographiques
:li.:link reftype=hd refid=B_GRODVI.grodvi:elink. &colon. convertit la sortie de groff en TeX DVI
:li.:link reftype=hd refid=B_GROFF.groff:elink. &colon. formateur de documents troff (macros man integrees)
:li.:link reftype=hd refid=B_GSOELIM.gsoelim:elink. &colon. remplace les requetes .so par les fichiers
:li.:link reftype=hd refid=B_LKBIB.lkbib:elink. &colon. recherche par mots-cles dans une bibliographie
:li.:link reftype=hd refid=B_MTEST.mtest:elink. &colon. verifie un fichier de configuration mtools
:li.:link reftype=hd refid=B_NEQN.neqn:elink. &colon. preprocesseur d'equations pour nroff
:li.:link reftype=hd refid=B_NROFF.nroff:elink. &colon. mise en forme simple de texte pour l'ecran
:li.:link reftype=hd refid=B_REF.ref:elink. &colon. affiche l'en-tete d'une fonction C (fichier tags)
:eul.
:h3 res=1189 id=B_ADDFTINFO.addftinfo
:i1.addftinfo (Bash)
:p.:hp2.addftinfo:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
addftinfo [OPTION]... resolution largeur-unite
    police
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-asc-height n:ehp2.
:pd.Hauteur des caracteres ascendants comme b ou d.
:pt.:hp2.-body-height:ehp2.
:pd.n Hauteur des parentheses.
:pt.:hp2.-body-depth n:ehp2.
:pd.Profondeur des parentheses.
:pt.:hp2.-cap-height n:ehp2.
:pd.Hauteur des lettres majuscules comme A.
:pt.:hp2.-comma-depth:ehp2.
:pd.n Profondeur d'une virgule.
:pt.:hp2.-desc-depth n:ehp2.
:pd.Profondeur des caracteres descendants comme p ou q.
:pt.:hp2.-fig-height n:ehp2.
:pd.Hauteur des chiffres.
:pt.:hp2.-x-height n:ehp2.
:pd.Hauteur des minuscules sans hampe comme x.
:pt.:hp2.-v, --version:ehp2.
:pd.Affiche la version.
:pt.:hp2.--help:ehp2.
:pd.Affiche cette aide.
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'ajouter les metriques a un fichier de police troff.
:p.:hp7.Exemple:ehp7.
:xmp.
addftinfo 72 1000 TR > TR.NOUVEAU
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_AFMTODIT.afmtodit:elink., :link reftype=hd refid=B_LXF.Famille troff:elink..
:h3 res=1190 id=B_AFMTODIT.afmtodit
:i1.afmtodit (Bash)
:p.:hp2.afmtodit:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
afmtodit [-nsv] [-d DESC] [-e ENCODAGE] [-i N]
    [-a N] AFM MAP POLICE
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-a N:ehp2.
:pd.Definit l'oblique; -d FICHIER  Lit la description du peripherique
:pt.:hp2.-e FICHIER:ehp2.
:pd.Utilise l'encodage PostScript indique
:pt.:hp2.-i N:ehp2.
:pd.Genere les corrections italiques; -n  Omet les ligatures
:pt.:hp2.-s:ehp2.
:pd.Marque la police comme speciale; -v  Affiche la version
:pt.:hp2.--help:ehp2.
:pd.Affiche cette aide
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de cr&ea.er une description de police groff depuis un fichier AFM.
:p.:hp7.Exemple:ehp7.
:xmp.
afmtodit TIMES.AFM TEXT.MAP TR
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_ADDFTINFO.addftinfo:elink., :link reftype=hd refid=B_GROFF.groff:elink., :link reftype=hd refid=B_LXF.Famille troff:elink..
:h3 res=1191 id=B_CHECKEQ.checkeq
:i1.checkeq (Bash)
:p.:hp2.checkeq:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
checkeq [fichier ...]
:exmp.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de v&ea.rifier les s&ea.parateurs d'&ea.quations dans un fichier troff.
:p.Sans fichier, lit les donn&ea.es depuis l'entr&ea.e standard. Verifie que les requ&ec.tes .EQ et .EN sont correctement appari&ea.es.
:p.:hp7.Exemple:ehp7.
:xmp.
checkeq ARTICLE.TR
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_EQN.eqn:elink., :link reftype=hd refid=B_CHECKNR.checknr:elink., :link reftype=hd refid=B_LXF.Famille troff:elink..
:h3 res=1192 id=B_CHECKNR.checknr
:i1.checknr (Bash)
:p.:hp2.checknr:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
checknr [-f] [-s] [-a .x .y ...] [-c .x ...]
    [fichier ...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-f:ehp2.
:pd.Ne pas verifier les &ea.chappements de police
:pt.:hp2.-s:ehp2.
:pd.Ne pas verifier les &ea.chappements de taille
:pt.:hp2.-a:ehp2.
:pd.Ajouter des paires de requetes de macros a verifier
:pt.:hp2.-c:ehp2.
:pd.Lister les requetes sans arguments
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de v&ea.rifier les entr&ea.es nroff et troff et signale les erreurs.
:p.Sans fichier, lit les donnees depuis l'entree standard. Paires par defaut &colon. .EQ/.EN, .TS/.TE, .PS/.PE, .DS/.DE, .FS/.FE, .KS/.KE et .RS/.RE.
:p.:hp7.Exemple:ehp7.
:xmp.
checknr PAGE.1
checknr -f -s CHAPITRE.MS
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_CHECKEQ.checkeq:elink., :link reftype=hd refid=B_NROFF.nroff:elink., :link reftype=hd refid=B_LXF.Famille troff:elink..
:h3 res=1193 id=B_DPOST.dpost
:i1.dpost (Bash)
:p.:hp2.dpost:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
dpost [-c num] [-e num] [-m num] [-n num] [-o
    liste]
[-p mode] [-w num] [-x num] [-y num] [-F rep]
[-H rep] [-L fichier] [-O] [-T nom] [fichier]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-c N:ehp2.
:pd.Nombre de copies; -o LISTE selectionne les pages
:pt.:hp2.-p:ehp2.
:pd.Portrait ou paysage; -w N definit la largeur
:pt.:hp2.-x/-y:ehp2.
:pd.N definissent les decalages; -T NOM choisit un peripherique
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de convertir les sorties ditroff/troff en PostScript.
:p.Lit ditroff et un sous-ensemble de requetes troff brutes. Le PostScript est ecrit sur la sortie standard.
:p.:hp7.Exemple:ehp7.
:xmp.
groff -Z ARTICLE.TR | dpost > ARTICLE.PS
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_GROFF.groff:elink., :link reftype=hd refid=B_LXF.Famille troff:elink..
:h3 res=1194 id=B_EQN.eqn
:i1.eqn (Bash)
:p.:hp2.eqn:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
eqn [options] [fichiers ...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-r:ehp2.
:pd.Reduire d'un point la taille des sous/surexposants
:pt.:hp2.-v:ehp2.
:pd.Afficher la version
:pt.:hp2.-C:ehp2.
:pd.Accepter .EQ/.EN suivis d'autres caracteres
:pt.:hp2.-N:ehp2.
:pd.Interdire les equations en ligne sur plusieurs lignes
:pt.:hp2.-R:ehp2.
:pd.Ne pas charger eqnrc
:pt.:hp2.-dcc:ehp2.
:pd.Delimiteurs de debut et de fin des equations inline
:pt.:hp2.-Tnom:ehp2.
:pd.Type de sortie troff (option acceptee)
:pt.:hp2.-Mdir:ehp2.
:pd.Repertoire eqnrc (option acceptee)
:pt.:hp2.-fF:ehp2.
:pd.Police des equations
:pt.:hp2.-sn:ehp2.
:pd.Taille des equations
:pt.:hp2.-pn:ehp2.
:pd.Taille reduite des scripts
:pt.:hp2.-mn:ehp2.
:pd.Taille minimale
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de lancer le pr&ea.processeur GNU d'&ea.quations pour troff.
:p.Mots reconnus&colon. over, sub, sup, sqrt, bold, italic, sum, int.
:p.:hp7.Exemple:ehp7.
:xmp.
eqn ARTICLE.TR | groff -Tascii
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_GEQN.geqn:elink., :link reftype=hd refid=B_NEQN.neqn:elink., :link reftype=hd refid=B_CHECKEQ.checkeq:elink., :link reftype=hd refid=B_GROFF.groff:elink., :link reftype=hd refid=B_LXF.Famille troff:elink..
:h3 res=1195 id=B_GEQN.geqn
:i1.geqn (Bash)
:p.:hp2.geqn:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
geqn [options] [fichiers ...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-r:ehp2.
:pd.Reduire d'un point la taille des sous/surexposants
:pt.:hp2.-v:ehp2.
:pd.Afficher la version
:pt.:hp2.-C:ehp2.
:pd.Accepter .EQ/.EN suivis d'autres caracteres
:pt.:hp2.-N:ehp2.
:pd.Interdire les equations en ligne sur plusieurs lignes
:pt.:hp2.-R:ehp2.
:pd.Ne pas charger eqnrc
:pt.:hp2.-dcc:ehp2.
:pd.Delimiteurs de debut et de fin des equations inline
:pt.:hp2.-Tnom:ehp2.
:pd.Type de sortie troff (option acceptee)
:pt.:hp2.-Mdir:ehp2.
:pd.Repertoire eqnrc (option acceptee)
:pt.:hp2.-fF:ehp2.
:pd.Police des equations
:pt.:hp2.-sn:ehp2.
:pd.Taille des equations
:pt.:hp2.-pn:ehp2.
:pd.Taille reduite des scripts
:pt.:hp2.-mn:ehp2.
:pd.Taille minimale
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de lancer le pr&ea.processeur GNU d'&ea.quations pour troff.
:p.Mots reconnus&colon. over, sub, sup, sqrt, bold, italic, sum, int.
:p.:hp7.Exemple:ehp7.
:xmp.
geqn -Tascii FORMULES.TR | nroff
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_EQN.eqn:elink., :link reftype=hd refid=B_NEQN.neqn:elink., :link reftype=hd refid=B_GROFF.groff:elink., :link reftype=hd refid=B_LXF.Famille troff:elink..
:h3 res=1196 id=B_GLOOKBIB.glookbib
:i1.glookbib (Bash)
:p.:hp2.glookbib:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
glookbib [ -v ] [ -istring ] [ -tn ] filename
    ...
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-v:ehp2.
:pd.Affiche la version
:pt.:hp2.-istring:ehp2.
:pd.Ignore les champs %x pour chaque lettre x de la chaine
:pt.:hp2.-tn:ehp2.
:pd.Tronque les mots-cles a n caracteres (defaut&colon. 6)
:pt.:hp2.filename:ehp2.
:pd.Fichier(s) de bibliographie (format refer)
:pt.:hp2./?, --help:ehp2.
:pd.Affiche cette aide
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'effectuer une recherche bibliographique dans les bases de donnees.
:p.:hp7.Exemple:ehp7.
:xmp.
glookbib BIBLIO.REF
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_LKBIB.lkbib:elink., :link reftype=hd refid=B_GREFER.grefer:elink., :link reftype=hd refid=B_LXF.Famille troff:elink..
:h3 res=1197 id=B_GPIC.gpic
:i1.gpic (Bash)
:p.:hp2.gpic:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
gpic [ -nvC ] [ filename ... ]
gpic -t [ -cvzC ] [ filename ... ]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-n:ehp2.
:pd.N'utilise pas les extensions groff des commandes de dessin
:pt.:hp2.-v:ehp2.
:pd.Affiche la version
:pt.:hp2.-C:ehp2.
:pd.Mode de compatibilite (.PS/.PE suivis d'autres caracteres)
:pt.:hp2.-t:ehp2.
:pd.Genere du code TeX (tpic) au lieu de troff
:pt.:hp2.-c:ehp2.
:pd.Avec -t &colon. accepte .PS/.PE commencant par un point
:pt.:hp2.-z:ehp2.
:pd.Avec -t &colon. dessine les points avec des lignes de longueur nulle
:pt.:hp2.filename:ehp2.
:pd.Fichier(s) source (defaut&colon. entree standard)
:pt.:hp2./?, --help:ehp2.
:pd.Affiche cette aide
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de compiler des images pour le troff ou le TeX.
:p.:hp7.Exemple:ehp7.
:xmp.
gpic SCHEMA.PIC | groff
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_GROFF.groff:elink., :link reftype=hd refid=B_GRODVI.grodvi:elink., :link reftype=hd refid=B_LXF.Famille troff:elink..
:h3 res=1198 id=B_GREFER.grefer
:i1.grefer (Bash)
:p.:hp2.grefer:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
grefer [-benvCPRS] [-a n] [-c fields] [-f n]
    [-i fields] [-k field]
[-l m,n] [-p filename] [-s fields] [-t n] [-B
    field.macro]
[filename...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-b:ehp2.
:pd.Etiquettes sans crochets
:pt.:hp2.-e:ehp2.
:pd.Accumule les references (liste a $LIST$ ou en fin de texte)
:pt.:hp2.-n:ehp2.
:pd.Ne pas utiliser la base de donnees par defaut
:pt.:hp2.-v:ehp2.
:pd.Affiche la version
:pt.:hp2.-C:ehp2.
:pd.Mode de compatibilite
:pt.:hp2.-P:ehp2.
:pd.Ne deplace pas la ponctuation apres la citation
:pt.:hp2.-R:ehp2.
:pd.Ignore les blocs .R1 / .R2
:pt.:hp2.-S:ehp2.
:pd.Etiquette de style "Auteur Annee"
:pt.:hp2.-a n:ehp2.
:pd.Inverse le nom des n premiers auteurs
:pt.:hp2.-c champs:ehp2.
:pd.Met en majuscules les champs indiques
:pt.:hp2.-f n:ehp2.
:pd.Numero de la premiere etiquette
:pt.:hp2.-i champs:ehp2.
:pd.Champs ignores lors de la recherche
:pt.:hp2.-k champ:ehp2.
:pd.Utilise ce champ comme etiquette
:pt.:hp2.-l m,n:ehp2.
:pd.Etiquette&colon. m lettres de l'auteur, n chiffres de l'annee
:pt.:hp2.-p fichier:ehp2.
:pd.Base de donnees bibliographique (repetable)
:pt.:hp2.-s champs:ehp2.
:pd.Trie les references selon ces champs
:pt.:hp2.-t n:ehp2.
:pd.Tronque les mots-cles a n caracteres (defaut&colon. 6)
:pt.:hp2.-B champ.macro:ehp2.
:pd.Etiquette par champ et macro de bibliographie
:pt.:hp2./?, --help:ehp2.
:pd.Affiche cette aide
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de lancer le preprocesseur des references bibliographiques de groff.
:p.:hp7.Exemple:ehp7.
:xmp.
grefer -p BIBLIO.REF ARTICLE.TR | groff -Tascii
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_LKBIB.lkbib:elink., :link reftype=hd refid=B_GLOOKBIB.glookbib:elink., :link reftype=hd refid=B_GROFF.groff:elink., :link reftype=hd refid=B_LXF.Famille troff:elink..
:h3 res=1199 id=B_GRODVI.grodvi
:i1.grodvi (Bash)
:p.:hp2.grodvi:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
grodvi [ -dv ] [ -wn ] [ -Fdir ] [ files ... ]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-d:ehp2.
:pd.Pas de specials de dessin&colon. lignes horizontales/verticales en regles, autres commandes de dessin ignorees
:pt.:hp2.-v:ehp2.
:pd.Affiche le numero de version
:pt.:hp2.-wn:ehp2.
:pd.Epaisseur des lignes en milliemes d'em (defaut&colon. 40)
:pt.:hp2.-Fdir:ehp2.
:pd.Ajoute dir/devdvi au chemin de recherche des polices
:pt.:hp2.files:ehp2.
:pd.Fichiers a traiter (defaut&colon. entree standard)
:pt.:hp2./?, --help:ehp2.
:pd.Affiche cette aide
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'effectuer la conversion de la sortie groff a celle du format TeX dvi.
:p.Le fichier DVI est ecrit sur la sortie standard (redirigez-la).
:p.:hp7.Exemple:ehp7.
:xmp.
groff -Z ARTICLE.TR | grodvi > ARTICLE.DVI
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_GROFF.groff:elink., :link reftype=hd refid=B_GPIC.gpic:elink., :link reftype=hd refid=B_LXF.Famille troff:elink..
:h3 res=1200 id=B_GROFF.groff
:i1.groff (Bash)
:p.:hp2.groff:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
groff [ -tpeszaivhblCENRVXZ ] [ -wname ] [
    -Wname ] [ -mname ] [ -Fdir ]
[ -Tdev ] [ -ffam ] [ -Mdir ] [ -dcs ] [ -rcn
    ] [ -nnum ]
[ -olist ] [ -Parg ] [ files ... ]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-a:ehp2.
:pd.Approximation ASCII de la sortie
:pt.:hp2.-b:ehp2.
:pd.Trace des appels lors des erreurs (accepte)
:pt.:hp2.-C:ehp2.
:pd.Mode de compatibilite
:pt.:hp2.-e -p -R -s -t:ehp2.
:pd.Preprocesseurs eqn, pic, refer, soelim, tbl (non executes)
:pt.:hp2.-E:ehp2.
:pd.Supprime les messages d'erreur de troff
:pt.:hp2.-h:ehp2.
:pd.Affiche cette aide
:pt.:hp2.-i:ehp2.
:pd.Lit aussi l'entree standard apres les fichiers
:pt.:hp2.-l:ehp2.
:pd.Impression (accepte, sans effet)
:pt.:hp2.-N:ehp2.
:pd.eqn&colon. pas de saut de ligne apres les delimiteurs (accepte)
:pt.:hp2.-v:ehp2.
:pd.Affiche le numero de version
:pt.:hp2.-V:ehp2.
:pd.Affiche la ligne de commande du pipeline au lieu de l'executer
:pt.:hp2.-X:ehp2.
:pd.Previsualisation (accepte, sans effet)
:pt.:hp2.-z:ehp2.
:pd.Supprime la sortie, ne garde que les messages d'erreur
:pt.:hp2.-Z:ehp2.
:pd.Sortie intermediaire (format ditroff) sans post-processeur
:pt.:hp2.-wname -Wname:ehp2.
:pd.Active/desactive des avertissements (acceptes)
:pt.:hp2.-mname:ehp2.
:pd.Charge le paquetage de macros tmac.name (an est integre)
:pt.:hp2.-Fdir:ehp2.
:pd.-Mdir Repertoires de recherche des macros
:pt.:hp2.-Tdev:ehp2.
:pd.Peripherique&colon. ascii (defaut), utf8, latin1, ps, dvi ...
:pt.:hp2.-ffam:ehp2.
:pd.Famille de polices (acceptee)
:pt.:hp2.-dcs:ehp2.
:pd.Definit la chaine c (ou name=valeur)
:pt.:hp2.-rcn:ehp2.
:pd.Definit le registre c (ou name=valeur)
:pt.:hp2.-nnum:ehp2.
:pd.Numero de la premiere page
:pt.:hp2.-olist:ehp2.
:pd.N'imprime que les pages de la liste (ex&colon. 1,3-5)
:pt.:hp2.-Parg:ehp2.
:pd.Argument pour le post-processeur (accepte)
:pt.:hp2.files:ehp2.
:pd.Fichiers a formater (- pour l'entree standard)
:pt.:hp2./?, --help:ehp2.
:pd.Affiche cette aide
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'effectuer le formatage de document systeme au premier plan.
:p.:hp7.Exemple:ehp7.
:xmp.
groff -man -Tascii PAGE.1 | more
groff -Tascii NOTES.TR > NOTES.TXT
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_NROFF.nroff:elink., :link reftype=hd refid=B_EQN.eqn:elink., :link reftype=hd refid=B_GPIC.gpic:elink., :link reftype=hd refid=B_GREFER.grefer:elink., :link reftype=hd refid=B_GSOELIM.gsoelim:elink., :link reftype=hd refid=B_LXF.Famille troff:elink..
:h3 res=1201 id=B_GSOELIM.gsoelim
:i1.gsoelim (Bash)
:p.:hp2.gsoelim:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
gsoelim [ -Cv ] [ -Idir ] [ files ... ]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-C:ehp2.
:pd.Reconnait .so meme suivi d'un caractere autre qu'un espace
:pt.:hp2.-v:ehp2.
:pd.Affiche le numero de version
:pt.:hp2.-Idir:ehp2.
:pd.Ajoute dir au chemin de recherche des fichiers inclus
:pt.:hp2.files:ehp2.
:pd.Fichiers a traiter (- ou aucun&colon. entree standard)
:pt.:hp2./?, --help:ehp2.
:pd.Affiche cette aide
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'interpreter les requetes .so en sortie groff.
:p.:hp7.Exemple:ehp7.
:xmp.
gsoelim LIVRE.TR | groff -Tascii
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_GROFF.groff:elink., :link reftype=hd refid=B_LXF.Famille troff:elink..
:h3 res=1202 id=B_LKBIB.lkbib
:i1.lkbib (Bash)
:p.:hp2.lkbib:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
lkbib [ -v ] [ -ifields ] [ -pfilename ] [ -tn
    ] key ...
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-v:ehp2.
:pd.Affiche le numero de version
:pt.:hp2.-ifields:ehp2.
:pd.Ignore ces champs (lettres) lors de la recherche
:pt.:hp2.-pfilename:ehp2.
:pd.Base de donnees bibliographique (repetable; defaut&colon. variable REFER)
:pt.:hp2.-tn:ehp2.
:pd.Tronque les mots-cles a n caracteres (defaut&colon. 6)
:pt.:hp2.key:ehp2.
:pd.Mots-cles recherches (tous doivent se trouver dans la notice)
:pt.:hp2./?, --help:ehp2.
:pd.Affiche cette aide
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'effectuer la recherche bibliographique dans les bases de donnees.
:p.:hp7.Exemple:ehp7.
:xmp.
lkbib -pBIBLIO.REF Knuth 1984
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_GLOOKBIB.glookbib:elink., :link reftype=hd refid=B_GREFER.grefer:elink., :link reftype=hd refid=B_LXF.Famille troff:elink..
:h3 res=1203 id=B_MTEST.mtest
:i1.mtest (Bash)
:p.:hp2.mtest:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
mtest [fichier-de-configuration]
:exmp.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de lancer le testeur de configuration mtools.
:p.Sans nom, MTOOLSRC et les noms de configuration usuels sont testes.
:p.:hp7.Exemple:ehp7.
:xmp.
mtest
mtest C&colon./ETC/MTOOLS.CONF
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_LXF.Famille troff:elink..
:h3 res=1204 id=B_NEQN.neqn
:i1.neqn (Bash)
:p.:hp2.neqn:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
neqn [fichier]
:exmp.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de lancer le pr&ea.processeur d'&ea.quations pour troff.
:p.Sans fichier, lit l'entree standard. Traite les equations placees entre les requetes .EQ et .EN.
:p.:hp7.Exemple:ehp7.
:xmp.
neqn FORMULES.TR | nroff
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_EQN.eqn:elink., :link reftype=hd refid=B_NROFF.nroff:elink., :link reftype=hd refid=B_LXF.Famille troff:elink..
:h3 res=1205 id=B_NROFF.nroff
:i1.nroff (Bash)
:p.:hp2.nroff:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
NROFF [options] [fichier]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2./?:ehp2.
:pd.Affiche cette aide
:pt.:hp2.--help:ehp2.
:pd.Affiche cette aide
:pt.:hp2.-h:ehp2.
:pd.Affiche cette aide
:pt.:hp2.-e:ehp2.
:pd.Mode echo
:pt.:hp2.-i:ehp2.
:pd.Lecture depuis l'entree standard
:pt.:hp2.-q:ehp2.
:pd.Mode silencieux
:pt.:hp2.-mNOM:ehp2.
:pd.Utilise le fichier de macros NOM
:pt.:hp2.-nN:ehp2.
:pd.Commence a la page N
:pt.:hp2.-oLISTE:ehp2.
:pd.Imprime les pages de la liste
:pt.:hp2.-raN:ehp2.
:pd.Definit le registre a
:pt.:hp2.-sN:ehp2.
:pd.Definit l'espacement
:pt.:hp2.-TNOM:ehp2.
:pd.Definit le type de terminal
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'effectuer le formatage de documents pour l'affichage ou l'impression.
:p.:hp7.Exemple:ehp7.
:xmp.
nroff -man PAGE.1 | more
nroff NOTES.TR
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_GROFF.groff:elink., :link reftype=hd refid=B_NEQN.neqn:elink., :link reftype=hd refid=B_CHECKNR.checknr:elink., :link reftype=hd refid=B_LXF.Famille troff:elink..
:h3 res=1206 id=B_REF.ref
:i1.ref (Bash)
:p.:hp2.ref:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ref [-t] [-x] [-c classe]... [-f fichier]...
    tag
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-t:ehp2.
:pd.Afficher le tag, le fichier et l'adresse
:pt.:hp2.-x:ehp2.
:pd.Afficher une ligne de reference croisee
:pt.:hp2.-c:ehp2.
:pd.Limiter les resultats a une classe
:pt.:hp2.-f:ehp2.
:pd.Limiter les resultats a un fichier source
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'afficher l'ent&ec.te d'une fonction C.
:p.Lit le fichier tags du r&ea.pertoire courant.
:p.:hp7.Exemple:ehp7.
:xmp.
ctags *.C; ref main
ref -f TAGS lire_fichier
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_CTAGS.ctags:elink., :link reftype=hd refid=B_ETAGS.etags:elink., :link reftype=hd refid=B_LXF.Famille troff:elink..
:h2 res=1207 id=B_LXG.Linux &colon. D&ea.veloppement
:p.Outils de programmation &colon. pr&ea.processeur, index de sources, conversion de scripts, en-t&ec.tes de programmes, gestion de versions, make. Ces commandes sont int&ea.gr&ea.es &ag. BASH.EXE (port&ea.es des programmes de LINUX-0) ; nom --help affiche leur aide.
:ul compact.
:li.:link reftype=hd refid=B_A2P.a2p:elink. &colon. traduit un script AWK en script Perl
:li.:link reftype=hd refid=B_ACLOCAL.aclocal:elink. &colon. produit aclocal.m4 (configure.ac)
:li.:link reftype=hd refid=B_ADDR2LINE.addr2line:elink. &colon. adresse -> fichier et ligne (DWARF d'un ELF)
:li.:link reftype=hd refid=B_ANSI2KNR.ansi2knr:elink. &colon. convertit les fonctions ANSI C en C K&amp.R
:li.:link reftype=hd refid=B_CPP.cpp:elink. &colon. pr&ea.processeur C minimal (#define)
:li.:link reftype=hd refid=B_CTAGS.ctags:elink. &colon. index des fonctions C (fichier tags)
:li.:link reftype=hd refid=B_CVS.cvs:elink. &colon. gestion de versions (d&ea.p&oc.t local simplifi&ea.)
:li.:link reftype=hd refid=B_ETAGS.etags:elink. &colon. index des sources pour Emacs (fichier TAGS)
:li.:link reftype=hd refid=B_GPERF.gperf:elink. &colon. g&ea.n&ea.rateur de fonction de hachage parfaite (C)
:li.:link reftype=hd refid=B_H2PH.h2ph:elink. &colon. convertit les en-t&ec.tes C (.h) en Perl (.ph)
:li.:link reftype=hd refid=B_LDD.ldd:elink. &colon. DLL import&ea.es d'un programme (PE, LX, NE, ELF)
:li.:link reftype=hd refid=B_LEX.lex:elink. &colon. g&ea.n&ea.rateur d'analyseurs lexicaux (lex.yy.c)
:li.:link reftype=hd refid=B_MAKE.make:elink. &colon. moteur de production &colon. refait les cibles d'un Makefile
:li.:link reftype=hd refid=B_MKMANIFEST.mkmanifest:elink. &colon. script mv pour retrouver des noms UNIX
:li.:link reftype=hd refid=B_READELF.readelf:elink. &colon. en-t&ec.te d'un ELF, PE, LX ou NE
:li.:link reftype=hd refid=B_S2P.s2p:elink. &colon. traduit un script sed en script Perl
:eul.
:h3 res=1208 id=B_A2P.a2p
:i1.a2p (Bash)
:p.:hp2.a2p:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
A2P [-Dnumber] [-Fcharacter] [-nfieldlist]
    [-number] [-o] [filename]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-D<nombre>:ehp2.
:pd.Fixe le niveau de debug
:pt.:hp2.-F<caractere>:ehp2.
:pd.Fixe le s&ea.parateur de champ
:pt.:hp2.-n<listechamp>:ehp2.
:pd.Sp&ea.cifie la liste des champs
:pt.:hp2.-<nombre>:ehp2.
:pd.Nombre maximum d'enregistrements
:pt.:hp2.-o:ehp2.
:pd.Sortie vers fichier
:pt.:hp2.filename:ehp2.
:pd.Nom du fichier script AWK
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de traduire un script AWK vers un script PERL.
:p.:hp7.Exemple:ehp7.
:xmp.
a2p SCRIPT.AWK > SCRIPT.PL
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_AWK.awk:elink., :link reftype=hd refid=B_S2P.s2p:elink., :link reftype=hd refid=B_PERL.perl:elink., :link reftype=hd refid=B_LXG.D&ea.veloppement:elink..
:h3 res=1209 id=B_ACLOCAL.aclocal
:i1.aclocal (Bash)
:p.:hp2.aclocal:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
aclocal [OPTION]...
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-I REP:ehp2.
:pd.ajouter le r&ea.pertoire &ag. la liste de recherche pour des fichiers .m4
:pt.:hp2.--install:ehp2.
:pd.copier les fichiers tiers vers le premier r&ea.pertoire -I
:pt.:hp2.--dry-run:ehp2.
:pd.simuler, mais ne pas mettre &ag. jour de fichier
:pt.:hp2.--force:ehp2.
:pd.toujours mettre &ag. jour le fichier de sortie
:pt.:hp2.--output=FICHIER:ehp2.
:pd.mettre la sortie dans FICHIER (defaut aclocal.m4)
:pt.:hp2.--print-ac-dir:ehp2.
:pd.afficher le r&ea.pertoire contenant les fichiers .m4 syst&eg.me
:pt.:hp2.--verbose:ehp2.
:pd.afficher ce qui est fait
:pt.:hp2.--version:ehp2.
:pd.afficher le num&ea.ro de version et quitter
:pt.:hp2.--help:ehp2.
:pd.afficher ce texte d'aide
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de g&ea.n&ea.rer aclocal.m4 en analysant configure.ac ou configure.in.
:p.:hp7.Exemple:ehp7.
:xmp.
aclocal
aclocal --output=aclocal.m4
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_MAKE.make:elink., :link reftype=hd refid=B_LXG.D&ea.veloppement:elink..
:h3 res=1210 id=B_ADDR2LINE.addr2line
:i1.addr2line (Bash)
:p.:hp2.addr2line:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
addr2line [-a] [-f] [-s] [-e FICHIER]
    ADRESSE...
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-e FICHIER:ehp2.
:pd.Executable a examiner (defaut &colon. a.out)
:pt.:hp2.-a:ehp2.
:pd.Affiche chaque adresse
:pt.:hp2.-f:ehp2.
:pd.Affiche le nom de fonction si un symbole existe
:pt.:hp2.-s:ehp2.
:pd.Affiche seulement le nom de base du fichier source
:pt.:hp2.-p:ehp2.
:pd.Affiche chaque resultat sur une ligne
:pt.:hp2.-v, --version:ehp2.
:pd.Affiche la version
:pt.:hp2.--help:ehp2.
:pd.Affiche cette aide
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de convertir les adresses en fichiers et lignes source.
:p.Support &colon. ELF32 little-endian avec DWARF .debug_line versions 2 a 4.
:p.:hp7.Exemple:ehp7.
:xmp.
addr2line -e PROGRAMME.ELF 0x8048123
addr2line -f -e PROGRAMME.ELF 0x1000
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_READELF.readelf:elink., :link reftype=hd refid=B_LXG.D&ea.veloppement:elink..
:h3 res=1211 id=B_ANSI2KNR.ansi2knr
:i1.ansi2knr (Bash)
:p.:hp2.ansi2knr:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ansi2knr [--filename NOM] [ENTREE [SORTIE]]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.--filename NOM:ehp2.
:pd.Nom utilise dans les directives #line
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de convertir les d&ea.finitions ANSI C en K&amp.R C.
:p.Sans fichiers, utilise stdin et stdout.
:p.:hp7.Exemple:ehp7.
:xmp.
ansi2knr NOUVEAU.C ANCIEN.C
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_CPP.cpp:elink., :link reftype=hd refid=B_LXG.D&ea.veloppement:elink..
:h3 res=1212 id=B_CPP.cpp
:i1.cpp (Bash)
:p.:hp2.cpp:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
cpp source.c [cible.c]
:exmp.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'effectuer un traitement pr&ea.processeur du langage de programmation C.
:p.Sans cible (ou -), le r&ea.sultat va sur la sortie standard ; source - &colon. entr&ea.e standard. Seules les directives #define (sans param&eg.tres) sont trait&ea.es.
:p.:hp7.Exemple:ehp7.
:xmp.
cpp SOURCE.C
cpp PROGRAMME.C PROGRAMME.I
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_ANSI2KNR.ansi2knr:elink., :link reftype=hd refid=B_MAKE.make:elink., :link reftype=hd refid=B_LXG.D&ea.veloppement:elink..
:h3 res=1213 id=B_CTAGS.ctags
:i1.ctags (Bash)
:p.:hp2.ctags:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ctags [-BSstvraT] fichier ...
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-B:ehp2.
:pd.Utiliser des motifs de recherche arriere
:pt.:hp2.-S:ehp2.
:pd.Convertir les noms de tags en majuscules
:pt.:hp2.-s:ehp2.
:pd.Inclure les structures, unions et enumerations
:pt.:hp2.-t:ehp2.
:pd.Inclure les noms de typedef
:pt.:hp2.-v:ehp2.
:pd.Produire le format d'index vgrind
:pt.:hp2.-r:ehp2.
:pd.Parcourir recursivement les repertoires
:pt.:hp2.-a:ehp2.
:pd.Ajouter les tags a l'index existant
:pt.:hp2.-T:ehp2.
:pd.Produire le format cxref
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de g&ea.n&ea.r&ea. des tags pour les fichiers source C et C++.
:p.Sortie par defaut &colon. tags; les autres formats utilisent vgrind ou cxref.
:p.:hp7.Exemple:ehp7.
:xmp.
ctags *.C *.H
ctags -s -t *.C
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_ETAGS.etags:elink., :link reftype=hd refid=B_REF.ref:elink., :link reftype=hd refid=B_LXG.D&ea.veloppement:elink..
:h3 res=1214 id=B_CVS.cvs
:i1.cvs (Bash)
:p.:hp2.cvs:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
cvs [-qQfn] [-d depot] commande [options]
    [fichiers ...]
:exmp.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de g&ea.rer un d&ea.pot local de revisions de sources.
:xmp.
 init [repertoire]          Creer un depot
 add fichier ...            Ajouter des fichiers au suivi
 commit [-m message]        Enregistrer les fichiers modifies
 status [fichier ...]       Afficher l'etat des fichiers suivis
 log [fichier ...]          Afficher l'historique des revisions
 diff [fichier ...]         Signaler les fichiers modifies
 checkout [fichier ...]     Restaurer les fichiers du depot
 update [fichier ...]       Restaurer les fichiers absents
 remove fichier ...         Retirer du suivi, sans effacer le fichier
 -d REP  Choisir le depot local (defaut .cvs)
 -q      Supprimer les messages ordinaires
 -n      Ne modifier ni depot ni fichiers de travail
Implementation locale Pascal; aucun serveur CVS n'est utilise.
:exmp.
:p.:hp7.Exemple:ehp7.
:xmp.
cvs init
cvs add PROGRAMME.PAS
cvs commit -m "premiere version"
cvs log PROGRAMME.PAS
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_DIFF.diff:elink., :link reftype=hd refid=B_MERGE.merge:elink., :link reftype=hd refid=B_LXG.D&ea.veloppement:elink..
:h3 res=1215 id=B_ETAGS.etags
:i1.etags (Bash)
:p.:hp2.etags:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ETAGS [options] fichier ...
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-a, --append:ehp2.
:pd.Ajouter au fichier TAGS
:pt.:hp2.-C, --c++:ehp2.
:pd.Analyser le code C/C++
:pt.:hp2.-D, --no-defines:ehp2.
:pd.Ignorer les macros #define
:pt.:hp2.-d, --defines:ehp2.
:pd.Inclure les macros #define
:pt.:hp2.-H, -h, --help:ehp2.
:pd.Afficher cette aide
:pt.:hp2.-i, --include fichier:ehp2.
:pd.Ajouter une reference TAGS
:pt.:hp2.-l, --language langage:ehp2.
:pd.Forcer le langage
:pt.:hp2.-o, --output fichier:ehp2.
:pd.Nom du fichier de sortie
:pt.:hp2.-r, --regex texte:ehp2.
:pd.Baliser les lignes contenant le texte
:pt.:hp2.-R, --noregex:ehp2.
:pd.Desactiver les balises regex
:pt.:hp2.-S, --ignore-indentation:ehp2.
:pd.Ignorer l'indentation initiale
:pt.:hp2.-V, --version:ehp2.
:pd.Afficher la version
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de automatiquement g&ea.n&ea.rer et mettre a jour un fichier TAGS pour Emacs.
:p.:hp7.Exemple:ehp7.
:xmp.
etags *.C *.H
etags -o TAGS *.PAS
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_CTAGS.ctags:elink., :link reftype=hd refid=B_EMACS.emacs:elink., :link reftype=hd refid=B_LXG.D&ea.veloppement:elink..
:h3 res=1216 id=B_GPERF.gperf
:i1.gperf (Bash)
:p.:hp2.gperf:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
gperf [ -adghijklnoprsStv ] [ filekey ]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-a:ehp2.
:pd.Genere des prototypes ANSI C
:pt.:hp2.-d:ehp2.
:pd.Mode debogage (statistiques)
:pt.:hp2.-g:ehp2.
:pd.Genere du code GNU C (__inline)
:pt.:hp2.-h:ehp2.
:pd.Affiche cette aide
:pt.:hp2.-i n:ehp2.
:pd.Valeur initiale des valeurs associees (defaut&colon. 0)
:pt.:hp2.-j n:ehp2.
:pd.Pas d'increment des valeurs associees (defaut&colon. 5, 0=aleatoire)
:pt.:hp2.-k liste:ehp2.
:pd.Positions des caracteres de la clef (ex&colon. 1,2,$ ou *)
:pt.:hp2.-l:ehp2.
:pd.Compare la longueur avant la comparaison de chaines
:pt.:hp2.-n:ehp2.
:pd.N'inclut pas la longueur dans la valeur de hachage
:pt.:hp2.-o:ehp2.
:pd.Reordonne les clefs par frequence
:pt.:hp2.-p:ehp2.
:pd.La fonction retourne un pointeur au lieu d'un booleen
:pt.:hp2.-r:ehp2.
:pd.Valeurs associees initiales aleatoires
:pt.:hp2.-s n:ehp2.
:pd.Multiplicateur de taille de la table des valeurs
:pt.:hp2.-S:ehp2.
:pd.Genere une instruction switch
:pt.:hp2.-t:ehp2.
:pd.Autorise un type struct defini par l'utilisateur
:pt.:hp2.-v:ehp2.
:pd.Affiche la version
:pt.:hp2.filekey:ehp2.
:pd.Fichier de clefs (defaut&colon. entree standard)
:pt.:hp2./?, --help:ehp2.
:pd.Affiche cette aide
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'effectuer la creation d'une fonction hachee a partir d'un ensemble de clefs.
:p.:hp7.Exemple:ehp7.
:xmp.
gperf MOTSCLES.GPERF > HACHAGE.C
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_LEX.lex:elink., :link reftype=hd refid=B_MAKE.make:elink., :link reftype=hd refid=B_LXG.D&ea.veloppement:elink..
:h3 res=1217 id=B_H2PH.h2ph
:i1.h2ph (Bash)
:p.:hp2.h2ph:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
h2ph [-d destination] [-r | -a] [-l]
    [fichiers]
:exmp.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de convertir les directives des ent&ec.tes C en fichiers Perl .ph.
:p.Sans fichier &colon. stdin vers stdout. Destination par defaut &colon. . Options &colon. -r &colon. Ce param&eg.tre active le mode recursif -a &colon. Ce param&eg.tre active le suivi des inclusions locales -D &colon. Ce param&eg.tre active le traitement des commentaires C -Q &colon. Ce param&eg.tre active le mode silencieux -l &colon. Ce param&eg.tre active la replication des liens symboliques (indisponible avec DOS seul). Macros simples, #include, #if, #ifdef, #ifndef, #else, #elif, #endif, #undef.
:p.:hp7.Exemple:ehp7.
:xmp.
h2ph -d C&colon./PERL STDIO.H
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_PERL.perl:elink., :link reftype=hd refid=B_LXG.D&ea.veloppement:elink..
:h3 res=1218 id=B_LDD.ldd
:i1.ldd (Bash)
:p.:hp2.ldd:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ldd [ -d | -r ] [ -f ] [ -i ] [ -l ] [ -s ] [
    -v ] filename
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-v:ehp2.
:pd.Affiche les informations de version et quitte
:pt.:hp2.-V:ehp2.
:pd.Affiche les informations de version du resolveur de liens (ld.so)
:pt.:hp2.-d:ehp2.
:pd.Effectue les deplacements et signale les fonctions et objets manquants
:pt.:hp2.-r:ehp2.
:pd.Identique a -d&colon. deplacements, objets et fonctions manquants
:pt.:hp2.-s:ehp2.
:pd.Affiche le chemin de recherche et les repertoires essayes
:pt.:hp2.-i:ehp2.
:pd.Affiche l'ordre d'initialisation des objets (approximation)
:pt.:hp2.-f -l:ehp2.
:pd.Acceptees, sans effet (pas de fichier illisible ni de liaison differee a gerer ici) (les symboles manquants sont ecrits sur la sortie d'erreur)
:pt.:hp2.--help:ehp2.
:pd.Affiche cette aide
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'afficher la liste des dependances dynamiques des fichiers executables ou des objets partages.
:p.ELF &colon. bibliotheques cherchees dans RPATH, LD_LIBRARY_PATH, RUNPATH, /etc/ld.so.conf et les repertoires systeme usuels. PE, LX, NE (OS2-Zero, OS/2) &colon. DLL cherchees dans le repertoire du programme, le repertoire courant, LIBPATH, PATH, C&colon.\ et C&colon.\OS2\DLL.
:p.:hp7.Exemple:ehp7.
:xmp.
ldd C&colon./VIEW.EXE
ldd -v C&colon./BASH.EXE
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_READELF.readelf:elink., :link reftype=hd refid=B_LXG.D&ea.veloppement:elink..
:h3 res=1219 id=B_LEX.lex
:i1.lex (Bash)
:p.:hp2.lex:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
lex [-c] [-n] [-t] [-v] [-e | -w] [-V -Q[y |
    n]] [file]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-c:ehp2.
:pd.Genere du C (par defaut)
:pt.:hp2.-n:ehp2.
:pd.Ne pas afficher le resume des statistiques (par defaut)
:pt.:hp2.-t:ehp2.
:pd.Ecrit le programme sur la sortie standard au lieu de lex.yy.c
:pt.:hp2.-v:ehp2.
:pd.Affiche un resume des statistiques sur la sortie d'erreur
:pt.:hp2.-e, -w:ehp2.
:pd.Caracteres larges (acceptes, sans effet)
:pt.:hp2.-V:ehp2.
:pd.Affiche la version
:pt.:hp2.-Q y|n:ehp2.
:pd.Ajoute (y) ou non (n) la version dans le fichier genere
:pt.:hp2.file:ehp2.
:pd.Specification lex (defaut&colon. entree standard)
:pt.:hp2./?, --help:ehp2.
:pd.Affiche cette aide
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de generer les programmes pour les taches lexicales.
:p.:hp7.Exemple:ehp7.
:xmp.
lex ANALYSE.L
lex -t ANALYSE.L > ANALYSE.C
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_GPERF.gperf:elink., :link reftype=hd refid=B_MAKE.make:elink., :link reftype=hd refid=B_LXG.D&ea.veloppement:elink..
:h3 res=1220 id=B_MAKE.make
:i1.make (Bash)
:p.:hp2.make:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
make [ -f makefile ] [ option ] ... target ...
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-b, -m:ehp2.
:pd.Ignorees (compatibilite)
:pt.:hp2.-B, --always-make:ehp2.
:pd.Reconstruit toutes les cibles
:pt.:hp2.-C dir, --directory=dir:ehp2.
:pd.Change de repertoire avant de lire les makefiles
:pt.:hp2.-d, --debug[=FLAGS]:ehp2.
:pd.Informations de debogage
:pt.:hp2.-e, --environment-overrides:ehp2.
:pd.Les variables d'environnement ont priorite
:pt.:hp2.-f file, --file=file:ehp2.
:pd.Makefile a utiliser (repetable)
:pt.:hp2.-i, --ignore-errors:ehp2.
:pd.Ignore les erreurs des commandes
:pt.:hp2.-I dir, --include-dir=dir:ehp2.
:pd.Repertoire de recherche pour include
:pt.:hp2.-j [n], -l [n]:ehp2.
:pd.Acceptes (execution toujours sequentielle)
:pt.:hp2.-k, --keep-going:ehp2.
:pd.Continue malgre les erreurs
:pt.:hp2.-L, --check-symlink-times:ehp2.
:pd.Accepte, sans effet
:pt.:hp2.-n, --dry-run, --just-print, --recon:ehp2.
:pd.Affiche les commandes sans les executer
:pt.:hp2.--no-builtin-rules, -r:ehp2.
:pd.Retire les regles implicites predefinies
:pt.:hp2.--no-builtin-variables, -R:ehp2.
:pd.Retire les variables predefinies
:pt.:hp2.-o file, --old-file=file, --assume-old=file:ehp2.
:pd.Considere le fichier comme ancien
:pt.:hp2.-p, --print-data-base:ehp2.
:pd.Affiche la base de donnees (regles et variables)
:pt.:hp2.-q, --question:ehp2.
:pd.Mode question (code de retour 1 si a refaire)
:pt.:hp2.-s, --silent, --quiet:ehp2.
:pd.Mode silencieux
:pt.:hp2.-S, --no-keep-going, --stop:ehp2.
:pd.Arrete a la premiere erreur
:pt.:hp2.-t, --touch:ehp2.
:pd.Met a jour les dates au lieu d'executer
:pt.:hp2.-v, --version:ehp2.
:pd.Affiche la version
:pt.:hp2.-w, --print-directory:ehp2.
:pd.Affiche le repertoire courant
:pt.:hp2.-W:ehp2.
:pd.file, --what-if=file, --new-file=file, --assume-new=file Considere le fichier comme modifie
:pt.:hp2.--warn-undefined-variables:ehp2.
:pd.Avertit des variables non definies
:pt.:hp2.VAR=valeur:ehp2.
:pd.Definit une variable (priorite maximale)
:pt.:hp2.--help, /?:ehp2.
:pd.Affiche cette aide
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de lancer le moteur de production, lequel effectue des commandes permettant la creation des fichiers.
:p.:hp7.Exemple:ehp7.
:xmp.
make
make -f MAKEFILE.OS2 tout
make -n propre
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_CVS.cvs:elink., :link reftype=hd refid=B_CPP.cpp:elink., :link reftype=hd refid=B_LXG.D&ea.veloppement:elink..
:h3 res=1221 id=B_MKMANIFEST.mkmanifest
:i1.mkmanifest (Bash)
:p.:hp2.mkmanifest:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
mkmanifest [files]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.files:ehp2.
:pd.Noms UNIX; les chemins sont retires, aucun fichier n'est lu. /?, --help, -h, /h, /H
:pt.:hp2.-V, --version:ehp2.
:pd.
:pt.:hp2.--:ehp2.
:pd.Fin des options / End of options
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de fabriquer un manifeste pour restituer les noms de fichiers UNIX.
:p.Ecrit les commandes mv sur la sortie standard (conversion DOS 8.3 historique). Pas de noms VFAT ni de resolution des collisions; executer dans le repertoire des fichiers.
:xmp.
  mkmanifest very_long_name 2.many.dots illegal&colon. good.c prn.dev Capital > manifest
  sh manifest
:exmp.
:p.:hp7.Exemple:ehp7.
:xmp.
mkmanifest * > RESTAURE.SH
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_MV.mv:elink., :link reftype=hd refid=B_LXG.D&ea.veloppement:elink..
:h3 res=1222 id=B_READELF.readelf
:i1.readelf (Bash)
:p.:hp2.readelf:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
READELF -h|--file-header programme[.ELF]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.programme:ehp2.
:pd.Ce param&eg.tre permet d'indiquer le nom du programme.
:pt.:hp2.-h:ehp2.
:pd.Ce param&eg.tre permet d'indiquer qu'il faut afficher les informations d'ent&ec.te.
:pt.:hp2.--file-header:ehp2.
:pd.Ce param&eg.tre permet d'indiquer qu'il faut afficher les informations d'ent&ec.te.
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'afficher des informations sur un ELF.
:p.Sous OS2-Zero, -h montre aussi l'en-t&ec.te des ex&ea.cutables et DLL PE (OS2PC), LX (OS/2 2.x, Warp), NE (OS/2 1.x) et MZ (MS-DOS), compress&ea.s (OS2Z) ou non. Voir aussi ldd (liste des DLL import&ea.es).
:p.:hp7.Exemple:ehp7.
:xmp.
readelf -h C&colon./BASH.EXE
readelf --file-header PROGRAMME.ELF
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_LDD.ldd:elink., :link reftype=hd refid=B_ADDR2LINE.addr2line:elink., :link reftype=hd refid=B_STRINGS.strings:elink., :link reftype=hd refid=B_LXG.D&ea.veloppement:elink..
:h3 res=1223 id=B_S2P.s2p
:i1.s2p (Bash)
:p.:hp2.s2p:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
s2p [-n] [-D] [-e script] [-f fichier-script]
    [fichier]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-n:ehp2.
:pd.Ne pas afficher les lignes par defaut
:pt.:hp2.-D:ehp2.
:pd.Activer le mode debug
:pt.:hp2.-e script:ehp2.
:pd.Specifier un script sed a traduire
:pt.:hp2.-f fichier:ehp2.
:pd.Specifier un fichier contenant un script sed
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de traduire les scripts sed de base en Perl.
:p.Sans script, les commandes sed sont lues depuis l'entree standard. Commandes gerees &colon. s///, d, p, q, = et adresses simples.
:p.:hp7.Exemple:ehp7.
:xmp.
s2p -e 's/a/b/g' > SCRIPT.PL
s2p -f SCRIPT.SED > SCRIPT.PL
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_SED.sed:elink., :link reftype=hd refid=B_A2P.a2p:elink., :link reftype=hd refid=B_PERL.perl:elink., :link reftype=hd refid=B_LXG.D&ea.veloppement:elink..
:h2 res=1224 id=B_LXH.Linux &colon. Langages et images
:p.Interpr&eg.tes (Perl, Python), conversions d'images vers Netpbm et parcours de grands fichiers. Ces commandes sont int&ea.gr&ea.es &ag. BASH.EXE (port&ea.es des programmes de LINUX-0) ; nom --help affiche leur aide.
:ul compact.
:li.:link reftype=hd refid=B_ANYTOPNM.anytopnm:elink. &colon. image Netpbm ou BMP en Netpbm (PNM)
:li.:link reftype=hd refid=B_ASCIITOPGM.asciitopgm:elink. &colon. dessin ASCII en image PGM
:li.:link reftype=hd refid=B_ATKTOPBM.atktopbm:elink. &colon. raster Andrew Toolkit en image PBM
:li.:link reftype=hd refid=B_BFS.bfs:elink. &colon. parcours interactif d'un grand fichier texte
:li.:link reftype=hd refid=B_LISPMTOPGM.lispmtopgm:elink. &colon. bitmap de machine Lisp en image PGM
:li.:link reftype=hd refid=B_MACPTOPBM.macptopbm:elink. &colon. image MacPaint en image PBM
:li.:link reftype=hd refid=B_MTVTOPPM.mtvtoppm:elink. &colon. image du traceur MTV/PRT en image PPM
:li.:link reftype=hd refid=B_PERL.perl:elink. &colon. interpr&eg.te Perl simplifi&ea. (fichier .PL ou -e)
:li.:link reftype=hd refid=B_PYTHON.python:elink. &colon. Python 3 (PYTHON3.EXE), sinon interpr&eg.te minimal
:eul.
:h3 res=1225 id=B_ANYTOPNM.anytopnm
:i1.anytopnm (Bash)
:p.:hp2.anytopnm:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
anytopnm FICHIER
:exmp.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de convertir une image prise en charge en format Netpbm.
:p.Formats pris en charge &colon. P1-P6 et BMP non compresse 1/4/8/24/32 bits. Le resultat est ecrit sur la sortie standard.
:p.:hp7.Exemple:ehp7.
:xmp.
anytopnm IMAGE.BMP > IMAGE.PNM
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_ASCIITOPGM.asciitopgm:elink., :link reftype=hd refid=B_MACPTOPBM.macptopbm:elink., :link reftype=hd refid=B_LXH.Langages et images:elink..
:h3 res=1226 id=B_ASCIITOPGM.asciitopgm
:i1.asciitopgm (Bash)
:p.:hp2.asciitopgm:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
asciitopgm [-d diviseur] hauteur largeur
    [fichier]
:exmp.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de convertir un dessin ASCII en image PGM.
:p.Chaque caractere est un pixel; un + initial superpose la ligne precedente. La sortie est un PGM brut P5 de valeur maximale 127.
:p.:hp7.Exemple:ehp7.
:xmp.
asciitopgm 24 80 DESSIN.TXT > DESSIN.PGM
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_ANYTOPNM.anytopnm:elink., :link reftype=hd refid=B_LXH.Langages et images:elink..
:h3 res=1227 id=B_ATKTOPBM.atktopbm
:i1.atktopbm (Bash)
:p.:hp2.atktopbm:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
atktopbm [fichier]
:exmp.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de convertir un objet raster Andrew Toolkit en PBM.
:p.Sans fichier, lit stdin; produit un PBM brut P4 sur stdout. Prend en charge les rasters BE2 version 2 et ulterieure.
:p.:hp7.Exemple:ehp7.
:xmp.
atktopbm DESSIN.ATK > DESSIN.PBM
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_ANYTOPNM.anytopnm:elink., :link reftype=hd refid=B_LXH.Langages et images:elink..
:h3 res=1228 id=B_BFS.bfs
:i1.bfs (Bash)
:p.:hp2.bfs:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
bfs [-] fichier
:exmp.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de parcourir interactivement un grand fichier texte.
:xmp.
Commandes &colon. p afficher, n afficher avec numero, = numero,
            /texte/ chercher avant, ?texte? chercher arriere,
            g/texte/p afficher les correspondances, f fichier, q quitter.
:exmp.
:p.:hp7.Exemple:ehp7.
:xmp.
bfs GRAND.TXT
bfs - JOURNAL.TXT
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_LESS.less:elink., :link reftype=hd refid=B_ED.ed:elink., :link reftype=hd refid=B_LXH.Langages et images:elink..
:h3 res=1229 id=B_LISPMTOPGM.lispmtopgm
:i1.lispmtopgm (Bash)
:p.:hp2.lispmtopgm:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
lispmtopgm [lispmfile]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.lispmfile:ehp2.
:pd.Fichier bitmap Lisp Machine (defaut&colon. entree standard)
:pt.:hp2./?, --help:ehp2.
:pd.Affiche cette aide
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'effectuer la conversion d'un fichier de bitmap machine Lisp a un format PGM.
:p.Le PGM (P5) est ecrit sur la sortie standard; redirigez-la dans un fichier.
:p.:hp7.Exemple:ehp7.
:xmp.
lispmtopgm IMAGE.LISPM > IMAGE.PGM
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_ANYTOPNM.anytopnm:elink., :link reftype=hd refid=B_LXH.Langages et images:elink..
:h3 res=1230 id=B_MACPTOPBM.macptopbm
:i1.macptopbm (Bash)
:p.:hp2.macptopbm:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
macptopbm [-extraskip N] [macpfile]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-extraskip N:ehp2.
:pd.Saute N octets supplementaires au debut du fichier (ex&colon. 128 pour un en-tete MacBinary/finderinfo)
:pt.:hp2.macpfile:ehp2.
:pd.Fichier MacPaint (defaut&colon. entree standard)
:pt.:hp2./?, --help:ehp2.
:pd.Affiche cette aide
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'effectuer la conversion d'un fichier d'image MacPaint au format portable Bitmap.
:p.Le PBM (P4, 576x720 au maximum) est ecrit sur la sortie standard; redirigez-la.
:p.:hp7.Exemple:ehp7.
:xmp.
macptopbm DESSIN.MAC > DESSIN.PBM
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_ANYTOPNM.anytopnm:elink., :link reftype=hd refid=B_LXH.Langages et images:elink..
:h3 res=1231 id=B_MTVTOPPM.mtvtoppm
:i1.mtvtoppm (Bash)
:p.:hp2.mtvtoppm:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
mtvtoppm [mtvfile]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.mtvfile:ehp2.
:pd.Fichier MTV; absent ou - &colon. entree standard.
:pt.:hp2./?, --help, -h, /h, /H:ehp2.
:pd.Affiche cette aide.
:pt.:hp2.--version:ehp2.
:pd.
:pt.:hp2.--:ehp2.
:pd.Fin des options.
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de convertir une image du traceur MTV ou PRT en PPM couleur.
:p.Entree &colon. largeur hauteur sur une ligne, puis 3 octets RVB par pixel. Sortie standard &colon. PPM binaire P6, valeur maximale 255. Dimensions positives; taille RVB limitee a 2147483647 octets.
:xmp.
  mtvtoppm image.mtv > image.ppm
  mtvtoppm < image.mtv > image.ppm
:exmp.
:p.:hp7.Exemple:ehp7.
:xmp.
mtvtoppm SCENE.MTV > SCENE.PPM
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_ANYTOPNM.anytopnm:elink., :link reftype=hd refid=B_LXH.Langages et images:elink..
:h3 res=1232 id=B_PERL.perl
:i1.perl (Bash)
:p.:hp2.perl:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
perl [-e code] [fichier.PL]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.fichier.PL:ehp2.
:pd.Ce param&eg.tre permet d'indiquer le fichier de code source Perl
:pt.:hp2.-e code:ehp2.
:pd.Ce param&eg.tre permet d'executer le code Perl indique
:pt.:hp2.--version:ehp2.
:pd.Ce param&eg.tre permet de demander la version de la commande.
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de lancer le langage de programmation Perl.
:p.Sans fichier ni -e, le programme est lu sur l'entr&ea.e standard.
:p.:hp7.Exemple:ehp7.
:xmp.
perl -e 'print "Bonjour\n"'
perl SCRIPT.PL
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_PYTHON.python:elink., :link reftype=hd refid=B_AWK.awk:elink., :link reftype=hd refid=B_A2P.a2p:elink., :link reftype=hd refid=B_LXH.Langages et images:elink..
:h3 res=1233 id=B_PYTHON.python
:i1.python (Bash)
:p.:hp2.python:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
python [option] ... [-c commande | -m module |
    fichier | -] [arguments] ...
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-c commande:ehp2.
:pd.ex&ea.cute le texte
:pt.:hp2.-m module:ehp2.
:pd.ex&ea.cute un module comme script
:pt.:hp2.fichier:ehp2.
:pd.script .PY &ag. ex&ea.cuter
:pt.:hp2.-:ehp2.
:pd.lit le programme sur l'entr&ea.e standard
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande lance Python 3 &colon. le programme C&colon.\PYTHON3.EXE d'OS2-Zero s'il est install&ea. (ses options sont alors celles de PYTHON3), sinon un interpr&eg.te minimal int&ea.gr&ea. &ag. BASH.
:p.Voir la page PYTHON3 des commandes externes pour les options compl&eg.tes.
:p.:hp7.Exemple:ehp7.
:xmp.
python SCRIPT.PY
python -c "print(2**100)"
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_PERL.perl:elink., :link reftype=hd refid=C_PYTHON3.PYTHON3 (OS/2):elink., :link reftype=hd refid=B_LXH.Langages et images:elink..
:h2 res=1234 id=B_LXI.Linux &colon. Comptes, r&ea.seau, donn&ea.es et presse-papiers
:p.Comptes d'utilisateurs (C&colon.\ETC\PASSWD, C&colon.\ETC\GROUP), r&ea.seau, tables MyISAM, copie de blocs et presse-papiers. Ces commandes sont int&ea.gr&ea.es &ag. BASH.EXE (port&ea.es des programmes de LINUX-0) ; nom --help affiche leur aide.
:ul compact.
:li.:link reftype=hd refid=B_CHSH.chsh:elink. &colon. change l'interpr&ea.teur de commande d'un utilisateur
:li.:link reftype=hd refid=B_DD.dd:elink. &colon. copie et conversion d'un fichier par blocs
:li.:link reftype=hd refid=B_GROUPDEL.groupdel:elink. &colon. supprime un groupe (C&colon.\ETC\GROUP)
:li.:link reftype=hd refid=B_IFCONFIG.ifconfig:elink. &colon. interfaces r&ea.seau eth0 et lo (TCPIP32.DLL)
:li.:link reftype=hd refid=B_MYISAMCHK.myisamchk:elink. &colon. v&ea.rifie et r&ea.pare les tables MyISAM (.MYI/.MYD)
:li.:link reftype=hd refid=B_USERADD.useradd:elink. &colon. ajoute un utilisateur (C&colon.\ETC\PASSWD)
:li.:link reftype=hd refid=B_USERDEL.userdel:elink. &colon. supprime un utilisateur (C&colon.\ETC\PASSWD)
:li.:link reftype=hd refid=B_XCLIP.xclip:elink. &colon. presse-papiers du syst&eg.me &colon. copier (entr&ea.e) ou coller (-o)
:li.:link reftype=hd refid=B_XSEL.xsel:elink. &colon. presse-papiers du syst&eg.me &colon. -i copier, -o coller, -c vider
:eul.
:h3 res=1235 id=B_CHSH.chsh
:i1.chsh (Bash)
:p.:hp2.chsh:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
chsh [option] [-R root] [ -s login_shell]
    [user]
chsh --dos -s login_shell
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.user:ehp2.
:pd.Indique le nom de l'utilisateur (sinon l'utilisateur courant)
:pt.:hp2.-l:ehp2.
:pd.Affiche la liste des interpr&ea.teurs de commande disponibles
:pt.:hp2.-R root:ehp2.
:pd.Indique le chemin du root de l'utilisateur
:pt.:hp2.-s login-shell:ehp2.
:pd.Indique le nom de l'interpr&ea.teur de commande
:pt.:hp2.--dos:ehp2.
:pd.Indique qu'il faut changer l'interpr&ea.teur de commande DOS
:pt.:hp2.--help:ehp2.
:pd.Affiche l'aide sur cette commande
:pt.:hp2.--list-shells:ehp2.
:pd.Affiche la liste des interpr&ea.teurs de commande disponibles
:pt.:hp2.--root root:ehp2.
:pd.Indique le chemin du root de l'utilisateur
:pt.:hp2.--shell login-shell:ehp2.
:pd.Indique le nom de l'interpr&ea.teur de commande
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de changer l'interpr&ea.teur de commande par d&ea.faut.
:p.Bases &colon. C&colon.\ETC\passwd et C&colon.\ETC\shells (cr&ea.&ea.es au besoin).
:p.:hp7.Exemple:ehp7.
:xmp.
chsh -s /bin/bash marie
chsh -l
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_USERADD.useradd:elink., :link reftype=hd refid=B_GETENT.getent:elink., :link reftype=hd refid=B_LXI.Comptes, r&ea.seau, donn&ea.es et presse-papiers:elink..
:h3 res=1236 id=B_DD.dd
:i1.dd (Bash)
:p.:hp2.dd:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
DD [if=source] [of=target] [bs=n] [count=n]
    [skip=n] [seek=n] [conv=valeur]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.if=source:ehp2.
:pd.Nom du fichier source (sinon l'entr&ea.e standard)
:pt.:hp2.of=target:ehp2.
:pd.Nom du fichier destinataire (sinon la sortie standard)
:pt.:hp2.bs=n:ehp2.
:pd.Taille des blocs lus et &ea.crits (512 par d&ea.faut)
:pt.:hp2.ibs=n, obs=n:ehp2.
:pd.Taille des blocs lus, &ea.crits
:pt.:hp2.count=n:ehp2.
:pd.Ne copie que n blocs
:pt.:hp2.skip=n:ehp2.
:pd.Saute n blocs au d&ea.but de l'entr&ea.e
:pt.:hp2.seek=n:ehp2.
:pd.Saute n blocs au d&ea.but de la sortie n &colon. suffixes c=1, w=2, b=512, kB=1000, K=1024, MB, M, GB, G
:pt.:hp2.status=valeur:ehp2.
:pd.none (aucun r&ea.sum&ea.), noxfer (sans vitesse), progress
:pt.:hp2.oflag=append:ehp2.
:pd.Ajoute a la fin du fichier destinataire
:pt.:hp2.conv=valeur:ehp2.
:pd.Indique le type de conversion (s&ea.par&ea. par des virgules) &colon. 437toansi De code de page 437 (IBM PC) &ag. ANSI ansito437 De ANSI &ag. code de page 437 (IBM PC)
:pt.:hp2.ascii:ehp2.
:pd.De EBCDIC &ag. ASCII
:pt.:hp2.ascii7:ehp2.
:pd.Conversion en ASCII 7 bits
:pt.:hp2.ebcdic:ehp2.
:pd.De ASCII &ag. EBCDIC
:pt.:hp2.ibm:ehp2.
:pd.De ASCII &ag. EBCDIC alternatif
:pt.:hp2.lcase:ehp2.
:pd.Change de majuscule &ag. minuscule
:pt.:hp2.not:ehp2.
:pd.Effectue une op&ea.ration de n&ea.gation des bits
:pt.:hp2.rot13:ehp2.
:pd.Effectue une op&ea.ration d'encodage rot13
:pt.:hp2.rot13c5d:ehp2.
:pd.Effectue une op&ea.ration d'encodage rot13c5d
:pt.:hp2.ucase:ehp2.
:pd.Change de minuscule &ag. majuscule
:pt.:hp2.notrunc:ehp2.
:pd.Ne tronque pas le fichier destinataire
:pt.:hp2.sync:ehp2.
:pd.Compl&eg.te chaque bloc lu par des octets nuls
:pt.:hp2.swab:ehp2.
:pd.&ea.change les octets de chaque paire
:pt.:hp2.noerror:ehp2.
:pd.Continue apr&eg.s une erreur de lecture
:pt.:hp2.excl:ehp2.
:pd.&ea.choue si le fichier destinataire existe
:pt.:hp2.nocreat:ehp2.
:pd.Ne cr&ea.e pas le fichier destinataire
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de convertir un fichier tant qu'il se copie.
:p.:hp7.Exemple:ehp7.
:xmp.
dd if=A.BIN of=B.BIN bs=512 count=10
dd if=DISQUE.IMG of=SECTEUR0.BIN bs=512 count=1
dd if=NOTES.TXT conv=ucase
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_CP.cp:elink., :link reftype=hd refid=B_FALLOCATE.fallocate:elink., :link reftype=hd refid=B_OD.od:elink., :link reftype=hd refid=B_LXI.Comptes, r&ea.seau, donn&ea.es et presse-papiers:elink..
:h3 res=1237 id=B_GROUPDEL.groupdel
:i1.groupdel (Bash)
:p.:hp2.groupdel:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
groupdel groupname
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.groupname:ehp2.
:pd.Indique le nom (ou le num&ea.ro) du groupe &ag. supprimer Base &colon. C&colon.\ETC\group (cr&ea.&ea.e au besoin)
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de supprimer un groupe du syst&eg.me.
:p.:hp7.Exemple:ehp7.
:xmp.
groupdel invites
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_GROUPS.groups:elink., :link reftype=hd refid=B_USERADD.useradd:elink., :link reftype=hd refid=B_USERDEL.userdel:elink., :link reftype=hd refid=B_LXI.Comptes, r&ea.seau, donn&ea.es et presse-papiers:elink..
:h3 res=1238 id=B_IFCONFIG.ifconfig
:i1.ifconfig (Bash)
:p.:hp2.ifconfig:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.IFCONFIG:ehp2.
:pd.Afficher les interfaces actives
:pt.:hp2.IFCONFIG -a:ehp2.
:pd.Afficher toutes les interfaces
:pt.:hp2.IFCONFIG -s:ehp2.
:pd.Affichage r&ea.sum&ea.
:pt.:hp2.IFCONFIG interface:ehp2.
:pd.Afficher une interface sp&ea.cifique
:pt.:hp2.IFCONFIG eth0 adresse [netmask masque]:ehp2.
:pd.Fixer l'adresse IP
:pt.:hp2.IFCONFIG eth0 dhcp:ehp2.
:pd.Revenir au DHCP
:pt.:hp2.IFCONFIG eth0 up|down:ehp2.
:pd.Activer ou d&ea.sactiver l'interface
:eparml.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.interface:ehp2.
:pd.Nom de l'interface (eth0, ou lan0 ; lo &colon. boucle locale)
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'effectuer la configuration et l'affichage des interfaces r&ea.seau.
:p.:hp2.Exemples:ehp2.
:xmp.
  IFCONFIG                    # Afficher interfaces actives
  IFCONFIG -a                 # Toutes les interfaces
  IFCONFIG -s                 # R&ea.sum&ea. tabulaire
  IFCONFIG eth0               # Interface sp&ea.cifique
  IFCONFIG eth0 10.0.2.20 netmask 255.255.255.0
:exmp.
:p.OS2-Zero &colon. carte r&ea.seau de TCPIP32.DLL (comme IPCONFIG). Un changement vaut pour la session ; Configuration TCP/IP (TCPCFG) l'inscrit dans CONFIG.SYS.
:p.:hp7.Exemple:ehp7.
:xmp.
ifconfig
ifconfig -a
ifconfig eth0 10.0.2.20 netmask 255.255.255.0
ifconfig eth0 dhcp
:exmp.
:p.Voir aussi : :link reftype=hd refid=C_IFCONFIG.IFCONFIG (OS/2):elink., :link reftype=hd refid=B_LXI.Comptes, r&ea.seau, donn&ea.es et presse-papiers:elink..
:h3 res=1239 id=B_MYISAMCHK.myisamchk
:i1.myisamchk (Bash)
:p.:hp2.myisamchk:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
myisamchk [options] tbl_name ...
:exmp.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de lancer la maintenance MALL et MyISAM MySQL/MariaDB.
:p.MySQL 3.23/4.0/4.1/5.0/5.1/5.4/5.5/5.6/5.7/8.0; MariaDB 5.2/5.3. MALLMYD1/MALLMYI1 et layout MyISAM commun (176/100 octets). Natif &colon. statique ou dynamique sans index; BLOB et CHECKSUM acceptes. Dynamique &colon. blocs fragmentes, champs compactes, chaines libres. CHECKSUM &colon. ancien algorithme 3.23/4.0 ou CRC32 MySQL 4.1+ / MariaDB. VARCHAR/VARBINARY 5.0+ / MariaDB &colon. prefixes 1/2 octets, vides et 255. MariaDB NULL_FIELDS &colon. champs NULL exclus du checksum, meme en statique. MySQL 5.6+ &colon. octets des types temporels fractionnaires conserves. MySQL 5.7/8.0 &colon. contenu JSON et colonnes generees conserve, non evalue. Un meme algorithme doit valider toutes les lignes et la somme totale. Checksum incoherent &colon. verification en echec et correction refusee. Indexe, comprime, RAID &colon. verification et correction refusees. Dependance a la couche SQL (parseur externe) &colon. correction refusee. La signature ne permet pas d'identifier la version exacte du serveur.
:xmp.
  -c, --check          Verification MALL ou native geree (defaut).
  -e, --extend-check   Meme verification, sans raccourci.
  -r, --recover        Corrige compteurs et statuts, reconstruit l'index.
                      Natif &colon. compteurs et chaine des suppressions.
  --optimize           Retire aussi les slots supprimes.
                      Dynamique &colon. regroupe aussi les fragments.
  -d, --description    En-tetes seulement, sans verdict d'integrite.
  -s, --silent         Masque les messages ordinaires, pas les erreurs.
  -v, --verbose        Affiche les compteurs et tailles.
  --mysql-version=auto|3.23|4.0|4.1|5.0|5.1|5.4|5.5|5.6|5.7|8.0
  --mariadb-version=5.2|5.3
                      Checksum et format VARCHAR natifs (defaut&colon. auto).
                      Auto &colon. checksum detecte, VARCHAR 5.0+, NULL_FIELDS admis.
                      3.23/4.0/4.1 &colon. ancien decodage VARCHAR interne.
                      Ne convertit pas les donnees ni les sommes.
                      MySQL 5.4 &colon. serie beta; 5.2/5.3 designent MariaDB.
  --backup             Sauvegarde obligatoire, toujours active.
  /?, --help, -h, /h, /H
  --version
  --                   Fin des options.
:exmp.
:p.Nom avec ou sans .MYI/.MYD; motifs *.MYI et *.MYD acceptes. Partitions &colon. nommer chaque fichier physique .MYI explicitement. Les metadonnees .par/.frm/.sdi et le dictionnaire SQL ne sont pas traites. MySQL 8.0 &colon. fichiers .MYI/.MYD seuls; aucune reconstruction SQL/SDI. MySQL 8.0 ne permet pas les partitions MyISAM. ARRETER l'application et le serveur avant toute operation. Reparation prudente &colon. aucune cle inventee ni ligne active supprimee. Le statut du slot .MYD fait foi; le contenu des champs reste opaque. MyISAM &colon. 0 = supprime, non nul = actif (inverse du format MALL). Cle absente/ambigue, doublon ou structure invalide &colon. refus de reparer. Originaux &colon. .DMB/.IMB; temporaires &colon. .TMD/.TMI. Aucun ecrasement. Deux fichiers &colon. remplacement non atomique; conserver les sauvegardes. Verification quadratique, memoire bornee; fichiers < 2 Gio.
:p.:hp7.Exemple:ehp7.
:xmp.
myisamchk C&colon./MYSQL/DATA/BASE/CLIENTS
myisamchk -d CLIENTS.MYI
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_LXI.Comptes, r&ea.seau, donn&ea.es et presse-papiers:elink..
:h3 res=1240 id=B_USERADD.useradd
:i1.useradd (Bash)
:p.:hp2.useradd:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
useradd [options] nomdutilisateur
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-c COMMENTAIRE:ehp2.
:pd.ajouter commentaire pour utilisateur
:pt.:hp2.-d REP_HOME:ehp2.
:pd.r&ea.pertoire personnel pour nouvel utilisateur (/home/nom)
:pt.:hp2.-e DATE_EXP:ehp2.
:pd.date d'expiration du compte (YYYY-MM-DD)
:pt.:hp2.-f INACTIF:ehp2.
:pd.expiration mot de passe vers compte d&ea.sactiv&ea.
:pt.:hp2.-g GROUPE:ehp2.
:pd.groupe primaire pour nouvel utilisateur (nom ou num&ea.ro)
:pt.:hp2.-m:ehp2.
:pd.cr&ea.er r&ea.pertoire personnel
:pt.:hp2.-r:ehp2.
:pd.cr&ea.er compte syst&eg.me
:pt.:hp2.-s SHELL:ehp2.
:pd.interpr&ea.teur de commande de connexion (/BASH.EXE)
:pt.:hp2.-u UID:ehp2.
:pd.ID utilisateur pour nouvel utilisateur
:pt.:hp2.--help:ehp2.
:pd.afficher cette aide
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet d'ajouter un compte utilisateur au syst&eg.me.
:p.Bases &colon. C&colon.\ETC\passwd et C&colon.\ETC\group (cr&ea.&ea.es au besoin).
:p.:hp7.Exemple:ehp7.
:xmp.
useradd marie
useradd -m -s /bin/bash -c "Marie Tremblay" marie
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_USERDEL.userdel:elink., :link reftype=hd refid=B_CHSH.chsh:elink., :link reftype=hd refid=B_ID.id:elink., :link reftype=hd refid=B_GETENT.getent:elink., :link reftype=hd refid=B_LXI.Comptes, r&ea.seau, donn&ea.es et presse-papiers:elink..
:h3 res=1241 id=B_USERDEL.userdel
:i1.userdel (Bash)
:p.:hp2.userdel:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
userdel username
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.username:ehp2.
:pd.Indique le nom de l'utilisateur &ag. supprimer Bases &colon. C&colon.\ETC\passwd et C&colon.\ETC\group (cr&ea.&ea.es au besoin)
:eparml.
:p.:hp7.Description:ehp7.
:p.Cette commande permet de supprimer un utilisateur du syst&eg.me.
:p.:hp7.Exemple:ehp7.
:xmp.
userdel paul
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_USERADD.useradd:elink., :link reftype=hd refid=B_GROUPDEL.groupdel:elink., :link reftype=hd refid=B_LXI.Comptes, r&ea.seau, donn&ea.es et presse-papiers:elink..
:h3 res=1242 id=B_XCLIP.xclip
:i1.xclip (Bash)
:p.:hp2.xclip:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.xclip [-i] [fichier...]:ehp2.
:pd.copier (entr&ea.e standard sans fichier)
:pt.:hp2.xclip -o:ehp2.
:pd.coller (afficher le presse-papiers)
:eparml.
:p.:hp7.Description:ehp7.
:p.Presse-papiers du syst&eg.me &colon. copier (entr&ea.e) ou coller (-o).
:p.Le presse-papiers est celui du syst&eg.me &colon. Presentation Manager, sessions plein &ea.cran (Maj+Inser, Ctrl+Inser) et h&oc.te VirtualBox. -selection primary|clipboard et les autres options de X11 sont accept&ea.es (une seule s&ea.lection).
:p.:hp7.Exemple:ehp7.
:xmp.
ls -l | xclip
xclip NOTES.TXT
xclip -o > COLLE.TXT
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_XSEL.xsel:elink., :link reftype=hd refid=B_LXI.Comptes, r&ea.seau, donn&ea.es et presse-papiers:elink..
:h3 res=1243 id=B_XSEL.xsel
:i1.xsel (Bash)
:p.:hp2.xsel:ehp2. (commande Linux int&ea.gr&ea.e de Bash)
:p.:hp7.Syntaxe:ehp7.
:xmp.
xsel [-i | -o | -c] [-b | -p | -s]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-i, --input:ehp2.
:pd.copier l'entr&ea.e standard dans le presse-papiers
:pt.:hp2.-o, --output:ehp2.
:pd.afficher le presse-papiers
:pt.:hp2.-c, --clear:ehp2.
:pd.vider le presse-papiers
:eparml.
:p.:hp7.Description:ehp7.
:p.Presse-papiers du syst&eg.me &colon. -i copier, -o coller, -c vider.
:p.Sans -i ni -o &colon. copier si l'entr&ea.e standard est redirig&ea.e, sinon afficher. -b, -p, -s &colon. accept&ea.s (une seule s&ea.lection, celle du syst&eg.me).
:p.:hp7.Exemple:ehp7.
:xmp.
echo Bonjour | xsel -i
xsel -o
xsel -c
:exmp.
:p.Voir aussi : :link reftype=hd refid=B_XCLIP.xclip:elink., :link reftype=hd refid=B_LXI.Comptes, r&ea.seau, donn&ea.es et presse-papiers:elink..
:h1 res=2001 id=ZPS_CMDS.Commandes de Zero PowerSheller
:i1.Zero PowerSheller (applets)
:i1.applets de commande
:p.Zero PowerSheller (ZPSHELL.EXE) est l'interpr&ea.teur de commandes &ag. objets d'OS2-Zero &colon. ses applets de commande (cmdlets), de la forme Verbe-Nom, produisent des objets que le tube (|) passe &ag. l'applet suivante. Cette partie d&ea.crit ses 136 applets et leurs 107 alias, relev&ea.s dans la table des applets de ZPSHELL.PAS.
:p.:hp7.Lancer Zero PowerSheller:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.ZPSHELL:ehp2.
:pd.interactif (invite PS C&colon.\>)
:pt.:hp2.ZPSHELL script.ps1 [args]:ehp2.
:pd.ex&ea.cute un script puis termine
:pt.:hp2.ZPSHELL -File script.ps1:ehp2.
:pd.idem
:pt.:hp2.ZPSHELL -Command "texte":ehp2.
:pd.ex&ea.cute le texte puis termine
:pt.:hp2.ZPSHELL -NoExit ...:ehp2.
:pd.reste interactif apr&eg.s le script
:pt.:hp2.ZPSHELL -NoLogo -NoProfile:ehp2.
:pd.sans banni&eg.re, sans profil
:pt.:hp2.ZPSHELL /TEST [fichier]:ehp2.
:pd.essais (C&colon.\ZPSHELL\TESTS.PS1, sortie sur COM1)
:eparml.
:p.Le profil C&colon.\ZPROFILE.PS1 (puis ZPROFILE.PS1 du r&ea.pertoire HOME) est lu au d&ea.marrage interactif ; l'historique est gard&ea. dans ZPSHIST.TXT (HOME, sinon C&colon.\). Les programmes .EXE, .COM, .CMD et .BAT se lancent par leur nom ; $LASTEXITCODE re&cc.oit leur code de retour.
:p.Page de la commande : :link reftype=hd refid=C_ZPSHELL.ZPSHELL:elink..
:p.:hp7.Lire une syntaxe:ehp7.
:p.La syntaxe est celle qu'affichent Get-Help et Get-Command -Syntax &colon. [-Nom] est un commutateur ; [-Nom <Object>] un param&eg.tre qui prend une valeur ; [[-Nom] <Object>] un param&eg.tre de position (son nom peut &ec.tre omis &colon. Get-ChildItem C&colon.\ &ea.quivaut &ag. Get-ChildItem -Path C&colon.\). Un nom de param&eg.tre peut &ec.tre abr&ea.g&ea. tant qu'il reste unique, et la casse est indiff&ea.rente.
:p.:hp7.Dans l'interpr&ea.teur:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.Get-Help nom [-Examples | -Full]:ehp2.
:pd.aide d'une applet
:pt.:hp2.Get-Command [*motif*]:ehp2.
:pd.liste des applets
:pt.:hp2.Get-Alias:ehp2.
:pd.liste des alias
:pt.:hp2.objet | Get-Member:ehp2.
:pd.propri&ea.t&ea.s et m&ea.thodes
:pt.:hp2.Get-Help about_Langage:ehp2.
:pd.le langage
:pt.:hp2.Get-Help about_Tubes:ehp2.
:pd.le tube d'objets
:pt.:hp2.Get-Help about_Touches:ehp2.
:pd.&ea.dition de la ligne
:eparml.
:p.:hp7.Les parties:ehp7.
:ul compact.
:li.:link reftype=hd refid=Z_COMMUNS.Param&eg.tres communs:elink.
:li.:link reftype=hd refid=Z_ALIAS.Alias:elink. &colon. 107 alias
:li.:link reftype=hd refid=Z_ZSO.Sortie et mise en forme:elink. &colon. 22 applets
:li.:link reftype=hd refid=Z_ZTU.Tube d'objets:elink. &colon. 15 applets
:li.:link reftype=hd refid=Z_ZSC.Scripts, variables, alias et aide:elink. &colon. 36 applets
:li.:link reftype=hd refid=Z_ZFI.Emplacements, fichiers et contenu:elink. &colon. 30 applets
:li.:link reftype=hd refid=Z_ZCO.Conversion de donn&ea.es:elink. &colon. 10 applets
:li.:link reftype=hd refid=Z_ZSY.Processus et syst&eg.me:elink. &colon. 15 applets
:li.:link reftype=hd refid=Z_ZRE.R&ea.seau et Web:elink. &colon. 8 applets
:eul.
:h2 res=2002 id=Z_COMMUNS.Param&eg.tres communs
:i1.param&eg.tres communs (Zero PowerSheller)
:p.Toutes les applets acceptent aussi ces param&eg.tres, not&ea.s [<CommonParameters>] dans les syntaxes &colon.
:parml tsize=14 break=fit compact.
:pt.:hp2.-ErrorAction (-EA):ehp2.
:pd.que faire d'une erreur &colon. Continue (affiche, par d&ea.faut), SilentlyContinue (n'affiche pas), Stop (erreur terminale, rattrap&ea.e par try/catch), Ignore
:pt.:hp2.-WarningAction (-WA):ehp2.
:pd.m&ec.me chose pour les avertissements
:pt.:hp2.-Verbose (-VB):ehp2.
:pd.affiche les messages de Write-Verbose
:pt.:hp2.-Debug (-DB):ehp2.
:pd.affiche les messages de Write-Debug
:pt.:hp2.-WhatIf (-WI):ehp2.
:pd.d&ea.crit ce que ferait l'applet sans le faire (Remove-Item, Copy-Item, Move-Item, Rename-Item, New-Item, mkdir, Set-Content, Add-Content, Clear-Content, Stop-Process, Remove-Variable, Clear-Variable, Compress-Archive, Expand-Archive, Out-File, Export-Csv, Start-Process, Set-Clipboard, Set-Variable, New-Variable, Set-Alias, New-Alias, Remove-Alias)
:pt.:hp2.-Confirm (-CF):ehp2.
:pd.accept&ea. (aucune confirmation n'est demand&ea.e)
:pt.:hp2.-InformationAction, -ErrorVariable, -WarningVariable, -InformationVariable, -OutVariable, -OutBuffer, -PipelineVariable, -ProgressAction:ehp2.
:pd.accept&ea.s, sans effet
:eparml.
:p.:hp7.Exemple:ehp7.
:xmp.
Remove-Item C&colon.\TEMP\*.TMP -WhatIf
Get-Item C&colon.\ABSENT.TXT -ErrorAction SilentlyContinue
try { Get-Content X.TXT -ErrorAction Stop } catch { "absent" }
:exmp.
:h2 res=2003 id=Z_ALIAS.Alias
:i1.alias (Zero PowerSheller)
:p.Alias d&ea.finis au d&ea.marrage (Get-Alias les liste ; Set-Alias et New-Alias en ajoutent, Remove-Alias en retire). Un alias remplace le nom de l'applet, ses param&eg.tres restent les m&ec.mes.
:parml tsize=10 break=fit compact.
:pt.:hp2.%:ehp2.
:pd.:link reftype=hd refid=Z_FOREACH_OBJECT.ForEach-Object:elink.
:pt.:hp2.?:ehp2.
:pd.:link reftype=hd refid=Z_WHERE_OBJECT.Where-Object:elink.
:pt.:hp2.ac:ehp2.
:pd.:link reftype=hd refid=Z_ADD_CONTENT.Add-Content:elink.
:pt.:hp2.cat:ehp2.
:pd.:link reftype=hd refid=Z_GET_CONTENT.Get-Content:elink.
:pt.:hp2.cd:ehp2.
:pd.:link reftype=hd refid=Z_SET_LOCATION.Set-Location:elink.
:pt.:hp2.chdir:ehp2.
:pd.:link reftype=hd refid=Z_SET_LOCATION.Set-Location:elink.
:pt.:hp2.clc:ehp2.
:pd.:link reftype=hd refid=Z_CLEAR_CONTENT.Clear-Content:elink.
:pt.:hp2.clear:ehp2.
:pd.:link reftype=hd refid=Z_CLEAR_HOST.Clear-Host:elink.
:pt.:hp2.clhy:ehp2.
:pd.:link reftype=hd refid=Z_CLEAR_HISTORY.Clear-History:elink.
:pt.:hp2.cls:ehp2.
:pd.:link reftype=hd refid=Z_CLEAR_HOST.Clear-Host:elink.
:pt.:hp2.clv:ehp2.
:pd.:link reftype=hd refid=Z_CLEAR_VARIABLE.Clear-Variable:elink.
:pt.:hp2.compare:ehp2.
:pd.:link reftype=hd refid=Z_COMPARE_OBJECT.Compare-Object:elink.
:pt.:hp2.copy:ehp2.
:pd.:link reftype=hd refid=Z_COPY_ITEM.Copy-Item:elink.
:pt.:hp2.cp:ehp2.
:pd.:link reftype=hd refid=Z_COPY_ITEM.Copy-Item:elink.
:pt.:hp2.cpi:ehp2.
:pd.:link reftype=hd refid=Z_COPY_ITEM.Copy-Item:elink.
:pt.:hp2.curl:ehp2.
:pd.:link reftype=hd refid=Z_INVOKE_WEBREQUEST.Invoke-WebRequest:elink.
:pt.:hp2.cvpa:ehp2.
:pd.:link reftype=hd refid=Z_CONVERT_PATH.Convert-Path:elink.
:pt.:hp2.del:ehp2.
:pd.:link reftype=hd refid=Z_REMOVE_ITEM.Remove-Item:elink.
:pt.:hp2.diff:ehp2.
:pd.:link reftype=hd refid=Z_COMPARE_OBJECT.Compare-Object:elink.
:pt.:hp2.dir:ehp2.
:pd.:link reftype=hd refid=Z_GET_CHILDITEM.Get-ChildItem:elink.
:pt.:hp2.echo:ehp2.
:pd.:link reftype=hd refid=Z_WRITE_OUTPUT.Write-Output:elink.
:pt.:hp2.epcsv:ehp2.
:pd.:link reftype=hd refid=Z_EXPORT_CSV.Export-Csv:elink.
:pt.:hp2.erase:ehp2.
:pd.:link reftype=hd refid=Z_REMOVE_ITEM.Remove-Item:elink.
:pt.:hp2.fhx:ehp2.
:pd.:link reftype=hd refid=Z_FORMAT_HEX.Format-Hex:elink.
:pt.:hp2.fl:ehp2.
:pd.:link reftype=hd refid=Z_FORMAT_LIST.Format-List:elink.
:pt.:hp2.foreach:ehp2.
:pd.:link reftype=hd refid=Z_FOREACH_OBJECT.ForEach-Object:elink.
:pt.:hp2.ft:ehp2.
:pd.:link reftype=hd refid=Z_FORMAT_TABLE.Format-Table:elink.
:pt.:hp2.fw:ehp2.
:pd.:link reftype=hd refid=Z_FORMAT_WIDE.Format-Wide:elink.
:pt.:hp2.gal:ehp2.
:pd.:link reftype=hd refid=Z_GET_ALIAS.Get-Alias:elink.
:pt.:hp2.gc:ehp2.
:pd.:link reftype=hd refid=Z_GET_CONTENT.Get-Content:elink.
:pt.:hp2.gcb:ehp2.
:pd.:link reftype=hd refid=Z_GET_CLIPBOARD.Get-Clipboard:elink.
:pt.:hp2.gci:ehp2.
:pd.:link reftype=hd refid=Z_GET_CHILDITEM.Get-ChildItem:elink.
:pt.:hp2.gcim:ehp2.
:pd.:link reftype=hd refid=Z_GET_CIMINSTANCE.Get-CimInstance:elink.
:pt.:hp2.gcm:ehp2.
:pd.:link reftype=hd refid=Z_GET_COMMAND.Get-Command:elink.
:pt.:hp2.gdr:ehp2.
:pd.:link reftype=hd refid=Z_GET_PSDRIVE.Get-PSDrive:elink.
:pt.:hp2.gerr:ehp2.
:pd.:link reftype=hd refid=Z_GET_ERROR.Get-Error:elink.
:pt.:hp2.ghy:ehp2.
:pd.:link reftype=hd refid=Z_GET_HISTORY.Get-History:elink.
:pt.:hp2.gi:ehp2.
:pd.:link reftype=hd refid=Z_GET_ITEM.Get-Item:elink.
:pt.:hp2.gin:ehp2.
:pd.:link reftype=hd refid=Z_GET_COMPUTERINFO.Get-ComputerInfo:elink.
:pt.:hp2.gip:ehp2.
:pd.:link reftype=hd refid=Z_GET_NETIPCONFIGURATION.Get-NetIPConfiguration:elink.
:pt.:hp2.gl:ehp2.
:pd.:link reftype=hd refid=Z_GET_LOCATION.Get-Location:elink.
:pt.:hp2.gm:ehp2.
:pd.:link reftype=hd refid=Z_GET_MEMBER.Get-Member:elink.
:pt.:hp2.gmo:ehp2.
:pd.:link reftype=hd refid=Z_GET_MODULE.Get-Module:elink.
:pt.:hp2.gp:ehp2.
:pd.:link reftype=hd refid=Z_GET_ITEMPROPERTY.Get-ItemProperty:elink.
:pt.:hp2.gps:ehp2.
:pd.:link reftype=hd refid=Z_GET_PROCESS.Get-Process:elink.
:pt.:hp2.group:ehp2.
:pd.:link reftype=hd refid=Z_GROUP_OBJECT.Group-Object:elink.
:pt.:hp2.gtz:ehp2.
:pd.:link reftype=hd refid=Z_GET_TIMEZONE.Get-TimeZone:elink.
:pt.:hp2.gu:ehp2.
:pd.:link reftype=hd refid=Z_GET_UNIQUE.Get-Unique:elink.
:pt.:hp2.gv:ehp2.
:pd.:link reftype=hd refid=Z_GET_VARIABLE.Get-Variable:elink.
:pt.:hp2.gwmi:ehp2.
:pd.:link reftype=hd refid=Z_GET_WMIOBJECT.Get-WmiObject:elink.
:pt.:hp2.h:ehp2.
:pd.:link reftype=hd refid=Z_GET_HISTORY.Get-History:elink.
:pt.:hp2.help:ehp2.
:pd.:link reftype=hd refid=Z_GET_HELP.Get-Help:elink.
:pt.:hp2.history:ehp2.
:pd.:link reftype=hd refid=Z_GET_HISTORY.Get-History:elink.
:pt.:hp2.icm:ehp2.
:pd.:link reftype=hd refid=Z_INVOKE_COMMAND.Invoke-Command:elink.
:pt.:hp2.iex:ehp2.
:pd.:link reftype=hd refid=Z_INVOKE_EXPRESSION.Invoke-Expression:elink.
:pt.:hp2.ihy:ehp2.
:pd.:link reftype=hd refid=Z_INVOKE_HISTORY.Invoke-History:elink.
:pt.:hp2.ii:ehp2.
:pd.:link reftype=hd refid=Z_INVOKE_ITEM.Invoke-Item:elink.
:pt.:hp2.ipcsv:ehp2.
:pd.:link reftype=hd refid=Z_IMPORT_CSV.Import-Csv:elink.
:pt.:hp2.ipmo:ehp2.
:pd.:link reftype=hd refid=Z_IMPORT_MODULE.Import-Module:elink.
:pt.:hp2.irm:ehp2.
:pd.:link reftype=hd refid=Z_INVOKE_RESTMETHOD.Invoke-RestMethod:elink.
:pt.:hp2.iwr:ehp2.
:pd.:link reftype=hd refid=Z_INVOKE_WEBREQUEST.Invoke-WebRequest:elink.
:pt.:hp2.kill:ehp2.
:pd.:link reftype=hd refid=Z_STOP_PROCESS.Stop-Process:elink.
:pt.:hp2.ls:ehp2.
:pd.:link reftype=hd refid=Z_GET_CHILDITEM.Get-ChildItem:elink.
:pt.:hp2.man:ehp2.
:pd.:link reftype=hd refid=Z_GET_HELP.Get-Help:elink.
:pt.:hp2.md:ehp2.
:pd.:link reftype=hd refid=Z_MKDIR.mkdir:elink.
:pt.:hp2.measure:ehp2.
:pd.:link reftype=hd refid=Z_MEASURE_OBJECT.Measure-Object:elink.
:pt.:hp2.mi:ehp2.
:pd.:link reftype=hd refid=Z_MOVE_ITEM.Move-Item:elink.
:pt.:hp2.move:ehp2.
:pd.:link reftype=hd refid=Z_MOVE_ITEM.Move-Item:elink.
:pt.:hp2.mv:ehp2.
:pd.:link reftype=hd refid=Z_MOVE_ITEM.Move-Item:elink.
:pt.:hp2.nal:ehp2.
:pd.:link reftype=hd refid=Z_NEW_ALIAS.New-Alias:elink.
:pt.:hp2.ni:ehp2.
:pd.:link reftype=hd refid=Z_NEW_ITEM.New-Item:elink.
:pt.:hp2.nv:ehp2.
:pd.:link reftype=hd refid=Z_NEW_VARIABLE.New-Variable:elink.
:pt.:hp2.ogv:ehp2.
:pd.:link reftype=hd refid=Z_OUT_GRIDVIEW.Out-GridView:elink.
:pt.:hp2.oh:ehp2.
:pd.:link reftype=hd refid=Z_OUT_HOST.Out-Host:elink.
:pt.:hp2.popd:ehp2.
:pd.:link reftype=hd refid=Z_POP_LOCATION.Pop-Location:elink.
:pt.:hp2.ps:ehp2.
:pd.:link reftype=hd refid=Z_GET_PROCESS.Get-Process:elink.
:pt.:hp2.pushd:ehp2.
:pd.:link reftype=hd refid=Z_PUSH_LOCATION.Push-Location:elink.
:pt.:hp2.pwd:ehp2.
:pd.:link reftype=hd refid=Z_GET_LOCATION.Get-Location:elink.
:pt.:hp2.r:ehp2.
:pd.:link reftype=hd refid=Z_INVOKE_HISTORY.Invoke-History:elink.
:pt.:hp2.rd:ehp2.
:pd.:link reftype=hd refid=Z_REMOVE_ITEM.Remove-Item:elink.
:pt.:hp2.ren:ehp2.
:pd.:link reftype=hd refid=Z_RENAME_ITEM.Rename-Item:elink.
:pt.:hp2.ri:ehp2.
:pd.:link reftype=hd refid=Z_REMOVE_ITEM.Remove-Item:elink.
:pt.:hp2.rm:ehp2.
:pd.:link reftype=hd refid=Z_REMOVE_ITEM.Remove-Item:elink.
:pt.:hp2.rmdir:ehp2.
:pd.:link reftype=hd refid=Z_REMOVE_ITEM.Remove-Item:elink.
:pt.:hp2.rni:ehp2.
:pd.:link reftype=hd refid=Z_RENAME_ITEM.Rename-Item:elink.
:pt.:hp2.rnp:ehp2.
:pd.:link reftype=hd refid=Z_RENAME_ITEM.Rename-Item:elink.
:pt.:hp2.rv:ehp2.
:pd.:link reftype=hd refid=Z_REMOVE_VARIABLE.Remove-Variable:elink.
:pt.:hp2.rvpa:ehp2.
:pd.:link reftype=hd refid=Z_RESOLVE_PATH.Resolve-Path:elink.
:pt.:hp2.sal:ehp2.
:pd.:link reftype=hd refid=Z_SET_ALIAS.Set-Alias:elink.
:pt.:hp2.saps:ehp2.
:pd.:link reftype=hd refid=Z_START_PROCESS.Start-Process:elink.
:pt.:hp2.sc:ehp2.
:pd.:link reftype=hd refid=Z_SET_CONTENT.Set-Content:elink.
:pt.:hp2.scb:ehp2.
:pd.:link reftype=hd refid=Z_SET_CLIPBOARD.Set-Clipboard:elink.
:pt.:hp2.select:ehp2.
:pd.:link reftype=hd refid=Z_SELECT_OBJECT.Select-Object:elink.
:pt.:hp2.set:ehp2.
:pd.:link reftype=hd refid=Z_SET_VARIABLE.Set-Variable:elink.
:pt.:hp2.sl:ehp2.
:pd.:link reftype=hd refid=Z_SET_LOCATION.Set-Location:elink.
:pt.:hp2.sleep:ehp2.
:pd.:link reftype=hd refid=Z_START_SLEEP.Start-Sleep:elink.
:pt.:hp2.sls:ehp2.
:pd.:link reftype=hd refid=Z_SELECT_STRING.Select-String:elink.
:pt.:hp2.sort:ehp2.
:pd.:link reftype=hd refid=Z_SORT_OBJECT.Sort-Object:elink.
:pt.:hp2.spps:ehp2.
:pd.:link reftype=hd refid=Z_STOP_PROCESS.Stop-Process:elink.
:pt.:hp2.start:ehp2.
:pd.:link reftype=hd refid=Z_START_PROCESS.Start-Process:elink.
:pt.:hp2.sv:ehp2.
:pd.:link reftype=hd refid=Z_SET_VARIABLE.Set-Variable:elink.
:pt.:hp2.tee:ehp2.
:pd.:link reftype=hd refid=Z_TEE_OBJECT.Tee-Object:elink.
:pt.:hp2.tnc:ehp2.
:pd.:link reftype=hd refid=Z_TEST_NETCONNECTION.Test-NetConnection:elink.
:pt.:hp2.type:ehp2.
:pd.:link reftype=hd refid=Z_GET_CONTENT.Get-Content:elink.
:pt.:hp2.wget:ehp2.
:pd.:link reftype=hd refid=Z_INVOKE_WEBREQUEST.Invoke-WebRequest:elink.
:pt.:hp2.where:ehp2.
:pd.:link reftype=hd refid=Z_WHERE_OBJECT.Where-Object:elink.
:pt.:hp2.write:ehp2.
:pd.:link reftype=hd refid=Z_WRITE_OUTPUT.Write-Output:elink.
:eparml.
:h2 res=2004 id=Z_ZSO.Sortie et mise en forme
:p.Applets qui &ea.crivent &ag. l'&ea.cran, lisent le clavier ou mettent les objets en forme (tableau, liste, colonnes, octets).
:ul compact.
:li.:link reftype=hd refid=Z_WRITE_OUTPUT.Write-Output:elink. &colon. Envoie les objets au tube (ou &ag. l'&ea.cran)
:li.:link reftype=hd refid=Z_WRITE_HOST.Write-Host:elink. &colon. &Ea.crit du texte &ag. l'&ea.cran, en couleur
:li.:link reftype=hd refid=Z_WRITE_ERROR.Write-Error:elink. &colon. &Ea.crit une erreur (non terminale)
:li.:link reftype=hd refid=Z_WRITE_WARNING.Write-Warning:elink. &colon. &Ea.crit un avertissement (en jaune)
:li.:link reftype=hd refid=Z_WRITE_VERBOSE.Write-Verbose:elink. &colon. &Ea.crit un message d&ea.taill&ea. (-Verbose)
:li.:link reftype=hd refid=Z_WRITE_DEBUG.Write-Debug:elink. &colon. &Ea.crit un message de d&ea.bogage
:li.:link reftype=hd refid=Z_WRITE_INFORMATION.Write-Information:elink. &colon. &Ea.crit un message d'information
:li.:link reftype=hd refid=Z_WRITE_PROGRESS.Write-Progress:elink. &colon. Affiche une barre de progression (sans effet)
:li.:link reftype=hd refid=Z_READ_HOST.Read-Host:elink. &colon. Lit une ligne au clavier
:li.:link reftype=hd refid=Z_CLEAR_HOST.Clear-Host:elink. &colon. Efface l'&ea.cran
:li.:link reftype=hd refid=Z_OUT_HOST.Out-Host:elink. &colon. Affiche les objets &ag. l'&ea.cran
:li.:link reftype=hd refid=Z_OUT_DEFAULT.Out-Default:elink. &colon. Affiche les objets &ag. l'&ea.cran (sortie par d&ea.faut)
:li.:link reftype=hd refid=Z_OUT_NULL.Out-Null:elink. &colon. Ignore les objets re&cc.us
:li.:link reftype=hd refid=Z_OUT_STRING.Out-String:elink. &colon. Convertit les objets en texte
:li.:link reftype=hd refid=Z_OUT_FILE.Out-File:elink. &colon. Envoie la sortie mise en forme dans un fichier
:li.:link reftype=hd refid=Z_OUT_GRIDVIEW.Out-GridView:elink. &colon. Affiche les objets en tableau
:li.:link reftype=hd refid=Z_OUT_PRINTER.Out-Printer:elink. &colon. Imprime (non pris en charge)
:li.:link reftype=hd refid=Z_FORMAT_TABLE.Format-Table:elink. &colon. Met en forme les objets en tableau
:li.:link reftype=hd refid=Z_FORMAT_LIST.Format-List:elink. &colon. Met en forme les objets en liste
:li.:link reftype=hd refid=Z_FORMAT_WIDE.Format-Wide:elink. &colon. Met en forme les objets sur plusieurs colonnes
:li.:link reftype=hd refid=Z_FORMAT_HEX.Format-Hex:elink. &colon. Affiche des octets en hexad&ea.cimal
:li.:link reftype=hd refid=Z_MORE.more:elink. &colon. Affiche page par page
:eul.
:h3 res=2005 id=Z_WRITE_OUTPUT.Write-Output
:i1.Write-Output
:i1.echo (Zero PowerSheller)
:i1.write (Zero PowerSheller)
:p.:hp2.Write-Output:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Write-Output [[-InputObject] <Object>]
    [-NoEnumerate] [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. echo, write
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-InputObject:ehp2.
:pd.Objets envoy&ea.s au tube (position 0, re&cc.oit tous les arguments restants).
:pt.:hp2.-NoEnumerate:ehp2.
:pd.Passe un tableau comme un seul objet (commutateur).
:eparml.
:p.:hp7.Description:ehp7.
:p.Envoie les objets au tube (ou &ag. l'&ea.cran).
:p.Dans l'interpr&ea.teur &colon. Get-Help Write-Output -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Write-Output "Bonjour"
PS C&colon.\> "un", "deux" | Write-Output
PS C&colon.\> $x = Write-Output 42
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_WRITE_HOST.Write-Host:elink., :link reftype=hd refid=Z_OUT_HOST.Out-Host:elink., :link reftype=hd refid=Z_ZSO.Sortie et mise en forme:elink..
:h3 res=2006 id=Z_WRITE_HOST.Write-Host
:i1.Write-Host
:p.:hp2.Write-Host:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Write-Host [[-Object] <Object>] [-NoNewline]
    [-Separator <Object>] [-ForegroundColor
    <Object>] [-BackgroundColor <Object>]
    [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Object:ehp2.
:pd.Objets &ea.crits (position 0, re&cc.oit tous les arguments restants).
:pt.:hp2.-NoNewline:ehp2.
:pd.Sans fin de ligne (commutateur).
:pt.:hp2.-Separator:ehp2.
:pd.Texte plac&ea. entre les objets.
:pt.:hp2.-ForegroundColor:ehp2.
:pd.Couleur du texte (Black, DarkBlue, Green, Cyan, Red, Magenta, Yellow, White...) (alias -FG).
:pt.:hp2.-BackgroundColor:ehp2.
:pd.Couleur du fond (alias -BG).
:eparml.
:p.:hp7.Description:ehp7.
:p.&Ea.crit du texte &ag. l'&ea.cran, en couleur.
:p.Dans l'interpr&ea.teur &colon. Get-Help Write-Host -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Write-Host "Termin&ea." -ForegroundColor Green
PS C&colon.\> Write-Host "Nom &colon. " -NoNewline
PS C&colon.\> Write-Host 1 2 3 -Separator ", "
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_WRITE_OUTPUT.Write-Output:elink., :link reftype=hd refid=Z_READ_HOST.Read-Host:elink., :link reftype=hd refid=Z_ZSO.Sortie et mise en forme:elink..
:h3 res=2007 id=Z_WRITE_ERROR.Write-Error
:i1.Write-Error
:p.:hp2.Write-Error:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Write-Error [[-Message] <Object>] [-Category
    <Object>] [-ErrorId <Object>]
    [-TargetObject <Object>] [-Exception
    <Object>] [-ErrorRecord <Object>]
    [-RecommendedAction <Object>]
    [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Message:ehp2.
:pd.Texte du message (alias -Msg ; position 0, re&cc.oit tous les arguments restants).
:pt.:hp2.-Category:ehp2.
:pd.Cat&ea.gorie.
:pt.:hp2.-ErrorId:ehp2.
:pd.Identificateur de l'erreur.
:pt.:hp2.-TargetObject:ehp2.
:pd.Objet en cause.
:pt.:hp2.-Exception:ehp2.
:pd.Exception.
:pt.:hp2.-ErrorRecord:ehp2.
:pd.Enregistrement d'erreur.
:pt.:hp2.-RecommendedAction:ehp2.
:pd.Action conseill&ea.e. Accept&ea., sans effet.
:eparml.
:p.:hp7.Description:ehp7.
:p.&Ea.crit une erreur (non terminale).
:p.Dans l'interpr&ea.teur &colon. Get-Help Write-Error -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Write-Error "Fichier introuvable"
PS C&colon.\> try { Write-Error "x" -ErrorAction Stop } catch { $_.Exception.Message }
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_WRITE_WARNING.Write-Warning:elink., :link reftype=hd refid=Z_GET_ERROR.Get-Error:elink., :link reftype=hd refid=Z_ZSO.Sortie et mise en forme:elink..
:h3 res=2008 id=Z_WRITE_WARNING.Write-Warning
:i1.Write-Warning
:p.:hp2.Write-Warning:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Write-Warning [[-Message] <Object>]
    [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Message:ehp2.
:pd.Texte du message (alias -Msg ; position 0, re&cc.oit tous les arguments restants).
:eparml.
:p.:hp7.Description:ehp7.
:p.&Ea.crit un avertissement (en jaune).
:p.Dans l'interpr&ea.teur &colon. Get-Help Write-Warning -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Write-Warning "Espace disque faible"
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_WRITE_ERROR.Write-Error:elink., :link reftype=hd refid=Z_WRITE_VERBOSE.Write-Verbose:elink., :link reftype=hd refid=Z_ZSO.Sortie et mise en forme:elink..
:h3 res=2009 id=Z_WRITE_VERBOSE.Write-Verbose
:i1.Write-Verbose
:p.:hp2.Write-Verbose:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Write-Verbose [[-Message] <Object>]
    [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Message:ehp2.
:pd.Texte du message (alias -Msg ; position 0, re&cc.oit tous les arguments restants).
:eparml.
:p.:hp7.Description:ehp7.
:p.&Ea.crit un message d&ea.taill&ea. (-Verbose).
:p.Dans l'interpr&ea.teur &colon. Get-Help Write-Verbose -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Write-Verbose "&Ea.tape 1" -Verbose
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_WRITE_DEBUG.Write-Debug:elink., :link reftype=hd refid=Z_WRITE_WARNING.Write-Warning:elink., :link reftype=hd refid=Z_ZSO.Sortie et mise en forme:elink..
:h3 res=2010 id=Z_WRITE_DEBUG.Write-Debug
:i1.Write-Debug
:p.:hp2.Write-Debug:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Write-Debug [[-Message] <Object>]
    [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Message:ehp2.
:pd.Texte du message (alias -Msg ; position 0, re&cc.oit tous les arguments restants).
:eparml.
:p.:hp7.Description:ehp7.
:p.&Ea.crit un message de d&ea.bogage.
:p.Dans l'interpr&ea.teur &colon. Get-Help Write-Debug -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Write-Debug "x = $x"
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_WRITE_VERBOSE.Write-Verbose:elink., :link reftype=hd refid=Z_ZSO.Sortie et mise en forme:elink..
:h3 res=2011 id=Z_WRITE_INFORMATION.Write-Information
:i1.Write-Information
:p.:hp2.Write-Information:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Write-Information [[-MessageData] <Object>]
    [-Tags <Object>] [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-MessageData:ehp2.
:pd.Message (alias -Msg, -Message ; position 0, re&cc.oit tous les arguments restants).
:pt.:hp2.-Tags:ehp2.
:pd.&Ea.tiquettes. Accept&ea., sans effet.
:eparml.
:p.:hp7.Description:ehp7.
:p.&Ea.crit un message d'information.
:p.Dans l'interpr&ea.teur &colon. Get-Help Write-Information -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Write-Information "Copie termin&ea.e"
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_WRITE_HOST.Write-Host:elink., :link reftype=hd refid=Z_ZSO.Sortie et mise en forme:elink..
:h3 res=2012 id=Z_WRITE_PROGRESS.Write-Progress
:i1.Write-Progress
:p.:hp2.Write-Progress:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Write-Progress [[-Activity] <Object>]
    [[-Status] <Object>] [[-Id] <Object>]
    [-PercentComplete <Object>]
    [-SecondsRemaining <Object>]
    [-CurrentOperation <Object>] [-ParentId
    <Object>] [-Completed]
    [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Activity:ehp2.
:pd.Nom de l'activit&ea. (position 0). Accept&ea., sans effet.
:pt.:hp2.-Status:ehp2.
:pd.&Ea.tat (position 1). Accept&ea., sans effet.
:pt.:hp2.-Id:ehp2.
:pd.Num&ea.ro (position 2). Accept&ea., sans effet.
:pt.:hp2.-PercentComplete:ehp2.
:pd.Pourcentage accompli. Accept&ea., sans effet.
:pt.:hp2.-SecondsRemaining:ehp2.
:pd.Secondes restantes. Accept&ea., sans effet.
:pt.:hp2.-CurrentOperation:ehp2.
:pd.Op&ea.ration en cours. Accept&ea., sans effet.
:pt.:hp2.-ParentId:ehp2.
:pd.Barre parente. Accept&ea., sans effet.
:pt.:hp2.-Completed:ehp2.
:pd.Termine la barre (commutateur). Accept&ea., sans effet.
:eparml.
:p.:hp7.Description:ehp7.
:p.Affiche une barre de progression (sans effet).
:p.OS2-Zero n'affiche pas de barre de progression &colon. Write-Progress est accept&ea. et ne fait rien, pour que les scripts qui l'appellent fonctionnent.
:p.Dans l'interpr&ea.teur &colon. Get-Help Write-Progress -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Write-Progress -Activity "Copie" -PercentComplete 50
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_ZSO.Sortie et mise en forme:elink..
:h3 res=2013 id=Z_READ_HOST.Read-Host
:i1.Read-Host
:p.:hp2.Read-Host:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Read-Host [[-Prompt] <Object>]
    [-AsSecureString] [-MaskInput]
    [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Prompt:ehp2.
:pd.Texte de l'invite (suivi de &colon. ) (position 0, re&cc.oit tous les arguments restants).
:pt.:hp2.-AsSecureString:ehp2.
:pd.Lecture sans &ea.cho (rend une cha&ic.ne) (commutateur).
:pt.:hp2.-MaskInput:ehp2.
:pd.Affiche * pour chaque caract&eg.re tap&ea. (commutateur).
:eparml.
:p.:hp7.Description:ehp7.
:p.Lit une ligne au clavier.
:p.Dans l'interpr&ea.teur &colon. Get-Help Read-Host -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> $nom = Read-Host "Votre nom"
PS C&colon.\> $mdp = Read-Host "Mot de passe" -MaskInput
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_WRITE_HOST.Write-Host:elink., :link reftype=hd refid=Z_ZSO.Sortie et mise en forme:elink..
:h3 res=2014 id=Z_CLEAR_HOST.Clear-Host
:i1.Clear-Host
:i1.clear (Zero PowerSheller)
:i1.cls (Zero PowerSheller)
:p.:hp2.Clear-Host:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Clear-Host [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. clear, cls
:p.:hp7.Description:ehp7.
:p.Efface l'&ea.cran.
:p.Dans l'interpr&ea.teur &colon. Get-Help Clear-Host -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Clear-Host
PS C&colon.\> cls
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_ZSO.Sortie et mise en forme:elink..
:h3 res=2015 id=Z_OUT_HOST.Out-Host
:i1.Out-Host
:i1.oh (Zero PowerSheller)
:p.:hp2.Out-Host:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Out-Host [-InputObject <Object>] [-Paging]
    [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. oh
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-InputObject:ehp2.
:pd.Objets affich&ea.s.
:pt.:hp2.-Paging:ehp2.
:pd.Page par page (commutateur). Accept&ea., sans effet.
:eparml.
:p.:hp7.Description:ehp7.
:p.Affiche les objets &ag. l'&ea.cran.
:p.Dans l'interpr&ea.teur &colon. Get-Help Out-Host -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-Process | Out-Host
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_OUT_DEFAULT.Out-Default:elink., :link reftype=hd refid=Z_MORE.more:elink., :link reftype=hd refid=Z_ZSO.Sortie et mise en forme:elink..
:h3 res=2016 id=Z_OUT_DEFAULT.Out-Default
:i1.Out-Default
:p.:hp2.Out-Default:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Out-Default [-InputObject <Object>]
    [-Transcript] [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-InputObject:ehp2.
:pd.Objets &ag. traiter (d'habitude re&cc.us du tube).
:pt.:hp2.-Transcript:ehp2.
:pd.Transcription (commutateur). Accept&ea., sans effet.
:eparml.
:p.:hp7.Description:ehp7.
:p.Affiche les objets &ag. l'&ea.cran (sortie par d&ea.faut).
:p.Out-Default est appel&ea.e d'office &ag. la fin de chaque ligne tap&ea.e &ag. l'invite &colon. les objets rest&ea.s dans le tube sont mis en forme en tableau (4 propri&ea.t&ea.s au plus) ou en liste.
:p.Dans l'interpr&ea.teur &colon. Get-Help Out-Default -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-ChildItem | Out-Default
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_OUT_HOST.Out-Host:elink., :link reftype=hd refid=Z_ZSO.Sortie et mise en forme:elink..
:h3 res=2017 id=Z_OUT_NULL.Out-Null
:i1.Out-Null
:p.:hp2.Out-Null:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Out-Null [-InputObject <Object>]
    [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-InputObject:ehp2.
:pd.Objets &ag. traiter (d'habitude re&cc.us du tube).
:eparml.
:p.:hp7.Description:ehp7.
:p.Ignore les objets re&cc.us.
:p.Dans l'interpr&ea.teur &colon. Get-Help Out-Null -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> New-Item C&colon.\TEMP\A.TXT | Out-Null
PS C&colon.\> mkdir C&colon.\ESSAI | Out-Null
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_ZSO.Sortie et mise en forme:elink..
:h3 res=2018 id=Z_OUT_STRING.Out-String
:i1.Out-String
:p.:hp2.Out-String:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Out-String [-InputObject <Object>] [-Width
    <Object>] [-Stream] [-NoNewline]
    [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-InputObject:ehp2.
:pd.Objets &ag. traiter (d'habitude re&cc.us du tube).
:pt.:hp2.-Width:ehp2.
:pd.Largeur des lignes.
:pt.:hp2.-Stream:ehp2.
:pd.Une cha&ic.ne par ligne au lieu d'une seule cha&ic.ne (commutateur).
:pt.:hp2.-NoNewline:ehp2.
:pd.Sans fin de ligne (commutateur).
:eparml.
:p.:hp7.Description:ehp7.
:p.Convertit les objets en texte.
:p.Dans l'interpr&ea.teur &colon. Get-Help Out-String -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> $t = Get-Process | Out-String
PS C&colon.\> Get-ChildItem | Out-String -Stream |
>> Select-String EXE
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_OUT_FILE.Out-File:elink., :link reftype=hd refid=Z_ZSO.Sortie et mise en forme:elink..
:h3 res=2019 id=Z_OUT_FILE.Out-File
:i1.Out-File
:p.:hp2.Out-File:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Out-File [[-FilePath] <Object>] [[-Encoding]
    <Object>] [-Append] [-Force] [-NoClobber]
    [-Width <Object>] [-NoNewline]
    [-InputObject <Object>] [-LiteralPath
    <Object>] [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-FilePath:ehp2.
:pd.Fichier &ea.crit (alias -Path ; position 0).
:pt.:hp2.-Encoding:ehp2.
:pd.Encodage du texte (ASCII, UTF8, OEM...) (position 1).
:pt.:hp2.-Append:ehp2.
:pd.Ajoute &ag. la fin du fichier au lieu de le remplacer (commutateur).
:pt.:hp2.-Force:ehp2.
:pd.Force l'op&ea.ration (fichiers cach&ea.s ou en lecture seule, remplacement) (commutateur).
:pt.:hp2.-NoClobber:ehp2.
:pd.N'&ea.crase pas un fichier existant (commutateur).
:pt.:hp2.-Width:ehp2.
:pd.Largeur des lignes.
:pt.:hp2.-NoNewline:ehp2.
:pd.Sans fin de ligne (commutateur).
:pt.:hp2.-InputObject:ehp2.
:pd.Objets &ea.crits.
:pt.:hp2.-LiteralPath:ehp2.
:pd.Chemin pris tel quel, sans jokers.
:eparml.
:p.:hp7.Description:ehp7.
:p.Envoie la sortie mise en forme dans un fichier.
:p.Dans l'interpr&ea.teur &colon. Get-Help Out-File -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-Process | Out-File C&colon.\PROCESSUS.TXT
PS C&colon.\> Get-Date | Out-File JOURNAL.TXT -Append
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_SET_CONTENT.Set-Content:elink., :link reftype=hd refid=Z_EXPORT_CSV.Export-Csv:elink., :link reftype=hd refid=Z_TEE_OBJECT.Tee-Object:elink., :link reftype=hd refid=Z_ZSO.Sortie et mise en forme:elink..
:h3 res=2020 id=Z_OUT_GRIDVIEW.Out-GridView
:i1.Out-GridView
:i1.ogv (Zero PowerSheller)
:p.:hp2.Out-GridView:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Out-GridView [-InputObject <Object>] [-Title
    <Object>] [-PassThru] [-Wait] [-OutputMode
    <Object>] [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. ogv
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-InputObject:ehp2.
:pd.Objets &ag. traiter (d'habitude re&cc.us du tube).
:pt.:hp2.-Title:ehp2.
:pd.Titre.
:pt.:hp2.-PassThru:ehp2.
:pd.Rend aussi l'objet trait&ea. dans le tube (commutateur).
:pt.:hp2.-Wait:ehp2.
:pd.Attend la fin (commutateur).
:pt.:hp2.-OutputMode:ehp2.
:pd.Single ou Multiple. Accept&ea., sans effet.
:eparml.
:p.:hp7.Description:ehp7.
:p.Affiche les objets en tableau.
:p.Il n'y a pas de fen&ec.tre de grille &colon. Out-GridView affiche les objets dans la console, comme Out-Host.
:p.Dans l'interpr&ea.teur &colon. Get-Help Out-GridView -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-Process | Out-GridView
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_FORMAT_TABLE.Format-Table:elink., :link reftype=hd refid=Z_ZSO.Sortie et mise en forme:elink..
:h3 res=2021 id=Z_OUT_PRINTER.Out-Printer
:i1.Out-Printer
:p.:hp2.Out-Printer:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Out-Printer [[-Name] <Object>] [-InputObject
    <Object>] [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Name:ehp2.
:pd.Imprimante (position 0). Accept&ea., sans effet.
:pt.:hp2.-InputObject:ehp2.
:pd.Objets &ag. traiter (d'habitude re&cc.us du tube). Accept&ea., sans effet.
:eparml.
:p.:hp7.Description:ehp7.
:p.Imprime (non pris en charge).
:p.Cette applet n'est pas prise en charge dans OS2-Zero &colon. elle est reconnue (Get-Command, Get-Help) mais r&ea.pond par l'erreur &laquo. L'applet de commande Out-Printer n'est pas prise en charge par Zero PowerSheller sur OS2-Zero. &raquo.
:p.Dans l'interpr&ea.teur &colon. Get-Help Out-Printer -Full.
:p.Voir aussi : :link reftype=hd refid=Z_OUT_FILE.Out-File:elink., :link reftype=hd refid=Z_ZSO.Sortie et mise en forme:elink..
:h3 res=2022 id=Z_FORMAT_TABLE.Format-Table
:i1.Format-Table
:i1.ft (Zero PowerSheller)
:p.:hp2.Format-Table:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Format-Table [[-Property] <Object>]
    [-AutoSize] [-HideTableHeaders] [-Wrap]
    [-GroupBy <Object>] [-View <Object>]
    [-InputObject <Object>] [-Force]
    [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. ft
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Property:ehp2.
:pd.Propri&ea.t&ea.s montr&ea.es en colonnes (par d&ea.faut &colon. 4 au plus) (position 0, re&cc.oit tous les arguments restants).
:pt.:hp2.-AutoSize:ehp2.
:pd.Ajuste la largeur des colonnes au contenu (commutateur).
:pt.:hp2.-HideTableHeaders:ehp2.
:pd.Sans la ligne des en-t&ec.tes (commutateur).
:pt.:hp2.-Wrap:ehp2.
:pd.Coupe les valeurs longues (commutateur). Accept&ea., sans effet.
:pt.:hp2.-GroupBy:ehp2.
:pd.Propri&ea.t&ea. qui regroupe les objets.
:pt.:hp2.-View:ehp2.
:pd.Vue nomm&ea.e. Accept&ea., sans effet.
:pt.:hp2.-InputObject:ehp2.
:pd.Objets &ag. traiter (d'habitude re&cc.us du tube).
:pt.:hp2.-Force:ehp2.
:pd.Force l'op&ea.ration (fichiers cach&ea.s ou en lecture seule, remplacement) (commutateur).
:eparml.
:p.:hp7.Description:ehp7.
:p.Met en forme les objets en tableau.
:p.Dans l'interpr&ea.teur &colon. Get-Help Format-Table -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-Process |
>> Format-Table Id, ProcessName, WS -AutoSize
PS C&colon.\> Get-ChildItem | ft Name, Length
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_FORMAT_LIST.Format-List:elink., :link reftype=hd refid=Z_FORMAT_WIDE.Format-Wide:elink., :link reftype=hd refid=Z_SELECT_OBJECT.Select-Object:elink., :link reftype=hd refid=Z_ZSO.Sortie et mise en forme:elink..
:h3 res=2023 id=Z_FORMAT_LIST.Format-List
:i1.Format-List
:i1.fl (Zero PowerSheller)
:p.:hp2.Format-List:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Format-List [[-Property] <Object>] [-GroupBy
    <Object>] [-View <Object>] [-InputObject
    <Object>] [-Force] [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. fl
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Property:ehp2.
:pd.Propri&ea.t&ea.s montr&ea.es (* &colon. toutes) (position 0, re&cc.oit tous les arguments restants).
:pt.:hp2.-GroupBy:ehp2.
:pd.Propri&ea.t&ea. qui regroupe les objets.
:pt.:hp2.-View:ehp2.
:pd.Vue nomm&ea.e. Accept&ea., sans effet.
:pt.:hp2.-InputObject:ehp2.
:pd.Objets &ag. traiter (d'habitude re&cc.us du tube).
:pt.:hp2.-Force:ehp2.
:pd.Force l'op&ea.ration (fichiers cach&ea.s ou en lecture seule, remplacement) (commutateur).
:eparml.
:p.:hp7.Description:ehp7.
:p.Met en forme les objets en liste.
:p.Dans l'interpr&ea.teur &colon. Get-Help Format-List -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-Item C&colon.\CONFIG.SYS | Format-List *
PS C&colon.\> Get-Process | Select-Object -First 1 |
>> fl
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_FORMAT_TABLE.Format-Table:elink., :link reftype=hd refid=Z_GET_MEMBER.Get-Member:elink., :link reftype=hd refid=Z_ZSO.Sortie et mise en forme:elink..
:h3 res=2024 id=Z_FORMAT_WIDE.Format-Wide
:i1.Format-Wide
:i1.fw (Zero PowerSheller)
:p.:hp2.Format-Wide:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Format-Wide [[-Property] <Object>] [-Column
    <Object>] [-AutoSize] [-GroupBy <Object>]
    [-InputObject <Object>] [-Force]
    [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. fw
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Property:ehp2.
:pd.Propri&ea.t&ea. montr&ea.e (Name par d&ea.faut) (position 0).
:pt.:hp2.-Column:ehp2.
:pd.Nombre de colonnes.
:pt.:hp2.-AutoSize:ehp2.
:pd.Ajuste la largeur des colonnes au contenu (commutateur).
:pt.:hp2.-GroupBy:ehp2.
:pd.Propri&ea.t&ea. qui regroupe les objets.
:pt.:hp2.-InputObject:ehp2.
:pd.Objets &ag. traiter (d'habitude re&cc.us du tube).
:pt.:hp2.-Force:ehp2.
:pd.Force l'op&ea.ration (fichiers cach&ea.s ou en lecture seule, remplacement) (commutateur).
:eparml.
:p.:hp7.Description:ehp7.
:p.Met en forme les objets sur plusieurs colonnes.
:p.Dans l'interpr&ea.teur &colon. Get-Help Format-Wide -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-ChildItem C&colon.\ |
>> Format-Wide -Column 4
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_FORMAT_TABLE.Format-Table:elink., :link reftype=hd refid=Z_ZSO.Sortie et mise en forme:elink..
:h3 res=2025 id=Z_FORMAT_HEX.Format-Hex
:i1.Format-Hex
:i1.fhx (Zero PowerSheller)
:p.:hp2.Format-Hex:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Format-Hex [[-Path] <Object>] [-LiteralPath
    <Object>] [-InputObject <Object>]
    [-Encoding <Object>] [-Count <Object>]
    [-Offset <Object>] [-Raw]
    [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. fhx
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Path:ehp2.
:pd.Fichier &ag. afficher (position 0).
:pt.:hp2.-LiteralPath:ehp2.
:pd.Chemin pris tel quel, sans jokers.
:pt.:hp2.-InputObject:ehp2.
:pd.Objets &ag. traiter (d'habitude re&cc.us du tube).
:pt.:hp2.-Encoding:ehp2.
:pd.Encodage du texte (ASCII, UTF8, OEM...).
:pt.:hp2.-Count:ehp2.
:pd.Nombre d'octets.
:pt.:hp2.-Offset:ehp2.
:pd.Position du premier octet.
:pt.:hp2.-Raw:ehp2.
:pd.Texte entier en une seule cha&ic.ne (commutateur).
:eparml.
:p.:hp7.Description:ehp7.
:p.Affiche des octets en hexad&ea.cimal.
:p.Dans l'interpr&ea.teur &colon. Get-Help Format-Hex -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Format-Hex C&colon.\CONFIG.SYS -Count 64
PS C&colon.\> "OS2" | Format-Hex
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_GET_CONTENT.Get-Content:elink., :link reftype=hd refid=Z_ZSO.Sortie et mise en forme:elink..
:h3 res=2026 id=Z_MORE.more
:i1.more
:p.:hp2.more:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
more [[-InputObject] <Object>]
    [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-InputObject:ehp2.
:pd.Texte affich&ea. page par page (position 0, re&cc.oit tous les arguments restants).
:eparml.
:p.:hp7.Description:ehp7.
:p.Affiche page par page.
:p.Dans cette version, more transmet les objets re&cc.us tels quels, sans s'arr&ec.ter &ag. chaque page.
:p.Dans l'interpr&ea.teur &colon. Get-Help more -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-Content C&colon.\CONFIG.SYS | more
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_OUT_HOST.Out-Host:elink., :link reftype=hd refid=Z_ZSO.Sortie et mise en forme:elink..
:h2 res=2027 id=Z_ZTU.Tube d'objets
:p.Applets qui re&cc.oivent les objets du tube (|) &colon. filtrer, choisir des propri&ea.t&ea.s, trier, regrouper, compter, comparer, chercher du texte.
:ul compact.
:li.:link reftype=hd refid=Z_FOREACH_OBJECT.ForEach-Object:elink. &colon. Ex&ea.cute un bloc pour chaque objet du tube
:li.:link reftype=hd refid=Z_WHERE_OBJECT.Where-Object:elink. &colon. Filtre les objets du tube
:li.:link reftype=hd refid=Z_SELECT_OBJECT.Select-Object:elink. &colon. Choisit des objets ou des propri&ea.t&ea.s
:li.:link reftype=hd refid=Z_SORT_OBJECT.Sort-Object:elink. &colon. Trie les objets
:li.:link reftype=hd refid=Z_GROUP_OBJECT.Group-Object:elink. &colon. Regroupe les objets selon une propri&ea.t&ea.
:li.:link reftype=hd refid=Z_MEASURE_OBJECT.Measure-Object:elink. &colon. Calcule des statistiques (nombre, somme, moyenne...)
:li.:link reftype=hd refid=Z_COMPARE_OBJECT.Compare-Object:elink. &colon. Compare deux ensembles d'objets
:li.:link reftype=hd refid=Z_TEE_OBJECT.Tee-Object:elink. &colon. Enregistre la sortie et la passe au tube
:li.:link reftype=hd refid=Z_GET_MEMBER.Get-Member:elink. &colon. Affiche les propri&ea.t&ea.s et m&ea.thodes des objets
:li.:link reftype=hd refid=Z_ADD_MEMBER.Add-Member:elink. &colon. Ajoute une propri&ea.t&ea. ou une m&ea.thode &ag. un objet
:li.:link reftype=hd refid=Z_NEW_OBJECT.New-Object:elink. &colon. Cr&ea.e un objet
:li.:link reftype=hd refid=Z_GET_UNIQUE.Get-Unique:elink. &colon. Supprime les doublons d'une liste tri&ea.e
:li.:link reftype=hd refid=Z_SELECT_STRING.Select-String:elink. &colon. Cherche du texte (expressions r&ea.guli&eg.res) dans des cha&ic.nes ou des fichiers
:li.:link reftype=hd refid=Z_GET_RANDOM.Get-Random:elink. &colon. Rend un nombre ou un objet au hasard
:li.:link reftype=hd refid=Z_JOIN_STRING.Join-String:elink. &colon. Assemble les objets en une cha&ic.ne
:eul.
:h3 res=2028 id=Z_FOREACH_OBJECT.ForEach-Object
:i1.ForEach-Object
:i1.% (Zero PowerSheller)
:i1.foreach (Zero PowerSheller)
:p.:hp2.ForEach-Object:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ForEach-Object [[-Process] <Object>] [-Begin
    <Object>] [-End <Object>] [-MemberName
    <Object>] [-ArgumentList <Object>]
    [-InputObject <Object>] [-RemainingScripts
    <Object>] [-Parallel <Object>]
    [-ThrottleLimit <Object>]
    [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. %, foreach
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Process:ehp2.
:pd.Bloc ex&ea.cut&ea. pour chaque objet ($_) (position 0, re&cc.oit tous les arguments restants).
:pt.:hp2.-Begin:ehp2.
:pd.Bloc ex&ea.cut&ea. avant le premier objet.
:pt.:hp2.-End:ehp2.
:pd.Bloc ex&ea.cut&ea. apr&eg.s le dernier objet.
:pt.:hp2.-MemberName:ehp2.
:pd.Propri&ea.t&ea. &ag. lire ou m&ea.thode &ag. appeler sur chaque objet.
:pt.:hp2.-ArgumentList:ehp2.
:pd.Arguments transmis (alias -Args).
:pt.:hp2.-InputObject:ehp2.
:pd.Objets trait&ea.s.
:pt.:hp2.-RemainingScripts:ehp2.
:pd.Blocs suppl&ea.mentaires. Accept&ea., sans effet.
:pt.:hp2.-Parallel:ehp2.
:pd.Ex&ea.cution en parall&eg.le. Accept&ea., sans effet.
:pt.:hp2.-ThrottleLimit:ehp2.
:pd.Nombre de blocs en parall&eg.le. Accept&ea., sans effet.
:eparml.
:p.:hp7.Description:ehp7.
:p.Ex&ea.cute un bloc pour chaque objet du tube.
:p.Dans l'interpr&ea.teur &colon. Get-Help ForEach-Object -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> 1..5 | ForEach-Object { $_ * $_ }
PS C&colon.\> Get-ChildItem | % Name
PS C&colon.\> Get-Content LISTE.TXT |
>> ForEach-Object -Begin { $n = 0 } -Process { $n++ } -End { $n }
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_WHERE_OBJECT.Where-Object:elink., :link reftype=hd refid=Z_SELECT_OBJECT.Select-Object:elink., :link reftype=hd refid=Z_ZTU.Tube d'objets:elink..
:h3 res=2029 id=Z_WHERE_OBJECT.Where-Object
:i1.Where-Object
:i1.? (Zero PowerSheller)
:i1.where (Zero PowerSheller)
:p.:hp2.Where-Object:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Where-Object [[-FilterScript] <Object>]
    [[-Value] <Object>] [-EQ] [-NE] [-GT]
    [-GE] [-LT] [-LE] [-Like] [-NotLike]
    [-Match] [-NotMatch] [-Contains]
    [-NotContains] [-In] [-NotIn] [-Is]
    [-IsNot] [-CEQ] [-CNE] [-CLike] [-CMatch]
    [-Not] [-InputObject <Object>]
    [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. ?, where
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-FilterScript:ehp2.
:pd.Bloc { condition } ou nom de propri&ea.t&ea. (forme simplifi&ea.e) (alias -Property ; position 0).
:pt.:hp2.-Value:ehp2.
:pd.Valeur compar&ea.e (forme simplifi&ea.e &colon. Where-Object Length -gt 1000) (position 1).
:pt.:hp2.-EQ:ehp2.
:pd.&Ea.gal &ag. -Value (commutateur).
:pt.:hp2.-NE:ehp2.
:pd.Diff&ea.rent de -Value (commutateur).
:pt.:hp2.-GT:ehp2.
:pd.Plus grand que -Value (commutateur).
:pt.:hp2.-GE:ehp2.
:pd.Plus grand ou &ea.gal (commutateur).
:pt.:hp2.-LT:ehp2.
:pd.Plus petit que -Value (commutateur).
:pt.:hp2.-LE:ehp2.
:pd.Plus petit ou &ea.gal (commutateur).
:pt.:hp2.-Like:ehp2.
:pd.Correspond au motif (* ?) (commutateur).
:pt.:hp2.-NotLike:ehp2.
:pd.Ne correspond pas au motif (commutateur).
:pt.:hp2.-Match:ehp2.
:pd.Correspond &ag. l'expression r&ea.guli&eg.re (commutateur).
:pt.:hp2.-NotMatch:ehp2.
:pd.Garde ce qui ne correspond pas (commutateur).
:pt.:hp2.-Contains:ehp2.
:pd.La collection contient -Value (commutateur).
:pt.:hp2.-NotContains:ehp2.
:pd.Ne contient pas -Value (commutateur).
:pt.:hp2.-In:ehp2.
:pd.La valeur est dans -Value (commutateur).
:pt.:hp2.-NotIn:ehp2.
:pd.N'est pas dans -Value (commutateur).
:pt.:hp2.-Is:ehp2.
:pd.Est du type -Value (commutateur).
:pt.:hp2.-IsNot:ehp2.
:pd.N'est pas du type (commutateur).
:pt.:hp2.-CEQ:ehp2.
:pd.&Ea.gal, majuscules compt&ea.es (commutateur).
:pt.:hp2.-CNE:ehp2.
:pd.Diff&ea.rent, majuscules compt&ea.es (commutateur).
:pt.:hp2.-CLike:ehp2.
:pd.Motif, majuscules compt&ea.es (commutateur).
:pt.:hp2.-CMatch:ehp2.
:pd.Expression r&ea.guli&eg.re, majuscules compt&ea.es (commutateur).
:pt.:hp2.-Not:ehp2.
:pd.La propri&ea.t&ea. est fausse ou absente (commutateur).
:pt.:hp2.-InputObject:ehp2.
:pd.Objets &ag. traiter (d'habitude re&cc.us du tube).
:eparml.
:p.:hp7.Description:ehp7.
:p.Filtre les objets du tube.
:p.Forme simplifi&ea.e &colon. Where-Object Propri&ea.t&ea. -Op&ea.rateur Valeur (Where-Object Length -gt 1000). Forme compl&eg.te &colon. un bloc { } o&ug. $_ d&ea.signe l'objet.
:p.Dans l'interpr&ea.teur &colon. Get-Help Where-Object -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-Process |
>> Where-Object { $_.WS -gt 1MB }
PS C&colon.\> 1..20 | ? { $_ % 3 -eq 0 }
PS C&colon.\> Get-ChildItem |
>> Where-Object Extension -eq '.TXT'
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_FOREACH_OBJECT.ForEach-Object:elink., :link reftype=hd refid=Z_SELECT_OBJECT.Select-Object:elink., :link reftype=hd refid=Z_SORT_OBJECT.Sort-Object:elink., :link reftype=hd refid=Z_ZTU.Tube d'objets:elink..
:h3 res=2030 id=Z_SELECT_OBJECT.Select-Object
:i1.Select-Object
:i1.select (Zero PowerSheller)
:p.:hp2.Select-Object:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Select-Object [[-Property] <Object>]
    [-ExcludeProperty <Object>]
    [-ExpandProperty <Object>] [-First
    <Object>] [-Last <Object>] [-Skip
    <Object>] [-SkipLast <Object>] [-Unique]
    [-Index <Object>] [-InputObject <Object>]
    [-Wait] [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. select
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Property:ehp2.
:pd.Propri&ea.t&ea.s gard&ea.es (ou @{Name=...; Expression={...}}) (position 0, re&cc.oit tous les arguments restants).
:pt.:hp2.-ExcludeProperty:ehp2.
:pd.Propri&ea.t&ea.s &ag. retirer.
:pt.:hp2.-ExpandProperty:ehp2.
:pd.Rend la valeur de cette propri&ea.t&ea. au lieu d'un objet.
:pt.:hp2.-First:ehp2.
:pd.Les n premiers.
:pt.:hp2.-Last:ehp2.
:pd.Les n derniers.
:pt.:hp2.-Skip:ehp2.
:pd.Saute les n premiers.
:pt.:hp2.-SkipLast:ehp2.
:pd.Saute les n derniers.
:pt.:hp2.-Unique:ehp2.
:pd.Sans doublons (commutateur).
:pt.:hp2.-Index:ehp2.
:pd.Positions &ag. garder (0 = premier).
:pt.:hp2.-InputObject:ehp2.
:pd.Objets &ag. traiter (d'habitude re&cc.us du tube).
:pt.:hp2.-Wait:ehp2.
:pd.Attend la fin (commutateur).
:eparml.
:p.:hp7.Description:ehp7.
:p.Choisit des objets ou des propri&ea.t&ea.s.
:p.Dans l'interpr&ea.teur &colon. Get-Help Select-Object -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-Process |
>> Select-Object -First 5 Id, ProcessName
PS C&colon.\> Get-ChildItem |
>> Select-Object Name, @{Name='Ko'; Expression={ [math]&colon.&colon.Round($_.Length / 1KB, 1) }}
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_WHERE_OBJECT.Where-Object:elink., :link reftype=hd refid=Z_SORT_OBJECT.Sort-Object:elink., :link reftype=hd refid=Z_FORMAT_TABLE.Format-Table:elink., :link reftype=hd refid=Z_ZTU.Tube d'objets:elink..
:h3 res=2031 id=Z_SORT_OBJECT.Sort-Object
:i1.Sort-Object
:i1.sort (Zero PowerSheller)
:p.:hp2.Sort-Object:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Sort-Object [[-Property] <Object>]
    [-Descending] [-Unique] [-CaseSensitive]
    [-Top <Object>] [-Bottom <Object>]
    [-Stable] [-InputObject <Object>]
    [-Culture <Object>] [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. sort
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Property:ehp2.
:pd.Propri&ea.t&ea.s de tri (ou bloc { }) (position 0, re&cc.oit tous les arguments restants).
:pt.:hp2.-Descending:ehp2.
:pd.Ordre d&ea.croissant (commutateur).
:pt.:hp2.-Unique:ehp2.
:pd.Sans doublons (commutateur).
:pt.:hp2.-CaseSensitive:ehp2.
:pd.Tient compte des majuscules (commutateur).
:pt.:hp2.-Top:ehp2.
:pd.Les n premiers apr&eg.s le tri.
:pt.:hp2.-Bottom:ehp2.
:pd.Les n derniers apr&eg.s le tri.
:pt.:hp2.-Stable:ehp2.
:pd.Garde l'ordre des &ea.gaux (commutateur). Accept&ea., sans effet.
:pt.:hp2.-InputObject:ehp2.
:pd.Objets &ag. traiter (d'habitude re&cc.us du tube).
:pt.:hp2.-Culture:ehp2.
:pd.Culture des comparaisons. Accept&ea., sans effet.
:eparml.
:p.:hp7.Description:ehp7.
:p.Trie les objets.
:p.Dans l'interpr&ea.teur &colon. Get-Help Sort-Object -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-ChildItem |
>> Sort-Object Length -Descending
PS C&colon.\> 5, 3, 9, 1 | Sort-Object -Unique
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_GROUP_OBJECT.Group-Object:elink., :link reftype=hd refid=Z_GET_UNIQUE.Get-Unique:elink., :link reftype=hd refid=Z_SELECT_OBJECT.Select-Object:elink., :link reftype=hd refid=Z_ZTU.Tube d'objets:elink..
:h3 res=2032 id=Z_GROUP_OBJECT.Group-Object
:i1.Group-Object
:i1.group (Zero PowerSheller)
:p.:hp2.Group-Object:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Group-Object [[-Property] <Object>]
    [-NoElement] [-AsHashTable] [-AsString]
    [-CaseSensitive] [-InputObject <Object>]
    [-Culture <Object>] [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. group
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Property:ehp2.
:pd.Propri&ea.t&ea. qui forme les groupes (position 0, re&cc.oit tous les arguments restants).
:pt.:hp2.-NoElement:ehp2.
:pd.Sans la liste des &ea.l&ea.ments de chaque groupe (commutateur).
:pt.:hp2.-AsHashTable:ehp2.
:pd.Rend une table de hachage (cl&ea. = valeur du groupe) (commutateur).
:pt.:hp2.-AsString:ehp2.
:pd.Cl&ea.s sous forme de cha&ic.nes (commutateur).
:pt.:hp2.-CaseSensitive:ehp2.
:pd.Tient compte des majuscules (commutateur).
:pt.:hp2.-InputObject:ehp2.
:pd.Objets &ag. traiter (d'habitude re&cc.us du tube).
:pt.:hp2.-Culture:ehp2.
:pd.Culture des comparaisons. Accept&ea., sans effet.
:eparml.
:p.:hp7.Description:ehp7.
:p.Regroupe les objets selon une propri&ea.t&ea..
:p.Dans l'interpr&ea.teur &colon. Get-Help Group-Object -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-ChildItem | Group-Object Extension
PS C&colon.\> Get-Process |
>> Group-Object ProcessName -NoElement
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_SORT_OBJECT.Sort-Object:elink., :link reftype=hd refid=Z_MEASURE_OBJECT.Measure-Object:elink., :link reftype=hd refid=Z_ZTU.Tube d'objets:elink..
:h3 res=2033 id=Z_MEASURE_OBJECT.Measure-Object
:i1.Measure-Object
:i1.measure (Zero PowerSheller)
:p.:hp2.Measure-Object:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Measure-Object [[-Property] <Object>] [-Sum]
    [-Average] [-Maximum] [-Minimum] [-Line]
    [-Word] [-Character] [-AllStats]
    [-StandardDeviation] [-IgnoreWhiteSpace]
    [-InputObject <Object>]
    [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. measure
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Property:ehp2.
:pd.Propri&ea.t&ea. mesur&ea.e (position 0, re&cc.oit tous les arguments restants).
:pt.:hp2.-Sum:ehp2.
:pd.Somme (commutateur).
:pt.:hp2.-Average:ehp2.
:pd.Moyenne (commutateur).
:pt.:hp2.-Maximum:ehp2.
:pd.Borne sup&ea.rieure (exclue) (commutateur).
:pt.:hp2.-Minimum:ehp2.
:pd.Borne inf&ea.rieure (commutateur).
:pt.:hp2.-Line:ehp2.
:pd.Nombre de lignes (commutateur).
:pt.:hp2.-Word:ehp2.
:pd.Nombre de mots (commutateur).
:pt.:hp2.-Character:ehp2.
:pd.Nombre de caract&eg.res (commutateur).
:pt.:hp2.-AllStats:ehp2.
:pd.Toutes les statistiques (commutateur).
:pt.:hp2.-StandardDeviation:ehp2.
:pd.&Ea.cart type (commutateur).
:pt.:hp2.-IgnoreWhiteSpace:ehp2.
:pd.Ne compte pas les blancs (commutateur). Accept&ea., sans effet.
:pt.:hp2.-InputObject:ehp2.
:pd.Objets &ag. traiter (d'habitude re&cc.us du tube).
:eparml.
:p.:hp7.Description:ehp7.
:p.Calcule des statistiques (nombre, somme, moyenne...).
:p.Dans l'interpr&ea.teur &colon. Get-Help Measure-Object -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> 1..10 |
>> Measure-Object -Sum -Average -Maximum -Minimum
PS C&colon.\> Get-Content LIVRE.TXT |
>> Measure-Object -Line -Word -Character
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_GROUP_OBJECT.Group-Object:elink., :link reftype=hd refid=Z_MEASURE_COMMAND.Measure-Command:elink., :link reftype=hd refid=Z_ZTU.Tube d'objets:elink..
:h3 res=2034 id=Z_COMPARE_OBJECT.Compare-Object
:i1.Compare-Object
:i1.compare (Zero PowerSheller)
:i1.diff (Zero PowerSheller)
:p.:hp2.Compare-Object:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Compare-Object [[-ReferenceObject] <Object>]
    [[-DifferenceObject] <Object>] [-Property
    <Object>] [-IncludeEqual]
    [-ExcludeDifferent] [-PassThru]
    [-SyncWindow <Object>] [-CaseSensitive]
    [-Culture <Object>] [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. compare, diff
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-ReferenceObject:ehp2.
:pd.Objets de r&ea.f&ea.rence (position 0).
:pt.:hp2.-DifferenceObject:ehp2.
:pd.Objets compar&ea.s (position 1).
:pt.:hp2.-Property:ehp2.
:pd.Propri&ea.t&ea.s compar&ea.es.
:pt.:hp2.-IncludeEqual:ehp2.
:pd.Montre aussi les &ea.gaux (==) (commutateur).
:pt.:hp2.-ExcludeDifferent:ehp2.
:pd.Cache les diff&ea.rences (commutateur).
:pt.:hp2.-PassThru:ehp2.
:pd.Rend aussi l'objet trait&ea. dans le tube (commutateur).
:pt.:hp2.-SyncWindow:ehp2.
:pd.Fen&ec.tre de recherche. Accept&ea., sans effet.
:pt.:hp2.-CaseSensitive:ehp2.
:pd.Tient compte des majuscules (commutateur).
:pt.:hp2.-Culture:ehp2.
:pd.Culture des comparaisons. Accept&ea., sans effet.
:eparml.
:p.:hp7.Description:ehp7.
:p.Compare deux ensembles d'objets.
:p.Dans l'interpr&ea.teur &colon. Get-Help Compare-Object -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Compare-Object (Get-Content A.TXT) (Get-Content B.TXT)
PS C&colon.\> Compare-Object 1,2,3 2,3,4 -IncludeEqual
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_SELECT_STRING.Select-String:elink., :link reftype=hd refid=Z_ZTU.Tube d'objets:elink..
:h3 res=2035 id=Z_TEE_OBJECT.Tee-Object
:i1.Tee-Object
:i1.tee (Zero PowerSheller)
:p.:hp2.Tee-Object:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Tee-Object [[-FilePath] <Object>]
    [-LiteralPath <Object>] [-Variable
    <Object>] [-Append] [-Encoding <Object>]
    [-InputObject <Object>]
    [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. tee
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-FilePath:ehp2.
:pd.Fichier qui re&cc.oit une copie de la sortie (position 0).
:pt.:hp2.-LiteralPath:ehp2.
:pd.Chemin pris tel quel, sans jokers.
:pt.:hp2.-Variable:ehp2.
:pd.Nom de la variable qui re&cc.oit aussi les objets.
:pt.:hp2.-Append:ehp2.
:pd.Ajoute &ag. la fin du fichier au lieu de le remplacer (commutateur).
:pt.:hp2.-Encoding:ehp2.
:pd.Encodage du texte (ASCII, UTF8, OEM...).
:pt.:hp2.-InputObject:ehp2.
:pd.Objets &ag. traiter (d'habitude re&cc.us du tube).
:eparml.
:p.:hp7.Description:ehp7.
:p.Enregistre la sortie et la passe au tube.
:p.Dans l'interpr&ea.teur &colon. Get-Help Tee-Object -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-Process | Tee-Object C&colon.\P.TXT |
>> Select-Object -First 3
PS C&colon.\> Get-ChildItem |
>> Tee-Object -Variable liste |
>> Measure-Object
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_OUT_FILE.Out-File:elink., :link reftype=hd refid=Z_ZTU.Tube d'objets:elink..
:h3 res=2036 id=Z_GET_MEMBER.Get-Member
:i1.Get-Member
:i1.gm (Zero PowerSheller)
:p.:hp2.Get-Member:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Get-Member [[-Name] <Object>] [-MemberType
    <Object>] [-Static] [-Force] [-View
    <Object>] [-InputObject <Object>]
    [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. gm
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Name:ehp2.
:pd.Noms des membres montr&ea.s (position 0, re&cc.oit tous les arguments restants).
:pt.:hp2.-MemberType:ehp2.
:pd.Genre de membre (Property, NoteProperty, ScriptMethod...) (alias -Type).
:pt.:hp2.-Static:ehp2.
:pd.Membres statiques (commutateur). Accept&ea., sans effet.
:pt.:hp2.-Force:ehp2.
:pd.Force l'op&ea.ration (fichiers cach&ea.s ou en lecture seule, remplacement) (commutateur).
:pt.:hp2.-View:ehp2.
:pd.Vue nomm&ea.e. Accept&ea., sans effet.
:pt.:hp2.-InputObject:ehp2.
:pd.Objets &ag. traiter (d'habitude re&cc.us du tube).
:eparml.
:p.:hp7.Description:ehp7.
:p.Affiche les propri&ea.t&ea.s et m&ea.thodes des objets.
:p.Dans l'interpr&ea.teur &colon. Get-Help Get-Member -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-Item C&colon.\CONFIG.SYS | Get-Member
PS C&colon.\> "texte" | Get-Member -MemberType Method
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_FORMAT_LIST.Format-List:elink., :link reftype=hd refid=Z_ADD_MEMBER.Add-Member:elink., :link reftype=hd refid=Z_ZTU.Tube d'objets:elink..
:h3 res=2037 id=Z_ADD_MEMBER.Add-Member
:i1.Add-Member
:p.:hp2.Add-Member:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Add-Member [[-MemberType] <Object>] [[-Name]
    <Object>] [[-Value] <Object>]
    [[-SecondValue] <Object>]
    [-NotePropertyName <Object>]
    [-NotePropertyValue <Object>]
    [-NotePropertyMembers <Object>] [-TypeName
    <Object>] [-PassThru] [-Force]
    [-InputObject <Object>]
    [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-MemberType:ehp2.
:pd.Genre de membre (Property, NoteProperty, ScriptMethod...) (alias -Type ; position 0).
:pt.:hp2.-Name:ehp2.
:pd.Nom du membre ajout&ea. (position 1).
:pt.:hp2.-Value:ehp2.
:pd.Valeur (ou bloc de script d'une ScriptMethod) (position 2).
:pt.:hp2.-SecondValue:ehp2.
:pd.Seconde valeur (accesseur) (position 3). Accept&ea., sans effet.
:pt.:hp2.-NotePropertyName:ehp2.
:pd.Nom de la propri&ea.t&ea. ajout&ea.e.
:pt.:hp2.-NotePropertyValue:ehp2.
:pd.Sa valeur.
:pt.:hp2.-NotePropertyMembers:ehp2.
:pd.Table de propri&ea.t&ea.s &ag. ajouter.
:pt.:hp2.-TypeName:ehp2.
:pd.Nom de type ajout&ea. &ag. l'objet.
:pt.:hp2.-PassThru:ehp2.
:pd.Rend aussi l'objet trait&ea. dans le tube (commutateur).
:pt.:hp2.-Force:ehp2.
:pd.Force l'op&ea.ration (fichiers cach&ea.s ou en lecture seule, remplacement) (commutateur).
:pt.:hp2.-InputObject:ehp2.
:pd.Objets &ag. traiter (d'habitude re&cc.us du tube).
:eparml.
:p.:hp7.Description:ehp7.
:p.Ajoute une propri&ea.t&ea. ou une m&ea.thode &ag. un objet.
:p.Dans l'interpr&ea.teur &colon. Get-Help Add-Member -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> $o = [pscustomobject]@{ nom = "A" }
PS C&colon.\> $o |
>> Add-Member -NotePropertyName taille -NotePropertyValue 10
PS C&colon.\> $o |
>> Add-Member ScriptMethod Double { $this.taille * 2 }
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_NEW_OBJECT.New-Object:elink., :link reftype=hd refid=Z_GET_MEMBER.Get-Member:elink., :link reftype=hd refid=Z_ZTU.Tube d'objets:elink..
:h3 res=2038 id=Z_NEW_OBJECT.New-Object
:i1.New-Object
:p.:hp2.New-Object:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
New-Object [[-TypeName] <Object>]
    [[-ArgumentList] <Object>] [-Property
    <Object>] [-ComObject <Object>] [-Strict]
    [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-TypeName:ehp2.
:pd.Type (PSObject, System.Collections.ArrayList, System.Text.StringBuilder, DateTime...) (position 0).
:pt.:hp2.-ArgumentList:ehp2.
:pd.Arguments du constructeur (alias -Args ; position 1, re&cc.oit tous les arguments restants).
:pt.:hp2.-Property:ehp2.
:pd.Table de propri&ea.t&ea.s.
:pt.:hp2.-ComObject:ehp2.
:pd.Objet COM.
:pt.:hp2.-Strict:ehp2.
:pd.Erreur si le type est incomplet (commutateur). Accept&ea., sans effet.
:eparml.
:p.:hp7.Description:ehp7.
:p.Cr&ea.e un objet.
:p.Dans l'interpr&ea.teur &colon. Get-Help New-Object -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> $o = New-Object PSObject -Property @{ nom = "OS2-Zero"; version = 4 }
PS C&colon.\> $l = New-Object System.Collections.ArrayList
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_ADD_MEMBER.Add-Member:elink., :link reftype=hd refid=Z_ZTU.Tube d'objets:elink..
:h3 res=2039 id=Z_GET_UNIQUE.Get-Unique
:i1.Get-Unique
:i1.gu (Zero PowerSheller)
:p.:hp2.Get-Unique:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Get-Unique [-AsString] [-OnType]
    [-CaseInsensitive] [-InputObject <Object>]
    [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. gu
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-AsString:ehp2.
:pd.Compare les objets comme des cha&ic.nes (commutateur).
:pt.:hp2.-OnType:ehp2.
:pd.Compare les types (commutateur). Accept&ea., sans effet.
:pt.:hp2.-CaseInsensitive:ehp2.
:pd.Ignore les majuscules (commutateur).
:pt.:hp2.-InputObject:ehp2.
:pd.Objets &ag. traiter (d'habitude re&cc.us du tube).
:eparml.
:p.:hp7.Description:ehp7.
:p.Supprime les doublons d'une liste tri&ea.e.
:p.Dans l'interpr&ea.teur &colon. Get-Help Get-Unique -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> 1, 1, 2, 3, 3 | Get-Unique
PS C&colon.\> Get-Content NOMS.TXT | Sort-Object |
>> Get-Unique
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_SORT_OBJECT.Sort-Object:elink., :link reftype=hd refid=Z_ZTU.Tube d'objets:elink..
:h3 res=2040 id=Z_SELECT_STRING.Select-String
:i1.Select-String
:i1.sls (Zero PowerSheller)
:p.:hp2.Select-String:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Select-String [[-Pattern] <Object>] [[-Path]
    <Object>] [-LiteralPath <Object>]
    [-InputObject <Object>] [-SimpleMatch]
    [-CaseSensitive] [-NotMatch] [-AllMatches]
    [-Context <Object>] [-Quiet] [-List]
    [-Raw] [-Include <Object>] [-Exclude
    <Object>] [-Encoding <Object>]
    [-NoEmphasis] [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. sls
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Pattern:ehp2.
:pd.Expression r&ea.guli&eg.re cherch&ea.e (position 0).
:pt.:hp2.-Path:ehp2.
:pd.Fichiers o&ug. chercher (jokers accept&ea.s) (position 1).
:pt.:hp2.-LiteralPath:ehp2.
:pd.Chemin pris tel quel, sans jokers.
:pt.:hp2.-InputObject:ehp2.
:pd.Cha&ic.nes o&ug. chercher.
:pt.:hp2.-SimpleMatch:ehp2.
:pd.Texte litt&ea.ral (pas d'expression r&ea.guli&eg.re) (commutateur).
:pt.:hp2.-CaseSensitive:ehp2.
:pd.Tient compte des majuscules (commutateur).
:pt.:hp2.-NotMatch:ehp2.
:pd.Garde ce qui ne correspond pas (commutateur).
:pt.:hp2.-AllMatches:ehp2.
:pd.Toutes les correspondances de chaque ligne (commutateur).
:pt.:hp2.-Context:ehp2.
:pd.Lignes de contexte avant et apr&eg.s.
:pt.:hp2.-Quiet:ehp2.
:pd.Rend seulement $true ou $false (commutateur).
:pt.:hp2.-List:ehp2.
:pd.Seulement la premi&eg.re correspondance de chaque fichier (commutateur).
:pt.:hp2.-Raw:ehp2.
:pd.Rend les lignes trouv&ea.es (texte) au lieu des objets MatchInfo (commutateur).
:pt.:hp2.-Include:ehp2.
:pd.Fichiers &ag. garder.
:pt.:hp2.-Exclude:ehp2.
:pd.Fichiers &ag. &ea.carter.
:pt.:hp2.-Encoding:ehp2.
:pd.Encodage du texte (ASCII, UTF8, OEM...).
:pt.:hp2.-NoEmphasis:ehp2.
:pd.Sans mise en &ea.vidence (commutateur). Accept&ea., sans effet.
:eparml.
:p.:hp7.Description:ehp7.
:p.Cherche du texte (expressions r&ea.guli&eg.res) dans des cha&ic.nes ou des fichiers.
:p.Dans l'interpr&ea.teur &colon. Get-Help Select-String -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Select-String -Path C&colon.\*.TXT -Pattern 'erreur'
PS C&colon.\> Get-Content C&colon.\CONFIG.SYS |
>> sls '^DEVICE'
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_WHERE_OBJECT.Where-Object:elink., :link reftype=hd refid=Z_GET_CONTENT.Get-Content:elink., :link reftype=hd refid=Z_ZTU.Tube d'objets:elink..
:h3 res=2041 id=Z_GET_RANDOM.Get-Random
:i1.Get-Random
:p.:hp2.Get-Random:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Get-Random [[-Maximum] <Object>] [-Minimum
    <Object>] [-Count <Object>] [-InputObject
    <Object>] [-SetSeed <Object>] [-Shuffle]
    [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Maximum:ehp2.
:pd.Borne sup&ea.rieure (exclue) (alias -Max ; position 0).
:pt.:hp2.-Minimum:ehp2.
:pd.Borne inf&ea.rieure (alias -Min).
:pt.:hp2.-Count:ehp2.
:pd.Nombre d'objets tir&ea.s.
:pt.:hp2.-InputObject:ehp2.
:pd.Liste o&ug. tirer au hasard.
:pt.:hp2.-SetSeed:ehp2.
:pd.Germe du g&ea.n&ea.rateur.
:pt.:hp2.-Shuffle:ehp2.
:pd.M&ea.lange tous les objets (commutateur).
:eparml.
:p.:hp7.Description:ehp7.
:p.Rend un nombre ou un objet au hasard.
:p.Dans l'interpr&ea.teur &colon. Get-Help Get-Random -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-Random -Maximum 100
PS C&colon.\> Get-Random -Minimum 1 -Maximum 7
PS C&colon.\> "pomme", "poire", "prune" | Get-Random
PS C&colon.\> 1..10 | Get-Random -Shuffle
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_ZTU.Tube d'objets:elink..
:h3 res=2042 id=Z_JOIN_STRING.Join-String
:i1.Join-String
:p.:hp2.Join-String:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Join-String [[-Property] <Object>]
    [[-Separator] <Object>] [-OutputPrefix
    <Object>] [-OutputSuffix <Object>]
    [-SingleQuote] [-DoubleQuote]
    [-FormatString <Object>] [-InputObject
    <Object>] [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Property:ehp2.
:pd.Propri&ea.t&ea. assembl&ea.e (position 0).
:pt.:hp2.-Separator:ehp2.
:pd.Texte plac&ea. entre les objets (position 1).
:pt.:hp2.-OutputPrefix:ehp2.
:pd.Texte au d&ea.but.
:pt.:hp2.-OutputSuffix:ehp2.
:pd.Texte &ag. la fin.
:pt.:hp2.-SingleQuote:ehp2.
:pd.Entre apostrophes (commutateur).
:pt.:hp2.-DoubleQuote:ehp2.
:pd.Entre guillemets (commutateur).
:pt.:hp2.-FormatString:ehp2.
:pd.Format de chaque &ea.l&ea.ment ({0}).
:pt.:hp2.-InputObject:ehp2.
:pd.Objets &ag. traiter (d'habitude re&cc.us du tube).
:eparml.
:p.:hp7.Description:ehp7.
:p.Assemble les objets en une cha&ic.ne.
:p.Dans l'interpr&ea.teur &colon. Get-Help Join-String -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> 1..5 | Join-String -Separator ", "
PS C&colon.\> Get-ChildItem |
>> Join-String -Property Name -Separator ";"
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_FOREACH_OBJECT.ForEach-Object:elink., :link reftype=hd refid=Z_ZTU.Tube d'objets:elink..
:h2 res=2043 id=Z_ZSC.Scripts, variables, alias et aide
:p.Ex&ea.cution de blocs et de texte, date et dur&ea.es, variables, alias, aide, historique, culture, strat&ea.gie d'ex&ea.cution, modules et erreurs.
:ul compact.
:li.:link reftype=hd refid=Z_MEASURE_COMMAND.Measure-Command:elink. &colon. Mesure le temps d'ex&ea.cution d'un bloc
:li.:link reftype=hd refid=Z_INVOKE_COMMAND.Invoke-Command:elink. &colon. Ex&ea.cute un bloc de script
:li.:link reftype=hd refid=Z_INVOKE_EXPRESSION.Invoke-Expression:elink. &colon. Ex&ea.cute le texte d'une commande
:li.:link reftype=hd refid=Z_START_SLEEP.Start-Sleep:elink. &colon. Attend un certain temps
:li.:link reftype=hd refid=Z_GET_DATE.Get-Date:elink. &colon. Rend la date et l'heure
:li.:link reftype=hd refid=Z_SET_DATE.Set-Date:elink. &colon. Change la date (non pris en charge)
:li.:link reftype=hd refid=Z_NEW_TIMESPAN.New-TimeSpan:elink. &colon. Cr&ea.e une dur&ea.e (TimeSpan)
:li.:link reftype=hd refid=Z_GET_VARIABLE.Get-Variable:elink. &colon. Affiche les variables
:li.:link reftype=hd refid=Z_SET_VARIABLE.Set-Variable:elink. &colon. Donne une valeur &ag. une variable
:li.:link reftype=hd refid=Z_NEW_VARIABLE.New-Variable:elink. &colon. Cr&ea.e une variable
:li.:link reftype=hd refid=Z_REMOVE_VARIABLE.Remove-Variable:elink. &colon. Supprime une variable
:li.:link reftype=hd refid=Z_CLEAR_VARIABLE.Clear-Variable:elink. &colon. Vide une variable
:li.:link reftype=hd refid=Z_GET_ALIAS.Get-Alias:elink. &colon. Affiche les alias
:li.:link reftype=hd refid=Z_SET_ALIAS.Set-Alias:elink. &colon. Cr&ea.e ou change un alias
:li.:link reftype=hd refid=Z_NEW_ALIAS.New-Alias:elink. &colon. Cr&ea.e un alias
:li.:link reftype=hd refid=Z_REMOVE_ALIAS.Remove-Alias:elink. &colon. Supprime un alias
:li.:link reftype=hd refid=Z_GET_COMMAND.Get-Command:elink. &colon. Liste les commandes
:li.:link reftype=hd refid=Z_GET_HELP.Get-Help:elink. &colon. Affiche l'aide (en fran&cc.ais)
:li.:link reftype=hd refid=Z_GET_HISTORY.Get-History:elink. &colon. Affiche l'historique des commandes
:li.:link reftype=hd refid=Z_CLEAR_HISTORY.Clear-History:elink. &colon. Efface l'historique
:li.:link reftype=hd refid=Z_INVOKE_HISTORY.Invoke-History:elink. &colon. R&ea.ex&ea.cute une commande de l'historique
:li.:link reftype=hd refid=Z_GET_HOST.Get-Host:elink. &colon. Rend l'objet $Host
:li.:link reftype=hd refid=Z_GET_CULTURE.Get-Culture:elink. &colon. Rend la culture (fr-CA)
:li.:link reftype=hd refid=Z_GET_UICULTURE.Get-UICulture:elink. &colon. Rend la culture de l'interface (fr-CA)
:li.:link reftype=hd refid=Z_SET_STRICTMODE.Set-StrictMode:elink. &colon. Mode strict (accept&ea., sans effet)
:li.:link reftype=hd refid=Z_GET_EXECUTIONPOLICY.Get-ExecutionPolicy:elink. &colon. Strat&ea.gie d'ex&ea.cution (Unrestricted)
:li.:link reftype=hd refid=Z_SET_EXECUTIONPOLICY.Set-ExecutionPolicy:elink. &colon. Strat&ea.gie d'ex&ea.cution (sans effet)
:li.:link reftype=hd refid=Z_IMPORT_MODULE.Import-Module:elink. &colon. Modules (les applets sont int&ea.gr&ea.es)
:li.:link reftype=hd refid=Z_GET_MODULE.Get-Module:elink. &colon. Modules charg&ea.s
:li.:link reftype=hd refid=Z_UPDATE_HELP.Update-Help:elink. &colon. L'aide est int&ea.gr&ea.e (sans effet)
:li.:link reftype=hd refid=Z_GET_VERB.Get-Verb:elink. &colon. Verbes approuv&ea.s
:li.:link reftype=hd refid=Z_GET_ERROR.Get-Error:elink. &colon. D&ea.tail de la derni&eg.re erreur
:li.:link reftype=hd refid=Z_GET_PSCALLSTACK.Get-PSCallStack:elink. &colon. Pile des appels (partielle)
:li.:link reftype=hd refid=Z_START_TRANSCRIPT.Start-Transcript:elink. &colon. Transcription (non prise en charge)
:li.:link reftype=hd refid=Z_STOP_TRANSCRIPT.Stop-Transcript:elink. &colon. Transcription (non prise en charge)
:li.:link reftype=hd refid=Z_NEW_GUID.New-Guid:elink. &colon. Cr&ea.e un identificateur unique (GUID)
:eul.
:h3 res=2044 id=Z_MEASURE_COMMAND.Measure-Command
:i1.Measure-Command
:p.:hp2.Measure-Command:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Measure-Command [[-Expression] <Object>]
    [-InputObject <Object>]
    [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Expression:ehp2.
:pd.Bloc { ... } dont on mesure la dur&ea.e (position 0).
:pt.:hp2.-InputObject:ehp2.
:pd.Objets &ag. traiter (d'habitude re&cc.us du tube).
:eparml.
:p.:hp7.Description:ehp7.
:p.Mesure le temps d'ex&ea.cution d'un bloc.
:p.Dans l'interpr&ea.teur &colon. Get-Help Measure-Command -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Measure-Command { Get-ChildItem C&colon.\ -Recurse }
PS C&colon.\> (Measure-Command { 1..10000 |
>> % { $_ } }).TotalMilliseconds
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_MEASURE_OBJECT.Measure-Object:elink., :link reftype=hd refid=Z_GET_DATE.Get-Date:elink., :link reftype=hd refid=Z_ZSC.Scripts, variables, alias et aide:elink..
:h3 res=2045 id=Z_INVOKE_COMMAND.Invoke-Command
:i1.Invoke-Command
:i1.icm (Zero PowerSheller)
:p.:hp2.Invoke-Command:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Invoke-Command [[-ScriptBlock] <Object>]
    [[-ArgumentList] <Object>] [-InputObject
    <Object>] [-NoNewScope] [-ComputerName
    <Object>] [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. icm
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-ScriptBlock:ehp2.
:pd.Bloc de script { ... } (position 0).
:pt.:hp2.-ArgumentList:ehp2.
:pd.Arguments du bloc ($args ou param()) (alias -Args ; position 1, re&cc.oit tous les arguments restants).
:pt.:hp2.-InputObject:ehp2.
:pd.Objets &ag. traiter (d'habitude re&cc.us du tube).
:pt.:hp2.-NoNewScope:ehp2.
:pd.Dans la port&ea.e courante (commutateur). Accept&ea., sans effet.
:pt.:hp2.-ComputerName:ehp2.
:pd.Nom de l'ordinateur ; seul l'ordinateur local est pris en charge (alias -cn).
:eparml.
:p.:hp7.Description:ehp7.
:p.Ex&ea.cute un bloc de script.
:p.Dans l'interpr&ea.teur &colon. Get-Help Invoke-Command -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Invoke-Command { param($a) $a * 2 } -ArgumentList 21
PS C&colon.\> icm { Get-Date }
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_INVOKE_EXPRESSION.Invoke-Expression:elink., :link reftype=hd refid=Z_ZSC.Scripts, variables, alias et aide:elink..
:h3 res=2046 id=Z_INVOKE_EXPRESSION.Invoke-Expression
:i1.Invoke-Expression
:i1.iex (Zero PowerSheller)
:p.:hp2.Invoke-Expression:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Invoke-Expression [[-Command] <Object>]
    [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. iex
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Command:ehp2.
:pd.Texte de la commande (position 0).
:eparml.
:p.:hp7.Description:ehp7.
:p.Ex&ea.cute le texte d'une commande.
:p.Dans l'interpr&ea.teur &colon. Get-Help Invoke-Expression -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Invoke-Expression "Get-ChildItem C&colon.\"
PS C&colon.\> $c = "1 + 2"; iex $c
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_INVOKE_COMMAND.Invoke-Command:elink., :link reftype=hd refid=Z_ZSC.Scripts, variables, alias et aide:elink..
:h3 res=2047 id=Z_START_SLEEP.Start-Sleep
:i1.Start-Sleep
:i1.sleep (Zero PowerSheller)
:p.:hp2.Start-Sleep:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Start-Sleep [[-Seconds] <Object>]
    [-Milliseconds <Object>] [-Duration
    <Object>] [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. sleep
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Seconds:ehp2.
:pd.Nombre de secondes (alias -s ; position 0).
:pt.:hp2.-Milliseconds:ehp2.
:pd.Millisecondes (alias -ms).
:pt.:hp2.-Duration:ehp2.
:pd.Dur&ea.e (TimeSpan).
:eparml.
:p.:hp7.Description:ehp7.
:p.Attend un certain temps.
:p.Dans l'interpr&ea.teur &colon. Get-Help Start-Sleep -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Start-Sleep 2
PS C&colon.\> Start-Sleep -Milliseconds 500
PS C&colon.\> sleep 1
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_GET_DATE.Get-Date:elink., :link reftype=hd refid=Z_ZSC.Scripts, variables, alias et aide:elink..
:h3 res=2048 id=Z_GET_DATE.Get-Date
:i1.Get-Date
:p.:hp2.Get-Date:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Get-Date [[-Date] <Object>] [-Format <Object>]
    [-UFormat <Object>] [-Year <Object>]
    [-Month <Object>] [-Day <Object>] [-Hour
    <Object>] [-Minute <Object>] [-Second
    <Object>] [-Millisecond <Object>]
    [-DisplayHint <Object>] [-AsUTC]
    [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Date:ehp2.
:pd.Date &ag. rendre (sinon maintenant) (position 0).
:pt.:hp2.-Format:ehp2.
:pd.Format .NET (yyyy-MM-dd HH&colon.mm&colon.ss, d, D, t, T, s, o...).
:pt.:hp2.-UFormat:ehp2.
:pd.Format &ag. la Unix (%Y-%m-%d %H&colon.%M).
:pt.:hp2.-Year:ehp2.
:pd.Ann&ea.e.
:pt.:hp2.-Month:ehp2.
:pd.Mois.
:pt.:hp2.-Day:ehp2.
:pd.Jour.
:pt.:hp2.-Hour:ehp2.
:pd.Heure.
:pt.:hp2.-Minute:ehp2.
:pd.Minute.
:pt.:hp2.-Second:ehp2.
:pd.Seconde.
:pt.:hp2.-Millisecond:ehp2.
:pd.Milliseconde.
:pt.:hp2.-DisplayHint:ehp2.
:pd.Date, Time ou DateTime.
:pt.:hp2.-AsUTC:ehp2.
:pd.En temps universel (commutateur). Accept&ea., sans effet.
:eparml.
:p.:hp7.Description:ehp7.
:p.Rend la date et l'heure.
:p.Dans l'interpr&ea.teur &colon. Get-Help Get-Date -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-Date
PS C&colon.\> Get-Date -Format "yyyy-MM-dd HH&colon.mm"
PS C&colon.\> Get-Date -UFormat "%d/%m/%Y"
PS C&colon.\> (Get-Date).AddDays(30)
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_NEW_TIMESPAN.New-TimeSpan:elink., :link reftype=hd refid=Z_SET_DATE.Set-Date:elink., :link reftype=hd refid=Z_ZSC.Scripts, variables, alias et aide:elink..
:h3 res=2049 id=Z_SET_DATE.Set-Date
:i1.Set-Date
:p.:hp2.Set-Date:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Set-Date [[-Date] <Object>] [-Adjust <Object>]
    [-DisplayHint <Object>]
    [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Date:ehp2.
:pd.Nouvelle date (position 0). Accept&ea., sans effet.
:pt.:hp2.-Adjust:ehp2.
:pd.D&ea.calage &ag. ajouter. Accept&ea., sans effet.
:pt.:hp2.-DisplayHint:ehp2.
:pd.Date, Time ou DateTime. Accept&ea., sans effet.
:eparml.
:p.:hp7.Description:ehp7.
:p.Change la date (non pris en charge).
:p.Cette applet n'est pas prise en charge dans OS2-Zero &colon. elle est reconnue (Get-Command, Get-Help) mais r&ea.pond par l'erreur &laquo. L'applet de commande Set-Date n'est pas prise en charge par Zero PowerSheller sur OS2-Zero. &raquo.
:p.Dans l'interpr&ea.teur &colon. Get-Help Set-Date -Full.
:p.Voir aussi : :link reftype=hd refid=Z_GET_DATE.Get-Date:elink., :link reftype=hd refid=Z_ZSC.Scripts, variables, alias et aide:elink..
:h3 res=2050 id=Z_NEW_TIMESPAN.New-TimeSpan
:i1.New-TimeSpan
:p.:hp2.New-TimeSpan:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
New-TimeSpan [[-Start] <Object>] [[-End]
    <Object>] [-Days <Object>] [-Hours
    <Object>] [-Minutes <Object>] [-Seconds
    <Object>] [-Milliseconds <Object>]
    [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Start:ehp2.
:pd.Date de d&ea.but (position 0).
:pt.:hp2.-End:ehp2.
:pd.Date de fin (maintenant par d&ea.faut) (position 1).
:pt.:hp2.-Days:ehp2.
:pd.Jours.
:pt.:hp2.-Hours:ehp2.
:pd.Heures.
:pt.:hp2.-Minutes:ehp2.
:pd.Minutes.
:pt.:hp2.-Seconds:ehp2.
:pd.Secondes.
:pt.:hp2.-Milliseconds:ehp2.
:pd.Millisecondes.
:eparml.
:p.:hp7.Description:ehp7.
:p.Cr&ea.e une dur&ea.e (TimeSpan).
:p.Dans l'interpr&ea.teur &colon. Get-Help New-TimeSpan -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> New-TimeSpan -Days 2 -Hours 3
PS C&colon.\> (New-TimeSpan -Start (Get-Date) -End "2027-01-01").Days
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_GET_DATE.Get-Date:elink., :link reftype=hd refid=Z_ZSC.Scripts, variables, alias et aide:elink..
:h3 res=2051 id=Z_GET_VARIABLE.Get-Variable
:i1.Get-Variable
:i1.gv (Zero PowerSheller)
:p.:hp2.Get-Variable:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Get-Variable [[-Name] <Object>] [-ValueOnly]
    [-Scope <Object>] [-Include <Object>]
    [-Exclude <Object>] [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. gv
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Name:ehp2.
:pd.Noms des variables (jokers) (position 0, re&cc.oit tous les arguments restants).
:pt.:hp2.-ValueOnly:ehp2.
:pd.Seulement les valeurs (commutateur).
:pt.:hp2.-Scope:ehp2.
:pd.Port&ea.e (Global, Script, Local).
:pt.:hp2.-Include:ehp2.
:pd.Motifs des noms &ag. garder.
:pt.:hp2.-Exclude:ehp2.
:pd.Motifs des noms &ag. &ea.carter.
:eparml.
:p.:hp7.Description:ehp7.
:p.Affiche les variables.
:p.Dans l'interpr&ea.teur &colon. Get-Help Get-Variable -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-Variable
PS C&colon.\> Get-Variable PS*
PS C&colon.\> Get-Variable HOME -ValueOnly
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_SET_VARIABLE.Set-Variable:elink., :link reftype=hd refid=Z_NEW_VARIABLE.New-Variable:elink., :link reftype=hd refid=Z_REMOVE_VARIABLE.Remove-Variable:elink., :link reftype=hd refid=Z_ZSC.Scripts, variables, alias et aide:elink..
:h3 res=2052 id=Z_SET_VARIABLE.Set-Variable
:i1.Set-Variable
:i1.set (Zero PowerSheller)
:i1.sv (Zero PowerSheller)
:p.:hp2.Set-Variable:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Set-Variable [[-Name] <Object>] [[-Value]
    <Object>] [-Scope <Object>] [-Option
    <Object>] [-PassThru] [-Force]
    [-Visibility <Object>] [-Description
    <Object>] [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. set, sv
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Name:ehp2.
:pd.Nom de la variable (sans $) (position 0).
:pt.:hp2.-Value:ehp2.
:pd.Nouvelle valeur (position 1).
:pt.:hp2.-Scope:ehp2.
:pd.Port&ea.e (Global, Script, Local).
:pt.:hp2.-Option:ehp2.
:pd.Options de la variable ou de l'alias (ReadOnly, Constant...).
:pt.:hp2.-PassThru:ehp2.
:pd.Rend aussi l'objet trait&ea. dans le tube (commutateur).
:pt.:hp2.-Force:ehp2.
:pd.Force l'op&ea.ration (fichiers cach&ea.s ou en lecture seule, remplacement) (commutateur).
:pt.:hp2.-Visibility:ehp2.
:pd.Visibilit&ea. (Public, Private). Accept&ea., sans effet.
:pt.:hp2.-Description:ehp2.
:pd.Texte de description.
:eparml.
:p.:hp7.Description:ehp7.
:p.Donne une valeur &ag. une variable.
:p.Dans l'interpr&ea.teur &colon. Get-Help Set-Variable -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Set-Variable compte 10
PS C&colon.\> Set-Variable PI 3.14159 -Option ReadOnly
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_GET_VARIABLE.Get-Variable:elink., :link reftype=hd refid=Z_NEW_VARIABLE.New-Variable:elink., :link reftype=hd refid=Z_ZSC.Scripts, variables, alias et aide:elink..
:h3 res=2053 id=Z_NEW_VARIABLE.New-Variable
:i1.New-Variable
:i1.nv (Zero PowerSheller)
:p.:hp2.New-Variable:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
New-Variable [[-Name] <Object>] [[-Value]
    <Object>] [-Scope <Object>] [-Option
    <Object>] [-PassThru] [-Force]
    [-Visibility <Object>] [-Description
    <Object>] [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. nv
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Name:ehp2.
:pd.Nom de la variable (sans $) (position 0).
:pt.:hp2.-Value:ehp2.
:pd.Valeur initiale (position 1).
:pt.:hp2.-Scope:ehp2.
:pd.Port&ea.e (Global, Script, Local).
:pt.:hp2.-Option:ehp2.
:pd.Options de la variable ou de l'alias (ReadOnly, Constant...).
:pt.:hp2.-PassThru:ehp2.
:pd.Rend aussi l'objet trait&ea. dans le tube (commutateur).
:pt.:hp2.-Force:ehp2.
:pd.Force l'op&ea.ration (fichiers cach&ea.s ou en lecture seule, remplacement) (commutateur).
:pt.:hp2.-Visibility:ehp2.
:pd.Visibilit&ea. (Public, Private). Accept&ea., sans effet.
:pt.:hp2.-Description:ehp2.
:pd.Texte de description.
:eparml.
:p.:hp7.Description:ehp7.
:p.Cr&ea.e une variable.
:p.Dans l'interpr&ea.teur &colon. Get-Help New-Variable -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> New-Variable nom "OS2-Zero"
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_SET_VARIABLE.Set-Variable:elink., :link reftype=hd refid=Z_GET_VARIABLE.Get-Variable:elink., :link reftype=hd refid=Z_ZSC.Scripts, variables, alias et aide:elink..
:h3 res=2054 id=Z_REMOVE_VARIABLE.Remove-Variable
:i1.Remove-Variable
:i1.rv (Zero PowerSheller)
:p.:hp2.Remove-Variable:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Remove-Variable [[-Name] <Object>] [-Scope
    <Object>] [-Force] [-Include <Object>]
    [-Exclude <Object>] [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. rv
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Name:ehp2.
:pd.Variables &ag. supprimer (position 0, re&cc.oit tous les arguments restants).
:pt.:hp2.-Scope:ehp2.
:pd.Port&ea.e (Global, Script, Local).
:pt.:hp2.-Force:ehp2.
:pd.Force l'op&ea.ration (fichiers cach&ea.s ou en lecture seule, remplacement) (commutateur).
:pt.:hp2.-Include:ehp2.
:pd.Motifs des noms &ag. garder.
:pt.:hp2.-Exclude:ehp2.
:pd.Motifs des noms &ag. &ea.carter.
:eparml.
:p.:hp7.Description:ehp7.
:p.Supprime une variable.
:p.Dans l'interpr&ea.teur &colon. Get-Help Remove-Variable -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Remove-Variable compte
PS C&colon.\> rv a, b
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_CLEAR_VARIABLE.Clear-Variable:elink., :link reftype=hd refid=Z_GET_VARIABLE.Get-Variable:elink., :link reftype=hd refid=Z_ZSC.Scripts, variables, alias et aide:elink..
:h3 res=2055 id=Z_CLEAR_VARIABLE.Clear-Variable
:i1.Clear-Variable
:i1.clv (Zero PowerSheller)
:p.:hp2.Clear-Variable:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Clear-Variable [[-Name] <Object>] [-Scope
    <Object>] [-Force] [-PassThru]
    [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. clv
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Name:ehp2.
:pd.Variables &ag. vider (position 0, re&cc.oit tous les arguments restants).
:pt.:hp2.-Scope:ehp2.
:pd.Port&ea.e (Global, Script, Local).
:pt.:hp2.-Force:ehp2.
:pd.Force l'op&ea.ration (fichiers cach&ea.s ou en lecture seule, remplacement) (commutateur).
:pt.:hp2.-PassThru:ehp2.
:pd.Rend aussi l'objet trait&ea. dans le tube (commutateur).
:eparml.
:p.:hp7.Description:ehp7.
:p.Vide une variable.
:p.Dans l'interpr&ea.teur &colon. Get-Help Clear-Variable -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Clear-Variable compte
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_REMOVE_VARIABLE.Remove-Variable:elink., :link reftype=hd refid=Z_ZSC.Scripts, variables, alias et aide:elink..
:h3 res=2056 id=Z_GET_ALIAS.Get-Alias
:i1.Get-Alias
:i1.gal (Zero PowerSheller)
:p.:hp2.Get-Alias:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Get-Alias [[-Name] <Object>] [-Definition
    <Object>] [-Scope <Object>] [-Exclude
    <Object>] [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. gal
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Name:ehp2.
:pd.Alias (jokers) (position 0, re&cc.oit tous les arguments restants).
:pt.:hp2.-Definition:ehp2.
:pd.Commande vis&ea.e par l'alias.
:pt.:hp2.-Scope:ehp2.
:pd.Port&ea.e (Global, Script, Local).
:pt.:hp2.-Exclude:ehp2.
:pd.Motifs des noms &ag. &ea.carter.
:eparml.
:p.:hp7.Description:ehp7.
:p.Affiche les alias.
:p.Dans l'interpr&ea.teur &colon. Get-Help Get-Alias -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-Alias
PS C&colon.\> Get-Alias dir
PS C&colon.\> Get-Alias -Definition Get-ChildItem
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_SET_ALIAS.Set-Alias:elink., :link reftype=hd refid=Z_NEW_ALIAS.New-Alias:elink., :link reftype=hd refid=Z_REMOVE_ALIAS.Remove-Alias:elink., :link reftype=hd refid=Z_ZSC.Scripts, variables, alias et aide:elink..
:h3 res=2057 id=Z_SET_ALIAS.Set-Alias
:i1.Set-Alias
:i1.sal (Zero PowerSheller)
:p.:hp2.Set-Alias:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Set-Alias [[-Name] <Object>] [[-Value]
    <Object>] [-Scope <Object>] [-Option
    <Object>] [-Force] [-PassThru]
    [-Description <Object>]
    [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. sal
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Name:ehp2.
:pd.Nom de l'alias (position 0).
:pt.:hp2.-Value:ehp2.
:pd.Commande vis&ea.e (position 1).
:pt.:hp2.-Scope:ehp2.
:pd.Port&ea.e (Global, Script, Local).
:pt.:hp2.-Option:ehp2.
:pd.Options de la variable ou de l'alias (ReadOnly, Constant...).
:pt.:hp2.-Force:ehp2.
:pd.Force l'op&ea.ration (fichiers cach&ea.s ou en lecture seule, remplacement) (commutateur).
:pt.:hp2.-PassThru:ehp2.
:pd.Rend aussi l'objet trait&ea. dans le tube (commutateur).
:pt.:hp2.-Description:ehp2.
:pd.Texte de description.
:eparml.
:p.:hp7.Description:ehp7.
:p.Cr&ea.e ou change un alias.
:p.Dans l'interpr&ea.teur &colon. Get-Help Set-Alias -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Set-Alias np NOTEPAD.EXE
PS C&colon.\> Set-Alias liste Get-ChildItem
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_NEW_ALIAS.New-Alias:elink., :link reftype=hd refid=Z_GET_ALIAS.Get-Alias:elink., :link reftype=hd refid=Z_ZSC.Scripts, variables, alias et aide:elink..
:h3 res=2058 id=Z_NEW_ALIAS.New-Alias
:i1.New-Alias
:i1.nal (Zero PowerSheller)
:p.:hp2.New-Alias:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
New-Alias [[-Name] <Object>] [[-Value]
    <Object>] [-Scope <Object>] [-Option
    <Object>] [-Force] [-PassThru]
    [-Description <Object>]
    [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. nal
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Name:ehp2.
:pd.Nom de l'alias (position 0).
:pt.:hp2.-Value:ehp2.
:pd.Commande vis&ea.e (position 1).
:pt.:hp2.-Scope:ehp2.
:pd.Port&ea.e (Global, Script, Local).
:pt.:hp2.-Option:ehp2.
:pd.Options de la variable ou de l'alias (ReadOnly, Constant...).
:pt.:hp2.-Force:ehp2.
:pd.Force l'op&ea.ration (fichiers cach&ea.s ou en lecture seule, remplacement) (commutateur).
:pt.:hp2.-PassThru:ehp2.
:pd.Rend aussi l'objet trait&ea. dans le tube (commutateur).
:pt.:hp2.-Description:ehp2.
:pd.Texte de description.
:eparml.
:p.:hp7.Description:ehp7.
:p.Cr&ea.e un alias.
:p.Dans l'interpr&ea.teur &colon. Get-Help New-Alias -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> New-Alias aide Get-Help
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_SET_ALIAS.Set-Alias:elink., :link reftype=hd refid=Z_GET_ALIAS.Get-Alias:elink., :link reftype=hd refid=Z_ZSC.Scripts, variables, alias et aide:elink..
:h3 res=2059 id=Z_REMOVE_ALIAS.Remove-Alias
:i1.Remove-Alias
:p.:hp2.Remove-Alias:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Remove-Alias [[-Name] <Object>] [-Scope
    <Object>] [-Force] [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Name:ehp2.
:pd.Alias &ag. supprimer (position 0, re&cc.oit tous les arguments restants).
:pt.:hp2.-Scope:ehp2.
:pd.Port&ea.e (Global, Script, Local).
:pt.:hp2.-Force:ehp2.
:pd.Force l'op&ea.ration (fichiers cach&ea.s ou en lecture seule, remplacement) (commutateur).
:eparml.
:p.:hp7.Description:ehp7.
:p.Supprime un alias.
:p.Dans l'interpr&ea.teur &colon. Get-Help Remove-Alias -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Remove-Alias np
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_GET_ALIAS.Get-Alias:elink., :link reftype=hd refid=Z_ZSC.Scripts, variables, alias et aide:elink..
:h3 res=2060 id=Z_GET_COMMAND.Get-Command
:i1.Get-Command
:i1.gcm (Zero PowerSheller)
:p.:hp2.Get-Command:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Get-Command [[-Name] <Object>] [-CommandType
    <Object>] [-Module <Object>] [-Syntax]
    [-ListImported] [-Verb <Object>] [-Noun
    <Object>] [-All] [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. gcm
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Name:ehp2.
:pd.Noms (jokers &colon. *Item*) (position 0, re&cc.oit tous les arguments restants).
:pt.:hp2.-CommandType:ehp2.
:pd.Cmdlet, Function, Alias, Application ou All (alias -Type).
:pt.:hp2.-Module:ehp2.
:pd.Module (toujours ZeroPowerSheller). Accept&ea., sans effet.
:pt.:hp2.-Syntax:ehp2.
:pd.Affiche la syntaxe (commutateur).
:pt.:hp2.-ListImported:ehp2.
:pd.Commandes charg&ea.es (commutateur). Accept&ea., sans effet.
:pt.:hp2.-Verb:ehp2.
:pd.Verbe.
:pt.:hp2.-Noun:ehp2.
:pd.Nom (partie apr&eg.s le tiret).
:pt.:hp2.-All:ehp2.
:pd.Tout (commutateur).
:eparml.
:p.:hp7.Description:ehp7.
:p.Liste les commandes.
:p.Dans l'interpr&ea.teur &colon. Get-Help Get-Command -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-Command
PS C&colon.\> Get-Command *Item*
PS C&colon.\> Get-Command -Verb Get
PS C&colon.\> Get-Command Get-Date -Syntax
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_GET_HELP.Get-Help:elink., :link reftype=hd refid=Z_GET_ALIAS.Get-Alias:elink., :link reftype=hd refid=Z_ZSC.Scripts, variables, alias et aide:elink..
:h3 res=2061 id=Z_GET_HELP.Get-Help
:i1.Get-Help
:i1.man (Zero PowerSheller)
:i1.help (Zero PowerSheller)
:p.:hp2.Get-Help:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Get-Help [[-Name] <Object>] [-Full]
    [-Detailed] [-Examples] [-Parameter
    <Object>] [-Online] [-ShowWindow]
    [-Category <Object>] [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. man, help
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Name:ehp2.
:pd.Applet, alias, fonction ou rubrique about_Langage, about_Tubes, about_Touches (position 0).
:pt.:hp2.-Full:ehp2.
:pd.Aide compl&eg.te (avec les exemples) (commutateur).
:pt.:hp2.-Detailed:ehp2.
:pd.Aide d&ea.taill&ea.e (avec les exemples) (commutateur).
:pt.:hp2.-Examples:ehp2.
:pd.Seulement les exemples (commutateur).
:pt.:hp2.-Parameter:ehp2.
:pd.Param&eg.tre d&ea.crit.
:pt.:hp2.-Online:ehp2.
:pd.Aide en ligne (commutateur).
:pt.:hp2.-ShowWindow:ehp2.
:pd.Aide dans une fen&ec.tre (commutateur). Accept&ea., sans effet.
:pt.:hp2.-Category:ehp2.
:pd.Cat&ea.gorie.
:eparml.
:p.:hp7.Description:ehp7.
:p.Affiche l'aide (en fran&cc.ais).
:p.Dans l'interpr&ea.teur &colon. Get-Help Get-Help -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-Help
PS C&colon.\> Get-Help Get-ChildItem
PS C&colon.\> Get-Help Where-Object -Examples
PS C&colon.\> Get-Help about_Langage
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_GET_COMMAND.Get-Command:elink., :link reftype=hd refid=Z_GET_MEMBER.Get-Member:elink., :link reftype=hd refid=Z_ZSC.Scripts, variables, alias et aide:elink..
:h3 res=2062 id=Z_GET_HISTORY.Get-History
:i1.Get-History
:i1.ghy (Zero PowerSheller)
:i1.h (Zero PowerSheller)
:i1.history (Zero PowerSheller)
:p.:hp2.Get-History:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Get-History [[-Id] <Object>] [[-Count]
    <Object>] [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. ghy, h, history
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Id:ehp2.
:pd.Num&ea.ro de la commande (position 0).
:pt.:hp2.-Count:ehp2.
:pd.Nombre des derni&eg.res commandes (position 1).
:eparml.
:p.:hp7.Description:ehp7.
:p.Affiche l'historique des commandes.
:p.Dans l'interpr&ea.teur &colon. Get-Help Get-History -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-History
PS C&colon.\> Get-History -Count 5
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_INVOKE_HISTORY.Invoke-History:elink., :link reftype=hd refid=Z_CLEAR_HISTORY.Clear-History:elink., :link reftype=hd refid=Z_ZSC.Scripts, variables, alias et aide:elink..
:h3 res=2063 id=Z_CLEAR_HISTORY.Clear-History
:i1.Clear-History
:i1.clhy (Zero PowerSheller)
:p.:hp2.Clear-History:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Clear-History [[-Id] <Object>] [-Count
    <Object>] [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. clhy
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Id:ehp2.
:pd.Num&ea.ro de la commande &ag. retirer (position 0). Accept&ea., sans effet.
:pt.:hp2.-Count:ehp2.
:pd.Nombre de commandes. Accept&ea., sans effet.
:eparml.
:p.:hp7.Description:ehp7.
:p.Efface l'historique.
:p.Vide tout l'historique de la session (-Id et -Count sont accept&ea.s sans effet).
:p.Dans l'interpr&ea.teur &colon. Get-Help Clear-History -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Clear-History
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_GET_HISTORY.Get-History:elink., :link reftype=hd refid=Z_ZSC.Scripts, variables, alias et aide:elink..
:h3 res=2064 id=Z_INVOKE_HISTORY.Invoke-History
:i1.Invoke-History
:i1.r (Zero PowerSheller)
:i1.ihy (Zero PowerSheller)
:p.:hp2.Invoke-History:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Invoke-History [[-Id] <Object>]
    [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. r, ihy
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Id:ehp2.
:pd.Num&ea.ro de la commande (la derni&eg.re par d&ea.faut) (position 0).
:eparml.
:p.:hp7.Description:ehp7.
:p.R&ea.ex&ea.cute une commande de l'historique.
:p.Dans l'interpr&ea.teur &colon. Get-Help Invoke-History -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Invoke-History 3
PS C&colon.\> r
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_GET_HISTORY.Get-History:elink., :link reftype=hd refid=Z_ZSC.Scripts, variables, alias et aide:elink..
:h3 res=2065 id=Z_GET_HOST.Get-Host
:i1.Get-Host
:p.:hp2.Get-Host:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Get-Host [<CommonParameters>]
:exmp.
:p.:hp7.Description:ehp7.
:p.Rend l'objet $Host.
:p.Dans l'interpr&ea.teur &colon. Get-Help Get-Host -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-Host
PS C&colon.\> (Get-Host).Version
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_ZSC.Scripts, variables, alias et aide:elink..
:h3 res=2066 id=Z_GET_CULTURE.Get-Culture
:i1.Get-Culture
:p.:hp2.Get-Culture:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Get-Culture [[-Name] <Object>]
    [-ListAvailable] [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Name:ehp2.
:pd.Nom de la culture (position 0).
:pt.:hp2.-ListAvailable:ehp2.
:pd.Liste les valeurs disponibles (commutateur). Accept&ea., sans effet.
:eparml.
:p.:hp7.Description:ehp7.
:p.Rend la culture (fr-CA).
:p.Dans l'interpr&ea.teur &colon. Get-Help Get-Culture -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-Culture
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_GET_UICULTURE.Get-UICulture:elink., :link reftype=hd refid=Z_ZSC.Scripts, variables, alias et aide:elink..
:h3 res=2067 id=Z_GET_UICULTURE.Get-UICulture
:i1.Get-UICulture
:p.:hp2.Get-UICulture:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Get-UICulture [<CommonParameters>]
:exmp.
:p.:hp7.Description:ehp7.
:p.Rend la culture de l'interface (fr-CA).
:p.Dans l'interpr&ea.teur &colon. Get-Help Get-UICulture -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-UICulture
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_GET_CULTURE.Get-Culture:elink., :link reftype=hd refid=Z_ZSC.Scripts, variables, alias et aide:elink..
:h3 res=2068 id=Z_SET_STRICTMODE.Set-StrictMode
:i1.Set-StrictMode
:p.:hp2.Set-StrictMode:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Set-StrictMode [[-Version] <Object>] [-Off]
    [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Version:ehp2.
:pd.Version (Latest, 1.0, 2.0, 3.0) (position 0). Accept&ea., sans effet.
:pt.:hp2.-Off:ehp2.
:pd.D&ea.sactive le mode strict (commutateur). Accept&ea., sans effet.
:eparml.
:p.:hp7.Description:ehp7.
:p.Mode strict (accept&ea., sans effet).
:p.Accept&ea. et sans effet &colon. le mode strict n'est pas g&ea.r&ea..
:p.Dans l'interpr&ea.teur &colon. Get-Help Set-StrictMode -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Set-StrictMode -Version Latest
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_ZSC.Scripts, variables, alias et aide:elink..
:h3 res=2069 id=Z_GET_EXECUTIONPOLICY.Get-ExecutionPolicy
:i1.Get-ExecutionPolicy
:p.:hp2.Get-ExecutionPolicy:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Get-ExecutionPolicy [-Scope <Object>] [-List]
    [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Scope:ehp2.
:pd.Port&ea.e (Global, Script, Local). Accept&ea., sans effet.
:pt.:hp2.-List:ehp2.
:pd.Liste (commutateur). Accept&ea., sans effet.
:eparml.
:p.:hp7.Description:ehp7.
:p.Strat&ea.gie d'ex&ea.cution (Unrestricted).
:p.Rend toujours Unrestricted.
:p.Dans l'interpr&ea.teur &colon. Get-Help Get-ExecutionPolicy -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-ExecutionPolicy
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_SET_EXECUTIONPOLICY.Set-ExecutionPolicy:elink., :link reftype=hd refid=Z_ZSC.Scripts, variables, alias et aide:elink..
:h3 res=2070 id=Z_SET_EXECUTIONPOLICY.Set-ExecutionPolicy
:i1.Set-ExecutionPolicy
:p.:hp2.Set-ExecutionPolicy:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Set-ExecutionPolicy [[-ExecutionPolicy]
    <Object>] [-Scope <Object>] [-Force]
    [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-ExecutionPolicy:ehp2.
:pd.Unrestricted, RemoteSigned, AllSigned, Restricted, Bypass (position 0). Accept&ea., sans effet.
:pt.:hp2.-Scope:ehp2.
:pd.Port&ea.e (Global, Script, Local). Accept&ea., sans effet.
:pt.:hp2.-Force:ehp2.
:pd.Force l'op&ea.ration (fichiers cach&ea.s ou en lecture seule, remplacement) (commutateur). Accept&ea., sans effet.
:eparml.
:p.:hp7.Description:ehp7.
:p.Strat&ea.gie d'ex&ea.cution (sans effet).
:p.Accept&ea. et sans effet &colon. tous les scripts s'ex&ea.cutent (voir Get-ExecutionPolicy).
:p.Dans l'interpr&ea.teur &colon. Get-Help Set-ExecutionPolicy -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Set-ExecutionPolicy RemoteSigned
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_GET_EXECUTIONPOLICY.Get-ExecutionPolicy:elink., :link reftype=hd refid=Z_ZSC.Scripts, variables, alias et aide:elink..
:h3 res=2071 id=Z_IMPORT_MODULE.Import-Module
:i1.Import-Module
:i1.ipmo (Zero PowerSheller)
:p.:hp2.Import-Module:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Import-Module [[-Name] <Object>] [-Force]
    [-PassThru] [-Global] [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. ipmo
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Name:ehp2.
:pd.Modules (position 0, re&cc.oit tous les arguments restants).
:pt.:hp2.-Force:ehp2.
:pd.Force l'op&ea.ration (fichiers cach&ea.s ou en lecture seule, remplacement) (commutateur).
:pt.:hp2.-PassThru:ehp2.
:pd.Rend aussi l'objet trait&ea. dans le tube (commutateur).
:pt.:hp2.-Global:ehp2.
:pd.Dans la port&ea.e globale (commutateur).
:eparml.
:p.:hp7.Description:ehp7.
:p.Modules (les applets sont int&ea.gr&ea.es).
:p.Les applets sont int&ea.gr&ea.es &colon. un nom de module est accept&ea. sans effet. Si le nom est celui d'un fichier qui existe (script .PS1), le fichier est ex&ea.cut&ea. dans la port&ea.e courante, comme . fichier.
:p.Dans l'interpr&ea.teur &colon. Get-Help Import-Module -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Import-Module C&colon.\SCRIPTS\OUTILS.PS1
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_GET_MODULE.Get-Module:elink., :link reftype=hd refid=Z_ZSC.Scripts, variables, alias et aide:elink..
:h3 res=2072 id=Z_GET_MODULE.Get-Module
:i1.Get-Module
:i1.gmo (Zero PowerSheller)
:p.:hp2.Get-Module:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Get-Module [[-Name] <Object>] [-ListAvailable]
    [-All] [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. gmo
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Name:ehp2.
:pd.Modules (position 0, re&cc.oit tous les arguments restants). Accept&ea., sans effet.
:pt.:hp2.-ListAvailable:ehp2.
:pd.Liste les valeurs disponibles (commutateur). Accept&ea., sans effet.
:pt.:hp2.-All:ehp2.
:pd.Tout (commutateur). Accept&ea., sans effet.
:eparml.
:p.:hp7.Description:ehp7.
:p.Modules charg&ea.s.
:p.Ne rend rien &colon. les applets sont int&ea.gr&ea.es &ag. ZPSHELL.EXE, il n'y a pas de module &ag. charger.
:p.Dans l'interpr&ea.teur &colon. Get-Help Get-Module -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-Module
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_IMPORT_MODULE.Import-Module:elink., :link reftype=hd refid=Z_ZSC.Scripts, variables, alias et aide:elink..
:h3 res=2073 id=Z_UPDATE_HELP.Update-Help
:i1.Update-Help
:p.:hp2.Update-Help:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Update-Help [[-Module] <Object>] [-Force]
    [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Module:ehp2.
:pd.Modules (position 0). Accept&ea., sans effet.
:pt.:hp2.-Force:ehp2.
:pd.Force l'op&ea.ration (fichiers cach&ea.s ou en lecture seule, remplacement) (commutateur). Accept&ea., sans effet.
:eparml.
:p.:hp7.Description:ehp7.
:p.L'aide est int&ea.gr&ea.e (sans effet).
:p.Accept&ea. et sans effet &colon. l'aide des applets est int&ea.gr&ea.e &ag. ZPSHELL.EXE.
:p.Dans l'interpr&ea.teur &colon. Get-Help Update-Help -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Update-Help
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_GET_HELP.Get-Help:elink., :link reftype=hd refid=Z_ZSC.Scripts, variables, alias et aide:elink..
:h3 res=2074 id=Z_GET_VERB.Get-Verb
:i1.Get-Verb
:p.:hp2.Get-Verb:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Get-Verb [[-Verb] <Object>] [-Group <Object>]
    [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Verb:ehp2.
:pd.Verbes (jokers) (position 0, re&cc.oit tous les arguments restants).
:pt.:hp2.-Group:ehp2.
:pd.Groupe de verbes.
:eparml.
:p.:hp7.Description:ehp7.
:p.Verbes approuv&ea.s.
:p.Dans l'interpr&ea.teur &colon. Get-Help Get-Verb -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-Verb
PS C&colon.\> Get-Verb Get*
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_GET_COMMAND.Get-Command:elink., :link reftype=hd refid=Z_ZSC.Scripts, variables, alias et aide:elink..
:h3 res=2075 id=Z_GET_ERROR.Get-Error
:i1.Get-Error
:i1.gerr (Zero PowerSheller)
:p.:hp2.Get-Error:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Get-Error [[-Newest] <Object>] [-InputObject
    <Object>] [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. gerr
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Newest:ehp2.
:pd.Nombre des derni&eg.res erreurs (1 par d&ea.faut) (position 0).
:pt.:hp2.-InputObject:ehp2.
:pd.Objets &ag. traiter (d'habitude re&cc.us du tube).
:eparml.
:p.:hp7.Description:ehp7.
:p.D&ea.tail de la derni&eg.re erreur.
:p.Dans l'interpr&ea.teur &colon. Get-Help Get-Error -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-Error
PS C&colon.\> Get-Error -Newest 3
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_WRITE_ERROR.Write-Error:elink., :link reftype=hd refid=Z_ZSC.Scripts, variables, alias et aide:elink..
:h3 res=2076 id=Z_GET_PSCALLSTACK.Get-PSCallStack
:i1.Get-PSCallStack
:p.:hp2.Get-PSCallStack:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Get-PSCallStack [<CommonParameters>]
:exmp.
:p.:hp7.Description:ehp7.
:p.Pile des appels (partielle).
:p.Rend seulement <ScriptBlock> (pile des appels partielle).
:p.Dans l'interpr&ea.teur &colon. Get-Help Get-PSCallStack -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> function f { Get-PSCallStack }; f
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_ZSC.Scripts, variables, alias et aide:elink..
:h3 res=2077 id=Z_START_TRANSCRIPT.Start-Transcript
:i1.Start-Transcript
:p.:hp2.Start-Transcript:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Start-Transcript [[-Path] <Object>] [-Append]
    [-Force] [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Path:ehp2.
:pd.Fichier de transcription (position 0). Accept&ea., sans effet.
:pt.:hp2.-Append:ehp2.
:pd.Ajoute &ag. la fin du fichier au lieu de le remplacer (commutateur). Accept&ea., sans effet.
:pt.:hp2.-Force:ehp2.
:pd.Force l'op&ea.ration (fichiers cach&ea.s ou en lecture seule, remplacement) (commutateur). Accept&ea., sans effet.
:eparml.
:p.:hp7.Description:ehp7.
:p.Transcription (non prise en charge).
:p.Cette applet n'est pas prise en charge dans OS2-Zero &colon. elle est reconnue (Get-Command, Get-Help) mais r&ea.pond par l'erreur &laquo. L'applet de commande Start-Transcript n'est pas prise en charge par Zero PowerSheller sur OS2-Zero. &raquo.
:p.Dans l'interpr&ea.teur &colon. Get-Help Start-Transcript -Full.
:p.Voir aussi : :link reftype=hd refid=Z_STOP_TRANSCRIPT.Stop-Transcript:elink., :link reftype=hd refid=Z_ZSC.Scripts, variables, alias et aide:elink..
:h3 res=2078 id=Z_STOP_TRANSCRIPT.Stop-Transcript
:i1.Stop-Transcript
:p.:hp2.Stop-Transcript:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Stop-Transcript [<CommonParameters>]
:exmp.
:p.:hp7.Description:ehp7.
:p.Transcription (non prise en charge).
:p.Cette applet n'est pas prise en charge dans OS2-Zero &colon. elle est reconnue (Get-Command, Get-Help) mais r&ea.pond par l'erreur &laquo. L'applet de commande Stop-Transcript n'est pas prise en charge par Zero PowerSheller sur OS2-Zero. &raquo.
:p.Dans l'interpr&ea.teur &colon. Get-Help Stop-Transcript -Full.
:p.Voir aussi : :link reftype=hd refid=Z_START_TRANSCRIPT.Start-Transcript:elink., :link reftype=hd refid=Z_ZSC.Scripts, variables, alias et aide:elink..
:h3 res=2079 id=Z_NEW_GUID.New-Guid
:i1.New-Guid
:p.:hp2.New-Guid:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
New-Guid [<CommonParameters>]
:exmp.
:p.:hp7.Description:ehp7.
:p.Cr&ea.e un identificateur unique (GUID).
:p.Dans l'interpr&ea.teur &colon. Get-Help New-Guid -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> New-Guid
PS C&colon.\> (New-Guid).Guid
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_GET_RANDOM.Get-Random:elink., :link reftype=hd refid=Z_ZSC.Scripts, variables, alias et aide:elink..
:h2 res=2080 id=Z_ZFI.Emplacements, fichiers et contenu
:p.R&ea.pertoire courant, fichiers et r&ea.pertoires (lister, cr&ea.er, copier, d&ea.placer, supprimer), chemins, contenu des fichiers, empreintes, archives ZIP, presse-papiers.
:ul compact.
:li.:link reftype=hd refid=Z_GET_LOCATION.Get-Location:elink. &colon. Rend le r&ea.pertoire courant
:li.:link reftype=hd refid=Z_SET_LOCATION.Set-Location:elink. &colon. Change de r&ea.pertoire courant
:li.:link reftype=hd refid=Z_PUSH_LOCATION.Push-Location:elink. &colon. Empile le r&ea.pertoire courant et change de r&ea.pertoire
:li.:link reftype=hd refid=Z_POP_LOCATION.Pop-Location:elink. &colon. Revient au r&ea.pertoire empil&ea.
:li.:link reftype=hd refid=Z_GET_CHILDITEM.Get-ChildItem:elink. &colon. Liste le contenu d'un r&ea.pertoire
:li.:link reftype=hd refid=Z_GET_ITEM.Get-Item:elink. &colon. Rend un fichier ou un r&ea.pertoire
:li.:link reftype=hd refid=Z_GET_ITEMPROPERTY.Get-ItemProperty:elink. &colon. Rend les propri&ea.t&ea.s d'un &ea.l&ea.ment
:li.:link reftype=hd refid=Z_NEW_ITEM.New-Item:elink. &colon. Cr&ea.e un fichier ou un r&ea.pertoire
:li.:link reftype=hd refid=Z_MKDIR.mkdir:elink. &colon. Cr&ea.e un r&ea.pertoire
:li.:link reftype=hd refid=Z_REMOVE_ITEM.Remove-Item:elink. &colon. Supprime des fichiers ou des r&ea.pertoires
:li.:link reftype=hd refid=Z_COPY_ITEM.Copy-Item:elink. &colon. Copie des fichiers ou des r&ea.pertoires
:li.:link reftype=hd refid=Z_MOVE_ITEM.Move-Item:elink. &colon. D&ea.place des fichiers ou des r&ea.pertoires
:li.:link reftype=hd refid=Z_RENAME_ITEM.Rename-Item:elink. &colon. Renomme un fichier ou un r&ea.pertoire
:li.:link reftype=hd refid=Z_TEST_PATH.Test-Path:elink. &colon. Indique si un chemin existe
:li.:link reftype=hd refid=Z_RESOLVE_PATH.Resolve-Path:elink. &colon. Rend le chemin complet (jokers r&ea.solus)
:li.:link reftype=hd refid=Z_CONVERT_PATH.Convert-Path:elink. &colon. Rend le chemin complet en texte
:li.:link reftype=hd refid=Z_SPLIT_PATH.Split-Path:elink. &colon. D&ea.coupe un chemin
:li.:link reftype=hd refid=Z_JOIN_PATH.Join-Path:elink. &colon. Assemble des chemins
:li.:link reftype=hd refid=Z_GET_CONTENT.Get-Content:elink. &colon. Lit le contenu d'un fichier
:li.:link reftype=hd refid=Z_SET_CONTENT.Set-Content:elink. &colon. &Ea.crit le contenu d'un fichier
:li.:link reftype=hd refid=Z_ADD_CONTENT.Add-Content:elink. &colon. Ajoute &ag. la fin d'un fichier
:li.:link reftype=hd refid=Z_CLEAR_CONTENT.Clear-Content:elink. &colon. Vide un fichier
:li.:link reftype=hd refid=Z_GET_FILEHASH.Get-FileHash:elink. &colon. Calcule l'empreinte d'un fichier (SHA256, SHA1, MD5)
:li.:link reftype=hd refid=Z_COMPRESS_ARCHIVE.Compress-Archive:elink. &colon. Cr&ea.e une archive ZIP
:li.:link reftype=hd refid=Z_EXPAND_ARCHIVE.Expand-Archive:elink. &colon. Extrait une archive ZIP
:li.:link reftype=hd refid=Z_INVOKE_ITEM.Invoke-Item:elink. &colon. Ouvre un fichier avec son programme
:li.:link reftype=hd refid=Z_GET_PSDRIVE.Get-PSDrive:elink. &colon. Liste les lecteurs
:li.:link reftype=hd refid=Z_GET_PSPROVIDER.Get-PSProvider:elink. &colon. Fournisseurs
:li.:link reftype=hd refid=Z_GET_CLIPBOARD.Get-Clipboard:elink. &colon. Lit le presse-papiers
:li.:link reftype=hd refid=Z_SET_CLIPBOARD.Set-Clipboard:elink. &colon. &Ea.crit dans le presse-papiers
:eul.
:h3 res=2081 id=Z_GET_LOCATION.Get-Location
:i1.Get-Location
:i1.gl (Zero PowerSheller)
:i1.pwd (Zero PowerSheller)
:p.:hp2.Get-Location:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Get-Location [-PSProvider <Object>] [-PSDrive
    <Object>] [-Stack] [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. gl, pwd
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-PSProvider:ehp2.
:pd.Fournisseur (FileSystem...).
:pt.:hp2.-PSDrive:ehp2.
:pd.Lecteur.
:pt.:hp2.-Stack:ehp2.
:pd.Affiche la pile de Push-Location (commutateur). Accept&ea., sans effet.
:eparml.
:p.:hp7.Description:ehp7.
:p.Rend le r&ea.pertoire courant.
:p.Dans l'interpr&ea.teur &colon. Get-Help Get-Location -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-Location
PS C&colon.\> pwd
PS C&colon.\> $ici = (Get-Location).Path
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_SET_LOCATION.Set-Location:elink., :link reftype=hd refid=Z_PUSH_LOCATION.Push-Location:elink., :link reftype=hd refid=Z_ZFI.Emplacements, fichiers et contenu:elink..
:h3 res=2082 id=Z_SET_LOCATION.Set-Location
:i1.Set-Location
:i1.cd (Zero PowerSheller)
:i1.chdir (Zero PowerSheller)
:i1.sl (Zero PowerSheller)
:p.:hp2.Set-Location:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Set-Location [[-Path] <Object>] [-LiteralPath
    <Object>] [-PassThru] [-StackName
    <Object>] [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. cd, chdir, sl
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Path:ehp2.
:pd.Nouveau r&ea.pertoire courant (.., \, C&colon., ~) (position 0).
:pt.:hp2.-LiteralPath:ehp2.
:pd.Chemin pris tel quel, sans jokers.
:pt.:hp2.-PassThru:ehp2.
:pd.Rend aussi l'objet trait&ea. dans le tube (commutateur).
:pt.:hp2.-StackName:ehp2.
:pd.Nom de la pile d'emplacements. Accept&ea., sans effet.
:eparml.
:p.:hp7.Description:ehp7.
:p.Change de r&ea.pertoire courant.
:p.Dans l'interpr&ea.teur &colon. Get-Help Set-Location -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Set-Location C&colon.\PASCAL
PS C&colon.\> cd ..
PS C&colon.\> cd \
PS C&colon.\> sl D&colon.
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_GET_LOCATION.Get-Location:elink., :link reftype=hd refid=Z_PUSH_LOCATION.Push-Location:elink., :link reftype=hd refid=Z_POP_LOCATION.Pop-Location:elink., :link reftype=hd refid=Z_ZFI.Emplacements, fichiers et contenu:elink..
:h3 res=2083 id=Z_PUSH_LOCATION.Push-Location
:i1.Push-Location
:i1.pushd (Zero PowerSheller)
:p.:hp2.Push-Location:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Push-Location [[-Path] <Object>] [-LiteralPath
    <Object>] [-PassThru] [-StackName
    <Object>] [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. pushd
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Path:ehp2.
:pd.Nouveau r&ea.pertoire courant (position 0).
:pt.:hp2.-LiteralPath:ehp2.
:pd.Chemin pris tel quel, sans jokers.
:pt.:hp2.-PassThru:ehp2.
:pd.Rend aussi l'objet trait&ea. dans le tube (commutateur).
:pt.:hp2.-StackName:ehp2.
:pd.Nom de la pile d'emplacements. Accept&ea., sans effet.
:eparml.
:p.:hp7.Description:ehp7.
:p.Empile le r&ea.pertoire courant et change de r&ea.pertoire.
:p.Dans l'interpr&ea.teur &colon. Get-Help Push-Location -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Push-Location C&colon.\MATH
PS C&colon.\> pushd C&colon.\MATH
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_POP_LOCATION.Pop-Location:elink., :link reftype=hd refid=Z_SET_LOCATION.Set-Location:elink., :link reftype=hd refid=Z_ZFI.Emplacements, fichiers et contenu:elink..
:h3 res=2084 id=Z_POP_LOCATION.Pop-Location
:i1.Pop-Location
:i1.popd (Zero PowerSheller)
:p.:hp2.Pop-Location:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Pop-Location [-PassThru] [-StackName <Object>]
    [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. popd
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-PassThru:ehp2.
:pd.Rend aussi l'objet trait&ea. dans le tube (commutateur).
:pt.:hp2.-StackName:ehp2.
:pd.Nom de la pile d'emplacements. Accept&ea., sans effet.
:eparml.
:p.:hp7.Description:ehp7.
:p.Revient au r&ea.pertoire empil&ea..
:p.Dans l'interpr&ea.teur &colon. Get-Help Pop-Location -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Pop-Location
PS C&colon.\> popd
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_PUSH_LOCATION.Push-Location:elink., :link reftype=hd refid=Z_ZFI.Emplacements, fichiers et contenu:elink..
:h3 res=2085 id=Z_GET_CHILDITEM.Get-ChildItem
:i1.Get-ChildItem
:i1.dir (Zero PowerSheller)
:i1.gci (Zero PowerSheller)
:i1.ls (Zero PowerSheller)
:p.:hp2.Get-ChildItem:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Get-ChildItem [[-Path] <Object>] [[-Filter]
    <Object>] [-LiteralPath <Object>]
    [-Include <Object>] [-Exclude <Object>]
    [-Recurse] [-Depth <Object>] [-Force]
    [-Name] [-Directory] [-File] [-Hidden]
    [-Attributes <Object>] [-FollowSymlink]
    [-ReadOnly] [-System] [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. dir, gci, ls
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Path:ehp2.
:pd.R&ea.pertoire (ou motif) &ag. lister ; le r&ea.pertoire courant par d&ea.faut (alias -PSPath ; position 0).
:pt.:hp2.-Filter:ehp2.
:pd.Motif des noms (*.EXE) (position 1).
:pt.:hp2.-LiteralPath:ehp2.
:pd.Chemin pris tel quel, sans jokers (alias -LP).
:pt.:hp2.-Include:ehp2.
:pd.Motifs des noms &ag. garder.
:pt.:hp2.-Exclude:ehp2.
:pd.Motifs des noms &ag. &ea.carter.
:pt.:hp2.-Recurse:ehp2.
:pd.Parcourt aussi les sous-r&ea.pertoires (alias -s ; commutateur).
:pt.:hp2.-Depth:ehp2.
:pd.Profondeur maximale avec -Recurse.
:pt.:hp2.-Force:ehp2.
:pd.Montre aussi les fichiers cach&ea.s et syst&eg.me (commutateur).
:pt.:hp2.-Name:ehp2.
:pd.Rend seulement les noms (commutateur).
:pt.:hp2.-Directory:ehp2.
:pd.Seulement les r&ea.pertoires (alias -ad, -d ; commutateur).
:pt.:hp2.-File:ehp2.
:pd.Seulement les fichiers (alias -af ; commutateur).
:pt.:hp2.-Hidden:ehp2.
:pd.Seulement les fichiers cach&ea.s (alias -h ; commutateur).
:pt.:hp2.-Attributes:ehp2.
:pd.Attributs (Directory, Hidden, ReadOnly, System, Archive).
:pt.:hp2.-FollowSymlink:ehp2.
:pd.Suit les liens (commutateur). Accept&ea., sans effet.
:pt.:hp2.-ReadOnly:ehp2.
:pd.Seulement les fichiers en lecture seule (commutateur).
:pt.:hp2.-System:ehp2.
:pd.Seulement les fichiers syst&eg.me (commutateur).
:eparml.
:p.:hp7.Description:ehp7.
:p.Liste le contenu d'un r&ea.pertoire.
:p.Les objets rendus ont les propri&ea.t&ea.s Name, FullName, Length, Extension, LastWriteTime, Attributes, Mode, PSIsContainer, Directory...
:p.Dans l'interpr&ea.teur &colon. Get-Help Get-ChildItem -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-ChildItem C&colon.\ -Filter *.EXE
PS C&colon.\> dir -Recurse -Include *.PS1 |
>> Select-Object FullName, Length
PS C&colon.\> Get-ChildItem |
>> Where-Object Length -gt 100000 |
>> Sort-Object Length -Descending |
>> Format-Table Name, Length
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_GET_ITEM.Get-Item:elink., :link reftype=hd refid=Z_WHERE_OBJECT.Where-Object:elink., :link reftype=hd refid=Z_SORT_OBJECT.Sort-Object:elink., :link reftype=hd refid=Z_ZFI.Emplacements, fichiers et contenu:elink..
:h3 res=2086 id=Z_GET_ITEM.Get-Item
:i1.Get-Item
:i1.gi (Zero PowerSheller)
:p.:hp2.Get-Item:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Get-Item [[-Path] <Object>] [-LiteralPath
    <Object>] [-Force] [-Filter <Object>]
    [-Include <Object>] [-Exclude <Object>]
    [-Stream <Object>] [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. gi
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Path:ehp2.
:pd.Fichiers ou r&ea.pertoires (alias -PSPath ; position 0, re&cc.oit tous les arguments restants).
:pt.:hp2.-LiteralPath:ehp2.
:pd.Chemin pris tel quel, sans jokers (alias -LP).
:pt.:hp2.-Force:ehp2.
:pd.Force l'op&ea.ration (fichiers cach&ea.s ou en lecture seule, remplacement) (commutateur).
:pt.:hp2.-Filter:ehp2.
:pd.Motif de nom (*.TXT).
:pt.:hp2.-Include:ehp2.
:pd.Motifs des noms &ag. garder.
:pt.:hp2.-Exclude:ehp2.
:pd.Motifs des noms &ag. &ea.carter.
:pt.:hp2.-Stream:ehp2.
:pd.Flux de donn&ea.es.
:eparml.
:p.:hp7.Description:ehp7.
:p.Rend un fichier ou un r&ea.pertoire.
:p.Dans l'interpr&ea.teur &colon. Get-Help Get-Item -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-Item C&colon.\CONFIG.SYS
PS C&colon.\> (Get-Item C&colon.\BASH.EXE).Length
PS C&colon.\> gi C&colon.\PASCAL | Format-List
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_GET_CHILDITEM.Get-ChildItem:elink., :link reftype=hd refid=Z_GET_ITEMPROPERTY.Get-ItemProperty:elink., :link reftype=hd refid=Z_ZFI.Emplacements, fichiers et contenu:elink..
:h3 res=2087 id=Z_GET_ITEMPROPERTY.Get-ItemProperty
:i1.Get-ItemProperty
:i1.gp (Zero PowerSheller)
:p.:hp2.Get-ItemProperty:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Get-ItemProperty [[-Path] <Object>] [[-Name]
    <Object>] [-LiteralPath <Object>]
    [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. gp
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Path:ehp2.
:pd.Chemin du fichier ou du r&ea.pertoire ; les jokers * et ? sont accept&ea.s (alias -PSPath ; position 0).
:pt.:hp2.-Name:ehp2.
:pd.Propri&ea.t&ea. rendue (position 1).
:pt.:hp2.-LiteralPath:ehp2.
:pd.Chemin pris tel quel, sans jokers.
:eparml.
:p.:hp7.Description:ehp7.
:p.Rend les propri&ea.t&ea.s d'un &ea.l&ea.ment.
:p.Dans l'interpr&ea.teur &colon. Get-Help Get-ItemProperty -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-ItemProperty C&colon.\CONFIG.SYS
PS C&colon.\> Get-ItemProperty C&colon.\CONFIG.SYS Length
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_GET_ITEM.Get-Item:elink., :link reftype=hd refid=Z_ZFI.Emplacements, fichiers et contenu:elink..
:h3 res=2088 id=Z_NEW_ITEM.New-Item
:i1.New-Item
:i1.ni (Zero PowerSheller)
:p.:hp2.New-Item:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
New-Item [[-Path] <Object>] [-Name <Object>]
    [-ItemType <Object>] [-Value <Object>]
    [-Force] [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. ni
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Path:ehp2.
:pd.Chemin de l'&ea.l&ea.ment cr&ea.&ea. (position 0, re&cc.oit tous les arguments restants).
:pt.:hp2.-Name:ehp2.
:pd.Nom de l'&ea.l&ea.ment (dans -Path).
:pt.:hp2.-ItemType:ehp2.
:pd.File ou Directory (alias -Type).
:pt.:hp2.-Value:ehp2.
:pd.Contenu du fichier cr&ea.&ea..
:pt.:hp2.-Force:ehp2.
:pd.Cr&ea.e aussi les r&ea.pertoires parents, remplace un fichier existant (commutateur).
:eparml.
:p.:hp7.Description:ehp7.
:p.Cr&ea.e un fichier ou un r&ea.pertoire.
:p.Dans l'interpr&ea.teur &colon. Get-Help New-Item -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> New-Item C&colon.\TEMP\NOTES.TXT
PS C&colon.\> New-Item C&colon.\PROJET -ItemType Directory
PS C&colon.\> New-Item A.TXT -Value "Bonjour" -Force
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_MKDIR.mkdir:elink., :link reftype=hd refid=Z_REMOVE_ITEM.Remove-Item:elink., :link reftype=hd refid=Z_SET_CONTENT.Set-Content:elink., :link reftype=hd refid=Z_ZFI.Emplacements, fichiers et contenu:elink..
:h3 res=2089 id=Z_MKDIR.mkdir
:i1.mkdir
:i1.md (Zero PowerSheller)
:p.:hp2.mkdir:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
mkdir [[-Path] <Object>] [-Name <Object>]
    [-Force] [-Value <Object>]
    [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. md
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Path:ehp2.
:pd.R&ea.pertoires &ag. cr&ea.er (position 0, re&cc.oit tous les arguments restants).
:pt.:hp2.-Name:ehp2.
:pd.Nom du r&ea.pertoire (dans -Path).
:pt.:hp2.-Force:ehp2.
:pd.Sans erreur si le r&ea.pertoire existe (commutateur).
:pt.:hp2.-Value:ehp2.
:pd.Ignor&ea..
:eparml.
:p.:hp7.Description:ehp7.
:p.Cr&ea.e un r&ea.pertoire.
:p.mkdir (alias md) cr&ea.e aussi les r&ea.pertoires interm&ea.diaires manquants.
:p.Dans l'interpr&ea.teur &colon. Get-Help mkdir -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> mkdir C&colon.\PROJET
PS C&colon.\> md C&colon.\PROJET\SRC
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_NEW_ITEM.New-Item:elink., :link reftype=hd refid=Z_REMOVE_ITEM.Remove-Item:elink., :link reftype=hd refid=Z_ZFI.Emplacements, fichiers et contenu:elink..
:h3 res=2090 id=Z_REMOVE_ITEM.Remove-Item
:i1.Remove-Item
:i1.del (Zero PowerSheller)
:i1.erase (Zero PowerSheller)
:i1.rd (Zero PowerSheller)
:i1.ri (Zero PowerSheller)
:i1.rm (Zero PowerSheller)
:i1.rmdir (Zero PowerSheller)
:p.:hp2.Remove-Item:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Remove-Item [[-Path] <Object>] [-LiteralPath
    <Object>] [-Recurse] [-Force] [-Include
    <Object>] [-Exclude <Object>] [-Filter
    <Object>] [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. del, erase, rd, ri, rm, rmdir
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Path:ehp2.
:pd.Fichiers ou r&ea.pertoires &ag. supprimer (position 0, re&cc.oit tous les arguments restants).
:pt.:hp2.-LiteralPath:ehp2.
:pd.Chemin pris tel quel, sans jokers (alias -LP).
:pt.:hp2.-Recurse:ehp2.
:pd.Parcourt aussi les sous-r&ea.pertoires (alias -r ; commutateur).
:pt.:hp2.-Force:ehp2.
:pd.Force l'op&ea.ration (fichiers cach&ea.s ou en lecture seule, remplacement) (commutateur).
:pt.:hp2.-Include:ehp2.
:pd.Motifs des noms &ag. garder.
:pt.:hp2.-Exclude:ehp2.
:pd.Motifs des noms &ag. &ea.carter.
:pt.:hp2.-Filter:ehp2.
:pd.Motif de nom (*.TXT).
:eparml.
:p.:hp7.Description:ehp7.
:p.Supprime des fichiers ou des r&ea.pertoires.
:p.Dans l'interpr&ea.teur &colon. Get-Help Remove-Item -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Remove-Item A.TXT
PS C&colon.\> Remove-Item C&colon.\TEMP\* -Recurse
PS C&colon.\> del *.BAK -WhatIf
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_NEW_ITEM.New-Item:elink., :link reftype=hd refid=Z_COPY_ITEM.Copy-Item:elink., :link reftype=hd refid=Z_MOVE_ITEM.Move-Item:elink., :link reftype=hd refid=Z_ZFI.Emplacements, fichiers et contenu:elink..
:h3 res=2091 id=Z_COPY_ITEM.Copy-Item
:i1.Copy-Item
:i1.copy (Zero PowerSheller)
:i1.cp (Zero PowerSheller)
:i1.cpi (Zero PowerSheller)
:p.:hp2.Copy-Item:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Copy-Item [[-Path] <Object>] [[-Destination]
    <Object>] [-LiteralPath <Object>]
    [-Recurse] [-Force] [-PassThru] [-Filter
    <Object>] [-Include <Object>] [-Exclude
    <Object>] [-Container]
    [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. copy, cp, cpi
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Path:ehp2.
:pd.Fichiers ou r&ea.pertoires &ag. copier (position 0).
:pt.:hp2.-Destination:ehp2.
:pd.Chemin de destination (position 1).
:pt.:hp2.-LiteralPath:ehp2.
:pd.Chemin pris tel quel, sans jokers (alias -LP).
:pt.:hp2.-Recurse:ehp2.
:pd.Copie aussi le contenu des r&ea.pertoires (commutateur).
:pt.:hp2.-Force:ehp2.
:pd.Force l'op&ea.ration (fichiers cach&ea.s ou en lecture seule, remplacement) (commutateur).
:pt.:hp2.-PassThru:ehp2.
:pd.Rend aussi l'objet trait&ea. dans le tube (commutateur).
:pt.:hp2.-Filter:ehp2.
:pd.Motif de nom (*.TXT).
:pt.:hp2.-Include:ehp2.
:pd.Motifs des noms &ag. garder.
:pt.:hp2.-Exclude:ehp2.
:pd.Motifs des noms &ag. &ea.carter.
:pt.:hp2.-Container:ehp2.
:pd.Garde la structure des r&ea.pertoires (commutateur).
:eparml.
:p.:hp7.Description:ehp7.
:p.Copie des fichiers ou des r&ea.pertoires.
:p.Dans l'interpr&ea.teur &colon. Get-Help Copy-Item -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Copy-Item A.TXT B.TXT
PS C&colon.\> Copy-Item C&colon.\PROJET D&colon.\SAUVE -Recurse
PS C&colon.\> copy *.PS1 C&colon.\SCRIPTS
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_MOVE_ITEM.Move-Item:elink., :link reftype=hd refid=Z_REMOVE_ITEM.Remove-Item:elink., :link reftype=hd refid=Z_ZFI.Emplacements, fichiers et contenu:elink..
:h3 res=2092 id=Z_MOVE_ITEM.Move-Item
:i1.Move-Item
:i1.mi (Zero PowerSheller)
:i1.move (Zero PowerSheller)
:i1.mv (Zero PowerSheller)
:p.:hp2.Move-Item:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Move-Item [[-Path] <Object>] [[-Destination]
    <Object>] [-LiteralPath <Object>] [-Force]
    [-PassThru] [-Filter <Object>] [-Include
    <Object>] [-Exclude <Object>]
    [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. mi, move, mv
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Path:ehp2.
:pd.Fichiers ou r&ea.pertoires &ag. d&ea.placer (position 0).
:pt.:hp2.-Destination:ehp2.
:pd.Chemin de destination (position 1).
:pt.:hp2.-LiteralPath:ehp2.
:pd.Chemin pris tel quel, sans jokers (alias -LP).
:pt.:hp2.-Force:ehp2.
:pd.Force l'op&ea.ration (fichiers cach&ea.s ou en lecture seule, remplacement) (commutateur).
:pt.:hp2.-PassThru:ehp2.
:pd.Rend aussi l'objet trait&ea. dans le tube (commutateur).
:pt.:hp2.-Filter:ehp2.
:pd.Motif de nom (*.TXT).
:pt.:hp2.-Include:ehp2.
:pd.Motifs des noms &ag. garder.
:pt.:hp2.-Exclude:ehp2.
:pd.Motifs des noms &ag. &ea.carter.
:eparml.
:p.:hp7.Description:ehp7.
:p.D&ea.place des fichiers ou des r&ea.pertoires.
:p.Dans l'interpr&ea.teur &colon. Get-Help Move-Item -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Move-Item A.TXT C&colon.\DOCS
PS C&colon.\> mv *.LOG C&colon.\JOURNAUX
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_COPY_ITEM.Copy-Item:elink., :link reftype=hd refid=Z_RENAME_ITEM.Rename-Item:elink., :link reftype=hd refid=Z_ZFI.Emplacements, fichiers et contenu:elink..
:h3 res=2093 id=Z_RENAME_ITEM.Rename-Item
:i1.Rename-Item
:i1.ren (Zero PowerSheller)
:i1.rni (Zero PowerSheller)
:i1.rnp (Zero PowerSheller)
:p.:hp2.Rename-Item:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Rename-Item [[-Path] <Object>] [[-NewName]
    <Object>] [-LiteralPath <Object>] [-Force]
    [-PassThru] [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. ren, rni, rnp
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Path:ehp2.
:pd.&Ea.l&ea.ment &ag. renommer (position 0).
:pt.:hp2.-NewName:ehp2.
:pd.Nouveau nom (position 1).
:pt.:hp2.-LiteralPath:ehp2.
:pd.Chemin pris tel quel, sans jokers.
:pt.:hp2.-Force:ehp2.
:pd.Force l'op&ea.ration (fichiers cach&ea.s ou en lecture seule, remplacement) (commutateur).
:pt.:hp2.-PassThru:ehp2.
:pd.Rend aussi l'objet trait&ea. dans le tube (commutateur).
:eparml.
:p.:hp7.Description:ehp7.
:p.Renomme un fichier ou un r&ea.pertoire.
:p.Dans l'interpr&ea.teur &colon. Get-Help Rename-Item -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Rename-Item NOTES.TXT NOTES.BAK
PS C&colon.\> Get-ChildItem *.TXT |
>> Rename-Item -NewName { $_.Name -replace ".TXT", ".BAK" }
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_MOVE_ITEM.Move-Item:elink., :link reftype=hd refid=Z_ZFI.Emplacements, fichiers et contenu:elink..
:h3 res=2094 id=Z_TEST_PATH.Test-Path
:i1.Test-Path
:p.:hp2.Test-Path:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Test-Path [[-Path] <Object>] [-LiteralPath
    <Object>] [-PathType <Object>] [-IsValid]
    [-Filter <Object>] [-Include <Object>]
    [-Exclude <Object>] [-OlderThan <Object>]
    [-NewerThan <Object>] [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Path:ehp2.
:pd.Chemins &ag. v&ea.rifier (position 0, re&cc.oit tous les arguments restants).
:pt.:hp2.-LiteralPath:ehp2.
:pd.Chemin pris tel quel, sans jokers (alias -LP).
:pt.:hp2.-PathType:ehp2.
:pd.Any, Leaf (fichier) ou Container (r&ea.pertoire) (alias -Type).
:pt.:hp2.-IsValid:ehp2.
:pd.V&ea.rifie seulement la syntaxe du chemin (commutateur).
:pt.:hp2.-Filter:ehp2.
:pd.Motif de nom (*.TXT).
:pt.:hp2.-Include:ehp2.
:pd.Motifs des noms &ag. garder.
:pt.:hp2.-Exclude:ehp2.
:pd.Motifs des noms &ag. &ea.carter.
:pt.:hp2.-OlderThan:ehp2.
:pd.Plus ancien que cette date. Accept&ea., sans effet.
:pt.:hp2.-NewerThan:ehp2.
:pd.Plus r&ea.cent que cette date. Accept&ea., sans effet.
:eparml.
:p.:hp7.Description:ehp7.
:p.Indique si un chemin existe.
:p.Dans l'interpr&ea.teur &colon. Get-Help Test-Path -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Test-Path C&colon.\CONFIG.SYS
PS C&colon.\> Test-Path C&colon.\PASCAL -PathType Container
PS C&colon.\> if (-not (Test-Path C&colon.\TEMP)) { mkdir C&colon.\TEMP }
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_RESOLVE_PATH.Resolve-Path:elink., :link reftype=hd refid=Z_GET_ITEM.Get-Item:elink., :link reftype=hd refid=Z_ZFI.Emplacements, fichiers et contenu:elink..
:h3 res=2095 id=Z_RESOLVE_PATH.Resolve-Path
:i1.Resolve-Path
:i1.rvpa (Zero PowerSheller)
:p.:hp2.Resolve-Path:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Resolve-Path [[-Path] <Object>] [-LiteralPath
    <Object>] [-Relative] [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. rvpa
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Path:ehp2.
:pd.Chemin du fichier ou du r&ea.pertoire ; les jokers * et ? sont accept&ea.s (position 0, re&cc.oit tous les arguments restants).
:pt.:hp2.-LiteralPath:ehp2.
:pd.Chemin pris tel quel, sans jokers.
:pt.:hp2.-Relative:ehp2.
:pd.Chemin relatif au r&ea.pertoire courant (commutateur).
:eparml.
:p.:hp7.Description:ehp7.
:p.Rend le chemin complet (jokers r&ea.solus).
:p.Dans l'interpr&ea.teur &colon. Get-Help Resolve-Path -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Resolve-Path *.PS1
PS C&colon.\> Resolve-Path ..\NOTES.TXT -Relative
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_CONVERT_PATH.Convert-Path:elink., :link reftype=hd refid=Z_TEST_PATH.Test-Path:elink., :link reftype=hd refid=Z_ZFI.Emplacements, fichiers et contenu:elink..
:h3 res=2096 id=Z_CONVERT_PATH.Convert-Path
:i1.Convert-Path
:i1.cvpa (Zero PowerSheller)
:p.:hp2.Convert-Path:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Convert-Path [[-Path] <Object>] [-LiteralPath
    <Object>] [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. cvpa
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Path:ehp2.
:pd.Chemin du fichier ou du r&ea.pertoire ; les jokers * et ? sont accept&ea.s (position 0, re&cc.oit tous les arguments restants).
:pt.:hp2.-LiteralPath:ehp2.
:pd.Chemin pris tel quel, sans jokers.
:eparml.
:p.:hp7.Description:ehp7.
:p.Rend le chemin complet en texte.
:p.Dans l'interpr&ea.teur &colon. Get-Help Convert-Path -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Convert-Path .
PS C&colon.\> Convert-Path ~
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_RESOLVE_PATH.Resolve-Path:elink., :link reftype=hd refid=Z_ZFI.Emplacements, fichiers et contenu:elink..
:h3 res=2097 id=Z_SPLIT_PATH.Split-Path
:i1.Split-Path
:p.:hp2.Split-Path:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Split-Path [[-Path] <Object>] [-Leaf]
    [-Parent] [-Qualifier] [-NoQualifier]
    [-IsAbsolute] [-Extension] [-LeafBase]
    [-Resolve] [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Path:ehp2.
:pd.Chemin du fichier ou du r&ea.pertoire ; les jokers * et ? sont accept&ea.s (position 0, re&cc.oit tous les arguments restants).
:pt.:hp2.-Leaf:ehp2.
:pd.Dernier &ea.l&ea.ment (nom du fichier) (commutateur).
:pt.:hp2.-Parent:ehp2.
:pd.R&ea.pertoire parent (par d&ea.faut) (commutateur).
:pt.:hp2.-Qualifier:ehp2.
:pd.Unit&ea. (C&colon.) (commutateur).
:pt.:hp2.-NoQualifier:ehp2.
:pd.Chemin sans l'unit&ea. (commutateur).
:pt.:hp2.-IsAbsolute:ehp2.
:pd.Rend $true si le chemin est absolu (commutateur).
:pt.:hp2.-Extension:ehp2.
:pd.Extension (commutateur).
:pt.:hp2.-LeafBase:ehp2.
:pd.Nom sans l'extension (commutateur).
:pt.:hp2.-Resolve:ehp2.
:pd.R&ea.sout le chemin obtenu (jokers) (commutateur).
:eparml.
:p.:hp7.Description:ehp7.
:p.D&ea.coupe un chemin.
:p.Dans l'interpr&ea.teur &colon. Get-Help Split-Path -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Split-Path C&colon.\PASCAL\BONJOUR.PAS
PS C&colon.\> Split-Path C&colon.\PASCAL\BONJOUR.PAS -Leaf
PS C&colon.\> Split-Path C&colon.\NOTES.TXT -Extension
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_JOIN_PATH.Join-Path:elink., :link reftype=hd refid=Z_ZFI.Emplacements, fichiers et contenu:elink..
:h3 res=2098 id=Z_JOIN_PATH.Join-Path
:i1.Join-Path
:p.:hp2.Join-Path:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Join-Path [[-Path] <Object>] [[-ChildPath]
    <Object>] [[-AdditionalChildPath]
    <Object>] [-Resolve] [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Path:ehp2.
:pd.Chemin du fichier ou du r&ea.pertoire ; les jokers * et ? sont accept&ea.s (position 0).
:pt.:hp2.-ChildPath:ehp2.
:pd.Chemin &ag. ajouter (position 1).
:pt.:hp2.-AdditionalChildPath:ehp2.
:pd.Autres &ea.l&ea.ments &ag. ajouter (position 2, re&cc.oit tous les arguments restants).
:pt.:hp2.-Resolve:ehp2.
:pd.R&ea.sout le chemin obtenu (jokers) (commutateur).
:eparml.
:p.:hp7.Description:ehp7.
:p.Assemble des chemins.
:p.Dans l'interpr&ea.teur &colon. Get-Help Join-Path -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Join-Path C&colon.\PASCAL EXEMPLES
PS C&colon.\> Join-Path C&colon.\ PASCAL EXEMPLES BONJOUR.PAS
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_SPLIT_PATH.Split-Path:elink., :link reftype=hd refid=Z_ZFI.Emplacements, fichiers et contenu:elink..
:h3 res=2099 id=Z_GET_CONTENT.Get-Content
:i1.Get-Content
:i1.cat (Zero PowerSheller)
:i1.gc (Zero PowerSheller)
:i1.type (Zero PowerSheller)
:p.:hp2.Get-Content:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Get-Content [[-Path] <Object>] [-LiteralPath
    <Object>] [-TotalCount <Object>] [-Tail
    <Object>] [-Raw] [-Encoding <Object>]
    [-Delimiter <Object>] [-ReadCount
    <Object>] [-Wait] [-AsByteStream] [-Filter
    <Object>] [-Include <Object>] [-Exclude
    <Object>] [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. cat, gc, type
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Path:ehp2.
:pd.Fichiers &ag. lire (alias -PSPath ; position 0, re&cc.oit tous les arguments restants).
:pt.:hp2.-LiteralPath:ehp2.
:pd.Chemin pris tel quel, sans jokers (alias -LP).
:pt.:hp2.-TotalCount:ehp2.
:pd.Les n premi&eg.res lignes (alias -First, -Head).
:pt.:hp2.-Tail:ehp2.
:pd.Les n derni&eg.res lignes (alias -Last).
:pt.:hp2.-Raw:ehp2.
:pd.Texte entier en une seule cha&ic.ne (commutateur).
:pt.:hp2.-Encoding:ehp2.
:pd.Encodage du texte (ASCII, UTF8, OEM...).
:pt.:hp2.-Delimiter:ehp2.
:pd.S&ea.parateur des morceaux au lieu de la fin de ligne.
:pt.:hp2.-ReadCount:ehp2.
:pd.Lignes envoy&ea.es ensemble dans le tube.
:pt.:hp2.-Wait:ehp2.
:pd.Attend les lignes ajout&ea.es (commutateur).
:pt.:hp2.-AsByteStream:ehp2.
:pd.Octets au lieu de lignes (commutateur).
:pt.:hp2.-Filter:ehp2.
:pd.Motif de nom (*.TXT).
:pt.:hp2.-Include:ehp2.
:pd.Motifs des noms &ag. garder.
:pt.:hp2.-Exclude:ehp2.
:pd.Motifs des noms &ag. &ea.carter.
:eparml.
:p.:hp7.Description:ehp7.
:p.Lit le contenu d'un fichier.
:p.Dans l'interpr&ea.teur &colon. Get-Help Get-Content -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-Content C&colon.\CONFIG.SYS
PS C&colon.\> Get-Content C&colon.\CONFIG.SYS -TotalCount 5
PS C&colon.\> gc journal.txt -Tail 10
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_SET_CONTENT.Set-Content:elink., :link reftype=hd refid=Z_ADD_CONTENT.Add-Content:elink., :link reftype=hd refid=Z_SELECT_STRING.Select-String:elink., :link reftype=hd refid=Z_ZFI.Emplacements, fichiers et contenu:elink..
:h3 res=2100 id=Z_SET_CONTENT.Set-Content
:i1.Set-Content
:i1.sc (Zero PowerSheller)
:p.:hp2.Set-Content:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Set-Content [[-Path] <Object>] [[-Value]
    <Object>] [-LiteralPath <Object>]
    [-Encoding <Object>] [-NoNewline] [-Force]
    [-PassThru] [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. sc
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Path:ehp2.
:pd.Fichier &ea.crit (position 0).
:pt.:hp2.-Value:ehp2.
:pd.Texte ou objets &ea.crits (position 1).
:pt.:hp2.-LiteralPath:ehp2.
:pd.Chemin pris tel quel, sans jokers.
:pt.:hp2.-Encoding:ehp2.
:pd.Encodage du texte (ASCII, UTF8, OEM...).
:pt.:hp2.-NoNewline:ehp2.
:pd.Sans fin de ligne (commutateur).
:pt.:hp2.-Force:ehp2.
:pd.Force l'op&ea.ration (fichiers cach&ea.s ou en lecture seule, remplacement) (commutateur).
:pt.:hp2.-PassThru:ehp2.
:pd.Rend aussi l'objet trait&ea. dans le tube (commutateur).
:eparml.
:p.:hp7.Description:ehp7.
:p.&Ea.crit le contenu d'un fichier.
:p.Dans l'interpr&ea.teur &colon. Get-Help Set-Content -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Set-Content NOTES.TXT "Premi&eg.re ligne"
PS C&colon.\> Get-Process | Out-String |
>> Set-Content P.TXT
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_ADD_CONTENT.Add-Content:elink., :link reftype=hd refid=Z_GET_CONTENT.Get-Content:elink., :link reftype=hd refid=Z_OUT_FILE.Out-File:elink., :link reftype=hd refid=Z_ZFI.Emplacements, fichiers et contenu:elink..
:h3 res=2101 id=Z_ADD_CONTENT.Add-Content
:i1.Add-Content
:i1.ac (Zero PowerSheller)
:p.:hp2.Add-Content:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Add-Content [[-Path] <Object>] [[-Value]
    <Object>] [-LiteralPath <Object>]
    [-Encoding <Object>] [-NoNewline] [-Force]
    [-PassThru] [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. ac
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Path:ehp2.
:pd.Fichier compl&ea.t&ea. (position 0).
:pt.:hp2.-Value:ehp2.
:pd.Texte ou objets ajout&ea.s (position 1).
:pt.:hp2.-LiteralPath:ehp2.
:pd.Chemin pris tel quel, sans jokers.
:pt.:hp2.-Encoding:ehp2.
:pd.Encodage du texte (ASCII, UTF8, OEM...).
:pt.:hp2.-NoNewline:ehp2.
:pd.Sans fin de ligne (commutateur).
:pt.:hp2.-Force:ehp2.
:pd.Force l'op&ea.ration (fichiers cach&ea.s ou en lecture seule, remplacement) (commutateur).
:pt.:hp2.-PassThru:ehp2.
:pd.Rend aussi l'objet trait&ea. dans le tube (commutateur).
:eparml.
:p.:hp7.Description:ehp7.
:p.Ajoute &ag. la fin d'un fichier.
:p.Dans l'interpr&ea.teur &colon. Get-Help Add-Content -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Add-Content JOURNAL.TXT "$(Get-Date) &colon. d&ea.but"
PS C&colon.\> ac NOTES.TXT "ligne ajout&ea.e"
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_SET_CONTENT.Set-Content:elink., :link reftype=hd refid=Z_GET_CONTENT.Get-Content:elink., :link reftype=hd refid=Z_ZFI.Emplacements, fichiers et contenu:elink..
:h3 res=2102 id=Z_CLEAR_CONTENT.Clear-Content
:i1.Clear-Content
:i1.clc (Zero PowerSheller)
:p.:hp2.Clear-Content:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Clear-Content [[-Path] <Object>] [-LiteralPath
    <Object>] [-Force] [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. clc
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Path:ehp2.
:pd.Fichiers vid&ea.s (position 0, re&cc.oit tous les arguments restants).
:pt.:hp2.-LiteralPath:ehp2.
:pd.Chemin pris tel quel, sans jokers.
:pt.:hp2.-Force:ehp2.
:pd.Force l'op&ea.ration (fichiers cach&ea.s ou en lecture seule, remplacement) (commutateur).
:eparml.
:p.:hp7.Description:ehp7.
:p.Vide un fichier.
:p.Dans l'interpr&ea.teur &colon. Get-Help Clear-Content -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Clear-Content JOURNAL.TXT
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_SET_CONTENT.Set-Content:elink., :link reftype=hd refid=Z_REMOVE_ITEM.Remove-Item:elink., :link reftype=hd refid=Z_ZFI.Emplacements, fichiers et contenu:elink..
:h3 res=2103 id=Z_GET_FILEHASH.Get-FileHash
:i1.Get-FileHash
:p.:hp2.Get-FileHash:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Get-FileHash [[-Path] <Object>] [-LiteralPath
    <Object>] [[-Algorithm] <Object>]
    [-InputStream <Object>]
    [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Path:ehp2.
:pd.Fichier (position 0).
:pt.:hp2.-LiteralPath:ehp2.
:pd.Chemin pris tel quel, sans jokers.
:pt.:hp2.-Algorithm:ehp2.
:pd.SHA256 (d&ea.faut), SHA1 ou MD5 (position 1).
:pt.:hp2.-InputStream:ehp2.
:pd.Flux d'entr&ea.e.
:eparml.
:p.:hp7.Description:ehp7.
:p.Calcule l'empreinte d'un fichier (SHA256, SHA1, MD5).
:p.Dans l'interpr&ea.teur &colon. Get-Help Get-FileHash -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-FileHash C&colon.\ZPSHELL.EXE
PS C&colon.\> Get-FileHash C&colon.\CONFIG.SYS -Algorithm MD5
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_COMPRESS_ARCHIVE.Compress-Archive:elink., :link reftype=hd refid=Z_ZFI.Emplacements, fichiers et contenu:elink..
:h3 res=2104 id=Z_COMPRESS_ARCHIVE.Compress-Archive
:i1.Compress-Archive
:p.:hp2.Compress-Archive:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Compress-Archive [[-Path] <Object>]
    [[-DestinationPath] <Object>]
    [-LiteralPath <Object>] [-CompressionLevel
    <Object>] [-Update] [-Force] [-PassThru]
    [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Path:ehp2.
:pd.Fichiers et r&ea.pertoires &ag. mettre dans l'archive (position 0).
:pt.:hp2.-DestinationPath:ehp2.
:pd.Archive .ZIP cr&ea.&ea.e (position 1).
:pt.:hp2.-LiteralPath:ehp2.
:pd.Chemin pris tel quel, sans jokers.
:pt.:hp2.-CompressionLevel:ehp2.
:pd.Optimal, Fastest ou NoCompression.
:pt.:hp2.-Update:ehp2.
:pd.Met &ag. jour une archive existante (commutateur).
:pt.:hp2.-Force:ehp2.
:pd.Force l'op&ea.ration (fichiers cach&ea.s ou en lecture seule, remplacement) (commutateur).
:pt.:hp2.-PassThru:ehp2.
:pd.Rend aussi l'objet trait&ea. dans le tube (commutateur).
:eparml.
:p.:hp7.Description:ehp7.
:p.Cr&ea.e une archive ZIP.
:p.Dans l'interpr&ea.teur &colon. Get-Help Compress-Archive -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Compress-Archive -Path C&colon.\DOCS -DestinationPath C&colon.\DOCS.ZIP
PS C&colon.\> Expand-Archive C&colon.\DOCS.ZIP -DestinationPath C&colon.\COPIE
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_EXPAND_ARCHIVE.Expand-Archive:elink., :link reftype=hd refid=Z_GET_FILEHASH.Get-FileHash:elink., :link reftype=hd refid=Z_ZFI.Emplacements, fichiers et contenu:elink..
:h3 res=2105 id=Z_EXPAND_ARCHIVE.Expand-Archive
:i1.Expand-Archive
:p.:hp2.Expand-Archive:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Expand-Archive [[-Path] <Object>]
    [[-DestinationPath] <Object>]
    [-LiteralPath <Object>] [-Force]
    [-PassThru] [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Path:ehp2.
:pd.Archive .ZIP (position 0).
:pt.:hp2.-DestinationPath:ehp2.
:pd.R&ea.pertoire o&ug. extraire (le r&ea.pertoire courant par d&ea.faut) (position 1).
:pt.:hp2.-LiteralPath:ehp2.
:pd.Chemin pris tel quel, sans jokers.
:pt.:hp2.-Force:ehp2.
:pd.Force l'op&ea.ration (fichiers cach&ea.s ou en lecture seule, remplacement) (commutateur).
:pt.:hp2.-PassThru:ehp2.
:pd.Rend aussi l'objet trait&ea. dans le tube (commutateur).
:eparml.
:p.:hp7.Description:ehp7.
:p.Extrait une archive ZIP.
:p.Dans l'interpr&ea.teur &colon. Get-Help Expand-Archive -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Expand-Archive C&colon.\DOCS.ZIP -DestinationPath C&colon.\COPIE
PS C&colon.\> Expand-Archive A.ZIP -Force
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_COMPRESS_ARCHIVE.Compress-Archive:elink., :link reftype=hd refid=Z_ZFI.Emplacements, fichiers et contenu:elink..
:h3 res=2106 id=Z_INVOKE_ITEM.Invoke-Item
:i1.Invoke-Item
:i1.ii (Zero PowerSheller)
:p.:hp2.Invoke-Item:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Invoke-Item [[-Path] <Object>] [-LiteralPath
    <Object>] [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. ii
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Path:ehp2.
:pd.Fichiers &ag. ouvrir (position 0, re&cc.oit tous les arguments restants).
:pt.:hp2.-LiteralPath:ehp2.
:pd.Chemin pris tel quel, sans jokers.
:eparml.
:p.:hp7.Description:ehp7.
:p.Ouvre un fichier avec son programme.
:p.Dans l'interpr&ea.teur &colon. Get-Help Invoke-Item -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Invoke-Item C&colon.\LISEZMOI.TXT
PS C&colon.\> ii C&colon.\IMAGE.BMP
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_START_PROCESS.Start-Process:elink., :link reftype=hd refid=Z_ZFI.Emplacements, fichiers et contenu:elink..
:h3 res=2107 id=Z_GET_PSDRIVE.Get-PSDrive
:i1.Get-PSDrive
:i1.gdr (Zero PowerSheller)
:p.:hp2.Get-PSDrive:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Get-PSDrive [[-Name] <Object>] [-PSProvider
    <Object>] [-Scope <Object>]
    [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. gdr
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Name:ehp2.
:pd.Lecteurs (C, D...) (position 0, re&cc.oit tous les arguments restants).
:pt.:hp2.-PSProvider:ehp2.
:pd.Fournisseur (FileSystem...).
:pt.:hp2.-Scope:ehp2.
:pd.Port&ea.e (Global, Script, Local).
:eparml.
:p.:hp7.Description:ehp7.
:p.Liste les lecteurs.
:p.Dans l'interpr&ea.teur &colon. Get-Help Get-PSDrive -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-PSDrive
PS C&colon.\> Get-PSDrive C
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_GET_VOLUME.Get-Volume:elink., :link reftype=hd refid=Z_GET_PSPROVIDER.Get-PSProvider:elink., :link reftype=hd refid=Z_ZFI.Emplacements, fichiers et contenu:elink..
:h3 res=2108 id=Z_GET_PSPROVIDER.Get-PSProvider
:i1.Get-PSProvider
:p.:hp2.Get-PSProvider:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Get-PSProvider [[-PSProvider] <Object>]
    [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-PSProvider:ehp2.
:pd.Fournisseurs (position 0, re&cc.oit tous les arguments restants).
:eparml.
:p.:hp7.Description:ehp7.
:p.Fournisseurs.
:p.Dans l'interpr&ea.teur &colon. Get-Help Get-PSProvider -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-PSProvider
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_GET_PSDRIVE.Get-PSDrive:elink., :link reftype=hd refid=Z_ZFI.Emplacements, fichiers et contenu:elink..
:h3 res=2109 id=Z_GET_CLIPBOARD.Get-Clipboard
:i1.Get-Clipboard
:i1.gcb (Zero PowerSheller)
:p.:hp2.Get-Clipboard:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Get-Clipboard [-Raw] [-Format <Object>]
    [-TextFormatType <Object>]
    [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. gcb
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Raw:ehp2.
:pd.Tout le texte en une cha&ic.ne (sinon une cha&ic.ne par ligne) (commutateur).
:pt.:hp2.-Format:ehp2.
:pd.Format (Text).
:pt.:hp2.-TextFormatType:ehp2.
:pd.Format du texte. Accept&ea., sans effet.
:eparml.
:p.:hp7.Description:ehp7.
:p.Lit le presse-papiers.
:p.Dans l'interpr&ea.teur &colon. Get-Help Get-Clipboard -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-Clipboard
PS C&colon.\> Get-Clipboard -Raw | Out-File COLLE.TXT
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_SET_CLIPBOARD.Set-Clipboard:elink., :link reftype=hd refid=Z_ZFI.Emplacements, fichiers et contenu:elink..
:h3 res=2110 id=Z_SET_CLIPBOARD.Set-Clipboard
:i1.Set-Clipboard
:i1.scb (Zero PowerSheller)
:p.:hp2.Set-Clipboard:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Set-Clipboard [[-Value] <Object>] [-Append]
    [-PassThru] [-AsHtml] [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. scb
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Value:ehp2.
:pd.Texte copi&ea. (position 0, re&cc.oit tous les arguments restants).
:pt.:hp2.-Append:ehp2.
:pd.Ajoute au texte du presse-papiers (commutateur).
:pt.:hp2.-PassThru:ehp2.
:pd.Rend aussi l'objet trait&ea. dans le tube (commutateur).
:pt.:hp2.-AsHtml:ehp2.
:pd.En HTML (commutateur). Accept&ea., sans effet.
:eparml.
:p.:hp7.Description:ehp7.
:p.&Ea.crit dans le presse-papiers.
:p.Dans l'interpr&ea.teur &colon. Get-Help Set-Clipboard -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Set-Clipboard "Bonjour"
PS C&colon.\> Get-Content NOTES.TXT | Set-Clipboard
PS C&colon.\> scb "suite" -Append
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_GET_CLIPBOARD.Get-Clipboard:elink., :link reftype=hd refid=Z_ZFI.Emplacements, fichiers et contenu:elink..
:h2 res=2111 id=Z_ZCO.Conversion de donn&ea.es
:p.Conversion des objets en JSON, CSV, HTML et l'inverse.
:ul compact.
:li.:link reftype=hd refid=Z_CONVERTTO_JSON.ConvertTo-Json:elink. &colon. Convertit en JSON
:li.:link reftype=hd refid=Z_CONVERTFROM_JSON.ConvertFrom-Json:elink. &colon. Convertit du JSON en objets
:li.:link reftype=hd refid=Z_TEST_JSON.Test-Json:elink. &colon. V&ea.rifie un texte JSON
:li.:link reftype=hd refid=Z_CONVERTTO_CSV.ConvertTo-Csv:elink. &colon. Convertit en CSV
:li.:link reftype=hd refid=Z_CONVERTFROM_CSV.ConvertFrom-Csv:elink. &colon. Convertit du CSV en objets
:li.:link reftype=hd refid=Z_EXPORT_CSV.Export-Csv:elink. &colon. &Ea.crit un fichier CSV
:li.:link reftype=hd refid=Z_IMPORT_CSV.Import-Csv:elink. &colon. Lit un fichier CSV
:li.:link reftype=hd refid=Z_CONVERTTO_HTML.ConvertTo-Html:elink. &colon. Convertit en page HTML
:li.:link reftype=hd refid=Z_CONVERTFROM_STRINGDATA.ConvertFrom-StringData:elink. &colon. Convertit des lignes nom=valeur en table
:li.:link reftype=hd refid=Z_CONVERTTO_XML.ConvertTo-Xml:elink. &colon. Convertit en XML (non pris en charge)
:eul.
:h3 res=2112 id=Z_CONVERTTO_JSON.ConvertTo-Json
:i1.ConvertTo-Json
:p.:hp2.ConvertTo-Json:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ConvertTo-Json [[-InputObject] <Object>]
    [-Depth <Object>] [-Compress] [-AsArray]
    [-EnumsAsStrings] [-EscapeHandling
    <Object>] [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-InputObject:ehp2.
:pd.Objets &ag. traiter (d'habitude re&cc.us du tube) (position 0).
:pt.:hp2.-Depth:ehp2.
:pd.Profondeur des objets imbriqu&ea.s (2 par d&ea.faut).
:pt.:hp2.-Compress:ehp2.
:pd.JSON sur une seule ligne (commutateur).
:pt.:hp2.-AsArray:ehp2.
:pd.Toujours un tableau JSON (commutateur).
:pt.:hp2.-EnumsAsStrings:ehp2.
:pd.&Ea.num&ea.rations en cha&ic.nes (commutateur). Accept&ea., sans effet.
:pt.:hp2.-EscapeHandling:ehp2.
:pd.&Ea.chappement des caract&eg.res. Accept&ea., sans effet.
:eparml.
:p.:hp7.Description:ehp7.
:p.Convertit en JSON.
:p.Dans l'interpr&ea.teur &colon. Get-Help ConvertTo-Json -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> @{ nom = 'OS2-Zero'; version = 4 } |
>> ConvertTo-Json
PS C&colon.\> Get-Process | Select Id, ProcessName |
>> ConvertTo-Json -Compress
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_CONVERTFROM_JSON.ConvertFrom-Json:elink., :link reftype=hd refid=Z_TEST_JSON.Test-Json:elink., :link reftype=hd refid=Z_ZCO.Conversion de donn&ea.es:elink..
:h3 res=2113 id=Z_CONVERTFROM_JSON.ConvertFrom-Json
:i1.ConvertFrom-Json
:p.:hp2.ConvertFrom-Json:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ConvertFrom-Json [[-InputObject] <Object>]
    [-AsHashtable] [-Depth <Object>]
    [-NoEnumerate] [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-InputObject:ehp2.
:pd.Texte JSON (position 0).
:pt.:hp2.-AsHashtable:ehp2.
:pd.Tables de hachage au lieu d'objets (commutateur).
:pt.:hp2.-Depth:ehp2.
:pd.Profondeur maximale.
:pt.:hp2.-NoEnumerate:ehp2.
:pd.Passe un tableau comme un seul objet (commutateur).
:eparml.
:p.:hp7.Description:ehp7.
:p.Convertit du JSON en objets.
:p.Dans l'interpr&ea.teur &colon. Get-Help ConvertFrom-Json -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> $d = '{"nom"&colon."OS2-Zero","version"&colon.4}' |
>> ConvertFrom-Json; $d.nom
PS C&colon.\> Get-Content C&colon.\DONNEES.JSON -Raw |
>> ConvertFrom-Json
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_CONVERTTO_JSON.ConvertTo-Json:elink., :link reftype=hd refid=Z_INVOKE_RESTMETHOD.Invoke-RestMethod:elink., :link reftype=hd refid=Z_ZCO.Conversion de donn&ea.es:elink..
:h3 res=2114 id=Z_TEST_JSON.Test-Json
:i1.Test-Json
:p.:hp2.Test-Json:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Test-Json [[-Json] <Object>] [-Schema
    <Object>] [-SchemaFile <Object>]
    [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Json:ehp2.
:pd.Texte JSON (position 0).
:pt.:hp2.-Schema:ehp2.
:pd.Sch&ea.ma JSON. Accept&ea., sans effet.
:pt.:hp2.-SchemaFile:ehp2.
:pd.Fichier de sch&ea.ma. Accept&ea., sans effet.
:eparml.
:p.:hp7.Description:ehp7.
:p.V&ea.rifie un texte JSON.
:p.Dans l'interpr&ea.teur &colon. Get-Help Test-Json -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> '{"a"&colon.1}' | Test-Json
PS C&colon.\> Test-Json '{"a"&colon.'
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_CONVERTFROM_JSON.ConvertFrom-Json:elink., :link reftype=hd refid=Z_ZCO.Conversion de donn&ea.es:elink..
:h3 res=2115 id=Z_CONVERTTO_CSV.ConvertTo-Csv
:i1.ConvertTo-Csv
:p.:hp2.ConvertTo-Csv:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ConvertTo-Csv [[-InputObject] <Object>]
    [[-Delimiter] <Object>]
    [-NoTypeInformation]
    [-IncludeTypeInformation] [-UseCulture]
    [-UseQuotes <Object>] [-NoHeader]
    [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-InputObject:ehp2.
:pd.Objets convertis (position 0).
:pt.:hp2.-Delimiter:ehp2.
:pd.S&ea.parateur des champs (virgule par d&ea.faut) (position 1).
:pt.:hp2.-NoTypeInformation:ehp2.
:pd.Sans la ligne #TYPE (comportement par d&ea.faut) (alias -NTI ; commutateur). Accept&ea., sans effet.
:pt.:hp2.-IncludeTypeInformation:ehp2.
:pd.Ajoute la ligne #TYPE (alias -ITI ; commutateur).
:pt.:hp2.-UseCulture:ehp2.
:pd.S&ea.parateur de la culture (point-virgule en fr-CA) (commutateur).
:pt.:hp2.-UseQuotes:ehp2.
:pd.Guillemets autour des champs (Always, AsNeeded, Never).
:pt.:hp2.-NoHeader:ehp2.
:pd.Sans la ligne des noms de colonnes (commutateur).
:eparml.
:p.:hp7.Description:ehp7.
:p.Convertit en CSV.
:p.Dans l'interpr&ea.teur &colon. Get-Help ConvertTo-Csv -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-Process |
>> Select-Object Id, ProcessName |
>> ConvertTo-Csv
PS C&colon.\> Get-ChildItem |
>> ConvertTo-Csv -Delimiter ";"
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_CONVERTFROM_CSV.ConvertFrom-Csv:elink., :link reftype=hd refid=Z_EXPORT_CSV.Export-Csv:elink., :link reftype=hd refid=Z_ZCO.Conversion de donn&ea.es:elink..
:h3 res=2116 id=Z_CONVERTFROM_CSV.ConvertFrom-Csv
:i1.ConvertFrom-Csv
:p.:hp2.ConvertFrom-Csv:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ConvertFrom-Csv [[-InputObject] <Object>]
    [[-Delimiter] <Object>] [-Header <Object>]
    [-UseCulture] [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-InputObject:ehp2.
:pd.Lignes CSV (position 0).
:pt.:hp2.-Delimiter:ehp2.
:pd.S&ea.parateur des champs (virgule par d&ea.faut) (position 1).
:pt.:hp2.-Header:ehp2.
:pd.Noms des colonnes.
:pt.:hp2.-UseCulture:ehp2.
:pd.S&ea.parateur de la culture (point-virgule en fr-CA) (commutateur).
:eparml.
:p.:hp7.Description:ehp7.
:p.Convertit du CSV en objets.
:p.Dans l'interpr&ea.teur &colon. Get-Help ConvertFrom-Csv -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> "nom,age", "Marie,30" | ConvertFrom-Csv
PS C&colon.\> Get-Content D.CSV |
>> ConvertFrom-Csv -Delimiter ";"
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_CONVERTTO_CSV.ConvertTo-Csv:elink., :link reftype=hd refid=Z_IMPORT_CSV.Import-Csv:elink., :link reftype=hd refid=Z_ZCO.Conversion de donn&ea.es:elink..
:h3 res=2117 id=Z_EXPORT_CSV.Export-Csv
:i1.Export-Csv
:i1.epcsv (Zero PowerSheller)
:p.:hp2.Export-Csv:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Export-Csv [[-Path] <Object>] [[-Delimiter]
    <Object>] [-LiteralPath <Object>]
    [-NoTypeInformation]
    [-IncludeTypeInformation] [-Append]
    [-Encoding <Object>] [-Force] [-NoClobber]
    [-UseCulture] [-UseQuotes <Object>]
    [-NoHeader] [-InputObject <Object>]
    [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. epcsv
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Path:ehp2.
:pd.Fichier CSV &ea.crit (position 0).
:pt.:hp2.-Delimiter:ehp2.
:pd.S&ea.parateur des champs (virgule par d&ea.faut) (position 1).
:pt.:hp2.-LiteralPath:ehp2.
:pd.Chemin pris tel quel, sans jokers.
:pt.:hp2.-NoTypeInformation:ehp2.
:pd.Sans la ligne #TYPE (comportement par d&ea.faut) (alias -NTI ; commutateur). Accept&ea., sans effet.
:pt.:hp2.-IncludeTypeInformation:ehp2.
:pd.Ajoute la ligne #TYPE (alias -ITI ; commutateur).
:pt.:hp2.-Append:ehp2.
:pd.Ajoute &ag. la fin du fichier au lieu de le remplacer (commutateur).
:pt.:hp2.-Encoding:ehp2.
:pd.Encodage du texte (ASCII, UTF8, OEM...).
:pt.:hp2.-Force:ehp2.
:pd.Force l'op&ea.ration (fichiers cach&ea.s ou en lecture seule, remplacement) (commutateur).
:pt.:hp2.-NoClobber:ehp2.
:pd.N'&ea.crase pas un fichier existant (commutateur).
:pt.:hp2.-UseCulture:ehp2.
:pd.S&ea.parateur de la culture (point-virgule en fr-CA) (commutateur).
:pt.:hp2.-UseQuotes:ehp2.
:pd.Guillemets autour des champs (Always, AsNeeded, Never).
:pt.:hp2.-NoHeader:ehp2.
:pd.Sans la ligne des noms de colonnes (commutateur).
:pt.:hp2.-InputObject:ehp2.
:pd.Objets &ag. traiter (d'habitude re&cc.us du tube).
:eparml.
:p.:hp7.Description:ehp7.
:p.&Ea.crit un fichier CSV.
:p.Dans l'interpr&ea.teur &colon. Get-Help Export-Csv -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-Process |
>> Export-Csv C&colon.\PROCESSUS.CSV
PS C&colon.\> Get-ChildItem |
>> Select-Object Name, Length |
>> Export-Csv FICHIERS.CSV -Delimiter ";"
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_IMPORT_CSV.Import-Csv:elink., :link reftype=hd refid=Z_CONVERTTO_CSV.ConvertTo-Csv:elink., :link reftype=hd refid=Z_ZCO.Conversion de donn&ea.es:elink..
:h3 res=2118 id=Z_IMPORT_CSV.Import-Csv
:i1.Import-Csv
:i1.ipcsv (Zero PowerSheller)
:p.:hp2.Import-Csv:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Import-Csv [[-Path] <Object>] [[-Delimiter]
    <Object>] [-LiteralPath <Object>] [-Header
    <Object>] [-Encoding <Object>]
    [-UseCulture] [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. ipcsv
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Path:ehp2.
:pd.Fichier CSV lu (position 0).
:pt.:hp2.-Delimiter:ehp2.
:pd.S&ea.parateur des champs (virgule par d&ea.faut) (position 1).
:pt.:hp2.-LiteralPath:ehp2.
:pd.Chemin pris tel quel, sans jokers.
:pt.:hp2.-Header:ehp2.
:pd.Noms des colonnes.
:pt.:hp2.-Encoding:ehp2.
:pd.Encodage du texte (ASCII, UTF8, OEM...).
:pt.:hp2.-UseCulture:ehp2.
:pd.S&ea.parateur de la culture (point-virgule en fr-CA) (commutateur).
:eparml.
:p.:hp7.Description:ehp7.
:p.Lit un fichier CSV.
:p.Dans l'interpr&ea.teur &colon. Get-Help Import-Csv -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Import-Csv C&colon.\CLIENTS.CSV | Format-Table
PS C&colon.\> Import-Csv D.CSV |
>> Where-Object { [int]$_.age -gt 30 }
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_EXPORT_CSV.Export-Csv:elink., :link reftype=hd refid=Z_CONVERTFROM_CSV.ConvertFrom-Csv:elink., :link reftype=hd refid=Z_ZCO.Conversion de donn&ea.es:elink..
:h3 res=2119 id=Z_CONVERTTO_HTML.ConvertTo-Html
:i1.ConvertTo-Html
:p.:hp2.ConvertTo-Html:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ConvertTo-Html [[-Property] <Object>] [-Title
    <Object>] [-Head <Object>] [-Body
    <Object>] [-PreContent <Object>]
    [-PostContent <Object>] [-Fragment] [-As
    <Object>] [-CssUri <Object>] [-InputObject
    <Object>] [-Charset <Object>] [-Meta
    <Object>] [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Property:ehp2.
:pd.Nom des propri&ea.t&ea.s (ou bloc de script calcul&ea.) (position 0, re&cc.oit tous les arguments restants).
:pt.:hp2.-Title:ehp2.
:pd.Titre de la page.
:pt.:hp2.-Head:ehp2.
:pd.Contenu de <head>.
:pt.:hp2.-Body:ehp2.
:pd.Texte du corps.
:pt.:hp2.-PreContent:ehp2.
:pd.Texte avant le tableau.
:pt.:hp2.-PostContent:ehp2.
:pd.Texte apr&eg.s le tableau.
:pt.:hp2.-Fragment:ehp2.
:pd.Seulement le tableau (sans <html>) (commutateur).
:pt.:hp2.-As:ehp2.
:pd.Table ou List.
:pt.:hp2.-CssUri:ehp2.
:pd.Feuille de style.
:pt.:hp2.-InputObject:ehp2.
:pd.Objets &ag. traiter (d'habitude re&cc.us du tube).
:pt.:hp2.-Charset:ehp2.
:pd.Jeu de caract&eg.res. Accept&ea., sans effet.
:pt.:hp2.-Meta:ehp2.
:pd.Balises meta. Accept&ea., sans effet.
:eparml.
:p.:hp7.Description:ehp7.
:p.Convertit en page HTML.
:p.Dans l'interpr&ea.teur &colon. Get-Help ConvertTo-Html -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-Process |
>> ConvertTo-Html -Title "Processus" |
>> Out-File C&colon.\P.HTM
PS C&colon.\> Get-ChildItem |
>> ConvertTo-Html Name, Length -Fragment
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_CONVERTTO_CSV.ConvertTo-Csv:elink., :link reftype=hd refid=Z_OUT_FILE.Out-File:elink., :link reftype=hd refid=Z_ZCO.Conversion de donn&ea.es:elink..
:h3 res=2120 id=Z_CONVERTFROM_STRINGDATA.ConvertFrom-StringData
:i1.ConvertFrom-StringData
:p.:hp2.ConvertFrom-StringData:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ConvertFrom-StringData [[-StringData]
    <Object>] [-Delimiter <Object>]
    [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-StringData:ehp2.
:pd.Lignes nom=valeur (position 0).
:pt.:hp2.-Delimiter:ehp2.
:pd.S&ea.parateur nom/valeur (= par d&ea.faut).
:eparml.
:p.:hp7.Description:ehp7.
:p.Convertit des lignes nom=valeur en table.
:p.Dans l'interpr&ea.teur &colon. Get-Help ConvertFrom-StringData -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> "nom=OS2-Zero`nversion=4" |
>> ConvertFrom-StringData
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_CONVERTFROM_CSV.ConvertFrom-Csv:elink., :link reftype=hd refid=Z_ZCO.Conversion de donn&ea.es:elink..
:h3 res=2121 id=Z_CONVERTTO_XML.ConvertTo-Xml
:i1.ConvertTo-Xml
:p.:hp2.ConvertTo-Xml:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ConvertTo-Xml [[-InputObject] <Object>]
    [-Depth <Object>] [-As <Object>]
    [-NoTypeInformation] [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-InputObject:ehp2.
:pd.Objets &ag. traiter (d'habitude re&cc.us du tube) (position 0). Accept&ea., sans effet.
:pt.:hp2.-Depth:ehp2.
:pd.Profondeur. Accept&ea., sans effet.
:pt.:hp2.-As:ehp2.
:pd.Document, String ou Stream. Accept&ea., sans effet.
:pt.:hp2.-NoTypeInformation:ehp2.
:pd.Sans la ligne #TYPE (comportement par d&ea.faut) (commutateur). Accept&ea., sans effet.
:eparml.
:p.:hp7.Description:ehp7.
:p.Convertit en XML (non pris en charge).
:p.Cette applet n'est pas prise en charge dans OS2-Zero &colon. elle est reconnue (Get-Command, Get-Help) mais r&ea.pond par l'erreur &laquo. L'applet de commande ConvertTo-Xml n'est pas prise en charge par Zero PowerSheller sur OS2-Zero. &raquo.
:p.Dans l'interpr&ea.teur &colon. Get-Help ConvertTo-Xml -Full.
:p.Voir aussi : :link reftype=hd refid=Z_CONVERTTO_JSON.ConvertTo-Json:elink., :link reftype=hd refid=Z_ZCO.Conversion de donn&ea.es:elink..
:h2 res=2122 id=Z_ZSY.Processus et syst&eg.me
:p.Processus d'OS2-Zero, informations sur l'ordinateur, les volumes et le syst&eg.me.
:ul compact.
:li.:link reftype=hd refid=Z_GET_PROCESS.Get-Process:elink. &colon. Liste les processus
:li.:link reftype=hd refid=Z_STOP_PROCESS.Stop-Process:elink. &colon. Arr&ec.te des processus
:li.:link reftype=hd refid=Z_START_PROCESS.Start-Process:elink. &colon. Lance un programme
:li.:link reftype=hd refid=Z_WAIT_PROCESS.Wait-Process:elink. &colon. Attend la fin d'un processus
:li.:link reftype=hd refid=Z_GET_COMPUTERINFO.Get-ComputerInfo:elink. &colon. Informations sur l'ordinateur et le syst&eg.me
:li.:link reftype=hd refid=Z_GET_WMIOBJECT.Get-WmiObject:elink. &colon. Objets de gestion (classes Win32_* principales)
:li.:link reftype=hd refid=Z_GET_CIMINSTANCE.Get-CimInstance:elink. &colon. Objets de gestion (classes Win32_* principales)
:li.:link reftype=hd refid=Z_GET_VOLUME.Get-Volume:elink. &colon. Liste les volumes et leur espace libre
:li.:link reftype=hd refid=Z_GET_DISK.Get-Disk:elink. &colon. D&ea.crit le disque (partiel)
:li.:link reftype=hd refid=Z_GET_UPTIME.Get-Uptime:elink. &colon. Temps &ea.coul&ea. depuis le d&ea.marrage
:li.:link reftype=hd refid=Z_GET_TIMEZONE.Get-TimeZone:elink. &colon. Fuseau horaire
:li.:link reftype=hd refid=Z_GET_SERVICE.Get-Service:elink. &colon. Services (aucun sur OS2-Zero)
:li.:link reftype=hd refid=Z_GET_EVENTLOG.Get-EventLog:elink. &colon. Journaux d'&ea.v&ea.nements (non pris en charge)
:li.:link reftype=hd refid=Z_RESTART_COMPUTER.Restart-Computer:elink. &colon. Red&ea.marre l'ordinateur (non pris en charge)
:li.:link reftype=hd refid=Z_STOP_COMPUTER.Stop-Computer:elink. &colon. Arr&ec.te l'ordinateur (non pris en charge)
:eul.
:h3 res=2123 id=Z_GET_PROCESS.Get-Process
:i1.Get-Process
:i1.gps (Zero PowerSheller)
:i1.ps (Zero PowerSheller)
:p.:hp2.Get-Process:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Get-Process [[-Name] <Object>] [-Id <Object>]
    [-IncludeUserName] [-Module]
    [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. gps, ps
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Name:ehp2.
:pd.Noms des processus (jokers) (alias -ProcessName ; position 0, re&cc.oit tous les arguments restants).
:pt.:hp2.-Id:ehp2.
:pd.Num&ea.ros des processus.
:pt.:hp2.-IncludeUserName:ehp2.
:pd.Nom de l'utilisateur (commutateur). Accept&ea., sans effet.
:pt.:hp2.-Module:ehp2.
:pd.Modules charg&ea.s (commutateur). Accept&ea., sans effet.
:eparml.
:p.:hp7.Description:ehp7.
:p.Liste les processus.
:p.Dans l'interpr&ea.teur &colon. Get-Help Get-Process -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-Process
PS C&colon.\> Get-Process PM*
PS C&colon.\> Get-Process |
>> Sort-Object WS -Descending |
>> Select-Object -First 5
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_STOP_PROCESS.Stop-Process:elink., :link reftype=hd refid=Z_START_PROCESS.Start-Process:elink., :link reftype=hd refid=Z_WAIT_PROCESS.Wait-Process:elink., :link reftype=hd refid=Z_ZSY.Processus et syst&eg.me:elink..
:h3 res=2124 id=Z_STOP_PROCESS.Stop-Process
:i1.Stop-Process
:i1.kill (Zero PowerSheller)
:i1.spps (Zero PowerSheller)
:p.:hp2.Stop-Process:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Stop-Process [[-Id] <Object>] [-Name <Object>]
    [-Force] [-PassThru] [-InputObject
    <Object>] [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. kill, spps
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Id:ehp2.
:pd.Num&ea.ros des processus &ag. arr&ec.ter (position 0, re&cc.oit tous les arguments restants).
:pt.:hp2.-Name:ehp2.
:pd.Noms des processus &ag. arr&ec.ter (alias -ProcessName).
:pt.:hp2.-Force:ehp2.
:pd.Force l'op&ea.ration (fichiers cach&ea.s ou en lecture seule, remplacement) (commutateur).
:pt.:hp2.-PassThru:ehp2.
:pd.Rend aussi l'objet trait&ea. dans le tube (commutateur).
:pt.:hp2.-InputObject:ehp2.
:pd.Objets &ag. traiter (d'habitude re&cc.us du tube).
:eparml.
:p.:hp7.Description:ehp7.
:p.Arr&ec.te des processus.
:p.Dans l'interpr&ea.teur &colon. Get-Help Stop-Process -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Stop-Process -Name NOTEPAD
PS C&colon.\> Stop-Process 12
PS C&colon.\> Get-Process CALC | Stop-Process
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_GET_PROCESS.Get-Process:elink., :link reftype=hd refid=Z_ZSY.Processus et syst&eg.me:elink..
:h3 res=2125 id=Z_START_PROCESS.Start-Process
:i1.Start-Process
:i1.saps (Zero PowerSheller)
:i1.start (Zero PowerSheller)
:p.:hp2.Start-Process:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Start-Process [[-FilePath] <Object>]
    [[-ArgumentList] <Object>] [-Wait]
    [-PassThru] [-WorkingDirectory <Object>]
    [-NoNewWindow] [-RedirectStandardOutput
    <Object>] [-RedirectStandardInput
    <Object>] [-RedirectStandardError
    <Object>] [-WindowStyle <Object>] [-Verb
    <Object>] [-UseNewEnvironment]
    [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. saps, start
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-FilePath:ehp2.
:pd.Programme (.EXE, .COM, .CMD, .BAT) ou document (position 0).
:pt.:hp2.-ArgumentList:ehp2.
:pd.Arguments transmis (alias -Args ; position 1, re&cc.oit tous les arguments restants).
:pt.:hp2.-Wait:ehp2.
:pd.Attend la fin (commutateur).
:pt.:hp2.-PassThru:ehp2.
:pd.Rend aussi l'objet trait&ea. dans le tube (commutateur).
:pt.:hp2.-WorkingDirectory:ehp2.
:pd.R&ea.pertoire de travail du programme.
:pt.:hp2.-NoNewWindow:ehp2.
:pd.Dans la m&ec.me session (commutateur). Accept&ea., sans effet.
:pt.:hp2.-RedirectStandardOutput:ehp2.
:pd.Fichier qui re&cc.oit la sortie standard.
:pt.:hp2.-RedirectStandardInput:ehp2.
:pd.Fichier lu comme entr&ea.e standard.
:pt.:hp2.-RedirectStandardError:ehp2.
:pd.Fichier qui re&cc.oit la sortie d'erreur. Accept&ea., sans effet.
:pt.:hp2.-WindowStyle:ehp2.
:pd.Normal, Hidden, Minimized, Maximized. Accept&ea., sans effet.
:pt.:hp2.-Verb:ehp2.
:pd.Verbe (Open).
:pt.:hp2.-UseNewEnvironment:ehp2.
:pd.Nouvel environnement (commutateur). Accept&ea., sans effet.
:eparml.
:p.:hp7.Description:ehp7.
:p.Lance un programme.
:p.Dans l'interpr&ea.teur &colon. Get-Help Start-Process -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Start-Process NOTEPAD.EXE
PS C&colon.\> Start-Process CMD.EXE -ArgumentList "/C DIR" -Wait
PS C&colon.\> Start-Process C&colon.\LISEZMOI.TXT
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_STOP_PROCESS.Stop-Process:elink., :link reftype=hd refid=Z_INVOKE_ITEM.Invoke-Item:elink., :link reftype=hd refid=Z_WAIT_PROCESS.Wait-Process:elink., :link reftype=hd refid=Z_ZSY.Processus et syst&eg.me:elink..
:h3 res=2126 id=Z_WAIT_PROCESS.Wait-Process
:i1.Wait-Process
:p.:hp2.Wait-Process:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Wait-Process [[-Name] <Object>] [-Id <Object>]
    [-Timeout <Object>] [-InputObject
    <Object>] [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Name:ehp2.
:pd.Noms des processus attendus (position 0, re&cc.oit tous les arguments restants).
:pt.:hp2.-Id:ehp2.
:pd.Num&ea.ros des processus attendus.
:pt.:hp2.-Timeout:ehp2.
:pd.D&ea.lai maximal en secondes.
:pt.:hp2.-InputObject:ehp2.
:pd.Objets &ag. traiter (d'habitude re&cc.us du tube).
:eparml.
:p.:hp7.Description:ehp7.
:p.Attend la fin d'un processus.
:p.Dans l'interpr&ea.teur &colon. Get-Help Wait-Process -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Wait-Process -Name UNZIP
PS C&colon.\> Wait-Process -Id 14 -Timeout 30
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_START_PROCESS.Start-Process:elink., :link reftype=hd refid=Z_GET_PROCESS.Get-Process:elink., :link reftype=hd refid=Z_ZSY.Processus et syst&eg.me:elink..
:h3 res=2127 id=Z_GET_COMPUTERINFO.Get-ComputerInfo
:i1.Get-ComputerInfo
:i1.gin (Zero PowerSheller)
:p.:hp2.Get-ComputerInfo:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Get-ComputerInfo [[-Property] <Object>]
    [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. gin
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Property:ehp2.
:pd.Propri&ea.t&ea.s rendues (jokers) (position 0, re&cc.oit tous les arguments restants).
:eparml.
:p.:hp7.Description:ehp7.
:p.Informations sur l'ordinateur et le syst&eg.me.
:p.Dans l'interpr&ea.teur &colon. Get-Help Get-ComputerInfo -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-ComputerInfo
PS C&colon.\> Get-ComputerInfo -Property Os*
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_GET_WMIOBJECT.Get-WmiObject:elink., :link reftype=hd refid=Z_GET_UPTIME.Get-Uptime:elink., :link reftype=hd refid=Z_ZSY.Processus et syst&eg.me:elink..
:h3 res=2128 id=Z_GET_WMIOBJECT.Get-WmiObject
:i1.Get-WmiObject
:i1.gwmi (Zero PowerSheller)
:p.:hp2.Get-WmiObject:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Get-WmiObject [[-Class] <Object>] [[-Property]
    <Object>] [-Filter <Object>]
    [-ComputerName <Object>] [-Namespace
    <Object>] [-Query <Object>]
    [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. gwmi
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Class:ehp2.
:pd.Classe (Win32_OperatingSystem, Win32_ComputerSystem, Win32_Processor, Win32_LogicalDisk, Win32_Process, Win32_BIOS, Win32_NetworkAdapterConfiguration) (alias -ClassName ; position 0).
:pt.:hp2.-Property:ehp2.
:pd.Propri&ea.t&ea.s rendues (position 1).
:pt.:hp2.-Filter:ehp2.
:pd.Condition (Name='C&colon.').
:pt.:hp2.-ComputerName:ehp2.
:pd.Nom de l'ordinateur ; seul l'ordinateur local est pris en charge (alias -cn).
:pt.:hp2.-Namespace:ehp2.
:pd.Espace de noms. Accept&ea., sans effet.
:pt.:hp2.-Query:ehp2.
:pd.Requ&ec.te WQL (SELECT * FROM classe).
:eparml.
:p.:hp7.Description:ehp7.
:p.Objets de gestion (classes Win32_* principales).
:p.Dans l'interpr&ea.teur &colon. Get-Help Get-WmiObject -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-WmiObject Win32_OperatingSystem
PS C&colon.\> Get-WmiObject Win32_LogicalDisk |
>> Format-Table DeviceID, FreeSpace, Size
PS C&colon.\> gwmi Win32_Processor
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_GET_CIMINSTANCE.Get-CimInstance:elink., :link reftype=hd refid=Z_GET_COMPUTERINFO.Get-ComputerInfo:elink., :link reftype=hd refid=Z_ZSY.Processus et syst&eg.me:elink..
:h3 res=2129 id=Z_GET_CIMINSTANCE.Get-CimInstance
:i1.Get-CimInstance
:i1.gcim (Zero PowerSheller)
:p.:hp2.Get-CimInstance:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Get-CimInstance [[-ClassName] <Object>]
    [-Property <Object>] [-Filter <Object>]
    [-ComputerName <Object>] [-Namespace
    <Object>] [-Query <Object>]
    [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. gcim
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-ClassName:ehp2.
:pd.Classe (Win32_OperatingSystem, Win32_ComputerSystem, Win32_Processor, Win32_LogicalDisk, Win32_Process, Win32_BIOS, Win32_NetworkAdapterConfiguration) (alias -Class ; position 0). Accept&ea., sans effet.
:pt.:hp2.-Property:ehp2.
:pd.Propri&ea.t&ea.s rendues.
:pt.:hp2.-Filter:ehp2.
:pd.Condition.
:pt.:hp2.-ComputerName:ehp2.
:pd.Nom de l'ordinateur ; seul l'ordinateur local est pris en charge (alias -cn).
:pt.:hp2.-Namespace:ehp2.
:pd.Espace de noms. Accept&ea., sans effet.
:pt.:hp2.-Query:ehp2.
:pd.Requ&ec.te WQL (SELECT * FROM classe).
:eparml.
:p.:hp7.Description:ehp7.
:p.Objets de gestion (classes Win32_* principales).
:p.La classe se donne par position ou par -ClassName (-Class est aussi accept&ea.) ; Get-WmiObject donne les m&ec.mes objets. Une classe inconnue donne &laquo. Classe non valide &raquo. avec la liste des classes connues.
:p.Dans l'interpr&ea.teur &colon. Get-Help Get-CimInstance -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-CimInstance -ClassName Win32_OperatingSystem
PS C&colon.\> gcim Win32_BIOS
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_GET_WMIOBJECT.Get-WmiObject:elink., :link reftype=hd refid=Z_ZSY.Processus et syst&eg.me:elink..
:h3 res=2130 id=Z_GET_VOLUME.Get-Volume
:i1.Get-Volume
:p.:hp2.Get-Volume:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Get-Volume [[-DriveLetter] <Object>]
    [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-DriveLetter:ehp2.
:pd.Lettre de l'unit&ea. (position 0).
:eparml.
:p.:hp7.Description:ehp7.
:p.Liste les volumes et leur espace libre.
:p.Dans l'interpr&ea.teur &colon. Get-Help Get-Volume -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-Volume
PS C&colon.\> Get-Volume C
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_GET_PSDRIVE.Get-PSDrive:elink., :link reftype=hd refid=Z_GET_DISK.Get-Disk:elink., :link reftype=hd refid=Z_ZSY.Processus et syst&eg.me:elink..
:h3 res=2131 id=Z_GET_DISK.Get-Disk
:i1.Get-Disk
:p.:hp2.Get-Disk:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Get-Disk [[-Number] <Object>] [-FriendlyName
    <Object>] [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Number:ehp2.
:pd.Num&ea.ro du disque (position 0).
:pt.:hp2.-FriendlyName:ehp2.
:pd.Nom du disque.
:eparml.
:p.:hp7.Description:ehp7.
:p.D&ea.crit le disque (partiel).
:p.Dans l'interpr&ea.teur &colon. Get-Help Get-Disk -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-Disk
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_GET_VOLUME.Get-Volume:elink., :link reftype=hd refid=Z_ZSY.Processus et syst&eg.me:elink..
:h3 res=2132 id=Z_GET_UPTIME.Get-Uptime
:i1.Get-Uptime
:p.:hp2.Get-Uptime:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Get-Uptime [-Since] [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Since:ehp2.
:pd.Rend la date du d&ea.marrage (commutateur).
:eparml.
:p.:hp7.Description:ehp7.
:p.Temps &ea.coul&ea. depuis le d&ea.marrage.
:p.Dans l'interpr&ea.teur &colon. Get-Help Get-Uptime -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-Uptime
PS C&colon.\> Get-Uptime -Since
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_GET_DATE.Get-Date:elink., :link reftype=hd refid=Z_GET_COMPUTERINFO.Get-ComputerInfo:elink., :link reftype=hd refid=Z_ZSY.Processus et syst&eg.me:elink..
:h3 res=2133 id=Z_GET_TIMEZONE.Get-TimeZone
:i1.Get-TimeZone
:i1.gtz (Zero PowerSheller)
:p.:hp2.Get-TimeZone:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Get-TimeZone [[-Name] <Object>] [-Id <Object>]
    [-ListAvailable] [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. gtz
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Name:ehp2.
:pd.Nom du fuseau (position 0).
:pt.:hp2.-Id:ehp2.
:pd.Identificateur.
:pt.:hp2.-ListAvailable:ehp2.
:pd.Liste les valeurs disponibles (commutateur). Accept&ea., sans effet.
:eparml.
:p.:hp7.Description:ehp7.
:p.Fuseau horaire.
:p.Dans l'interpr&ea.teur &colon. Get-Help Get-TimeZone -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-TimeZone
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_GET_DATE.Get-Date:elink., :link reftype=hd refid=Z_ZSY.Processus et syst&eg.me:elink..
:h3 res=2134 id=Z_GET_SERVICE.Get-Service
:i1.Get-Service
:p.:hp2.Get-Service:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Get-Service [[-Name] <Object>] [-DisplayName
    <Object>] [-Exclude <Object>]
    [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Name:ehp2.
:pd.Services (position 0, re&cc.oit tous les arguments restants). Accept&ea., sans effet.
:pt.:hp2.-DisplayName:ehp2.
:pd.Nom affich&ea.. Accept&ea., sans effet.
:pt.:hp2.-Exclude:ehp2.
:pd.Motifs des noms &ag. &ea.carter. Accept&ea., sans effet.
:eparml.
:p.:hp7.Description:ehp7.
:p.Services (aucun sur OS2-Zero).
:p.OS2-Zero n'a pas de services comme Windows &colon. Get-Service affiche un avertissement qui renvoie &ag. Get-Process.
:p.Dans l'interpr&ea.teur &colon. Get-Help Get-Service -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-Service
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_GET_PROCESS.Get-Process:elink., :link reftype=hd refid=Z_ZSY.Processus et syst&eg.me:elink..
:h3 res=2135 id=Z_GET_EVENTLOG.Get-EventLog
:i1.Get-EventLog
:p.:hp2.Get-EventLog:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Get-EventLog [[-LogName] <Object>] [-Newest
    <Object>] [-EntryType <Object>]
    [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-LogName:ehp2.
:pd.Nom du journal (position 0). Accept&ea., sans effet.
:pt.:hp2.-Newest:ehp2.
:pd.Nombre des plus r&ea.cents. Accept&ea., sans effet.
:pt.:hp2.-EntryType:ehp2.
:pd.Genre d'entr&ea.e. Accept&ea., sans effet.
:eparml.
:p.:hp7.Description:ehp7.
:p.Journaux d'&ea.v&ea.nements (non pris en charge).
:p.Cette applet n'est pas prise en charge dans OS2-Zero &colon. elle est reconnue (Get-Command, Get-Help) mais r&ea.pond par l'erreur &laquo. L'applet de commande Get-EventLog n'est pas prise en charge par Zero PowerSheller sur OS2-Zero. &raquo.
:p.Dans l'interpr&ea.teur &colon. Get-Help Get-EventLog -Full.
:p.Voir aussi : :link reftype=hd refid=Z_ZSY.Processus et syst&eg.me:elink..
:h3 res=2136 id=Z_RESTART_COMPUTER.Restart-Computer
:i1.Restart-Computer
:p.:hp2.Restart-Computer:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Restart-Computer [-Force] [-ComputerName
    <Object>] [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Force:ehp2.
:pd.Force l'op&ea.ration (fichiers cach&ea.s ou en lecture seule, remplacement) (commutateur). Accept&ea., sans effet.
:pt.:hp2.-ComputerName:ehp2.
:pd.Nom de l'ordinateur ; seul l'ordinateur local est pris en charge. Accept&ea., sans effet.
:eparml.
:p.:hp7.Description:ehp7.
:p.Red&ea.marre l'ordinateur (non pris en charge).
:p.Cette applet n'est pas prise en charge dans OS2-Zero &colon. elle est reconnue (Get-Command, Get-Help) mais r&ea.pond par l'erreur &laquo. L'applet de commande Restart-Computer n'est pas prise en charge par Zero PowerSheller sur OS2-Zero. &raquo.
:p.Dans l'interpr&ea.teur &colon. Get-Help Restart-Computer -Full.
:p.Voir aussi : :link reftype=hd refid=Z_STOP_COMPUTER.Stop-Computer:elink., :link reftype=hd refid=Z_ZSY.Processus et syst&eg.me:elink..
:h3 res=2137 id=Z_STOP_COMPUTER.Stop-Computer
:i1.Stop-Computer
:p.:hp2.Stop-Computer:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Stop-Computer [-Force] [-ComputerName
    <Object>] [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Force:ehp2.
:pd.Force l'op&ea.ration (fichiers cach&ea.s ou en lecture seule, remplacement) (commutateur). Accept&ea., sans effet.
:pt.:hp2.-ComputerName:ehp2.
:pd.Nom de l'ordinateur ; seul l'ordinateur local est pris en charge. Accept&ea., sans effet.
:eparml.
:p.:hp7.Description:ehp7.
:p.Arr&ec.te l'ordinateur (non pris en charge).
:p.Cette applet n'est pas prise en charge dans OS2-Zero &colon. elle est reconnue (Get-Command, Get-Help) mais r&ea.pond par l'erreur &laquo. L'applet de commande Stop-Computer n'est pas prise en charge par Zero PowerSheller sur OS2-Zero. &raquo.
:p.Dans l'interpr&ea.teur &colon. Get-Help Stop-Computer -Full.
:p.Voir aussi : :link reftype=hd refid=Z_RESTART_COMPUTER.Restart-Computer:elink., :link reftype=hd refid=Z_ZSY.Processus et syst&eg.me:elink..
:h2 res=2138 id=Z_ZRE.R&ea.seau et Web
:p.Ping, ports TCP, DNS, configuration IP (TCPIP32.DLL) et requ&ec.tes HTTP ou HTTPS (TLS32.DLL).
:ul compact.
:li.:link reftype=hd refid=Z_TEST_CONNECTION.Test-Connection:elink. &colon. Envoie des &ea.chos ICMP (ping)
:li.:link reftype=hd refid=Z_TEST_NETCONNECTION.Test-NetConnection:elink. &colon. Teste une connexion (ping ou port TCP)
:li.:link reftype=hd refid=Z_RESOLVE_DNSNAME.Resolve-DnsName:elink. &colon. R&ea.sout un nom DNS
:li.:link reftype=hd refid=Z_GET_NETIPADDRESS.Get-NetIPAddress:elink. &colon. Adresses IP de l'ordinateur
:li.:link reftype=hd refid=Z_GET_NETIPCONFIGURATION.Get-NetIPConfiguration:elink. &colon. Configuration IP
:li.:link reftype=hd refid=Z_GET_NETADAPTER.Get-NetAdapter:elink. &colon. Cartes r&ea.seau
:li.:link reftype=hd refid=Z_INVOKE_WEBREQUEST.Invoke-WebRequest:elink. &colon. T&ea.l&ea.charge une page Web (HTTP, HTTPS)
:li.:link reftype=hd refid=Z_INVOKE_RESTMETHOD.Invoke-RestMethod:elink. &colon. Appelle un service Web (JSON converti en objets)
:eul.
:h3 res=2139 id=Z_TEST_CONNECTION.Test-Connection
:i1.Test-Connection
:p.:hp2.Test-Connection:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Test-Connection [[-TargetName] <Object>]
    [-Count <Object>] [-Quiet]
    [-TimeoutSeconds <Object>] [-Delay
    <Object>] [-BufferSize <Object>] [-Ping]
    [-IPv4] [-Source <Object>]
    [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-TargetName:ehp2.
:pd.Adresse IP ou nom de l'ordinateur vis&ea. (alias -ComputerName, -cn ; position 0, re&cc.oit tous les arguments restants).
:pt.:hp2.-Count:ehp2.
:pd.Nombre d'&ea.chos (4 par d&ea.faut).
:pt.:hp2.-Quiet:ehp2.
:pd.Rend seulement $true ou $false (commutateur).
:pt.:hp2.-TimeoutSeconds:ehp2.
:pd.D&ea.lai de chaque &ea.cho.
:pt.:hp2.-Delay:ehp2.
:pd.Secondes entre les &ea.chos.
:pt.:hp2.-BufferSize:ehp2.
:pd.Taille des donn&ea.es envoy&ea.es.
:pt.:hp2.-Ping:ehp2.
:pd.Mode ping (par d&ea.faut) (commutateur).
:pt.:hp2.-IPv4:ehp2.
:pd.IPv4 seulement (commutateur). Accept&ea., sans effet.
:pt.:hp2.-Source:ehp2.
:pd.Ordinateur source.
:eparml.
:p.:hp7.Description:ehp7.
:p.Envoie des &ea.chos ICMP (ping).
:p.Dans l'interpr&ea.teur &colon. Get-Help Test-Connection -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Test-Connection 10.0.2.2 -Count 2
PS C&colon.\> Test-Connection 10.0.2.2 -Quiet
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_TEST_NETCONNECTION.Test-NetConnection:elink., :link reftype=hd refid=Z_RESOLVE_DNSNAME.Resolve-DnsName:elink., :link reftype=hd refid=Z_ZRE.R&ea.seau et Web:elink..
:h3 res=2140 id=Z_TEST_NETCONNECTION.Test-NetConnection
:i1.Test-NetConnection
:i1.tnc (Zero PowerSheller)
:p.:hp2.Test-NetConnection:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Test-NetConnection [[-ComputerName] <Object>]
    [-Port <Object>] [[-CommonTCPPort]
    <Object>] [-InformationLevel <Object>]
    [-TraceRoute] [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. tnc
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-ComputerName:ehp2.
:pd.Ordinateur vis&ea. (adresse ou nom) (alias -RemoteAddress, -cn ; position 0).
:pt.:hp2.-Port:ehp2.
:pd.Port TCP &ag. essayer.
:pt.:hp2.-CommonTCPPort:ehp2.
:pd.Port connu &colon. HTTP, HTTPS, SMB, RDP, WINRM (position 1).
:pt.:hp2.-InformationLevel:ehp2.
:pd.Quiet (rend $true ou $false) ou Detailed.
:pt.:hp2.-TraceRoute:ehp2.
:pd.Trace de la route (commutateur). Accept&ea., sans effet.
:eparml.
:p.:hp7.Description:ehp7.
:p.Teste une connexion (ping ou port TCP).
:p.Dans l'interpr&ea.teur &colon. Get-Help Test-NetConnection -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Test-NetConnection 10.0.2.2
PS C&colon.\> Test-NetConnection 10.0.2.2 -Port 80
PS C&colon.\> tnc example.com HTTPS
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_TEST_CONNECTION.Test-Connection:elink., :link reftype=hd refid=Z_ZRE.R&ea.seau et Web:elink..
:h3 res=2141 id=Z_RESOLVE_DNSNAME.Resolve-DnsName
:i1.Resolve-DnsName
:p.:hp2.Resolve-DnsName:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Resolve-DnsName [[-Name] <Object>] [[-Type]
    <Object>] [-Server <Object>] [-DnsOnly]
    [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Name:ehp2.
:pd.Nom &ag. r&ea.soudre (position 0).
:pt.:hp2.-Type:ehp2.
:pd.Genre d'enregistrement (A, AAAA, MX...) (position 1).
:pt.:hp2.-Server:ehp2.
:pd.Serveur DNS. Accept&ea., sans effet.
:pt.:hp2.-DnsOnly:ehp2.
:pd.DNS seulement (commutateur). Accept&ea., sans effet.
:eparml.
:p.:hp7.Description:ehp7.
:p.R&ea.sout un nom DNS.
:p.Dans l'interpr&ea.teur &colon. Get-Help Resolve-DnsName -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Resolve-DnsName example.com
PS C&colon.\> Resolve-DnsName gladir.com A
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_TEST_CONNECTION.Test-Connection:elink., :link reftype=hd refid=Z_ZRE.R&ea.seau et Web:elink..
:h3 res=2142 id=Z_GET_NETIPADDRESS.Get-NetIPAddress
:i1.Get-NetIPAddress
:p.:hp2.Get-NetIPAddress:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Get-NetIPAddress [[-IPAddress] <Object>]
    [-AddressFamily <Object>] [-InterfaceAlias
    <Object>] [-InterfaceIndex <Object>]
    [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-IPAddress:ehp2.
:pd.Adresse IP (position 0).
:pt.:hp2.-AddressFamily:ehp2.
:pd.IPv4 ou IPv6.
:pt.:hp2.-InterfaceAlias:ehp2.
:pd.Nom de l'interface (eth0).
:pt.:hp2.-InterfaceIndex:ehp2.
:pd.Num&ea.ro de l'interface.
:eparml.
:p.:hp7.Description:ehp7.
:p.Adresses IP de l'ordinateur.
:p.Dans l'interpr&ea.teur &colon. Get-Help Get-NetIPAddress -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-NetIPAddress
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_GET_NETIPCONFIGURATION.Get-NetIPConfiguration:elink., :link reftype=hd refid=Z_GET_NETADAPTER.Get-NetAdapter:elink., :link reftype=hd refid=Z_ZRE.R&ea.seau et Web:elink..
:h3 res=2143 id=Z_GET_NETIPCONFIGURATION.Get-NetIPConfiguration
:i1.Get-NetIPConfiguration
:i1.gip (Zero PowerSheller)
:p.:hp2.Get-NetIPConfiguration:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Get-NetIPConfiguration [[-InterfaceAlias]
    <Object>] [-Detailed] [-All]
    [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. gip
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-InterfaceAlias:ehp2.
:pd.Nom de l'interface (eth0) (position 0).
:pt.:hp2.-Detailed:ehp2.
:pd.Configuration d&ea.taill&ea.e (commutateur).
:pt.:hp2.-All:ehp2.
:pd.Toutes les interfaces (commutateur).
:eparml.
:p.:hp7.Description:ehp7.
:p.Configuration IP.
:p.Dans l'interpr&ea.teur &colon. Get-Help Get-NetIPConfiguration -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-NetIPConfiguration
PS C&colon.\> gip -Detailed
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_GET_NETIPADDRESS.Get-NetIPAddress:elink., :link reftype=hd refid=Z_GET_NETADAPTER.Get-NetAdapter:elink., :link reftype=hd refid=Z_ZRE.R&ea.seau et Web:elink..
:h3 res=2144 id=Z_GET_NETADAPTER.Get-NetAdapter
:i1.Get-NetAdapter
:p.:hp2.Get-NetAdapter:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Get-NetAdapter [[-Name] <Object>] [-Physical]
    [<CommonParameters>]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Name:ehp2.
:pd.Nom de la carte (position 0).
:pt.:hp2.-Physical:ehp2.
:pd.Cartes physiques seulement (commutateur). Accept&ea., sans effet.
:eparml.
:p.:hp7.Description:ehp7.
:p.Cartes r&ea.seau.
:p.Dans l'interpr&ea.teur &colon. Get-Help Get-NetAdapter -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> Get-NetAdapter
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_GET_NETIPCONFIGURATION.Get-NetIPConfiguration:elink., :link reftype=hd refid=Z_ZRE.R&ea.seau et Web:elink..
:h3 res=2145 id=Z_INVOKE_WEBREQUEST.Invoke-WebRequest
:i1.Invoke-WebRequest
:i1.curl (Zero PowerSheller)
:i1.iwr (Zero PowerSheller)
:i1.wget (Zero PowerSheller)
:p.:hp2.Invoke-WebRequest:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Invoke-WebRequest [[-Uri] <Object>] [-Method
    <Object>] [-Body <Object>] [-ContentType
    <Object>] [-Headers <Object>] [-OutFile
    <Object>] [-UseBasicParsing] [-UserAgent
    <Object>] [-TimeoutSec <Object>]
    [-SkipCertificateCheck] [-PassThru]
    [-MaximumRedirection <Object>] [-InFile
    <Object>] [-Form <Object>]
    [-SkipHttpErrorCheck] [-SessionVariable
    <Object>] [-WebSession <Object>]
    [-Credential <Object>]
    [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. curl, iwr, wget
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Uri:ehp2.
:pd.Adresse http&colon.// ou https&colon.// (alias -Url ; position 0).
:pt.:hp2.-Method:ehp2.
:pd.M&ea.thode HTTP (Get, Post, Put, Delete, Head...).
:pt.:hp2.-Body:ehp2.
:pd.Corps de la requ&ec.te.
:pt.:hp2.-ContentType:ehp2.
:pd.Type du corps (application/json...).
:pt.:hp2.-Headers:ehp2.
:pd.En-t&ec.tes (table @{nom=valeur}).
:pt.:hp2.-OutFile:ehp2.
:pd.Enregistre la r&ea.ponse dans ce fichier.
:pt.:hp2.-UseBasicParsing:ehp2.
:pd.Analyse simple (toujours le cas) (commutateur). Accept&ea., sans effet.
:pt.:hp2.-UserAgent:ehp2.
:pd.En-t&ec.te User-Agent.
:pt.:hp2.-TimeoutSec:ehp2.
:pd.D&ea.lai maximal. Accept&ea., sans effet.
:pt.:hp2.-SkipCertificateCheck:ehp2.
:pd.Ne v&ea.rifie pas le certificat du serveur (commutateur). Accept&ea., sans effet.
:pt.:hp2.-PassThru:ehp2.
:pd.Rend aussi l'objet trait&ea. dans le tube (commutateur).
:pt.:hp2.-MaximumRedirection:ehp2.
:pd.Nombre maximal de redirections suivies.
:pt.:hp2.-InFile:ehp2.
:pd.Corps de la requ&ec.te lu dans ce fichier.
:pt.:hp2.-Form:ehp2.
:pd.Champs de formulaire (table).
:pt.:hp2.-SkipHttpErrorCheck:ehp2.
:pd.Une r&ea.ponse 4xx ou 5xx n'est pas une erreur (commutateur).
:pt.:hp2.-SessionVariable:ehp2.
:pd.Variable de session Web. Accept&ea., sans effet.
:pt.:hp2.-WebSession:ehp2.
:pd.Session Web. Accept&ea., sans effet.
:pt.:hp2.-Credential:ehp2.
:pd.Identit&ea.. Accept&ea., sans effet.
:eparml.
:p.:hp7.Description:ehp7.
:p.T&ea.l&ea.charge une page Web (HTTP, HTTPS).
:p.L'objet rendu a les propri&ea.t&ea.s StatusCode, StatusDescription, Content, RawContent, Headers et Links. HTTPS passe par TLS32.DLL.
:p.Dans l'interpr&ea.teur &colon. Get-Help Invoke-WebRequest -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> $r = Invoke-WebRequest http&colon.//10.0.2.2&colon.8000/
PS C&colon.\> $r.StatusCode; $r.Content
PS C&colon.\> Invoke-WebRequest https&colon.//example.com -OutFile C&colon.\PAGE.HTM
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_INVOKE_RESTMETHOD.Invoke-RestMethod:elink., :link reftype=hd refid=Z_ZRE.R&ea.seau et Web:elink..
:h3 res=2146 id=Z_INVOKE_RESTMETHOD.Invoke-RestMethod
:i1.Invoke-RestMethod
:i1.irm (Zero PowerSheller)
:p.:hp2.Invoke-RestMethod:ehp2. (applet de Zero PowerSheller)
:p.:hp7.Syntaxe:ehp7.
:xmp.
Invoke-RestMethod [[-Uri] <Object>] [-Method
    <Object>] [-Body <Object>] [-ContentType
    <Object>] [-Headers <Object>] [-OutFile
    <Object>] [-UseBasicParsing] [-UserAgent
    <Object>] [-TimeoutSec <Object>]
    [-SkipCertificateCheck] [-PassThru]
    [-MaximumRedirection <Object>] [-InFile
    <Object>] [-Form <Object>]
    [-SkipHttpErrorCheck] [-StatusCodeVariable
    <Object>] [-ResponseHeadersVariable
    <Object>] [-SessionVariable <Object>]
    [-WebSession <Object>] [-Credential
    <Object>] [<CommonParameters>]
:exmp.
:p.:hp7.Alias :ehp7. irm
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-Uri:ehp2.
:pd.Adresse http&colon.// ou https&colon.// (alias -Url ; position 0).
:pt.:hp2.-Method:ehp2.
:pd.M&ea.thode HTTP (Get, Post, Put, Delete, Head...).
:pt.:hp2.-Body:ehp2.
:pd.Corps de la requ&ec.te.
:pt.:hp2.-ContentType:ehp2.
:pd.Type du corps (application/json...).
:pt.:hp2.-Headers:ehp2.
:pd.En-t&ec.tes (table @{nom=valeur}).
:pt.:hp2.-OutFile:ehp2.
:pd.Enregistre la r&ea.ponse dans ce fichier.
:pt.:hp2.-UseBasicParsing:ehp2.
:pd.Analyse simple (toujours le cas) (commutateur). Accept&ea., sans effet.
:pt.:hp2.-UserAgent:ehp2.
:pd.En-t&ec.te User-Agent.
:pt.:hp2.-TimeoutSec:ehp2.
:pd.D&ea.lai maximal. Accept&ea., sans effet.
:pt.:hp2.-SkipCertificateCheck:ehp2.
:pd.Ne v&ea.rifie pas le certificat du serveur (commutateur). Accept&ea., sans effet.
:pt.:hp2.-PassThru:ehp2.
:pd.Rend aussi l'objet trait&ea. dans le tube (commutateur).
:pt.:hp2.-MaximumRedirection:ehp2.
:pd.Nombre maximal de redirections suivies.
:pt.:hp2.-InFile:ehp2.
:pd.Corps de la requ&ec.te lu dans ce fichier.
:pt.:hp2.-Form:ehp2.
:pd.Champs de formulaire (table).
:pt.:hp2.-SkipHttpErrorCheck:ehp2.
:pd.Une r&ea.ponse 4xx ou 5xx n'est pas une erreur (commutateur).
:pt.:hp2.-StatusCodeVariable:ehp2.
:pd.Variable qui re&cc.oit le code HTTP.
:pt.:hp2.-ResponseHeadersVariable:ehp2.
:pd.Variable qui re&cc.oit les en-t&ec.tes de la r&ea.ponse.
:pt.:hp2.-SessionVariable:ehp2.
:pd.Variable de session Web. Accept&ea., sans effet.
:pt.:hp2.-WebSession:ehp2.
:pd.Session Web. Accept&ea., sans effet.
:pt.:hp2.-Credential:ehp2.
:pd.Identit&ea.. Accept&ea., sans effet.
:eparml.
:p.:hp7.Description:ehp7.
:p.Appelle un service Web (JSON converti en objets).
:p.Dans l'interpr&ea.teur &colon. Get-Help Invoke-RestMethod -Full.
:p.:hp7.Exemple:ehp7.
:xmp.
PS C&colon.\> $d = Invoke-RestMethod http&colon.//10.0.2.2&colon.8000/donnees.json
PS C&colon.\> $d.nom
PS C&colon.\> Invoke-RestMethod -Uri http&colon.//serveur/api -Method Post -Body (@{a=1} |
>> ConvertTo-Json) -ContentType application/json
:exmp.
:p.Voir aussi : :link reftype=hd refid=Z_INVOKE_WEBREQUEST.Invoke-WebRequest:elink., :link reftype=hd refid=Z_CONVERTFROM_JSON.ConvertFrom-Json:elink., :link reftype=hd refid=Z_ZRE.R&ea.seau et Web:elink..
:h1 res=3001 id=OS9_CMDS.Commandes d'OS-9
:i1.OS-9 (commandes)
:i1.commandes d'OS-9
:p.OS9.EXE (dossier Developer Kit) est un terminal OS-9 &colon. un &ea.mulateur du 6809, un noyau OS-9 Level I (ou Level II avec /L2) et son shell, r&ea.&ea.crits en Pascal. Cette partie d&ea.crit les commandes reconnues par le shell (fonction ShExec d'APPS/OS9.PAS) &colon. commandes du shell, utilitaires, commandes propres &ag. OS2-Zero, commandes de Level II et programmes d'exemple pour le 6809.
:p.:hp7.Lancer OS-9:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.OS9:ehp2.
:pd.terminal OS-9 Level I dans une fen&ec.tre
:pt.:hp2.OS9 /PLEIN:ehp2.
:pd.en plein &ea.cran (Alt+F4 ou bye &colon. quitter)
:pt.:hp2.OS9 image.OS9:ehp2.
:pd.monte l'image RBF sur /D1 (.OS9, .DSK, .VDK)
:pt.:hp2.OS9 module:ehp2.
:pd.charge et ex&ea.cute un module OS-9
:pt.:hp2.OS9 /32 ou /80:ehp2.
:pd.&ea.cran de 32 x 16 (VDG du CoCo) ou de 80 x 24
:pt.:hp2.OS9 /VERT ou /BLANC:ehp2.
:pd.couleurs de l'&ea.cran
:pt.:hp2.OS9 /L2 [/PLEIN]:ehp2.
:pd.OS-9 Level II du CoCo 3 et Multi-Vue (gshell)
:pt.:hp2.OS9 /TEST "c1|c2":ehp2.
:pd.essai sans fen&ec.tre, &ea.cran &ea.crit sur COM1
:eparml.
:p.Le disque /D0 est l'image C&colon.\OS9\D0.OS9 (C&colon.\OS9\D0L2.OS9 en Level II), cr&ea.&ea.e au premier lancement avec les r&ea.pertoires CMDS, SRC, SYS et DEFS et le fichier de proc&ea.dure startup, ex&ea.cut&ea. au d&ea.marrage. /D1 &ag. /D3 re&cc.oivent d'autres images (mount).
:p.:hp7.Lignes de commandes:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.cmd params:ehp2.
:pd.commande et ses param&eg.tres, s&ea.par&ea.s par des espaces
:pt.:hp2.c1 ; c2:ehp2.
:pd.ex&ea.cute c1 puis c2
:pt.:hp2.cmd &amp.:ehp2.
:pd.ex&ea.cute en arri&eg.re-plan (affiche &amp.nnn, num&ea.ro du processus)
:pt.:hp2.c1 ! c2:ehp2.
:pd.tube &colon. la sortie de c1 est l'entr&ea.e de c2 (8 commandes au plus)
:pt.:hp2.<fichier:ehp2.
:pd.entr&ea.e standard lue dans le fichier
:pt.:hp2.>fichier:ehp2.
:pd.sortie standard &ea.crite dans le fichier
:pt.:hp2.>>fichier:ehp2.
:pd.sortie d'erreur &ea.crite dans le fichier (convention d'OS-9)
:pt.:hp2.#nK, #n:ehp2.
:pd.m&ea.moire donn&ea.e au processus &colon. n Ko, ou n pages de 256 octets
:pt.:hp2.* texte:ehp2.
:pd.commentaire
:eparml.
:p.Une commande est cherch&ea.e parmi les commandes du shell, les modules d&ea.j&ag. en m&ea.moire, les utilitaires int&ea.gr&ea.s, puis dans le r&ea.pertoire d'ex&ea.cution, le r&ea.pertoire de donn&ea.es et en dernier lieu /D0/CMDS &colon. un module OS-9 (en-t&ec.te 87CDh) y est charg&ea. et ex&ea.cut&ea., un fichier texte est ex&ea.cut&ea. comme fichier de proc&ea.dure. Une erreur s'affiche sous la forme ERROR #nnn (printerr donne le texte).
:p.:hp7.&Ea.dition de la ligne:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.Retour arri&eg.re:ehp2.
:pd.efface le caract&eg.re pr&ea.c&ea.dent
:pt.:hp2.Ctrl+X:ehp2.
:pd.efface la ligne
:pt.:hp2.Ctrl+A:ehp2.
:pd.r&ea.p&eg.te la derni&eg.re ligne
:pt.:hp2.Ctrl+D:ehp2.
:pd.r&ea.affiche la ligne
:pt.:hp2.&Ea.chap:ehp2.
:pd.fin de fichier
:pt.:hp2.Ctrl+C, Ctrl+E:ehp2.
:pd.interrompent le programme en cours
:eparml.
:p.:hp7.Les parties:ehp7.
:ul compact.
:li.:link reftype=hd refid=O_OSH.Commandes du shell:elink. &colon. 10 commandes
:li.:link reftype=hd refid=O_OUT.Utilitaires:elink. &colon. 28 commandes
:li.:link reftype=hd refid=O_OZE.Commandes propres &ag. OS2-Zero:elink. &colon. 4 commandes
:li.:link reftype=hd refid=O_OL2.OS-9 Level II:elink. &colon. 2 commandes
:li.:link reftype=hd refid=O_OEX.Programmes d'exemple:elink. &colon. 7 commandes
:eul.
:h2 res=3002 id=O_OSH.Commandes du shell
:p.Commandes ex&ea.cut&ea.es par le shell lui-m&ec.me (comme dans OS-9 &colon. elles changent l'&ea.tat du shell).
:ul compact.
:li.:link reftype=hd refid=O_CHD.chd:elink. &colon. Change le r&ea.pertoire de donn&ea.es du shell
:li.:link reftype=hd refid=O_CHX.chx:elink. &colon. Change le r&ea.pertoire d'ex&ea.cution
:li.:link reftype=hd refid=O_EX.ex:elink. &colon. Ex&ea.cute la commande &ag. la place du shell
:li.:link reftype=hd refid=O_KILL.kill:elink. &colon. Envoie le signal d'arr&ec.t (S$Kill) &ag. un processus
:li.:link reftype=hd refid=O_SETPR.setpr:elink. &colon. Change la priorit&ea. d'un processus
:li.:link reftype=hd refid=O_W.w:elink. &colon. Attend la fin d'un des processus lanc&ea.s en arri&eg.re-plan (&amp.)
:li.:link reftype=hd refid=O_P.p:elink. &colon. Active ou d&ea.sactive l'invite du shell (utile dans un fichier de proc&ea.dure)
:li.:link reftype=hd refid=O_T.t:elink. &colon. Active ou d&ea.sactive l'&ea.cho des lignes de commandes, pour suivre un fichier de proc&ea.dure
:li.:link reftype=hd refid=O_X.x:elink. &colon. Choisit le comportement du shell apr&eg.s une commande en erreur dans un fichier de proc&ea.dure
:li.:link reftype=hd refid=O_STAR.*:elink. &colon. Une ligne qui commence par * est un commentaire
:eul.
:h3 res=3003 id=O_CHD.chd
:i1.chd (OS-9)
:p.:hp2.chd:ehp2. (commande du shell d'OS-9)
:p.:hp7.Syntaxe:ehp7.
:xmp.
chd chemin
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.chemin:ehp2.
:pd.nouveau r&ea.pertoire de donn&ea.es (/D0, /D1/SRC, .., SRC)
:eparml.
:p.:hp7.Description:ehp7.
:p.Change le r&ea.pertoire de donn&ea.es du shell &colon. celui o&ug. les commandes cherchent les fichiers donn&ea.s par un nom relatif.
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. chd /D0/SRC
OS9&colon. chd ..
OS9&colon. chd /D1
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_CHX.chx:elink., :link reftype=hd refid=O_PWD.pwd:elink., :link reftype=hd refid=O_DIR.dir:elink., :link reftype=hd refid=O_OSH.Commandes du shell:elink..
:h3 res=3004 id=O_CHX.chx
:i1.chx (OS-9)
:p.:hp2.chx:ehp2. (commande du shell d'OS-9)
:p.:hp7.Syntaxe:ehp7.
:xmp.
chx chemin
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.chemin:ehp2.
:pd.nouveau r&ea.pertoire d'ex&ea.cution (/D0/CMDS par d&ea.faut)
:eparml.
:p.:hp7.Description:ehp7.
:p.Change le r&ea.pertoire d'ex&ea.cution &colon. celui o&ug. le shell cherche les modules et les fichiers de proc&ea.dure &ag. lancer.
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. chx /D1/CMDS
OS9&colon. chx /D0/CMDS
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_CHD.chd:elink., :link reftype=hd refid=O_PXD.pxd:elink., :link reftype=hd refid=O_LOAD.load:elink., :link reftype=hd refid=O_OSH.Commandes du shell:elink..
:h3 res=3005 id=O_EX.ex
:i1.ex (OS-9)
:p.:hp2.ex:ehp2. (commande du shell d'OS-9)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ex [commande [param&eg.tres]]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.commande:ehp2.
:pd.programme qui remplace le shell
:eparml.
:p.:hp7.Description:ehp7.
:p.Ex&ea.cute la commande &ag. la place du shell &colon. le shell se termine quand elle finit. Sans commande, ex termine le shell (comme bye).
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. ex bonjour
OS9&colon. ex
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_BYE.bye:elink., :link reftype=hd refid=O_OSH.Commandes du shell:elink..
:h3 res=3006 id=O_KILL.kill
:i1.kill (OS-9)
:p.:hp2.kill:ehp2. (commande du shell d'OS-9)
:p.:hp7.Syntaxe:ehp7.
:xmp.
kill num&ea.ro
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.num&ea.ro:ehp2.
:pd.num&ea.ro du processus (donn&ea. par procs ou par &amp. au lancement)
:eparml.
:p.:hp7.Description:ehp7.
:p.Envoie le signal d'arr&ec.t (S$Kill) &ag. un processus. Les processus 1 et 2 (SysGo et le shell) ne peuvent pas &ec.tre arr&ec.t&ea.s (ERROR #224).
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. compte 1000 &amp.
OS9&colon. kill 3
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_PROCS.procs:elink., :link reftype=hd refid=O_W.w:elink., :link reftype=hd refid=O_SETPR.setpr:elink., :link reftype=hd refid=O_OSH.Commandes du shell:elink..
:h3 res=3007 id=O_SETPR.setpr
:i1.setpr (OS-9)
:p.:hp2.setpr:ehp2. (commande du shell d'OS-9)
:p.:hp7.Syntaxe:ehp7.
:xmp.
setpr num&ea.ro priorit&ea.
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.num&ea.ro:ehp2.
:pd.num&ea.ro du processus
:pt.:hp2.priorit&ea.:ehp2.
:pd.1 &ag. 255 (128 par d&ea.faut)
:eparml.
:p.:hp7.Description:ehp7.
:p.Change la priorit&ea. d'un processus &colon. l'ordonnanceur donne plus de tranches de temps aux processus de priorit&ea. &ea.lev&ea.e. La priorit&ea. des processus 1 et 2 (SysGo et le shell) ne peut pas &ec.tre chang&ea.e (ERROR #224).
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. setpr 3 200
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_PROCS.procs:elink., :link reftype=hd refid=O_KILL.kill:elink., :link reftype=hd refid=O_OSH.Commandes du shell:elink..
:h3 res=3008 id=O_W.w
:i1.w (OS-9)
:p.:hp2.w:ehp2. (commande du shell d'OS-9)
:p.:hp7.Syntaxe:ehp7.
:xmp.
w
wait
:exmp.
:p.:hp7.Description:ehp7.
:p.Attend la fin d'un des processus lanc&ea.s en arri&eg.re-plan (&amp.).
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. compte 50 &amp.
OS9&colon. w
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_KILL.kill:elink., :link reftype=hd refid=O_PROCS.procs:elink., :link reftype=hd refid=O_OSH.Commandes du shell:elink..
:h3 res=3009 id=O_P.p
:i1.p (OS-9)
:p.:hp2.p:ehp2. (commande du shell d'OS-9)
:p.:hp7.Syntaxe:ehp7.
:xmp.
p
-p
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.p:ehp2.
:pd.affiche l'invite OS9&colon. (par d&ea.faut)
:pt.:hp2.-p:ehp2.
:pd.n'affiche plus l'invite
:eparml.
:p.:hp7.Description:ehp7.
:p.Active ou d&ea.sactive l'invite du shell (utile dans un fichier de proc&ea.dure).
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. -p
OS9&colon. p
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_T.t:elink., :link reftype=hd refid=O_X.x:elink., :link reftype=hd refid=O_OSH.Commandes du shell:elink..
:h3 res=3010 id=O_T.t
:i1.t (OS-9)
:p.:hp2.t:ehp2. (commande du shell d'OS-9)
:p.:hp7.Syntaxe:ehp7.
:xmp.
t
-t
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.t:ehp2.
:pd.chaque ligne de commande est r&ea.affich&ea.e avant son ex&ea.cution
:pt.:hp2.-t:ehp2.
:pd.pas d'&ea.cho (par d&ea.faut)
:eparml.
:p.:hp7.Description:ehp7.
:p.Active ou d&ea.sactive l'&ea.cho des lignes de commandes, pour suivre un fichier de proc&ea.dure.
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. t
OS9&colon. startup
OS9&colon. -t
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_P.p:elink., :link reftype=hd refid=O_X.x:elink., :link reftype=hd refid=O_OSH.Commandes du shell:elink..
:h3 res=3011 id=O_X.x
:i1.x (OS-9)
:p.:hp2.x:ehp2. (commande du shell d'OS-9)
:p.:hp7.Syntaxe:ehp7.
:xmp.
x
-x
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.x:ehp2.
:pd.une erreur arr&ec.te le fichier de proc&ea.dure en cours (par d&ea.faut)
:pt.:hp2.-x:ehp2.
:pd.une erreur n'arr&ec.te pas le fichier de proc&ea.dure
:eparml.
:p.:hp7.Description:ehp7.
:p.Choisit le comportement du shell apr&eg.s une commande en erreur dans un fichier de proc&ea.dure.
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. -x
OS9&colon. del ANCIEN
OS9&colon. x
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_T.t:elink., :link reftype=hd refid=O_P.p:elink., :link reftype=hd refid=O_OSH.Commandes du shell:elink..
:h3 res=3012 id=O_STAR.*
:i1.* (OS-9)
:p.:hp2.*:ehp2. (commande du shell d'OS-9)
:p.:hp7.Syntaxe:ehp7.
:xmp.
* commentaire
:exmp.
:p.:hp7.Description:ehp7.
:p.Une ligne qui commence par * est un commentaire &colon. le shell l'ignore (sert dans les fichiers de proc&ea.dure comme /D0/startup).
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. * Ce fichier est lu au demarrage
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_BUILD.build:elink., :link reftype=hd refid=O_OSH.Commandes du shell:elink..
:h2 res=3013 id=O_OUT.Utilitaires
:p.Utilitaires d'OS-9 r&ea.&ea.crits en Pascal dans OS9.EXE ; en Level II, /D0/CMDS contient aussi un module pour chacun d'eux.
:ul compact.
:li.:link reftype=hd refid=O_ATTR.attr:elink. &colon. Affiche ou change les attributs d'un fichier RBF
:li.:link reftype=hd refid=O_BUILD.build:elink. &colon. Cr&ea.e un fichier texte &ag. partir des lignes tap&ea.es au clavier
:li.:link reftype=hd refid=O_CMP.cmp:elink. &colon. Compare deux fichiers octet par octet
:li.:link reftype=hd refid=O_COPY.copy:elink. &colon. Copie un fichier, sur le m&ec.me disque ou d'une image &ag. une autre
:li.:link reftype=hd refid=O_DATE.date:elink. &colon. Affiche la date de l'horloge d'OS-9 (et l'heure avec t)
:li.:link reftype=hd refid=O_DEL.del:elink. &colon. Supprime des fichiers (pas les r&ea.pertoires
:li.:link reftype=hd refid=O_DELDIR.deldir:elink. &colon. Supprime un r&ea.pertoire et tout ce qu'il contient (affiche Deleting directory file&colon. nom)
:li.:link reftype=hd refid=O_DIR.dir:elink. &colon. Affiche le contenu d'un r&ea.pertoire, en colonnes ou en liste d&ea.taill&ea.e
:li.:link reftype=hd refid=O_DISPLAY.display:elink. &colon. Envoie des octets sur la sortie standard
:li.:link reftype=hd refid=O_DUMP.dump:elink. &colon. Affiche le contenu d'un fichier en hexad&ea.cimal et en caract&eg.res, 16 octets par ligne
:li.:link reftype=hd refid=O_ECHO.echo:elink. &colon. &Ea.crit le texte sur la sortie standard
:li.:link reftype=hd refid=O_FREE.free:elink. &colon. Affiche le nom du disque, sa date de cr&ea.ation, sa capacit&ea. (secteurs et taille des groupes), le nombre de secteurs libres et le plus grand bloc libre
:li.:link reftype=hd refid=O_IDENT.ident:elink. &colon. Affiche l'en-t&ec.te des modules OS-9 d'un fichier
:li.:link reftype=hd refid=O_LINK.link:elink. &colon. Augmente le compte de liens d'un module d&ea.j&ag. en m&ea.moire, pour qu'il y reste
:li.:link reftype=hd refid=O_LIST.list:elink. &colon. Affiche le contenu de fichiers texte
:li.:link reftype=hd refid=O_LOAD.load:elink. &colon. Charge en m&ea.moire les modules d'un fichier (cherch&ea. dans le r&ea.pertoire d'ex&ea.cution, puis de donn&ea.es), sans les ex&ea.cuter
:li.:link reftype=hd refid=O_MAKDIR.makdir:elink. &colon. Cr&ea.e un r&ea.pertoire
:li.:link reftype=hd refid=O_MDIR.mdir:elink. &colon. Affiche le r&ea.pertoire des modules en m&ea.moire
:li.:link reftype=hd refid=O_MERGE.merge:elink. &colon. &Ea.crit les fichiers l'un apr&eg.s l'autre sur la sortie standard ; avec >, les r&ea.unit dans un fichier
:li.:link reftype=hd refid=O_PRINTERR.printerr:elink. &colon. Les messages d'erreur sont ensuite affich&ea.s en entier (texte de /D0/SYS/errmsg) au lieu du seul num&ea.ro ERROR #nnn
:li.:link reftype=hd refid=O_PROCS.procs:elink. &colon. Liste les processus
:li.:link reftype=hd refid=O_PWD.pwd:elink. &colon. Affiche le r&ea.pertoire de donn&ea.es
:li.:link reftype=hd refid=O_PXD.pxd:elink. &colon. Affiche le r&ea.pertoire d'ex&ea.cution
:li.:link reftype=hd refid=O_RENAME.rename:elink. &colon. Renomme un fichier ou un r&ea.pertoire
:li.:link reftype=hd refid=O_SETIME.setime:elink. &colon. R&eg.gle l'horloge d'OS-9 (celle de l'&ea.mulateur ; l'horloge d'OS2-Zero ne change pas)
:li.:link reftype=hd refid=O_SLEEP.sleep:elink. &colon. Attend n tops d'horloge
:li.:link reftype=hd refid=O_TMODE.tmode:elink. &colon. Affiche (sans argument) ou change les options du terminal (descripteur de chemin de SCF)
:li.:link reftype=hd refid=O_UNLINK.unlink:elink. &colon. Diminue le compte de liens d'un module ; &ag. z&ea.ro, le module est retir&ea. de la m&ea.moire
:eul.
:h3 res=3014 id=O_ATTR.attr
:i1.attr (OS-9)
:p.:hp2.attr:ehp2. (utilitaire d'OS-9)
:p.:hp7.Syntaxe:ehp7.
:xmp.
attr fichier [-a] [[-]r] [[-]w] [[-]e] [[-]pr]
    [[-]pw] [[-]pe] [[-]s]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.r w e:ehp2.
:pd.lecture, &ea.criture, ex&ea.cution pour le propri&ea.taire
:pt.:hp2.pr pw pe:ehp2.
:pd.lecture, &ea.criture, ex&ea.cution pour les autres (public)
:pt.:hp2.s:ehp2.
:pd.partageable (single user &colon. non)
:pt.:hp2.-lettre:ehp2.
:pd.retire l'attribut
:pt.:hp2.-a:ehp2.
:pd.n'affiche pas les attributs
:eparml.
:p.:hp7.Description:ehp7.
:p.Affiche ou change les attributs d'un fichier RBF. Sans option, affiche les attributs (d s pe pw pr e w r).
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. attr LisezMoi
OS9&colon. attr bonjour e pe
OS9&colon. attr notes -w
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_DIR.dir:elink., :link reftype=hd refid=O_OUT.Utilitaires:elink..
:h3 res=3015 id=O_BUILD.build
:i1.build (OS-9)
:p.:hp2.build:ehp2. (utilitaire d'OS-9)
:p.:hp7.Syntaxe:ehp7.
:xmp.
build fichier
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.fichier:ehp2.
:pd.fichier texte cr&ea.&ea. dans le r&ea.pertoire de donn&ea.es
:eparml.
:p.:hp7.Description:ehp7.
:p.Cr&ea.e un fichier texte &ag. partir des lignes tap&ea.es au clavier &colon. chaque ligne est demand&ea.e par l'invite ? ; une ligne vide termine le fichier.
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. build notes
OS9&colon. build /D0/startup
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_LIST.list:elink., :link reftype=hd refid=O_MERGE.merge:elink., :link reftype=hd refid=O_OUT.Utilitaires:elink..
:h3 res=3016 id=O_CMP.cmp
:i1.cmp (OS-9)
:p.:hp2.cmp:ehp2. (utilitaire d'OS-9)
:p.:hp7.Syntaxe:ehp7.
:xmp.
cmp fichier1 fichier2
:exmp.
:p.:hp7.Description:ehp7.
:p.Compare deux fichiers octet par octet &colon. liste les diff&ea.rences (position en hexad&ea.cimal et en d&ea.cimal, octet de chaque fichier ; 40 au plus), le nombre d'octets compar&ea.s et diff&ea.rents, et indique le plus long.
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. cmp bonjour /D1/CMDS/bonjour
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_DUMP.dump:elink., :link reftype=hd refid=O_OUT.Utilitaires:elink..
:h3 res=3017 id=O_COPY.copy
:i1.copy (OS-9)
:p.:hp2.copy:ehp2. (utilitaire d'OS-9)
:p.:hp7.Syntaxe:ehp7.
:xmp.
copy source destination
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.source:ehp2.
:pd.fichier copi&ea.
:pt.:hp2.destination:ehp2.
:pd.nouveau fichier (il ne doit pas exister)
:eparml.
:p.:hp7.Description:ehp7.
:p.Copie un fichier, sur le m&ec.me disque ou d'une image &ag. une autre.
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. copy LisezMoi /D1/LisezMoi
OS9&colon. copy /D0/CMDS/bonjour /D1/CMDS/bonjour
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_DEL.del:elink., :link reftype=hd refid=O_RENAME.rename:elink., :link reftype=hd refid=O_MERGE.merge:elink., :link reftype=hd refid=O_OUT.Utilitaires:elink..
:h3 res=3018 id=O_DATE.date
:i1.date (OS-9)
:p.:hp2.date:ehp2. (utilitaire d'OS-9)
:p.:hp7.Syntaxe:ehp7.
:xmp.
date [t]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.t:ehp2.
:pd.ajoute l'heure
:eparml.
:p.:hp7.Description:ehp7.
:p.Affiche la date de l'horloge d'OS-9 (et l'heure avec t).
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. date
OS9&colon. date t
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_SETIME.setime:elink., :link reftype=hd refid=O_OUT.Utilitaires:elink..
:h3 res=3019 id=O_DEL.del
:i1.del (OS-9)
:p.:hp2.del:ehp2. (utilitaire d'OS-9)
:p.:hp7.Syntaxe:ehp7.
:xmp.
del [-x] fichier ...
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-x:ehp2.
:pd.les noms sont cherch&ea.s dans le r&ea.pertoire d'ex&ea.cution
:eparml.
:p.:hp7.Description:ehp7.
:p.Supprime des fichiers (pas les r&ea.pertoires &colon. voir deldir).
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. del notes
OS9&colon. del -x vieux
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_DELDIR.deldir:elink., :link reftype=hd refid=O_COPY.copy:elink., :link reftype=hd refid=O_OUT.Utilitaires:elink..
:h3 res=3020 id=O_DELDIR.deldir
:i1.deldir (OS-9)
:p.:hp2.deldir:ehp2. (utilitaire d'OS-9)
:p.:hp7.Syntaxe:ehp7.
:xmp.
deldir r&ea.pertoire
:exmp.
:p.:hp7.Description:ehp7.
:p.Supprime un r&ea.pertoire et tout ce qu'il contient (affiche Deleting directory file&colon. nom).
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. deldir ESSAI
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_MAKDIR.makdir:elink., :link reftype=hd refid=O_DEL.del:elink., :link reftype=hd refid=O_OUT.Utilitaires:elink..
:h3 res=3021 id=O_DIR.dir
:i1.dir (OS-9)
:p.:hp2.dir:ehp2. (utilitaire d'OS-9)
:p.:hp7.Syntaxe:ehp7.
:xmp.
dir [e] [x] [chemin]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.e:ehp2.
:pd.liste d&ea.taill&ea.e &colon. propri&ea.taire, date de modification, attributs, secteur, taille
:pt.:hp2.x:ehp2.
:pd.liste le r&ea.pertoire d'ex&ea.cution
:pt.:hp2.chemin:ehp2.
:pd.r&ea.pertoire &ag. lister (sinon le r&ea.pertoire de donn&ea.es)
:eparml.
:p.:hp7.Description:ehp7.
:p.Affiche le contenu d'un r&ea.pertoire, en colonnes ou en liste d&ea.taill&ea.e. Comme dans OS-9, les options s'&ea.crivent sans tiret.
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. dir
OS9&colon. dir e
OS9&colon. dir x
OS9&colon. dir /D1/CMDS
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_CHD.chd:elink., :link reftype=hd refid=O_MDIR.mdir:elink., :link reftype=hd refid=O_FREE.free:elink., :link reftype=hd refid=O_OUT.Utilitaires:elink..
:h3 res=3022 id=O_DISPLAY.display
:i1.display (OS-9)
:p.:hp2.display:ehp2. (utilitaire d'OS-9)
:p.:hp7.Syntaxe:ehp7.
:xmp.
display hh [hh ...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.hh:ehp2.
:pd.octet en hexad&ea.cimal (32 au plus)
:eparml.
:p.:hp7.Description:ehp7.
:p.Envoie des octets sur la sortie standard &colon. sert &ag. envoyer les codes de commande de l'&ea.cran (0C efface l'&ea.cran, 07 sonne...).
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. display 0C
OS9&colon. display 07
OS9&colon. display 48 45 4C 4C 4F 0D
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_ECHO.echo:elink., :link reftype=hd refid=O_TMODE.tmode:elink., :link reftype=hd refid=O_OUT.Utilitaires:elink..
:h3 res=3023 id=O_DUMP.dump
:i1.dump (OS-9)
:p.:hp2.dump:ehp2. (utilitaire d'OS-9)
:p.:hp7.Syntaxe:ehp7.
:xmp.
dump fichier
:exmp.
:p.:hp7.Description:ehp7.
:p.Affiche le contenu d'un fichier en hexad&ea.cimal et en caract&eg.res, 16 octets par ligne.
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. dump bonjour
OS9&colon. dump /D0/SYS/errmsg
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_IDENT.ident:elink., :link reftype=hd refid=O_CMP.cmp:elink., :link reftype=hd refid=O_LIST.list:elink., :link reftype=hd refid=O_OUT.Utilitaires:elink..
:h3 res=3024 id=O_ECHO.echo
:i1.echo (OS-9)
:p.:hp2.echo:ehp2. (utilitaire d'OS-9)
:p.:hp7.Syntaxe:ehp7.
:xmp.
echo texte
:exmp.
:p.:hp7.Description:ehp7.
:p.&Ea.crit le texte sur la sortie standard.
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. echo Bonjour OS-9
OS9&colon. echo debut >journal
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_DISPLAY.display:elink., :link reftype=hd refid=O_LIST.list:elink., :link reftype=hd refid=O_OUT.Utilitaires:elink..
:h3 res=3025 id=O_FREE.free
:i1.free (OS-9)
:p.:hp2.free:ehp2. (utilitaire d'OS-9)
:p.:hp7.Syntaxe:ehp7.
:xmp.
free [unit&ea.]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.unit&ea.:ehp2.
:pd./D0 &ag. /D3 (l'unit&ea. du r&ea.pertoire de donn&ea.es par d&ea.faut)
:eparml.
:p.:hp7.Description:ehp7.
:p.Affiche le nom du disque, sa date de cr&ea.ation, sa capacit&ea. (secteurs et taille des groupes), le nombre de secteurs libres et le plus grand bloc libre.
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. free
OS9&colon. free /D1
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_DIR.dir:elink., :link reftype=hd refid=O_MOUNT.mount:elink., :link reftype=hd refid=O_OUT.Utilitaires:elink..
:h3 res=3026 id=O_IDENT.ident
:i1.ident (OS-9)
:p.:hp2.ident:ehp2. (utilitaire d'OS-9)
:p.:hp7.Syntaxe:ehp7.
:xmp.
ident [-m] [-s] fichier
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-m:ehp2.
:pd.le nom est celui d'un module en m&ea.moire
:pt.:hp2.-s:ehp2.
:pd.une ligne par module (&ea.dition, type, attributs, CRC, nom)
:eparml.
:p.:hp7.Description:ehp7.
:p.Affiche l'en-t&ec.te des modules OS-9 d'un fichier &colon. taille, CRC (Good ou Bad), parit&ea., adresse d'ex&ea.cution, taille des donn&ea.es, &ea.dition, type, langage, attributs.
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. ident bonjour
OS9&colon. ident -s /D0/CMDS/table
OS9&colon. ident -m bonjour
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_MDIR.mdir:elink., :link reftype=hd refid=O_LOAD.load:elink., :link reftype=hd refid=O_DUMP.dump:elink., :link reftype=hd refid=O_OUT.Utilitaires:elink..
:h3 res=3027 id=O_LINK.link
:i1.link (OS-9)
:p.:hp2.link:ehp2. (utilitaire d'OS-9)
:p.:hp7.Syntaxe:ehp7.
:xmp.
link module ...
:exmp.
:p.:hp7.Description:ehp7.
:p.Augmente le compte de liens d'un module d&ea.j&ag. en m&ea.moire, pour qu'il y reste.
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. load bonjour
OS9&colon. link bonjour
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_UNLINK.unlink:elink., :link reftype=hd refid=O_LOAD.load:elink., :link reftype=hd refid=O_MDIR.mdir:elink., :link reftype=hd refid=O_OUT.Utilitaires:elink..
:h3 res=3028 id=O_LIST.list
:i1.list (OS-9)
:p.:hp2.list:ehp2. (utilitaire d'OS-9)
:p.:hp7.Syntaxe:ehp7.
:xmp.
list fichier ...
:exmp.
:p.:hp7.Description:ehp7.
:p.Affiche le contenu de fichiers texte.
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. list LisezMoi
OS9&colon. list /D0/startup
OS9&colon. list LisezMoi ! majus
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_DUMP.dump:elink., :link reftype=hd refid=O_BUILD.build:elink., :link reftype=hd refid=O_MERGE.merge:elink., :link reftype=hd refid=O_OUT.Utilitaires:elink..
:h3 res=3029 id=O_LOAD.load
:i1.load (OS-9)
:p.:hp2.load:ehp2. (utilitaire d'OS-9)
:p.:hp7.Syntaxe:ehp7.
:xmp.
load fichier
:exmp.
:p.:hp7.Description:ehp7.
:p.Charge en m&ea.moire les modules d'un fichier (cherch&ea. dans le r&ea.pertoire d'ex&ea.cution, puis de donn&ea.es), sans les ex&ea.cuter.
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. load /D1/CMDS/outil
OS9&colon. mdir
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_LINK.link:elink., :link reftype=hd refid=O_UNLINK.unlink:elink., :link reftype=hd refid=O_MDIR.mdir:elink., :link reftype=hd refid=O_OUT.Utilitaires:elink..
:h3 res=3030 id=O_MAKDIR.makdir
:i1.makdir (OS-9)
:p.:hp2.makdir:ehp2. (utilitaire d'OS-9)
:p.:hp7.Syntaxe:ehp7.
:xmp.
makdir r&ea.pertoire
:exmp.
:p.:hp7.Description:ehp7.
:p.Cr&ea.e un r&ea.pertoire.
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. makdir ESSAI
OS9&colon. makdir /D1/SRC
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_DELDIR.deldir:elink., :link reftype=hd refid=O_CHD.chd:elink., :link reftype=hd refid=O_OUT.Utilitaires:elink..
:h3 res=3031 id=O_MDIR.mdir
:i1.mdir (OS-9)
:p.:hp2.mdir:ehp2. (utilitaire d'OS-9)
:p.:hp7.Syntaxe:ehp7.
:xmp.
mdir [e]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.e:ehp2.
:pd.liste d&ea.taill&ea.e &colon. adresse, taille, type, r&ea.vision, nombre de liens, nom
:eparml.
:p.:hp7.Description:ehp7.
:p.Affiche le r&ea.pertoire des modules en m&ea.moire.
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. mdir
OS9&colon. mdir e
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_LOAD.load:elink., :link reftype=hd refid=O_LINK.link:elink., :link reftype=hd refid=O_IDENT.ident:elink., :link reftype=hd refid=O_OUT.Utilitaires:elink..
:h3 res=3032 id=O_MERGE.merge
:i1.merge (OS-9)
:p.:hp2.merge:ehp2. (utilitaire d'OS-9)
:p.:hp7.Syntaxe:ehp7.
:xmp.
merge fichier ...
:exmp.
:p.:hp7.Description:ehp7.
:p.&Ea.crit les fichiers l'un apr&eg.s l'autre sur la sortie standard ; avec >, les r&ea.unit dans un fichier.
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. merge partie1 partie2 >tout
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_LIST.list:elink., :link reftype=hd refid=O_COPY.copy:elink., :link reftype=hd refid=O_OUT.Utilitaires:elink..
:h3 res=3033 id=O_PRINTERR.printerr
:i1.printerr (OS-9)
:p.:hp2.printerr:ehp2. (utilitaire d'OS-9)
:p.:hp7.Syntaxe:ehp7.
:xmp.
printerr
:exmp.
:p.:hp7.Description:ehp7.
:p.Les messages d'erreur sont ensuite affich&ea.s en entier (texte de /D0/SYS/errmsg) au lieu du seul num&ea.ro ERROR #nnn.
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. printerr
OS9&colon. del inexistant
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_HELP.help:elink., :link reftype=hd refid=O_OUT.Utilitaires:elink..
:h3 res=3034 id=O_PROCS.procs
:i1.procs (OS-9)
:p.:hp2.procs:ehp2. (utilitaire d'OS-9)
:p.:hp7.Syntaxe:ehp7.
:xmp.
procs
:exmp.
:p.:hp7.Description:ehp7.
:p.Liste les processus &colon. utilisateur, num&ea.ro, p&eg.re, priorit&ea., &ea.tat (actv, wait, slep, i/o, dead), m&ea.moire en pages de 256 octets et module principal.
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. procs
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_KILL.kill:elink., :link reftype=hd refid=O_SETPR.setpr:elink., :link reftype=hd refid=O_W.w:elink., :link reftype=hd refid=O_OUT.Utilitaires:elink..
:h3 res=3035 id=O_PWD.pwd
:i1.pwd (OS-9)
:p.:hp2.pwd:ehp2. (utilitaire d'OS-9)
:p.:hp7.Syntaxe:ehp7.
:xmp.
pwd
:exmp.
:p.:hp7.Description:ehp7.
:p.Affiche le r&ea.pertoire de donn&ea.es.
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. pwd
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_PXD.pxd:elink., :link reftype=hd refid=O_CHD.chd:elink., :link reftype=hd refid=O_OUT.Utilitaires:elink..
:h3 res=3036 id=O_PXD.pxd
:i1.pxd (OS-9)
:p.:hp2.pxd:ehp2. (utilitaire d'OS-9)
:p.:hp7.Syntaxe:ehp7.
:xmp.
pxd
:exmp.
:p.:hp7.Description:ehp7.
:p.Affiche le r&ea.pertoire d'ex&ea.cution.
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. pxd
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_PWD.pwd:elink., :link reftype=hd refid=O_CHX.chx:elink., :link reftype=hd refid=O_OUT.Utilitaires:elink..
:h3 res=3037 id=O_RENAME.rename
:i1.rename (OS-9)
:p.:hp2.rename:ehp2. (utilitaire d'OS-9)
:p.:hp7.Syntaxe:ehp7.
:xmp.
rename fichier nouveaunom
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.nouveaunom:ehp2.
:pd.nom seul (sans chemin) ; il ne doit pas exister
:eparml.
:p.:hp7.Description:ehp7.
:p.Renomme un fichier ou un r&ea.pertoire.
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. rename notes notes.old
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_COPY.copy:elink., :link reftype=hd refid=O_DEL.del:elink., :link reftype=hd refid=O_OUT.Utilitaires:elink..
:h3 res=3038 id=O_SETIME.setime
:i1.setime (OS-9)
:p.:hp2.setime:ehp2. (utilitaire d'OS-9)
:p.:hp7.Syntaxe:ehp7.
:xmp.
setime [aa/mm/jj hh&colon.mm[&colon.ss]]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.aa/mm/jj hh&colon.mm&colon.ss:ehp2.
:pd.date et heure (aussi aa mm jj hh mm ss) ; sans argument, elles sont demand&ea.es
:eparml.
:p.:hp7.Description:ehp7.
:p.R&eg.gle l'horloge d'OS-9 (celle de l'&ea.mulateur ; l'horloge d'OS2-Zero ne change pas).
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. setime 26/12/25 08&colon.30&colon.00
OS9&colon. setime
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_DATE.date:elink., :link reftype=hd refid=O_OUT.Utilitaires:elink..
:h3 res=3039 id=O_SLEEP.sleep
:i1.sleep (OS-9)
:p.:hp2.sleep:ehp2. (utilitaire d'OS-9)
:p.:hp7.Syntaxe:ehp7.
:xmp.
sleep n
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.n:ehp2.
:pd.dur&ea.e en tops d'horloge (1/60 de seconde)
:eparml.
:p.:hp7.Description:ehp7.
:p.Attend n tops d'horloge.
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. sleep 60
OS9&colon. echo debut; sleep 120; echo fin
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_W.w:elink., :link reftype=hd refid=O_OUT.Utilitaires:elink..
:h3 res=3040 id=O_TMODE.tmode
:i1.tmode (OS-9)
:p.:hp2.tmode:ehp2. (utilitaire d'OS-9)
:p.:hp7.Syntaxe:ehp7.
:xmp.
tmode [option ...]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.upc:ehp2.
:pd.majuscules seulement
:pt.:hp2.bso:ehp2.
:pd.retour arri&eg.re &colon. effacer (1) ou non
:pt.:hp2.dlo:ehp2.
:pd.effacement de la ligne
:pt.:hp2.eko:ehp2.
:pd.&ea.cho des caract&eg.res tap&ea.s
:pt.:hp2.alf:ehp2.
:pd.saut de ligne apr&eg.s le retour
:pt.:hp2.nul:ehp2.
:pd.nombre de nuls apr&eg.s la fin de ligne
:pt.:hp2.pau:ehp2.
:pd.pause &ag. la fin de chaque page
:pt.:hp2.pag:ehp2.
:pd.lignes par page
:pt.:hp2.bsp del eor eof reprint dup psc abort quit bse bell:ehp2.
:pd.caract&eg.res de commande (en hexad&ea.cimal &colon. eof=1B)
:pt.:hp2.-option:ehp2.
:pd.met l'option &ag. 0
:pt.:hp2.pause echo lf null bsb bsl int qut:ehp2.
:pd.noms longs accept&ea.s
:eparml.
:p.:hp7.Description:ehp7.
:p.Affiche (sans argument) ou change les options du terminal (descripteur de chemin de SCF).
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. tmode
OS9&colon. tmode -pau
OS9&colon. tmode pag=24
OS9&colon. tmode -eko
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_DISPLAY.display:elink., :link reftype=hd refid=O_OUT.Utilitaires:elink..
:h3 res=3041 id=O_UNLINK.unlink
:i1.unlink (OS-9)
:p.:hp2.unlink:ehp2. (utilitaire d'OS-9)
:p.:hp7.Syntaxe:ehp7.
:xmp.
unlink module ...
:exmp.
:p.:hp7.Description:ehp7.
:p.Diminue le compte de liens d'un module ; &ag. z&ea.ro, le module est retir&ea. de la m&ea.moire.
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. unlink bonjour
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_LINK.link:elink., :link reftype=hd refid=O_LOAD.load:elink., :link reftype=hd refid=O_MDIR.mdir:elink., :link reftype=hd refid=O_OUT.Utilitaires:elink..
:h2 res=3042 id=O_OZE.Commandes propres &ag. OS2-Zero
:p.Commandes ajout&ea.es par OS2-Zero &colon. elles n'existent pas dans OS-9 de Microware.
:ul compact.
:li.:link reftype=hd refid=O_MOUNT.mount:elink. &colon. Monte une image de disquette OS-9 sur une unit&ea.
:li.:link reftype=hd refid=O_HELP.help:elink. &colon. &Ea.num&eg.re les commandes du shell, les utilitaires, la syntaxe des lignes de commandes et les programmes d'exemple
:li.:link reftype=hd refid=O_CLS.cls:elink. &colon. Efface l'&ea.cran du terminal (envoie le code 0C)
:li.:link reftype=hd refid=O_BYE.bye:elink. &colon. Quitte OS-9 et ferme le terminal (comme Fichier - Quitter et Alt+F4)
:eul.
:h3 res=3043 id=O_MOUNT.mount
:i1.mount (OS-9)
:p.:hp2.mount:ehp2. (commande d'OS-9 propre &ag. OS2-Zero)
:p.:hp7.Syntaxe:ehp7.
:xmp.
mount
mount /Dn image
mount -n /Dn image
mount -u /Dn
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2./Dn:ehp2.
:pd.unit&ea. /D1, /D2 ou /D3 (/D0 ne se d&ea.monte pas)
:pt.:hp2.image:ehp2.
:pd.fichier d'OS2-Zero &colon. image RBF .OS9, .DSK ou .VDK
:pt.:hp2.-n:ehp2.
:pd.cr&ea.e une nouvelle image format&ea.e
:pt.:hp2.-u:ehp2.
:pd.d&ea.monte l'unit&ea.
:eparml.
:p.:hp7.Description:ehp7.
:p.Monte une image de disquette OS-9 sur une unit&ea.. Sans argument, liste les unit&ea.s et leurs images. Comme le menu Fichier - Monter une image disque.
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. mount /D1 C&colon.\OS9\JEUX.DSK
OS9&colon. mount -n /D2 C&colon.\NOUVEAU.OS9
OS9&colon. mount -u /D1
OS9&colon. mount
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_FREE.free:elink., :link reftype=hd refid=O_DIR.dir:elink., :link reftype=hd refid=O_CHD.chd:elink., :link reftype=hd refid=O_OZE.Commandes propres &ag. OS2-Zero:elink..
:h3 res=3044 id=O_HELP.help
:i1.help (OS-9)
:p.:hp2.help:ehp2. (commande d'OS-9 propre &ag. OS2-Zero)
:p.:hp7.Syntaxe:ehp7.
:xmp.
help
aide
:exmp.
:p.:hp7.Description:ehp7.
:p.&Ea.num&eg.re les commandes du shell, les utilitaires, la syntaxe des lignes de commandes et les programmes d'exemple.
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. help
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_PRINTERR.printerr:elink., :link reftype=hd refid=O_OZE.Commandes propres &ag. OS2-Zero:elink..
:h3 res=3045 id=O_CLS.cls
:i1.cls (OS-9)
:p.:hp2.cls:ehp2. (commande d'OS-9 propre &ag. OS2-Zero)
:p.:hp7.Syntaxe:ehp7.
:xmp.
cls
:exmp.
:p.:hp7.Description:ehp7.
:p.Efface l'&ea.cran du terminal (envoie le code 0C).
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. cls
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_DISPLAY.display:elink., :link reftype=hd refid=O_OZE.Commandes propres &ag. OS2-Zero:elink..
:h3 res=3046 id=O_BYE.bye
:i1.bye (OS-9)
:p.:hp2.bye:ehp2. (commande d'OS-9 propre &ag. OS2-Zero)
:p.:hp7.Syntaxe:ehp7.
:xmp.
bye
:exmp.
:p.:hp7.Description:ehp7.
:p.Quitte OS-9 et ferme le terminal (comme Fichier - Quitter et Alt+F4).
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. bye
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_EX.ex:elink., :link reftype=hd refid=O_OZE.Commandes propres &ag. OS2-Zero:elink..
:h2 res=3047 id=O_OL2.OS-9 Level II
:p.Commandes reconnues seulement avec OS9 /L2 (OS-9 Level II du CoCo 3).
:ul compact.
:li.:link reftype=hd refid=O_GSHELL.gshell:elink. &colon. Lance Multi-Vue, l'interface graphique d'OS-9 Level II (r&ea.&ea.crite en Pascal)
:li.:link reftype=hd refid=O_CONTROL.control:elink. &colon. Panneau de contr&oc.le de Multi-Vue
:eul.
:h3 res=3048 id=O_GSHELL.gshell
:i1.gshell (OS-9)
:p.:hp2.gshell:ehp2. (commande d'OS-9 Level II)
:p.:hp7.Syntaxe:ehp7.
:xmp.
gshell
:exmp.
:p.:hp7.Description:ehp7.
:p.Lance Multi-Vue, l'interface graphique d'OS-9 Level II (r&ea.&ea.crite en Pascal) &colon. barre de menus (OS9, Fichiers, Disque, Affichage), ic&oc.nes des lecteurs /d0 &ag. /d3, fen&ec.tres de r&ea.pertoires. Un double clic ouvre un dossier ou lance un programme dans une fen&ec.tre de texte. Quitter Multi-Vue rend l'invite OS9&colon.. Au d&ea.marrage d'OS9 /L2, control -e puis gshell sont tap&ea.s d'office.
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. gshell
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_CONTROL.control:elink., :link reftype=hd refid=O_MOUNT.mount:elink., :link reftype=hd refid=O_OL2.OS-9 Level II:elink..
:h3 res=3049 id=O_CONTROL.control
:i1.control (OS-9)
:p.:hp2.control:ehp2. (commande d'OS-9 Level II)
:p.:hp7.Syntaxe:ehp7.
:xmp.
control [-e]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.-e:ehp2.
:pd.charge l'environnement (couleurs, souris) sans afficher le panneau
:eparml.
:p.:hp7.Description:ehp7.
:p.Panneau de contr&oc.le de Multi-Vue. Le panneau lui-m&ec.me est dans le menu OS9 de gshell ; &ag. l'invite, control -e charge les r&ea.glages.
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. control -e
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_GSHELL.gshell:elink., :link reftype=hd refid=O_OL2.OS-9 Level II:elink..
:h2 res=3050 id=O_OEX.Programmes d'exemple
:p.Programmes pour le 6809 rang&ea.s dans /D0/CMDS (sources en assembleur OS-9 dans /D0/SRC) &colon. de vrais modules OS-9 ex&ea.cut&ea.s par l'&ea.mulateur du 6809.
:ul compact.
:li.:link reftype=hd refid=O_BONJOUR.bonjour:elink. &colon. Affiche un message de bienvenue
:li.:link reftype=hd refid=O_COMPTE.compte:elink. &colon. Compte de 1 &ag. n
:li.:link reftype=hd refid=O_TABLE.table:elink. &colon. Affiche la table de multiplication de n
:li.:link reftype=hd refid=O_HEURE.heure:elink. &colon. Affiche la date et l'heure lues par l'appel syst&eg.me F$Time
:li.:link reftype=hd refid=O_DEVINE.devine:elink. &colon. Jeu
:li.:link reftype=hd refid=O_MAJUS.majus:elink. &colon. Recopie l'entr&ea.e standard en majuscules (filtre pour un tube !)
:li.:link reftype=hd refid=O_LANCEUR.lanceur:elink. &colon. Lance un autre programme comme processus fils (appel syst&eg.me F$Fork) et attend sa fin ; sans param&eg.tre, lance bonjour
:eul.
:h3 res=3051 id=O_BONJOUR.bonjour
:i1.bonjour (OS-9)
:p.:hp2.bonjour:ehp2. (programme d'exemple d'OS-9 pour le 6809)
:p.:hp7.Syntaxe:ehp7.
:xmp.
bonjour
:exmp.
:p.:hp7.Description:ehp7.
:p.Affiche un message de bienvenue.
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. bonjour
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_COMPTE.compte:elink., :link reftype=hd refid=O_TABLE.table:elink., :link reftype=hd refid=O_OEX.Programmes d'exemple:elink..
:h3 res=3052 id=O_COMPTE.compte
:i1.compte (OS-9)
:p.:hp2.compte:ehp2. (programme d'exemple d'OS-9 pour le 6809)
:p.:hp7.Syntaxe:ehp7.
:xmp.
compte [n]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.n:ehp2.
:pd.dernier nombre (10 par d&ea.faut)
:eparml.
:p.:hp7.Description:ehp7.
:p.Compte de 1 &ag. n.
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. compte
OS9&colon. compte 100 &amp.
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_TABLE.table:elink., :link reftype=hd refid=O_OEX.Programmes d'exemple:elink..
:h3 res=3053 id=O_TABLE.table
:i1.table (OS-9)
:p.:hp2.table:ehp2. (programme d'exemple d'OS-9 pour le 6809)
:p.:hp7.Syntaxe:ehp7.
:xmp.
table [n]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.n:ehp2.
:pd.nombre de 1 &ag. 255
:eparml.
:p.:hp7.Description:ehp7.
:p.Affiche la table de multiplication de n &colon. n x 1 &ag. n x 12.
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. table 7
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_COMPTE.compte:elink., :link reftype=hd refid=O_OEX.Programmes d'exemple:elink..
:h3 res=3054 id=O_HEURE.heure
:i1.heure (OS-9)
:p.:hp2.heure:ehp2. (programme d'exemple d'OS-9 pour le 6809)
:p.:hp7.Syntaxe:ehp7.
:xmp.
heure
:exmp.
:p.:hp7.Description:ehp7.
:p.Affiche la date et l'heure lues par l'appel syst&eg.me F$Time.
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. heure
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_DATE.date:elink., :link reftype=hd refid=O_OEX.Programmes d'exemple:elink..
:h3 res=3055 id=O_DEVINE.devine
:i1.devine (OS-9)
:p.:hp2.devine:ehp2. (programme d'exemple d'OS-9 pour le 6809)
:p.:hp7.Syntaxe:ehp7.
:xmp.
devine
:exmp.
:p.:hp7.Description:ehp7.
:p.Jeu &colon. devinez un nombre de 1 &ag. 100.
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. devine
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_BONJOUR.bonjour:elink., :link reftype=hd refid=O_OEX.Programmes d'exemple:elink..
:h3 res=3056 id=O_MAJUS.majus
:i1.majus (OS-9)
:p.:hp2.majus:ehp2. (programme d'exemple d'OS-9 pour le 6809)
:p.:hp7.Syntaxe:ehp7.
:xmp.
majus
:exmp.
:p.:hp7.Description:ehp7.
:p.Recopie l'entr&ea.e standard en majuscules (filtre pour un tube !).
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. list LisezMoi ! majus
OS9&colon. majus <notes >NOTES
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_LIST.list:elink., :link reftype=hd refid=O_OEX.Programmes d'exemple:elink..
:h3 res=3057 id=O_LANCEUR.lanceur
:i1.lanceur (OS-9)
:p.:hp2.lanceur:ehp2. (programme d'exemple d'OS-9 pour le 6809)
:p.:hp7.Syntaxe:ehp7.
:xmp.
lanceur [commande [param&eg.tres]]
:exmp.
:p.:hp7.Param&eg.tres:ehp7.
:parml tsize=14 break=fit compact.
:pt.:hp2.commande:ehp2.
:pd.module lanc&ea. comme processus fils (bonjour par d&ea.faut)
:eparml.
:p.:hp7.Description:ehp7.
:p.Lance un autre programme comme processus fils (appel syst&eg.me F$Fork) et attend sa fin ; sans param&eg.tre, lance bonjour.
:p.:hp7.Exemple:ehp7.
:xmp.
OS9&colon. lanceur
OS9&colon. lanceur table 9
:exmp.
:p.Voir aussi : :link reftype=hd refid=O_PROCS.procs:elink., :link reftype=hd refid=O_TABLE.table:elink., :link reftype=hd refid=O_OEX.Programmes d'exemple:elink..
:euserdoc.
